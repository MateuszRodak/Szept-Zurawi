extends Node3D
const Motor = preload("res://scripts/motor.gd")
const Avatar = preload("res://scripts/avatar.gd")
const View = preload("res://scripts/view.gd")
const Terrain = preload("res://scripts/terrain.gd")
var args := OS.get_cmdline_user_args()
var view: View
var actors := {}
var visuals := {}
const Realm = preload("res://scripts/realm.gd")
const UI = preload("res://scripts/interface.gd")
var realm=Realm.new()
var hud
var villagers=[]
var beasts=[]
var drops=[]
var last_chat={}
var last_action={}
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
var stage=0
var chatted=false
var last_step=0

func _ready():
	localize()
	var terrain := Terrain.new()
	add_child(terrain)
	terrain.build(not server)
	var port := 31876 if testing else 31875
	var error: Error
	if server:
		network.set_bind_ip(HOST)
		realm.persistent=not testing
		multiplayer.peer_disconnected.connect(leave)
		error = network.create_server(port,16)
	else:
		view = View.new()
		add_child(view)
		var layer=CanvasLayer.new()
		add_child(layer)
		hud=UI.new()
		hud.root=self
		hud.probe=testing
		layer.add_child(hud)
		populate()
		multiplayer.connected_to_server.connect(connected)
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
	hud.online=false
	hud.show_page("offline")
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
		realm.save_user(id)
		realm.users.erase(id)
		actors[id].queue_free()
		actors.erase(id)
		print("LEFT ",id)

@rpc("any_peer","call_remote","unreliable_ordered",1)
func intent(move: Vector2, sprint: bool, jump: bool, guard: bool):
	if not server or not move.is_finite() or move.length_squared()>1.001:
		return
	var body = actors.get(multiplayer.get_remote_sender_id())
	if body == null or body.get_meta("tick",-1)==clock:
		return
	body.set_meta("tick",clock)
	body.command = move
	body.sprint = sprint
	body.jump = jump
	realm.users[multiplayer.get_remote_sender_id()].block=guard
	body.last_input = Time.get_ticks_msec()

@rpc("authority","call_remote","unreliable_ordered",2)
func snapshot(packet: PackedByteArray):
	var decoded=bytes_to_var(packet.decompress_dynamic(65536,FileAccess.COMPRESSION_DEFLATE))
	var states=decoded[0]
	var stats=decoded[1]
	var mobs=decoded[2]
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
	if not hud.active:
		hud.active=true
		view.menu(false)
		hud.show_page("hud")
	update_realm(stats,mobs)

func _physics_process(delta):
	clock += 1
	if server:
		realm.tick(delta,actors)
		var states := {}
		for id in actors:
			actors[id].advance(delta)
			states[id] = actors[id].state()
			var u=realm.users[id]
			states[id].append_array([u.title,u.pose,u.combo,u.block,u.dead,u.flash,u.gear[0]])
		if clock%3==0 and not states.is_empty():
			for id in actors:
				var data=realm.users[id].duplicate()
				data.erase("path")
				snapshot.rpc_id(id,var_to_bytes([states,data,realm.mobs]).compress(FileAccess.COMPRESSION_DEFLATE))
			for event in realm.events:
				if actors.has(event[0]): report.rpc_id(event[0],event)
			realm.events.clear()
		return
	if Input.is_key_pressed(KEY_F10):
		get_tree().quit()
	if network.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var me := multiplayer.get_unique_id()
	if not hud.active or not visuals.has(me):
		return
	view.follow(visuals[me].position)
	var move: Vector2 = view.direction()
	var sprint := Input.is_key_pressed(KEY_SHIFT)
	var jump := Input.is_key_pressed(KEY_SPACE)
	if "--journey" in args:
		journey(visuals[me].position)
		return
	if testing and not "--gallery" in args:
		if visuals.size()==2 or elapsed>0:
			elapsed += delta
			if not chatted:
				chat.rpc_id(1,"Witaj "+str(me))
				chatted=true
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
		if elapsed>2.3 and walked.size()==2 and jumped.size()==2 and hud.lines.size()>=3:
			print("PASS ",me," ",walked," ",jumped)
			get_tree().quit()
	var control=hud.mode=="hud"
	intent.rpc_id(1,move if control else Vector2.ZERO,sprint and control,jump and control,control and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT))

