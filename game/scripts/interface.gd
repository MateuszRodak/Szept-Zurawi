extends Control
const R = preload("res://scripts/realm.gd")
const GOLD = Color("ecc37d")
const WHITE = Color("fff3dc")
const DIM = Color("a6c1bd")
const INK = Color("081622e8")
const RARE = [WHITE,WHITE,Color("79dc91"),Color("65baff"),Color("d999ff"),Color("ff993d")]
const ICON = preload("res://assets/crest.svg")
var serif = SystemFont.new()
var ui = SystemFont.new()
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
var toast = ""
var ttl = 0.
var field: LineEdit
var drag = -1
var selected = "Nela"
var config = ConfigFile.new()
var profiles = {}
var options = [0,0,1,1,1,1,1,1,2,2,1,0]
const SETTINGS = ["Rozdzielczość","Pełny ekran","VSync","Limit FPS","Cienie","Filtrowanie tekstur","Zasięg","Iskry","Muzyka","Efekty","Czułość","Ruch"]
const VALUES = [["1280 × 720","1920 × 1080","2560 × 1440","3840 × 2160"],["Nie","Tak"],["Nie","Tak"],["30","60","120"],["Wył.","Średnie","Dalekie"],["Liniowe","Anizotropowe"],["45 m","85 m","130 m"],["Wył.","Wł."],["0%","25%","50%","75%","100%"],["0%","25%","50%","75%","100%"],["0,5×","1×","1,5×"],["WASD","Strzałki"]]
var music = AudioStreamPlayer.new()
var root
var page = 0
var fade = 0.
var probe = false
var cursor = false

func _ready():
	size=Vector2(1280,720)
	mouse_filter=MOUSE_FILTER_IGNORE
	serif.font_names=["URW Palladio L","DejaVu Serif"]
	ui.font_names=["DejaVu Sans"]
	if not probe: config.load("user://display.cfg")
	profiles=config.get_value("game","profiles",{})
	selected=config.get_value("game","selected",selected)
	options=config.get_value("game","options",options)
	if not profiles.has(selected):
		profiles[selected]=Crypto.new().generate_random_bytes(24).hex_encode()
		if not probe: store()
	add_child(music)
	music.finished.connect(music.play)
	apply_options()
	show_page("home")

func store():
	if probe: return
	config.set_value("game","profiles",profiles)
	config.set_value("game","selected",selected)
	config.set_value("game","options",options)
	config.save("user://display.cfg")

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

func sound(key):
	if not options[9] or probe: return
	var player=AudioStreamPlayer.new()
	add_child(player)
	player.stream=load("res://sound/"+key+".wav")
	player.volume_db=linear_to_db(options[9]*.13)
	player.finished.connect(player.queue_free)
	player.play()

func notify(msg):
	toast=msg
	ttl=3.
	sound("reward" if "+" in msg else "bell")

