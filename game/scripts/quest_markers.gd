extends Node3D

# Client-only. Item IDs, -(kind + 1) for hunts, and interaction keys.
const T=preload("res://scripts/resources.gd")
const C=preload("res://scripts/catalog.gd")
const Signs=preload("res://scripts/npc_markers.gd")
const Barnaba=preload("res://scripts/barnaba.gd")
const RANGE=12.
const MAX_GROUPS=8
const BADGE=preload("res://assets/hud/order_new.svg")
const HUNT=-1
var active={}
var goals={}
var planner=preload("res://scripts/production.gd").new()
var previous=[]
var focus=Vector3.ZERO
var labels=[]
var enemies={}
var health_bars={}
var hits=[]
var sites={}
var known_sites={}
var stations={}
var receipts={}
var drops_by_variant={}
var skins={}

func need(key,category,have=0,total=1):
	if total>=0 and have>=total: return
	if not goals.has(key): goals[key]=[]
	var row=[category,have,total]
	if row not in goals[key]: goals[key].append(row)

func resolve(hud):
	var s=hud.stats
	var preferences=hud.config.get_value("variants",hud.selected,{})
	var tracks=hud.tracked_entries()
	var state=[hud.selected,tracks,s.chapter,s.quests,s.wanted,s.materials,s.bag,s.qty,s.stock,
		s.skills,preferences,s.trust,s.errands,s.kit,s.seal_quest,s.echo_job,s.eggs,s.gear,s.ranks,s.mastered,s.records,s.get("barnaba",0),s.get("clues",0)]
	if previous==state: return
	previous=state.duplicate(true)
	goals.clear()
	stations.clear()
	receipts.clear()
	for k in s.wanted:
		need(k,hud.Task.MATERIAL,C.exact_supply(s,k,true),-1)
		receipts[k]=hud.material_book.confirmed(k,s.materials)
		for key in receipts[k]:
			if not key.begins_with("recipe:"): continue
			var station=hud.material_book.station(int(key.get_slice(":",1)))
			if not stations.has(station): stations[station]={}
			merge_rows(stations[station],k,goals[k])
	for owner in hud.R.LINES.size():
		var row=hud.R.side(s,owner)
		if not row or hud.R.progress(s,owner)<0 or hud.R.ready_side(s,owner): continue
		match row[0]:
			"deliver": delivery(hud,row[1],row[2],hud.Task.SIDE,preferences)
			"inspect": need({0:"sample",1:"bench",2:"depot",4:hud.R.HERB}[row[1]],hud.Task.SIDE)
			"hunt": need(-1-row[1],hud.Task.SIDE,hud.R.progress(s,owner),row[2])
			"cook": need("hearth",hud.Task.SIDE)
	var main=hud.R.MAIN[s.chapter]
	var done=s.quests[s.chapter]
	if done<main[2]:
		match main[0]:
			"hunt": need(-1-main[1],hud.Task.STORY,done,main[2])
			"gather": need("gather",hud.Task.STORY,done,main[2])
			"make":
				ingredients(hud,{main[1]:main[2]-done},hud.Task.STORY,preferences,main[1],true)
				if planner.selected.has(main[1]): need(T.station(planner.selected[main[1]]),hud.Task.STORY)
			"upgrade": need("anvil",hud.Task.STORY)
			"bell": need("bell",hud.Task.STORY)
			"ruins": need("ruins",hud.Task.STORY,done,main[2])
	match s.get("barnaba",0):
		Barnaba.SEARCH:
			for i in range(1,Barnaba.POINTS.size()):
				if not s.clues & (1<<i): need("wreck"+str(i),hud.Task.SIDE)
		Barnaba.HUNT:
			need("wreck0" if C.PARCEL in s.bag else C.PARCEL,hud.Task.SIDE)
		Barnaba.REPAIR:
			for k in Barnaba.NEEDS: need(k,hud.Task.SIDE,C.exact_supply(s,k),Barnaba.NEEDS[k])
			if Barnaba.ready(s): need("wreck0",hud.Task.SIDE)
	if s.seal_quest==1: need(C.SEAL,hud.Task.SIDE,hud.count_item(C.SEAL))
	if s.echo_job==1: need("ruins",hud.Task.SIDE)
	if s.echo_job==2 or (s.echo_job==3 and C.active_eggs(s.gear,s.eggs).any(func(k): return k!=0)):
		need("letter",hud.Task.SIDE)
	if s.records in [1,2,3]:
		need("record"+str({1:1,2:0,3:2}[s.records]),hud.Task.SIDE)
	if tracks:
		var plan=hud.recipe_plan()
		for k in plan.totals:
			need(k,hud.Task.RECIPE,plan.allocated[k],plan.totals[k])
	sites.clear()
	known_sites.clear()
	for key in goals:
		var item=main[1] if key is String and key=="gather" else key
		if not item is int or T.profession(item)<0: continue
		if not sites.has(item):
			sites[item]={}
			known_sites[item]={}
		merge_rows(sites[item],item,at_source(item,"",goals[key]))
		merge_rows(known_sites[item],item,goals[key])
	index_loot(hud)

