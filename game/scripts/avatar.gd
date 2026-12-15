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
	model = load("res://assets/Reed.glb").instantiate()
	add_child(model)
	rig=model.find_children("*","Skeleton3D",true,false)[0]
	setup_tree()
	for key in ["ThighL","ThighR","ElbowL","ElbowR"]:
		limbs.append(socket(key,Vector3.ZERO))
	sword=Node3D.new()
	var grip=BoneAttachment3D.new()
	rig.add_child(grip)
	grip.bone_name="Grip"
	grip.add_child(sword)
	sword.position.y=.06
	shield=Node3D.new()
	var disc=load("res://assets/items/i09.glb").instantiate()
	shield.add_child(disc)
	var strap=socket("HandL",Vector3(.29,.80,.10))
	strap.add_child(shield)
	disc.position.y=-.54
	shield.scale*=.68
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

var rig: Skeleton3D
var tree=AnimationTree.new()
var clip=""
var elapsed=0.
var previous_air=false
var landing=0.
var costume=-1
var gesture=""
var gesture_time=0.

func socket(key,origin):
	var joint=BoneAttachment3D.new()
	rig.add_child(joint)
	joint.bone_name=key
	var point=Node3D.new()
	joint.add_child(point)
	point.transform=rig.get_bone_global_rest(rig.find_bone(key)).affine_inverse()*Transform3D(Basis.IDENTITY,origin)
	return point

func setup_tree():
	var player=model.find_children("*","AnimationPlayer",true,false)[0]
	var graph=AnimationNodeBlendTree.new()
	var transition=AnimationNodeTransition.new()
	transition.xfade_time=.105
	graph.add_node("Pose",transition)
	var index=0
	for key in player.get_animation_list():
		if key=="RESET": continue
		var anim=AnimationNodeAnimation.new()
		anim.animation=key
		graph.add_node(key,anim)
		graph.add_node("Time"+key,AnimationNodeTimeSeek.new())
		graph.connect_node("Time"+key,0,key)
		transition.add_input(key)
		graph.connect_node("Pose",index,"Time"+key)
		index+=1
	graph.connect_node("output",0,"Pose")
	tree.tree_root=graph
	model.add_child(tree)
	tree.anim_player=tree.get_path_to(player)
	tree.active=true

func animate(key,at=-1.,rate=1.):
	if clip!=key:
		clip=key
		elapsed=0.
		tree.set("parameters/Pose/transition_request",key)
	if at<0: at=fmod(elapsed*rate,1.)
	tree.set("parameters/Time"+key+"/seek_request",clampf(at,0,.999))

const PALETTE=[
	["c68261","ecbb93","865043","633932"],
	["402438","a94724","e0b461","222031"],
	["47a594","547fbd","965e25","779944"],
	["157375","892f46","354688","46603d"]]
func customize(value):
	costume=value
	model.scale=Vector3([1.,.91,1.1][((value>>8)&3)%3],1.,1.)
	for mesh in model.find_children("*","MeshInstance3D",true,false):
		for j in mesh.get_blend_shape_count():
			var shift=10 if mesh.mesh.get_blend_shape_name(j)=="Jaw" else 12
			mesh.set_blend_shape_value(j,float((value>>shift)&1))
		for i in mesh.mesh.get_surface_count():
			var mat=mesh.mesh.surface_get_material(i)
			if not mat: continue
			var j=["Skin","Hair","Iris","Tunic"].find(mat.resource_name)
			if j>=0:
				var copy=mat.duplicate()
				copy.albedo_color=Color(PALETTE[j][(value>>(2*j))&3])
				if j==1 and goal.size()>14 and 10 in goal[14]:
					copy.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
					copy.albedo_color.a=0.
				mesh.set_surface_override_material(i,copy)

func _process(delta):
	if goal.size()<15: return
	if goal.size()>15 and (costume!=goal[15] or (10 in worn)!=(10 in goal[14])): customize(goal[15])
	var alpha=1-exp(-16*delta)
	var travel=(goal[0]-position).rotated(Vector3.UP,-goal[1])
	var turn=absf(angle_difference(rotation.y,goal[1]))
	position=position.lerp(goal[0],alpha)
	rotation.y=lerp_angle(rotation.y,goal[1],alpha)
	elapsed+=delta
	gesture_time-=delta
	landing-=delta
	if previous_air and not goal[3]: landing=.23
	previous_air=goal[3]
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
	shield.rotation.x=lerp_angle(shield.rotation.x,-1.69 if goal[7] else -.35,alpha)
	shield.rotation.y=lerp_angle(shield.rotation.y,.16 if goal[7] else 1.15,alpha)
	var wind=goal[13]
	var spec=preload("res://scripts/catalog.gd").WEAPONS.get(weapon_id,[0,0,.8,.25])
	var recovery=1.08-.61 if action==2 else spec[2]-.1-spec[3]
	var prep=clampf(wind/(.61 if action==2 else spec[3]),0,1)
	var follow=clampf(goal[11]/recovery,0,1)
	var strike=action in [1,2]
	trail.emitting=sword.visible and strike and ((wind>0 and wind<.1) or (wind<=0 and follow>.72))
	var speed=goal[2]
	if goal[8]>0: animate("Death",elapsed/.73)
	elif action==3: animate("Dodge",1.-goal[11]/.44)
	elif strike:
		var key={6:"Great",7:"Thrust",8:"Cleave"}.get(weapon_id,["Cleave","Slash","Reverse"][goal[6]%3])
		if action==2 and weapon_id!=6: key="Heavy"
		animate(key,.5*(1.-prep) if wind>0 else 1.-.5*follow)
	elif goal[9]>0: animate("Hurt",elapsed/.23)
	elif goal[7] and shield.visible: animate("Guard",.5)
	elif goal[3]: animate("Jump" if travel.y>0 else "Fall",.5)
	elif landing>0: animate("Land",1.-landing/.23)
	elif speed>.2:
		var key="Sprint" if speed>5 else ("Run" if speed>3 else "Walk")
		if abs(travel.x)>abs(travel.z): key="Left" if travel.x>0 else "Right"
		elif travel.z<0: key="Back"
		animate(key,-1.,clampf(speed/2.95,.7,2.1))
	elif gesture_time>0: animate(gesture,1.-gesture_time/.8)
	elif drawn<1.: animate("Draw" if weapon_id else "Sheathe",drawn)
	elif turn>.22: animate("Turn",-1.,1.4)
	else: animate("Idle",-1.,.38)

func dress(gear):
	worn=gear
	for piece in accessories: piece.queue_free()
	accessories.clear()
	for k in gear:
		if k in [2,4,10,14,15,16]:
			var piece=load("res://assets/items/i%02d.glb"%k).instantiate()
			socket({10:"Head",14:"Hips"}.get(k,"Chest"),Vector3.ZERO).add_child(piece)
			accessories.append(piece.get_parent().get_parent())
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
				var limb=socket({11:"Elbow",12:"Foot",13:"Thigh"}[k]+("L" if side==0 else "R"),Vector3((.29 if k==11 else .11)*(1 if side==0 else -1),1.4 if k==11 else .91,0))
				limb.add_child(item)
				accessories.append(limb.get_parent())
				for part in item.get_children():
					if part is Node3D:
						if (side==0 and part.position.x>0) or (side==1 and part.position.x<0):
							part.visible=false
						else: part.position.x+=.24 if side==0 else -.24
				item.scale*=.63 if k!=13 else .61
				item.position.y={11:-.57,12:-.76,13:-.56}[k]
