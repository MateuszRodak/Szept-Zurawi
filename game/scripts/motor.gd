extends CharacterBody3D

var command := Vector2.ZERO
var sprint := false
var movement_scale:=1.0
var jump := false
var last_input := 0
var heading := PI
var collider: CollisionShape3D
var speed := 0.0

func _ready():
	collider=CollisionShape3D.new()
	collider.shape = CapsuleShape3D.new()
	collider.shape.radius = .34
	collider.shape.height = 1.86
	collider.position.y = .93
	add_child(collider)

var facing=PI
var override_move=null
var stance=false

func advance(delta: float):
	if Time.get_ticks_msec()-last_input > 350:
		command = Vector2.ZERO
		jump = false
	var move := command.limit_length() * (7 if sprint else 4) * movement_scale
	if override_move!=null: move=override_move
	velocity.x = move.x
	velocity.z = move.y
	if is_on_floor() and jump:
		velocity.y = 7
	jump = false
	velocity.y -= 19*delta
	move_and_slide()
	speed = Vector2(velocity.x,velocity.z).length()
	if move.length()>.01:
		heading = atan2(move.x,move.y)
	if stance: heading=facing

func state():
	return [position,heading,speed,not is_on_floor()]
