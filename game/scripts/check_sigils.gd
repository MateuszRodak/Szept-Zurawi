extends SceneTree
const R=preload("res://scripts/realm.gd")
const C=R.C
func _initialize():
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(server.add(1,key,"Sarna"))
	var u=server.users[1]
	var legacy=JSON.parse_string(FileAccess.get_file_as_string(u.path))
	for field in ["orb_open","passive","orb"]: legacy.erase(field)
	legacy.stock.resize(74)
	legacy.mastered.resize(74)
	var file=FileAccess.open(u.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	assert(server.add(1,key,"Sarna"))
	u=server.users[1]
	assert(u.orb==0 and not u.orb_open and not u.passive)
	var body=preload("res://scripts/motor.gd").new()
	u.peace=0.
	server.action(1,body,"assign_passive",1,0)
	assert(not u.passive)
	u.xp=480
	u.gear[1]=71
	u.ranks[31]=4
	u.gear[0]=C.LONG_AXE
	u.quality[30]=87
	server.recalc(u)
	var base=u.maxhp
	var protection=u.armor
	server.action(1,body,"assign_passive",1,0)
	assert(u.passive==1)
	assert(server.give(u,76) and server.give(u,C.SEAL))
	var second=u.bag.find(76)
	server.inventory(1,"swap",second,42)
	assert(not u.orb and 76 in u.bag)
	server.inventory(1,"use",u.bag.find(C.SEAL),C.SEAL)
	assert(u.orb_open and not u.orb and u.maxhp==base and C.SEAL not in u.bag)
	assert(server.give(u,75))
	server.inventory(1,"swap",u.bag.find(75),42)
	assert(u.orb==75 and u.maxhp==base+36)
	u.hp=1
	for k in [7,1,C.LONG_AXE]:
		u.gear[0]=k
		server.recalc(u)
		assert(is_equal_approx(u.passive_hit/C.interval(k),u.maxhp*.01))
	u.peace=1.
	server.action(1,body,"assign_passive",2,0)
	assert(u.passive==1)
	u.peace=0.
	server.inventory(1,"swap",second,42)
	assert(u.orb==76 and u.bag[second]==75 and u.maxhp==base and u.armor==protection+2)
	server.action(1,body,"assign_passive",2,0)
	assert(u.armor==protection and is_equal_approx(u.passive_hit/C.interval(C.LONG_AXE),2.9))
	var m=server.mobs[0]
	body.position=m.p+Vector3.BACK
	u.hp=u.maxhp
	server.hurt(m,u,body)
	assert(u.hp==base-16+u.armor)
	var swing={"weapon":C.LONG_AXE,"dir":PI,"target":0,"heavy":false}
	u.combo=1
	u.crit=0
	u.attack=swing
	var bonus=u.passive_hit
	u.passive_hit=0.
	seed(513)
	server.strike(1,body)
	var first=m.max-m.hp
	u.passive_hit=bonus
	u.attack=swing
	seed(513)
	server.strike(1,body)
	assert(first>0 and m.max-m.hp-2*first in [floori(bonus),ceili(bonus)])
	assert(server.add(2,key,"Sarna"))
	var v=server.users[2]
	assert(v.passive==2 and v.orb==76 and v.orb_open and v.quality[30]==87 and v.ranks[31]==4)
	server.inventory(2,"swap",42,v.bag.find(0))
	assert(not v.orb and v.orb_open and 76 in v.bag)
	server.trade(2,"buy",1,77)
	v.gold=18
	server.trade(2,"buy",1,77)
	assert(v.gold==18 and 77 not in v.bag)
	assert(server.give(v,77))
	server.inventory(2,"swap",42,v.bag.find(77))
	assert(v.crit==13 and v.gold==18)
	assert(C.DROPS[5][C.SEAL]==.005 and not C.material(C.SEAL))
	for k in [74,75,76,77]:
		assert(load(C.file(k,"png")) and load(C.file(k,"glb")))
	DirAccess.remove_absolute(u.path)
	body.free()
	print("PASS passive scaling, actual armor loss, unlock, exchange, persistence and gear")
	quit()
