extends Node3D
var goal: Array
var phase := 0.0
var limbs := []
var model: Node3D
var sword
const Gear=preload("res://scripts/catalog.gd")
var weapon_id=-1
var held
var shield
var trail
var drawn=0.
var worn=PackedByteArray()
var amulet: Node3D
var pouch: Node3D

func spawn(id: int, state: Array, local: bool):
	goal = state
	position = goal[0]
	rotation.y = goal[1]
	model = load("res://assets/Reed.glb").instantiate()
	add_child(model)
	rig=model.find_children("*","Skeleton3D",true,false)[0]
	setup_tree()
	if state.size()>14: dress(state[14])
	for key in ["ThighL","ThighR","ElbowL","ElbowR"]:
		limbs.append(socket(key,Vector3.ZERO))
	sword=Node3D.new()
	var grip=BoneAttachment3D.new()
	rig.add_child(grip)
	grip.bone_name="Grip"
	grip.add_child(sword)
	grip.add_child(tool_mount)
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
	if weapon_id==Gear.LONG_AXE and sword.visible:
		if key in ["Draw","Greet"]: key="Idle"
		if key in ["Idle","Run","Sprint","Walk","Left","Right","Turn","Back","Dodge","Jump","Fall","Land","Hurt"]: key="Axe"+key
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

var aura_ring: MeshInstance3D
func show_support(remaining):
	if not remaining:
		if aura_ring: aura_ring.hide()
		return
	if not aura_ring:
		aura_ring=MeshInstance3D.new()
		aura_ring.mesh=TorusMesh.new()
		aura_ring.mesh.inner_radius=.52
		aura_ring.mesh.outer_radius=.56
		aura_ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		aura_ring.material_override=mat
		add_child(aura_ring)
	aura_ring.show()
	var t=absf(remaining)
	var bloom=clampf((t-5.3)/.7,0.,1.)
	aura_ring.position.y=.12+1.35*(bloom if remaining<0 else sin(PI*bloom))
	aura_ring.scale=Vector3.ONE*(1.-.45*bloom+.055*sin(6*t))
	var tint=Color("89caff") if remaining<0 else Color("65ffbd")
	tint.a=minf(1.,t)*(.35+.6*bloom)
	aura_ring.material_override.albedo_color=tint

