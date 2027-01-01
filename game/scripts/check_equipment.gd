extends SceneTree
# Only this isolated process registers the two temporary physical fixtures.
const R=preload("res://scripts/realm.gd")
const C=R.C
const E=C.Equipment
const Avatar=preload("res://scripts/avatar.gd")

func fixture(width,health):
	var model=Node3D.new()
	for side in [-1,1]:
		for i in 4:
			var blade=MeshInstance3D.new()
			blade.mesh=BoxMesh.new()
			var length=width*(1.-.12*i)
			blade.mesh.size=Vector3(length,.17,.07)
			var mat=StandardMaterial3D.new()
			mat.albedo_color=Color("759587")
			blade.mesh.material=mat
			blade.rotation.z=side*(.52-.26*i)
			blade.position=Vector3(.1*side,0.,-.08*i)+blade.basis.x*length*.5*side
			model.add_child(blade)
			blade.owner=model
	var scene=PackedScene.new()
	assert(scene.pack(model)==OK)
	model.free()
	var id=C.D.size()
	C.D.append(["Próba %d"%health,E.WINGS,1,0,0,"",""])
	E.attachments[id]={"type":"wings","scene":scene,"icon":"res://assets/hud/wing_slot.svg","stats":{"health":health}}
	return id

func _initialize():
	run.call_deferred()

func show_step():
	await process_frame
	if "--preview" in OS.get_cmdline_user_args(): await create_timer(2.0).timeout

