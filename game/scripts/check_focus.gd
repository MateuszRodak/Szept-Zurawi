extends SceneTree

var realm=preload("res://scripts/realm.gd").new()
var body=preload("res://scripts/motor.gd").new()
var u
var wolf

func advance(dt):
	body.last_input=Time.get_ticks_msec()
	realm.tick(dt,{42:body})

func attack():
	realm.action(42,body,"skill",0,-1)

func _initialize():
	realm.persistent=false
	assert(realm.add(42,"probe","Mila"))
	u=realm.users[42]
	wolf=realm.mobs[0]
	body.position=wolf.home+Vector3.BACK*2
	body.facing=PI
	# Hold AI positions while changing only the hit conditions.
	for enemy in realm.mobs: enemy.wind=100.
	attack()
	advance(.3)
	var hp=wolf.hp
	assert(hp<145 and u.focus==-1)
	realm.set_auto(u,true)
	advance(1.)
	assert(u.attack.is_empty() and wolf.hp==hp)
	attack()
	advance(.3)
	assert(u.focus==0)
	wolf.p.z-=2.
	advance(.8)
	assert(u.attack.is_empty() and u.focus==0)
	wolf.p=wolf.home
	var saved_routes=realm.routes
	realm.routes=preload("res://scripts/routes.gd").new()
	realm.routes.add_box(wolf.p+Vector3.BACK,Vector3(.5,2,.25))
	advance(.15)
	assert(u.attack.is_empty())
	realm.routes=saved_routes
	body.facing=0.
	advance(.15)
	assert(u.attack.is_empty())
	body.facing=PI
	u.sp=0.
	advance(.1)
	assert(u.attack.is_empty())
	u.sp=100.
	body.command=Vector2.LEFT
	advance(.05)
	assert(u.attack.automatic and body.override_move==null and body.command==Vector2.LEFT)
	realm.action(42,body,"skill",2,-1)
	assert(u.roll>0 and u.attack.is_empty())
	advance(.2)
	assert(u.pose==3 and u.attack.is_empty())
	u.guard=true
	u.gear[2]=9
	advance(.9)
	assert(u.block and u.attack.is_empty())
	u.gear[2]=0
	advance(.05)
	assert(not u.block and u.attack.automatic)
	realm.set_auto(u,false)
	assert(u.focus==-1 and u.attack.is_empty())
	advance(1.)
	realm.set_auto(u,true)
	u.guard=false
	attack()
	advance(.28)
	assert(u.focus==0)
	realm.stop_series(u)
	advance(1.)
	assert(u.focus==-1 and u.attack.is_empty())
	attack()
	advance(.28)
	realm.senses[0]["return"]=true
	advance(.7)
	assert(u.focus==-1)
	realm.senses[0]["return"]=false
	attack()
	advance(.28)
	assert(u.focus==0)
	var other=realm.mobs[1]
	other.p=wolf.p+Vector3.BACK*.25
	wolf.hp=1
	advance(.7)
	assert(u.attack.target==0)
	advance(.3)
	advance(1.)
	assert(wolf.hp==0 and other.hp==other.max and u.focus==-1 and u.attack.is_empty())
	attack()
	advance(.27)
	assert(u.focus==1)
	u.hp=0
	u.dead=4.
	advance(.1)
	assert(u.focus==-1)
	body.free()
	print("PASS manual, contact, range, walls, facing, stamina, movement, dodge, shield, cancel, return, death, no retarget")
	quit()
