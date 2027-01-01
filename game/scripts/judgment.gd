extends SkeletonModifier3D

var binding
var preview=false
var plume_model
var physical
var original_overlays={}
var overlay=ShaderMaterial.new()
var reach=0.
var ends=[]
const IMPACT=1.05
var wings=[]
var feathers
var fire=StandardMaterial3D.new()
var halo=Node3D.new()
var heart=Node3D.new()
var spine=Node3D.new()
var light=OmniLight3D.new()
var ring=MeshInstance3D.new()
var sparks
var dust
var sweep
var joints={}
var previous=0.
var age=0.
var renewal=false
var critical=0.
var serial=-1
var wave_age=1.
var running=0.
var sway=0.
var yaw=0.
var tension=0.
var release=0.
var pose_weight=0.
var ending=0.
var pulse=0.
var struck=false
var combat=0.
var flying=[]
var rng=RandomNumberGenerator.new()
var shed_time=0.

func is_finishing():
	return previous>0 or not flying.is_empty()

func mount(hero,anchor,definition,preview_only):
	preview=preview_only
	binding=definition
	plume_model=load(binding.item.model)
	feathers=plume_model.plumage()
	overlay.shader=load(binding.item.overlay)
	hero.rig.add_child(self)
	var rig=get_skeleton()
	for i in rig.get_bone_count():
		joints[rig.get_bone_name(i)]=[i,rig.get_bone_rest(i),rig.get_bone_global_rest(i).basis]
	fire.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fire.cull_mode=BaseMaterial3D.CULL_DISABLED
	fire.emission_enabled=true
	fire.emission=Color("ff4105")
	anchor.add_child(heart)
	heart.add_child(spine)
	for i in 7:
		var bead=SphereMesh.new()
		bead.radius=.022
		bead.height=.085
		var flame=piece(spine,bead,fire)
		flame.position=Vector3(.017*sin(i*2.),-.33+.063*i,-.069)
	for side in [-1,1]:
		var shoulder=Node3D.new()
		heart.add_child(shoulder)
		shoulder.position.x=side*.128
		shoulder.scale.x=side
		var point=SphereMesh.new()
		point.radius=.085
		point.height=.15
		piece(shoulder,point,fire)
		var parent=shoulder
		var segments=[]
		for i in plume_model.BONES.size():
			var joint=piece(parent,plume_model.sections[i],feathers)
			if i: joint.position=plume_model.BONES[i-1]
			segments.append(joint)
			parent=joint
		var tip=Node3D.new()
		parent.add_child(tip)
		tip.position=plume_model.BONES[2]+Vector3(.83,-.25,.1)
		var trail=particles(tip,23,.23,.05,.22,.025)
		wings.append([segments,tip,trail])
		ends.append(tip.position)
	hero.socket("Head",Vector3(0,2.025,-.015)).add_child(halo)
	for i in 9:
		var shard=piece(halo,plume_model.arc(.24,TAU/9.*(.74+.19*sin(i*3.6))),fire)
		shard.rotation.y=TAU*i/9.
		shard.rotation.x=.066*sin(i*8.)
	light.light_color=Color("ff481b")
	light.omni_range=3.4
	light.position.y=1.38
	hero.add_child(light)
	var torus=TorusMesh.new()
	torus.inner_radius=.977
	torus.outer_radius=1.
	torus.rings=60
	torus.ring_segments=5
	ring.mesh=torus
	ring.material_override=fire
	ring.position.y=.065
	ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hero.add_child(ring)
	sparks=particles(hero,58,1.1,.69,1.4,.016)
	sparks.position.y=.8
	sweep=particles(hero,106,.61,.45,4.6,.029)
	sweep.position.y=.89
	sweep.spread=95.
	sweep.gravity=Vector3.DOWN*4.
	sweep.one_shot=true
	sweep.explosiveness=.98
	dust=particles(hero,110,1.22,1.47,.72,.014)
	dust.position.y=1.38
	dust.gravity=Vector3.DOWN*1.1
	dust.one_shot=true
	dust.explosiveness=.62
	yaw=hero.rotation.y

