extends SceneTree
class Trial extends "res://scripts/realm.gd":
	var fail=false
	func save_user(_id,_draft=null): return not fail

func _initialize():
	var r=Trial.new()
	r.world_path="user://seams-"+Crypto.new().generate_random_bytes(18).hex_encode()+".json"
	r.load_world()
	assert(r.veins.size()==r.groups.size())
	for group in r.groups:
		var ore=r.deposits[group[0]][0]
		for index in group: assert(r.deposits[index][0]==ore)
		assert(group.filter(func(i): return i in r.veins).size()==1)
	var body=preload("res://scripts/motor.gd").new()
	var group=r.groups[3]
	var n=group.filter(func(i): return i in r.veins)[0]
	var point=r.deposits[n][1]
	body.position=point+r.T.outward(point)*1.41
	for id in [1,2]:
		assert(r.add(id,Crypto.new().generate_random_bytes(20).hex_encode(),"Gość"))
		preload("res://scripts/test_progress.gd").at_step(r.users[id],3)
		r.users[id].kit[0]=61
	var total=r.veins[n][0]
	r.action(1,body,"gather",n,1)
	r.action(2,body,"gather",n,1)
	assert(r.users[1].task and not r.users[2].task)
	r.action(1,body,"stop_mining",n,0)
	assert(not r.users[1].task and not r.leases.has(n))
	assert(r.veins[n][0]==total)
	r.fail=true
	r.action(1,body,"gather",n,1)
	r.now+=6.
	r.work_tick(1,body,r.routes)
	assert(r.veins[n][0]==total and 40 not in r.users[1].bag)
	r.fail=false
	var id=1
	r.action(id,body,"gather",n,1)
	for cycle in total:
		assert(r.users[id].task.node==n)
		r.action(2,body,"gather",n,1)
		assert(not r.users[2].task)
		r.now+=6.
		r.work_tick(id,body,r.routes)
		r.work_tick(id,body,r.routes)
		assert(r.veins[n][0]==total-cycle-1)
		assert(r.users[1].skills[0]+r.users[2].skills[0]==10*(cycle+1))
		var saved=Trial.new()
		saved.world_path=r.world_path
		saved.load_world()
		assert(saved.veins[n]==r.veins[n])
		assert(saved.depleted.has(n)==(cycle==total-1))
	assert(not r.target_site(1,n) and not r.users[1].task)
	r.now=r.depleted[n]+1.
	r.expire_resources()
	assert(n in r.hidden_ore and r.veins.size()==r.groups.size())
	DirAccess.remove_absolute(r.world_path)
	body.free()
	var u=r.users[1]
	u.satiety=75.
	assert(r.C.meal(31,75.)==[25.,100.,45.])
	assert(r.give(u,31,2))
	var slot=u.bag.find(31)
	for i in 2: r.inventory(1,"use",slot,31)
	assert(u.qty[slot]==1 and u.satiety==100.)
	print("PASS shared seams, reservation, rollback, persistence, respawn, food cap")
	quit()
