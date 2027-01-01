extends Control
const R = preload("res://scripts/realm.gd")
const Currency=preload("res://scripts/currency.gd")
const A=preload("res://scripts/atlas_style.gd")
const GOLD = Color("ecc37d")
const ACCENT=A.FOREST
const WHITE=A.INK
const DIM=A.EARTH
const INK=A.VEIL
const RARE = [WHITE,WHITE,Color("79dc91"),Color("65baff"),Color("d999ff"),Color("ff993d")]
const ICON = preload("res://assets/crest.svg")
var serif=A.TITLE
var ui=A.TEXT
var mode = "home"
var active = false
var online = false
var stats = {}
var mobs = []
var hero = Vector3.ZERO
var yaw = 0.
var target = -1
var npc = -1
var lines = ["Witaj na szlaku żurawi."]
const C=preload("res://scripts/catalog.gd")
var icons={}
var messages=[]
const TEXT_ROWS=3
const ITEM_ROWS=4
var gains=[]
var confirm=[]
var chat_time=0.

var storage
var field: LineEdit
var drag = -1
var selected = "Nela"
var config = ConfigFile.new()
var profiles = {}
var removal_level=0
var remove_button: Button
var options = [0,0,1,1,1,1,1,1,2,2,1,0,0]
const SETTINGS = ["Rozdzielczość","Pełny ekran","VSync","Limit FPS","Cienie","Filtr ikon UI","Zasięg","Iskry","Muzyka","Efekty","Czułość","Ruch","Licznik FPS"]
const VALUES = [["1280 × 720","1920 × 1080","2560 × 1440","3840 × 2160"],["Nie","Tak"],["Nie","Tak"],["30","60","120"],["Wył.","Średnie","Dalekie"],["Liniowe","Anizotropowe"],["45 m","85 m","130 m"],["Wył.","Wł."],["0%","25%","50%","75%","100%"],["0%","25%","50%","75%","100%"],["0,5×","1×","1,5×"],["WASD","Strzałki"],["Wył.","Wł."]]
var music = AudioStreamPlayer.new()
var root
var first_row=0
var list_bar: VScrollBar
var from_talk=false

func scrollbar(at,height):
	var bar=VScrollBar.new()
	bar.position=at
	bar.size=Vector2(16,height)
	bar.focus_mode=FOCUS_NONE
	return bar

func configure_list(count,capacity,top,height):
	if not list_bar:
		list_bar=scrollbar(Vector2(1011,top),height)
		list_bar.step=1
		add_child(list_bar)
		list_bar.value_changed.connect(scroll_list)
	list_bar.max_value=maxi(capacity,count)
	list_bar.page=capacity
	list_bar.visible=count>capacity and not confirm

func scroll_list(value):
	first_row=int(value)
	if mode=="station": update_trade_buttons()
	if mode=="production": update_tree_rows()
	queue_redraw()

func previous_service():
	show_page("talk" if from_talk and npc>=0 else "hud")

var fade = 0.
var probe = false
var cursor = false
var auto_enabled=false

var look=0
var records={}
var hero_sheet
var mannequin
var preview_frame
var spirit=false
var layer_buttons=[]
var wide_preview=false
const Equipment=C.Equipment
const WING_SLOT_ICON=preload("res://assets/hud/wing_slot.svg")
const SPIRIT_TINT=Color("a7dedf")
var lens
var pin=null
var fitting
var headshot=null
var portrait_key=-1

const DEFAULTS={"cut":MOUSE_BUTTON_LEFT,"guard":MOUSE_BUTTON_RIGHT,"judgment":KEY_4,"support":KEY_3,"heavy":KEY_1,"dodge":KEY_Q,"drink":KEY_2,"cycle":KEY_TAB,"stop":KEY_X}
const PANEL_KEYS={"bestiary":KEY_B,"trades":KEY_P,"materials":KEY_N}
var forge_key=KEY_L
var assigning=""
var key_buttons={}
const INTERACT={"interact":KEY_E,"loot":KEY_F}
func register_bindings():
	var bindings=DEFAULTS.merged(INTERACT).merged(PANEL_KEYS)
	for key in bindings:
		var action="courier_"+key
		if InputMap.has_action(action): continue
		var event
		if key in ["cut","guard"]:
			event=InputEventMouseButton.new()
			event.button_index=bindings[key]
		else:
			event=InputEventKey.new()
			event.keycode=bindings[key]
		InputMap.add_action(action)
		InputMap.action_add_event(action,event)

func shortcut(key):
	var names=PackedStringArray()
	for e in InputMap.action_get_events("courier_"+key):
		if e is InputEventMouseButton:
			names.append({1:"LPM",2:"PPM",3:"ŚPM"}.get(e.button_index,e.as_text()))
		elif e is InputEventKey:
			names.append(OS.get_keycode_string(e.get_keycode_with_modifiers() if e.keycode else e.get_physical_keycode_with_modifiers()))
	return " / ".join(names) if names.size() else "—"

# Node2D overlays share the logical HUD coordinates and never receive pointer input.
var ink: CanvasItem=self
var tip_layer: Node2D
var card=Callable()
var notices=[]
var tip_right=0.

func _ready():
	tip_layer=Node2D.new()
	tip_layer.z_index=4095
	add_child(tip_layer)
	tip_layer.draw.connect(render_card)
	for j in TEXT_ROWS+ITEM_ROWS:
		var layer=Node2D.new()
		layer.z_index=50
		add_child(layer)
		notices.append(layer)
		layer.draw.connect(render_notice.bind(j))
	register_bindings()
	size=Vector2(1280,720)
	mouse_filter=MOUSE_FILTER_IGNORE
	get_tree().root.theme=A.game_theme()
	theme=A.game_theme()
	if not probe: config.load(root.realm.characters.registry())
	# Keep legacy meal and tool bookmarks pointing at the same recipes.
	if config.has_section("tracking"):
		for profile in config.get_section_keys("tracking"):
			var saved=config.get_value("tracking",profile)
			if saved is Array and saved.size()==3 and saved[0]=="recipe":
				config.set_value("tracking",profile,["work",saved[1]+int(saved[1]>=9),saved[2]])
	# Keep custom bindings. Old profiles may explicitly store the former default.
	if not config.has_section_key("panels","bestiary_b_migrated"):
		if config.get_value("panels","bestiary",KEY_B)==KEY_L:
			config.set_value("panels","bestiary",KEY_B)
		config.set_value("panels","bestiary_b_migrated",true)
	var used=[]
	for key in PANEL_KEYS:
		var code=config.get_value("panels",key,PANEL_KEYS[key])
		if code in used:
			for free in [KEY_N,KEY_G,KEY_H,KEY_V]:
				if free not in used:
					code=free
					break
		used.append(code)
		set_panel_key(key,code)
	for free in [KEY_L,KEY_U,KEY_Y,KEY_O]:
		if free not in used:
			forge_key=free
			break
	records=config.get_value("game","records",{})
	profiles=config.get_value("game","profiles",{})
	selected=config.get_value("game","selected",selected)
	auto_enabled=config.get_value("game","auto_attack",false)
	options=config.get_value("game","options",options)
	if options.size()==12: options.append(0)
	if not config.has_section_key("game","profiles"):
		profiles[selected]=Crypto.new().generate_random_bytes(24).hex_encode()
		if not probe: store()
	elif not profiles.has(selected):
		selected=profiles.keys().front() if profiles else ""
	add_child(music)
	music.finished.connect(music.play)
	apply_options()
	show_page("home")

func store():
	if probe: return
	config.set_value("game","records",records)
	config.set_value("game","profiles",profiles)
	config.set_value("game","selected",selected)
	config.set_value("game","options",options)
	config.set_value("game","auto_attack",auto_enabled)
	if not root.realm.characters.write(config):
		notify("Nie zapisano ustawień. Sprawdź listę postaci w menu.")

func refresh_profiles():
	var current=ConfigFile.new()
	if current.load(root.realm.characters.registry())!=OK: return false
	config=current
	profiles=config.get_value("game","profiles",{})
	records=config.get_value("game","records",{})
	selected=config.get_value("game","selected","")
	if not profiles.has(selected): selected=profiles.keys().front() if profiles else ""
	return true

func request_removal():
	if active or not online or mode!="select" or not profiles.has(selected): return
	show_page("checking")
	root.preview_removal.rpc_id(1,profiles[selected],selected)

func removal_preview(title,level):
	if active or mode!="checking" or selected!=title: return
	if level<1:
		show_page("select")
		notify("Postać jest aktywna lub nie można potwierdzić jej danych.")
		return
	removal_level=level
	show_page("remove")

func cancel_removal():
	if mode!="remove": return
	root.confirm_removal.rpc_id(1,"")
	show_page("select")

func submit_removal(typed):
	if active or not online or mode!="remove" or typed!=selected or not profiles.has(selected): return
	show_page("removing")
	root.confirm_removal.rpc_id(1,typed)

func removal_result(ok):
	if active or mode!="removing": return
	var title=selected
	var refreshed=refresh_profiles()
	show_page("select")
	if not refreshed: notify("Nie udało się odczytać listy postaci.")
	elif ok: notify("Usunięto postać • "+title)
	else: notify("Nie udało się usunąć postaci. Sprawdź, czy nie jest aktywna.")

func apply_options():
	var v=root.view
	v.sensitivity=(options[10]+1)*.0015
	v.arrows=options[11]==1
	v.sun.shadow_enabled=options[4]>0
	v.sun.directional_shadow_max_distance=36 if options[4]==1 else 68
	v.camera.far=[45,85,130][options[6]]
	v.sparks.emitting=options[7]==1
	texture_filter=TEXTURE_FILTER_LINEAR if options[5]==0 else TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	music.volume_db=linear_to_db(options[8]*.13)
	if probe: return
	Engine.max_fps=[30,60,120][options[3]]
	DisplayServer.window_set_vsync_mode(options[2])
	get_window().mode=Window.MODE_FULLSCREEN if options[1] else Window.MODE_WINDOWED
	if not options[1]:
		get_window().size=[Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)][options[0]]

func sound(key,pitch=1.):
	if not options[9] or probe: return
	var player=AudioStreamPlayer.new()
	add_child(player)
	player.stream=load("res://sound/"+key+".wav")
	player.pitch_scale=pitch
	player.volume_db=linear_to_db(options[9]*.13)
	player.finished.connect(player.queue_free)
	player.play()

func notify_item(k,amount,title):
	var now=Time.get_ticks_msec()
	for line in gains:
		var item=line[4]
		if item.k==k and item.title==title and now-item.stamp<=C.ITEM_MERGE_SECONDS*1000:
			item.stamp=now
			item.amount+=amount
			line[0]=C.tier_prefix(k)+title+" ×"+str(item.amount)
			line[1]=C.ITEM_NOTICE_SECONDS
			line[3]=[]
			return
	var item={"k":k,"amount":amount,"stamp":now,"title":title,"age":0.}
	gains.append([C.tier_prefix(k)+title+" ×"+str(amount),C.ITEM_NOTICE_SECONDS,[],[],item])

func tick_notices(dt):
	for j in range(mini(TEXT_ROWS,messages.size())-1,-1,-1):
		messages[j][1]-=dt
		if messages[j][1]<=0: messages.remove_at(j)
	for j in range(mini(ITEM_ROWS,gains.size())-1,-1,-1):
		gains[j][4].age+=dt
		gains[j][1]-=dt
		if gains[j][1]<=0: gains.remove_at(j)

func notify(msg,discovery=[],cue="",priority=false):
	if priority: messages.push_front([msg,4.,discovery])
	else: messages.append([msg,4.,discovery])

	sound(cue if cue else ("reward" if "+" in msg else "bell"))

func button(title,x,y,w,callable,primary=false,h=42,parent=null):
	var btn=Button.new()
	btn.text=title
	btn.position=Vector2(x,y)
	btn.custom_minimum_size=Vector2(w,h)
	btn.focus_mode=FOCUS_NONE
	if primary: btn.theme_type_variation="AtlasPrimary"
	if w>0:
		btn.clip_text=true
		btn.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	btn.pressed.connect(callable)
	if parent:
		parent.add_child(btn)
		return btn
	btn.mouse_entered.connect(sound.bind("bell"))
	add_child(btn)
	return btn

func text_input(x,y,w,limit,callback):
	field=LineEdit.new()
	field.position=Vector2(x,y)
	field.custom_minimum_size=Vector2(w,42)
	field.max_length=limit
	field.text_submitted.connect(callback)
	add_child(field)
	field.grab_focus()

func back():
	show_page("pause" if active else "home")

func create_hero(value):
	var title=value.strip_edges()
	if title.length()<2 or profiles.has(title) or profiles.size()>=8:
		notify("Wpisz nowe imię (2–14 znaków). Limit 8 postaci.")
		return
	profiles[title]=Crypto.new().generate_random_bytes(24).hex_encode()
	records[title]=[look,[1,0,0,0,0,0,0,0,0,0,0],1,"Świerkowa Przystań"]
	choose(title)

func choose(title):
	if not profiles.has(title): return
	selected=title
	store()
	show_page("select" if mode=="select" else "home")

func toggle_auto():
	auto_enabled=not auto_enabled
	if active: root.send("auto_mode",int(auto_enabled))
	store()
	show_page("settings")

func change_option(i):
	options[i]=(options[i]+1)%VALUES[i].size()
	apply_options()
	store()
	show_page("settings")

func play():
	if not online or active or not profiles.has(selected): return
	gains.clear()
	root.enter.rpc_id(1,profiles[selected],selected,records.get(selected,[0])[0],auto_enabled)
	show_page("connecting")

var category=0
var category_buttons=[]
var bag_view=[]
var headers={}
var bag_snapshot=[]

func select_category(group):
	category=group
	for j in category_buttons.size():
		var tab=category_buttons[j]
		tab.modulate=Color.WHITE if j==group else Color(.76,.81,.87)
		tab.button_pressed=j==group

func filter_bag(group):
	select_category(group)
	drag=-1
	first_row=0
	list_bar.value=0
	rebuild_bag()

func rebuild_bag():
	bag_view.clear()
	bag_snapshot=stats.bag.duplicate()
	headers.clear()
	# Only the presentation order changes. Padding never refers to a server slot.
	for group in ([category] if category else range(1,C.CATEGORIES.size())):
		var buckets={}
		for i in bag_snapshot.size():
			var k=bag_snapshot[i]
			if C.category(k)!=group: continue
			var label=C.group(k) if category else C.category_name(k)
			if not buckets.has(label): buckets[label]=[]
			buckets[label].append(i)
		for label in buckets:
			while bag_view.size()%6: bag_view.append(-1)
			headers[bag_view.size()/6]=label
			bag_view.append_array(buckets[label])
	configure_list((bag_view.size()+5)/6,3,245,297)
	first_row=int(list_bar.value)
	list_bar.position.x=1100
	queue_redraw()

func category_tabs(origin,width,on_select):
	var pitch=mini(43,width/C.CATEGORIES.size())
	for i in C.CATEGORIES.size():
		var tab=button("",origin.x+pitch*i,origin.y,pitch-3,on_select.bind(i),false,36)
		tab.toggle_mode=true
		tab.tooltip_text=C.CATEGORIES[i][0]
		tab.add_theme_stylebox_override("pressed",tab.get_theme_stylebox("hover"))
		var symbol=C.CATEGORIES[i][1]
		if symbol:
			tab.icon=load(C.file(symbol,"png"))
			tab.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
			tab.expand_icon=true
			tab.add_theme_constant_override("icon_max_width",30)
		else: tab.text="?"
		category_buttons.append(tab)
	select_category(C.Category.ALL)

func bag_filters():
	configure_list(4,4,245,297)
	category_tabs(Vector2(625,165),480,filter_bag)
	filter_bag(C.Category.ALL)

var passive_buttons=[]
var special_buttons=[]
var talk_tasks=[]
var errand_button: Button
var report_button: Button
var talk_state=[]
func show_page(next):
	claim_button=null
	var turning=(mode in BOOK_TABS and next in BOOK_TABS) or (next=="bestiary" and mode==next)
	for key in leaves: leaf_offsets[key]=leaves[key].scroll_vertical
	leaves.clear()
	knowledge_buttons.clear()
	skill_picks.clear()
	errand_button=null
	report_button=null
	category_buttons.clear()
	passive_buttons.clear()
	special_buttons.clear()
	if next!="station" or mode!="station":
		from_talk=mode=="talk" and next in ["shop","sale","upgrade","forge","station","gems"]
	trade_actions.clear()
	track_buttons.clear()
	recipe_ids.clear()
	list_bar=null
	if next!="order": order_owner=-1
	order_button=null
	assigning=""
	key_buttons.clear()
	remind("")
	if active and online and mode=="hud" and next!="hud": root.send("stop_series")
	raising=false
	tip_key=""
	if initialized and next in ["bag","map","quests","loot","talk"]: learned("done_"+next)
	for child in get_children():
		if child is Control:
			remove_child(child)
			child.queue_free()

	hero_sheet=null
	spirit=false
	wide_preview=false
	layer_buttons.clear()
	preview_frame=null
	mannequin=null
	if next=="quests" and mode!="quests": journal_tab=first_journal_tab(stats)
	mode=next
	first_row=0
	confirm=[]
	cursor=false
	drag=-1
	fade=0. if turning else .22
	if not probe or "--focus-test" in root.args: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if next=="hud" else Input.MOUSE_MODE_VISIBLE
	var track="trail" if active else "dusk"
	if not probe and (not music.stream or not music.stream.resource_path.ends_with(track+".wav")):
		music.stream=load("res://sound/"+track+".wav")
		music.play()
	if next in BOOK_VIEWS: open_knowledge()
	match next:
		"barnaba":
			wreck_reply=button("",345,549,590,reply_barnaba,true)
			wreck_reply.add_theme_font_size_override("font_size",16)
			wreck_reply.text=wreck_lines[wreck_line][1]
			button("×",960,390,42,show_page.bind("hud"))
		"quests": journal_controls()
		"production":
			button("Wstecz",261,99,110,exit_tree_view,false,40)
			button("×",974,99,44,show_page.bind("hud"),false,40)
			prepare_tree()
		"trades": profession_list()
		"station": station_controls()
		"home":
			apply_profile(root.view.courier,selected)
			button("G R A J",92,270,308,play,true,52).disabled=not online or not profiles.has(selected)
			for i in 4:
				button(["Wybór postaci","Stwórz postać","Ustawienia","Autorzy"][i],92,336+49*i,308,show_page.bind(["select","create","settings","credits"][i]))
			button("Wyjdź z gry",92,549,308,get_tree().quit)
		"pause":
			for i in 5: button(["Wróć do gry","Postać","Ekwipunek","Dziennik zadań","Ustawienia"][i],480,190+i*52,320,show_page.bind(["hud","hero","bag","quests","settings"][i]),i==0)
			button("Wróć do menu głównego",480,450,320,root.logout)
			button("Pomoc i samouczek",480,502,320,show_page.bind("help"))
			button("Wyjdź z gry",480,554,320,root.exit_game)
		"help":
			button("Pomiń samouczek",316,496,302,tutorial.bind(true))
			button("Powtórz wskazówki",660,496,302,tutorial.bind(false))
			button("Wróć",535,569,210,show_page.bind("pause"))
		"select":
			if not probe: refresh_profiles()
			if profiles:
				studio(660,169,324,359)
				inspect_profile(selected)
				var i=0
				for title in profiles:
					button(title,302,171+i*47,302,choose.bind(title),title==selected)
					i+=1
				var remove=button("Usuń postać",302,572,208,request_removal)
				remove.add_theme_color_override("font_color",Color("ff9880"))
				remove.disabled=not online
				button("Graj",770,572,208,play,true).disabled=not online
			else:
				button("Stwórz postać",500,340,280,show_page.bind("create"),true)
		"remove":
			text_input(436,369,408,32,submit_removal)
			field.placeholder_text="Imię postaci"
			field.alignment=HORIZONTAL_ALIGNMENT_CENTER
			field.add_theme_font_size_override("font_size",19)
			button("Anuluj",383,497,238,cancel_removal)
			remove_button=button("Usuń na zawsze",657,497,238,func(): submit_removal(field.text))
			remove_button.disabled=true
			remove_button.add_theme_color_override("font_color",Color("ff9880"))
			remove_button.add_theme_color_override("font_disabled_color",Color("867b78"))
			field.text_changed.connect(func(value): remove_button.disabled=value!=selected)
		"create":
			look=0
			studio(648,166,355,378)
			text_input(279,182,230,14,create_hero)
			for i in 7:
				var btn=button(option_label(i),279,234+i*37,230,cycle_look.bind(i),false,33)
				btn.name="Look"+str(i)
				button("Losuj",521,234+i*37,86,random_feature.bind(i),false,33)
			field.placeholder_text="Imię kuriera"
			button("Losuj",521,182,86,random_name)
			button("Losuj wygląd",279,504,159,random_look,true)
			button("Domyślny",450,504,157,reset_look)
			button("Utwórz",760,572,218,func(): create_hero(field.text),true)
		"settings":
			button("Automatyczny atak  •  "+("Wł." if auto_enabled else "Wył."),648,519,336,toggle_auto,false,36)
			for key in PANEL_KEYS:
				key_buttons[key]=button(panel_label(key),293+234*PANEL_KEYS.keys().find(key),464,223,assign_key.bind(key))
				key_buttons[key].add_theme_font_size_override("font_size",15)
				key_buttons[key].tooltip_text="Kliknij i naciśnij wolny klawisz. Esc anuluje."
			button(SETTINGS[12]+"  •  "+VALUES[12][options[12]],293,519,322,change_option.bind(12),false,36)
			for i in 12:
				button(SETTINGS[i]+"  •  "+VALUES[i][options[i]],293+355*(i%2),166+49*(i/2),336,change_option.bind(i))
		"chat":
			text_input(20,605,355,120,func(s):
				if s.strip_edges()!="": root.chat.rpc_id(1,s)
				show_page("hud"))
		"gems":
			gem_controls()
		"talk":
			talk_tasks=npc_tasks(npc)
			talk_state=conversation_state()
			var row=R.side(stats,npc)
			if R.reporter(stats)==npc:
				report_button=button(R.report_label(stats.chapter)+" • Fabuła",303 if row else 470,397,324,root.send.bind("report",npc,stats.chapter),true)
			elif R.story_target(stats,"talk")==npc and stats.chapter==2:
				report_button=button("Porozmawiaj • Fabuła",303 if row else 470,397,324,root.send.bind("talk",npc),true)
			if row:
				var active_task=R.progress(stats,npc)>=0
				var action=root.send.bind("errand",npc,R.side_token(stats,npc))
				var label="Przyjmij zadanie"
				if active_task:
					label="Zdaj raport • Poboczne"
					if not R.ready_side(stats,npc) and row[0]!="deliver":
						action=show_page.bind("hud")
						label="W drogę"
				errand_button=button(label,652 if report_button else 470,397,324,action,true)
				errand_button.add_theme_font_size_override("font_size",17)
				errand_button.tooltip_text=row[5]
			if npc==5 and R.service(stats,"gems"):
				button("Szlif Żurawitów",486,457,308,open_gems,true)
				if not stats.seal_quest:
					button("Pokaż otwarty slot" if stats.orb_open else "Przyjmij • Serce ze śniegu",466,511,348,accept_seal)
				elif R.seal_ready(stats): button("Oddaj pieczęć • Serce ze śniegu" if stats.seal_quest==1 else "Zdaj raport • Serce ze śniegu",454,511,372,accept_seal)
			if npc==1 and not R.service(stats,"smith") and forge_access():
				button("Warsztat",538,460,203,show_page.bind("forge"))
			if npc==1 and R.service(stats,"smith"):
				button("Kup",321,460,203,show_page.bind("shop"))
				if forge_access(): button("Warsztat",538,460,203,show_page.bind("forge"))
				if R.service(stats,"upgrade"): button("Ulepszanie",755,460,203,show_page.bind("upgrade"))
				if stats.dispatch==1: button("Oddaj meldunek",762,516,212,root.send.bind("dispatch",1))
			if npc==4 and R.service(stats,"kitchen"):
				button("Kup",427,460,207,show_page.bind("shop"))
				var kitchen=button("Kuchnia",648,460,207,open_station.bind("hearth"))
				if not at_station("hearth"):
					kitchen.disabled=true
					kitchen.tooltip_text="Podejdź bliżej paleniska Malwy"
			if npc==2 and R.service(stats,"trade"):
				button("Kup",427,460,207,show_page.bind("shop"))
				button("Sprzedaj",648,460,207,show_page.bind("sale"))
			if npc in stats.commissions: order_button=button("Zlecenie",556,516,172,open_order)
			update_orders()

		"order":
			button("Wróć do rozmowy",283,550,205,show_page.bind("talk"))
			claim_button=button("Odbierz nagrodę",771,550,220,send_order)
			update_orders()
		"storage":
			storage=preload("res://scripts/storage.gd").new()
			storage.open(self)
		"skills":
			var choices=book_leaf("loadout",Rect2(264,336,754,112))
			for op in C.ACTIVE_GROUPS:
				var group=C.ACTIVE_GROUPS[op]
				var grid=GridContainer.new()
				grid.columns=mini(3,group.choices.size())
				grid.add_theme_constant_override("h_separation",6)
				choices.add_child(grid)
				for i in group.choices.size():
					var btn=book_button(grid,"",root.send.bind(op,i),false,49,12)
					btn.set_meta("group_id",op)
					btn.set_meta("choice",i)
					btn.icon=active_icon(group.choices[i].icon)
					btn.add_theme_constant_override("icon_max_width",36)
					btn.clip_text=true
					special_buttons.append(btn)
			refresh_specials()
			var index=0
			for item in [17]+C.FOOD.keys():
				if item in stats.bag:
					var label=info(item)[0]+(" +%d"%C.FOOD[item] if item in C.FOOD else "")
					var supply=button(label,262+191*(index%4),475+31*(index/4),188,bind_supply.bind(item),item==quick,30)
					supply.add_theme_font_size_override("font_size",12)
					supply.icon=load(C.file(item,"png"))
					supply.add_theme_constant_override("icon_max_width",24)
					index+=1
			button("Pasywne",363,569,255,show_page.bind("passives"))
			button("Wróć",665,569,245,show_page.bind("hud"))
		"passives":
			for i in range(1,C.PASSIVES.size()):
				passive_buttons.append(button("",313+367*(i-1),470,284,select_passive.bind(i)))
			refresh_passives()
			button("Umiejętności",510,564,260,show_page.bind("skills"))
		"upgrade":
			main_slot=-1
			sacrifice=-1
			selection_seq=stats.smith_seq
			upgrade_button=button("Ulepsz",690,574,250,submit_upgrade,true)
			upgrade_button.disabled=true
			finish_button=button("",936,393,46,toggle_finish,false,35)
			finish_button.icon=preload("res://assets/hud/bookmark.svg")
			finish_button.visible=false

		"forge":
			craft_buttons.clear()
			bookmarks.clear()
			forge_pointer=false
			pins.clear()
			for i in Forge.COUNT+Forge.permanent(stats).size():
				var pin=button("",996,forge_y(i)+20,38,pin_design.bind(i))
				pin.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
				pins.append(pin)
				var work=button("",819,forge_y(i)+20,163,craft_row.bind(i))
				work.add_theme_color_override("font_disabled_color",DIM)
				craft_buttons.append(work)
				var bookmark=button("",246,forge_y(i)+20,31,track_design.bind(i))
				bookmark.icon=preload("res://assets/hud/bookmark.svg")
				bookmark.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
				bookmarks.append(bookmark)
			if R.service(stats,"mill") and at_station("workshop"):
				button("Stałe receptury",521,568,219,open_station.bind("workshop"))
			refresh=button("",764,568,218,request_offer)
			refresh.icon=preload("res://assets/hud/refresh.svg")
			refresh.add_theme_constant_override("h_separation",10)
			refresh.tooltip_text="Losuj tylko odblokowane projekty. Materiały nie wpływają na wynik."

			update_forge()
		"hero":
			hero_sheet=preload("res://scripts/hero_sheet.gd").new()
			hero_sheet.open(self)
		"loot","shop","sale":
			if next=="loot": button("R   Zbierz wszystko",381,572,246,root.send.bind("pickup",0,0),true)
			if next=="loot": button("Zamknij",650,572,222,show_page.bind("hud"))
			configure_list(market().size(),6,174,348)
		"offline":
			button("Połącz ponownie",480,320,320,func(): get_tree().call_deferred("reload_current_scene"))
			button("Wyjdź",480,380,320,get_tree().quit)
	if next in ["talk","shop","sale","upgrade","forge","trades","station","gems"]:
		button("×",974,99,44,show_page.bind("hud"),false,40).tooltip_text="Zamknij"
		if from_talk:
			button("Wstecz",261,99,110,previous_service,false,40)
	if next=="bag":
		bag_filters()
		equipment_tabs(self,160,103,135)
		studio(244,164,227,290)
		fitting.hide()
		mannequin.goal[14]=PackedByteArray(stats.gear)
		mannequin.goal[15]=stats.get("look",0)
	if next=="shop" and npc>=0: learned("merchant_"+str(npc))
	if next in ["forge","station","map"]:
		tree_link=button("",910,101,43,open_tree_view,false,36)
		tree_link.icon=preload("res://assets/hud/bookmark.svg")
		tree_link.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		tree_link.tooltip_text="Drzewko produkcji"
		tree_link.visible=has_tracked_recipe()
	else: tree_link=null
	if next=="map" and tracking():
		button("Zakończ śledzenie",823,569,203,clear_tracking,false,38)
		if tracked_entries().size()>1:
			button("↻",766,569,45,cycle_tracking,false,38).tooltip_text="Następny śledzony cel"
	if next in ["select","create","credits","settings","bag","map","quests"]:
		button("Wróć",296 if next=="create" else 535,572,210,show_page.bind("hud") if active and next!="settings" else back)

