extends SceneTree
const R=preload("res://scripts/realm.gd")
func _initialize():
	var server=R.new()
	server.persistent=false
	assert(server.add(1,"probe_guard","A"))
	var u=server.users[1]
	var i=server.mobs.find_custom(func(m): return m.kind==7 and m.home.x< -70 and m.home.x> -82)
	var m=server.mobs[i]
	var actor={"position":m.home+Vector3.BACK*1.6,"facing":PI}
	var actors={1:actor}
	server.brain(i,.03,actors)
	assert(not m.guard and m.has("raising"))
	server.brain(i,.66,actors)
	assert(m.guard and not m.walk)
	server.brain(i,1.8,actors)
	assert(not m.guard and m.move_id!=19)
	server.senses[i].ward=0.
	m.wind=0.
	server.brain(i,.03,actors)
	assert(not m.guard and m.has("raising"))
	server.brain(i,.66,actors)
	assert(m.guard)
	u.attack={"weapon":1,"dir":PI,"target":i,"heavy":false}
	server.strike(1,actor)
	assert(m.move_id==19 and m.wind>0 and not m.guard and m.hp<m.max)
	u.bestiary[2]=1800
	assert(server.observed_mobs(1)[i].zone.is_empty() and not R.Threat.known(u,19))
	u.bestiary[6]=200
	assert(server.observed_mobs(1)[i].zone.is_empty() and not R.Threat.known(u,19))
	u.imprints|=R.Book.egg_bit(R.Threat.STYLE_EGGS[19])
	assert(not server.observed_mobs(1)[i].zone.is_empty())
	actor.position.x+=6
	var hp=u.hp
	server.brain(i,1.5,actors)
	assert(u.hp==hp)
	R.Book.award(u.bestiary,7)
	assert(u.bestiary[2]==1801 and u.bestiary[6]==201 and u.bestiary[7]==0)
	assert(R.Threat.inside([R.Threat.outline(R.Threat.TRIP,Vector2.ZERO,0.)],Vector3(0,0,3)))
	assert(not R.Threat.inside([R.Threat.outline(R.Threat.TRIP,Vector2.ZERO,0.)],Vector3(0,0,-1)))
	print("PASS guard, counter, style isolation, dodge and spear")
	quit()