# Keep the joints for animation and particle anchors, but only one set of
# surfaces. Never edit shared meshes or the physical item's own materials.
func bind_model(model):
	if physical==model and (model or original_overlays.is_empty()): return
	for part in original_overlays:
		if is_instance_valid(part): part.material_overlay=original_overlays[part]
	original_overlays.clear()
	physical=model
	for i in wings.size():
		var extensions=physical and physical.has_method("spread")
		var segments=wings[i][0]
		for j in segments.size():
			segments[j].mesh=plume_model.sections[j] if extensions else null
		var tip=wings[i][1]
		var anchor=segments.back() if extensions else heart
		if tip.get_parent()!=anchor: tip.reparent(anchor,false)
		tip.position=ends[i]
	if not physical: return
	var parts=physical.find_children("*","MeshInstance3D",true,false)
	if physical is MeshInstance3D: parts.append(physical)
	reach=.01
	var height=0.
	for part in parts:
		if not part.mesh: continue
		original_overlays[part]=part.material_overlay
		part.material_overlay=overlay
		var bounds=heart.global_transform.affine_inverse()*part.global_transform*part.get_aabb()
		reach=maxf(reach,maxf(absf(bounds.position.x),absf(bounds.end.x)))
		height=maxf(height,bounds.end.y)
	if physical.has_method("spread"):
		overlay.set_shader_parameter("span",1.82)
		return
	overlay.set_shader_parameter("span",reach)
	for i in wings.size():
		wings[i][1].position=Vector3((i*2-1)*reach,height*.6,0.)

func piece(parent,mesh,material):
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func particles(parent,count,life,radius,velocity,width):
	var fx=CPUParticles3D.new()
	fx.emitting=false
	fx.amount=count
	fx.lifetime=life
	fx.local_coords=false
	fx.gravity=Vector3.UP*.43
	fx.direction=Vector3.UP
	fx.spread=30.
	fx.initial_velocity_min=.3*velocity
	fx.initial_velocity_max=velocity
	fx.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
	fx.emission_sphere_radius=radius
	fx.mesh=CylinderMesh.new()
	fx.mesh.radial_segments=5
	fx.mesh.rings=1
	fx.mesh.top_radius=width*.1
	fx.mesh.bottom_radius=width
	fx.mesh.height=width*3.
	fx.mesh.material=fire
	fx.scale_amount_curve=Curve.new()
	fx.scale_amount_curve.add_point(Vector2(0.,1.))
	fx.scale_amount_curve.add_point(Vector2(1.,.02))
	fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(fx)
	return fx

# Detached feathers live in world space. Keep the same wings on refresh.
func scatter(hero,count,lift,reach):
	for i in count:
		var plume=piece(hero,plume_model.fragment,feathers)
		plume.top_level=true
		var point=heart.global_position.lerp(wings[rng.randi_range(0,1)][1].global_position,rng.randf()*reach)
		point+=Vector3(rng.randf_range(-.4,.4),rng.randf_range(-.28,.25),rng.randf_range(-.22,.22))
		plume.global_position=point
		plume.rotation=Vector3(rng.randf()*TAU,rng.randf()*TAU,rng.randf()*TAU)
		var velocity=Vector3(rng.randf_range(-.94,.94),lift+rng.randf_range(-.35,.4),rng.randf_range(-.95,.95))
		flying.append([plume,velocity,rng.randf_range(.85,1.55),rng.randf_range(3.,7.)])

func drift(dt):
	for i in range(flying.size()-1,-1,-1):
		var f=flying[i]
		f[2]-=dt
		if f[2]<=0:
			f[0].queue_free()
			flying.remove_at(i)
			continue
		f[1].y=maxf(-1.25,f[1].y-dt*1.7)
		var swirl=f[2]*f[3]
		f[0].position+=dt*(f[1]+Vector3(cos(swirl),.1*sin(swirl),sin(swirl))*.57)
		f[0].rotate_z(dt*f[3])
		f[0].rotate_y(dt*1.8)
		f[0].scale=Vector3.ONE*smoothstep(0.,.55,f[2])

