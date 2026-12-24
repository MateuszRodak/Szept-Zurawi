extends SceneTree
const R=preload("res://scripts/realm.gd")
const T=preload("res://scripts/resources.gd")

func _initialize():
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	server.world_path="user://world-"+key+".json"
	assert(server.add(1,key,"Próba"))
	var u=server.users[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	var body=preload("res://scripts/motor.gd").new()
	var silver=server.deposits.find([43,Vector3(-53,0,-21)+R.Hex.SHIFT])
	assert(silver>=0)
	server.veins[silver]=[1,2]
	body.position=server.deposits[silver][1]+Vector3.RIGHT*1.35
	u.kit[0]=61
	server.action(1,body,"gather",silver,0)
	assert(not u.task)
	u.skills[0]=80
	u.gold=12
	server.give(u,55)
	server.give(u,52)
	body.position=T.BENCH+Vector3.BACK
	server.action(1,body,"process",T.MILL.size()+T.KITCHEN.size()+5,1)
	assert(u.task)
	server.now+=3.
	server.work_tick(1,body,server.routes)
	assert(u.kit[0]==66 and u.gold==7 and 55 not in u.bag)
	body.position=server.deposits[silver][1]+Vector3.RIGHT*1.35
	server.action(1,body,"gather",silver,1)
	assert(u.task.duration<5.)
	server.action(1,body,"skill",0,-1)
	assert(not u.task and not server.leases and 43 not in u.bag)
	u.lock=0
	u.attack={}
	server.action(1,body,"gather",silver,1)
	server.now+=6.
	server.work_tick(1,body,server.routes)
	assert(43 in u.bag and u.skills[0]==94)
	var resumed=R.new()
	resumed.world_path=server.world_path
	resumed.load_world()
	assert(resumed.depleted[silver]>650.)
	assert(resumed.add(2,key,"Próba"))
	assert(resumed.users[2].kit[0]==66 and resumed.users[2].gold==7)
	DirAccess.remove_absolute(server.world_path)
	DirAccess.remove_absolute(u.path)
	body.free()
	print("PASS mastery, rare ore, combat cancellation, tool and world persistence")
	quit()
