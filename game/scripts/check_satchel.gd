extends SceneTree
const Realm=preload("res://scripts/realm.gd")
func _initialize():
	var r=Realm.new()
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	assert(r.add(1,key,"Sakwa"))
	var u=r.users[1]
	u.xp=1100
	r.recalc(u)
	var q=u.quality[30]
	assert(r.give(u,78,2))
	r.inventory(1,"swap",u.bag.find(78),41)
	assert(u.bag.size()==33 and u.quality[33]==q)
	r.upgrade(1,(78*45+44)*33+u.bag.find(78),u.smith_seq)
	assert(u.bag.size()==34 and u.ranks.back()==1)
	assert(r.give(u,1,u.bag.count(0)))
	r.take(u,1)
	r.inventory(1,"swap",45,1)
	assert(u.gear.back()==78)
	for i in range(2,6): r.take(u,i)
	var last=u.quality[33]
	r.inventory(1,"swap",45,1)
	assert(u.bag.size()==30 and u.ranks[1]==1 and u.quality[5]==last and u.quality[30]==q)
	print("PASS satchel")
	quit()
