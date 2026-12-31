extends SceneTree
const R=preload("res://scripts/realm.gd")
func _initialize():
	var server=R.new()
	server.persistent=false
	assert(server.add(1,"court","A"))
	var u=server.users[1]
	var body=preload("res://scripts/motor.gd").new()
	body.position=Vector3(26,0,-24)
	u.xp=260
	server.recalc(u)
	u.special=1
	server.action(1,body,"skill",1,0)
	assert(u.pose==4 and not u.fervor and u.cd[1]==0. and u.sp==70)
	var attack={"kind":8,"effect_profiles":[2],"move_id":21,"p":body.position+Vector3.FORWARD,"zone":[R.Threat.outline(21,Vector2(26,-25),0.)]}
	server.hurt(attack,u,body)
	assert(u.slow==2.5 and u.pose==0 and not u.fervor and u.cd[1]==22.5)
	server.tick(2.1,{1:body})
	assert(not u.fervor and is_equal_approx(u.cd[1],20.4))
	u.cd[1]=0.
	server.action(1,body,"skill",1,0)
	server.tick(1.9,{1:body})
	assert(not u.fervor)
	server.tick(.11,{1:body})
	assert(u.fervor==30 and not u.slow)
	for variant in [2,7,8]:
		var style=R.Book.attribute(variant,"style")
		for move in R.Threat.ATTACKS[style]: assert(R.Threat.owner(move)==style)
		for move in [4,8,5]: assert(R.Threat.owner(move)==R.Book.Attribute.UNDEAD)
	body.free()
	print("PASS interrupt, slow, cast and knowledge")
	quit()
