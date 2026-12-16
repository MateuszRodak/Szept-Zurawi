extends SceneTree
func _initialize():
	var r=preload("res://scripts/realm.gd").new()
	r.persistent=false
	assert(r.add(1,"sample","Luba"))
	var u=r.users[1]
	var p=preload("res://scripts/motor.gd").new()
	var actors={1:p}
	p.position=r.POS[0]
	r.action(1,p,"talk",0,0)
	assert(u.delivery==1 and u.chapter==0 and 26 in u.bag)
	p.position=r.POS[3]+Vector3.BACK*1.25
	p.facing=PI
	r.action(1,p,"talk",3,0)
	assert(u.chapter==1 and 2 in u.bag and 26 not in u.bag)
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
	assert(u.hp==60)
	u.peace=5.
	r.action(1,p,"use",u.bag.find(17),17)
	assert(u.hp==60 and u.bandage==2.5 and u.cd[3]==90.)
	r.sustain(1,2.5)
	assert(u.hp==96 and 17 in u.bag)
	r.give(u,21)
	r.give(u,38)
	r.action(1,p,"cook",1,0)
	assert(31 in u.bag and 21 not in u.bag)
	u.satiety=12.
	r.action(1,p,"use",u.bag.find(31),31)
	assert(u.hp==96 and u.satiety==82.)
	p.position=r.C.PATCH
	r.tick(.1,actors)
	r.collect(1,p.position,0)
	assert(38 in u.bag and 28 in u.bag and u.herbal==1)
	p.position=r.POS[4]
	r.action(1,p,"cook",2,0)
	assert(32 in u.bag and u.herbal==2)
	print("PASS provisions, herbal quest, letter, practice, dodge, shield removal, disengage and gradual healing")
	p.free()
	quit()
