extends Node3D
var fires=[]
var effects=[]
var plants=[]
var loops=[]
var time=0.
var echo=AudioStreamPlayer3D.new()
var drip=2.

var flakes=CPUParticles3D.new()
func _ready():
	add_child(flakes)
	flakes.amount=420
	flakes.lifetime=5.
	flakes.preprocess=4.
	flakes.local_coords=false
	flakes.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	flakes.emission_box_extents=Vector3(9,1,9)
	flakes.direction=Vector3(.28,-1,.12)
	flakes.spread=15
	flakes.initial_velocity_min=1.35
	flakes.initial_velocity_max=1.9
	flakes.gravity=Vector3(.08,-.13,0)
	flakes.mesh=QuadMesh.new()
	flakes.mesh.size=Vector2(.035,.035)
	var snow=StandardMaterial3D.new()
	snow.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	snow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	snow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	flakes.mesh.material=snow
	for x in [-1,1]:
		for z in [-9,0,9]:
			fire(Vector3(x*6.37,1.73,z+1.55),.44)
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
	fire(Vector3(-5.71,.89,2.4),.33)
	fire(Vector3(-45.8,.22,16.9),.51)
	for depth in [-6,-10]:
		var bracket=preload("res://assets/MineSconce.glb").instantiate()
		add_child(bracket)
		# Entrance-facing side of the sloped western post (1.24 scale).
		bracket.position=Vector3(-50.94,1.62,depth+.234)
		fire(bracket.position+Vector3(0,.37,.55),.39,true)
	add_child(echo)
	echo.stream=preload("res://sound/ore.wav")
	echo.max_distance=18.
	echo.unit_size=5.
	for key in ["wind","fire","birds"]:
		var stream=AudioStreamPlayer3D.new()
		stream.position={"wind":Vector3(0,9,0),"birds":Vector3(2,5,-12),"fire":Vector3(-3.65,1,4)}[key]
		stream.unit_size={"wind":38.,"birds":17.,"fire":6.}[key]
		stream.max_distance=82.
		stream.stream=load("res://sound/"+key+".wav")
		add_child(stream)
		stream.finished.connect(stream.play)
		stream.volume_db=-65
		stream.play()
		loops.append(stream)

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

func update(hud,dt):
	time+=dt
	var volume=hud.options[9]*.25
	var depth=clampf((-hud.hero.z-7.)/6.,0.,1.) if hud.hero.x< -32 and hud.hero.x> -54 and hud.hero.z> -25 else 0.
	drip-=dt
	if drip<=0 and depth>0:
		echo.position=Vector3(-49,1,-21) if hud.hero.x> -45 else Vector3(-44,1,-15)
		echo.volume_db=linear_to_db(maxf(.0001,volume*depth*.45))
		echo.pitch_scale=randf_range(.35,.52)
		echo.play()
		drip=randf_range(5.,10.)
	var winter=smoothstep(43.,58.,hud.hero.z)
	flakes.position=hud.hero+Vector3.UP*7.
	flakes.emitting=winter>0 and hud.options[7]>0
	flakes.mesh.material.albedo_color=Color(.87,.95,1.,winter*.74)
	loops[0].position=Vector3(0,9,0).lerp(Vector3(0,8,68),winter)
	loops[0].pitch_scale=1.-depth*.53-winter*.27
	var env=get_viewport().world_3d.environment
	if env:
		env.fog_light_color=Color("abc0bc").lerp(Color("aec9e3"),winter)
		env.fog_density=.01+.012*winter
		env.sky.sky_material.sky_horizon_color=Color("f2c7a2").lerp(Color("d2e7fb"),winter)
	hud.root.view.sun.light_color=Color("ffe6bf").lerp(Color("dbeaff"),winter)
	var proximity=clampf(1.-hud.hero.distance_to(Vector3(-3.65,0,4))/9.,0.,1.)
	for i in loops.size():
		loops[i].volume_db=linear_to_db(maxf(.0001,volume*[.14+.24*winter,.55*proximity,.11][i]))
	for i in fires.size():
		fires[i].light_energy=1.36+.34*sin(time*13+i)
		effects[i].emitting=hud.options[7]>0
	for i in plants.size():
		plants[i].rotation.z=.085*sin(time*1.83+i)