func button(title,x,y,w,callable,primary=false,h=42):
	var btn=Button.new()
	btn.text=title
	btn.position=Vector2(x,y)
	btn.custom_minimum_size=Vector2(w,h)
	btn.focus_mode=FOCUS_NONE
	btn.add_theme_font_override("font",serif)
	btn.add_theme_font_size_override("font_size",21 if primary else 17)
	btn.add_theme_color_override("font_color",Color("1e2429") if primary else WHITE)
	btn.add_theme_color_override("font_hover_color",Color("15222a"))
	for key in ["normal","hover","pressed","disabled"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("f7d798") if key=="hover" else (Color("dcac60") if primary and key!="disabled" else Color("10252ed4"))
		style.set_border_width_all(1)
		style.border_color=GOLD if primary or key=="hover" else Color("99794994")
		style.corner_radius_top_left=9
		style.corner_radius_bottom_right=9
		btn.add_theme_stylebox_override(key,style)
	btn.pressed.connect(callable)
	btn.mouse_entered.connect(func():
		sound("bell")
		btn.create_tween().tween_property(btn,"position:x",x+5,.12))
	btn.mouse_exited.connect(func(): btn.create_tween().tween_property(btn,"position:x",float(x),.12))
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
	choose(title)

func choose(title):
	selected=title
	store()
	show_page("home")

func change_option(i):
	options[i]=(options[i]+1)%VALUES[i].size()
	apply_options()
	store()
	show_page("settings")

func play():
	if not online: return
	root.enter.rpc_id(1,profiles[selected],selected)
	show_page("connecting")

func show_page(next):
	for child in get_children():
		if child is Control:
			remove_child(child)
			child.queue_free()
	mode=next
	cursor=false
	drag=-1
	fade=.22
	if not probe: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if next=="hud" else Input.MOUSE_MODE_VISIBLE
	var track="trail" if active else "dusk"
	if not probe and (not music.stream or not music.stream.resource_path.ends_with(track+".wav")):
		music.stream=load("res://sound/"+track+".wav")
		music.play()
	match next:
		"home":
			button("G R A J",92,270,308,play,true,52).disabled=not online
			for i in 4:
				button(["Wybór postaci","Stwórz postać","Ustawienia","Autorzy"][i],92,336+49*i,308,show_page.bind(["select","create","settings","credits"][i]))
			button("Wyjdź z gry",92,549,308,get_tree().quit)
		"pause":
			for i in 5: button(["Wróć do gry","Postać","Ekwipunek","Dziennik zadań","Ustawienia"][i],480,190+i*52,320,show_page.bind(["hud","hero","bag","quests","settings"][i]),i==0)
			button("Wróć do menu głównego",480,450,320,root.logout)
			button("Wyjdź z gry",480,502,320,get_tree().quit)
		"select":
			var i=0
			for title in profiles:
				button(title,480,171+i*47,320,choose.bind(title),title==selected)
				i+=1
		"create":
			text_input(480,285,320,14,create_hero)
			field.placeholder_text="Imię kuriera"
			button("Utwórz",480,346,320,func(): create_hero(field.text),true)
		"settings":
			for i in SETTINGS.size():
				button(SETTINGS[i]+"  •  "+VALUES[i][options[i]],293+355*(i%2),190+59*(i/2),336,change_option.bind(i))
		"chat":
			text_input(20,605,355,120,func(s):
				if s.strip_edges()!="": root.chat.rpc_id(1,s)
				show_page("hud"))
		"talk":
			if npc in [1,2]:
				button("Kup",455,398,170,root.send.bind("talk",npc,1),true)
				if npc==2: button("Sprzedaj",640,398,170,root.send.bind("talk",npc,2))
			button("Do zobaczenia",480,475,320,show_page.bind("hud"))
		"offline":
			button("Połącz ponownie",480,320,320,func(): get_tree().call_deferred("reload_current_scene"))
			button("Wyjdź",480,380,320,get_tree().quit)
	if next in ["select","create","credits","settings","hero","bag","map","quests"]:
		button("Wróć",535,572,210,show_page.bind("hud") if active and next!="settings" else back)

func _process(dt):
	ttl-=dt
	fade=maxf(0,fade-dt)
	modulate.a=1.-fade*3.
	queue_redraw()

func panel(x,y,w,h,col=INK):
	var rect=Rect2(x,y,w,h)
	draw_rect(rect,col)
	draw_rect(rect,Color("be995aa0"),false,1)
	for p in [rect.position,rect.end]: diamond(p,3,GOLD)

func diamond(p,r,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func txt(s,x,y,n=16,c=WHITE,width=-1,fancy=false):
	draw_string(serif if fancy else ui,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,n,c)

func portrait(p,r,c):
	draw_circle(p,r+2,GOLD)
	draw_circle(p,r,Color("123646"))
	draw_colored_polygon(PackedVector2Array([p+Vector2(-.83,.34)*r,p+Vector2(-.54,-.54)*r,p+Vector2(.23,-.92)*r,p+Vector2(.63,-.43)*r,p+Vector2(.79,.37)*r,p+Vector2(0,.78)*r]),c)
	draw_circle(p+Vector2(0,.08*r),r*.48,Color("0c1423"))
	for side in [-1,1]: diamond(p+Vector2(.2*side,.06)*r,.095*r,GOLD)
	draw_arc(p,r*.66,.63,2.52,20,Color("e1723d"),r*.26,true)

func glyph(p,i,c):
	var a=Vector2.from_angle(-.8 if i%2 else -2.35)
	var b=a.orthogonal()
	match i%5:
		0,1:
			draw_line(p-a*13,p+a*14,c,4,true)
			draw_line(p-a*6-b*7,p-a*6+b*7,GOLD,3,true)
			diamond(p+a*11,4,c)
		2:
			for d in [-5,3]: draw_polyline(PackedVector2Array([p+Vector2(d-4,-10),p+Vector2(d+5,0),p+Vector2(d-4,10)]),c,3,true)
		3:
			draw_line(p-Vector2(0,11),p+Vector2(0,11),c,6)
			draw_line(p-Vector2(11,0),p+Vector2(11,0),c,6)
		4:
			draw_arc(p,11,0,5,20,c,3,true)
			diamond(p,5,GOLD)
	if i>=5: draw_arc(p,16,0,TAU,32,c,1,true)

func _draw():
	if not active:
		for i in 170:
			draw_rect(Rect2(i*5,0,5,720),Color(.014,.047,.085,clampf(1.17-i*.007,0,1)))
		if mode=="home":
			draw_texture_rect(ICON,Rect2(103,45,286,99),false)
			txt("Szept Żurawi",0,194,53,WHITE,492,true)
			txt("D O L I N A   M G I E Ł",0,229,14,GOLD,492)
			txt("Kurier   /   "+selected,0,635,16,WHITE,492)
			diamond(Vector2(50,682),5,Color("67e8b3") if online else GOLD)
			txt("Serwer lokalny  •  "+("online" if online else "łączenie…"),65,687,14,DIM)
			txt("v 0.3.0",350,687,14,GOLD)
	if active and not stats.is_empty(): hud()
	if mode not in ["home","hud","chat"]:
		draw_rect(Rect2(0,0,1280,720),Color(0,.02,.05,.52))
		panel(245,83,790,554,Color("071722f9"))
		draw_line(Vector2(340,155),Vector2(940,155),Color("997647"))
		txt({"pause":"Na rozstaju","create":"Nowa postać","select":"Wybór postaci","settings":"Ustawienia","credits":"Autorzy","hero":"Postać","bag":"Ekwipunek","map":"Dolina Mgieł","quests":"Dziennik zadań","talk":R.PEOPLE[maxi(0,npc)],"connecting":"W drodze…","offline":"Utracono połączenie"}.get(mode,""),245,136,30,GOLD,790,true)
		match mode:
			"credits":
				draw_texture_rect(ICON,Rect2(480,215,320,110),false)
				txt("Szept Żurawi  •  Mateusz i Codex",245,380,24,WHITE,790,true)
				txt("Godot Engine    /    Blender    /    muzyka i grafika autorska",245,430,16,DIM,790)
			"talk":
				portrait(Vector2(640,233),53,[Color("885f9c"),Color("c35c39"),Color("4197cf"),Color("677799"),Color("418860")][npc])
				draw_multiline_string(ui,Vector2(355,330),R.TEXT[npc],HORIZONTAL_ALIGNMENT_CENTER,570,18)
			"map": radar(Vector2(640,354),185,3.55)
			"quests":
				for i in 5:
					txt(R.QUEST[i],316,197+i*73,21,GOLD,-1,true)
					txt(R.HINT[i],316,224+i*73,16,DIM)
					txt(count(i),887,212+i*73)
			"hero","bag": inventory()
	if ttl>0:
		panel(360,80,560,40)
		txt(toast,360,107,15,GOLD,560)

func count(i):
	return str(stats.quests[i])+" / "+str(5 if i in [1,2] else 1)

func radar(p,r,zoom):
	draw_circle(p,r+2,GOLD)
	draw_circle(p,r,Color("112f32ed"))
	draw_arc(p,r-6,0,TAU,64,Color("7e9279"),1,true)
	for ring in [1,2,3]:
		draw_arc(p,r*ring*.24,0,TAU,48,Color("66847970"),1,true)
	for j in range(-48,49):
		var spot=p+Vector2(0,j)*zoom
		if spot.distance_to(p)<r-8: draw_circle(spot,3,Color("916f47"))
	for pos in R.POS: diamond(p+Vector2(pos.x,pos.z)*zoom,4,GOLD)
	for m in mobs:
		if m.hp>0: draw_circle(p+Vector2(m.p.x,m.p.z)*zoom,3,Color("ff7662"))
	diamond(p+Vector2(0,-41)*zoom,5,Color("ad88ff"))
	for side in [-1,1]:
		for z in [-9,0,9]:
			draw_rect(Rect2(p+Vector2(side*9,z)*zoom-Vector2(2,2)*zoom,Vector2(4,4)*zoom),Color("b66b4c"))
	var here=p+Vector2(hero.x,hero.z)*zoom
	var dir=Vector2.UP.rotated(-yaw)
	draw_line(here,here+dir*13,WHITE,3)
	diamond(here,5,Color("5af9df"))
	for direction in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
		var place=p+direction*(r-12)
		txt("W" if direction.x<0 else ("E" if direction.x>0 else "S"),place.x-5,place.y+5,12,GOLD)
	txt("N",p.x-6,p.y-r+18,14,GOLD)
	if r>100:
		txt("Północ • ruiny",278,220,15)
		for i in 5: txt(R.PEOPLE[i],275,308+i*28,13,GOLD)

func meter(x,y,w,h,amount,col,title):
	draw_rect(Rect2(x,y,w,h),Color("030d14"))
	draw_rect(Rect2(x,y,w*clampf(amount/100.,0,1),h),Color(col))
	draw_rect(Rect2(x,y,w,h),Color("cfb27599"),false,1)
	if title!="": txt(title,x,y+h-3,12,WHITE,w)

func hud():
	var s=stats
	panel(24,22,295,99)
	portrait(Vector2(71,70),37,Color("228f8b"))
	txt(s.title,120,47,19,GOLD,-1,true)
	txt("Poz. "+str(1+int(s.xp/100)),251,46,13)
	for i in 3:
		var v=[s.hp,s.mp,s.sp][i]
		meter(120,54+i*20,184,16,v,["b23e51","2e71ba","328863"][i],str(int(v))+" / 100")
	panel(25,129,111,29)
	diamond(Vector2(41,143),7,GOLD)
	txt(str(int(s.gold))+" zł",55,148,15,GOLD)
	radar(Vector2(1164,110),85,1.43)
	panel(1052,204,208,32)
	txt(tr("TOWN") if abs(hero.z)<14 else ("Północny trakt" if hero.z<0 else "Tarnina"),1052,226,16,GOLD,208,true)
	var line=0
	for i in 5:
		if s.quests[i]<(5 if i in [1,2] else 1) and line<2:
			panel(1006,254+line*62,254,55,Color("0c1a21cc"))
			txt(R.QUEST[i],1016,275+line*62,15,GOLD)
			txt(count(i),1212,275+line*62,13)
			txt(R.HINT[i],1016,296+line*62,13)
			line+=1
	if target>=0 and target<mobs.size():
		var m=mobs[target]
		panel(496,20,288,53)
		txt(R.NAMES[m.kind]+"  •  "+str(m.kind+1),496,42,16,GOLD,288)
		meter(512,49,256,16,100.*m.hp/m.max,"b53745",str(m.hp)+" / "+str(m.max))
	panel(17,523,327,111,Color("051420ac"))
	txt("LOKALNY    /    Enter",30,546,13,GOLD)
	for j in lines.size(): txt(lines[j],30,568+j*19,13,WHITE)
	if npc>=0:
		panel(488,542,304,36)
		txt("[ E ]   "+R.PEOPLE[npc],488,566,16,GOLD,304)
	for d in s.loot:
		if hero.distance_to(d[0])<3: txt("[ F ]   "+R.ITEMS[d[1]],420,524,18,WHITE,440)
	panel(345,634,590,77)
	for i in 10:
		var x=357+i*57
		panel(x,642,52,48,Color("17323e"))
		glyph(Vector2(x+26,664),i,[GOLD,Color("ff9170"),DIM,Color("72e398"),Color("74bffa")][i%5])
		txt(str((i+1)%10),x+4,687,12)
		if s.cd[i]>0:
			draw_rect(Rect2(x,642,52,48),Color("000000ab"))
			txt("%.1f"%s.cd[i],x,672,16,WHITE,52)
		if Rect2(x,642,52,48).has_point(get_local_mouse_position()) and mode=="hud":
			panel(x-54,594,176,35)
			txt(R.SKILLS[i]+" • "+str(R.COST[i])+(" WYT" if i<3 else " MP"),x-54,617,13,GOLD,176)
	meter(357,697,565,6,int(s.xp)%100,"c89749","")
	panel(940,681,132,29)
	txt("PD  "+str(int(s.xp)%100)+" / 100",949,701,13,GOLD)
	panel(976,638,290,38)
	txt("I  Torba   J  Zadania   M  Mapa   Alt  Kursor",976,662,13,WHITE,290)
	if s.flash>0:
		draw_rect(Rect2(7,7,1266,706),Color("81c9ffa8") if s.block else Color("be2c4388"),false,14)
	if s.dead>0: txt("Odrodzenie za "+str(ceili(s.dead)),390,374,29,WHITE,500,true)

func slot(i):
	return Vector2(525+(i%6)*72,178+(i/6)*72) if i<30 else Vector2(319+(i-30)*84,414)

func index_at(p):
	for i in 32:
		if Rect2(slot(i),Vector2(64,64)).has_point(p): return i
	return -1

func inventory():
	var all=stats.bag+stats.gear
	portrait(Vector2(395,263),70,Color("319696"))
	txt(stats.title,270,367,24,GOLD,250,true)
	txt("Poziom "+str(1+int(stats.xp/100)),270,391,16,WHITE,250)
	for i in 32:
		if mode=="hero" and i<30: continue
		var p=slot(i)
		var k=all[i]
		panel(p.x,p.y,64,64,Color("162b36"))
		if k:
			draw_rect(Rect2(p,Vector2(64,64)),RARE[k],false,2)
			glyph(p+Vector2(32,32),4 if k in [2,4] else k,RARE[k])
	txt("Broń        Pancerz",324,501,16,DIM)
	if mode=="hero":
		for i in 4: txt(["Zdrowie   "+str(stats.hp),"Premia do ataku   +"+str(R.VALUE[all[30]]),"Pancerz   +"+str(R.VALUE[all[31]]),"Doświadczenie   "+str(int(stats.xp))][i],550,250+52*i,20)
	else:
		txt("Przeciągnij przedmiot do slotu lub kliknij dwukrotnie",505,558,15,DIM)
	var p=get_local_mouse_position()
	var i=index_at(p)
	if drag>=0: glyph(p,all[drag],RARE[all[drag]])
	elif i>=0 and all[i]:
		var k=all[i]
		panel(p.x-112,p.y-78,260,68)
		txt(R.ITEMS[k]+" • "+["","Zwykły","Niezwykły","Rzadki","Epicki","Legendarny"][k],p.x-98,p.y-52,14,RARE[k])
		txt(("Pancerz" if k in [2,4] else "Atak")+"  +"+str(R.VALUE[k]),p.x-98,p.y-27,14)

func _input(e):
	if e is InputEventKey and e.keycode==KEY_ALT and mode=="hud":
		cursor=e.pressed
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if cursor else Input.MOUSE_MODE_CAPTURED
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and mode=="bag":
		var i=index_at(get_local_mouse_position())
		if e.pressed and i>=0:
			var k=(stats.bag+stats.gear)[i]
			if k and e.double_click:
				var dest=stats.bag.find(0) if i>=30 else (31 if k in [2,4] else 30)
				root.send("swap",i,dest)
			elif k: drag=i
		elif not e.pressed:
			if drag>=0 and i>=0: root.send("swap",drag,i)
			drag=-1
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			if mode=="offline": return
			if active: show_page("pause" if mode=="hud" else "hud")
			elif mode not in ["offline","connecting"]: back()
			get_viewport().set_input_as_handled()
			return
		if not active or mode in ["offline","chat"]: return
		var pages={KEY_I:"bag",KEY_J:"quests",KEY_C:"hero",KEY_M:"map",KEY_ENTER:"chat"}
		if pages.has(e.keycode):
			show_page("hud" if mode==pages[e.keycode] else pages[e.keycode])
			get_viewport().set_input_as_handled()
			return
		if mode!="hud": return
		match e.keycode:
			KEY_E:
				if npc>=0:
					root.send("talk",npc)
					show_page("talk")
			KEY_F: root.send("pickup")
			KEY_Q: root.send("skill",2)
			KEY_TAB: root.cycle()
		if e.keycode>=KEY_0 and e.keycode<=KEY_9: root.send("skill",(e.keycode-KEY_0+9)%10)
	if mode=="hud" and e is InputEventMouseButton and e.pressed and e.button_index==1:
		if cursor:
			for i in 10:
				if Rect2(357+i*57,642,52,48).has_point(get_local_mouse_position()): root.send("skill",i)
		elif Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: root.send("skill",0)
