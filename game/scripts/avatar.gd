extends Node3D
var goal: Array
var phase := 0.0
var limbs := []
var model: Node3D

func spawn(id: int, state: Array, local: bool):
	goal = state
	position = goal[0]
	model = load("res://assets/Courier.glb").instantiate()
	add_child(model)
	for part in ["LegL","LegR","ArmL","ArmR"]:
		var joint = model.find_child(part,true,false)
		assert(joint != null, part)
		limbs.append(joint)
	if not local:
		var tag := Label3D.new()
		tag.text = "Kurier %04d" % (id%10000)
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