func update_face():
	var value=stats.get("look",0)
	var gear=PackedByteArray(stats.get("gear",[]))
	var identity=hash([value,gear])
	if portrait_key==identity: return
	portrait_key=identity
	if headshot: headshot.queue_free()
	headshot=SubViewport.new()
	headshot.size=Vector2i(160,160)
	headshot.own_world_3d=true
	headshot.transparent_bg=true
	add_child(headshot)
	var actor=preload("res://scripts/avatar.gd").new()
	headshot.add_child(actor)
	actor.spawn(0,[Vector3.ZERO,-.22,0,false,"",0,0,false,0,0,0,0,0,0,gear,value],true)
	actor.customize(value)
	actor.set_process(false)
	var camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=.51
	camera.position=Vector3(0,1.635,3)
	headshot.add_child(camera)
	var key=DirectionalLight3D.new()
	key.rotation_degrees=Vector3(-24,28,0)
	key.light_energy=1.6
	headshot.add_child(key)
	headshot.render_target_update_mode=SubViewport.UPDATE_ONCE
	faces["Courier"]=headshot.get_texture()

func remember():
	update_face()
	if probe or not stats.has("gear"): return
	var zone="Świerkowa Przystań" if abs(hero.z)<14 else ("Tarniny" if hero.z>0 else ("Ruiny" if hero.z< -33 else "Mglisty las"))
	if R.Threat.deep(hero): zone="Pusta Zmiana"
	elif absf(hero.x+49)<5 and hero.z< -4: zone="Sztolnia poczty"
	if Hex.region(hero) in [2,4,Hex.BOG]: zone=Hex.CELLS[Hex.region(hero)].title
	var entry=[stats.get("look",0),stats.gear.duplicate(),stats.level,zone]
	if records.get(selected)!=entry:
		records[selected]=entry
		store()

func option_label(i):
	var labels=["Cera","Włosy","Oczy","Kaftan","Sylwetka","Twarz","Fryzura"]
	var names=[["Miód","Len","Miedź","Orzech"],["Kasztan","Rude","Złote","Czarne"],["Jadeit","Błękit","Bursztyn","Mech"],["Morski","Karmin","Indygo","Leśny"],["Regularna","Smukła","Barczysta"],["Owalna","Kanciasta"],["Krótka","Dłuższa"]]
	return labels[i]+"   ›   "+names[i][(look>>(2*i))&3]

func random_name():
	var names=["Dobra","Gniewka","Mila","Tomir","Jaruna","Radomir","Witosz","Luba","Sławka","Czcibor","Dobromił","Zorza"]
	field.text=names.filter(func(n): return n!=field.text and not profiles.has(n)).pick_random()

func random_feature(i):
	var count=[4,4,4,4,3,2,2][i]
	var shift=i*2
	var value=(((look>>shift)&3)+randi_range(1,count-1))%count
	look=(look&~(3<<shift))|(value<<shift)
	get_node("Look"+str(i)).text=option_label(i)
	mannequin.goal[15]=look

func random_look():
	var old=look
	reset_look()
	for i in 7:
		if randf()>1./[4,4,4,4,3,2,2][i]: random_feature(i)
	if look==old: random_feature(3)

func reset_look():
	look=0
	for i in 7: get_node("Look"+str(i)).text=option_label(i)
	mannequin.goal[15]=0

func cycle_look(i):
	var shift=2*i
	look=(look&~(3<<shift))|(((((look>>shift)&3)+1)%(2 if i>4 else (3 if i==4 else 4)))<<shift)
	get_node("Look"+str(i)).text=option_label(i)
	mannequin.goal[15]=look

func apply_profile(actor,title):
	var entry=records.get(title,[0,[1,0,0,0,0,0,0,0,0,0,0],1,""])
	actor.goal[14]=PackedByteArray(entry[1])
	actor.goal[15]=entry[0]
	actor.goal[10]=entry[1][0]
	actor.goal[12]=entry[1][2]
	return entry

func inspect_profile(title):
	var entry=apply_profile(mannequin,title)
	fitting.text="Poz. %d  ·  %s"%[entry[2],entry[3]] if records.has(title) else "Dane po zalogowaniu"

func studio(x,y,w,h):
	var frame=SubViewportContainer.new()
	preview_frame=frame
	frame.position=Vector2(x,y)
	frame.size=Vector2(w,h)
	add_child(frame)
	var stage=SubViewport.new()
	stage.size=Vector2i(w,h)
	stage.transparent_bg=true
	stage.own_world_3d=true
	frame.add_child(stage)
	lens=Camera3D.new()
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.size=2.27
	lens.position=Vector3(0,1,4)
	stage.add_child(lens)
	for angle in [-38,138]:
		var light=DirectionalLight3D.new()
		light.rotation_degrees=Vector3(-28,angle,0)
		light.light_energy=1.45 if angle<0 else .7
		stage.add_child(light)
	mannequin=preload("res://scripts/avatar.gd").new()
	stage.add_child(mannequin)
	mannequin.outfit.preview=true
	mannequin.spawn(0,[Vector3.ZERO,-.26,0,false,"",0,0,false,0,0,0,0,0,0,PackedByteArray(),0],true)
	fitting=Label.new()
	fitting.position=Vector2(x,y+h)
	fitting.size.x=w
	fitting.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	fitting.text="Przeciągnij  ·  kółko myszy"
	fitting.add_theme_font_size_override("font_size",13)
	add_child(fitting)
	frame.gui_input.connect(func(e):
		if e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT: mannequin.goal[1]+=e.relative.x*.015
		if e is InputEventMouseButton and e.pressed and e.button_index in [4,5]:
			lens.size=clampf(lens.size+(.22 if e.button_index==5 else -.22),.64,7. if wide_preview else 2.4)
			lens.position.y=1.+(2.27-minf(lens.size,2.27))*.4)

var lessons={}
var tip_key=""
var tip_age=0.
var initial_yaw=0.
var initialized=false

func learned(key):
	if lessons.has(key): return
	lessons[key]=true
	if not probe:
		config.set_value("guides",profiles[selected],lessons)
		store()

func tutorial(skip):
	root.send("training",int(skip))
	lessons={}
	learned("skip" if skip else "restart")
	tip_key=""
	show_page("hud")

func objective():
	if R.reporter(stats)>=0: return R.READY+" • "+R.resident_name(R.reporter(stats))
	if R.MAIN[stats.chapter][0]=="help": return "Pomoc mieszkańcom   "+count(stats.chapter)+"   •   J"
	return R.MAIN[stats.chapter][6]

func active_icon(key):
	if key is int: return load(C.file(key,"png"))
	if key in ["heavy","dodge"]: return load("res://assets/hud/"+key+".png")
	if not art.has(key): art[key]=load("res://assets/hud/"+key+".svg")
	return art[key]

func refresh_specials():
	for btn in special_buttons:
		var group=C.ACTIVE_GROUPS[btn.get_meta("group_id")]
		var index=btn.get_meta("choice")
		var spec=group.choices[index]
		var binding=shortcut(group.key)
		var selected=stats[group.field]==index
		var level=C.REQUIRED_LEVEL[spec.id]
		var locked=stats.level<level
		var busy=stats.peace>0 or stats.lock>0 or stats.focus>=0
		busy=busy or (group.field=="support" and stats.aura>0)
		var state=[selected,locked,busy,binding]
		if btn.get_meta("last_state",[])==state: continue
		btn.set_meta("last_state",state)
		selected=selected and not locked
		btn.disabled=selected or locked or busy
		var status="Na pasku · "+binding if selected else ("Zablokowane" if locked else ("Po walce" if busy else "Przypisz"))
		btn.text="%s • %s\n%s"%[group.label,spec.title,status+" · poz. "+str(level)]
		btn.add_theme_color_override("font_disabled_color",ACCENT if selected else DIM)
		btn.tooltip_text="\n".join(skill_details(spec))

func skill_seconds(seconds):
	return ("%.2f"%seconds).trim_suffix("0").trim_suffix("0").trim_suffix(".").replace(".",",")

func carrier_status(key):
	var rule=C.Equipment.requirement(key)
	if not rule: return ""
	return "Wymagane wyposażenie • "+C.SLOTS[rule.slot]+("  (spełnione)" if C.Equipment.compatible(stats.gear,rule) else "  (brak)")

func skill_details(spec):
	var lines=[C.Skills.effect(spec)]
	if carrier_status(spec.id): lines.append(carrier_status(spec.id))
	if spec==C.Skills.JUDGMENT: lines.append("Skrót   "+shortcut(spec.id))
	if spec.has("parameter"):
		lines.append("%s   %d szt."%[spec.parameter,C.Skills.passive_value(stats,spec)])
	if spec.get("requires",""): lines.append(spec.requires.format(spec))
	if spec.get("stacking",""): lines.append(spec.stacking)
	if spec.id==C.Skills.CUT.id and stats.gear[0]:
		var k=stats.gear[0]
		var speed=stats.speed_bonus
		lines.append("%s • %d WYT • odstęp %s s • zasięg %s m"%[info(k)[0],C.WEAPONS[k][4],skill_seconds(C.interval(k,speed)),skill_seconds(C.WEAPONS[k][1])])
	if spec.id==C.Skills.GUARD.id and stats.reduction: lines.append("Redukcja obrażeń   %d%%"%stats.reduction)
	if spec in C.PASSIVE_CHOICES:
		lines.append("Od poziomu %d • wybierz pasyw pod K poza walką. Działa do zmiany wyboru."%C.PASSIVE_LEVEL)
	for group in C.ACTIVE_GROUPS.values():
		if not group.choices.has(spec): continue
		var condition="Załóż broń." if group.weapon else "Poza strefą bezpieczną."
		lines.append("Poz. %d • pod K przypisz do slotu %s (%s). %s"%[C.REQUIRED_LEVEL[spec.id],group.label,shortcut(group.key),condition])
		lines.append("Wspólna odnowa slotu. Zmiana poza walką.")
	if spec.get("cost",0): lines.append("Koszt   %d WYT"%spec.cost)
	if spec.get("duration",0): lines.append("Działanie   %s s"%skill_seconds(spec.duration))
	if spec.get("cooldown",0):
		var cd=C.cast_cooldown(stats,spec.cooldown) if spec.id in C.CASTS else spec.cooldown
		lines.append("Odnowienie   %s s"%skill_seconds(cd))
	if spec.has("time"):
		var stops=["inna akcja bojowa","wylogowanie"]
		if spec.movement: stops.push_front("ruch")
		if spec.damage: stops.push_front("utrata HP")
		lines.append("Przygotowanie   %s s"%skill_seconds(spec.time))
		lines.append("Przerywa je %s. Odnowienie po przerwaniu trwa %s s."%[", ".join(stops),skill_seconds(C.cast_cooldown(stats,spec.cooldown,true))])
	return lines


func bind_supply(item):
	set_quick(item)
	show_page("skills")

func hint_once(key,message,seconds=7.):
	if not initialized or lessons.has("skip") or lessons.has("done_"+key): return ""
	if tip_key!=key:
		if lessons.has("seen_"+key): return ""
		learned("seen_"+key)
		tip_key=key
		tip_age=0.
	if tip_age>=seconds: return ""
	if key in ["talk","resource","bench"] or (key=="loot" and hint_object.begins_with("drop")):
		hint_used=true
	return message

func guide():
	if not initialized or lessons.has("skip") or stats.task: return ""
	if at_bench():
		var bench_tip=hint_once("bench",shortcut("interact")+"  ·  Tu odzyskasz narzędzie po nauce fachu.")
		if bench_tip: return bench_tip
	if hint_object.begins_with("site"):
		var tutorial_tip=hint_once("resource",shortcut("interact")+"  ·  Zbierz zasób. Kilof zdobędziesz za pomoc Rucie.")
		if tutorial_tip: return tutorial_tip
	if stats.practice>0:
		if stats.practice<.47: return hint_once("dodge",shortcut("dodge")+"  ·  Teraz unik!")
		return hint_once("signal","Zaczekaj na złoty sygnał Żelisa.")
	if npc>=0 and not lessons.has("done_talk"):
		var meet=hint_once("talk",shortcut("interact")+"  ·  Porozmawiaj z mieszkańcem")
		if meet: return meet
	if stats.chapter==0:
		if not lessons.has("move") and not stats.delivery:
			var movement=hint_once("move","Pierwsza służba kuriera  ·  WASD — rusz na plac")
			if movement: return movement
		if not lessons.has("camera") and npc<0 and not stats.delivery:
			var camera_tip=hint_once("camera","Rozejrzyj się myszą.")
			if camera_tip: return camera_tip
		return hint_once("quests",objective()+"   ·   J — dziennik",9.)
	if stats.safe and (R.doing(stats,3,"practice") or (R.service(stats,"practice") and not stats.trained)):
		if 2 in stats.bag and stats.gear[1]!=2: return hint_once("bag","I  ·  Otwórz torbę i załóż kaftan od Żelisa")
		if npc==3: return hint_once("lesson","Stań przy Żelisie i naciśnij "+shortcut("cut")+", aby rozpocząć próbę.")
	if stats.satiety<80:
		var food=hint_once("food","Posiłki uzupełniają najedzenie i przyspieszają regenerację poza walką.")
		if food: return food
	if stats.hp<stats.maxhp and 17 in stats.bag:
		var medicine=hint_once("bandage","Kliknij opatrunek w torbie lub na pasku. Stój bez ruchu i unikaj obrażeń przez 2,5 s.")
		if medicine: return medicine
	if stats.chapter==1 and not stats.safe and not lessons.has("attack"):
		return hint_once("fight","Zwróć się ku wilkowi i wykonaj zamach lewym przyciskiem myszy.")
	if stats.chapter==2 and npc!=1: return hint_once("smith","Odwiedź kuźnię Ruty na północnym zachodzie.")
	return ""

func _process(dt):
	if mode=="barnaba" and (stats.hp<=0 or Barnaba.near(stats,hero)!=0 or stats.barnaba!=wreck_stage):
		show_page("hud")
	if mode=="quests" and journal_tab==0 and journal_step!=stats.chapter: show_page("quests")
	if tree_link: tree_link.visible=has_tracked_recipe()
	if mode=="materials": material_book.sync(self)
	if mode in ["bestiary",CATALOGUE] and book_snapshot!=book_state(): show_page(mode)
	if mode=="bag" and bag_snapshot!=stats.bag:
		drag=-1
		rebuild_bag()
	if mode=="gems" and gem_seq!=stats.smith_seq: open_gems()
	if mode=="production": refresh_production()
	if mode=="skills": refresh_specials()
	if mode=="passives": refresh_passives()
	if mode=="forge": update_forge()
	if mode=="upgrade": sync_upgrade()
	if mode in ["talk","order"]: update_orders()
	if mode=="trades" and profession_state!=[stats.skills,stats.kit,stats.errands]:
		show_page("trades")
	if mode=="station":
		if not recipe_ids or not at_station(station_key): show_page("hud")
		elif displayed_kit!=stats.kit: show_page("station")
		else: update_trade_buttons()
	if active and not stats.is_empty():
		if not initialized:
			initialized=true
			initial_yaw=yaw
			quick=config.get_value("quick",profiles[selected],17)
			lessons=config.get_value("guides",profiles[selected],{} if stats.chapter==0 else {"skip":true})
		if mode=="hud":
			tip_age+=dt
			if root.view.direction().length_squared()>.1: learned("move")
			if stats.trained: learned("done_dodge")
			if absf(yaw-initial_yaw)>.07: learned("camera")
			if stats.pose==1 and not stats.safe: learned("attack")
			if stats.cd[3]>0: learned("done_bandage")

	if mannequin and mode in ["bag","hero"]: preview_equipment()
	if mannequin and mannequin.goal[14].size()>=3:
		mannequin.goal[10]=mannequin.goal[14][0]
		mannequin.goal[12]=mannequin.goal[14][2]
	chat_time-=dt
	tick_notices(dt)
	fade=maxf(0,fade-dt)
	modulate.a=1.-fade*3.
	queue_redraw()

func panel(x,y,w,h,col=INK):
	if ink==tip_layer: tip_right=x+w-10
	ink.draw_style_box(A.surface(col),Rect2(x,y,w,h))

func diamond(p,r,c):
	ink.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func txt(s,x,y,n=16,c=WHITE,width=-1,fancy=false):
	var font=serif if fancy else ui
	if ink==tip_layer and tip_right>x:
		var limit=width if width>0 else tip_right-x
		while n>10 and font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>limit: n-=1
	if Currency.MARK in str(s):
		Currency.draw(ink,font,str(s),x,y,n,c,width)
		return
	ink.draw_string(font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,n,c)

var faces={}
func portrait(p,r,key="Courier"):
	if not faces.has(key): faces[key]=load("res://assets/faces/"+key+".png")
	var points=PackedVector2Array()
	var uv=PackedVector2Array()
	for i in 64:
		var v=Vector2.from_angle(i*TAU/64)
		points.append(p+r*v)
		uv.append(Vector2(.5,.5)+v*.5)
	ink.draw_circle(p,r+4,A.PAPER)
	ink.draw_circle(p,r+2,ACCENT)
	ink.draw_circle(p,r,Color("22434a"))
	ink.draw_polygon(points,PackedColorArray([Color.WHITE]),uv,faces[key])
	ink.draw_arc(p,r+.25,0,TAU,64,ACCENT,1.25,true)
	diamond(p+Vector2.DOWN*(r+1),3,ACCENT)

func render_card():
	if card.is_valid():
		ink=tip_layer
		card.call()
		ink=self
		tip_right=0.

func card_position(p,w,h):
	var x=p.x+18 if p.x+18+w<=size.x-10 else p.x-w-18
	return Vector2(clampf(x,10,size.x-w-10),clampf(p.y-h*.45,10,size.y-h-10))

func _draw():
	card=Callable()
	tip_layer.queue_redraw()
	if active and options[12]:
		draw_rect(Rect2(1197,2,79,23),A.VEIL)
		txt("%d FPS"%Engine.get_frames_per_second(),1197,19,14,WHITE,79)
	if not active:
		for i in 170:
			draw_rect(Rect2(i*5,0,5,720),Color(A.PAPER,clampf(1.17-i*.007,0,1)))
		if mode=="home":
			draw_texture_rect(ICON,Rect2(103,45,286,99),false)
			txt("Szept Żurawi",0,194,53,WHITE,492,true)
			txt("D O L I N A   M G I E Ł",0,229,14,ACCENT,492)
			txt("Kurier   /   "+selected if selected else "Brak postaci",0,635,16,WHITE,492)
			diamond(Vector2(50,682),5,Color("67e8b3") if online else ACCENT)
			txt("Serwer lokalny  •  "+("online" if online else "łączenie…"),65,687,14,DIM)
			txt("v 0.7.0",350,687,14,ACCENT)
	if active and not stats.is_empty() and mode in ["hud","chat"]:
		hud()
		region_title()
	if mode=="barnaba": draw_barnaba()
	if mode not in ["home","hud","chat","hero","barnaba"]:
		draw_rect(Rect2(0,0,1280,720),Color(A.SHADE,.55))
		if mode in BOOK_VIEWS: draw_knowledge()
		elif mode=="bag": panel(132,83,1016,554,A.PAPER)
		else: panel(245,83,790,554,A.PAPER)
		if mode!="storage" and mode not in BOOK_VIEWS:
			draw_line(Vector2(285,155),Vector2(995,155),A.SAGE)
			draw_texture_rect(A.QUILL,Rect2(1090 if mode=="bag" else 278,97,46,46),false)
		txt({"production":"Śledzone receptury","gems":"Szlif Żurawitów","passives":"Umiejętności pasywne","storage":"Magazyn poczty","order":"Zlecenie","trades":"Profesje","station":T.STATIONS.get(station_key,{}).get("title",""),"skills":"Umiejętności i zapasy","help":"Poradnik kuriera","upgrade":"Ulepszanie u Ruty","forge":"Warsztat Ruty","sale":"Sprzedaż • Iwo","shop":"Towary","loot":"Łupy w pobliżu","pause":"Na rozstaju","create":"Nowa postać","select":"Wybór postaci","remove":"Usuwanie postaci","checking":"Sprawdzanie postaci…","removing":"Usuwanie postaci…","settings":"Ustawienia","credits":"Autorzy","bag":"Ekwipunek","map":Hex.CELLS[Hex.region(hero)].title,"quests":"Dziennik zadań","talk":R.PEOPLE[maxi(0,npc)],"connecting":"W drodze…","offline":"Utracono połączenie"}.get(mode,""),245,136,30,ACCENT,790,true)
		match mode:
			"select":
				if not profiles: txt("Brak postaci. Stwórz nowego kuriera.",245,291,20,WHITE,790,true)
			"remove":
				txt(selected+"   ·   Poz. "+str(removal_level),245,219,26,WHITE,790,true)
				txt("Utracisz bezpowrotnie wszystkie postępy, wyposażenie",245,261,17,Color("ffab91"),790)
				txt("i zawartość magazynu tej postaci.",245,287,17,Color("ffab91"),790)
				txt("Aby potwierdzić, wpisz dokładnie imię postaci",245,350,16,ACCENT,790)
				txt("Wielkość liter ma znaczenie.",245,443,14,DIM,790)
			"order": draw_order(current_order())
			"station": draw_station()
			"production": draw_production()
			"gems": draw_gems()
			"storage": storage.paint()
			"skills":
				draw_skills()
			"passives": draw_passives()
			"help":
				var lines_help=["WASD • ruch      Mysz • widok      Kółko • odległość","E • rozmowa      J • dziennik      M • mapa i znacznik","I • torba      Dwuklik • załóż lub użyj      C • postać","%s • zamach     %s • wybór     %s • przerwij serię"%[shortcut("cut"),shortcut("cycle"),shortcut("stop")],"F • obejrzyj łup      R • zbierz wszystko","%s • unik     %s • umiejętność     %s • zapas     K • umiejętności"%[shortcut("dodge"),shortcut("heavy"),shortcut("drink")],"Alt • kursor     F9 • ustawienia autoataku     %s • warsztat"%OS.get_keycode_string(forge_key),"%s • zbiór lub stanowisko     %s • profesje"%[shortcut("interact"),shortcut("trades")]]
				if stats.gear[2]==9: lines_help.append(shortcut("guard")+" • osłoń się tarczą od przodu")
				for j in lines_help.size(): txt(lines_help[j],266,202+j*36,16,WHITE,748)
			"credits":
				draw_texture_rect(ICON,Rect2(480,215,320,110),false)
				txt("Szept Żurawi  •  Mateusz i Codex",245,380,24,WHITE,790,true)
				txt("Godot Engine    /    Blender    /    muzyka i grafika autorska",245,430,16,DIM,790)
			"talk":
				if npc==5: icon(77,Vector2(588,176),104)
				else: portrait(Vector2(640,233),58,R.NPC[npc])
				for i in talk_tasks.size():
					var x=282 if i==0 else 732
					var task=talk_tasks[i]
					panel(x,198,266,72,A.IVORY)
					task_label(task[0],x+16,225)
					txt(task[1],x+16,253,16,WHITE)
				var words=dialogue()
				if Currency.MARK in words:
					for j in words.split("\n").size(): txt(words.split("\n")[j],282,310+j*25,16,WHITE,716)
				else: draw_multiline_string(ui,Vector2(324,310),words,HORIZONTAL_ALIGNMENT_CENTER,632,17)
			"map": radar(Vector2(640,354),185,2.06)
			"quests": draw_journal()
			"upgrade": draw_upgrade()
			"forge":
				draw_forge()
			"bag": inventory()
			"shop","sale","loot": market_panel()
	layout_notices()
	if active and not stats.is_empty() and mode not in ["offline","connecting","chat"] and not confirm: strips()

const Hex=preload("res://scripts/hex.gd")
var visited=0
var arrival=-10000

func region_title():
	var id=Hex.region(hero)
	var stamp=Time.get_ticks_msec()
	if id!=visited:
		var pos=Vector2(hero.x,hero.z)
		if pos.distance_to(Hex.center(visited))-pos.distance_to(Hex.center(id))>2.:
			visited=id
			arrival=stamp
	var time=(stamp-arrival)*.001
	if time<3.6:
		var alpha=smoothstep(0.,.55,time)*(1.-smoothstep(2.2,3.6,time))
		txt(Hex.CELLS[visited].title.to_upper(),1,106,28,Color(0,0,0,alpha),1280,true)
		txt(Hex.CELLS[visited].title.to_upper(),0,104,28,Color(ACCENT,alpha),1280,true)

func celebrate_region(data):
	notify("Ukończono krainę • "+Hex.CELLS[data[0]].title+". Maksymalny poziom postaci wzrósł do %d."%data[1],[],"reward",true)
	messages.front()[1]=5.

func stamp(p,complete):
	var tint=GOLD if complete else Color("94a8ab")
	draw_circle(p,8,INK)
	draw_arc(p,7,0,TAU,24,tint,1.6,true)
	if complete:
		diamond(p,4,tint)
		for dx in [-3,3]: draw_line(p+Vector2(dx,6),p+Vector2(dx*1.5,11),tint,2.)
	else: draw_circle(p,2,tint)

func atlas(active):
	var bounds=Rect2(Hex.center(active),Vector2.ZERO)
	for i in stats.regions:
		for v in Hex.vertices(i): bounds=bounds.expand(v)
	var scale_px=minf(192./bounds.size.x,247./bounds.size.y)
	var origin=Vector2(351,296)-bounds.get_center()*scale_px
	var hover=-1
	for i in stats.regions:
		var points=Hex.vertices(i)
		for j in points.size(): points[j]=origin+points[j]*scale_px
		if Geometry2D.is_point_in_polygon(get_local_mouse_position(),points): hover=i
		var done=i in stats.completed
		draw_colored_polygon(points,Hex.CELLS[i].color.lightened(.12) if i==hover else Hex.CELLS[i].color)
		points.append(points[0])
		draw_polyline(points,GOLD if done else DIM,2. if done else 1.,true)
		var c=origin+Hex.center(i)*scale_px
		if scale_px*Hex.H>=24:
			stamp(c+Vector2(0,-14),done)
			var words=Hex.CELLS[i].title.split(" ")
			for j in words.size(): txt(words[j],c.x-52,c.y+7+j*13,12,WHITE,104,true)
		else: diamond(c,3,GOLD if done else DIM)
		if i==active: diamond(c+Vector2(-.49*Hex.R*scale_px,-.38*Hex.H*scale_px),4,Color("5af9df"))
	for link in Hex.LINKS:
		if link[0] in stats.regions and link[1] in stats.regions: diamond(origin+link[2]*scale_px,4,DIM)
	txt("Ukończone krainy  %d    ·    Limit poziomu  %d"%[stats.completed.size(),stats.completed.size()],460,561,15,ACCENT,360)
	if hover>=0:
		var cell=Hex.CELLS[hover]
		var done=hover in stats.completed
		panel(250,425,213,135,A.PAPER)
		stamp(Vector2(267,442),done)
		txt(cell.title,281,448,15,ACCENT,-1,true)
		txt("Ukończona  ·  +1 do limitu" if done else "Odkryta",261,470,14,WHITE)
		var steps=R.finale_progress(stats,cell)
		if steps:
			var count=steps.filter(func(s): return s[0]).size()
			txt("Postęp  %d/%d"%[count,steps.size()],261,491,14,ACCENT)
			var line=0
			for step in steps:
				if not done and step[0]: continue
				txt(step[1],261,511+20*line,13,WHITE)
				line+=1
				if not done: break
		if not done: txt("Ukończenie  ·  +1 do limitu",261,540,13,DIM)
	return [origin,scale_px]

