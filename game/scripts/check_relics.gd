extends SceneTree
const R=preload("res://scripts/realm.gd")
func _initialize():
	run.call_deferred()

func run():
	var r=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(r.add(1,key,"Witosz"))
	var u=r.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,13)
	var body=preload("res://scripts/motor.gd").new()
	body.position=R.POS[5]
	u.orb_open=1
	u.orb=75
	r.give(u,76)
	r.give(u,77)
	var n=u.bag.size()
	var a=u.bag.find(76)
	var b=u.bag.find(77)
	var seq=u.smith_seq
	r.action(1,body,"infuse",(64<<a)|a,seq)
	assert(u.bag[a]==76)
	r.action(1,body,"infuse",(64<<b)|a,seq)
	assert(u.bag[b]==77 and u.orb_xp==0)
	r.inventory(1,"swap",a,u.ranks.size())
	r.action(1,body,"infuse",(64<<b)|n,seq)
	assert(u.bag[b]==77 and u.orb_xp==0)
	r.action(1,body,"infuse",(64<<b)|n,u.smith_seq)
	assert(u.bag[b]==0 and u.bag[a]==75)
	r.inventory(1,"swap",a,b)
	assert(u.orb==76 and u.orb_xp==10)
	assert(r.add(1,key,"Witosz"))
	u=r.users[1]
	assert(u.orb_xp==10 and u.armor==3)
	r.give(u,77)
	var c=u.bag.find(77)
	r.action(1,body,"infuse",(64<<b)|(64<<c)|n,u.smith_seq)
	assert(u.orb_xp==30 and not u.bag[b] and not u.bag[c])
	var start=Vector3(0,0,-54)
	var finish=Vector3(0,0,-56)
	assert(r.sealed_crossing(start,finish))
	r.mobs[10].hp=0
	assert(r.sealed_crossing(start,finish))
	r.mobs[11].hp=0
	assert(not r.sealed_crossing(start,finish))
	r.mobs[10].hp=1
	assert(not r.sealed_crossing(finish,start))
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=r.routes
	world.build(false)
	root.add_child(body)
	body.position=Vector3(0,.1,-39)
	for i in 310:
		await physics_frame
		body.command=Vector2.UP
		body.last_input=Time.get_ticks_msec()
		body.sprint=true
		body.advance(1./60)
	assert(body.position.z< -71 and body.position.y>-.1)
	print("PASS crystal transfer, save, gate and north corridor ",body.position)
	quit()
