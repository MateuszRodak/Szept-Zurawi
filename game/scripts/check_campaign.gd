extends SceneTree

const R=preload("res://scripts/realm.gd")
const T=R.T
class Trial extends "res://scripts/realm.gd":
	func roll_upgrade(_chance): return false

var server=Trial.new()
var body=preload("res://scripts/motor.gd").new()
var observer=preload("res://scripts/motor.gd").new()
var u

func _initialize():
	run.call_deferred()

func act(op,a=0,b=0):
	server.action(1,body,op,a,b)

func visit(owner):
	body.position=R.POS[owner]+Vector3.BACK*1.6
	act("talk",owner)

func accept(owner):
	visit(owner)
	var token=R.side_token(u,owner)
	act("errand",owner,token)
	assert(R.progress(u,owner)==0,str(R.resident_name(owner)))
	act("errand",owner,token)
	assert(R.progress(u,owner)==0)

func report(owner):
	var step=u.chapter
	assert(R.reporter(u)==owner and not R.passed(u,step))
	var gold=u.gold
	body.position=R.POS[owner]+Vector3.BACK*6
	act("report",owner,step)
	visit(owner)
	act("report",owner,step+1)
	assert(u.chapter==step and u.gold==gold)
	for i in 2: act("report",owner,step)
	assert(R.passed(u,step) and u.gold==gold+R.MAIN[step][4],str(step))

func hand_in(owner):
	assert(R.ready_side(u,owner),str(owner))
	visit(owner)
	var stage=u.trust[owner]
	act("errand",owner,stage*2+1)
	assert(u.trust[owner]==stage+1,str(R.resident_name(owner)))
	var gold=u.gold
	act("errand",owner,stage*2+1)
	assert(u.gold==gold and u.errands[owner]==-1)

func hand_pick(ready):
	visit(1)
	var token=R.side_token(u,1)
	var gold=u.gold
	for i in 2: act("errand",1,token)
	assert(u.trust[1]==1 and u.kit[0]==(61 if ready else 0))
	assert(u.gold==gold+(R.MAIN[8][4]+R.SIDE_GOLD[1] if ready else 0))

func work(op,index):
	act(op,index,1)
	assert(u.task,op+str(index))
	server.now+=u.task.duration+.1
	server.work_tick(1,body,server.routes)
	server.stop_work(1)

func win(kind,region=0):
	var i=server.mobs.find_custom(func(m): return m.hp>0 and m.kind==kind and R.Hex.region(m.home)==region)
	assert(i>=0,str([kind,region]))
	server.assists[i][1]=server.now
	server.mobs[i].hp=0
	server.defeat(i)

