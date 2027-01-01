extends SceneTree
const R=preload("res://scripts/realm.gd")
const T=preload("res://scripts/resources.gd")
const Motor=preload("res://scripts/motor.gd")
class Harvest extends "res://scripts/realm.gd":
	var die=0
	func material_roll(): return die if die else super.material_roll()

var r=Harvest.new()
var p=Motor.new()
var other=Motor.new()
var actors={1:p,2:other}

func perform(op,index,amount=1):
	r.action(1,p,op,index,amount)
	var u=r.users[1]
	assert(u.task and u.task.node==index,"cannot start "+op+str(index))
	r.now+=u.task.duration+.01
	r.work_tick(1,p,r.routes)
	assert(not u.task)

func _initialize():
	run.call_deferred()

func winter_logging():
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=r.routes
	world.build(false)
	var winter=world.chunks[1]
	assert(winter.fellable.size()==T.WINTER_GROVES.size())
	assert(r.add(1,"winter","Próba"))
	var u=r.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	var rule=T.WINTER_PINE
	var threshold=T.threshold(1,rule.rank)
	assert(rule.xp>T.gather_rule([45]).xp)
	var previous=0
	for index in winter.fellable:
		var site=r.deposits[index]
		assert(T.gather_rule(site)==rule and site[0]==44)
		var point=site[1]
		p.position=point+Vector3.BACK*1.6
		p.position.y=world.elevation(p.position.x,p.position.z)
		assert(world.connected_floor(p.position,1),str(point))
		assert(r.reachable(r.routes,p.position,point))
		u.skills[1]=threshold-1
		u.kit[1]=67
		r.action(1,p,"gather",index,1)
		assert(not u.task and r.events.back()[1]==T.requirement(1,rule.rank,rule.rank-1))
		u.skills[1]=threshold
		u.kit[1]=0
		r.action(1,p,"gather",index,1)
		assert(not u.task)
		u.kit[1]=62 if index%2 else 67
		r.die=1 if index%2 else 100
		var product=rule.variant if index%2 else rule.base
		var prior=u.qty[u.bag.find(product)] if product in u.bag else 0
		perform("gather",index)
		assert(u.skills[1]==threshold+rule.xp)
		var total=R.C.supply(u,44)
		assert(total-previous in [rule.amount,rule.amount+1])
		assert(u.qty[u.bag.find(product)]-prior==total-previous)
		previous=total
		assert(is_equal_approx(r.depleted[index],r.now+rule.regrow))
		r.action(1,p,"gather",index,1)
		assert(not u.task)
		winter.refresh_sites(r.depleted.keys())
		var collider=winter.fellable[index].body
		assert(is_equal_approx(collider.position.y,point.y+.19))
		r.now=r.depleted[index]+.01
		r.expire_resources()
		winter.refresh_sites(r.depleted.keys())
		assert(r.target_site(1,index)==site and is_equal_approx(collider.position.y,point.y+2.))
	print("PASS winter pines ",winter.fellable.size(),", rank ",rule.rank,", XP ",rule.xp,", tools, logs, collision and renewal")

