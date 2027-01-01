extends RefCounted

const T=preload("res://scripts/resources.gd")
const C=T.GOODS
const ACCENT=Color("65e4d8")
const TABS=["Wszystko","Zbieralnictwo","Łupy","Obróbka"]
const ROWS=8
var tab=0
var item=0
var entries=[]
var snapshot={}
var selected_sources=[]
var minimum_skill=""
var source_page=0
var watch_page=0
var actions=[]
var track_button
var arrows=[]
var products={}
var sites=T.sites()

func _init():
	for i in T.REMELT+1:
		var recipe=T.recipe(i)
		if C.material(recipe[0]): products[recipe[0]]=true

func category(k):
	if k in C.GATHER_TIERS: return 1
	return 3 if k in products else 2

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

func open(h):
	h.button("×",974,99,44,h.show_page.bind("hud"),false,40)
	var x=270
	for i in TABS.size():
		var width=[80,121,55,80][i]
		var b=h.button(TABS[i],x,185,width-4,filter.bind(h,i),tab==i,32)
		b.add_theme_font_size_override("font_size",13)
		x+=width
	for i in ROWS:
		var b=Button.new()
		b.position=Vector2(273,225+44*i)
		b.size=Vector2(329,42)
		b.modulate.a=0
		b.focus_mode=Control.FOCUS_NONE
		b.pressed.connect(choose.bind(h,i))
		h.add_child(b)
	track_button=h.button("",696,554,268,toggle.bind(h),true,40)
	track_button.add_theme_font_size_override("font_size",17)
	arrows.clear()
	for side in [-1,1]:
		arrows.append(h.button("‹" if side<0 else "›",900 if side<0 else 952,394,38,turn.bind(side),false,29))
	refresh(h)
	if item: h.list_bar.value=maxi(0,entries.find(item)-ROWS+1)
	sync(h)

func filter(h,i):
	tab=i
	item=0
	h.show_page("materials")

func choose(h,i):
	if h.first_row+i<entries.size():
		item=entries[h.first_row+i]
		read_sources(h)

func toggle(h):
	if item: h.root.send("material",item,int(item not in h.stats.wanted))

func turn(side):
	source_page=posmod(source_page+side,ceili(selected_sources.size()/4.))

func refresh(h):
	snapshot=h.stats.materials.duplicate(true)
	entries.clear()
	for key in snapshot:
		var k=int(key)
		if tab==0 or category(k)==tab: entries.append(k)
	entries.sort_custom(func(a,b): return C.D[a][0].naturalnocasecmp_to(C.D[b][0])<0)
	if item not in entries: item=entries.front() if entries else 0
	h.configure_list(entries.size(),ROWS,226,344)
	h.list_bar.position.x=607
	read_sources(h)

func sync(h):
	if h.stats.materials!=snapshot: refresh(h)
	track_button.visible=item!=0
	track_button.text="Zakończ śledzenie" if item in h.stats.wanted else "Śledź materiał"
	for arrow in arrows: arrow.visible=selected_sources.size()>4

func read_sources(h):
	source_page=0
	selected_sources.clear()
	for key in snapshot.get(str(item),[]):
		var label=source_text(h,key)
		if label and label not in selected_sources: selected_sources.append(label)
	minimum_skill=requirement(item) if not selected_sources else ""

func profession(job,rank):
	return T.JOBS[job]+" "+str(rank)

# For older stock with no confirmed site show only the minimum skill.
func requirement(k):
	if k not in C.GATHER_TIERS: return ""
	if k==38: return profession(2,1)
	var job=T.profession(k)
	if job<0: return ""
	var minimum=0
	var sources=sites
	if job==3:
		sources=[]
		for skin in C.SKIN_VARIANTS: sources.append([skin])
	for site in sources:
		if k not in T.outputs(site): continue
		var rank=T.gather_rule(site).rank
		if not minimum or rank<minimum: minimum=rank
	return profession(job,minimum) if minimum else ""

