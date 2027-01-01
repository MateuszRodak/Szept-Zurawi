extends Node3D
const Q=preload("res://scripts/barnaba.gd")
const A=preload("res://scripts/courier_art.gd")
const LEATHER="643d2a"
const OAK="96673d"
const LINEN="c8b58c"
const BRASS="c99852"
const BONE="bdb49d"
const COAT="395167"
const MIST="9ff4de"
var ghost
var wisps
var repair_model
var state=-1
var age=0.
var opacity=0.
var floating=[]

static func satchel(parent,p):
	var bag=A.block(parent,p,Vector3(.51,.37,.19),LEATHER)
	A.block(bag,Vector3(0,.064,.108),Vector3(.53,.19,.035),"855237")
	A.block(bag,Vector3(0,-.013,.139),Vector3(.08,.091,.02),BRASS)
	A.bar(bag,Vector3(-.2,.15,0),Vector3(0,.31,0),.018,LEATHER)
	A.bar(bag,Vector3(.2,.15,0),Vector3(0,.31,0),.018,LEATHER)
	return bag

static func uniform(rig):
	var neck=BoneAttachment3D.new()
	rig.add_child(neck)
	neck.bone_name="Neck"
	var head=Node3D.new()
	neck.add_child(head)
	# The skeleton's neck points down in the imported rest pose.
	head.basis=rig.get_bone_global_rest(rig.find_bone("Neck")).basis.inverse()
	var back=BoneAttachment3D.new()
	rig.add_child(back)
	back.bone_name="Spine"
	A.oval(head,Vector3(0,.53,.04),Vector3(.61,.26,.62),COAT)
	A.block(head,Vector3(0,.405,.306),Vector3(.48,.04,.26),LEATHER)
	A.oval(head,Vector3(0,.53,.346),Vector3(.11,.092,.03),BRASS)
	A.oval(back,Vector3(0,.44,0),Vector3(.66,.68,.52),COAT)
	A.bar(back,Vector3(.26,.7,.149),Vector3(-.27,.23,.253),.05,LEATHER)
	satchel(back,Vector3(-.29,.21,.269)).rotation.z=-.23
	for i in 3:
		A.block(back,Vector3(-.4+.12*i,.44,.278),Vector3(.145,.195,.025),LINEN).rotation.z=.34-i*.27
	parcel(back,Vector3(0,.42,-.403),.51)

static func parcel(parent,p,w):
	var box=A.block(parent,p,Vector3(w,w*.72,w*.65),LINEN)
	A.block(box,Vector3.ZERO,Vector3(.035,w*.74,w*.67),"8e3429")
	A.block(box,Vector3.ZERO,Vector3(w*1.01,.035,w*.67),"8e3429")
	return box

func build(chunk):
	set_process(false)
	# The bag and the three search points are in front of their obstacles.
	chunk.barrier(Q.POINTS[0]+Vector3(-1.32,.49,-1.45),Vector3(2.42,.98,1.35))
	for i in range(1,Q.POINTS.size()):
		chunk.barrier(Q.POINTS[i]+Vector3(0,.43,-1.18),Vector3(1.84,.86,1.1))
	if not chunk.visible_world: return
	for i in Q.POINTS.size():
		var node=Node3D.new()
		add_child(node)
		node.position=Q.POINTS[i]
		chunk.quest_prop("wreck"+str(i),node,1.7)
		match i:
			0: crash(node)
			1: stall(node,true)
			2: crate(node,Vector3(0,.39,-1.2),true)
			3: stall(node,false)
		if i:
			var paper=A.block(node,Vector3(0,.07,-.32),Vector3(.36,.03,.26),LINEN)
			paper.rotation.y=i
			A.block(paper,Vector3(.1,.023,0),Vector3(.06,.018,.065),"9d3326")

func crate(parent,p,broken=false):
	var base=A.block(parent,p,Vector3(.86,.74,.83),"604027")
	for i in 5:
		A.block(base,Vector3(-.36+i*.18,0,.43),Vector3(.17,.72,.035),OAK)
	for side in [-1,1]:
		A.block(base,Vector3(0,.29*side,.46),Vector3(.96,.078,.05),LEATHER)
		var flap=A.block(base,Vector3(.25*side,.41,0),Vector3(.49,.08,.91),OAK)
		if broken: flap.rotation.z=side*1.1
	# Stencilled crane in faded whitewash.
	A.sheet(base,[Vector3(-.3,.19,.465),Vector3(-.08,-.13,.465),Vector3(.17,-.04,.465)],BONE)
	A.bar(base,Vector3(.13,-.035,.467),Vector3(.18,.18,.467),.025,BONE)
	A.bar(base,Vector3(.18,.18,.467),Vector3(.31,.14,.467),.022,BONE)