# Local pixels relative to the world origin; moving actors and quest markers
# are drawn separately. Rebuild only when the set of attached regions changes.
var map_revision=[]
var map_layers={}
func tree_layer(id,zoom,r):
	var vertices=PackedVector2Array()
	var colors=PackedColorArray()
	var indices=PackedInt32Array()
	var center=Hex.center(id)
	var ring=PackedVector2Array()
	for i in 12: ring.append(Vector2.from_angle(i*TAU/12.)*zoom*1.35)
	for tree in root.terrain.trees:
		var at=Vector2(tree.position.x,tree.position.z)
		if at.distance_to(center)*zoom>=r-5: continue
		var tint=Color("cee9f3") if id==1 else Color("305747")
		var base=vertices.size()
		for offset in ring:
			vertices.append(at*zoom+offset)
			colors.append(tint)
		for j in range(1,11):
			indices.append(base)
			indices.append(base+j)
			indices.append(base+j+1)
	if not vertices: return null
	var mesh=ArrayMesh.new()
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func radar(origin,r,zoom):
	var id=Hex.region(hero)
	var p=origin-Hex.center(id)*zoom
	draw_circle(origin,r+2,ACCENT)
	draw_circle(origin,r,A.VEIL)
	var outline=Hex.vertices(id)
	for j in outline.size(): outline[j]=p+outline[j]*zoom
	draw_colored_polygon(outline,Hex.CELLS[id].color.darkened(.24))
	outline.append(outline[0])
	draw_polyline(outline,Color("7e9279"),1.,true)
	for link in Hex.LINKS:
		if id in [link[0],link[1]]: diamond(p+link[2]*zoom,5,GOLD)
	if pin!=null and (p+pin*zoom).distance_to(origin)<r: diamond(p+pin*zoom,6,Color("fff1a8"))
	if map_revision!=root.terrain.last_visible:
		map_revision=root.terrain.last_visible
		map_layers.clear()
	var key=Vector2(id,zoom)
	if not map_layers.has(key): map_layers[key]=tree_layer(id,zoom,r)
	if map_layers[key]: draw_mesh(map_layers[key],null,Transform2D(0.,p))
	if id==0:
		valley_map(p,r,zoom)
		var depot=p+Vector2(T.DEPOT.x,T.DEPOT.z)*zoom
		diamond(depot,5,Color("ffcd75"))
		if r>100:
			txt("Magazyn poczty",depot.x-133,depot.y+6,14,ACCENT)
			for i in 5: txt(R.PEOPLE[i],275,452+i*21,13,ACCENT)
	elif id==1:
		diamond(p+Hex.SPIRE*zoom,5,GOLD)
		diamond(p+Vector2(R.POS[5].x,R.POS[5].z)*zoom,4,GOLD)
		if r>100: txt("Witosz • Czarodziej Szadzi",275,464,14,ACCENT)
		if r>100: txt("Wieża magów",p.x+Hex.SPIRE.x*zoom+8,p.y+Hex.SPIRE.y*zoom,13,GOLD)
		draw_line(p+Vector2(0,59)*zoom,p+Vector2(0,84)*zoom,Color("79959e"),6*zoom)
		draw_circle(p+Vector2(0,70)*zoom,13*zoom,Color("7795a9"))
	elif id==3:
		draw_line(p+Vector2(0,-59)*zoom,p+Vector2(0,-176)*zoom,Color("d4ba91"),4*zoom)
		if R.story_target(stats,"bell")==4:
			var bell=p+Vector2(Hex.MEMORIAL.x,Hex.MEMORIAL.z)*zoom
			diamond(bell,5,ACCENT)
			if r>100: txt("Dzwon powrotu",bell.x+9,bell.y+15,13,ACCENT)
		if stats.get("echo_job",0) not in [0,4]:
			var letter=p+Vector2(Hex.LETTER.x,Hex.LETTER.z)*zoom
			diamond(letter,4,Color("98e8d0"))
			if r>100: txt("List Miry",letter.x+8,letter.y-5,13,ACCENT)
		for z in [-93,-122,-146]:
			draw_rect(Rect2(p+Vector2(-9,z-8)*zoom,Vector2(18,16)*zoom),GOLD,false,2)
	elif id==Hex.BOG:
		for path in Hex.BOG_TRAILS:
			for j in range(1,path.size()):
				draw_line(p+path[j-1]*zoom,p+path[j]*zoom,Color("947954"),3.2*zoom)
		for camp in Hex.BOG_CAMPS:
			draw_circle(p+camp*zoom,6.*zoom,Color("987554"))
	elif id==4:
		var square=p+Vector2(0,-234)*zoom
		draw_line(p+Vector2(0,-177)*zoom,p+Vector2(0,-275)*zoom,Color("d4ba91"),5*zoom)
		draw_circle(square,16*zoom,Color("957e70"))
		draw_circle(square,4*zoom,GOLD)
		for side in [-1,1]:
			draw_line(square+Vector2(20*side,-18)*zoom,square+Vector2(20*side,21)*zoom,Color("b1aca4"),2*zoom)
		if r>100: txt("Fontanna Żurawia",square.x-92,square.y-22,14,ACCENT,184)
	elif id==2:
		for j in range(1,Hex.CROSSCUT.size()):
			draw_line(p+Hex.CROSSCUT[j-1]*zoom,p+Hex.CROSSCUT[j]*zoom,Color("bd8856"),5*zoom)
		draw_circle(p+Hex.CROSSCUT.back()*zoom,6*zoom,Color("976240"))
		for j in range(1,Hex.HAUL.size()):
			draw_line(p+Hex.HAUL[j-1]*zoom,p+Hex.HAUL[j]*zoom,Color("946c54"),5*zoom)
		draw_circle(p+Hex.PIT*zoom,6*zoom,Color("967660"))
		draw_circle(p+Hex.HALL*zoom,10*zoom,Color("854c39"))
		diamond(p+Vector2(Hex.FURNACE.x,Hex.FURNACE.z)*zoom,5,Color("ffb454"))
		if r>100: txt("Huta goblinów",p.x+Hex.HALL.x*zoom-75,p.y+Hex.HALL.y*zoom+14,14,ACCENT,150)
		for j in range(1,Hex.WINDING.size()):
			draw_line(p+Hex.WINDING[j-1]*zoom,p+Hex.WINDING[j]*zoom,Color("a58e78"),5*zoom)
		for j in range(1,Hex.DRIFT.size()):
			draw_line(p+Hex.DRIFT[j-1]*zoom,p+Hex.DRIFT[j]*zoom,Color("968492"),4*zoom)
		draw_circle(p+Hex.VAULT*zoom,8*zoom,Color("75639a"))
		diamond(p+Hex.VAULT*zoom,4,Color("8df0ff"))
		if r>100: txt("Kryształowy Chór",p.x-133*zoom,p.y-96*zoom,13,GOLD)
		var lake=p+Vector2(-120,-54)*zoom
		draw_circle(lake,5.*zoom,Color("3c9eac"))
		draw_line(lake+Vector2.DOWN*5.*zoom,lake+Vector2.DOWN*12.*zoom,Color("a58e78"),2*zoom)
		if r>100:
			txt("Maszynownia",p.x-149*zoom,p.y-60*zoom,13,GOLD)
			txt("Ciche Oko",lake.x+14,lake.y+4,13,ACCENT)
		var path=[Hex.LINKS[1][2]]+Hex.TRAIL.slice(2)+Hex.GALLERIES
		for j in range(1,path.size()): draw_line(p+path[j-1]*zoom,p+path[j]*zoom,Color("887772"),5*zoom)
		draw_line(p+Vector2(-65,-59)*zoom,p+Vector2(-49,-59)*zoom,Color("79bbb6"),4*zoom)
	if r>100 and stats.get("records",0) in [1,2,3]:
		txt(["","Odszukaj spis na Placu","Zbadaj maszynownię","Wróć pod żurawia"][stats.records],258,434,14,ACCENT)
	for m in mobs:
		if m.hp>0 and hero.distance_to(m.p)<13: draw_circle(p+Vector2(m.p.x,m.p.z)*zoom,3,Color("ff7662"))
	var here=p+Vector2(hero.x,hero.z)*zoom
	var dir=Vector2.UP.rotated(-yaw)
	draw_circle(here,7,Color("06222d"))
	draw_line(here,here+dir*13,WHITE,3)
	diamond(here,5,Color("5af9df"))
	for direction in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
		var place=origin+direction*(r-12)
		if direction==Vector2.DOWN: place.x+=22
		txt("W" if direction.x<0 else ("E" if direction.x>0 else "S"),place.x-5,place.y+5,12,ACCENT)
	txt("N",origin.x-6,origin.y-r+18,14,ACCENT)
	if r>100:
		var layout=atlas(id)
		var marked={}
		var tracked=tracking()
		if tracked:
			draw_tracking(tracked,true)
			for k in tracked.get("totals",tracked.needs):
				if track_count(tracked,k)>=tracked.get("totals",tracked.needs)[k]: continue
				for sector in known_regions(k):
					var coords=sector.split(",")
					var world_pos=Vector2(float(coords[0]),float(coords[1]))*12.
					var source_id=Hex.region(Vector3(world_pos.x,0,world_pos.y))
					if source_id!=id:
						if source_id in stats.regions and not marked.has(source_id):
							marked[source_id]=true
							var dot=layout[0]+Hex.center(source_id)*layout[1]+Vector2(0,-19)
							diamond(dot,7,Color("ffd873"))
						continue
					var center=p+world_pos*zoom
					if center.distance_to(origin)>r: continue
					draw_circle(center,8.5*zoom,Color("ffd87330"))
					draw_arc(center,8.5*zoom,0,TAU,36,GOLD,1.5,true)
					if k<0: portrait(center,9,R.FOES[-k-1])
					else: icon(k,center-Vector2(10,10),20)

func valley_map(p,r,zoom):
	draw_circle(p+Vector2(19,3)*zoom,zoom*5.7,Color("498899"))


	var stream=PackedVector2Array()
	for dz in range(5,35): stream.append(p+Vector2(23.+sin(dz*.46),dz)*zoom)
	draw_polyline(stream,Color("498899"),maxf(2.,zoom*2.2))
	var road=PackedVector2Array()
	for x in range(-49,-1): road.append(p+Vector2(x,preload("res://scripts/terrain.gd").mine_road(x))*zoom)
	draw_polyline(road,Color("916f47"),maxf(2.,zoom))
	draw_line(p+Vector2(-49,-33)*zoom,p+Vector2(-49,29)*zoom,Color("916f47"),maxf(2.,zoom))
	draw_line(p+Vector2.UP*48*zoom,p+Vector2.DOWN*48*zoom,Color("916f47"),6.)
	if R.story_npc(stats) in range(5):
		var goal=R.POS[R.story_npc(stats)]
		draw_arc(p+Vector2(goal.x,goal.z)*zoom,8,0,TAU,24,Color("ffdc6b"),2,true)
	for pos in R.POS.slice(0,5): diamond(p+Vector2(pos.x,pos.z)*zoom,4,GOLD)
	diamond(p+Vector2(0,Hex.SEAL_Z)*zoom,5,Color("ad88ff"))
	for side in [-1,1]:
		for z in [-9,0,9]:
			draw_rect(Rect2(p+Vector2(side*9,z)*zoom-Vector2(2,2)*zoom,Vector2(4,4)*zoom),Color("b66b4c"))

func meter(x,y,w,h,amount,col,title):
	ink.draw_rect(Rect2(x,y,w,h),A.SHADE)
	ink.draw_rect(Rect2(x,y,w*clampf(amount/100.,0,1),h),Color(col))
	ink.draw_rect(Rect2(x,y,w,h),A.SAGE,false,1)
	if title!="": txt(title,x,y+h-3,12,WHITE,w)

func count(i):
	return "%d / %d"%[stats.quests[i],R.MAIN[i][2]]

func info(k):
	return C.D[k]

func color(k):
	return RARE[info(k)[3]+1]

const TIER_COLORS=[Color("d4dce6"),Color("70d88a"),Color("62acff"),Color("be8aff"),Color("ff993f")]
const MATERIAL_TINT={C.WET_WOOD:Color("95cced"),C.RESIN_WOOD:Color("ffcb77"),
	C.STRIPED_FISH:Color("b3eeac"),C.GOLDEN_FISH:Color("ffcc63"),C.DARK_FISH:Color("839ddc"),
	C.FUR:Color("e5c4a0"),C.THICK_FUR:Color("cb884c"),C.SUPPLE_HIDE:Color("f6dd91")}
const BADGE_BG=Color(A.SHADE,.96)

func button_item(btn,k,amount):
	var width=minf(btn.size.x,btn.size.y)-6
	draw_item(btn,k,((btn.size-Vector2.ONE*width)*.5).round(),width,amount)

func icon(k,p,w,amount=-1):
	draw_item(ink,k,p,w,amount)

func draw_drops(canvas,rect,corner_width,count,tint):
	var w=rect.size.x
	var available=maxf(5,w-corner_width-4)
	var cols=mini(count,maxi(3,int(available/5)))
	var rows=ceili(float(count)/cols)
	var pitch=minf(w*.21,minf(available/cols,w*.53/rows))
	var radius=pitch*.36
	var start=rect.position+Vector2(w-2-pitch*.5,2+pitch*.68)
	var plate=Rect2(rect.end.x-2-cols*pitch,rect.position.y+2,cols*pitch,rows*pitch*1.14)
	canvas.draw_rect(plate,BADGE_BG)
	for i in count:
		var center=start+Vector2(-(i%cols),i/cols*1.14)*pitch
		canvas.draw_circle(center,radius,tint,true,-1,true)
		var tip=center+Vector2.UP*radius*1.8
		canvas.draw_colored_polygon(PackedVector2Array([center+Vector2.LEFT*radius,tip,center+Vector2.RIGHT*radius]),tint)
		if pitch>=8: canvas.draw_circle(center+Vector2(-.3,-.25)*radius,radius*.23,Color.WHITE)

