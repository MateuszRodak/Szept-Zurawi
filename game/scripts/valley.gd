extends Node3D
const Motor = preload("res://scripts/motor.gd")
const Avatar = preload("res://scripts/avatar.gd")
const View = preload("res://scripts/view.gd")
const Terrain = preload("res://scripts/terrain.gd")
var args := OS.get_cmdline_user_args()
var view: View
var actors := {}
var visuals := {}
var elapsed := 0.0

func localize():
	for lang in ["pl","en"]:
		var t := Translation.new()
		t.locale = lang
		var strings := ["Łączenie…","Zdrowie","Mana","WASD   Ruch     Shift   Bieg     Spacja   Skok     Esc   Kursor     F10   Wyjście","Świerkowa Przystań","Brak połączenia"] if lang=="pl" else ["Connecting…","Health","Mana","WASD   Move     Shift   Sprint     Space   Jump     Esc   Cursor     F10   Exit","Fir Haven","Disconnected"]
		var keys := ["CONNECT","HEALTH","MANA","KEYS","TOWN","OFFLINE"]
		for i in keys.size():
			t.add_message(keys[i],strings[i])
		TranslationServer.add_translation(t)
	TranslationServer.set_locale("en" if "--en" in args else "pl")

func _ready():
	localize()
	var terrain := Terrain.new()
	add_child(terrain)
	terrain.build(true)
	view = View.new()
	add_child(view)
	var body := Motor.new()
	add_child(body)
	body.position = Vector3(0,.1,4)
	actors[1] = body
	var avatar := Avatar.new()
	add_child(avatar)
	avatar.spawn(1,body.state(),true)
	visuals[1] = avatar
	view.status.text = tr("TOWN")

func _physics_process(delta):
	elapsed += delta
	var body = actors[1]
	body.command = view.direction()
	body.sprint = Input.is_key_pressed(KEY_SHIFT)
	body.jump = Input.is_key_pressed(KEY_SPACE)
	body.last_input = Time.get_ticks_msec()
	body.advance(delta)
	visuals[1].goal = body.state()
	view.follow(visuals[1].position)
	if Input.is_key_pressed(KEY_F10):
		get_tree().quit()
	if "--shot" in args and elapsed>1.5:
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/game.png"))
		get_tree().quit()
