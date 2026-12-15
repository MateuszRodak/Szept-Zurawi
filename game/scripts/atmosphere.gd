extends Node3D
var fires=[]
var effects=[]
var plants=[]
var loops=[]
var time=0.

func _ready():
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
	void fragment(){
		float bands=sin(UV.y*240.+sin(UV.x*68.+TIME)*1.6+TIME*1.3);
		ALBEDO=mix(vec3(.032,.19,.23),vec3(.16,.47,.48),smoothstep(.72,1.,bands));
		ROUGHNESS=.22;
	}"""
	pond.material_override=mat
	add_child(pond)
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

func fire(p,s):
	var light=OmniLight3D.new()
	light.position=p
	light.light_color=Color("ff942f")
	light.omni_range=3.3
	light.shadow_enabled=false
	add_child(light)
	fires.append(light)
	var fx=CPUParticles3D.new()
	fx.position=p
	fx.amount=26
	fx.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
	fx.emission_sphere_radius=.19*s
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
	var proximity=clampf(1.-hud.hero.distance_to(Vector3(-3.65,0,4))/9.,0.,1.)
	for i in loops.size():
		loops[i].volume_db=linear_to_db(maxf(.0001,volume*[.14,.55*proximity,.11][i]))
	for i in fires.size():
		fires[i].light_energy=1.36+.34*sin(time*13+i)
		effects[i].emitting=hud.options[7]>0
	for i in plants.size():
		plants[i].rotation.z=.085*sin(time*1.83+i)
