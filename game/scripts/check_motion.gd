extends SceneTree
var body = preload("res://scripts/motor.gd").new()
var tick := 0
var peak := 0.0
func _initialize():
	var terrain = preload("res://scripts/terrain.gd").new()
	root.add_child(terrain)
	terrain.build(false)
	root.add_child(body)
	body.position.y = .2

func _physics_process(delta):
	tick += 1
	if tick<3:
		return false
	body.last_input = Time.get_ticks_msec()
	body.command = Vector2.RIGHT*3
	body.sprint = tick>60
	body.jump = tick==30
	body.advance(delta)
	peak = maxf(peak,body.position.y)
	if tick==60 and abs(body.position.x-3.87)>.15:
		quit(1)
	if tick==160:
		print("motion ",body.position," peak ",peak)
		quit(0 if peak>1 and body.is_on_floor() and abs(body.position.x-6.36)<.08 else 1)
	return false
