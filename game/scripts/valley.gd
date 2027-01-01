extends Node3D
const Motor = preload("res://scripts/motor.gd")
const Avatar = preload("res://scripts/avatar.gd")
const View = preload("res://scripts/view.gd")
const Terrain = preload("res://scripts/regions.gd")
var terrain: Node3D
var args := OS.get_cmdline_user_args()
var view: View
var actors := {}
var visuals := {}
const Realm = preload("res://scripts/realm.gd")
const UI = preload("res://scripts/interface.gd")
class BookTrial extends "res://scripts/realm.gd":
	func roll_loot(variant,_grouped=false):
		return [[C.imprint(C.combat_profiles(variant)[0],false),1]]

var realm=BookTrial.new() if "--probe" in args and "--book" in args else Realm.new()
# Both peers construct the same roster before navigation snaps homes.
# Each packet stands alone, even when the previous unreliable packet was lost.
var roster=realm.mobs.duplicate(true)

func compact_mobs(observed,pos):
	# Send motion only for the current region and its streamed neighbours.
	# Stable array slots still address gates, loot, markers and combat events.
	var nearby=Realm.Hex.nearby(pos,32.)
	for i in observed.size():
		var changes={}
		var base=roster[i]
		if Realm.Hex.region(observed[i].home) not in nearby:
			observed[i]={}
			continue
		for key in observed[i]:
			if not base.has(key) or observed[i][key]!=base[key]:
				changes[key]=observed[i][key]
		observed[i]=changes
	return observed
var hud
var ambience
var villagers=[]
var beasts=[]
var drops=[]
var quest_markers
var last_chat={}
var last_action={}
var private_cache={}
var private_state={}
var probe_side=false
var probe_back=false
var trial=1 if "--goblin" in args else (2 if "--guardian" in args else 0)
var elapsed := 0.0

func localize():
	for lang in ["pl","en"]:
		var t := Translation.new()
		t.locale = lang
		var strings := ["Łączenie…","Zdrowie","Mana","WASD   Ruch     Shift   Bieg     Spacja   Skok     Esc   Kursor     F10   Wyjście","Świerkowa Przystań","Brak połączenia"] if lang=="pl" else ["Connecting…","Health","Mana","WASD   Move     Shift   Sprint     Space   Jump     Esc   Cursor     F10   Exit","Fir Haven","Disconnected"]
		var keys := ["CONNECT","HEALTH","MANA","KEYS","TOWN","OFFLINE"]
		for i in keys.size():
			t.add_message(keys[i],strings[i])
		TranslationServer.add_translation(t)
	TranslationServer.set_locale("en" if "--en" in args else "pl")

const HOST = "127.0.0.1"
var server := "--server" in args
var testing := "--probe" in args
var network := ENetMultiplayerPeer.new()
var clock := 0
var first := {}
var walked := {}
var jumped := {}
var captured := false
var stage=0
var chatted=false
var last_step=0
var launcher_session=""
var departing=false
var returning_to_menu=false

func _ready():
	if server and "--launcher-session" in args:
		launcher_session=args[args.find("--launcher-session")+1]
	if not server: get_tree().auto_accept_quit=false
	if testing:
		realm.characters.folder="user://probe-profiles/"
		if "--delete-test" in args or "--resume-test" in args: DirAccess.make_dir_recursive_absolute(realm.characters.folder)
	localize()
	terrain = Terrain.new()
	add_child(terrain)
	if server: terrain.routes=realm.routes
	terrain.build(not server)
	if server: realm.setup()
	var port := 31876 if testing else 31875
	var error: Error
	if server:
		network.set_bind_ip(HOST)
		realm.persistent=not testing or "--resume-test" in args
		if testing: realm.world_path=realm.characters.folder+"valley-resources-v1.json"
		multiplayer.peer_disconnected.connect(leave)
		error = network.create_server(port,16)
		if error==OK: realm.load_world()
	else:
		view = View.new()
		add_child(view)
		var layer=CanvasLayer.new()
		add_child(layer)
		quest_markers=preload("res://scripts/quest_markers.gd").new()
		add_child(quest_markers)
		hud=UI.new()
		hud.root=self
		hud.probe=testing
		layer.add_child(hud)
		beasts.resize(realm.mobs.size())
		populate()
		ambience=preload("res://scripts/atmosphere.gd").new()
		add_child(ambience)
		ambience.plants=terrain.flowers
		multiplayer.connected_to_server.connect(connected)
		multiplayer.connection_failed.connect(offline)
		multiplayer.server_disconnected.connect(offline)
		error = network.create_client(HOST,port)
	if error != OK:
		push_error(error_string(error))
		get_tree().quit(1)
		return
	multiplayer.multiplayer_peer = network
	if server:
		print("READY ",HOST," ",port)

func offline():
	if not is_inside_tree() or not hud.is_inside_tree(): return
	hud.online=false
	hud.show_page("offline")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if testing:
		get_tree().quit(1)

const Fixture=preload("res://scripts/test_progress.gd")

func marker_trial_index():
	if "--pounce" in args: return 0
	return realm.mobs.find_custom(func(m): return m.kind==8 and Realm.echo_target(m))

func join(id):
	var body := Motor.new()
	add_child(body)
	var slot := 0
	while slot in actors.values().map(func(a): return a.get_meta("slot")):
		slot += 1
	body.set_meta("slot",slot)
	body.position = Vector3((slot%4-1.5)*1.25,.1,4+floor(slot/4.0)*1.4)
	actors[id] = body
	var profile=realm.users[id]
	if realm.persistent and profile.location:
		if not terrain.restore_location(profile,body,realm): profile.location={}
	if testing and (trial or "--wolf" in args):
		var u=realm.users[id]
		u.xp=260 if trial==1 else 755
		u.gear[0]=8 if trial==1 else 3
		if trial==0: u.gear[0]=1; u.xp=50
		u.gear[1]=2
		if trial==2: u.gear=[3,2,9,10,11,12,13,14,15,16,4,0,0]
		Fixture.at_step(u,[1,3,4][trial])
		realm.recalc(u)
		u.hp=u.maxhp
		body.position=realm.mobs[5*trial].home+Vector3.BACK*3.1
		body.position.y=.1
		for i in realm.mobs.size():
			if i!=5*trial:
				realm.mobs[i].p=Vector3(35,0,35)
				realm.mobs[i].home=Vector3(35,0,35)
	if testing and "--shared-hp" in args:
		body.position=realm.mobs[10].home+Vector3(slot*1.6,.1,1.8)
		realm.senses[10].timer=30.
		realm.users[id].xp=0 if slot==0 else Realm.C.XP.back()
		realm.recalc(realm.users[id])
	elif testing and "--start-quests" in args:
		body.position=Realm.POS[0]+Vector3.BACK*1.6
	elif testing and "--reports" in args:
		var u=realm.users[id]
		Fixture.at_step(u,7)
		u.trust[0]=0
		u.errands[0]=1
		u.quests[7]=4
		if 26 in u.bag: realm.take(u,u.bag.find(26))
		body.position=Realm.POS[0]+Vector3.BACK*1.6
	elif testing and "--pick-quest" in args:
		Fixture.at_step(realm.users[id],8)
		realm.give(realm.users[id],44,2)
		body.position=Realm.POS[1]+Vector3.BACK*2
	elif testing and "--professions" in args:
		Fixture.at_step(realm.users[id],7,0)
		body.position=Realm.POS[4]+Vector3.RIGHT*1.6
	elif testing and "--herbs" in args:
		Fixture.at_step(realm.users[id],7,0)
		Fixture.learn(realm.users[id],2)
		body.position=Realm.POS[4]+Vector3.RIGHT*1.6
		realm.give(realm.users[id],38)
		realm.spawn_loot(id,body.position,[[38,1]])
	elif testing and "--source-markers" in args:
		Fixture.at_step(realm.users[id],9)
		body.position=Vector3(-18,.1,1.3)
		realm.give(realm.users[id],40,2)
	elif testing and "--status-ui" in args:
		var user=realm.users[id]
		user.fervor=22.
		user.support=0
		user.aura=6.
		user.gear[Realm.C.BELT_SLOT]=14
		user.eggs[0]=Realm.C.imprint(1,false)
		user.instinct={"hits":3,"rush":realm.now+4.}
		user.slow=Realm.Threat.SLOW_TIME
		user.broken=1.1
		user.bleed={"time":Realm.Threat.BLEED_INTERVAL,"left":Realm.Threat.BLEED_TICKS}
	elif testing and "--station-ui" in args:
		var user=realm.users[id]
		Fixture.at_step(user,4)
		body.position=Vector3(0,.15,-19)
		for job in Realm.T.JOBS.size(): Fixture.learn(user,job)
		user.skills[0]=Realm.T.threshold(0,Realm.T.max_rank(0))
		user.skills[1]=Realm.T.threshold(1,4)+7
		user.skills[2]=Realm.T.threshold(2,2)
		user.kit[1]=67
		realm.give(user,44,4)
		for m in realm.mobs: m.wind=80.
	elif testing and "--bog-gate" in args:
		body.position=Vector3(-49,.1,22)
	elif testing and "--bog" in args:
		body.position=Vector3(-60,.14,47)
		var u=realm.users[id]
		u.regions.append(Realm.Hex.BOG)
		u.species[Realm.Book.PORTER]=1
		u.species[1]=1
		u.knowledge["formation:"+str(Realm.Book.PORTER)]=[true]
		var bed=realm.deposits.find_custom(func(site): return Realm.T.gather_rule(site).get("source","")=="moss_cap")
		realm.give(u,Realm.C.YOUNG_CAP,1,null,"site:"+str(bed))
		u.wanted.append(Realm.C.YOUNG_CAP)
		u.knowledge["range:"+str(Realm.Book.PORTER)]=[Realm.Hex.BOG]
		Realm.Book.award(u.bestiary,Realm.Book.PORTER,true)
		u.imprints=Realm.Book.learn(u.imprints,Realm.C.imprint(10,false))
		for ai in realm.senses: ai.timer=60.
	elif testing and "--pack" in args:
		var u=realm.users[id]
		var pack=realm.squads.frost_patrol
		var wolf=Realm.Book.SNOW_WOLF
		body.position=pack.center+Vector3.BACK*5.
		body.position.y=terrain.elevation(body.position.x,body.position.z)+.1
		u.xp=Realm.C.XP[4]
		u.level=5
		realm.recalc(u)
		u.species[wolf]=1
		Realm.Book.award(u.bestiary,wolf,true)
		u.knowledge["formation:"+str(wolf)]=[true]
		for move in [Realm.Threat.DEEP_BITE,Realm.Threat.PACK_STRENGTH]:
			u.imprints|=Realm.Book.egg_bit(Realm.Threat.STYLE_EGGS[move])
		realm.give(u,21,1,null,"enemy:"+str(wolf))
		realm.give(u,Realm.C.FUR,1,null,"skin:"+str(Realm.Book.VARIANTS[wolf].kind))
		for i in pack.members:
			realm.mobs[i].serial=1
			realm.senses[i].timer=3. if i==pack.members.front() else 30.
	elif testing and "--knowledge" in args:
		var u=realm.users[id]
		u.regions=[0,1,2]
		u.species[0]=1
		u.species[4]=1
		u.bestiary[Realm.Book.Attribute.BEAR]=1000
		for i in realm.deposits.size():
			var site=realm.deposits[i]
			if site[0] in [44,45]:
				realm.give(u,44,1,null,"site:"+str(i))
				if Realm.C.RESIN_WOOD in Realm.T.outputs(site):
					realm.give(u,Realm.C.RESIN_WOOD,1,null,"site:"+str(i))
		u.stock[44]=87
		realm.give(u,43,1,null,"site:20")
		realm.give(u,43,1,null,"enemy:3")
		realm.learn_material(u,43,"enemy:3",Vector3.ZERO)
		realm.give(u,23,1,null,"enemy:1")
		realm.give(u,129,1,null,"skin:4")
		realm.give(u,53,1,null,"recipe:4")
		realm.give(u,46)
	elif testing and "--quest-targets" in args:
		Fixture.at_step(realm.users[id],2)
		var herb=realm.deposits.find([46,Vector3(12.8,0,1)])
		body.position=realm.deposits[herb][1]+Vector3(.32+slot*1.35,.1,1.74+slot*.7)
		if slot==0:
			var u=realm.users[id]
			u.trust[4]=3
			u.kit[2]=63
			realm.give(u,46,2,null,"site:"+str(herb))
			u.wanted=[46]
			realm.spawn_loot(id,body.position+Vector3.BACK*11.7,[[19,1],[46,1]])
			realm.spawn_loot(id,body.position+Vector3.BACK*12.3,[[46,1]])
			realm.spawn_loot(id,body.position+Vector3.BACK*4.,[[19,1]])
	elif testing and "--dishes" in args:
		body.position=Realm.POS[1]+Vector3.BACK*1.6
		var diner=realm.users[id]
		Fixture.at_step(diner,3)
		diner.ranks[30]=5
		diner.skills[4]=80
		realm.give(diner,1)
		diner.ranks[diner.bag.find(1)]=5
		for k in [36,46,46,Realm.C.STRIPED_FISH]:
			realm.give(diner,k)
			realm.item_notice(id,k,1)
	elif testing and "--feather" in args:
		body.position=Realm.POS[0]+Vector3.BACK*1.6
		var courier=realm.users[id]
		Fixture.at_step(courier,15)
		courier.quests[15]=1
		courier.toll=2
		realm.give(courier,27)
	elif testing and "--task-list" in args:
		body.position=Realm.POS[1]+Vector3.BACK*2
		Fixture.at_step(realm.users[id],2,3)
		realm.users[id].dispatch=1
		realm.users[id].kit[0]=61
	elif testing and "--fall" in args:
		Fixture.at_step(realm.users[id],1)
		body.position=realm.mobs[0].home+Vector3.BACK*1.47
		realm.users[id].kit[3]=64
		realm.senses[0].timer=8.
		realm.mobs[0].hp=1
	elif testing and "--resume-test" in args:
		if "--first-trip" in args: body.position=Vector3(19,.1,17)
	elif testing and "--exploration" in args:
		var hero=realm.users[id]
		hero.imprints=Realm.Book.egg_bit(Realm.C.imprint(9,false))
		var enemy=realm.mobs[realm.mobs.find_custom(func(m): return m.kind==Realm.UNICORN_KIND)]
		enemy.hp=1
		enemy.p=enemy.home
		enemy.recover=30.
		body.position=enemy.home+Vector3.BACK*1.6
	elif testing and "--empty-egg" in args:
		body.position=Realm.Hex.LETTER+Vector3.BACK*1.6
		var hero=realm.users[id]
		Fixture.at_step(hero,Realm.STORY_END)
		hero.echo_job=2
		realm.give(hero,14)
	elif testing and "--echo-belt" in args:
		body.position=Vector3(26,.2,-24)
		var user=realm.users[id]
		user.xp=1800
		user.kit=[61,67,0,0,65]
		Fixture.at_step(user,4)
		user.peace=0.
		realm.recalc(user)
		for k in [75,1,2,18,14,26,17]: realm.give(user,k)
		realm.give(user,1,user.bag.count(0)-4)
		for k in [79,80,81]: realm.give(user,k)
	elif testing and "--satchel" in args:
		var user=realm.users[id]
		user.xp=480
		Fixture.at_step(user,4)
		realm.recalc(user)
		realm.give(user,78)
		user.ranks[user.bag.find(78)]=9
	elif testing and "--atlas-card" in args:
		var player=realm.users[id]
		player.completed=[0,1,3]
		player.regions=[0,1,3]
		player.xp=171
		player.gear=[1,2,9,0,11,Realm.C.WALKER_BOOTS,13,14,0,0,0,0,0]
		player.orb=75
		player.orb_open=1
		player.eggs=[Realm.C.EMPTY_EGG,0]
		player.gold=263
		realm.recalc(player)
	elif testing and "--keeper" in args:
		var player=realm.users[id]
		Fixture.at_step(player,4)
		player.regions=[0,1,2,3]
		realm.gain(id,150,0)
		for k in [Realm.C.SEAL,75,Realm.C.WALKER_BOOTS,12]: realm.give(player,k)
		body.position=Realm.POS[5]+Vector3(0,.1,-2.16)
	elif testing and "--forge-yard" in args:
		body.position=Realm.T.WORKSHOP+Vector3.BACK*1.04
		Fixture.at_step(realm.users[id],4)
	elif testing and "--choir" in args:
		body.position=Vector3(-109,.2,-81)
		var user=realm.users[id]
		user.bag.fill(0)
		user.qty.fill(0)
		Fixture.at_step(user,4)
	elif testing and "--votive" in args:
		Fixture.at_step(realm.users[id],15)
		body.position=Realm.POS[0]+Vector3.BACK*1.6
		for m in realm.mobs: m.wind=80.
	elif testing and "--grotto" in args:
		Fixture.at_step(realm.users[id],4)
		body.position=Vector3(-120,-.61,-50)
		realm.users[id].skills[4]=80
		realm.users[id].kit[4]=65
	elif testing and "--plaza" in args:
		body.position=Vector3(0,4.7,-148)
		for m in realm.mobs: m.wind=80.
	elif testing and "--court" in args:
		body.position=Vector3(0,3,-135)
	elif testing and "--wardens" in args:
		body.position=Vector3(3,2,-106) if "--pike" in args else Vector3(-2,2,-93)
	elif testing and "--frost-plan" in args:
		body.position=Realm.T.FORGE+Vector3.RIGHT*1.55
		var user=realm.users[id]
		user.offer=[15,11,14]
		user.gear[Realm.C.D[15][1]]=15
		user.mastered[15]=3
		user.ranks[user.bag.size()+Realm.C.D[15][1]]=3
		user.skills[0]=200
		user.stock[56]=1
		user.stock[43]=3
		user.stock[41]=3
		Fixture.at_step(user,4)
		user.xp=950
		realm.recalc(user)
	elif testing and "--relics" in args:
		Fixture.at_step(realm.users[id],4)
		body.position=Realm.POS[5]+Vector3(0,.1,-1.7)
		var user=realm.users[id]
		user.orb_open=1
		user.orb=75
		realm.give(user,76)
		realm.recalc(user)
	elif testing and "--hex-return" in args:
		body.position=Vector3(-92,0,-80)
	elif testing and "--tunnel" in args:
		body.position=Vector3(-49,.1,-7.)
	elif testing and "--haunt" in args:
		body.position=Vector3(-65,.1,-53.6)
		realm.senses[12].leg=10
		realm.users[id].bestiary[2]=250
		for move in Realm.Threat.ATTACKS[Realm.Book.Attribute.MINER]:
			realm.users[id].imprints|=Realm.Book.egg_bit(Realm.Threat.STYLE_EGGS[move])
		Fixture.at_step(realm.users[id],4)
	elif testing and "--provisions" in args:
		body.position=Realm.POS[4]+Vector3(1.4,.1,0)
		var user=realm.users[id]
		user.xp=480
		Fixture.at_step(user,4)
		user.gear[0]=Realm.C.LONG_AXE
		user.skills[4]=100
		for job in Realm.T.JOBS.size(): Fixture.learn(user,job)
		user.satiety=54.
		realm.recalc(user)
		for k in [46,46,50,59,28,30,18,31,57]: realm.give(user,k)
		if "--dialogue" in args: realm.give(user,38,2)
	elif testing and ("--orders" in args or "--journal-review" in args):
		Fixture.at_step(realm.users[id],1)
		body.position=Realm.POS[2]+Vector3(-2.2,.1,0)
		realm.users[id].trust[2]=3
		var ready_goals=[Realm.Orders.objective("family",Realm.Book.Attribute.WOLF,24,24),
			Realm.Orders.objective("gather",46,26,26),Realm.Orders.objective("cook",58,2,2),
			Realm.Orders.objective("survey",0,4,4)]
		ready_goals[3].cells=["0,0","1,0","2,0","2,1"]
		realm.users[id].order_book.install(2,Realm.Orders.offer(3,ready_goals,120,1))
		realm.users[id].kit[0]=61
		realm.give(realm.users[id],49,20)
		realm.give(realm.users[id],44,20)
		realm.give(realm.users[id],46,5,null,"site:"+str(realm.deposits.find([46,Vector3(12.8,0,1)])))
		for k in [23,45,55,47,51,127,129,130,131,132]:
			realm.give(realm.users[id],k,1)
	elif testing and "--town-profile" in args and "--street" in args:
		body.position=Vector3(0,.1,4)
	elif testing and "--pantry" in args:
		realm.users[id].satiety=75.
		realm.give(realm.users[id],31,2)
	elif testing and "--stack-sale" in args:
		Fixture.at_step(realm.users[id],1)
		body.position=Realm.POS[2]+Vector3.BACK*1.6
		for k in Realm.C.WOODS+[46,42]: realm.give(realm.users[id],k,200)
	elif testing and "--storage" in args:
		Fixture.at_step(realm.users[id],1)
		body.position=Realm.T.DEPOT+Vector3.RIGHT*1.84
		var stock_user=realm.users[id]
		if "--stacks" in args or "--categories" in args:
			for k in Realm.C.GATHER_TIERS:
				realm.give(stock_user,k,200 if k==44 else 101+k%82)
				stock_user.stock[k]=199
			stock_user.stock[44]=401
			for k in [22,23,54]:
				realm.give(stock_user,k,200)
				stock_user.stock[k]=199
		else:
			for k in range(19,57):
				if Realm.C.material(k): stock_user.stock[k]=k*25
			for k in [19,20,40,44,52,55,47,51,50]: realm.give(stock_user,k,k%11+1)
	elif testing and "--sconces" in args:
		body.position=Vector3(-49,.1,-4. if "--entrance" in args else -8.)
		realm.users[id].skills=[150,172,6000,80,150]
		realm.users[id].satiety=78.43
		realm.users[id].bestiary[1]=137
		realm.users[id].species[1]=137
		realm.users[id].bestiary[2]=500
	elif testing and "--sigils" in args:
		var user=realm.users[id]
		user.xp=480
		user.peace=0.
		user.gear[0]=Realm.C.LONG_AXE
		user.gear[1]=71
		user.ranks[31]=4
		for k in [74,76,77]: realm.give(user,k)
		realm.recalc(user)
	elif testing and "--winter" in args:
		body.position=Vector3(0,.15,43)
		realm.users[id].bestiary[4]=201
		realm.users[id].xp=480
		realm.recalc(realm.users[id])
	elif testing and "--barnaba" in args:
		body.position=Realm.Barnaba.POINTS[0]+Vector3(0,.15,1.8)
		for enemy in realm.mobs: enemy.recover=50.
		profile.gold=125
	elif testing and "--judgment" in args:
		realm.users[id].gear[Realm.C.Equipment.WINGS]=Realm.C.COURIER
		realm.recalc(realm.users[id])
		body.position=Vector3(slot*3.4,.15,-24)
		for enemy in realm.mobs: enemy.recover=40.
		realm.users[id].peace=0.
	elif testing and "--brake" in args:
		realm.users[id].peace=0.
		realm.users[id].gear[1]=2
		realm.recalc(realm.users[id])
	elif testing and "--fervor" in args:
		realm.users[id].level=2
		realm.users[id].xp=260
		realm.users[id].peace=0.
		realm.recalc(realm.users[id])
	elif testing and "--bear" in args:
		var test=realm.users[id]
		test.kit[3]=64
		test.bestiary[3]=201
		var bear=realm.mobs[13]
		bear.p=bear.home
		bear.hp=1
		body.position=bear.home+Vector3(0,.1,1.82)
		realm.senses[13].timer=2.0
		test.offer=[11,8,14]
		realm.discover(test,[55],"bench",Realm.T.BENCH)
		realm.discover(test,[42],"job:0",Vector3(-49,0,-18))
	elif testing and "--patterns" in args:
		var shield=realm.mobs.find_custom(func(m): return Realm.Book.has_style(m,Realm.Book.Attribute.SHIELD))
		realm.mobs[shield].home=Vector3(24,0,-29)
		realm.mobs[shield].p=realm.mobs[shield].home
		realm.senses[shield].holds=60.
		realm.mobs[shield].guard=true
		realm.mobs[shield].counter=true
		if slot==0:
			realm.users[id].imprints=Realm.Book.learn(0,Realm.Threat.STYLE_EGGS[Realm.Threat.RIPOSTE])
		var index=realm.mobs.find_custom(func(m): return m.kind==Realm.UNICORN_KIND)
		var m=realm.mobs[index]
		var rank=11 if slot==0 else 6
		realm.users[id].bestiary[Realm.Book.Attribute.UNICORN]=Realm.Book.threshold(rank)/Realm.Book.XP
		realm.senses[index].wander=m.home
		realm.senses[index].wander_until=45.
		body.position=m.home+Vector3.BACK*(1.9 if slot==0 else 4.7)
		if slot>0: body.position.x+=2.8
	elif testing and ("--catalogue" in args or "--book-rules" in args or "--style-rules" in args):
		var u=realm.users[id]
		for index in Realm.Book.VARIANTS.size():
			var count=15+index
			if Realm.Book.Attribute.UNICORN in Realm.Book.VARIANTS[index].attributes:
				count=Realm.Book.threshold(Realm.Book.UNLOCK.back())/Realm.Book.XP
			u.species[index]=count
			for key in Realm.Book.VARIANTS[index].attributes: u.bestiary[key]+=count
		u.imprints=(1<<8) | (1<<5)
		for move in Realm.Threat.STYLE_EGGS:
			u.imprints|=Realm.Book.egg_bit(Realm.Threat.STYLE_EGGS[move])
	elif testing and "--book" in args and slot>0:
		body.position=realm.mobs[0].home+Vector3.RIGHT*10
	elif testing and "--book" in args:
		body.position=realm.mobs[0].home+Vector3.BACK*1.8
		realm.mobs[0].hp=1
		realm.senses[0].timer=30.
	elif testing and "--danger" in args:
		if "--blind" not in args: realm.users[id].bestiary[trial]=201
		if "--strong" in args: realm.mobs[5*trial].serial=3
		body.position=realm.mobs[5*trial].home+Vector3(0,.1,1.78 if trial!=1 else 2.45)
		realm.senses[5*trial].timer=2.3
		if "--pierce" in args: body.position=realm.mobs[5*trial].home+Vector3(0,.1,3.05)
		if "--near" in args:
			body.position=realm.mobs[5*trial].home+Vector3(0,.1,1.52)
			realm.mobs[5*trial].move_id=[1,2,4][trial]
	elif testing and "--interaction-test" in args:
		body.position=Realm.POS[2]+Vector3.BACK*1.5
		var u=realm.users[id]
		Fixture.at_step(u,4)
		u.gear[2]=9
		u.xp=480
		realm.recalc(u)
		realm.give(u,17)
		realm.give(u,18,3)
	elif testing and "--yards" in args:
		body.position=Vector3(-1,.1,-3.3)
	elif testing and "--foundry" in args:
		Fixture.at_step(realm.users[id],4)
		body.position=Vector3(-124,-.85,-19) if "--pit" in args else Realm.T.CRUCIBLE+Vector3.BACK*2
		if "--junction" in args: body.position=Vector3(-132,-.3,-41)
		if "--west" in args: body.position=Vector3(-141,-.55,-35)
		if "--haul" in args: body.position=Vector3(-113,-.1,-22)
	elif testing and "--living" in args:
		body.position=Vector3(-35.1,.1,-15)+Realm.Hex.SHIFT
		if "--pine" in args:
			body.position=Vector3(19,.1,16.25) if "--wet" in args else Vector3(-17,.1,12.25)
		if "--seam" in args:
			for n in realm.groups[3]:
				if realm.veins.has(n):
					var face=realm.deposits[n][1]
					body.position=face+Realm.T.outward(face)*1.41
		var courier=realm.users[id]
		Fixture.at_step(courier,3)
		courier.kit=[61,62,63,64,65]
		if "--wet" in args: courier.skills[1]=Realm.T.threshold(1,17)
	elif testing and "--workshop" in args:
		Fixture.at_step(realm.users[id],4)
		realm.users[id].kit=[61,0,63,64,65]
		body.position=Realm.T.BENCH+Vector3(0,.1,1.28)
		realm.give(realm.users[id],44,3)
	elif testing and "--resources" in args:
		Fixture.at_step(realm.users[id],4)
		body.position=realm.deposits[0][1]+Vector3(0,.1,1.42)
		var hero=realm.users[id]
		hero.kit=[0 if "--no-tool" in args else 61,62,63,64,65]
		hero.gold=18
		realm.give(hero,40,4)
	elif testing and "--forge-test" in args:
		body.position=Realm.POS[1]+Vector3.RIGHT*1.35
		var hero=realm.users[id]
		Fixture.at_step(hero,6)
		hero.xp=1100
		hero.gold=8
		realm.recalc(hero)
		realm.issue_offer(hero)
		if "--mastered" in args:
			hero.offer=[Realm.C.LONG_AXE,11,14]
			hero.gear[0]=Realm.C.LONG_AXE
			hero.ranks[30]=9
			hero.mastered[Realm.C.LONG_AXE]=9
			hero.stock[55]=512
			hero.stock[52]=256
			hero.stock[51]=256
			hero.gold=50
			realm.recalc(hero)
		realm.give(hero,19)
		realm.give(hero,23)
		if "--upgrade-test" in args:
			for k in [1,2,2,9,10,12,16,6,11,11]: realm.give(hero,k)
			for i in 30:
				if hero.bag[i]==2: hero.ranks[i]=2
				if hero.bag[i]==11: hero.ranks[i]=8
	elif testing and "--gear-test" in args:
		Fixture.at_step(realm.users[id],4)
		body.position=Realm.POS[4]+Vector3.RIGHT*1.35
		var hero=realm.users[id]
		hero.gear=[1,2,9,10,11,12,13,14,15,16,4,0,0]
		hero.xp=1100
		realm.recalc(hero)
		hero.hp=72
		hero.satiety=63.
		for k in [17,18,6,7,28,29,30,31,32,33,34,35,36,37,38]: realm.give(hero,k)
	elif testing and ("--focus-test" in args or "--wolf-markers" in args):
		body.position=realm.mobs[0].home+Vector3.BACK*2.
		realm.senses[0].timer=20.
		realm.mobs[0].wind=40.
		var hero=realm.users[id]
		hero.hp=72
		Fixture.at_step(hero,1)
		if "--wolf-markers" in args:
			hero.quests[1]=1
			hero.offer=[14,11,8]
			hero.trust[3]=3
			hero.kit[3]=64
		realm.give(hero,17)
	elif testing and "--snow-marker" in args:
		var enemy=realm.mobs[16]
		enemy.recover=60.
		profile.seal_quest=1
		body.position=enemy.home+Vector3.BACK*1.6
		body.position.y=terrain.elevation(body.position.x,body.position.z)+.1
	elif testing and "--winter-logging" in args:
		Fixture.at_step(profile,3)
		profile.kit[1]=62
		profile.skills[1]=Realm.T.threshold(1,Realm.T.WINTER_PINE.rank)-int("--cut" not in args)
		body.position=realm.deposits[-Realm.T.WINTER_GROVES.size()][1]+Vector3.BACK*1.6
		body.position.y=terrain.elevation(body.position.x,body.position.z)+.1
	elif testing and "--equipment-journal" in args:
		profile.echo_job=4
		profile.seal_quest=3
		profile.dispatch=1
		profile.kit=[61,67,63,69,65]
		realm.give(profile,3,1,80)
		realm.give(profile,14)
		profile.ranks[profile.bag.find(3)]=7
	elif testing and "--combat-markers" in args:
		var hero=realm.users[id]
		var index=marker_trial_index()
		var enemy=realm.mobs[index]
		body.position=enemy.home+Vector3.BACK*3.2
		enemy.recover=60.
		realm.scale_health(index,id,true)
		hero.offer=[14,15,8]
		if enemy.kind==0:
			Fixture.at_step(hero,1)
		else:
			Fixture.at_step(hero,Realm.STORY_END)
			hero.echo_job=1
	elif testing and "--cast-test" in args:
		realm.users[id].hp=60
		realm.users[id].peace=60.
		realm.give(realm.users[id],17)
	elif testing and "--gallery" in args and "--intro" not in args:
		# The market gallery needs a courier who has unlocked trade and the forge.
		Fixture.at_step(realm.users[id],1)
		realm.users[id].kit[0]=61
		body.position=Vector3(4,.1,0)
		realm.users[id].gold=22
		realm.spawn_loot(id,Vector3(body.position.x,0,1.3),[[19,2],[20,1]])
		realm.spawn_loot(id,Vector3(body.position.x+1,0,1.3),[[22,1],[17,1]])
	if testing:
		var resident=realm.users[id]
		if realm.generator.fill(resident): resident.order_book.apply_changes(resident)
	print("JOIN ",id)

