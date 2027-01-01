extends Control
const C=preload("res://scripts/catalog.gd")
const COLS=6
const HEIGHT=226
const PITCH=56
const HEADER=23
const POOL=COLS*(2+HEIGHT/PITCH)
var hud
var query
var subgroup
var visible_rows=[[],[]]
var stack_counts=[0,0]
var selected_cell=-1
var sort_mode
var amount
var transfer_button
var all_button
var bars=[]
var clips=[]
var captions=[[],[]]
var offsets=[0,0]
var positions=[[],[]]
var selected_stack=0
var lists=[[],[]]
var selected=0
var side=0
var version=-1
var cells=[]
var wheels=[null,null]
var quantities=[{},{}]
var stacks_by_item={}

func btn(label,x,y,w,action,primary=false,h=34):
	var b=hud.button(label,x,y,w,action,primary,h)
	b.add_theme_font_size_override("font_size",16)
	return b

func dropdown(x,w,entries):
	var menu=OptionButton.new()
	menu.position=Vector2(x,149)
	menu.custom_minimum_size=Vector2(w,36)
	menu.add_theme_color_override("font_color",hud.ACCENT)
	for entry in entries: menu.add_item(entry)
	menu.item_selected.connect(filter_changed)
	hud.add_child(menu)
	return menu

func open(owner):
	hud=owner
	mouse_filter=MOUSE_FILTER_IGNORE
	hud.add_child(self)
	query=LineEdit.new()
	query.position=Vector2(273,149)
	query.custom_minimum_size=Vector2(275,36)
	query.placeholder_text="Szukaj przedmiotu…"
	query.clear_button_enabled=true
	query.text_changed.connect(filter_changed)
	hud.add_child(query)
	hud.category_tabs(Vector2(273,190),480,choose_category)
	var groups=["Wszystkie grupy"]
	for k in C.D.size():
		if C.material(k) and C.group(k) not in groups: groups.append(C.group(k))
	subgroup=dropdown(562,232,groups)
	sort_mode=dropdown(808,198,["Nazwa  A–Z","Najwięcej sztuk","Rzadkość"])
	for column in 2:
		var x=273+column*375
		var clip=Control.new()
		clip.position=Vector2(x,254)
		clip.size=Vector2(338,HEIGHT)
		clip.clip_contents=true
		hud.add_child(clip)
		clips.append(clip)
		var bar=hud.scrollbar(Vector2(x+341,254),HEIGHT)
		bar.max_value=HEIGHT
		bar.page=HEIGHT
		bar.step=1
		hud.add_child(bar)
		bars.append(bar)
		bar.value_changed.connect(scroll.bind(column))
		for i in POOL:
			var b=hud.button("",0,0,51,pick.bind(column,i),false,51,clip)
			b.draw.connect(draw_cell.bind(b,column,i))
			cells.append(b)
	amount=LineEdit.new()
	amount.position=Vector2(563,503)
	amount.custom_minimum_size=Vector2(92,36)
	amount.max_length=16
	amount.text="1"
	amount.tooltip_text="Liczba sztuk ze wszystkich stosów wybranego przedmiotu"
	amount.text_changed.connect(update_amount)
	hud.add_child(amount)
	btn("Wszystko",666,503,109,maximum)
	transfer_button=btn("Zdeponuj",789,503,210,submit,true)
	all_button=btn("Zdeponuj wszystkie materiały",276,566,334,deposit_all)
	all_button.tooltip_text="Przenieś materiały z całej torby, również spoza filtra."
	btn("Zamknij",803,566,196,hud.show_page.bind("hud"))
	refresh()

func draw_cell(b,column,i):
	if i>=visible_rows[column].size(): return
	var stack=visible_rows[column][i]
	hud.button_item(b,stack[0],stack[1])

func choose_category(group):
	hud.select_category(group)
	subgroup.select(0)
	filter_changed("")

func filter_changed(_value):
	for tween in wheels:
		if tween: tween.kill()
	for bar in bars: bar.set_value_no_signal(0)
	selected=0
	refresh()

