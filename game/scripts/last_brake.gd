extends SkeletonModifier3D

# Signed server clock. Negative while bracing, positive after release.
const MOVE=preload("res://scripts/player_skills.gd").BRAKE
var clock=0.
var previous=0.
var pulse=0.
var force=0.
var burst=0.
var idle=false
var joints={}
var light=OmniLight3D.new()
var ring=MeshInstance3D.new()
var sparks=CPUParticles3D.new()
var blast=CPUParticles3D.new()
var flames=[]
var embers=[]
var ribbons
var heat=StandardMaterial3D.new()

func kindle(hero):
	hero.rig.add_child(self)
	var rig=get_skeleton()
	for i in rig.get_bone_count():
		joints[rig.get_bone_name(i)]=[i,rig.get_bone_rest(i),rig.get_bone_global_rest(i).basis]
	heat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	heat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	heat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	heat.emission_enabled=true
	heat.emission=Color("f73405")
	ring.mesh=TorusMesh.new()
	ring.mesh.inner_radius=.93
	ring.mesh.outer_radius=1.
	ring.mesh.rings=48
	ring.mesh.ring_segments=6
	ring.material_override=heat
	ring.position.y=.075
	ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hero.add_child(ring)
	light.position.y=1.1
	light.light_color=Color("ff5519")
	light.omni_range=2.7
	hero.add_child(light)
	particles(hero,sparks,48,.85,.66,1.8,.019)
	particles(hero,blast,86,.49,.24,5.2,.032)
	blast.one_shot=true
	blast.explosiveness=.98
	blast.spread=82
	blast.position.y=.54
	blast.gravity=Vector3.DOWN*7.
	for side in ["L","R"]:
		var x=.295 if side=="L" else -.295
		for point in [["Elbow",.985,.006],["Hand",.815,.046]]:
			var anchor=hero.socket(point[0]+side,Vector3(x,point[1],point[2]))
			var ember=MeshInstance3D.new()
			ember.mesh=SphereMesh.new()
			ember.mesh.radius=.093
			ember.mesh.height=.21
			ember.material_override=heat
			ember.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			anchor.add_child(ember)
			embers.append(ember)
			var fire=CPUParticles3D.new()
			particles(anchor,fire,20,.32,.07,1.3,.063)
			flames.append(fire)
	var mantle=CPUParticles3D.new()
	particles(hero,mantle,30,.57,.45,1.9,.055)
	mantle.position.y=.22
	flames.append(mantle)
	ribbons=CPUParticles3D.new()
	particles(hero.sword,ribbons,42,.22,.038,.45,.075)

func particles(parent,node,count,life,radius,velocity,width):
	node.emitting=false
	node.local_coords=false
	node.amount=count
	node.lifetime=life
	node.direction=Vector3.UP
	node.spread=23.
	node.gravity=Vector3.UP*.65
	node.initial_velocity_min=velocity*.5
	node.initial_velocity_max=velocity
	node.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
	node.emission_sphere_radius=radius
	node.scale_amount_min=.5
	node.scale_amount_max=1.2
	node.mesh=CylinderMesh.new()
	node.mesh.radial_segments=6
	node.mesh.rings=1
	node.mesh.bottom_radius=width
	node.mesh.top_radius=width*.06
	node.mesh.height=width*4.4
	node.scale_amount_curve=Curve.new()
	node.scale_amount_curve.add_point(Vector2(0.,.6))
	node.scale_amount_curve.add_point(Vector2(.22,1.))
	node.scale_amount_curve.add_point(Vector2(1.,.04))
	node.color_ramp=Gradient.new()
	node.color_ramp.offsets=PackedFloat32Array([0.,.26,.66,1.])
	node.color_ramp.colors=PackedColorArray([Color("fff898"),Color("ff8c1a"),Color("e32d06af"),Color("aa110000")])
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo=true
	node.mesh.material=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)

func update(remaining,delta,hero,standing):
	# Interpolate between network samples. Joining a fight never replays the burst.
	if remaining!=previous: clock=remaining
	elif clock<0: clock=minf(-.001,clock+delta)
	else: clock=maxf(0.,clock-delta)
	if previous<0 and remaining>0:
		blast.restart()
		blast.emitting=true
		burst=.46
	previous=remaining
	idle=standing
	burst=maxf(0.,burst-delta)
	var flash=burst/.46
	var tension=clampf(1.+clock/MOVE.time,0.,1.)
	force=tension if clock<0 else smoothstep(0.,1.,clock)
	pulse=sin(11.*clock)
	var intensity=force*(.88+.12*pulse)
	heat.albedo_color=Color(1.,.34,.04,.48*intensity)
	heat.emission_energy_multiplier=1.+flash*2.
	ring.visible=clock<0 or burst>0.
	ring.scale=Vector3.ONE*(.36+.32*tension if clock<0 else .74+1.55*(1.-flash))
	ring.transparency=0. if clock<0 else 1.-flash
	light.light_energy=intensity*(1.4+flash*6.)
	sparks.gravity=Vector3.DOWN*5. if clock>=0 and clock<.85 else Vector3.UP*.65
	sparks.emitting=force>.08
	for ember in embers: ember.visible=force>0.
	for flame in flames:
		flame.emitting=force>.15
		flame.color.a=intensity
	ribbons.position=hero.trail.position
	ribbons.emitting=hero.trail.emitting and clock>0
	active=clock!=0

# Rotate about character axes, converted to each joint's local rest frame.
func pose(key,x,y,z,weight):
	var joint=joints[key]
	var target=joint[1].basis*joint[2].inverse()*Basis.from_euler(Vector3(x,y,z))*joint[2]
	var rig=get_skeleton()
	rig.set_bone_pose_rotation(joint[0],rig.get_bone_pose_rotation(joint[0]).slerp(target.get_rotation_quaternion(),weight))

func _process_modification():
	if clock>=0 and not idle: return
	var t=1.+clock/MOVE.time
	var open=smoothstep(.78,.97,t) if clock<0 else 1.
	var crouch=1.-open
	var weight=smoothstep(0.,.23,t) if clock<0 else 1.-smoothstep(.18,.5,MOVE.duration-clock)
	if clock>0 and weight<=0:
		pose("Chest",.23+.03*pulse,0.,0.,force)
		pose("Head",-.13,0.,0.,force)
		return
	var bend=(.24+.48*force)*crouch
	var hips=joints.Hips
	var rig=get_skeleton()
	var low=hips[1].origin-Vector3(0,.8*(1.-cos(bend))+.024,.07*crouch)
	rig.set_bone_pose_position(hips[0],rig.get_bone_pose_position(hips[0]).lerp(low,weight))
	pose("Spine",.34*crouch-.14*open,0.,0.,weight)
	pose("Chest",.32*crouch-.22*open,0.,0.,weight)
	pose("Head",.48*crouch-.55*open,0.,0.,weight)
	for side in ["L","R"]:
		var sign_x=1. if side=="L" else -1.
		pose("Thigh"+side,-bend,0.,sign_x*.22,weight)
		pose("Shin"+side,2.*bend,0.,-sign_x*.07,weight)
		pose("Foot"+side,-bend,0.,-sign_x*.15,weight)
		pose("Arm"+side,-.17*crouch,.18*sign_x,sign_x*(.22+1.26*open),weight)
		pose("Elbow"+side,-1.7*crouch-.38*open,.65*sign_x*crouch,0.,weight)
		pose("Hand"+side,-.16,0.,-.19*sign_x,weight)
		for index in 5: pose("Digit"+str(index)+side,0.,0.,-sign_x*1.35,weight)