func run():
	var a=fixture(1.7,13)
	var b=fixture(1.1,7)
	var r=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	assert(r.add(1,key,"Próba"))
	var u=r.users[1]
	var n=u.bag.size()
	u.gear[E.SATCHEL]=78
	u.ranks[n+E.SATCHEL]=2
	u.gear[C.BELT_SLOT]=14
	u.eggs[0]=C.EMPTY_EGG
	u.orb_open=1
	u.orb=75
	u.quality[n]=33
	u.ranks[n]=1
	assert(r.resize_pack(u,r.capacity(u)) and u.bag.size()==35)
	assert(r.save_user(1))
	var saved=JSON.parse_string(FileAccess.get_file_as_string(u.path))
	for field in ["gear","ranks","quality"]: saved[field].pop_back()
	for field in ["barnaba","clues"]: saved.erase(field)
	for field in ["stock","mastered"]: saved[field].resize(C.COURIER)
	saved.species.pop_back()
	saved.judgment_end=Time.get_unix_time_from_system()+170.
	assert(saved.gear.size()==12)
	var out=FileAccess.open(u.path,FileAccess.WRITE)
	out.store_string(JSON.stringify(saved))
	out.close()
	assert(r.add(1,key,"Próba"))
	u=r.users[1]
	n=u.bag.size()
	var slot=n+E.WINGS
	assert(not u.barnaba and not u.clues and not u.judgment and not u.judgment_end)
	assert(u.species.size()==R.Book.VARIANTS.size() and not u.species[R.Book.POSTMAN])
	assert(n==35 and not u.gear[E.WINGS] and u.ranks[n]==1 and u.quality[n]==33)
	assert(u.ranks[n+E.SATCHEL]==2 and u.eggs[0]==C.EMPTY_EGG and u.orb==75)
	r.inventory(1,"swap",u.ranks.size(),u.bag.find(0))
	assert(not u.orb and 75 in u.bag)
	r.inventory(1,"swap",u.ranks.size(),u.bag.find(75))
	r.inventory(1,"swap",u.ranks.size()+1,u.bag.find(0))
	assert(not u.eggs[0] and C.EMPTY_EGG in u.bag)
	r.inventory(1,"swap",u.ranks.size()+1,u.bag.find(C.EMPTY_EGG))
	assert(u.orb==75 and u.eggs[0]==C.EMPTY_EGG and not u.gear[E.WINGS])
	print("PASS legacy 12 slots, satchel capacity, ranks, quality, belt and gem")
	assert(r.give(u,a) and r.give(u,b) and r.give(u,C.COURIER))
	var hp=u.maxhp
	var body=preload("res://scripts/motor.gd").new()
	var hero=Avatar.new()
	root.add_child(hero)
	hero.spawn(0,[Vector3.ZERO,0.,0.,false,"",0,0,false,0,0,1,0,0,0,PackedByteArray(u.gear),0,0.,[],0.,0.,0.,0,0.,0.,false],true)
	var lamp=DirectionalLight3D.new()
	lamp.rotation_degrees=Vector3(-32,-26,0)
	root.add_child(lamp)
	var camera=Camera3D.new()
	camera.position=Vector3(0,1.22,3)
	root.add_child(camera)
	await process_frame
	assert(not hero.outfit.models and not hero.outfit.effects)
	r.action(1,body,"judgment",0,0)
	assert(not u.judgment and not u.cd[C.JUDGMENT_SLOT])
	r.inventory(1,"swap",u.bag.find(a),n+1)
	assert(a in u.bag)
	r.inventory(1,"swap",u.bag.find(a),slot)
	hero.goal[14]=PackedByteArray(u.gear)
	await show_step()
	var physical=hero.outfit.models[E.WINGS]
	assert(u.maxhp==hp+13 and not E.active(u) and not physical.get_child(0).material_overlay)
	var bag=u.bag.duplicate()
	r.action(1,body,"judgment",0,0)
	assert(u.bag==bag and E.active(u)[E.WINGS].item==E.VERDICT)
	assert(u.speed_bonus==75 and u.movement_bonus==20 and u.crit==21 and u.maxhp==hp+13)
	assert(r.add(1,key,"Próba"))
	u=r.users[1]
	assert(u.gear[E.WINGS]==a and E.active(u).size()==1 and u.speed_bonus==75)
	hero.goal[20]=u.judgment
	await show_step()
	var fx=hero.outfit.effects[E.VERDICT.id]
	assert(fx.physical==physical and physical.get_child(0).material_overlay==fx.overlay)
	assert(not fx.wings[0][0][0].mesh and not fx.wings[1][0][0].mesh)
	var end=u.judgment_end
	for item in [b,a]:
		r.inventory(1,"swap",u.bag.find(item),slot)
		assert(u.gear[E.WINGS]==item and u.judgment_end==end and u.speed_bonus==75)
		hero.goal[14]=PackedByteArray(u.gear)
		await show_step()
		assert(hero.outfit.effects.size()==1 and fx==hero.outfit.effects[E.VERDICT.id])
		assert(fx.physical==hero.outfit.models[E.WINGS] and fx.physical.get_child(0).material_overlay==fx.overlay)
		assert(u.maxhp==hp+E.attachments[item].stats.health)
	var base=fx.physical.get_child(0)
	var material=base.mesh.material
	hero.goal[20]=147.
	# Timer callbacks can run after _process, just before the next process_frame.
	while fx.previous!=147.: await process_frame
	hero.goal[20]=180.
	await show_step()
	assert(fx.renewal and base==fx.physical.get_child(0) and base.material_overlay)
	hero.goal[20]=0.
	await show_step()
	assert(not fx.heart.visible and not base.material_overlay and base.mesh.material==material and base.is_visible_in_tree())
	assert(u.gear[E.WINGS]==a and u.bag.count(b)==1 and a not in u.bag)
	r.inventory(1,"swap",u.bag.find(C.COURIER),slot)
	hero.goal[14]=PackedByteArray(u.gear)
	hero.goal[20]=u.judgment
	await show_step()
	assert(fx.physical==hero.outfit.models[E.WINGS] and fx.wings[0][0][1].mesh)
	assert(u.speed_bonus==78 and u.movement_bonus==25 and u.judgment_end==end)
	var cooldown=u.cd[C.JUDGMENT_SLOT]
	r.inventory(1,"swap",slot,u.bag.find(0))
	assert(not u.judgment and not u.judgment_end and u.cd[C.JUDGMENT_SLOT]==cooldown and not E.active(u))
	hero.goal[14]=PackedByteArray(u.gear)
	await show_step()
	assert(not fx.halo.visible and not hero.outfit.models and not u.speed_bonus and not u.movement_bonus)
	r.inventory(1,"swap",slot,u.bag.find(C.COURIER))
	assert(not u.judgment and u.speed_bonus==3 and u.cd[C.JUDGMENT_SLOT]==cooldown)
	lamp.queue_free()
	body.free()
	DirAccess.remove_absolute(u.path)
	hero.queue_free()
	camera.queue_free()
	await process_frame
	print("PASS real swap, independent stats, relog, carrier gating, replacement, refresh and restoration")
	quit()
