extends SceneTree
const Realm=preload("res://scripts/realm.gd")
var passed=true

func check(condition,title):
	if not condition:
		push_error(title)
		passed=false
	else: print("OK ",title)

func _initialize():
	var r=Realm.new()
	var p=preload("res://scripts/motor.gd").new()
	root.add_child(p)
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	r.add(7,key,"Tester")
	var u=r.users[7]
	var actors={7:p}
	p.position=Vector3(0,0,9)
	r.action(7,p,"talk",0,0)
	check(u.gold==0,"NPC range")
	p.position=Realm.POS[0]
	r.action(7,p,"talk",0,0)
	r.action(7,p,"talk",0,0)
	check(u.gold==12 and u.xp==50 and u.bag[0]==2,"quest once")
	r.action(7,p,"swap",0,30)
	check(u.gear[0]==1,"reject invalid gear")
	r.action(7,p,"swap",0,31)
	check(u.gear[1]==2,"equip")
	for i in 10:
		var mob=r.mobs[i]
		p.position=mob.p
		for j in 8:
			if mob.hp==0: break
			r.action(7,p,"skill",0,0)
			var hp=mob.hp
			r.action(7,p,"skill",0,0)
			check(mob.hp==hp,"cooldown") if i==0 and j==0 else null
			r.tick(.45,actors)
		r.action(7,p,"pickup",0,0)
		u.hp=100
		u.dead=0.
	check(u.quests[1]==5 and u.quests[2]==5 and u.loot.is_empty(),"kills and loot")
	p.position=Vector3(0,0,-41)
	r.tick(.1,actors)
	p.position=Realm.POS[1]
	r.action(7,p,"talk",1,1)
	check(u.quests==[1,5,5,1,1] and u.xp==450 and u.gold==90,"five quests and trade")
	var again=Realm.new()
	again.add(8,key,"Tester")
	check(again.users[8].quests==u.quests and again.users[8].gear==u.gear and again.users[8].bag==u.bag,"save and reload")
	DirAccess.remove_absolute(u.path)
	r.persistent=false
	var enemy=r.mobs[10]
	p.position=enemy.p
	u.block=true
	p.last_input=Time.get_ticks_msec()
	r.tick(.1,actors)
	check(u.hp>90 and u.hp<100,"block")
	u.block=false
	u.hp=1
	enemy.timer=0
	r.tick(.1,actors)
	check(u.dead>0,"death")
	r.tick(4.5,actors)
	check(u.hp==100 and p.position.z==4,"respawn")
	r.tick(14.,actors)
	check(r.mobs[9].hp>0,"enemy respawn")
	quit(0 if passed else 1)