func check_migration():
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	var old=R.new()
	assert(old.add(1,key,"Test"))
	var path=old.users[1].path
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	preload("res://scripts/test_progress.gd").as_v5(data)
	data.chapter=3
	data.quests=[1,2,1,1,0,0]
	data.kit[0]=61
	data.herbal=1
	data.orders[3]=1
	data.orders[1]=1
	data.requests[1]=-1
	data.goals[1]=3
	data.tallies[1]=2
	data.tickets[1]=7
	data.toll=2
	data.gold=40
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	var resumed=R.new()
	for id in [2,3]:
		assert(resumed.add(id,key,"Test"))
		var hero=resumed.users[id]
		assert(hero.chapter==3 and hero.quests[3]==1 and hero.kit[0]==61)
		assert(hero.toll==3 and hero.gold==64 and R.passed(hero,15))
		assert(R.doing(hero,4,"deliver") and R.service(hero,"upgrade"))
		assert(R.order_ids(hero,-1)==[1,3] and R.contracts(hero,3))
		assert(hero.tickets[1]==7 and hero.tallies[1]==2 and hero.requests[1]==-1)
		assert(not R.contracts(hero,2))
	# A finished legacy story may have a pending, separately accepted bell.
	data.chapter=R.STORY_END
	data.toll=1
	file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	assert(resumed.add(4,key,"Test"))
	var veteran=resumed.users[4]
	assert(veteran.chapter==15 and veteran.toll==1 and R.passed(veteran,5))
	body.position=R.Hex.MEMORIAL+Vector3.BACK*2
	for i in 2: resumed.action(4,body,"ledger",4,0)
	assert(veteran.gold==40 and R.reporter(veteran)==0)
	body.position=R.POS[0]
	for i in 2: resumed.action(4,body,"report",0,15)
	assert(veteran.toll==3 and veteran.chapter==R.STORY_END and veteran.gold==40+R.MAIN[15][4])
	assert(resumed.add(5,key,"Test") and resumed.users[5].gold==veteran.gold)
	# A v6 save with a better tool keeps its active deliveries and balances.
	data=JSON.parse_string(FileAccess.get_file_as_string(path))
	preload("res://scripts/test_progress.gd").at_step(data,8)
	data.version=6
	data.skills[0]=0
	data.kit[0]=66
	data.errands=data.errands.slice(0,5)
	data.errands[4]=0
	file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	assert(resumed.add(6,key,"Test"))
	var smith=resumed.users[6]
	assert(smith.kit[0]==66 and smith.chapter==9 and smith.gold==data.gold)
	assert(smith.errands.slice(0,5)==[-1,-1,-1,-1,0] and R.trained_for(smith,0) and not R.side(smith,1))
	assert(JSON.parse_string(FileAccess.get_file_as_string(path)).version==8)
	smith.quests[9]=1
	assert(resumed.save_user(6) and resumed.add(7,key,"Test"))
	var pending=resumed.users[7]
	assert(R.reporter(pending)==1 and not R.service(pending,"mill"))
	body.position=R.POS[1]+Vector3.BACK*1.6
	pending.path=path+"/fail"
	resumed.action(7,body,"report",1,9)
	assert(pending.chapter==9 and pending.gold==data.gold)
	pending.path=path
	resumed.action(7,body,"report",1,9)
	assert(resumed.add(8,key,"Test"))
	resumed.action(8,body,"report",1,9)
	assert(resumed.users[8].chapter==10 and resumed.users[8].gold==data.gold+R.MAIN[9][4])
	print("PASS v6 tools, v8 pending report, save failure, reconnect and replay")
	DirAccess.remove_absolute(path)
	print("PASS v5 to v8, partial hunt, prior orders, herbs and single bell payout")

func check_catalog():
	assert(R.STORY_ORDER.size()+1==R.MAIN.size())
	var seen={}
	for step in R.STORY_ORDER:
		assert(R.MAIN.has(step) and not seen.has(step) and step!=R.STORY_END)
		seen[step]=true
		if R.MAIN[step][0] not in ["talk","kit"]:
			assert(R.REPORTS[step][0] in range(R.POS.size()) and R.REPORTS[step][1]!="")
	for owner in R.LINES.size():
		var line=R.LINES[owner]
		assert(line.size()<=R.SIDE_XP.size() and line.size()<=R.SIDE_GOLD.size())
		assert(T.CLIENTS.keys().any(func(i): return T.ORDERS[i][0]==owner))
		var prior=-1
		for row in line:
			var index=R.STORY_ORDER.find(row[3])
			assert(index>=0 and index>=prior and row[2]>0)
			prior=index
		assert(R.STORY_ORDER.find(line[0][3])<R.STORY_ORDER.find(7))
	for rule in R.SERVICES.values(): assert(seen.has(rule[1]) and rule[0]<R.LINES.size())

func hand_lesson(job):
	var owner=R.MENTORS[job]
	assert(R.ready_side(u,owner) and not R.trained_for(u,job) and not u.kit[job])
	var token=R.side_token(u,owner)
	var gold=u.gold
	visit(owner)
	for i in 2: act("errand",owner,token)
	assert(R.trained_for(u,job) and T.rank(u.skills[job],job)==1 and u.kit[job]==61+job)
	assert(u.gold==gold+R.SIDE_GOLD[1] and not R.trained_for(server.users[2],job))

