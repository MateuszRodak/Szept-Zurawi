extends SceneTree
const R=preload("res://scripts/realm.gd")
const B=R.Book
const C=R.C
const T=R.Threat
const A=B.Attribute

class Trial extends "res://scripts/realm.gd":
	var deny=false
	var drops=[]
	func roll_loot(_variant,_grouped=false):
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
		assert(row.kind in range(R.FOES.size()) and B.compatible(row.attributes))
		assert(B.styles[id]==row.attributes.filter(func(key): return B.ATTRIBUTES[key].category=="style"))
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
	old.species[7]=0
	old.bestiary[1]=7
	old.bestiary[8]=10
	old.imprints=8 | B.egg_bit(T.STYLE_EGGS[T.RIPOSTE])
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(4,key,"Próba"))
	var u=server.users[4]
	assert(u.species[1]==0 and u.species[9]==7 and u.imprints==old.imprints and u.bestiary[8]==10)
	assert(server.save_user(4) and server.add(5,key,"Próba"))
	assert(u.species==server.users[5].species)
	assert(C.effects_known(server.users[5].imprints,A.SHIELD) and not u.species[7] and not u.bestiary[A.SHIELD])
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
		assert(mob.effect_profiles==C.combat_profiles(B.identify(mob)))
		if B.family(mob.kind)==B.Attribute.BEAR:
			assert(mob.effect_profiles==[4])
		assert(mob.max==R.monster_hp(mob))
	assert(server.add(10,"family","Test"))
	assert(server.add(11,"other_family","Test"))
	var bear=B.Attribute.BEAR
	var u=server.users[10]
	var trait_egg=C.imprint(4,false)
	var passive=C.imprint(4,true)
	for kind in [4,6]:
		var index=server.mobs.find_custom(func(m): return m.kind==kind)
		server.drops=[[trait_egg,1],[passive,1]]
		defeat(server,10,index)
		if kind==4: assert(u.species[6]==0 and not u.loot)
		assert(C.imprint_known(u.imprints,trait_egg) and C.imprint_known(u.imprints,passive))
		assert(not C.effects_known(u.imprints,A.CLAWS))
	assert(notices(server,10)==4 and not server.users[11].imprints)
	assert(B.members(u.species,bear)==[4,6])
	assert(u.imprints==(1<<8 | 1<<9))
	assert(C.effects_known(u.imprints,bear))
	assert(not C.effects_known(u.imprints,B.Attribute.UNDEAD))
	assert(not C.imprint_matches_variant(trait_egg,B.primary[2]))
	# A legacy mask can include an effect even when the kill history is absent.
	var ui=preload("res://scripts/interface.gd").new()
	ui.stats=server.users[11]
	ui.stats.imprints=u.imprints
	assert(not ui.book_entry_known(bear) and not ui.book_entry_known(B.Attribute.UNDEAD))
	ui.music.free()
	ui.free()
	for distance in [2.,2.55,2.7,3.8]:
		for serial in 12:
			for previous in [-1,12,13,14]:
				assert(R.Threat.choose(4,distance,previous,serial)==R.Threat.choose(6,distance,previous,serial))
	print("PASS two bear variants teach the same family effects once")

func check_ownership():
	var names=[]
	var icons=[]
	var profiles=[]
	var effects=[]
	var moves=[]
	var labels=[]
	var lore=[]
	assert(B.ATTRIBUTES.size()==A.size() and C.TRAITS.size()==C.TRAIT_ITEMS.size() and C.INNATE.size()==C.PASSIVE_ITEMS.size())
	for key in A.values():
		var entry=B.ATTRIBUTES[key]
		assert(entry.name and entry.name not in names and entry.tip)
		names.append(entry.name)
		if entry.category=="family":
			assert(ResourceLoader.exists("res://assets/faces/"+entry.portrait+".png"))
			assert(C.PROFILES[key] and T.ATTACKS[key])
		elif entry.category=="style":
			assert(entry.icon not in icons and entry.icon>=0 and (entry.icon+1)*96<=preload("res://assets/hud/styles.svg").get_width())
			icons.append(entry.icon)
	for key in C.PROFILES:
		assert(key in B.ATTRIBUTES)
		for profile in C.PROFILES[key]:
			assert(profile not in profiles and (profile in C.TRAITS or profile in C.INNATE))
			profiles.append(profile)
			for passive in [false,true]:
				var item=C.imprint(profile,passive)
				if item<0: continue
				assert(C.effect_owner[item]==key)
				var effect=C.imprint_name(item)
				assert(effect and effect not in effects)
				effects.append(effect)
	assert(effects.size()==C.TRAITS.size()+C.INNATE.size())
	for key in T.ATTACKS:
		assert(key in B.ATTRIBUTES)
		for move in T.ATTACKS[key]:
			assert(move not in moves and move not in T.FOLLOW_UP and T.owner(move)==key)
			assert(T.label(move) and T.label(move) not in labels and T.label(move) not in effects)
			moves.append(move)
			labels.append(T.label(move))
	for move in T.SPECIALS:
		assert(move in moves and T.SPECIALS[move].tip)
		if not T.SPECIALS[move].has("key"): continue
		assert(T.SPECIALS[move].key not in lore)
		lore.append(T.SPECIALS[move].key)
	for move in T.MOVES.size():
		if move>=0 and T.MOVES[move]==null:
			assert(move not in moves and move not in T.FOLLOW_UP)
			assert(not T.LABELS[move] and not T.ENGAGE[move] and move not in T.LINE)
			assert(move not in T.STYLE_EGGS and move not in T.COOLDOWN and move not in T.DAMAGE_SCALE)
			continue
		assert(move in moves or T.FOLLOW_UP.get(move) in moves)
	# Design contracts, independent of the order of the cards and roster.
	assert(T.ATTACKS[A.UNICORN]==[T.UNICORN_BUCK,T.UNICORN_CHARGE,T.UNICORN_WAVE])
	assert(T.owner(T.UNICORN_BUCK_RIGHT)==A.UNICORN and T.ATTACKS[A.HOOVES]==[T.HOOF_KICK])
	assert(T.ATTACKS[A.CLAWS]==[T.CLAW_RAKE])
	assert(T.owner(T.GUARD)==A.WARRIOR and T.owner(T.SHATTER)==A.MINER)
	assert(C.PROFILES.keys().all(func(key): return key in B.attributes("family")))
	assert(C.PROFILES[A.UNICORN]==[9] and C.PROFILES[A.UNDEAD]==[2])
	print("PASS unique attributes, attack owners, phases, lore and effect IDs")
	return true