func leave(id,confirm=false):
	realm.characters.pending.erase(id)
	if actors.has(id):
		realm.stop_work(id)
		realm.interrupt_cast(id,"logout")
		for n in realm.carcasses.keys():
			if realm.carcasses[n][1]==id: realm.carcasses.erase(n)
		if not realm.save_user(id):
			if confirm: return false
			push_error("Nie zapisano postaci po rozłączeniu")
		realm.users.erase(id)
		actors[id].queue_free()
		actors.erase(id)
		private_cache.erase(id)
		last_chat.erase(id)
		last_action.erase(id)
		print("LEFT ",id)
	return true

@rpc("any_peer","call_remote","unreliable_ordered",1)
func intent(move: Vector2, sprint: bool, jump: bool, guard: bool, facing:float):
	if not is_finite(facing) or not server or not move.is_finite() or move.length_squared()>1.001:
		return
	var body = actors.get(multiplayer.get_remote_sender_id())
	if body == null or body.get_meta("tick",-1)==clock:
		return
	body.set_meta("tick",clock)
	if jump or move.length_squared()>.0001: realm.interrupt_cast(multiplayer.get_remote_sender_id(),"movement")
	body.command = move
	body.sprint = sprint
	body.jump = jump
	body.facing=wrapf(facing,-PI,PI)
	realm.users[multiplayer.get_remote_sender_id()].guard=guard
	body.last_input = Time.get_ticks_msec()

@rpc("authority","call_remote","reliable",3)
func pack_state(packet:PackedByteArray):
	var previous=private_state
	private_state=bytes_to_var(packet.decompress_dynamic(65536,FileAccess.COMPRESSION_DEFLATE))
	hud.stock_changed(previous,private_state)
	terrain.update_veins(private_state.get("veins",{}))
	for n in private_state.get("patches",{}):
		var point=private_state.patches[n]
		hud.source_list[n][1]=point
		terrain.patch(n,point)

@rpc("authority","call_remote","unreliable_ordered",2)
func snapshot(packet: PackedByteArray):
	var decoded=bytes_to_var(packet.decompress_dynamic(65536,FileAccess.COMPRESSION_DEFLATE))
	var states=decoded[0]
	var stats=decoded[1]
	if private_state.is_empty(): return
	stats.merge(private_state)
	var mobs=decoded[2]
	for i in mobs.size(): mobs[i].merge(roster[i])
	if server:
		return
	var local_id=multiplayer.get_unique_id()
	if states.has(local_id):
		var focus=states[local_id][0]
		for id in states.keys():
			if id!=local_id and states[id][0].distance_squared_to(focus)>70.*70.: states.erase(id)
	for id in visuals.keys():
		if not states.has(id):
			visuals[id].queue_free()
			visuals.erase(id)
	for id in states:
		if not visuals.has(id):
			var avatar := Avatar.new()
			add_child(avatar)
			avatar.spawn(id,states[id],id==multiplayer.get_unique_id())
			if id==multiplayer.get_unique_id(): avatar.mining_hit.connect(mine_effect)
			visuals[id] = avatar
			first[id] = avatar.position
		visuals[id].goal = states[id]
	if not hud.active:
		hud.active=true
		view.menu(false)
		hud.show_page("hud")
	update_realm(stats,mobs)

const SNAPSHOT_TICKS=3

func _physics_process(delta):
	clock += 1
	if server:
		if launcher_session and clock%6==0 and not DirAccess.dir_exists_absolute(launcher_session):
			get_tree().quit()
			return
		if testing and "--votive" in args and actors.size():
			var visitor=actors.values()[0]
			if not visitor.has_meta("arrival"): visitor.set_meta("arrival",clock)
			var age=clock-visitor.get_meta("arrival")
			if age==152: visitor.position=Vector3(4.,1.65,-80.)
			if age==240: visitor.position=Realm.Hex.MEMORIAL+Vector3(0,.35,2.38)
			if age==425: visitor.position=Realm.Hex.LETTER+Vector3(0,.27,1.63)
			if age==565: visitor.position=Vector3(-109,.2,-81)
		if testing and "--plaza" in args and actors.size():
			var visitor=actors.values()[0]
			if not visitor.has_meta("arrival"): visitor.set_meta("arrival",clock)
			var age=clock-visitor.get_meta("arrival")
			if age>140 and age<485: visitor.command=Vector2.UP; visitor.sprint=true; visitor.last_input=Time.get_ticks_msec()
			if age==505: visitor.position=Vector3(-3,4.55,-215)
			if age==667: visitor.position=Vector3(-132,0,-49)
		if testing and "--station-ui" in args and actors.size():
			var visitor=actors.values()[0]
			if not visitor.has_meta("arrival"): visitor.set_meta("arrival",clock)
			var age=clock-visitor.get_meta("arrival")
			if age==250: visitor.position=Realm.T.BENCH+Vector3.BACK*1.3
			if age==380: visitor.position=Vector3(0,.15,-19)
			if age==480: visitor.position=Realm.T.FORGE+Vector3.LEFT*1.45
		if testing and "--forge-yard" in args and actors.size():
			var smith_guest=actors.values()[0]
			if not smith_guest.has_meta("arrival"): smith_guest.set_meta("arrival",clock)
			if clock-smith_guest.get_meta("arrival")==230: smith_guest.position=Realm.T.ANVIL+Vector3.BACK
		if testing and "--frost-plan" in args and actors.size():
			var actor=actors.values()[0]
			if not actor.has_meta("arrival"): actor.set_meta("arrival",clock)
			var age=clock-actor.get_meta("arrival")
			if age==370: actor.position=Vector3(19,2,152)
			if age==530: actor.position=Vector3(-23,2,139)
		if testing and "--relics" in args and actors.size():
			var actor=actors.values()[0]
			if not actor.has_meta("arrival"): actor.set_meta("arrival",clock)
			var age=clock-actor.get_meta("arrival")
			if age==240: actor.position=Vector3(0,.1,-36)
			if age==370: actor.position=Vector3(0,2,-81)
		if testing and "--hex-return" in args and actors.size():
			var actor=actors.values()[0]
			if not actor.has_meta("arrival"): actor.set_meta("arrival",clock)
			var age=clock-actor.get_meta("arrival")
			if age==240: actor.position=Vector3(0,2,122)
			if age==520: actor.position=Vector3(0,.1,4)
		if testing and "--snow-marker" in args and actors:
			var snow=realm.mobs[16]
			if snow.hp<snow.max and not snow.serial:
				snow.p.x=move_toward(snow.p.x,snow.home.x+1.6,delta*1.6)
				if snow.p.x>=snow.home.x+1.6:
					snow.recover=0.
					realm.begin_enemy_attack(16,16)
		if testing and "--combat-markers" in args and actors:
			var index=marker_trial_index()
			var enemy=realm.mobs[index]
			if enemy.serial<2 and enemy.recover<=.05 and not enemy.wind:
				enemy.recover=0.
				enemy.hp=enemy.max/(2 if enemy.serial==0 else 8)
				realm.begin_enemy_attack(index,1 if enemy.kind==0 else 8)
		if testing and "--cast-test" in args and "--damage" in args:
			for u in realm.users.values():
				if u.bandage>0 and u.bandage<1.5: realm.apply_damage(u,7)
		terrain.server_presence(actors)
		realm.tick(delta,actors)
		terrain.refresh_sites(realm.depleted.keys())
		var states := {}
		for id in actors:
			var before=actors[id].position
			actors[id].advance(delta)
			if realm.sealed_crossing(before,actors[id].position):
				actors[id].position=before
			states[id] = actors[id].state()
			var u=realm.users[id]
			if realm.persistent: terrain.remember_location(u,actors[id])
			states[id].append_array([u.title,u.pose,u.combo,u.block,u.dead,u.flash,u.gear[0],u.lock,u.gear[2],u.attack.get("wind",0.),PackedByteArray(u.gear),u.look,u.bandage,[] if not u.task else [u.task.job,u.task.tool,(realm.now-u.task.start)/u.task.duration,u.task.point,u.task.serial,u.task.item,u.task.duration],u.aura*(-1 if u.support==0 else 1),-u.lock if u.casting=="brake" else u.brake,
				u.judgment,u.critical_serial,u.swing_wind,u.cd_span.get(0,0.),u.peace>0])
		if clock%SNAPSHOT_TICKS==0 and not states.is_empty():
			for id in actors:
				var data=realm.users[id].duplicate()
				var personal=realm.resource_state(id)
				for field in ["barnaba","clues","origins","regions","completed","orb_used","trust","errands","imprints","toll","herbal","echo_job","eggs","records","seal_quest","style_lore","orb_xp","orb_open","orb","passive","support","special","delivery","trained","pathway","dispatch","look","charges","species","knowledge","quality","materials","wanted","mastered","stock","stock_seq","bestiary","ranks","smith_seq","skills","kit","offer","locks","revision","bag","gear","qty","loot","quests","chapter","xp","gold","title","level","armor","power"]:
					personal[field]=data[field]
					data.erase(field)
				personal.commissions=realm.generator.nearby(data,actors[id].position,Realm.POS)
				for field in ["order_book","order_delta"]: data.erase(field)
				if private_cache.get(id)!=personal:
					private_cache[id]=personal.duplicate(true)
					pack_state.rpc_id(id,var_to_bytes(personal).compress(FileAccess.COMPRESSION_DEFLATE))
				for field in ["location","casting","brake_end","judgment_ready","judgment_end","critical_serial","swing_wind","path","attack","dash","guard","rest","stance","chain","roll"]: data.erase(field)
				var pos=actors[id].position
				data.obstructed=realm.obstructed_sites(id,pos,realm.routes)
				data.stations=realm.nearby_stations(pos,realm.routes)
				data.by_smith=realm.by_smith(pos)
				data.ledger=realm.near_record(realm.users[id],pos)
				data.cache_blocked=pos.distance_to(Realm.T.CACHE)<=2.1 and not realm.reachable(realm.routes,pos,Realm.T.CACHE)
				data.now=realm.now
				data.safe=realm.routes.safe(actors[id].position)
				snapshot.rpc_id(id,var_to_bytes([states,data,compact_mobs(realm.observed_mobs(id),pos)]).compress(FileAccess.COMPRESSION_DEFLATE))
			for event in realm.events:
				if actors.has(event[0]): report.rpc_id(event[0],event)
			realm.events.clear()
		return
	ambience.update(hud,delta)
	if Input.is_key_pressed(KEY_F10): exit_game()
	if departing: return
	if network.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var me := multiplayer.get_unique_id()
	if not hud.active or not visuals.has(me):
		return
	terrain.stream(visuals[me])
	view.follow(visuals[me].position)
	var move: Vector2 = view.direction()
	if testing and "--tunnel" in args:
		if stage==1 or stage==3: move=Vector2.UP
		if stage==2: move=Vector2.LEFT
	if testing and "--haunt" in args and stage==1: move=Vector2.UP
	if testing and "--winter" in args and stage==1: move=Vector2.DOWN
	if testing and "--bog-gate" in args:
		move=Vector2.DOWN if stage==1 else Vector2.UP if stage==2 else Vector2.ZERO
	if testing and probe_side: move=Vector2.RIGHT
	if testing and probe_back: move=Vector2.DOWN
	if testing and "--fall" in args and hud.stats.get("remains",{}).has(1000):
		var toward=hud.stats.remains[1000]-hud.hero
		if toward.length()>1.3: move=Vector2(toward.x,toward.z).normalized()
	var sprint := Input.is_key_pressed(KEY_SHIFT)
	var jump := Input.is_key_pressed(KEY_SPACE)
	if testing and (trial or "--wolf" in args) and "--danger" not in args:
		trial_join(visuals[me].position)
		return
	if "--journey" in args:
		journey(visuals[me].position)
		return
	if testing and not "--gallery" in args:
		if visuals.size()==2 or elapsed>0:
			elapsed += delta
			if not chatted:
				chat.rpc_id(1,"Witaj "+str(me))
				chatted=true
		move = Vector2.UP if elapsed>0 and elapsed<1.6 else Vector2.ZERO
		sprint = elapsed>.9
		jump = elapsed>.4 and elapsed<.55
		for id in visuals:
			var avatar = visuals[id]
			if first[id].z-avatar.position.z>3 and avatar.clip in ["Walk","Run","Sprint"]:
				walked[id] = true
			if avatar.position.y>.7:
				jumped[id] = true
		if elapsed>1.3 and not captured:
			captured = true
			var img := get_viewport().get_texture().get_image()
			img.save_png(ProjectSettings.globalize_path("res://../logs/"+str(me)+".png"))
		if elapsed>2.3 and walked.size()==2 and jumped.size()==2 and hud.lines.size()>=3:
			print("PASS ",me," ",walked," ",jumped)
			get_tree().quit()
	var control=hud.mode=="hud" and not hud.cursor
	intent.rpc_id(1,move if control else Vector2.ZERO,sprint and control,jump and control,control and (hud.raising or Input.is_action_pressed("courier_guard")),view.yaw+PI)

func connected():
	hud.online=true
	hud.show_page("home")
	if "--gallery" in args: gallery()
	elif testing: enter.rpc_id(1,str(multiplayer.get_unique_id()),"Kurier")

@rpc("any_peer","reliable")
func preview_removal(key:String,title:String):
	if not server or (testing and "--delete-test" not in args): return
	var id=multiplayer.get_remote_sender_id()
	var level=realm.characters.preview(id,realm.users,key,title)
	removal_preview.rpc_id(id,title,level)

@rpc("authority","reliable")
func removal_preview(title:String,level:int):
	hud.removal_preview(title,level)

@rpc("any_peer","reliable")
func confirm_removal(typed:String):
	if not server or (testing and "--delete-test" not in args): return
	var id=multiplayer.get_remote_sender_id()
	if typed.is_empty():
		realm.characters.pending.erase(id)
		return
	removal_result.rpc_id(id,realm.characters.remove(id,realm.users,typed))

@rpc("authority","reliable")
func removal_result(ok:bool):
	hud.removal_result(ok)

