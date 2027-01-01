extends SceneTree
const R=preload("res://scripts/realm.gd")
const T=preload("res://scripts/resources.gd")

func check_story():
	var sequence=R.STORY_ORDER.duplicate()
	for i in sequence.size():
		assert(R.story_title(sequence[i])=="%d. %s"%[i+1,R.MAIN[sequence[i]][5]])
	assert(R.story_title(R.STORY_END)=="Szlak otwarty")
	# Insert an existing ID between two others without reindexing saved counters.
	sequence.erase(5)
	sequence.insert(1,5)
	var progress=[]
	progress.resize(R.MAIN.size())
	progress.fill(0)
	progress[0]=1
	progress[1]=1
	assert(R.story_title(5,sequence)=="2. Ostatnia pieczęć")
	assert(R.story_title(2,sequence)=="7. Złamana klamra")
	assert(R.next_story_step(0,progress,sequence)==5)
	assert(R.next_story_step(5,progress,sequence)==7)
	assert(R.next_story_step(0,progress)==7 and progress[1]==1)
	assert(R.next_story_step(5,progress)==R.STORY_END)

func check_targets(hud,server):
	var u=server.users[1].duplicate(true)
	var markers=preload("res://scripts/quest_markers.gd").new()
	hud.stats=u
	markers.resolve(hud)
	assert(markers.goals.is_empty())
	u.orders[2]=1
	u.requests[2]=47
	u.goals[2]=2
	u.stock[47]=4
	assert(server.give(u,47))
	markers.resolve(hud)
	assert(markers.goals=={47:[[hud.Task.ORDER,1,2]]})
	assert(server.give(u,47))
	markers.resolve(hud)
	assert(markers.goals.is_empty())
	u.orders[0]=1
	u.orders[3]=1
	preload("res://scripts/test_progress.gd").at_step(u,7,0)
	preload("res://scripts/test_progress.gd").learn(u,2)
	u.errands[4]=0
	markers.resolve(hud)
	assert(markers.goals[40][0][0]==hud.Task.ORDER and markers.goals[19][0][0]==hud.Task.SIDE)
	assert(markers.goals[38][0][0]==hud.Task.SIDE)
	u.stock[40]=2
	u.stock[38]=2
	markers.resolve(hud)
	assert(40 not in markers.goals and 38 not in markers.goals and markers.goals.bench[0][0]==hud.Task.ORDER)
	u.orders[1]=1
	u.requests[1]=-1
	u.goals[1]=2
	u.chapter=1
	u.trust[0]=1
	u.errands[0]=-1
	u.toll=1
	u.records=1
	markers.resolve(hud)
	assert(markers.goals[-1]==[[hud.Task.ORDER,0,2],[hud.Task.STORY,0,2]] and "bell" not in markers.goals)
	assert(hud.npc_tasks(0).is_empty() and hud.quest_badges(0)==[0,0])
	assert(markers.goals.record1[0][0]==hud.Task.SIDE)
	u.chapter=15
	markers.resolve(hud)
	assert(markers.goals.bell[0][0]==hud.Task.STORY)
	assert(not hud.npc_tasks(0).has([hud.Task.SIDE,"Dzwon powrotu"]))
	u.chapter=5
	u.toll=2
	u.records=3
	u.echo_job=2
	markers.resolve(hud)
	assert(markers.goals[-1][0][0]==hud.Task.ORDER and "bell" not in markers.goals)
	assert(markers.goals.record2[0][0]==hud.Task.SIDE and markers.goals.letter[0][0]==hud.Task.SIDE)
	u.tallies[1]=2
	u.seal_quest=1
	markers.resolve(hud)
	assert(-1 not in markers.goals)
	assert(markers.goals[R.C.SEAL]==[[hud.Task.SIDE,0,1]] and -6 not in markers.goals)
	var snowman={"kind":5,"hp":1,"home":Vector3.ZERO}
	assert(markers.enemy_tiles(hud,snowman,false)=={R.C.SEAL:{Vector2i(0,1):[hud.Task.SIDE]}})
	assert(server.give(u,R.C.SEAL))
	markers.resolve(hud)
	assert(R.C.SEAL not in markers.goals and -6 not in markers.goals)
	hud.stats=server.users[2]
	markers.resolve(hud)
	assert(markers.goals.is_empty())
	markers.free()
	return true