func stall(parent,fallen):
	A.block(parent,Vector3(0,.61,-1.23),Vector3(2.35,.15,1.15),OAK).rotation.z=.35 if fallen else 0.
	for side in [-1,1]:
		A.bar(parent,Vector3(side*.82,0,-1.53),Vector3(side,1.24 if fallen else 2.27,-1.54),.075,LEATHER)
	for i in 6:
		var cloth=A.block(parent,Vector3(-1.+i*.4,1.2-.15*i if fallen else 2.2,-1.24),Vector3(.396,.07,1.59),COAT if i%2 else LINEN)
		cloth.rotation.x=.64 if fallen else .18
	if not fallen:
		for i in 3: parcel(parent,Vector3(-.5+.49*i,.86,-1.12),.45)
	else: satchel(parent,Vector3(.98,.21,-.37))

func crash(parent):
	satchel(parent,Vector3(0,.23,0)).rotation.y=.43
	var cart=A.block(parent,Vector3(-1.32,.58,-1.45),Vector3(2.34,.14,1.31),OAK)
	cart.rotation=Vector3(.29,.13,-.23)
	for side in [-1,1]:
		for i in 3:
			var plank=A.block(cart,Vector3(0,.13+i*.196,.63*side),Vector3(2.47,.16,.07),LEATHER if i==0 else OAK)
			if side==1: plank.rotation.z=-.31*i
		A.bar(cart,Vector3(.7,0,side*.5),Vector3(2.44,-.18,.44*side),.05,OAK)
		var hub=Vector3(-1.78,.57,-1.44+side*.79)
		for j in 10:
			var a=Vector3(cos(j*PI/6),sin(j*PI/6),0)*.62
			A.bar(parent,hub+a,hub+a.rotated(Vector3.BACK,PI/6),.062,LEATHER)
			if j%2==0: A.bar(parent,hub,hub+a,.031,OAK)
		A.oval(parent,hub,Vector3(.31,.31,.3),BRASS)
	crate(parent,Vector3(-2.51,.39,.33))
	for i in 5:
		parcel(parent,Vector3(1.7*cos(i*2.),.19,1.25*sin(i*2.)),.49).rotation.y=i
	# Torn fan of ribs, with scraps of the same cloth and cords as the repaired rig.
	var hinge=Vector3(-2.75,.13,1.01)
	A.oval(parent,hinge,Vector3(.32,.23,.32),BRASS)
	var last=hinge
	for i in 5:
		var tip=hinge+Vector3(cos(.41*i),0,sin(.41*i))*(1.63 if i!=2 else .8)
		A.bar(parent,hinge,tip,.042,OAK)
		if i:
			A.bar(parent,last,tip,.012,LINEN)
			if i!=2: A.sheet(parent,[hinge,tip,last.lerp(hinge,.25)],"aa8e69")
		last=tip
	A.block(parent,Vector3(-2.52,1.29,-1.55),Vector3(1.4,.07,1.6),COAT).rotation.z=-.52
	A.bar(parent,Vector3(-3.23,0,-1.68),Vector3(-3.02,1.81,-1.68),.061,OAK)
	for j in 15:
		var f=A.feather(parent,Vector3.ZERO,Vector3(.46,.13,0),.063,BONE if j%2 else "756654")
		f.rotation=Vector3(PI*.5,j*.91,0)
		f.position=Vector3(cos(j*1.6)*2.1,.07,sin(j*1.6)*1.48)
	var bones=Node3D.new()
	parent.add_child(bones)
	bones.position=Vector3(-.81,.12,.43)
	bones.rotation.y=1.16
	A.oval(bones,Vector3(0,.065,-.67),Vector3(.32,.33,.41),BONE)
	A.bar(bones,Vector3(0,0,-.52),Vector3(0,0,.27),.04,BONE)
	for side in [-1,1]:
		A.oval(bones,Vector3(.066*side,.215,-.67),Vector3(.078,.052,.095),"3a2a21")
		for i in 5:
			A.bar(bones,Vector3(0,0,-.38+.086*i),Vector3(side*(.21-.012*i),.068,-.31+.086*i),.028,BONE)
		A.bar(bones,Vector3(side*.1,.114,-.42),Vector3(side*.13,.09,.13),.04,LEATHER)
		A.bar(bones,Vector3(side*.25,0,-.4),Vector3(side*.42,0,.16),.037,BONE)
		A.bar(bones,Vector3(side*.1,0,.18),Vector3(side*.2,0,.96),.043,BONE)

