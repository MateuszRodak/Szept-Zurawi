extends Control
const A=preload("res://scripts/atlas_style.gd")
const Stats=preload("res://scripts/hero_stats.gd")
const C=Stats.C
const Currency=preload("res://scripts/currency.gd")
const LANDSCAPE=preload("res://assets/atlas/valley.svg")
const QUILL=A.QUILL
var hud
var scroll
var columns=[]
var groups={}
var fields={}
var equipment=[]
var paths=[]
var tooltip
var hint
var header=[]
var progress
var capacity
var money
var textures={}
var snapshot=[]
var outfit=[]

func place(node,x,y,w,h):
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	return node

func _draw():
	draw_style_box(A.paper(A.PAPER,12,16),Rect2(Vector2.ZERO,size))
	draw_style_box(A.paper(A.IVORY,8),Rect2(455,99,591,495))
	draw_texture_rect(QUILL,Rect2(21,15,68,68),false)
	draw_texture_rect(LANDSCAPE,Rect2(94,103,267,338),false,A.EARTH)
	draw_line(Vector2(24,93),Vector2(size.x-24,93),A.SAGE)
	draw_line(Vector2(36,509),Vector2(420,509),A.SAGE)
	# Uniformly seeded fine paper fibres. Only redrawn with the static sheet.
	var rng=RandomNumberGenerator.new()
	rng.seed=177
	for i in 5500:
		var p=Vector2(rng.randf_range(8,size.x-8),rng.randf_range(5,size.y-5))
		draw_line(p,p+Vector2(rng.randf_range(.4,2.),.25),Color(A.EARTH,.07),1.)

func open(owner):
	hud=owner
	hud.add_child(self)
	place(self,111,37,1058,606)
	var name_label=place(A.label(self,hud.stats.title,A.TITLE,31),102,7,347,49)
	name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	header.append(place(A.label(self,"",A.TEXT,16,A.FOREST),104,53,342,26))
	header.append(place(A.label(self,"",A.TITLE,19,A.FOREST),477,11,245,30))
	var xp=place(A.label(self,"",A.FIGURES,15),715,13,244,28)
	xp.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	header.append(xp)
	progress=ProgressBar.new()
	progress.show_percentage=false
	add_child(progress)
	place(progress,478,46,481,8)
	header.append(place(A.label(self,"",A.TEXT,14),478,58,493,23))
	var close=place(A.button(self,"×",hud.show_page.bind("hud")),984,25,42,42)
	close.add_theme_font_size_override("font_size",24)
	close.set_meta("hint","Zamknij kartę postaci  ·  C")
	hud.equipment_tabs(self,103,103,121)
	hud.studio(position.x+104,position.y+142,248,289)
	hud.fitting.hide()
	hud.mannequin.goal[15]=hud.stats.get("look",0)
	hud.mannequin.goal[14]=PackedByteArray(hud.stats.gear)
	var left=slot_column(26)
	var right=slot_column(375)
	for i in hud.stats.gear.size():
		var parent=left if i in [3,1,4,6,5,0] else right
		add_slot(parent,i)
	for id in [3,1,4,6,5,0]:
		if id<equipment.size(): left.move_child(equipment[id],-1)
	right.move_child(equipment[C.Equipment.WINGS],1)
	var extras=A.scroll(self,Rect2(28,449,197,54))
	extras.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	extras.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	var line=HBoxContainer.new()
	line.add_theme_constant_override("separation",10)
	extras.add_child(line)
	for j in 1+hud.stats.eggs.size(): add_slot(line,equipment.size())
	money=place(A.label(self,"",A.FIGURES,16,A.FOREST),230,448,164,25)
	var coin=TextureRect.new()
	coin.texture=Currency.ICON
	coin.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	add_child(coin)
	place(coin,399,451,19,19)
	capacity=place(A.label(self,"",A.TEXT,15),230,473,190,25)
	for node in [money,capacity]: node.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var path_box=place(HBoxContainer.new(),27,546,398,41)
	add_child(path_box)
	path_box.add_theme_constant_override("separation",10)
	for id in range(1,Stats.Realm.PATHS.size()):
		var btn=A.button(path_box,Stats.Realm.PATHS[id],hud.root.send.bind("pathway",id))
		btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		btn.set_meta("hint",["","Puklerz zużywa mniej wytrzymałości przy bloku i opóźnia kolejny cios przeciwnika.","Dłuższy unik za 16 WYT."][id])
		paths.append(btn)
	header.append(place(A.label(self,"",A.TEXT,14),28,514,399,26))
	scroll=A.scroll(self,Rect2(474,114,562,464))
	var banks=HBoxContainer.new()
	banks.add_theme_constant_override("separation",26)
	banks.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(banks)
	for i in 2:
		var column=VBoxContainer.new()
		column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation",13)
		banks.add_child(column)
		columns.append(column)
	tooltip=PanelContainer.new()
	tooltip.mouse_filter=MOUSE_FILTER_IGNORE
	tooltip.z_index=60
	tooltip.add_theme_stylebox_override("panel",A.tooltip())
	hud.add_child(tooltip)
	hint=RichTextLabel.new()
	hint.fit_content=true
	hint.scroll_active=false
	hint.mouse_filter=MOUSE_FILTER_IGNORE
	hint.add_theme_font_override("normal_font",A.TEXT)
	hint.add_theme_font_size_override("normal_font_size",15)
	hint.add_theme_color_override("default_color",A.INK)
	tooltip.add_child(hint)
	hint.custom_minimum_size.x=293
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	tooltip.hide()
	update_view(hud.stats)

