extends Node3D
var arm := SpringArm3D.new()
var status := Label.new()
var yaw := 0.0
var pitch := -.29

func _ready():
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-34,0)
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
	sky.sky_top_color = Color("488dd1")
	sky.sky_horizon_color = Color("ffeac6")
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c6daff")
	env.ambient_light_energy = .38
	env.fog_enabled = true
	env.fog_density = .009
	env.fog_light_color = Color("b1d5e4")
	world.environment = env
	add_child(world)
	add_child(arm)
	arm.spring_length = 5.2
	arm.margin = .18
	var camera := Camera3D.new()
	camera.fov = 63
	arm.add_child(camera)
	if not "--probe" in OS.get_cmdline_user_args() and get_window().has_focus():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color("102538df")
	panel.position = Vector2(22,22)
	panel.size = Vector2(274,107)
	layer.add_child(panel)
	status.position = Vector2(16,10)
	status.modulate = Color("ffdb93")
	status.text = tr("CONNECT")
	panel.add_child(status)
	for i in 2:
		var bar := ColorRect.new()
		bar.position = Vector2(16,46+i*25)
		bar.size = Vector2(242,21)
		bar.color = Color("ac394a" if i==0 else "2369a1")
		panel.add_child(bar)
		var caption := Label.new()
		caption.text = "  "+tr("HEALTH" if i==0 else "MANA")+"   100 / 100"
		bar.add_child(caption)
	var hint := Label.new()
	hint.text = tr("KEYS")
	hint.position = Vector2(26,671)
	hint.add_theme_constant_override("outline_size",6)
	layer.add_child(hint)

func _input(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x*.003
		pitch = clampf(pitch-event.relative.y*.003,-1.15,.12)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func follow(p: Vector3):
	arm.position = p+Vector3.UP*1.52
	arm.rotation = Vector3(pitch,yaw,0)

func direction():
	var raw := Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	return raw.normalized().rotated(-yaw)
