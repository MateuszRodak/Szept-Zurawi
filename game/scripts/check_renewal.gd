extends SceneTree
class Trial extends "res://scripts/realm.gd":
	var success=true
	func roll_upgrade(_chance): return success

const O=preload("res://scripts/commissions.gd")
const Fixture=preload("res://scripts/test_progress.gd")

func check_pool(server,u):
	var gen=server.generator
	gen.rng.seed=1217
	var fresh=gen.options(gen.pool(u))
	assert(fresh.keys()==[1] and gen.draw(fresh,1).goals[0].event=="survey")
	assert(server.give(u,46,150))
	assert(gen.pool(u).all(func(c): return c.event=="survey"))
	Fixture.at_step(u,5,3)
	for j in 5: Fixture.learn(u,j)
	u.species[0]=1
	var limited=gen.pool(u)
	assert(limited.any(func(c): return c.event=="gather" and c.target==46))
	assert(not limited.any(func(c): return c.event=="variant" and c.target!=0))
	assert(not limited.any(func(c): return c.event in ["species","rare","mine","cook","smelt"]))
	u.species.fill(1)
	u.xp=1100
	server.recalc(u)
	assert(not gen.pool(u).any(func(c): return c.event=="variant" and c.target==6))
	for i in O.C.D.size():
		if O.C.material(i): server.learn_material(u,i)
	u.regions=range(O.Hex.CELLS.size())
	assert(not gen.pool(u).any(func(c): return c.event=="mine" and c.target==43))
	u.skills.fill(O.T.threshold(0,10))
	for i in gen.sites.size():
		if gen.sites[i][1]==4: server.learn_material(u,O.C.FISH,"site:"+str(i))
	var pool=gen.pool(u)
	for event in O.BANDS: assert(pool.any(func(c): return c.event==event),event)
	var wolf=pool.filter(func(c): return c.event=="variant" and c.target==0).front()
	var unicorn=pool.filter(func(c): return c.event=="variant" and c.target==10).front()
	assert(wolf.factor>unicorn.factor*5)
	var all=gen.options(pool)
	var hits=[0,0,0]
	var partial=0
	for i in 20000:
		hits[gen.pick_tier(all)-1]+=1
		if gen.pick_tier({1:{},2:{}})==1: partial+=1
	for i in 3: assert(absi(hits[i]-O.WEIGHTS[i]*200)<330)
	assert(absi(partial-5000)<330)
	print("PASS weights ",hits," reduced I/II ",partial,"/",20000-partial)
	var shown=[0,0,0]
	var seen={}
	for i in 750:
		var row=gen.draw(all,1)
		var tier=row.tier
		assert(row.goals.size() in ([3,4] if tier==3 else [1]))
		assert(absi(row.gold-O.PAY_PERCENT[tier-1])<=6 and not row.ready)
		var parts=[]
		var tags=[]
		for g in row.goals:
			var tag=g.event+str(g.target)
			assert(g.done==0 and g.total>0 and tag not in tags)
			tags.append(tag)
			parts.append(O.label(g)+" ×"+str(g.total))
		if shown[tier-1]<5 and not seen.has(str(tags)):
			seen[str(tags)]=true
			shown[tier-1]+=1
			print("EX ",tier," | "," + ".join(parts)," | ",row.gold)
	assert(shown==[5,5,5])
	print("PASS progression, access, known species and recipes, 750 valid draws")