func wood():
	var c=R.C
	var counts={}
	for site in r.deposits:
		if T.profession(site[0])!=1: continue
		var rule=T.gather_rule(site)
		assert(T.outputs(site)==[44,rule.variant])
		var target=128 if site[1].z>=97 else 127 if site[1].x>0 else 128 if int(site[1].x) in [-17,-24,-35,-52] else 45
		assert(rule.variant==target,str([site,rule,target]))
		counts[target]=counts.get(target,0)+1
		for level in [0,1,5,10,25,50,75,100]:
			var specials=0
			for roll in range(1,101):
				var item=T.material_for(rule,level,roll)
				assert(item in [44,target])
				if item==target: specials+=1
			assert(specials==mini(level,50))
	assert(counts=={45:8,127:3,128:10})
	for k in c.D.size():
		if c.material_level(k): assert(c.D[k][0].ends_with(" I"))
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	r.persistent=true
	assert(r.add(1,key,"Test"))
	var u=r.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	u.skills[1]=T.threshold(1,4)
	u.kit[1]=62
	for k in c.WOODS:
		assert(c.material(k) and c.stack(k)==c.STACK_LIMIT and c.category(k)==c.Category.GATHERING)
		assert(ResourceLoader.exists(c.file(k,"png")))
		assert(r.give(u,k,3))
		r.transfer(1,k,3,u.stock_seq)
		assert(u.stock[k]==3 and k not in u.bag)
	assert(r.add(2,key,"Test"))
	assert(r.users[2].stock==u.stock and R.trained_for(r.users[2],1))
	for k in c.WOODS:
		r.transfer(1,k,-2,u.stock_seq)
		assert(u.stock[k]==1 and u.qty[u.bag.find(k)]==2)
		var gold=u.gold
		r.trade(1,"sell",u.bag.find(k),k)
		assert(u.gold==gold+c.price(k) and u.qty[u.bag.find(k)]==1)
	assert(c.supply(u,44)==8 and c.supply(u,45)==2)
	var exact=r.manufacture(u,5,2)
	assert(exact.qty[exact.bag.find(52)]==4 and not c.supply(exact,45))
	assert(not r.manufacture(exact,5,1) and c.supply(exact,44)==6)
	var general=r.manufacture(exact,4,6)
	assert(general.qty[general.bag.find(53)]==6 and not c.supply(general,44))
	print("PASS 21 wood sites ",counts,", rolls 1..100, four stacks, storage, reload, sale, exact and generic recipes")

func fur():
	var c=R.C
	assert(r.add(1,"fur","Test"))
	var u=r.users[1]
	u.kit[3]=64
	p.position=Vector3(32,0,-11)
	var expected={0:[c.HIDE,c.SUPPLE_HIDE],4:[c.FUR,c.THICK_FUR],6:[c.FUR,c.THICK_FUR],10:[c.FUR,c.THICK_FUR]}
	assert(c.SKIN.keys()==expected.keys())
	seed(417)
	for kind in expected:
		var pair=expected[kind]
		var count=0
		for i in 2000:
			for drop in c.roll(R.Book.primary[kind]):
				assert(drop[0] not in pair)
				if drop[0]==c.SILVER_FUR: count+=1
		if kind not in [4,6]: assert(count==0)
		else: assert(c.DROPS[kind][c.SILVER_FUR]==.12 and count>0 and count<2000)
		var site=[c.SKIN[kind]]
		assert(T.outputs(site)==pair and T.featured(site)==pair.back())
		for level in [1,10,25,30,50,75,100]:
			var specials=0
			for roll in range(1,101):
				var item=T.material_for(T.gather_rule(site),level,roll)
				assert(item in pair)
				if item==pair[1]: specials+=1
			assert(specials==mini(level,50))
		for roll in [1,2]:
			r.carcasses[1000]=[Vector3(32,0,-12),1,r.now+100.,kind]
			u.skills[3]=-1
			r.action(1,p,"gather",1000,1)
			assert(not u.task and r.carcasses.has(1000))
			preload("res://scripts/test_progress.gd").learn(u,3)
			var before=pair.map(func(k): return u.qty[u.bag.find(k)] if k in u.bag else 0)
			r.die=roll
			perform("gather",1000)
			for i in 2:
				var k=pair[i]
				var diff=(u.qty[u.bag.find(k)] if k in u.bag else 0)-before[i]
				if i==2-roll:
					assert(diff in [1,2] and u.knowledge[str(k)].has("skin:"+str(kind)))
				else: assert(diff==0)
			assert(c.SILVER_FUR not in u.bag and not r.carcasses.has(1000))
	print("PASS four carcass types, kill loot, locked skinning, actual payouts, 100 rolls per level through cap")

