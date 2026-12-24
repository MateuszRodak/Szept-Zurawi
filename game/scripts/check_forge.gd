extends SceneTree

const Realm=preload("res://scripts/realm.gd")
const Forge=preload("res://scripts/forge.gd")

func _initialize():
	var server=Realm.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	var path="user://hero-"+key.sha256_text()+".json"
	assert(not FileAccess.file_exists(path))
	assert(server.add(1,key,"Próba"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=Realm.POS[1]
	# A pre-update v5 profile at the point where Ruta is already unlocked.
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	data.erase("offer")
	data.erase("locks")
	data.erase("revision")
	data.erase("mastered")
	data.gear[0]=8
	data.ranks[30]=4
	data.gold=40
	data.chapter=3
	preload("res://scripts/test_progress.gd").as_v5(data)
	data.xp=260
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	assert(server.add(1,key,"Próba"))
	u=server.users[1]
	var first=u.offer.duplicate()
	assert(first.size()==3 and u.gold==40)
	var categories=[]
	for k in first:
		var item=Realm.C.D[k]
		assert(item[2]<=3 and item[1] not in categories and Forge.RECIPES[k][2]<=3)
		categories.append(item[1])
	var cost=Forge.fee(u.level)
	var saved=FileAccess.get_file_as_string(path)
	assert(JSON.parse_string(saved).offer.map(func(k): return int(k))==first)
	u.path=path+"/unwritable"
	server.action(1,body,"reroll",cost,0)
	u.path=path
	assert(u.gold==40 and u.offer==first and u.revision==0)
	assert(u.mastered[8]==4 and Forge.plan(u,8)[2]==3 and Forge.plan(u,6)[2]==0)
	assert(FileAccess.get_file_as_string(path)==saved)
	body.position=Vector3.ZERO
	server.action(1,body,"reroll",cost,0)
	body.position=Realm.POS[1]
	server.action(1,body,"reroll",0,0)
	assert(u.gold==40 and u.offer==first)
	server.action(1,body,"reroll",cost,0)
	var second=u.offer.duplicate()
	assert(second.any(func(k): return k not in first))
	server.action(1,body,"reroll",cost,0)
	assert(u.gold==40-cost and u.offer==second and u.revision==1)
	var restart=Realm.new()
	assert(restart.add(2,key,"Próba"))
	u=restart.users[2]
	assert(u.gold==40-cost and u.offer==second and u.revision==1)
	u.offer=[11,12,14]
	restart.action(2,body,"pin_design",11,1)
	restart.action(2,body,"pin_design",11,1)
	assert(u.locks==1 and u.revision==2 and u.gold==40-cost)
	assert(restart.add(2,key,"Próba"))
	u=restart.users[2]
	assert(u.locks==1 and u.offer[0]==11)
	restart.action(2,body,"pin_design",14,2)
	restart.action(2,body,"pin_design",12,3)
	restart.action(2,body,"reroll",cost,4)
	assert(u.gold==40-cost and u.revision==4 and u.locks==7)
	restart.action(2,body,"pin_design",12,4)
	restart.action(2,body,"reroll",cost,5)
	assert(u.gold==40-2*cost and u.offer[0]==11 and u.offer[2]==14 and u.offer[1]!=12)
	assert(restart.give(u,19))
	restart.action(2,body,"craft",11,6)
	assert(11 in u.bag and 19 not in u.bag and u.gold==40-2*cost-4)
	u.gold=0
	restart.action(2,body,"reroll",cost,7)
	assert(u.revision==7 and u.gold==0 and u.locks==5)
	u.xp=1100
	preload("res://scripts/test_progress.gd").at_step(u,6)
	u.gold=40
	restart.recalc(u)
	assert(restart.give(u,25,2) and restart.give(u,37,2))
	restart.action(2,body,"craft",39,7)
	assert(39 not in u.bag and u.gold==40)
	u.offer=[39,8,14]
	restart.action(2,body,"craft",39,7)
	assert(39 in u.bag and 25 not in u.bag and 37 not in u.bag and u.gold==8)
	restart.inventory(2,"swap",u.bag.find(39),39)
	assert(u.gear[9]==39 and u.armor==1 and u.maxhp==176)
	u.offer=[8,11,14]
	u.gold=40
	u.stock[55]=7
	u.stock[52]=7
	assert(restart.give(u,55))
	var rev=u.revision
	for bad in [8,4008,3008]:
		restart.action(2,body,"craft",bad,rev)
		assert(u.stock[55]==7 and 55 in u.bag and u.gold==40 and u.revision==rev)
	u.stock[52]=8
	restart.action(2,body,"craft",3008,rev)
	var result=u.bag.find(8)
	assert(result>=0 and u.ranks[result]==3 and u.mastered[8]==4)
	assert(u.stock[55]==0 and u.stock[52]==0 and u.gold==29)
	u.stock[55]=8
	u.stock[52]=8
	restart.action(2,body,"craft",3008,rev)
	assert(u.gold==29 and u.stock[52]==8)
	for k in Forge.RECIPES:
		var slot=Realm.C.D[k][1]
		u.gear[slot]=k
		for rank in range(2,10):
			u.ranks[30+slot]=rank
			u.mastered[k]=rank-1
			assert(Forge.plan(u,k)[2]==0)
			u.mastered[k]=rank
			var plan=Forge.plan(u,k)
			assert(plan[2]==rank-1 and plan[3]==1<<(rank-1))
	body.free()
	DirAccess.remove_absolute(path)
	print("PASS locks, v5, first offer, write failure, range, cost, replay, reload, recipes, epic equipment")
	quit()
