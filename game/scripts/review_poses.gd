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
	var actor=preload("res://scripts/avatar.gd").new()
	root.add_child(actor)
	actor.spawn(1,[Vector3.ZERO,0.,0.,false,"Test",1,1,false,0.,0.,1,.6,0,.2,PackedByteArray([1]),0],true)
	for entry in [[1,1],[1,2],[7,1],[8,1],[6,1],[1,0]]:
		actor.goal[10]=entry[0]
		actor.goal[6]=entry[1]
		actor.goal[5]=int(entry[1]!=0)
		actor.goal[7]=entry[1]==0
		actor.goal[12]=9 if actor.goal[7] else 0
		var spec=preload("res://scripts/catalog.gd").WEAPONS[entry[0]]
		for frame in [9,13,17]:
			actor.goal[13]=maxf(0,(13.-frame)/12.*spec[3])
			actor.goal[11]=(spec[2]-.1-spec[3])*(25.-frame)/12.
			await create_timer(.21).timeout
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			img.resize(320,320)
			img.save_png(ProjectSettings.globalize_path("res://../logs/game%d%d-%d.png"%[entry[0],entry[1],frame]))
	quit()
