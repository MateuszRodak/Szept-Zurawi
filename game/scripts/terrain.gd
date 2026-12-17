extends Node3D

var routes
var visible_world: bool
var models := {}
var flowers=[]
var trees=[]
var observer: Node3D
var proxies={}
var shapes={}
var fading={}
const OCCLUDERS=1<<18
var rng := RandomNumberGenerator.new()

func barrier(p: Vector3, size: Vector3):
	if routes and p.y-size.y*.5<2.: routes.add_box(p,size)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	body.position = p
	add_child(body)
	return body

func place(kind: String, p: Vector3, scale_factor: float, angle: float):
	if not visible_world:
		return
	if not models.has(kind):
		models[kind] = load("res://assets/" + kind + ".glb")
	var item = models[kind].instantiate()
	add_child(item)
	item.position = p
	item.rotation.y = angle
	item.scale *= scale_factor
	if kind in ["Birch","Alder","Fir","RimeFir0","RimeFir1"]: trees.append(item)
	for part in item.find_children("*","MeshInstance3D",true,false):
		register_proxy(part,kind in ["Birch","Alder","Fir","RimeFir0","RimeFir1"])
	if kind=="Sunleaf" and p.length()<24: flowers.append(item)
	return item

func build(render: bool):
	visible_world = render
	rng.seed = 783
	barrier(Vector3(0,-1,0), Vector3(122,2,110))
	meadow()
	place("MailChest",T.DEPOT,1.34,PI/2)
	barrier(T.DEPOT+Vector3.UP*.56,Vector3(1.2,1.12,1.78))
	valley_trails()
	for sign_value in [-1,1]:
		barrier(Vector3(-59 if sign_value<0 else 49,3,0),Vector3(1,8,100))
		if sign_value<0: barrier(Vector3(-5,3,-49),Vector3(112,8,1))
		else:
			barrier(Vector3(-31,3,49),Vector3(55,8,1))
			barrier(Vector3(26,3,49),Vector3(45,8,1))
			winter_pass()
		for z in [-9,0,9]:
			var p := Vector3(sign_value*9,0,z)
			place("Lodge",p,1,-sign_value*PI/2)
			barrier(p+Vector3.UP*2, Vector3(4.6,4,5.3))
	for i in 30:
		var h := rng.randf_range(13,36)
		if visible_world:
			var ridge=preload("res://assets/Schist.glb").instantiate()
			add_child(ridge)
			ridge.position=Vector3(0,-h*.64,100).rotated(Vector3.UP,i*TAU/30)
			if ridge.position.z>65: ridge.position.z+=39.
			ridge.rotation.y=i*TAU/30
			ridge.scale=Vector3(3.2,h*.155,2.1)
	for i in 1050:
		var p := Vector3(rng.randf_range(-48,48),0,rng.randf_range(-48,48))
		var s := rng.randf_range(.65,1.45)
		if protected_site(p): continue
		if p.z< -33 and abs(p.x)<10 and i<420: continue
		if Vector2(p.x-19,p.z-3).length()<6.1 or abs(p.x)<2.9 or (abs(p.x)<12 and abs(p.z)<13):
			continue
		var kind := "Fir" if i<335 else ("Stone" if i<420 else "Sunleaf")
		p.y=elevation(p.x,p.z)
		var species=["Birch","Alder","Fir","Fir","Fir"][i%5] if kind=="Fir" else ("Fern" if kind=="Sunleaf" and i%3==0 else kind)
		place(species,p,s,i*2.42)
		if kind=="Fir":
			barrier(p+Vector3.UP*2,Vector3(.58*s,4,.58*s))
		elif kind=="Stone":
			barrier(p+Vector3.UP*.43*s,Vector3(1.55,.86,1.55)*s)
	for i in 85:
		var p := Vector3(rng.randf_range(3,6.6)*(-1 if i%2 else 1),0,rng.randf_range(-12,12))
		if p.length()>6 and abs(p.z)>1.3 and abs(abs(p.z)-9)>1.3:
			place("Sunleaf",p,.85,i)
	for side in [-1,1]:
		var site=Vector3(side*3.6,0,side*10.6)
		place("Shrine",site,1.,-side*.82)
		barrier(site+Vector3.UP*.94,Vector3(1.34,1.88,.55))
		place("Birch",Vector3(side*5.95,0,side*6.2),.85,side*1.7)
		barrier(Vector3(side*5.95,2,side*6.2),Vector3(.56,4,.56))
	place("items/i38",preload("res://scripts/catalog.gd").PATCH+Vector3.LEFT*.3,.48,.65)
	place("items/i38",preload("res://scripts/catalog.gd").PATCH+Vector3(.32,0,-.02),.39,-.41)
	for stand in [["Kiln",-5.98,-8.25],["FruitExchange",5.99,-1.15],["Apothecary",-5.99,2.38]]:
		var anchor = Vector3(stand[1],0,stand[2])
		place(stand[0],anchor,.82,-signf(anchor.x)*PI/2)
		barrier(anchor+Vector3.UP*.56,Vector3(1.05,1.12,2.5))
	for z in [-41,-14,14]:
		place("SealGate" if z==-41 else "Arch",Vector3(0,0,z),1,0)
		for side in [-1,1]: barrier(Vector3(side*2,2,z),Vector3(1,4,1))
	for side in [-1,1]:
		for i in 7:
			place("Sunleaf",Vector3(side*(2.5+.25*sin(i)),0,5.+i*.72),1.5,i)

