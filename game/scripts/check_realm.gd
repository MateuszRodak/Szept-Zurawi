extends SceneTree
const Realm=preload("res://scripts/realm.gd")
const C=preload("res://scripts/catalog.gd")
var passed=true
var p=preload("res://scripts/motor.gd").new()
var actors={7:p}

func check(condition,title):
	if not condition:
		push_error(title)
		passed=false
	else: print("OK ",title)

func session():
	var r=Realm.new()
	r.persistent=false
	r.add(7,"test","Kurier")
	p.position=Vector3.ZERO
	p.facing=PI
	p.command=Vector2.ZERO
	return r

func combat():
	var r=session()
	var u=r.users[7]
	var m=r.mobs[0]
	p.position=Vector3(0,0,-17)
	m.p=Vector3(0,0,-19)
	r.action(7,p,"skill",0,0)
	check(m.hp==145 and u.sp==93,"prepare and cost")
	r.action(7,p,"skill",0,0)
	check(u.sp==93,"recovery lock")
	r.tick(.26,actors)
	var hit=C.damage_range(1,u.power,1,false,u.quality[30])
	var scale=1.5 if r.events.back()[4] else 1.
	check(145-m.hp>=roundi(hit.x*scale) and 145-m.hp<=roundi(hit.y*scale),"impact")
	r.tick(.7,actors)
	m.p=Vector3(0,0,-15.2)
	r.action(7,p,"skill",0,0)
	var hp=m.hp
	r.tick(.27,actors)
	check(m.hp==hp,"reject rear hit")
	r.tick(.65,actors)
	p.position=Vector3(0,0,-17)
	m.p=Vector3(0,0,-19)
	r.action(7,p,"skill",0,0)
	r.routes.add_box(Vector3(0,1,-18),Vector3(1,2,.4))
	r.tick(.27,actors)
	check(m.hp==hp,"wall stops strike")
	var other=session()
	var player=other.users[7]
	p.position=Vector3(0,0,-18)
	var wolf=other.mobs[0]
	wolf.p=Vector3(0,0,-20)
	player.gear[2]=9
	other.recalc(player)
	wolf.yaw=0.
	player.block=true
	other.hurt(wolf,player,p)
	# Ambush raises the opening hit from 13 to 16. The basic shield absorbs 72%.
	check(player.reduction==72 and player.hp==115 and player.sp==90,"directional guard")
	p.facing=0.
	other.hurt(wolf,player,p)
	check(player.hp==102,"unprotected back")
	player.block=false
	other.action(7,p,"skill",2,0)
	other.hurt(wolf,player,p)
	check(player.hp==102 and player.sp==68,"dodge window")
	player.roll=0
	player.hp=1
	other.hurt(wolf,player,p)
	check(player.dead>0,"death")
	other.tick(4.1,actors)
	check(player.hp==120 and p.position.z==4,"respawn")
	for k in [1,3,5,6,7,8]:
		var duel=session()
		var hero=duel.users[7]
		hero.gear[0]=k
		var victim=duel.mobs[0]
		p.position=Vector3(0,0,-17)
		victim.p=p.position+Vector3(0,0,-C.WEAPONS[k][1]+.05)
		duel.action(7,p,"skill",0,0)
		duel.tick(C.WEAPONS[k][3]+.01,actors)
		check(victim.hp<145,"weapon "+str(k))

func logistics():
	var r=session()
	r.add(8,"other","Inny")
	var u=r.users[7]
	r.spawn_loot(7,p.position,[[19,2],[20,1]])
	r.spawn_loot(7,Vector3.RIGHT,[[22,1],[18,2]])
	var token=u.loot[2][3]
	r.collect(8,p.position,token)
	check(r.users[8].bag.find(22)==-1 and u.loot.size()==4,"private tokens")
	r.collect(7,Vector3(0,0,4),token)
	check(u.loot.size()==4,"pickup distance")
	r.collect(7,p.position,token)
	r.collect(7,p.position,token)
	check(u.loot.size()==3 and 22 in u.bag and not 19 in u.bag and u.qty[u.bag.find(22)]==1,"selected loot once")
	r.collect(7,p.position,0)
	check(u.loot.is_empty() and u.qty[u.bag.find(18)]==2,"nearby stacks")
	for i in 30: r.give(u,1)
	r.spawn_loot(7,p.position,[[24,1],[19,2]])
	r.collect(7,p.position,0)
	check(u.loot.size()==1 and u.qty[u.bag.find(19)]==4,"full bag partial collect")
	r.users.erase(8)
	r.now+=121
	r.tick(.02,actors)
	check(u.loot.is_empty(),"expiry")
	p.position=r.POS[2]
	preload("res://scripts/test_progress.gd").at_step(u,1)
	var chosen=u.bag.find(22)
	r.action(7,p,"sell",chosen,19)
	check(u.gold==0 and 22 in u.bag,"stale sale")
	r.action(7,p,"sell",chosen,22)
	check(u.gold==C.price(22) and not 22 in u.bag,"sell chosen")
	var rolls=[0,0,0]
	for k in 3:
		var drops=0
		for i in 10000:
			var loot=C.roll(k)
			if not loot.is_empty(): rolls[k]+=1
			for item in loot:
				if C.D[item[0]][1]>=0: drops+=1
				if item[0]==5: passed=false
		check(rolls[k]>1000 and rolls[k]<9500 and (drops==0 if k==0 else drops<1500),"drop category "+str(k))
		print("rolls ",rolls[k]," equipment ",drops)

