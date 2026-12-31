extends SceneTree
const World=preload("res://scripts/regions.gd")
const R=preload("res://scripts/realm.gd")
class ClientWorld extends World:
	var pressure=false
	func memory_pressure(): return pressure

func _initialize():
	run.call_deferred()

func check_position():
	var realm=R.new()
	var world=World.new()
	root.add_child(world)
	world.routes=realm.routes
	world.build(false)
	realm.setup()
	var body=preload("res://scripts/motor.gd").new()
	root.add_child(body)
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(realm.add(1,key,"Próba"))
	var u=realm.users[1]
	assert(not world.restore_location(u,body,realm))
	await physics_frame
	await physics_frame
	var places=[Vector2(19,17),Vector2(19,119),Vector2(-65,-65),Vector2(0,-95),Vector2(0,-210)]
	for region in places.size():
		var p=places[region]
		world.activate(region)
		await physics_frame
		body.position=Vector3(p.x,world.elevation(p.x,p.y)+.08,p.y)
		body.heading=.61+region*.31
		body.velocity=Vector3.ZERO
		for i in 12: body.advance(.033)
		assert(body.is_on_floor())
		world.remember_location(u,body)
		assert(u.location.region==region)
		var last=body.position
		var heading=body.heading
		body.jump=true
		body.advance(.033)
		world.remember_location(u,body)
		assert(u.location.y==last.y)
		assert(realm.save_user(1) and realm.add(1,key,"Próba"))
		u=realm.users[1]
		body.position=Vector3(0,.1,4)
		body.heading=0.
		world.server_presence({1:body})
		await physics_frame
		assert(world.restore_location(u,body,realm),"region "+str(region))
		print("Restored region ",region," error ",body.position.distance_to(last))
		assert(body.position.distance_to(last)<.15 and is_equal_approx(heading,body.heading))
		assert(R.Hex.region(body.position)==region and not body.test_move(body.transform,Vector3.ZERO))
	# A house occupies the old point. Find the nearest clear floor, ignoring obsolete Y.
	u.location={"x":9.65,"z":0.,"y":500.,"region":0,"heading":-.42}
	assert(world.restore_location(u,body,realm))
	assert(body.position.distance_to(Vector3(9.65,0,0))<4. and absf(body.position.y)<.05)
	assert(realm.routes.clear(body.position,body.position,.34))
	for bad in [{},{"x":0}, {"x":0,"z":-95,"y":2,"region":0,"heading":0},{"x":990,"z":970,"y":0,"region":1,"heading":0}]:
		u.location=bad
		assert(not world.restore_location(u,body,realm))
	u.location={"x":0.,"z":-95.,"y":-900.,"region":3,"heading":1.}
	assert(world.restore_location(u,body,realm) and body.position.y>0.)
	u.hp=0
	assert(realm.save_user(1) and realm.add(1,key,"Próba"))
	assert(not realm.users[1].location and not world.restore_location(realm.users[1],body,realm))
	DirAccess.remove_absolute(u.path)
	print("PASS five regions, sleeping terrain, direction, jump, blocked spot, invalid location, death")
	quit()

func run():
	if "--position" in OS.get_cmdline_user_args():
		await check_position()
		return
	var realm=R.new()
	realm.persistent=false
	var existing={"knowledge":{"43":{"job:0":["-4,-2"]},"habitat:3":["-4,-1"]}}
	realm.migrate_surveys(existing)
	assert(existing.knowledge["43"]["job:0"]==["-6,-5"])
	assert(existing.knowledge["habitat:3"]==["-5,-5"])
	var server=World.new()
	root.add_child(server)
	server.routes=realm.routes
	server.build(false)
	realm.setup()
	for x in range(-49,-2):
		var a=Vector3(x,0,World.Terrain.mine_road(x))
		var b=Vector3(x+1,0,World.Terrain.mine_road(x+1))
		assert(realm.routes.clear(a,b,.46),str(a))
	var actors={}
	for i in [1,2]:
		assert(realm.add(i,"guest"+str(i),"Test"))
		actors[i]=preload("res://scripts/motor.gd").new()
		root.add_child(actors[i])
	actors[2].position=Vector3(0,0,110)
	server.server_presence(actors)
	realm.tick(.05,actors)
	assert(server.asleep.keys()==[2,3,4] and realm.sleeping.has(12) and not realm.sleeping.has(14))
	realm.mobs[14].hp=0
	realm.senses[14].respawn=8.
	actors[2].position=Vector3.ZERO
	server.server_presence(actors)
	realm.tick(.05,actors)
	assert(server.asleep.has(1) and not server.asleep.has(0))
	realm.now+=5.
	actors[1].position=Vector3(0,0,110)
	server.server_presence(actors)
	realm.tick(.05,actors)
	assert(realm.mobs[14].hp==0 and realm.senses[14].respawn<3.)
	var client=ClientWorld.new()
	root.add_child(client)
	client.build(true)
	client.update_veins({22:[1,3]})
	client.refresh_sites([18])
	actors[1].position=Vector3(-49,0,-15)
	client.stream(actors[1],false)
	assert(client.chunks.has(2))
	actors[1].position=Vector3(-65,0,-81)
	client.stream(actors[1],false)
	assert(client.asleep.has(0))
	client.asleep[0]-=19000
	client.stream(actors[1],false)
	assert(client.asleep.has(0) and client.chunks.has(0))
	actors[1].position=Vector3.ZERO
	client.stream(actors[1],false)
	assert(client.chunks[0].is_inside_tree())
	client.asleep[2]-=19000
	client.stream(actors[1],false)
	actors[1].position=Vector3(-65,0,-81)
	client.stream(actors[1],false)
	assert(not client.chunks[2].sources[18][0].visible)
	assert(client.chunks[2].sources[22][0].has_meta("full_depth"))
	# Move away from all passes, then fast-forward just the retention timer.
	for id in [2,1,3,4,0]:
		var chunk=client.chunks[id]
		var instance=weakref(chunk)
		var unique=["Sunleaf","Watchspire","Choir0","ReturnBell","BellWalk"][id]
		var asset=weakref(chunk.models[unique])
		var next=[1,3,1,4,0][id]
		var center=R.Hex.center(next)
		actors[1].position=Vector3(center.x,0,center.y)
		client.stream(actors[1],false)
		assert(client.asleep.has(id) and not chunk.is_inside_tree() and not chunk.can_process())
		for sleeping in client.asleep: client.asleep[sleeping]-=300000
		client.memory_check=0
		client.stream(actors[1],false)
		assert(client.chunks[id]==instance.get_ref())
		client.pressure=true
		for attempt in client.asleep.size():
			client.memory_check=0
			client.stream(actors[1],false)
		client.pressure=false
		assert(client.asleep.is_empty())
		await process_frame
		assert(not instance.get_ref() and not asset.get_ref())
		assert(client.chunks.keys()==[next] and client.warming.is_empty())
		print("Released ",id," and ",unique)
	print("PASS two occupants, timed wake, release, ore restore")
	quit()
