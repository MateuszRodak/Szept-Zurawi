extends SceneTree
const Realm=preload("res://scripts/realm.gd")
func _initialize():
	var r=Realm.new()
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	assert(r.add(1,key,"Sakwa"))
	var u=r.users[1]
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
	assert(u.gear.size()==12 and u.bag.size()==30 and u.ranks[30]==4 and u.quality[30]==77)
	assert(u.stock[40]==1200 and u.knowledge["habitat:3"]==["-5,-5"])
	u.xp=1100
	r.recalc(u)
	var q=u.quality[30]
	assert(r.give(u,78,2))
	r.inventory(1,"swap",u.bag.find(78),41)
	assert(u.bag.size()==33 and u.quality[33]==q)
	r.upgrade(1,(78*45+44)*33+u.bag.find(78),u.smith_seq)
	assert(u.bag.size()==34 and u.ranks.back()==1)
	var restored=Realm.new()
	assert(restored.add(2,key,"Sakwa"))
	var back=restored.users[2]
	for field in ["bag","qty","gear","quality","ranks","stock","mastered"]:
		assert(back[field]==u[field],field)
	assert(r.give(u,1,u.bag.count(0)))
	r.take(u,1)
	r.inventory(1,"swap",45,1)
	assert(u.gear.back()==78)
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
	assert(u.bag==before and u.ranks.back()==9)
	print("PASS satchel, save, capacity, smaller swap, +8 plan")
	quit()
