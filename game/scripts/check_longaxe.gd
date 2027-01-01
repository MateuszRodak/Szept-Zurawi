extends SceneTree
const R=preload("res://scripts/realm.gd")
const C=R.C
const AXE=C.LONG_AXE
class Success extends "res://scripts/realm.gd":
	func roll_upgrade(chance):
		assert(chance==50)
		return true

func _initialize():
	var server=Success.new()
	server.persistent=false
	assert(server.add(1,"axe","Mila"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=R.POS[1]
	u.xp=260
	preload("res://scripts/test_progress.gd").at_step(u,3)
	u.gold=40
	server.recalc(u)
	assert(C.file(AXE,"glb").ends_with("i83.glb"))
	assert(C.interval(AXE)>C.interval(6))
	print("interval ",C.interval(AXE)," DPS ",C.dps(AXE))
	u.offer=[AXE,11,14]
	server.action(1,body,"pin_design",AXE,u.revision)
	server.action(1,body,"reroll",R.Forge.fee(u.level),u.revision)
	assert(u.offer[0]==AXE and u.locks==1 and u.gold==37)
	for i in 2:
		for k in [55,55,52,51]: assert(server.give(u,k))
		server.action(1,body,"craft",AXE,u.revision)
	assert(u.bag.count(AXE)==2 and u.gold==9)
	u.gear[2]=9
	server.inventory(1,"swap",u.bag.find(AXE),30)
	assert(u.gear[0]==AXE and u.gear[2]==0 and 9 in u.bag)
	server.inventory(1,"swap",u.bag.find(9),32)
	assert(u.gear[0]==AXE and not u.gear[2] and 9 in u.bag)
	server.action(1,body,"upgrade",(AXE*u.ranks.size()+30)*30+u.bag.find(AXE),u.smith_seq)
	assert(u.ranks[30]==1 and AXE not in u.bag and u.power==6)
	var wolf=server.mobs[0]
	body.position=wolf.home+Vector3.BACK*2.9
	body.facing=PI
	for mob in server.mobs: mob.wind=100.
	server.set_auto(u,true)
	server.action(1,body,"skill",0,-1)
	assert(u.sp==84 and u.attack.weapon==AXE)
	var hp=wolf.hp
	for tick in 95:
		body.last_input=Time.get_ticks_msec()
		server.tick(1./60.,{1:body})
		if tick==40: assert(wolf.hp==hp)
		if tick==45: assert(wolf.hp<hp and u.focus==0)
	assert(u.attack.automatic and u.combo==2)
	server.action(1,body,"skill",2,-1)
	assert(u.roll>0 and not u.attack)
	body.free()
	print("PASS axe pinned reroll, manufacture, equipment, upgrade, windup, auto and dodge")
	quit()
