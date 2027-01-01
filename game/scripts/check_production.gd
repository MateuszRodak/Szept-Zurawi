extends SceneTree

const R=preload("res://scripts/realm.gd")
const C=R.C
const T=R.T
const Forge=R.Forge

func audit_recipes(server):
	# Derive reachable products from actual sources, never from catalog membership.
	var available={R.HERB:true}
	for site in server.deposits:
		for item in T.outputs(site): available[item]=true
	for mob in server.mobs:
		for item in C.DROPS[mob.kind]:
			if C.DROPS[mob.kind][item]>0: available[item]=true
		if mob.kind in C.SKIN:
			for item in T.outputs([C.SKIN[mob.kind]]): available[item]=true
	for shop in C.SHOP.values():
		for item in shop: available[item]=true
	var plans=[]
	for index in T.REMELT+1:
		var plan=T.recipe(index)
		assert(plan[5]<=T.max_rank(plan[4]))
		plans.append([plan[0],plan[1]])
	for recipe in R.MEALS: plans.append([recipe[0],recipe[2]])
	for item in Forge.RECIPES: plans.append([item,Forge.RECIPES[item][1]])
	var previous=0
	while previous!=available.size():
		previous=available.size()
		for plan in plans:
			if plan[1].all(func(k): return available.has(k)): available[plan[0]]=true
	var costs=0
	for slot in Forge.FINISH:
		for item in slot:
			plans.append([0,[item]])
			costs+=1
	for plan in plans:
		for k in plan[1]:
			assert(k!=C.SILVER_FUR and available.has(k),str(plan))
			assert(ResourceLoader.exists(C.file(k,"png")))
			if C.category(k)==C.Category.GATHERING: assert(C.material_level(k)==1)
	print("PASS accessible ingredients and icons for ",plans.size()-costs," recipes and ",costs," upgrade costs")

func fur_recipes(server):
	assert(server.add(1,"fur","Test"))
	var u=server.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,4)
	u.skills[3]=T.threshold(3,2)
	u.gold=100
	u.xp=C.XP.back()
	server.recalc(u)
	u.stock[C.SILVER_FUR]=5
	u.stock[C.FUR]=2
	assert(not server.manufacture(u,7,1))
	u.stock[C.THICK_FUR]=1
	var result=server.manufacture(u,7,1)
	assert(result and C.supply(result,51)==2 and not result.stock[C.THICK_FUR] and result.gold==99)
	assert(server.give(u,C.SUPPLE_HIDE))
	result=server.manufacture(u,6,1)
	assert(result and C.supply(result,51)==1 and not C.supply(result,C.HIDE))
	u.offer=[78,4,11]
	for item in [78,4]:
		u.stock[C.THICK_FUR]=0
		for k in Forge.RECIPES[item][1]:
			if k!=C.THICK_FUR: u.stock[k]+=1
		var stock=u.stock.duplicate()
		server.forge(1,"craft",item,u.revision)
		assert(item not in u.bag and u.stock==stock)
		assert(server.give(u,C.THICK_FUR))
		server.forge(1,"craft",item,u.revision)
		assert(item in u.bag and C.THICK_FUR not in u.bag)
		for k in Forge.RECIPES[item][1]:
			if k!=C.THICK_FUR: assert(not u.stock[k])
	assert(u.stock[C.SILVER_FUR]==5 and u.stock[C.FUR]==2)
	for pair in [[1,6],[2,7],[4,5],[5,5],[6,4],[7,5],[10,4],[11,5]]:
		var expected=C.FUR if pair[1]<=5 else C.THICK_FUR
		assert(Forge.FINISH[pair[0]][pair[1]-4]==expected)
		var k=C.D.find_custom(func(row): return row[1]==pair[0])
		var attempt=u.duplicate(true)
		server.users[2]=attempt
		var n=attempt.bag.size()
		var main=attempt.bag.find(0)
		assert(server.give(attempt,k,2))
		var copy=attempt.bag.find(k,main+1)
		assert(copy>main)
		for index in [main,copy]: attempt.ranks[index]=pair[1]-1
		var selection=(k*attempt.ranks.size()+main)*n+copy
		attempt.stock[C.FUR]=0
		server.upgrade(2,selection,attempt.smith_seq)
		assert(attempt.bag[copy]==k)
		attempt.stock[expected]=1
		assert(server.give(attempt,Forge.DISHES[pair[1]-4]))
		server.upgrade(2,selection,attempt.smith_seq)
		assert(not attempt.bag[copy] and not attempt.stock[expected] and attempt.stock[C.SILVER_FUR]==5)
	print("PASS exact and family consumption, double tanning, cloak, satchel and eight finishing costs")

