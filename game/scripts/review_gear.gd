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
	actor.goal[14]=PackedByteArray([1,2,9,10,11,12,13,14,15,16,4])
	actor.goal[12]=9
	actor.goal.append(0.)
	camera.size=2.24
	for i in 3:
		actor.goal[15]=i*256
		for j in 4:
			camera.position=[Vector3(2,2,5),Vector3(-3,2,-4),Vector3(4,1,-2),Vector3(1,2,4)][j]
			camera.look_at(Vector3(0,1,0))
			actor.goal[2]=[2.,4.,0.,0.][j]
			actor.goal[5]=int(j==2)
			actor.goal[13]=0.
			actor.goal[11]=.45
			actor.goal[16]=1.25 if j==3 else 0.
			await create_timer(.37).timeout
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/fit%d%d.png"%[i,j]))
	quit()