func source_text(h,key):
	var i=int(key.get_slice(":",1))
	match key.get_slice(":",0):
		"site":
			if i<0 or i>=sites.size(): return ""
			var site=sites[i]
			var rule=T.gather_rule(site)
			var job=T.TYPES[site[0]][0]
			var place=rule.get("name",["Złoże","Drzewo","Runo leśne","Szczątki","Łowisko"][job])
			return place+" · "+profession(job,rule.rank)
		"enemy": return "Łup · "+C.Book.title(i) if i>=0 and i<C.Book.VARIANTS.size() else ""
		"skin": return C.Book.NAMES[i]+" · "+profession(3,T.gather_rule([C.SKIN[i]]).rank) if i in C.SKIN else ""
		"recipe":
			if i<0 or i>T.REMELT: return ""
			var plan=T.recipe(i)
			return ("Huta goblinów" if i==T.REMELT else "Stół Ruty")+" · "+profession(plan[4],plan[5])
		"meadow": return "Łąka · "+profession(2,1)
		"shop": return "Handel · "+h.R.resident_name(i)
		"cache": return "Skrzynia ostatniego transportu"
		"bench","foundry":
			for n in T.REMELT+1:
				if T.recipe(n)[0]==item and (n==T.REMELT)==(key=="foundry"):
					return source_text(h,"recipe:"+str(n))
		"job":
			if i>=0 and i<T.JOBS.size():
				return requirement(item)
	return ""

func paint(h):
	# Two inset leaves with a stitched gutter and warm page edges.
	for x in [257,647]:
		h.panel(x,165,376,453,Color("122c35"))
		h.draw_rect(Rect2(x+6,172,364,439),Color("967c5377"),false,1)
	for y in range(189,605,30):
		h.draw_line(Vector2(629,y),Vector2(651,y-4),Color("b69059"),2,true)
		h.draw_circle(Vector2(630,y),2,h.GOLD)
		h.draw_circle(Vector2(650,y-4),2,h.GOLD)
	for i in mini(ROWS,entries.size()-h.first_row):
		var k=entries[h.first_row+i]
		var y=225+i*44
		var rect=Rect2(273,y,328,41)
		if k==item or rect.has_point(h.get_local_mouse_position()):
			h.draw_rect(rect,Color("225055") if item==k else Color("1e3c46"))
			h.draw_rect(Rect2(273,y,3,41),ACCENT if k==item else h.DIM)
		h.icon(k,Vector2(281,y+3),35)
		h.txt(C.D[k][0],327,y+26,15,h.GOLD if item==k else h.WHITE)
		if k in h.stats.wanted: h.diamond(Vector2(583,y+21),5,ACCENT)
	h.txt("W tej zakładce  ·  %d"%entries.size(),270,599,13,h.DIM,350)
	if not item:
		h.txt("Brak odkrytych materiałów",270,364,18,h.DIM,348)
		symbol(h,Rect2(782,266,106,106))
		h.txt("Pierwszy okaz",655,414,23,h.GOLD,360,true)
		h.txt("Zdobądź materiał, aby poznać jego właściwości.",655,450,13,h.WHITE,360)
		return
	h.icon(item,Vector2(786,189),92)
	h.txt(C.D[item][0],656,310,21,h.GOLD,358,true)
	var tier=C.material_level(item)
	var label=TABS[category(item)]+("   ·   Tier "+C.MATERIAL_LEVELS[tier-1] if tier else "")
	h.txt(label,659,332,13,ACCENT,352)
	var size=14
	while size>10 and h.ui.get_string_size(C.D[item][5],HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>343: size-=1
	h.txt(C.D[item][5],660,357,size,h.WHITE,350)
	h.txt("W torbie   ×%d"%C.exact_supply(h.stats,item,true),660,382,16,h.GOLD,350)
	h.draw_line(Vector2(667,391),Vector2(1002,391),Color("997647"))
	h.txt("ODKRYTE ŹRÓDŁA",673,415,13,h.GOLD)
	if not selected_sources:
		h.txt("Źródło jeszcze nieznane",673,450,15,h.DIM)
		h.txt(minimum_skill,673,476,14,h.WHITE)
	for j in range(source_page*4,mini(selected_sources.size(),source_page*4+4)):
		h.diamond(Vector2(679,441+j%4*26),3,ACCENT)
		h.txt(selected_sources[j],692,446+j%4*26,13,h.WHITE)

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