func summon():
	ghost=Node3D.new()
	add_child(ghost)
	ghost.position=Q.POINTS[0]+Vector3(.68,0,-.55)
	A.oval(ghost,Vector3(0,1.06,0),Vector3(.7,.91,.44),LEATHER)
	A.oval(ghost,Vector3(0,1.67,0),Vector3(.43,.51,.41),"d0ac83")
	A.oval(ghost,Vector3(0,1.63,.213),Vector3(.105,.13,.117),"be916a")
	for i in 13:
		var a=i*TAU/13
		A.oval(ghost,Vector3(.22*cos(a),1.85+.053*sin(5*a),.16*sin(a)),Vector3(.16,.29,.145),BONE).rotation.z=.77*cos(a)
	for side in [-1,1]:
		var x=float(side)
		A.oval(ghost,Vector3(.09*x,1.7,.19),Vector3(.049,.04,.036),MIST)
		A.oval(ghost,Vector3(.11*x,1.57,.226),Vector3(.254,.102,.107),LINEN).rotation.z=-x*.36
		A.oval(ghost,Vector3(.115*x,1.84,.19),Vector3(.255,.24,.14),BRASS)
		A.oval(ghost,Vector3(.115*x,1.84,.232),Vector3(.179,.166,.091),COAT)
		A.oval(ghost,Vector3(x*.38,1.12,0),Vector3(.24,.63,.24),OAK).rotation.z=.24*x
		A.bar(ghost,Vector3(x*.438,.92,0),Vector3(x*.25,.99,.31),.094,LEATHER)
		A.oval(ghost,Vector3(x*.21,1.,.31),Vector3(.17,.195,.19),LINEN)
		A.bar(ghost,Vector3(x*.16,1.46,.11),Vector3(x*.21,.65+.12*x,.25),.046,"372619")
		A.block(ghost,Vector3(.19*x,1.18,.205),Vector3(.12,.08,.046),BRASS)
		A.oval(ghost,Vector3(.13*x,.52,0),Vector3(.3,.72,.31),COAT)
	var shader=Shader.new()
	shader.code="""
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec3 dye;
uniform float height;
uniform float form;
void fragment(){
	float y=(INV_VIEW_MATRIX * vec4(VERTEX,1.)).y-height;
	float edge=pow(1.-abs(dot(NORMAL,VIEW)),2.);
	ALBEDO=dye*.62+vec3(.13,.54,.52)*(.5+edge);
	ALPHA=(.77+.22*edge)*smoothstep(.18,1.,y)*smoothstep(y,y+.36,form*2.65);
}"""
	for node in ghost.get_children():
		var mat=ShaderMaterial.new()
		mat.shader=shader
		mat.set_shader_parameter("dye",Vector3(node.material_override.albedo_color.r,node.material_override.albedo_color.g,node.material_override.albedo_color.b))
		mat.set_shader_parameter("height",Q.POINTS[0].y)
		node.material_override=mat
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wisps=Node3D.new()
	add_child(wisps)
	wisps.position=ghost.position
	for i in 26:
		var f=A.feather(wisps,Vector3.ZERO,Vector3(.17,.08,0),.029,MIST) if i%5==0 else A.oval(wisps,Vector3.ZERO,Vector3(.021,.038,.021),MIST)
		floating.append(f)
	var glow=OmniLight3D.new()
	glow.light_color=Color(MIST)
	glow.omni_range=3.
	glow.position.y=1.2
	wisps.add_child(glow)
	set_process(true)

func sync(stage):
	if stage==state: return
	state=stage
	if stage>0 and stage<Q.DONE and not is_instance_valid(ghost): summon()

func repair():
	if is_instance_valid(repair_model): return
	repair_model=preload("res://courier_wings.tscn").instantiate()
	add_child(repair_model)
	repair_model.position=Q.POINTS[0]+Vector3(-.49,1.19,0)
	repair_model.scale*=.64
	var tween=create_tween().set_parallel()
	for node in repair_model.find_children("*","MeshInstance3D",true,false):
		var origin=node.position
		var i=node.get_instance_id()%37
		node.position+=Vector3(cos(i),sin(i),sin(i*3.))*.73
		node.material_overlay=StandardMaterial3D.new()
		node.material_overlay.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		node.material_overlay.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		node.material_overlay.albedo_color=Color(MIST,.78)
		tween.tween_property(node,"position",origin,1.03).set_delay(i*.021).set_trans(Tween.TRANS_SINE)
		tween.tween_property(node.material_overlay,"albedo_color:a",0.,.8).set_delay(1.15+i*.017)
	tween.chain().tween_property(repair_model,"scale",Vector3.ONE*.001,.41).set_delay(.43)
	tween.chain().tween_callback(repair_model.queue_free)

func _process(dt):
	age+=dt
	opacity=move_toward(opacity,0. if state in [Q.UNSEEN,Q.DONE] else 1.,dt*.75)
	var camera=get_viewport().get_camera_3d()
	if camera:
		var offset=camera.global_position-ghost.global_position
		ghost.rotation.y=atan2(offset.x,offset.z)
	ghost.position.y=Q.POINTS[0].y+.09*sin(age*1.84)
	for part in ghost.get_children(): part.material_override.set_shader_parameter("form",opacity)
	for i in floating.size():
		var a=i*2.4+age*.72
		floating[i].position=Vector3(.62*cos(a),fposmod(i*.39+age*.53,2.4),.56*sin(a))
		floating[i].rotation=Vector3(a,a*.61,a)
		floating[i].scale=Vector3.ONE*maxf(.001,opacity) if i%5==0 else Vector3(.021,.038,.021)*maxf(.001,opacity)
	wisps.get_child(-1).light_energy=opacity*(1.3+.32*sin(age*4.))
	if not opacity:
		ghost.queue_free()
		wisps.queue_free()
		floating.clear()
		set_process(false)
