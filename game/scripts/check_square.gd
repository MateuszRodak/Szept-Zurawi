extends SceneTree
const R=preload("res://scripts/realm.gd")
const H=R.Hex

func _initialize():
	run.call_deferred()

func run():
	var server=R.new()
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=server.routes
	world.build(false)
	server.setup()
	server.persistent=false
	server.load_world()
	assert(H.region(Vector3(0,4,-185))==4)
	assert(server.routes.clear(Vector3(0,4,-151),Vector3(0,4,-204),.36))
	for v in H.WINDING:
		assert(not server.routes.grid.is_point_solid(Vector2i(v)))
	var approach=Vector2i(roundi(H.MEMORIAL.x),roundi(H.MEMORIAL.z+2.))
	var reading=Vector2i(roundi(H.LETTER.x-1.6),roundi(H.LETTER.z))
	assert(server.routes.grid.get_id_path(Vector2i(0,-104),approach).size()>1)
	assert(server.routes.grid.get_id_path(approach,reading).size()>1)
	assert(not server.routes.clear(H.MEMORIAL+Vector3.BACK*2,H.LETTER))
	var body=preload("res://scripts/motor.gd").new()
	root.add_child(body)
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	assert(server.add(1,key,"Mewa"))
	var u=server.users[1]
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
		assert(R.C.DROPS[k].has(R.C.ECHOES[k]))
	for i in range(1,H.DRIFT.size()):
		var p=H.DRIFT[i-1]
		var q=H.DRIFT[i]
		assert(server.routes.clear(Vector3(p.x,0,p.y),Vector3(q.x,0,q.y),.36))
	server.action(1,body,"toll",0,0)
	assert(u.toll==0)
	body.position=R.POS[0]+Vector3.BACK*1.6
	for chapter in [0,1,2,3,4]:
		u.chapter=chapter
		server.action(1,body,"toll",0,0)
		assert(not u.toll and R.side_stage(u,"toll")==-1)
	u.chapter=5
	assert(R.side_stage(u,"toll")==0)
	server.action(1,body,"talk",0,0)
	assert(not u.toll and u.chapter==R.STORY_END)
	u.gold=0
	server.action(1,body,"toll",0,0)
	server.action(1,body,"ledger",4,0)
	assert(u.toll==1)
	body.position=H.MEMORIAL+Vector3.BACK*2
	server.action(1,body,"ledger",4,0)
	server.action(1,body,"toll",2,0)
	assert(u.toll==2 and u.echo_job==0)
	body.position=R.POS[0]+Vector3.BACK*1.6
	for j in 2: server.action(1,body,"toll",2,0)
	assert(u.gold==24 and u.toll==3)
	body.position=H.LETTER+Vector3.LEFT*1.6
	server.action(1,body,"ledger",3,0)
	assert(u.echo_job==1)
	var enemy=server.mobs.find_custom(func(m): return m.kind==2 and H.region(m.home)==3)
	server.assists[enemy][1]=server.now
	server.defeat(enemy)
	var imprint=u.echo_job
	assert(imprint in [R.C.imprint(2,false),R.C.imprint(2,true)])
	server.action(1,body,"ledger",3,0)
	server.action(1,body,"ledger",3,0)
	assert(u.echo_job==3 and u.bag.count(imprint)==1)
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
