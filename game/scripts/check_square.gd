extends SceneTree
const R=preload("res://scripts/realm.gd")
const H=R.Hex

func _initialize():
	run.call_deferred()

func check_empty_egg(server):
	const C=R.C
	const EGG=C.EMPTY_EGG
	assert(load(C.file(EGG,"png")) and load(C.file(EGG,"glb")))
	assert(C.belt_egg(EGG) and EGG not in C.effect_owner and EGG not in C.EGGS)
	assert(C.visible_title(0,EGG)=="Puste jajo" and "+10" in C.detail(EGG,0))
	for variant in R.Book.VARIANTS.size(): assert(EGG not in C.egg_pool(variant))
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	var body=preload("res://scripts/motor.gd").new()
	root.add_child(body)
	body.position=H.LETTER+Vector3.BACK*1.6
	assert(server.add(1,key,"Mewa"))
	var u=server.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,R.STORY_END)
	server.action(1,body,"ledger",3,0)
	assert(u.echo_job==1)
	var enemy=server.mobs.find_custom(R.echo_target)
	assert(enemy>=0)
	server.assists[enemy][1]=server.now
	server.defeat(enemy)
	assert(u.echo_job==2 and EGG not in u.bag)
	var known=u.bestiary.duplicate()
	var base=u.maxhp
	var pocket=u.ranks.size()+1
	var belt=u.bag.size()+C.BELT_SLOT
	var gold=u.gold
	for j in 2: server.action(1,body,"ledger",3,0)
	assert(u.echo_job==3 and u.bag.count(EGG)==1 and u.gold==gold and u.maxhp==base)
	server.inventory(1,"swap",u.bag.find(EGG),pocket)
	assert(not u.eggs[0] and u.bag.has(EGG) and u.maxhp==base)
	u.eggs[0]=EGG
	server.recalc(u)
	assert(u.maxhp==base)
	u.eggs[0]=0
	assert(server.give(u,14))
	server.inventory(1,"swap",u.bag.find(14),belt)
	var belted=u.maxhp
	server.inventory(1,"swap",u.bag.find(EGG),pocket)
	assert(u.eggs[0]==EGG and u.maxhp==belted+10 and u.hp<=belted)
	for j in 2: server.action(1,body,"ledger",3,0)
	assert(u.echo_job==4 and u.gold==gold+18 and not u.imprints and u.bestiary==known)
	assert(server.add(1,key,"Mewa"))
	u=server.users[1]
	assert(u.eggs[0]==EGG and u.maxhp==belted+10 and not u.imprints)
	u.hp=u.maxhp
	server.inventory(1,"swap",u.bag.find(0),pocket)
	assert(u.maxhp==belted and u.hp==belted)
	server.inventory(1,"swap",u.bag.find(EGG),pocket+1)
	assert(u.maxhp==belted+10)
	server.inventory(1,"swap",u.bag.find(0),belt)
	assert(u.eggs==[0,0] and u.maxhp==base and u.bag.count(EGG)==1)
	# Old rewards already collected share IDs with loot. Only convert the pending ID.
	server.take(u,u.bag.find(EGG))
	assert(server.give(u,92))
	u.echo_job=92
	assert(server.save_user(1) and server.add(1,key,"Mewa"))
	u=server.users[1]
	assert(u.echo_job==2 and u.bag.count(92)==1 and EGG not in u.bag)
	server.action(1,body,"ledger",3,0)
	assert(u.bag.count(EGG)==1 and u.bag.count(92)==1 and not u.imprints)
	DirAccess.remove_absolute(u.path)
	print("PASS Mira reward, pending save, belt only, +10 max HP, removal, reload, no discovery")
	return true

