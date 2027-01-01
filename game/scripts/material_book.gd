extends RefCounted

const T=preload("res://scripts/resources.gd")
const C=T.GOODS
const ACCENT=Color("65e4d8")
const GROUPS={
	"Zbieralnictwo":63,"Skórowanie":64,"Łup z przeciwników":1,
	"Rzemiosło":53,"Handel":12,"Nagrody":37
}
var item=0
var entries=[]
var tree={}
var snapshot=[]
var sources={}
var folded={}
var tiles={}
var headers={}
var watch_page=0
var actions=[]
var track_button
var card
var counts=[]
var sites=T.sites()

func subgroup(k):
	if k in C.WOODS: return "Drewno"
	if k in C.FISHES: return "Ryby"
	if k in [C.FUR,C.THICK_FUR]: return "Futra"
	if k in [C.HIDE,C.SUPPLE_HIDE]: return "Skóry"
	if k in [40,42,43]: return "Rudy"
	if k==41: return "Minerały"
	if k in [38,46]: return "Zioła"
	if k in [47,48]: return "Runo leśne"
	if k in C.GATHER_TIERS: return "Pozostałe surowce"
	if k in [51,52,53]: return "Półprodukty"
	if T.MILL.any(func(plan): return plan[0]==k): return "Materiały przetworzone"
	if C.DROPS.any(func(drop): return drop.has(k)): return "Materiały z przeciwników"
	return "Pozostałe materiały"

# Only receipts from this character. Surveys, a profession or a possible
# drop are never evidence of a particular source.
func confirmed(k,history):
	var keys={}
	for raw in history.get(str(k),[]):
		var key=raw
		if key in ["bench","foundry"]:
			var matches=[]
			for n in T.REMELT+1:
				if T.recipe(n)[0]==k and station(n)==key: matches.append(n)
			if matches.size()!=1: continue
			key="recipe:"+str(matches[0])
		if key in ["cache","meadow"]:
			if k=={"cache":56,"meadow":38}[key]: keys[key]=true
			continue
		var token=key.get_slice(":",1)
		if not token.is_valid_int(): continue
		var i=int(token)
		if i<0: continue
		match key.get_slice(":",0):
			"site":
				if i>=sites.size() or k not in T.outputs(sites[i]): continue
			"skin":
				if i not in C.SKIN or k not in T.outputs([C.SKIN[i]]): continue
			"enemy":
				if i>=C.Book.VARIANTS.size(): continue
			"recipe":
				if i>T.REMELT or T.recipe(i)[0]!=k: continue
			"shop":
				if i not in C.SHOP: continue
			_: continue
		keys[key]=true
	return keys

func station(n):
	if n==T.REMELT: return "foundry"
	if n>=T.MILL.size() and n<T.MILL.size()+T.KITCHEN.size(): return "hearth"
	return "bench"

func source_groups(h,k):
	var groups={}
	for key in confirmed(k,h.stats.materials):
		var i=int(key.get_slice(":",1))
		var group=""
		var label=""
		match key.get_slice(":",0):
			"site":
				group="Zbieralnictwo"
				var site=sites[i]
				var rule=T.gather_rule(site)
				var job=T.TYPES[site[0]][0]
				var place=rule.get("name",["Złoże","Drzewo","Runo leśne","Szczątki","Łowisko"][job])
				label=place+"  ·  "+profession(job,rule.rank)
			"meadow":
				group="Zbieralnictwo"
				label="Łąka  ·  "+profession(2,1)
			"skin":
				group="Skórowanie"
				label=C.Book.NAMES[i]+"  ·  poz. "+str(T.gather_rule([C.SKIN[i]]).rank)
			"enemy":
				group="Łup z przeciwników"
				label=C.Book.title(i)
			"recipe":
				group="Rzemiosło"
				var plan=T.recipe(i)
				var bench={"foundry":"Huta goblinów","bench":"Stół Ruty","hearth":"Palenisko"}[station(i)]
				label=bench+"  ·  "+profession(plan[4],plan[5])
				var inputs=[]
				for part in plan[1]:
					if not h.stats.materials.has(str(part)):
						inputs.clear()
						break
					inputs.append(C.D[part][0])
				if inputs: label+="\n"+" + ".join(inputs)
			"shop":
				group="Handel"
				label=h.R.resident_name(i)
			"cache":
				group="Nagrody"
				label="Skrzynia ostatniego transportu"
		if not groups.has(group): groups[group]=[]
		if label not in groups[group]: groups[group].append(label)
	return groups