func update(hero,dt,left,hit_serial,speed,attack,windup,follow,free_pose,in_combat):
	drift(dt)
	if left<=0 or not physical:
		if previous>0 and not preview:
			scatter(hero,42,.53,1.)
			dust.restart()
			dust.emitting=true
		previous=0.
		heart.hide()
		halo.hide()
		ring.hide()
		for wing in wings: wing[2].emitting=false
		sparks.emitting=false
		light.light_energy=0.
		active=false
		return
	if not previous or left>previous+.5:
		renewal=previous>0.
		age=binding.source.duration-left
		if preview: age=maxf(age,2.)
		wave_age=1.
		if renewal:
			scatter(hero,8,1.8,.92)
			wave_age=0.
		elif age<.4: scatter(hero,7,1.55,0.)
		serial=hit_serial
	previous=left
	var before=age
	age+=dt
	ending=1.-smoothstep(0.,3.,left)
	var impact=.18 if renewal else IMPACT
	var flash=smoothstep(impact-.16,impact,age)*(1.-smoothstep(impact,impact+.46,age))
	if before<impact and age>=impact:
		wave_age=0.
		sweep.restart()
		sweep.emitting=true
		if not renewal: scatter(hero,17,1.9,.86)
	if hit_serial!=serial:
		critical=.31
		serial=hit_serial
	if attack and not struck and windup<=0: wave_age=0.
	struck=attack and windup<=0.
	critical=maxf(0.,critical-dt)
	wave_age+=dt
	pulse=sin(4.4*age)
	tension=0. if renewal else smoothstep(0.,.48,age)*(1.-smoothstep(.59,.96,age))
	var charge=(.81+.14*pulse)*(1.-ending*.55)+ending*.29*sin(16.*age)+flash*1.45
	combat=move_toward(combat,1. if in_combat else 0.,dt*5.)
	feathers.set_shader_parameter("fighting",combat)
	if physical: overlay.set_shader_parameter("socket_inverse",heart.global_transform.affine_inverse())
	for surface in [feathers,overlay] if physical else [feathers]:
		surface.set_shader_parameter("charge",charge)
		surface.set_shader_parameter("critical",critical*4.)
		surface.set_shader_parameter("clock",age)
		surface.set_shader_parameter("wave",wave_age*3.8-.13)
	feathers.set_shader_parameter("fan",flash+.5*float(attack)*follow)
	fire.albedo_color=Color(1.,.35+flash*.57,.075)
	fire.emission_energy_multiplier=.45+charge+flash*1.6
	heart.show()
	spine.visible=not renewal and age<1.17
	if spine.visible:
		for i in spine.get_child_count():
			spine.get_child(i).scale=Vector3.ONE*(.45+1.08*absf(sin(age*7.-i*.42)))
	sparks.emitting=true
	light.light_energy=charge*.65+flash*(3. if renewal else 8.)+tension*2.7
	ring.visible=not renewal and age>=IMPACT and age<IMPACT+.53
	if ring.visible:
		var t=(age-IMPACT)/.53
		ring.scale=Vector3.ONE*(.36+2.35*(1.-pow(1.-t,2)))
		ring.transparency=t
	halo.visible=renewal or age>.62
	# The arc stays above the crown, even on a deep torso swing.
	halo.basis=Basis(Vector3.RIGHT,-.21)*Basis(Vector3.UP,age*.68)
	var formed=1. if renewal else smoothstep(.62,1.,age)
	halo.scale=Vector3.ONE*maxf(.001,formed*(1.+.26*flash))
	for shard in halo.get_children():
		var a=shard.get_index()*2.38
		shard.position=Vector3(cos(a),sin(a*1.66),sin(a))*ending*.3
		shard.position.y+=.016*sin(age*2.7+a)
		shard.scale=Vector3.ONE*(1.-.86*ending)
	var blend=1.-exp(-dt*8.)
	running=lerpf(running,clampf(speed/4.,0.,1.),blend)
	sway=lerpf(sway,clampf(angle_difference(yaw,hero.rotation.y)/maxf(dt,.001),-3.,3.),blend)
	yaw=hero.rotation.y
	var hit=0. if not attack else (-.29*(1.-windup) if windup>0 else .44*follow)
	var beat=flash-.75*sin(PI*smoothstep(impact,impact+.46,age))
	beat+=sin(TAU*(1.-smoothstep(0.,1.05,left)))*.68
	for i in wings.size():
		var arm=wings[i][0]
		var side=i*2-1
		var spread=1. if renewal else smoothstep(.56,.99,age)
		var beat_shift=.12*sin(2.16*age)+.11
		var fold=running*(1.-flash)
		var flare=.15*flash if renewal else 0.
		arm[0].rotation=Vector3(-.25*fold,.2+.65*fold-.45*beat-hit,.05+beat_shift+.18*beat+flare-.95*(1.-spread))
		arm[1].rotation=Vector3(.08,-.14+.27*fold,.06*sin(age*2.16-.5)+.78*(1.-spread)-.11*fold)
		arm[2].rotation=Vector3(.12*fold,.17*fold+side*sway*.09-.2*hit,-.12+.14*sin(2.16*age-.95)-1.44*(1.-spread)+.24*beat)
		for j in arm.size():
			var opened=1. if renewal else smoothstep(.38+j*.115,.71+j*.115,age)
			arm[j].scale=Vector3.ONE*maxf(.001,opened)
		if physical and physical.has_method("spread"):
			physical.spread(i,arm,spread*smoothstep(0.,.54,left))
		wings[i][2].emitting=running>.55 and spread>.64
	shed_time-=dt
	if not preview and shed_time<=0 and age>impact:
		scatter(hero,1 if ending<.1 else 3,-.08,1.)
		shed_time=.26 if ending>.1 else (.58 if running>.5 else 2.45)
	release=smoothstep(.62,1.,age)
	pose_weight=0. if renewal or not free_pose else smoothstep(0.,.22,age)*(1.-smoothstep(1.25,1.76,age))
	active=pose_weight>0.

