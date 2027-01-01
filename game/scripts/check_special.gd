extends SceneTree
const R=preload("res://scripts/realm.gd")
func check_brake():
	var ids={}
	for spec in R.C.Skills.LIBRARY:
		assert(not ids.has(spec.id) and not R.C.Skills.effect(spec).contains("{"))
		ids[spec.id]=true
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(server.add(1,key,"Mewa"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=Vector3(0,0,4)
	var actors={1:body}
	u.peace=0.
	u.gear[1]=2
	server.recalc(u)
	var armor=u.armor
	assert(u.level==1 and armor>0 and u.special==0)
	server.action(1,body,"assign_special",R.C.BRAKE,0)
	server.action(1,body,"skill",1,0)
	server.apply_damage(u,1)
	assert(u.casting=="brake" and u.brake==0. and u.sp==80.)
	server.tick(1.,actors)
	assert(u.brake==10. and u.cd[1]==60. and u.speed_bonus==25 and u.armor==armor*.75)
	assert(R.modified_damage(20,false,u.fervor,u.brake)==27)
	assert(R.modified_damage(20,false,30.)==24)
	var base=R.C.build_stats(u.gear,u.ranks.slice(u.bag.size()),4,76,2)
	var boosted=R.C.build_stats(u.gear,u.ranks.slice(u.bag.size()),4,76,2,0,[],u.brake)
	assert(boosted.armor==base.armor*.75 and boosted.sacrifice==base.sacrifice)
	assert(boosted.rate==base.rate and boosted.extra<base.extra)
	server.action(1,body,"skill",0,0)
	assert(is_equal_approx(u.cd[0],R.C.WEAPONS[1][2]/1.25))
	assert(server.add(1,key,"Mewa"))
	u=server.users[1]
	assert(u.special==R.C.BRAKE and u.brake>8 and u.cd[1]>58 and u.armor==armor*.75)
	u.gear[1]=0
	server.recalc(u)
	assert(u.armor==0 and u.speed_bonus==25)
	u.gear[1]=2
	server.recalc(u)
	assert(u.armor==armor*.75)
	for i in 101: server.tick(.1,actors)
	assert(not u.brake and not u.speed_bonus and u.armor==armor and u.cd[1]>47)
	u.cd[1]=0.
	server.action(1,body,"skill",1,0)
	body.command=Vector2.LEFT
	server.tick(.1,actors)
	assert(u.cd[1]==18 and not u.brake and not u.casting)
	body.command=Vector2.ZERO
	u.cd[1]=0.
	server.action(1,body,"skill",1,0)
	server.tick(1.,actors)
	assert(u.brake>0.)
	server.enemy_damage(u,u.hp)
	assert(not u.brake and not u.speed_bonus and u.armor==armor)
	assert(server.add(1,key,"Mewa"))
	assert(not server.users[1].brake and server.users[1].cd[1]>58.)
	body.free()
	print("PASS library, assignment, damage, cadence, armor, reload, equipment, expiry, interruption and death")

func _initialize():
	if "--brake" in OS.get_cmdline_user_args():
		check_brake()
		quit()
		return
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(server.add(1,key,"Mewa"))
	var path=server.users[1].path
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	old.bestiary=[110,3,7]
	old.species=[100,3,0,0,10]
	old.quality[30]=100
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(1,key,"Mewa"))
	var u=server.users[1]
	assert(u.bestiary==[100,3,7,10,0,0,0,0,0,0,10,0] and u.quality[30]==100)
	assert(R.Book.damage(300,u.bestiary,4)==308 and R.Book.damage(100,u.bestiary,0)==107)
	var body=preload("res://scripts/motor.gd").new()
	u.peace=0.
	server.action(1,body,"assign_special",1,0)
	assert(u.special==0)
	u.xp=260
	u.level=2
	server.recalc(u)
	u.peace=1.
	server.action(1,body,"assign_special",1,0)
	assert(u.special==0)
	u.peace=0.
	server.action(1,body,"assign_special",1,0)
	server.action(1,body,"skill",1,0)
	assert(u.special==1 and u.fervor==0 and u.sp==70 and u.cd[1]==0.)
	server.tick(1.,{1:body})
	assert(u.fervor==0)
	server.tick(1.,{1:body})
	assert(u.fervor==30)
	assert(R.modified_damage(20,false,u.fervor)==24 and R.modified_damage(20,true,u.fervor)==36)
	assert(server.add(1,key,"Mewa"))
	u=server.users[1]
	assert(u.bestiary==[100,3,7,10,0,0,0,0,0,0,10,0] and u.special==1 and u.cd[1]>73 and u.fervor>28)
	u.peace=0.
	server.action(1,body,"assign_special",0,0)
	server.action(1,body,"skill",1,0)
	assert(u.special==0 and not u.attack and u.cd[1]>73)
	server.persistent=false
	for i in 310: server.tick(.1,{1:body})
	assert(u.fervor==0 and R.modified_damage(20,false,u.fervor)==20 and u.cd[1]>41)
	body.free()
	DirAccess.remove_absolute(path)
	var total=0
	for band in R.C.QUALITY_BANDS: total+=band[2]
	assert(total==1000000)
	seed(452)
	var bins=[0,0,0,0]
	for i in 1000000:
		var q=R.C.roll_quality()
		assert(q>=-100 and q<=100)
		if q<0: bins[0]+=1
		if q>80: bins[1]+=1
		if q>95: bins[2]+=1
		if q==100: bins[3]+=1
	assert(abs(bins[0]-660000)<3000 and abs(bins[1]-2000)<220 and abs(bins[2]-100)<40 and bins[3] in range(1,25))
	print("PASS migration, assignment, expiry, cooldown and quality ",bins)
	quit()
