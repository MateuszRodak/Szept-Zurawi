extends SceneTree
const R=preload("res://scripts/realm.gd")

func check_saved_side_quests(body):
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	var old=R.new()
	assert(old.add(1,key,"Test"))
	var u=old.users[1]
	# Pre-fix v5 character with both quests already accepted before the first delivery.
	u.toll=1
	u.herbal=1
	assert(old.give(u,38) and old.save_user(1))
	var data=JSON.parse_string(FileAccess.get_file_as_string(u.path))
	preload("res://scripts/test_progress.gd").as_v5(data)
	var f=FileAccess.open(u.path,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	var server=R.new()
	assert(server.add(2,key,"Test"))
	u=server.users[2]
	assert(u.herbal==1 and u.toll==1 and R.story_target(u,"bell")==-1)
	body.position=R.Hex.MEMORIAL+Vector3.BACK*2
	server.action(2,body,"ledger",4,0)
	assert(u.toll==1 and server.near_record(u,body.position)!=4)
	body.position=R.POS[0]
	server.action(2,body,"talk",0,0)
	assert(u.chapter==7 and R.doing(u,4,"deliver"))
	body.position=R.POS[4]
	server.action(2,body,"errand",4,1)
	assert(u.herbal==1 and 38 in u.bag and 32 not in u.bag)
	u.stock[38]=3
	body.position=R.POS[0]
	server.action(2,body,"errand",4,1)
	assert(u.herbal==1 and u.stock[38]==3)
	body.position=R.POS[4]
	var path=u.path
	u.path=path+"/fail"
	server.action(2,body,"errand",4,1)
	assert(u.herbal==1 and 38 in u.bag and u.stock[38]==3 and 32 not in u.bag)
	u.path=path
	for i in 2: server.action(2,body,"errand",4,1)
	assert(u.herbal==2 and 38 not in u.bag and u.stock[38]==2 and u.qty[u.bag.find(32)]==1)
	var again=R.new()
	assert(again.add(3,key,"Test"))
	u=again.users[3]
	again.action(3,body,"errand",4,1)
	assert(u.herbal==2 and u.stock[38]==2 and 32 in u.bag and u.qty[u.bag.find(32)]==1)
	preload("res://scripts/test_progress.gd").at_step(u,15)
	assert(R.story_target(u,"bell")==4)
	body.position=R.Hex.MEMORIAL+Vector3.BACK*2
	again.action(3,body,"ledger",4,0)
	assert(u.toll==2)
	DirAccess.remove_absolute(path)
	print("PASS saved side quests, gated bell, mixed stock, distance, failed save and single payout")

func _initialize():
	var r=preload("res://scripts/realm.gd").new()
	r.persistent=false
	assert(r.add(1,"sample","Luba"))
	var u=r.users[1]
	var p=preload("res://scripts/motor.gd").new()
	var actors={1:p}
	p.position=r.POS[0]
	r.action(1,p,"talk",0,0)
	assert(u.delivery==1 and u.chapter==7 and 26 in u.bag)
	p.position=r.POS[3]+Vector3.BACK*1.25
	p.facing=PI
	r.action(1,p,"talk",3,0)
	assert(not u.trust[0] and R.ready_side(u,0) and 26 not in u.bag)
	r.action(1,p,"errand",3,0)
	r.action(1,p,"skill",0,-1)
	r.tick(.26,actors)
	assert(not u.practice and not u.trust[3] and 2 not in u.bag)
	r.action(1,p,"errand",3,1)
	assert(u.trust[3] and 2 in u.bag)
	r.tick(1.,actors)
	r.action(1,p,"skill",0,-1)
	r.tick(.26,actors)
	assert(u.practice>1.)
	r.tick(1.25,actors)
	r.action(1,p,"skill",2,-1)
	assert(u.trained==1 and u.practice==0.)
	r.tick(.6,actors)
	u.guard=true
	p.last_input=Time.get_ticks_msec()
	r.tick(.02,actors)
	assert(not u.block)
	u.gear[2]=9
	r.tick(.02,actors)
	assert(u.block)
	r.inventory(1,"swap",32,u.bag.find(0))
	assert(not u.block and u.gear[2]==0)
	var m=r.mobs[0]
	m.p=m.home
	m.hp=60
	p.position=m.home+Vector3.BACK*3.
	r.tick(.1,actors)
	assert(r.senses[0].target==1)
	p.position=Vector3(0,0,-13)
	for i in 35: r.tick(.1,actors)
	assert(m.hp==60)
	for i in 55: r.tick(.1,actors)
	assert(m.hp>60 and m.hp<m.max)
	p.position=r.POS[4]
	u.hp=60
	r.action(1,p,"talk",4,0)
	assert(u.hp==60 and u.herbal==0)
	preload("res://scripts/test_progress.gd").learn(u,2)
	r.action(1,p,"errand",4,0)
	assert(u.herbal==1)
	u.peace=5.
	r.action(1,p,"use",u.bag.find(17),17)
	assert(u.hp==60 and u.bandage==2.5 and u.cd[3]==0.)
	r.sustain(1,2.5)
	assert(u.hp==96 and u.cd[3]==90. and 17 in u.bag)
	p.position=r.C.PATCH
	r.tick(.1,actors)
	r.collect(1,p.position,0)
	assert(38 in u.bag and 28 in u.bag and u.herbal==1)
	p.position=r.POS[4]
	r.action(1,p,"errand",4,1)
	assert(32 in u.bag and 38 not in u.bag and u.herbal==2)
	r.give(u,21)
	r.give(u,38)
	r.action(1,p,"cook",1,0)
	assert(31 in u.bag and 21 not in u.bag)
	u.satiety=12.
	r.action(1,p,"use",u.bag.find(31),31)
	assert(u.hp==96 and u.satiety==82.)
	assert(r.give(u,38,2))
	r.action(1,p,"cook",2,0)
	assert(u.qty[u.bag.find(32)]==2 and 38 not in u.bag and u.herbal==2)
	# A full bag must not consume ingredients from storage if the reward won't fit.
	assert(r.add(2,"full","Test"))
	var full=r.users[2]
	preload("res://scripts/test_progress.gd").at_step(full,7,0)
	preload("res://scripts/test_progress.gd").learn(full,2)
	assert(r.give(full,1,full.bag.count(0)))
	full.stock[38]=2
	r.action(2,p,"errand",4,0)
	r.action(2,p,"errand",4,1)
	assert(full.herbal==1 and full.stock[38]==2 and 32 not in full.bag)
	r.take(full,full.bag.find(1))
	r.action(2,p,"errand",4,1)
	assert(full.herbal==2 and full.stock[38]==0 and 32 in full.bag)
	check_saved_side_quests(p)
	print("PASS provisions, herbal quest, letter, practice, dodge, shield removal, disengage and gradual healing")
	p.free()
	quit()