func check_tracks(hud,server):
	var markers=preload("res://scripts/quest_markers.gd").new()
	var u=server.users[1].duplicate(true)
	hud.stats=u
	hud.probe=true
	hud.config.set_value("tracking",hud.selected,["work",1,3])
	markers.resolve(hud)
	assert(markers.goals[42]==[[hud.Task.RECIPE,0,3]])
	hud.toggle_tracking(["work",1,4])
	assert(hud.tracked_entries().size()==1)
	hud.clear_tracking()
	u.orders[2]=1
	assert(server.give(u,46,2))
	var soup=["work",T.MILL.size()+2,3]
	var tea=["work",T.MILL.size()+3,5]
	hud.toggle_tracking(soup)
	hud.toggle_tracking(tea)
	hud.toggle_tracking(["order",2,0])
	var saved_config=hud.config.encode_to_text()
	hud.config=ConfigFile.new()
	assert(hud.config.parse(saved_config)==OK)
	assert(hud.tracked_entries()==[soup,tea,["order",2,0]])
	markers.resolve(hud)
	assert(markers.goals[46]==[[hud.Task.ORDER,2,3],[hud.Task.RECIPE,2,8]])
	var tiles={}
	for repeat in 2: markers.merge_rows(tiles,46,markers.goals[46])
	assert(tiles=={46:{Vector2i(2,3):[hud.Task.ORDER],Vector2i(2,8):[hud.Task.RECIPE]}})
	u.stock[46]=3
	markers.resolve(hud)
	assert(markers.goals[46]==[[hud.Task.ORDER,2,3],[hud.Task.RECIPE,5,8]])
	assert(hud.track_count(hud.tracking(),46)==2)
	u.stock[46]=0
	u.orders[2]=0
	hud.toggle_tracking(tea)
	markers.resolve(hud)
	assert(markers.goals[46]==[[hud.Task.RECIPE,2,3]] and 47 not in markers.goals)
	var saved=hud.selected
	hud.selected="Other"
	markers.resolve(hud)
	assert(not markers.goals)
	hud.selected=saved
	assert(hud.focus_entry()==soup)
	hud.clear_tracking()
	hud.toggle_tracking(["work",8,2])
	markers.resolve(hud)
	assert(markers.goals[44]==[[hud.Task.RECIPE,0,2]] and markers.goals.has(40))
	u.stock[52]=2
	markers.resolve(hud)
	assert(44 not in markers.goals)
	u.stock[52]=0
	hud.config.set_value("variants",hud.selected,{52:5})
	markers.resolve(hud)
	assert(44 not in markers.goals and markers.goals[45]==[[hud.Task.RECIPE,0,1]])
	hud.clear_tracking()
	preload("res://scripts/test_progress.gd").at_step(u,10)
	u.stock[54]=1
	markers.resolve(hud)
	assert(markers.goals[40]==[[hud.Task.STORY,0,1]])
	u.stock[40]=1
	markers.resolve(hud)
	assert(markers.goals.keys()==["bench"])
	preload("res://scripts/test_progress.gd").at_step(u,1)
	u.quests[1]=1
	u.orders[1]=1
	u.requests[1]=-1
	u.goals[1]=5
	u.tallies[1]=2
	u.offer=[14,11,8]
	hud.toggle_tracking(["forge",14,1])
	hud.toggle_tracking(["meal",0,1])
	markers.resolve(hud)
	var wolf=server.mobs[0].duplicate()
	var group=markers.enemy_tiles(hud,wolf,false)
	assert(group.size()==4 and group.has(19) and group.has(20) and group.has(21))
	assert(group[-1]=={Vector2i(2,5):[hud.Task.ORDER],Vector2i(1,2):[hud.Task.STORY]})
	wolf.home=R.Hex.MEMORIAL
	assert(markers.enemy_tiles(hud,wolf,false)[-1]=={Vector2i(2,5):[hud.Task.ORDER]})
	wolf.hp=0
	assert(markers.enemy_tiles(hud,wolf,true).keys()==[19] and not markers.enemy_tiles(hud,wolf,false))
	u.quests[1]=2
	u.tallies[1]=5
	markers.resolve(hud)
	assert(-1 not in markers.goals and hud.quest_badges(3)[1]==hud.Task.STORY)
	hud.toggle_tracking(["finish",14,4])
	markers.resolve(hud)
	assert(R.C.FUR in markers.goals and not markers.enemy_tiles(hud,wolf,true).has(R.C.FUR))
	var bear=server.mobs.filter(func(m): return m.kind==4).front()
	assert(markers.enemy_tiles(hud,bear,false).has(R.C.FUR))
	hud.toggle_tracking(["finish",14,4])
	hud.toggle_tracking(["meal",0,1])
	u.offer=[]
	markers.resolve(hud)
	assert(not markers.goals and not hud.tracking())
	markers.free()
	return true