func pose(rig,key,x,y,z):
	var j=joints[key]
	var target=j[1].basis*j[2].inverse()*Basis.from_euler(Vector3(x,y,z))*j[2]
	rig.set_bone_pose_rotation(j[0],rig.get_bone_pose_rotation(j[0]).slerp(target.get_rotation_quaternion(),pose_weight))

func _process_modification():
	if pose_weight<=0.: return
	var rig=get_skeleton()
	var hips=joints.Hips
	var root=hips[1].origin+Vector3(0,.22*release-.18*tension,.055*tension)
	rig.set_bone_pose_position(hips[0],rig.get_bone_pose_position(hips[0]).lerp(root,pose_weight))
	pose(rig,"Spine",.34*tension-.14*release,0.,0.)
	pose(rig,"Chest",.27*tension-.25*release,0.,0.)
	pose(rig,"Head",.48*tension-.51*release,0.,0.)
	for side in ["L","R"]:
		var x=1. if side=="L" else -1.
		pose(rig,"Thigh"+side,-.66*tension-.13*release,0.,x*.18)
		pose(rig,"Shin"+side,1.3*tension+.29*release,0.,0.)
		pose(rig,"Foot"+side,-.64*tension+.31*release,0.,-x*.14)
		pose(rig,"Arm"+side,-.24*tension,.2*x,x*(.19+1.46*release))
		pose(rig,"Elbow"+side,-1.7*tension-.16*release,.66*x*tension,0.)
		pose(rig,"Hand"+side,-.13,0.,-.15*x)
		for digit in 5: pose(rig,"Digit"+str(digit)+side,0.,0.,-x*(1.36*tension+.35*release))
