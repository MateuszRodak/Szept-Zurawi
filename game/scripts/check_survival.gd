extends SceneTree
const C=preload("res://scripts/catalog.gd")
func _initialize():
	run.call_deferred()

func run():
	var r=preload("res://scripts/realm.gd").new()
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	var path="user://hero-"+key.sha256_text()+".json"
	r.persistent=false
	assert(r.add(1,key,"Test"))
	var u=r.users[1]
	u.bag[1]=17
	u.qty[1]=4
	var old={"version":4}
	for field in ["title","gear","quests","bag","qty","chapter","xp","gold"]: old[field]=u[field]
	old.quests=old.quests.slice(0,6)
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	r.persistent=true
	assert(r.add(1,key,"Test"))
	u=r.users[1]
	assert(FileAccess.file_exists(path+".pre_survival") and u.gold==21 and u.qty[1]==1)
	u.hp=40
	u.satiety=66.5
	r.inventory(1,"use",1,17)
	var p=preload("res://scripts/motor.gd").new()
	p.position=r.mobs[0].p+Vector3.BACK
	r.hurt(r.mobs[0],u,p)
	assert(u.bandage==0 and u.hp<40)
	r.save_user(1)
	assert(r.add(1,key,"Test"))
	u=r.users[1]
	assert(26.<u.cd[3] and u.cd[3]<=27. and u.hp<40 and u.gold==21 and u.satiety==66.5)
	r.inventory(1,"use",1,17)
	assert(u.bandage==0)
	r.persistent=false
	for ext in ["",".pre_survival"]: DirAccess.remove_absolute(path+ext)
	u.hp=40
	r.sustain(1,5.)
	assert(u.hp==40)
	r.sustain(1,10.)
	assert(u.hp==46)
	u.satiety=10.
	r.sustain(1,300.)
	assert(u.hp==46)
	u.level=5
	u.gear[2]=9
	u.bag.fill(1)
	u.qty.fill(1)
	u.bag[0]=6
	r.inventory(1,"swap",0,30)
	assert(u.gear[0]==1 and u.gear[2]==9 and u.bag[0]==6)
	u.bag[0]=7
	r.inventory(1,"swap",0,30)
	assert(u.gear[0]==7 and u.bag[0]==1)
	u.bag[0]=6
	u.bag[1]=0
	u.qty[1]=0
	u.level=5
	r.inventory(1,"swap",0,30)
	assert(u.gear[0]==6 and u.gear[2]==0 and u.bag[1]==9 and u.bag[0]==7)
	for i in 200:
		for item in C.roll(1): assert(item[0] not in [17,19,20,21,22,33,34])
	print("PASS migration, cooldown, interruption, regen, swaps, goblin materials")
	var land=preload("res://scripts/terrain.gd").new()
	root.add_child(land)
	land.visible_world=true
	land.place("Birch",Vector3.ZERO,1.,0.)
	var camera=Camera3D.new()
	root.add_child(camera)
	root.add_child(p)
	land.observer=p
	p.position=Vector3(0,0,-1)
	camera.position=Vector3(0,1.3,3)
	for j in 18: await physics_frame
	assert(not land.fading.is_empty() and land.trees[0].visible)
	camera.position=Vector3(0,1.3,-4)
	for j in 20: await physics_frame
	assert(land.fading.is_empty() and land.trees[0].visible)
	print("PASS actual tree occlusion and restoration at same player distance")
	quit()