func profession(job,rank):
	return T.JOBS[job]+" poz. "+str(rank)

func symbol(h,rect):
	var p=rect.get_center()
	var w=rect.size.x*.43
	for side in [-1,1]:
		var edge=p+Vector2(side*w,0)
		var points=PackedVector2Array([p+Vector2(0,-w*.58),edge+Vector2(0,-w*.85),edge+Vector2(0,w*.55),p+Vector2(0,w*.8)])
		h.draw_colored_polygon(points,Color("236064"))
		points.append(points[0])
		h.draw_polyline(points,h.GOLD,1.7,true)
		for j in 3:
			var a=p+Vector2(side*w*.24,w*(-.31+j*.25))
			h.draw_line(a,a+Vector2(side*w*.52,-w*.14),Color("cde6ce"),1.2,true)
	h.draw_line(p+Vector2(0,-w*.52),p+Vector2(0,w*.87),ACCENT,2,true)

func build_tree(history):
	tree.clear()
	entries.clear()
	for key in history:
		var k=int(key)
		if C.material(k): entries.append(k)
	entries.sort_custom(func(a,b):
		if C.category(a)!=C.category(b): return C.category(a)==C.Category.GATHERING
		if subgroup(a)!=subgroup(b): return subgroup(a).naturalnocasecmp_to(subgroup(b))<0
		return a<b)
	for k in entries:
		var group=C.category(k)
		if not tree.has(group): tree[group]={}
		var branch=subgroup(k)
		if not tree[group].has(branch): tree[group][branch]=[]
		tree[group][branch].append(k)
	if item not in entries: item=entries.front() if entries else 0

func open(h):
	snapshot=[h.stats.materials,h.stats.wanted].duplicate(true)
	build_tree(h.stats.materials)
	tiles.clear()
	headers.clear()
	sources.clear()
	track_button=null
	if not item: return
	var left=h.book_leaf("materials",Rect2(168,162,389,439))
	for group in tree:
		var category=C.CATEGORIES[group]
		if not heading(h,left,category[0],category[1]): continue
		for branch in tree[group]:
			if not heading(h,left,branch): continue
			var grid=GridContainer.new()
			grid.columns=6
			grid.add_theme_constant_override("h_separation",5)
			grid.add_theme_constant_override("v_separation",5)
			left.add_child(grid)
			for k in tree[group][branch]:
				var b=h.book_button(grid,"",choose.bind(h,k),k==item,56)
				b.custom_minimum_size.x=56
				b.tooltip_text=C.D[k][0]
				b.draw.connect(draw_tile.bind(h,b,k))
				tiles[k]=b
	var right=h.book_leaf("material:"+str(item),Rect2(615,163,494,376))
	card=Control.new()
	card.custom_minimum_size.y=112
	card.draw.connect(draw_card.bind(h,card))
	right.add_child(card)
	sources=source_groups(h,item)
	for group in GROUPS:
		if group not in sources: continue
		if heading(h,right,group,GROUPS[group],true):
			for label in sources[group]:
				h.book_label(right,"    •   "+label.replace("\n","\n         "),15)
	track_button=h.button("",717,555,288,toggle.bind(h),true,41)
	track_button.add_theme_font_size_override("font_size",17)
	track_button.text="Zakończ śledzenie" if item in h.stats.wanted else "Śledź materiał"