func check_combinations():
	var expected={
		"Wolf":[A.WOLF],"Goblin":[A.GOBLIN],"Bones":[A.UNDEAD,A.WARRIOR],
		"Foreman":[A.UNDEAD,A.MINER],"Bear":[A.BEAR,A.CLAWS],"RimeBear":[A.BEAR,A.CLAWS],
		"Snowman":[A.SNOWMAN],"Bulwark":[A.UNDEAD,A.SHIELD],"Pikeman":[A.UNDEAD,A.SPEAR],
		"Unicorn":[A.UNICORN,A.HOOVES],"RimeWolf":[A.WOLF,A.BITE],"Goblin:miner":[A.GOBLIN,A.MINER],"Porter":[A.GOBLIN],"Bones:postman":[A.UNDEAD,A.WARRIOR]}
	var roster=[]
	for id in B.VARIANTS.size():
		var row=B.VARIANTS[id]
		var name=B.SPECIES[row.kind]
		var key=name+(":"+row.tag if row.has("tag") else "")
		assert(key not in roster and B.title(id) not in roster)
		roster.append(key)
		roster.append(B.title(id))
		assert(key in expected,str(key))
		assert(row.attributes.size()==expected[key].size() and row.attributes.all(func(a): return a in expected[key]),str(key))
		expected.erase(key)
		var model=load("res://assets/"+name+".glb").instantiate()
		var anim=model.find_child("AnimationPlayer",true,false)
		var selected=[]
		for distance in [1.5,2.,2.55,2.85,3.35,3.6,4.7]:
			for rear in [true,false]:
				var previous=-1
				for serial in 24:
					var move=T.choose(id,distance,previous,serial,rear)
					assert(T.owner(move) in row.attributes and move not in T.FOLLOW_UP,str(key))
					if distance<T.ENGAGE[move]-.14 and move not in selected: selected.append(move)
					previous=move
		for attr in row.attributes:
			for move in T.ATTACKS.get(attr,[]):
				if move==T.PACK_STRENGTH: continue
				if move in [T.GUARD,19]: assert(anim.has_animation("Guard"))
				else: assert(move in selected,str([key,T.label(move)]))
				if move>=0: assert(anim.has_animation(T.clip(id,move)),str([key,T.label(move)]))
		for phase in T.FOLLOW_UP:
			if T.owner(phase) in row.attributes: assert(anim.has_animation(T.clip(id,phase)))
		model.free()
	assert(expected.is_empty())
	print("PASS every variant uses both sources where present and has all required clips")
	return true

func check_style_loot():
	var server=Trial.new()
	server.persistent=false
	assert(server.add(1,"a","Test") and server.add(2,"b","Gość"))
	var u=server.users[1]
	var pick=T.STYLE_EGGS[T.SHATTER]
	var miner=server.mobs.find_custom(func(m): return m.has("miner"))
	server.begin_enemy_attack(miner,T.UNICORN_WAVE)
	assert(server.mobs[miner].move_id==-1)
	server.drops=[[pick,1]]
	for index in [5,miner,12]:
		defeat(server,1,index)
		server.collect(1,server.mobs[index].p,0)
		if index==5: assert(not u.imprints)
		else: assert(u.imprints==1<<(pick-C.FIRST_IMPRINT))
		assert(not server.users[2].imprints)
	assert(C.effects_known(u.imprints,A.MINER) and not C.effects_known(u.imprints,A.UNDEAD))
	assert(not C.effects_known(u.imprints,A.GOBLIN))
	assert(notices(server,1)==4)
	u.bestiary[A.UNDEAD]=1800
	u.bestiary[A.MINER]=0
	assert(T.known(u,4) and T.known(u,T.SHATTER))
	u.bestiary[A.MINER]=1800
	assert(T.known(u,T.SHATTER) and not T.known(server.users[2],T.SHATTER))
	print("PASS invalid move and wrong loot source rejected, shared miner effect, independent mastery")
	return true

func check_family_ranks():
	assert(B.UNLOCK==[3,6,11])
	var u={"bestiary":B.empty(),"level":1,"imprints":C.imprint_mask}
	for key in B.attributes("family"):
		var moves=T.ATTACKS[key]
		assert(moves.size()==3 and C.PROFILES[key])
		for tier in 3:
			var move=moves[tier]
			var rank=B.UNLOCK[tier]
			assert(T.owner(move)==key and T.mastery_rank(move)==rank)
			u.bestiary.fill(1800)
			u.bestiary[key]=B.threshold(rank)/B.XP-1
			u.level=99
			assert(not T.known(u,move))
			u.bestiary[key]+=1
			u.level=1
			for i in 3: assert(T.known(u,moves[i])==(i<=tier))
			for phase in T.FOLLOW_UP:
				if T.FOLLOW_UP[phase]==move: assert(T.known(u,phase))
	assert(T.ATTACKS[A.BEAR]==[12,13,14])
	assert(T.ATTACKS[A.UNICORN]==[T.UNICORN_BUCK,T.UNICORN_CHARGE,T.UNICORN_WAVE])
	print("PASS six families, exactly three attacks each, all 18 mastery boundaries independent of character level")
	return true

