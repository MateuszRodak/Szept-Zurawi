extends SceneTree
const R=preload("res://scripts/realm.gd")
func check_casts():
	var ui=preload("res://scripts/interface.gd")
	assert(ui.countdown(59.3)=="60" and ui.countdown(4.21)=="4,3" and ui.countdown(.01)=="0,1")
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(server.add(1,key,"Próba"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=Vector3(0,0,4)
	var actors={1:body}
	assert(server.give(u,17))
	var slot=u.bag.find(17)
	u.hp=40
	u.peace=60.
	for seconds in [10.,20.,60.]:
		assert(is_equal_approx(R.C.cast_cooldown(u,seconds,true),seconds*.3))
	server.action(1,body,"use",slot,17)
	body.facing=1.5
	server.tick(1.,actors)
	assert(u.bandage==1.5 and u.hp==40 and u.cd[3]==0.)
	body.command=Vector2.LEFT
	server.tick(.1,actors)
	assert(not u.bandage and u.hp==40 and u.cd[3]==27.)
	assert(server.events.count([1,"Przerwano opatrywanie ran"])==1)
	assert(server.add(1,key,"Próba"))
	u=server.users[1]
	assert(u.cd[3]>26. and u.cd[3]<=27. and u.cd_span[3]==27.)
	body.command=Vector2.ZERO
	server.sustain(1,3.)
	assert(u.hp==40)
	u.cd[3]=0.
	server.action(1,body,"use",slot,17)
	var wolf=server.mobs[0]
	wolf.yaw=0.
	server.begin_enemy_attack(0,0)
	body.position=wolf.p+Vector3.BACK
	server.hurt(wolf,u,body)
	assert(u.hp<40 and not u.bandage and u.cd[3]==27.)
	var after=u.hp
	server.sustain(1,3.)
	assert(u.hp==after)
	u.cd[3]=0.
	server.action(1,body,"use",slot,17)
	server.apply_damage(u,0)
	assert(u.bandage==2.5)
	u.cooldown_reduction=.2
	server.apply_damage(u,1)
	assert(not u.bandage and is_equal_approx(u.cd[3],21.6))
	server.apply_damage(u,1)
	assert(server.events.count([1,"Przerwano opatrywanie ran"])==3)
	u.cd[3]=0.
	u.cooldown_reduction=0.
	u.peace=60.
	body.position=Vector3(0,0,4)
	var before=u.hp
	server.action(1,body,"use",slot,17)
	body.facing=-1.
	server.tick(2.5,actors)
	assert(u.hp==before+36 and u.cd[3]==90. and not u.bandage)
	assert(server.add(1,key,"Próba"))
	u=server.users[1]
	assert(u.cd[3]>89. and u.cd[3]<=90. and u.cd_span[3]==90.)
	u.xp=260
	u.completed=[0,1]
	server.recalc(u)
	u.special=1
	body.position=Vector3(26,0,-24)
	server.action(1,body,"skill",1,0)
	server.tick(.9,actors)
	body.command=Vector2.UP
	server.tick(.1,actors)
	assert(not u.fervor and not u.lock and not u.pose and u.cd[1]==22.5)
	body.command=Vector2.ZERO
	u.cd[1]=0.
	server.action(1,body,"skill",1,0)
	server.tick(2.,actors)
	assert(u.fervor==30. and u.cd[1]==75.)
	body.free()
	DirAccess.remove_absolute(u.path)
	print("PASS movement, camera, enemy hit, other damage, cooldown modifier, reload, bandage and fervor outcomes")
	return true

func check_removal():
	var server=R.new()
	var db=server.characters
	db.folder="user://trial-"+Crypto.new().generate_random_bytes(12).hex_encode()+"/"
	assert(DirAccess.make_dir_absolute(db.folder)==OK)
	var a=Crypto.new().generate_random_bytes(24).hex_encode()
	var b=Crypto.new().generate_random_bytes(24).hex_encode()
	var config=ConfigFile.new()
	config.set_value("game","selected","Mewa")
	config.set_value("game","profiles",{"Mewa":a,"Żuraw":b})
	config.set_value("game","records",{"Mewa":[0,[],1,""],"Żuraw":[0,[],1,""]})
	for section in ["plans","tracking","blueprints","variants","quick","guides"]:
		var token=section in ["quick","guides"]
		config.set_value(section,a if token else "Mewa",1)
		config.set_value(section,b if token else "Żuraw",2)
	assert(db.write(config))
	assert(server.add(1,a,"Mewa") and server.add(2,b,"Żuraw"))
	server.users[1].xp=755
	assert(server.save_user(1))
	var path=db.hero_path(a)
	var other=db.hero_path(b)
	var world=db.folder+"valley-resources-v1.json"
	for suffix in db.SAVE_SUFFIXES:
		if suffix: assert(DirAccess.copy_absolute(path,path+suffix)==OK)
	assert(DirAccess.copy_absolute(other,world)==OK)
	var unchanged=FileAccess.get_file_as_bytes(other)
	assert(not db.preview(3,server.users,a,"Mewa"))
	server.users.erase(1)
	assert(not db.preview(2,server.users,a,"Mewa"))
	assert(not db.preview(3,server.users,b,"Mewa"))
	assert(not db.preview(3,server.users,"","Mewa"))
	assert(db.preview(3,server.users,a,"Mewa")==R.C.level(755))
	assert(not db.remove(4,server.users,"Mewa"))
	assert(not db.remove(3,server.users,"mewa") and FileAccess.file_exists(path))
	assert(db.preview(3,server.users,a,"Mewa") and server.add(1,a,"Mewa"))
	assert(not db.remove(3,server.users,"Mewa"))
	server.users.erase(1)
	# Another writer holds the registry. A failed operation must preserve every save.
	assert(DirAccess.make_dir_absolute(db.registry()+".lock")==OK)
	assert(db.preview(3,server.users,a,"Mewa") and not db.remove(3,server.users,"Mewa"))
	assert(not db.write(config))
	assert(DirAccess.remove_absolute(db.registry()+".lock")==OK)
	assert(DirAccess.copy_absolute(path,path+".removing")==OK)
	assert(db.preview(3,server.users,a,"Mewa") and not db.remove(3,server.users,"Mewa"))
	for suffix in db.SAVE_SUFFIXES: assert(FileAccess.file_exists(path+suffix))
	assert(DirAccess.remove_absolute(path+".removing")==OK)
	assert(db.preview(3,server.users,a,"Mewa"))
	assert(db.remove(3,server.users,"Mewa") and not db.remove(3,server.users,"Mewa"))
	assert(not db.write(config))
	config=ConfigFile.new()
	assert(config.load(db.registry())==OK)
	assert(config.get_value("game","profiles")=={"Żuraw":b})
	assert(config.get_value("game","selected")=="Żuraw" and not config.get_value("game","records").has("Mewa"))
	for section in ["plans","tracking","blueprints","variants","quick","guides"]:
		var token=section in ["quick","guides"]
		assert(not config.has_section_key(section,a if token else "Mewa"))
		assert(config.get_value(section,b if token else "Żuraw")==2)
	for suffix in db.SAVE_SUFFIXES:
		assert(not FileAccess.file_exists(path+suffix) and not FileAccess.file_exists(path+suffix+".removing"))
	assert(FileAccess.get_file_as_bytes(other)==unchanged and FileAccess.get_file_as_bytes(world)==unchanged)
	server.users.erase(2)
	assert(db.preview(3,server.users,b,"Żuraw") and db.remove(3,server.users,"Żuraw"))
	config=ConfigFile.new()
	assert(config.load(db.registry())==OK and config.get_value("game","profiles").is_empty())
	assert(config.get_value("game","selected")=="")
	for file in [world,db.registry(),db.folder]: assert(DirAccess.remove_absolute(file)==OK)
	print("PASS exact name, ownership, active sessions, replay, stale client, private data, backups, other hero and world, last character")
	return true

func _initialize():
	if "--removal" in OS.get_cmdline_user_args():
		assert(check_removal())
		quit()
		return
	if "--casts" in OS.get_cmdline_user_args():
		assert(check_casts())
		quit()
		return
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
		assert((u.pose==4)==(mode=="turn") and not u.fervor)
		assert(u.cd[1]==0. if mode=="turn" else 22.3<u.cd[1] and u.cd[1]<=22.5)
		if mode=="dodge": assert(u.roll>0)
		if mode=="attack": assert(u.attack)
	body.free()
	print("PASS cast, regen, seal, migration and style knowledge")
	quit()