@rpc("any_peer","reliable")
func enter(key:String,title:String,look:int=0,automatic:bool=false):
	if not server or key.length()>64 or title.length()>14 or title.is_empty(): return
	var id=multiplayer.get_remote_sender_id()
	if actors.has(id): return
	realm.characters.pending.erase(id)
	if not testing:
		var config=ConfigFile.new()
		if config.load(realm.characters.registry())!=OK or not realm.characters.registered(config,key,title):
			report.rpc_id(id,[id,"Profil jest niedostępny. Odśwież wybór postaci."])
			return
	for u in realm.users.values():
		if u.path==realm.characters.hero_path(key):
			report.rpc_id(id,[id,"Ta postać już gra. Wybierz inną."])
			return
	if not realm.add(id,key,title):
		report.rpc_id(id,[id,"Nie można odczytać zapisu • zachowano oryginał"])
		return
	if realm.users[id].look<0: realm.users[id].look=clampi(look,0,16383)
	realm.set_auto(realm.users[id],automatic)
	join(id)

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and not server: exit_game()

func _exit_tree():
	if server and realm.persistent:
		for id in actors: realm.save_user(id)

func exit_game():
	logout(false)

func logout(to_menu=true):
	if departing: return
	returning_to_menu=to_menu
	departing=true
	if hud.active and network.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED:
		request_departure.rpc_id(1)
		await get_tree().create_timer(2.).timeout
	if departing: finish_departure()

@rpc("any_peer","reliable")
func request_departure():
	if not server: return
	var id=multiplayer.get_remote_sender_id()
	var saved=leave(id,true)
	departure_saved.rpc_id(id,saved)

@rpc("authority","reliable")
func departure_saved(saved:bool):
	if not departing: return
	if not saved:
		departing=false
		hud.notify("Nie zapisano postaci. Spróbuj wyjść ponownie.")
		return
	if testing and "--resume-test" in args: print("PASS confirmed logout")
	finish_departure()

func finish_departure():
	departing=false
	if multiplayer.server_disconnected.is_connected(offline): multiplayer.server_disconnected.disconnect(offline)
	network.close()
	if returning_to_menu: get_tree().call_deferred("reload_current_scene")
	else: get_tree().quit()

func send(op,a=0,b=0):
	if hud.active and op in ["pickup","talk"] and visuals.has(multiplayer.get_unique_id()):
		var actor=visuals[multiplayer.get_unique_id()]
		actor.gesture="Gather" if op=="pickup" else "Greet"
		actor.gesture_time=.8
	if hud.active: request.rpc_id(1,op,a,b,view.yaw+PI)

@rpc("any_peer","reliable")
func request(op:String,a:int,b:int,angle:float):
	var id=multiplayer.get_remote_sender_id()
	if not server or not actors.has(id): return
	if testing and "--barnaba" in args and op=="repair_trial":
		var player=realm.users[id]
		# Move between sites and simulate the last hit, leaving the quest logic intact.
		if player.barnaba==Realm.Barnaba.SEARCH and a in [1,2,3]:
			actors[id].position=Realm.Barnaba.POINTS[a]+Vector3(0,.15,1.4)
		elif player.barnaba==Realm.Barnaba.HUNT:
			var courier=realm.mobs.find_custom(func(m): return m.get("postman",false))
			if realm.mobs[courier].hp>0:
				realm.assists[courier][id]=realm.now
				realm.mobs[courier].hp=0
				realm.defeat(courier)
			actors[id].position=Realm.Barnaba.POINTS[0]+Vector3(0,.15,1.8)
		elif player.barnaba==Realm.Barnaba.REPAIR:
			for k in Realm.Barnaba.NEEDS: realm.give(player,k,Realm.Barnaba.NEEDS[k])
		elif player.barnaba==Realm.Barnaba.DONE:
			actors[id].position=Realm.POS[1]+Vector3(0,.15,1.8)
		return
	if testing and "--judgment" in args and op=="judgment_time" and a in [146,1]:
		var u=realm.users[id]
		u.judgment=float(a)
		u.cd[Realm.C.JUDGMENT_SLOT]=0.
		return
	if testing and "--combat-markers" in args and op=="marker_trial":
		realm.mobs[marker_trial_index()].recover=.05
		return
	if op=="auto_mode":
		realm.set_auto(realm.users[id],a==1)
		return
	if op=="stop_series":
		realm.stop_series(realm.users[id])
		return
	if not is_finite(angle): return
	if clock-last_action.get(id,-5)<3: return
	last_action[id]=clock
	if op=="skill": actors[id].facing=wrapf(angle,-PI,PI)
	realm.action(id,actors[id],op,a,b)

@rpc("any_peer","reliable")
func chat(msg:String):
	var id=multiplayer.get_remote_sender_id()
	if not server or not actors.has(id) or clock-last_chat.get(id,-90)<45: return
	last_chat[id]=clock
	for peer in actors: receive.rpc_id(peer,realm.users[id].title+": "+msg.strip_edges().left(120).replace("\n"," "))

@rpc("authority","reliable")
func receive(msg):
	hud.chat_time=9.
	while msg.length()>0:
		hud.lines.append(msg.left(37))
		msg=msg.substr(37)
		if hud.lines.size()>3: hud.lines.pop_front()
	print("CHAT ",hud.lines.back())

@rpc("authority","reliable")
func report(event):
	if event.size()==3 and event[1]=="region":
		hud.celebrate_region(event[2])
		return
	if event.size()==3 and event[1]=="item":
		hud.notify_item(event[2][0],event[2][1],event[2][2])
		return
	if event.size()==3 and event[1]=="bestiary":
		hud.notify(event[2],[],"",true)
		return
	if event.size()==3 and event[1]=="toll":
		hud.notify(event[2],[],"return")
		return
	if event.size()==3 and event[1]=="discovery":
		hud.notify("Odkryto źródło • "+Realm.C.D[event[2][0]][0],event[2])
		return
	if event.size()==2:
		if hud.mode=="connecting": hud.show_page("home")
		hud.notify(event[1])
	else:
		if hud.target<0: hud.target=event[2]
		hud.sound("hit",Realm.Book.KINDS[hud.mobs[event[2]].kind if event[2]<hud.mobs.size() else 1].pitch)
		if not is_instance_valid(beasts[event[2]]): return
		burst(beasts[event[2]].position+Vector3.UP,Color("ffd982") if event[4] else Color("fff5d5"))
		quest_markers.damage(beasts[event[2]],event[2],event[3],event[4])

func label3(parent,title,height):
	var tag=Label3D.new()
	parent.add_child(tag)
	tag.text=title
	tag.position.y=height
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size=36
	tag.visibility_range_end=16
	tag.modulate=Color("ffe5a7")
	return tag

const Signs=preload("res://scripts/npc_markers.gd")

func populate(region=0):
	villagers.resize(Realm.POS.size())
	for i in Realm.POS.size():
		if Realm.Hex.region(Realm.POS[i])!=region: continue
		var model=load("res://assets/"+Realm.NPC[i]+".glb").instantiate()
		terrain.chunks[region].add_child(model)
		model.position=Realm.POS[i]
		model.rotation.y=PI if i==5 else atan2(-model.position.x,4-model.position.z)
		model.set_meta("tag",label3(model,Realm.PEOPLE[i],2.42))
		Signs.setup(model)
		villagers[i]=model
		model.visible=false

# Keep the entire nameplate on one screen-space baseline. Only the anchor
# follows snapshots. Animation, recoil and damage numbers never move it.
class EnemyTag extends Marker3D:
	var title=""
	var text=""
	var modulate=Color.WHITE

class EnemyAnchor extends Node3D:
	var start: Vector3
	var goal: Vector3
	var phase=1.
	func move_to(point,snap):
		if snap or position.distance_squared_to(point)>4.:
			position=point
			phase=1.
			set_process(false)
		elif goal!=point:
			start=position
			phase=0.
			set_process(true)
		goal=point

	func _process(delta):
		phase=minf(1.,phase+delta*Engine.physics_ticks_per_second/SNAPSHOT_TICKS)
		position=start.lerp(goal,phase)
		if phase>=1.: set_process(false)

func creature(m,chunk):
	# Only the visual child lunges. All markers follow the server position.
	var anchor=EnemyAnchor.new()
	chunk.add_child(anchor)
	anchor.position=m.home
	var loads=Realm.Book.KINDS[m.kind].get("loads",[Realm.FOES[m.kind]])
	var model=load("res://assets/"+loads[m.get("load_id",0)]+".glb").instantiate()
	anchor.add_child(model)
	anchor.set_meta("model",model)
	model.scale*=Realm.Book.KINDS[m.kind].get("scale",1.)
	if m.kind==5:
		var lance=load("res://assets/RimeSilver.glb").instantiate()
		chunk.add_child(lance)
		lance.visible=false
		anchor.set_meta("ice",lance)
	if m.kind==2 or Realm.Book.family(m.kind)==Realm.Book.Attribute.GOBLIN:
		var rig=model.find_children("*","Skeleton3D",true,false)[0]
		var joint=BoneAttachment3D.new()
		rig.add_child(joint)
		joint.bone_name="ForeR"
		if m.get("postman",false): preload("res://scripts/wreck.gd").uniform(rig)
		var weapon=load(Realm.C.file(61 if m.has("miner") else 6 if m.kind==2 else 8,"glb")).instantiate()
		joint.add_child(weapon)
		weapon.position.y=.221
		weapon.rotation.x=.37
		weapon.scale*=.78
	var height=(2.24 if m.kind==Realm.UNICORN_KIND else 2.8)*model.scale.y
	var tag=EnemyTag.new()
	anchor.add_child(tag)
	tag.position.y=height
	tag.visible=false
	anchor.set_meta("tag",tag)
	var player=model.find_child("AnimationPlayer",true,false)
	anchor.set_meta("anim",player)
	for anim in ["Walk","Idle","Guard"]:
		if player.has_animation(anim): player.get_animation(anim).loop_mode=Animation.LOOP_LINEAR
	var area=Realm.Threat.new()
	chunk.add_child(area)
	anchor.set_meta("area",area)
	return anchor

func mine_effect(point):
	hud.sound("ore",randf_range(.9,1.12))
	burst(point+Vector3.UP*1.06+Realm.T.outward(point)*.18,Color("c9b8a1"))

var work_stamp=[]
func update_realm(s,mobs):
	var me=visuals.get(multiplayer.get_unique_id())
	if not me: return
	if hud.stats.get("lock",0.)<=0 and s.lock>0: hud.sound("slash")
	if hud.target>=0 and (mobs[hud.target].hp<=0 or mobs[hud.target].p.distance_to(me.position)>19): hud.target=-1
	if hud.stats.get("flash",0.)<=0 and s.flash>0:
		hud.sound("hit" if s.block else "growl")
		if s.block: burst(me.position+Vector3.UP,Color("69cfff"))
	if s.task and s.task.job!=0:
		var job=s.task.job
		var progress=(s.now-s.task.start)/s.task.duration
		var beat=floori(progress*3.+.5) if job!=4 else int(progress>.74)
		var stamp=[s.task.serial,beat]
		if beat>0 and stamp!=work_stamp and job in [1,4,5]:
			work_stamp=stamp
			hud.sound("splash" if job==4 else ("timber" if job==1 else "ore"),randf_range(.9,1.12))
			if job!=5:
				var pos=s.task.point+Vector3.UP*.18
				burst(pos,[Color("c9b8a1"),Color("e1a156"),Color.WHITE,Color.WHITE,Color("88dcea")][job])
	var summoned=hud.stats.get("barnaba",-1)==Realm.Barnaba.UNSEEN and s.barnaba==Realm.Barnaba.INTRO
	hud.stats=s
	hud.effect_rows=hud.Effects.rows_for(s)
	terrain.refresh_sites(s.spent)
	hud.mobs=mobs
	hud.hero=me.position
	if terrain.chunks.has(4):
		var wreck=terrain.chunks[4].wreck
		if is_instance_valid(wreck): wreck.sync(s.barnaba)
	if summoned and hud.mode=="hud": hud.open_barnaba()
	quest_markers.begin_snapshot(hud,terrain)
	hud.remember()
	hud.yaw=view.yaw
	hud.npc=-1
	var t=Time.get_ticks_msec()*.001
	var nearest=2.85
	var village=terrain.chunks.has(0) and not terrain.asleep.has(0)
	if village:
		terrain.chunks[0].gate_open=(mobs[10].hp<=0 and mobs[11].hp<=0) or (me.position.z<Realm.Hex.SEAL_Z and absf(me.position.x)<2.5 and me.position.z> -61)
	if village and not is_instance_valid(villagers[0]): populate()
	var snow=terrain.chunks.has(1) and not terrain.asleep.has(1)
	if snow and not is_instance_valid(villagers[5]): populate(1)
	for i in Realm.POS.size():
		if not (snow if i==5 else village): continue
		var n=villagers[i]
		n.visible=true
		var distance=Realm.POS[i].distance_to(me.position)
		var close=distance<Signs.NAME_RANGE
		if distance<nearest:
			hud.npc=i
			nearest=distance
		n.position.y=Realm.POS[i].y+.018*sin(t*2+i)
		if i!=5: n.find_child("ArmR",true,false).rotation.x=(1.1+.3*sin(t*6)) if close else .08*sin(t*2)
		n.get_meta("tag").text=Realm.PEOPLE[i].split(" •")[0] if close else ""
		if close: quest_markers.labels.append(n.get_meta("tag"))
		update_signs(i,distance,t)
		if i==3 and s.practice>0:
			n.find_child("ArmR",true,false).rotation.x=-1.9 if s.practice>.47 else -.35
	if hud.mode=="gems" and hud.npc!=5: hud.show_page("hud")
	if hud.mode=="storage" and not Realm.T.at_depot(hud.hero): hud.show_page("hud")
	if hud.mode in ["forge","upgrade"] and not hud.smith_near(hud.mode): hud.show_page("hud")
	if hud.mode in ["talk","shop","sale"] and hud.npc<0: hud.show_page("hud")
	for i in mobs.size():
		var m=mobs[i]
		var region=Realm.Hex.region(m.home)
		if not terrain.chunks.has(region) or terrain.asleep.has(region): continue
		if not is_instance_valid(beasts[i]): beasts[i]=creature(m,terrain.chunks[region])
		var n=beasts[i]
		if not m.hp and n.get_meta("alive",true): burst(n.position+Vector3.UP,Color("91e2c9"))
		var ground=Vector3(m.p.x,terrain.elevation(m.p.x,m.p.z),m.p.z)
		n.move_to(ground,not n.get_meta("alive",false) or not m.hp)
		n.set_meta("alive",m.hp>0)
		n.visible=m.hp>0 or m.fade>0 or s.remains.has(1000+i)
		var model=n.get_meta("model")
		model.rotation.y=m.yaw
		model.position=Vector3.ZERO
		if m.hp==0 and m.kind not in Realm.C.SKIN: model.position.y-=.49*(1.-m.fade)
		if m.kind==5:
			var lance=n.get_meta("ice")
			lance.visible=m.hp>0 and m.move_id==16 and (m.wind>0 or m.recover>.48)
			if lance.visible:
				var spec=Realm.Threat.MOVES[16]
				var charge=clampf(1.-(m.wind-spec[2])/spec[1],0.,1.)
				var length=lerpf(.18,1.05,charge)
				var reach=lerpf(.74,spec[4]-length,clampf(1.-m.wind/spec[2],0.,1.))
				var direction=Vector3(sin(m.yaw),0,cos(m.yaw))
				lance.position=n.position+direction*reach
				lance.position.y=terrain.elevation(lance.position.x,lance.position.z)+1.15
				lance.rotation=Vector3(PI*.5,m.yaw,0)
				lance.scale=Vector3(.68,.68,2.)*length
			if m.recover>0 and n.get_meta("impact",-1)!=m.serial:
				n.set_meta("impact",m.serial)
				burst(lance.position if m.move_id==16 else n.position+Vector3.UP*.49,Color("98efff"))
		if m.move_id==Realm.Threat.SHATTER and m.recover>0 and n.get_meta("shatter",-1)!=m.serial:
			n.set_meta("shatter",m.serial)
			if me.position.distance_to(m.p)<13.:
				burst(m.p+Vector3(sin(m.yaw),.18,cos(m.yaw)),Color("eda767"))
				hud.sound("ore",.73)
		n.get_meta("area").show_attack(m,terrain)
		if m.move_id>=0 and m.hp>0 and (m.wind>0 or m.recover>0):
			var move=Realm.Threat.MOVES[m.move_id]
			if m.wind>0 and n.get_meta("warning",-1)!=m.serial:
				n.set_meta("warning",m.serial)
				if me.position.distance_to(m.p)<8.:
					hud.sound("ore" if m.move_id==Realm.Threat.SHATTER else Realm.Book.KINDS[m.kind].sound,[1.,1.24,.71][Realm.Threat.IMPACT[m.move_id]])
			var release=clampf(1.-m.wind/move[2],0.,1.)
			var extension=release if m.wind>0 else m.recover/move[3]
			var travel=Realm.Threat.TRAVEL.get(m.move_id,0.)
			model.position+=Vector3(sin(m.yaw),0,cos(m.yaw))*travel*smoothstep(0.,1.,extension)
			if m.move_id==1 and m.wind>0: model.position.y+=.37*sin(PI*release)
		var tag=n.get_meta("tag")
		var selected=i==hud.target
		tag.visible=m.hp>0 and (selected or me.position.distance_to(m.p)<8.)
		if tag.visible:
			var ray=PhysicsRayQueryParameters3D.create(view.camera.global_position,tag.global_position,1)
			tag.visible=get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
		if tag.visible:
			tag.title="%s  •  Poz. %d"%[UI.enemy_name(m),Realm.LEVEL[m.kind]]
			tag.modulate=UI.level_color(Realm.LEVEL[m.kind]-s.level,Color("ffe5a7"))
		quest_markers.enemy(hud,m,n,i)
		var player=n.get_meta("anim")
		var action="Strike" if m.get("working",false) else "Walk" if m.walk else "Idle"
		if m.guard or m.has("raising"): action="Guard"
		if m.hit>0 and not m.has("raising"): action="Hurt"
		if m.hp<=0: action="Fall"
		if m.get("working",false) and action=="Strike":
			var contact=player.current_animation_position>.72*player.current_animation_length if player.is_playing() else false
			if contact and not n.get_meta("chipped",false) and me.position.distance_to(m.p)<11.:
				burst(m.p+Vector3(sin(m.yaw),.54,cos(m.yaw)),Color("aa947c"))
				hud.sound("ore",.8+.04*(i%4))
			n.set_meta("chipped",contact)
		var was=n.get_meta("clip","")
		if m.hp==0 and m.kind in Realm.C.SKIN:
			if was!="Fall":
				n.set_meta("clip","Fall")
				player.play("Fall",.08)
			player.speed_scale=0.
			player.seek(minf(1.,(1.-m.fade)*1.24)*player.current_animation_length,true)
		elif m.move_id>=0 and m.hp>0 and (m.wind>0 or m.recover>0):
			var move=Realm.Threat.MOVES[m.move_id]
			action=Realm.Threat.clip(Realm.Book.identify(m),m.move_id)
			var attack_key=Vector2i(m.serial,m.get("phase",0))
			var changed=n.get_meta("attack_key",Vector2i(-1,-1))!=attack_key
			if was!=action or changed:
				n.set_meta("attack_key",attack_key)
				n.set_meta("clip",action)
				player.play(action,.055)
			var frame=1.-.25*m.recover/move[3]
			if m.wind>move[2]: frame=.5*(1.-(m.wind-move[2])/move[1])
			elif m.wind>0: frame=.75-.25*m.wind/move[2]
			var speed=.25/move[3]
			if m.wind>0: speed=.5/move[1] if m.wind>move[2] else .25/move[2]
			player.speed_scale=speed
			if was!=action or changed or absf(player.current_animation_position-frame*player.current_animation_length)>.045:
				player.seek(frame*player.current_animation_length,true)
		elif was!=action or (m.get("working",false) and not player.is_playing()):
			player.speed_scale=1.
			n.set_meta("clip",action)
			player.play(action,.48 if m.has("raising") else .065,(.55+.06*(i%4)) if m.get("working",false) else {"Hurt":5.,"Fall":1.35}.get(action,1.))
	var piles={}
	for d in s.loot:
		var point=d[0]
		if not piles.has(point): piles[point]=[0,d[1]]
		piles[point][0]+=d[2]
		if Realm.C.D[d[1]][3]>Realm.C.D[piles[point][1]][3]: piles[point][1]=d[1]
	while drops.size()>piles.size(): drops.pop_back().queue_free()
	var index=0
	for point in piles:
		if index>=drops.size():
			var pouch=load(Realm.C.file(0,"glb")).instantiate()
			add_child(pouch)
			pouch.scale*=.56
			pouch.set_meta("nameplate",label3(pouch,"",1.24))
			drops.append(pouch)
		drops[index].position=point+Vector3.UP*(.1+.05*sin(t*3))
		if point.z>45 and Realm.Hex.region(point)==1: drops[index].position.y+=terrain.elevation(point.x,point.z)
		var label=drops[index].get_meta("nameplate")
		label.text=("Zbiory" if point==Realm.C.PATCH else "Łup")+Realm.C.quantity(piles[point][0])
		label.modulate=hud.color(piles[point][1])
		index+=1
	quest_markers.loot(hud,drops,piles)
	if hud.mode=="loot" and not hud.nearby(): hud.show_page("hud")
	if me.goal[2]>1 and not me.goal[3] and clock-last_step>17:
		last_step=clock
		var road=absf(me.position.x-.63*sin(me.position.z*.38))<1.6 or me.position.length()<5.4
		hud.sound("snowstep" if me.position.z>50 and Realm.Hex.region(me.position)==1 else "foot",(1.12 if road else .8)*randf_range(.96,1.04))

func update_signs(i,distance,t):
	var marks=[]
	var order={}
	if hud.mode=="hud" and distance<Signs.READY_RANGE:
		for mark in hud.npc_marks(i):
			if mark[1] or distance<Signs.OFFER_RANGE: marks.append([UI.TASK_COLORS[mark[0]],mark[1]])
		order=hud.stats.commissions.get(i,{})
	Signs.display(villagers[i],distance,Realm.POS[i].y,marks,order,Realm.Orders.COLORS,quest_markers.labels,t)

func cycle():
	var found=[]
	for i in hud.mobs.size():
		if hud.mobs[i].hp>0 and hud.mobs[i].p.distance_to(hud.hero)<17: found.append(i)
	hud.target=found[(found.find(hud.target)+1)%found.size()] if found else -1