func heading(h,parent,title,picture=0,source=false):
	var key=("source:" if source else "group:")+title
	var caption=("▸  " if folded.has(key) else "▾  ")+title
	var b=h.book_button(parent,caption,fold.bind(h,key),false,37 if picture else 29,17 if picture else 15)
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	for state in ["normal","hover","pressed"]:
		b.get_theme_stylebox(state).content_margin_left=8 if picture else 17
	if picture:
		b.icon=load(C.file(picture,"png"))
		b.add_theme_color_override("font_color",h.GOLD)
	else:
		var style=b.get_theme_stylebox("normal")
		style.bg_color=Color("193940")
		style.set_border_width_all(0)
	headers[key]=b
	return not folded.has(key)

func fold(h,key):
	if folded.has(key): folded.erase(key)
	else: folded[key]=true
	h.show_page("materials")

func choose(h,k):
	item=k
	h.show_page("materials")

func toggle(h):
	if item: h.root.send("material",item,int(item not in h.stats.wanted))

func sync(h):
	if snapshot!=[h.stats.materials,h.stats.wanted]:
		h.show_page("materials")
	elif item:
		var current=[C.exact_supply(h.stats,item,true),h.stats.stock[item] if item<h.stats.stock.size() else -1]
		if counts!=current:
			counts=current
			card.queue_redraw()

func draw_tile(h,b,k):
	var p=((b.size-Vector2.ONE*48)*.5).round()
	h.draw_item(b,k,p,48,-1)
	if k in h.stats.wanted:
		var flag=PackedVector2Array([Vector2(36,34),Vector2(48,34),Vector2(48,52),Vector2(42,47),Vector2(36,52)])
		b.draw_colored_polygon(flag,ACCENT)
		flag.append(flag[0])
		b.draw_polyline(flag,Color("08262b"),1.5,true)

func draw_card(h,card):
	h.ink=card
	h.icon(item,Vector2(2,5),96)
	h.txt(C.D[item][0],117,25,21,h.GOLD,-1,true)
	card.draw_multiline_string(h.ui,Vector2(117,51),C.D[item][5],HORIZONTAL_ALIGNMENT_LEFT,card.size.x-123,14,2,h.WHITE)
	var quantity="W torbie   ×%d"%C.exact_supply(h.stats,item,true)
	if item<h.stats.stock.size(): quantity+="      W magazynie   ×%d"%h.stats.stock[item]
	h.txt(quantity,117,95,16,ACCENT)
	h.ink=h

func hud_list(h,tracked):
	actions.clear()
	var list=h.stats.wanted
	if not list:
		watch_page=0
		return
	var y=342
	if tracked: y+=40+36*mini(4,tracked.lines.size())+int(tracked.lines.size()>4)*20
	var rows=maxi(2,(645-y-28)/32)
	var pages=ceili(float(list.size())/rows)
	watch_page=posmod(watch_page,pages)
	var start=watch_page*rows
	h.panel(955,y,310,28+32*mini(rows,list.size()-start),Color("09252cee"))
	h.txt("Poszukiwane materiały",967,y+20,14,ACCENT)
	if pages>1:
		h.txt("%d/%d   ›"%[watch_page+1,pages],1199,y+20,14,h.GOLD)
		actions.append([Rect2(1190,y,72,26),0])
	for j in range(start,mini(start+rows,list.size())):
		var top=y+27+(j-start)*32
		var k=list[j]
		h.icon(k,Vector2(965,top+1),28)
		h.txt(C.D[k][0],1001,top+20,13,h.WHITE)
		h.txt("×%d"%C.exact_supply(h.stats,k,true),1176,top+20,13,h.GOLD,58)
		h.txt("×",1234,top+21,19,h.DIM,27)
		actions.append([Rect2(1233,top,29,30),k])

func click(h,p):
	for action in actions:
		if action[0].has_point(p):
			if action[1]: h.root.send("material",action[1],0)
			else: watch_page+=1
			return true
	return false