# Query-only triangle meshes never participate in movement, spring arm or navigation.
func register_proxy(part,tree):
	var mesh=part.mesh
	if not shapes.has(mesh):
		shapes[mesh]=mesh.create_trimesh_shape()
		shapes[mesh].backface_collision=true
	var area=Area3D.new()
	area.collision_layer=OCCLUDERS
	area.collision_mask=0
	area.monitoring=false
	area.monitorable=false
	area.input_ray_pickable=false
	part.add_child(area)
	var shape=CollisionShape3D.new()
	shape.shape=shapes[mesh]
	area.add_child(shape)
	proxies[area]=[part,tree]

func fade_surface(area):
	var mesh=proxies[area][0]
	var layers=[]
	for i in mesh.mesh.get_surface_count():
		var mat=mesh.get_active_material(i)
		if not mat is StandardMaterial3D: continue
		var copy=mat.duplicate()
		copy.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
		var c=copy.albedo_color
		var leaves=proxies[area][1] and c.g>c.r
		var floor_alpha=.28 if leaves else (.72 if proxies[area][1] else .48)
		layers.append([i,mesh.get_surface_override_material(i),copy,c,floor_alpha])
		mesh.set_surface_override_material(i,copy)
	fading[area]=[0.,layers]

func _physics_process(dt):
	if not visible_world: return
	var camera=get_viewport().get_camera_3d()
	var hits={}
	if camera and is_instance_valid(observer):
		var query=PhysicsRayQueryParameters3D.create(camera.global_position,observer.global_position+Vector3.UP*1.25,OCCLUDERS)
		query.collide_with_bodies=false
		query.collide_with_areas=true
		var exclude:Array[RID]=[]
		for height in [1.25,1.66,.84]:
			query.to=observer.global_position+Vector3.UP*height
			for i in 6:
				query.exclude=exclude
				var hit=get_world_3d().direct_space_state.intersect_ray(query)
				if hit.is_empty(): break
				exclude.append(hit.rid)
				if not proxies.has(hit.collider): continue
				hits[hit.collider]=true
				if not fading.has(hit.collider): fade_surface(hit.collider)
	for area in fading.keys():
		var state=fading[area]
		state[0]=move_toward(state[0],float(hits.has(area)),dt*4.)
		for layer in state[1]:
			if state[0]==0: proxies[area][0].set_surface_override_material(layer[0],layer[1])
			else: layer[2].albedo_color=Color(layer[3],lerpf(layer[3].a,layer[4],state[0]))
		if state[0]==0: fading.erase(area)