func check_item_panels():
	var c=Realm.C
	hud.show_page("bag")
	var labels=hud.category_buttons.map(func(b): return b.tooltip_text)
	assert(labels==c.CATEGORIES.map(func(row): return row[0]))
	await pointer_press(hud.category_buttons[c.Category.GATHERING])
	assert(hud.bag_view.filter(func(i): return i>=0).size()==c.GATHER_TIERS.size())
	for i in hud.bag_view: assert(i<0 or c.GATHER_TIERS.has(hud.stats.bag[i]))
	await photo("stack_bag")
	if "--categories" not in args:
		var slot=hud.stats.bag.find(44)
		hud.list_bar.value=hud.bag_view.find(slot)/6
		await get_tree().process_frame
		assert(hud.slot(slot).x>0)
		await photo("stack_wood")
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.shift_pressed=true
		click.pressed=true
		click.position=hud.slot(slot)+Vector2.ONE*30
		hud._input(click)
		await get_tree().create_timer(.45).timeout
		assert(hud.stats.qty[slot]==100 and hud.stats.bag.count(44)==2)
		click.shift_pressed=false
		click.position=hud.slot(hud.stats.bag.rfind(44))+Vector2.ONE*30
		hud._input(click)
		click.pressed=false
		click.position=hud.slot(slot)+Vector2.ONE*30
		hud._input(click)
		await get_tree().create_timer(.45).timeout
		assert(hud.stats.qty[slot]==200 and hud.stats.bag.count(44)==1)
	await pointer_press(hud.category_buttons[c.Category.UNKNOWN])
	assert(not hud.bag_view)
	await pointer_press(hud.category_buttons[c.Category.MATERIALS])
	assert(hud.stats.bag.find(c.SILVER_FUR) in hud.bag_view)
	hud.show_page("storage")
	var depot=hud.storage
	assert(labels==hud.category_buttons.map(func(b): return b.tooltip_text))
	for group in [c.Category.UNKNOWN,c.Category.MATERIALS,c.Category.GATHERING]:
		await pointer_press(hud.category_buttons[group])
		assert(hud.category==group and depot.lists[0]==depot.lists[1] and (group==c.Category.UNKNOWN or not depot.lists[0].is_empty()),str(depot.lists))
		for item in depot.lists[1]: assert(c.category(item)==group)
	assert(depot.bars[1].visible and depot.bars[0].visible)
	var wheel=InputEventMouseButton.new()
	wheel.position=hud.get_global_transform_with_canvas()*(depot.clips[1].position+Vector2(45,70))
	wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed=true
	wheel.factor=1.
	depot._input(wheel)
	await get_tree().create_timer(.2).timeout
	assert(depot.offsets[1]>0 and depot.offsets[0]==0)
	depot.bars[1].value=depot.bars[1].max_value-depot.bars[1].page
	assert(depot.offsets[1]>0 and depot.offsets[0]==0)
	var saved_offset=depot.offsets[1]
	var clay=depot.visible_rows[1].back()[0]
	depot.pick(1,depot.visible_rows[1].size()-1)
	depot.submit()
	await get_tree().create_timer(.45).timeout
	assert(hud.stats.stock[clay]==198 and depot.offsets[1]==saved_offset)
	depot.bars[1].value=0
	assert(depot.visible_rows[1].filter(func(row): return row[0]==44)==[[44,200],[44,200],[44,1]],str(depot.visible_rows[1]))
	await photo("stack_depot")
	if "--categories" in args:
		print("PASS gathering category and silver fur in both inventory panels")
		return
	depot.pick(1,depot.visible_rows[1].find([44,200]))
	depot.amount.text="201"
	depot.update_amount()
	depot.submit()
	await get_tree().create_timer(.45).timeout
	assert(hud.stats.stock[44]==200 and hud.stats.bag.count(44)==3)
	await check_profession_key()
	print("PASS shared filters, split and merge over ENet, 401 stock, 201 withdrawal, bag and professions")

func press_panel_key(code):
	for pressed in [true,false]:
		var event=InputEventKey.new()
		event.keycode=code
		event.pressed=pressed
		get_viewport().push_input(event,true)
		await get_tree().process_frame

func check_profession_key():
	await press_panel_key(KEY_P)
	assert(hud.mode=="trades" and hud.has_node("ProfessionList"))
	var list=hud.get_node("ProfessionList")
	assert(list.get_child(0).get_child_count()==Realm.T.JOBS.size())
	assert(list.find_children("*","Button",true,false).is_empty())
	var trained=Realm.T.JOBS.size()-hud.stats.skills.count(-1)
	assert(list.find_children("*","ProgressBar",true,false).size()==trained)
	assert(not hud.recipe_ids and not hud.trade_actions and not hud.track_buttons and not hud.tree_link)
	for node in hud.get_children():
		if node is Button: assert(node.text=="×")

