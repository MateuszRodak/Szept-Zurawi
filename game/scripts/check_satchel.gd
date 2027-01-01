extends SceneTree
const Realm=preload("res://scripts/realm.gd")
class Success extends "res://scripts/realm.gd":
	func roll_upgrade(chance):
		assert(chance==50)
		return true

func _initialize():
	var server=Realm.new()
	server.persistent=false
	assert(server.add(9,"bag","Iwo"))
	var buyer=server.users[9]
	buyer.xp=480
	preload("res://scripts/test_progress.gd").at_step(buyer,4)
	buyer.gold=46
	server.recalc(buyer)
	server.trade(9,"buy",2,78)
	assert(78 in buyer.bag and buyer.gold==7)
	buyer.offer=[78,11,14]
	for k in [51,51,20]: assert(server.give(buyer,k))
	server.forge(9,"craft",78,buyer.revision)
	assert(buyer.bag.count(78)==1 and buyer.gold==7)
	buyer.stock[Realm.C.THICK_FUR]=1
	server.forge(9,"craft",78,buyer.revision)
	assert(buyer.bag.count(78)==2 and not buyer.gold and not buyer.stock[Realm.C.THICK_FUR])
	assert(server.give(buyer,40,5))
	var slot=buyer.bag.find(40)
	var code=Realm.C.stack_token(slot,40,5)
	var seq=buyer.smith_seq
	server.inventory(9,"discard",code-64,seq)
	assert(buyer.qty[slot]==5)
	server.inventory(9,"discard",code,seq)
	assert(not buyer.bag[slot])
	assert(server.give(buyer,40,5))
	server.inventory(9,"discard",code,seq)
	assert(buyer.qty[slot]==5)
	server.inventory(9,"discard",Realm.C.stack_token(buyer.bag.find(26),26,1),buyer.smith_seq)
	assert(26 in buyer.bag)
	print("PASS shop, fur recipe, storage, discard revision and quest protection")
	var r=Success.new()
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	assert(r.add(1,key,"Sakwa"))
	var u=r.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	# Recreate the previous layout in this isolated test character.
	var saved=JSON.parse_string(FileAccess.get_file_as_string(u.path))
	for field in ["gear","quality","ranks","mastered","stock"]: saved[field].pop_back()
	saved.erase("hex_map")
	saved.quality[30]=77
	saved.ranks[30]=4
	saved.stock[40]=1200
	saved.knowledge={"habitat:3":["-4,-1"]}
	var stream=FileAccess.open(u.path,FileAccess.WRITE)
	stream.store_string(JSON.stringify(saved))
	stream.close()
	assert(r.add(1,key,"Sakwa"))
	u=r.users[1]
	assert(u.gear.size()==Realm.C.SLOTS.size() and u.bag.size()==30 and u.ranks[30]==4 and u.quality[30]==77)
	assert(u.stock[40]==1200 and u.knowledge["habitat:3"]==["-5,-5"])
	u.xp=1100
	r.recalc(u)
	var q=u.quality[30]
	assert(r.give(u,78,2))
	r.inventory(1,"swap",u.bag.find(78),41)
	assert(u.bag.size()==33 and u.quality[33]==q)
	r.upgrade(1,(78*u.ranks.size()+44)*33+u.bag.find(78),u.smith_seq)
	assert(u.bag.size()==34 and u.ranks[u.bag.size()+Realm.C.Equipment.SATCHEL]==1)
	var restored=Realm.new()
	assert(restored.add(2,key,"Sakwa"))
	var back=restored.users[2]
	for field in ["bag","qty","gear","quality","ranks","stock","mastered"]:
		assert(back[field]==u[field],field)
	assert(r.give(u,1,u.bag.count(0)))
	r.take(u,1)
	r.inventory(1,"swap",45,1)
	assert(u.gear[Realm.C.Equipment.SATCHEL]==78)
	for i in range(2,6): r.take(u,i)
	var last=u.quality[33]
	r.inventory(1,"swap",45,1)
	assert(u.bag.size()==30 and u.ranks[1]==1 and u.quality[5]==last and u.quality[30]==q)
	u.ranks[1]=9
	u.mastered[78]=9
	r.inventory(1,"swap",1,41)
	assert(u.bag.size()==42 and Realm.Forge.plan(u,78).slice(2)==[8,256])
	assert(r.give(u,78))
	assert(r.give(u,1,u.bag.count(0)))
	var before=u.bag.duplicate()
	r.inventory(1,"swap",u.bag.find(78),53)
	assert(u.bag==before and u.ranks[u.bag.size()+Realm.C.Equipment.SATCHEL]==9)
	print("PASS satchel, save, capacity, smaller swap, +8 plan")
	quit()
