extends SceneTree
const R=preload("res://scripts/realm.gd")
const B=R.Book
const C=R.C
class Trial extends "res://scripts/realm.gd":
	var deny=false
	func save_user(id,draft=null):
		if deny: return false
		return super.save_user(id,draft)

func notices(server,id):
	return server.events.filter(func(e): return e[0]==id and e[1]=="bestiary").size()

func _initialize():
	var server=Trial.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	var path="user://hero-"+key.sha256_text()+".json"
	assert(not FileAccess.file_exists(path))
	assert(server.add(1,key,"Próba"))
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(server.users[1].species.count(0)==B.SPECIES.size() and old.imprints==0)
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
	var hud=preload("res://scripts/interface.gd").new()
	hud.stats=u
	assert(hud.entry_species(7,false)==7 and hud.entry_species(2,false)==-1)
	assert(hud.entry_species(3,false)==-1 and hud.entry_species(8,false)==-1)
	hud.music.free()
	hud.free()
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
			assert(server.observed_mobs(1)[j].zone.is_empty())
			u.bestiary[R.Threat.knowledge(k,mob.move_id)]+=1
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
	server.assists[1][1]=server.now
	server.mobs[1].hp=0
	server.defeat(1)
	assert(notices(server,1)==1 and u.species[0]==2)
	var egg=C.imprint(0,false)
	var passive=C.imprint(0,true)
	assert(server.give(u,egg) and server.give(u,passive))
	assert(not u.imprints and "???" in C.visible_title(u.imprints,egg))
	var token=(egg<<6)|u.bag.find(egg)
	var seq=u.smith_seq
	server.inventory(1,"smelt_egg",token,seq+1)
	server.inventory(1,"smelt_egg",(passive<<6)|u.bag.find(egg),seq)
	server.deny=true
	server.inventory(1,"smelt_egg",token,seq)
	server.deny=false
	assert(not u.imprints and notices(server,1)==1 and egg in u.bag)
	server.inventory(1,"smelt_egg",token,seq)
	assert(C.imprint_known(u.imprints,egg) and not C.imprint_known(u.imprints,passive))
	assert(egg in u.bag and server.users[2].imprints==0 and server.users[3].imprints==0)
	server.inventory(1,"smelt_egg",token,u.smith_seq)
	assert(notices(server,1)==2)
	var again=R.new()
	assert(again.add(1,key,"Próba"))
	u=again.users[1]
	assert(u.species[0]==2 and u.species[7]==3 and u.imprints==1)
	again.inventory(1,"smelt_egg",(passive<<6)|u.bag.find(passive),u.smith_seq)
	assert(u.imprints==3 and notices(again,1)==1)
	again.persistent=false
	for kind in B.SPECIES.size():
		for passive_slot in [false,true]:
			var item=C.imprint(kind,passive_slot)
			if C.imprint_known(u.imprints,item): continue
			assert(again.give(u,item))
			var previous=u.imprints
			again.inventory(1,"smelt_egg",(item<<6)|u.bag.find(item),u.smith_seq)
			assert((u.imprints^previous)==1<<(item-C.FIRST_IMPRINT))
	assert(u.imprints==(1<<(2*B.SPECIES.size()))-1)
	print("PASS individual entries, failed save, independent imprints, replay and reload")
	DirAccess.remove_absolute(path)
	for kills in [0,10,100,500,1000,1800,9999]: print(kills," -> ",B.level(kills))
	print("PASS migration, participation, persistence, independent zones and damage")
	quit()
