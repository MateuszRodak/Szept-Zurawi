extends SceneTree
class Trial extends "res://scripts/realm.gd":
	var success=true
	func roll_upgrade(_chance): return success

func check_orders():
	var server=Trial.new()
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	var body=preload("res://scripts/motor.gd").new()
	assert(server.add(1,key,"Test"))
	var u=server.users[1]
	var fixture=preload("res://scripts/test_progress.gd")
	fixture.at_step(u,5,2)
	assert(server.give(u,46,25))
	u.stock[46]=100
	body.position=server.POS[4]
	server.action(1,body,"order",501,0)
	server.count_activity(u,"hunt",0)
	assert(not u.commissions and u.gold==0 and not server.order_ids(u,4))
	u.errands[4]=1
	var token=server.side_token(u,4)
	for n in 2: server.action(1,body,"errand",4,token)
	assert(server.events.filter(func(e): return "Odblokowano zlecenia" in str(e[1])).size()==1)
	assert(server.order_ids(u,4)==[501,502,503] and not server.order_ids(u,0))
	assert(server.order_ready(u,501))
	server.trade(1,"sell",u.bag.find(46),46)
	assert(not server.order_ready(u,501) and server.order_progress(u,501)==24)
	u.trust.fill(3)
	assert(server.give(u,46,26) and server.order_ready(u,103))
	var gold=u.gold
	server.action(1,body,"order",103,0)
	assert(u.gold==gold)
	for n in 2: server.action(1,body,"order",501,0)
	assert(u.gold==gold+38 and server.order_progress(u,501)==25 and u.stock[46]==100)
	server.action(1,body,"order",501,1)
	assert(u.gold==gold+76 and not server.order_ready(u,103))
	for n in 21: server.count_activity(u,"hunt",0)
	server.count_activity(u,"hunt",7)
	server.count_activity(u,"hunt",8)
	server.count_activity(u,"work",0)
	assert(server.order_progress(u,403)==2 and server.order_progress(u,401)==20)
	assert(server.save_user(1))
	var again=Trial.new()
	assert(again.add(2,key,"Test"))
	var v=again.users[2]
	assert(v.commissions==u.commissions and again.order_progress(v,208)==1)
	body.position=again.POS[3]
	for n in 2: again.action(2,body,"order",401,0)
	assert(v.gold==u.gold+60 and again.order_progress(v,401)==0 and again.order_progress(v,403)==2)
	assert(again.order_ticket(v,401)==1)
	for i in again.T.ORDERS:
		var row=again.T.ORDERS[i]
		var sample=u.duplicate(true)
		again.users[3]=sample
		if row.event=="deliver": assert(again.give(sample,row.target,row.goal))
		else:
			for n in row.goal: again.count_activity(sample,row.event,row.target)
		body.position=again.POS[row.owner]
		assert(again.order_ready(sample,i))
		again.persistent=false
		var serial=again.order_ticket(sample,i)
		for n in 2: again.action(3,body,"order",i,serial)
		assert(sample.gold==u.gold+row.gold and again.order_ticket(sample,i)==serial+1,str(i))
	body.free()
	print("PASS ",again.T.ORDERS.size()," contracts, one unlock, existing stock, sale, overlap, distance, counters, relog and replay")

func _initialize():
	if "--orders" in OS.get_cmdline_user_args():
		check_orders()
		quit()
		return
	var server=Trial.new()
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	assert(server.add(1,key,"Łuna"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=server.POS[1]
	preload("res://scripts/test_progress.gd").at_step(u,5,3)
	u.xp=1100
	server.recalc(u)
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
	assert(next.order_ids(v,3)==[401,402,403])
	body.position=next.POS[3]
	for n in 20: next.count_activity(v,"hunt",0)
	next.action(2,body,"order",401,0)
	assert(next.order_ticket(v,401)==1)
	var saved=JSON.parse_string(FileAccess.get_file_as_string(v.path))
	saved.erase("quality")
	var file=FileAccess.open(v.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(saved))
	file.close()
	assert(next.add(3,key,"Łuna"))
	assert(next.users[3].quality.count(0)==42 and next.users[3].ranks==v.ranks)
	assert(next.users[3].commissions==v.commissions)
	for k in next.C.WEAPONS:
		var low=next.C.damage_range(k,0,1,false,-100)
		var high=next.C.damage_range(k,0,1,false,100)
		assert(low.x>0 and high.x>low.x and high.y>low.y)
		assert(next.C.damage_range(k,9,1,false,100)==high+Vector2i(9,9))
	DirAccess.remove_absolute(v.path)
	body.free()
	print("PASS quality, merges, loot, migration, recurring deliveries and hunts, replay")
	quit()