func connected():
	hud.online=true
	hud.show_page("home")
	if "--gallery" in args: gallery()
	elif testing: enter.rpc_id(1,str(multiplayer.get_unique_id()),"Kurier")

@rpc("any_peer","reliable")
func enter(key:String,title:String):
	if not server or key.length()>64 or title.length()>14 or title.is_empty(): return
	var id=multiplayer.get_remote_sender_id()
	if actors.has(id): return
	for u in realm.users.values():
		if u.path=="user://hero-"+key.sha256_text()+".json":
			report.rpc_id(id,[id,"Ta postać już gra. Wybierz inną."])
			return
	realm.add(id,key,title)
	join(id)

func logout():
	network.close()
	get_tree().reload_current_scene()

func send(op,a=0,b=0):
	if hud.active: request.rpc_id(1,op,a,b)

@rpc("any_peer","reliable")
func request(op:String,a:int,b:int):
	var id=multiplayer.get_remote_sender_id()
	if not server or not actors.has(id) or clock-last_action.get(id,-5)<3: return
	last_action[id]=clock
	realm.action(id,actors[id],op,a,b)

@rpc("any_peer","reliable")
func chat(msg:String):
	var id=multiplayer.get_remote_sender_id()
	if not server or not actors.has(id) or clock-last_chat.get(id,-90)<45: return
	last_chat[id]=clock
	for peer in actors: receive.rpc_id(peer,realm.users[id].title+": "+msg.strip_edges().left(120).replace("\n"," "))

@rpc("authority","reliable")
func receive(msg):
	while msg.length()>0:
		hud.lines.append(msg.left(37))
		msg=msg.substr(37)
		if hud.lines.size()>3: hud.lines.pop_front()
	print("CHAT ",hud.lines.back())

@rpc("authority","reliable")
func report(event):
	if event.size()==2:
		if hud.mode=="connecting": hud.show_page("home")
		hud.notify(event[1])
	else:
		hud.target=event[2]
		hud.sound("hit")
		var tag=label3(beasts[event[2]],str(event[3])+(" !" if event[4] else ""),2.5)
		tag.modulate=Color.ORANGE if event[4] else Color.WHITE
		tag.font_size=75
		var tween=tag.create_tween()
		tween.tween_property(tag,"position:y",3.6,.6)
		tween.tween_callback(tag.queue_free)

func label3(parent,title,height):
	var tag=Label3D.new()
	parent.add_child(tag)
	tag.text=title
	tag.position.y=height
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size=36
	tag.visibility_range_end=16
	tag.modulate=Color("ffe5a7")
	return tag

func populate():
	for i in 5:
		var model=load("res://assets/"+Realm.NPC[i]+".glb").instantiate()
		add_child(model)
		model.position=Realm.POS[i]
		model.rotation.y=atan2(-model.position.x,4-model.position.z)
		model.set_meta("tag",label3(model,Realm.PEOPLE[i],2.42))
		villagers.append(model)
	for m in realm.mobs:
		var model=load("res://assets/"+Realm.FOES[m.kind]+".glb").instantiate()
		add_child(model)
		model.position=m.home
		model.set_meta("tag",label3(model,"",2.32))
		if m.kind==1: model.scale*=.79
		beasts.append(model)
	for item in beasts+villagers: item.visible=false