func mushrooms():
	var c=R.C
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=r.routes
	world.build(false)
	r.setup()
	assert(r.add(1,"caps","Test"))
	var u=r.users[1]
	var book=preload("res://scripts/material_book.gd").new()
	u.regions.append(T.Hex.BOG)
	var seen={}
	var total=0
	for n in r.deposits.size():
		var site=r.deposits[n]
		if site[0]!=c.MUSHROOM: continue
		var rule=T.gather_rule(site)
		assert(T.outputs(site)==[c.MUSHROOM,rule.variant])
		if not rule.has("cap"): continue
		total+=1
		assert(T.Hex.region(site[1])==T.Hex.BOG and world.connected_floor(site[1],T.Hex.BOG),str(site))
		if rule.source in seen:
			assert(T.site_source(n)==seen[rule.source])
			continue
		seen[rule.source]=T.site_source(n)
		for level in [1,10,25,30,50,75,100]:
			var hits=0
			for roll in range(1,101):
				if T.material_for(rule,level,roll)==rule.variant: hits+=1
			assert(hits==mini(level,50))
		p.position=site[1]+Vector3.RIGHT*.6
		u.kit[2]=63
		if seen.size()==1:
			r.action(1,p,"gather",n,1)
			assert(not u.task)
			preload("res://scripts/test_progress.gd").learn(u,2)
		if rule.rank>1:
			u.skills[2]=T.threshold(2,rule.rank-1)
			r.action(1,p,"gather",n,1)
			assert(not u.task)
		u.skills[2]=T.threshold(2,rule.rank)
		r.die=1
		perform("gather",n)
		assert(n in r.depleted and rule.variant in u.bag and u.skills[2]==T.threshold(2,rule.rank)+rule.xp)
		assert(book.confirmed(rule.variant,u.materials).keys()==[T.site_source(n)])
		assert(book.source_groups({"stats":u},rule.variant)["Zbieralnictwo"]==[rule.name+"
Kraina: Grzęzawisko"])
		r.search_material(1,rule.variant,true)
		assert(rule.variant in u.wanted)
		r.action(1,p,"gather",n,1)
		assert(not u.task)
		r.now=r.depleted[n]+.1
		r.expire_resources(r.routes)
		assert(n not in r.depleted and n in r.patches)
		assert(is_equal_approx(site[1].y,world.elevation(site[1].x,site[1].z)))
		p.position=site[1]+Vector3.RIGHT*.5
		r.die=100
		perform("gather",n)
		assert(c.MUSHROOM in u.bag)
	assert(total==T.CAP_BEDS.size() and seen.size()==T.MARSH_CAPS.size())
	var count=c.supply(u,c.MUSHROOM)
	for k in c.MUSHROOMS:
		assert(c.material_level(k)==1 and c.group(k)=="Grzyby" and c.category(k)==c.Category.GATHERING)
		assert(ResourceLoader.exists(c.file(k,"png")) and c.stack(k)==c.STACK_LIMIT)
		r.transfer(1,k,1,u.stock_seq)
		assert(u.stock[k]==1)
	assert(c.supply(u,c.MUSHROOM)==count)
	while c.exact_supply(u,c.MUSHROOM)>0: assert(r.consume(u,c.MUSHROOM))
	assert(r.give(u,46))
	var cooked=r.manufacture(u,T.MILL.size()+3,1)
	assert(cooked and 58 in cooked.bag and c.supply(cooked,c.MUSHROOM)==c.supply(u,c.MUSHROOM)-1)
	world.free()
	print("PASS ",total," mushroom beds, rank, variant rolls, XP, depletion, source discovery, tracking and storage")

func fishing():
	var c=R.C
	assert(r.add(1,"fish","Test"))
	var u=r.users[1]
	var expected=[c.STRIPED_FISH,c.GOLDEN_FISH,c.DARK_FISH]
	var counts=[0,0,0]
	for site in r.deposits:
		if T.TYPES[site[0]][0]!=4: continue
		var school=0 if site[0]==49 else 2 if site[1].x<0 else 1
		counts[school]+=1
		assert(T.outputs(site)==[c.FISH,expected[school]])
		for level in [1,10,25,50,75,100]:
			var hits=0
			for roll in range(1,101):
				if T.material_for(T.gather_rule(site),level,roll)==expected[school]: hits+=1
			assert(hits==mini(level,50))
	assert(counts==[6,4,3])
	u.kit[4]=65
	for i in 3:
		p.position=[Vector3(12.6,0,3),Vector3(21,0,11),Vector3(-120,-1.22,-51)][i]
		var n=T.school(r.deposits,p.position,T.fishing_water(p.position))
		assert(n>=0 and T.outputs(r.deposits[n])[1]==expected[i])
		if i==0:
			r.action(1,p,"gather",n,1)
			assert(not u.task)
			preload("res://scripts/test_progress.gd").learn(u,4)
		u.skills[4]=T.threshold(4,3)
		r.die=1
		perform("gather",n)
		assert(expected[i] in u.bag and n in r.depleted)
		r.depleted.erase(n)
		r.die=4
		var before=c.exact_supply(u,c.FISH)
		perform("gather",n)
		assert(c.exact_supply(u,c.FISH)>before)
	assert(c.supply(u,c.FISH)>=6)
	var gold=u.gold
	r.trade(1,"sell",u.bag.find(c.DARK_FISH),c.DARK_FISH)
	assert(u.gold==gold+c.price(c.DARK_FISH))
	print("PASS 13 schools, 3 fishing areas, rank 0, cap, common and special catches, sale")

func activities():
	assert(r.add(1,"activity","Test") and r.add(2,"other","Test"))
	var u=r.users[1]
	var fixture=preload("res://scripts/test_progress.gd")
	fixture.at_step(u,5,3)
	for j in 5: fixture.learn(u,j)
	var o=R.Orders
	u.order_book.install(0,o.offer(3,[o.objective("tree",0,2),o.objective("species",0,8),o.objective("mine",40,50),o.objective("variant",0,5)],120,1))
	u.order_book.install(1,o.offer(3,[o.objective("rare",R.C.STRIPED_FISH,10),o.objective("smelt",54,2),o.objective("family",R.Book.Attribute.WOLF,3)],120,1))
	u.order_book.install(2,o.offer(3,[o.objective("fish",0,7),o.objective("cook",57,2),o.objective("skin",0,4)],120,1))
	u.order_book.install(3,o.offer(3,[o.objective("make",53,5),o.objective("gather",46,20),o.objective("species",1,2)],120,1))
	var rows=u.order_book.rows
	r.die=1
	for tree in [false,true]:
		var n=r.deposits.find_custom(func(site): return site[0]==44 and T.gather_rule(site).tree==tree)
		p.position=r.deposits[n][1]+Vector3.BACK*1.35
		perform("gather",n)
		assert(rows[0].goals[0].done==int(tree))
		assert(u.materials[str(T.outputs(r.deposits[n])[1])]==[T.site_source(n)])
	assert(not u.materials.has("44"))
	p.position=Vector3(12.6,0,3)
	var shoal=T.school(r.deposits,p.position,T.fishing_water(p.position))
	perform("gather",shoal)
	var amount=R.C.exact_supply(u,R.C.STRIPED_FISH)
	assert(amount>0 and rows[0].goals[1].done==amount and rows[1].goals[0].done==amount)
	assert(rows[2].goals[0].done==amount and rows[3].goals[2].done==0)
	var mine=0
	var point=r.deposits[mine][1]
	p.position=point+T.outward(point)*1.41
	r.hidden_ore.erase(mine)
	r.veins[mine]=[2,2]
	r.action(1,p,"gather",mine,1)
	assert(u.task)
	for i in 2:
		r.now+=u.task.duration+.1
		r.work_tick(1,p,r.routes)
		assert(rows[0].goals[2].done==R.C.exact_supply(u,40))
	r.assists[0][1]=r.now
	r.mobs[0].hp=0
	r.defeat(0)
	assert(rows[0].goals[3].done==1 and rows[1].goals[2].done==1 and not r.users[2].order_book.rows)
	p.position=Vector3(32,0,-11)
	r.carcasses[1000]=[p.position,1,r.now+90.,0]
	perform("gather",1000)
	assert(rows[2].goals[2].done==1)
	p.position=T.FORGE+Vector3.RIGHT*1.55
	assert(r.manufacture(u,0,2) and rows[1].goals[1].done==0)
	perform("process",0,2)
	assert(rows[1].goals[1].done==2)
	p.position=T.BENCH+Vector3.RIGHT
	perform("process",4)
	assert(rows[3].goals[0].done==1)
	assert(r.give(u,46,2))
	p.position=T.HEARTH+Vector3.RIGHT
	perform("process",T.MILL.size()+2)
	assert(rows[2].goals[1].done==1 and rows[3].goals[1].done==0)
	u.order_book.install(4,o.offer(2,[o.objective("cook",30,10)],112,1))
	p.position=R.POS[4]
	assert(r.give(u,21))
	r.action(1,p,"cook",0,0)
	assert(rows[4].goals[0].done==1)
	r.spawn_loot(1,R.C.PATCH,[[38,2]])
	u.order_book.install(4,o.offer(1,[o.objective("gather",38,120)],100,2))
	r.collect(1,R.C.PATCH,0)
	assert(rows[4].goals[0].done==2)
	print("PASS standing tree, species vs fish variant, ore quantities, shared kill, skinning, batch smelt, crafting, cooking and isolation")

func stations():
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=r.routes
	world.build(false)
	assert(r.add(1,"stations","Test"))
	var u=r.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,4)
	for n in T.REMELT+1:
		assert(T.station(n) in T.STATIONS)
		p.position=Vector3(0,0,-19)
		r.action(1,p,"process",n,1)
		assert(not u.task and "Wymagane stanowisko" in r.events.back()[1])
	assert(r.give(u,44,2) and r.give(u,40,1) and r.give(u,21,2) and r.give(u,23,2))
	p.position=T.BENCH+Vector3.BACK*1.25
	r.action(1,p,"process",0,1)
	assert(not u.task and 40 in u.bag)
	r.action(1,p,"cook",0,1)
	assert(30 not in u.bag)
	perform("process",3)
	assert(52 in u.bag)
	p.position=T.BENCH+Vector3.BACK*2.12
	r.action(1,p,"process",3,1)
	assert(u.task)
	p.position.z+=.18
	r.now+=2.
	r.work_tick(1,p,r.routes)
	assert(not u.task and R.C.exact_supply(u,44)==1)
	p.position=T.FORGE+Vector3.RIGHT*1.55
	assert("smelter" in r.nearby_stations(p.position,r.routes))
	perform("process",0)
	assert(54 in u.bag and 40 not in u.bag)
	p.position=T.CRUCIBLE+Vector3.BACK*1.4
	perform("process",T.REMELT)
	assert(55 in u.bag and 23 not in u.bag)
	p.position=T.HEARTH+Vector3.RIGHT*1.4
	perform("process",T.MILL.size())
	r.action(1,p,"cook",0,1)
	assert(R.C.exact_supply(u,30)==2 and 21 not in u.bag)
	for key in ["anvil","workshop"]:
		var pos=T.STATIONS[key].point+Vector3.BACK*1.15
		assert(r.smith_access(pos,key) and not r.smith_access(Vector3.ZERO,key))
	p.position=T.BENCH+Vector3.BACK*1.8
	r.routes.add_box(T.BENCH+Vector3.BACK,Vector3.ONE*.2)
	r.action(1,p,"process",3,1)
	assert(not u.task and "bench" not in r.nearby_stations(p.position,r.routes))
	world.free()
	print("PASS station binding, range, interrupted job, obstacles, wood, ores, scrap, meals and smith")

func run():
	r.persistent=false
	if "--mushrooms" in OS.get_cmdline_user_args():
		mushrooms()
		p.free()
		other.free()
		quit()
		return
	if "--stations" in OS.get_cmdline_user_args():
		stations()
		p.free()
		other.free()
		quit()
		return
	if "--orders" in OS.get_cmdline_user_args():
		activities()
		p.free()
		other.free()
		quit()
		return
	if "--fish" in OS.get_cmdline_user_args():
		fishing()
		p.free()
		other.free()
		quit()
		return
	if "--fur" in OS.get_cmdline_user_args():
		fur()
		p.free()
		other.free()
		quit()
		return
	if "--wood" in OS.get_cmdline_user_args():
		wood()
		p.free()
		other.free()
		quit()
		return
	if "--winter-logging" in OS.get_cmdline_user_args():
		winter_logging()
		p.free()
		other.free()
		quit()
		return
	var terrain=preload("res://scripts/terrain.gd").new()
	root.add_child(terrain)
	terrain.routes=r.routes
	terrain.build(false)
	r.setup()
	for i in actors: assert(r.add(i,"job"+str(i),"Próba"))
	var u=r.users[1]
	var v=r.users[2]
	for hero in [u,v]: preload("res://scripts/test_progress.gd").at_step(hero,3)
	var found={}
	for index in r.deposits.size():
		var pair=r.deposits[index]
		# Advanced variants have a separate threshold and region probe.
		if pair.size()>2 and pair[2]==T.WINTER_PINE: continue
		var point=pair[1]
		var accessible=false
		for a in 12:
			var start=point+Vector3.BACK.rotated(Vector3.UP,a*PI/6)*1.4
			if pair[0] in [49,50] and T.school(r.deposits,start,T.fishing_water(start))!=index: continue
			if T.TYPES[pair[0]][0]==0 and T.outward(point).dot((start-point).normalized())<.86: continue
			if r.routes.clear(start,start,.36) and r.reachable(r.routes,start,point) and terrain.elevation(start.x,start.z)<.5:
				accessible=true
				found[pair[0]]=[index,start]
				break
		if not accessible: print("CLOSED ",index," ",pair)
		assert(accessible)
	# Skinning sources appear only on death. Check every fixed resource by ID.
	for k in T.TYPES:
		if T.TYPES[k][0]!=3: assert(found.has(k),str(k))
	p.position=found[40][1]
	var mine=found[40][0]
	r.veins[mine]=[1,2]
	r.action(1,p,"gather",mine,1)
	assert(not u.task)
	p.position=T.BENCH+Vector3.BACK
	r.action(1,p,"process",T.MILL.size()+T.KITCHEN.size(),1)
	assert(u.task and not u.kit[0])
	r.now+=u.task.duration+.01
	r.work_tick(1,p,r.routes)
	for i in range(1,5): perform("process",T.MILL.size()+T.KITCHEN.size()+i)
	assert(u.kit==[61,62,63,64,65])
	v.kit=u.kit.duplicate()
	p.position=found[40][1]
	other.position=p.position
	r.action(1,p,"gather",mine,1)
	r.action(2,other,"gather",mine,1)
	assert(u.task and not v.task)
	p.command=Vector2.RIGHT
	r.work_tick(1,p,r.routes)
	assert(not u.task and not r.leases and 40 not in u.bag)
	p.command=Vector2.ZERO
	perform("gather",mine)
	assert(u.skills[0]==10 and 40 in u.bag)
	r.action(2,other,"gather",mine,1)
	assert(not v.task and 40 not in v.bag)
	r.now=r.depleted[mine]+1.
	r.expire_resources()
	assert(not r.depleted.has(mine))
	for k in [44,46,49]:
		p.position=found[k][1]
		perform("gather",found[k][0])
		assert(R.C.supply(u,k,true)>0)
	r.assists[0][1]=r.now
	r.mobs[0].hp=0
	r.defeat(0)
	p.position=r.mobs[0].p+Vector3.BACK
	other.position=p.position
	r.action(2,other,"gather",1000,1)
	assert(not v.task)
	perform("gather",1000)
	r.action(1,p,"gather",1000,1)
	assert(not u.task and R.C.supply(u,R.C.HIDE,true)>0 and u.skills[3]>0)
	p.position=T.FORGE+Vector3.RIGHT*1.55
	r.give(u,40,4)
	perform("process",0,3)
	assert(u.qty[u.bag.find(54)]==3)
	r.action(1,p,"process",0,10)
	assert(not u.task)
	p.position=T.HEARTH+Vector3.RIGHT
	perform("process",T.MILL.size()+2)
	assert(57 in u.bag)
	var hp=u.hp
	u.satiety=35.
	r.action(1,p,"use",u.bag.find(57),57)
	assert(u.satiety==85 and u.hp==hp)
	p.position=R.POS[1]
	u.trust[1]=3
	var gold=u.gold
	assert(r.give(u,54,16))
	u.order_book.install(1,R.Orders.offer(1,[R.Orders.objective("tree",0,40,40)],99,1))
	for i in 3: r.action(1,p,"order",1,1)
	assert(u.gold==gold+99 and u.order_book.rows[1].ticket==2)
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	u.path="user://hero-"+key.sha256_text()+".json"
	r.persistent=true
	assert(r.save_user(1))
	var again=R.new()
	assert(again.add(1,key,"Próba"))
	for field in ["bag","qty","skills","kit","gear","gold"]: assert(again.users[1][field]==u[field])
	DirAccess.remove_absolute(u.path)
	print("PASS accessible sites, tools, claims, cancellation, cooldown, gathering, skinning, batch, food, order, profile")
	p.free()
	other.free()
	quit()
