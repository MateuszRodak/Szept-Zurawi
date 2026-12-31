extends SceneTree
const R=preload("res://scripts/realm.gd")
func _initialize():
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(server.add(1,key,"Próba"))
	var path=server.users[1].path
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	old.erase("style_lore")
	old.erase("egg_lore")
	old.bestiary=[0,0,500,0,0,8,200,49]
	old.orb_open=1
	old.orb=75
	old.orb_xp=30
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(1,key,"Próba"))
	var u=server.users[1]
	assert(u.orb==75 and u.orb_xp==30 and u.style_lore.guard==-1 and u.style_lore.riposte==-1)
	assert(not R.Threat.known(u,21) and R.Threat.known(u,R.Threat.RIPOSTE))
	u.style_lore.trip=174
	u.bestiary[7]=1800
	var mob=server.mobs.find_custom(func(m): return m.kind==8)
	assert(mob>=0)
	server.assists[mob][1]=server.now
	server.defeat(mob)
	assert(u.style_lore.trip==174)
	assert(not R.Threat.known(u,21))
	var point=server.mobs[mob].p
	server.spawn_loot(1,point,[[R.Threat.STYLE_EGGS[21],1]],R.Book.identify(server.mobs[mob]))
	server.collect(1,point,0)
	assert(server.add(1,key,"Próba") and R.Threat.known(server.users[1],21))
	DirAccess.remove_absolute(path)
	server.persistent=false
	assert(server.add(1,key,"Próba"))
	u=server.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,13)
	var body=preload("res://scripts/motor.gd").new()
	body.position=R.POS[5]
	server.give(u,R.C.SEAL)
	server.action(1,body,"seal_quest",0,0)
	var maxhp=u.maxhp
	server.inventory(1,"use",u.bag.find(R.C.SEAL),R.C.SEAL)
	assert(u.seal_quest==3 and not u.orb_open)
	server.action(1,body,"seal_quest",0,0)
	assert(u.seal_quest==3 and not u.orb_open)
	server.action(1,body,"seal_quest",3,0)
	assert(u.seal_quest==2 and u.orb_open and not u.orb and u.maxhp==maxhp)
	u.hp=maxhp-1
	u.peace=0
	server.sustain(1,3.)
	assert(is_equal_approx(u.satiety,100.-3./45.-10./maxhp))
	var before=u.satiety
	server.sustain(1,3.)
	assert(is_equal_approx(u.satiety,before-3./45.))
	u.xp=260
	server.recalc(u)
	u.special=1
	body.position=Vector3(26,0,-24)
	for mode in ["move","jump","dodge","attack","turn"]:
		u.lock=0.
		u.sp=100.
		u.cd.fill(0.)
		u.attack={}
		body.command=Vector2.ZERO
		body.jump=false
		server.action(1,body,"skill",1,0)
		assert(u.pose==4)
		match mode:
			"move": body.command=Vector2.UP
			"jump": body.jump=true
			"dodge": server.action(1,body,"skill",2,0)
			"attack": server.action(1,body,"skill",0,0)
			"turn": body.facing=1.
		server.tick(.1,{1:body})
		assert((u.pose==4)==(mode=="turn") and u.cd[1]>74 and not u.fervor)
		if mode=="dodge": assert(u.roll>0)
		if mode=="attack": assert(u.attack)
	body.free()
	print("PASS cast, regen, seal, migration and style knowledge")
	quit()
