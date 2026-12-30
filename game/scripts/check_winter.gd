extends SceneTree
const R=preload("res://scripts/realm.gd")
func _initialize():
	var server=R.new()
	server.persistent=false
	assert(server.add(1,"winter","Iga"))
	var u=server.users[1]
	var m=server.mobs[14]
	assert(m.kind==5 and server.mobs[15].kind==5)
	var actor=preload("res://scripts/motor.gd").new()
	var mob=preload("res://assets/Snowman.glb").instantiate()
	var anim=mob.find_child("AnimationPlayer",true,false)
	for key in ["Walk","Idle","Hurt","Fall"]: assert(anim.has_animation(key))
	u.bestiary=[500,500,500,500,0]
	for tier in 3:
		var move=R.Threat.ATTACKS[R.Book.Attribute.SNOWMAN][tier]
		assert(anim.has_animation(R.Threat.MOVES[move][0]))
		m.move_id=move
		m.zone=R.Threat.area(move,m.p,0.,server.routes)
		assert(server.observed_mobs(1)[14].zone.is_empty()==(tier<2))
		u.bestiary[4]=R.Book.threshold(R.Book.UNLOCK[tier])/10
		assert(server.observed_mobs(1)[14].zone)
		actor.position=m.p+[Vector3.RIGHT*3,Vector3(1.3,0,4),Vector3.BACK*6.2][tier]
		var hp=u.hp
		server.hurt(m,u,actor)
		assert(u.hp==hp)
		actor.position=m.p+Vector3.BACK*2
		server.hurt(m,u,actor)
		assert(u.hp==hp-(27 if tier==2 else 20))
	m.hp=0
	server.assists[14][1]=server.now
	server.defeat(14)
	assert(u.bestiary[0]==500 and u.bestiary[4]==201 and u.species[5]==1)
	assert(server.senses[14].respawn>=110 and not m.zone)
	assert(R.C.material(73) and R.C.DROPS[5].has(73))
	server.discover(u,[73],"mob:5",m.home)
	assert(u.knowledge["73"].has("mob:5"))
	u.skills[0]=30
	u.stock[73]=2
	assert(server.give(u,41))
	var product=server.manufacture(u,R.T.MILL.size()-1,1)
	assert(product and product.stock[73]==0 and 56 in product.bag)
	actor.free()
	mob.free()
	print("PASS winter moves, dodges, mastery, source, smelting")
	quit()