func delivery(hud,item,amount,category,preferences):
	var have=hud.available(item)
	need(item,category,have,amount)
	if not planner.choices.has(item) or hud.available(item)>=amount: return
	if ingredients(hud,{item:amount},category,preferences,item):
		var index=planner.selected[item]
		need(T.station(index),category)

# Quest objectives keep their own progress independently of recipe bookmarks.
func ingredients(hud,inputs,category,preferences,product=0,make=false):
	# A crafting objective requires a fresh action even with the output in stock.
	var supply=func(k): return 0 if make and k==product else C.exact_supply(hud.stats,k)
	var plan=planner.build(inputs,supply,hud.stats.skills,preferences)
	var ready=true
	for k in plan.totals:
		if k==product: continue
		var have=hud.available(k)
		need(k,category,have,plan.totals[k])
		if have<plan.totals[k] and not planner.choices.has(k): ready=false
	return ready

# Only manual rows (no target quantity) depend on a confirmed source.
# A recipe or quest can share the same tile without revealing manual badges.
func at_source(item,source,rows):
	if not receipts.has(item) or receipts[item].has(source): return rows
	return rows.filter(func(row): return row[2]>=0)

func site_tiles(item,index):
	if receipts.has(item) and receipts[item].has(T.site_source(index)): return known_sites[item]
	return sites[item]

func index_loot(hud):
	drops_by_variant.clear()
	skins.clear()
	if not goals: return
	for variant in C.Book.VARIANTS.size():
		var kind=C.Book.VARIANTS[variant].kind
		var items=C.loot_table(variant).keys()
		for row in C.BONUS_DROPS.get(kind,[]): items.append_array(row[1])
		if C.EGG_ODDS[kind]>0: items.append_array(C.egg_pool(variant))
		drops_by_variant[variant]={}
		for k in items:
			if goals.has(k): merge_rows(drops_by_variant[variant],k,at_source(k,"enemy:"+str(variant),goals[k]))
		if kind in C.SKIN:
			var skin=C.SKIN[kind]
			skins[kind]={}
			for k in T.outputs([skin]):
				if goals.has(k): merge_rows(skins[kind],k,at_source(k,"skin:"+str(kind),goals[k]))

# One tile per icon. Equal counts share a line with a tick per distinct source.
func merge_rows(tiles,icon,rows):
	for row in rows:
		if not tiles.has(icon): tiles[icon]={}
		var count=Vector2i(row[1],row[2])
		if not tiles[icon].has(count): tiles[icon][count]=[]
		var categories=tiles[icon][count]
		if row[0] not in categories: categories.append(row[0])

