extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var actor=preload("res://scripts/avatar.gd").new()
	root.add_child(actor)
	actor.spawn(1,[Vector3.ZERO,0.,4.,false,"Test",0,0,false,0.,0.,1,0.,0,0.,PackedByteArray([1]),0],true)
	var leg=actor.rig.find_bone("ThighR")
	var lo=4.
	var hi=-1.
	for i in 50:
		await physics_frame
		var amount=actor.rig.get_bone_pose_rotation(leg).angle_to(actor.rig.get_bone_rest(leg).basis.get_rotation_quaternion())
		lo=minf(lo,amount)
		hi=maxf(hi,amount)
	print("Run ",lo," ",hi)
	assert(hi-lo>.2)
	actor.goal[5]=1
	actor.goal[6]=1
	actor.goal[13]=.15
	actor.goal[11]=.6
	await create_timer(.2).timeout
	var before=actor.sword.global_position
	actor.goal[13]=0.
	await create_timer(.1).timeout
	var after=actor.sword.global_position
	print("Strike ",before," -> ",after)
	assert(before.distance_to(after)>.1)
	quit()