func check_style_entries():
	var server=Trial.new()
	server.persistent=false
	assert(server.add(1,"a","Test") and server.add(2,"b","Gość"))
	var u=server.users[1]
	var seen=[]
	var names=[]
	var expected={A.WARRIOR:T.GUARD,A.SHIELD:T.RIPOSTE,A.SPEAR:T.TRIP,A.MINER:T.SHATTER,A.CLAWS:T.CLAW_RAKE,A.HOOVES:T.HOOF_KICK,A.BITE:T.DEEP_BITE,A.PACK:T.PACK_STRENGTH}
	assert(B.attributes("style").size()==expected.size() and T.STYLE_EGGS.size()==expected.size())
	for style in B.attributes("style"):
		assert(style not in C.PROFILES and T.ATTACKS[style]==[expected[style]])
		assert(C.effect_items[style]==[T.STYLE_EGGS[expected[style]]])
		var index=server.mobs.find_custom(func(m): return B.has_style(m,style))
		assert(index>=0)
		var m=server.mobs[index]
		var variant=B.identify(m)
		var grouped=m.has("group_id")
		var pool=C.egg_pool(variant,grouped)
		var rolled={}
		for i in 512:
			var egg=C.roll_egg(variant,grouped)
			assert(egg in pool)
			rolled[egg]=true
			if rolled.size()==pool.size(): break
		assert(rolled.size()==pool.size())
		var items=C.effect_items[style]
		assert(items.size()==1)
		u.bestiary[style]=1800
		server.drops=[]
		defeat(server,1,index)
		assert(B.discovered(u,style) and not C.effects_known(u.imprints,style))
		for move in T.ATTACKS[style]:
			assert(T.mastery_rank(move)==0 and not T.known(u,move))
			assert(T.STYLE_EGGS[move] in items)
		for item in items:
			assert(item not in seen and C.imprint_name(item) not in names)
			assert(C.imprint_type(item)=="Wpis stylu" and C.effect_owner[item]==style)
			assert(pool.count(item)==1 and C.imprint_matches_variant(item,variant,grouped))
			seen.append(item)
			names.append(C.imprint_name(item))
			for id in B.VARIANTS.size():
				assert(C.imprint_matches_variant(item,id)==(style in B.VARIANTS[id].attributes))
			var before=u.imprints
			var messages=notices(server,1)
			server.drops=[[item,1]]
			defeat(server,1,index)
			assert(not u.loot)
			assert((before^u.imprints)==B.egg_bit(item))
			for move in T.ATTACKS[style]:
				assert(T.known(u,move)==(T.STYLE_EGGS[move] in seen))
			server.take(u,u.bag.find(item))
			defeat(server,1,index)
			assert(notices(server,1)==messages+1 and u.imprints==(before|B.egg_bit(item)))
			server.take(u,u.bag.find(item))
	assert(not server.users[2].imprints and seen.size()==expected.size())
	assert(C.effect_owner.size()==C.TRAIT_ITEMS.size()+C.PASSIVE_ITEMS.size()+expected.size())
	print("PASS ",seen.size()," unique style entries, correct sources, kills alone, one egg per effect, repeats and observer")
	return true

func check_saved_entries():
	var server=Trial.new()
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	assert(server.add(1,key,"Test"))
	var u=server.users[1]
	var path=u.path
	var index=server.mobs.find_custom(func(m): return B.has_style(m,A.HOOVES))
	var item=T.STYLE_EGGS[T.HOOF_KICK]
	var point=server.mobs[index].p
	server.drops=[]
	defeat(server,1,index)
	assert(not T.known(u,T.HOOF_KICK))
	assert(server.add(1,key,"Test") and not T.known(server.users[1],T.HOOF_KICK))
	server.drops=[[item,1]]
	server.deny=true
	defeat(server,1,index)
	server.collect(1,point,0)
	assert(not server.users[1].imprints)
	server.deny=false
	server.collect(1,point,0)
	server.trade(1,"sell",server.users[1].bag.find(item),item)
	assert(server.add(1,key,"Test"))
	u=server.users[1]
	assert(item not in u.bag and u.imprints==B.egg_bit(item) and T.known(u,T.HOOF_KICK))
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	old.erase("egg_lore")
	old.imprints=B.egg_bit(C.imprint(4,false))
	old.style_lore={"guard":-1,"trip":174}
	old.bestiary[A.MINER]=B.threshold(3)/B.XP
	old.bestiary[A.WARRIOR]=1
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(1,key,"Test"))
	u=server.users[1]
	assert(T.known(u,T.GUARD) and T.known(u,T.HOOF_KICK) and not T.known(u,T.SHATTER))
	assert(not T.known(u,T.TRIP) and C.imprint_known(u.imprints,C.imprint(4,false)))
	u.bestiary[A.MINER]=1800
	var mask=u.imprints
	assert(server.save_user(1) and server.add(1,key,"Test"))
	assert(server.users[1].imprints==mask and not T.known(server.users[1],T.SHATTER))
	server.drops=[[T.STYLE_EGGS[T.DEEP_BITE],1],[T.STYLE_EGGS[T.PACK_STRENGTH],1]]
	defeat(server,1,server.squads.frost_patrol.members[0])
	assert(server.add(1,key,"Test"))
	u=server.users[1]
	assert(u.species[B.SNOW_WOLF]==1 and B.discovered(u,A.PACK) and B.discovered(u,A.BITE))
	assert((u.imprints & mask)==mask and T.known(u,T.DEEP_BITE) and T.known(u,T.PACK_STRENGTH))
	DirAccess.remove_absolute(path)
	print("PASS pack styles and eggs after reload, sale, failed pickup, private persistence, one-time migration and no new rank unlock for styles")
	return true

