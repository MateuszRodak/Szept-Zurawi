extends SceneTree
const R=preload("res://scripts/realm.gd")
const B=R.Book
const C=R.C
class Trial extends "res://scripts/realm.gd":
	var deny=false
	var drops=[]
	func roll_loot(_kind):
		return drops
	func save_user(id,draft=null):
		if deny: return false
		return super.save_user(id,draft)

func notices(server,id):
	return server.events.filter(func(e): return e[0]==id and e[1]=="bestiary").size()

func defeat(server,id,index):
	server.assists[index][id]=server.now
	server.mobs[index].hp=0
	server.defeat(index)

func check_variants():
	var server=Trial.new()
	server.persistent=false
	assert(server.add(1,"a","Test"))
	var u=server.users[1]
	for key in B.ATTRIBUTES:
		assert(B.CATEGORIES.has(B.ATTRIBUTES[key].category) and not B.discovered(u,key))
	assert(B.members(u.species).is_empty())
	for id in B.VARIANTS.size():
		var row=B.VARIANTS[id]
		var mob={"kind":row.kind}
		if row.has("tag"): mob[row.tag]=true
		assert(B.identify(mob)==id)
		var categories=[]
		assert(B.VARIANTS[id].kind in range(R.FOES.size()))
		for key in B.VARIANTS[id].attributes:
			assert(key in B.ATTRIBUTES and B.ATTRIBUTES[key].category not in categories)
			categories.append(B.ATTRIBUTES[key].category)
		assert("family" in categories)
	assert(B.attributes("family").size()==6 and B.attributes("style").size()==6)
	for kind in [6,4,4]:
		defeat(server,1,server.mobs.find_custom(func(m): return m.kind==kind))
		if kind==6:
			assert(B.members(u.species)==[6] and B.discovered(u,B.Attribute.BEAR))
			assert(u.species[4]==0 and u.bestiary[3]==1)
	assert(B.members(u.species,B.Attribute.BEAR)==[4,6])
	assert(u.species[4]==2 and u.species[6]==1 and u.bestiary[3]==3 and notices(server,1)==2)
	var miner=server.mobs.find_custom(func(m): return m.has("miner"))
	defeat(server,1,miner)
	assert(B.members(u.species,B.Attribute.GOBLIN)==[B.MINING_GOBLIN])
	assert(B.members(u.species,B.Attribute.MINER)==[B.MINING_GOBLIN])
	assert(u.bestiary[1]==1 and u.bestiary[8]==1 and not u.species[1] and not u.species[3])
	assert(not B.discovered(u,B.Attribute.UNDEAD))
	defeat(server,1,5)
	assert(u.species[1]==1 and u.bestiary[1]==2 and u.bestiary[8]==1)
	defeat(server,1,12)
	assert(B.members(u.species,B.Attribute.MINER)==[3,B.MINING_GOBLIN])
	assert(B.members(u.species,B.Attribute.UNDEAD)==[3] and u.bestiary[8]==2)
	assert(not B.discovered(u,B.Attribute.WARRIOR) and not u.imprints)
	assert(notices(server,1)==5)
	print("PASS two bears, two goblins, shared miner style, private variant counts")

func check_old_goblins(server,key,path):
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	old.species=old.species.slice(0,9)
	old.species[1]=7
	old.species[3]=3
	old.bestiary[1]=7
	old.bestiary[8]=10
	old.imprints=8
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(4,key,"Próba"))
	var u=server.users[4]
	assert(u.species[1]==0 and u.species[9]==7 and u.imprints==8 and u.bestiary[8]==10)
	assert(server.save_user(4) and server.add(5,key,"Próba"))
	assert(u.species==server.users[5].species)
	old.erase("species")
	file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(6,key,"Próba"))
	var unknown=server.users[6]
	assert(unknown.bestiary[1]==7 and B.members(unknown.species,B.Attribute.GOBLIN).is_empty())
	print("PASS old combined goblin counter, ambiguous history, existing effect and second login")

func check_family_effects(server):
	for mob in server.mobs:
		for profile in mob.effect_profiles:
			assert(profile in C.FAMILY_PROFILES[B.family(mob.kind)])
		if B.family(mob.kind)==B.Attribute.BEAR:
			assert(mob.effect_profiles==C.FAMILY_PROFILES[B.Attribute.BEAR])
		assert(mob.max==R.monster_hp(mob))
	assert(server.add(10,"family","Test"))
	assert(server.add(11,"other_family","Test"))
	var bear=B.Attribute.BEAR
	var u=server.users[10]
	var trait_egg=C.imprint(6,false)
	var passive=C.imprint(4,true)
	for kind in [4,6]:
		var index=server.mobs.find_custom(func(m): return m.kind==kind)
		var point=server.mobs[index].p
		server.drops=[[trait_egg,1],[passive,1]]
		defeat(server,10,index)
		if kind==4:
			assert(u.imprints==0 and u.species[6]==0)
		server.collect(10,point,0)
		assert(C.imprint_known(u.imprints,trait_egg) and C.imprint_known(u.imprints,passive))
		assert(not C.imprint_known(u.imprints,C.imprint(6,true)))
	assert(notices(server,10)==4 and not server.users[11].imprints)
	assert(B.members(u.species,bear)==[4,6])
	assert(u.imprints==(1<<12 | 1<<9))
	assert(C.family_effects_known(u.imprints,bear))
	assert(not C.family_effects_known(u.imprints,B.Attribute.UNDEAD))
	assert(not C.imprint_matches_family(trait_egg,B.Attribute.UNDEAD))
	# A legacy mask can include an effect even when the kill history is absent.
	var ui=preload("res://scripts/interface.gd").new()
	ui.stats=server.users[11]
	ui.stats.imprints=u.imprints
	assert(ui.book_entry_known(bear) and not ui.book_entry_known(B.Attribute.UNDEAD))
	ui.music.free()
	ui.free()
	for distance in [2.,2.55,2.7,3.8]:
		for serial in 12:
			for previous in [-1,12,13,14]:
				assert(R.Threat.choose(4,distance,previous,serial)==R.Threat.choose(6,distance,previous,serial))
	print("PASS two bear variants teach the same family effects once")

