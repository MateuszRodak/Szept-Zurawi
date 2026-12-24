extends SceneTree

func _initialize():
	var planner=preload("res://scripts/production.gd").new()
	# Two branches share a stock of one ingot and use the same two-output batch.
	planner.recipes=[[51,[52,52],0,1,1,1],[53,[52],0,1,1,1],[52,[45],0,2,1,2]]
	planner.choices={51:[0],53:[1],52:[2]}
	var plan=planner.build({51:1,53:1},func(k): return int(k==52),[],{})
	assert(plan.totals=={51:1,53:1,52:3,45:1})
	assert(plan.runs[2]==1 and plan.rows[1].children[0].extra==1)
	var realm=preload("res://scripts/realm.gd").new()
	realm.persistent=false
	assert(realm.add(1,"frost","Nela"))
	var i=realm.mobs.find_custom(func(m): return m.kind==6)
	assert(i>=0)
	realm.users[1].kit[3]=64
	realm.assists[i][1]=realm.now
	realm.mobs[i].hp=0
	realm.defeat(i)
	assert(realm.users[1].species[6]==1 and realm.users[1].bestiary[3]==1)
	assert(realm.target_site(1,1000+i)[0]==22)
	print("PASS shared stock, surplus, snow bear mastery and skin")
	quit()