func run():
	var server=R.new()
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=server.routes
	world.build(false)
	server.setup()
	server.persistent=false
	if "--empty-egg" in OS.get_cmdline_user_args():
		server.persistent=true
		assert(check_empty_egg(server))
		quit()
		return
	server.load_world()
	assert(H.region(Vector3(0,4,-185))==4)
	assert(server.routes.clear(Vector3(0,4,-151),Vector3(0,4,-204),.36))
	for v in H.WINDING:
		assert(not server.routes.grid.is_point_solid(Vector2i(v)))
	var approach=Vector2i(roundi(H.MEMORIAL.x),roundi(H.MEMORIAL.z+2.))
	var reading=Vector2i(roundi(H.LETTER.x),roundi(H.LETTER.z+1.6))
	assert(server.routes.grid.get_id_path(Vector2i(0,-104),approach).size()>1)
	assert(server.routes.grid.get_id_path(approach,reading).size()>1)
	var bell=H.MEMORIAL+Vector3.BACK*2.
	var desk=H.LETTER+Vector3.BACK*1.6
	assert(bell.distance_to(desk)>=14. and server.routes.clear(bell,desk,.45))
	assert(server.routes.clear(bell,H.LETTER+Vector3.LEFT*.7))
	assert(server.routes.clear(desk,H.MEMORIAL+Vector3.RIGHT*1.35))
	for point in [H.MEMORIAL,H.LETTER,H.LETTER+Vector3.FORWARD*1.63,H.MEMORIAL+Vector3(3.53,0,-1.28)]:
		assert(not server.routes.clear(point,point,.35))
	for i in 33:
		var point=bell.lerp(desk,i/32.)
		assert(absf(world.elevation(point.x,point.z)-bell.y)<.03)
	var body=preload("res://scripts/motor.gd").new()
	root.add_child(body)
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	assert(server.add(1,key,"Mewa"))
	var u=server.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	u.kit[0]=61
	u.skills[0]=150
	for i in server.groups[-2]+server.groups[-1]:
		var point=server.deposits[i][1]
		body.position=point+Vector3.BACK*1.65
		assert(server.reachable(server.routes,body.position,point))
		if i in server.veins:
			server.action(1,body,"gather",i,1)
			assert(u.task and u.task.node==i)
			server.stop_work(1)
	body.position=Vector3(-120,-.9,-50.)
	u.kit[4]=65
	u.skills[4]=80
	var fishing=R.T.school(server.deposits,body.position,R.T.fishing_water(body.position))
	server.action(1,body,"gather",fishing,1)
	assert(u.task and u.task.job==4)
	server.stop_work(1)
	for k in R.FOES.size():
		assert(R.C.EGG_ODDS[k]>0. and R.C.EGG_ODDS[k]<=1.)
	for i in range(1,H.DRIFT.size()):
		var p=H.DRIFT[i-1]
		var q=H.DRIFT[i]
		assert(server.routes.clear(Vector3(p.x,0,p.y),Vector3(q.x,0,q.y),.36))
	body.position=H.MEMORIAL+Vector3.BACK*2
	for step in R.STORY_ORDER:
		if step==15: break
		preload("res://scripts/test_progress.gd").at_step(u,step)
		server.action(1,body,"ledger",4,0)
		assert(not u.toll and server.near_record(u,body.position)!=4)
	preload("res://scripts/test_progress.gd").at_step(u,15)
	u.gold=0
	for j in 2: server.action(1,body,"ledger",4,0)
	assert(u.toll==2 and u.chapter==15 and u.gold==0 and R.reporter(u)==0 and u.echo_job==0)
	body.position=R.POS[0]+Vector3.BACK*1.6
	for j in 2: server.action(1,body,"report",0,15)
	for j in 2: server.action(1,body,"report",0,5)
	assert(u.gold==R.MAIN[15][4]+R.MAIN[5][4] and u.toll==3 and u.chapter==R.STORY_END)
	body.position=desk
	server.action(1,body,"ledger",3,0)
	assert(u.echo_job==1)
	var enemy=server.mobs.find_custom(func(m): return m.kind==2 and H.region(m.home)==3)
	server.assists[enemy][1]=server.now
	server.defeat(enemy)
	assert(u.echo_job==2)
	var imprint=R.C.EMPTY_EGG
	server.action(1,body,"ledger",3,0)
	server.action(1,body,"ledger",3,0)
	assert(u.echo_job==3 and u.bag.count(imprint)==1 and not u.imprints)
	assert(server.give(u,14))
	server.inventory(1,"swap",u.bag.find(14),u.bag.size()+R.C.BELT_SLOT)
	server.inventory(1,"swap",u.bag.find(imprint),u.ranks.size()+1)
	server.action(1,body,"ledger",3,0)
	assert(u.echo_job==4 and u.eggs[0]==imprint)
	u.gold=0
	server.persistent=true
	for i in [2,1,1,0]:
		body.position=H.RECORDS[i]+Vector3.BACK*1.5
		server.action(1,body,"ledger",i,0)
	assert(u.records==3 and u.gold==16 and 56 not in u.bag)
	body.position=H.RECORDS[2]+Vector3.BACK*1.56
	assert(server.give(u,1,u.bag.count(0)))
	server.action(1,body,"ledger",2,0)
	assert(u.records==3)
	server.take(u,u.bag.find(1))
	server.action(1,body,"ledger",2,0)
	assert(server.add(2,key,"Mewa"))
	var saved=server.users[2]
	server.action(2,body,"ledger",2,0)
	assert(saved.toll==3 and saved.echo_job==4 and saved.eggs[0]==imprint)
	assert(saved.records==7 and saved.gold==16 and 56 in saved.bag and saved.qty[saved.bag.find(56)]==2)
	DirAccess.remove_absolute(u.path)
	print("PASS passage, winding route, ore reach, records, full bag and single payout after reload")
	quit()
