extends SceneTree

func _initialize():
	render.call_deferred()

func render():
	var camera=Camera3D.new()
	root.add_child(camera)
	camera.position=Vector3(3,3,4.8)
	camera.look_at(Vector3(0,1.08,.48))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.65
	var light=DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees=Vector3(-37,28,0)
	light.light_energy=1.8
	var fill=DirectionalLight3D.new()
	root.add_child(fill)
	fill.rotation_degrees=Vector3(-25,185,0)
	fill.light_energy=1.5
	var actor=preload("res://scripts/avatar.gd").new()
	root.add_child(actor)
	actor.spawn(1,[Vector3.ZERO,0.,0.,false,"Test",1,1,false,0.,0.,1,.6,0,.2,PackedByteArray([1]),0],true)
	actor.goal[5]=0
	actor.goal[14]=PackedByteArray([1,71,0,0,0,0,0,0,0,0,0])
	actor.goal.append(0.)
	actor.goal.append([])
	camera.size=2.86
	camera.position=Vector3(4,1.4,1.9)
	camera.look_at(Vector3(0,1.05,.51))
	for i in 5:
		for j in 2:
			actor.goal[17]=[i,61+i,.04 if j==0 else (.56 if i==4 else .166),Vector3(0,0,2.1),1]
			await create_timer(.29).timeout
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/work%d%d.png"%[i,j]))
	quit()
