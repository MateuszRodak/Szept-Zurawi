extends Node3D
var plants=[]
var loops=[]
var time=0.
var echo=AudioStreamPlayer3D.new()
var drip=2.
var in_choir=false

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

func update(hud,dt):
	time+=dt
	var volume=hud.options[9]*.25
	var hex=preload("res://scripts/hex.gd")
	var region=hex.region(hud.hero)
	var mine=region==2
	var edge=Vector2(hud.hero.x,hud.hero.z)-hex.BOG_GATE
	var marsh=1. if region==hex.BOG else 0.
	if edge.length()<20.:
		var wet=smoothstep(-7.,9.,edge.dot(hex.center(hex.BOG).normalized()))
		marsh=lerpf(wet,marsh,smoothstep(12.,20.,edge.length()))
	var distance=Vector2(hud.hero.x,hud.hero.z).distance_to(preload("res://scripts/hex.gd").VAULT)
	if not in_choir and mine and distance<8.8:
		in_choir=true
		hud.sound("choir")
	elif distance>16.: in_choir=false
	var depth=1. if mine else smoothstep(6.,17.,-hud.hero.z)*(1.-smoothstep(4.,6.,absf(hud.hero.x+49.)))
	var court=smoothstep(164.,202.,-hud.hero.z)
	var dusk=0. if mine else smoothstep(56.,78.,-hud.hero.z)
	drip-=dt
	if drip<=0 and depth+dusk>0:
		echo.position=hud.hero+Vector3(-2,1,-4)
		echo.volume_db=linear_to_db(maxf(.0001,volume*(depth*.45+dusk*.22)))
		echo.pitch_scale=randf_range(.35,.52)
		echo.play()
		drip=randf_range(5.,10.)
	var winter=0. if region==hex.BOG else smoothstep(43.,58.,hud.hero.z)
	flakes.position=hud.hero+Vector3.UP*7.
	flakes.emitting=winter>0 and hud.options[7]>0
	flakes.mesh.material.albedo_color=Color(.87,.95,1.,winter*.74)
	loops[0].position=Vector3(0,9,0).lerp(Vector3(hud.hero.x,8,hud.hero.z),winter+dusk)
	if depth>0: loops[0].position=loops[0].position.lerp(hud.hero+Vector3.UP*7.,depth)
	loops[0].pitch_scale=1.-depth*.53-winter*.27-dusk*.4
	var env=get_viewport().world_3d.environment
	var heat=smoothstep(-43.,-32.,hud.hero.z)*(1.-smoothstep(-80.,-64.,hud.hero.x)) if mine else 0.
	if env:
		env.fog_light_color=Color("abc0bc").lerp(Color("aec9e3"),winter)
		env.fog_light_color=env.fog_light_color.lerp(Color("23404b"),depth)
		env.fog_density=.01+.012*winter+.045*depth+.013*dusk
		env.fog_light_color=env.fog_light_color.lerp(Color("303948"),dusk).lerp(Color("644955"),court).lerp(Color("564947"),heat*.48)
		env.fog_light_color=env.fog_light_color.lerp(Color("79978a"),marsh)
		env.fog_density+=.019*marsh
		env.fog_height=.8*marsh
		env.fog_height_density=.19*marsh
		env.ambient_light_energy=.38-.135*dusk+.058*court
		env.sky.sky_material.sky_horizon_color=Color("f2c7a2").lerp(Color("d2e7fb"),winter).lerp(Color("566076"),dusk)
	hud.root.view.sun.light_color=Color("ffe6bf").lerp(Color("dbeaff"),winter).lerp(Color("99b8da"),dusk).lerp(Color("ffd1a4"),court)
	hud.root.view.sun.light_energy=.52-.29*dusk-.12*marsh
	var proximity=clampf(1.-hud.hero.distance_to(Vector3(-3.65,0,4))/9.,0.,1.)
	for i in loops.size():
		loops[i].stream_paused=i!=0 and (depth>.85 or winter>.8 or loops[i].position.distance_squared_to(hud.hero)>2500.)
		loops[i].volume_db=linear_to_db(maxf(.0001,volume*[.14+.24*winter+.23*dusk,.55*proximity,.11][i]))
	for i in plants.size():
		plants[i].rotation.z=.085*sin(time*1.83+i)
