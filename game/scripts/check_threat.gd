extends SceneTree
const R=preload("res://scripts/realm.gd")
const Move=R.Threat
func _initialize():
	var r=R.new()
	r.persistent=false
	var a=preload("res://scripts/motor.gd").new()
	var b=preload("res://scripts/motor.gd").new()
	assert(r.add(1,"one","A") and r.add(2,"two","B"))
	var actors={1:a,2:b}
	var u=r.users[1]
	var v=r.users[2]
	var origin=Vector3(0,0,20)
	for id in Move.MOVES.size():
		var center=Vector3(-49,0,-18) if id in Move.MINE_MOVES else origin
		var zone=Move.area(id,center,0,r.routes)
		assert(Move.inside(zone,center+Vector3.BACK))
		assert(not Move.inside(zone,center+Vector3.BACK*(Move.MOVES[id][4]+.1)))
		assert(Move.inside(zone,center+Vector3.FORWARD)==(id in [5,11]))
		if id in Move.LINE: assert(not Move.inside(zone,center+Vector3(1.3,0,1)))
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
	assert(u.hp==120 and v.hp==103 and gob.zone.is_empty() and gob.recover>0)
	r.brain(5,.25,actors)
	assert(gob.p==origin and v.hp==103)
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