func photo(key):
	await get_tree().create_timer(.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/"+key+".png"))

func type_confirmation(value):
	await get_tree().process_frame
	assert(hud.field.has_focus())
	for letter in value:
		var event=InputEventKey.new()
		event.pressed=true
		event.unicode=letter.unicode_at(0)
		get_viewport().push_input(event,true)
	await get_tree().process_frame
	assert(hud.field.text==value)

func check_combat_markers():
	var index=marker_trial_index()
	view.pitch=-.27
	view.yaw=.37
	hud.play()
	while not hud.active or not is_instance_valid(beasts[index]): await get_tree().process_frame
	hud.toggle_tracking(["forge",14 if index==0 else 15,1])
	var node=beasts[index]
	var key=node.get_instance_id()
	var ingredient=20 if index==0 else 24
	while not quest_markers.shown.has(key) or not quest_markers.active[key].tiles.has(ingredient):
		await RenderingServer.frame_post_draw
	await photo("wolf_full" if index==0 else "skeleton_full")
	var full=quest_markers.health_bars[index]
	var maximum=hud.mobs[index].max
	assert(full.fill==full.box.size.x and full.text=="%d/%d"%[maximum,maximum])
	assert(maximum==Realm.monster_hp(hud.mobs[index])+Realm.level_hp_bonus(Realm.BASE_HP[hud.mobs[index].kind],Realm.LEVEL[hud.mobs[index].kind],hud.stats.level))
	send("marker_trial")
	var phases={}
	var issues={}
	while true:
		await RenderingServer.frame_post_draw
		var m=hud.mobs[index]
		if m.serial==0: continue
		if m.serial>2 or (m.serial==2 and m.recover>0 and m.recover<.12): break
		var phase=str(m.serial)+("_prepare" if m.wind>.3 else "_strike" if m.wind>0 else "_recover")
		var tag=node.get_meta("tag")
		var bar=quest_markers.health_bars.get(index,{})
		if not phases.has(phase):
			phases[phase]=true
			var prefix="wolf_" if index==0 else "skeleton_"
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/"+prefix+phase+".png"))
		if not tag.visible or not UI.enemy_name(m) in tag.text or not "Poz." in tag.text: issues.name=true
		if not bar or bar.box.size!=full.box.size or bar.text!="%d/%d"%[m.hp,maximum] or not is_equal_approx(bar.fill,full.fill*m.hp/maximum): issues.hp=true
		var height=2.8*(.79 if index==0 else 1.)
		if not tag.global_position.is_equal_approx(m.p+Vector3.UP*height): issues.anchor=true
		if not quest_markers.shown.has(key) or not quest_markers.active[key].tiles.has(-1) or not quest_markers.active[key].tiles.has(ingredient):
			issues.tiles=true
		if node.get_meta("area").visible: issues.area=true
		if m.serial==2 and (hud.target!=index or not tag.text.begins_with("◆")): issues.target=true
		if m.serial==1 and m.recover>0: hud.target=index
	if phases.size()!=6 or issues:
		print("Marker phases ",phases," issues ",issues)
		return false
	return true

func check_resume():
	var token="position-trial"
	var path=realm.characters.hero_path(token)
	var expected_path=realm.characters.folder+"expected.json"
	hud.profiles[hud.selected]=token
	hud.play()
	while not hud.active: await get_tree().process_frame
	var actor=visuals[multiplayer.get_unique_id()]
	await get_tree().create_timer(.6).timeout
	if "--first-trip" in args:
		probe_side=true
		await get_tree().create_timer(.36).timeout
		probe_side=false
		await get_tree().create_timer(Realm.AUTOSAVE_SECONDS+.3).timeout
		var saved=JSON.parse_string(FileAccess.get_file_as_string(path))
		assert(saved.location.x>19.5 and absf(saved.location.x-actor.goal[0].x)<.05)
		assert(saved.location.region==0 and is_equal_approx(float(saved.location.heading),PI/2))
		print("PASS automatic position save")
	else:
		var expected=JSON.parse_string(FileAccess.get_file_as_string(expected_path))
		var point=Vector3(expected[0],expected[1],expected[2])
		assert(actor.goal[0].distance_to(point)<.12 and absf(angle_difference(actor.goal[1],expected[3]))<.01)
		print("PASS restored position and direction")
		if "--reconnect" in args:
			exit_game()
			return
	if "--first-trip" in args: probe_back=true
	else: probe_side=true
	await get_tree().create_timer(.32).timeout
	probe_back=false
	probe_side=false
	await get_tree().create_timer(.4).timeout
	var p=actor.goal[0]
	var file=FileAccess.open(expected_path,FileAccess.WRITE)
	file.store_string(JSON.stringify([p.x,p.y,p.z,actor.goal[1]]))
	file.close()
	if "--first-trip" in args: exit_game()
	else:
		print("PASS dropped connection without logout")
		network.close()
		get_tree().quit()

func check_snow_marker():
	view.pitch=-.22
	view.zoom=5.
	hud.play()
	while not hud.active or not quest_markers.health_bars.has(16): await RenderingServer.frame_post_draw
	var anchor=beasts[16]
	var tag=anchor.get_meta("tag")
	var offset=tag.position
	await get_tree().create_timer(.7).timeout
	send("skill")
	var stages={}
	var last_x=anchor.position.x
	while true:
		await RenderingServer.frame_post_draw
		var m=hud.mobs[16]
		if m.hp==m.max: continue
		if m.serial and not m.wind: break
		assert(tag.visible and tag.position==offset and hud.target==16)
		assert(anchor.position.x>=last_x-.001 and anchor.position.x<=m.p.x+.001)
		last_x=anchor.position.x
		var point=hud.get_global_transform_with_canvas().affine_inverse()*view.camera.unproject_position(tag.global_position)
		var bar=quest_markers.health_bars[16]
		assert(bar.box.position==point.round()+Vector2(-56,12))
		assert(quest_markers.shown.has(anchor.get_instance_id()))
		var phase="hit" if m.hit>0 else "attack" if m.wind>0 else "move"
		if not stages.has(phase):
			stages[phase]=true
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/snow_marker_"+phase+".png"))
		view.yaw=.23*sin(float(clock)*.043)
	assert(stages.size()==3,str(stages))
	print("PASS snowman hit, movement, camera rotation, attack, HP and task marker")
	get_tree().quit()

func gallery():
	if testing and "--barnaba" in args:
		hud.play()
		while not hud.active or not terrain.chunks.has(4): await get_tree().process_frame
		var wreck=terrain.chunks[4].wreck
		assert(Realm.Barnaba.near(hud.stats,hud.hero)==0)
		await press_panel_key(KEY_4)
		assert(not hud.stats.judgment and not hud.stats.cd[Realm.C.JUDGMENT_SLOT])
		await photo("wreck")
		await press_panel_key(KEY_E)
		while hud.mode!="barnaba": await get_tree().process_frame
		while wreck.opacity<.85: await get_tree().process_frame
		assert(wreck.ghost)
		await photo("barnaba")
		for line in Realm.Barnaba.MEETING: await pointer_press(hud.wreck_reply)
		while hud.stats.barnaba!=Realm.Barnaba.SEARCH: await get_tree().process_frame
		hud.show_page("quests")
		hud.choose_journal(2)
		await photo("barnaba_journal")
		hud.show_page("hud")
		for site in [1,2,3]:
			send("repair_trial",site)
			while Realm.Barnaba.near(hud.stats,hud.hero)!=site: await get_tree().process_frame
			await get_tree().create_timer(.2).timeout
			await press_panel_key(KEY_E)
			while not hud.stats.clues & (1<<site): await get_tree().process_frame
		assert(hud.stats.barnaba==Realm.Barnaba.HUNT)
		send("repair_trial")
		while Realm.C.PARCEL not in hud.stats.bag or Realm.Barnaba.near(hud.stats,hud.hero)!=0: await get_tree().process_frame
		await get_tree().create_timer(.2).timeout
		await press_panel_key(KEY_E)
		for line in Realm.Barnaba.DELIVERY: await pointer_press(hud.wreck_reply)
		while hud.stats.barnaba!=Realm.Barnaba.REPAIR: await get_tree().process_frame
		assert(Realm.C.PARCEL not in hud.stats.bag)
		send("repair_trial")
		while not Realm.Barnaba.ready(hud.stats): await get_tree().process_frame
		await get_tree().create_timer(.2).timeout
		await press_panel_key(KEY_E)
		await pointer_press(hud.wreck_reply)
		await photo("barnaba_repair")
		assert(wreck.repair_model)
		for j in 2: await pointer_press(hud.wreck_reply)
		while hud.stats.barnaba!=Realm.Barnaba.DONE or is_instance_valid(wreck.ghost): await get_tree().process_frame
		assert(Realm.C.COURIER in hud.stats.bag)
		send("repair_trial")
		while hud.npc!=1: await get_tree().process_frame
		hud.show_page("forge")
		assert(Realm.C.COURIER in hud.shown_items)
		await photo("barnaba_forge")
		print("PASS Barnaba • E at the bag and all sites, parcel hand-in, journal, coin, repair, fade and forge")
		get_tree().quit()
		return
	if testing and "--snow-marker" in args:
		await check_snow_marker()
		return
	if testing and "--winter-logging" in args:
		hud.play()
		view.pitch=-.12
		view.yaw=.64
		while not hud.active or not terrain.chunks.has(1) or terrain.building.has(1): await get_tree().process_frame
		await photo("winter_logging")
		var n=hud.closest_source()
		assert(n>=0 and hud.source_list[n][2]==Realm.T.WINTER_PINE)
		send("gather",n)
		if "--cut" in args:
			var tree=terrain.chunks[1].fellable[n].tree
			var xp=hud.stats.skills[1]
			while not hud.stats.task: await get_tree().process_frame
			await photo("winter_felling")
			while n not in hud.stats.spent or tree.visible: await get_tree().process_frame
			assert(hud.stats.skills[1]==xp+Realm.T.WINTER_PINE.xp and hud.count_item(44)>=Realm.T.WINTER_PINE.amount)
			await photo("winter_stump")
			print("PASS winter pine felling, stump, logs and XP on client")
		else:
			await photo("winter_requirement")
			assert(not hud.stats.task)
			print("PASS winter pine interaction and locked gathering")
		get_tree().quit()
		return
	if testing and "--equipment-journal" in args:
		hud.play()
		while not hud.active: await get_tree().process_frame
		hud.show_page("quests")
		assert(hud.journal_tab==1)
		await photo("journal_priority")
		hud.choose_journal(0)
		assert(hud.journal_tab==0)
		hud.show_page("bag")
		hud.warp_mouse(hud.slot(hud.stats.bag.find(3))+Vector2(30,30))
		await photo("equipment_tier")
		hud.filter_bag(5)
		await photo("tool_tiers")
		print("PASS development first, manual journal navigation and equipment cards")
		get_tree().quit()
		return
	if testing and "--resume-test" in args:
		await check_resume()
		return
	if testing and "--status-ui" in args:
		hud.play()
		while not hud.active: await get_tree().process_frame
		var rows=hud.effect_rows
		assert(rows[0].size()==3 and rows[0][2].stacks==3)
		assert(rows[1].size()==3 and rows[1][0].title=="Krwawienie" and rows[1][0].stacks==0)
		var key=InputEventKey.new()
		key.pressed=true
		key.keycode=KEY_ALT
		hud._input(key)
		hud.warp_mouse(hud.BADGE_START+Vector2(18,hud.BADGE_ROW+18))
		await photo("status_rows")
		assert(hud.card.is_valid() and hud.effect_rows[1][0].time<rows[1][0].time)
		while hud.stats.has("bleed"): await get_tree().process_frame
		assert(not hud.effect_rows[1] and hud.effect_rows[0])
		print("PASS two lanes, stacks, bleed tooltip, countdown and expiry over ENet")
		get_tree().quit()
		return
	if testing and "--station-ui" in args:
		hud.play()
		while not hud.active: await get_tree().process_frame
		await get_tree().create_timer(.4).timeout
		await check_profession_key()
		await photo("professions_forest")
		await press_panel_key(KEY_P)
		assert(hud.mode=="hud")
		hud.trigger("trades")
		assert(hud.has_node("ProfessionList"))
		hud.open_station("bench")
		hud.focus_production(3,1)
		assert(hud.mode=="trades")
		send("process",3,1)
		await get_tree().create_timer(1.75).timeout
		assert(not hud.stats.task and hud.count_item(52)==0 and hud.count_item(44)==4)
		while not hud.at_station("bench"): await get_tree().process_frame
		await press_panel_key(KEY_P)
		await press_panel_key(KEY_E)
		assert(hud.mode=="station" and hud.station_key=="bench")
		assert(hud.recipe_ids.all(func(id): return Realm.T.station(id)=="bench"))
		await pointer_press(hud.track_buttons[hud.recipe_ids.find(3)])
		await check_profession_key()
		await press_panel_key(KEY_P)
		await press_panel_key(KEY_E)
		assert(hud.mode=="station")
		while hud.at_station("bench"): await get_tree().process_frame
		await get_tree().process_frame
		assert(hud.mode=="hud" and ["work",3,1] in hud.tracked_entries())
		await check_profession_key()
		await press_panel_key(KEY_P)
		while not hud.at_smelter(): await get_tree().process_frame
		await press_panel_key(KEY_E)
		assert(hud.mode=="station" and 0 in hud.recipe_ids and hud.recipe_ids.all(func(id): return Realm.T.station(id)=="smelter"))
		await check_profession_key()
		print("PASS P and icon in forest, P at bench and smelter, no recipes, remote rejection, station closed on departure")
		get_tree().quit()
		return
	if testing and "--bog-gate" in args:
		hud.play()
		while not hud.active: await get_tree().process_frame
		view.yaw=PI
		await photo("bog_gate")
		stage=1
		while hud.hero.z<27.: await get_tree().physics_frame
		await photo("bog_bank")
		while hud.hero.z<36.: await get_tree().physics_frame
		assert(Realm.Hex.region(hud.hero)==Realm.Hex.BOG and hud.hero.y>-.4)
		stage=2
		while hud.hero.z>24.: await get_tree().physics_frame
		assert(Realm.Hex.region(hud.hero)==0 and hud.hero.y>-.4)
		print("PASS walk from valley through marsh gate and back")
		get_tree().quit()
		return
	if testing and "--bog" in args:
		hud.play()
		var index=realm.squads.landing.members.front()
		while not hud.active or not is_instance_valid(beasts[index]): await get_tree().process_frame
		view.yaw=0.
		view.pitch=-.41
		await photo("bog")
		var chunk=terrain.chunks[Realm.Hex.BOG]
		var beds=chunk.sites_by_item[Realm.C.YOUNG_CAP]
		var sprout=chunk.sources[beds.front()][0]
		assert(quest_markers.active[sprout.get_instance_id()].tiles.has(Realm.C.YOUNG_CAP))
		assert(quest_markers.shown.has(sprout.get_instance_id()))
		assert(chunk.sites_by_item[Realm.C.MUSHROOM].size()==Realm.T.CAP_BEDS.size())
		view.yaw=2.38
		await photo("bog_trail")
		hud.trigger("knowledge")
		assert(hud.mode==UI.CATALOGUE and hud.book_ids==[1,Realm.Book.PORTER])
		var family=Realm.Book.Attribute.GOBLIN
		assert(hud.family_buttons.keys()==[family] and not hud.book_entries.has(Realm.Book.MINING_GOBLIN))
		await pointer_press(hud.family_buttons[family])
		assert(hud.book_entries.is_empty())
		await pointer_press(hud.family_buttons[family])
		await pointer_press(hud.book_entries[Realm.Book.PORTER])
		assert(hud.book_index==Realm.Book.PORTER)
		await photo("bog_entry")
		hud.show_page("bestiary")
		await photo("bog_locks")
		hud.select_attribute_page(1)
		await photo("bog_trait")
		hud.select_entry(Realm.Book.Attribute.PACK,"style")
		assert(hud.style_items.is_empty())
		await photo("bog_style")
		hud.show_page("map")
		await photo("bog_map")
		print("PASS marsh stream, porter, catalogue, trait and map")
		get_tree().quit()
		return
	if testing and "--pack" in args:
		hud.play()
		var ids=realm.squads.frost_patrol.members
		var first=ids.front()
		while not hud.active or not is_instance_valid(beasts[first]): await get_tree().process_frame
		view.yaw=.28
		view.pitch=-.48
		hud.target=first
		while hud.mobs[first].wind<=0: await get_tree().process_frame
		assert(hud.mobs[first].move_id==Realm.Threat.DEEP_BITE and hud.mobs[first].zone)
		assert(ids.all(func(i): return hud.mobs[i].max==192))
		await photo("pack_attack")
		assert(beasts[first].get_meta("anim").current_animation=="DeepBite")
		var key=InputEventKey.new()
		key.pressed=true
		key.keycode=KEY_B
		hud._input(key)
		assert(hud.mode=="bestiary" and hud.knowledge_buttons.keys()==["family","style"])
		await pointer_press(hud.knowledge_buttons.style)
		assert(hud.book_ids==[Realm.Book.Attribute.BITE,Realm.Book.Attribute.PACK])
		await photo("pack_bite")
		await pointer_press(hud.book_entries[Realm.Book.Attribute.PACK])
		await photo("pack_style")
		hud.trigger("knowledge")
		assert(hud.mode==UI.CATALOGUE and hud.book_ids==[Realm.Book.SNOW_WOLF])
		await photo("pack_catalogue")
		await pointer_press(hud.knowledge_buttons.materials)
		assert(hud.mode=="materials")
		await pointer_press(hud.knowledge_buttons.catalogue)
		assert(hud.book_index==Realm.Book.SNOW_WOLF)
		print("PASS three snow wolves, synchronized HP and bite, separate B panel, both styles, monster catalogue and materials")
		get_tree().quit()
		return
	if testing and "--knowledge" in args:
		hud.play()
		while not hud.active: await get_tree().process_frame
		var book=hud.material_book
		var key=InputEventKey.new()
		key.pressed=true
		key.keycode=KEY_N
		hud._input(key)
		assert(hud.mode=="materials" and hud.knowledge_buttons.size()==UI.BOOK_TABS.size())
		assert(not book.headers.has("group:Ryby"))
		assert(book.tree[Realm.C.Category.GATHERING]["Drewno"]==[44,Realm.C.RESIN_WOOD])
		await pointer_press(book.tiles[44])
		assert(book.sources.keys()==["Zbieralnictwo"])
		assert(book.sources["Zbieralnictwo"].all(func(s): return "Kraina: " in s and "poz." not in s))
		await pointer_press(book.track_button)
		await get_tree().create_timer(.35).timeout
		assert(hud.stats.wanted==[44])
		await photo("knowledge_wood")
		await pointer_press(book.headers["group:Drewno"])
		assert(not book.tiles.has(44))
		await pointer_press(book.headers["group:Drewno"])
		await pointer_press(book.tiles[43])
		assert(book.sources.size()==2)
		await photo("knowledge_ore")
		await pointer_press(book.headers["source:Zbieralnictwo"])
		assert(book.folded.has("source:Zbieralnictwo"))
		hud.leaves.materials.scroll_vertical=130
		var offset=hud.leaves.materials.scroll_vertical
		assert(offset>0)
		await pointer_press(hud.knowledge_buttons.catalogue)
		assert(hud.mode==UI.CATALOGUE and hud.book_ids==[0,4])
		hud.trigger("bestiary")
		await pointer_press(hud.book_entries[Realm.Book.Attribute.BEAR])
		assert(hud.mode=="bestiary" and hud.book_index==Realm.Book.Attribute.BEAR)
		await photo("knowledge_bear")
		hud._input(key)
		await get_tree().create_timer(.25).timeout
		assert(book.item==43 and hud.leaves.materials.scroll_vertical==offset)
		hud.show_page("hud")
		var nav=hud.buttons().filter(func(entry): return entry[0] in ["knowledge","bestiary","materials"])
		assert(nav.map(func(b): return b[0])==["bestiary","knowledge"])
		hud.trigger("knowledge")
		assert(hud.mode=="materials" and book.item==43)
		key.keycode=KEY_B
		hud._input(key)
		assert(hud.mode=="bestiary" and hud.book_index==Realm.Book.Attribute.BEAR)
		hud.show_page("settings")
		hud.assign_key("materials")
		key.keycode=KEY_V
		hud._input(key)
		hud.show_page("hud")
		hud._input(key)
		assert(hud.mode=="materials" and book.item==43)
		print("PASS knowledge tabs, shortcuts, selection, scrolling, nested discoveries, two methods and tracking")
		get_tree().quit()
		return
	if testing and "--exploration" in args:
		hud.play()
		while not hud.active: await get_tree().process_frame
		hud.show_page("materials")
		assert(not hud.material_book.headers and not hud.leaves and not hud.material_book.track_button)
		for tab in ["family","style",UI.CATALOGUE]:
			hud.select_entry(Realm.Book.Attribute.UNICORN,tab)
			await get_tree().process_frame
			assert(hud.book_ids.is_empty() and hud.book_index==-1 and not hud.leaves)
			for node in hud.get_children():
				if node is Button: assert(node.text not in ["???","Jednorożec","Kopyta","Mały jednorożec"])
		await photo("unseen_catalogue")
		hud.show_page("hud")
		await get_tree().create_timer(.3).timeout
		send("skill")
		await get_tree().create_timer(.9).timeout
		for tab in ["family","style",UI.CATALOGUE]:
			hud.select_entry(-1,tab)
			var key={"family":Realm.Book.Attribute.UNICORN,"style":Realm.Book.Attribute.HOOVES,UI.CATALOGUE:Realm.Book.primary[Realm.UNICORN_KIND]}[tab]
			assert(hud.book_ids==[key] and hud.book_index==key)
			await photo("discovered_"+tab)
		print("PASS empty tabs with legacy imprint, first unicorn kill, family, hooves and catalogue")
		get_tree().quit()
		return
	if testing and "--empty-egg" in args:
		hud.play()
		while not hud.active or hud.stats.ledger!=3: await get_tree().process_frame
		send("ledger",3)
		while hud.stats.echo_job!=3: await get_tree().process_frame
		hud.show_page("bag")
		await pointer_press(hud.category_buttons[7])
		var egg=Realm.C.EMPTY_EGG
		var slot=hud.stats.bag.find(egg)
		var pocket=hud.stats.ranks.size()+1
		assert(slot>=0 and slot in hud.bag_view and hud.egg_locked(pocket))
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=true
		event.double_click=true
		event.position=hud.slot(slot)+Vector2.ONE*30.
		hud.warp_mouse(event.position)
		await photo("empty_egg_reward")
		assert(hud.card.is_valid() and not hud.fits(egg,pocket))
		send("swap",hud.stats.bag.find(14),hud.stats.bag.size()+Realm.C.BELT_SLOT)
		while hud.egg_locked(pocket): await get_tree().process_frame
		var base=hud.stats.maxhp
		assert(hud.fits(egg,pocket))
		hud._input(event)
		while not hud.stats.eggs[0]: await get_tree().process_frame
		hud.warp_mouse(hud.slot(pocket)+Vector2.ONE*30.)
		await photo("empty_egg_active")
		assert(hud.stats.maxhp==base+10 and not hud.stats.imprints and hud.card.is_valid())
		event.position=hud.slot(pocket)+Vector2.ONE*30.
		hud._input(event)
		while hud.stats.eggs[0]: await get_tree().process_frame
		assert(hud.stats.maxhp==base and hud.stats.bag.count(egg)==1)
		print("PASS Mira reward, locked pocket, tooltip, double click, synchronized max HP and removal")
		get_tree().quit()
		return
	if testing and "--combat-markers" in args:
		var passed=await check_combat_markers()
		if passed: print("PASS stable name, level, HP, selected target, task and recipe during two attacks with hidden area")
		get_tree().quit(0 if passed else 1)
		return
	if testing and "--delete-test" in args:
		assert(realm.characters.folder=="user://probe-profiles/")
		var key=Crypto.new().generate_random_bytes(24).hex_encode()
		assert(realm.add(1,key,"Jaskółka"))
		realm.users[1].xp=755
		assert(realm.save_user(1))
		realm.users.clear()
		hud.profiles["Jaskółka"]=key
		hud.config.set_value("game","profiles",hud.profiles)
		hud.config.set_value("game","selected",hud.selected)
		assert(realm.characters.write(hud.config))
		hud.show_page("select")
		await pointer_press(hud.get_children().filter(func(n): return n is Button and n.text=="Jaskółka").front())
		assert(hud.mode=="select" and hud.selected=="Jaskółka")
		await photo("select_remove")
		await pointer_press(hud.get_children().filter(func(n): return n is Button and n.text=="Usuń postać").front())
		while hud.mode=="checking": await get_tree().process_frame
		assert(hud.mode=="remove" and hud.removal_level==5 and hud.remove_button.disabled)
		await type_confirmation("jaskółka")
		assert(hud.remove_button.disabled)
		await pointer_press(hud.get_children().filter(func(n): return n is Button and n.text=="Anuluj").front())
		assert(hud.mode=="select" and FileAccess.file_exists(realm.characters.hero_path(key)))
		for title in ["Jaskółka","Nela"]:
			assert(hud.selected==title)
			hud.request_removal()
			while hud.mode=="checking": await get_tree().process_frame
			assert(hud.mode=="remove")
			await type_confirmation(title)
			await get_tree().process_frame
			assert(not hud.remove_button.disabled)
			if title=="Jaskółka": await photo("delete_prompt")
			await pointer_press(hud.remove_button)
			while hud.mode=="removing": await get_tree().process_frame
			assert(hud.mode=="select" and not hud.profiles.has(title))
		assert(hud.profiles.is_empty() and not hud.selected and not FileAccess.file_exists(realm.characters.hero_path(key)))
		await photo("empty_roster")
		print("PASS selection, level, exact name, cancellation, server deletion, list refresh, empty roster")
		get_tree().quit()
		return
	if testing and "--cast-test" in args:
		hud.play()
		while not hud.active: await get_tree().process_frame
		await get_tree().create_timer(.6).timeout
		send("use",hud.stats.bag.find(17),17)
		while not hud.stats.bandage: await get_tree().process_frame
		view.yaw+=.9
		await photo("bandage_cast")
		var avatar=visuals[multiplayer.get_unique_id()]
		assert(hud.stats.bandage>0 and avatar.clip=="Bandage")
		var completed="--complete" in args
		var damaged="--damage" in args
		probe_side=not completed and not damaged
		while hud.stats.bandage: await get_tree().process_frame
		await get_tree().create_timer(.2).timeout
		probe_side=false
		var cd=90 if completed else 27
		assert(avatar.clip!="Bandage" and hud.stats.cd[3]>cd-1 and hud.stats.cd[3]<=cd)
		assert(hud.stats.hp==(96 if completed else (53 if damaged else 60)))
		assert(hud.messages.any(func(m): return m[0]=="Przerwano opatrywanie ran")!=completed)
		var outcome="success" if completed else ("damage" if damaged else "movement")
		await photo("bandage_"+outcome)
		print("PASS cast animation, camera turn, health, message and cooldown on client • ",outcome)
		get_tree().quit()
		return
	if testing and "--shared-hp" in args:
		enter.rpc_id(1,str(multiplayer.get_unique_id()),"Kurier")
		view.yaw=0.
		while visuals.size()<2: await get_tree().process_frame
		hud.target=10
		if hud.stats.level==1:
			await get_tree().create_timer(.7).timeout
			send("skill")
		while hud.mobs[10].hp==hud.mobs[10].max: await get_tree().process_frame
		var m=hud.mobs[10]
		assert(m.max==Realm.monster_hp(m)+Realm.level_hp_bonus(Realm.BASE_HP[2],5,1))
		assert(beasts[10].get_meta("tag").modulate==UI.level_color(5-hud.stats.level,Color("ffe5a7")))
		await photo("shared_hp_"+str(hud.stats.level))
		if hud.stats.level>1: await get_tree().create_timer(1.).timeout
		print("PASS shared HP ",m.hp,"/",m.max," level ",hud.stats.level)
		get_tree().quit()
		return
	if testing and ("--reports" in args or "--pick-quest" in args):
		hud.play()
		await get_tree().create_timer(1.6).timeout
		var owner=int("--pick-quest" in args)
		assert(hud.npc==owner)
		send("talk",owner)
		hud.show_page("talk")
		if owner==1:
			assert(hud.quest_badges(1)[0]==UI.Task.SIDE)
			await photo("pick_offer")
			await pointer_press(hud.errand_button)
			await photo("pick_return")
			assert(hud.quest_badges(1)[1]==UI.Task.SIDE and not hud.stats.kit[0])
			await pointer_press(hud.errand_button)
			await get_tree().create_timer(.5).timeout
			assert(hud.stats.chapter==9 and hud.stats.kit[0]==61 and not hud.count_item(44))
			print("PASS pickaxe hand-in at Ruta")
		else:
			await photo("report_side")
			assert(hud.quest_badges(0)[1]==UI.Task.SIDE)
			await pointer_press(hud.errand_button)
			await photo("report_ready")
			assert(hud.stats.quests[7]==5 and not Realm.service(hud.stats,"tools"))
			assert(hud.quest_badges(0)[1]==UI.Task.STORY and hud.report_button)
			hud.show_page("quests")
			await photo("report_journal")
			hud.show_page("hud")
			await photo("report_marker")
			hud.show_page("talk")
			await get_tree().create_timer(.25).timeout
			await pointer_press(hud.report_button)
			await get_tree().create_timer(.5).timeout
			assert(hud.stats.chapter==8 and Realm.service(hud.stats,"tools"))
			print("PASS side and story reports, marker, service")
		get_tree().quit()
		return
	if testing and "--professions" in args:
		hud.play()
		await get_tree().create_timer(1.6).timeout
		assert(hud.npc==4 and Realm.lesson(hud.stats,4)==2)
		for job in Realm.MENTORS.size(): assert(Realm.T.rank(hud.stats.skills[job],job)==0)
		await check_profession_key()
		await photo("lessons_locked")
		hud.show_page("talk")
		await photo("lesson_offer")
		await pointer_press(hud.errand_button)
		await get_tree().create_timer(.4).timeout
		assert(Realm.doing(hud.stats,4,"inspect") and not hud.stats.kit[2])
		print("PASS locked professions and Malwa inspection request")
		get_tree().quit()
		return
	if testing and ("--herbs" in args or "--start-quests" in args):
		hud.play()
		await get_tree().create_timer(1.6).timeout
		if "--start-quests" in args:
			assert(hud.stats.chapter==0 and hud.npc_tasks(0)==[[UI.Task.STORY,Realm.story_title(0)]])
			for owner in range(1,6): assert(hud.quest_badges(owner)==[0,0] and not hud.npc_tasks(owner))
			hud.show_page("quests")
			await photo("welcome")
			hud.show_page("hud")
		var event=InputEventKey.new()
		event.keycode=KEY_E
		event.pressed=true
		hud._input(event)
		assert(hud.mode=="talk")
		if "--start-quests" in args:
			await photo("mirost_start")
			assert(hud.npc==0 and hud.stats.delivery and not hud.stats.toll and hud.stats.chapter==7)
			assert(hud.talk_tasks==[[UI.Task.STORY,Realm.story_title(0)],[UI.Task.SIDE,"List bez adresu"]])
			hud.show_page("quests")
			await photo("help_list")
			print("PASS first delivery without bell")
		else:
			await photo("herbs_offer")
			assert(hud.npc==4 and not hud.stats.herbal and hud.count_item(38)==1)
			await pointer_press(hud.errand_button)
			await photo("herbs_missing")
			assert(hud.stats.herbal==1 and hud.errand_button.disabled)
			hud.show_page("hud")
			send("pickup",0)
			await get_tree().create_timer(.45).timeout
			hud._input(event)
			await photo("herbs_ready")
			assert(hud.stats.herbal==1 and hud.count_item(38)==2 and hud.quest_badges(4)[1]==UI.Task.SIDE)
			assert(hud.errand_button.text=="Oddaj krwawniki" and not hud.errand_button.disabled)
			await pointer_press(hud.errand_button)
			await photo("herbs_complete")
			assert(hud.count_item(38)==0 and hud.count_item(32)==1 and hud.stats.herbal==2)
			assert(hud.talk_tasks.is_empty() and not hud.errand_button)
			print("PASS Malwa offer, turn-in, meal and refreshed dialogue")
		get_tree().quit()
		return
	if testing and "--source-markers" in args:
		hud.play()
		view.yaw=0.
		view.pitch=-.22
		await get_tree().create_timer(1.6).timeout
		hud.toggle_tracking(["work",0,5])
		hud.toggle_tracking(["work",4,2])
		await photo("ore_markers")
		var chunk=terrain.chunks[0]
		var vein=chunk.sources[0][0].get_instance_id()
		assert(quest_markers.active[vein].tiles=={40:{Vector2i(0,1):[UI.Task.STORY],Vector2i(2,5):[UI.Task.RECIPE]}})
		assert(quest_markers.shown.has(vein))
		view.yaw=PI
		await photo("tree_markers")
		for index in chunk.sites_by_item[44].slice(0,2):
			assert(quest_markers.shown.has(chunk.sources[index][0].get_instance_id()))
		print("PASS mining event, stock, standing tree and deadwood markers")
		get_tree().quit()
		return
	if testing and "--quest-targets" in args:
		enter.rpc_id(1,str(multiplayer.get_unique_id()),"Zielarz")
		view.yaw=-.43
		view.pitch=-.47
		if "--pair" in args:
			while visuals.size()<2: await get_tree().process_frame
		await get_tree().create_timer(1.6).timeout
		var herb=hud.source_list.find([46,Vector3(12.8,0,1)])
		if "--observer" in args:
			assert(not hud.stats.wanted and quest_markers.active.is_empty())
			await photo("mint_observer")
			print("PASS observer without order")
			get_tree().quit()
			return
		var plant=terrain.chunks[0].sources[herb][0]
		var unknown=terrain.chunks[0].sources[herb+1][0].get_instance_id()
		assert(not quest_markers.active.has(unknown))
		var mark=quest_markers.active[plant.get_instance_id()]
		assert(mark.tiles=={46:{Vector2i(2,-1):[UI.Task.MATERIAL]}})
		var meshes=plant.find_children("*","MeshInstance3D",true,false)
		assert(not meshes.is_empty() and meshes.all(func(mesh): return mesh.material_overlay==null))
		assert(drops.size()==3 and not quest_markers.active.has(drops[0].get_instance_id()))
		assert(not quest_markers.active.has(drops[1].get_instance_id()))
		assert(not quest_markers.active.has(drops[2].get_instance_id()))
		await photo("mint_needed")
		assert(quest_markers.shown.has(plant.get_instance_id()))
		# These bookmarks were set earlier at Malwa's hearth.
		hud.toggle_tracking(["work",Realm.T.MILL.size()+2,3])
		hud.toggle_tracking(["work",Realm.T.MILL.size()+3,5])
		assert(hud.tracked_entries().size()==2)
		hud.show_page("hud")
		await photo("mint_recipes")
		assert(quest_markers.active[unknown].tiles[46].keys()==[Vector2i(2,8)])
		assert(quest_markers.shown.has(plant.get_instance_id()))
		assert(quest_markers.active[plant.get_instance_id()].tiles[46]=={Vector2i(2,-1):[UI.Task.MATERIAL],Vector2i(2,8):[UI.Task.RECIPE]})
		hud.clear_tracking()
		hud.clear_tracking()
		await get_tree().create_timer(.25).timeout
		assert(hud.closest_source()==herb)
		send("gather",herb)
		await get_tree().create_timer(2.6).timeout
		print("Mint ",hud.count_item(46)," active markers ",quest_markers.active.size())
		assert(hud.count_item(46)>=3 and hud.stats.wanted==[46])
		send("material",46,0)
		await get_tree().create_timer(.3).timeout
		assert(not hud.stats.wanted and quest_markers.active.is_empty())
		assert(meshes.all(func(mesh): return mesh.material_overlay==null))
		await photo("mint_complete")
		print("PASS local icons, gathering and required count")
		get_tree().quit()
		return
	if testing and "--dishes" in args:
		hud.play()
		await get_tree().create_timer(1.6).timeout
		hud.show_page("upgrade")
		hud.choose_upgrade(30)
		hud.choose_upgrade(hud.stats.bag.find(1))
		assert(hud.upgrade_button.disabled and hud.finish_button.visible)
		await pointer_press(hud.finish_button)
		await photo("dish_upgrade")
		hud.show_page("hud")
		await photo("dish_tracker")
		assert(hud.tracking().rows[1].ready and hud.gains.size()==3 and hud.gains[1][4].amount==2)
		hud.open_tree_view()
		await photo("dish_tree")
		print("PASS upgrade cost, tracker, nested dish, merged item notices")
		get_tree().quit()
		return
	if testing and "--feather" in args:
		hud.play()
		await get_tree().create_timer(1.6).timeout
		assert(hud.npc==0)
		send("talk",0)
		hud.show_page("talk")
		await get_tree().create_timer(.3).timeout
		await pointer_press(hud.report_button)
		await photo("feather_report")
		assert(hud.stats.chapter==5 and hud.report_button.text.begins_with("Oddaj pióro"))
		assert(27 in hud.stats.bag and hud.quest_badges(0)[1]==UI.Task.STORY)
		await pointer_press(hud.report_button)
		await get_tree().create_timer(.5).timeout
		assert(hud.stats.chapter==Realm.STORY_END and 27 not in hud.stats.bag)
		print("PASS bell report and feather via two distinct buttons in one conversation")
		get_tree().quit()
		return
	if testing and "--task-list" in args:
		hud.play()
		await get_tree().create_timer(1.6).timeout
		assert(hud.npc==1)
		await photo("task_prompt")
		send("talk",1)
		hud.show_page("talk")
		await photo("task_story")
		assert(hud.stats.chapter==11 and hud.talk_tasks==[[UI.Task.STORY,"6. Złamana klamra"],[UI.Task.SIDE,"List spod skał"]])
		assert(hud.stats.dispatch==1 and hud.quest_badges(1)[1]==UI.Task.SIDE)
		var gold=hud.stats.gold
		var handover=hud.get_children().filter(func(node): return node is Button and node.text=="Oddaj meldunek")
		assert(handover.size()==1)
		await pointer_press(handover[0])
		await get_tree().create_timer(.45).timeout
		assert(hud.stats.dispatch==2 and hud.stats.gold==gold+12)
		hud.order_button.pressed.emit()
		assert(hud.current_order()==hud.stats.commissions[1])
		await photo("task_list")
		print("PASS mixed task list")
		get_tree().quit()
		return
	if "--yards" in args:
		hud.play()
		await get_tree().create_timer(1.).timeout
		view.pitch=-.48
		view.yaw=.75
		await photo("smithyard")
		view.yaw=2.45
		await photo("healer")
		print("PASS town yards")
		get_tree().quit()
		return
	if "--foundry" in args:
		hud.play()
		view.yaw=-1.87 if "--haul" in args else PI if "--junction" in args else PI/2 if "--west" in args else 0.
		await get_tree().create_timer(1.7).timeout
		var fire_set=terrain.chunks[2].get_children().filter(func(node): return node.get_script()==preload("res://scripts/pit_fire.gd"))[0]
		var lights=fire_set.fires.filter(func(lamp): return lamp.visible).size()
		assert(lights>0 and lights<=fire_set.LIMIT)
		print("Active fires ",lights," of ",fire_set.fires.size())
		await photo("haul" if "--haul" in args else "junction" if "--junction" in args else "west" if "--west" in args else "workpit" if "--pit" in args else "foundry")
		if "--station" in args:
			await press_panel_key(KEY_E)
			assert(hud.mode=="station" and hud.recipe_ids==[Realm.T.REMELT])
			await pointer_press(hud.track_buttons[0])
			assert(["work",Realm.T.REMELT,1] in hud.tracked_entries())
			await check_profession_key()
		print("PASS foundry view")
		get_tree().quit()
		return
	if "--town-profile" in args:
		await preload("res://scripts/town_profile.gd").run(self)
		return
	if get_tree().has_meta("returned"):
		await get_tree().create_timer(.4).timeout
		print("RETURN ",hud.mode," ",hud.online)
		get_tree().quit(0 if hud.mode=="home" and hud.online else 1)
		return
	if "--echo-belt" in args:
		hud.play()
		await get_tree().create_timer(1.).timeout
		hud.show_page("bag")
		if "--ui-review" in args:
			hud.warp_mouse(hud.slot(hud.bag_view[0])+Vector2(24,22))
			await photo("overlay_bag")
			assert(hud.card.is_valid())
			hud.show_page("hud")
			hud.set_tracking(0,["work",1,3])
			hud.messages.clear()
			hud.notify("Wilk mgielny   ·   +12 PD   ·   +3 [coin]")
			hud.notify("Odkryto źródło • Wilczy kieł",[33,"mob:0"])
			hud.notify("Skóra wilka ×2")
			await photo("overlay_hud")
			hud.show_page("chat")
			await photo("overlay_chat")
			assert(hud.notices[2].position.y<510)
			hud.notify("Ostatnia nagroda")
			hud.messages[0][1]=.52
			await get_tree().create_timer(.16).timeout
			assert(hud.notices[0].modulate.a<1. and hud.notices[0].modulate.a>0.)
			await get_tree().create_timer(.55).timeout
			assert(hud.messages.size()==3 and hud.messages[0][2] and hud.messages[2][0]=="Ostatnia nagroda")
			print("PASS overlays")
			get_tree().quit()
			return
		assert(hud.category==0)
		assert(hud.bag_view.count(hud.stats.bag.find(0))==0)
		assert(hud.bag_view.size()-hud.bag_view.count(-1)==hud.stats.bag.size()-hud.stats.bag.count(0))
		var zoom=view.zoom
		var wheel=InputEventMouseButton.new()
		wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
		wheel.pressed=true
		get_viewport().push_input(wheel,true)
		await get_tree().process_frame
		assert(hud.first_row==1 and view.zoom==zoom)
		var visible_slot=hud.bag_view[6]
		assert(visible_slot>=0 and hud.index_at(hud.slot(visible_slot)+Vector2.ONE*15.)==visible_slot)
		await pointer_press(hud.category_buttons[7])
		assert(hud.bag_view.size()==3)
		var event=InputEventMouseButton.new()
		event.button_index=1
		event.pressed=true
		event.double_click=true
		await photo("echo_belt_locked")
		assert(hud.egg_locked(hud.stats.ranks.size()+1))
		send("swap",hud.stats.bag.find(14),hud.stats.bag.size()+Realm.C.BELT_SLOT)
		await get_tree().create_timer(.3).timeout
		assert(not hud.egg_locked(hud.stats.ranks.size()+1))
		for k in [79,80]:
			event.position=hud.slot(hud.stats.bag.find(k))+Vector2.ONE*30.
			hud._input(event)
			await get_tree().create_timer(.3).timeout
		assert(hud.stats.eggs==[79,80])
		await pointer_press(hud.category_buttons[0])
		await photo("echo_belt")
		await pointer_press(hud.category_buttons[5])
		await photo("echo_tools")
		await pointer_press(hud.category_buttons[1])
		assert(hud.bag_view.all(func(i): return hud.stats.bag[i] in Realm.C.WEAPONS))
		assert(hud.bag_view.size()==hud.stats.bag.count(1))
		await pointer_press(hud.category_buttons[6])
		assert(hud.bag_view.size()==1 and hud.stats.bag[hud.bag_view[0]]==75)
		hud.show_page("skills")
		await pointer_press(hud.special_buttons[3])
		await photo("echo_skills")
		assert(hud.stats.support==1)
		assert(hud.combat_entries(hud.stats).any(func(entry): return entry[0]=="support"))
		hud.show_page("hud")
		var hotkey=InputEventKey.new()
		hotkey.keycode=KEY_3
		hotkey.pressed=true
		hud._input(hotkey)
		await photo("echo_aura")
		assert(hud.stats.aura>4 and hud.stats.cd[4]>33)
		print("PASS wheel, filtered pockets, tools, support selection and hotkey")
		get_tree().quit()
		return
	if "--satchel" in args:
		hud.play()
		await get_tree().create_timer(1.).timeout
		hud.show_page("bag")
		var e=InputEventMouseButton.new()
		e.button_index=1
		e.pressed=true
		e.double_click=true
		e.position=hud.slot(hud.stats.bag.find(78))+Vector2.ONE*30.
		hud._input(e)
		await photo("satchel_full")
		assert(hud.stats.bag.size()==42 and hud.stats.gear[Realm.C.Equipment.SATCHEL]==78)
		e.position=hud.slot(53)+Vector2.ONE*30.
		hud._input(e)
		await photo("satchel_empty")
		assert(hud.stats.bag.size()==30 and hud.stats.ranks[hud.stats.bag.find(78)]==9)
		e.position=hud.slot(hud.stats.bag.find(78))+Vector2.ONE*30.
		e.button_index=MOUSE_BUTTON_RIGHT
		e.double_click=false
		hud._input(e)
		assert(hud.confirm and hud.confirm[0]==78)
		await photo("satchel_discard")
		hud.finish_sale(false)
		assert(78 in hud.stats.bag)
		hud._input(e)
		hud.finish_sale(true)
		await get_tree().create_timer(.5).timeout
		assert(78 not in hud.stats.bag)
		print("PASS satchel equip, remove, cancel and discard")
		get_tree().quit()
		return
	if "--atlas-card" in args:
		hud.play()
		await get_tree().create_timer(1.6).timeout
		var key=InputEventKey.new()
		key.keycode=KEY_C
		key.pressed=true
		hud._input(key)
		assert(hud.mode=="hero")
		var card=hud.hero_sheet
		await photo("atlas_card")
		assert(card.header[1].text=="Poziom 2 / 3" and card.progress.value==71)
		assert(card.progress.get_rect().end.y<=card.header[3].position.y)
		for font in [card.A.TITLE,card.A.TEXT,card.A.FIGURES]:
			for ch in "ąćęłńóśźżĄĆĘŁŃÓŚŹŻ": assert(font.has_char(ch.unicode_at(0)))
		for digit in "123456789":
			assert(card.A.FIGURES.get_string_size(digit).x==card.A.FIGURES.get_string_size("0").x)
		assert(card.fields["Kondycja/Zdrowie"][1].text.ends_with(" / 186"))
		assert(card.fields["Obrona/Pancerz"][1].text=="3" and card.fields["Obrona/Blok tarczą"][1].text=="72%")
		var hit=card.fields["Ofensywa/Pierwszy cios"][1]
		assert(hit.text==Realm.C.span(1,hud.stats.power,hud.stats.quality[hud.stats.bag.size()]))
		var speed=card.fields["Mobilność/Szybkość ruchu"]
		assert(speed[1].text=="110%" and "Buty wędrowca" in speed[0].get_meta("hint"))
		hud.warp_mouse(speed[0].get_global_rect().get_center())
		await photo("atlas_tip")
		assert(card.tooltip.visible and "Buty wędrowca" in card.hint.text)
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.double_click=true
		click.pressed=true
		card.gear_input(click,5)
		await get_tree().create_timer(.4).timeout
		assert(speed[1].text=="100%" and not hud.stats.gear[5])
		var state=hud.stats.duplicate(true)
		state.fervor=8.
		state.slow=1.
		var before=card.fields["Ofensywa/Pierwszy cios"][1].text
		card.update_view(state)
		assert(speed[1].text=="65%" and card.fields["Ofensywa/Pierwszy cios"][1].text!=before)
		assert(card.groups["Aktywne efekty"].visible)
		state.gear[0]=0
		state.orb=0
		state.eggs=[0,0]
		card.update_view(state)
		assert(not card.fields["Ofensywa/Pierwszy cios"][0].visible and not card.groups["Premie"].visible)
		card.update_view(hud.stats)
		assert(not card.groups["Aktywne efekty"].visible)
		hud._input(key)
		assert(hud.mode=="hud")
		print("PASS character card, cap, equipment totals, sources, unequip, slow and fervor")
		get_tree().quit()
		return
	if "--keeper" in args:
		hud.play()
		view.yaw=PI
		view.pitch=-.16
		await get_tree().create_timer(1.7).timeout
		assert(hud.npc==5)
		await photo("keeper")
		hud.show_page("talk")
		await photo("keeper_talk")
		hud.accept_seal()
		await get_tree().create_timer(.34).timeout
		assert(hud.stats.seal_quest==1)
		assert(Realm.seal_ready(hud.stats) and hud.stats.level==1 and hud.mode=="talk")
		var handover=hud.get_children().filter(func(node): return node is Button and node.text.begins_with("Oddaj pieczęć"))
		assert(handover)
		await pointer_press(handover[0])
		await get_tree().create_timer(.4).timeout
		assert(hud.stats.seal_quest==2 and hud.stats.orb_open and Realm.C.SEAL not in hud.stats.bag)
		hud.show_page("map")
		hud.warp_mouse(Vector2(387,380))
		await photo("map_discovery")
		hud.show_page("hud")
		send("swap",hud.stats.bag.find(75),hud.stats.ranks.size())
		await get_tree().create_timer(.5).timeout
		assert(hud.stats.completed==[0,1] and hud.stats.level==2)
		hud.show_page("map")
		await photo("map_completed")
		hud.show_page("bag")
		var index=hud.stats.bag.find(Realm.C.WALKER_BOOTS)
		send("swap",index,hud.stats.bag.size()+5)
		await get_tree().create_timer(.4).timeout
		assert(hud.stats.movement_bonus==10 and hud.stats.sprint_cost==11)
		assert(hud.comparison(12).any(func(d): return d[0].begins_with("Szybkość ruchu") and not d[1]))
		await photo("walking_gear")
		hud.show_page("hero")
		await photo("walking_stats")
		print("PASS Witosz handover, map, cap, equipment and comparison over ENet")
		get_tree().quit()
		return
	if "--forge-yard" in args:
		hud.play()
		view.yaw=0.
		await get_tree().create_timer(1.45).timeout
		await photo("forge_yard")
		assert(hud.smith_station()=="forge")
		hud.show_page(hud.smith_station())
		await get_tree().create_timer(.25).timeout
		assert(hud.mode=="forge")
		var fixed=hud.get_children().filter(func(node): return node is Button and node.text=="Stałe receptury")
		await pointer_press(fixed.front())
		assert(hud.mode=="station" and hud.recipe_ids.has(8))
		await check_profession_key()
		hud.show_page("hud")
		view.yaw=1.24
		await photo("forge_side")
		await get_tree().create_timer(1.6).timeout
		assert(hud.smith_station()=="upgrade")
		print("PASS workshop and anvil")
		get_tree().quit()
		return
	if "--choir" in args:
		hud.play()
		view.yaw=.12
		view.pitch=-.22
		await get_tree().create_timer(3.2).timeout
		await photo("votive_choir")
		hud.show_page("bag")
		assert(hud.bag_view.is_empty() and not hud.list_bar.visible)
		var n=hud.stats.bag.size()
		await click_panel(hud.slot(n)+Vector2(25,25))
		var drop=InputEventMouseButton.new()
		drop.button_index=MOUSE_BUTTON_LEFT
		drop.position=Vector2(724,320)
		hud._input(drop)
		await photo("votive_bag")
		assert(hud.stats.gear[0]==0 and hud.stats.bag[0]==1 and hud.stats.bag.count(0)==n-1)
		assert(hud.index_at(hud.slot(0)+Vector2.ONE*10)==0 and not hud.list_bar.visible)
		print("PASS empty bag, drag back, no empty cells")
		get_tree().quit()
		return
	if "--votive" in args:
		hud.play()
		view.yaw=0.
		view.pitch=-.18
		await get_tree().create_timer(1.).timeout
		assert(hud.npc==0)
		hud.show_page("quests")
		await photo("votive_story")
		hud.show_page("hud")
		while hud.hero.z> -70: await get_tree().process_frame
		await photo("votive_tree")
		while hud.hero.x> -40: await get_tree().process_frame
		await photo("votive_memorial")
		assert(hud.stats.ledger==4)
		var bell=terrain.chunks[3].quest_props["bell"][0].get_instance_id()
		assert(quest_markers.active[bell].tiles.bell[Vector2i(0,1)]==[UI.Task.STORY])
		send("ledger",4)
		await get_tree().create_timer(.4).timeout
		assert(Realm.reporter(hud.stats)==0 and hud.stats.toll==2 and not quest_markers.active.has(bell))
		view.yaw=-PI/2+.24
		view.pitch=-.12
		await photo("votive_east")
		while hud.hero.x<Realm.Hex.LETTER.x-2: await get_tree().process_frame
		view.yaw=PI/2-.23
		await photo("votive_west")
		view.yaw=.12
		view.pitch=-.27
		await photo("votive_book")
		assert(hud.stats.ledger==3)
		send("ledger",3)
		while hud.hero.x> -100: await get_tree().process_frame
		view.yaw=.12
		await get_tree().create_timer(1.2).timeout
		await photo("votive_vault")
		assert(hud.stats.echo_job==1 and terrain.chunks.has(2))
		print("PASS Mirost, bell, book and vault")
		get_tree().quit()
		return
	if "--grotto" in args:
		hud.play()
		view.yaw=0.
		view.pitch=-.2
		await get_tree().create_timer(2.).timeout
		await photo("grotto")
		assert(terrain.chunks.has(2))
		print("PASS grotto")
		get_tree().quit()
		return
	if "--plaza" in args:
		hud.play()
		view.yaw=0.
		view.pitch=-.12
		await get_tree().create_timer(1.).timeout
		await photo("plaza_gate")
		while hud.hero.z> -182.: await get_tree().process_frame
		assert(terrain.chunks.has(4))
		await photo("plaza_entry")
		while hud.hero.z> -211.: await get_tree().process_frame
		await photo("plaza_court")
		hud.show_page("map")
		await photo("plaza_map")
		hud.show_page("hud")
		while hud.hero.x> -125.: await get_tree().process_frame
		view.yaw=.53
		await photo("plaza_winch")
		print("PASS open gate, square and mine")
		get_tree().quit()
		return
	if "--court" in args:
		hud.play()
		view.yaw=0.
		view.pitch=.08
		await get_tree().create_timer(1.45).timeout
		await photo("court")
		hud.select_entry(7,"style")
		await photo("court_style")
		print("PASS castle")
		get_tree().quit()
		return
	if "--wardens" in args:
		hud.play()
		view.yaw=0.
		await get_tree().create_timer(.58).timeout
		await photo("pike" if "--pike" in args else "dark")
		hud.select_entry(6,"style")
		await photo("styles")
		print("PASS wardens")
		get_tree().quit()
		return
	if "--frost-plan" in args:
		hud.play()
		await get_tree().create_timer(1.45).timeout
		hud.set_tracking(15,[])
		hud.open_station("smelter")
		assert(hud.tree_link.visible)
		await pointer_press(hud.tree_link)
		assert(hud.mode=="production")
		await photo("frost_tree")
		assert(hud.tree_snapshot.totals[43]==3 and hud.tree_snapshot.runs[2]==3)
		if "--direct" in args:
			await pointer_press(hud.production_buttons[0][5])
			await get_tree().create_timer(2.4).timeout
			assert(hud.available(56)==4 and not hud.tree_snapshot.totals.has(43))
			print("PASS tracked manufacture")
			get_tree().quit()
			return
		hud.fold_row(0)
		assert(hud.production_rows.size()==2)
		hud.fold_row(0)
		hud.jump_to_recipe(0)
		assert(hud.batch==3 and hud.recipe_ids[hud.recipe_focus]==2)
		hud.root_trade(2)
		await get_tree().create_timer(2.4).timeout
		assert(hud.available(56)==4 and not hud.tracking().totals.has(43))
		hud.show_page("hud")
		view.yaw=0.
		while hud.hero.z<120: await get_tree().process_frame
		await get_tree().create_timer(.7).timeout
		view.pitch=.115
		await photo("frost_tower")
		view.pitch=-.22
		while hud.hero.x>0: await get_tree().process_frame
		await photo("frost_bear")
		hud.select_entry(3)
		await photo("snow_record")
		print("PASS workshop tree, batch, storage, winter")
		get_tree().quit()
		return
	if "--relics" in args:
		hud.play()
		await get_tree().create_timer(1.6).timeout
		assert(hud.npc==5)
		hud.show_page("talk")
		hud.open_gems()
		assert(hud.gem_main==hud.stats.bag.size())
		hud.pick_gem(hud.stats.bag.find(76))
		await photo("relics")
		send("infuse",(hud.gem_feed<<6)|hud.gem_main,hud.gem_seq)
		await get_tree().create_timer(.4).timeout
		assert(hud.stats.orb_xp==10)
		hud.show_page("hud")
		view.yaw=0.
		while hud.hero.z> -34: await get_tree().process_frame
		await get_tree().create_timer(.7).timeout
		await photo("arch")
		while hud.hero.z> -70: await get_tree().process_frame
		await get_tree().create_timer(1.).timeout
		await photo("ruins")
		print("PASS relics")
		get_tree().quit()
		return
	if "--hex-return" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		assert(terrain.asleep.has(0))
		terrain.asleep[0]-=19000
		await photo("deep_gallery")
		assert(not terrain.chunks.has(0))
		while hud.hero.z<115: await get_tree().process_frame
		await get_tree().create_timer(1.).timeout
		await photo("ice_woods")
		while hud.hero.z>8: await get_tree().process_frame
		await photo("valley_return")
		assert(terrain.chunks[0].is_inside_tree() and is_instance_valid(villagers[0]))
		print("PASS three regions and released valley reload")
		get_tree().quit()
		return
	if "--tunnel" in args:
		hud.play()
		view.pitch=-.22
		view.zoom=3.
		await get_tree().create_timer(1.).timeout
		stage=1
		while hud.hero.z> -47.7: await get_tree().process_frame
		view.yaw=PI/2.
		stage=2
		while hud.hero.x> -64.7: await get_tree().process_frame
		view.yaw=0.
		stage=3
		while hud.hero.z> -54.: await get_tree().process_frame
		stage=0
		await photo("tunnel_exit")
		assert(terrain.asleep.has(0) or not terrain.chunks.has(0) or hud.hero.distance_to(Vector3(-49,0,-33))<30.)
		print("PASS tunnel ",hud.hero)
		get_tree().quit()
		return
	if "--sigils" in args:
		hud.play()
		await get_tree().create_timer(1.3).timeout
		hud.show_page("passives")
		await pointer_press(hud.passive_buttons[0])
		await photo("sigils_passive")
		assert(hud.stats.passive==1)
		hud.show_page("bag")
		var e=InputEventMouseButton.new()
		e.button_index=1
		e.position=hud.slot(hud.stats.bag.find(74))+Vector2.ONE*30.
		for state in [true,false]:
			e.pressed=state
			hud._input(e)
		await photo("sigils_bag")
		assert(hud.stats.orb==75)
		e.pressed=true
		e.double_click=true
		e.position=hud.slot(hud.stats.bag.find(76))+Vector2.ONE*30.
		hud._input(e)
		await get_tree().create_timer(.3).timeout
		assert(hud.stats.orb==76 and 75 in hud.stats.bag)
		hud.show_page("hero")
		await photo("sigils_hero")
		print("PASS passive, seal, replacement and character page")
		get_tree().quit()
		return
	if "--winter" in args:
		hud.play()
		await get_tree().create_timer(1.25).timeout
		view.yaw=PI
		view.pitch=-.22
		await photo("winter_pass")
		stage=1
		var started=Time.get_ticks_usec()
		var tick=started
		var cpu=cpu_ticks()
		var samples=[]
		while hud.hero.z<61:
			await get_tree().process_frame
			var stamp=Time.get_ticks_usec()
			samples.append((stamp-tick)/1000.)
			tick=stamp
		var elapsed=(tick-started)/1000000.
		samples.sort()
		print("PASSAGE fps rssMiB cpu% p95ms worstms ",[samples.size()/elapsed,int(FileAccess.open("/proc/self/statm",FileAccess.READ).get_line().split(" ")[1])/256.,(cpu_ticks()-cpu)/elapsed,samples[int(samples.size()*.95)],samples.back()])
		stage=2
		view.yaw=2.2
		await photo("winter_basin")
		var target=hud.mobs[14]
		view.yaw=atan2(hud.hero.x-target.p.x,hud.hero.z-target.p.z)
		view.pitch=-.43
		view.zoom=4.
		while hud.mobs[14].wind<.8: await get_tree().process_frame
		assert(beasts[14].get_meta("area").visible)
		view.yaw=atan2(hud.hero.x-hud.mobs[14].p.x,hud.hero.z-hud.mobs[14].p.z)
		await photo("winter_enemy")
		hud.select_entry(4)
		await photo("winter_book")
		hud.show_page("map")
		await photo("winter_map")
		assert(hud.mobs.size()==realm.mobs.size() and hud.mobs[14].serial>0)
		print("PASS winter walk, attack and mastery")
		get_tree().quit()
		return
	if "--haunt" in args:
		hud.play()
		view.pitch=-.22
		view.zoom=3.
		await get_tree().create_timer(1.55).timeout
		await photo("mine_sill")
		assert(hud.stats.hp==hud.stats.maxhp)
		stage=1
		while hud.hero.z> -58: await get_tree().process_frame
		stage=2
		await photo("mine_deep")
		while hud.mobs[12].wind<.6: await get_tree().process_frame
		view.pitch=-.48
		await get_tree().create_timer(.12).timeout
		assert(beasts[12].get_meta("area").visible)
		assert(not hud.mobs[12].zone.is_empty())
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/mine_wind.png"))
		hud.select_entry(2)
		await photo("mine_book")
		print("PASS mine client")
		get_tree().quit()
		return
	if "--provisions" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		if "--dialogue" in args:
			hud.show_page("talk")
			var services={}
			for child in hud.get_children():
				if child is Button: services[child.text]=child
			assert(services.has("Kup") and services.has("Kuchnia"))
			assert(not services.keys().any(func(k): return k.begins_with("Pieczyste") or k.begins_with("Gulasz") or k.begins_with("Zapas")))
			await pointer_press(services["Kup"])
			assert(hud.mode=="shop" and hud.market().any(func(row): return row[0]==31))
			hud.previous_service()
			var kitchen=hud.get_children().filter(func(n): return n is Button and n.text=="Kuchnia")
			await pointer_press(kitchen[0])
			assert(hud.mode=="station" and hud.station_key=="hearth" and hud.recipe_ids.size()==8)
			for item in [30,31,32]: assert(hud.recipe_ids.filter(func(index): return hud.planner.recipes[index][0]==item).size()==1)
			hud.focus_production(hud.planner.meal_start+2,1)
			assert(hud.trade_entry(hud.recipe_focus)==["meal",2,1])
			assert(not hud.trade_actions[hud.recipe_focus].disabled)
			hud.track_trade(hud.recipe_focus)
			assert(hud.tracking().needs=={38:2})
			hud.track_trade(hud.recipe_focus)
			assert(not hud.tracking())
			await pointer_press(hud.trade_actions[hud.recipe_focus])
			await get_tree().create_timer(.4).timeout
			assert(32 in hud.stats.bag)
			await check_profession_key()
			await photo("professions_after_kitchen")
			await press_panel_key(KEY_P)
			assert(hud.mode=="hud")
			await check_profession_key()
			print("PASS Malwa kitchen, meal, P directly from kitchen, close and reopen P")
			get_tree().quit()
			return
		var me=visuals[multiplayer.get_unique_id()]
		assert(me.clip=="AxeIdle")
		await photo("axe_pose")
		send("skill",0,-1)
		await photo("axe_swing")
		assert(me.clip=="AxeStrike")
		var hand=me.rig.find_bone("HandL")
		var palm=me.rig.get_bone_global_pose(hand)*me.rig.get_bone_global_rest(hand).affine_inverse()*Vector3(.282,.798,.065)
		var local_grip=me.sword.to_local(me.rig.to_global(palm))
		print("Grip in haft frame ",local_grip)
		assert(Vector2(local_grip.x,local_grip.z).length()<.05 and local_grip.y<-.1)
		await get_tree().create_timer(1.).timeout
		hud.show_page("talk")
		await photo("malwa_new")
		hud.show_page("shop")
		assert(not hud.list_bar.visible and hud.market()[0][0]==28)
		hud.previous_service()
		assert(hud.mode=="talk")
		hud.open_station("hearth")
		assert(hud.list_bar.visible and hud.recipe_ids.size()==8)
		var wheel=InputEventMouseButton.new()
		wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
		wheel.pressed=true
		var zoom=view.zoom
		for i in 3: hud._input(wheel)
		await photo("kitchen_new")
		assert(view.zoom==zoom and hud.first_row==3 and hud.trade_actions[7].visible)
		hud.trade_actions[7].pressed.emit()
		await get_tree().create_timer(2.).timeout
		assert(60 in hud.stats.bag)
		hud.open_station("bench")
		assert(hud.station_key=="hearth")
		hud.previous_service()
		assert(hud.mode=="talk")
		hud.show_page("sale")
		hud.list_bar.value=1
		await photo("sale_new")
		assert(hud.row_at(Vector2(400,200))==hud.market()[1])
		print("PASS two hand animation, shop, scrolling, navigation, sorted cooking and sale")
		get_tree().quit()
		return
	if "--orders" in args or "--journal-review" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		assert(hud.npc==2 and hud.stats.commissions[2].ready)
		view.yaw=-PI/2+.24
		if "--journal-review" in args:
			hud.show_page("quests")
			await photo("journal0")
			for tab in [1,2]:
				hud.choose_journal(tab)
				await get_tree().create_timer(.3).timeout
				hud.stats=hud.stats.duplicate(true)
				hud.stats.merge({"echo_job":3,"seal_quest":1,"toll":1,"dispatch":1,"herbal":1,"trust":[1,1,1,1,1],"errands":[0,0,0,0,0,-2,-2,-2,-2,-2]},true)
				hud.queue_redraw()
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/journal%d.png"%tab))
			print("PASS journal")
			get_tree().quit()
			return
		await photo("orders_available")
		var scroll=villagers[2].get_meta("scroll")
		assert(scroll.visible and scroll.texture==Signs.READY and scroll.pixel_size>Signs.SMALL)
		update_signs(2,Signs.READY_RANGE-1.,0.)
		assert(scroll.visible and scroll.no_depth_test and scroll.modulate==Signs.CLAIM)
		var marks=[[UI.GOLD,true],[UI.TASK_COLORS[UI.Task.SIDE],true]]
		var placed=[]
		Signs.display(villagers[2],20.,Realm.POS[2].y,marks,hud.stats.commissions[2],Realm.Orders.COLORS,placed,0.)
		assert(placed.size()==3 and placed[2]==scroll)
		for j in 2:
			var first_icon=placed[j]
			var next_icon=placed[j+1]
			assert(first_icon.texture==Signs.READY)
			assert((next_icon.offset.x-32)*next_icon.pixel_size>(first_icon.offset.x+32)*first_icon.pixel_size)
		update_signs(2,Signs.READY_RANGE+1.,0.)
		assert(not scroll.visible)
		var key=InputEventKey.new()
		key.keycode=KEY_E
		key.pressed=true
		hud._input(key)
		assert(hud.mode=="talk" and not hud.order_button.disabled)
		hud.order_button.pressed.emit()
		assert(hud.current_order().goals.size()==4 and not hud.track_buttons and not hud.tree_link)
		var payout=hud.stats.gold+hud.current_order().gold
		await photo("orders_vendor")
		assert(hud.mode=="order" and hud.order_owner==2 and hud.claim_button.visible)
		assert(hud.get_children().filter(func(node): return node is Button and node.visible).size()==2)
		await pointer_press(hud.claim_button)
		await get_tree().create_timer(.5).timeout
		assert(hud.stats.gold==payout and hud.current_order().ticket==2 and not hud.tracking())
		assert(hud.current_order().goals.all(func(g): return g.done==0) and not hud.claim_button.visible)
		await photo("orders_done")
		var back=hud.get_children().filter(func(node): return node is Button and node.text=="Wróć do rozmowy")
		await pointer_press(back[0])
		assert(hud.mode=="talk" and hud.npc==2)
		if "--dialogue" in args:
			hud.show_page("hud")
			await get_tree().create_timer(.25).timeout
			assert(scroll.visible and scroll.texture==Signs.OFFER and is_equal_approx(scroll.pixel_size,Signs.SMALL))
			assert(scroll.modulate==Realm.Orders.COLORS[hud.stats.commissions[2].tier-1])
			villagers[2].get_meta("tag").text=""
			update_signs(2,Signs.NAME_RANGE+.1,0.)
			assert(not scroll.visible)
			print("PASS ready marker, claim, renewal, close scroll color and name visibility")
			get_tree().quit()
			return
		hud.show_page("hud")
		key.keycode=KEY_N
		hud._input(key)
		assert(hud.mode=="materials")
		hud.material_book.choose(hud,46)
		await photo("materials_open")
		await pointer_press(hud.material_book.track_button)
		await get_tree().create_timer(.3).timeout
		assert(hud.stats.wanted==[46])
		hud.show_page("hud")
		await photo("orders_ready")
		assert(hud.material_book.click(hud,hud.material_book.actions[0][0].get_center()))
		await get_tree().create_timer(.35).timeout
		assert(not hud.stats.wanted)
		hud.show_page("settings")
		hud.assign_key("materials")
		key.keycode=KEY_V
		hud._input(key)
		hud.show_page("hud")
		hud._input(key)
		assert(hud.mode=="materials")
		assert(hud.material_book.tree.size()==2 and hud.material_book.item==46)
		print("PASS individual order panel, goal icons, claim, renewed counters and separate material search")
		get_tree().quit()
		return
	if "--pantry" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		var e=InputEventKey.new()
		e.pressed=true
		for pair in [[KEY_B,"bestiary"],[KEY_B,"hud"],[KEY_P,"trades"],[KEY_P,"hud"],[KEY_F9,"settings"]]:
			e.keycode=pair[0]
			hud._input(e)
			assert(hud.mode==pair[1])
		hud.assign_key("bestiary")
		e.keycode=KEY_V
		hud._input(e)
		await photo("settings_keys")
		hud.show_page("hud")
		hud._input(e)
		assert(hud.mode=="bestiary")
		hud._input(e)
		e.keycode=KEY_I
		hud._input(e)
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.position=hud.slot(hud.stats.bag.find(31))+Vector2(23,23)
		hud.warp_mouse(click.position)
		await photo("meal_tip")
		for down in [true,false]:
			click.pressed=down
			hud._input(click)
		await photo("meal_after")
		assert(hud.stats.satiety>99.9 and hud.count_item(31)==1)
		print("PASS pantry, panel toggles and rebinding")
		get_tree().quit()
		return
	if "--stack-sale" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		assert(hud.npc==2)
		hud.show_page("sale")
		await photo("stack_sale")
		assert(hud.mode=="sale" and hud.market().size()==6)
		hud.ask_sale(hud.market()[0])
		hud.finish_sale(true)
		await get_tree().create_timer(.45).timeout
		assert(hud.stats.qty[hud.stats.bag.find(44)]==199)
		print("PASS sale at Iwo, four wood variants, 200 to 199")
		get_tree().quit()
		return
	if "--storage" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		view.yaw=PI/2
		if "--stacks" in args or "--categories" in args:
			await check_item_panels()
			get_tree().quit()
			return
		await photo("depot")
		assert(Realm.T.at_depot(hud.hero))
		var e=InputEventKey.new()
		e.pressed=true
		e.keycode=KEY_E
		hud._input(e)
		assert(hud.mode=="storage")
		var depot=hud.storage
		depot.pick(0,0)
		await photo("storage")
		depot.all_button.pressed.emit()
		await get_tree().create_timer(.6).timeout
		assert(hud.count_item(40)==0 and hud.stats.stock[40]==1008)
		depot.query.text="miedzi"
		depot.filter_changed("")
		assert(depot.lists[1]==[40])
		depot.pick(1,0)
		depot.amount.text="27"
		depot.update_amount()
		depot.transfer_button.pressed.emit()
		await get_tree().create_timer(.65).timeout
		assert(hud.count_item(40)==27 and hud.stats.stock[40]==981)
		print("PASS storage UI deposit, search and withdrawal")
		get_tree().quit()
		return
	if "--bear" in args:
		hud.play()
		view.zoom=3.35
		view.pitch=-.49
		await get_tree().create_timer(1.3).timeout
		await photo("bear_forest")
		await photo("bear_paw")
		send("skill",0)
		await get_tree().create_timer(1.4).timeout
		await photo("bear_body")
		assert(hud.stats.species[4]==1 and hud.stats.bestiary[3]==202)
		send("gather",1013)
		await get_tree().create_timer(4.5).timeout
		assert(hud.count_item(Realm.C.FUR)>0 and hud.stats.remains.is_empty())
		hud.select_entry(3)
		await photo("bear_book")
		hud.set_tracking(8,[])
		hud.show_page("map")
		await photo("bear_map")
		print("PASS bear, skin, mastery, tracker")
		get_tree().quit()
		return
	if "--fall" in args:
		hud.play()
		view.pitch=-.62
		view.zoom=3.
		await get_tree().create_timer(1.6).timeout
		send("skill",0)
		await get_tree().create_timer(1.6).timeout
		await photo("wolf_body")
		assert(hud.closest_source()==1000)
		send("gather",1000)
		await photo("wolf_skin")
		await get_tree().create_timer(3.1).timeout
		assert(hud.count_item(19)>0 and hud.stats.remains.is_empty())
		print("PASS skinning")
		get_tree().quit()
		return
	if "--sconces" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		view.yaw=.49
		view.pitch=-.1
		view.zoom=2.55
		await photo("sconce_entry" if "--entrance" in args else "sconce_inside")
		if "--entrance" in args:
			hud.trigger("bestiary")
			await photo("book_locked")
			hud.select_entry(1)
			await photo("book_progress")
			await check_profession_key()
			await photo("herbal_progress")
			hud.show_page("hero")
			await photo("hero_food")
		print("PASS mine view and panels")
		get_tree().quit()
		return
	if testing and ("--patterns" in args or "--watch-patterns" in args):
		var observer="--watch-patterns" in args
		if observer: enter.rpc_id(1,str(multiplayer.get_unique_id()),"Świadek")
		else: hud.play()
		while visuals.size()<2: await get_tree().process_frame
		await get_tree().create_timer(1.25).timeout
		var shield=hud.mobs.filter(func(m): return Realm.Book.has_style(m,Realm.Book.Attribute.SHIELD)).front()
		assert(shield.guard and shield.counter and shield.get("read_guard",false)!=observer)
		var shield_index=hud.mobs.find(shield)
		assert(beasts[shield_index].get_meta("area").visible!=observer)
		print("PASS private shield warning ",not observer)
		var index=hud.mobs.find_custom(func(m): return m.kind==Realm.UNICORN_KIND)
		assert(index>=0 and hud.mobs[index].wind==0.)
		view.yaw=0.
		view.pitch=-.37
		hud.target=index
		if not observer:
			view.yaw=-.38
			await photo("unicorn_forest")
			view.yaw=0.
			send("skill")
		while hud.mobs[index].wind<.59: await get_tree().process_frame
		var phases=[]
		var shapes=[]
		for phase in 3:
			while hud.mobs[index].get("phase",0)<phase: await get_tree().process_frame
			var m=hud.mobs[index]
			assert(m.move_id==Realm.Threat.UNICORN_WAVE and m.phase==phase and m.wind>0)
			assert(m.zone.is_empty()==observer)
			assert(beasts[index].get_meta("area").visible!=observer)
			phases.append(str(Vector3i(index,m.serial,phase)))
			if not observer:
				assert(not Realm.Threat.inside(m.zone,m.p) and m.zone not in shapes)
				shapes.append(m.zone)
			if phase==0: await photo("unicorn_hidden" if observer else "unicorn_wave")
		print("PASS pattern phases "," / ".join(phases))
		print("PASS hidden warning" if observer else "PASS visible warning")
		# Let the server process one disconnect before the other client exits.
		if observer:
			while visuals.size()>1: await get_tree().process_frame
		else:
			await get_tree().create_timer(.3).timeout
		get_tree().quit()
		return
	if testing and ("--catalogue" in args or "--book-rules" in args or "--style-rules" in args):
		hud.play()
		await get_tree().create_timer(1.6).timeout
		if "--style-rules" not in args:
			hud.select_entry(3)
			await photo("guide_bear")
		if "--catalogue" in args:
			assert(hud.get_children().filter(func(node): return node is Button and node.text in ["‹","›"]).is_empty())
			assert(hud.find_children("*","Button",true,false).filter(func(node): return node.text=="Niedźwiedź").size()==1)
			var traits=hud.find_children("*","Button",true,false).filter(func(node): return node.text=="Cechy")
			assert(traits.size()==1)
			await pointer_press(traits[0])
			assert(hud.attribute_page==1)
			await photo("family_bear_traits")
			hud.select_entry(2)
			var passives=hud.find_children("*","Button",true,false).filter(func(node): return node.text=="Bonusy pasywne")
			assert(passives.size()==1)
			await pointer_press(passives[0])
			assert(hud.attribute_page==2)
			await photo("family_undead_passives")
			hud.select_attribute_page(0)
		if "--style-rules" not in args:
			hud.select_entry(Realm.Book.Attribute.UNICORN)
			await photo("unicorn_family_book")
			for move in Realm.Threat.ATTACKS[Realm.Book.Attribute.UNICORN]: assert(Realm.Threat.known(hud.stats,move))
		hud.select_entry(Realm.Book.Attribute.MINER,"style")
		await photo("guide_miner")
		assert(hud.find_children("*","Button",true,false).filter(func(node): return node.text=="Górnik").size()==1)
		for key in Realm.Book.attributes("style"):
			hud.select_entry(key,"style")
			assert(hud.get_children().filter(func(node): return node is Button and node.text in UI.ATTRIBUTE_PAGES).is_empty())
			assert(hud.style_items.size()==1 and not hud.list_bar)
			assert(hud.style_items==Realm.C.effect_items[key])
			assert(Realm.Threat.known(hud.stats,Realm.C.lore_eggs[hud.style_items[0]]))
			if key==Realm.Book.Attribute.CLAWS:
				assert(hud.style_items==[Realm.Threat.STYLE_EGGS[Realm.Threat.CLAW_RAKE]])
				await photo("unicorn_claws_book")
			if key==Realm.Book.Attribute.HOOVES: await photo("unicorn_hooves_book")
			if key==Realm.Book.Attribute.WARRIOR: await photo("guide_guard")
			if key==Realm.Book.Attribute.SHIELD: await photo("guide_shield")
			if key==Realm.Book.Attribute.SPEAR: await photo("guide_spear")
		if "--book-rules" in args or "--style-rules" in args:
			print("PASS one unique row per style, no categories or scrollbar")
			get_tree().quit()
			return
		hud.trigger("knowledge")
		await photo("guide_catalogue")
		assert(hud.book_tab==UI.CATALOGUE)
		var miner=hud.book_entries[Realm.Book.MINING_GOBLIN]
		hud.leaves["list:catalogue"].ensure_control_visible(miner)
		await pointer_press(miner)
		await photo("guide_goblin")
		assert(hud.book_index==Realm.Book.MINING_GOBLIN)
		hud.select_entry(4,UI.CATALOGUE)
		await photo("family_catalogue")
		assert(hud.get_children().filter(func(node): return node is Button and node.text in UI.ATTRIBUTE_PAGES).is_empty())
		print("PASS family and style cards, effect controls, catalogue pages and variant")
		get_tree().quit()
		return
	if testing and "--watch-book" in args:
		enter.rpc_id(1,str(multiplayer.get_unique_id()),"Świadek")
		while visuals.size()<2: await get_tree().process_frame
		while visuals.size()==2: await get_tree().process_frame
		assert(hud.mobs[0].hp==0 and hud.stats.species[0]==0 and hud.stats.imprints==0)
		assert(hud.messages.is_empty())
		print("PASS observer has no discoveries")
		get_tree().quit()
		return
	if testing and "--book" in args:
		hud.play()
		if "--pair" in args:
			while visuals.size()<2: await get_tree().process_frame
		await get_tree().create_timer(1.6).timeout
		view.yaw=0.
		hud.trigger("bestiary")
		assert(hud.stats.species.count(0)==Realm.Book.VARIANTS.size() and not hud.stats.imprints)
		assert(hud.book_ids.is_empty() and hud.book_index==-1)
		await photo("bestiary")
		assert(not hud.knowledge_buttons and not hud.leaves)
		hud.show_page("hud")
		await get_tree().create_timer(.25).timeout
		send("skill")
		await get_tree().create_timer(.8).timeout
		assert(hud.stats.species[0]==1 and not hud.stats.loot)
		hud.select_entry(0)
		hud.select_attribute_page(1)
		var egg=Realm.C.imprint(0,false)
		await photo("family_wolf_trait")
		assert(hud.stats.imprints==1 and egg in hud.stats.bag)
		assert(hud.messages.any(func(msg): return msg[0].begins_with("Nowa cecha")))
		print("PASS bestiary")
		get_tree().quit()
		return
	if "--danger" in args:
		hud.play()
		view.pitch=-.48
		var index=5*trial
		while hud.mobs.is_empty() or hud.mobs[index].wind<.64: await get_tree().process_frame
		var m=hud.mobs[index]
		var hp=hud.stats.hp
		await get_tree().create_timer(.29).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/danger"+str(trial)+("near" if "--near" in args else "")+".png"))
		assert(beasts[index].get_meta("area").visible==("--blind" not in args))
		if "--strong" in args: assert(Realm.Threat.IMPACT[m.move_id]==2)
		if "--pierce" in args: assert(m.move_id==8)
		if m.move_id in [5,6]:
			probe_back=true
			await get_tree().create_timer(.26).timeout
		if trial==1 or "--pierce" in args:
			probe_side=true
			await get_tree().create_timer(.09).timeout
		var event=InputEventKey.new()
		event.keycode=KEY_Q
		event.pressed=true
		hud._input(event)
		var began=hud.stats.now
		while hud.stats.cd[2]<=0. and hud.stats.now-began<.65: await get_tree().process_frame
		probe_side=false
		probe_back=false
		print("DODGE ",hud.stats.cd[2]," delta ",hud.stats.now-began," phase ",hud.mobs[index].wind)
		assert(hud.stats.cd[2]>0.)
		await get_tree().create_timer(1.35).timeout
		assert(not Realm.Threat.inside(m.zone,hud.hero))
		assert(hud.stats.hp==hp and not beasts[index].get_meta("area").visible)
		print("PASS telegraph and dodge ",m.move_id)
		get_tree().quit()
		return
	if testing and "--watch-judgment" in args:
		enter.rpc_id(1,str(multiplayer.get_unique_id()),"Świadek")
		while visuals.size()<2: await get_tree().process_frame
		var other=visuals.values().filter(func(node): return node!=visuals[multiplayer.get_unique_id()]).front()
		var id=Realm.C.Equipment.VERDICT.id
		while not other.outfit.effects.has(id): await get_tree().process_frame
		var wings=other.outfit.effects[id]
		while wings.age<1.3: await get_tree().process_frame
		assert(wings.heart.visible and wings.halo.visible and not hud.stats.judgment)
		while not wings.renewal: await get_tree().process_frame
		assert(wings.wings.size()==2 and not hud.stats.cd[Realm.C.JUDGMENT_SLOT])
		print("PASS observer sees both wings, halo and renewal, independent stats")
		get_tree().quit()
		return
	if testing and "--judgment" in args:
		hud.play()
		if "--pair" in args:
			while visuals.size()<2: await get_tree().process_frame
		await get_tree().create_timer(1.25).timeout
		var actor=visuals[multiplayer.get_unique_id()]
		var slot=Realm.C.JUDGMENT_SLOT
		await press_panel_key(KEY_4)
		while not actor.outfit.effects.get(Realm.C.Equipment.VERDICT.id): await get_tree().process_frame
		var wings=actor.outfit.effects[Realm.C.Equipment.VERDICT.id]
		assert(hud.stats.judgment>178 and hud.stats.cd[slot]>28)
		assert(hud.buttons().any(func(b): return b[0]=="judgment" and b[7]>28))
		assert(hud.effect_rows[0].any(func(e): return e.icon=="judgment"))
		assert(hud.effect_time(167.)=="2:47")
		await photo("judgment_rise")
		await photo("judgment_burst")
		await photo("judgment_idle")
		assert(wings.halo.visible and wings.wings.size()==2)
		assert(hud.combat_entries(hud.stats)[0][4]==Realm.C.interval(1,78))
		probe_back=true
		await photo("judgment_run")
		assert(wings.running>.5)
		probe_back=false
		await get_tree().create_timer(.25).timeout
		hud.trigger("cut")
		while not hud.stats.lock: await get_tree().process_frame
		assert(actor.goal[22]<Realm.C.WEAPONS[1][3] and actor.goal[23]<.5)
		await get_tree().create_timer(.12).timeout
		assert(actor.clip in ["Cleave","Slash","Reverse"])
		await press_panel_key(KEY_K)
		await photo("judgment_hotkeys")
		hud.show_page("hud")
		await press_panel_key(KEY_C)
		await photo("judgment_stats")
		var slot_id=Realm.C.Equipment.WINGS
		await pointer_press(hud.layer_buttons[1])
		assert(hud.spirit and hud.hero_sheet.equipment[slot_id].get_meta("hint").contains("Skrzydła Sądu Ostatecznego"))
		await photo("spirit_sheet")
		await pointer_press(hud.layer_buttons[0])
		assert(not hud.spirit and hud.hero_sheet.equipment[slot_id].get_meta("occupied"))
		hud.show_page("hud")
		await press_panel_key(KEY_I)
		var bag=hud.stats.bag.duplicate()
		var equipped=hud.stats.gear.duplicate()
		var point=hud.slot(hud.stats.bag.size()+slot_id)+Vector2(31,31)
		assert(hud.index_at(point)==hud.stats.bag.size()+slot_id)
		await photo("physical_bag")
		await pointer_press(hud.layer_buttons[1])
		assert(hud.spirit and hud.index_at(point)==-1 and hud.spirit_hint(slot_id).contains("75%"))
		assert(hud.stats.bag==bag and hud.stats.gear==equipped and actor.outfit.effects[wings.binding.item.id]==wings)
		await photo("spirit_bag")
		hud.warp_mouse(point)
		await photo("spirit_tip")
		await pointer_press(hud.layer_buttons[0])
		assert(not hud.spirit and hud.index_at(point)>=0)
		await press_panel_key(KEY_C)
		assert(hud.hero_sheet.fields["Ofensywa/Odstęp ataków"][0].get_meta("hint").contains("Sąd Ostateczny"))
		hud.show_page("abilities")
		await pointer_press(hud.skill_picks.judgment)
		await photo("judgment_book")
		hud.show_page("hud")
		send("judgment_time",146)
		while hud.stats.cd[slot]>0: await get_tree().process_frame
		await press_panel_key(KEY_4)
		while not wings.renewal: await get_tree().process_frame
		assert(actor.outfit.effects[Realm.C.Equipment.VERDICT.id]==wings and hud.stats.judgment>179 and hud.stats.crit==21)
		assert(wings.wings.size()==2 and wings.heart.visible)
		await get_tree().create_timer(.6).timeout
		send("judgment_time",1)
		while hud.stats.judgment>0: await get_tree().process_frame
		await get_tree().process_frame
		assert(not wings.heart.visible and not wings.halo.visible and wings.flying)
		await photo("judgment_ash")
		assert(hud.stats.crit==6 and Realm.C.Equipment.active(hud.stats).is_empty() and hud.stats.gear==equipped)
		print("PASS judgment key 4, HUD, attack animation, C, book, wings, renewal and expiry")
		get_tree().quit()
		return
	if testing and "--watch-brake" in args:
		enter.rpc_id(1,str(multiplayer.get_unique_id()),"Świadek")
		while visuals.size()<2: await get_tree().process_frame
		var other=visuals.values().filter(func(node): return node!=visuals[multiplayer.get_unique_id()]).front()
		while other.goal[19]>=0: await get_tree().process_frame
		while other.goal[19]<0: await get_tree().process_frame
		await get_tree().process_frame
		assert(other.goal[19]>0 and other.brake and other.brake.light.light_energy>0)
		assert(not hud.stats.brake and not hud.stats.cd[1])
		print("PASS observer sees remote cast and burst without personal modifiers")
		get_tree().quit()
		return
	if "--brake" in args:
		hud.play()
		if "--pair" in args:
			while visuals.size()<2: await get_tree().process_frame
		await get_tree().create_timer(1.5).timeout
		hud.trigger("bestiary")
		assert(hud.mode=="bestiary" and not hud.knowledge_buttons.has("abilities"))
		hud.show_page("catalogue")
		await pointer_press(hud.knowledge_buttons.abilities)
		assert(hud.skill_picks.size()==Realm.C.Skills.LIBRARY.size())
		await pointer_press(hud.skill_picks.brake)
		await photo("brake_book")
		hud.fold_skills("active")
		assert(hud.skill_picks.size()==Realm.C.Skills.LIBRARY.filter(func(spec): return spec.type==Realm.C.Skills.PASSIVE).size())
		assert(hud.skill_picks.material_storage.get_parent()!=hud.skill_picks.storage.get_parent())
		await get_tree().process_frame
		await pointer_press(hud.skill_picks.material_storage)
		assert(hud.book_choices.abilities=="material_storage")
		assert(hud.skill_details(Realm.C.Skills.MATERIAL_STORAGE).back().contains("200"))
		await photo("material_storage")
		hud.choose_skill("brake")
		await pointer_press(hud.knowledge_buttons.materials)
		await pointer_press(hud.knowledge_buttons.abilities)
		assert(hud.book_choices.abilities=="brake")
		hud.show_page("skills")
		await photo("brake_slot")
		await pointer_press(hud.special_buttons[Realm.C.BRAKE])
		await get_tree().create_timer(.3).timeout
		assert(hud.stats.special==Realm.C.BRAKE)
		hud.show_page("hud")
		var key=InputEventKey.new()
		key.keycode=KEY_1
		key.pressed=true
		hud._input(key)
		var actor=visuals[multiplayer.get_unique_id()]
		await photo("brake_prepare")
		assert(actor.brake and actor.goal[19]<0 and not actor.sword.visible)
		await photo("brake_release")
		assert(actor.goal[19]>0 and hud.stats.brake>18 and hud.stats.cd[1]>58)
		assert(hud.effect_rows[0].any(func(effect): return effect.icon=="brake"))
		hud.trigger("cut")
		await photo("brake_active")
		hud.show_page("hero")
		await photo("brake_stats")
		assert(hud.hero_sheet.fields["Ofensywa/Pierwszy cios"][0].get_meta("hint").contains("Ostatni Hamulec"))
		print("PASS skill book, folding, K slot, key 1, windup, release, effects and C")
		get_tree().quit()
		return
	if "--fervor" in args:
		hud.play()
		await get_tree().create_timer(1.3).timeout
		hud.show_page("skills")
		await photo("specials")
		await pointer_press(hud.special_buttons[1])
		await get_tree().create_timer(.3).timeout
		assert(hud.stats.special==1)
		hud.show_page("hud")
		hud.trigger("heavy")
		await photo("casting")
		await get_tree().create_timer(1.7).timeout
		assert(hud.stats.fervor>28 and hud.stats.cd[1]>71)
		hud.select_entry(3)
		await photo("bear_split")
		print("PASS special selection, buff and bear page")
		get_tree().quit()
		return
	if "--interaction-test" in args:
		hud.play()
		await get_tree().create_timer(1.3).timeout
		hud.show_page("skills")
		await photo("bindings")
		hud.show_page("sale")
		var slot=hud.stats.bag.find(18)
		var row=[18,3,slot,0]
		hud.ask_sale(row)
		await photo("saleConfirm")
		await pointer_press(hud.sale_buttons[1])
		assert(not hud.confirm and hud.stats.qty[slot]==3)
		hud.ask_sale(row)
		await pointer_press(hud.sale_buttons[0])
		await get_tree().create_timer(.4).timeout
		assert(hud.stats.qty[slot]==2)
		var command=InputEventKey.new()
		command.pressed=true
		for key in [KEY_ESCAPE,KEY_ENTER]:
			hud.ask_sale(row)
			command.keycode=key
			hud._input(command)
			await get_tree().create_timer(.33).timeout
			assert(not hud.confirm and hud.stats.qty[slot]==(2 if key==KEY_ESCAPE else 1))
		print("PASS sale and cancel via mouse and keyboard")
		get_tree().quit()
		return
	if "--living" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		var pine="--pine" in args
		var seam="--seam" in args
		view.yaw=.78 if pine else -PI/2
		if "--wet" in args:
			assert(Realm.T.featured(hud.source_list[hud.closest_source()])==Realm.C.WET_WOOD)
			await photo("wet_source")
			assert(not hud.stats.materials.has(str(Realm.C.WET_WOOD)))
		if seam:
			view.yaw=.36 if hud.hero.x < -49 else -.36
			view.zoom=2.7
		var event=InputEventKey.new()
		event.keycode=KEY_E
		event.pressed=true
		hud._input(event)
		await photo("pine07" if pine else "seam07" if seam else "dispatch07")
		if pine or seam:
			assert(hud.stats.task)
			if seam:
				var miner=visuals[multiplayer.get_unique_id()]
				while hud.stats.task and miner.last_impact<2:
					await get_tree().process_frame
				await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/seam_hit.png"))
			await get_tree().create_timer(4.95).timeout
			if "--wet" in args:
				assert(hud.stats.skills[1]==Realm.T.threshold(1,17)+10)
				assert(hud.gains.any(func(line): return line[4].k in hud.stats.bag and line[4].k in [Realm.C.WOOD,Realm.C.WET_WOOD]))
			else: assert(hud.stats.skills[1]==10 if pine else hud.stats.skills[0]>=10)
			if seam: assert(hud.stats.task or visuals[multiplayer.get_unique_id()].last_impact==3)
			await photo("cut07" if pine else "rock07")
		else: assert(hud.stats.dispatch==1)
		print("PASS world interaction")
		get_tree().quit()
		return
	if "--workshop" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		var event=InputEventKey.new()
		event.keycode=KEY_E
		event.pressed=true
		hud._input(event)
		assert(hud.mode=="station" and hud.station_key=="bench" and not hud.trade_actions[0].disabled)
		assert(hud.planner.recipes[hud.recipe_ids[0]][0]==62)
		await pointer_press(hud.trade_actions[0])
		await get_tree().create_timer(1.95).timeout
		assert(hud.stats.kit[0]==61 and hud.stats.kit[1]==62)
		assert(hud.recipe_ids.all(func(id): return not hud.planner.recipes[id][1].is_empty()))
		hud.change_batch(2)
		var row=hud.recipe_ids.find(3)
		assert(row>=0 and not hud.trade_actions[row].disabled)
		await pointer_press(hud.track_buttons[row])
		assert(hud.tracking().needs=={44:3})
		await pointer_press(hud.trade_actions[row])
		await photo("batch")
		await get_tree().create_timer(1.82).timeout
		assert(hud.count_item(52)==3 and hud.count_item(44)==0)
		assert(hud.known(52).has("bench"))
		await pointer_press(hud.track_buttons[row])
		assert(not hud.tracking())
		await check_profession_key()
		print("PASS tool recovery, bench batch, tracking, discovery, P after working")
		get_tree().quit()
		return
	if "--resources" in args:
		hud.play()
		await get_tree().create_timer(1.7).timeout
		assert(hud.closest_source()==0)
		if "--no-tool" in args:
			await photo("blocked_site")
			assert(hud.hint_object=="")
			print("PASS unavailable site")
			get_tree().quit()
			return
		if "--hints" in args:
			hud.lessons={"skip":true}
			await get_tree().create_timer(7.).timeout
			assert(hud.hint_object=="site0" and not hud.hint_used)
			await photo("site_hint")
		var key=InputEventKey.new()
		key.pressed=true
		key.keycode=KEY_E
		hud._input(key)
		await photo("extract")
		assert(hud.stats.task and hud.stats.task.job==0)
		if "--hints" in args:
			assert(hud.hint_object=="")
			print("PASS delayed reminder and gather")
			get_tree().quit()
			return
		await get_tree().create_timer(3.55).timeout
		assert(0 not in hud.stats.spent and hud.stats.veins[0][0]==hud.stats.veins[0][1]-1 and hud.stats.skills[0]==10 and hud.count_item(40)>=5)
		await check_profession_key()
		await photo("professions_ore")
		print("PASS resource E, ENet, profession XP, depletion and professions")
		get_tree().quit()
		return
	if "--forge-test" in args:
		hud.records["Lipa"]=[563,[1,2,9,10,11,12,13,14,15,16,4,0,0],3,"Las"]
		hud.profiles["Lipa"]="test"
		hud.choose("Lipa")
		await photo("selected_courier")
		assert(view.courier.costume==563 and view.courier.worn[2]==9)
		hud.choose("Nela")
		hud.play()
		await get_tree().create_timer(1.5).timeout
		assert(hud.npc==1 and hud.stats.offer.size()==3)
		if "--smith-options" in args:
			for name_text in ["Warsztat","Ulepszanie"]:
				hud.show_page("talk")
				await photo("smith_options")
				for btn in hud.get_children():
					if btn is Button and btn.text==name_text:
						await pointer_press(btn)
						break
				assert(hud.mode==("forge" if name_text=="Warsztat" else "upgrade"))
			print("PASS smith options")
			get_tree().quit()
			return
		hud.show_page("forge")
		if "--mastered" in args:
			await photo("forge_mastered")
			assert(not hud.craft_buttons[0].disabled)
			await pointer_press(hud.craft_buttons[0])
			await get_tree().create_timer(.6).timeout
			var slot=hud.stats.bag.find(Realm.C.LONG_AXE)
			assert(slot>=0 and hud.stats.ranks[slot]==8 and hud.stats.gold==36)
			assert(hud.stats.stock[55]==0 and hud.craft_buttons[0].disabled)
			print("PASS mastered recipe")
			get_tree().quit()
			return
		if "--upgrade-test" in args:
			hud.show_page("upgrade")
			var gloves=hud.stats.bag.find(11)
			var layout=hud.upgrade_layout()
			assert(layout.has(gloves))
			for index in layout:
				assert(Realm.C.D[(hud.stats.bag+hud.stats.gear)[index]][1]>=0)
			await photo("overlay_anvil")
			var pick=InputEventMouseButton.new()
			pick.button_index=MOUSE_BUTTON_LEFT
			pick.pressed=true
			pick.position=layout[gloves].get_center()
			hud._input(pick)
			assert(hud.main_slot==gloves)
			hud.choose_upgrade(hud.stats.bag.rfind(11))
			assert(hud.upgrade_button.disabled and hud.finish_button.visible)
			await pointer_press(hud.finish_button)
			assert(hud.tracking().needs=={25:1,60:1})
			await photo("upgrade_material")
			hud.toggle_finish()
			hud.choose_upgrade(gloves)
			var tunic=hud.stats.bag.find(2)
			hud.choose_upgrade(tunic)
			hud.choose_upgrade(hud.stats.bag.rfind(2))
			assert(not hud.upgrade_button.disabled and Realm.C.upgrade_chance(hud.stats.ranks[tunic])==40)
			await photo("upgrade_rank2")
			hud.choose_upgrade(tunic)
			hud.choose_upgrade(30)
			var copy_slot=hud.stats.bag.find(1)
			hud.choose_upgrade(copy_slot)
			await photo("upgrade_before")
			assert(not hud.upgrade_button.disabled)
			hud.upgrade_button.pressed.emit()
			await photo("upgrade_after")
			assert(hud.stats.ranks[30] in [0,1] and hud.stats.bag[copy_slot]==0 and hud.stats.gold==8)
			hud.show_page("bag")
			await photo("upgrade_bag")
			print("PASS ENet smith upgrade")
			get_tree().quit()
			return
		hud.bookmarks[0].pressed.emit()
		assert(hud.tracked_design()==hud.stats.offer[0])
		hud.show_page("hud")
		await photo("pinned07")
		hud.show_page("forge")
		hud.pins[0].pressed.emit()
		await get_tree().create_timer(.45).timeout
		assert(hud.stats.locks==1)
		await photo("smith")
		var before=hud.stats.offer
		hud.refresh.pressed.emit()
		await get_tree().create_timer(.45).timeout
		assert(hud.stats.gold==3 and hud.refresh.disabled and hud.stats.offer!=before)
		var next=hud.stats.offer
		hud.show_page("hud")
		hud.show_page("forge")
		await photo("smith_after")
		assert(next==hud.shown_items and next[0]==before[0] and hud.stats.locks==1)
		print("PASS workshop button, ENet price and persistent panel")
		get_tree().quit()
		return
	if "--gear-test" in args:
		hud.play()
		await get_tree().create_timer(1.5).timeout
		var s=hud.stats
		assert(s.satiety>62 and s.satiety<64)
		send("use",s.bag.find(17),17)
		await photo("aid")
		assert(hud.stats.bandage>0)
		hud.show_page("bag")
		await photo("wardrobe")
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.position=hud.slot(s.bag.find(6))+Vector2(12,12)
		click.pressed=true
		hud._input(click)
		assert(hud.drag==s.bag.find(6))
		await photo("compatibility")
		click.pressed=false
		hud._input(click)
		click.pressed=true
		click.double_click=true
		hud._input(click)
		await get_tree().create_timer(1.7).timeout
		assert(hud.stats.gear[0]==6 and hud.stats.gear[2]==0 and 9 in hud.stats.bag and hud.stats.hp>72)
		assert(hud.npc==4)
		hud.show_page("talk")
		await photo("malwa")
		assert(hud.mode=="talk")
		print("PASS equipment and aid")
		get_tree().quit()
		return
	if "--wolf-markers" in args:
		hud.play()
		view.pitch=-.35
		view.yaw=.46
		await get_tree().create_timer(1.6).timeout
		hud.toggle_tracking(["forge",14,1])
		hud.toggle_tracking(["meal",0,1])
		await photo("wolf_markers")
		var wolf=beasts[0].get_instance_id()
		assert(quest_markers.active[wolf].tiles.size()==4 and quest_markers.shown.has(wolf))
		hud.target=0
		await photo("wolf_selected")
		assert(quest_markers.shown.has(wolf))
		hud.show_page("map")
		hud.cycle_tracking()
		await photo("marker_map")
		assert(hud.tracked_design()==14)
		print("PASS wolf hunt, skinning, loot, selected target and map switching")
		get_tree().quit()
		return
	if "--focus-test" in args:
		hud.play()
		await get_tree().create_timer(1.5).timeout
		assert(quest_markers.active[beasts[0].get_instance_id()].tiles[-1][Vector2i(0,2)]==[UI.Task.STORY])
		await photo("story_hunt")
		await focus_test()
		return
	if "--intro" in args:
		hud.show_page("create")
		hud.random_name()
		hud.random_look()
		for i in 7:
			var before=hud.look
			hud.random_feature(i)
			assert(hud.look!=before)
		hud.reset_look()
		assert(hud.look==0)
		hud.random_look()
		await photo("newcomer")
		hud.create_hero(hud.field.text)
		hud.play()
		await get_tree().create_timer(1.).timeout
		await photo("arrival")
		hud.show_page("help")
		await photo("handbook")
		hud.tutorial(true)
		assert(hud.lessons.has("skip"))
		hud.tutorial(false)
		assert(not hud.lessons.has("skip"))
		print("PASS creator, introduction and help")
		get_tree().quit()
		return
	await photo("home")
	if "--sizes" in args: await capture_sizes("menu")
	for page in ["select","credits","create"]:
		hud.show_page(page)
		await photo(page)
	for i in 7: hud.cycle_look(i)
	await photo("custom")
	hud.create_hero("Oliwa")
	await get_tree().create_timer(.5).timeout
	for btn in hud.get_children():
		if btn is Button and btn.text=="G R A J":
			btn.pressed.emit()
			break
	await get_tree().create_timer(.75).timeout
	if not hud.active:
		get_tree().quit(1)
		return
	if "--sizes" in args: await capture_sizes("hud")
	if not await check_markets():
		push_error("Trade or loot selection failed")
		get_tree().quit(1)
		return
	for page in ["hud","bag","hero","forge","map"]:
		hud.show_page(page)
		await photo(page)
	hud.show_page("pause")
	get_tree().set_meta("returned",true)
	for btn in hud.get_children():
		if btn is Button and btn.text=="Wróć do menu głównego":
			btn.pressed.emit()
			return
	get_tree().quit(1)

var first_attack=0
func trial_join(p):
	var m=hud.mobs[5*trial]
	var s=hud.stats
	if m.hp<=0:
		print("TRIAL ",trial," time ",(clock-first_attack)/60.," hp ",s.hp)
		get_tree().quit()
		return
	if s.hp<=0:
		get_tree().quit(1)
		return
	var v=m.p-p
	var move=Vector2(v.x,v.z).normalized() if v.length()>2.04 else Vector2.ZERO
	var angle=atan2(v.x,v.z)
	view.yaw=angle-PI
	intent.rpc_id(1,move,false,false,false,angle)
	if not first_attack:
		first_attack=clock
		photo("enemy"+str(trial))
		later_photo()
	if v.length()<2.26 and clock%4==0 and s.lock<=0:
		send("skill",1 if s.cd[1]<=0 and (trial==1 or m.guard) and s.sp>30 else 0)

func journey(p):
	var move=Vector2.ZERO
	var s=hud.stats
	var angle=PI
	if stage==0:
		move=Vector2(1-p.x,1-p.z).normalized()
		if hud.npc==0:
			send("talk",0)
			stage=1
	elif stage==1 and s.chapter==7 and s.errands[0]==0:
		move=Vector2(2-p.x,-12-p.z).normalized()
		if hud.npc==3: send("talk",3)
	elif stage==1 and s.errands[0]==1 and not s.trust[3]:
		var delta=Realm.POS[3]-p
		angle=atan2(delta.x,delta.z)
		view.yaw=angle-PI
		if delta.length()>2.: move=Vector2(delta.x,delta.z).normalized()
		elif s.errands[3]<0: send("errand",3,0)
		elif s.errands[3]==1: send("errand",3,1)
		elif s.cd[0]<=0: send("skill",0)
	elif stage==1 and s.trust[3]:
		send("swap",s.bag.find(2),31)
		stage=2
	elif stage==2 and s.gear[1]!=2:
		if clock%12==0: send("swap",s.bag.find(2),31)
	elif stage==2 and s.gear[1]==2:
		move=Vector2(clampf(-p.x*2,-1,1),-1).normalized()
		if p.z< -16: stage=3
	elif stage==3:
		var v=hud.mobs[0].p-p
		angle=atan2(v.x,v.z)
		view.yaw=angle-PI
		if s.species[0]>0:
			stage=4
			print("NETWORK KILL ",s.xp," HP ",s.hp," time ",(clock-first_attack)/60.)
		elif v.length()>2.15: move=Vector2(v.x,v.z).normalized()
		elif clock%4==0 and s.cd[0]<=0:
			if not first_attack:
				first_attack=clock
				photo("wolf04")
			send("skill",0)
	elif stage==4:
		if not s.loot:
			print("PASS journey ",s.xp," ",s.gold," ",s.gear)
			get_tree().quit()
		else:
			var v=s.loot[0][0]-p
			if v.length()>2.: move=Vector2(v.x,v.z).normalized()
			elif clock%12==0: send("pickup",s.loot[0][3])
	intent.rpc_id(1,move,false,false,false,angle)

func capture_sizes(prefix):
	var viewport=SubViewport.new()
	viewport.world_3d=get_viewport().world_3d
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var cam=Camera3D.new()
	viewport.add_child(cam)
	var original=get_viewport().get_camera_3d()
	cam.fov=original.fov
	hud.get_parent().custom_viewport=viewport
	for res in [Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]:
		viewport.size=res
		viewport.size_2d_override=Vector2i(1280,720)
		viewport.size_2d_override_stretch=true
		cam.global_transform=original.global_transform
		await get_tree().create_timer(.25).timeout
		await RenderingServer.frame_post_draw
		var img=viewport.get_texture().get_image()
		assert(img.get_size()==res)
		img.save_png(ProjectSettings.globalize_path("res://../logs/"+prefix+str(res.x)+".png"))
	hud.get_parent().custom_viewport=get_viewport()
	viewport.queue_free()

func burst(point,color):
	if not hud.options[7]: return
	var sparks=CPUParticles3D.new()
	sparks.one_shot=true
	sparks.amount=25
	sparks.explosiveness=.98
	sparks.gravity=Vector3.DOWN*6
	sparks.lifetime=.48
	sparks.spread=180
	sparks.initial_velocity_min=1.
	sparks.initial_velocity_max=3.
	sparks.mesh=BoxMesh.new()
	sparks.mesh.size=Vector3(.034,.12,.034)
	var material=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color=color
	sparks.mesh.material=material
	sparks.position=point
	sparks.finished.connect(sparks.queue_free)
	add_child(sparks)

func later_photo():
	await get_tree().create_timer(2.5).timeout
	await photo("contact"+str(trial))
	if "--preview-foe" in args: get_tree().quit()

func pointer_press(btn):
	await get_tree().process_frame
	for pressed in [true,false]:
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.position=btn.get_global_rect().get_center()
		click.pressed=pressed
		get_viewport().push_input(click,true)
		await get_tree().process_frame

func click_panel(point):
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=point
	event.pressed=true
	hud._input(event)
	await get_tree().create_timer(.34).timeout

func check_markets():
	hud.show_page("loot")
	await photo("loot")
	await click_panel(Vector2(921,310))
	if 22 not in hud.stats.bag or 19 in hud.stats.bag or hud.stats.loot.size()!=3: return false
	send("pickup",0)
	await get_tree().create_timer(.38).timeout
	if not hud.stats.loot.is_empty() or 19 not in hud.stats.bag or hud.npc!=2: return false
	hud.show_page("talk")
	await photo("dialogue")
	hud.show_page("shop")
	await photo("store")
	await click_panel(Vector2(918,255))
	if 18 not in hud.stats.bag or hud.stats.gold!=18: return false
	hud.show_page("sale")
	await click_panel(Vector2(920,256))
	if not hud.confirm or hud.confirm[0]!=22 or hud.stats.gold!=18: return false
	await photo("confirm")
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_ENTER
	hud._input(key)
	await get_tree().create_timer(.38).timeout
	if 22 in hud.stats.bag or hud.stats.gold!=28: return false
	print("PASS selected loot, collect remaining, purchase and confirmed sale")
	return true

func focus_test():
	assert(hud.active and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED)
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_F9
	hud._input(key)
	assert(hud.mode=="settings" and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE)
	for child in hud.get_children():
		if child is Button and child.text.begins_with("Automatyczny atak"):
			child.pressed.emit()
			break
	assert(hud.auto_enabled)
	await photo("auto_settings")
	key.keycode=KEY_ESCAPE
	hud._input(key)
	await get_tree().create_timer(.25).timeout
	assert(hud.stats.auto_enabled and hud.stats.focus==-1 and hud.stats.pose==0)
	var motion=InputEventMouseMotion.new()
	motion.relative=Vector2(PI/view.sensitivity,0)
	view._input(motion)
	assert(abs(view.yaw+PI)<.01)
	var click=InputEventMouseButton.new()
	click.position=Vector2(640,360)
	click.pressed=true
	click.button_index=MOUSE_BUTTON_LEFT
	hud._input(click)
	await get_tree().create_timer(.23).timeout
	assert(hud.stats.pose==1 and hud.target==-1)
	await get_tree().create_timer(.8).timeout
	assert(hud.mobs[0].hp==145 and hud.stats.focus==-1 and hud.stats.pose==0)
	motion.relative=-motion.relative
	view._input(motion)
	hud._input(click)
	await get_tree().create_timer(1.38).timeout
	assert(hud.stats.focus==0 and hud.mobs[0].hp<127)
	var before=hud.hero
	var angle=view.yaw
	key.keycode=KEY_TAB
	hud._input(key)
	assert(view.yaw==angle)
	motion.relative=Vector2(PI/view.sensitivity,0)
	view._input(motion)
	await get_tree().create_timer(1.).timeout
	assert(hud.stats.pose==0 and hud.hero.distance_to(before)<.1 and hud.stats.focus==0)
	key.keycode=KEY_I
	hud._input(key)
	assert(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE)
	hud._input(click)
	var prior=view.yaw
	view._input(motion)
	await get_tree().create_timer(.3).timeout
	assert(hud.stats.pose==0 and hud.stats.focus==-1 and view.yaw==prior)
	hud._input(key)
	assert(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED)
	print("PASS setting, captured mouse, empty swing, hit without Tab, repeat, turn, panel and return")
	get_tree().quit()

@rpc("any_peer","reliable")
func store_material(k:int,amount:int,seq:int):
	var id=multiplayer.get_remote_sender_id()
	if not server or not actors.has(id) or not realm.users.has(id): return
	if not Realm.service(realm.users[id],"storage") or not Realm.T.at_depot(actors[id].position): return
	realm.transfer(id,k,amount,seq)

func cpu_ticks():
	var fields=FileAccess.open("/proc/self/stat",FileAccess.READ).get_line().split(" ")
	return int(fields[13])+int(fields[14])

func repair_wings():
	if terrain.chunks.has(4):
		var wreck=terrain.chunks[4].wreck
		if is_instance_valid(wreck): wreck.repair()
