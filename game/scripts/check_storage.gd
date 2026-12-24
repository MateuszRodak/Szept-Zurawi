extends SceneTree
const R=preload("res://scripts/realm.gd")
func _initialize():
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	var path="user://hero-"+key.sha256_text()+".json"
	assert(not FileAccess.file_exists(path))
	assert(server.add(1,key,"Test"))
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	old.erase("stock")
	old.erase("stock_seq")
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(1,key,"Test"))
	var u=server.users[1]
	for k in [1,17,18,26,61,19,21,38,44,55]: assert(server.give(u,k))
	for i in 5:
		assert(server.give(u,40,200))
		server.transfer(1,0,0,i)
		assert(u.stock[40]==200*(i+1))
	for k in [1,17,18,26,61]:
		server.transfer(1,k,1,5)
		assert(k in u.bag and u.stock[k]==0)
	server.transfer(1,40,-27,5)
	server.transfer(1,40,-27,5)
	assert(u.stock[40]==973 and u.bag.count(40)==2)
	server.transfer(1,40,26,6)
	assert(u.stock[40]==999 and u.bag.count(40)==1)
	server.transfer(1,40,-600,7)
	assert(u.stock[40]==999 and u.stock_seq==7)
	u.path=path+"/fail"
	server.transfer(1,40,-2,7)
	assert(u.stock[40]==999)
	u.path=path
	assert(server.add(1,key,"Test"))
	u=server.users[1]
	var draft=server.manufacture(u,0,10)
	assert(draft.stock[40]==990 and 40 not in draft.bag and 54 in draft.bag)
	assert(u.stock[40]==999 and 40 in u.bag)
	assert(53 in server.manufacture(u,4,1).bag)
	assert(51 in server.manufacture(u,6,1).bag)
	server.produce(1,R.MEALS[1],1,"Test")
	assert(31 in u.bag and u.stock[21]==0 and u.stock[38]==0)
	u.xp=300
	u.gold=40
	preload("res://scripts/test_progress.gd").at_step(u,3)
	u.offer=[11,12,14]
	server.recalc(u)
	server.forge(1,"craft",11,0)
	assert(11 in u.bag and u.stock[19]==0)
	DirAccess.remove_absolute(path)
	print("PASS storage migration, 1000 ore, protected items, replay, full bag, write failure, reload, processing, food and forge")
	quit()
