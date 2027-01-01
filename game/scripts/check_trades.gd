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

func run():
	r.persistent=false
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
	assert(not u.task and 19 in u.bag and u.skills[3]>0)
	p.position=T.BENCH+Vector3.BACK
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
	r.action(1,p,"order",0,1)
	r.action(1,p,"order",0,1)
	r.action(1,p,"order",0,1)
	assert(u.gold==gold+10 and u.orders[0]==0 and u.tickets[0]==1)
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	u.path="user://hero-"+key.sha256_text()+".json"
	r.persistent=true
	assert(r.save_user(1))
	var again=R.new()
	assert(again.add(1,key,"Próba"))
	for field in ["bag","qty","skills","kit","orders","gear","gold"]: assert(again.users[1][field]==u[field])
	DirAccess.remove_absolute(u.path)
	print("PASS accessible sites, tools, claims, cancellation, cooldown, gathering, skinning, batch, food, order, profile")
	p.free()
	other.free()
	quit()
