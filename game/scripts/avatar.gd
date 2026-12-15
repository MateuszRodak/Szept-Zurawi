extends Node3D
var goal: Array
var phase := 0.0
var limbs := []
var model: Node3D
var sword
var weapon_id=-1
var held
var shield
var trail
var drawn=0.
var worn=PackedByteArray()
var accessories=[]

func spawn(id: int, state: Array, local: bool):
	goal = state
	position = goal[0]
	model = load("res://assets/Courier.glb").instantiate()
	add_child(model)
	for part in ["LegL","LegR","ArmL","ArmR"]:
		var joint = model.find_child(part,true,false)
		assert(joint != null, part)
		limbs.append(joint)
	sword=Node3D.new()
	limbs[3].add_child(sword)
	sword.position=Vector3(0,-.48,.06)
	sword.rotation.x=1.1
	shield=load("res://assets/items/i09.glb").instantiate()
	limbs[2].add_child(shield)
	shield.position=Vector3(0,-.8,.21)
	shield.scale*=.75
	trail=CPUParticles3D.new()
	trail.local_coords=false
	trail.emitting=false
	trail.amount=38
	trail.lifetime=.145
	trail.gravity=Vector3.ZERO
	trail.position.y=1.02
	trail.mesh=SphereMesh.new()
	trail.mesh.radius=.045
	trail.mesh.height=.1
	var glow=StandardMaterial3D.new()
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color=Color("ffe7a7")
	trail.mesh.material=glow
	sword.add_child(trail)
	if not local:
		var tag := Label3D.new()
		tag.text = state[4]
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.position.y = 2.24
		tag.font_size = 42
		add_child(tag)

func _process(delta):
	if goal.is_empty():
		return
	var alpha := 1-exp(-16*delta)
	position = position.lerp(goal[0],alpha)
	rotation.y = lerp_angle(rotation.y,goal[1],alpha)
	var speed: float = goal[2]
	phase += delta*(2+speed*1.65)
	var swing := sin(phase)*minf(.86,speed*.145)
	model.position.y = .016*sin(phase) + abs(swing)*.085
	for i in 4:
		var angle: float = (1 if i in [0,3] else -1)*swing
		if goal[3]:
			angle = [.55,-.42,-.95,-.95][i]
		limbs[i].rotation.x = lerp_angle(limbs[i].rotation.x,angle,alpha)
	if goal.size()<14: return
	if goal.size()>14 and worn!=goal[14]: dress(goal[14])
	if weapon_id!=goal[10]:
		weapon_id=goal[10]
		if held: held.queue_free()
		if weapon_id:
			held=load("res://assets/items/i%02d.glb"%weapon_id).instantiate()
			sword.add_child(held)
			trail.position.y={6:1.26,7:.43,8:.77}.get(weapon_id,.85)
		drawn=0.
	shield.visible=goal[12]==9
	sword.visible=weapon_id!=0
	var action=goal[5]
	drawn=move_toward(drawn,1.,delta*2)
	sword.rotation.x=lerpf(2.9,1.1,drawn)
	var wind=goal[13]
	var spec=preload("res://scripts/catalog.gd").WEAPONS.get(weapon_id,[0,0,.8,.25])
	var recovery=1.08-.61 if action==2 else spec[2]-.1-spec[3]
	var prep=clampf(wind/(.61 if action==2 else spec[3]),0,1)
	var follow=clampf(goal[11]/recovery,0,1)
	var strike=action in [1,2]
	trail.emitting=sword.visible and strike and ((wind>0 and wind<.1) or (wind<=0 and follow>.72))
	model.rotation.z=lerp_angle(model.rotation.z,1.52 if goal[8]>0 else (-.25 if goal[9]>0 else 0.),alpha)
	model.rotation.x=TAU*(1.-goal[11]/.44) if action==3 else lerp_angle(model.rotation.x,0.,alpha)
	var side=1 if goal[6]==1 else -1
	var angle=0.
	if goal[7]:
		limbs[2].rotation.x=-.8
		limbs[3].rotation.x=-1.24
		angle=-.66
	elif strike:
		var reach=1.-prep if wind>0 else follow
		if weapon_id==7:
			limbs[3].rotation.x=-1.55*reach
			sword.position.z=.06+.35*reach
		elif action==2 or weapon_id in [8,6] or goal[6]==2:
			limbs[3].rotation.x=-(1.4+sin(prep*PI)*1.5)*follow
			if weapon_id==6: limbs[2].rotation.x=limbs[3].rotation.x
		else:
			limbs[3].rotation.x=-1.5*reach
			angle=(prep if wind>0 else follow-1.)*side*1.12
	else: sword.position.z=.06
	limbs[3].rotation.z=lerp_angle(limbs[3].rotation.z,angle,alpha)

func dress(gear):
	worn=gear
	for piece in accessories: piece.queue_free()
	accessories.clear()
	for k in gear:
		if k in [2,4,10,14,15,16]:
			var piece=load("res://assets/items/i%02d.glb"%k).instantiate()
			model.add_child(piece)
			accessories.append(piece)
			match k:
				2:
					piece.position.y=.6
					piece.scale=Vector3(.68,.81,.76)
				4:
					piece.position=Vector3(0,.39,-.35)
					piece.scale=Vector3(.67,.6,.87)
					piece.rotation.y=PI
				10:
					piece.position.y=1.48
					piece.scale*=.64
				14:
					piece.position.y=.72
					piece.scale*=.45
				15,16:
					piece.position=Vector3(.19,1.08,.17) if k==15 else Vector3(0,1.02,.224)
					piece.scale*=.13 if k==15 else .26
		if k in [11,12,13]:
			for side in 2:
				var item=load("res://assets/items/i%02d.glb"%k).instantiate()
				var limb=limbs[side+(2 if k==11 else 0)]
				limb.add_child(item)
				accessories.append(item)
				for part in item.get_children():
					if part is Node3D:
						if (side==0 and part.position.x>0) or (side==1 and part.position.x<0):
							part.visible=false
						else: part.position.x+=.24 if side==0 else -.24
				item.scale*=.63 if k!=13 else .61
				item.position.y={11:-.57,12:-.76,13:-.56}[k]