func check_warning_visibility():
	var server=Trial.new()
	server.persistent=false
	assert(server.add(1,"a","Test") and server.add(2,"b","Gość"))
	var u=server.users[1]
	var observer=server.users[2]
	for reaction in [T.GUARD,T.RIPOSTE]:
		var index=server.mobs.find_custom(func(m): return B.has_style(m,T.owner(reaction)))
		var guard=server.mobs[index]
		guard.guard=true
		guard.counter=reaction==T.RIPOSTE
		assert(not server.observed_mobs(1)[index].get("read_guard",false))
		u.imprints=B.learn(u.imprints,T.STYLE_EGGS[reaction])
		assert(server.observed_mobs(1)[index].read_guard)
		assert(not server.observed_mobs(2)[index].get("read_guard",false))
		assert(guard.guard and not guard.has("read_guard"))
		guard.guard=false
	var checked=0
	for move in T.MOVES.size():
		if T.MOVES[move]==null:
			assert(move not in T.owners and move not in T.STYLE_EGGS and not T.known(u,move))
			continue
		var attack=T.FOLLOW_UP.get(move,move)
		var key=T.owner(attack)
		var index=server.mobs.find_custom(func(m): return key in B.VARIANTS[B.identify(m)].attributes)
		var mob=server.mobs[index]
		mob.move_id=move
		mob.wind=T.duration(move)
		var egg=T.STYLE_EGGS.get(attack,0)
		# Hide only this skill, leaving all other sources fully learned.
		u.bestiary.fill(1800)
		u.imprints=C.imprint_mask
		if egg: u.imprints&=~B.egg_bit(egg)
		else: u.bestiary[key]=B.threshold(T.mastery_rank(move))/B.XP-1
		mob.zone=T.area(move,Vector3(32,0,-29),0.,server.routes)
		var original=mob.zone.duplicate(true)
		assert(original and not T.known(u,move))
		var hidden=server.observed_mobs(1)[index]
		assert(not hidden.zone and hidden.move_id==move and hidden.wind==mob.wind)
		if egg: u.imprints|=B.egg_bit(egg)
		else: u.bestiary[key]+=1
		assert(T.known(u,move) and server.observed_mobs(1)[index].zone==original)
		assert(not server.observed_mobs(2)[index].zone and mob.zone==original)
		mob.zone=[]
		checked+=1
	# A hidden heavy snowman strike still resolves against the authoritative area.
	var snow=server.mobs[14]
	snow.move_id=T.ATTACKS[A.SNOWMAN].back()
	snow.zone=T.area(snow.move_id,snow.p,0.,server.routes)
	assert(not server.observed_mobs(2)[14].zone)
	var actor={"position":snow.p+Vector3.BACK*2,"facing":PI}
	var before=observer.hp
	server.hurt(snow,observer,actor)
	assert(before-observer.hp==27)
	print("PASS ",checked," attack and phase IDs, per-character zones, hidden snowman hit")
	return true

func check_style_combat():
	var server=Trial.new()
	server.persistent=false
	assert(server.add(1,"a","Test") and server.add(2,"b","Gość"))
	var u=server.users[1]
	for mob in server.mobs:
		assert(mob.effect_profiles==C.PROFILES[B.family(mob.kind)])
	for move in [T.TRIP,T.SHATTER]:
		var index=server.mobs.find_custom(func(m): return B.has_style(m,T.owner(move)) and m.kind!=3)
		assert(index>=0)
		var mob=server.mobs[index]
		mob.p=Vector3(32,0,-29)
		mob.yaw=0.
		var serial=1 if move==T.SHATTER else 0
		assert(T.choose(B.identify(mob),2.,-1,serial)==move)
		server.begin_enemy_attack(index,move)
		assert(mob.move_id==move and mob.zone and not server.observed_mobs(1)[index].zone)
		u.imprints|=B.egg_bit(T.STYLE_EGGS[move])
		assert(server.observed_mobs(1)[index].zone==mob.zone and not server.observed_mobs(2)[index].zone)
		u.sp=100.
		u.slow=0.
		server.hurt(mob,u,{"position":mob.p+Vector3.BACK*2,"facing":PI})
		assert(u.sp==(85. if move==T.SHATTER else 100.))
		assert(u.slow==(2.5 if move==T.TRIP else 0.))
	print("PASS family-only combat profiles, spear slow, miner stamina loss and private warnings")
	return true