func winter_pass():
	# Overlapping rock spurs open out into two connected clearings.
	for side in [-1,1]:
		for i in 12:
			var z=46.+i*3.1
			var x=side*(5.6+11.9*smoothstep(51.,61.,z))+1.1*sin(z*.44)
			var scale_factor=2.1+.44*cos(i*4.+side)
			var p=Vector3(x,0,z)
			place("RimeCrag"+str(i%2),p,scale_factor,i*2.7)
			barrier(p+Vector3.UP*2.,Vector3(1.95*scale_factor,5.,3.45))
		for i in 6:
			var x=side*(7.+3.6*i)
			for z in [50.,84.]:
				var p=Vector3(x,0,z+.86*sin(x))
				place("RimeCrag"+str(i%2),p,2.85+.53*sin(x),x)
				if z>80: barrier(p+Vector3.UP*2.,Vector3(4.,6.,4.))
		for i in 18:
			var z=49.+i*1.98
			var x=side*(8.4+12.*smoothstep(52.,62.,z)+2.4*sin(i*7.6))
			place("RimeFir"+str(i%2),Vector3(x,elevation(x,z)-.2,z),1.1+.36*cos(i*5.),i)
	for i in 7:
		var x=i*3.8-11.4
		place("RimeCrag"+str(i%2),Vector3(x,0,84.+sin(x)),3.+.54*cos(x),x)
		barrier(Vector3(x,2,84),Vector3(4,6,4))
	var points=[[-3.4,49],[3.1,52],[-5,55],[6,56],[-8,58],[11,61],[9,62],[-13,63],[12,69],[-11,71],[-10,73],[-2,77],[-4,79],[13,77],[3,80]]
	for i in points.size():
		var p=Vector3(points[i][0],0,points[i][1])
		p.y=elevation(p.x,p.z)
		var scale_factor=.87+.24*sin(i*2.1)
		place("RimeFir"+str(i%2),p,scale_factor,i*1.8)
		barrier(Vector3(p.x,2,p.z),Vector3(.36*scale_factor,4,.36*scale_factor))

func elevation(x,z):
	if z>45. and absf(x)<29.:
		var banks=smoothstep(2.6,8.,absf(x)-12.*smoothstep(51.,61.,z))
		var drift=.32+.13*sin(.51*x+.22*z)+.12*cos(.74*z-.35*x)+.13*sin(x*.28+z*.33)
		var apron=smoothstep(51.,56.,z)*smoothstep(12.,16.,absf(x))*(.36+.32*cos(.87*z+x))
		var dune=.35*smoothstep(57.,62.,z)*pow(.5+.5*sin(.42*x+.31*z),5.)
		return smoothstep(45.,54.,z)*(drift+dune+apron+banks*(4.4+1.5*sin(x*.37+z*.45))+smoothstep(80.,90.,z)*5.)

	return smoothstep(30.,54.,absf(x))*(1. if x>0 else smoothstep(6.,14.,absf(z)-maxf(0.,-x-31.)*2.7))*(5.+2.*sin(.24*z+.07*x)+1.6*cos(.45*x+.13*z))