var brake
var judgment
var flare: OmniLight3D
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
			held=load(Gear.file(weapon_id,"glb")).instantiate()
			sword.add_child(held)
			trail.position.y={Gear.LONG_AXE:1.07,6:1.26,7:.43,8:.77}.get(weapon_id,.85)
		drawn=0.
	var healing=goal.size()>16 and goal[16]>0
	var working=goal.size()>17 and not goal[17].is_empty()
	tool_mount.visible=working
	if float_mesh: float_mesh.visible=working and goal[17][0]==4
	if line_mesh: line_mesh.visible=working and goal[17][0]==4
	if catch_model: catch_model.visible=false
	sword.visible=not working and not healing and weapon_id!=0
	shield.visible=goal[12]==9 and not healing and not working
	var action=goal[5]
	var aura=goal[18] if goal.size()>18 else 0.
	show_support(aura)
	var remaining=goal[19] if goal.size()>19 else 0.
	var charging=remaining<0.
	if remaining and not brake:
		brake=preload("res://scripts/last_brake.gd").new()
		brake.kindle(self)
	if charging:
		sword.hide()
		shield.hide()
	if action==4 and not charging and not flare:
		flare=OmniLight3D.new()
		flare.light_color=Color("ffac4a")
		flare.omni_range=2.3
		flare.position=Vector3(0,1.3,.55)
		add_child(flare)
	if flare: flare.light_energy=2.6*sin(PI*clampf(goal[11]/Gear.Skills.FERVOR.time,0.,1.)) if action==4 and not charging else 0.
	drawn=move_toward(drawn,1.,delta*2)
	shield.rotation.x=lerp_angle(shield.rotation.x,-1.69 if goal[7] else -.35,alpha)
	shield.rotation.y=lerp_angle(shield.rotation.y,.16 if goal[7] else 1.15,alpha)
	var wind=goal[13]
	var spec=preload("res://scripts/catalog.gd").WEAPONS.get(weapon_id,[0,0,.8,.25])
	# Use the server's timing for this particular swing, including equipment.
	var cadence=goal[23] if goal.size()>23 and goal[23]>0 else spec[2]
	var start_wind=goal[22] if goal.size()>22 and goal[22]>0 else spec[3]
	var recovery=maxf(.001,(Gear.heavy_lock(weapon_id) if action==2 else cadence-.1)-start_wind)
	var prep=clampf(wind/start_wind,0.,1.)
	var follow=clampf(goal[11]/recovery,0,1)
	var strike=action in [1,2]
	trail.emitting=sword.visible and strike and ((wind>0 and wind<.1) or (wind<=0 and follow>.72))
	var speed=goal[2]
	if brake and (remaining or brake.previous or brake.burst):
		brake.update(remaining,delta,self,action==0 and not working and not healing and not goal[7] and goal[9]<=0 and speed<.2 and not goal[3])

	if goal.size()>24 and goal[20]>0 and not judgment:
		judgment=preload("res://scripts/judgment.gd").new()
		judgment.mount(self)
	if judgment and goal.size()>24 and (goal[20]>0 or judgment.previous or judgment.flying):
		var standing=action==0 and not working and not healing and not goal[7] and goal[9]<=0 and speed<.2 and not goal[3]
		judgment.update(self,delta,goal[20],goal[21],speed,strike,prep,follow,standing,goal[24])
	if goal[8]>0: animate("Death",elapsed/.73)
	elif charging: animate("Idle",.5)
	elif action==4:
		var pulse=sin(PI*clampf(1.-goal[11]/Gear.Skills.FERVOR.time,0.,1.))
		if weapon_id==Gear.LONG_AXE: animate("AxeSmash",.36*pulse)
		else: animate("Draw",.97-.55*pulse)
	elif action==3: animate("Dodge",1.-goal[11]/.44)
	elif strike:
		var key={6:"Great",7:"Thrust",8:"Cleave"}.get(weapon_id,["Cleave","Slash","Reverse"][goal[6]%3])
		if weapon_id==Gear.LONG_AXE: key="AxeSmash" if action==2 else "AxeStrike"
		elif action==2 and weapon_id!=6: key="Heavy"
		animate(key,.5*(1.-prep) if wind>0 else 1.-.5*follow)
	elif goal[9]>0: animate("Hurt",elapsed/.23)
	elif goal[7] and shield.visible: animate("Guard",.5)
	elif working: work_pose(goal[17],delta)
	elif healing: animate("Bandage",1.-goal[16]/Gear.CASTS.bandage.time)
	elif goal[3]: animate("Jump" if travel.y>0 else "Fall",.5)
	elif landing>0: animate("Land",1.-landing/.23)
	elif absf(aura)>5.4 and speed<.2:
		var pulse=sin(PI*(6.-absf(aura))/.6)
		if weapon_id==Gear.LONG_AXE: animate("AxeSmash",(.32 if aura<0 else .19)*pulse)
		else: animate("Guard" if aura<0 else "Draw",.5*pulse if aura<0 else 1.-.6*pulse)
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
	if 78 in gear and not pouch:
		pouch=load(Gear.file(78,"glb")).instantiate()
		socket("Hips",Vector3(.158,.948,.166)).add_child(pouch)
		pouch.scale=Vector3.ONE*.32
		pouch.rotation.y=.4
	if pouch: pouch.visible=78 in gear
	if 39 in gear and not amulet:
		amulet=load("res://assets/items/i39.glb").instantiate()
		socket("Chest",Vector3(0,1.193,.175)).add_child(amulet)
		amulet.scale=Vector3.ONE*.18
	if amulet: amulet.visible=39 in gear
	for part in model.find_children("Wear*","MeshInstance3D",true,false):
		var code=int(str(part.name).substr(4))
		var variant={}
		for item in gear:
			if item in Gear.ALTERNATE_WEAR and Gear.ALTERNATE_WEAR[item].shell==code:
				variant=Gear.ALTERNATE_WEAR[item]
				break
		part.visible=(code in gear or not variant.is_empty()) if code else 4 not in gear
		if not variant and not part.has_meta("travel"): continue
		part.set_meta("travel",not variant.is_empty())
		for i in part.mesh.get_surface_count():
			var tint=null
			if variant:
				tint=StandardMaterial3D.new()
				tint.albedo_color=Color(variant.colors[i%variant.colors.size()])
				tint.roughness=.88
			part.set_surface_override_material(i,tint)

