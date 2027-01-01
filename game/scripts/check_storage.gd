extends SceneTree
const R=preload("res://scripts/realm.gd")
const C=R.C
func check_categories():
	var gather=[C.YOUNG_CAP,C.FLESHY_CAP,C.DRIED_CAP,19,38,40,41,42,43,44,45,46,47,48,49,50,127,128,C.FUR,C.THICK_FUR,C.SUPPLE_HIDE,C.STRIPED_FISH,C.DARK_FISH]
	var craft=[20,21,C.SILVER_FUR,23,24,25,33,34,35,36,37,51,52,53,54,55,56,73]
	assert(C.CATEGORIES.size()==C.Category.size() and C.STACK_LIMIT==200)
	assert(C.MATERIAL_LEVELS.slice(0,5)==["I","II","III","IV","V"])
	var ui=preload("res://scripts/interface.gd")
	assert(ui.TIER_COLORS==[Color("d4dce6"),Color("70d88a"),Color("62acff"),Color("be8aff"),Color("ff993f")])
	for family in [C.WOODS,C.FISHES,C.MUSHROOMS,[C.HIDE,C.SUPPLE_HIDE],[C.FUR,C.THICK_FUR]]:
		var symbols={}
		for k in family:
			var drops=C.VARIANT_DROPS.get(k,0)
			assert((drops==0)==(k==family.front()) and not symbols.has(drops))
			symbols[drops]=true
	assert(C.VARIANT_DROPS[C.WET_WOOD]==2 and C.VARIANT_DROPS[C.RESIN_WOOD]==3)
	for row in C.CATEGORIES:
		if row[1]: assert(ResourceLoader.exists(C.file(row[1],"png")))
	for k in range(1,C.D.size()):
		if C.D[k]==C.D[0]: continue
		var group=C.category(k)
		assert(group>0 and group<C.CATEGORIES.size())
		if k==C.SILVER_FUR: assert(not C.material_level(k) and C.D[k][0]=="Srebrne futro")
		assert((group==C.Category.GATHERING)==(k in gather))
		assert((group==C.Category.MATERIALS)==(k in craft))
		if k in gather: assert(C.material_level(k)==1 and C.D[k][0].ends_with(" I"))
		assert(C.stack(k)==(200 if C.material(k) or k in C.FOOD else 1))
	var depot=preload("res://scripts/storage.gd").new()
	depot.layout_stacks(1,[40],{40:3801},{})
	assert(depot.visible_rows[1].size()==20 and depot.stack_counts[1]==20)
	depot.offsets[1]=999
	depot.layout_stacks(1,[40],{40:3801},{})
	assert(depot.visible_rows[1].slice(-2)==[[40,200],[40,1]] and depot.offsets[1]>0)
	depot.free()
	print("PASS categories, icons, stack limits and scrolling stock")

func check_stacks():
	var server=R.new()
	server.persistent=false
	assert(server.add(1,"stacks","Test"))
	var u=server.users[1]
	assert(C.bag_stack(u,44)==200 and C.bag_stack(u,23)==200)
	var probe=u.duplicate(true)
	probe.passive_values={"material_storage":300}
	assert(server.give(probe,44,301) and probe.qty[probe.bag.find(44)]==300)
	assert(C.bag_stack(probe,23)==300 and C.bag_stack(probe,18)==200 and C.stack(44)==200)
	server.users[2]=probe
	var slot=probe.bag.find(44)
	server.inventory(2,"split",C.stack_token(slot,44,300),probe.smith_seq)
	assert(probe.qty[slot]==150 and C.exact_supply(probe,44)==301)
	assert(server.give(u,44,199))
	server.spawn_loot(1,Vector3.ZERO,[[44,2]])
	server.collect(1,Vector3.ZERO,0)
	var a=u.bag.find(44)
	var b=u.bag.rfind(44)
	assert(u.qty[a]==200 and u.qty[b]==1 and u.loot.is_empty())
	var token=C.stack_token(a,44,200)
	var seq=u.smith_seq
	for i in 2: server.inventory(1,"split",token,seq)
	var c=u.bag.rfind(44)
	assert(u.qty[a]==100 and u.qty[c]==100 and u.bag.count(44)==3)
	server.inventory(1,"swap",c,b)
	assert(not u.bag[c] and u.qty[b]==101)
	server.inventory(1,"swap",a,b)
	assert(u.qty[a]==1 and u.qty[b]==200 and u.bag.count(44)==2)
	server.inventory(1,"swap",a,b)
	assert(u.qty[a]==1 and u.qty[b]==200)
	server.trade(1,"sell",b,44)
	assert(u.qty[b]==199 and u.gold==C.price(44))
	assert(server.give(u,18,200))
	u.gold=10
	server.trade(1,"buy",2,18)
	assert(u.bag.count(18)==2 and C.supply(u,18)==201)
	assert(server.give(u,1,u.bag.count(0)))
	server.inventory(1,"split",C.stack_token(b,44,199),u.smith_seq)
	assert(not server.give(u,44,201) and u.qty[b]==199 and u.qty[a]==1)
	print("PASS loot, 199+2, split/replay, partial merge, trade and full bag")

func check_rewards():
	var server=R.new()
	server.persistent=false
	assert(server.add(1,"rewards","Test"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	var fixture=preload("res://scripts/test_progress.gd")
	fixture.at_step(u,7,0)
	fixture.learn(u,2)
	assert(server.give(u,32,200) and server.give(u,38,2))
	body.position=R.POS[4]
	server.action(1,body,"errand",4,0)
	server.action(1,body,"errand",4,1)
	assert(C.supply(u,32)==201 and u.bag.count(32)==2 and not C.supply(u,38))
	fixture.at_step(u,3)
	assert(server.give(u,54,199) and server.give(u,40,10))
	var batch=server.manufacture(u,0,10)
	assert(C.supply(batch,54)==209 and batch.qty[batch.bag.rfind(54)]==9)
	assert(server.give(u,44,199) and server.give(u,45,199))
	u.skills[1]=R.T.threshold(1,4)
	u.kit[1]=62
	body.position=R.T.WOOD_SAMPLE+Vector3.BACK*1.4
	server.action(1,body,"gather",23,1)
	assert(u.task)
	server.now+=u.task.duration+.1
	server.work_tick(1,body,server.routes)
	assert(C.supply(u,44) in [400,401] and u.bag.count(44)+u.bag.count(45)==3)
	body.free()
	print("PASS quest reward, production batch and wood overflow")

func _initialize():
	check_categories()
	if "--categories" in OS.get_cmdline_user_args():
		quit()
		return
	check_rewards()
	check_stacks()
	if "--bag" in OS.get_cmdline_user_args():
		quit()
		return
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
	server.transfer(1,40,-227,5)
	server.transfer(1,40,-227,5)
	assert(u.stock[40]==773 and u.bag.count(40)==2 and u.qty[u.bag.find(40)]==200)
	server.transfer(1,40,226,6)
	assert(u.stock[40]==999 and u.bag.count(40)==1)
	var full=u.duplicate(true)
	assert(server.give(full,1,full.bag.count(0)))
	server.users[1]=full
	server.transfer(1,40,-200,7)
	assert(full.stock[40]==999 and full.stock_seq==7 and C.supply(full,40,true)==1)
	server.users[1]=u
	u.path=path+"/fail"
	server.transfer(1,40,-2,7)
	assert(u.stock[40]==999)
	u.path=path
	assert(server.add(1,key,"Test"))
	u=server.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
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
