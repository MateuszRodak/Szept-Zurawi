extends Node3D
var goal: Array
var phase := 0.0
var limbs := []
var model: Node3D
var sword
var trail
var drawn=0.
var beat=0.

func spawn(id: int, state: Array, local: bool):
	goal = state
	position = goal[0]
	model = load("res://assets/Courier.glb").instantiate()
	add_child(model)
	for part in ["LegL","LegR","ArmL","ArmR"]:
		var joint = model.find_child(part,true,false)
		assert(joint != null, part)
		limbs.append(joint)
	sword=load("res://assets/Dawn.glb").instantiate()
	limbs[3].add_child(sword)
	sword.position=Vector3(0,-.48,.06)
	sword.rotation.x=1.1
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
	if goal.size()<11: return
	sword.visible=goal[10]!=0
	var action=goal[5]
	drawn=move_toward(drawn,1. if sword.visible else 0.,delta*2)
	sword.rotation.x=lerpf(2.9,1.1,drawn)
	trail.emitting=sword.visible and action not in [0,3,4]
	beat=beat+delta if action else 0.
	var swing_t=sin(minf(PI,beat*(4 if action==2 else 9)))
	model.rotation.z=lerp_angle(model.rotation.z,1.52 if goal[8]>0 else (-.25 if goal[9]>0 else 0.),alpha)
	model.rotation.x=lerp_angle(model.rotation.x,beat*18 if action==3 else 0.,alpha)
	limbs[3].rotation.z=0.
	if goal[7]:
		limbs[3].rotation.x=-1.24
		limbs[3].rotation.z=-.66
	elif action and action!=3:
		limbs[3].rotation.x=-.8-swing_t*(1.9 if action==2 or goal[6]==2 else .65)
		limbs[3].rotation.z=(swing_t*1.8-.9)*(1 if goal[6]==1 else -1)
