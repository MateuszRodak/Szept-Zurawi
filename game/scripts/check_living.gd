extends SceneTree
func _initialize():
	var realm=preload("res://scripts/realm.gd").new()
	realm.persistent=false
	assert(realm.add(77,"probe","Iga"))
	var u=realm.users[77]
	u.gold=10
	preload("res://scripts/test_progress.gd").at_step(u,3)
	u.offer=[14,11,12]
	realm.give(u,19)
	realm.forge(77,"craft",14,u.revision)
	assert(19 in u.bag and u.gold==10)
	realm.give(u,20)
	realm.forge(77,"craft",14,u.revision)
	assert(14 in u.bag and 19 not in u.bag and 20 not in u.bag and u.gold==7)
	var body=preload("res://scripts/motor.gd").new()
	realm.action(77,body,"pathway",2,0)
	assert(u.pathway==0)
	u.level=2
	realm.action(77,body,"pathway",2,0)
	realm.action(77,body,"skill",2,0)
	assert(u.pathway==2 and u.sp==84)
	body.free()
	print("PASS forge and courier path")
	quit()
