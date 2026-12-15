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

const HOST = "127.0.0.1"
var server := "--server" in args
var testing := "--probe" in args
var network := ENetMultiplayerPeer.new()
var clock := 0
var first := {}
var walked := {}
var jumped := {}
var captured := false

func _ready():
	localize()
	var terrain := Terrain.new()
	add_child(terrain)
	terrain.build(not server)
	var port := 31876 if testing else 31875
	var error: Error
	if server:
		network.set_bind_ip(HOST)
		multiplayer.peer_connected.connect(join)
		multiplayer.peer_disconnected.connect(leave)
		error = network.create_server(port,16)
	else:
		view = View.new()
		add_child(view)
		multiplayer.connection_failed.connect(offline)
		multiplayer.server_disconnected.connect(offline)
		error = network.create_client(HOST,port)
	if error != OK:
		push_error(error_string(error))
		get_tree().quit(1)
		return
	multiplayer.multiplayer_peer = network
	if server:
		print("READY ",HOST," ",port)

func offline():
	view.status.text = tr("OFFLINE")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if testing:
		get_tree().quit(1)

func join(id):
	var body := Motor.new()
	add_child(body)
	var slot := 0
	while slot in actors.values().map(func(a): return a.get_meta("slot")):
		slot += 1
	body.set_meta("slot",slot)
	body.position = Vector3((slot%4-1.5)*1.25,.1,4+floor(slot/4.0)*1.4)
	actors[id] = body
	print("JOIN ",id)

func leave(id):
	if actors.has(id):
		actors[id].queue_free()
		actors.erase(id)
		print("LEFT ",id)

@rpc("any_peer","call_remote","unreliable_ordered",1)
func intent(move: Vector2, sprint: bool, jump: bool):
	if not server or not move.is_finite() or move.length_squared()>1.001:
		return
	var body = actors.get(multiplayer.get_remote_sender_id())
	if body == null or body.get_meta("tick",-1)==clock:
		return
	body.set_meta("tick",clock)
	body.command = move
	body.sprint = sprint
	body.jump = jump
	body.last_input = Time.get_ticks_msec()

@rpc("authority","call_remote","unreliable_ordered",2)
func snapshot(states: Dictionary):
	if server:
		return
	for id in visuals.keys():
		if not states.has(id):
			visuals[id].queue_free()
			visuals.erase(id)
	for id in states:
		if not visuals.has(id):
			var avatar := Avatar.new()
			add_child(avatar)
			avatar.spawn(id,states[id],id==multiplayer.get_unique_id())
			visuals[id] = avatar
			first[id] = avatar.position
		visuals[id].goal = states[id]
	view.status.text = tr("TOWN")+"   •   "+str(visuals.size())

func _physics_process(delta):
	clock += 1
	if server:
		var states := {}
		for id in actors:
			actors[id].advance(delta)
			states[id] = actors[id].state()
		if clock%3==0 and not states.is_empty():
			snapshot.rpc(states)
		return
	if Input.is_key_pressed(KEY_F10):
		get_tree().quit()
	if network.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var me := multiplayer.get_unique_id()
	if not visuals.has(me):
		return
	view.follow(visuals[me].position)
	var move: Vector2 = view.direction()
	var sprint := Input.is_key_pressed(KEY_SHIFT)
	var jump := Input.is_key_pressed(KEY_SPACE)
	if testing:
		if visuals.size()==2 or elapsed>0:
			elapsed += delta
		move = Vector2.UP if elapsed>0 and elapsed<1.6 else Vector2.ZERO
		sprint = elapsed>.9
		jump = elapsed>.4 and elapsed<.55
		for id in visuals:
			var avatar = visuals[id]
			if first[id].z-avatar.position.z>3 and abs(avatar.limbs[0].rotation.x)>.05:
				walked[id] = true
			if avatar.position.y>.7:
				jumped[id] = true
		if elapsed>1.3 and not captured:
			captured = true
			var img := get_viewport().get_texture().get_image()
			img.save_png(ProjectSettings.globalize_path("res://../logs/"+str(me)+".png"))
		if elapsed>2.3 and walked.size()==2 and jumped.size()==2:
			print("PASS ",me," ",walked," ",jumped)
			get_tree().quit()
	intent.rpc_id(1,move,sprint,jump)
