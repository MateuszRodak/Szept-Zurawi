extends SceneTree
const C=preload("res://scripts/catalog.gd")
class Trial extends "res://scripts/realm.gd":
	var win=true
	var deny=false
	var last_chance=0
	func roll_upgrade(chance):
		last_chance=chance
		return win
	func save_user(id,draft=null):
		if deny: return false
		return super.save_user(id,draft)

func _initialize():
	var r=Trial.new()
	var key=Crypto.new().generate_random_bytes(18).hex_encode()
	assert(r.add(1,key,"Próba"))
	var u=r.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=r.POS[1]
	preload("res://scripts/test_progress.gd").at_step(u,3)
	u.xp=1100
	r.recalc(u)
	var base=u.power
	assert(r.give(u,1))
	var copy=u.bag.find(1)
	var pair=(u.ranks.size()+30)*30+copy
	var seq=u.smith_seq
	r.deny=true
	r.action(1,body,"upgrade",pair,seq)
	assert(u.bag[copy]==1 and u.ranks[30]==0)
	r.deny=false
	r.action(1,body,"upgrade",(u.ranks.size()+copy)*30+copy,seq)
	assert(u.bag[copy]==1)
	r.action(1,body,"upgrade",pair,seq)
	assert(r.last_chance==50 and u.bag[copy]==0 and u.ranks[30]==1 and u.power==base+2)
	assert(r.give(u,1))
	r.action(1,body,"upgrade",pair,u.smith_seq)
	assert(u.bag[copy]==1 and u.ranks[30]==1)
	u.ranks[copy]=1
	r.action(1,body,"upgrade",pair,seq)
	assert(u.bag[copy]==1)
	r.win=false
	r.action(1,body,"upgrade",pair,u.smith_seq)
	assert(u.bag[copy]==0 and u.ranks[30]==1 and u.power==base+2)
	r.win=true
	for rank in range(1,10):
		assert(r.give(u,1))
		u.ranks[copy]=rank
		var material=r.Forge.finish(1,rank)
		if material:
			var before=u.duplicate(true)
			var original_seq=u.smith_seq
			r.action(1,body,"upgrade",pair,original_seq)
			assert(u==before)
			u.stock[material]=1
			var food=r.Forge.DISHES[rank-3]
			r.action(1,body,"upgrade",pair,original_seq)
			assert(u.stock[material]==1 and u.bag[copy]==1 and not r.Forge.opportunity(before,u))
			assert(r.give(u,food))
			assert(r.Forge.opportunity(before,u)!="")
			assert(r.Forge.opportunity(u,u)=="")
			r.deny=true
			r.action(1,body,"upgrade",pair,original_seq)
			assert(u.stock[material]==1 and u.bag[copy]==1 and u.ranks[30]==rank and food in u.bag)
			r.deny=false
			r.win=false
			r.action(1,body,"upgrade",pair,original_seq)
			assert(u.stock[material]==0 and u.bag[copy]==0 and u.ranks[30]==rank and food not in u.bag)
			u.stock[material]=1
			r.win=true
			assert(r.give(u,1))
			assert(r.give(u,food))
			u.ranks[copy]=rank
			if rank==5:
				u.stock[material]=0
				assert(r.give(u,material))
		r.action(1,body,"upgrade",pair,u.smith_seq)
		if material: assert(r.Forge.supply(u,material)==0 and r.Forge.DISHES[rank-3] not in u.bag)
		if rank<9: assert(r.last_chance==[50,45,40,35,30,25,20,15,10][rank])
		assert(u.ranks[30]==mini(rank+1,9))
		assert(u.bag[copy]==int(rank==9))
	if "--dishes" in OS.get_cmdline_user_args():
		body.free()
		print("PASS +1..+9, no food before +4, mandatory dish, rejected save, failure and success")
		quit()
		return
	r.inventory(1,"swap",30,20)
	r.inventory(1,"swap",20,21)
	assert(u.ranks[21]==9 and u.ranks[30]==0)
	var other=Trial.new()
	assert(other.add(2,key,"Próba"))
	assert(other.users[2].ranks[21]==9 and other.users[2].mastered[1]==9)
	other.inventory(2,"swap",21,30)
	assert(other.users[2].power==base+19)
	var loaded=other.users[2]
	loaded.gear=[1,71,9,10,11,12,13,14,15,39,4,0,0]
	for i in range(30,42): loaded.ranks[i]=2
	other.recalc(loaded)
	assert(C.attributes(12,9).sprint<11)
	assert(loaded.armor==12 and loaded.crit==10 and loaded.sprint_cost==5 and loaded.reduction==80)
	assert(loaded.power==loaded.level-1+3+4)
	assert(loaded.maxhp==120+8*(loaded.level-1)+28+32+34+18+6)
	var ui=preload("res://scripts/interface.gd").new()
	ui.stats=loaded
	assert(ui.comparison(71,2).is_empty())
	assert(ui.comparison(71,0).size()==2)
	assert(C.span(1,loaded.power)=="22–26")
	ui.music.free()
	ui.free()
	DirAccess.remove_absolute(u.path)
	body.free()
	for k in C.D.size():
		if C.D[k][1]<0: continue
		for rank in 9:
			var material=r.Forge.finish(k,rank)
			if rank>=3: assert(C.material(material))
			else: assert(not material)
			if k in C.WEAPONS: assert(C.weapon_bonus(k,rank+1)-C.weapon_bonus(k,rank)>=2)
			assert(C.attributes(k,rank)!=C.attributes(k,rank+1),str(k))
	print("PASS safe failure, stale request, self, unequal rank, +9 cap, save and equip, gear stats")
	quit()
