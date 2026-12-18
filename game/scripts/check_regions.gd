extends SceneTree
const World=preload("res://scripts/regions.gd")
const R=preload("res://scripts/realm.gd")
class ClientWorld extends World:
	var pressure=false
	func memory_pressure(): return pressure

func _initialize():
	run.call_deferred()

func run():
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
