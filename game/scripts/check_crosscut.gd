extends SceneTree
const R=preload("res://scripts/realm.gd")
const T=preload("res://scripts/resources.gd")

func _initialize():
	run.call_deferred()

func run():
	var r=R.new()
	var terrain=preload("res://scripts/terrain.gd").new()
	root.add_child(terrain)
	terrain.routes=r.routes
	terrain.build(false)
	assert(terrain.fellable.size()==6,str(terrain.fellable.keys()))
	var index=terrain.fellable.keys()[0]
	terrain.refresh_sites([index])
	var collider=terrain.fellable[index].body.get_child(0)
	assert(is_equal_approx(collider.shape.size.y,.38))
	terrain.refresh_sites([])
	assert(collider.shape.size.y==4.)
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	assert(r.add(1,key,"Próba"))
	var body=preload("res://scripts/motor.gd").new()
	root.add_child(body)
	r.action(1,body,"dispatch",0,0)
	assert(r.users[1].dispatch==0)
	body.position=T.CACHE+Vector3.LEFT*1.6
	r.action(1,body,"dispatch",0,0)
	assert(r.users[1].dispatch==0)
	preload("res://scripts/test_progress.gd").at_step(r.users[1],3)
	r.action(1,body,"dispatch",0,0)
	assert(r.users[1].dispatch==1)
	var again=R.new()
	assert(again.add(2,key,"Próba"))
	var u=again.users[2]
	assert(u.dispatch==1)
	var gold=u.gold
	body.position=R.POS[1]
	again.action(2,body,"talk",1,0)
	body.position=T.CACHE
	again.action(2,body,"dispatch",1,0)
	assert(u.dispatch==1 and u.gold==gold)
	body.position=R.POS[1]+Vector3.BACK*2
	for i in 2: again.action(2,body,"dispatch",1,0)
	assert(u.dispatch==2 and u.gold==gold+12)
	r.world_path="user://patch-"+key+".json"
	var herb=r.deposits.find([46,Vector3(12.8,0,1)])
	assert(herb>=0)
	r.depleted[herb]=0.
	r.expire_resources(r.routes)
	assert(r.patches.has(herb))
	again.world_path=r.world_path
	again.load_world()
	assert(again.deposits[herb][1].is_equal_approx(r.patches[herb]))
	DirAccess.remove_absolute(r.world_path)
	DirAccess.remove_absolute(u.path)
	r.persistent=false
	r.users[1].kit[4]=65
	r.users[1].skills[4]=100
	for p in [Vector3(12,0,3),Vector3(25,0,3),Vector3(22,0,18),Vector3(24,0,26)]:
		var water=T.fishing_water(p)
		var n=T.school(r.deposits,p,water)
		assert(n>=0,str(p))
		body.position=p
		r.action(1,body,"gather",n,0)
		assert(r.users[1].task,str(p))
		r.stop_work(1)
	print("PASS tree colliders, plant regrowth, dispatch save and single payout, coast and river")
	quit()
