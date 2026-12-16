extends Control
const C=preload("res://scripts/catalog.gd")
const PAGE=18
var hud
var query
var category
var sort_mode
var amount
var transfer_button
var all_button
var pages=[0,0]
var lists=[[],[]]
var selected=0
var side=0
var version=-1
var cells=[]
var arrows=[]
var quantities=[{},{}]

func btn(label,x,y,w,action,primary=false,h=34):
	var b=hud.button(label,x,y,w,action,primary,h)
	b.add_theme_font_size_override("font_size",16)
	return b

func dropdown(x,w,entries):
	var menu=OptionButton.new()
	menu.position=Vector2(x,171)
	menu.custom_minimum_size=Vector2(w,36)
	menu.add_theme_color_override("font_color",hud.GOLD)
	for entry in entries: menu.add_item(entry)
	menu.item_selected.connect(filter_changed)
	hud.add_child(menu)
	return menu

func open(owner):
	hud=owner
	mouse_filter=MOUSE_FILTER_IGNORE
	hud.add_child(self)
	query=LineEdit.new()
	query.position=Vector2(273,171)
	query.custom_minimum_size=Vector2(275,36)
	query.placeholder_text="Szukaj materiału…"
	query.clear_button_enabled=true
	query.text_changed.connect(filter_changed)
	hud.add_child(query)
	var groups=["Wszystkie kategorie"]
	for k in C.D.size():
		if C.material(k) and C.group(k) not in groups: groups.append(C.group(k))
	category=dropdown(562,232,groups)
	sort_mode=dropdown(808,198,["Nazwa  A–Z","Najwięcej sztuk","Rzadkość"])
	for column in 2:
		var x=273+column*375
		for i in PAGE:
			var b=btn("",x+60*(i%6),256+65*(i/6),55,pick.bind(column,i),false,59)
			b.expand_icon=true
			b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
			b.add_theme_constant_override("icon_max_width",40)
			var counter=Label.new()
			counter.position=Vector2(0,37)
			counter.size=Vector2(52,21)
			counter.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
			counter.add_theme_constant_override("outline_size",6)
			counter.add_theme_font_size_override("font_size",14)
			counter.mouse_filter=MOUSE_FILTER_IGNORE
			b.add_child(counter)
			cells.append([b,counter])
		for delta in [-1,1]:
			arrows.append(btn("‹" if delta<0 else "›",x+(0 if delta<0 else 313),453,41,turn.bind(column,delta),false,28))
	amount=LineEdit.new()
	amount.position=Vector2(563,503)
	amount.custom_minimum_size=Vector2(92,36)
	amount.max_length=16
	amount.text="1"
	amount.tooltip_text="Liczba sztuk do przeniesienia"
	amount.text_changed.connect(update_amount)
	hud.add_child(amount)
	btn("Wszystko",666,503,109,maximum)
	transfer_button=btn("Zdeponuj",789,503,210,submit,true)
	all_button=btn("Zdeponuj wszystkie materiały",276,566,334,deposit_all)
	all_button.tooltip_text="Przenieś materiały z całej torby, również spoza filtra."
	btn("Wróć do Iwa",803,566,196,hud.show_page.bind("talk"))
	refresh()

func filter_changed(_value):
	pages=[0,0]
	selected=0
	refresh()

func turn(column,delta):
	pages[column]+=delta
	selected=0
	refresh()

func pick(column,i):
	if pages[column]*PAGE+i>=lists[column].size(): return
	side=column
	selected=lists[side][pages[side]*PAGE+i]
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
			if hud.stats.bag[i] in [0,selected]: space+=C.stack(selected)-hud.stats.qty[i]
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
		amount.text="1"
		refresh()

func refresh():
	var s=hud.stats
	version=s.stock_seq
	quantities=[{},{}]
	for i in s.bag.size():
		var k=s.bag[i]
		if C.material(k): quantities[0][k]=quantities[0].get(k,0)+s.qty[i]
	for k in s.stock.size():
		if s.stock[k]>0: quantities[1][k]=s.stock[k]
	all_button.disabled=quantities[0].is_empty()
	for col in 2:
		var counts=quantities[col]
		var items=counts.keys().filter(func(k): return (not category.selected or C.group(k)==category.text) and (query.text.strip_edges().is_empty() or C.D[k][0].to_lower().contains(query.text.strip_edges().to_lower())))
		items.sort_custom(func(a,b):
			if sort_mode.selected==1 and counts[a]!=counts[b]: return counts[a]>counts[b]
			if sort_mode.selected==2 and C.D[a][3]!=C.D[b][3]: return C.D[a][3]>C.D[b][3]
			return C.D[a][0]<C.D[b][0])
		lists[col]=items
		pages[col]=mini(pages[col],maxi(0,(items.size()-1)/PAGE))
		arrows[col*2].disabled=pages[col]==0
		arrows[col*2+1].disabled=(pages[col]+1)*PAGE>=items.size()
		for i in PAGE:
			var cell=cells[col*PAGE+i]
			var b=cell[0]
			var index=pages[col]*PAGE+i
			b.visible=index<items.size()
			if not b.visible: continue
			var k=items[index]
			b.icon=load(C.file(k,"png"))
			b.tooltip_text=C.named(k,counts[k])+"  •  "+C.group(k)+"\nTorba %d   /   Magazyn %d"%[quantities[0].get(k,0),quantities[1].get(k,0)]
			b.get_theme_stylebox("normal").bg_color=Color("29655d") if selected==k and side==col else Color("142c3c")
			cell[1].text=str(counts[k]) if counts[k]>1 else ""
	if not quantities[side].has(selected): selected=0
	update_amount()
	hud.queue_redraw()

func paint():
	for col in 2:
		var x=273+375*col
		var items=lists[col]
		hud.txt("Magazyn" if col else "Torba podróżna",x,239,21,hud.GOLD,-1,true)
		var total=0
		for k in items: total+=quantities[col][k]
		hud.txt("%d szt."%total,x+202,239,15,hud.DIM,150)
		hud.panel(x-5,250,366,199,Color("07141c"))
		if not items: hud.txt("Brak materiałów",x,356,16,hud.DIM,355)
		hud.txt("%d / %d"%[pages[col]+1,maxi(1,ceili(items.size()/float(PAGE)))],x,473,15,hud.DIM,353)
	if selected:
		hud.icon(selected,Vector2(274,496),47)
		hud.txt(C.D[selected][0],330,518,16,hud.WHITE)
		hud.txt("Torba %d   •   Magazyn %d"%[quantities[0].get(selected,0),quantities[1].get(selected,0)],330,539,13,hud.DIM)
	else: hud.txt("Wybierz materiał",278,527,17,hud.DIM)