func meadow():
	var terrain=SurfaceTool.new()
	terrain.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(-60,94):
		for x in range(-60,61):
			terrain.add_vertex(Vector3(x,elevation(x,z),z))
			if x<60 and z<93:
				var base=(x+60)+(z+60)*121
				for n in [0,1,121,121,1,122]: terrain.add_index(base+n)
	terrain.generate_normals()
	var land=MeshInstance3D.new()
	land.mesh=terrain.commit()
	add_child(land)
	land.create_trimesh_collision()
	land.visible=visible_world
	if not visible_world: return
	var earth=ShaderMaterial.new()
	earth.shader=Shader.new()
	earth.shader.code="""shader_type spatial;
	varying vec2 p;
	void vertex(){p=VERTEX.xz;}
	float hash(vec2 v){return fract(sin(dot(v,vec2(12.9898,78.233)))*4375.55);}
	float noise(vec2 v){
		vec2 f=smoothstep(vec2(0.),vec2(1.),fract(v));vec2 i=floor(v);
		return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
	void fragment(){
		float n=noise(p*.46)*.51+noise(p*2.)*.28+noise(p*16.)*.21;
		float road=min(length(p)-5.35,abs(p.x-.63*sin(p.y*.38))-1.61);
		road=min(road,max(abs(p.y-9.*round(p.y/9.))-.86,max(abs(p.x)-7.,abs(p.y)-10.)));
		road=min(road,max(abs(p.y-0.42*sin(p.x*.62))-.92,max(p.x+5.,-p.x-49.)));
		road=min(road,max(abs(p.x+49.+sin(p.y*.38))-.86,abs(p.y-5.)-29.));
		vec3 moss=mix(vec3(.045,.109,.066),vec3(.35,.44,.134),n);
		vec3 clay=mix(vec3(.23,.115,.073),vec3(.57,.376,.19),n);
		float shaft=(1.-smoothstep(3.4,4.2,abs(p.x+49.)))*smoothstep(3.,7.,-p.y)*(1.-smoothstep(24.,26.,-p.y));
		shaft=max(shaft,(1.-smoothstep(2.9,4.5,abs(p.y+15.)))*(1.-smoothstep(7.,9.,abs(p.x+40.))));
		ALBEDO=mix(mix(clay,moss,smoothstep(-.28,.51,road+n*1.25-.64)),vec3(.11,.085,.075)*(.42+n),shaft);
		float frost=smoothstep(40.,55.,p.y+8.*(n-.5)+min(abs(p.x)*.46,2.));
		vec3 snow=mix(vec3(.34,.49,.63),vec3(.78,.87,.94),smoothstep(.15,.83,n));
		snow*=1.-.15*(1.-smoothstep(.1,1.9,abs(p.x-sin(.45*p.y))))*(1.-smoothstep(52.,63.,p.y));
		ALBEDO=mix(ALBEDO,snow,frost);
		ROUGHNESS=.96;
	}"""
	land.material_override=earth
	var blades=SurfaceTool.new()
	blades.begin(Mesh.PRIMITIVE_TRIANGLES)
	var random=RandomNumberGenerator.new()
	random.seed=441
	for i in 14500:
		var x=random.randf_range(-58,48)
		var z=random.randf_range(-48,48)
		if x< -30 and abs(z+15)<5: continue
		if x< -44 and z< -4 and z> -26: continue
		if (x< -11 and abs(z)<1.5) or (abs(x+49)<1.6 and z<32) or (z>5 and z<34 and abs(x-23.-sin(z*.46))<1.2): continue
		if abs(x-.63*sin(z*.38))<2.1 or Vector2(x,z).length()<5.8 or Vector2(x-19,z-3).length()<6: continue
		if abs(x)<7 and abs(z)<11 and abs(z-9*round(z/9.))<1.2: continue
		var height=random.randf_range(.085,.29)*(1.+.45*sin(x*1.4)*cos(z*.7))
		var pt=Vector3(x,elevation(x,z),z)
		for j in 5:
			var dir=Vector3.RIGHT.rotated(Vector3.UP,j*2.4+x)
			for offset in [dir*.09,dir*.15,dir*.25+Vector3.UP*height]:
				blades.set_uv(Vector2(offset.y,0))
				blades.add_vertex(pt+offset)
	var grass=MeshInstance3D.new()
	grass.mesh=blades.commit()
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
	render_mode cull_disabled;
	varying float shade;
	void vertex(){
		shade=sin(VERTEX.x*.65+VERTEX.z*.4);
		VERTEX.x+=UV.x*.34*sin(TIME*1.85+VERTEX.z+VERTEX.x*.6);
		NORMAL=vec3(0.,1.,0.);}
	void fragment(){ALBEDO=mix(vec3(.035,.106,.039),vec3(.39,.52,.112),clamp(UV.x*2.6+.2+shade*.19,0.,1.));}"""
	grass.material_override=mat
	grass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grass)

const T=preload("res://scripts/resources.gd")
var sites=T.sites()
var sources=[]
var fellable={}
var last_spent=null

func protected_site(p):
	if p.x< -29 and p.x> -46 and abs(p.z+15)<6: return true
	if p.x< -41 and p.z<5: return true
	if p.x< -41 and p.z>10 and p.z<37: return true
	if p.x< -12 and absf(p.z)<2.2: return true
	if p.z>7 and p.z<34 and absf(p.x-23.)<3.6: return true
	for site in sites:
		if p.distance_squared_to(site[1])<(12.25 if site[0]<=43 else 3.65): return true
	return false

func protected_grove(p):
	for site in sites:
		if p.distance_squared_to(site[1])<3.65: return true
	for camp in [Vector3(-44,0,15),Vector3(-53,0,21)]:
		if p.distance_to(camp)<2.6: return true
	return false

func update_veins(veins):
	for i in veins:
		var ratio=1.-float(veins[i][0])/veins[i][1]
		# Recess the mineral mesh along its local normal without moving bedrock.
		var mesh=sources[i][0]
		if not mesh.has_meta("full_depth"): mesh.set_meta("full_depth",mesh.position.z)
		mesh.position.z=mesh.get_meta("full_depth")-.148*ratio

func refresh_sites(spent):
	if last_spent==spent: return
	for i in fellable:
		if last_spent!=null and (i in spent)==(i in last_spent): continue
		var record=fellable[i]
		var cut=i in spent
		var height=.38 if cut else 4.
		record.body.position.y=height*.5
		record.body.get_child(0).shape.size.y=height
		if not record.tree: continue
		var tree=record.tree
		if record.motion: record.motion.kill()
		tree.rotation.x=0.
		tree.position.y=.24
		tree.visible=not cut
		if cut and last_spent!=null and i not in last_spent:
			tree.visible=true
			var motion=tree.create_tween()
			record.motion=motion
			motion.tween_property(tree,"rotation:x",PI*.49,1.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			motion.tween_property(tree,"position:y",-1.92,.68).set_delay(.55)
			motion.tween_callback(tree.hide)
	last_spent=spent
	for i in sources.size():
		var pair=sources[i]
		if i in fellable: continue
		pair[0].visible=i not in spent
		if pair[1]: pair[1].visible=i in spent

func crosscut():
	place("Crosscut",Vector3(-45.8,0,-15),1.,0.)
	for side in [-1,1]:
		barrier(Vector3(-38.9,1.9,-15+side*3.59),Vector3(12.2,3.8,1.42))
		for x in [-44.45,-41.2,-36.4]:
			barrier(Vector3(x,1.7,-15+side*1.94),Vector3(.28,3.4,.28))
		for j in 5:
			var p=Vector3(-43+j*2.9,-.35,-15+side*5.08)
			place("Stone",p,2.52+.28*sin(j),j*1.84)
			barrier(p+Vector3.UP*1.6,Vector3(3.,3.2,3.))
	for j in 4:
		var back=place("Stone",Vector3(-30.8,.1,-18+j*2),2.05,j)
		if back: back.scale.y*=2.6
	barrier(Vector3(-31.7,2,-15),Vector3(2.,4.,9.))
	barrier(Vector3(-39.3,4.7,-15),Vector3(13.,1.,6.))
	place("MailChest",T.CACHE,1.,-PI/2)
	barrier(T.CACHE+Vector3.UP*.43,Vector3(.86,.86,1.32))
	if visible_world:
		for j in 3:
			var lamp=OmniLight3D.new()
			add_child(lamp)
			lamp.position=Vector3(-44+j*4.8,2.35,-15)
			lamp.light_color=Color("ffb065") if j==2 else Color("77cfc9")
			lamp.light_energy=2.2
			lamp.omni_range=5.

func valley_trails():
	for i in sites.size():
		var point=sites[i][1]
		var spec=T.TYPES[sites[i][0]]
		var job=spec[0]
		var angle=i*2.39
		var resource
		var remnant
		if sites[i][0]==44 and int(point.x) in [-17,-24,-35,-52,19,27]:
			var tree=place("Fir",point+Vector3.UP*.24,.91+.11*sin(i),angle)
			place("Rootstock",point,1.,angle)
			fellable[i]={"body":barrier(point+Vector3.UP*2,Vector3(.68,4,.68)),"tree":tree,"motion":null}
			if visible_world: sources.append([tree,null])
			continue
		if job==0:
			var normal=T.outward(point)
			angle=atan2(normal.x,normal.z)
			var height=3.78 if point.z==-5.5 else 4.2
			if point.z==-5.5:
				for side in [-1,1]:
					var flank=point+Vector3(side*2.08,-.42,-1.37)
					var stone=place("Stone",flank,1.91+.31*sin(i+side),angle+side*1.6)
					if stone: stone.scale.y*=1.43
					barrier(flank+Vector3.UP*1.13,Vector3(2.12,2.3,2.25))
			barrier(point-normal*.94+Vector3.UP*height*.5,Vector3(2.1,height,2.1))
		if sites[i][0] in [44,45,47]:
			# Place deadwood and fungi in the shelter of the stand, off the track.
			var grove=point+Vector3(-1.65 if point.x< -49 or point.x>23 else 1.65,0,1.52)
			if abs(grove.x+49)>2. and abs(grove.x-23.)>2.7 and elevation(grove.x,grove.z)<.25 and not protected_grove(grove):
				place("Alder" if sites[i][0]==45 else "Fir",grove,1.+.21*sin(i),angle)
				barrier(grove+Vector3.UP*2,Vector3(.51,4,.51))
		if visible_world:
			if job==4:
				resource=Node3D.new()
				add_child(resource)
				resource.position=point+Vector3.UP*(.035 if sites[i][0]==49 else .043)
				for j in 3:
					var pivot=Node3D.new()
					resource.add_child(pivot)
					pivot.rotation.y=angle+j*2.18
					var fish=models_for_site(sites[i][0],Vector3.ZERO,0.,.26-.03*j)
					fish.reparent(pivot,false)
					fish.position=Vector3(0,-.091+.008*j,.27+.075*j)
					var glide=pivot.create_tween().set_loops()
					glide.tween_property(pivot,"rotation:y",TAU,6.+j).as_relative()
					var dive=fish.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
					dive.tween_property(fish,"position:y",-.125 if j else -.104,1.2+.22*j)
					dive.tween_property(fish,"position:y",fish.position.y,1.6)
			elif job==2:
				resource=Node3D.new()
				add_child(resource)
				resource.position=point
				for j in (4 if sites[i][0]==47 else 2):
					var sprig=models_for_site(spec[4],Vector3.ZERO,angle+j,1.28-.17*j)
					sprig.reparent(resource,false)
					sprig.position=Vector3(.21*j,0,0).rotated(Vector3.UP,angle+j*2.4)
			else:
				var site=models_for_site(spec[4],point,angle,1. if job==0 else .86+.15*sin(i))
				if job==0:
					if point.z==-5.5: site.scale.y=.9
					register_proxy(site.find_child("Bedrock",true,false),false)
					resource=site.find_child("Vein",true,false)
					resource.visible=false
				else:
					resource=site.find_child("Deadfall",true,false)
					place("Fern",point+Vector3(.87,0,.39).rotated(Vector3.UP,angle),.64,angle)
			sources.append([resource,remnant])
	place("items/i81",T.BENCH,1.,0.)
	barrier(T.BENCH+Vector3.UP*.51,Vector3(1.59,1.02,.82))
	place("Schist",Vector3(-49,0,-5),1.,0.)
	place("Schist",Vector3(-49,0,-15),1.,0.)
	barrier(Vector3(-49,4.2,-14.5),Vector3(8.,1.5,20.))
	for z in [-6,-10,-14,-18,-22]:
		var entry=Vector3(-49,0,z)
		place("items/i79",entry,1.24,0.)
		for side in [-1,1]:
			barrier(entry+Vector3(2*side,1.5,0),Vector3(.44,3.,.46))
	for j in 14:
		var z=-5-j*1.55
		for side in [-1,1]:
			var p=Vector3(-49+side*7.7,-.28,z)
			if side==1 and abs(z+15)<4.8: continue
			var wall=place("Stone",p,2.95+.19*sin(j),j*1.42)
			if wall: wall.scale.y*=1.56
			barrier(p+Vector3.UP*2,Vector3(4.5,4.,2.))
		if j>1:
			var roof=place("Stone",Vector3(-49,4.28,z),3.7,j*.63)
			if roof:
				roof.rotation.y=0.1*sin(j)
				roof.scale*=Vector3(2.4,.51,1.25)
	place("Stone",Vector3(-44,0,-23),2.35,1.2)
	barrier(Vector3(-44,1.7,-23),Vector3(2.,3.4,2.))
	crosscut()
	abandoned_shift()
	for j in 6:
		place("Stone",Vector3(-55+j*2,.1,-26),3.,j)
		barrier(Vector3(-55+j*2,1,-26),Vector3(2.,2.,2.))
	for j in 6:
		var p=Vector3(-17-j*4.6,-.14,-7.-sin(j)*1.3)
		place("Stone",p,1.7+.6*sin(j),j)
		barrier(p+Vector3.UP*.65,Vector3(2.3,1.3,2.1))
	for p in [Vector3(-44,0,15),Vector3(-53,0,21)]:
		place("items/i80",p,1.,.28)
		barrier(p+Vector3.UP*.68,Vector3(2.1,1.36,1.67))
	for j in 4:
		var p=Vector3(-53+j*3,0,30+sin(j)*2)
		place("items/i82",p,1.,0.)
		for side in [-1,1]: barrier(p+Vector3(side,1,0),Vector3(.8,2,.8))
	for p in [Vector3(-45.8,0,16.9),Vector3(-5.71,.64,2.4)]:
		for j in 8:
			var offset=Vector3(.34,0,0).rotated(Vector3.UP,j*PI/4.)
			place("Stone",p+offset,.18,j)
	for j in 21:
		var z=6.+1.28*j
		place("Fern",Vector3(23.+sin(z*.46)+(-1. if j%2 else 1.)*1.61,0,z),.58+.18*sin(j),j*1.83)
	for j in 112:
		var p=Vector3(-57+fmod(j*6.79,22.),0,7.+fmod(j*3.23,32.))
		if abs(p.x+49+sin(p.z*.38))<1.6 or protected_site(p) or (p.z>12 and p.z<33 and p.x< -41): continue
		p.y=elevation(p.x,p.z)
		place(["Birch","Alder","Fir"][j%3],p,.84+.25*sin(j),j)
		barrier(p+Vector3.UP*2,Vector3(.52,4,.52))

func models_for_site(k,p,angle,scale_factor):
	var key="items/i%d"%k
	if not models.has(key): models[key]=load("res://assets/"+key+".glb")
	var item=models[key].instantiate()
	add_child(item)
	item.position=p
	item.scale*=scale_factor
	item.rotation.y=angle
	return item

func abandoned_shift():
	# Tipped wagon just beyond the last burning lamp. Keep the centre rails open.
	var wreck=Vector3(-50.47,0,-11.96)
	barrier(wreck+Vector3.UP*.44,Vector3(1.02,.91,1.43))
	if not visible_world: return
	var cart=place("OreCart",wreck+Vector3(-.48,.49,0),1.,.09)
	cart.rotation.z=-1.52
	for i in 12:
		var chip=place("items/i43" if i%4==0 else "Stone",wreck+Vector3(.34+.68*sin(i*.88),.035,.13*i-.83),.09+.055*cos(i*2.),i*1.67)
		chip.rotation.x=i*.47
	var tool=place("items/i61",Vector3(-50.35,.105,-10.93),.87,-.65)
	tool.rotation.x=PI*.5
	for point in [Vector3(-51,1.3,-12),Vector3(-48,1.9,-21.6),Vector3(-40,1.9,-15)]:
		var glow=OmniLight3D.new()
		add_child(glow)
		glow.position=point
		glow.light_color=Color("74efda")
		glow.light_energy=2.1
		glow.omni_range=5.
		var dust=CPUParticles3D.new()
		add_child(dust)
		dust.position=point-Vector3.UP
		dust.amount=26
		dust.lifetime=4.
		dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
		dust.emission_box_extents=Vector3(1.4,.48,1.8)
		dust.gravity=Vector3(.042,.23,.015)
		dust.mesh=SphereMesh.new()
		dust.mesh.radial_segments=5
		dust.mesh.rings=2
		dust.mesh.radius=.014
		dust.mesh.height=.042
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=Color("8affed")
		dust.mesh.material=m