var tool_mount=Node3D.new()
var work_tool=-1
var catch_model: Node3D
var float_mesh: MeshInstance3D
var line_mesh: MeshInstance3D

signal mining_hit(point)
var mine_serial=-1
var mine_progress=0.
var last_impact=0

func work_pose(data,delta):
	var job=data[0]
	var tool=data[1]
	var t=clampf(data[2],0.,.9999)
	if work_tool!=tool:
		for old in tool_mount.get_children(): old.queue_free()
		work_tool=tool
		if tool:
			var prop=load("res://assets/items/i%02d.glb"%tool).instantiate()
			tool_mount.add_child(prop)
	if job==0:
		# Interpolate between network samples, without advancing past a missing snapshot.
		if mine_serial!=data[4]:
			mine_serial=data[4]
			mine_progress=t
			last_impact=0
		mine_progress=clampf(mine_progress+delta/data[6],t,minf(.9999,t+.06/data[6]))
		var phase=mine_progress*3.
		animate("Mine",fmod(phase,1.))
		# Frame 16 of the 24-frame cycle in living.py.
		var impact=floori(phase+1.-15./24.)
		if impact>last_impact:
			last_impact=impact
			mining_hit.emit(data[3])
		return
	if job!=4:
		animate(["Mine","Chop","Pick","Skin","","Work"][job],fmod(t*(2 if job==2 else 3),1.))
		return
	if t<.24: animate("CastLine",t/.24)
	elif t<.77: animate("TendLine",(t-.24)/.53)
	else: animate("Reel",(t-.77)/.23)
	if not float_mesh:
		float_mesh=MeshInstance3D.new()
		float_mesh.mesh=SphereMesh.new()
		float_mesh.scale=Vector3(.095,.12,.095)
		float_mesh.material_override=StandardMaterial3D.new()
		float_mesh.material_override.albedo_color=Color("f45c21")
		add_child(float_mesh)
		line_mesh=MeshInstance3D.new()
		line_mesh.mesh=ImmediateMesh.new()
		line_mesh.material_override=StandardMaterial3D.new()
		line_mesh.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		line_mesh.material_override.albedo_color=Color("e7d6a8")
		add_child(line_mesh)
	var tip=to_local(tool_mount.to_global(Vector3(0,1.68,0)))
	var surface=to_local(data[3]+Vector3.UP*(.12+.025*sin(42*t)))
	surface.y+=.16*sin(clampf((t-.72)*20.,0.,1.)*PI)
	var reach=smoothstep(.08,.27,t)*(1.-.72*smoothstep(.81,1.,t))
	float_mesh.position=tip.lerp(surface,reach)
	float_mesh.position.y+=.31*sin(PI*reach)
	if t>.8 and data.size()>5:
		if not catch_model or catch_model.get_meta("species")!=data[5]:
			if catch_model: catch_model.queue_free()
			catch_model=load("res://assets/items/i%02d.glb"%data[5]).instantiate()
			catch_model.set_meta("species",data[5])
			catch_model.scale=Vector3.ONE*.32
			add_child(catch_model)
		catch_model.visible=true
		catch_model.position=float_mesh.position-Vector3.UP*.18
		catch_model.rotation=Vector3(.15,1.1+.31*sin(76*t),1.25)
	line_mesh.mesh.clear_surfaces()
	line_mesh.mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	line_mesh.mesh.surface_add_vertex(tip)
	line_mesh.mesh.surface_add_vertex(float_mesh.position)
	line_mesh.mesh.surface_end()
