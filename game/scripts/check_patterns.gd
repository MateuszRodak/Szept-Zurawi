extends SceneTree

const R=preload("res://scripts/realm.gd")
const T=R.Threat
const C=R.C
const B=R.Book
const FIELD=Vector3(32,0,-29)

func point(x,z):
	return FIELD+Vector3(x,0,z)

func area(move,phase=0,yaw=0.):
	return T.area(move,FIELD,yaw,preload("res://scripts/routes.gd").new(),false,phase)

func test_shapes():
	assert(T.MOVES.size()==T.LABELS.size() and T.MOVES.size()==T.IMPACT.size())
	assert(T.MOVES.size()==T.ENGAGE.size())
	for move in T.DAMAGE_SCALE:
		for phase in T.PHASES.get(move,1):
			for poly in area(move,phase):
				assert(not Geometry2D.triangulate_polygon(poly).is_empty())
	var cuts=area(T.CLAW_RAKE)
	assert(cuts.size()==3 and T.inside(cuts,point(.91,2)) and not T.inside(cuts,point(.43,2)))
	assert(T.inside(area(T.CLAW_RAKE,0,PI/2),point(2,-.91)))
	var plus=T.cross(Vector2.ZERO,.42,4.)
	assert(T.inside(plus,Vector3(0,0,1.8)) and T.inside(plus,Vector3(1.8,0,0)))
	assert(not T.inside(plus,Vector3(1.,0,1.)))
	var cross=area(T.CLAW_CROSS)
	assert(T.inside(cross,point(0,1.85)) and not T.inside(cross,point(1.39,1.85)))
	var crescent=area(T.CLAW_SWEEP)
	assert(T.inside(crescent,point(0,2)) and not T.inside(crescent,point(0,1)))
	assert(not T.inside(crescent,point(0,-2)))
	assert(T.inside(area(T.CLAW_LEAP),point(0,3.8)) and not T.inside(area(T.CLAW_LEAP),FIELD))
	var kicks=area(T.HOOF_KICK)
	assert(T.inside(kicks,point(.55,-1.69)) and not T.inside(kicks,point(0,-.8)))
	assert(not T.inside(kicks,point(.52,1.48)) and not T.inside(kicks,point(0,-1.48)))
	assert(T.inside(area(T.UNICORN_CHARGE),point(0,1.5)) and not T.inside(area(T.UNICORN_CHARGE,1),point(0,1.5)))
	assert(T.inside(area(T.UNICORN_CHARGE,2),point(0,5.4)))
	for phase in 3: assert(not T.inside(area(T.UNICORN_WAVE,phase),FIELD))
	assert(T.inside(area(T.UNICORN_WAVE),point(.25,1.65)))
	assert(not T.inside(area(T.UNICORN_WAVE,1),point(.25,1.65)))
	assert(T.inside(area(T.UNICORN_WAVE,2),point(.25,3.95)))
	assert(T.inside(area(T.UNICORN_BUCK),point(-1.36,-.52)))
	assert(not T.inside(area(T.UNICORN_BUCK_RIGHT),point(-1.36,-.52)))
	var routes=preload("res://scripts/routes.gd").new()
	routes.add_box(point(0,1.),Vector3(1.,2.,.25))
	assert(not T.inside(T.area(T.UNICORN_CHARGE,FIELD,0.,routes,false,1),point(0,3.)))
	print("PASS claw lanes, cross, crescent, landing, rear pockets, moving rectangle, ring, alternating sides and wall clipping")
	return true

func test_grove():
	var server=R.new()
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=server.routes
	world.build(false)
	server.setup()
	var unicorn=server.mobs.back()
	assert(R.Hex.region(unicorn.home)==0 and not server.routes.safe(unicorn.home))
	assert(server.routes.clear(unicorn.home,unicorn.home+Vector3.BACK*3.2,.43))
	assert(server.routes.clear(unicorn.home,unicorn.home+Vector3.RIGHT*3.2,.43))
	world.free()
	print("PASS accessible woodland glade and room for the warnings")
	return true