func check_style_migration():
	var item=T.STYLE_EGGS[T.CLAW_RAKE]
	assert(item==121 and T.ATTACKS[A.CLAWS]==[T.CLAW_RAKE] and C.effect_items[A.CLAWS]==[item])
	assert(T.pattern(T.CLAW_RAKE).size()==3)
	for variant in B.VARIANTS.size():
		var pool=C.egg_pool(variant)
		assert(pool.count(item)==int(A.CLAWS in B.VARIANTS[variant].attributes))
		if item not in pool: continue
		assert(C.combat_profiles(variant)==[4])
		assert(pool.filter(C.belt_egg)==[96,97])
		var selected=[]
		for distance in [2.,3.8]:
			for serial in 10:
				var move=T.choose(variant,distance,-1,serial)
				assert(move in T.ATTACKS[A.BEAR] or move==T.CLAW_RAKE)
				if move not in selected: selected.append(move)
		assert(selected.size()==4)
	var server=Trial.new()
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	assert(server.add(1,key,"Test"))
	var path=server.users[1].path
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	old.bestiary[A.CLAWS]=1800
	old.gear[C.BELT_SLOT]=14
	old.eggs=[100,104]
	old.echo_job=102
	var keep=B.egg_bit(125)|B.egg_bit(92)|B.egg_bit(116)
	old.imprints=keep
	var removed=[84,87,94,95,100,101,102,103,104,105,109,110,111,113,114,115,117,118,119,122,123,124]
	for retired in removed:
		assert(retired not in C.effect_owner and retired not in C.lore_eggs and retired not in C.EGGS)
		for variant in B.VARIANTS.size(): assert(retired not in C.egg_pool(variant))
		if retired>=C.FIRST_IMPRINT: old.imprints|=B.egg_bit(retired)
		if retired in old.eggs: continue
		var slot=old.bag.find_custom(func(k): return k==0)
		assert(slot>=0)
		old.bag[slot]=retired
		old.qty[slot]=1
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	server.deny=true
	assert(not server.add(1,key,"Test") and 1 not in server.users)
	server.deny=false
	for attempt in 2:
		assert(server.add(1,key,"Test"))
		var u=server.users[1]
		# 6 eggs at 12, 11 at 9, 2 at 10 and 3 at 8.
		assert(u.gold==old.gold+215 and u.eggs==[0,0] and u.imprints==keep)
		assert(u.echo_job==2)
		assert(T.known(u,T.TRIP) and not T.known(u,T.RIPOSTE) and not T.known(u,T.SHATTER))
		assert(u.gear[C.BELT_SLOT]==14 and u.bestiary[A.CLAWS]==1800)
		assert(not T.known(u,T.CLAW_RAKE) and T.known(u,T.HOOF_KICK))
		for retired in removed: assert(retired not in u.bag and not server.give(u,retired))
	var index=server.mobs.find_custom(func(m): return B.has_style(m,A.CLAWS))
	server.drops=[[item,1]]
	defeat(server,1,index)
	assert(T.known(server.users[1],T.CLAW_RAKE))
	assert(server.add(1,key,"Test") and T.known(server.users[1],T.CLAW_RAKE))
	DirAccess.remove_absolute(path)
	print("PASS both bear variants, 22 retired items, belt, pending reward, failed save and one-time refund")
	return true

func check_exploration():
	var server=Trial.new()
	server.persistent=false
	assert(server.add(1,"a","Test") and server.add(2,"b","Other"))
	var u=server.users[1]
	var ui=preload("res://scripts/interface.gd").new()
	ui.stats=u
	var index=server.mobs.find_custom(func(m): return m.kind==R.UNICORN_KIND)
	var variant=B.identify(server.mobs[index])
	server.assists[index][1]=server.now
	u.imprints=B.egg_bit(C.imprint(9,false)) | B.egg_bit(T.STYLE_EGGS[T.HOOF_KICK])
	for key in B.ATTRIBUTES: assert(not ui.book_entry_known(key))
	assert(B.members(u.species).is_empty())
	var mask=u.imprints
	defeat(server,1,index)
	assert(ui.book_entry_known(A.UNICORN) and ui.book_entry_known(A.HOOVES))
	assert(B.members(u.species)==[variant] and u.imprints==mask and B.victories(u,A.UNICORN)==1)
	assert(not B.discovered(server.users[2],A.UNICORN))
	defeat(server,1,server.mobs.find_custom(func(m): return m.kind==4))
	assert(B.members(u.species,A.BEAR)==[4] and B.discovered(u,A.CLAWS))
	var old={"species":u.species.slice(0,9),"bestiary":u.bestiary.slice(0,9)}
	assert(not B.discovered(old,A.UNICORN) and not B.discovered(old,A.HOOVES))
	ui.music.free()
	ui.free()
	print("PASS kill-only discovery, legacy egg flags, old arrays, separate variants and observer")
	return true

func check_auto_loot():
	var server=Trial.new()
	server.persistent=false
	for id in [1,2,3]:
		assert(server.add(id,str(id),"Test"))
	var u=server.users[1]
	var v=server.users[2]
	var index=server.mobs.find_custom(func(m): return m.kind==4)
	var point=server.mobs[index].p
	preload("res://scripts/test_progress.gd").learn(u,3)
	assert(server.give(u,21,199) and server.give(u,1,u.bag.count(0)))
	server.spawn_loot(2,point,[[38,2]])
	var egg=C.imprint(4,false)
	server.drops=[[21,3],[egg,1],[C.SILVER_FUR,1]]
	server.assists[index]={1:0.,2:-1.,3:-13.}
	server.defeat(index)
	assert(C.supply(u,21)==200 and u.loot.size()==3 and u.loot[0][2]==2)
	assert(not u.imprints and server.carcasses[1000+index][1]==1)
	assert(v.loot.size()==1 and v.loot[0][1]==38 and 38 not in v.bag)
	assert(C.imprint_known(v.imprints,egg) and C.SILVER_FUR in v.bag and C.supply(v,21)==3)
	assert(C.supply(server.users[3],21)==0 and not server.users[3].imprints)
	for i in 3: server.take(u,u.bag.find(1))
	server.collect(1,point+Vector3.RIGHT*4,0)
	assert(u.loot.size()==3)
	server.collect(1,point,0)
	server.collect(1,point,0)
	assert(not u.loot and C.supply(u,21)==202 and u.bag.count(egg)==1 and C.imprint_known(u.imprints,egg))
	server.deny=true
	server.drops=[[21,3]]
	defeat(server,1,index)
	assert(C.supply(u,21)==202 and u.loot.size()==1)
	server.deny=false
	server.collect(1,point,0)
	assert(C.supply(u,21)==205 and not u.loot)
	print("PASS automatic drops, private partial stacks, eggs, unclaimed herbs, skinning, save failure and retry")