func update_realm(s,mobs):
	var me=visuals.get(multiplayer.get_unique_id())
	if not me: return
	if hud.stats.get("lock",0.)<=0 and s.lock>0: hud.sound("slash")
	if hud.stats.get("flash",0.)<=0 and s.flash>0:
		hud.sound("hit" if s.block else "growl")
		view.camera.h_offset=.06
		view.create_tween().tween_property(view.camera,"h_offset",0.,.17)
	hud.stats=s
	hud.mobs=mobs
	hud.hero=me.position
	hud.yaw=view.yaw
	hud.npc=-1
	var t=Time.get_ticks_msec()*.001
	for i in 5:
		var n=villagers[i]
		n.visible=true
		var close=n.position.distance_to(me.position)<2.9
		if close: hud.npc=i
		n.position.y=.018*sin(t*2+i)
		n.find_child("ArmR",true,false).rotation.x=(1.1+.3*sin(t*6)) if close else .08*sin(t*2)
		n.get_meta("tag").text=("!   " if (i==0 and not s.quests[0]) or (i==1 and not s.quests[4]) else "")+Realm.PEOPLE[i]
	if hud.mode=="talk" and hud.npc<0: hud.show_page("hud")
	for i in mobs.size():
		var m=mobs[i]
		var n=beasts[i]
		n.visible=m.hp>0 or m.timer>11
		n.position=m.p
		n.rotation.y=m.yaw
		n.rotation.z=clampf((12-m.timer)*2,0,1.55) if m.hp==0 else 0
		n.get_meta("tag").text=Realm.NAMES[m.kind]+"  •  "+str(m.kind+1)+"\n"+"━".repeat(ceili(10.*m.hp/m.max))+"   "+str(m.hp)
		for part in ["LegL","LegR","ArmL","ArmR"]:
			n.find_child(part,true,false).rotation.x=(sin(t*9)*.54*(1 if part in ["LegL","ArmR"] else -1) if m.walk else .04*sin(t*2))+(sin(m.swing*7)*1.6 if part.begins_with("Arm") else 0.)
	while drops.size()>s.loot.size(): drops.pop_back().queue_free()
	for i in s.loot.size():
		if i>=drops.size(): drops.append(label3(self,"◆",0))
		drops[i].position=s.loot[i][0]+Vector3.UP*(.45+.12*sin(t*3))
		drops[i].font_size=78
	if me.goal[2]>1 and not me.goal[3] and clock-last_step>17:
		last_step=clock
		hud.sound("foot")

func cycle():
	var found=[]
	for i in hud.mobs.size():
		if hud.mobs[i].hp>0 and hud.mobs[i].p.distance_to(hud.hero)<17: found.append(i)
	hud.target=found[(found.find(hud.target)+1)%found.size()] if found else -1

func photo(key):
	await get_tree().create_timer(.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/"+key+".png"))

func gallery():
	await photo("home")
	hud.play()
	await get_tree().create_timer(.5).timeout
	if not hud.active:
		get_tree().quit(1)
		return
	for page in ["hud","bag","quests","map","pause","settings"]:
		hud.show_page(page)
		await photo(page)
	get_tree().quit()

func journey(p):
	var move=Vector2.ZERO
	var s=hud.stats
	if stage==0:
		move=Vector2(1-p.x,1-p.z).normalized()
		if hud.npc==0:
			send("talk",0)
			stage=1
	elif stage==1 and s.quests[0]==1:
		send("swap",0,31)
		stage=2
	elif stage==2 and s.gear[1]==2:
		move=Vector2(clampf(-p.x*2,-1,1),-1).normalized()
		if p.z< -17: stage=3
	elif stage==3:
		if s.quests[1]>0:
			stage=4
			print("NETWORK KILL ",s.xp)
		elif clock%12==0: send("skill",0)
	elif stage==4:
		if s.loot.is_empty():
			print("PASS journey ",s.xp," ",s.gold," ",s.gear)
			get_tree().quit()
		elif clock%12==0: send("pickup")
	intent.rpc_id(1,move,true,false,false)