func enemy_tiles(hud,m,remains):
	var tiles={}
	if m.hp>0:
		var hunts=goals.get(-m.kind-1,[])
		if hunts and hud.R.hunt_target(m): merge_rows(tiles,HUNT,hunts)
		if goals.has("ruins") and hud.R.echo_target(m): merge_rows(tiles,HUNT,goals.ruins)
		tiles.merge(drops_by_variant[C.Book.identify(m)])
		if m.has("group_id") and C.EGG_ODDS[m.kind]>0:
			for k in C.effect_items[C.Book.Attribute.PACK]:
				if goals.has(k): merge_rows(tiles,k,goals[k])
	if m.hp>0 or remains:
		for k in skins.get(m.kind,{}):
			# The same item can be known through either method or both.
			tiles[k]=tiles.get(k,{}).merged(skins[m.kind][k])
	return tiles

func mark(node,tiles,height,offset=Vector3.ZERO):
	if not tiles or not is_instance_valid(node) or not node.is_inside_tree() or not node.is_visible_in_tree(): return
	var distance=focus.distance_squared_to(node.global_position)
	var reach=Signs.READY_RANGE if tiles.has("letter") else RANGE
	if distance>reach*reach: return
	active[node.get_instance_id()]={"node":node,"tiles":tiles,"offset":offset+Vector3.UP*height,"distance":distance}

func begin_snapshot(hud,terrain):
	active.clear()
	labels.clear()
	enemies.clear()
	shown.clear()
	if hud.mode!="hud": return
	resolve(hud)
	focus=hud.hero
	if not goals: return
	var s=hud.stats
	for region in terrain.chunks:
		if terrain.asleep.has(region): continue
		var chunk=terrain.chunks[region]
		for key in goals:
			if key in chunk.quest_props:
				if key is int and key==hud.R.HERB and s.harvest>Time.get_unix_time_from_system(): continue
				var prop=chunk.quest_props[key]
				var badges={}
				merge_rows(badges,key,at_source(key,"meadow",goals[key]))
				mark(prop[0],badges,prop[1])
		for key in stations:
			if not chunk.quest_props.has(key): continue
			var prop=chunk.quest_props[key]
			var badges=stations[key].duplicate()
			if goals.has(key): merge_rows(badges,key,goals[key])
			mark(prop[0],badges,prop[1])
		for item in sites:
			for i in chunk.sites_by_item.get(item,[]):
				if i in s.spent or i>=chunk.sources.size(): continue
				var badges=site_tiles(item,i)
				if not badges: continue
				var job=T.profession(item)
				var height=4.5 if i in chunk.fellable else [2.7,1.4,1.24,1.2,.78][job]
				# The mineral mesh recedes into solid rock as the vein is mined.
				var node=chunk.sources[i][0]
				if not is_instance_valid(node) or not node.is_inside_tree(): continue
				var offset=Vector3.ZERO
				if job==0:
					var point=hud.source_list[i][1]
					offset=point+T.outward(point)*.5-node.global_position
				if active.has(node.get_instance_id()):
					badges=badges.duplicate()
					badges.merge(active[node.get_instance_id()].tiles)
				mark(node,badges,height,offset)

func enemy(hud,m,node,index):
	if hud.mode!="hud" or not node.is_inside_tree(): return
	var tag=node.get_meta("tag")
	if tag.visible:
		labels.append(tag)
		enemies[tag]=index
	if not goals or focus.distance_squared_to(m.p)>RANGE*RANGE: return
	var tiles=enemy_tiles(hud,m,hud.stats.remains.has(1000+index))
	mark(node,tiles,tag.position.y+.23 if m.hp>0 else 1.2)

func loot(hud,drops,piles):
	if hud.mode!="hud" or not goals: return
	var contents={}
	for drop in hud.stats.loot:
		if not goals.has(drop[1]): continue
		if not contents.has(drop[0]): contents[drop[0]]={}
		var source="enemy:"+str(drop[6]) if drop[6]>=0 else ("meadow" if drop[0]==C.PATCH else "")
		merge_rows(contents[drop[0]],drop[1],at_source(drop[1],source,goals[drop[1]]))
	var i=0
	for point in piles:
		labels.append(drops[i].get_meta("nameplate"))
		if contents.has(point): mark(drops[i],contents[point],1.18)
		i+=1

const ICON=30
const LINE=16
const GAP=4
var frames={}
var shown={}

