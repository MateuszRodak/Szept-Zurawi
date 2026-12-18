extends SceneTree
func _initialize():
	call_deferred("probe")
func probe():
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.render_client=true
	var body=Node3D.new()
	root.add_child(body)
	var cam=Camera3D.new()
	body.add_child(cam)
	cam.position=Vector3(0,4,5)
	cam.rotation.x=-.42
	if "--sleep" in OS.get_cmdline_user_args():
		world.build(true)
	body.position=Vector3(0,1,100)
	world.stream(body,false)
	if "--sleep" in OS.get_cmdline_user_args(): assert(world.asleep.has(0))
	if "--long-away" in OS.get_cmdline_user_args():
		world.asleep[0]-=30000
		world.stream(body,false)
		print("Retained ",world.asleep.keys())
	for i in 30: await process_frame
	var frames=[]
	var t=Time.get_ticks_usec()
	for i in 360:
		body.position.z=100.-i*.15
		var start=Time.get_ticks_usec()
		world.stream(body)
		var cost=Time.get_ticks_usec()-start
		await process_frame
		var dt=Time.get_ticks_usec()-t
		if dt>30000 or cost>4000: print("z ",body.position.z," stream ",cost," frame ",dt)
		if body.position.z<60.: assert(world.chunks.has(0) and not world.asleep.has(0))
		frames.append(dt)
		t=Time.get_ticks_usec()
	frames.sort()
	print("ms median, p95, max ",frames[180]*.001," ",frames[342]*.001," ",frames.back()*.001," loaded ",world.chunks.keys())
	quit()
