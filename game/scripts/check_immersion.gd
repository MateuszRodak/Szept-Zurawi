extends SceneTree
const C=preload("res://scripts/catalog.gd")
const R=preload("res://scripts/realm.gd")
const T=preload("res://scripts/resources.gd")

func _initialize():
	run.call_deferred()

func run():
	assert(C.named(1,1)==C.D[1][0] and C.named(40,5)==C.D[40][0]+" ×5")
	var r=R.new()
	r.persistent=false
	var terrain=preload("res://scripts/regions.gd").new()
	root.add_child(terrain)
	terrain.routes=r.routes
	terrain.build(true)
	terrain.activate(2)
	r.setup()
	assert(r.add(1,"immersion","Próba"))
	var u=r.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	var body=preload("res://scripts/motor.gd").new()
	root.add_child(body)
	u.skills[0]=100
	u.kit[0]=61
	var seen=[]
	for i in r.deposits.size():
		var pair=r.deposits[i]
		if T.TYPES[pair[0]][0]!=0: continue
		var point=pair[1]
		assert(point not in seen)
		seen.append(point)
		body.position=point+T.outward(point)*1.4
		assert(r.routes.clear(body.position,body.position,.36),str(point))
		r.action(1,body,"gather",i,1)
		assert(u.task and u.task.node==i,str(point))
		r.stop_work(1)
		terrain.refresh_sites([i])
		var vein=terrain.chunks[R.Hex.region(point)].sources[i][0]
		assert(not vein.visible and vein.get_parent().get_node("Bedrock").visible)
	assert(seen.size()==r.groups.reduce(func(total,group): return total+group.size(),0))
	terrain.refresh_sites([])
	body.position=Vector3(0,0,-26)
	u.power=4
	for k in C.WEAPONS:
		var w=C.WEAPONS[k]
		assert(C.interval(k)>=w[2] and C.interval(k)-w[2]<=1./Engine.physics_ticks_per_second)
		assert(is_equal_approx(C.dps(k)*C.interval(k),(w[0].x+w[0].y)*.5))
		u.gear[0]=k
		u.quality[30]=0
		for j in 36:
			u.combo=j%3+1
			var heavy=j>=27
			var bonus=4+(15 if heavy else [0,2,5][j%3])
			u.attack={"weapon":k,"dir":0.,"target":0,"heavy":heavy}
			r.mobs[0].hp=1000
			r.strike(1,body)
			var mult=1.5 if r.events.back()[4] else 1.
			var hit=1000-r.mobs[0].hp
			assert(hit>=roundi((w[0].x+bonus)*mult) and hit<=roundi((w[0].y+bonus)*mult))
	print("PASS quantity, reachable mineral seams, depletion, six weapons and server strikes")
	quit()
