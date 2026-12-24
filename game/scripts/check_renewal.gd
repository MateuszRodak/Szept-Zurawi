extends SceneTree
class Trial extends "res://scripts/realm.gd":
	var success=true
	func roll_upgrade(_chance): return success

func _initialize():
	var server=Trial.new()
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	assert(server.add(1,key,"Łuna"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=server.POS[1]
	preload("res://scripts/test_progress.gd").at_step(u,5,3)
	u.xp=1100
	server.recalc(u)
	u.orders.fill(2)
	u.quality[30]=87
	assert(server.give(u,1,1,-52))
	var slot=u.bag.find(1)
	assert(server.give(u,1,1,99) and u.quality[slot]==-52)
	var pair=(42+30)*30+slot
	server.action(1,body,"upgrade",pair,u.smith_seq)
	assert(u.ranks[30]==1 and u.quality[30]==87 and u.quality[slot]==0)
	assert(server.give(u,1,1,-52))
	u.ranks[slot]=1
	server.success=false
	server.action(1,body,"upgrade",pair,u.smith_seq)
	assert(u.ranks[30]==1 and u.quality[30]==87 and not u.bag[slot])
	server.inventory(1,"swap",slot,30)
	assert(u.quality[slot]==87 and u.quality[30]==0)
	server.spawn_loot(1,body.position,[[8,1]])
	var q=u.loot[0][5]
	server.collect(1,body.position,u.loot[0][3])
	assert(u.quality[u.bag.find(8)]==q)
	assert(server.save_user(1))
	var next=Trial.new()
	assert(next.add(2,key,"Łuna"))
	var v=next.users[2]
	assert(v.quality==u.quality and v.ranks==u.ranks)
	for i in next.T.CLIENTS:
		assert(v.orders[i]==0 and v.requests[i]!=0)
	body.position=next.POS[3]
	next.action(2,body,"order",10*v.tickets[1]+1,3)
	assert(v.orders[1]==1 and v.requests[1]<0)
	var token=10*v.tickets[1]+1
	next.action(2,body,"order",token,3)
	assert(v.orders[1]==1)
	var enemy=-v.requests[1]-1
	next.count_hunt(v,(enemy+1)%3)
	assert(v.tallies[1]==0)
	for n in v.goals[1]: next.count_hunt(v,enemy)
	var gold=v.gold+v.payouts[1]
	next.action(2,body,"order",token,3)
	next.action(2,body,"order",token,3)
	assert(v.gold==gold and v.orders[1]==0 and v.requests[1]!=-enemy-1)
	body.position=next.POS[4]
	var item=v.requests[2]
	assert(next.give(v,item,v.goals[2]))
	next.action(2,body,"order",10*v.tickets[2]+2,4)
	next.action(2,body,"order",10*v.tickets[2]+2,4)
	assert(v.skills[2]>0 and item not in v.bag and v.orders[2]==0)
	var saved=JSON.parse_string(FileAccess.get_file_as_string(v.path))
	saved.erase("quality")
	var file=FileAccess.open(v.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(saved))
	file.close()
	assert(next.add(3,key,"Łuna"))
	assert(next.users[3].quality.count(0)==42 and next.users[3].ranks==v.ranks)
	assert(next.users[3].requests==v.requests and next.users[3].tickets==v.tickets)
	for k in next.C.WEAPONS:
		var low=next.C.damage_range(k,0,1,false,-100)
		var high=next.C.damage_range(k,0,1,false,100)
		assert(low.x>0 and high.x>low.x and high.y>low.y)
		assert(next.C.damage_range(k,9,1,false,100)==high+Vector2i(9,9))
	DirAccess.remove_absolute(v.path)
	body.free()
	print("PASS quality, merges, loot, migration, recurring deliveries and hunts, replay")
	quit()