func report(r,u):
	var owner=Realm.reporter(u)
	if owner<0: return
	p.position=r.POS[owner]
	r.action(7,p,"report",owner,u.chapter)

func campaign():
	var r=session()
	var u=r.users[7]
	p.position=Vector3(0,0,9)
	r.action(7,p,"talk",0,0)
	check(u.gold==0,"NPC range")
	p.position=r.POS[0]
	r.action(7,p,"talk",0,0)
	r.action(7,p,"talk",0,0)
	p.position=r.POS[3]
	r.action(7,p,"talk",3,0)
	p.position=r.POS[0]
	r.action(7,p,"errand",0,1)
	check(u.gold==5 and u.xp==25 and u.trust[0]==1 and 26 not in u.bag,"letter once")
	preload("res://scripts/test_progress.gd").at_step(u,1)
	r.give(u,2)
	r.action(7,p,"swap",0,30)
	check(u.gear[0]==1,"reject invalid gear")
	r.action(7,p,"swap",0,31)
	check(u.armor==2,"equip")
	for i in [0,1,5,6,7,14,15,10]:
		if i==14:
			p.position=r.POS[5]
			r.action(7,p,"talk",5,0)
		r.assists[i][7]=r.now
		r.mobs[i].hp=0
		r.defeat(i)
		report(r,u)
		var limits=r.RESPAWN[r.mobs[i].kind]
		check(r.senses[i].respawn>=limits[0] and r.senses[i].respawn<=limits[1],"respawn range "+str(i))
	for i in [r.mobs.find_custom(func(m): return m.kind==2 and r.echo_target(m)),r.mobs.find_custom(func(m): return m.kind==7 and r.echo_target(m))]:
		r.assists[i][7]=r.now
		r.defeat(i)
		report(r,u)
	p.position=Realm.Hex.MEMORIAL+Vector3.BACK*2
	r.action(7,p,"ledger",4,0)
	report(r,u)
	p.position=r.POS[0]
	r.action(7,p,"talk",0,0)
	check(u.chapter==6 and u.level>=5 and not 27 in u.bag,"story and progression")
	p.position=r.POS[1]
	r.action(7,p,"buy",1,9)
	r.action(7,p,"swap",u.bag.find(9),32)
	r.give(u,6)
	r.action(7,p,"swap",u.bag.find(6),30)
	check(u.gear[2]==0 and u.gear[0]==6 and 9 in u.bag,"two-handed exchange")
	r.tick(181.,actors)
	check(r.mobs[10].hp==320,"enemy respawn")
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	var path="user://hero-"+key.sha256_text()+".json"
	u.path=path
	r.persistent=true
	r.save_user(7)
	var again=Realm.new()
	check(again.add(8,key,"Tester") and again.users[8].bag==u.bag and again.users[8].gear==u.gear and again.users[8].quests==u.quests and again.users[8].qty==u.qty,"save reload")
	check(again.users[8].chapter==Realm.STORY_END and Realm.STORY_ORDER.all(func(id): return Realm.passed(again.users[8],id)),"all story steps retained by ID")
	DirAccess.remove_absolute(path)

func migration():
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	var path="user://hero-"+key.sha256_text()+".json"
	var bag=[]
	bag.resize(30)
	bag.fill(0)
	bag[3]=3
	var old={"xp":450,"gold":92,"title":"Weteran","bag":bag,"gear":[5,4],"quests":[1,5,5,1,1]}
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var r=Realm.new()
	check(r.add(7,key,"test"),"legacy profile")
	var u=r.users[7]
	check(u.gear[10]==4 and u.gear[0]==5 and u.qty[3]==1 and u.chapter==12 and u.gold==92 and u.xp==450,"preserve legacy gear")
	r.save_user(7)
	check(FileAccess.get_file_as_string(path+".v03")==JSON.stringify(old),"unchanged backup")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".v03")
	DirAccess.remove_absolute(path+".pre_survival")

func navigation():
	var r=session()
	var nav=r.routes
	check(nav.safe(Vector3.ZERO) and not nav.safe(Vector3(21,0,0)),"safe polygon")
	var pos=Vector3(0,0,-23)
	var goal=Vector3(0,0,-17)
	nav.add_box(Vector3(0,0,-20),Vector3(2,2,1))
	for i in 140:
		var next=nav.step(pos,goal,.08)
		if not nav.clear(pos,next): passed=false
		pos=next
	check(pos.distance_to(goal)<.3,"route around obstacle")
	for k in range(1,28):
		check(ResourceLoader.exists(C.file(k,"png")) and ResourceLoader.exists(C.file(k,"glb")),"asset "+str(k))

func _initialize():
	seed(8491)
	root.add_child(p)
	combat()
	logistics()
	campaign()
	migration()
	navigation()
	quit(0 if passed else 1)
