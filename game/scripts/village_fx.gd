extends Node3D
var fires=[]
var effects=[]
var time=0.

func _ready():
	for x in [-1,1]:
		for z in [-9,0,9]:
			# Interior light through the pane, away from the vendor awnings.
			var window=OmniLight3D.new()
			window.position=Vector3(x*(7.13 if z==0 else 6.48),1.68,z+(-1.55 if x<0 and z==0 else 1.55))
			if x<0 and z==-9: window.position=Vector3(-8.45,1.68,-6.49)
			window.light_color=Color("ffd19b")
			window.omni_range=2.25
			window.light_energy=.78
			window.shadow_enabled=false
			window.distance_fade_enabled=true
			window.distance_fade_begin=12.
			window.distance_fade_length=6.
			add_child(window)
	for z in [-14,14]:
		for x in [-2,2]: fire(Vector3(x,2.52,z-sign(z)*.86),.5)
	fire(Vector3(-3.65,.21,4),1.)
	for i in 8:
		var log_piece=MeshInstance3D.new()
		log_piece.mesh=CylinderMesh.new()
		log_piece.mesh.top_radius=.076
		log_piece.mesh.bottom_radius=.11
		log_piece.mesh.height=1.24
		log_piece.mesh.radial_segments=7
		log_piece.rotation=Vector3(1.16,i*.82,0)
		log_piece.position=Vector3(-3.65,.25,4)
		var m=StandardMaterial3D.new()
		m.albedo_color=Color("633931")
		log_piece.material_override=m
		add_child(log_piece)
	var pond=MeshInstance3D.new()
	pond.mesh=CylinderMesh.new()
	pond.mesh.height=.03
	pond.mesh.top_radius=6.
	pond.mesh.bottom_radius=6.
	pond.scale.z=.72
	pond.position=Vector3(19,.02,3)
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
	render_mode cull_disabled;
	varying vec2 world_xz;
	void vertex(){ world_xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz; }
	void fragment(){
		float bands=sin(world_xz.y*22.+sin(world_xz.x*3.+TIME)*1.6+TIME*1.3);
		float light=sin(world_xz.x*4.-TIME)*.18+.32;
		ALBEDO=mix(vec3(.032,.19,.23),vec3(.16,.47,.48),light+smoothstep(.88,1.,bands)*.52);
		ROUGHNESS=.48;
	}"""
	pond.material_override=mat
	add_child(pond)
	var ribbon=SurfaceTool.new()
	ribbon.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 121:
		var z=4.+i*.25
		var width=(1.34+.16*cos(z*.91))*smoothstep(0.,2.,34.1-z)
		for edge in [-1,1]:
			ribbon.set_normal(Vector3.UP)
			ribbon.add_vertex(Vector3(23.+sin(z*.46)+width*edge,.043,z))
		if i<120:
			for corner in [0,2,1,1,2,3]: ribbon.add_index(2*i+corner)
	var streambed=MeshInstance3D.new()
	streambed.mesh=ribbon.commit()
	streambed.material_override=mat
	add_child(streambed)
	fire(preload("res://scripts/resources.gd").FORGE+Vector3(.73,.56,0),.33)
	fire(Vector3(-45.8,.22,16.9),.51)
	for depth in [-6,-10]:
		var bracket=preload("res://assets/MineSconce.glb").instantiate()
		add_child(bracket)
		# Entrance-facing side of the sloped western post (1.24 scale).
		bracket.position=Vector3(-50.94,1.62,depth+.234)
		fire(bracket.position+Vector3(0,.37,.55),.39,true)

func fire(p,s,mounted=false):
	var light=OmniLight3D.new()
	light.position=p+(Vector3(.09,.1,.04) if mounted else Vector3.ZERO)
	light.light_color=Color("ff942f")
	light.omni_range=4.2 if mounted else 3.3
	light.shadow_enabled=false
	add_child(light)
	fires.append(light)
	var fx=CPUParticles3D.new()
	fx.position=p
	fx.amount=26
	fx.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
	fx.emission_sphere_radius=(.12 if mounted else .19)*s
	fx.gravity=Vector3(.1,2.3*s,0)
	fx.lifetime=.89
	fx.mesh=SphereMesh.new()
	fx.mesh.radial_segments=6
	fx.mesh.rings=3
	fx.mesh.radius=.16*s
	fx.mesh.height=.49*s
	fx.scale_amount_curve=Curve.new()
	fx.scale_amount_curve.add_point(Vector2(0,1))
	fx.scale_amount_curve.add_point(Vector2(1,.03))
	fx.color_ramp=Gradient.new()
	fx.color_ramp.colors=PackedColorArray([Color("fff6ad"),Color("ff6419")])
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fx.mesh.material=mat
	add_child(fx)
	effects.append(fx)

func _process(dt):
	time+=dt
	var camera=get_viewport().get_camera_3d()
	if not camera: return
	for i in fires.size():
		fires[i].light_energy=1.36+.34*sin(time*13+i)
		effects[i].emitting=fires[i].position.distance_squared_to(camera.global_position)<900.
		fires[i].visible=effects[i].emitting
