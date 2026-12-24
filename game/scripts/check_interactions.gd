extends SceneTree
const R=preload("res://scripts/realm.gd")
const T=preload("res://scripts/resources.gd")

func _initialize():
	var server=R.new()
	server.persistent=false
	server.load_world()
	for id in [1,2]: assert(server.add(id,str(id),"Test"))
	var player=server.users[1]
	var hud=preload("res://scripts/interface.gd").new()
	var body=preload("res://scripts/motor.gd").new()
	player.kit=[61,62,63,64,65]
	server.carcasses[1001]=[Vector3(32,0,-12),1,server.now+100.]
	hud.stats=server.resource_state(1)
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
	hud.stats=player
	assert(T.order_ids(player.orders,1)==[0,3])
	assert(hud.npc_tasks(0)==[[hud.Task.STORY,R.QUEST[0]],[hud.Task.SIDE,"Dzwon powrotu"]])
	assert(hud.npc_tasks(4)==[[hud.Task.SIDE,"Zapas dla Malwy"]])
	assert(hud.order_type(3)==hud.Task.SIDE)
	for index in T.CLIENTS: assert(hud.order_type(index)==hud.Task.ORDER)
	assert(hud.quest_badges(0)==[3,0])
	assert(hud.quest_badges(1)==[2,0])
	assert(hud.quest_badges(2)==[1,0])
	assert(hud.quest_badges(5)[0]==hud.Task.SIDE)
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
	server.action(1,body,"order",3,1)
	assert(hud.order_flags(1)==1 and T.order_ids(player.orders,-1)==[3])
	server.action(1,body,"order",0,1)
	assert(hud.order_flags(1)==0 and T.order_ids(player.orders,1)==[0,3])
	assert(server.give(player,51))
	assert(hud.order_flags(1)==2)
	server.action(1,body,"order",3,1)
	assert(T.order_ids(player.orders,1)==[0] and hud.order_flags(1)==0)
	hud.stats=server.users[2]
	assert(hud.order_flags(1)==1 and T.order_ids(hud.stats.orders,1)==[0,3])
	body.free()
	hud.music.free()
	hud.free()
	print("PASS resource range, obstruction, owner filter, active orders and individual flags")
	quit()
