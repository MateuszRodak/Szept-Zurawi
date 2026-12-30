extends SceneTree
const R=preload("res://scripts/realm.gd")
func _initialize():
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(20).hex_encode()
	assert(server.add(1,key,"Mewa"))
	var path=server.users[1].path
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	old.erase("species")
	old.erase("knowledge")
	old.bestiary=[137,4,10]
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(1,key,"Mewa"))
	var u=server.users[1]
	assert(u.species==[137,4,0,0,0,0,0,0,0,0,0] and u.bestiary==[137,4,10,0,0,0,0,0,0,0,0,0])
	var original=u.bag.duplicate()
	for index in 4:
		var result=server.discover(u,R.C.DROPS[0].keys(),"mob:0",Vector3(0,0,-25))
		assert(result and result[0] in R.C.DROPS[0] and u.knowledge.size()==index+1)
	assert(not server.discover(u,R.C.DROPS[0].keys(),"mob:0",Vector3(0,0,-25)))
	assert(u.bag==original and not u.loot)
	server.persistent=false
	assert(server.add(2,"other","Brzoza"))
	var m=server.mobs[13]
	for i in 3:
		m.move_id=R.Threat.ATTACKS[R.Book.Attribute.BEAR][i]
		var clip=load("res://assets/Bear.glb").instantiate()
		var anim=clip.find_child("AnimationPlayer",true,false)
		assert(anim.has_animation(R.Threat.MOVES[m.move_id][0]))
		clip.free()
		m.zone=R.Threat.area(m.move_id,m.p,0.,server.routes)
		assert(R.Threat.mastery_rank(m.move_id)==R.Book.UNLOCK[i] and m.zone)
		assert(server.observed_mobs(2)[13].zone.is_empty()==(i<2))
		assert(server.observed_mobs(1)[13].zone.is_empty()==(i<2))
	server.assists[13][1]=server.now
	m.hp=0
	server.defeat(13)
	assert(u.species[4]==1 and u.species[0]==137 and u.bestiary==[137,4,10,1,0,0,0,0,0,0,1,0])
	assert(server.users[2].knowledge.is_empty() and u.knowledge.size()==5)
	assert(u.knowledge["20"].size()+u.knowledge["21"].size()==3)
	server.persistent=true
	assert(server.save_user(1))
	var again=R.new()
	assert(again.add(3,key,"Mewa") and again.users[3].knowledge==u.knowledge)
	assert(again.users[3].species==u.species)
	var hud=preload("res://scripts/interface.gd").new()
	hud.probe=true
	hud.stats=u
	hud.selected="Mewa"
	assert(hud.sources_for(46)=="Nieznane")
	u.orders[2]=1
	hud.set_tracking(0,["order",2,0])
	assert(hud.tracking().needs=={46:3})
	assert(server.give(u,46))
	u.stock[46]=1
	assert(hud.available(46)==2 and not hud.known_regions(46))
	server.discover(u,[46],"job:2",Vector3(16,0,8))
	assert(hud.known_regions(46).size()==1)
	u.orders[2]=2
	assert(not hud.tracking())
	hud.set_tracking(0,["recipe",1,3])
	assert(hud.tracking().needs=={42:3,41:3})
	u.requests[1]=-1
	u.orders[1]=1
	u.goals[1]=3
	hud.set_tracking(0,["order",1,0])
	assert(hud.tracking().needs=={-1:3} and not hud.known_regions(-1))
	assert(hud.known_regions(-5).size()==1)
	assert(not hud.known_regions(-2))
	hud.clear_tracking()
	assert(not hud.tracking())
	hud.music.free()
	hud.free()
	DirAccess.remove_absolute(path)
	print("PASS discovery, animal history, per-player visibility, loot separation, tracking")
	quit()