func test_creature():
	var server=R.new()
	server.persistent=false
	assert(server.add(1,"a","Kurier") and server.add(2,"b","Gość"))
	var u=server.users[1]
	var observer=server.users[2]
	var bodies={1:preload("res://scripts/motor.gd").new(),2:preload("res://scripts/motor.gd").new()}
	var i=server.mobs.find_custom(func(m): return m.kind==R.UNICORN_KIND)
	var m=server.mobs[i]
	assert(R.LEVEL[m.kind]==14 and server.mobs.filter(func(mob): return mob.kind==R.UNICORN_KIND).size()==1)
	assert(R.Hex.region(m.home)==0 and B.attribute(B.identify(m),"style")==B.Attribute.HOOVES)
	m.home=FIELD
	m.p=FIELD
	bodies[1].position=point(0,1.8)
	bodies[2].position=point(4,4)
	for tick in 95:
		server.now+=.1
		server.brain(i,.1,bodies)
		assert(server.senses[i].target==0 and m.wind==0 and m.p.distance_to(FIELD)<=8.2)
	assert(m.p.distance_to(FIELD)>.1)
	m.p=FIELD
	m.yaw=0.
	bodies[1].facing=PI
	server.action(1,bodies[1],"skill",0,0)
	server.strike(1,bodies[1])
	assert(m.hp<m.max and server.assists[i].has(1))
	server.brain(i,.01,bodies)
	assert(server.senses[i].target==1 and m.max==R.monster_hp(m)+R.level_hp_bonus(R.BASE_HP[m.kind],14,u.level))
	m.p=FIELD
	m.yaw=0.
	server.begin_enemy_attack(i,T.UNICORN_CHARGE)
	assert(server.observed_mobs(1)[i].zone==server.observed_mobs(2)[i].zone and not m.zone.is_empty())
	bodies[1].position=point(0,1.96)
	bodies[2].position=point(0,1.4)
	observer.roll=.26
	var initial=u.hp
	server.brain(i,m.wind,bodies)
	assert(u.hp<initial and observer.hp==observer.maxhp and m.phase==1 and m.p.z>FIELD.z+1.)
	var contact=u.hp
	server.brain(i,m.wind,bodies)
	assert(u.hp==contact and m.phase==2)
	server.brain(i,m.wind,bodies)
	assert(m.zone.is_empty() and m.recover>0)
	var bear=server.mobs[13]
	bear.p=FIELD
	bear.yaw=0.
	bodies[1].position=point(0,1.85)
	bodies[2].position=point(1.39,1.85)
	u.hp=u.maxhp
	observer.roll=0.
	server.begin_enemy_attack(13,T.CLAW_CROSS)
	var old=u.hp
	server.brain(13,bear.wind,bodies)
	assert(old-u.hp==roundi((R.POWER[bear.kind]+C.innate_stat(bear.effect_profiles,1))*T.DAMAGE_SCALE[T.CLAW_CROSS]))
	assert(observer.hp==observer.maxhp)
	var variant=B.identify(m)
	m.hp=0
	server.defeat(i)
	assert(u.species[variant]==1 and observer.species[variant]==0)
	assert(u.bestiary[B.Attribute.UNICORN]==1 and u.bestiary[B.Attribute.HOOVES]==1)
	var egg=C.imprint(9,true)
	assert(C.imprint_matches_variant(egg,variant))
	server.spawn_loot(1,m.p,[[egg,1]],variant)
	server.collect(1,m.p,0)
	assert(C.imprint_known(u.imprints,egg) and observer.imprints==0)
	for body in bodies.values(): body.free()
	print("PASS neutral roaming, provocation, level scaling, shared warnings, dodge, one hit, discoveries and echo")
	return true

func _initialize():
	run.call_deferred()

func run():
	assert(test_grove())
	assert(test_shapes())
	assert(test_creature())
	var model=load("res://assets/Unicorn.glb").instantiate()
	var anim=model.find_child("AnimationPlayer",true,false)
	for clip in ["Idle","Walk","Hurt","Fall","Kick","Trample","Stomp","BuckLeft","BuckRight"]:
		assert(anim.has_animation(clip),clip)
	model.free()
	print("PASS unicorn asset and all nine animations")
	quit()
