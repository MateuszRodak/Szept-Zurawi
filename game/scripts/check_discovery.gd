extends SceneTree
const R=preload("res://scripts/realm.gd")
func check_materials():
	var r=R.new()
	var c=R.C
	var key=Crypto.new().generate_random_bytes(16).hex_encode()
	assert(r.add(1,key,"Test") and r.add(2,"other","Druga"))
	var u=r.users[1]
	assert(not u.materials and not u.wanted)
	r.search_material(1,46,true)
	r.discover(u,[46],"job:2",Vector3.ZERO)
	assert(not u.materials and not u.wanted)
	assert(r.give(u,44))
	assert(u.materials.keys()==["44"])
	var d=r.manufacture(u,4,1)
	assert(not d and not u.materials.has("53"))
	preload("res://scripts/test_progress.gd").learn(u,1)
	d=r.manufacture(u,4,1)
	assert(d.materials["53"]==["recipe:4"] and not u.materials.has("53"))
	u.merge(d,true)
	r.spawn_loot(1,Vector3.ZERO,[[23,1]],1)
	assert(not u.materials.has("23"))
	r.collect(1,Vector3.ZERO,0)
	assert(u.materials["23"]==["enemy:1"])
	r.trade(1,"sell",u.bag.find(23),23)
	assert(23 not in u.bag)
	for k in [23,53,44,23]: r.search_material(1,k,true)
	assert(u.wanted==[23,53,44])
	assert(not r.users[2].materials and not r.users[2].wanted)
	var again=R.new()
	assert(again.add(3,key,"Test"))
	assert(again.users[3].wanted==u.wanted and again.users[3].materials==u.materials)
	var hud=preload("res://scripts/interface.gd").new()
	hud.probe=true
	hud.stats=u
	var m=preload("res://scripts/quest_markers.gd").new()
	m.resolve(hud)
	var book=hud.material_book
	book.build_tree(r.users[2].materials)
	assert(not book.tree and not book.item)
	book.build_tree(u.materials)
	assert(book.tree[c.Category.GATHERING]=={"Drewno":[44]})
	assert(not book.source_groups(hud,44))
	assert(book.source_groups(hud,23).keys()==["Łup z przeciwników"])
	assert(not book.confirmed(52,{"52":["job:1","bench"]}))
	assert(m.stations.bench.has(53) and m.sites.has(44) and m.drops_by_variant[1].has(23))
	assert(not m.drops_by_variant[c.Book.MINING_GOBLIN].has(23))
	assert(not m.site_tiles(44,23))
	var original=u.materials.duplicate(true)
	var wet=-1
	var pine=-1
	for index in r.deposits.size():
		var site=r.deposits[index]
		var outputs=R.T.outputs(site)
		assert(R.T.featured(site)==outputs.back())
		assert(c.VARIANT_DROPS.get(outputs.front(),0)==0)
		if outputs.size()>1: assert(c.VARIANT_DROPS[outputs.back()]>0)
		if outputs.back()==c.WET_WOOD: wet=index
		if outputs.back()==c.RESIN_WOOD: pine=index
	assert(wet>=0 and pine>=0 and u.materials==original)
	for index in [wet,pine]: r.learn_material(u,c.WOOD,R.T.site_source(index))
	r.learn_material(u,c.WET_WOOD,R.T.site_source(wet))
	r.search_material(1,c.WET_WOOD,true)
	m.resolve(hud)
	assert(m.site_tiles(44,wet) and m.site_tiles(44,pine))
	assert(m.site_tiles(c.WET_WOOD,wet) and not m.site_tiles(c.WET_WOOD,pine))
	assert(r.give(u,c.WOOD))
	m.resolve(hud)
	assert(m.goals[c.WET_WOOD]==[[hud.Task.MATERIAL,0,-1]])
	r.search_material(1,c.WET_WOOD,false)
	m.resolve(hud)
	assert(not m.goals.has(c.WET_WOOD) and m.site_tiles(44,wet))
	u.materials=original
	for k in [c.RESIN_WOOD,c.THICK_FUR,46]:
		assert(r.give(u,k))
		r.search_material(1,k,true)
	hud.toggle_tracking(["work",R.T.MILL.size()+3,3])
	m.resolve(hud)
	assert(not m.skins[4].has(c.THICK_FUR) and not m.skins[6].has(c.THICK_FUR))
	assert(m.site_tiles(46,38)=={46:{Vector2i(1,3):[hud.Task.RECIPE]}})
	r.learn_material(u,c.THICK_FUR,"skin:4")
	r.learn_material(u,46,"site:38")
	m.resolve(hud)
	assert(m.skins[4].has(c.THICK_FUR) and not m.skins[6].has(c.THICK_FUR))
	assert(m.site_tiles(46,38)[46].size()==2)
	assert(m.site_tiles(46,39)==m.site_tiles(46,38))
	r.learn_material(u,46,"site:39")
	assert(u.materials["46"].size()==1)
	assert(book.source_groups(hud,46)["Zbieralnictwo"].size()==1)
	assert("Kraina: Dolina Mgieł" in book.source_groups(hud,46)["Zbieralnictwo"][0])
	r.learn_material(u,c.THICK_FUR,"skin:4",Vector3.ZERO)
	r.learn_material(u,c.THICK_FUR,"skin:4",R.POS[5])
	assert("Zimowa kraina" not in book.source_groups(hud,c.THICK_FUR)["Skórowanie"][0])
	u.regions.append(1)
	var label=book.source_groups(hud,c.THICK_FUR)["Skórowanie"][0]
	assert("Dolina Mgieł, Zimowa kraina" in label and "poz." not in label)
	assert(book.source_groups(hud,c.THICK_FUR).keys()==["Skórowanie"])
	assert(m.enemy_tiles(hud,{"kind":4,"hp":1},false).has(c.THICK_FUR))
	assert(m.enemy_tiles(hud,{"kind":4,"hp":0},true).has(c.THICK_FUR))
	assert(not m.enemy_tiles(hud,{"kind":6,"hp":1},false).has(c.THICK_FUR))
	assert(not m.enemy_tiles(hud,{"kind":4,"hp":0},false))
	assert(book.source_groups(hud,53).keys()==["Rzemiosło"])
	assert(not book.source_groups(hud,c.RESIN_WOOD))
	r.search_material(1,46,false)
	m.resolve(hud)
	assert(m.goals[46]==[[hud.Task.RECIPE,1,3]])
	r.search_material(1,46,true)
	hud.clear_tracking()
	m.resolve(hud)
	assert(m.goals[46]==[[hud.Task.MATERIAL,1,-1]])
	assert(r.give(u,43,1,null,"site:20"))
	r.search_material(1,43,true)
	m.resolve(hud)
	assert(book.source_groups(hud,43).keys()==["Zbieralnictwo"])
	assert(not m.drops_by_variant[3].has(43))
	r.spawn_loot(1,Vector3.ZERO,[[43,1]],3)
	assert(book.source_groups(hud,43).size()==1)
	r.collect(1,Vector3.ZERO,0)
	m.resolve(hud)
	assert(book.source_groups(hud,43).keys()==["Zbieralnictwo","Łup z przeciwników"])
	assert(m.drops_by_variant[3].has(43))
	assert(again.add(6,key,"Test") and again.users[6].materials==u.materials and again.users[6].origins==u.origins)
	assert(not r.users[2].materials)
	hud.stats=again.users[6]
	assert(book.source_groups(hud,43).size()==2)
	assert(hud.stats.wanted==u.wanted)
	hud.music.free()
	hud.free()
	m.free()
	var old=JSON.parse_string(FileAccess.get_file_as_string(u.path))
	for field in ["materials","wanted","commissions"]: old.erase(field)
	old.version=8
	old.orders=[0,1,0,2,0,0]
	old.requests=[0,-1,0,0,0,0]
	old.tallies=[0,2,0,0,0,0]
	old.trust[3]=3
	old.stock[47]=4
	old.knowledge={str(c.DARK_FISH):{"job:4":["0,0"]},"19":{"skin:0":["0,0"]},"55":{"bench":["0,0"]},"20":{"mob:0":["0,0"]},"48":{"job:2":["0,0"]}}
	var file=FileAccess.open(u.path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(again.add(4,key,"Test"))
	var v=again.users[4]
	assert(v.materials.has_all(["46","47","19","55",str(c.DARK_FISH)]) and not v.materials.has("20") and not v.materials.has("48"))
	assert(v.order_book.rows[3].goals[0].done==2 and again.add(5,key,"Test") and again.users[5].materials==v.materials)
	print("PASS book, exact variants, work, enemy, shared markers, persistence, isolation and v8 evidence")

func _initialize():
	if "--materials" in OS.get_cmdline_user_args():
		check_materials()
		quit()
		return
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
		assert(server.observed_mobs(2)[13].zone.is_empty())
		assert(server.observed_mobs(1)[13].zone.is_empty())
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
	u.trust[4]=3
	hud.set_tracking(0,["order",2,0])
	assert(not hud.tracking())
	assert(server.give(u,46))
	u.stock[46]=1
	assert(hud.available(46)==2 and not hud.known_regions(46))
	server.discover(u,[46],"job:2",Vector3(16,0,8))
	assert(hud.known_regions(46).size()==1)
	assert(not hud.tracking())
	hud.set_tracking(0,["recipe",1,3])
	assert(hud.tracking().needs=={42:3,41:3})
	hud.set_tracking(0,["order",1,0])
	assert(not hud.tracking() and not hud.known_regions(-1))
	assert(hud.known_regions(-5).size()==1)
	assert(not hud.known_regions(-2))
	hud.clear_tracking()
	assert(not hud.tracking())
	hud.music.free()
	hud.free()
	DirAccess.remove_absolute(path)
	print("PASS discovery, animal history, per-player visibility, loot separation, tracking")
	quit()