func slot_column(x):
	var pane=A.scroll(self,Rect2(x,108,63,333))
	var column=VBoxContainer.new()
	column.add_theme_constant_override("separation",5)
	pane.add_child(column)
	return column

func add_slot(parent,i):
	var btn=Button.new()
	btn.custom_minimum_size=Vector2(50,43 if parent is VBoxContainer else 50)
	btn.focus_mode=FOCUS_NONE
	btn.expand_icon=true
	btn.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	for state in ["normal","hover","pressed"]:
		var box=A.paper(A.IVORY if state=="normal" else A.SAGE,12)
		box.set_content_margin_all(4)
		btn.add_theme_stylebox_override(state,box)
	btn.gui_input.connect(gear_input.bind(i))
	parent.add_child(btn)
	var rank=A.label(btn,"",A.FIGURES,13)
	rank.position=Vector2(25,btn.custom_minimum_size.y-22)
	rank.add_theme_color_override("font_outline_color",A.IVORY)
	rank.add_theme_constant_override("outline_size",4)
	equipment.append(btn)

func gear_input(event,i):
	if hud.spirit: return
	if event is InputEventMouseButton and event.pressed and event.double_click and event.button_index==MOUSE_BUTTON_LEFT:
		var free=hud.stats.bag.find(0)
		if not equipment[i].get_meta("occupied",false): return
		if free<0: hud.notify("Brak miejsca w torbie")
		else: hud.root.send("swap",hud.stats.bag.size()+i,free)

func dress(s):
	var all=s.gear+[s.orb]+s.eggs
	var spirits=C.Equipment.active(s)
	for i in all.size():
		var b=equipment[i]
		b.visible=not hud.spirit or i<s.gear.size()
		if not b.visible: continue
		var binding=spirits.get(i)
		if hud.spirit:
			b.icon=load(binding.item.icon) if binding else hud.ghost_icon(i)
			b.self_modulate=Color.WHITE if binding else Color(hud.SPIRIT_TINT,.5)
			b.get_child(0).text=""
			b.set_meta("occupied",false)
			b.set_meta("hint",hud.spirit_hint(i))
			continue
		var item=all[i]
		var slot=s.bag.size()+i
		var rank=s.ranks[slot] if i<s.gear.size() else 0
		var locked=hud.shield_locked(slot) or hud.egg_locked(slot) or (i==s.gear.size() and not s.orb_open)
		if item and item not in textures: textures[item]=load(C.file(item,"png"))
		b.icon=textures[item] if item else hud.LOCKED if locked else hud.ghost_icon(i)
		b.self_modulate=Color.WHITE if item else Color(.82,.85,.77,.49)
		b.get_child(0).text="+%d"%rank if rank else ""
		b.set_meta("occupied",item>0)
		var text=C.SLOTS[i] if i<s.gear.size() else "Żurawit" if i==s.gear.size() else "Kieszeń na jajo"
		if item:
			text+="  •  "+C.visible_title(s.imprints,item,rank)+"\n"+C.classification(item)+"  •  Poz. %d\n"%C.D[item][2]
			if item in C.ORBS: text+=C.gem_text(item,s.orb_xp)
			elif C.belt_egg(item): text+=hud.echo_progress(item) if C.sealed(s.imprints,item) else C.detail(item,rank)+"\n"+hud.echo_progress(item)
			elif item in C.WEAPONS: text+=C.WEAPONS[item][5]+"  •  "+C.span(item,0,s.quality[slot])+" obrażeń\n"+C.detail(item,rank)
			else: text+=C.detail(item,rank)
			if item==C.COURIER: text+="\n„"+C.D[item][5]+"”"
			text+="\nŹródło • "+C.D[item][6]+"\nSprzedaż • %d [coin]\nDwuklik przenosi do torby."%C.price(item)
		elif locked:
			text+="\n"+("Broń dwuręczna zajmuje obie ręce." if hud.shield_locked(slot) else "Załóż pas z wolną kieszenią." if hud.egg_locked(slot) else "Pieczęć Białego Kuriera • Bałwan Śnieżny")
		if item and binding: text+="\nPołączono z  ·  "+binding.item.title
		b.set_meta("hint",text)

