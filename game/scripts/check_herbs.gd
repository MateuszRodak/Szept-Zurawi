extends SceneTree
const R=preload("res://scripts/realm.gd")
const T=R.T
func _initialize():
	var server=R.new()
	server.persistent=false
	server.load_world()
	assert(server.add(1,"herbs","Próba"))
	var u=server.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	var body=preload("res://scripts/motor.gd").new()
	u.kit=[61,62,63,64,65]
	assert(R.C.points(78.43)=="78" and R.C.points(15.)=="15")
	assert(T.rank(150,2)==4 and T.threshold(2,30)==16010)
	for level in range(5,31):
		assert(T.rank(T.threshold(2,level),2)==level)
		assert(T.gather_time(level)<T.gather_time(level-1))
		assert(T.extra_chance(level,68)>T.extra_chance(level-1,68))
	for job in 5:
		assert(T.max_rank(job)==30)
		var cap=T.threshold(job,T.max_rank(job))
		assert(cap==[12266,9276,16010,6572,10758][job])
		for level in range(5,31):
			var threshold=T.threshold(job,level)
			assert(T.rank(threshold-1,job)==level-1 and T.rank(threshold,job)==level)
			assert(threshold-T.threshold(job,level-1)>T.threshold(job,level-1)-T.threshold(job,level-2))
		u.skills[job]=cap-2
		assert(T.award(u.skills,job,10)==2 and u.skills[job]==cap)
		u.skills[job]+=7
		assert(T.award(u.skills,job,10)==0 and u.skills[job]==cap+7)
		var n=[0,23,server.deposits.find([46,Vector3(12.8,0,1)]),1000,server.deposits.find([49,Vector3(14,0,3)])][job]
		if job==3: server.carcasses[n]=[Vector3(32,0,-12),1,server.now+100.]
		var site=server.target_site(1,n)
		body.position=site[1]+Vector3.BACK*1.35
		if job==4:
			body.position=Vector3(12.6,0,3)
			n=T.school(server.deposits,body.position,T.fishing_water(body.position))
		server.action(1,body,"gather",n,1)
		assert(u.task and u.task.job==job,str(job))
		server.now+=7.
		server.work_tick(1,body,server.routes)
		assert(T.outputs(site).any(func(k): return k in u.bag) and u.skills[job]==cap+7)
		assert("PD" not in server.events.back()[1])
		server.stop_work(1)
	body.free()
	print("PASS integer satiety, thresholds, all five capped jobs, legacy overflow and gathering without XP")
	quit()
