extends Node3D
var arm := SpringArm3D.new()
var sun: DirectionalLight3D
var camera: Camera3D
var sparks=CPUParticles3D.new()
var sensitivity=.003
var arrows=false
var showcase=Camera3D.new()
var preview=Node3D.new()
var yaw := 0.0
var pitch := -.29

func _ready():
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-37,-34,0)
	sun.light_color = Color("ffe6bf")
	sun.light_energy = .52
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 56
	add_child(sun)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("425f83")
	sky.sky_horizon_color = Color("f2c7a2")
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c6daff")
	env.ambient_light_energy = .38
	env.fog_enabled = true
	env.fog_density = .010
	env.fog_light_color = Color("abc0bc")
	world.environment = env
	add_child(world)
	add_child(arm)
	arm.spring_length = 5.2
	arm.margin = .18
	arm.shape=SphereShape3D.new()
	arm.shape.radius=.16
	camera = Camera3D.new()
	camera.fov = 63
	arm.add_child(camera)
	add_child(showcase)
	add_child(preview)
	var hero=load("res://assets/Reed.glb").instantiate()
	preview.add_child(hero)
	var idle=hero.find_children("*","AnimationPlayer",true,false)[0]
	idle.get_animation("Idle").loop_mode=Animation.LOOP_LINEAR
	idle.play("Idle",-1,.4)
	hero.position=Vector3(1,.03,7)
	hero.rotation.y=-.66
	preview.add_child(sparks)
	sparks.position=Vector3(0,1.3,6)
	sparks.amount=145
	sparks.lifetime=7
	sparks.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	sparks.emission_box_extents=Vector3(6,1.6,4)
	sparks.gravity=Vector3(.04,.04,0)
	sparks.initial_velocity_max=.23
	sparks.mesh=SphereMesh.new()
	sparks.mesh.radius=.010
	sparks.mesh.height=.028
	var gold=StandardMaterial3D.new()
	gold.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.albedo_color=Color("ffdf86")
	sparks.mesh.material=gold
	showcase.fov=39
	menu(true)

func menu(enabled):
	preview.visible=enabled
	if enabled: showcase.make_current()
	else: camera.make_current()

func _process(_dt):
	if preview.visible:
		var t=Time.get_ticks_msec()*.00018
		showcase.position=Vector3(-.2+.46*sin(t),1.2+.14*cos(t),10.88)
		showcase.look_at(Vector3(-.26,1.08,6))

func _input(event):
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom=clampf(zoom+(.55 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -.55),2.1,8.5)
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		yaw-=event.relative.x*sensitivity
		pitch=clampf(pitch-event.relative.y*sensitivity,-1.15,.12)

var zoom=5.2
var shoulder=0.
func follow(p: Vector3, fighting=false):
	var blend=1.-exp(-12.*get_process_delta_time())
	arm.spring_length=lerpf(arm.spring_length,zoom,blend)
	shoulder=lerpf(shoulder,1.14 if fighting else 0.,blend)
	var target=p+Vector3.UP*1.52+Vector3.RIGHT.rotated(Vector3.UP,yaw)*shoulder
	arm.position=target if arm.position.distance_to(target)>3 else arm.position.lerp(target,blend)
	arm.rotation=Vector3(clampf(pitch-shoulder*.41,-1.23,.12),yaw,0)

func direction():
	var keys=[KEY_RIGHT,KEY_LEFT,KEY_DOWN,KEY_UP] if arrows else [KEY_D,KEY_A,KEY_S,KEY_W]
	return Vector2(int(Input.is_key_pressed(keys[0]))-int(Input.is_key_pressed(keys[1])),int(Input.is_key_pressed(keys[2]))-int(Input.is_key_pressed(keys[3]))).normalized().rotated(-yaw)