func check_equipment_journal(hud,u):
	var C=R.C
	var counts={}
	for k in C.D.size():
		var slot=C.D[k][1]
		var group="weapons" if slot==0 else "gear" if slot>0 else "tools" if slot==-4 else "gems" if slot==-5 else "eggs" if k in C.EGGS or k==C.EMPTY_EGG else ""
		if not group:
			assert(C.equipment_tier(k)==0 and not C.tier_prefix(k))
			continue
		counts[group]=counts.get(group,0)+1
		assert(C.equipment_tier(k)==1 and C.classification(k)=="T1 · "+C.RARITY[C.D[k][3]])
		if slot>=0:
			assert(C.title(k,9).ends_with("+9") and C.equipment_tier(k)==1)
	assert(counts=={"weapons":7,"gear":13,"tools":10,"gems":3,"eggs":20},str(counts))
	assert(C.attributes(1,9).damage>C.attributes(1,0).damage)
	assert(C.dps(1,0,100)>C.dps(1,0,0))
	print("PASS T1 by equipment category ",counts)
	var titles=R.STORY_ORDER.map(func(id): return R.story_title(id))
	assert(hud.first_journal_tab(u)==0 and not hud.development_entries(u))
	u.echo_job=4
	u.seal_quest=1
	u.dispatch=1
	assert(hud.first_journal_tab(u)==1)
	assert(hud.development_entries(u)==["seal_quest","dispatch","echo_job"])
	u.seal_quest=3
	assert(hud.development_entries(u,false)==["seal_quest","dispatch"])
	u.seal_quest=2
	assert(hud.development_entries(u)==["dispatch","echo_job","seal_quest"])
	u.dispatch=2
	assert(hud.first_journal_tab(u)==0 and not hud.development_entries(u,false))
	for stage in [1,2,3]:
		u.echo_job=stage
		assert(hud.development_entries(u,false)==["echo_job"])
	assert(titles==R.STORY_ORDER.map(func(id): return R.story_title(id)))
	print("PASS journal priority, ready reports, completed entries and story sequence")