func update_view(s):
	var start=C.threshold(s.level)
	var end=C.threshold(s.level+1)
	progress.max_value=end-start
	progress.value=s.xp-start
	header[0].text=Stats.Realm.PATHS[s.pathway]
	header[1].text="Poziom %d / %d"%[s.level,s.completed.size()]
	header[2].text="%d / %d PD"%[s.xp-start,end-start] if s.xp<=end else "%d PD  ·  pełny pasek"%s.xp
	header[3].text="Łącznie %d PD   ·   "%s.xp+("Ukończ kolejną krainę" if s.level>=s.completed.size() else "Do awansu brakuje %d PD"%(end-s.xp))
	var can_change=s.level>=2 and on_square()
	header[4].text="Wybierz specjalizację" if can_change else "Zmiana specjalizacji na placu od poziomu 2"
	for i in paths.size():
		paths[i].disabled=not can_change or s.pathway==i+1
	money.text=str(s.gold)
	capacity.text="Torba   %d / %d"%[s.bag.size()-s.bag.count(0),s.bag.size()]
	var worn=[s.gear,s.ranks,s.quality,s.orb,s.orb_open,s.orb_xp,s.eggs,s.imprints,s.bestiary,hud.spirit]
	for binding in C.Equipment.SOURCES: worn.append(ceili(C.Equipment.remaining(binding,s)))
	if outfit!=worn:
		outfit=worn.duplicate(true)
		dress(s)
	var current={}
	for section in Stats.sections(s):
		var title=section[1]
		if not section[2]: continue
		if not groups.has(title):
			var box=VBoxContainer.new()
			columns[section[0]].add_child(box)
			box.add_theme_constant_override("separation",2)
			A.heading(box,title)
			groups[title]=box
		var box=groups[title]
		box.show()
		current[title]=true
		for row in section[2]:
			var key=title+"/"+row[1]
			if not fields.has(key): fields[key]=A.stat_line(box,row[0],row[1])
			var pair=fields[key]
			pair[0].show()
			pair[1].text=row[2]
			pair[0].set_meta("hint",row[1]+"    "+row[2]+"\n"+row[3])
			current[key]=true
	for key in groups:
		if not current.has(key): groups[key].hide()
	for key in fields:
		if not current.has(key): fields[key][0].hide()

func on_square():
	return hud.stats.safe and absf(hud.hero.x)<5 and absf(hud.hero.z)<10

func _process(_dt):
	var s=hud.stats
	var effects=Stats.Effects.rows_for(s)
	for lane in effects:
		for effect in lane: effect.time=ceili(effect.time)
	var state=[s.level,s.xp,s.completed.size(),s.pathway,on_square(),s.gear,s.ranks,s.quality,
		s.orb,s.orb_open,s.orb_xp,s.eggs,s.imprints,s.passive,s.hp,roundi(s.sp),
		roundi(s.satiety),C.regen(s.satiety),s.gold,s.bag,s.armor,s.crit,s.movement_bonus,
		s.maxhp,s.power,s.sprint_cost,s.reduction,effects]
	if snapshot!=state:
		snapshot=state.duplicate(true)
		update_view(s)
	var node=get_viewport().gui_get_hovered_control()
	var text=node.get_meta("hint","") if node and is_ancestor_of(node) else ""
	tooltip.visible=not text.is_empty()
	if tooltip.visible:
		if hint.get_meta("last","")!=text:
			hint.set_meta("last",text)
			hint.clear()
			var pieces=text.split(Currency.MARK)
			for i in pieces.size():
				if i: hint.add_image(Currency.ICON,16,16)
				hint.add_text(pieces[i])
			tooltip.reset_size()
		tooltip.position=hud.card_position(hud.get_local_mouse_position(),tooltip.size.x,tooltip.size.y)