func check_pack():
	assert(B.compatible([A.WOLF,A.PACK,A.BITE,A.CLAWS]))
	assert(not B.compatible([A.WOLF,A.GOBLIN,A.PACK]) and not B.compatible([A.PACK,A.PACK]))
	var definitions=B.ATTRIBUTES.duplicate(true)
	definitions[A.BITE].excludes=[A.CLAWS]
	assert(not B.compatible([A.WOLF,A.CLAWS,A.BITE],definitions))
	var server=Trial.new()
	server.persistent=false
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=server.routes
	world.build(false)
	var second=R.SQUAD_SPAWNS.frost_patrol.duplicate(true)
	second.center+=Vector2(3,0)
	second.members={B.SNOW_WOLF:1,B.primary[6]:1}
	server.spawn_squad("mixed",second)
	server.setup()
	var pair=server.squads.mixed.members
	assert(server.mobs[pair[0]].max==176 and server.mobs[pair[1]].max==roundi(R.BASE_HP[6]*1.1))
	var pack=server.squads.frost_patrol
	var ids=pack.members
	var variant=B.SNOW_WOLF
	assert(ids.size()==3 and B.styles[variant]==[A.BITE] and B.has_style(server.mobs[ids[0]],A.PACK))
	var actor={"position":Vector3.ZERO,"facing":0.}
	var actors={1:actor}
	assert(server.add(1,"a","Test"))
	var u=server.users[1]
	u.xp=C.XP[4]
	u.level=5 # Compare unscaled pack HP with an existing level-five hero.
	server.recalc(u)
	u.regions.append(1)
	u.species[0]=1
	B.award(u.bestiary,0)
	assert(B.members(u.species,A.WOLF)==[0] and not B.discovered(u,A.PACK) and not B.discovered(u,A.BITE))
	assert(not server.generator.pool(u).any(func(o): return o.event=="variant" and o.target==variant))
	for i in ids:
		var mob=server.mobs[i]
		assert(B.identify(mob)==variant and B.family(mob.kind)==A.WOLF and mob.max==192)
		assert(R.Hex.region(mob.home)==1 and mob.effect_profiles==[0])
		assert(C.SKIN[mob.kind]==C.FUR and C.EGG_ODDS[mob.kind]>0)
		assert(C.egg_pool(variant,true)==C.egg_pool(0)+C.effect_items[A.BITE]+C.effect_items[A.PACK])
	for step in 160:
		server.now+=.05
		for i in ids: server.brain(i,.05,actors)
	for i in ids:
		var p=server.mobs[i].p
		assert(p.distance_to(server.mobs[i].home)>3. and p.distance_to(pack.center)<8.)
		for j in ids:
			if i!=j: assert(p.distance_to(server.mobs[j].p)>1.3)
	var target=server.mobs[ids[0]]
	actor.position=target.p+Vector3.FORWARD*1.3
	u.attack={"weapon":1,"dir":0.,"heavy":false,"target":ids[0]}
	u.combo=1
	server.strike(1,actor)
	assert(target.hp<target.max and ids.all(func(i): return server.senses[i].target==1))
	assert(not server.senses[0].target and server.assists[ids[1]].is_empty())
	assert(pair.all(func(i): return not server.senses[i].target))
	server.alert_squad(pair[1],1)
	assert(pair.all(func(i): return server.senses[i].target==1))
	defeat(server,1,pair[1])
	assert(server.mobs[pair[0]].max==160 and target.max==192)
	assert(u.materials.is_empty() and not server.events.any(func(e): return e[1]=="discovery"))
	var other=server.mobs[ids[1]]
	other.hp=96
	preload("res://scripts/test_progress.gd").learn(u,3)
	server.drops=[[21,1],[T.STYLE_EGGS[T.DEEP_BITE],1]]
	defeat(server,1,ids[0])
	assert(other.max==176 and other.hp==88 and server.carcasses.has(1000+ids[0]))
	assert(u.species[variant]==1 and u.species[0]==1 and u.bestiary[A.PACK]==2 and u.bestiary[A.BITE]==1)
	assert(T.known(u,T.DEEP_BITE) and not T.known(u,T.PACK_STRENGTH))
	assert(u.materials["21"]==["enemy:"+str(variant)])
	assert(u.knowledge["21"].has("mob:"+str(target.kind)) and not u.knowledge.has("20"))
	assert(server.generator.pool(u).any(func(o): return o.event=="variant" and o.target==variant))
	server.drops=[[T.STYLE_EGGS[T.PACK_STRENGTH],1]]
	defeat(server,1,ids[2])
	assert(T.known(u,T.PACK_STRENGTH) and other.max==160 and other.hp==80)
	server.senses[ids[0]].respawn=0.
	server.brain(ids[0],.05,actors)
	assert(other.hp==88 and other.max==176 and target.hp==176 and server.senses[ids[0]].target==1)
	actor.position=Vector3.ZERO
	for step in 340:
		server.now+=.05
		for i in ids: server.brain(i,.05,actors)
	assert(not server.senses[ids[1]].target and other.walk and not server.senses[ids[1]]["return"])
	u.level=3
	server.scale_health(ids[1],1,true)
	assert(other.max==211)
	var first=other.hp
	server.refresh_squad("frost_patrol")
	assert(other.hp==first)
	actor.position=other.p+Vector3.BACK*1.3
	other.yaw=0.
	server.begin_enemy_attack(ids[1],T.DEEP_BITE)
	var hp=u.hp
	server.resolve_enemy_attack(ids[1],actors)
	assert(u.hp<hp and u.bleed.left==T.BLEED_TICKS)
	var hit_hp=u.hp
	server.tick_bleed(u,3.)
	assert(hit_hp-u.hp==6 and not u.has("bleed"))
	server.begin_enemy_attack(ids[1],T.DEEP_BITE)
	server.hurt(other,u,actor)
	u.hp=1
	server.tick_bleed(u,1.)
	assert(not u.hp and u.dead==4. and not u.has("bleed"))
	var ranks=B.empty()
	ranks[A.BITE]=1800
	ranks[A.PACK]=1800
	assert(B.damage(100,ranks,variant,true)==120 and B.damage(100,ranks,variant)==110 and B.damage(100,ranks,0)==100)
	world.free()
	print("PASS pack patrol, mixed group isolation, aggro, HP ratios, death, respawn, return, bleed, loot, skin, commissions and mastery")
	quit()

