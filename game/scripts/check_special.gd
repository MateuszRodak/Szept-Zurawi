extends SceneTree
const R=preload("res://scripts/realm.gd")
func _initialize():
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
	server.recalc(u)
	u.peace=1.
	server.action(1,body,"assign_special",1,0)
	assert(u.special==0)
	u.peace=0.
	server.action(1,body,"assign_special",1,0)
	server.action(1,body,"skill",1,0)
	assert(u.special==1 and u.fervor==0 and u.sp==70 and u.cd[1]==75)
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