func _initialize():
	var server=R.new()
	server.persistent=false
	server.load_world()
	for id in [1,2]: assert(server.add(id,str(id),"Test"))
	var player=server.users[1]
	var hud=preload("res://scripts/interface.gd").new()
	if "--dishes" in OS.get_cmdline_user_args():
		var c=R.C
		var markers=preload("res://scripts/quest_markers.gd").new()
		hud.stats=player
		hud.probe=true
		preload("res://scripts/test_progress.gd").at_step(player,3)
		hud.set_tracking(0,["finish",1,5])
		markers.resolve(hud)
		assert(markers.sites.has(46) and markers.sites.has(c.FISH))
		assert(hud.tracking().rows[1].children.size()==2)
		assert(server.give(player,c.STRIPED_FISH) and server.give(player,46))
		markers.resolve(hud)
		assert(hud.tracking().rows[1].ready and not hud.tracking().rows[1].have)
		assert(not markers.sites.has(46) and not markers.sites.has(c.FISH))
		player.merge(server.manufacture(player,T.MILL.size()+2,1),true)
		markers.resolve(hud)
		assert(hud.tracking().rows[1].have and not hud.tracking().rows[1].children and not markers.goals.has(46))
		server.take(player,player.bag.find(57))
		markers.resolve(hud)
		assert(markers.sites.has(c.FISH) and markers.sites.has(46))
		hud.set_tracking(0,["finish",1,8])
		markers.resolve(hud)
		assert(hud.tracking().rows[1].locked and markers.sites.has(c.GOLDEN_FISH) and not markers.sites.has(c.FISH))
		player.skills[4]=80
		assert(not hud.tracking().rows[1].locked)
		hud.set_tracking(0,["finish",1,3])
		markers.resolve(hud)
		assert(markers.enemy_tiles(hud,server.mobs[0],false).has(21))
		hud.music.free()
		hud.free()
		markers.free()
		print("PASS meal hierarchy, crafting, consumption, rank lock, fishing, herbs and meat markers")
		quit()
		return
	if "--fur" in OS.get_cmdline_user_args():
		var c=R.C
		var markers=preload("res://scripts/quest_markers.gd").new()
		hud.stats=player
		hud.probe=true
		preload("res://scripts/test_progress.gd").at_step(player,4)
		player.offer=[78,4,11]
		for entry in [["work",7,1],["forge",78,1],["forge",4,1],["finish",2,5]]:
			hud.set_tracking(0,entry)
			markers.resolve(hud)
			assert(markers.goals.has(c.THICK_FUR) and not markers.goals.has(c.SILVER_FUR))
			assert(not markers.enemy_tiles(hud,server.mobs[0],true).has(c.THICK_FUR))
			for kind in [4,6]:
				var bear=server.mobs.filter(func(m): return m.kind==kind).front().duplicate()
				assert(markers.enemy_tiles(hud,bear,false).has(c.THICK_FUR))
				bear.hp=0
				assert(not markers.enemy_tiles(hud,bear,false))
				assert(markers.enemy_tiles(hud,bear,true).has(c.THICK_FUR))
			player.stock[c.THICK_FUR]=1
			markers.resolve(hud)
			assert(not markers.goals.has(c.THICK_FUR))
			player.stock[c.THICK_FUR]=0
		hud.set_tracking(0,["finish",14,4])
		markers.resolve(hud)
		assert(markers.goals.has(c.FUR))
		assert(server.give(player,c.THICK_FUR))
		markers.resolve(hud)
		assert(not markers.goals.has(c.FUR))
		hud.music.free()
		hud.free()
		markers.free()
		print("PASS live and dead bears, wolf exclusion, leather, satchel, cloak, upgrades, stock and bag counters")
		quit()
		return
	if "--wood" in OS.get_cmdline_user_args():
		var markers=preload("res://scripts/quest_markers.gd").new()
		hud.stats=player
		hud.probe=true
		preload("res://scripts/test_progress.gd").at_step(player,7,0)
		player.errands[R.PICK_SLOT+2]=0
		hud.hero=R.C.PATCH
		markers.resolve(hud)
		assert(hud.inspection()==4 and markers.goals.has(38))
		preload("res://scripts/test_progress.gd").at_step(player,8)
		player.errands[R.PICK_SLOT+1]=0
		player.skills[1]=-1
		hud.hero=T.WOOD_SAMPLE
		markers.resolve(hud)
		assert(hud.inspection()==0 and markers.goals.has("sample"))
		preload("res://scripts/test_progress.gd").at_step(player,3)
		hud.toggle_tracking(["work",4,2])
		hud.toggle_tracking(["work",5,1])
		markers.resolve(hud)
		assert(markers.sites.has(44) and markers.sites.has(45))
		player.stock[127]=1
		assert(server.give(player,128))
		markers.resolve(hud)
		assert(not markers.sites.has(44) and markers.sites.has(45))
		player.stock[45]=1
		markers.resolve(hud)
		assert(not markers.sites)
		hud.music.free()
		hud.free()
		markers.free()
		print("PASS lesson prompts, generic and dry-only recipe markers, wet and resinous supplies")
		quit()
		return
	if "--equipment-journal" in OS.get_cmdline_user_args():
		check_equipment_journal(hud,player)
		hud.music.free()
		hud.free()
		quit()
		return
	if "--quest-targets" in OS.get_cmdline_user_args():
		assert(check_targets(hud,server))
		assert(check_tracks(hud,server))
		hud.music.free()
		hud.free()
		print("PASS marker sources, progress, recipes, grouping, removal and character isolation")
		quit()
		return
	check_story()
	var body=preload("res://scripts/motor.gd").new()
	player.kit=[61,62,63,64,65]
	server.carcasses[1001]=[Vector3(32,0,-12),1,server.now+100.]
	check_targets(hud,server)
	preload("res://scripts/test_progress.gd").at_step(player,3)
	hud.stats=player.merged(server.resource_state(1))
	for index in [0,23,server.deposits.find([46,Vector3(12.8,0,1)]),1001]:
		var site=server.target_site(1,index)
		var job=T.TYPES[site[0]][0]
		for margin in [-.04,.04]:
			body.position=site[1]+Vector3(0,.35,T.reach(job)+margin)
			hud.hero=body.position
			assert((hud.closest_source()==index)==(margin<0),str(index))
			server.action(1,body,"gather",index,1)
			assert((not player.task.is_empty())==(margin<0))
			server.stop_work(1)
	var herb=server.deposits.find([46,Vector3(12.8,0,1)])
	body.position=Vector3(12.8,0,3)
	server.routes.add_box(Vector3(12.8,0,2),Vector3(1,2,.2))
	hud.hero=body.position
	hud.stats.obstructed=server.obstructed_sites(1,hud.hero,server.routes)
	assert(herb in hud.stats.obstructed and hud.closest_source()!=herb)
	server.action(1,body,"gather",herb,1)
	assert(not player.task)
	body.position=R.POS[1]
	hud.stats=server.users[2]
	assert(hud.npc_tasks(0)==[[hud.Task.STORY,"1. Ostatni lot poczty"]])
	assert(hud.quest_badges(0)==[3,0])
	for owner in range(1,6): assert(not hud.npc_tasks(owner) and hud.quest_badges(owner)==[0,0])
	assert(hud.order_type(3)==hud.Task.SIDE)
	for index in T.CLIENTS: assert(hud.order_type(index)==hud.Task.ORDER)
	hud.stats=player
	assert(hud.quest_badges(1)==[2,0] and hud.quest_badges(2)==[2,0])
	assert(server.give(player,21))
	server.action(1,body,"process",T.MILL.size(),1)
	server.action(1,body,"cook",0,1)
	assert(not player.task and 21 in player.bag and 30 not in player.bag)
	body.position=T.HEARTH
	server.action(1,body,"process",T.MILL.size(),1)
	assert(player.task)
	server.stop_work(1)
	body.position=R.POS[1]
	server.action(1,body,"order",4,1)
	assert(player.orders[4]==0)
	server.action(1,body,"order",0,1)
	assert(player.orders[0]==0 and not R.order_ids(player,1))
	player.trust[1]=3
	server.action(1,body,"order",0,1)
	assert(hud.order_flags(1)==0 and R.order_ids(player,-1)==[0])
	assert(server.give(player,54,2))
	assert(hud.order_flags(1)==2)
	server.action(1,body,"order",0,1)
	assert(R.order_ids(player,1)==[0] and hud.order_flags(1)==1)
	hud.stats=server.users[2]
	assert(hud.order_flags(1)==0 and not R.order_ids(hud.stats,1))
	body.free()
	hud.music.free()
	hud.free()
	print("PASS story numbering, shared goals, resource range, obstruction, owner filter, active orders and individual flags")
	quit()
