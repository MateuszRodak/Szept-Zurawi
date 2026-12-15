extends SceneTree
func _initialize():
	var r=preload("res://scripts/realm.gd").new()
	r.persistent=false
	assert(r.add(42,"probe","Mila"))
	var u=r.users[42]
	assert(17 not in u.bag)
	var p=preload("res://scripts/motor.gd").new()
	p.position=r.mobs[0].p+Vector3.BACK*2
	p.last_input=Time.get_ticks_msec()
	u.level=2
	r.focus_on(42,p,0)
	r.pursue(42,p,u,.016)
	assert(u.attack.target==0 and not u.attack.heavy)
	r.action(42,p,"skill",1,0)
	assert(u.queued==1)
	r.tick(.71,{42:p})
	assert(u.attack.heavy and u.queued==-1)
	r.tick(1.11,{42:p})
	assert(u.pose==1)
	r.action(42,p,"skill",2,0)
	assert(u.roll>0 and u.attack.is_empty())
	p.command=Vector2.LEFT
	r.tick(.016,{42:p})
	assert(u.focus==-1)
	print("PASS queued heavy, dodge cancel and manual takeover")
	p.free()
	quit()