func check_marsh():
	var server=Trial.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	var world=preload("res://scripts/regions.gd").new()
	root.add_child(world)
	world.routes=server.routes
	world.build(false)
	server.setup()
	var body=preload("res://scripts/motor.gd").new()
	root.add_child(body)
	await physics_frame
	await physics_frame
	assert(server.add(1,key,"Próba"))
	var u=server.users[1]
	var cap=u.completed.duplicate()
	assert(R.Hex.BOG not in u.regions and not R.Hex.CELLS[R.Hex.BOG].has("finale"))
	var path=[Vector2(-49,-4),Vector2(-49,24)]+R.Hex.BOG_TRAILS[0]
	for trail in [path]+R.Hex.BOG_TRAILS.slice(1):
		for j in range(1,trail.size()):
			var a=trail[j-1]
			var b=trail[j]
			var steps=ceili(a.distance_to(b)*3.)
			for step in steps:
				var p=a.lerp(b,float(step)/steps)
				var spot=Vector3(p.x,0,p.y)
				assert(server.routes.clear(spot,spot,.35),str(p))
				assert(world.landing(body,spot,R.Hex.region(spot))!=null,str(p))
	for route in [path, [path[3],path[2],path[1]]]:
		for v in route:
			body.position=Vector3(v.x,.1,v.y)
			for i in 12: body.advance(.016)
			assert(body.is_on_floor(),str(v))
			world.remember_location(u,body)
			assert(u.location.region==R.Hex.region(body.position))
	assert(R.Hex.BOG in u.regions and u.completed==cap and u.location.region==0)
	var actors={1:{"position":Vector3.ZERO}}
	var porters=[]
	for i in server.mobs.size():
		var m=server.mobs[i]
		var variant=B.identify(m)
		if B.family(m.kind)!=A.GOBLIN: continue
		var copy=m.duplicate()
		copy.max=100
		for hp in [30,29,25,30,31,10]:
			copy.hp=hp
			assert(C.movement_factor(copy)==(1.25 if hp<30 else 1.))
			assert(C.innate_stat(copy.effect_profiles,3)==5)
		assert(C.imprint(10,false) in C.egg_pool(variant))
		if variant!=B.PORTER: continue
		assert(R.Hex.region(m.home)==R.Hex.BOG)
		assert(world.connected_floor(m.home,R.Hex.BOG),str(m.home))
		porters.append(i)
	assert(porters and B.styles[B.PORTER].is_empty())
	for model in B.KINDS[B.VARIANTS[B.PORTER].kind].loads:
		var avatar=load("res://assets/"+model+".glb").instantiate()
		var anim=avatar.find_child("AnimationPlayer",true,false)
		for move in T.ATTACKS[A.GOBLIN]: assert(anim.has_animation(T.clip(B.PORTER,move)))
		avatar.free()
	var limits={}
	for i in porters: limits[i]=[INF,-INF]
	for step in 850:
		server.now+=.05
		for i in porters:
			server.brain(i,.05,actors)
			var m=server.mobs[i]
			var ai=server.senses[i]
			var squad=server.squads[ai.patrol]
			var t=(m.p-squad.center-ai.offset).dot(squad.delta)/squad.delta.length_squared()
			limits[i]=[minf(t,limits[i][0]),maxf(t,limits[i][1])]
			assert(server.routes.clear(m.p,m.p,.14),str(m.p))
	for i in porters:
		assert(limits[i][0]<-.87 and limits[i][1]>.87,str([server.senses[i].patrol,limits[i]]))
	var solo=server.squads.tally.members.front()
	var solo_mob=server.mobs[solo]
	assert(not B.has_style(solo_mob,A.PACK) and not solo_mob.has("pack_peers"))
	server.alert_squad(solo,1)
	assert(not server.senses[solo].target)
	var pack_egg=T.STYLE_EGGS[T.PACK_STRENGTH]
	assert(pack_egg not in C.egg_pool(B.PORTER) and pack_egg in C.egg_pool(B.PORTER,true))
	assert(server.add(2,Crypto.new().generate_random_bytes(24).hex_encode(),"Solo"))
	defeat(server,2,solo)
	actors[2]={"position":Vector3.ZERO}
	var lone=server.users[2]
	assert(not B.discovered(lone,A.PACK) and lone.knowledge["formation:"+str(B.PORTER)]==[false])
	assert(B.families(lone.species)=={A.GOBLIN:[B.PORTER]})
	var duo=server.squads.landing.members
	actors[1].position=server.mobs[duo[0]].p+Vector3.RIGHT
	server.brain(duo[0],.05,actors)
	assert(duo.all(func(i): return server.senses[i].target==1))
	assert(not server.senses[server.squads.tally.members[0]].target)
	var old=C.imprint(1,false)
	var egg=C.imprint(10,false)
	u.imprints=B.learn(0,old)
	assert(not C.imprint_known(u.imprints,egg) and not u.species[B.PORTER])
	var wearer={"gear":u.gear.duplicate(),"eggs":[egg,egg],"hp":20,"maxhp":100}
	assert(C.movement_factor(wearer)==1.)
	wearer.gear[C.BELT_SLOT]=14
	assert(C.movement_factor(wearer)==1.25)
	wearer.hp=30
	assert(C.movement_factor(wearer)==1.)
	server.drops=[[egg,1],[C.WOOD,1]]
	defeat(server,1,duo[0])
	assert(C.imprint_known(u.imprints,egg) and C.imprint_known(u.imprints,old))
	assert(not C.imprint_known(u.imprints,C.imprint(1,true)))
	assert(u.species[B.PORTER]==1 and B.members(u.species)==[B.PORTER])
	assert(u.knowledge["range:"+str(B.PORTER)]==[R.Hex.BOG])
	assert(u.materials.has(str(C.WOOD)) and not u.loot)
	var hunter=u.duplicate(true)
	hunter.level=4
	assert(server.generator.pool(hunter).any(func(o): return o.event=="variant" and o.target==B.PORTER))
	assert(server.mobs[duo[1]].pack_peers==0 and B.has_style(server.mobs[duo[1]],A.PACK))
	assert(B.discovered(u,A.PACK) and u.knowledge["formation:"+str(B.PORTER)]==[true])
	server.senses[duo[0]].respawn=0.
	server.brain(duo[0],.05,actors)
	assert(server.mobs[duo[0]].hp>0 and server.mobs[duo[1]].pack_peers==1)
	body.position=Vector3(-101,.1,77)
	for j in 12: body.advance(.016)
	world.remember_location(u,body)
	assert(server.save_user(1))
	var again=Trial.new()
	assert(again.add(1,key,"Próba"))
	var restored=again.users[1]
	assert(restored.imprints==u.imprints and restored.species==u.species and restored.completed==cap)
	assert(restored.knowledge["formation:"+str(B.PORTER)]==[true] and B.discovered(restored,A.PACK))
	body.position=Vector3.ZERO
	assert(world.restore_location(restored,body,again))
	assert(body.position.distance_to(Vector3(-101,0,77))<.2)
	var memory=B.learn(u.imprints,241)
	assert(B.knows(memory,egg) and B.knows(memory,241) and not B.knows(memory,240))
	print("PASS marsh routes both ways, ",porters.size()," patrols, aggro, HP threshold, distinct eggs, loot, catalogue, cap and restored position")
	body.free()
	world.free()
	quit()

