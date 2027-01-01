extends SceneTree
const R=preload("res://scripts/realm.gd")
const C=R.C
func snow_loot():
	var server=R.new()
	server.persistent=false
	assert(server.add(1,"snow","Test"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=R.POS[5]
	preload("res://scripts/test_progress.gd").at_step(u,15)
	var snow=R.Book.Attribute.SNOWMAN
	var indexes=server.mobs.filter(func(m): return R.Book.family(m.kind)==snow)
	assert(indexes)
	var rolls=20000
	seed(781)
	for variant in R.Book.VARIANTS.size():
		if R.Book.attribute(variant,"family")!=snow: continue
		var odds=C.DROPS[R.Book.VARIANTS[variant].kind]
		assert(odds[C.SEAL]>=.10 and odds[75]>=.012 and odds[C.SEAL]>odds[75])
		var seals=0
		var orbs=0
		var together=[]
		for trial in rolls:
			var loot=server.roll_loot(variant)
			var seal=loot.has([C.SEAL,1])
			var orb=loot.has([75,1])
			seals+=int(seal)
			orbs+=int(orb)
			if seal and orb: together=loot
		assert(absf(float(seals)/rolls-odds[C.SEAL])<.01 and absf(float(orbs)/rolls-odds[75])<.004)
		assert(together)
		u.seal_quest=0
		for k in [C.SEAL,75]:
			if k in u.bag: server.take(u,u.bag.find(k))
		server.spawn_loot(1,body.position,[[C.SEAL,1],[75,1]],variant)
		assert(u.loot.size()==1 and u.loot[0][1]==75)
		u.loot.clear()
		server.action(1,body,"seal_quest",0,0)
		assert(u.seal_quest==1)
		server.spawn_loot(1,body.position,together,variant)
		assert(server.collect(1,body.position,0,0) and C.SEAL in u.bag and 75 in u.bag and not u.loot)
		print("PASS snow loot: ",indexes.size()," spawns, ",seals," seals, ",orbs," orbs / ",rolls," independent rolls")
	assert(server.add(2,"full","Test"))
	var full=server.users[2]
	full.seal_quest=1
	assert(server.give(full,1,full.bag.count(0)))
	server.spawn_loot(2,body.position,[[C.SEAL,1]],R.Book.primary[indexes.front().kind])
	assert(server.collect(2,body.position,0,0) and full.loot.size()==1 and C.SEAL not in full.bag)
	server.spawn_loot(2,body.position,[[C.SEAL,1]])
	assert(full.loot.size()==1)
	full.seal_quest=0
	server.take(full,full.bag.find(1))
	server.collect(2,body.position,0)
	assert(not full.loot and C.SEAL not in full.bag)
	full.seal_quest=1
	server.spawn_loot(2,body.position,[[C.SEAL,3]])
	assert(server.collect(2,body.position,0) and not full.loot and full.bag.count(C.SEAL)==1)
	print("PASS full bag leaves seal available for manual pickup")
	server.spawn_loot(1,body.position,[[C.SEAL,1]])
	assert(not u.loot)
	server.inventory(1,"use",u.bag.find(C.SEAL),C.SEAL)
	assert(u.seal_quest==3 and not u.orb_open and C.SEAL not in u.bag)
	server.spawn_loot(1,body.position,[[C.SEAL,1]])
	assert(not u.loot)
	server.action(1,body,"seal_quest",3,0)
	server.spawn_loot(1,body.position,[[C.SEAL,1]])
	assert(not u.loot)
	assert(u.seal_quest==2 and u.orb_open and 75 in u.bag)
	assert(server.add(3,"legacy","Test"))
	var legacy=server.users[3]
	preload("res://scripts/test_progress.gd").at_step(legacy,15)
	assert(server.give(legacy,C.SEAL))
	server.action(3,body,"seal_quest",0,0)
	assert(R.seal_ready(legacy))
	server.spawn_loot(3,body.position,[[C.SEAL,1]])
	assert(not legacy.loot)
	server.action(3,body,"seal_quest",1,0)
	assert(legacy.orb_open and legacy.seal_quest==2 and C.SEAL not in legacy.bag)
	print("PASS legacy seal accepted directly at Witosz")
	body.free()
	print("PASS stage, full bag, cancellation, restart, seal use and report to Witosz")

const Fixture=preload("res://scripts/test_progress.gd")
const Motor=preload("res://scripts/motor.gd")

func milestones():
	var r=R.new()
	var body=Motor.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(r.add(1,key,"Test"))
	var u=r.users[1]
	assert(u.level==1 and u.regions==[0] and u.completed==[0])
	u.order_book.explore(u,1,"0,8")
	assert(1 in u.regions and 1 not in u.completed)
	assert(r.gain(1,500,0)==100 and r.gain(1,100,0)==0 and u.level==1)
	assert(r.save_user(1) and r.add(1,key,"Test"))
	u=r.users[1]
	assert(u.xp==100 and u.level==1 and u.completed==[0])
	Fixture.at_step(u,13)
	body.position=R.POS[5]
	assert(r.give(u,C.SEAL)) # Legacy pre-quest seal.
	r.spawn_loot(1,body.position,[[75,1]],5)
	assert(r.collect(1,body.position,0,0))
	r.action(1,body,"seal_quest",0,0)
	assert(R.seal_ready(u))
	r.action(1,body,"seal_quest",1,0)
	assert(u.seal_quest==2 and u.orb_open and C.SEAL not in u.bag and u.completed==[0])
	r.inventory(1,"swap",u.bag.find(75),u.ranks.size())
	assert(u.completed==[0,1] and u.level==2 and u.xp==100)
	r.inventory(1,"swap",u.bag.find(0),u.ranks.size())
	assert(not u.orb and u.completed==[0,1])
	assert(r.events.filter(func(e): return e[1]=="region").size()==1)
	r.events.clear()
	assert(r.add(1,key,"Test") and not r.events)
	u=r.users[1]
	assert(u.completed==[0,1] and u.level==2)
	Fixture.at_step(u,15)
	u.quests[15]=1
	body.position=R.POS[0]
	r.action(1,body,"report",0,15)
	assert(u.chapter==5 and u.completed==[0,1])
	assert(R.reporter(u)==0)
	r.action(1,body,"report",0,5)
	assert(u.chapter==6 and u.completed==[0,1,3] and u.level==3)
	assert(r.gain(1,1000,0)>=0 and u.level==3 and u.xp==480)
	var data=JSON.parse_string(FileAccess.get_file_as_string(u.path))
	for field in ["level","completed","orb_used","origins"]: data.erase(field)
	data.errands.resize(10)
	data.xp=2700
	data.seal_quest=1
	data.orb_open=0
	var f=FileAccess.open(u.path,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	assert(r.add(1,key,"Test"))
	u=r.users[1]
	assert(u.level==6 and u.completed==[0,3] and u.xp==2700)
	assert(not r.gain(1,500,0) and u.xp==2700)
	body.position=R.POS[5]
	r.action(1,body,"seal_quest",1,0)
	assert(not u.orb_open)
	r.spawn_loot(1,body.position,[[C.SEAL,1]],5)
	assert(r.collect(1,body.position,0,0) and R.seal_ready(u))
	r.action(1,body,"seal_quest",1,0)
	r.inventory(1,"swap",u.bag.find(75),u.ranks.size())
	assert(u.completed==[0,3,1] and u.level==6)
	r.persistent=false
	assert(r.add(2,"other","Nowa"))
	var other=r.users[2]
	Fixture.at_step(other,13)
	other.orb_open=1
	other.orb=75
	other.orb_used=1
	r.action(2,body,"seal_quest",0,0)
	assert(other.completed==[0,1] and other.level==1 and not other.xp)
	body.free()
	print("PASS XP cap, prior and new seal, socket, reports, both orders, individual progress, legacy XP and reload")

func journey_gear():
	var r=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(r.add(1,key,"Test"))
	var u=r.users[1]
	Fixture.at_step(u,11,3)
	assert(not R.side(u,0))
	Fixture.at_step(u,3,3)
	assert(R.extra_errand(u,0) and C.WALKER_BOOTS not in R.shop_items(u,2))
	var body=Motor.new()
	body.position=R.POS[0]
	r.action(1,body,"errand",0,R.side_token(u,0))
	assert(r.give(u,51) and R.ready_side(u,0))
	var token=R.side_token(u,0)
	for i in 2: r.action(1,body,"errand",0,token)
	assert(51 not in u.bag and 12 in u.bag and u.bag.count(C.WALKER_BOOTS)==1 and R.contracts(u,0))
	assert(C.WALKER_BOOTS in R.shop_items(u,2))
	var boots=u.bag.size()+5
	r.inventory(1,"swap",u.bag.find(12),boots)
	assert(u.armor==1 and u.sprint_cost==7)
	r.inventory(1,"swap",u.bag.find(C.WALKER_BOOTS),boots)
	assert(u.armor==0 and u.movement_bonus==10 and u.sprint_cost==11 and 12 in u.bag)
	assert(r.add(1,key,"Test"))
	u=r.users[1]
	assert(u.movement_bonus==10 and not R.side(u,0))
	r.tick(.01,{1:body})
	assert(is_equal_approx(body.movement_scale,1.1))
	u.gold=100
	r.trade(1,"buy",2,C.WALKER_BOOTS)
	var second=u.bag.find(C.WALKER_BOOTS)
	assert(second>=0)
	r.upgrade(1,(C.WALKER_BOOTS*u.ranks.size()+boots)*u.bag.size()+second,u.smith_seq)
	assert(C.WALKER_BOOTS not in u.bag and u.movement_bonus==10 and 12 in u.bag)
	r.inventory(1,"swap",u.bag.find(0),boots)
	assert(not u.movement_bonus)
	body.free()
	print("PASS errand, no duplicate, alternative boots, modifiers, reload, movement, shop and upgrade")

func _initialize():
	if "--clusters" in OS.get_cmdline_user_args():
		milestones()
		journey_gear()
		quit()
		return
	if "--snow" in OS.get_cmdline_user_args():
		snow_loot()
		quit()
		return
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(server.add(1,key,"Sarna"))
	var u=server.users[1]
	var legacy=JSON.parse_string(FileAccess.get_file_as_string(u.path))
	for field in ["orb_open","passive","orb"]: legacy.erase(field)
	legacy.stock.resize(74)
	legacy.mastered.resize(74)
	var file=FileAccess.open(u.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	assert(server.add(1,key,"Sarna"))
	u=server.users[1]
	assert(u.orb==0 and not u.orb_open and not u.passive)
	var body=preload("res://scripts/motor.gd").new()
	u.peace=0.
	server.action(1,body,"assign_passive",1,0)
	assert(not u.passive)
	u.level=4
	u.xp=480
	u.gear[1]=71
	u.ranks[31]=4
	u.gear[0]=C.LONG_AXE
	u.quality[30]=87
	server.recalc(u)
	var base=u.maxhp
	var protection=u.armor
	server.action(1,body,"assign_passive",1,0)
	assert(u.passive==1)
	assert(server.give(u,76) and server.give(u,C.SEAL))
	var second=u.bag.find(76)
	server.inventory(1,"swap",second,u.ranks.size())
	assert(not u.orb and 76 in u.bag)
	server.inventory(1,"use",u.bag.find(C.SEAL),C.SEAL)
	assert(u.orb_open and not u.orb and u.maxhp==base and C.SEAL not in u.bag)
	assert(server.give(u,75))
	server.inventory(1,"swap",u.bag.find(75),u.ranks.size())
	assert(u.orb==75 and u.maxhp==base+36)
	u.hp=1
	for k in [7,1,C.LONG_AXE]:
		u.gear[0]=k
		server.recalc(u)
		assert(is_equal_approx(u.passive_hit/C.interval(k),u.maxhp*.01))
	u.peace=1.
	server.action(1,body,"assign_passive",2,0)
	assert(u.passive==1)
	u.peace=0.
	server.inventory(1,"swap",second,u.ranks.size())
	assert(u.orb==76 and u.bag[second]==75 and u.maxhp==base and u.armor==protection+2)
	server.action(1,body,"assign_passive",2,0)
	assert(u.armor==protection and is_equal_approx(u.passive_hit/C.interval(C.LONG_AXE),2.9))
	var m=server.mobs[0]
	body.position=m.p+Vector3.BACK
	u.hp=u.maxhp
	server.hurt(m,u,body)
	assert(u.hp==base-16+u.armor)
	var swing={"weapon":C.LONG_AXE,"dir":PI,"target":0,"heavy":false}
	u.combo=1
	u.crit=0
	u.attack=swing
	var bonus=u.passive_hit
	u.passive_hit=0.
	seed(513)
	server.strike(1,body)
	var first=m.max-m.hp
	u.passive_hit=bonus
	u.attack=swing
	seed(513)
	server.strike(1,body)
	assert(first>0 and m.max-m.hp-2*first in [floori(bonus),ceili(bonus)])
	assert(server.add(2,key,"Sarna"))
	var v=server.users[2]
	assert(v.passive==2 and v.orb==76 and v.orb_open and v.quality[30]==87 and v.ranks[31]==4)
	server.inventory(2,"swap",v.ranks.size(),v.bag.find(0))
	assert(not v.orb and v.orb_open and 76 in v.bag)
	server.trade(2,"buy",1,77)
	v.gold=18
	server.trade(2,"buy",1,77)
	assert(v.gold==18 and 77 not in v.bag)
	assert(server.give(v,77))
	server.inventory(2,"swap",v.ranks.size(),v.bag.find(77))
	assert(v.crit==13 and v.gold==18)
	assert(C.DROPS[5][C.SEAL]==C.SNOW_SEAL_CHANCE and not C.material(C.SEAL))
	for k in [74,75,76,77]:
		assert(load(C.file(k,"png")) and load(C.file(k,"glb")))
	DirAccess.remove_absolute(u.path)
	body.free()
	print("PASS passive scaling, actual armor loss, unlock, exchange, persistence and gear")
	quit()