func dishes(server):
	assert(server.add(1,"dish","Test"))
	var u=server.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	assert(R.service(u,"upgrade") and R.service(u,"kitchen"))
	for dish in Forge.DISHES:
		var recipe=T.KITCHEN.filter(func(p): return p[0]==dish).front()
		var index=T.MILL.size()+T.KITCHEN.find(recipe)
		u.skills[recipe[4]]=T.threshold(recipe[4],recipe[5])
		var sample=u.duplicate(true)
		for k in recipe[1]: assert(server.give(sample,k))
		var made=server.manufacture(sample,index,1)
		assert(made and dish in made.bag)
		for k in recipe[1]: assert(not C.supply(made,k))
	var planner=preload("res://scripts/production.gd").new()
	var empty=func(_k): return 0
	u.stock[C.GOLDEN_FISH]=1
	var plan=planner.build_many([{C.FISH:1},{C.GOLDEN_FISH:1}],empty,u.skills,{},u)
	assert(plan.allocated[C.FISH]==0 and plan.allocated[C.GOLDEN_FISH]==1)
	plan=planner.build_many([{57:1},{60:1}],empty,u.skills,{},u)
	assert(plan.allocated[C.FISH]==0 and plan.allocated[C.GOLDEN_FISH]==1)
	assert(plan.totals[46]==3)
	plan=planner.build({55:2},empty,u.skills,{55:T.REMELT},u)
	assert(plan.totals[23]==4 and plan.runs[T.REMELT]==2)
	u.gold=100
	server.trade(1,"buy",2,18)
	assert(18 in u.bag and server.events.any(func(e): return e[1]=="item" and e[2].slice(0,2)==[18,1]))
	# Two branches share a batch and a leaf, then form a cycle.
	planner.recipes=[[51,[52,52],0,1,1,1],[53,[52],0,1,1,1],[52,[54,46],0,2,1,1],[54,[40,46],0,1,0,1]]
	planner.choices={51:[0],53:[1],52:[2],54:[3]}
	plan=planner.build({51:1,53:1},func(k): return int(k==52 or k==46),[],{})
	assert(plan.runs[2]==1 and plan.totals[46]==2 and plan.allocated[46]==1 and plan.totals[40]==1)
	planner.recipes[3][1]=[51]
	plan=planner.build({51:1},empty,[],{})
	assert(plan.totals[51]==2 and plan.runs[0]==1)
	print("PASS six dishes, strict fish reservation, nested yields, shared stock and cycle cutoff")

func _initialize():
	if "--dishes" in OS.get_cmdline_user_args():
		var server=R.new()
		server.persistent=false
		audit_recipes(server)
		dishes(server)
		quit()
		return
	if "--fur" in OS.get_cmdline_user_args():
		var server=R.new()
		server.persistent=false
		audit_recipes(server)
		fur_recipes(server)
		quit()
		return
	var planner=preload("res://scripts/production.gd").new()
	# Two branches share a stock of one ingot and use the same two-output batch.
	planner.recipes=[[51,[52,52],0,1,1,1],[53,[52],0,1,1,1],[52,[45],0,2,1,2]]
	planner.choices={51:[0],53:[1],52:[2]}
	var plan=planner.build({51:1,53:1},func(k): return int(k==52),[],{})
	assert(plan.totals=={51:1,53:1,52:3,45:1})
	assert(plan.runs[2]==1 and plan.rows[1].children[0].extra==1)
	var realm=preload("res://scripts/realm.gd").new()
	realm.persistent=false
	assert(realm.add(1,"frost","Nela"))
	var i=realm.mobs.find_custom(func(m): return m.kind==6)
	assert(i>=0)
	preload("res://scripts/test_progress.gd").learn(realm.users[1],3)
	realm.assists[i][1]=realm.now
	realm.mobs[i].hp=0
	realm.defeat(i)
	assert(realm.users[1].species[6]==1 and realm.users[1].bestiary[3]==1)
	assert(realm.target_site(1,1000+i)[0]==realm.C.FUR)
	print("PASS shared stock, surplus, snow bear mastery and skin")
	quit()
