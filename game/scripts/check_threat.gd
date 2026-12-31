extends SceneTree
const R=preload("res://scripts/realm.gd")
const Move=R.Threat
func scaling():
	var ui=preload("res://scripts/interface.gd")
	for pair in [[9,0],[10,0],[11,10],[13,30],[15,50],[20,100]]:
		assert(R.level_hp_bonus(100,pair[0],10)==pair[1])
	for gap in [-1,0,1,2,3,4,5,10]:
		var expected=ui.GOLD
		if gap in [1,2]: expected=Color("ffeb38")
		if gap in [3,4]: expected=Color("ff962f")
		if gap in [5,10]: expected=Color("ff5656")
		assert(ui.level_color(gap,ui.GOLD)==expected)
	var r=R.new()
	r.persistent=false
	assert(r.add(1,"one","A") and r.add(2,"two","B"))
	r.users[2].level=6
	var a=preload("res://scripts/motor.gd").new()
	var b=preload("res://scripts/motor.gd").new()
	var actors={1:a,2:b}
	var gob=r.mobs[5]
	a.position=gob.home+Vector3.BACK*10
	b.position=gob.home+Vector3.RIGHT*12
	r.brain(5,.01,actors)
	assert(gob.hp==252 and gob.max==252)
	b.position=gob.home+Vector3.RIGHT*9
	r.brain(5,.01,actors)
	assert(gob.hp==210 and gob.max==210)
	a.position=gob.home+Vector3.BACK*2
	a.facing=PI
	r.action(1,a,"skill",0,0)
	r.strike(1,a)
	assert(gob.max==252 and gob.hp==252-r.events.back()[3])
	var hp=gob.hp
	a.position=Vector3.ZERO
	b.position=gob.home+Vector3.RIGHT*2
	r.brain(5,.01,actors)
	assert(r.senses[5].target==2 and gob.max==252 and gob.hp==hp)
	assert(r.observed_mobs(1)[5].hp==r.observed_mobs(2)[5].hp)
	gob.hp=0
	r.defeat(5)
	r.brain(5,r.senses[5].respawn+.01,actors)
	assert(gob.hp==210 and gob.max==210)
	r.brain(5,.01,actors)
	assert(r.senses[5].target==2)
	r.scale_health(5,1,true)
	assert(gob.max==210)
	# Full recovery out of combat unlocks scaling for the next encounter.
	r.senses[5].target=0
	r.senses[5].idle=5.
	gob.wind=0.
	gob.hp-=1
	b.position=Vector3.ZERO
	a.position=gob.home+Vector3.BACK*10
	r.brain(5,.2,actors)
	assert(gob.hp==252 and gob.max==252)
	var snow=r.mobs[15]
	r.scale_health(15,1,true)
	assert(snow.max==265+24+80)
	a.free()
	b.free()
	print("PASS level thresholds, shared health, first strike, aggro, respawn and innate HP")

func _initialize():
	scaling()
	var r=R.new()
	r.persistent=false
	var a=preload("res://scripts/motor.gd").new()
	var b=preload("res://scripts/motor.gd").new()
	assert(r.add(1,"one","A") and r.add(2,"two","B"))
	var actors={1:a,2:b}
	var u=r.users[1]
	var v=r.users[2]
	var origin=Vector3(0,0,20)
	for id in Move.CLAW_RAKE:
		if Move.MOVES[id]==null: continue
		var center=Vector3(-49,0,-18)+R.Hex.SHIFT if Move.owner(id)==R.Book.Attribute.MINER else origin
		var zone=Move.area(id,center,0,r.routes)
		assert(Move.inside(zone,center+Vector3.BACK))
		assert(not Move.inside(zone,center+Vector3.BACK*(Move.MOVES[id][4]+.1)))
		assert(Move.inside(zone,center+Vector3.FORWARD)==(id in [5,17,Move.RIPOSTE]))
		if id in Move.LINE: assert(not Move.inside(zone,center+Vector3(Move.MOVES[id][5]+.1,0,1)))
	var gob=r.mobs[5]
	gob.p=origin
	a.position=origin+Vector3.BACK*2
	b.position=origin+Vector3(2,0,2)
	r.brain(5,.01,actors)
	assert(gob.move_id==2 and gob.wind>0)
	var area=gob.zone.duplicate(true)
	a.position=origin+Vector3(1.3,0,1.8)
	b.position=origin+Vector3.BACK*1.6
	for i in 60:
		r.brain(5,1./60,actors)
		assert(gob.p==origin and absf(gob.yaw)<.01 and gob.zone==area)
	r.brain(5,.08,actors)
	assert(u.hp==120 and v.hp==102 and gob.zone.is_empty() and gob.recover>0)
	r.brain(5,.25,actors)
	assert(gob.p==origin and v.hp==102)
	r.routes.add_box(origin+Vector3.BACK*1.5,Vector3(.4,2,.25))
	var obstructed=Move.area(2,origin,0,r.routes)
	assert(not Move.inside(obstructed,origin+Vector3.BACK*2))
	assert(Move.inside(obstructed,origin+Vector3.BACK))
	var wolf=r.mobs[0]
	a.position=wolf.p+Vector3.BACK*1.6
	r.brain(0,.01,actors)
	assert(wolf.move_id==0 and wolf.wind>0)
	wolf.hp=0
	r.defeat(0)
	assert(wolf.zone.is_empty() and wolf.wind==0.)
	var hud=preload("res://scripts/interface.gd").new()
	hud.register_bindings()
	assert(hud.shortcut("dodge")=="Q")
	var remap=InputEventKey.new()
	remap.keycode=KEY_V
	InputMap.action_erase_events("courier_dodge")
	InputMap.action_add_event("courier_dodge",remap)
	assert(hud.shortcut("dodge")=="V")
	hud.music.free()
	hud.free()
	a.free()
	b.free()
	print("PASS shapes, locked aim, AoE, cover, recovery, death and remapping")
	quit()
