extends Control
const C=preload("res://scripts/catalog.gd")
const PAGE=18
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
	menu.position=Vector2(x,149)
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
		for i in PAGE:
			var b=btn("",x+60*(i%6),256+65*(i/6),55,pick.bind(column,i),false,59)
			b.draw.connect(draw_cell.bind(b,column,i))
			cells.append(b)
		for delta in [-1,1]:
			arrows.append(btn("‹" if delta<0 else "›",x+(0 if delta<0 else 313),453,41,turn.bind(column,delta),false,28))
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
	pages=[0,0]
	selected=0
	refresh()

func turn(column,delta):
	pages[column]+=delta
	selected=0
	refresh()

func pick(column,i):
	if i>=visible_rows[column].size(): return
	var k=visible_rows[column][i][0]
	if not C.material(k): return
	side=column
	selected_cell=i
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
		selected=0
		amount.text="1"
		refresh()

# Stock is persisted as totals. Only create rows for the visible page.
# The bag retains its actual, possibly split stacks.
func layout_stacks(column,items,counts,bag_stacks):
	var total=0
	var rows=[]
	var first=pages[column]*PAGE
	for k in items:
		var limit=C.stack(k)
		var count=1+(counts[k]-1)/limit if column else bag_stacks[k].size()
		for j in range(maxi(0,first-total),mini(count,first+PAGE-total)):
			var amount=mini(limit,counts[k]-j*limit) if column else bag_stacks[k][j]
			rows.append([k,amount])
		total+=count
	stack_counts[column]=total
	if pages[column]>0 and first>=total:
		pages[column]=maxi(0,(total-1)/PAGE)
		return layout_stacks(column,items,counts,bag_stacks)
	visible_rows[column]=rows

func refresh():
	var s=hud.stats
	version=s.stock_seq
	quantities=[{},{}]
	var bag_stacks={}
	for i in s.bag.size():
		var k=s.bag[i]
		if not k: continue
		quantities[0][k]=quantities[0].get(k,0)+s.qty[i]
		if not bag_stacks.has(k): bag_stacks[k]=[]
		bag_stacks[k].append(s.qty[i])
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
		layout_stacks(col,items,counts,bag_stacks)
		arrows[col*2].disabled=pages[col]==0
		arrows[col*2+1].disabled=(pages[col]+1)*PAGE>=stack_counts[col]
		for i in PAGE:
			var b=cells[col*PAGE+i]
			b.visible=i<visible_rows[col].size()
			if not b.visible: continue
			var row=visible_rows[col][i]
			var k=row[0]
			b.disabled=not C.material(k)
			b.modulate=Color("92989c") if b.disabled else Color.WHITE
			b.tooltip_text=C.visible_title(s.imprints,k)+C.quantity(row[1])+"  •  "+C.category_name(k)
			b.tooltip_text+="\nTego przedmiotu nie można zdeponować." if b.disabled else "\nTorba %d   /   Magazyn %d"%[quantities[0].get(k,0),quantities[1].get(k,0)]
			b.get_theme_stylebox("normal").bg_color=Color("29655d") if selected==k and side==col and selected_cell==i else Color("142c3c")
			b.queue_redraw()
	if selected_cell<0 or selected_cell>=visible_rows[side].size() or visible_rows[side][selected_cell][0]!=selected: selected=0
	update_amount()
	hud.queue_redraw()

func paint():
	hud.txt(C.CATEGORIES[hud.category][0],765,214,16,hud.GOLD,232)
	for col in 2:
		var x=273+375*col
		var items=lists[col]
		hud.txt("Magazyn" if col else "Torba podróżna",x,246,18,hud.GOLD,-1,true)
		var total=0
		for k in items: total+=quantities[col][k]
		hud.txt("%d szt."%total,x+202,246,15,hud.DIM,150)
		hud.panel(x-5,250,366,199,Color("07141c"))
		if not items: hud.txt("Brak przedmiotów",x,356,16,hud.DIM,355)
		hud.txt("%d / %d"%[pages[col]+1,maxi(1,(stack_counts[col]+PAGE-1)/PAGE)],x,473,15,hud.DIM,353)
	if selected:
		hud.icon(selected,Vector2(274,496),47,visible_rows[side][selected_cell][1])
		hud.txt(C.D[selected][0],330,518,14,hud.WHITE)
		hud.txt("Torba %d   •   Magazyn %d"%[quantities[0].get(selected,0),quantities[1].get(selected,0)],330,539,13,hud.DIM)
	else: hud.txt("Wybierz materiał",278,527,17,hud.DIM)
