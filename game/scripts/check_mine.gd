extends SceneTree
const R=preload("res://scripts/realm.gd")
func _initialize():
	run.call_deferred()

func run():
	var r=R.new()
	r.persistent=false
	var terrain=preload("res://scripts/regions.gd").new()
	root.add_child(terrain)
	terrain.routes=r.routes
	terrain.build(false)
	r.setup()
	for j in range(1,R.Hex.TRAIL.size()):
		var a=R.Hex.TRAIL[j-1]
		var b=R.Hex.TRAIL[j]
		assert(r.routes.clear(Vector3(a.x,0,a.y),Vector3(b.x,0,b.y),.4),str(j))
	var i=r.mobs.find_custom(func(mob): return mob.kind==3)
	var m=r.mobs[i]
	var ai=r.senses[i]
	var visited={}
	for tick in 4000:
		var old=m.p
		r.brain(i,.025,{})
		visited[ai.leg]=true
		assert(R.Threat.deep(m.p) and r.routes.clear(old,m.p,.15),str(m.p))
	print("Patrol ",visited," last ",m.p)
	assert(visited.size()==R.PATROL.size())
	var west=r.mobs.find_custom(func(mob): return mob.get("west",false))
	assert(west>=0)
	var loop={}
	for tick in 1600:
		r.brain(west,.025,{})
		loop[r.senses[west].leg]=true
		assert(r.foreman_range(r.mobs[west],r.mobs[west].p))
	assert(loop.size()==R.COLD_ROUTE.size(),str([loop,r.mobs[west].p]))
	assert(r.add(1,"mine","Test"))
	var u=r.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	var body=preload("res://scripts/motor.gd").new()
	root.add_child(body)
	for j in range(1,R.Hex.HAUL.size()):
		var a=R.Hex.HAUL[j-1]
		var b=R.Hex.HAUL[j]
		assert(r.routes.clear(Vector3(a.x,0,a.y),Vector3(b.x,0,b.y),.4),str(j))
	for j in range(1,R.Hex.CROSSCUT.size()):
		var a=R.Hex.CROSSCUT[j-1]
		var b=R.Hex.CROSSCUT[j]
		assert(r.routes.clear(Vector3(a.x,0,a.y),Vector3(b.x,0,b.y),.4))
	var counts=R.Book.empty()
	R.Book.award(counts,1)
	assert(counts[8]==0)
	R.Book.award(counts,R.Book.MINING_GOBLIN)
	R.Book.award(counts,3)
	assert(counts[8]==2)
	assert(R.Threat.choose(3,2.,4,1)==26 and R.Threat.choose(R.Book.MINING_GOBLIN,2.,3,1)==26)
	assert(R.Threat.choose(1,2.,3,1)!=26)
	assert(not R.Threat.known(u,26))
	u.imprints|=R.Book.egg_bit(R.Threat.STYLE_EGGS[26])
	assert(R.Threat.known(u,26))
	body.position=Vector3(-120,-1.1,-44.7)
	for tick in 90:
		await physics_frame
		body.command=Vector2.UP
		body.last_input=Time.get_ticks_msec()
		body.advance(1./60.)
		if body.position.z< -49.6: break
	assert(body.position.z< -49.6 and absf(body.position.y+.9)<.09,str(body.position))
	print("PASS pier walk ",body.position," west patrol, miners style")
	body.command=Vector2.ZERO
	body.velocity=Vector3.ZERO
	var workers=0
	for j in r.mobs.size():
		if r.mobs[j].has("miner"):
			r.brain(j,.025,{1:body})
			assert(r.mobs[j].working)
			var supervisor=r.mobs[r.senses[j].overseer]
			var health=supervisor.hp
			supervisor.hp=0
			body.position=r.mobs[j].p+Vector3.RIGHT
			r.brain(j,.025,{1:body})
			assert(not r.mobs[j].working and not r.senses[j].target)
			body.position=Vector3.ZERO
			supervisor.hp=health
			workers+=1
	assert(workers==6)
	body.position=R.T.BENCH+Vector3.BACK
	u.stock[23]=1
	assert(r.give(u,23))
	r.action(1,body,"process",R.T.REMELT,1)
	assert(not u.task)
	body.position=R.T.CRUCIBLE+Vector3.BACK
	r.action(1,body,"process",R.T.REMELT,1)
	assert(u.task)
	body.position+=Vector3.BACK
	r.work_tick(1,body,r.routes)
	assert(not u.task and u.stock[23]==1 and 23 in u.bag)
	r.action(1,body,"process",R.T.REMELT,1)
	assert(u.task)
	r.now+=u.task.duration+.1
	r.work_tick(1,body,r.routes)
	assert(u.stock[23]==0 and 23 not in u.bag and 55 in u.bag)
	print("PASS haul road, miners, local smelting, cancellation, mixed stock")
	u.skills[0]=100
	u.kit[0]=61
	for n in r.deposits.size():
		var pair=r.deposits[n]
		if pair[0] not in [40,41,42,43]: continue
		var point=pair[1]
		r.veins[n]=[2,2]
		body.position=point+R.T.outward(point)*1.41
		assert(r.routes.clear(body.position,body.position,.34),str(point))
		if pair[0]==43:
			# The lake gallery's silver faces are outside the foreman's patrol.
			assert(R.Threat.deep(body.position) or (point.z==-46 and point.x in [-126.,-118.]),str([n,point,body.position]))
		r.action(1,body,"gather",n,1)
		assert(u.task and u.task.node==n,str(point))
		r.stop_work(1)
	for move in R.Threat.ATTACKS[R.Book.Attribute.MINER]:
		m.p=Vector3(-49,0,-12)+R.Hex.SHIFT
		m.move_id=move
		m.zone=R.Threat.area(move,m.p,0.,r.routes)
		var hp=u.hp
		body.position=Vector3(-49,0,-10.25)+R.Hex.SHIFT
		assert(not R.Threat.inside(m.zone,body.position))
		r.hurt(m,u,body)
		assert(u.hp==hp and not r.can_hit(body,PI,m,1))
		body.position.z=R.Hex.SHIFT.z-11.1
		assert(R.Threat.inside(m.zone,body.position))
		r.hurt(m,u,body)
		assert(u.hp<hp)
	u.hp=120
	m.p=Vector3(-49,0,-15)+R.Hex.SHIFT
	body.position=Vector3(-49,0,-12)+R.Hex.SHIFT
	r.brain(i,.01,{1:body})
	assert(ai.target==1 and m.wind>0)
	body.position.z=R.Hex.SHIFT.z-9
	for tick in 600: r.brain(i,.025,{1:body})
	assert(ai.target==0 and m.walk and u.hp==120)
	# A miner at the silver face is detected; the hit cancels the lease.
	var seam=r.deposits.find([43,Vector3(-53,0,-21)+R.Hex.SHIFT])
	body.position=Vector3(-51.59,0,-21)+R.Hex.SHIFT
	m.p=Vector3(-49.6,0,-21)+R.Hex.SHIFT
	ai.timer=0.
	r.veins[seam]=[2,2]
	r.action(1,body,"gather",seam,1)
	assert(u.task and r.leases.has(seam))
	for tick in 100:
		r.brain(i,.025,{1:body})
		if not u.task: break
	assert(u.hp<120 and not u.task and not r.leases.has(seam) and not r.depleted.has(seam))
	r.assists[i][1]=r.now
	m.hp=0
	r.defeat(i)
	assert(u.bestiary[8]==1)
	assert(u.bestiary[2]==1 and ai.respawn>=240 and ai.respawn<=300)
	r.action(1,body,"gather",seam,1)
	assert(u.task)
	r.now+=u.task.duration+.1
	r.work_tick(1,body,r.routes)
	assert(43 in u.bag and r.veins[seam][0]==1 and not r.depleted.has(seam))
	r.brain(i,ai.respawn+.01,{1:body})
	assert(m.hp==350)
	var west_guard=r.mobs[west]
	body.position=west_guard.p+Vector3.BACK*2.
	west_guard.move_id=R.Threat.SHATTER
	west_guard.zone=R.Threat.area(26,west_guard.p,0.,r.routes,true)
	u.sp=60.
	u.roll=0.
	u.hp=120
	r.hurt(west_guard,u,body)
	assert(u.sp==45. and u.hp<120)
	body.position+=Vector3.RIGHT*3
	r.hurt(west_guard,u,body)
	assert(u.sp==45.)
	print("PASS shatter, patrol, mining reach, safe retreat, three shapes, undead XP, respawn")
	quit()