func legacy_professions():
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	var old=R.new()
	assert(old.add(1,key,"Test"))
	var path=old.users[1].path
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	preload("res://scripts/test_progress.gd").at_step(data,8)
	data.version=7
	data.errands=[-1,-1,-1,-1,-1,0]
	data.skills=[0,170,0,80,0]
	data.kit=[0,67,0,64,0]
	data.stock=data.stock.slice(0,127)
	data.stock[44]=1
	data.stock[45]=1
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	assert(old.add(2,key,"Test"))
	var v=old.users[2]
	assert(v.kit==[0,67,63,64,0] and v.skills==data.skills and R.ready_side(v,1))
	assert(R.trained_for(v,1) and R.trained_for(v,2) and R.trained_for(v,3) and not R.trained_for(v,4))
	assert(v.stock[44]==1 and v.stock[45]==1 and v.stock.size()==R.C.D.size())
	body.position=R.POS[1]+Vector3.BACK*1.6
	old.action(2,body,"errand",1,7)
	assert(v.chapter==9 and v.kit[0]==61 and R.C.supply(v,44)==0)
	assert(old.add(3,key,"Test"))
	old.action(3,body,"errand",1,7)
	assert(R.trained_for(old.users[3],0) and old.users[3].gold==v.gold)
	assert(JSON.parse_string(FileAccess.get_file_as_string(path)).version==8)
	print("PASS v7 to v8, active pick request, XP, tools, stock and replay")

func feather():
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	assert(server.add(1,key,"Test"))
	u=server.users[1]
	assert(26 in u.bag)
	visit(0)
	assert(26 in u.bag)
	visit(3)
	assert(26 not in u.bag)
	var fixture=preload("res://scripts/test_progress.gd")
	fixture.at_step(u,4)
	u.quests[4]=1
	report(3)
	assert(u.chapter==14 and u.bag.count(27)==1)
	visit(0)
	act("report",0,5)
	assert(u.chapter==14 and 27 in u.bag)
	u.quests[14]=2
	report(3)
	assert(u.chapter==15 and 27 in u.bag)
	u.toll=2
	u.quests[15]=1
	report(0)
	assert(u.chapter==5 and R.reporter(u)==0 and R.report_label(5)=="Oddaj pióro")
	# Existing characters could have reached the last conversation before the new report.
	u.quests[5]=0
	assert(server.give(u,26))
	u.knowledge["22"]={"skin:4":["0,0"],"skin:0":["0,0"],"mob:6":["0,1"]}
	u.stock[22]=2
	u.stock.resize(129)
	u.mastered.resize(129)
	assert(server.save_user(1))
	assert(server.add(1,key,"Test"))
	u=server.users[1]
	assert(26 not in u.bag and 27 in u.bag and R.reporter(u)==0)
	assert(u.stock.size()==R.C.D.size() and not u.stock[R.C.FUR])
	assert(u.knowledge["22"]=={"mob:6":["0,1"]} and u.stock[22]==2)
	visit(0)
	assert(27 in u.bag and u.chapter==5)
	report(0)
	assert(u.chapter==R.STORY_END and u.toll==3 and 27 not in u.bag)
	var gold=u.gold
	assert(server.give(u,27,2) and server.give(u,26))
	assert(server.save_user(1) and server.add(1,key,"Test"))
	u=server.users[1]
	assert(26 not in u.bag and 27 not in u.bag and u.gold==gold)
	assert(27 not in JSON.parse_string(FileAccess.get_file_as_string(u.path)).bag)
	fixture.at_step(u,4)
	u.quests[4]=1
	while 0 in u.bag: assert(server.give(u,11))
	report(3)
	assert(27 not in u.bag)
	u.quests[14]=2
	report(3)
	u.quests[15]=1
	report(0)
	report(0)
	assert(u.chapter==R.STORY_END and 0 not in u.bag)
	print("PASS letter, guardian feather, early and repeated reports, old save, orphan cleanup and full bag")