func frame(color):
	if not frames.has(color):
		var style=StyleBoxFlat.new()
		style.bg_color=Color(preload("res://scripts/atlas_style.gd").PAPER,.9)
		style.set_corner_radius_all(6)
		style.set_border_width_all(1)
		style.border_color=color
		style.shadow_color=Color("030b12aa")
		style.shadow_size=3
		frames[color]=style
	return frames[color]

func swords(hud,center):
	for side in [-1,1]:
		var blade=Vector2(side,-1)
		var guard=Vector2(side,1)
		var grip=center-blade*6
		hud.draw_line(center-blade*11,grip,hud.ACCENT,3,true)
		var points=PackedVector2Array([grip-guard*1.6,center+blade*7-guard*1.6,
			center+blade*12,center+blade*7+guard*1.6,grip+guard*1.6])
		hud.draw_colored_polygon(points,Color("f7f0db"))
		hud.draw_line(grip-guard*4,grip+guard*4,hud.ACCENT,2.5,true)

func count_label(count):
	return str(count.x) if count.y<0 else "%d/%d"%[count.x,count.y]

func tile_size(counts):
	var width=40
	for count in counts:
		width=maxi(width,count_label(count).length()*9+12)
	return Vector2(width,ICON+LINE*counts.size()+5)

func draw_tile(hud,key,counts,box):
	var categories=counts.values().front()
	var color=hud.TASK_COLORS[categories.front()]
	hud.draw_style_box(frame(color),box)
	var center=Vector2(box.get_center().x,box.position.y+2+ICON/2)
	if key is String:
		hud.draw_texture_rect(BADGE,Rect2(center-Vector2.ONE*14,Vector2.ONE*28),false,color)
	elif key==HUNT: swords(hud,center)
	else: hud.icon(key,center-Vector2.ONE*ICON/2,ICON)
	var y=box.position.y+ICON+2
	for count in counts:
		categories=counts[count]
		var step=14./categories.size()
		for i in categories.size():
			hud.draw_rect(Rect2(box.position.x+3,y+i*step,3,step-1),hud.TASK_COLORS[categories[i]])
		hud.txt(count_label(count),box.position.x+6,y+12,13,Color.WHITE,box.size.x-8)
		y+=LINE

# Floating combat text stays independent of marker placement, even on a kill.
func damage(node,index,amount,critical):
	hits.append({"node":node,"index":index,"text":str(amount)+(" !" if critical else ""),
		"color":Color.ORANGE if critical else Color.WHITE,"time":Time.get_ticks_msec()})

func paint_damage(hud,camera,transform):
	var now=Time.get_ticks_msec()
	for i in range(hits.size()-1,-1,-1):
		var hit=hits[i]
		var age=(now-hit.time)/600.
		if age>=1. or not is_instance_valid(hit.node):
			hits.remove_at(i)
			continue
		if not hit.node.is_inside_tree(): continue
		var point=hit.node.get_meta("tag").global_position
		if camera.is_position_behind(point): continue
		var bar=health_bars.get(hit.index)
		if not bar and hud.mobs[hit.index].hp>0: continue
		var top=bar.bounds.position.y if bar else (transform*camera.unproject_position(point)).y
		var x=bar.bounds.get_center().x if bar else (transform*camera.unproject_position(point)).x
		var tiles=shown.get(hit.node.get_instance_id())
		if tiles: top=minf(top,tiles.position.y)
		var pos=Vector2(x-55,top-8-age*54).round()
		hud.draw_string_outline(hud.ui,pos,hit.text,HORIZONTAL_ALIGNMENT_CENTER,110,24,4,Color("160e13"))
		hud.draw_string(hud.ui,pos,hit.text,HORIZONTAL_ALIGNMENT_CENTER,110,24,hit.color)