func _initialize():
	check_variants()
	var family_trial=Trial.new()
	family_trial.persistent=false
	check_family_effects(family_trial)
	var server=Trial.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	var path="user://hero-"+key.sha256_text()+".json"
	assert(not FileAccess.file_exists(path))
	assert(server.add(1,key,"Próba"))
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(server.users[1].species.count(0)==B.VARIANTS.size() and old.imprints==0)
	old.erase("imprints")
	old.erase("bestiary")
	old.species[7]=3
	old.eggs[0]=C.imprint(7,false)
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(1,key,"Próba"))
	var u=server.users[1]
	assert(u.bestiary==B.empty() and u.species[7]==3 and u.imprints==0)
	assert(B.members(u.species)==[7] and B.discovered(u,B.Attribute.SHIELD))
	assert(B.discovered(u,B.Attribute.UNDEAD) and not B.discovered(u,B.Attribute.SPEAR))
	server.persistent=false
	assert(server.add(2,"other","B") and server.add(3,"late","C"))
	var m=server.mobs[0]
	for k in 3:
		for t in 3:
			var j=k*5
			var mob=server.mobs[j]
			mob.move_id=R.Threat.BY_FAMILY[k][t]
			assert(R.Threat.TIER[mob.move_id]==t)
			mob.zone=R.Threat.area(mob.move_id,mob.p,0.,server.routes)
			var n=B.threshold(B.UNLOCK[t])/B.XP
			u.bestiary[R.Threat.knowledge(k,mob.move_id)]=n-1
			assert(server.observed_mobs(1)[j].zone.is_empty()==(t<2))
			u.bestiary[R.Threat.knowledge(k,mob.move_id)]+=1
			assert(not server.observed_mobs(1)[j].zone.is_empty())
			assert(server.observed_mobs(2)[j].zone.is_empty()==(t<2))
			assert(not mob.zone.is_empty())
	u.bestiary=B.empty()
	u.bestiary[0]=7
	server.assists[0]={1:0.,2:-11.,3:-13.}
	m.hp=0
	server.defeat(0)
	assert(u.bestiary[0]==8 and server.users[2].bestiary[0]==1)
	assert(notices(server,1)==1 and notices(server,2)==1 and notices(server,3)==0)
	assert(u.species[0]==1 and server.users[3].species[0]==0 and not u.imprints)
	assert(server.users[3].bestiary==B.empty())
	assert(B.damage(100,u.bestiary,0)==102 and B.damage(100,u.bestiary,1)==100)
	server.persistent=true
	assert(server.save_user(1))
	assert(server.add(1,key,"Próba") and server.users[1].bestiary[0]==8)
	u=server.users[1]
	var egg=C.imprint(0,false)
	var passive=C.imprint(0,true)
	server.drops=[[egg,1]]
	defeat(server,1,1)
	var point=server.mobs[1].p
	assert(notices(server,1)==1 and u.species[0]==2 and not u.imprints and egg not in u.bag)
	var token=u.loot[0][3]
	server.collect(1,point+Vector3.RIGHT*4,token)
	assert(not u.imprints and "???" in C.visible_title(u.imprints,egg))
	server.deny=true
	server.collect(1,point,token)
	server.deny=false
	assert(not u.imprints and notices(server,1)==1 and egg not in u.bag and u.loot.size()==1)
	var slots=u.bag.count(0)
	assert(server.give(u,1,slots))
	server.collect(1,point,0)
	assert(not u.imprints and u.loot.size()==1)
	for i in slots: server.take(u,u.bag.find(1))
	server.collect(1,point,token)
	assert(C.imprint_known(u.imprints,egg) and not C.imprint_known(u.imprints,passive))
	assert(egg in u.bag and not u.loot and server.users[2].imprints==0 and server.users[3].imprints==0)
	server.collect(1,point,token)
	assert(notices(server,1)==2)
	defeat(server,1,1)
	server.collect(1,point,0)
	assert(notices(server,1)==2 and u.bag.count(egg)==2)
	var again=R.new()
	assert(again.add(1,key,"Próba"))
	u=again.users[1]
	assert(u.species[0]==3 and u.species[7]==3 and u.imprints==1)
	# Neither a gift nor loot unrelated to a monster can teach an imprint.
	assert(again.give(u,passive))
	again.spawn_loot(1,point,[[passive,1]])
	again.collect(1,point,0)
	assert(u.imprints==1 and not notices(again,1))
	again.persistent=false
	for kind in C.TRAITS.size():
		for passive_slot in [false,true]:
			var item=C.imprint(kind,passive_slot)
			if C.imprint_known(u.imprints,item): continue
			again.spawn_loot(1,point,[[item,1]],B.family(kind))
			var previous=u.imprints
			again.collect(1,point,0)
			assert((u.imprints^previous)==1<<(item-C.FIRST_IMPRINT))
	assert(u.imprints==(1<<(2*C.TRAITS.size()))-1 and notices(again,1)==2*C.TRAITS.size()-1)
	print("PASS loot-only discovery, all effects, full bag, failed save, replay and reload")
	check_old_goblins(server,key,path)
	DirAccess.remove_absolute(path)
	for kills in [0,10,100,500,1000,1800,9999]: print(kills," -> ",B.level(kills))
	print("PASS migration, participation, persistence, independent zones and damage")
	quit()