func _input(e):
	if not is_instance_valid(hud) or hud.mode!="storage" or not e is InputEventMouseButton or not e.pressed: return
	if e.button_index not in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]: return
	for col in clips.size():
		if not clips[col].get_rect().has_point(hud.make_input_local(e).position): continue
		var bar=bars[col]
		var delta=PITCH*e.factor*(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		if wheels[col]: wheels[col].kill()
		wheels[col]=create_tween()
		wheels[col].tween_property(bar,"value",clampf(bar.value+delta,0,bar.max_value-bar.page),.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		get_viewport().set_input_as_handled()

func scroll(value,col):
	offsets[col]=int(value)
	render_column(col)

func pick(column,i):
	if i>=visible_rows[column].size(): return
	var k=visible_rows[column][i][0]
	if not C.material(k): return
	side=column
	selected_cell=i
	selected_stack=visible_rows[column][i][1]
	selected=k
	amount.text="1"
	refresh()

func maximum():
	if selected:
		amount.text=str(quantities[side][selected])
		update_amount()

func update_amount(_value=""):
	var q=amount.text.to_int()
	transfer_button.text="Odbierz" if side else "Zdeponuj"
	transfer_button.disabled=not selected or not amount.text.is_valid_int() or q<=0 or q>quantities[side].get(selected,0)
	transfer_button.tooltip_text=""
	if side and not transfer_button.disabled:
		var space=0
		for i in hud.stats.bag.size():
			if hud.stats.bag[i] in [0,selected]: space+=C.bag_stack(hud.stats,selected)-hud.stats.qty[i]
		if q>space:
			transfer_button.disabled=true
			transfer_button.tooltip_text="W torbie zmieści się %d szt."%space

func submit():
	if not transfer_button.disabled:
		hud.root.store_material.rpc_id(1,selected,amount.text.to_int()*(-1 if side else 1),version)

func deposit_all():
	hud.root.store_material.rpc_id(1,0,0,version)

func _process(_dt):
	if version!=hud.stats.stock_seq:
		selected=0
		amount.text="1"
		refresh()

# Keep stock as totals. Skip entire ranges outside the clip, including
# arbitrarily large reserves, and reuse the same pool of buttons.
func layout_stacks(column,items,counts,bag_stacks):
	var buckets={}
	for k in items:
		var group=C.group(k)
		if not buckets.has(group): buckets[group]=[]
		buckets[group].append(k)
	var y=0
	var first=offsets[column]
	var rows=[]
	var places=[]
	var labels=[]
	var total=0
	for group in buckets:
		if y+HEADER>first and y<first+HEIGHT: labels.append([group,y-first])
		y+=HEADER
		var slots=0
		for k in buckets[group]:
			var limit=C.stack(k)
			var count=1+(counts[k]-1)/limit if column else bag_stacks[k].size()
			var lo=maxi(0,maxi(0,first-y)/PITCH*COLS-slots)
			var hi=mini(count,ceili(float(first+HEIGHT-y)/PITCH)*COLS-slots)
			for j in range(lo,hi):
				var qty=mini(limit,counts[k]-j*limit) if column else bag_stacks[k][j]
				rows.append([k,qty])
				places.append(Vector2(1+(slots+j)%COLS*PITCH,y+(slots+j)/COLS*PITCH-first))
			slots+=count
			total+=count
		y+=((slots+COLS-1)/COLS)*PITCH
	stack_counts[column]=total
	if first>maxi(0,y-HEIGHT):
		offsets[column]=maxi(0,y-HEIGHT)
		return layout_stacks(column,items,counts,bag_stacks)
	visible_rows[column]=rows
	positions[column]=places
	if not bars: return
	var bar=bars[column]
	bar.set_block_signals(true)
	bar.max_value=maxi(HEIGHT,y)
	bar.value=first
	bar.visible=y>HEIGHT
	bar.set_block_signals(false)
	var pool=captions[column]
	while pool.size()<labels.size():
		var caption=Label.new()
		caption.add_theme_color_override("font_color",hud.ACCENT)
		caption.add_theme_font_size_override("font_size",14)
		clips[column].add_child(caption)
		pool.append(caption)
	for i in pool.size():
		pool[i].visible=i<labels.size()
		if pool[i].visible:
			pool[i].text=labels[i][0]
			pool[i].position=Vector2(3,labels[i][1])

func refresh():
	var s=hud.stats
	version=s.stock_seq
	quantities=[{},{}]
	stacks_by_item.clear()
	for i in s.bag.size():
		var k=s.bag[i]
		if not k: continue
		quantities[0][k]=quantities[0].get(k,0)+s.qty[i]
		if not stacks_by_item.has(k): stacks_by_item[k]=[]
		stacks_by_item[k].append(s.qty[i])
	for k in s.stock.size():
		if s.stock[k]>0: quantities[1][k]=s.stock[k]
	all_button.disabled=not quantities[0].keys().any(C.material)
	var search=query.text.strip_edges().to_lower()
	for col in 2:
		var counts=quantities[col]
		var items=[]
		for k in counts:
			if hud.category and C.category(k)!=hud.category: continue
			if subgroup.selected and (not C.material(k) or C.group(k)!=subgroup.text): continue
			if not search.is_empty() and not C.visible_title(s.imprints,k).to_lower().contains(search): continue
			items.append(k)
		items.sort_custom(func(a,b):
			if sort_mode.selected==1 and counts[a]!=counts[b]: return counts[a]>counts[b]
			if sort_mode.selected==2 and C.D[a][3]!=C.D[b][3]: return C.D[a][3]>C.D[b][3]
			return C.D[a][0]<C.D[b][0])
		lists[col]=items
		offsets[col]=int(bars[col].value)
		render_column(col)
	if selected not in quantities[side]: selected=0
	update_amount()
	hud.queue_redraw()

func render_column(col):
	layout_stacks(col,lists[col],quantities[col],stacks_by_item)
	for i in POOL:
		var b=cells[col*POOL+i]
		b.visible=i<visible_rows[col].size()
		if not b.visible: continue
		b.position=positions[col][i]
		var row=visible_rows[col][i]
		var k=row[0]
		b.disabled=not C.material(k)
		b.modulate=Color("92989c") if b.disabled else Color.WHITE
		b.tooltip_text=C.visible_title(hud.stats.imprints,k)+C.quantity(row[1])+"  •  "+C.category_name(k)
		b.tooltip_text+="\nTego przedmiotu nie można zdeponować." if b.disabled else "\nTorba %d   /   Magazyn %d"%[quantities[0].get(k,0),quantities[1].get(k,0)]
		b.theme_type_variation="AtlasPrimary" if selected==k and side==col and selected_cell==i else &""
		b.queue_redraw()

func paint():
	hud.txt("%d [coin]"%hud.stats.gold,617,590,16,hud.GOLD,178)
	hud.txt(C.CATEGORIES[hud.category][0],765,214,16,hud.ACCENT,232)
	for col in 2:
		var x=273+375*col
		var items=lists[col]
		hud.txt("Magazyn" if col else "Torba podróżna",x,246,18,hud.ACCENT,-1,true)
		var total=0
		for k in items: total+=quantities[col][k]
		hud.txt("%d szt."%total,x+202,246,15,hud.DIM,150)
		hud.panel(x-5,250,366,235,hud.A.PAPER)
		if not items: hud.txt("Brak przedmiotów",x,356,16,hud.DIM,355)
	if selected:
		hud.icon(selected,Vector2(274,496),47,selected_stack)
		hud.txt(C.D[selected][0],330,518,14,hud.WHITE)
		hud.txt("Torba %d   •   Magazyn %d"%[quantities[0].get(selected,0),quantities[1].get(selected,0)],330,539,13,hud.DIM)
	else: hud.txt("Wybierz materiał",278,527,17,hud.DIM)
