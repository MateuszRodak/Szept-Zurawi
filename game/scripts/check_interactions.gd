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
	assert(markers.goals=={47:hud.Task.ORDER})
	assert(server.give(u,47))
	markers.resolve(hud)
	assert(markers.goals.is_empty())
	u.orders[0]=1
	u.orders[3]=1
	preload("res://scripts/test_progress.gd").at_step(u,7,0)
	u.errands[4]=0
	markers.resolve(hud)
	assert(markers.goals[40]==hud.Task.ORDER and markers.goals[19]==hud.Task.SIDE)
	assert(markers.goals[38]==hud.Task.SIDE)
	u.stock[40]=2
	u.stock[38]=2
	markers.resolve(hud)
	assert(40 not in markers.goals and 38 not in markers.goals and markers.goals.bench==hud.Task.ORDER)
	u.orders[1]=1
	u.requests[1]=-1
	u.goals[1]=2
	u.chapter=1
	u.trust[0]=1
	u.errands[0]=-1
	u.toll=1
	u.records=1
	markers.resolve(hud)
	assert(markers.goals[-1]==hud.Task.STORY and "bell" not in markers.goals)
	assert(hud.npc_tasks(0).is_empty() and hud.quest_badges(0)==[0,0])
	assert(markers.goals.record1==hud.Task.SIDE)
	u.chapter=15
	markers.resolve(hud)
	assert(markers.goals.bell==hud.Task.STORY)
	assert(not hud.npc_tasks(0).has([hud.Task.SIDE,"Dzwon powrotu"]))
	u.chapter=5
	u.toll=2
	u.records=3
	u.echo_job=R.C.ECHOES[2]
	markers.resolve(hud)
	assert(markers.goals[-1]==hud.Task.ORDER and "bell" not in markers.goals)
	assert(markers.goals.record2==hud.Task.SIDE and markers.goals.letter==hud.Task.SIDE)
	u.tallies[1]=2
	u.seal_quest=1
	markers.resolve(hud)
	assert(-1 not in markers.goals)
	assert(markers.goals[R.C.SEAL]==hud.Task.SIDE and markers.goals[-6]==hud.Task.SIDE)
	assert(server.give(u,R.C.SEAL))
	markers.resolve(hud)
	assert(R.C.SEAL not in markers.goals and -6 not in markers.goals)
	hud.stats=server.users[2]
	markers.resolve(hud)
	assert(markers.goals.is_empty())
	markers.free()

func _initialize():
	check_story()
	var server=R.new()
	server.persistent=false
	server.load_world()
	for id in [1,2]: assert(server.add(id,str(id),"Test"))
	var player=server.users[1]
	var hud=preload("res://scripts/interface.gd").new()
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
