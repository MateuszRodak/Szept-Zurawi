extends SceneTree
const R=preload("res://scripts/realm.gd")
const C=R.C
const Q=R.Barnaba
const Forge=preload("res://scripts/forge.gd")
const Markers=preload("res://scripts/quest_markers.gd")
const HUD=preload("res://scripts/interface.gd")

func _initialize():
	run.call_deferred()

func run():
	var r=R.new()
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=r.routes
	world.activate(4)
	r.setup()
	var body=preload("res://scripts/motor.gd").new()
	root.add_child(body)
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(r.add(1,key,"Mewa"))
	assert(r.add(2,Crypto.new().generate_random_bytes(24).hex_encode(),"Sowa"))
	var u=r.users[1]
	var hud=HUD.new()
	hud.stats=u
	var markers=Markers.new()
	var enemy=r.mobs.find_custom(func(m): return m.get("postman",false))
	assert(enemy>=0 and R.Book.identify(r.mobs[enemy])==R.Book.POSTMAN)
	assert(not R.Book.members(u.species))
	var model=load("res://assets/"+R.FOES[r.mobs[enemy].kind]+".glb").instantiate()
	root.add_child(model)
	var rig=model.find_children("*","Skeleton3D",true,false)[0]
	preload("res://scripts/wreck.gd").uniform(rig)
	await process_frame
	await process_frame
	var cap=rig.find_children("*","BoneAttachment3D",true,false)[0].get_child(0).get_child(0)
	assert(cap.global_position.y>1.92 and cap.global_basis.y.y>0)
	model.queue_free()
	for p in Q.POINTS:
		var approach=Vector2i(p.x,p.z+1)
		assert(r.routes.grid.get_id_path(Vector2i(0,-210),approach).size()>1)
		assert(r.reachable(r.routes,p+Vector3.BACK,p))
	assert(C.PARCEL not in C.loot_table(2) and C.loot_table(R.Book.POSTMAN)[C.PARCEL]==1.)
	for k in Q.NEEDS: assert(r.give(u,k,Q.NEEDS[k]))
	var plan=Forge.plan(u,C.COURIER)
	for k in plan[1]: u.stock[k]+=1
	u.gold=50
	body.position=R.POS[1]+Vector3.BACK
	r.action(1,body,"craft",C.COURIER,u.revision)
	assert(C.COURIER not in u.bag and C.COURIER not in Forge.designs(u))
	r.action(1,body,"barnaba",0,0)
	assert(not u.barnaba)
	body.position=Q.POINTS[0]+Vector3.BACK
	for i in [0,1]:
		r.action(1,body,"barnaba",0,i)
		assert(u.barnaba==i+1 and not r.eligible_loot(u,C.PARCEL,1))
	markers.resolve(hud)
	assert(markers.goals.has_all(["wreck1","wreck2","wreck3"]))
	for j in [3,1,1,2]:
		body.position=Q.POINTS[j]+Vector3.BACK
		r.action(1,body,"barnaba",j,Q.SEARCH)
		if j!=2: assert(u.barnaba==Q.SEARCH)
	assert(r.add(1,key,"Mewa"))
	u=r.users[1]
	hud.stats=u
	assert(u.barnaba==Q.HUNT and u.clues==14)
	markers.resolve(hud)
	assert(C.PARCEL in markers.drops_by_variant[R.Book.POSTMAN] and C.PARCEL not in markers.drops_by_variant[2])
	r.assists[enemy]={1:r.now,2:r.now}
	r.mobs[enemy].hp=0
	r.defeat(enemy)
	assert(u.bag.count(C.PARCEL)==1 and C.PARCEL not in r.users[2].bag)
	assert(u.species[R.Book.POSTMAN]==1 and u.species[2]==0 and not r.eligible_loot(u,C.PARCEL,1))
	r.take(u,u.bag.find(C.PARCEL))
	assert(r.eligible_loot(u,C.PARCEL,1))
	r.spawn_loot(1,body.position,[[C.PARCEL,1]],R.Book.POSTMAN)
	assert(not r.eligible_loot(u,C.PARCEL,1,true))
	assert(r.collect(1,body.position,0))
	body.position=Q.POINTS[0]+Vector3.BACK
	r.action(1,body,"barnaba",0,Q.HUNT)
	assert(u.barnaba==Q.REPAIR and C.PARCEL not in u.bag and Q.ready(u))
	r.take(u,u.bag.find(C.WOOD))
	r.action(1,body,"barnaba",0,Q.REPAIR)
	assert(not Q.ready(u) and u.barnaba==Q.REPAIR)
	markers.resolve(hud)
	assert(C.WOOD in markers.goals and C.RESIN_WOOD not in markers.goals)
	assert(r.give(u,C.WOOD))
	var gold=u.gold
	var xp=u.xp
	for i in 2: r.action(1,body,"barnaba",0,Q.REPAIR)
	assert(u.barnaba==Q.DONE and u.bag.count(C.COURIER)==1 and not u.gear[C.Equipment.WINGS])
	assert(u.gold==gold+Q.GOLD and u.xp==mini(xp+Q.XP,C.threshold(2)))
	assert(r.add(1,key,"Mewa"))
	u=r.users[1]
	assert(u.barnaba==Q.DONE and C.COURIER in Forge.designs(u) and Q.near(u,body.position)<0)
	body.position=R.POS[1]+Vector3.BACK
	r.action(1,body,"craft",C.COURIER,u.revision)
	assert(u.bag.count(C.COURIER)==2 and u.gold==gold+Q.GOLD-plan[0])
	assert([1,"Wydano • −%d [coin]"%plan[0]] in r.events)
	for rank in range(3,9): assert(Forge.costs(C.COURIER,rank).size()==2)
	assert(C.attributes(C.COURIER,1).speed>C.attributes(C.COURIER,0).speed)
	var main=u.bag.find(C.COURIER)
	var second=u.bag.rfind(C.COURIER)
	var selection=(C.COURIER*u.ranks.size()+main)*u.bag.size()+second
	u.ranks[main]=3
	u.ranks[second]=3
	var dish=Forge.DISHES[0]
	assert(r.give(u,C.RESIN_WOOD))
	r.upgrade(1,selection,u.smith_seq)
	assert(u.bag.count(C.COURIER)==2 and C.RESIN_WOOD in u.bag)
	assert(r.give(u,dish))
	r.upgrade(1,selection,u.smith_seq)
	assert(u.bag.count(C.COURIER)==1 and C.RESIN_WOOD not in u.bag and dish not in u.bag)
	print("PASS Barnaba • reachability, quest stages, private loot, recovery, markers, save, one reward, forging and upgrades")
	hud.music.free()
	hud.free()
	markers.free()
	quit()
