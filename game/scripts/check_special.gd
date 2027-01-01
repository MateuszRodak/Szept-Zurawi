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
	assert(u.brake==20. and u.cd[1]==60. and u.speed_bonus==25 and u.armor==armor*.75)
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
	assert(u.special==R.C.BRAKE and u.brake>18 and u.cd[1]>58 and u.armor==armor*.75)
	u.gear[1]=0
	server.recalc(u)
	assert(u.armor==0 and u.speed_bonus==25)
	u.gear[1]=2
	server.recalc(u)
	assert(u.armor==armor*.75)
	for i in 110: server.tick(.1,actors)
	assert(u.brake>8 and u.speed_bonus==25)
	for i in 91: server.tick(.1,actors)
	assert(not u.brake and not u.speed_bonus and u.armor==armor and u.cd[1]>37)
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

func hit_interval(with_buff):
	var server=R.new()
	server.persistent=false
	assert(server.add(1,"probe","Mewa"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	var wolf=server.mobs[0]
	body.position=wolf.home+Vector3.BACK*2
	body.facing=PI
	for enemy in server.mobs: enemy.wind=100.
	if with_buff:
		u.gear[R.C.Equipment.WINGS]=R.C.COURIER
		server.action(1,body,"judgment",0,0)
		u.crit=100 # Force the wing-tip flash event on each successful hit.
	var hits=[]
	var wind=0.
	var hz=Engine.physics_ticks_per_second
	for frame in 2*hz:
		if not u.cd[0]:
			server.action(1,body,"skill",0,0)
			wind=u.attack.wind
		var hp=wolf.hp
		server.tick(1./hz,{1:body})
		if wolf.hp<hp: hits.append(frame)
		if hits.size()==2: break
	assert(hits.size()==2)
	if with_buff: assert(u.critical_serial==2)
	var elapsed=float(hits[1]-hits[0])/hz
	assert(is_equal_approx(elapsed,R.C.interval(1,u.speed_bonus)))
	body.free()
	return [elapsed,wind]

func check_judgment():
	var normal=hit_interval(false)
	var fast=hit_interval(true)
	assert(fast[0]<normal[0] and is_equal_approx(normal[1]/fast[1],1.78))
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(server.add(1,key,"Mewa"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=Vector3(0,0,4)
	var actors={1:body}
	var slot=R.C.JUDGMENT_SLOT
	u.gear[0]=0
	u.quality[u.bag.size()]=0
	server.action(1,body,"judgment",0,0)
	assert(not u.judgment and not u.cd[slot] and u.sp==100.)
	u.gear[R.C.Equipment.WINGS]=R.C.COURIER
	server.action(1,body,"judgment",0,0)
	assert(u.judgment==180. and u.cd[slot]==30. and u.focus<0 and u.sp==100.)
	assert(server.add(1,key,"Mewa"))
	u=server.users[1]
	assert(u.judgment>179 and u.cd[slot]>29 and u.speed_bonus==78 and u.crit==21)
	assert(R.modified_damage(100,true,0.,0.,u.judgment)==195)
	assert(R.modified_damage(100,false,0.,0.,u.judgment)==100)
	u.gear[0]=1
	u.gear[R.C.D[R.C.WALKER_BOOTS][1]]=R.C.WALKER_BOOTS
	server.recalc(u)
	server.tick(29.,actors)
	assert(is_equal_approx(body.movement_scale,1.35))
	var prev=u.judgment
	server.action(1,body,"judgment",0,0)
	assert(u.judgment==prev)
	body.position=Vector3(19,2,152)
	for enemy in server.mobs: enemy.wind=500.
	server.tick(1.,actors)
	assert(u.judgment>149 and not u.cd[slot])
	server.action(1,body,"judgment",0,0)
	assert(u.judgment==180 and u.cd[slot]==30 and u.speed_bonus==78 and u.movement_bonus==35 and u.crit==21)
	u.brake=20.
	server.recalc(u)
	assert(u.speed_bonus==103 and u.crit==21)
	server.tick(20.,actors)
	assert(u.speed_bonus==78 and not u.brake)
	server.tick(160.,actors)
	assert(not u.judgment and u.speed_bonus==3 and u.movement_bonus==15 and u.crit==6)
	server.action(1,body,"judgment",0,0)
	server.apply_damage(u,u.hp)
	assert(not u.judgment and u.speed_bonus==3 and u.cd[slot]==30.)
	assert(server.add(1,key,"Mewa") and not server.users[1].judgment and server.users[1].cd[slot]>29.)
	body.free()
	print("PASS judgment duration, save, cooldown, refresh, gear, brake, travel, critical, expiry, death. Hit intervals ",normal," -> ",fast)

func _initialize():
	if "--judgment" in OS.get_cmdline_user_args():
		check_judgment()
		quit()
		return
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