func run():
	if "--feather" in OS.get_cmdline_user_args():
		feather()
		body.free()
		observer.free()
		quit()
		return
	var professions="--professions" in OS.get_cmdline_user_args()
	if professions: legacy_professions()
	else:
		check_catalog()
		check_migration()
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=server.routes
	world.build(false)
	server.setup()
	server.persistent=false
	server.load_world()
	for id in [1,2]: assert(server.add(id,str(id),"Test"))
	u=server.users[1]
	assert(u.chapter==0 and not u.offer)
	for job in R.MENTORS.size():
		assert(T.rank(u.skills[job],job)==0 and not R.trained_for(u,job))
		assert(not server.manufacture(u,T.MILL.size()+T.KITCHEN.size()+job,1))
		u.kit[job]=61+job
		var point=[0,23,38,1000,58][job]
		if job==3: server.carcasses[point]=[Vector3(32,0,-12),1,server.now+100.]
		if job==4:
			body.position=Vector3(12.6,0,3)
			point=T.school(server.deposits,body.position,T.fishing_water(body.position))
		else: body.position=server.target_site(1,point)[1]+Vector3.BACK*1.41
		act("gather",point,1)
		assert(not u.task and R.lesson_hint(job) in server.events.back()[1])
		if job==3: server.carcasses.erase(point)
		u.kit[job]=0
	for key in R.SERVICES: assert(not R.service(u,key))
	for owner in R.LINES.size():
		assert(not R.side(u,owner) and not R.order_ids(u,owner))
		body.position=R.POS[owner]
		act("errand",owner,0)
		assert(u.errands[owner]==-1)
	for i in T.CLIENTS:
		var owner=T.ORDERS[i][0]
		body.position=R.POS[owner]
		act("order",i,owner)
		assert(u.orders[i]==0)
	visit(5)
	act("seal_quest")
	assert(not u.seal_quest)
	visit(2)
	server.give(u,28)
	act("sell",u.bag.find(28),28)
	assert(28 in u.bag)
	body.position=T.BENCH+Vector3.BACK*1.25
	var pick=T.MILL.size()+T.KITCHEN.size()
	act("process",pick,1)
	assert(not u.task)
	visit(0)
	visit(0)
	assert(u.chapter==7 and u.gold==2 and u.errands[0]==0)
	for owner in R.LINES.size(): assert(R.side(u,owner))
	accept(2)
	act("inspect",2)
	assert(not u.trust[2])
	body.position=T.DEPOT+Vector3.RIGHT*1.7
	act("inspect",2)
	assert(not R.service(u,"trade"))
	hand_in(2)
	assert(R.service(u,"trade") and not R.service(u,"storage"))
	accept(1)
	body.position=T.BENCH+Vector3.BACK*1.25
	act("inspect",1)
	assert(not R.service(u,"smith"))
	hand_in(1)
	assert(R.service(u,"smith") and not R.service(u,"tools"))
	accept(4)
	act("errand",4,1)
	assert(not u.trust[4])
	body.position=R.C.PATCH
	server.tick(.1,{1:body,2:observer})
	assert(not u.harvest and not u.loot)
	act("inspect",4)
	hand_lesson(2)
	accept(4)
	body.position=R.C.PATCH
	server.tick(.1,{1:body,2:observer})
	act("pickup")
	visit(4)
	hand_in(4)
	assert(32 in u.bag and R.service(u,"kitchen") and u.quests[7]==3)
	accept(3)
	assert(not R.service(u,"storage") and 26 not in u.bag and u.quests[7]==3)
	body.facing=PI
	act("skill",0,-1)
	server.tick(.26,{1:body,2:observer})
	assert(not u.practice and not u.trust[3] and 2 not in u.bag)
	hand_in(3)
	hand_in(0)
	assert(not R.service(u,"tools"))
	report(0)
	assert(u.chapter==8 and u.quests[7]==5 and u.trust==[1,1,1,1,1])
	assert(R.service(u,"practice") and R.service(u,"tools") and not R.service(u,"mill"))
	server.tick(1.,{1:body,2:observer})
	body.position=T.BENCH+Vector3.BACK*1.25
	act("process",pick,1)
	assert(not u.task and not server.manufacture(u,pick,1))
	accept(1)
	assert(R.side_slot(u,1)==R.PICK_SLOT)
	hand_pick(false)
	accept(0)
	body.position=T.WOOD_SAMPLE+Vector3.BACK*1.4
	act("inspect",0)
	hand_lesson(1)
	accept(2)
	hand_lesson(4)
	accept(3)
	win(0)
	hand_lesson(3)
	assert(u.kit[1]==62 and not u.kit[0])
	for index in [23,24]:
		body.position=server.deposits[index][1]+Vector3.BACK*1.4
		work("gather",index)
	assert(R.ready_side(u,1) and not u.kit[0])
	hand_pick(true)
	assert(u.kit[0]==61 and u.chapter==9)
	var ore=0
	assert(ore in server.veins and server.deposits[ore][0]==40)
	var point=server.deposits[ore][1]
	body.position=point+T.outward(point)*1.41
	work("gather",ore)
	if professions:
		assert(40 in u.bag and R.reporter(u)==1)
		for job in R.MENTORS.size():
			assert(R.trained_for(u,job) and u.kit[job]==61+job)
			assert(not server.manufacture(u,pick+job,1))
			var missing=u.duplicate(true)
			missing.kit[job]=0
			var recovered=server.manufacture(missing,pick+job,1)
			assert(recovered.kit==u.kit and recovered.skills==u.skills and recovered.gold==u.gold)
			assert(server.events.any(func(e): return e[0]==1 and T.JOBS[job] in e[1] and R.C.D[61+job][0] in e[1]))
		print("PASS level zero, five lessons, reports, isolation, recovery, wood and first ore")
		observer.free()
		body.free()
		quit()
		return
	report(1)
	assert(u.chapter==10 and R.service(u,"mill") and 40 in u.bag)
	body.position=T.BENCH+Vector3.BACK*1.25
	work("process",0)
	report(1)
	assert(u.chapter==2 and 54 in u.bag and not R.service(u,"forge"))
	var free=u.bag.count(0)
	assert(server.give(u,1,free-1))
	visit(1)
	assert(u.chapter==2 and u.bag.count(2)==1 and not u.offer)
	for i in free-1: server.take(u,u.bag.find(1))
	visit(1)
	assert(u.chapter==11 and u.bag.count(2)>=2 and u.offer)
	var n=u.bag.size()
	var slot=u.bag.find(2)
	act("upgrade",(2*(n+12)+slot)*n+u.bag.rfind(2),u.smith_seq)
	report(1)
	assert(u.chapter==1 and u.ranks[slot]==0)
	print("PASS welcome, five first errands, private services, ore and failed upgrade")
	# No contract or optional quest required for the rest of the main route.
	win(0)
	win(0)
	report(3)
	assert(u.chapter==3)
	for i in 3: win(1)
	report(3)
	assert(u.chapter==12)
	visit(5)
	assert(u.chapter==13 and R.service(u,"gems"))
	for i in 2: win(5,1)
	report(5)
	assert(u.chapter==4)
	body.position=R.Hex.MEMORIAL+Vector3.BACK*2
	act("ledger",4)
	assert(not u.toll)
	win(2)
	report(3)
	assert(u.chapter==14)
	win(2,3)
	win(7,3)
	report(3)
	assert(u.chapter==15 and u.toll==1)
	body.position=R.Hex.MEMORIAL+Vector3.BACK*2
	act("ledger",4)
	act("ledger",4)
	report(0)
	assert(u.chapter==5 and u.toll==2)
	report(0)
	assert(u.chapter==R.STORY_END and u.toll==3)
	for step in R.STORY_ORDER: assert(R.passed(u,step))
	assert(u.trust==[1,1,1,1,1] and not R.order_ids(u,-1))
	print("PASS complete campaign without contracts, gated bell, snowmen and ruins")
	for owner in R.LINES.size():
		accept(owner)
		if owner==3:
			win(0)
			hand_in(owner)
		else:
			var row=R.side(u,owner)
			assert(server.give(u,row[1],row[2]))
			hand_in(owner)
		assert(u.trust[owner]==2 and not R.order_ids(u,owner))
		accept(owner)
		match owner:
			0: win(1)
			1:
				server.give(u,51)
				hand_in(owner)
			2: act("sell",u.bag.find(28),28)
			3:
				win(1)
				assert(not R.order_ids(u,3))
				server.mobs[5].hp=1
				win(1)
			4:
				server.give(u,21)
				act("cook")
		if owner!=1:
			assert(u.trust[owner]==2 and not R.order_ids(u,owner))
			hand_in(owner)
		assert(u.trust[owner]==3 and R.order_ids(u,owner).size()==1,str(R.resident_name(owner)))
		for other in R.LINES.size(): assert(R.contracts(u,other)==(other<=owner))
	assert(server.users[2].chapter==0 and server.users[2].trust==[0,0,0,0,0])
	for owner in R.LINES.size():
		assert(server.events.any(func(e): return e[0]==1 and e[1]=="Odblokowano zlecenia • "+R.resident_name(owner)))
		assert(server.events.any(func(e): return e[0]==1 and e[1]=="Odblokowano • "+R.FIRST_SERVICE[owner]))
	print("PASS all 20 errands, independent contracts, unlock messages and observer")
	observer.free()
	body.free()
	quit()