# Project only nearby candidates, before drawing the rest of the HUD.
func paint(hud):
	shown.clear()
	health_bars.clear()
	if not active and not enemies and not hits: return
	var camera=get_viewport().get_camera_3d()
	if not camera: return
	var transform=hud.get_global_transform_with_canvas().affine_inverse()
	var reserved=[Rect2(0,0,365,138),Rect2(1045,0,235,240),Rect2(950,250,330,88),Rect2(335,531,610,55)]
	if hud.stats.loot: reserved.append(Rect2(420,490,440,92))
	if hud.target>=0: reserved.append(Rect2(418,12,395,88))
	if hud.focus_entry(): reserved.append(Rect2(950,338,330,224))
	if hud.chat_time>0: reserved.append(Rect2(0,515,350,125))
	for label in labels:
		if not is_instance_valid(label) or not label.is_inside_tree() or not label.is_visible_in_tree(): continue
		if camera.is_position_behind(label.global_position): continue
		var point=transform*camera.unproject_position(label.global_position)
		if enemies.has(label):
			var index=enemies[label]
			var bar=hud.enemy_health(index,label,point)
			health_bars[index]=bar
			reserved.append(bar.bounds.grow(GAP))
			continue
		var pixels=label.pixel_size*label.global_basis.get_scale().y
		var up=camera.global_basis.y*pixels
		var scale_px=point.distance_to(transform*camera.unproject_position(label.global_position+up))
		point+=Vector2(label.offset.x,-label.offset.y)*scale_px
		var size
		if label is Sprite3D:
			size=label.texture.get_size()*scale_px
		else:
			var font=label.font if label.font else ThemeDB.fallback_font
			size=font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size)*scale_px
		reserved.append(Rect2(point-size*.5,size).grow(4))
	var nearby=active.values()
	nearby.sort_custom(func(a,b):
		if a.tiles.has("letter")!=b.tiles.has("letter"): return a.tiles.has("letter")
		return a.distance<b.distance)
	for entry in nearby:
		if shown.size()>=MAX_GROUPS: break
		if not is_instance_valid(entry.node) or not entry.node.is_inside_tree() or not entry.node.is_visible_in_tree(): continue
		var pos=entry.node.global_position+entry.offset
		if camera.is_position_behind(pos): continue
		var anchor=transform*camera.unproject_position(pos)
		# Use the exact top edge instead of jumping 12 pixels when zooming.
		if entry.node.has_meta("tag"):
			var tag=entry.node.get_meta("tag")
			if enemies.has(tag) and health_bars.has(enemies[tag]):
				var plate=health_bars[enemies[tag]].bounds
				anchor=Vector2(plate.get_center().x,plate.position.y-GAP-1)
		if not Rect2(0,0,1280,640).has_point(anchor): continue
		var size=Vector2(-GAP,0)
		var dimensions={}
		for key in entry.tiles:
			var tile=Vector2.ONE*40*Signs.READY_SCALE if key is String and key=="letter" else tile_size(entry.tiles[key])
			dimensions[key]=tile
			size.x+=tile.x+GAP
			size.y=maxf(size.y,tile.y)
		var box=Rect2((anchor-Vector2(size.x*.5,size.y)).round(),size)
		for lift in 4:
			if not Rect2(4,4,1272,582).encloses(box): break
			if reserved.any(func(rect): return rect.intersects(box)):
				box.position.y-=12
				continue
			var query=PhysicsRayQueryParameters3D.create(camera.global_position,pos,1)
			if not get_world_3d().direct_space_state.intersect_ray(query).is_empty(): break
			shown[entry.node.get_instance_id()]=box
			reserved.append(box.grow(GAP))
			var x=box.position.x
			for key in entry.tiles:
				var tile=dimensions[key]
				var area=Rect2(x,box.end.y-tile.y,tile.x,tile.y)
				if key is String and key=="letter":
					var wave=Signs.wave(Time.get_ticks_msec()*.001)
					area.position.y+=wave*Signs.BOB*80.
					hud.draw_texture_rect(Signs.READY,area.grow(wave*Signs.PULSE*tile.x*.5),false,hud.TASK_COLORS[hud.Task.SIDE])
				else: draw_tile(hud,key,entry.tiles[key],area)
				x+=tile.x+GAP
			break
	if hits: paint_damage(hud,camera,transform)