func _initialize():
	if "--bog" in OS.get_cmdline_user_args():
		check_marsh.call_deferred()
		return
	if "--pack" in OS.get_cmdline_user_args():
		check_pack.call_deferred()
		return
	if "--auto-loot" in OS.get_cmdline_user_args():
		check_auto_loot()
		quit()
		return
	if "--exploration" in OS.get_cmdline_user_args():
		assert(check_exploration())
		quit()
		return
	if "--style-rules" in OS.get_cmdline_user_args():
		assert(check_ownership())
		assert(check_combinations())
		assert(check_style_entries())
		assert(check_style_loot())
		assert(check_style_combat())
		assert(check_saved_entries())
		assert(check_style_migration())
		quit()
		return
	assert(check_warning_visibility())
	assert(check_style_combat())
	assert(check_style_migration())
	assert(check_family_ranks())
	assert(check_style_entries())
	assert(check_saved_entries())
	if "--book-rules" in OS.get_cmdline_user_args():
		quit()
		return
	assert(check_ownership())
	assert(check_combinations())
	assert(check_style_loot())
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
	old.eggs[0]=C.imprint(2,false)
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
			mob.move_id=R.Threat.ATTACKS[k][t]
			assert(R.Threat.mastery_rank(mob.move_id)==B.UNLOCK[t])
			mob.zone=R.Threat.area(mob.move_id,mob.p,0.,server.routes)
			var n=B.threshold(B.UNLOCK[t])/B.XP
			u.bestiary[R.Threat.owner(mob.move_id)]=n-1
			assert(server.observed_mobs(1)[j].zone.is_empty())
			u.bestiary[R.Threat.owner(mob.move_id)]+=1
			assert(not server.observed_mobs(1)[j].zone.is_empty())
			assert(server.observed_mobs(2)[j].zone.is_empty())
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
	server.deny=true
	defeat(server,1,1)
	server.deny=false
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
	var expected_mask=0
	for kind in C.TRAITS:
		for passive_slot in [false,true]:
			var item=C.imprint(kind,passive_slot)
			if item<0: continue
			expected_mask|=B.egg_bit(item)
			if C.imprint_known(u.imprints,item): continue
			var source=B.VARIANTS.find_custom(func(row): return row.attributes.any(func(key): return kind in C.PROFILES.get(key,[])))
			again.spawn_loot(1,point,[[item,1]],source)
			var previous=u.imprints
			again.collect(1,point,0)
			assert((u.imprints^previous)==1<<(item-C.FIRST_IMPRINT))
	assert(u.imprints==expected_mask and notices(again,1)==C.TRAITS.size()+C.INNATE.size()-1)
	print("PASS loot-only discovery, all effects, full bag, failed save, replay and reload")
	check_old_goblins(server,key,path)
	DirAccess.remove_absolute(path)
	for kills in [0,10,100,500,1000,1800,9999]: print(kills," -> ",B.level(kills))
	print("PASS migration, participation, persistence, independent zones and damage")
	quit()
