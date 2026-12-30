extends SceneTree
const Realm=preload("res://scripts/realm.gd")
const C=Realm.C
class FailedWrite extends "res://scripts/realm.gd":
	func save_user(_id,_draft=null): return false

func _initialize():
	var server=Realm.new()
	var gear=[]
	gear.resize(C.SLOTS.size())
	gear.fill(0)
	gear[C.BELT_SLOT]=14
	var probe={"gear":gear,"eggs":[86,87],"riposte":3.,"claw":0.}
	assert(server.echo_strike(probe,false,false,false,2.1)==26)
	assert(server.echo_strike(probe,false,false,false,2.)==0)
	probe.eggs=[82,84]
	assert(server.echo_strike(probe,true,true,true,1.)==30)
	assert(server.echo_strike(probe,false,true,false,1.)==0)
	probe.eggs=[80,0]
	probe.claw=12.
	assert(server.echo_strike(probe,false,false,false,1.)==10)
	for k in Realm.C.ECHOES:
		assert(Realm.C.echo_description(k).length()>0)
	var id=42
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(server.add(id,key,"Lena"))
	var path=server.users[id].path
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	for field in ["eggs","support","support_ready"]: old.erase(field)
	old.stock.resize(79)
	old.mastered.resize(79)
	old.stock[40]=1500
	old.orb_open=1
	old.orb=75
	old.orb_xp=32
	old.quality[30]=87
	old.ranks[30]=5
	old.xp=100
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(id,key,"Lena"))
	var u=server.users[id]
	assert(u.eggs==[0,0] and u.support==-1 and u.orb_xp==32 and u.stock[40]==1500)
	var body=preload("res://scripts/motor.gd").new()
	var wolf=server.mobs[0]
	body.position=wolf.p+Vector3.BACK
	u.peace=0.
	server.action(id,body,"assign_special",1,0)
	server.action(id,body,"assign_support",0,0)
	assert(u.special==1 and u.support==-1)
	u.xp=480
	server.recalc(u)
	u.peace=1.
	server.action(id,body,"assign_support",0,0)
	assert(u.support==-1)
	u.peace=0.
	server.action(id,body,"assign_support",0,0)
	assert(u.support==0)
	for k in [79,79,80,81,78,14]: assert(server.give(u,k))
	var n=u.bag.size()
	server.inventory(id,"swap",u.bag.find(79),n+13)
	assert(u.eggs==[0,0] and u.bag.count(79)==2)
	server.inventory(id,"swap",u.bag.find(14),n+C.BELT_SLOT)
	assert(u.gear[C.BELT_SLOT]==14 and C.egg_slots(u.gear)==2)
	var failed=FailedWrite.new()
	failed.users[id]=u
	var original=u.duplicate(true)
	failed.inventory(id,"swap",u.bag.find(79),n+13)
	failed.action(id,body,"support",0,0)
	assert(u==original)

	server.inventory(id,"swap",u.bag.find(79),n+13)
	server.inventory(id,"swap",u.bag.find(79),n+14)
	server.inventory(id,"swap",u.bag.find(78),n+14)
	assert(u.eggs==[79,0] and u.bag.count(79)==1)
	server.inventory(id,"swap",u.bag.find(80),n+14)
	server.inventory(id,"swap",u.bag.find(78),n+11)
	assert(u.bag.size()==33 and u.eggs==[79,80])
	assert(server.add(id,key,"Lena"))
	u=server.users[id]
	assert(u.eggs==[79,80] and u.support==0 and u.special==1 and u.orb==75 and u.orb_xp==32 and u.quality[33]==87 and u.ranks[33]==5)
	u.roll=.35
	u.sp=50.
	server.hurt(wolf,u,body)
	server.hurt(wolf,u,body)
	assert(u.sp==56.)
	u.bestiary[0]=50
	assert(server.echo_power(u,79)==9)
	u.roll=0.
	u.hp=50
	server.hurt(wolf,u,body)
	assert(u.hp==34 and u.sp==70.)
	server.action(id,body,"support",0,0)
	assert(u.cd[4]==35. and u.sp==55. and u.aura==6.)
	server.hurt(wolf,u,body)
	assert(u.hp==27 and u.sp==55.)
	server.inventory(id,"swap",u.bag.find(81),46)
	assert(u.eggs==[81,80] and u.bag.count(79)==2)
	server.assists[0][id]=server.now
	server.defeat(0)
	assert(u.cd[4]==33.)
	assert(server.add(id,key,"Lena"))
	u=server.users[id]
	assert(u.cd[4]>31 and u.eggs==[81,80])
	u.peace=0.
	server.action(id,body,"assign_support",1,0)
	server.action(id,body,"support",0,0)
	assert(u.support==1 and u.aura==0 and u.cd[4]>31)
	u.cd[4]=0.
	u.sp=10.
	server.action(id,body,"support",0,0)
	assert(u.sp==45. and u.aura==6.)
	server.tick(.1,{id:body})
	assert(is_equal_approx(u.sp,47.2))
	# Legacy eggs keep their original effects. New imprints survive inventory and save swaps.
	for kind in Realm.FOES.size():
		var seen={}
		var family=Realm.Book.family(kind)
		for j in 128:
			var egg=C.roll_egg(kind)
			assert(C.imprint_matches_family(egg,family))
			assert(ResourceLoader.exists(C.file(egg,"png")))
			seen[egg]=true
		assert(seen.size()==2*C.FAMILY_PROFILES[family].size())
	for kind in C.TRAITS.size():
		for actor in [{"kind":0,"effect_profiles":[kind],"hp":35,"max":100},{"gear":gear,"eggs":[C.imprint(kind,false),0],"hp":35,"maxhp":100}]:
			var target={"hp":30,"maxhp":100}
			var received=server.defend_traits(actor,20,0)
			var hit=server.strike_traits(actor,target,true,3.)
			assert(hit==[20,0,0,20,18,0,20,15,12,15][kind])
			assert(server.strike_traits(actor,target,true,3.)==[0,4,0,20,18,0,20,0,12,15][kind])
			actor.hp=100
			assert(received==20 and server.defend_traits(actor,20,0)==(19 if kind==2 else 16 if kind==5 else 20))
	u.lock=0.
	var old_hp=u.maxhp
	for kind in [0,5]:
		var imprint=C.imprint(kind,true)
		assert(server.give(u,imprint))
		server.inventory(id,"swap",u.bag.find(imprint),u.ranks.size()+1+int(kind==5))
	assert(u.maxhp==old_hp+24 and u.speed_bonus==10)
	assert(server.add(id,key,"Lena"))
	u=server.users[id]
	assert(u.eggs==[89,99] and u.maxhp==old_hp+24 and u.speed_bonus==10)
	assert(C.interval(1,u.speed_bonus)<C.interval(1))
	assert(not server.has_trait(u,0))
	server.inventory(id,"swap",u.bag.find(0),u.ranks.size()+2)
	assert(u.maxhp==old_hp and u.speed_bonus==10)
	# Belt removal needs room for the belt and each displaced egg.
	var empty_slots=u.bag.count(0)
	assert(server.give(u,1,empty_slots-1))
	var bag_before=u.bag.duplicate()
	var eggs_before=u.eggs.duplicate()
	n=u.bag.size()
	server.inventory(id,"swap",u.bag.find(0),n+C.BELT_SLOT)
	assert(u.gear[C.BELT_SLOT]==14 and u.eggs==eggs_before and u.bag==bag_before)
	server.take(u,u.bag.find(1))
	failed.users[id]=u
	bag_before=u.bag.duplicate()
	failed.inventory(id,"swap",u.bag.find(0),n+C.BELT_SLOT)
	assert(u.gear[C.BELT_SLOT]==14 and u.eggs==eggs_before and u.bag==bag_before)
	server.inventory(id,"swap",u.bag.find(0),n+C.BELT_SLOT)
	assert(u.gear[C.BELT_SLOT]==0 and u.eggs==[0,0] and u.bag.count(89)==1 and 14 in u.bag)
	assert(server.add(id,key,"Lena") and server.users[id].eggs==[0,0])

	# Earlier saves can have equipped eggs without a belt and no spare slot.
	u=server.users[id]
	server.take(u,u.bag.find(89))
	assert(server.give(u,1))
	u.eggs[0]=89
	assert(server.save_user(id) and server.add(id,key,"Lena"))
	u=server.users[id]
	assert(u.eggs==[89,0] and not u.speed_bonus and 89 not in u.bag)
	server.take(u,u.bag.find(1))
	assert(server.save_user(id) and server.add(id,key,"Lena"))
	u=server.users[id]
	assert(u.eggs==[0,0] and u.bag.count(89)==1 and not u.speed_bonus)
	print("PASS belt requirement, full bag, failed write and legacy egg recovery")
	print("PASS all species and belt triggers, inheritance, stats, persistence")
	body.free()
	DirAccess.remove_absolute(path)
	print("PASS old save, egg swaps, satchel, lore, dodge, hit, defeat, cooldown, skill costs")
	quit()
