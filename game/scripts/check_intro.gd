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
	r.give(u,25)
	p.position=r.POS[4]
	r.action(1,p,"brew",0,0)
	assert(25 in u.bag)
	u.chapter=4
	r.action(1,p,"brew",0,0)
	assert(25 in u.bag and not u.tonic_known)
	u.hp=60
	r.action(1,p,"use",u.bag.find(17),17)
	assert(u.hp==100 and u.tonic_known and u.cd[3]==15.)
	var stock=u.qty[u.bag.find(17)]
	r.action(1,p,"brew",0,0)
	assert(25 not in u.bag and u.qty[u.bag.find(17)]==stock+3)
	print("PASS letter, practice, dodge, shield removal, disengage and gradual healing")
	p.free()
	quit()