func check_orders():
	var server=Trial.new()
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	var body=preload("res://scripts/motor.gd").new()
	assert(server.add(1,key,"Test") and server.add(2,"other","Other"))
	var u=server.users[1]
	check_pool(server,server.users[2])
	Fixture.at_step(u,5,2)
	Fixture.learn(u,2)
	assert(server.give(u,46,150))
	u.stock[46]=100
	body.position=server.POS[4]
	server.action(1,body,"order",4,1)
	assert(not u.order_book.rows)
	u.errands[4]=1
	var token=server.side_token(u,4)
	for n in 2: server.action(1,body,"errand",4,token)
	assert(server.events.filter(func(e): return "Odblokowano zlecenia" in str(e[1])).size()==1)
	assert(u.order_book.rows.keys()==[4] and u.order_book.rows[4].goals[0].done==0)
	var original=u.order_book.rows[4].duplicate(true)
	u.trust.fill(3)
	u.species[0]=1
	assert(server.generator.fill(u))
	assert(server.save_user(1))
	assert(u.order_book.rows.size()==5 and u.order_book.rows[4]==original)
	var book=u.order_book
	book.install(4,O.offer(3,[O.objective("gather",46,15),O.objective("loot",23,2),O.objective("survey",0,2)],118,3))
	book.install(0,O.offer(1,[O.objective("gather",46,100)],103,11))
	book.install(2,O.offer(2,[O.objective("cook",31,18)],108,1))
	u.gold+=50
	server.trade(1,"buy",4,31)
	assert(31 in u.bag and book.rows[2].goals[0].done==0)
	server.transfer(1,46,-7,u.stock_seq)
	assert(u.stock[46]==93 and book.rows[4].goals[0].done==0)
	server.trade(1,"sell",u.bag.find(46),46)
	var slot=u.bag.find(46)
	server.inventory(1,"discard",server.C.stack_token(slot,46,u.qty[slot]),u.smith_seq)
	assert(46 not in u.bag)
	server.spawn_loot(1,Vector3.ZERO,[[46,8]])
	server.collect(1,Vector3.ZERO,0)
	assert(book.rows[4].goals[0].done==0)
	server.spawn_loot(1,Vector3.ZERO,[[23,1]],1)
	u.order_delta[1]=O.offer(2,[O.objective("loot",23,5)],110,7)
	assert(server.save_user(1))
	server.collect(1,Vector3.ZERO,0)
	assert(book.rows[1].goals[0].done==0 and book.rows[4].goals[1].done==1)
	server.spawn_loot(1,Vector3.ZERO,[[23,2]],1)
	server.collect(1,Vector3.ZERO,0)
	assert(book.rows[1].goals[0].done==2 and book.rows[4].goals[1].done==2)
	book.explore(u,0,"0,0")
	book.explore(u,0,"1,0")
	book.explore(u,0,"1,0")
	assert(book.rows[4].goals[2].done==1)
	book.record(u,"gather",46,15)
	assert(server.save_user(1))
	server.trade(1,"sell",u.bag.find(46),46)
	assert(book.rows[4].goals[0].done==15 and book.rows[0].goals[0].done==15)
	var again=Trial.new()
	var saved_rows=JSON.parse_string(FileAccess.get_file_as_string(u.path)).commissions
	var decoded=O.Journal.new()
	assert(again.generator.restore(decoded,saved_rows) and decoded.rows==book.rows,str(saved_rows))
	assert(again.add(3,key,"Test"))
	var v=again.users[3]
	assert(v.order_book.rows==book.rows and not v.order_book.rows[4].ready)
	v.order_book.explore(v,0,"0,0")
	v.order_book.explore(v,0,"1,0")
	assert(not v.order_book.rows[4].ready)
	v.order_book.explore(v,0,"2,0")
	assert(v.order_book.rows[4].ready and again.save_user(3))
	assert(server.add(4,key,"Test"))
	var resumed=server.users[4]
	assert(resumed.order_book.rows[4].ready)
	var gold=resumed.gold
	body.position=server.POS[3]
	server.action(4,body,"order",4,3)
	assert(resumed.gold==gold and not server.generator.nearby(resumed,Vector3(0,0,120),server.POS))
	body.position=server.POS[4]
	var live_path=resumed.path
	resumed.path=live_path+"/failed-write"
	server.action(4,body,"order",4,3)
	assert(resumed.gold==gold and resumed.order_book.rows[4].ready and resumed.order_book.rows[4].ticket==3)
	resumed.path=live_path
	for n in 2: server.action(4,body,"order",4,3)
	assert(resumed.gold==gold+118 and resumed.qty==v.qty and resumed.bag==v.bag)
	assert(resumed.order_book.rows[4].ticket==4 and not resumed.order_book.rows[4].ready)
	assert(resumed.order_book.rows[4].goals.all(func(g): return g.done==0))
	assert(resumed.order_book.rows[0]==book.rows[0])
	assert(again.add(5,key,"Test") and again.users[5].order_book.rows==resumed.order_book.rows)
	var old=JSON.parse_string(FileAccess.get_file_as_string(v.path))
	old.version=9
	old.erase("regions")
	old.species[6]=1
	old.commissions={"501":[0,3],"401":[5,0],"402":[18,1],"403":[4,0]}
	var file=FileAccess.open(v.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(again.add(6,key,"Test"))
	var migrated=again.users[6].order_book
	assert(migrated.rows.size()==5 and migrated.rows[3].ready and migrated.rows[3].gold==85)
	assert(not migrated.rows[4].ready and 1 in again.users[6].regions)
	var indexed=O.Journal.new()
	var probe={"order_delta":{}}
	for i in 5000: indexed.install(10+i,O.offer(1,[O.objective("gather",46,120)],100,1))
	indexed.install(5011,O.offer(2,[O.objective("variant",0,50)],110,1))
	indexed.record(probe,"variant",0)
	assert(probe.order_delta.size()==1 and probe.order_delta.has(5011))
	body.free()
	print("PASS unlock, multiple owners, new actions only, distant NPC, no consumption, reply replay, restart, migration and indexed dispatch")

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
	var pair=(u.ranks.size()+30)*30+slot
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
	assert(v.order_book.rows.size()==next.LINES.size())
	var saved=JSON.parse_string(FileAccess.get_file_as_string(v.path))
	saved.erase("quality")
	var file=FileAccess.open(v.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(saved))
	file.close()
	assert(next.add(3,key,"Łuna"))
	assert(next.users[3].quality.count(0)==v.ranks.size() and next.users[3].ranks==v.ranks)
	assert(next.users[3].order_book.rows==v.order_book.rows)
	for k in next.C.WEAPONS:
		var low=next.C.damage_range(k,0,1,false,-100)
		var high=next.C.damage_range(k,0,1,false,100)
		assert(low.x>0 and high.x>low.x and high.y>low.y)
		assert(next.C.damage_range(k,9,1,false,100)==high+Vector2i(9,9))
	DirAccess.remove_absolute(v.path)
	body.free()
	print("PASS quality, merges, loot, migration, recurring deliveries and hunts, replay")
	quit()