func draw_item(canvas,k,p,w,amount):
	if not icons.has(k): icons[k]=load(C.file(k,"png"))
	var rect=Rect2(p,Vector2.ONE*w)
	var tint=MATERIAL_TINT.get(k,WHITE)
	canvas.draw_texture_rect(icons[k],rect,false,tint)
	var tier=C.GATHER_TIERS.get(k,0)
	if tier:
		var frame=TIER_COLORS[tier-1]
		var stroke=2 if w>=40 else 1
		canvas.draw_rect(rect.grow(-stroke*.5),frame,false,stroke)
		var numeral=C.MATERIAL_LEVELS[tier-1]
		var font_size=clampi(roundi(w*.29),8,16)
		var width=maxf(font_size,serif.get_string_size(numeral,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x+4)
		var corner=p+Vector2.ONE*stroke
		canvas.draw_rect(Rect2(corner,Vector2(width,font_size+2)),BADGE_BG)
		canvas.draw_string(serif,corner+Vector2.DOWN*font_size,numeral,HORIZONTAL_ALIGNMENT_CENTER,width,font_size,frame)
		if C.VARIANT_DROPS.has(k):
			draw_drops(canvas,rect,width,C.VARIANT_DROPS[k],MATERIAL_TINT.get(k,Color("afe0da")))
	if amount>1 or (amount>=0 and tier):
		var digits=str(amount)
		if amount>=10000 and w<55: digits="9k+"
		var font_size=clampi(roundi(w*.29),8,16)
		while font_size>9 and ui.get_string_size(digits,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>w-7: font_size-=1
		var width=ceilf(ui.get_string_size(digits,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)+4
		var corner=rect.end-Vector2(width+2,font_size+4)
		canvas.draw_rect(Rect2(corner,Vector2(width,font_size+2)),BADGE_BG)
		canvas.draw_string(ui,corner+Vector2.DOWN*font_size,digits,HORIZONTAL_ALIGNMENT_CENTER,width,font_size,WHITE)

func nearby():
	var rows=[]
	for d in stats.loot:
		if hero.distance_to(d[0])<=2.5: rows.append(d)
	rows.sort_custom(func(a,b): return a[3]<b[3])
	return rows

func market():
	var list=[]
	if mode=="loot":
		for d in nearby(): list.append([d[1],d[2],d[3],d[4],d[5]])
	elif mode=="sale":
		for i in stats.bag.size():
			var k=stats.bag[i]
			if k and C.price(k): list.append([k,stats.qty[i],i,0])
	else:
		for k in R.shop_items(stats,npc): list.append([k,1,k,0])
	if mode in ["shop","sale"]:
		var food=list.filter(func(row): return row[0] in C.FOOD)
		food.sort_custom(func(a,b): return C.FOOD[a[0]]<C.FOOD[b[0]])
		return food+list.filter(func(row): return row[0] not in C.FOOD)
	return list

func row_at(p):
	var index=floori((p.y-174)/58)
	if index<0 or index>=6 or p.x<290 or p.x>990: return []
	var list=market()
	var offset=first_row+index
	return list[offset] if offset<list.size() else []

func quality_color(value):
	if value==null or value==0: return WHITE
	return Color("82d9af") if value>0 else Color("ff9f87")

func grade(value):
	if value==null: return "Losowa · baza"
	return "%+d%%"%value if value else "0%"

func market_quality(row):
	if mode=="sale": return stats.quality[row[2]]
	if mode=="loot": return row[4]
	return null

func weapon_card(k,x,y,rank=0,quality=null):
	if ink!=tip_layer:
		card=weapon_card.bind(k,x,y,rank,quality)
		return
	x=clampf(x,10,size.x-486)
	y=clampf(y,10,size.y-320)
	var old=stats.gear[0]
	panel(x,y,476,310,A.PAPER)
	txt("Podstawowy cios",x+13,y+25,15,ACCENT)
	var labels=["Broń","Poz. / Tier / Rzadk.","Obrażenia broni","Po premiach","Odstęp","Ataki / s","DPS postaci","Zasięg","Wytrzymałość"]
	for j in labels.size(): txt(labels[j],x+13,y+82+j*20,14,DIM)
	for col in 2:
		var id=k if col else old
		var left=x+149+col*162
		txt("Oglądana" if col else "Założona",left,y+22,13,ACCENT,158)
		if not id:
			txt("Brak",left,y+49,14,DIM,158)
			continue
		var w=C.WEAPONS[id]
		icon(id,Vector2(left,y+29),30)
		var upgrade_rank=rank if col else stats.ranks[stats.bag.size()]
		var boost=C.weapon_bonus(id,upgrade_rank)
		var rolled=quality if col else stats.quality[stats.bag.size()]
		var q=rolled if rolled!=null else 0
		txt(grade(rolled),left,y+262,14,quality_color(rolled),158)
		var gear=stats.gear.duplicate()
		gear[0]=id
		if id in C.TWO_HANDED: gear[2]=0
		var ranks=stats.ranks.slice(stats.bag.size())
		ranks[0]=upgrade_rank
		var t=C.build_stats(gear,ranks,stats.level,stats.orb,stats.passive,stats.orb_xp,stats.get("eggs",[]))
		var projected=C.dps(id,t.damage,q,t.speed)+t.rate
		txt(C.title(id,upgrade_rank),left+31,y+48,11,color(id),127)
		var values=[w[5],str(info(id)[2])+" · "+C.classification(id),C.span(id,boost,q),C.build_span(id,t,q),"%.2f s"%C.interval(id,t.speed),"%.2f"%(1./C.interval(id,t.speed)),"%.1f"%projected,"%.2f m"%w[1],str(w[4])]
		for j in values.size():
			var tint=WHITE
			if col and old and j in [6,7,8]:
				var before=C.WEAPONS[old]
				var diff={6:projected-C.dps(old,stats.power,stats.quality[stats.bag.size()],t.speed)-stats.passive_hit/C.interval(old,t.speed),7:w[1]-before[1],8:before[4]-w[4]}[j]
				if absf(diff)>.001: tint=Color("82d9af") if diff>0 else Color("ff9f87")
			txt(values[j],left,y+82+j*20,14,tint,158)
	txt("Jakość",x+13,y+262,14,DIM)
	txt("DPS bez serii, krytyka i obrony celu",x+13,y+282,12,DIM)
	txt(info(k)[5]+"   ·   "+info(k)[6]+"   ·   Sprzedaż %d [coin]"%C.price(k),x+13,y+301,13,GOLD)

var sale_buttons=[]
func ask_sale(row,discard=false):
	confirm=row
	sale_buttons=[button("Wyrzuć" if discard else "Sprzedaj",419,393,210,finish_sale.bind(true),true),
		button("Anuluj",650,393,210,finish_sale.bind(false))]
	sale_buttons[0].tooltip_text="Enter"
	sale_buttons[1].tooltip_text="Esc"
	for child in get_children():
		if child is Button and child not in sale_buttons: child.disabled=true

func finish_sale(accept):
	if not confirm: return
	var row=confirm
	confirm=[]
	for btn in sale_buttons:
		btn.hide()
		btn.queue_free()
	sale_buttons.clear()
	for child in get_children():
		if child is Button: child.disabled=false
	if accept and mode=="bag":
		root.send("discard",C.stack_token(row[2],row[0],row[1]),row[3])
	elif accept: root.send("sell",row[2],row[0])

func market_panel():
	var list=market()
	configure_list(list.size(),6,174,348)
	var p=get_local_mouse_position()
	if list.is_empty(): txt("Nic do zebrania" if mode=="loot" else "Brak towarów",245,331,21,DIM,790)
	for j in mini(6,list.size()-first_row):
		var row=list[j+first_row]
		var y=174+j*58
		var k=row[0]
		var focus=Rect2(290,y,700,54).has_point(p)
		panel(290,y,700,54,A.HOVER if focus else A.IVORY)
		icon(k,Vector2(301,y+3),48,row[1])
		var rank=stats.ranks[row[2]] if mode=="sale" else 0
		txt(C.visible_title(stats.imprints,k,rank)+C.quantity(row[1]),368,y+22,16,color(k))
		var q=market_quality(row)
		if k in C.WEAPONS: txt("Jakość "+grade(q),584,y+22,13,quality_color(q))
		txt(C.classification(k)+" • "+(C.gem_text(k,stats.charges[row[2]]) if mode=="sale" and k in C.ORBS else "Nieznana cecha jaja" if C.sealed(stats.imprints,k) else C.detail(k,rank,q if q!=null else 0)),368,y+43,13,DIM)
		if mode=="loot":
			txt("Pozostało %d s"%ceili(row[3]-stats.now),739,y+32,13,DIM)
			txt("Podnieś",896,y+32,16,ACCENT)
		else:
			if not C.material(k): txt("Poz. "+str(info(k)[2]),748,y+33,14,DIM)
			txt(("Kup  %d [coin]"%info(k)[4]) if mode=="shop" else ("Sprzedaj  %d [coin]"%C.price(k)),824,y+33,15,GOLD,153)

	txt("Torba %d/%d    •    %d [coin]"%[stats.bag.size()-stats.bag.count(0),stats.bag.size(),stats.gold],760,553,14,GOLD)
	var hovered=row_at(p)
	if not confirm and hovered and hovered[0] in C.FOOD:
		food_card(hovered[0],14 if p.x>640 else 864,172)
	elif not confirm and hovered and hovered[0] in C.WEAPONS:
		weapon_card(hovered[0],12 if p.x>640 else 792,170,stats.ranks[hovered[2]] if mode=="sale" else 0,market_quality(hovered))
	elif not confirm and hovered and (info(hovered[0])[1]>=0 or hovered[0] in C.ORBS):
		card=market_comparison.bind(hovered,p)
	if confirm:
		draw_rect(Rect2(255,157,770,403),A.VEIL)
		var k=confirm[0]
		icon(k,Vector2(590,210),100,1)
		txt("Sprzedać "+C.visible_title(stats.imprints,k,stats.ranks[confirm[2]])+" za %d [coin]?"%C.price(k),245,350,21,color(k),790)


static func level_color(gap,standard):
	if gap>=5: return Color("ff5656")
	if gap>=3: return Color("ff962f")
	if gap>=1: return Color("ffeb38")
	return standard

static func enemy_name(m):
	return B.title(B.identify(m))

# Project the stable 3D label once and lay out the bar in HUD pixels.
func enemy_health(index,tag,point):
	var m=mobs[index]
	var center=point.round()
	tag.text="◆  "+tag.title if index==target else tag.title
	var width=maxf(114.,ceilf(ui.get_string_size(tag.text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)+6.)
	var name_box=Rect2(center-Vector2(width*.5,10),Vector2(width,20))
	var name_pos=name_box.position+Vector2.DOWN*15
	draw_string_outline(ui,name_pos,tag.text,HORIZONTAL_ALIGNMENT_CENTER,width,15,4,A.SHADE)
	draw_string(ui,name_pos,tag.text,HORIZONTAL_ALIGNMENT_CENTER,width,15,tag.modulate)
	var box=Rect2(center+Vector2(-56,12),Vector2(112,18))
	var fill=box.size.x*clampf(float(m.hp)/m.max,0.,1.)
	var text="%d/%d"%[m.hp,m.max]
	draw_rect(box.grow(2),Color("050910dd"))
	draw_rect(box,A.SHADE)
	draw_rect(Rect2(box.position,Vector2(fill,box.size.y)),Color("b53745"))
	draw_rect(box.grow(1),A.EARTH,false,1)
	var baseline=box.position+Vector2(0,14)
	draw_string_outline(ui,baseline,text,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,13,3,Color("150d14"))
	draw_string(ui,baseline,text,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,13,WHITE)
	var bounds=name_box.merge(box)
	if index!=target and (R.Threat.warning(m) or m.get("read_guard",false)):
		var status="!   %.1f s"%m.wind if R.Threat.warning(m) else R.Threat.defense_label(m)
		var pos=baseline+Vector2.DOWN*17
		draw_string_outline(ui,pos,status,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,12,3,A.SHADE)
		draw_string(ui,pos,status,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,12,Color("ffcd75") if R.Threat.warning(m) else Color("90cbff"))
		bounds.size.y+=17
	return {"box":box,"bounds":bounds,"fill":fill,"text":text}

const Effects=preload("res://scripts/status_effects.gd")
var effect_rows=[[],[]]
const BADGE_SIZE=39
const BADGE_STEP=49
const BADGE_START=Vector2(23,142)
const BADGE_ROW=62

static func effect_time(seconds):
	return Effects.long_time(seconds) if ceili(seconds)>=60 else countdown(seconds)+" s"

func draw_effect_rows():
	var origin=BADGE_START
	var columns=maxi(1,floori(291./BADGE_STEP))
	for lane in effect_rows.size():
		var effects=effect_rows[lane]
		var accent=Color("f18d83") if lane else ACCENT
		for i in effects.size():
			var effect=effects[i]
			var p=origin+Vector2((i%columns)*BADGE_STEP,(i/columns)*BADGE_ROW)
			var box=Rect2(p,Vector2.ONE*BADGE_SIZE)
			var hover=cursor and box.grow(2).has_point(get_local_mouse_position())
			var center=box.get_center()
			draw_circle(center,22,A.PAPER)
			draw_circle(center,20,Color("481c2b") if lane else A.IVORY)
			if effect.icon is int: icon(effect.icon,p+Vector2.ONE*2,35)
			else: draw_texture_rect(active_icon(effect.icon),box,false)
			draw_arc(center,20.5,0,TAU,48,accent if hover else Color(accent,.78),2. if hover else 1.4,true)
			if effect.stacks:
				draw_circle(p+Vector2(35,5),9,INK)
				txt(str(effect.stacks),p.x+26,p.y+10,13,WHITE,18)
			var timer=effect_time(effect.time)
			draw_rect(Rect2(p+Vector2(-1,37),Vector2(41,17)),A.VEIL)
			timer_text(timer,p+Vector2(19.5,45),44,13)
			if hover: card=effect_tip.bind(effect,accent,origin.y)
		origin.y+=maxi(1,ceili(float(effects.size())/columns))*BADGE_ROW

func effect_tip(effect,accent,y):
	var x=BADGE_START.x+291
	var lines=effect.tip.split("\n")
	panel(x,y,414,64+19*(lines.size()-1),A.PAPER)
	txt(effect.title,x+13,y+24,18,accent,-1,true)
	txt(effect_time(effect.time),x+341,y+24,15,WHITE,60)
	for i in lines.size(): txt(lines[i],x+13,y+48+19*i,14,WHITE)

func hud():
	if mode=="hud": root.quest_markers.paint(self)
	var s=stats
	var idx=s.chapter
	panel(19,19,291,112)
	draw_effect_rows()
	portrait(Vector2(64,65),34)
	txt(s.title.left(13),112,44,18,ACCENT,-1,true)
	txt("Poz. "+str(s.level),245,44,13)
	meter(111,54,183,21,100.*s.hp/s.maxhp,"ac3946","HP   %d / %d"%[s.hp,s.maxhp])
	meter(111,81,183,17,s.sp,"2f815f","WYT   %d / 100"%s.sp)
	icon(18,Vector2(101,99),30)
	meter(137,110,157,8,s.satiety,"dcaa58","")
	if cursor and Rect2(98,98,204,34).has_point(get_local_mouse_position()):
		panel(101,136,365,96)
		txt("Odzyskanie 10% maks. HP kosztuje 1 pkt najedzenia",116,211,13,DIM)
		txt("%s   •   %s/100"%[C.fullness(s.satiety),C.points(s.satiety)],116,163,17,GOLD)
		txt("Po walce   +%.1f%% HP/s"%C.regen(s.satiety)+("   •   przerwa" if s.peace>0 else ""),116,188,15)
	radar(Vector2(1164,110),85,.92)
	if cursor: panel(1052,204,208,32)
	if cursor: txt(Hex.CELLS[Hex.BOG].title if Hex.region(hero)==Hex.BOG else tr("TOWN") if s.safe else ("Północny trakt" if hero.z<0 else "Kotlina Szadzi" if hero.z>50 else "Tarnina"),1052,226,16,ACCENT,208,true)
	if s.chapter!=R.STORY_END or cursor or not s.safe:
		panel(955,254,310,78)
		txt(R.story_title(idx),966,281,17,GOLD,290,true)
		txt(objective(),963,308,13,WHITE,294)
	if target>=0 and target<mobs.size():
		var m=mobs[target]
		panel(475,18,330,76)
		portrait(Vector2(456,56),32,R.FOES[m.kind])
		var name_size=17
		while name_size>12 and ui.get_string_size(enemy_name(m),HORIZONTAL_ALIGNMENT_LEFT,-1,name_size).x>232: name_size-=1
		txt(enemy_name(m),491,41,name_size,ACCENT,232)
		txt("Poz. "+str(R.LEVEL[m.kind]),727,41,17,level_color(R.LEVEL[m.kind]-s.level,GOLD),68)
		meter(496,49,288,16,100.*m.hp/m.max,"b53745",str(m.hp)+" / "+str(m.max))
		if R.Threat.warning(m): meter(496,71,288,16,100.*(1.-m.wind/R.Threat.duration(maxi(m.move_id,0))),"c45824","ATAK")
		else: txt(R.Threat.defense_label(m) if m.get("read_guard",false) else "%.1f m"%hero.distance_to(m.p),475,85,13,ACCENT,330)
	if mode=="chat" or chat_time>0:
		panel(17,523,327,111,A.VEIL)
		txt("LOKALNY    /    Enter",30,546,13,ACCENT)
		for j in lines.size(): txt(lines[j],30,568+j*19,13,WHITE)
	var tracked=tracking()
	if tracked: draw_tracking(tracked,false)
	material_book.hud_list(self,tracked)
	if mode=="hud":
		if s.bandage>0:
			cast_bar(C.CASTS.bandage,s.bandage)
		elif s.pose==4 and s.lock>0:
			var ability=C.SPECIALS[s.special]
			cast_bar(ability,s.lock)
		else: work_hud()
		var list=nearby()
		if list.size():
			var row=list[0]
			panel(424,497,432,77)
			icon(row[1],Vector2(435,505),57,row[2])
			txt(C.visible_title(stats.imprints,row[1])+C.quantity(row[2])+("   + %d poz."%(list.size()-1) if list.size()>1 else ""),505,525,16,color(row[1]))
			txt(hint_once("loot",shortcut("loot")+"  ·  Obejrzyj zawartość sakiewki"),505,554,14,WHITE)
		else:
			var tip=guide()
			if tip!="":
				panel(336,536,608,46)
				txt(tip,340,565,16,ACCENT,600)
		if s.practice>0 and not lessons.has("skip"):
			meter(478,496,324,20,100.*s.practice/1.65,"e2a543" if s.practice<.47 else "6c8291","")
	if cursor:
		var start=C.threshold(s.level)
		var goal=C.threshold(s.level+1)
		meter(370,696,540,6,clampf(100.*(s.xp-start)/(goal-start),0.,100.),"d4ab63","")
		var hint="  •  Ukończ kolejną krainę, aby zwiększyć limit" if s.xp>=goal else ""
		txt("%d / %d PD"%[mini(s.xp,goal)-start,goal-start]+hint,370,717,12,WHITE,540)
	if s.flash>0: draw_rect(Rect2(7,7,1266,706),Color("81c9ffa8") if s.block else Color("be2c4388"),false,14)
	if s.dead>0: txt("Odrodzenie za "+str(ceili(s.dead)),390,374,29,WHITE,500,true)

func slot(i):
	if i>stats.ranks.size(): return Vector2(560,288+68*(i-stats.ranks.size()-1))
	if i==stats.ranks.size(): return Vector2(492,468)
	if i<stats.bag.size():
		var row=bag_view.find(i)-first_row*6
		if row<0 or row>=18: return Vector2(-500,-500)
		return Vector2(633+78*(row%6),272+98*(row/6))
	i-=stats.bag.size()
	if i==Equipment.SATCHEL: return Vector2(408,467)
	if i==Equipment.WINGS: return Vector2(560,176)
	if i in [0,2]: return Vector2(248+40*i,467)
	var left=[3,1,4,6,5]
	var right=[9,10,7,8]
	return Vector2(161,176+73*left.find(i)) if i in left else Vector2(492,176+73*right.find(i))

const GHOST=[1,2,9,10,11,12,13,14,15,16,4,78]
func ghost_icon(i):
	if i==Equipment.WINGS: return WING_SLOT_ICON
	var key=GHOST[i] if i<GHOST.size() else 77 if i==stats.gear.size() else 79
	if not icons.has(key): icons[key]=load(C.file(key,"png"))
	return icons[key]

func equipment_tabs(parent,x,y,w):
	for index in 2:
		var tab=button(["Fizyczne","Duchowe"][index],x+index*(w+6),y,w,choose_layer.bind(index==1),false,34,parent)
		tab.toggle_mode=true
		tab.set_pressed_no_signal(index==0)
		tab.add_theme_stylebox_override("pressed",A.surface(A.SELECTED))
		layer_buttons.append(tab)

func choose_layer(value):
	drag=-1
	spirit=value
	for i in layer_buttons.size(): layer_buttons[i].set_pressed_no_signal(spirit==(i==1))
	preview_frame.modulate=Color(.67,.92,1.,.72) if spirit else Color.WHITE
	preview_equipment()
	if hero_sheet: hero_sheet.dress(stats)
	queue_redraw()

func preview_equipment():
	var state=mannequin.goal
	state[14]=PackedByteArray(stats.gear)
	if state.size()==16: state.append_array([0.,[],0.,0.,0.,0,0.,0.,false])
	for binding in Equipment.SOURCES:
		state[binding.snapshot]=Equipment.remaining(binding,stats) if spirit else 0.
	var wide=stats.gear[Equipment.WINGS]!=0 or (spirit and Equipment.active(stats).has(Equipment.WINGS))
	if wide!=wide_preview:
		wide_preview=wide
		lens.size=6.9 if wide else 2.27
		lens.position.y=1.2 if wide else 1.

func spirit_hint(i):
	var binding=Equipment.active(stats).get(i)
	if not binding: return C.SLOTS[i]+"  ·  Puste miejsce duchowe"
	var item=binding.item
	var text=item.title+"\nPrzedmiot duchowy  ·  "+C.SLOTS[i]
	text+="\nŹródło  ·  "+binding.source.title
	if binding.source.has("effect"): text+="\n\n"+C.Skills.effect(binding.source)
	text+="\nPozostały czas  ·  "+effect_time(Equipment.remaining(binding,stats))
	if stats.gear[i]: text+="\nPołączono z  ·  "+C.title(stats.gear[i],stats.ranks[stats.bag.size()+i])
	return text+"\n\n„"+item.flavor+"”"

func layer_tip(i,p):
	var lines=spirit_hint(i).split("\n") if spirit else PackedStringArray(["Skrzydła  ·  Miejsce na fizyczne skrzydła"])
	var h=24+lines.size()*22
	var pos=card_position(p+Vector2(24,0),408,h)
	panel(pos.x,pos.y,408,h,A.PAPER)
	for row in lines.size():
		txt(lines[row],pos.x+12,pos.y+26+row*22,17 if not row else 15,SPIRIT_TINT if not row else WHITE,-1,not row)

func draw_spirit_slot(i,p,binding):
	var box=Rect2(p,Vector2(62,62))
	panel(p.x,p.y,62,62,A.IVORY)
	if binding and not icons.has(binding.item.id): icons[binding.item.id]=load(binding.item.icon)
	var texture=icons[binding.item.id] if binding else ghost_icon(i)
	draw_texture_rect(texture,box.grow(-5),false,Color.WHITE if binding else Color(SPIRIT_TINT,.33))
	if binding:
		var timer=effect_time(Equipment.remaining(binding,stats))
		draw_rect(Rect2(p+Vector2(7,40),Vector2(48,18)),A.VEIL)
		txt(timer,p.x+7,p.y+54,13,WHITE,48)
	if binding or box.has_point(get_local_mouse_position()):
		draw_rect(box.grow(-1),SPIRIT_TINT,false,2)
	if drag<0 and not confirm and box.has_point(get_local_mouse_position()):
		card=layer_tip.bind(i,get_local_mouse_position())

func shield_locked(i):
	return i==stats.bag.size()+2 and stats.gear[0] in C.TWO_HANDED

func egg_locked(i):
	return i>stats.ranks.size() and i-stats.ranks.size()-1>=C.egg_slots(stats.gear)

func fits(k,i):
	if spirit and i>=stats.bag.size(): return false
	if shield_locked(i) or egg_locked(i): return false
	if i>stats.ranks.size(): return C.belt_egg(k) and k not in stats.eggs
	if i==stats.ranks.size(): return stats.orb_open and k in C.ORBS
	return i<stats.bag.size() or (k>0 and info(k)[1]==i-stats.bag.size() and stats.level>=info(k)[2])

func bonuses(gear,ranks,orb,charge=-1):
	var w=C.WEAPONS.get(gear[0],[0,0.,0.,0.,0])
	var t=C.build_stats(gear,ranks,stats.level,orb,stats.passive,stats.orb_xp if charge<0 else charge,stats.get("eggs",[]))
	var avg=C.dps(gear[0],t.damage,stats.quality[stats.bag.size()] if gear[0]==stats.gear[0] else 0,t.speed)*C.interval(gear[0],t.speed)+t.extra if gear[0] else t.damage
	return {"Miejsca":t.capacity,"Śr. obrażenia":avg,"Zasięg (m)":w[1],"Odstęp (s)":C.interval(gear[0]) if gear[0] else 0.,"Zamach (s)":w[3],"Koszt WYT":w[4],"HP":t.health,"Pancerz":t.armor,"Krytyk (pp.)":t.crit,"Szybkość ruchu (%)":t.movement,"Sprint (WYT/s)":-t.sprint,"Blok (%)":t.block}

func index_at(p):
	for i in (stats.bag.size() if spirit else stats.ranks.size()+3):
		if slot(i).x>=0 and Rect2(slot(i),Vector2(62,62)).has_point(p): return i
	return -1

func comparison(k,rank=0,charge=0):
	var dest=info(k)[1]
	var changes=[]
	var next=stats.gear.duplicate()
	if dest>=0: next[dest]=k
	if next[0] in C.TWO_HANDED and next[2]: next[2 if dest==0 else 0]=0
	var ranks=stats.ranks.slice(stats.bag.size())
	var before=bonuses(stats.gear,ranks,stats.orb)
	if dest>=0: ranks[dest]=rank
	var after=bonuses(next,ranks,k if k in C.ORBS else stats.orb,charge if k in C.ORBS else -1)
	for key in before:
		var delta=after[key]-before[key]
		if delta==0: continue
		var benefit=delta<0 if key in ["Odstęp (s)","Zamach (s)","Koszt WYT","Sprint (WYT/s)"] else delta>0
		changes.append([key+"   %+.2f"%delta,benefit])
	return changes

func ingredients(k):
	for plan in T.KITCHEN:
		if plan[0]!=k: continue
		var parts=PackedStringArray()
		var used=[]
		for ingredient in plan[1]:
			if ingredient not in used:
				used.append(ingredient)
				parts.append(C.named(ingredient,plan[1].count(ingredient)))
		return " + ".join(parts)
	if k==R.HERBAL_REWARD: return C.named(R.HERB,R.herbs_required())
	return ""

func food_card(k,x,y,bag=false):
	if ink!=tip_layer:
		card=food_card.bind(k,x,y,bag)
		return
	x=clampf(x,10,size.x-412)
	y=clampf(y,10,size.y-224)
	var meal=C.meal(k,stats.satiety)
	panel(x,y,402,214,A.PAPER)
	icon(k,Vector2(x+13,y+11),51)
	txt(C.named(k,count_item(k)) if bag else info(k)[0],x+75,y+30,19,ACCENT,-1,true)
	txt("Przywraca %d najedzenia"%C.FOOD[k],x+75,y+53,15,WHITE)
	txt("Teraz  %s/100"%C.points(stats.satiety),x+18,y+86,15,DIM)
	txt("Po posiłku  %s/100"%C.points(meal[1]),x+205,y+86,15,WHITE)
	meter(x+18,y+98,364,11,meal[1],"64c09b","")
	ink.draw_rect(Rect2(x+18,y+98,364*stats.satiety/100.,11),GOLD)
	txt("Niewykorzystane: "+C.points(meal[2]) if meal[2]>=.5 else "Pełna wartość posiłku",x+18,y+135,15,Color("ffb28e") if meal[2]>=.5 else DIM)
	var recipe=ingredients(k)
	txt(recipe if recipe else sources_for(k),x+18,y+159,13,DIM)
	txt(("Zakup  %d [coin]"%info(k)[4]) if mode=="shop" else ("Sprzedaż  %d [coin]"%C.price(k)),x+18,y+191,14,GOLD)
	if bag: txt("Kliknij, aby zjeść" if meal[0]>0 else "Pełne najedzenie",x+222,y+191,14,WHITE)

func inventory():
	if mode=="bag":
		txt(C.CATEGORIES[category][0],635,231,17,ACCENT)
		if category: draw_line(Vector2(635,245),Vector2(1086,245),A.SAGE)
		for j in 3:
			var row=first_row+j
			if row*6>=bag_view.size(): break
			var y=263+j*98
			if (not category or category in [C.Category.GATHERING,C.Category.MATERIALS]) and (headers.has(row) or j==0):
				var label=headers.get(row,"")
				if not label:
					var item=stats.bag[bag_view[row*6]]
					label=(C.group(item) if category else C.category_name(item))+"  ·  cd."
				txt(label,634,y,15,ACCENT)
				draw_line(Vector2(811,y-5),Vector2(1086,y-5),A.SAGE)
		if not spirit:
			txt("Pas",560,280,14,ACCENT,62)
			draw_line(Vector2(554,353),Vector2(560,353),ACCENT,3)
		if category==C.Category.TOOLS and bag_view.is_empty():
			# Profession tools live in the kit. They have no movable bag indices.
			for j in stats.kit.size():
				var tool=stats.kit[j]
				var x=636+230*(j%2)
				var y=247+91*(j/2)
				panel(x,y,220,82)
				icon(tool if tool else 61+j,Vector2(x+6,y+14),50)
				if not tool: draw_rect(Rect2(x+6,y+14,50,50),Color(A.SHADE,.7))
				txt(T.JOBS[j],x+60,y+26,15,ACCENT)
				if tool: txt(C.classification(tool),x+60,y+71,12,DIM)
				txt(info(tool)[0] if tool else "Brak",x+60,y+49,13,WHITE if tool else DIM)
			txt("Wyposażenie profesji • poza torbą",636,534,14,DIM,450)
		elif bag_view.is_empty(): txt("Brak przedmiotów",636,380,16,DIM,440)
	var all=stats.bag+stats.gear+[stats.orb]+stats.eggs
	var spirits=Equipment.active(stats) if spirit else {}
	if spirit and wide_preview and spirits.size()==1 and spirits.has(Equipment.WINGS):
		txt(spirits[Equipment.WINGS].item.title,227,409,15,SPIRIT_TINT,261,true)
	for i in (stats.ranks.size() if spirit else all.size()):
		var p=slot(i)
		if p.x<0: continue
		if spirit and i>=stats.bag.size():
			var index=i-stats.bag.size()
			draw_spirit_slot(index,p,spirits.get(index))
			continue
		var k=all[i]
		panel(p.x,p.y,62,62,A.IVORY)
		if i>stats.ranks.size() and not k:
			draw_texture_rect(load(C.file(79,"png")),Rect2(p+Vector2(6,6),Vector2(50,50)),false,Color(.8,.87,1.,.34))
		elif i==stats.ranks.size() and not k:
			if not stats.orb_open: draw_texture_rect(LOCKED,Rect2(p+Vector2(15,15),Vector2(32,32)),false,ACCENT)
			else:
				draw_texture_rect(load(C.file(77,"png")),Rect2(p+Vector2(7,7),Vector2(48,48)),false,Color(.7,.82,.95,.32))
		elif i>=stats.bag.size() and not k:
			draw_texture_rect(ghost_icon(i-stats.bag.size()),Rect2(p+Vector2(5,5),Vector2(52,52)),false,Color(.78,.87,.96,.46))
		if k:
			if not C.GATHER_TIERS.has(k): draw_rect(Rect2(p,Vector2(62,62)),color(k),false,2)
			icon(k,p+Vector2(3,3),56,stats.qty[i] if i<stats.bag.size() else 0)
			if i<stats.ranks.size() and stats.ranks[i]: txt("+%d"%stats.ranks[i],p.x+39,p.y+56,15,ACCENT)
		if shield_locked(i) or egg_locked(i):
			draw_rect(Rect2(p,Vector2(62,62)),Color(A.SHADE,.8))
			draw_texture_rect(LOCKED,Rect2(p+Vector2(16,16),Vector2(30,30)),false,DIM)
			continue
		if drag>=0 and i>=stats.bag.size() and drag<stats.bag.size():
			var over=index_at(get_local_mouse_position())==i
			if fits(all[drag],i):
				draw_rect(Rect2(p,Vector2(62,62)),A.ACTIVE if over else A.FOREST,false,4 if over else 2)
			else: draw_rect(Rect2(p,Vector2(62,62)),Color(A.SHADE,.76))
	txt("%d [coin]    •    Torba %d / %d"%[stats.gold,stats.bag.size()-stats.bag.count(0),stats.bag.size()],282,553,15,GOLD)
	txt(hint_once("equip","Dwuklik zakłada kaftan") if 2 in stats.bag and stats.chapter==1 else "",551,550,14,DIM)
	var p=get_local_mouse_position()
	var i=index_at(p)
	if confirm:
		draw_rect(Rect2(255,215,770,250),A.VEIL)
		icon(confirm[0],Vector2(606,237),68,confirm[1])
		txt("Wyrzucić „"+confirm[4]+"”?",255,338,19,WHITE,770)
		txt("Przedmiot zniknie bezpowrotnie.",255,368,15,Color("ff9880"),770)
		return
	if mode=="bag" and i>=0 and i<stats.bag.size() and C.discardable(all[i]):
		txt("Shift + LPM • podziel     PPM • wyrzuć" if stats.qty[i]>1 else "PPM • wyrzuć",783,553,14,DIM,309)
	if shield_locked(i):
		txt("Tarcza zablokowana • broń dwuręczna",244,450,13,DIM,310)
	if drag>=all.size(): drag=-1
	if drag>=0 and all[drag]: icon(all[drag],p-Vector2(26,26),52,stats.qty[drag] if drag<stats.bag.size() else 0)
	elif i>=0 and all[i]:
		card=inventory_card.bind(all[i],i,p)
	elif i>stats.ranks.size(): txt("Kieszeń zablokowana" if egg_locked(i) else "Kieszeń na jajo",246,454,15,ACCENT,249)
	elif i==stats.ranks.size():
		panel(245,471,240,54,A.PAPER)
		txt("Slot Żurawitu" if stats.orb_open else "Pieczęć Białego Kuriera",246,493,15,ACCENT,238)
		txt("Rzadkie łupy z przeciwników" if stats.orb_open else "Bałwan Śnieżny • Kotlina Szadzi",246,514,13,WHITE,238)
	elif i==stats.bag.size()+Equipment.WINGS: card=layer_tip.bind(Equipment.WINGS,p)
	elif i>=stats.bag.size(): txt(C.SLOTS[i-stats.bag.size()],490,550,15,ACCENT,110)

func set_panel_key(key,code):
	var event=InputEventKey.new()
	event.keycode=code
	InputMap.action_erase_events("courier_"+key)
	InputMap.action_add_event("courier_"+key,event)

func panel_label(key):
	return {"bestiary":"Bestiariusz","trades":"Profesje","materials":"Księga Materiałów"}[key]+"   •   "+shortcut(key)

func assign_key(key):
	for k in key_buttons: key_buttons[k].text=panel_label(k)
	assigning=key
	key_buttons[key].text="Naciśnij klawisz…"

func _input(e):
	if mode in ["bag","production","shop","sale","loot","station","talk","forge","upgrade"] and e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if e.pressed and list_bar and list_bar.visible and not confirm:
			list_bar.value+=1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1
		get_viewport().set_input_as_handled()
		return
	if assigning!="" and e is InputEventKey and e.pressed and not e.echo:
		get_viewport().set_input_as_handled()
		var key=assigning
		if e.keycode!=KEY_ESCAPE:
			var code=e.keycode
			var busy=code<KEY_A or code>KEY_Z or code in [KEY_A,KEY_W,KEY_S,KEY_D,forge_key,KEY_I,KEY_J,KEY_K,KEY_C,KEY_M,KEY_R]
			for action in DEFAULTS.merged(INTERACT).merged(PANEL_KEYS):
				if action!=key and e.is_action_pressed("courier_"+action): busy=true
			if busy or e.get_modifiers_mask()!=0:
				key_buttons[key].text="Wybierz wolną literę A–Z"
				return
			set_panel_key(key,code)
			config.set_value("panels",key,code)
			store()
		assigning=""
		key_buttons[key].text=panel_label(key)
		return
	if mode=="storage" and e is InputEventKey:
		if e.pressed and e.keycode==KEY_ESCAPE:
			show_page("hud")
			get_viewport().set_input_as_handled()
		return
	if active and mode=="hud" and (e is InputEventKey or e is InputEventMouseButton) and e.is_pressed() and not e.is_echo():
		if not (e is InputEventMouseButton and cursor):
			for key in DEFAULTS:
				if key=="guard" or not e.is_action_pressed("courier_"+key): continue
				if key=="cut" and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED: return
				if key=="dodge": learned("done_dodge")
				if key=="cycle": root.cycle()
				elif key=="stop": root.send("stop_series")
				elif key!="heavy" or stats.level>=C.REQUIRED_LEVEL[C.SPECIALS[stats.special].id]: trigger(key)
				return
	if mode=="upgrade" and e is InputEventMouseButton and e.pressed and e.button_index==1:
		var pos=e.position
		if Rect2(266,168,244,138).has_point(pos) and main_slot>=0:
			choose_upgrade(main_slot)
			return
		if Rect2(518,168,244,138).has_point(pos) and sacrifice>=0:
			choose_upgrade(sacrifice)
			return
		var layout=upgrade_layout()
		for i in layout:
			if layout[i].has_point(pos):
				choose_upgrade(i)
				get_viewport().set_input_as_handled()
				return
	if mode=="forge" and e is InputEventMouseMotion: forge_pointer=true
	if active and not stats.is_empty() and mode not in ["offline","connecting","chat"] and not confirm:
		if mouse_hud(e):
			get_viewport().set_input_as_handled()
			return
	if mode=="map" and e is InputEventMouseButton and e.pressed and e.button_index in [1,2]:
		var point=(get_local_mouse_position()-Vector2(640,354))/2.06
		point+=Hex.center(Hex.region(hero))
		if Geometry2D.is_point_in_polygon(point,Hex.vertices(Hex.region(hero))):
			pin=point if e.button_index==1 else null
	if e is InputEventKey and e.keycode==KEY_ALT and mode=="hud":
		cursor=e.pressed
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if cursor else Input.MOUSE_MODE_CAPTURED

	if mode in ["shop","loot","sale"] and e is InputEventMouseButton and e.pressed and not confirm:

		if e.button_index==1:
			var row=row_at(e.position)
			if row:
				if mode=="loot": root.send("pickup",row[2])
				elif mode=="sale": ask_sale(row)
				else: root.send("buy",npc,row[0])
	if mode=="bag" and not confirm and e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:
		var i=index_at(e.position)
		if i>=0 and i<stats.bag.size() and C.discardable(stats.bag[i]):
			drag=-1
			var k=stats.bag[i]
			var title=C.visible_title(stats.imprints,k,stats.ranks[i])+C.quantity(stats.qty[i])
			if k in C.ORBS: title+=" • poz. %d"%C.gem_level(stats.charges[i])
			if k in C.WEAPONS: title+=" • jakość %+d%%"%stats.quality[i]
			ask_sale([k,stats.qty[i],i,stats.smith_seq,title],true)
			get_viewport().set_input_as_handled()
			return
	if mode=="bag" and not confirm and e is InputEventMouseButton and e.button_index==1:
		var i=index_at(e.position)
		if e.pressed and i>=0:
			var k=(stats.bag+stats.gear+[stats.orb]+stats.eggs)[i]
			if e.shift_pressed and i<stats.bag.size() and stats.qty[i]>1:
				drag=-1
				root.send("split",C.stack_token(i,k,stats.qty[i]),stats.smith_seq)
				get_viewport().set_input_as_handled()
				return
			if k and e.double_click:
				drag=-1
				if info(k)[1]>=0 or k in C.ORBS or C.belt_egg(k):
					if spirit:
						notify("Wybierz wyposażenie fizyczne, aby założyć przedmiot")
						return
					var dest=stats.bag.find(0) if i>=stats.bag.size() else (stats.ranks.size() if k in C.ORBS else stats.bag.size()+info(k)[1])
					if C.belt_egg(k) and i<stats.bag.size():
						if k in stats.eggs:
							notify("To jajo jest już na pasie")
							return
						var pockets=C.active_eggs(stats.gear,stats.eggs)
						if pockets.is_empty():
							notify("Załóż pas z kieszenią na jajo")
							return
						if 0 not in pockets:
							notify("Przeciągnij na wybrane jajo")
							return
						dest=stats.ranks.size()+1+pockets.find(0)
					if shield_locked(dest): notify("Najpierw zdejmij broń dwuręczną")
					elif dest<0: notify("Brak miejsca w torbie")
					else: root.send("swap",i,dest)
			elif k: drag=i
		elif not e.pressed:
			# The blank area remains a drop target even without empty slot frames.
			if drag>=stats.bag.size() and i<0 and Rect2(628,245,467,297).has_point(e.position):
				i=stats.bag.find(0)
				if i<0: notify("Brak miejsca w torbie")
			if drag>=0 and drag==i and i<stats.bag.size() and stats.bag[i] and info(stats.bag[i])[1]==-1: root.send("use",i,stats.bag[i])
			elif drag>=0 and i>=0 and drag!=i and fits((stats.bag+stats.gear+[stats.orb]+stats.eggs)[drag],i): root.send("swap",drag,i)
			drag=-1
	if e is InputEventKey and e.pressed and not e.echo:
		if confirm:
			if e.keycode in [KEY_ENTER,KEY_ESCAPE]:
				finish_sale(e.keycode==KEY_ENTER)
				get_viewport().set_input_as_handled()
			return
		if e.keycode==KEY_ESCAPE:
			if mode in ["offline","removing","checking"]: return
			if mode=="remove":
				cancel_removal()
				get_viewport().set_input_as_handled()
				return
			if mode=="hud" and stats.get("focus",-1)>=0:
				root.send("stop_series")
				return
			if active: show_page("pause" if mode=="hud" else "hud")
			elif mode not in ["offline","connecting"]: back()
			get_viewport().set_input_as_handled()
			return
		if not active or mode in ["offline","chat"]: return
		if mode=="loot" and e.keycode==KEY_R: root.send("pickup",0); return
		var pages={KEY_K:"skills",KEY_F9:"settings",KEY_I:"bag",KEY_J:"quests",KEY_C:"hero",KEY_M:"map",KEY_ENTER:"chat"}
		for key in PANEL_KEYS:
			if e.is_action_pressed("courier_"+key): pages[e.keycode]=key
		if npc==1 and forge_access(): pages[forge_key]="forge"
		if pages.has(e.keycode):
			show_page("hud" if mode==pages[e.keycode] else pages[e.keycode])
			get_viewport().set_input_as_handled()
			return
		if mode!="hud": return
		if e.is_action_pressed("courier_interact"):
			hint_used=true
			if stats.task and stats.task.job==0:
				root.send("stop_mining",stats.task.node)
			elif Barnaba.near(stats,hero)>=0:
				interact_wreck()
			elif at_foundry():
				open_station("foundry")
			elif inspection()>=0:
				root.send("inspect",inspection())
			elif T.at_depot(hero) and R.service(stats,"storage"):
				show_page("storage")
			elif smith_station()!="":
				show_page(smith_station())
			elif at_smelter():
				open_station("smelter")
			elif at_bench():
				learned("done_bench")
				open_station("bench")
			elif npc>=0:
				root.send("talk",npc)
				show_page("talk")
			elif stats.get("ledger",-1)>=0:
				root.send("ledger",stats.ledger)
			elif near_dispatch():
				root.send("dispatch")
			elif closest_source()>=0:
				learned("done_resource")
				root.send("gather",closest_source())
		elif e.is_action_pressed("courier_loot") and nearby():
			show_page("loot")
		elif e.keycode==KEY_R and nearby(): root.send("pickup",0)

func accept_seal():
	root.send("seal_quest",stats.seal_quest)
	if stats.seal_quest or C.SEAL not in stats.bag or stats.orb_open: show_page("hud")

func conversation_state():
	return [stats.chapter,stats.quests,stats.trust,stats.errands,stats.kit,stats.dispatch,stats.seal_quest,R.seal_ready(stats),npc in stats.commissions,npc]

func dialogue():
	if R.reporter(stats)==npc: return R.READY+" • "+R.MAIN[stats.chapter][5]+"\n"+R.REPORTS[stats.chapter][1]
	if npc==4 and stats.herbal==1 and R.ready_side(stats,npc): return R.READY+" • Oddaj mi oba krwawniki, a dostaniesz Posiłek podróżnika."
	var job=R.lesson(stats,npc)
	if job>=0 and R.ready_side(stats,npc): return R.READY+" • "+R.LESSON_REPORTS[job]
	if R.ready_side(stats,npc) and R.extra_errand(stats,npc): return R.extra_errand(stats,npc).report
	if R.ready_side(stats,npc): return R.READY+" • "+R.side(stats,npc)[4]+"."
	if npc==5 and R.seal_ready(stats): return R.READY+" • Masz pieczęć! Otworzę miejsce na Żurawit."
	if npc==0 and stats.chapter in [14,15] and 27 in stats.bag: return "Zachowaj pióro. Gdy zabrzmi Dzwon Powrotu, wróć do mnie z wieściami."
	if stats.chapter==0 and npc!=0: return "Mirost czeka na środku placu. Idź do niego z listem."
	if npc==0 and stats.chapter==R.STORY_END and talk_tasks.has([Task.STORY,R.story_title(5)]): return "Słyszeliśmy dzwon. Każda rodzina poznała ten sygnał. Żurawie znów prowadzą nas przez przełęcz."
	if npc==1 and stats.chapter==11 and talk_tasks.has([Task.STORY,R.story_title(2)]): return "Dałam ci dwa kaftany. Wybierz Ulepszanie. Nawet jeśli drugi szew puści, pierwszy kaftan zostanie u ciebie."
	if npc==5:
		if not R.service(stats,"gems"): return "Zimą listy zamarzają po drodze. Wróć, gdy znajdziesz mapę południa."
		if stats.orb_open: return "Osadź Żurawit w otwartym miejscu na karcie wyposażenia. Wtedy poczujesz jego moc."
		return "Śnieżni wartownicy połknęli listy. Przynieś mi Pieczęć Białego Kuriera. Jeśli już ją masz, możemy zacząć."
	var row=R.side(stats,npc)
	if row:
		if R.progress(stats,npc)<0 or row[0]=="talk": return row[6]+("\n"+T.JOBS[job]+" • "+info(61+job)[0] if job>=0 else "")
		if row[0]=="inspect": return row[5]+". Podejdź i użyj klawisza "+shortcut("interact")+"."
		if row[0]=="practice": return "Zamknij rozmowę. Stań dwa kroki ode mnie, spójrz w moją stronę i wykonaj zamach ("+shortcut("cut")+")."
		return row[5]+"."
	if npc==1 and R.dispatch_stage(stats)==0: return "Za trzecim łukiem sztolni skręć w prawo. Za meldunek ze skrzyni górników dam 12 [coin]."
	return ["Zajrzyj do dziennika. Tam zobaczysz, kto jeszcze potrzebuje pomocy.","Dobra stal ma swój rytm. Oszczędzaj siły na ostatni cios.","Sprzedasz mi znaleziska z traktu. Zanim przekażesz mi towar, sprawdź cenę.","Po zamachu spróbuj uniku, gdy dam ci sygnał. Na trakcie warto mieć opatrunek.","Dziękuję za krwawniki. Przy ogniu zawsze znajdziesz ciepłą strawę."][npc]

var raising=false
var art={}
var quick=17
const NAV=[["bestiary","Bestiariusz",""],["knowledge","Księga Wiedzy",""],["trades","Profesje",""],["bag","Ekwipunek","I"],["hero","Postać","C"],["quests","Dziennik","J"],["map","Mapa","M"],["skills","Umiejętności","K"],["forge","Warsztat Ruty",""],["settings","Ustawienia","F9"]]

func available(k):
	return C.supply(stats,k)

func count_item(k):
	return C.supply(stats,k,true)

func set_quick(item):
	quick=item
	if not probe:
		config.set_value("quick",profiles[selected],item)
		store()

func buttons():
	var result=[]
	if mode=="order": return result
	for nav in NAV:
		if nav[0]=="forge" and (npc!=1 or not forge_access()): continue
		var binding=shortcut(nav[0]) if nav[0] in PANEL_KEYS else (OS.get_keycode_string(forge_key) if nav[0]=="forge" else nav[2])
		if nav[0]=="knowledge": binding=shortcut("materials")+" · materiały"
		result.append([nav[0],61 if nav[0]=="trades" else nav[0],nav[1]+("   ·   "+binding if binding else ""),0.,0,""])
	var pitch=46 if result.size()>9 else 49
	var x=1262-result.size()*pitch
	for i in result.size(): result[i].append(Rect2(x+i*pitch,657,44,44))
	if mode!="hud": return result
	var s=stats
	var options=[]
	for entry in combat_entries(s):
		var key=entry[0]
		if key in ["stop","cycle"]: continue
		if key=="support" and s.safe: continue
		if key not in ["drink","judgment"] and s.safe and s.practice<=0 and not (npc==3 and (R.doing(s,3,"practice") or (R.service(s,"practice") and not s.trained))): continue
		var label=entry[2]+"   ·   "+shortcut(key)+"   ·   "+entry[3]
		if carrier_status(key): label+="   ·   "+carrier_status(key)
		if key=="support" and s.aura>0: label+=" · pozostaje %d s"%ceili(s.aura)
		if key=="cut": label+="   ·   "+("Seria aktywna" if s.focus>=0 else ("Autoatak po trafieniu" if auto_enabled else "Autoatak wyłączony"))
		var slot=entry[6]
		var cooldown=s.get("cd_span",{}).get(slot,entry[4]) if entry[4]>0 else 0.
		var seconds=s.cd[slot] if cooldown>0 else 0.
		var remaining=clampf(seconds/cooldown,0.,1.) if cooldown>0 else 0.
		var amount=count_item(quick) if key=="drink" and quick!=17 else 0
		options.append([key,entry[1],label,remaining,amount,shortcut(key) if key in ["heavy","drink","support","judgment"] else "",Rect2(),seconds])
	var offset=minf(640-options.size()*30,x-options.size()*60-6)
	for i in options.size():
		options[i][6]=Rect2(offset+60*i,638,54,54)
	result.append_array(options)
	return result

static func countdown(seconds):
	return str(ceili(seconds)) if seconds>=5 else ("%.1f"%(ceili(seconds*10.)*.1)).replace(".",",")

func timer_text(value,center,width,points):
	var baseline=(center+Vector2(-width*.5,points*.36)).round()
	draw_string_outline(A.FIGURES,baseline,value,HORIZONTAL_ALIGNMENT_CENTER,width,points,5,Color("080e0c"))
	draw_string(A.FIGURES,baseline,value,HORIZONTAL_ALIGNMENT_CENTER,width,points,Color("fafcf9"))

func cast_bar(spec,seconds):
	panel(465,583,350,48)
	txt(spec.title,480,605,17,WHITE)
	timer_text(countdown(seconds)+" s",Vector2(760,598),94,20)
	var track=Rect2(480,613,320,11)
	draw_rect(track,A.SAGE)
	track.size.x*=clampf(1.-seconds/spec.time,0.,1.)
	draw_rect(track,A.ACTIVE)

func strips():
	var mouse=get_local_mouse_position()
	var tooltip=""
	var center=0.
	for entry in buttons():
		var rect=entry[6]
		var over=(mode!="hud" or cursor) and rect.has_point(mouse)
		var chosen=mode==entry[0] or (entry[0]=="knowledge" and mode in BOOK_TABS) or (entry[0]=="guard" and stats.block) or (entry[0]=="cut" and stats.focus>=0) or (entry[0]=="heavy" and stats.queued==1)
		var pressed=over and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		var pos=rect.position
		var size_px=rect.size.x
		panel(pos.x,pos.y,size_px,size_px,A.SELECTED if chosen or pressed else (A.HOVER if over else INK))
		var pad=6 if pressed else (2 if over else 4)
		var image_key=entry[1]
		if entry[0] in ["support","heavy","judgment"]:
			draw_texture_rect(active_icon(image_key),rect.grow(-pad),false)
		elif image_key is String and image_key=="bestiary":
			root.quest_markers.swords(self,rect.get_center())
		elif image_key is String and image_key=="knowledge":
			material_book.symbol(self,rect.grow(-pad))
		elif image_key is int:
			icon(image_key,pos+Vector2.ONE*pad,size_px-pad*2)
		else:
			if not art.has(image_key): art[image_key]=load("res://assets/hud/"+image_key+".png")
			draw_texture_rect(art[image_key],rect.grow(-pad),false)
		if entry[3]>0:
			draw_rect(rect.grow(-2),Color("0c1213a8"))
			draw_rect(Rect2(pos+Vector2.ONE*2,Vector2(size_px-4,(size_px-4)*entry[3])),Color("06090885"))
			draw_arc(rect.get_center(),size_px*.45,-PI/2,TAU*(1-entry[3])-PI/2,48,A.ACTIVE,2.5,true)
			timer_text(countdown(entry[7]),rect.get_center()+Vector2.DOWN*2,size_px,21)
		var rule=C.Equipment.requirement(entry[0])
		if rule and not C.Equipment.compatible(stats.gear,rule):
			if not entry[3]: draw_rect(rect.grow(-2),Color("0c1213c9"))
			draw_texture_rect(LOCKED,Rect2(rect.end-Vector2(21,21),Vector2(20,20)),false,Color("ff9980"))
		elif rule and C.Equipment.active(stats).has(rule.slot):
			draw_rect(rect.grow(-1),ACCENT,false,2.)
		if entry[4]>1:
			draw_circle(rect.end-Vector2(7,7),12,A.PAPER)
			txt(entry[4],rect.end.x-19,rect.end.y-2,14,WHITE,24)
		if entry[5]!="":
			draw_circle(pos+Vector2(6,7),10,INK)
			txt(entry[5],pos.x-3,pos.y+12,13,ACCENT,18)
		if over:
			tooltip=entry[2]
			center=rect.get_center().x
			if entry[0]=="drink" and quick in C.FOOD:
				food_card(quick,clampf(center-200,12,858),401)
				return
	if tooltip:
		var w=ui.get_string_size(tooltip,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+32
		var x=clampf(center-w*.5,8,1272-w)
		panel(x,587,w,35,A.PAPER)
		txt(tooltip,x,610,14,WHITE,w)

func trigger(key):
	var requirement=C.Equipment.requirement(key)
	if requirement and not C.Equipment.compatible(stats.gear,requirement):
		notify(requirement.message)
		return
	if key=="knowledge":
		var last=config.get_value("knowledge",profiles.get(selected,selected),CATALOGUE)
		show_page("hud" if mode in BOOK_TABS else (last if last in BOOK_TABS else CATALOGUE))
		return
	match key:
		"cut": root.send("skill",0)
		"guard": raising=true
		"dodge": root.send("skill",2)
		"heavy": root.send("skill",1)
		"judgment": root.send("judgment")
		"support":
			if stats.support>=0: root.send("support")
		"drink":
			if quick in stats.bag: root.send("use",stats.bag.find(quick),quick)
		_: show_page("hud" if mode==key else key)

func mouse_hud(e):
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not e.pressed:
		raising=false
		return false
	if mode=="hud" and not cursor:
		return true
	if mode=="hud" and material_book.click(self,e.position): return true
	for entry in buttons():
		if entry[6].has_point(e.position):
			trigger(entry[0])
			return true
	if mode!="hud": return false
	if npc>=0 and e.position.y>140 and e.position.y<495:
		var at=root.view.camera
		var point=R.POS[npc]+Vector3.UP
		if not at.is_position_behind(point) and at.unproject_position(point).distance_to(e.position)<54:
			root.send("talk",npc)
			show_page("talk")
			return true
	if nearby() and Rect2(424,497,432,77).has_point(e.position):
		show_page("loot")
		return true
	if Rect2(0,0,323,115).has_point(e.position):
		show_page("hero")
		return true
	if e.position.distance_to(Vector2(1164,110))<86:
		show_page("map")
		return true
	if target>=0 and Rect2(413,15,397,80).has_point(e.position): return true
	if Rect2(955,254,310,78).has_point(e.position) and (stats.chapter!=R.STORY_END or cursor or not stats.safe):
		show_page("quests")
		return true
	return false

const Forge=preload("res://scripts/forge.gd")
const LOCKED=preload("res://assets/hud/locked.svg")
const OPEN_LOCK=preload("res://assets/hud/unlocked.svg")
var pins=[]
var bookmarks=[]
var forge_pointer=false

# Old profiles have a single bookmark, either a blueprint or a production entry.
func saved_tracks():
	if config.has_section_key("plans",selected): return config.get_value("plans",selected)
	var item=config.get_value("blueprints",selected,0)
	if item: return [["forge",item,1]]
	var entry=config.get_value("tracking",selected,[])
	return [entry] if entry else []

func tracked_entries():
	return saved_tracks().filter(func(entry):
		match entry[0]:
			"forge": return entry[1] in stats.get("offer",[]) or entry[1] in Forge.permanent(stats)
			"order": return false # Discard old client bookmarks.
		return true)

func focus_entry():
	var entries=tracked_entries()
	return entries.back() if entries else []

func tracked_design():
	var entry=focus_entry()
	return entry[1] if entry and entry[0]=="forge" else 0

func source_name(key):
	if key in T.STATIONS: return T.STATIONS[key].title
	var id=int(key.get_slice(":",1))
	if key.begins_with("job:"): return ["Złoża rud","Drzewa i pnie","Runo leśne","Skórowanie","Łowiska"][id] if id<5 else T.JOBS[id]
	if key.begins_with("skin:"): return "Skórowanie · "+R.NAMES[id]
	return R.NAMES[id]

func source_icon(key,pos):
	if key in T.STATIONS: icon(T.STATIONS[key].icon,pos,24)
	elif key.begins_with("job:"): icon(61+int(key.get_slice(":",1)),pos,24)
	else: portrait(pos+Vector2(12,12),9,R.FOES[int(key.get_slice(":",1))])

func known(k):
	if k<0:
		var areas=stats.knowledge.get("habitat:"+str(-k-1),[])
		if areas: return {"mob:"+str(-k-1):areas}
		return {}
	return stats.get("knowledge",{}).get(str(k),{})

func sources_for(k):
	var names=[]
	for key in known(k): names.append(source_name(key))
	return ", ".join(names) if names else "Nieznane"

func known_regions(k):
	var regions=[]
	for key in known(k):
		for area in known(k)[key]:
			if area not in regions: regions.append(area)

	return regions

func save_tracks(entries):
	config.set_value("plans",selected,entries.filter(func(row): return row[0]!="order"))
	store()
	queue_redraw()

func set_tracking(forge_id,entry):
	save_tracks([["forge",forge_id,1]] if forge_id else ([entry] if entry else []))

func toggle_tracking(entry):
	if not entry or entry[0]=="order": return
	var entries=tracked_entries()
	if entry in entries:
		entries.erase(entry)
	else:
		# Changing the batch size updates this recipe in place.
		if entry[0]=="work":
			entries=entries.filter(func(row): return row[0]!="work" or row[1]!=entry[1])
		entries.append(entry)
	save_tracks(entries)

func clear_tracking():
	toggle_tracking(focus_entry())
	if mode=="map": show_page("map")

func cycle_tracking():
	var entries=tracked_entries()
	if entries.size()<2: return
	entries.push_front(entries.pop_back())
	save_tracks(entries)
	show_page("map")

func track_design(i):
	if i>=shown_items.size(): return
	toggle_tracking(["forge",shown_items[i],1])
	update_forge()

func has_tracked_recipe():
	var entry=focus_entry()
	return not entry.is_empty()

func target_recipe(entry=[]):
	if not entry: entry=focus_entry()
	if not entry or entry[0]=="order": return {}
	var item=entry[1] if entry[0]=="forge" else 0
	var parts=[]
	var multiplier=1
	var title=""
	if item:
		var plan=Forge.plan(stats,item)
		title=C.title(item,plan[2])
		parts=plan[1]
		multiplier=plan[3]
	else:
		var i=entry[1]
		if entry[0]=="finish":
			var costs=Forge.costs(i,entry[2])
			if not costs: return {}
			return {"title":C.title(i,entry[2]+1),"needs":costs,"product":i}
		var meal=entry[0]=="meal"
		var plan=R.MEALS[i] if meal else T.recipe(i)
		item=plan[0]
		title=C.named(item,1 if meal else plan[3]*entry[2])
		parts=plan[2] if meal else plan[1]
		multiplier=entry[2]
	var needs={}
	for k in parts: needs[k]=needs.get(k,0)+multiplier
	return {"title":title,"needs":needs,"product":item}

func track_count(data,k):
	if data.has("allocated") and data.allocated.has(k): return data.allocated[k]
	return available(k)

func collect_rows(rows,depth,lines):
	for row in rows:
		lines.append([row,depth])
		collect_rows(row.children,depth+1,lines)

func draw_tracking(data,on_map):
	var x=823 if on_map else 955
	var y=175 if on_map else 342
	var width=216 if on_map else 310
	var lines=data.get("lines",[])
	if not lines:
		var target=data.needs.keys()[0]
		lines=[[{"k":target,"required":data.needs[target],"have":track_count(data,target)},0]]
	var limit=9 if on_map else (4 if stats.wanted else 7)
	var shown=mini(lines.size(),limit)
	var more=lines.size()>shown
	if not on_map: panel(x,y,width,35+shown*36+int(more)*20)
	var extra=tracked_entries().size()-1
	txt(data.title,x+6,y+22,15,ACCENT,width-12-(42 if extra>0 else 0))
	if extra>0: txt("+%d"%extra,x+width-44,y+22,14,TASK_COLORS[Task.RECIPE],40)
	y+=30
	for i in shown:
		var row=lines[i][0]
		var depth=lines[i][1]
		var k=row.k
		var have=row.have
		var goal=row.required
		var left=x+6+mini(depth,4)*(9 if on_map else 15)
		var complete=have>=goal
		if depth: draw_line(Vector2(left-5,y+2),Vector2(left-5,y+34),Color("8b77ab"),1.5)
		if k<0: portrait(Vector2(left+15,y+17),13,R.FOES[-k-1])
		else: icon(k,Vector2(left,y+3+int(depth>0)*3),24 if depth else 30)
		var label=R.NAMES[-k-1] if k<0 else info(k)[0]
		var start=left+(28 if depth else 35)
		var space=x+width-start
		var font_size=12 if on_map or depth else 13
		while font_size>10 and ui.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>space-50: font_size-=1
		txt(label,start,y+14,font_size,WHITE,space-50)
		txt("%d/%d"%[have,goal],x+width-50,y+14,12,Color("8ae5b6") if complete else Color("ffc19c"),49)
		var hint=""
		if complete: hint="Rozlicz" if k<0 else "Zebrano"
		elif k<0: hint="Polowanie"
		elif row.locked: hint=row.locked
		elif row.ready: hint="Gotowe do wytworzenia"
		elif row.extra and not row.runs: hint="Z planowanej partii"
		elif row.index>=0: hint=station_name(row.index)
		elif known(k): hint=source_name(known(k).keys()[0])
		else: hint="Nieznane źródło"
		txt(hint,start,y+29,11,GOLD if complete or row.get("ready",false) else DIM,space-3)
		y+=36
	if more: txt("+%d  •  Drzewo produkcji"%[lines.size()-shown],x,y+15,12,ACCENT,width)

var track_buttons=[]
func track_trade(i):
	var entry=trade_entry(i)
	if entry: toggle_tracking(entry)
	update_trade_buttons()

func foundry_recipe():
	return at_foundry() or ("recipe:"+str(T.REMELT)) in material_book.confirmed(T.SCRAP_PLAN[0],stats.materials)

func is_tool_plan(index):
	return index<planner.meal_start and R.work_service(index)=="tools"

func portions(index):
	return 1 if index>=planner.meal_start or is_tool_plan(index) else batch

func trade_entry(i):
	var index=recipe_ids[i]
	var plan=planner.recipes[index]
	if station_key=="hearth":
		for entry in tracked_entries():
			if entry[0]=="meal" and T.MEALS[entry[1]][0]==plan[0]: return entry
	if index>=planner.meal_start: return ["meal",index-planner.meal_start,1]
	if not plan[1]: return []
	return ["work",index,portions(index)]

var refresh: Button
var craft_buttons=[]
var shown_items=[]
var shown_ranks=[]
func forge_access():
	return R.service(stats,"forge") or not Forge.permanent(stats).is_empty()

var shown_revision=-1
var shown_fee=0

func forge_y(i):
	return 198+i*90 if Forge.permanent(stats) else 217+i*106

func craft_row(i):
	if i<shown_items.size() and smith_near("forge"): root.send("craft",shown_items[i]+1000*shown_ranks[i],shown_revision)

func pin_design(i):
	if i<shown_items.size(): root.send("pin_design",shown_items[i],shown_revision)

func request_offer():
	root.send("reroll",shown_fee,shown_revision)

func update_forge():
	shown_items=Forge.designs(stats)
	shown_ranks.clear()
	shown_revision=stats.revision
	shown_fee=Forge.fee(stats.level)
	Currency.on_button(refresh,"Odśwież",shown_fee)
	refresh.visible=R.service(stats,"forge")
	refresh.disabled=stats.gold<shown_fee or stats.offer.is_empty() or stats.locks==Forge.ALL_LOCKED or not smith_near("forge")
	for i in craft_buttons.size():
		var work=craft_buttons[i]
		work.visible=i<shown_items.size()
		bookmarks[i].visible=work.visible
		pins[i].visible=work.visible and shown_items[i] not in Forge.EARNED
		pins[i].disabled=not smith_near("forge")
		if not work.visible: continue
		var k=shown_items[i]
		var plan=Forge.plan(stats,k)
		shown_ranks.append(plan[2])
		var locked=stats.locks & (1<<i)
		pins[i].icon=LOCKED if locked else OPEN_LOCK
		pins[i].tooltip_text="Odblokuj projekt" if locked else "Zachowaj przy odświeżaniu"
		var tracked=["forge",k,1] in tracked_entries()
		bookmarks[i].modulate=Color.WHITE if tracked else DIM
		bookmarks[i].tooltip_text="Przestań śledzić" if tracked else "Śledź składniki • "+C.title(k,plan[2])
		Currency.on_button(work,"Wykonaj",plan[0])
		var missing=plan[1].any(func(m): return available(m)<plan[1].count(m)*plan[3])
		work.disabled=missing or stats.gold<plan[0] or stats.level<info(k)[2] or not smith_near("forge")
		var tip="Brakuje materiałów" if missing else ("Za mało złota" if stats.gold<plan[0] else "Wykonaj • "+C.title(k,plan[2]))
		var shown=[]
		for ingredient in plan[1]:
			if ingredient in shown: continue
			shown.append(ingredient)
			tip+="\n%s (%d) • Torba %d / Magazyn %d"%[info(ingredient)[0],plan[1].count(ingredient)*plan[3],count_item(ingredient),available(ingredient)-count_item(ingredient)]
		work.tooltip_text=tip if smith_near("forge") else "Podejdź do Ruty lub warsztatu"

func draw_forge():
	txt("Projekty Ruty",288,191,17,ACCENT,-1,true)
	draw_line(Vector2(482,185),Vector2(992,185),A.SAGE)
	txt("W sakwie   %d [coin]"%stats.gold,297,597,17,GOLD)
	var mouse=get_local_mouse_position()
	var hover=-1
	for i in shown_items.size():
		var k=shown_items[i]
		var y=forge_y(i)
		var plan=Forge.plan(stats,k)
		var over=forge_pointer and Rect2(280,y,530,82).has_point(mouse)
		if over: hover=i
		panel(280,y,720,82,A.HOVER if over else A.IVORY)
		draw_rect(Rect2(282,y+6,3,70),color(k))
		icon(k,Vector2(294,y+8),65)
		txt(C.title(k,plan[2]),370,y+23,18,color(k),-1,true)
		txt(C.classification(k)+"  ·  Poz. %d"%info(k)[2],646,y+22,14,color(k))
		txt(C.detail(k,plan[2])+(" · jakość losowa" if k in C.WEAPONS else ""),370,y+45,14,WHITE)
		var x=369
		var seen=[]
		for m in plan[1]:
			if m in seen: continue
			seen.append(m)
			var need=plan[1].count(m)*plan[3]
			var have=available(m)
			icon(m,Vector2(x,y+51),24,have if C.GATHER_TIERS.has(m) else 0)
			var line=info(m)[0]+" %d/%d"%[have,need]
			if plan[1].size()>2 and ui.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x>110:
				line="%d/%d"%[have,need]
			var size=11 if plan[1].size()>2 else 13
			txt(line,x+26,y+69,size,Color("82d9af") if have>=need else Color("ff9f87"))
			x+=36+ui.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		if k in Forge.EARNED: txt("Stały",993,y+46,13,ACCENT)
		elif stats.locks & (1<<i): draw_rect(Rect2(280,y,720,82),ACCENT,false,1.5)
	if tracked_design():
		var marker=shown_items.find(tracked_design())
		if marker>=0: draw_rect(Rect2(282,forge_y(marker)+4,5,74),ACCENT)
	if hover<0: return
	var item=shown_items[hover]
	if item in C.WEAPONS:
		weapon_card(item,323,forge_y(hover)+82 if hover==0 else 159,shown_ranks[hover])
		return
	card=forge_comparison.bind(item,hover)

func forge_comparison(item,hover):
	var old=stats.gear[info(item)[1]]
	var diff=comparison(item,shown_ranks[hover])
	var height=67+20*maxi(1,diff.size())
	var top=clampf(forge_y(hover)+84 if hover<2 else forge_y(hover)-height-2,10,size.y-height-10)
	panel(305,top,489,height,A.PAPER)
	txt("Porównanie  ·  "+(C.title(old,stats.ranks[stats.bag.size()+info(item)[1]]) if old else "puste miejsce"),320,top+24,15,ACCENT)
	if diff.is_empty(): txt("Bez zmian statystyk",320,top+47,14,DIM)
	for j in diff.size():
		txt(diff[j][0],320,top+47+20*j,14,Color("7be5b0") if diff[j][1] else Color("ff9283"))
	var sources=[]
	for m in Forge.plan(stats,item)[1]:
		if sources_for(m) not in sources: sources.append(sources_for(m))
	txt("Materiały   ·   "+", ".join(sources),320,top+height-10,13,DIM)

const T=preload("res://scripts/resources.gd")
var station_key=""
var displayed_kit=[]
var recipe_ids=[]
var profession_state=[]
var trade_actions=[]
var batch=1
var source_list=T.sites()

func at_station(key):
	return key in stats.get("stations",[]) and T.in_range(key,hero)

func smith_near(page):
	return (forge_access() if page=="forge" else R.service(stats,page)) and ((stats.get("by_smith",false) and hero.distance_to(R.POS[1])<2.9) or at_station("workshop" if page=="forge" else "anvil"))

func smith_station():
	var best=hero.distance_to(R.POS[npc]) if npc>=0 else INF
	if at_bench(): best=minf(best,hero.distance_to(T.BENCH))
	var anvil=hero.distance_to(T.ANVIL) if R.service(stats,"upgrade") and at_station("anvil") else INF
	var table=T.anchor("workshop",hero)
	if forge_access() and at_station("workshop") and hero.distance_to(table)<minf(best,anvil): return "forge"
	if anvil<best: return "upgrade"
	return ""

func at_foundry():
	return R.service(stats,"mill") and at_station("foundry")

func inspection():
	if R.doing(stats,0,"inspect") and T.within(hero,T.WOOD_SAMPLE,1): return 0
	if R.doing(stats,4,"inspect") and T.within(hero,C.PATCH,2): return 4
	if R.doing(stats,2,"inspect") and T.at_depot(hero): return 2
	if R.doing(stats,1,"inspect") and by_bench(): return 1
	return -1

func at_smelter():
	return R.service(stats,"mill") and at_station("smelter") and (npc<0 or hero.distance_to(T.anchor("smelter",hero))<hero.distance_to(R.POS[npc]))

func at_bench():
	return (R.service(stats,"tools") or R.service(stats,"mill")) and by_bench()

func by_bench():
	return at_station("bench") and (npc<0 or hero.distance_to(T.BENCH)<hero.distance_to(R.POS[npc]))

func near_dispatch():
	return R.dispatch_stage(stats)==0 and hero.distance_to(T.CACHE)<=2.1 and not stats.get("cache_blocked",false)

func closest_source():
	if stats.is_empty() or not stats.has("spent"): return -1
	var closest=-1
	var best=INF
	var blocked=stats.get("obstructed",[])
	for n in stats.remains:
		var point=stats.remains[n]
		if T.within(hero,point,3) and n not in blocked and hero.distance_to(point)<best:
			best=hero.distance_to(point)
			closest=n
	if closest>=0: return closest
	var water=T.fishing_water(hero)
	var school=T.school(source_list,hero,water)
	if school>=0 and school not in stats.spent and school not in blocked and T.within(hero,water[1],4):
		closest=school
	for n in source_list.size():
		var point=source_list[n][1]
		var job=T.TYPES[source_list[n][0]][0]
		if job==4 or n in stats.spent or n in blocked or not T.within(hero,point,job): continue
		if job==0 and T.mining_hint(hero,point)!="": continue
		var distance=hero.distance_to(point)
		if distance<best:
			closest=n
			best=distance
	return closest

var hint_object=""
var hint_started=0
var hint_used=false

func remind(id,label="",key="interact"):
	if id!=hint_object:
		hint_object=id
		hint_started=Time.get_ticks_msec()
		hint_used=false
	if id=="" or hint_used: return
	if stats.peace>0 or stats.lock>0 or stats.hp<=0 or stats.focus>=0 or stats.block or stats.bandage>0 or stats.task or cursor:
		hint_started=Time.get_ticks_msec()
		return
	var elapsed=Time.get_ticks_msec()-hint_started
	if elapsed>7500: hint_used=true
	if elapsed<3000 or hint_used: return
	var code=shortcut(key)
	if code=="—": return
	var width=maxf(32,ui.get_string_size(code,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+14)
	var left=640-(width+165)/2
	panel(left,449,width+165,39)
	draw_rect(Rect2(left+7,455,width,27),ACCENT,false,1.5)
	txt(code,left+7,474,14,ACCENT,width)
	txt(label,left+width+10,474,15,WHITE,151)

func work_hud():
	var wreck_site=Barnaba.near(stats,hero)
	if wreck_site>=0 and not stats.task:
		var label="Barnaba • Upadły Kurier" if not wreck_site and stats.barnaba else Barnaba.SITES[wreck_site]
		panel(441,579,398,49)
		txt(shortcut("interact")+"   ·   "+label,441,610,18,ACCENT,398,true)
		return
	if stats.task:
		remind("")
		var t=stats.task
		var amount=clampf((stats.now-t.start)/t.duration,0,1)
		var preview=t.item if t.job==5 else T.featured([t.item] if t.job==3 else source_list[t.node])
		icon(preview,Vector2(491,584),42)
		meter(542,600,206,11,100.*amount,"e4b75f" if t.job!=4 or amount<.74 else "54eac4","")
		if t.job==4 and amount>=.74: txt("Branie!",557,593,16,ACCENT,170)
		return
	if at_foundry():
		remind("foundry","Skorzystaj z huty")
		panel(441,590,398,43)
		icon(23,Vector2(453,598),26)
		txt("Odłamki metalu  %d/2  →  Żelazo"%available(23),490,618,17,ACCENT if available(23)>=2 else Color("ef997d"),308,true)
		icon(55,Vector2(801,598),26)
		return
	if inspection()>=0:
		panel(496,583,288,50)
		var label=R.INSPECTIONS[inspection()]
		txt(shortcut("interact")+"   ·   "+label,500,614,16,TASK_COLORS[Task.SIDE],280)
		return
	if T.at_depot(hero) and R.service(stats,"storage"):
		remind("depot","Otwórz magazyn")
		panel(510,590,260,43)
		txt("Magazyn poczty",510,618,17,ACCENT,260,true)
		return
	var smith=smith_station()
	if smith!="":
		var title="Kowadło · Ulepszanie" if smith=="upgrade" else "Warsztat Ruty"
		remind(smith,title)
		panel(510,590,260,43)
		txt(title,510,618,17,ACCENT,260,true)
		return
	if at_smelter():
		remind("smelter","Wytop metalu")
		panel(510,590,260,43)
		txt(T.STATIONS.smelter.title,510,618,17,ACCENT,260,true)
		return
	if at_bench():
		remind("bench","Skorzystaj ze stołu")
		panel(510,590,260,43)
		icon(61,Vector2(519,593),36)
		txt("Stół Ruty",560,617,16,ACCENT)
		return
	if npc>=0:
		remind("npc%d"%npc,"Porozmawiaj")
		var tasks=npc_tasks(npc)
		if tasks:
			var left=640-102*tasks.size()
			panel(left,590,204*tasks.size(),38)
			for i in tasks.size(): task_label(tasks[i][0],left+13+i*204,614)
		return
	if stats.get("ledger",-1)>=0:
		remind("ledger%d"%stats.ledger,"Uderz w dzwon" if stats.ledger==4 else "Czytaj list Miry" if stats.ledger==3 else "Odbierz srebro" if stats.ledger==2 else "Odczytaj zapiski")
		panel(496,583,288,50)
		txt(["Księga szybu","Spis dostaw","Skrzynia ostatniego transportu","List Miry • Echo na pasie","Dzwon powrotu"][stats.ledger],500,614,16,ACCENT,280)
		return
	if near_dispatch():
		remind("dispatch","Odbierz meldunek")
		panel(496,583,288,50)
		txt("Skrzynia z pieczęcią poczty",500,614,16,ACCENT,280)
		return
	var n=closest_source()
	if n<0:
		var drops=nearby()
		if drops: remind("drop"+str(drops[0][3]),"Obejrzyj łup","loot")
		else: remind("")
		return
	var item=C.SKIN[mobs[n-1000].kind] if n>=1000 else source_list[n][0]
	var spec=T.TYPES[item]
	var site=source_list[n] if n<1000 else [item]
	var rule=T.gather_rule(site)
	var preview=T.featured(site)
	var level=T.rank(stats.skills[spec[0]],spec[0])
	var source=rule.get("name","") if n<1000 else R.NAMES[mobs[n-1000].kind]
	var status=""
	if n in stats.busy: status="Zajęte"
	elif not R.trained_for(stats,spec[0]): status=R.lesson_hint(spec[0])
	elif level<rule.rank: status=T.requirement(spec[0],rule.rank,level)
	elif not stats.kit[spec[0]]: status=info(61+spec[0])[0]+" • stół Ruty"
	if status=="" and not 0 in stats.bag:
		var room=false
		var outputs=T.outputs(site)
		for i in stats.bag.size():
			if stats.bag[i] in outputs and stats.qty[i]<C.bag_stack(stats,stats.bag[i]): room=true
		if not room: status="Brak miejsca w torbie"
	if status=="" and stats.focus>=0: status="Trwa walka"
	if status=="" and stats.bandage>0: status="Opatrywanie"
	if status=="" and stats.block: status="Blokowanie"
	var blocked=status!=""
	if blocked: remind("")
	else: remind("site%d"%n,["Wydobywaj","Pozyskaj drewno","Zbierz","Oskóruj","Łów ryby"][spec[0]])
	var chance=T.variant_chance(level)
	var title=info(preview)[0]
	var detail=source if source else T.JOBS[spec[0]]
	if blocked:
		detail=status
	elif rule.has("variant"):
		title+="   ·   %d%%"%chance
		detail+="   /   %s   %d%%"%[info(rule.base)[0],100-chance]
	var span=maxf(350,maxf(ui.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x,ui.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)+90)
	var left=640-span*.5
	panel(left,583,span,51,Color("3c2028ec") if blocked else INK)
	icon(preview,Vector2(left+5,586),45)
	txt(title,left+61,605,17,WHITE)
	txt(detail,left+61,625,14,Color("ffb28e") if blocked else DIM)
	if blocked: draw_texture(LOCKED,Vector2(left+span-27,590))

var order_button
var order_owner=-1
var claim_button: Button

func open_order():
	if npc not in stats.commissions: return
	order_owner=npc
	show_page("order")
const Orders=R.Orders

func current_order():
	return stats.get("commissions",{}).get(order_owner,{})

# Priority is shared with the offer/turn-in markers above residents.
enum Task { NONE, ORDER, SIDE, STORY, RECIPE, MATERIAL }
const TASK_COLORS=[WHITE,Color("92bf99"),Color("73beff"),GOLD,Color("cea0ff"),Color("65e4d8")]
const TASK_NAMES=["","Zlecenie","Zadanie poboczne","Zadanie fabularne","Receptura","Materiał"]

# Capture before the server advances a quest on greeting.
func npc_tasks(owner):
	var tasks=[]
	if owner==R.story_npc(stats): tasks.append([Task.STORY,R.story_title(stats.chapter)])
	var row=R.side(stats,owner)
	if row: tasks.append([Task.SIDE,row[4]])
	if owner==1 and R.dispatch_stage(stats) in [0,1] and tasks.size()<2: tasks.append([Task.SIDE,"List spod skał"])
	if owner==5 and R.service(stats,"gems") and stats.seal_quest!=2: tasks.append([Task.SIDE,"Serce ze śniegu"])
	return tasks

func task_label(kind,x,y):
	var color=TASK_COLORS[kind]
	var p=Vector2(x+10,y-5)
	match kind:
		Task.STORY:
			var star=PackedVector2Array()
			for i in 10: star.append(p+Vector2.UP.rotated(i*PI/5)*(10 if i%2==0 else 4.5))
			ink.draw_colored_polygon(star,color)
		Task.SIDE:
			diamond(p,10,color)
			diamond(p,6,INK)
			diamond(p,3,color)
		Task.ORDER:
			ink.draw_rect(Rect2(p-Vector2(7,8),Vector2(14,16)),color,false,2)
			for offset in [-3,1,5]: ink.draw_line(p+Vector2(-4,offset),p+Vector2(4,offset),color,1.5)
	txt(TASK_NAMES[kind],x+27,y,15,color)

# One symbol per category and state, even when multiple reports are ready.
func npc_marks(owner):
	var marks=[]
	var row=R.side(stats,owner)
	var ready=R.ready_side(stats,owner)
	ready=ready or (owner==1 and stats.dispatch==1) or (owner==5 and R.seal_ready(stats))
	if owner==R.story_npc(stats): marks.append([Task.STORY,R.reporter(stats)==owner])
	if ready: marks.append([Task.SIDE,true])
	elif (row and R.progress(stats,owner)<0) or (owner==5 and R.service(stats,"gems") and not stats.seal_quest) or (R.doing(stats,0,"talk") and R.side(stats,0)[1]==owner):
		marks.append([Task.SIDE,false])
	return marks

func quest_badges(owner):
	var marks=[Task.NONE,Task.NONE]
	for mark in npc_marks(owner):
		var idx=int(mark[1])
		marks[idx]=maxi(marks[idx],mark[0])
	return marks

func update_orders():
	if mode=="talk":
		if npc<0:
			show_page("hud")
			return
		if talk_state!=conversation_state():
			var greeting=talk_tasks.filter(func(row): return row[0]==Task.STORY)
			show_page("talk")
			if greeting and R.story_npc(stats)!=npc and talk_state[0] in [7,11,13,R.STORY_END]: talk_tasks=(greeting+talk_tasks.filter(func(row): return row[0]!=Task.STORY)).slice(0,2)
			return
		if errand_button and R.doing(stats,npc,"deliver"):
			var row=R.side(stats,npc)
			var have=available(row[1])
			errand_button.disabled=have<row[2]
			errand_button.text=("Oddaj krwawniki" if row[1]==R.HERB else "Oddaj • "+C.named(row[1],row[2])) if have>=row[2] else "%s %d/%d"%[info(row[1])[0],have,row[2]]
	if mode=="order":
		var row=current_order()
		if npc!=order_owner or not row:
			show_page("hud")
			return
		claim_button.visible=row.ready
		claim_button.disabled=not row.ready or not stats.task.is_empty()

# Only show recipes from this physical station. Keep the planner's IDs in
# the view so filtering or reordering rows never changes a network request.
func open_station(key):
	if not at_station(key): return
	station_key=key
	recipe_focus=-1
	batch=1
	show_page("station")

func station_controls():
	displayed_kit=stats.kit.duplicate()
	var dishes={}
	for index in planner.recipes.size():
		if T.station(index)!=station_key or not station_here(index): continue
		var plan=planner.recipes[index]
		if is_tool_plan(index) and not plan[1]:
			if not R.trained_for(stats,plan[4]) or stats.kit[plan[4]]: continue
			recipe_ids.push_front(index)
		elif station_key=="hearth":
			# One row per dish. Keep a single serving if the trained
			# recipe for the same dish still requires a higher rank.
			if dishes.has(plan[0]):
				var trained=planner.recipes[dishes[plan[0]]]
				if T.rank(stats.skills[trained[4]],trained[4])>=trained[5]: continue
			dishes[plan[0]]=index
		else: recipe_ids.append(index)
	if dishes:
		recipe_ids=dishes.values()
		recipe_ids.sort_custom(func(a,b): return C.FOOD[planner.recipes[a][0]]<C.FOOD[planner.recipes[b][0]])
	for index in recipe_ids:
		var btn=button("",854,223,138,root_trade.bind(index),false,38)
		btn.add_theme_font_size_override("font_size",15)
		btn.add_theme_color_override("font_disabled_color",DIM)
		trade_actions.append(btn)
	configure_list(recipe_ids.size(),5,210,315)
	if has_batches():
		button("−",280,575,42,change_batch.bind(-1),false,35)
		button("+",394,575,42,change_batch.bind(1),false,35)
	for i in trade_actions.size():
		var marker=button("",242,219,31,track_trade.bind(i),false,38)
		marker.icon=preload("res://assets/hud/bookmark.svg")
		marker.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		track_buttons.append(marker)
	update_trade_buttons()

func has_batches():
	return recipe_ids.any(func(index): return index<planner.meal_start and not is_tool_plan(index))

func root_trade(index):
	if mode!="station" or index not in recipe_ids or not station_here(index): return
	if index>=planner.meal_start: root.send("cook",index-planner.meal_start)
	else: root.send("process",index,portions(index))

func send_order():
	var row=current_order()
	if npc==order_owner and row and row.ready:
		root.send("order",order_owner,row.ticket)

func change_batch(delta):
	batch=clampi(batch+delta,1,10)
	update_trade_buttons()

func update_trade_buttons():
	var entries=tracked_entries()
	var runs={}
	for entry in entries:
		if entry[0]=="work": runs[entry[1]]=entry[2]
	for i in trade_actions.size():
		var btn=trade_actions[i]
		var row=i-first_row
		btn.visible=row>=0 and row<5
		var marker=track_buttons[i]
		var entry=trade_entry(i)
		marker.visible=btn.visible and not entry.is_empty()
		var active_entry=entry in entries
		marker.modulate=ACCENT if active_entry else DIM
		marker.tooltip_text="Zakończ śledzenie" if active_entry else "Śledź składniki"
		if entry and entry[0]=="work" and not active_entry and runs.has(entry[1]):
			marker.modulate=TASK_COLORS[Task.RECIPE]
			marker.tooltip_text="Śledzisz ×%d. Zmień na ×%d"%[runs[entry[1]],entry[2]]
		if not btn.visible: continue
		btn.position.y=223+row*63
		marker.position.y=btn.position.y
		var index=recipe_ids[i]
		var plan=planner.recipes[index]
		var tool=is_tool_plan(index)
		var near=station_here(index)
		var learned_tool=tool and stats.kit[plan[4]]>=plan[0]
		var single=plan[4]<0
		var amount=portions(index)
		var eligible=stats.level>=info(plan[0])[2] if single else T.rank(stats.skills[plan[4]],plan[4])>=plan[5] and (not tool or (R.trained_for(stats,plan[4]) and (plan[0]<66 or stats.kit[plan[4]]!=0)))
		btn.text="W zestawie" if learned_tool else ("Odzyskaj" if tool and not plan[1] else "Wykonaj")
		if not near and not learned_tool: btn.text=station_name(index)
		btn.disabled=learned_tool or not near or not eligible or not stats.task.is_empty() or stats.gold<plan[2]*amount or plan[1].any(func(k): return available(k)<plan[1].count(k)*amount)
		btn.tooltip_text=("Jedna porcja" if single else T.JOBS[plan[4]]+" • poz. "+str(plan[5]))+"   /   "+station_name(index)
		if tool and not R.trained_for(stats,plan[4]): btn.tooltip_text=R.lesson_hint(plan[4])
		elif not near: btn.tooltip_text="Podejdź do stanowiska • "+btn.tooltip_text

func draw_order(row):
	if not row: return
	var shade=Orders.COLORS[row.tier-1]
	var light=shade.lightened(.55)
	var box=Rect2(268,172,744,434)
	draw_rect(box,A.PAPER)
	draw_rect(box,shade,false,2)
	draw_texture_rect(preload("res://assets/hud/order_new.svg"),Rect2(292,191,53,53),false,shade)
	txt(Orders.TITLES[row.tier-1],358,215,24,WHITE,-1,true)
	txt(R.resident_name(order_owner)+"   ·   "+Orders.TIERS[row.tier-1],358,239,16,light)
	txt("Gotowe do odbioru" if row.ready else "W toku",781,220,16,light,202)
	var hint="Zbadaj różne pola terenu (%d × %d m)."%[Orders.SURVEY_STEP,Orders.SURVEY_STEP] if row.goals.any(func(g): return g.event=="survey") else "Zachowujesz wszystkie zdobyte przedmioty."
	var intro="Wykonaj wszystkie cele w dowolnej kolejności." if row.goals.size()>1 else "Liczą się tylko nowe czynności."
	txt(intro+" "+hint,295,273,15,DIM)
	for i in row.goals.size():
		var g=row.goals[i]
		var y=292+i*59
		var complete=g.done==g.total
		draw_rect(Rect2(290,y,700,50),Color("224933") if complete else A.PAPER)
		draw_rect(Rect2(290,y,4,50),shade)
		var center=Vector2(325,y+25)
		match g.event:
			"family": portrait(center,18,B.ATTRIBUTES[g.target].portrait)
			"variant": portrait(center,18,R.FOES[B.VARIANTS[g.target].kind])
			"survey":
				draw_arc(center,16,0,TAU,32,light,1.5,true)
				draw_colored_polygon(PackedVector2Array([center+Vector2(7,-12),center+Vector2(3,3),center+Vector2(-7,12),center-Vector2(3,3)]),light)
			_:
				var item={"fish":65,"species":65,"tree":62,"skin":64,"vein":61}.get(g.event,g.target)
				icon(item,center-Vector2(20,20),40)
		txt(Orders.label(g),358,y+31,16,light if complete else WHITE)
		txt("%d / %d"%[g.done,g.total],778,y+23,16,WHITE,134)
		draw_rect(Rect2(788,y+31,114,6),A.SHADE)
		draw_rect(Rect2(788,y+31,114.*g.done/g.total,6),shade)
		if complete:
			draw_polyline(PackedVector2Array([Vector2(934,y+25),Vector2(941,y+32),Vector2(956,y+16)]),light,3,true)
	txt("Nagroda   ·   %d [coin]"%row.gold,495,578,20,light,267,true)

# The professions view only reads progression. Station recipes and their
# controls belong to a separate page and never populate this list.
func profession_list():
	profession_state=[stats.skills,stats.kit,stats.errands].duplicate(true)
	var scroll=A.scroll(self,Rect2(267,166,746,452))
	scroll.name="ProfessionList"
	var rows=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation",6)
	scroll.add_child(rows)
	for job in T.JOBS.size():
		var trained=R.trained_for(stats,job)
		var xp=maxi(0,stats.skills[job])
		var rank=T.rank(xp,job) if trained else 0
		var tool=stats.kit[job] if trained else 0
		var item=tool if tool else 61+job
		var panel_row=PanelContainer.new()
		panel_row.add_theme_stylebox_override("panel",A.control_box(A.IVORY))
		rows.add_child(panel_row)
		var row=HBoxContainer.new()
		row.add_theme_constant_override("separation",12)
		panel_row.add_child(row)
		var pic=TextureRect.new()
		pic.texture=load(C.file(item,"png"))
		pic.custom_minimum_size.x=54
		pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.modulate=Color.WHITE if trained else Color(A.EARTH,.56)
		row.add_child(pic)
		var left=VBoxContainer.new()
		left.custom_minimum_size.x=210
		left.alignment=BoxContainer.ALIGNMENT_CENTER
		left.add_theme_constant_override("separation",3)
		row.add_child(left)
		var title=HBoxContainer.new()
		left.add_child(title)
		A.label(title,T.JOBS[job],A.TITLE,18,ACCENT).size_flags_horizontal=Control.SIZE_EXPAND_FILL
		A.label(title,"Poz. %d"%rank,A.FIGURES,14)
		if trained:
			var capped=rank==T.max_rank(job)
			var start=T.threshold(job,rank)
			var goal=start if capped else T.threshold(job,rank+1)
			var bar=ProgressBar.new()
			bar.show_percentage=false
			bar.custom_minimum_size.y=7
			bar.max_value=maxi(1,goal-start)
			bar.value=bar.max_value if capped else xp-start
			left.add_child(bar)
			var progress="%d PD  ·  Maks. poziom"%xp if capped else "%d / %d PD"%[xp-start,goal-start]
			var points=A.label(left,progress,A.FIGURES,14)
			if not capped:
				points.mouse_filter=Control.MOUSE_FILTER_PASS
				points.tooltip_text="Łącznie %d PD. Następny poziom przy %d PD."%[xp,goal]
		else: A.label(left,"Wymaga nauki",A.FIGURES,14,DIM)
		A.label(left,info(item)[0] if tool or not trained else "Odzyskaj przy stole Ruty",A.TEXT,13,DIM)
		row.add_child(VSeparator.new())
		var right=VBoxContainer.new()
		right.alignment=BoxContainer.ALIGNMENT_CENTER
		right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		right.add_theme_constant_override("separation",2)
		row.add_child(right)
		A.label(right,T.JOB_DESCRIPTIONS[job],A.TEXT,14)
		if not trained:
			A.label(right,"Nauka  ·  "+R.lesson_hint(job),A.TEXT,14,ACCENT)
			continue
		if not tool:
			A.label(right,"Potrzebujesz narzędzia  ·  "+info(item)[0],A.TEXT,13,ACCENT)
		var bonuses=["Dodatkowa sztuka %.1f%%"%(100*T.extra_chance(rank,tool))]
		if job in T.variant_jobs(): bonuses.append("Odmiana %d%%"%T.variant_chance(rank))
		var reduction=100*(1.-T.work_time_factor(job,rank,tool))
		if reduction>.01: bonuses.append("Czas −%.1f%%"%reduction)
		A.label(right,"   ·   ".join(bonuses).replace(".",","),A.FIGURES,13,ACCENT)
		var details=A.label(right,profession_access(job,rank),A.TEXT,13,DIM)
		details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func profession_access(job,rank):
	# A rank grants access, not knowledge of undiscovered sites or materials.
	var access=["Źródła do poz. %d"%rank]
	if T.guaranteed_extra(rank,1): access.append("+1 szt. ze źródeł poz. 1")
	if R.service(stats,"tools"):
		for plan in T.tools():
			if plan[4]==job and plan[1] and rank>=plan[5]:
				access.append(info(plan[0])[0])
	return "   ·   ".join(access)

func draw_station():
	txt("Produkt",290,189,15,ACCENT)
	txt("Składniki",568,189,15,ACCENT)
	txt("Koszt",788,189,15,ACCENT)
	for i in range(first_row,mini(first_row+5,trade_actions.size())):
		var plan=planner.recipes[recipe_ids[i]]
		var y=210+(i-first_row)*63
		panel(274,y,732,60,A.SELECTED if recipe_focus==i else A.IVORY)
		icon(plan[0],Vector2(280,y+4),52)
		var amount=portions(recipe_ids[i])
		txt(C.tier_prefix(plan[0])+C.named(plan[0],amount*plan[3]),341,y+22,15,ACCENT)
		txt(C.summary(plan[0]),341,y+45,12,WHITE)
		var x=569
		if not plan[1]: txt("Odtworzenie narzędzia",x,y+34,14,DIM)
		var material_tip=""
		var shown=[]
		for k in plan[1]:
			if k in shown: continue
			shown.append(k)
			var required=amount*plan[1].count(k)
			var have=available(k)
			var gathering=C.GATHER_TIERS.has(k)
			icon(k,Vector2(x,y+5),32,have if gathering else 0)
			var label="×%d"%required if gathering else "%d/%d"%[have,required]
			txt(label,x+34,y+27,10 if have>=1000 else 12,Color("80deb7") if have>=required else Color("ff9880"))
			if Rect2(x,y,72,41).has_point(get_local_mouse_position()): material_tip="Torba %d • Magazyn %d"%[count_item(k),available(k)-count_item(k)]
			x+=72
		txt(material_tip if material_tip!="" else ("Jedna porcja" if plan[4]<0 else T.JOBS[plan[4]]),568,y+52,12,ACCENT if material_tip!="" else DIM)
		txt("%d [coin]"%(plan[2]*amount),788,y+25,14,GOLD)
		if plan[4]>=0: txt("Poz. "+str(plan[5]),788,y+46,12,DIM)
	for i in range(first_row,mini(first_row+5,trade_actions.size())):
		var result=planner.recipes[recipe_ids[i]][0]
		if Rect2(274,210+(i-first_row)*63,290,60).has_point(get_local_mouse_position()):
			if result in C.WEAPONS: weapon_card(result,369,187)
			elif result in C.FOOD: food_card(result,439,187)
	if has_batches(): txt(str(batch),328,600,18,ACCENT,60)
	var where="Przewiń do narzędzi. Wykonujesz je pojedynczo." if station_key=="bench" and has_batches() else "Zakładką włączysz śledzenie składników."
	txt(where+"     /     %d [coin]"%stats.gold,272,550,15,DIM,740)
	if stats.task: meter(457,559,366,7,100.*(stats.now-stats.task.start)/stats.task.duration,"dbb251","")

var main_slot=-1
var sacrifice=-1
var selection_seq=-1
var upgrade_button
var finish_button

func finish_entry():
	if main_slot<0: return []
	var k=(stats.bag+stats.gear)[main_slot]
	var rank=stats.ranks[main_slot]
	return ["finish",k,rank] if Forge.finish(k,rank) else []

func toggle_finish():
	var entry=finish_entry()
	if entry: toggle_tracking(entry)

func stock_changed(before,after):
	if not before or before.title!=after.title: return
	var msg=Forge.opportunity(before,after)
	if msg: notify(msg)
	if after.smith_seq==before.smith_seq: return
	var entries=saved_tracks()
	var remaining=entries.filter(func(entry): return entry[0]!="finish" or not finish_completed(entry,before,after))
	if remaining.size()!=entries.size(): save_tracks(remaining)

func finish_completed(entry,before,after):
	# A worn satchel can grow in the same snapshot as the rank change.
	var old_items=before.bag+before.gear
	var items=after.bag+after.gear
	for i in items.size():
		if items[i]!=entry[1] or after.ranks[i]!=entry[2]+1: continue
		var previous=i if i<after.bag.size() else i-after.bag.size()+before.bag.size()
		if previous>=old_items.size() or (i<after.bag.size() and i>=before.bag.size()): continue
		if old_items[previous]==items[i] and before.ranks[previous]==entry[2]:
			return true
	return false

var pending_until=0

# Keys are real bag/equipment indices, including when a filter removes gaps.
func upgrade_layout():
	var all=stats.bag+stats.gear
	var groups=[[],[]]
	for i in stats.ranks.size():
		if not all[i] or info(all[i])[1]<0 or stats.ranks[i]>=C.CHANCES.size(): continue
		if i<stats.bag.size() and stats.qty[i]!=1: continue
		if main_slot>=0 and i!=main_slot and not compatible(all,i): continue
		groups[int(i>=stats.bag.size())].append(i)
	var layout={}
	for group in 2:
		var ids=groups[group]
		var columns=maxi(15,ceili(ids.size()*.5))
		var pitch=50 if group else mini(46,702/columns)
		var side=mini(45,pitch-4)
		var left=640-mini(columns,ids.size())*pitch*.5
		for j in ids.size():
			layout[ids[j]]=Rect2(left+j%columns*pitch,344 if group else 433+j/columns*49,side,side)
	return layout

func compatible(all,i):
	return main_slot>=0 and i>=0 and i<stats.bag.size() and i!=main_slot and all[i]==all[main_slot] and stats.ranks[i]==stats.ranks[main_slot]

func choose_upgrade(i):
	if Time.get_ticks_msec()<pending_until or selection_seq!=stats.smith_seq: return
	var all=stats.bag+stats.gear
	if not all[i] or info(all[i])[1]<0 or stats.ranks[i]>=C.CHANCES.size(): return
	if i==main_slot:
		main_slot=-1
		sacrifice=-1
	elif compatible(all,i):
		sacrifice=-1 if i==sacrifice else i
	elif main_slot<0:
		main_slot=i
	sync_upgrade()

func sync_upgrade():
	upgrade_button.tooltip_text="" if smith_near("upgrade") else "Podejdź do Ruty lub kowadła"
	if selection_seq!=stats.smith_seq:
		selection_seq=stats.smith_seq
		main_slot=-1
		sacrifice=-1
		pending_until=0
	var entry=finish_entry()
	finish_button.visible=not entry.is_empty()
	var missing=false
	if entry:
		var needs=Forge.costs(entry[1],entry[2])
		var tracked=entry in tracked_entries()
		finish_button.modulate=Color.WHITE if tracked else DIM
		finish_button.tooltip_text="Przestań śledzić" if tracked else "Śledź materiały i danie"
		missing=not Forge.stocked(stats,needs)
	upgrade_button.disabled=missing or not smith_near("upgrade") or sacrifice<0 or Time.get_ticks_msec()<pending_until or not compatible(stats.bag+stats.gear,sacrifice) or not stats.task.is_empty() or stats.lock>0

func submit_upgrade():
	sync_upgrade()
	if upgrade_button.disabled: return
	var k=(stats.bag+stats.gear)[main_slot]
	pending_until=Time.get_ticks_msec()+1800
	upgrade_button.disabled=true
	root.send("upgrade",(k*stats.ranks.size()+main_slot)*stats.bag.size()+sacrifice,selection_seq)

func draw_upgrade():
	if selection_seq!=stats.smith_seq: return
	var all=stats.bag+stats.gear
	var mouse=get_local_mouse_position()
	var hues=[Color("83dfbd"),Color("ff9880"),ACCENT]
	for j in 3:
		var x=266+252*j
		panel(x,168,244,138)
		txt(["Główny · zostaje","Drugi · zużyjesz","Po sukcesie"][j],x,191,16,hues[j],244)
		var index=sacrifice if j==1 else main_slot
		if index<0:
			draw_rect(Rect2(x+99,209,46,46),A.SAGE,false,1)
			continue
		var k=all[index]
		var rank=stats.ranks[index]+int(j==2)
		icon(k,Vector2(x+96,192),52)
		txt(C.tier_prefix(k)+C.title(k,rank),x,262,15,color(k),244)
		var q=stats.quality[index]
		txt(C.detail(k,rank,q),x,281,13,WHITE,244)
		if k in C.WEAPONS: txt("Jakość "+grade(q),x,299,14,quality_color(q),244)
	txt("Założone   ·   tylko jako przedmiot główny",278,332,14,DIM,724)
	var entry=finish_entry()
	if entry:
		var needs=Forge.costs(entry[1],entry[2])
		var x=270
		for k in needs:
			var have=available(k)
			var enough=have>=needs[k]
			panel(x,393,326,35,A.IVORY if enough else Color("45282b"))
			icon(k,Vector2(x+3,394),33,have if C.GATHER_TIERS.has(k) else 0)
			txt(info(k)[0],x+39,415,14,WHITE,180)
			var count="%d/%d"%[have,needs[k]]
			txt(count if enough else "Brak  "+count,x+221,415,14,Color("8ae5b6") if enough else Color("ffac93"),99)
			if Rect2(x,393,326,35).has_point(mouse): card=material_card.bind(k)
			x+=332
	else: txt("Torba",278,419,15,ACCENT,724)
	var hover=-1
	var matches=0
	var layout=upgrade_layout()
	for i in layout:
		var rect=layout[i]
		var k=all[i]
		var match_slot=compatible(all,i)
		if match_slot: matches+=1
		draw_rect(rect,A.IVORY)
		if k: icon(k,rect.position+Vector2(2,2),rect.size.x-4)
		if stats.ranks[i]: txt("+%d"%stats.ranks[i],rect.end.x-20,rect.end.y-2,14,ACCENT)
		var edge=hues[0] if i==main_slot else (hues[1] if i==sacrifice else GOLD if match_slot else A.SAGE)
		if rect.has_point(mouse):
			if k: hover=i
			edge=WHITE
		draw_rect(rect,edge,false,2)
	var line="Wybierz główny przedmiot"
	if main_slot>=0:
		var rank=stats.ranks[main_slot]
		line="+%d → +%d   ·   Szansa %d%%"%[rank,rank+1,C.upgrade_chance(rank)]
		line+="   ·   "+("Kopia i składniki przepadają przy każdej próbie" if sacrifice>=0 else ("Wybierz kopię z torby" if matches else "Brak identycznej kopii w torbie"))
	txt(line,264,552,15,ACCENT,752)
	if hover>=0:
		card=anvil_card.bind(all[hover],hover,mouse)

func anvil_card(k,hover,mouse):
	var rank=stats.ranks[hover]
	var x=clampf(mouse.x-142,256,719)
	var y=mouse.y-85
	var show_chance=info(k)[1]>=0 and rank<C.CHANCES.size()
	panel(x,y,300,88 if show_chance else 67,A.PAPER)
	if show_chance: txt("Do +%d   ·   %d%%"%[rank+1,C.upgrade_chance(rank)],x,y+77,14,ACCENT,300)
	txt(C.tier_prefix(k)+C.title(k,rank)+(" · maksimum" if rank==C.CHANCES.size() else ""),x,y+25,15,color(k),300)
	var q=stats.quality[hover]
	txt(C.detail(k,rank,q),x,y+50,13,WHITE,300)
	if k in C.WEAPONS:
		panel(x,y+(88 if show_chance else 67),300,25,A.PAPER)
		txt("Jakość "+grade(q),x,y+(106 if show_chance else 85),14,quality_color(q),300)
func combat_entries(s):
	var rows=[]
	var k=s.gear[0]
	if k:
		rows.append(["cut",k,C.Skills.CUT.title,"Seria 3 ciosów",C.interval(k,s.speed_bonus),C.WEAPONS[k][4],0])
	for group in C.ACTIVE_GROUPS.values():
		var index=s[group.field]
		if index<0 or (group.weapon and not k): continue
		var spec=group.choices[index]
		if s.level>=C.REQUIRED_LEVEL[spec.id]:
			rows.append([group.key,spec.icon,spec.title,C.skill_description(group,index),spec.cooldown,spec.cost,group.cd])
	var buff=C.Skills.JUDGMENT
	rows.append([buff.id,buff.icon,buff.title,"Przemiana na %d s • odświeżalna"%buff.duration,buff.cooldown,0,C.JUDGMENT_SLOT])
	rows.append(["dodge",C.Skills.DODGE.icon,C.Skills.DODGE.title,"Unikasz ciosu",C.Skills.DODGE.cooldown,C.Skills.dodge_cost(s.pathway),2])
	if s.gear[2]==9: rows.append(["guard",C.Skills.GUARD.icon,C.Skills.GUARD.title,"Z przodu −%d%%"%s.reduction,0,C.Skills.block_cost(s.pathway),-1])
	if count_item(quick)>0:
		rows.append(["drink",quick,info(quick)[0],"%d%% HP w %s s"%[C.Skills.BANDAGE.heal,skill_seconds(C.Skills.BANDAGE.time)] if quick==17 else "+%d najedzenia"%C.FOOD[quick],C.cast_cooldown(s,C.CASTS.bandage.cooldown) if quick==17 else 0.,0,3])
	rows.append(["cycle","hero","Wybór celu","Wskaż kolejnego wroga",0,0,-1])
	rows.append(["stop","skills","Przerwij serię","Zatrzymaj autoatak",0,0,-1])
	return rows

func select_passive(i):
	root.send("assign_passive",0 if stats.passive==i else i)

func refresh_passives():
	for i in passive_buttons.size():
		var btn=passive_buttons[i]
		var locked=stats.level<C.PASSIVE_LEVEL
		var busy=stats.peace>0 or stats.lock>0 or stats.focus>=0
		btn.disabled=locked or busy
		btn.text="Od poziomu %d"%C.PASSIVE_LEVEL if locked else ("Po walce" if busy else ("Wyłącz" if stats.passive==i+1 else "Wybierz"))

func draw_passives():
	txt("Jeden slot   ·   od poziomu %d   ·   zmiana poza walką"%C.PASSIVE_LEVEL,260,185,16,DIM,760)
	for i in range(1,C.PASSIVES.size()):
		var x=282+367*(i-1)
		var active_slot=i==stats.passive
		var t=C.build_stats(stats.gear,stats.ranks.slice(stats.bag.size()),stats.level,stats.orb,i,stats.orb_xp,stats.get("eggs",[]))
		panel(x,207,346,322,A.SELECTED if active_slot else A.IVORY)
		draw_circle(Vector2(x+173,251),37,A.PAPER)
		draw_arc(Vector2(x+173,251),37,0,TAU,48,ACCENT,1.5,true)
		icon(74+i,Vector2(x+146,224),54)
		draw_texture_rect(preload("res://assets/hud/heavy.png"),Rect2(x+185,253,34,34),false)
		txt(C.PASSIVES[i],x,306,21,ACCENT,346,true)
		txt("1% maks. HP jako obrażenia na sekundę" if i==1 else "Poświęcasz 20% pancerza (min. 1)",x,338,14,WHITE,346)
		txt("%d maks. HP"%t.health if i==1 else ("−%d pancerza  ·  1,45 DPS za punkt"%t.sacrifice if t.sacrifice else "Brak pancerza  ·  1,45 DPS za punkt"),x,365,14,DIM,346)
		txt("+%.2f DPS  ·  średnio +%.2f na cios"%[t.rate,t.extra] if stats.gear[0] else "Załóż broń",x,407,16,ACCENT,346)
		txt("AKTYWNA" if active_slot else "Podgląd",x,442,14,Color("83dfbd") if active_slot else DIM,346)

func draw_skills():
	var rows=combat_entries(stats).filter(func(row): return row[0] not in ["heavy","support"])
	for i in rows.size():
		var entry=rows[i]
		var x=266+378*(i%2)
		var y=147+47*(i/2)
		panel(x,y,370,45)
		var rect=Rect2(x+5,y+4,37,37)
		if entry[0]=="judgment": draw_texture_rect(active_icon(entry[1]),rect,false)
		elif entry[1] is int: icon(entry[1],rect.position,37)
		else:
			if not art.has(entry[1]): art[entry[1]]=load("res://assets/hud/"+entry[1]+".png")
			draw_texture_rect(art[entry[1]],rect,false)
		txt(entry[2],x+54,y+21,15,ACCENT)
		txt(shortcut(entry[0]),x+293,y+21,14,WHITE,72)
		var text=entry[3]
		if entry[4]: text+=" · odnowa %s s"%skill_seconds(entry[4])
		if entry[5]: text+=" · %d WYT"%entry[5]
		if entry[0]=="guard": text+=" + %d/s"%C.Skills.GUARD.drain
		txt(text,x+54,y+42,12,WHITE)
	txt("Przypisz zapas   ·   "+shortcut("drink") if stats.bag.any(func(k): return k==17 or k in C.FOOD) else "Brak zapasów w torbie",260,466,15,ACCENT,760)
	var index=0
	for k in [17]+C.FOOD.keys():
		if k not in stats.bag: continue
		if k in C.FOOD and Rect2(262+191*(index%4),475+31*(index/4),188,30).has_point(get_local_mouse_position()):
			food_card(k,439,190)
		index+=1

const B=R.Book
const EGG_HINT="Zdobądź jajo z tą cechą jako łup z przeciwnika"
const CATALOGUE="catalogue"
const BOOK_TABS={CATALOGUE:"Katalog potworów","materials":"Księga materiałów","abilities":"Księga umiejętności"}
const BOOK_VIEWS=["bestiary",CATALOGUE,"materials","abilities"]
var folded_skills={}
var skill_picks={}
var combat_tab="family"
var knowledge_buttons={}
var leaves={}
var leaf_offsets={}
var book_owner=""
var book_entries={}
var book_choices={}

func prepare_book():
	var owner=profiles.get(selected,selected)
	if owner!=book_owner:
		book_owner=owner
		book_choices.clear()
		folded_skills.clear()
		folded_families.clear()
		leaf_offsets.clear()
		combat_tab="family"
		book_tab=combat_tab
		book_index=-1
		attribute_page=0
		material_book.item=0
		material_book.folded.clear()

func open_knowledge():
	prepare_book()
	button("×",1079,84,43,show_page.bind("hud"),false,42)
	if mode in BOOK_TABS:
		if config.get_value("knowledge",book_owner,"")!=mode:
			config.set_value("knowledge",book_owner,mode)
			store()
		book_tabs(BOOK_TABS,mode)
	if mode=="materials":
		material_book.open(self)
	elif mode=="abilities":
		skill_pages()
	else:
		book_tab=CATALOGUE if mode==CATALOGUE else combat_tab
		book_controls()

func book_tabs(tabs,current):
	var x=453
	var width=618/tabs.size()
	for key in tabs:
		var action=show_page.bind(key) if key in BOOK_TABS else select_entry.bind(-1,key)
		var b=button(tabs[key],x,84,width-10,action,current==key,42)
		b.add_theme_font_size_override("font_size",16 if tabs.size()>2 else 19)
		knowledge_buttons[key]=b
		x+=width

func draw_knowledge():
	panel(132,66,1016,573,A.PAPER)
	if mode=="bestiary":
		root.quest_markers.swords(self,Vector2(185,105))
		txt("Bestiariusz",222,115,29,ACCENT,-1,true)
	else:
		material_book.symbol(self,Rect2(161,82,47,47))
		txt("Księga Wiedzy",222,115,29,ACCENT,-1,true)
	for rect in [Rect2(151,144,421,475),Rect2(595,144,534,475)]:
		panel(rect.position.x,rect.position.y,rect.size.x,rect.size.y,A.IVORY)
		draw_rect(rect.grow(-6),A.SAGE,false,1)
	for y in range(169,610,32):
		draw_line(Vector2(569,y),Vector2(598,y-4),A.EARTH,2,true)
		draw_circle(Vector2(569,y),2,ACCENT)
		draw_circle(Vector2(598,y-4),2,ACCENT)
	if (mode=="materials" and not material_book.item) or (mode in ["bestiary",CATALOGUE] and not book_ids):
		material_book.symbol(self,Rect2(296,313,126,126))
		var hint="Zdobądź pierwszy materiał." if mode=="materials" else "Pokonaj pierwszego przeciwnika."
		txt(hint,605,386,21,ACCENT,514,true)

func choose_skill(id):
	book_choices.abilities=id
	show_page("abilities")

func fold_skills(kind):
	folded_skills[kind]=not folded_skills.get(kind,false)
	show_page("abilities")

func skill_branch(parent,branches,key):
	for spec in branches.get(key,[]):
		var pick=book_button(parent,spec.title,choose_skill.bind(spec.id),spec.id==book_choices.get("abilities",C.Skills.LIBRARY.front().id),47)
		pick.icon=active_icon(spec.icon)
		skill_picks[spec.id]=pick
		if branches.has(spec.id):
			var indent=MarginContainer.new()
			indent.add_theme_constant_override("margin_left",28)
			parent.add_child(indent)
			var children=VBoxContainer.new()
			indent.add_child(children)
			skill_branch(children,branches,spec.id)

func skill_pages():
	var left=book_leaf("abilities",Rect2(168,162,389,439))
	var selected_id=book_choices.get("abilities",C.Skills.LIBRARY.front().id)
	var chosen
	var branches={}
	for spec in C.Skills.LIBRARY:
		if spec.id==selected_id: chosen=spec
		var key=spec.get("parent",spec.type)
		if not branches.has(key): branches[key]=[]
		branches[key].append(spec)
	for kind in C.Skills.TYPES:
		if not branches.has(kind): continue
		var closed=folded_skills.get(kind,false)
		book_button(left,("+   " if closed else "−   ")+C.Skills.TYPES[kind][0],fold_skills.bind(kind))
		if not closed: skill_branch(left,branches,kind)
	if not chosen: return
	var right=book_leaf("skill:"+chosen.id,Rect2(612,163,500,438))
	var header=HBoxContainer.new()
	header.add_theme_constant_override("separation",18)
	right.add_child(header)
	var portrait=TextureRect.new()
	portrait.texture=active_icon(chosen.icon)
	portrait.custom_minimum_size=Vector2(132,132) if chosen==C.Skills.JUDGMENT else Vector2(94,94)
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(portrait)
	var title=VBoxContainer.new()
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	title.alignment=BoxContainer.ALIGNMENT_CENTER
	header.add_child(title)
	book_label(title,chosen.title,24,ACCENT)
	var subtitle=C.Skills.TYPES[chosen.type][1]
	if chosen.has("parent"):
		for spec in C.Skills.LIBRARY:
			if spec.id==chosen.parent: subtitle+="   /   "+spec.title
	book_label(title,subtitle,16)
	book_label(right,"„"+chosen.flavor+"”",16,DIM)
	right.add_child(HSeparator.new())
	for line in skill_details(chosen):
		book_label(right,line,16,Color("ffa589") if line.ends_with("(brak)") else ACCENT if line.ends_with("(spełnione)") else WHITE)

# All chapters share the same leaves. Remember each list and detail separately.
func book_leaf(key,rect):
	var scroll=ScrollContainer.new()
	scroll.position=rect.position
	scroll.size=rect.size
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var box=VBoxContainer.new()
	box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation",6)
	scroll.add_child(box)
	leaves[key]=scroll
	scroll.set_deferred("scroll_vertical",leaf_offsets.get(key,0))
	return box

func book_button(parent,title,callable,primary=false,height=37,font_size=16):
	var b=button(title,0,0,0,callable,primary,height,parent)
	b.add_theme_font_size_override("font_size",font_size)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.expand_icon=true
	b.add_theme_constant_override("icon_max_width",height-9)
	b.add_theme_constant_override("h_separation",9)
	return b

func book_label(parent,title,font_size=15,color=WHITE):
	var line=Label.new()
	line.text=title
	line.add_theme_font_override("font",serif if font_size>=19 else ui)
	line.add_theme_font_size_override("font_size",font_size)
	line.add_theme_color_override("font_color",color)
	line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(line)
	return line

const STYLE_ICONS=preload("res://assets/hud/styles.svg")
var style_items=[]
const ATTRIBUTE_PAGES=["Ataki","Cechy","Bonusy pasywne"]
var attribute_page=0
var book_index=-1
var book_tab="family"
var material_book=preload("res://scripts/material_book.gd").new()
var book_snapshot=[]
var book_ids=[]
func book_state():
	return [stats.species,stats.bestiary,stats.imprints,[stats.materials,stats.knowledge] if mode==CATALOGUE else null]

func select_entry(index,tab="family"):
	prepare_book()
	if index>=0: book_choices[tab]=index
	if tab!=CATALOGUE:
		if combat_tab!=tab: attribute_page=0
		combat_tab=tab
	show_page(CATALOGUE if tab==CATALOGUE else "bestiary")

func select_attribute_page(page):
	attribute_page=page
	show_page("bestiary")

func book_entry_known(key):
	return B.discovered(stats,key)

func book_icon(key):
	var data=B.ATTRIBUTES[key]
	if data.has("portrait"): return load("res://assets/faces/"+data.portrait+".png")
	var texture=AtlasTexture.new()
	texture.atlas=STYLE_ICONS
	texture.region=Rect2(data.icon*96,0,96,96)
	return texture

var folded_families={}
var family_buttons={}

func fold_family(key):
	folded_families[key]=not folded_families.get(key,false)
	show_page(CATALOGUE)

func variant_list(left):
	var groups=B.families(stats.species)
	for key in groups:
		var family=groups[key]
		var closed=folded_families.get(key,false)
		var heading=("+   " if closed else "−   ")+B.ATTRIBUTES[key].name.to_upper()+"    ·    "+str(family.size())
		var toggle=book_button(left,heading,fold_family.bind(key),closed and book_index in family,39,15)
		family_buttons[key]=toggle
		toggle.icon=book_icon(key)
		toggle.alignment=HORIZONTAL_ALIGNMENT_LEFT
		if closed: continue
		var inset=MarginContainer.new()
		inset.add_theme_constant_override("margin_left",23)
		left.add_child(inset)
		var rows=VBoxContainer.new()
		inset.add_child(rows)
		for id in family:
			var pick=book_button(rows,B.title(id),select_entry.bind(id,CATALOGUE),id==book_index,45,16)
			pick.icon=load("res://assets/faces/"+R.FOES[B.VARIANTS[id].kind]+".png")
			pick.alignment=HORIZONTAL_ALIGNMENT_LEFT
			book_entries[id]=pick

func book_controls():
	family_buttons.clear()
	style_items.clear()
	book_entries.clear()
	book_snapshot=book_state().duplicate(true)
	var catalogue=mode==CATALOGUE
	if catalogue:
		book_ids=B.members(stats.species)
	else:
		var tabs={}
		for tab in B.CATEGORIES:
			var known=B.attributes(tab).filter(book_entry_known)
			if known: tabs[tab]=known
		if tabs:
			if book_tab not in tabs: book_tab=tabs.keys()[0]
			combat_tab=book_tab
			var captions={}
			for key in tabs: captions[key]=B.CATEGORIES[key]
			book_tabs(captions,book_tab)
		book_ids=tabs.get(book_tab,[])
	if not book_ids:
		book_index=-1
		return
	book_index=book_choices.get(book_tab,-1)
	if book_index not in book_ids: book_index=book_ids.front()
	book_choices[book_tab]=book_index
	var left=book_leaf("list:"+book_tab,Rect2(168,162,389,403))
	var progress="Odkryte odmiany   ·   %d"%book_ids.size()
	if catalogue:
		variant_list(left)
	else:
		var effects=0
		var total=0
		for key in book_ids:
			var pick=book_button(left,B.ATTRIBUTES[key].name,select_entry.bind(key,book_tab),key==book_index,49,17)
			pick.icon=book_icon(key)
			pick.alignment=HORIZONTAL_ALIGNMENT_LEFT
			book_entries[key]=pick
			for egg in C.effect_items[key]:
				total+=1
				if C.imprint_known(stats.imprints,egg): effects+=1
		progress="Odkryto  %d       Efekty jaj  %d / %d"%[book_ids.size(),effects,total]
	var footer=book_label(self,progress,15,ACCENT)
	footer.position=Vector2(168,581)
	footer.size.x=389
	footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var right=book_leaf(book_tab+":"+str(book_index),Rect2(612,163,500,438))
	if catalogue:
		variant_card(right,book_index)
		return
	book_canvas(right,150,draw_mastery)
	var effects=C.effect_items[book_index]
	var learned=effects.all(func(egg): return C.imprint_known(stats.imprints,egg))
	if book_tab=="style":
		if learned: book_label(right,B.ATTRIBUTES[book_index].tip,15).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		for egg in effects:
			if C.imprint_known(stats.imprints,egg):
				style_items.append(egg)
				book_canvas(right,66,draw_effect.bind(egg))
			else:
				locked_card(right,"Nieodkryty atrybut","Zdobądź jajo z tym atrybutem jako łup z przeciwnika.")
	elif book_tab=="family":
		var pages={0:R.Threat.ATTACKS[book_index]}
		if learned and pages[0].all(func(move): return R.Threat.known(stats,move)):
			book_label(right,B.ATTRIBUTES[book_index].tip,15).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		for egg in effects:
			var page=2 if C.EGGS[egg][1] else 1
			if not pages.has(page): pages[page]=[]
			pages[page].append(egg)
		if attribute_page not in pages: attribute_page=pages.keys()[0]
		var row=HBoxContainer.new()
		right.add_child(row)
		for page in pages:
			book_button(row,ATTRIBUTE_PAGES[page],select_attribute_page.bind(page),attribute_page==page,34,15)
		for entry in pages[attribute_page]:
			if attribute_page==0:
				if R.Threat.known(stats,entry):
					book_canvas(right,55,draw_attack.bind(entry))
				else:
					var tier=B.ATTACK_NAMES[pages[0].find(entry)]
					var rank=B.level(stats.bestiary[book_index])
					locked_card(right,"Nieodkryta umiejętność",B.ATTRIBUTES[book_index].specialty+"   %d / %d"%[rank,R.Threat.mastery_rank(entry)],tier)
			elif not C.imprint_known(stats.imprints,entry):
				var passive=attribute_page==2
				locked_card(right,"Nieodkryty bonus pasywny" if passive else "Nieodkryta cecha",
					"Zdobądź jajo z "+("tym bonusem" if passive else "tą cechą")+" jako łup z przeciwnika.")
			else:
				book_canvas(right,66,draw_effect.bind(entry))
				var flavor=C.effect_story(entry)
				if flavor: book_label(right,flavor,14,DIM)

func locked_card(parent,title,hint,tier=""):
	# No attack, effect or icon ID reaches the locked renderer.
	book_canvas(parent,62,draw_locked.bind(title,hint,tier))

func draw_locked(title,hint,tier):
	panel(2,2,ink.size.x-4,58,A.PAPER)
	var center=Vector2(34,31)
	ink.draw_circle(center,22,A.PAPER)
	ink.draw_arc(center+Vector2.UP*3,7,PI,TAU,18,DIM,3,true)
	ink.draw_rect(Rect2(center+Vector2(-10,-3),Vector2(20,15)),DIM)
	ink.draw_circle(center+Vector2.DOWN*3,2.4,A.PAPER)
	ink.draw_line(center+Vector2.DOWN*4,center+Vector2.DOWN*8,A.PAPER,2.)
	txt(title,67,24,16,WHITE)
	if tier: txt(tier,ink.size.x-155,24,14,ACCENT)
	txt(hint,67,46,14,DIM)

func book_canvas(parent,height,paint):
	var canvas=Control.new()
	canvas.custom_minimum_size.y=height
	parent.add_child(canvas)
	canvas.draw.connect(func():
		ink=canvas
		paint.call()
		ink=self)

func draw_mastery():
	var data=B.ATTRIBUTES[book_index]
	var mastery=stats.bestiary[book_index]
	var rank=B.level(mastery)
	var current=B.threshold(rank)
	var next=B.threshold(rank+1)
	var capped=rank==B.CAP
	txt(data.specialty,9,30,22,ACCENT,-1,true)
	txt("Poz. %d    •    Zwycięstwa %d"%[rank,B.victories(stats,book_index)],10,59,15,WHITE)
	var xp_label="Mistrzostwo" if capped else "%d / %d PD"%[mastery*B.XP-current,next-current]
	meter(10,73,338,19,100. if capped else 100.*(mastery*B.XP-current)/(next-current),"28746b",xp_label)
	if data.has("portrait"): portrait(Vector2(422,61),49,data.portrait)
	else: ink.draw_texture_rect(book_icon(book_index),Rect2(374,11,96,96),false)
	txt("Obrażenia  +%.2f%%"%B.percent(book_index,rank),10,125,16,Color("92e1b5"))
	if not capped: txt("Dalej  +%.2f%%"%B.percent(book_index,rank+1),215,125,15,DIM)
	ink.draw_line(Vector2(8,145),Vector2(483,145),A.SAGE)

func variant_card(right,id):
	var kind=B.VARIANTS[id].kind
	book_canvas(right,163,draw_variant.bind(id,kind))
	for category in B.CATEGORIES:
		var labels=[]
		for key in B.VARIANTS[id].attributes:
			if B.ATTRIBUTES[key].category==category and book_entry_known(key):
				labels.append(B.ATTRIBUTES[key].name)
		if category=="style" and true in stats.knowledge.get("formation:"+str(id),[]) and book_entry_known(B.Attribute.PACK):
			labels.append(B.ATTRIBUTES[B.Attribute.PACK].name+" (tylko w patrolu grupowym)")
		if labels:
			var heading="Style walki" if category=="style" else B.CATEGORIES[category]
			book_label(right,heading.to_upper(),13,ACCENT)
			book_label(right,"   •   ".join(labels),18)
	var places=[]
	for area in stats.knowledge.get("range:"+str(id),[]):
		var region=int(area)
		if region in stats.regions: places.append(R.Hex.CELLS[region].title)
	if places:
		book_label(right,"WYSTĘPOWANIE",13,ACCENT)
		book_label(right,"   •   ".join(places),18)
	# Invert only personal receipts. A kill never reveals a loot table.
	var drops={}
	for token in stats.materials:
		var item=int(token)
		var sources=material_book.confirmed(item,stats.materials)
		for source in ["enemy:"+str(id),"skin:"+str(kind)]:
			if not sources.has(source): continue
			var group="Skórowanie" if source.begins_with("skin:") else "Łup z walki"
			if not drops.has(group): drops[group]=[]
			drops[group].append(item)
	for group in drops:
		book_label(right,group.to_upper(),13,ACCENT)
		var grid=GridContainer.new()
		grid.columns=8
		right.add_child(grid)
		for item in drops[group]:
			var tile=TextureRect.new()
			tile.custom_minimum_size=Vector2(50,50)
			tile.tooltip_text=C.D[item][0]
			tile.draw.connect(draw_item.bind(tile,item,Vector2.ONE,48,-1))
			grid.add_child(tile)

func draw_variant(id,kind):
	portrait(Vector2(85,79),70,R.FOES[kind])
	if B.VARIANTS[id].has("icon"): icon(B.VARIANTS[id].icon,Vector2(116,110),42)
	txt(B.title(id),167,55,21,ACCENT,322,true)
	txt("Poz. %d    •    Bazowe HP %d"%[R.LEVEL[kind],R.BASE_HP[kind]],167,86,15,WHITE,322)
	txt("Pokonano %d"%stats.species[id],167,114,15,WHITE,322)

func draw_effect(egg):
	panel(2,2,ink.size.x-4,61,A.IVORY)
	if egg in C.lore_eggs and C.lore_eggs[egg]!=R.Threat.PACK_STRENGTH: draw_footprint(C.lore_eggs[egg],Vector2(35,32))
	else: icon(C.effect_icon(egg),Vector2(14,11),41)
	txt(C.imprint_name(egg),69,22,16,ACCENT)
	ink.draw_multiline_string(ui,Vector2(69,41),C.imprint_text(egg),HORIZONTAL_ALIGNMENT_LEFT,ink.size.x-80,13)

func draw_footprint(move,center):
	var shapes=[]
	if move==R.Threat.GUARD:
		var arc=PackedVector2Array([Vector2.ZERO])
		for n in 25: arc.append(Vector2.DOWN.rotated(acos(.1)*(n/12.-1.)))
		shapes.append(arc)
	else:
		shapes=R.Threat.pattern(move)
	var bounds=Rect2(shapes[0][0],Vector2.ZERO)
	for shape in shapes:
		for point in shape: bounds=bounds.expand(point)
	var scale_px=minf(42./bounds.size.x,21./bounds.size.y)
	for shape in shapes:
		for index in shape.size():
			var point=shape[index]-bounds.get_center()
			shape[index]=center+Vector2(point.x,-point.y)*scale_px
		ink.draw_colored_polygon(shape,Color("70bafa") if move==R.Threat.GUARD else Color("dd9468"))

func draw_attack(move):
	var tier=R.Threat.ATTACKS[book_index].find(move)
	panel(2,2,ink.size.x-4,51,A.IVORY)
	draw_footprint(move,Vector2(35,27))
	txt(B.ATTACK_NAMES[tier],69,22,15,WHITE)
	txt("Silny na · poz. %d"%R.Threat.mastery_rank(move),328,31,14,DIM)
	var timing="%.2f s"%R.Threat.duration(move)
	var phases=R.Threat.PHASES.get(move,1)
	if phases>1: timing+=" · %d fazy"%phases
	txt(R.Threat.label(move)+"  •  "+timing,69,42,13,ACCENT)

func echo_progress(egg):
	if C.sealed(stats.imprints,egg):
		return EGG_HINT
	if egg==C.EMPTY_EGG or egg in C.effect_owner:
		return "Aktywne na pasie" if egg in C.active_eggs(stats.gear,stats.eggs) else "Załóż na pas, by aktywować"
	var spec=C.EGGS[egg]
	var known=R.Book.level(stats.bestiary[spec[0]])>=6
	var amounts="0,3 → 0,5" if egg==85 else "%d → %d"%[spec[1],spec[2]]
	return "%s • mistrzostwo 6 • %s%s"%[B.ATTRIBUTES[spec[0]].plural,amounts," ✓" if known else ""]

var gem_main=-1
var gem_feed=0
var gem_seq=-1
func open_gems():
	gem_main=stats.bag.size() if stats.orb_open and stats.orb in C.ORBS else -1
	gem_feed=0
	gem_seq=stats.smith_seq
	show_page("gems")

func gem_xp(i):
	return stats.orb_xp if i==stats.bag.size() else stats.charges[i]

func pick_gem(i):
	if gem_main<0 or i<0 or i>=stats.bag.size() or stats.bag[i] not in C.ORBS: return
	gem_feed^=1<<i
	show_page("gems")

func gem_controls():
	from_talk=true
	var items=stats.bag+[stats.orb]
	var j=0
	for i in stats.bag.size():
		var k=items[i]
		if k not in C.ORBS: continue
		var b=button("",285+51*(j%14),361+48*(j/14),46,pick_gem.bind(i),i==gem_main or bool(gem_feed&(1<<i)),45)
		b.icon=load(C.file(k,"png"))
		b.expand_icon=true
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.disabled=gem_main<0 or stats.orb_xp>=C.GEM_XP.back()
		b.tooltip_text=info(k)[0]+"\n"+C.gem_text(k,gem_xp(i))
		if gem_feed&(1<<i): b.modulate=Color("ff8979")
		j+=1
	var submit=button("Potwierdź szlif",493,566,294,func(): root.send("infuse",(gem_feed<<6)|gem_main,gem_seq),true)
	submit.disabled=not gem_feed or gem_xp(gem_main)>=C.GEM_XP.back()

func draw_gems():
	var items=stats.bag+[stats.orb]
	for i in 2:
		var x=292+i*365
		var idx=gem_main
		if i:
			var counts={}
			for j in stats.bag.size():
				if gem_feed&(1<<j): counts[items[j]]=counts.get(items[j],0)+1
			for k in counts:
				icon(k,Vector2(x,206),45)
				txt(C.quantity(counts[k]),x+47,235,16,WHITE)
				x+=100
			if counts:
				txt("Zniszczysz",657,190,17,Color("ff9880"))
				continue
			idx=-1
		txt(["Założony • zachowasz","Zniszczysz"][i],x,190,17,ACCENT if not i else Color("ff9880"))
		panel(x,201,57,57,A.IVORY)
		if idx>=0:
			icon(items[idx],Vector2(x+4,205),49)
			txt(info(items[idx])[0],x+66,223,16,WHITE)
			txt(C.gem_text(items[idx],gem_xp(idx)),x+66,247,13,DIM)
	if gem_main<0:
		txt("Najpierw załóż Żurawit w ekwipunku",268,315,18,ACCENT,744)
		return
	var xp=gem_xp(gem_main)
	var total=xp
	for j in stats.bag.size():
		if gem_feed&(1<<j): total+=10+gem_xp(j)
	if total>C.GEM_XP.back(): txt("Nadmiar • %d PD"%(total-C.GEM_XP.back()),820,326,14,Color("ff9880"))
	total=mini(total,C.GEM_XP.back())
	for data in [[130,A.IVORY],[total,ACCENT],[xp,Color("49b5b2")]]:
		draw_rect(Rect2(292,281,696*data[0]/130.,9),data[1])
	txt("+%d PD    •    %s"%[total-xp,C.gem_text(items[gem_main],total)],270,325,18,ACCENT,740)

var planner=preload("res://scripts/production.gd").new()
var production_key=[]
var production_data={}
var tree_link: Button
var production_return=""
var production_buttons=[]
var direct_counts={}
var goal_controls=[]
var direct_state=[]
func make_controls(row,x,y):
	var minus=button("−",x,y,29,adjust_runs.bind(row,-1),false,34)
	var plus=button("+",x+62,y,29,adjust_runs.bind(row,1),false,34)
	var work=button("Wytwórz",x+96,y,92,direct_make.bind(row),true,34)
	work.add_theme_font_size_override("font_size",15)
	return [minus,plus,work]

func direct_spec(row):
	if row>=0:
		if row+first_row>=production_rows.size(): return []
		var index=production_rows[row+first_row].index
		if index>=planner.meal_start: return ["cook",index-planner.meal_start,mini(1,tree_snapshot.runs.get(index,0))]
		return ["process",index,tree_snapshot.runs.get(index,0)]
	var item=tracked_design()
	if item: return ["craft",item,1]
	var entry=focus_entry()
	if entry and entry[0]=="work": return ["process",entry[1],entry[2]]
	if entry and entry[0]=="meal": return ["cook",entry[1],1]
	return []

func runs_for(spec):
	return direct_counts.get(str(spec),clampi(spec[2],1,10))

func adjust_runs(row,delta):
	var spec=direct_spec(row)
	if not spec: return
	direct_counts[str(spec)]=clampi(runs_for(spec)+delta,1,10)
	update_tree_rows()

func direct_reason(spec,n):
	if stats.task or stats.lock>0 or stats.hp<=0 or stats.block or stats.bandage>0 or stats.focus>=0: return "Zakończ bieżącą czynność"
	var materials=[]
	var fee=0
	var factor=n
	var result=0
	var output=1
	var index=spec[1]
	if spec[0]=="process":
		var plan=T.recipe(index)
		if not station_here(index): return "Wymagane stanowisko • "+station_name(index)
		if T.rank(stats.skills[plan[4]],plan[4])<plan[5]: return T.JOBS[plan[4]]+" · poz. "+str(plan[5])
		result=plan[0]
		if result in range(61,71) and not R.trained_for(stats,plan[4]): return R.lesson_hint(plan[4])
		if result in range(66,71) and not stats.kit[plan[4]]: return "Odzyskaj narzędzie przy stole Ruty"
		if result in range(61,71) and stats.kit[plan[4]]>=result: return "Narzędzie już w zestawie"
		materials=plan[1]
		fee=plan[2]*n
		output=plan[3]*n
	elif spec[0]=="craft":
		if not smith_near("forge"): return "Podejdź do Ruty lub warsztatu"
		if index not in Forge.designs(stats): return "Receptura niedostępna"
		var plan=Forge.plan(stats,index)
		materials=plan[1]
		fee=plan[0]
		factor=plan[3]
		result=index
	else:
		if not at_station("hearth"): return "Podejdź do paleniska Malwy"
		if not R.service(stats,"kitchen"): return "Poznaj Malwę"
		var plan=R.MEALS[index]
		result=plan[0]
		materials=plan[2]
		fee=plan[1]
	if stats.level<info(result)[2]: return "Wymagany poziom postaci "+str(info(result)[2])
	if stats.gold<fee: return "Brakuje złota"
	var needs={}
	for k in materials: needs[k]=needs.get(k,0)+factor
	for k in needs:
		if available(k)<needs[k]: return "Brakuje składnika • "+info(k)[0]
	if result not in range(61,71):
		var space=0
		for i in stats.bag.size():
			var k=stats.bag[i]
			if k==0 or k==result: space+=C.bag_stack(stats,result)-stats.qty[i]
		for key in needs:
			for item in C.ingredients(key):
				for i in stats.bag.size():
					if stats.bag[i]!=item or needs[key]<=0: continue
					if needs[key]>=stats.qty[i]: space+=C.bag_stack(stats,result)
					needs[key]-=stats.qty[i]
		if space<output: return "Zwolnij miejsce w torbie"
	return ""

func sync_direct(row,controls):
	var spec=direct_spec(row)
	for btn in controls: btn.hide()
	if not spec or spec[2]<1: return
	var n=runs_for(spec)
	var change=spec[0]=="process" and (spec[1]<T.MILL.size()+T.KITCHEN.size() or spec[1]==T.REMELT)
	controls[0].visible=change
	controls[1].visible=change
	controls[0].disabled=n<=1
	controls[1].disabled=n>=10
	var reason=direct_reason(spec,n)
	controls[2].show()
	controls[2].disabled=reason!=""
	controls[2].tooltip_text=reason if reason else ("Partie: %d • Wynik: %d szt."%[n,n*T.recipe(spec[1])[3]] if change else "Wytwórz przedmiot")

func direct_make(row):
	var spec=direct_spec(row)
	if not spec or spec[2]<1: return
	var amount=runs_for(spec)
	if direct_reason(spec,amount)!="": return
	if spec[0]=="craft": root.send("craft",spec[1]+1000*Forge.plan(stats,spec[1])[2],stats.revision)
	else: root.send(spec[0],spec[1],amount)
	direct_counts.erase(str(spec))

func draw_runs(row,controls):
	if controls[0].visible:
		txt(str(runs_for(direct_spec(row))),controls[0].position.x+29,controls[0].position.y+23,15,ACCENT,33)

var production_rows=[]
var collapsed={}
var tree_snapshot={}
var target_button
var recipe_focus=-1

func recipe_plan():
	var groups=[]
	for entry in tracked_entries():
		var recipe=target_recipe(entry)
		if recipe: groups.append(recipe.needs)
	var preferences=config.get_value("variants",selected,{})
	var key=[selected,groups,stats.bag,stats.qty,stats.stock,stats.skills,stats.chapter,stats.trust,stats.quests,preferences]
	if key!=production_key:
		production_key=key.duplicate(true)
		production_data=planner.build_many(groups,available,stats.skills,preferences,stats)
		production_data.lines=[]
		collect_rows(production_data.rows,0,production_data.lines)
	return production_data

func tracking():
	var data=target_recipe()
	if not data: return {}
	var plan=recipe_plan()
	plan.merge(data,true)
	return plan

func open_tree_view():
	production_return=mode
	collapsed.clear()
	show_page("production")

func exit_tree_view():
	if production_return=="station" and not at_station(station_key):
		show_page("hud")
		return
	show_page("hud" if production_return=="forge" and not smith_near("forge") else production_return)
	if mode=="forge" and npc==1 and smith_station()=="":
		from_talk=true
		button("Wstecz",261,99,110,previous_service,false,40)

func prepare_tree():
	production_buttons.clear()
	direct_counts.clear()
	goal_controls=make_controls(-1,270,568)
	for i in 6:
		var y=218+i*55
		var fold=button("",270,y,36,fold_row.bind(i),false,36)
		var change=button("Wariant",616,y+18,79,change_variant.bind(i),false,36)
		var jump=button("",699,y,99,jump_to_recipe.bind(i),false,36)
		change.add_theme_font_size_override("font_size",13)
		change.position.y=y+14
		change.custom_minimum_size.y=24
		jump.add_theme_font_size_override("font_size",14)
		production_buttons.append([fold,change,jump]+make_controls(i,803,y))
	button("Zakończ śledzenie",518,566,245,func(): clear_tracking(); show_page("hud"))
	target_button=button("Cel produkcji",793,566,196,open_target)
	refresh_production(true)

func tracked_index():
	var entry=focus_entry()
	if entry and entry[0]=="meal": return planner.meal_start+entry[1]
	if entry and entry[0]=="work": return entry[1]
	return -1

func open_target():
	if tracked_design():
		if smith_near("forge"): show_page("forge")
		return
	var index=tracked_index()
	if index>=0: focus_production(index,focus_entry()[2])

func station_name(index):
	return T.STATIONS[T.station(index)].title

func station_here(index):
	var service="kitchen" if index>=planner.meal_start else R.work_service(index)
	return R.service(stats,service) and at_station(T.station(index))

func refresh_production(force=false):
	var data=tracking()
	var state=[npc,smith_near("forge"),stats.get("stations",[]),stats.gold,stats.level,not stats.task.is_empty(),stats.lock>0,stats.focus,stats.block,stats.bandage>0,stats.hp>0,stats.kit]
	if state!=direct_state:
		direct_state=state.duplicate(true)
		force=true
	if not force and (is_same(tree_snapshot,data) or (not data.has("rows") and tree_snapshot==data)): return
	tree_snapshot=data
	var target=tracked_index()
	target_button.visible=bool(tracked_design()) or target>=0
	target_button.disabled=not station_here(target) if target>=0 else not smith_near("forge")
	target_button.tooltip_text="Otwórz śledzoną recepturę"
	if target_button.disabled: target_button.tooltip_text="Podejdź do stanowiska • "+station_name(target) if target>=0 else "Odwiedź Rutę przy kuźni"
	production_rows=[]
	if data.has("rows"): flatten_production(data.rows,[])
	configure_list(production_rows.size(),6,210,330)
	first_row=int(list_bar.value)
	update_tree_rows()

func flatten_production(rows,path):
	var sorted=rows.duplicate()
	sorted.sort_custom(func(a,b): return a.runs>0 and station_here(a.index) and not (b.runs>0 and station_here(b.index)))
	for row in sorted:
		var branch=path+[row.k]
		var key=str(branch)
		var entry=row.duplicate()
		entry.path=key
		entry.depth=path.size()
		production_rows.append(entry)
		if not collapsed.has(key): flatten_production(row.children,branch)

func update_tree_rows():
	sync_direct(-1,goal_controls)
	for j in production_buttons.size():
		var controls=production_buttons[j]
		for btn in controls: btn.hide()
		if first_row+j>=production_rows.size(): continue
		var row=production_rows[first_row+j]
		if row.index<0 or row.have==row.required: continue
		controls[0].visible=not row.children.is_empty()
		controls[0].text="+" if collapsed.has(row.path) else "−"
		controls[0].position.x=270+mini(4,row.depth)*21
		controls[1].visible=planner.choices[row.k].size()>1
		controls[1].tooltip_text="Zmienia składniki i wydajność dla całego planu"
		controls[2].visible=row.index!=T.REMELT or foundry_recipe()
		controls[2].text="Otwórz • %d"%tree_snapshot.runs.get(row.index,0)
		controls[2].disabled=not tree_snapshot.runs.has(row.index) or not station_here(row.index)
		controls[2].tooltip_text="Pokaż recepturę" if not controls[2].disabled else "Wymagane stanowisko • "+station_name(row.index)
		sync_direct(j,controls.slice(3))

func fold_row(i):
	var key=production_rows[first_row+i].path
	if not collapsed.erase(key): collapsed[key]=true
	refresh_production(true)

func change_variant(i):
	var row=production_rows[first_row+i]
	var ids=planner.choices[row.k]
	var prefs=config.get_value("variants",selected,{}).duplicate()
	prefs[row.k]=ids[(ids.find(row.index)+1)%ids.size()]
	config.set_value("variants",selected,prefs)
	store()
	refresh_production(true)

func jump_to_recipe(i):
	var index=production_rows[first_row+i].index
	if tree_snapshot.runs.has(index): focus_production(index,tree_snapshot.runs[index])

func focus_production(index,amount):
	if not station_here(index): return
	open_station(T.station(index))
	batch=clampi(amount,1,10)
	recipe_focus=recipe_ids.find(index)
	if station_key=="hearth" and recipe_focus<0:
		recipe_focus=recipe_ids.find_custom(func(id): return planner.recipes[id][0]==planner.recipes[index][0])
	if recipe_focus>=0: list_bar.value=recipe_focus
	update_trade_buttons()

func draw_production():
	if not tree_snapshot.has("rows"):
		txt("Brak śledzonej receptury",260,282,20,DIM,760)
		return
	draw_runs(-1,goal_controls)
	if tree_snapshot.product: icon(tree_snapshot.product,Vector2(272,160),45)
	txt(tree_snapshot.title,326,190,20,ACCENT,-1,true)
	txt("Torba i magazyn",765,189,14,DIM,220)
	for j in mini(6,production_rows.size()-first_row):
		var row=production_rows[first_row+j]
		var y=210+55*j
		var x=310+mini(row.depth,4)*21
		var ready=row.have==row.required
		var accent=Color("82ddb2") if ready else Color("f6ae7d")
		panel(266,y,734,51,A.SELECTED if ready else A.IVORY)
		draw_rect(Rect2(x-4,y+6,3,39),accent)
		icon(row.k,Vector2(x+2,y+5),41,row.have if C.GATHER_TIERS.has(row.k) else 0)
		txt(info(row.k)[0],x+50,y+21,15,WHITE,540-x)
		draw_runs(j,production_buttons[j].slice(3))
		txt("%d / %d"%[row.have,row.required],594,y+19,14,accent,100)
		var source=sources_for(row.k)
		for merchant in C.SHOP:
			if row.k in C.SHOP[merchant] and lessons.has("merchant_"+str(merchant)):
				source=("" if source=="Nieznane" else source+" · ")+R.PEOPLE[merchant].get_slice(" ",0)
		if ready: source="Gotowe"
		elif row.locked: source=row.locked
		elif row.ready: source="Gotowe do wytworzenia • "+station_name(row.index)
		elif row.extra and not row.runs: source="Z nadwyżki zaplanowanej partii"
		elif row.index>=0:
			var plan=planner.recipes[row.index]
			source=station_name(row.index)+"   ·   %d szt. / partię"%plan[3]
			if station_here(row.index): source+="   ·   tutaj"
			if collapsed.has(row.path): source+="   ·   "+info(plan[1][0])[0]
		txt(source,x+50,y+41,13,accent if ready else DIM,555-x if production_buttons[j][1].visible else 645-x)

var journal_tab=0
var journal_step=-1
const JOURNAL_TABS=["Fabuła","Rozwój","Poboczne"]
const JOURNAL_COLORS=[GOLD,Color("ff9280"),TASK_COLORS[Task.SIDE]]

# Keep the existing order within each group. A report is still open until paid.
const DEVELOPMENT_END={"echo_job":4,"seal_quest":2,"dispatch":2}
static func development_entries(s,include_done=true):
	var open=[]
	var done=[]
	for key in DEVELOPMENT_END:
		if not s.get(key,0): continue
		if s[key]==DEVELOPMENT_END[key]: done.append(key)
		else: open.append(key)
	return open+done if include_done else open

static func first_journal_tab(s):
	return 1 if development_entries(s,false) else 0

func choose_journal(index):
	journal_tab=index
	show_page("quests")

func journal_controls():
	for i in JOURNAL_TABS.size():
		var tab=button(JOURNAL_TABS[i],267+252*i,167,241,choose_journal.bind(i),i==journal_tab,39)
		tab.add_theme_font_size_override("font_size",17)

	if journal_tab!=0: return
	journal_step=stats.chapter
	var scroll=ScrollContainer.new()
	scroll.position=Vector2(278,265)
	scroll.size=Vector2(260,276)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list=VBoxContainer.new()
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for id in R.STORY_ORDER:
		if id!=stats.chapter and not R.passed(stats,id): continue
		var row=Label.new()
		row.text=R.story_title(id)
		row.custom_minimum_size.y=42
		row.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		row.add_theme_font_override("font",ui)
		row.add_theme_font_size_override("font_size",15)
		var active_step=stats.chapter==id
		var done=R.passed(stats,id)
		row.add_theme_color_override("font_color",GOLD if active_step else Color("82ddba") if done else DIM)
		var style=StyleBoxFlat.new()
		style.bg_color=A.SELECTED if active_step else A.IVORY
		style.border_width_left=3
		style.border_color=GOLD if active_step else Color("579b86") if done else A.SAGE
		style.content_margin_left=12
		row.add_theme_stylebox_override("normal",style)
		list.add_child(row)
		if active_step: scroll.call_deferred("ensure_control_visible",row)

func journal_card(y,title,goal,reward,source,item,done=false):
	var tint=Color("82ddba") if done else JOURNAL_COLORS[journal_tab]
	panel(268,y,744,105,A.IVORY)
	draw_rect(Rect2(268,y+6,3,93),tint)
	icon(item,Vector2(283,y+21),63)
	txt(title,360,y+30,20,tint,-1,true)
	txt("Ukończono" if done else goal,360,y+58,16,WHITE)
	txt(source,360,y+86,14,DIM)
	txt(reward,714,y+86,15,ACCENT,284)

func draw_journal():
	var i=stats.chapter
	var y=220
	match journal_tab:
		0:
			panel(268,y,280,331,A.IVORY)
			var done=R.STORY_ORDER.filter(func(id): return R.passed(stats,id)).size()
			txt("SZLAK KURIERA    •    %d / %d"%[done,R.STORY_ORDER.size()],268,249,14,ACCENT,280)
			panel(558,y,454,331,A.IVORY)
			var title=R.story_title(i)
			if R.MAIN[i][0]=="help": title+="    ·    "+count(i)
			txt(title,564,265,23,ACCENT,442,true)
			var description=R.MAIN[i][7]
			if R.reporter(stats)>=0: description=objective()+"\nWróć do zleceniodawcy i wybierz „"+R.report_label(i)+"”."
			draw_multiline_string(ui,Vector2(578,300),description,HORIZONTAL_ALIGNMENT_CENTER,414,15)
			if i not in R.STORY_ORDER:
				txt("Ukończono główny wątek Doliny Mgieł",564,465,17,Color("82ddba"),442)
				return
			if R.MAIN[i][0]=="help":
				for owner in R.LINES.size():
					var top=342+owner*33
					var helped=stats.trust[owner]>0
					var status="Pomoc udzielona" if helped else R.READY if R.ready_side(stats,owner) else "W toku" if R.progress(stats,owner)>=0 else "Porozmawiaj"
					panel(577,top,417,30,A.SELECTED if helped else A.IVORY)
					txt(R.PEOPLE[owner],587,top+21,15,WHITE)
					txt(status,827,top+21,14,Color("82ddba") if helped else ACCENT,158)
			else:
				if R.REPORTS.has(i) and R.reporter(stats)<0:
					txt("Zleceniodawca • "+R.resident_name(R.REPORTS[i][0]),564,379,15,ACCENT,442)
				panel(573,398,424,93)
				var hunt=R.story_target(stats,"hunt")
				if hunt>=0: portrait(Vector2(610,445),25,R.FOES[hunt])
				else: icon(27 if i==5 else 26,Vector2(585,420),51)
				txt(objective(),640,427,14,WHITE,350)
				meter(653,446,322,17,100.*stats.quests[i]/R.MAIN[i][2],"28746b",count(i))
			var reward="Nagroda     %d PD    ·    %d [coin]"%[R.MAIN[i][3],R.MAIN[i][4]]
			if i==2: reward+="    ·    2 kaftany"
			if i==4: reward+="    ·    "+info(27)[0]
			txt(reward,564,526,15,ACCENT,442)
		1:
			for key in development_entries(stats):
				var done=stats[key]==DEVELOPMENT_END[key]
				if key=="echo_job":
					var step=stats.echo_job
					var goal=R.READY+" • Odbierz jajo w archiwum Miry."
					if step==1: goal="Pokonaj nieumarłego w Krainie Ruin."
					if step==3: goal=R.READY+" • Wróć do księgi Miry." if C.active_eggs(stats.gear,stats.eggs).any(func(k): return k!=0) else "Przeciągnij jajo do kieszeni pasa lub kliknij je dwukrotnie."
					journal_card(y,"Echo na pasie",goal,"Puste jajo   ·   18 [coin]","Mira   /   Kraina Ruin",C.EMPTY_EGG,done)
				elif key=="seal_quest":
					var goal="Zdobądź Pieczęć Białego Kuriera z bałwanów."
					if done: goal="Żurawit został aktywowany." if stats.orb_used else "Osadź Żurawit w otwartym slocie."
					journal_card(y,"Serce ze śniegu",R.READY+" • Witosz" if R.seal_ready(stats) else goal,"Slot Żurawitu","Witosz   /   Zimowa kraina",C.SEAL,done)
				elif key=="dispatch":
					journal_card(y,"List spod skał",R.READY+" • Oddaj Rucie meldunek ze sztolni.","12 [coin]","Ruta   /   Kuźnia",26,done)
				y+=115
		2:
			if stats.barnaba>=Barnaba.SEARCH:
				var quest_done=stats.barnaba==Barnaba.DONE
				panel(268,y,744,89,A.IVORY)
				icon(C.COURIER,Vector2(279,y+10),57)
				txt(Barnaba.TITLE+"   ·   "+Barnaba.stage_title(stats),344,y+23,16,TASK_COLORS[Task.SIDE])
				txt("Ukończono • Schemat u Ruty" if quest_done else Barnaba.goal(stats),344,y+46,14,WHITE)
				txt("Barnaba • Plac Zamkowy",344,y+74,13,DIM)
				txt("%d PD  ·  %d [coin]"%[Barnaba.XP,Barnaba.GOLD],843,y+23,15,GOLD,155)
				if stats.barnaba==Barnaba.REPAIR:
					var x=533
					for k in Barnaba.NEEDS:
						var have=C.exact_supply(stats,k)
						icon(k,Vector2(x,y+54),29)
						txt("%d/%d"%[have,Barnaba.NEEDS[k]],x+33,y+74,14,ACCENT if have>=Barnaba.NEEDS[k] else Color("ffa589"))
						x+=112
				y+=93
			var owners=range(R.LINES.size()).filter(func(owner): return R.side(stats,owner) and R.progress(stats,owner)>=0)
			var pitch=mini(67,(567-y)/maxi(1,owners.size()))
			for owner in owners:
				var row=R.side(stats,owner)
				var n=R.side_stage(stats,owner)
				var have=mini(row[2],available(row[1])) if row[0]=="deliver" else R.progress(stats,owner)
				panel(268,y,744,pitch-4,A.SELECTED if have>=row[2] else A.IVORY)
				txt(row[4]+"   ·   "+R.resident_name(owner),285,y+18,16,TASK_COLORS[Task.SIDE])
				txt(R.READY+" • "+R.resident_name(owner) if have>=row[2] else row[5],285,y+38,14,WHITE)
				if R.lesson(stats,owner)>=0: icon(61+R.lesson(stats,owner),Vector2(735,y+4),37)
				elif R.extra_errand(stats,owner): icon(R.extra_errand(stats,owner).item,Vector2(735,y+4),37)
				txt("%d / %d"%[have,row[2]],788,y+30,16,WHITE,62)
				txt("%d PD   ·   %d [coin]"%[R.SIDE_XP[n],R.SIDE_GOLD[n]],855,y+30,15,GOLD,148)
				y+=pitch
	if journal_tab!=0 and y==220: txt("Brak zadań w tej kategorii",268,384,18,DIM,744)

func inventory_card(k,i,p):
	if k in C.FOOD:
		var pos=card_position(p,402,214)
		food_card(k,pos.x,pos.y,true)
		return
	if k in C.WEAPONS:
		var pos=card_position(p,476,310)
		weapon_card(k,pos.x,pos.y,stats.ranks[i],stats.quality[i])
		return
	var dest=info(k)[1]
	var rank=stats.ranks[i] if i<stats.ranks.size() else 0
	var changes=comparison(k,rank,stats.charges[i]) if i<stats.bag.size() and (dest>=0 or k in C.ORBS) else []
	var flavor=k in [C.COURIER,C.PARCEL]
	var height=165+21*changes.size()+(54 if flavor else 0)
	var pos=card_position(p,455,height)
	var x=pos.x
	var y=pos.y
	panel(x,y,455,height,A.PAPER)
	icon(k,Vector2(x+9,y+8),52,stats.qty[i] if i<stats.bag.size() else 0)
	txt(C.visible_title(stats.imprints,k,rank),x+68,y+26,14 if C.belt_egg(k) or k in C.lore_eggs else 18,color(k),-1,true)
	var kind="Narzędzie" if dest==-4 else C.imprint_type(k) if k in C.effect_owner or C.belt_egg(k) else "Żurawit" if k in C.ORBS else "Pieczęć" if k==C.SEAL else C.SLOTS[dest] if dest>=0 else ("Żywność" if k in C.FOOD else ("Opatrunek" if k==17 else ("Zadanie" if dest==-3 else C.category_name(k))))
	txt(C.classification(k)+"  •  Poz. %d  •  "%info(k)[2]+kind,x+68,y+49,14,DIM)
	txt(C.gem_text(k,stats.charges[i] if i<stats.bag.size() else stats.orb_xp) if k in C.ORBS else "Nieznana cecha jaja" if C.sealed(stats.imprints,k) else C.detail(k,rank),x+13,y+79,13 if C.belt_egg(k) or k in C.lore_eggs else 14)
	txt("Źródło • "+(sources_for(k) if C.material(k) else info(k)[6]),x+13,y+101,13,DIM)
	txt("Sprzedaż  %d [coin]"%C.price(k) if C.price(k) else "Nie na sprzedaż",x+13,y+123,13,GOLD)
	if k in C.lore_eggs:
		txt("Wiedza zostaje po sprzedaży jaja",x+13,y+146,14,ACCENT)
	elif C.belt_egg(k):
		txt(echo_progress(k),x+13,y+146,14,ACCENT)
	if k==17 and stats.cd[3]>0: txt("Gotowy za %s s"%countdown(stats.cd[3]),x+13,y+146,15,WHITE)
	elif k==C.SEAL and stats.seal_quest==1: txt("Oddaj pieczęć Witoszowi",x+13,y+146,13,GOLD)
	elif k==C.SEAL and stats.orb_open: txt("Slot już otwarty",x+13,y+146,13,ACCENT)
	elif dest==-1: txt("Kliknij, aby użyć",x+13,y+146,13,ACCENT)
	if k in C.ORBS and i<stats.bag.size():
		txt("Wymaga Pieczęci Białego Kuriera" if not stats.orb_open else "Dwuklik • osadź Żurawit",x+13,y+146,14,ACCENT)
	if dest>=0 and i<stats.bag.size():
		txt("Względem • "+(C.title(stats.gear[dest],stats.ranks[stats.bag.size()+dest]) if stats.gear[dest] else "pustego miejsca"),x+13,y+146,14,ACCENT)
	for j in changes.size():
		txt(changes[j][0],x+13,y+169+j*21,14,Color("7be5b0") if changes[j][1] else Color("ff9283"))

	if flavor:
		ink.draw_multiline_string(ui,Vector2(x+13,y+169+21*changes.size()),"„"+info(k)[5]+"”",HORIZONTAL_ALIGNMENT_LEFT,429,14,-1,DIM)

func market_comparison(hovered,p):
	var k=hovered[0]
	var dest=info(k)[1]
	var diff=comparison(k,stats.ranks[hovered[2]] if mode=="sale" else 0,stats.charges[hovered[2]] if mode=="sale" else 0)
	var x=12 if p.x>640 else 820
	panel(x,181,445,68+21*diff.size(),A.PAPER)
	var worn=stats.orb if dest<0 else stats.gear[dest]
	txt("Slot zamknięty • wymaga pieczęci" if dest<0 and not stats.orb_open else "Założono • "+(C.title(worn,0 if dest<0 else stats.ranks[stats.bag.size()+dest]) if worn else "brak"),x+14,207,16,ACCENT)
	if not diff: txt("Bez zmian statystyk",x+14,231,14,DIM)
	for j in diff.size(): txt(diff[j][0],x+14,232+21*j,14,Color("80deb7") if diff[j][1] else Color("ff9880"))

func layout_notices():
	var playing=mode in ["hud","chat"]
	var bottom=511 if mode=="chat" or chat_time>0 else 624
	var visible_lines=messages.slice(0,TEXT_ROWS)+gains.slice(0,ITEM_ROWS)
	var count=visible_lines.size()
	var offset=bottom if playing else 7
	for index in notices.size():
		var j=count-1-index if playing and index<count else index
		var layer=notices[j]
		layer.visible=j<count
		if not layer.visible:
			if layer.has_meta("layout"): layer.remove_meta("layout")
			continue
		var line=visible_lines[j]
		var gain=line[4] if line.size()>4 else {}
		var width=308 if playing else 225
		# Only remeasure text when a notification enters or changes lanes.
		if line.size()==3 or not line[3] or line[3][0]!=width:
			var discovery=line[2]
			var text=line[0]+(" · "+source_name(discovery[1]) if discovery else "")
			var inset=40 if gain else 36 if discovery else 11
			var rows=PackedStringArray([""])
			for word in text.split(" ",false):
				var joined=(rows[-1]+" "+word).strip_edges()
				if word!=Currency.MARK and rows[-1] and ui.get_string_size(joined,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x>width-inset-(36 if discovery else 11):
					rows.append(word)
				else: rows[-1]=joined
			var box_height=maxi(38 if gain else 0,15+rows.size()*17)
			if line.size()==3: line.resize(4)
			line[3]=[width,box_height,rows,inset,discovery,gain]
		var height=line[3][1]
		if playing: offset-=height
		layer.position=Vector2(17 if playing else 1044,offset)
		offset+=-6 if playing else height+5
		layer.modulate.a=smoothstep(0.,.85,line[1])
		if line[1]>4.:
			var reveal=smoothstep(0.,.32,5.-line[1])
			layer.modulate.a*=reveal
			layer.position.y+=8.*(1.-reveal)
		if gain: layer.modulate.a*=smoothstep(0.,.16,gain.age)
		if not is_same(layer.get_meta("layout",[]),line[3]):
			layer.set_meta("layout",line[3])
			layer.queue_redraw()

func render_notice(j):
	var layer=notices[j]
	if not layer.visible: return
	var data=layer.get_meta("layout")
	ink=layer
	panel(0,0,data[0],data[1],A.VEIL)
	if data[5]: icon(data[5].k,Vector2(5,data[1]*.5-15),30)
	elif data[4]:
		icon(data[4][0],Vector2(5,data[1]*.5-13),26)
		source_icon(data[4][1],Vector2(data[0]-30,data[1]*.5-12))
	for i in data[2].size():
		txt(data[2][i],data[3],21+i*17,13,Color("98e8d0") if data[4] else ACCENT)
	ink=self

func material_card(m):
	panel(382,313,545,65)
	txt("Torba: %d   ·   Magazyn: %d"%[count_item(m),available(m)-count_item(m)],396,338,15,ACCENT)
	txt("Źródło: "+sources_for(m),396,362,14,WHITE,518)

const Barnaba=preload("res://scripts/barnaba.gd")
var wreck_stage=0
var wreck_line=0
var wreck_lines=[]
var wreck_reply

func interact_wreck():
	var site=Barnaba.near(stats,hero)
	if site or not stats.barnaba:
		root.send("barnaba",site,stats.barnaba)
		return
	open_barnaba()

func open_barnaba():
	wreck_stage=stats.barnaba
	wreck_line=0
	wreck_lines=Barnaba.dialogue(stats)
	show_page("barnaba")

func reply_barnaba():
	if wreck_stage==Barnaba.REPAIR and wreck_lines==Barnaba.FAREWELL and not wreck_line:
		root.repair_wings()
	wreck_line+=1
	if wreck_line<wreck_lines.size():
		wreck_reply.text=wreck_lines[wreck_line][1]
		return
	if wreck_lines.size()>1: root.send("barnaba",0,wreck_stage)
	show_page("hud")

func draw_barnaba():
	panel(266,377,748,232,A.VEIL)
	txt("Barnaba   ·   Upadły Kurier",296,418,21,Color("a7e6dc"),-1,true)
	var stage=Barnaba.stage_title(stats)
	txt(stage,657,417,15,DIM,284)
	draw_line(Vector2(296,434),Vector2(975,434),A.SAGE)
	draw_multiline_string(ui,Vector2(306,465),wreck_lines[wreck_line][0],HORIZONTAL_ALIGNMENT_LEFT,666,18)
