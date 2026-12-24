extends Node3D

# Client-only. Keys follow the order catalog: item ID, -(species + 1), or a prop key.
const T=preload("res://scripts/resources.gd")
const C=preload("res://scripts/catalog.gd")
const RANGE=12.
const BADGE=preload("res://assets/hud/order_new.svg")
var active={}
var materials={}
var goals={}
var planner=preload("res://scripts/production.gd").new()
var previous=[]
var focus=Vector3.ZERO

func need(key,category):
	goals[key]=maxi(category,goals.get(key,0))

func resolve(hud):
	var s=hud.stats
	var preferences=hud.config.get_value("variants",hud.selected,{})
	var state=[s.chapter,s.quests,s.orders,s.requests,s.goals,s.tallies,s.bag,s.qty,s.stock,
		s.skills,preferences,s.herbal,s.toll,s.seal_quest,s.echo_job,s.eggs,s.records]
	if previous==state: return
	previous=state.duplicate(true)
	goals.clear()
	for index in T.order_ids(s.orders,-1):
		if hud.order_status(index)==2: continue
		var order=T.order(s,index)
		var item=order[1]
		var category=hud.order_type(index)
		need(item,category)
		# Deliveries come from the bag. Ingredients may also come from storage.
		if not planner.choices.has(item) or hud.available(item)>=order[2]: continue
		var plan=planner.build({item:order[2]},hud.available,s.skills,preferences)
		var ready=true
		for k in plan.totals:
			if hud.available(k)<plan.totals[k] and not planner.choices.has(k):
				need(k,category)
				ready=false
		if ready: need("hearth" if planner.selected[item]>=T.MILL.size() else "bench",category)
	var hunt=hud.R.STORY_HUNTS
	if hunt.has(s.chapter) and s.quests[s.chapter]<hud.R.NEED[s.chapter]:
		need(-1-hunt[s.chapter],hud.Task.STORY)
	if s.herbal==1 and hud.available(38)<2: need(38,hud.Task.SIDE)
	if s.seal_quest==1 and C.SEAL not in s.bag:
		need(C.SEAL,hud.Task.SIDE)
		for kind in C.DROPS.size():
			if C.SEAL in C.DROPS[kind]: need(-1-kind,hud.Task.SIDE)
	if s.toll==1: need("bell",hud.Task.SIDE)
	if s.echo_job in C.EGGS or (s.echo_job==3 and s.eggs.any(func(k): return k!=0)):
		need("letter",hud.Task.SIDE)
	if s.records in [1,2,3]:
		need("record"+str({1:1,2:0,3:2}[s.records]),hud.Task.SIDE)

func tint(category,color):
	if not materials.has(category):
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		mat.albedo_color=Color(color,.26)
		materials[category]=mat
	return materials[category]

func mark(node,category,height,colors,extra=null):
	if not category or not is_instance_valid(node) or not node.is_inside_tree() or not node.is_visible_in_tree(): return
	var distance=focus.distance_to(node.global_position)
	if distance>RANGE: return
	var id=node.get_instance_id()
	if not active.has(id):
		var badge=Sprite3D.new()
		badge.texture=BADGE
		badge.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		badge.shaded=false
		add_child(badge)
		var parts=node.find_children("*","MeshInstance3D",true,false)
		if node is MeshInstance3D: parts.append(node)
		if extra: parts.append_array(extra.find_children("*","MeshInstance3D",true,false))
		var saved=[]
		for part in parts: saved.append([part,part.material_overlay])
		active[id]={"badge":badge,"saved":saved,"category":0}
	var entry=active[id]
	entry.used=true
	if entry.category!=category:
		entry.category=category
		entry.badge.modulate=colors[category]
		for pair in entry.saved: pair[0].material_overlay=tint(category,colors[category])
	entry.badge.global_position=node.global_position+Vector3.UP*height
	entry.badge.pixel_size=clampf(distance*.001,.0055,.012)

func refresh(hud,terrain,beasts,drops,piles):
	for entry in active.values(): entry.used=false
	if hud.mode=="hud":
		resolve(hud)
		focus=hud.hero
		if goals or hud.stats.echo_job==1: scan(hud,terrain,beasts,drops,piles)
	for id in active.keys():
		var entry=active[id]
		if entry.used: continue
		for pair in entry.saved:
			if is_instance_valid(pair[0]): pair[0].material_overlay=pair[1]
		entry.badge.queue_free()
		active.erase(id)

func scan(hud,terrain,beasts,drops,piles):
	var s=hud.stats
	var colors=hud.TASK_COLORS
	for region in terrain.chunks:
		if terrain.asleep.has(region): continue
		var chunk=terrain.chunks[region]
		for i in chunk.sources.size():
			var site=chunk.sources[i]
			if not site or i in s.spent: continue
			var item=hud.source_list[i][0]
			if not goals.has(item): continue
			var height=4.5 if i in chunk.fellable else [2.7,1.4,1.24,1.2,.78][T.TYPES[item][0]]
			mark(site[0],goals[item],height,colors)
		for key in chunk.quest_props:
			if not goals.has(key): continue
			if key is int and key==38 and s.harvest>Time.get_unix_time_from_system(): continue
			var prop=chunk.quest_props[key]
			mark(prop[0],goals[key],prop[1],colors,prop[2])
	for i in hud.mobs.size():
		var m=hud.mobs[i]
		var category=0
		if m.hp>0:
			category=goals.get(-m.kind-1,0)
			if s.echo_job==1 and hud.R.echo_target(m):
				category=maxi(category,hud.Task.SIDE)
		elif s.remains.has(1000+i): category=goals.get(C.SKIN.get(m.kind,0),0)
		mark(beasts[i],category,3.38 if m.hp else 1.2,colors)
	var loot={}
	for drop in s.loot:
		loot[drop[0]]=maxi(loot.get(drop[0],0),goals.get(drop[1],0))
	var index=0
	for point in piles:
		mark(drops[index],loot[point],1.68,colors)
		index+=1
