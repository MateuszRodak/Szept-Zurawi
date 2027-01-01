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

func barrier(p: Vector3, size: Vector3, obstacle=true):
	p+=offset
	if obstacle and routes and p.y-size.y*.5<2.+(elevation(p.x,p.z) if p.z< -60 else 0.): routes.add_box(p,size)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	body.position = p
	add_child(body)
	return body

# Static flower petals share one opaque material. Bake the imported colours
# once per region, retaining individual roots for sway and occlusion.
var sunleaf_mesh
func scenery(kind):
	if not models.has(kind):
		models[kind]=load("res://assets/"+kind+".glb")
	if kind!="Sunleaf": return models[kind].instantiate()
	if not sunleaf_mesh:
		var template=models[kind].instantiate()
		var surface=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var material=StandardMaterial3D.new()
		material.vertex_color_use_as_albedo=true
		material.vertex_color_is_srgb=true
		material.cull_mode=BaseMaterial3D.CULL_DISABLED
		material.roughness=.86
		surface.set_material(material)
		for part in template.find_children("*","MeshInstance3D",true,false):
			var pose=part.transform
			var parent=part.get_parent()
			while parent!=template:
				pose=parent.transform*pose
				parent=parent.get_parent()
			var normal=pose.basis.inverse().transposed()
			for i in part.mesh.get_surface_count():
				var arrays=part.mesh.surface_get_arrays(i)
				var tint=part.get_active_material(i).albedo_color
				var indices=arrays[Mesh.ARRAY_INDEX]
				if indices==null: indices=range(arrays[Mesh.ARRAY_VERTEX].size())
				for j in indices:
					surface.set_color(tint)
					surface.set_normal((normal*arrays[Mesh.ARRAY_NORMAL][j]).normalized())
					surface.add_vertex(pose*arrays[Mesh.ARRAY_VERTEX][j])
		template.free()
		surface.index()
		sunleaf_mesh=surface.commit()
	var plant=Node3D.new()
	var bloom=MeshInstance3D.new()
	bloom.mesh=sunleaf_mesh
	plant.add_child(bloom)
	return plant

func place(kind: String, p: Vector3, scale_factor: float, angle: float):
	if not visible_world:
		return
	if kind in ["Fern","Sunleaf"] and p.length()>24:
		batch_instance(kind,Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*scale_factor),p),Vector2i((Vector2(p.x,p.z)/16.).floor()))
		return
	var item=scenery(kind)
	add_child(item)
	item.position = p+offset
	item.rotation.y = angle
	item.scale *= scale_factor
	if kind in ["Birch","Alder","Fir","RimeFir0","RimeFir1"]: trees.append(item)
	for part in item.find_children("*","MeshInstance3D",true,false):
		part.visibility_range_end=36. if kind in ["Fern","Sunleaf"] else 67.
		part.visibility_range_end_margin=4.
		if kind=="Schist" or (kind=="Crosscut" and part.name.begins_with("Folded")):
			install_cutaway(part)
			continue
		register_proxy(part,kind in ["Birch","Alder","Fir","RimeFir0","RimeFir1"])
	if kind=="Sunleaf" and p.length()<24: flowers.append(item)
	return item

const Hex=preload("res://scripts/hex.gd")
const Marsh=preload("res://scripts/marsh.gd")
var region=0
var offset=Vector3.ZERO

var paced=false

func build(render: bool,id=0):
	region=id
	visible_world=render
	rng.seed=783
	await meadow()
	var early_pass=region==0 and paced
	if early_pass:
		winter_pass()
		await get_tree().process_frame
	await rim()
	if paced: await get_tree().process_frame
	if region==Hex.BOG:
		await Marsh.new().build(self)
		await valley_trails()
		return
	if region==4:
		await castle_square()
		return
	if region==3:
		await sanctum()
		return
	if region==1:
		winter_pass()
		await snowfield()
		await valley_trails()
		return
	if region==2:
		await tunnel()
		await valley_trails()
		return
	if render: add_child(load("res://scripts/village_fx.gd").new())
	if paced: await get_tree().process_frame
	seal=place("Wings",Vector3(0,0,Hex.SEAL_Z),1,0)
	place("SealGate",Vector3(0,0,Hex.SEAL_Z),1,0)
	for side in [-1,1]:
		barrier(Vector3(side*2,2,Hex.SEAL_Z),Vector3(1,4,1))
		for j in 5:
			crag(Vector3(side*(3.52+2.7*j),0,Hex.SEAL_Z-.58*j+.35*sin(j*side)),j+side)
		crag(Vector3(side*3.77,0,-57.7),side)
		crag(Vector3(side*5.2,0,-52.7),side)
	quest_prop("depot",place("MailChest",T.DEPOT,1.34,PI/2),1.6)
	barrier(T.DEPOT+Vector3.UP*.56,Vector3(1.2,1.12,1.78))
	await valley_trails()
	await tunnel()
	if not early_pass: winter_pass()
	for sign_value in [-1,1]:
		for z in [-9,0,9]:
			var p := Vector3(sign_value*9,0,z)
			var smith=sign_value==-1 and z==-9
			# Face the lane leading to the mine. The forge backs onto a blind gable.
			if smith: p.x=-10.
			elif z==0: p.x=sign_value*9.65
			place("Lodge",p,1,0. if smith else -sign_value*PI/2)
			barrier(p+Vector3.UP*2, Vector3(5.3,4,4.6) if smith else Vector3(4.6,4,5.3))
	for i in 30:
		var h := rng.randf_range(13,36)
		var bearing=Vector3.BACK.rotated(Vector3.UP,i*TAU/30)
		if bearing.x< -.3: continue # Keep the mine and marsh clear of distant scenery.
		if visible_world:
			var ridge=load("res://assets/Schist.glb").instantiate()
			add_child(ridge)
			ridge.position=Vector3(0,-h*.64,100).rotated(Vector3.UP,i*TAU/30)
			if ridge.position.z< -65: ridge.position.z-=95.
			if ridge.position.z>65: ridge.position.z+=39.
			ridge.rotation.y=i*TAU/30
			ridge.scale=Vector3(3.2,h*.155,2.1)
	for i in 1050:
		if paced and i%58==0: await get_tree().process_frame
		var p := Vector3(rng.randf_range(-48,48),0,rng.randf_range(-48,48))
		var s := rng.randf_range(.65,1.45)
		if below_ground(p.x,p.z) or protected_site(p) or p.z>44 or not Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),Hex.vertices(0)): continue
		if p.z< -33 and abs(p.x)<10 and i<420: continue
		if Vector2(p.x-19,p.z-3).length()<6.1 or abs(p.x)<2.9 or (abs(p.x)<12 and abs(p.z)<13):
			continue
		# Leave room between the boughs for the unicorn's clearing and its attack warnings.
		if i<420 and Vector2(p.x,p.z).distance_squared_to(Hex.UNICORN_GROVE)<7.4*7.4: continue
		var kind := "Fir" if i<335 else ("Stone" if i<420 else "Sunleaf")
		p.y=elevation(p.x,p.z)
		var species=["Birch","Alder","Fir","Fir","Fir"][i%5] if kind=="Fir" else ("Fern" if kind=="Sunleaf" and i%3==0 else kind)
		# Reserve canopy clearance behind the two workshops, including the eaves.
		if kind=="Fir" and p.x< -12 and p.x> -15 and p.z> -12 and p.z<3.2:
			p.x=minf(p.x,-13.35-1.85*s)
		place(species,p,s,i*2.42)
		if kind=="Fir":
			barrier(p+Vector3.UP*2,Vector3(.58*s,4,.58*s))
		elif kind=="Stone":
			barrier(p+Vector3.UP*.43*s,Vector3(1.55,.86,1.55)*s)
	for i in 85:
		var p := Vector3(rng.randf_range(3,6.6)*(-1 if i%2 else 1),0,rng.randf_range(-12,12))
		if p.x<0 and (p.z< -2.95 or (p.x< -4.9 and absf(p.z-2.38)<1.65)): continue
		if p.length()>6 and abs(p.z)>1.3 and abs(abs(p.z)-9)>1.3:
			place("Sunleaf",p,.85,i)
	for side in [-1,1]:
		var site=Vector3(-5.2,0,-12.75) if side<0 else Vector3(3.6,0,10.6)
		place("Shrine",site,1.,-side*.82)
		barrier(site+Vector3.UP*.94,Vector3(1.34,1.88,.55))
		var birch=Vector3(-12.9,0,-14.5) if side<0 else Vector3(4.5,0,5.25)
		place("Birch",birch,.85 if side<0 else .63,side*1.7)
		barrier(birch+Vector3.UP*2,Vector3(.56,4,.56))
	var patch=preload("res://scripts/catalog.gd").PATCH
	quest_prop(38,place("items/i38",patch+Vector3.LEFT*.3,.48,.65),.98)
	place("items/i38",patch+Vector3(.32,0,-.02),.39,-.41)
	quest_prop("anvil",place("AnvilBlock",T.ANVIL,1.,.23),1.6)
	barrier(T.ANVIL+Vector3.UP*.56,Vector3(1.05,1.12,.84))
	quest_prop("workshop",place("ArmourersTable",T.WORKSHOP,1.,0.),1.8)
	barrier(T.WORKSHOP+Vector3.UP*.58,Vector3(2.24,1.16,.94))
	if paced: await get_tree().process_frame
	for stand in [["RutaHearth",T.FORGE.x,T.FORGE.z],["FruitExchange",5.99,-1.15],["Apothecary",-5.99,2.38]]:
		var anchor = Vector3(stand[1],0,stand[2])
		var model=place(stand[0],anchor,.99 if stand[0]=="RutaHearth" else .82,-signf(anchor.x)*PI/2)
		if stand[0]=="RutaHearth": quest_prop("smelter",model,3.2)
		if stand[0]=="Apothecary": quest_prop("hearth",model,3.2)
		barrier(anchor+Vector3.UP*.56,Vector3(1.24,1.38,3.) if stand[0]=="RutaHearth" else Vector3(1.05,1.12,2.5))
	for z in [-41,-14,14]:
		place("SealGate" if z==-41 else "Arch",Vector3(0,0,z),1,0)
		for side in [-1,1]: barrier(Vector3(side*2,2,z),Vector3(1,4,1))
	for side in [-1,1]:
		for i in 7:
			place("Sunleaf",Vector3(side*(2.5+.25*sin(i)),0,5.+i*.72),1.5,i)

	flush_batches(40.)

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
		if mesh.has_meta("roof"):  floor_alpha=0.
		layers.append([i,mesh.get_surface_override_material(i),copy,c,floor_alpha])
		mesh.set_surface_override_material(i,copy)
	fading[area]=[0.,layers]

func _physics_process(dt):
	if seal: seal.position.y=move_toward(seal.position.y,-3. if gate_open else 0.,dt*4.8)
	if not visible_world: return
	var camera=get_viewport().get_camera_3d()
	var hits={}
	if camera and is_instance_valid(observer):
		for mat in ceilings: mat.set_shader_parameter("eye_target",observer.global_position+Vector3.UP*1.25)
		var query=PhysicsRayQueryParameters3D.create(camera.global_position,observer.global_position+Vector3.UP*1.25,OCCLUDERS)
		query.collide_with_bodies=false
		query.collide_with_areas=true
		var exclude:Array[RID]=[]
		for height in [1.25,1.66,.84]:
			query.to=observer.global_position+Vector3.UP*height
			for i in 14:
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
			if (z<Hex.H)!=(region==0): continue
			var scale_factor=2.1+.44*cos(i*4.+side)
			var p=Vector3(x,0,z)
			place("RimeCrag"+str(i%2),p,scale_factor,i*2.7)
			barrier(p+Vector3.UP*2.,Vector3(1.95*scale_factor,5.,3.45))
		for i in 6:
			var x=side*(7.+3.6*i)
			for z in ([50.] if region==0 else [84.]):
				var p=Vector3(x,0,z+.86*sin(x))
				place("RimeCrag"+str(i%2),p,2.85+.53*sin(x),x)
				barrier(p+Vector3.UP*2.,Vector3(4.,6.,4.))
		for i in 18:
			var z=49.+i*1.98
			if (z<Hex.H)!=(region==0): continue
			var x=side*(8.4+12.*smoothstep(52.,62.,z)+2.4*sin(i*7.6))
			place("RimeFir"+str(i%2),Vector3(x,elevation(x,z)-.2,z),1.1+.36*cos(i*5.),i)
	for i in [0,1,5,6]:
		if region==0: continue
		var x=i*3.8-11.4
		place("RimeCrag"+str(i%2),Vector3(x,0,84.+sin(x)),3.+.54*cos(x),x)
		barrier(Vector3(x,2,84),Vector3(4,6,4))
	var points=[[-3.4,49],[3.1,52],[-5,55],[6,56],[-8,58],[11,61],[9,62],[-13,63],[12,69],[-11,71],[-10,73],[-2,77],[-4,79],[13,77],[3,80]]
	for i in points.size():
		var p=Vector3(points[i][0],0,points[i][1])
		if (p.z<Hex.H)!=(region==0): continue
		p.y=elevation(p.x,p.z)
		var scale_factor=.87+.24*sin(i*2.1)
		place("RimeFir"+str(i%2),p,scale_factor,i*1.8)
		barrier(Vector3(p.x,2,p.z),Vector3(.36*scale_factor,4,.36*scale_factor))

static func elevation(x,z):
	if z<=-3.*Hex.H:
		var outer=smoothstep(30.,54.,absf(x))*(4.+2.*sin(.17*z)+cos(x*.31))
		return 4.06+smoothstep(248.,260.,-z)*1.8+outer
	if z< -60 and absf(x)<65 and Hex.region(Vector3(x,0,z))==3:
		var hillside=smoothstep(7.,34.,absf(x))*(3.4+2.*sin(z*.19)+1.4*cos(x*.28))
		var ground=smoothstep(60.,78.,-z)*(hillside*(1.-smoothstep(157.,175.,-z)* (1.-smoothstep(16.,30.,absf(x))))+smoothstep(80.,101.,-z)*1.3+smoothstep(115.,118.,-z)*.76+smoothstep(137.,164.,-z)*2.)
		# A level shelf for the plinth and the book, blending back into the hillside.
		var distance=Hex.court_distance(Vector2(x,z))
		return lerpf(Hex.MEMORIAL.y,ground,smoothstep(5.1,13.,distance))
	if x< -40 and z< -6:
		var apron=Vector2(x,z).distance_to(Hex.HALL)
		if apron<13.: return lerpf(-.48,0.,smoothstep(9.,13.,apron))
		var shore=Vector2((x+120.)/6.,(z+54.)/4.55).length()
		if shore<1.53:
			var bed=-1.87+.96*smoothstep(.55,1.19,shore+.045*sin(x*2.+z))
			return lerpf(bed,-.85-.43*sin(z*.23),smoothstep(1.18,1.53,shore))
		return -smoothstep(90.,112.,-x)*(.85+.43*sin(z*.23))
	if x<=-34. and z>=0. and Hex.region(Vector3(x,0,z))==Hex.BOG: return Marsh.height(Vector2(x,z))
	if z>45.: return Hex.snow_height(x,z)

	return smoothstep(30.,54.,absf(x))*(1. if x>0 else smoothstep(6.,14.,absf(z)-maxf(0.,-x-31.)*2.7))*(5.+2.*sin(.24*z+.07*x)+1.6*cos(.45*x+.13*z))

var prepared_land
static func land_surface(region_id):

	var terrain=SurfaceTool.new()
	terrain.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center=Hex.center(region_id)
	var cells={}
	for r in range(-68,69):
		for q in range(maxi(-68,-68-r),mini(68,68-r)+1):
			var pos=center+Vector2(q+.5*r,r*Hex.H/68.)
			var key=Vector2i(q,r)
			cells[key]=cells.size()
			if region_id==Hex.BOG:
				var lane=Marsh.distance_to_trail(pos)
				terrain.set_color(Color(minf(lane/6.,1.),0.,0.))
				terrain.add_vertex(Vector3(pos.x,Marsh.height(pos,lane),pos.y))
			else:
				terrain.add_vertex(Vector3(pos.x,elevation(pos.x,pos.y),pos.y))
	for key in cells:
		var east=key+Vector2i.RIGHT
		var south=key+Vector2i.DOWN
		if not cells.has(east): continue
		for other in [south,east+Vector2i.UP]:
			if not cells.has(other): continue
			terrain.add_index(cells[key])
			terrain.add_index(cells[east if other==south else other])
			terrain.add_index(cells[other if other==south else east])
	terrain.generate_normals()
	return terrain

func meadow():
	var terrain=prepared_land if prepared_land else land_surface(region)
	prepared_land=null
	var land=MeshInstance3D.new()
	land.mesh=terrain.commit()
	add_child(land)
	land.create_trimesh_collision()
	land.get_child(0).set_meta("ground",true)
	land.visible=visible_world
	if not visible_world: return
	if region==Hex.BOG:
		land.material_override=Marsh.ground()
		return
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
		road=min(road,max(abs(p.y-mix(.42*sin(p.x*.62),-4.25,smoothstep(-23.,-13.,p.x)))-.92,max(p.x+2.,-p.x-49.)));
		road=min(road,max(abs(p.x+49.+sin(p.y*.38))-.86,abs(p.y-5.)-29.));
		vec3 moss=mix(vec3(.045,.109,.066),vec3(.35,.44,.134),n);
		vec3 clay=mix(vec3(.23,.115,.073),vec3(.57,.376,.19),n);
		float shaft=(1.-smoothstep(4.5,5.6,abs(p.x+49.)))*smoothstep(3.,7.,-p.y);
		shaft=max(shaft,(1.-smoothstep(2.9,4.5,abs(p.y+15.)))*(1.-smoothstep(7.,9.,abs(p.x+40.))));
		ALBEDO=mix(mix(clay,moss,smoothstep(-.28,.51,road+n*1.25-.64)),vec3(.11,.085,.075)*(.42+n),shaft);
		float frost=smoothstep(40.,55.,p.y+8.*(n-.5)+min(abs(p.x)*.46,2.));
		vec3 snow=mix(vec3(.34,.49,.63),vec3(.78,.87,.94),smoothstep(.15,.83,n));
		snow*=1.-.15*(1.-smoothstep(.1,1.9,abs(p.x-sin(.45*p.y))))*(1.-smoothstep(52.,63.,p.y));
		ALBEDO=mix(ALBEDO,snow,frost);
		ROUGHNESS=.96;
	}"""
	if region==2:
		earth.shader.code=earth.shader.code.replace("mix(ALBEDO,snow,frost)","mix(vec3(.045,.054,.06),vec3(.205,.159,.112),n)")
		# Thin, broken seams pick up light from the crystal beds only inside the chamber.
		earth.shader.code=earth.shader.code.replace("ROUGHNESS=.96;", """
		ROUGHNESS=.96;
		vec2 local=p-vec2(-110.,-86.);
		float shade=1.-smoothstep(6.,11.,length(local));
		if(shade>0.){
			float vein=abs(n-.55);
			float grain=smoothstep(.04,.31,vein);
			vec3 tint=mix(vec3(.085,.20,.27),vec3(.21,.12,.33),smoothstep(.2,.8,noise(p*.23)));
			EMISSION=shade*tint*(.17+.54*grain+.4*(1.-smoothstep(.0,.032,vein))*n);
			ROUGHNESS-=.42*shade;
		}""")
	if region==3:
		earth.shader.code=earth.shader.code.replace("mix(ALBEDO,snow,frost)","mix(vec3(.065,.098,.083),vec3(.285,.272,.256),smoothstep(.31,.82,n+0.38*(1.-smoothstep(5.,11.,abs(p.x+.54*sin(p.y*.43))))*smoothstep(.02,.09,min(abs(fract(p.y*1.6)-.5),abs(fract(p.x+.5*floor(p.y*1.6))-.5)))))")
		# Two worn rings of flagstones joined along the open, walkable axis.
		earth.shader.code=earth.shader.code.replace("void fragment()", """
		uniform vec2 memorial;
		uniform vec2 archive;
		vec3 paving(vec3 base, vec2 v, float grain){
			vec2 local=v-memorial;
			float radius=min(length(local),length(v-archive));
			float lane=max(abs(local.y-2.0)-1.04,max(-local.x,v.x-archive.x));
			float wear=min(radius-4.1,lane)+.52*(grain-.5);
			if(wear>.38) return base;
			vec2 tile=vec2(local.x*1.14+.5*mod(floor(local.y*1.62),2.),local.y*1.62);
			vec2 edge=abs(fract(tile)-.5);
			float joint=smoothstep(.435,.49,max(edge.x,edge.y)+.043*(grain-.5));
			float tint=hash(floor(tile));
			vec3 stone=mix(vec3(.145,.147,.165),vec3(.385,.33,.23),tint*.52+grain*.36);
			float rim=min(abs(radius-3.57),abs(radius-3.83));
			stone=mix(stone,vec3(.64,.419,.158),1.-smoothstep(.028,.062,rim));
			stone=mix(stone,vec3(.042,.056,.043),joint*.84);
			return mix(stone,base,max(smoothstep(-.25,.38,wear),.48*smoothstep(.68,.86,grain)));
		}
		void fragment()""").replace("ROUGHNESS=.96;","ALBEDO=paving(ALBEDO,p,n); ROUGHNESS=.89;")
		earth.set_shader_parameter("memorial",Hex.COURT_AXIS)
		earth.set_shader_parameter("archive",Hex.ARCHIVE_AXIS)
	if region==4:
		earth.shader.code=earth.shader.code.replace("mix(ALBEDO,snow,frost)","court(p,n)")
		earth.shader.code=earth.shader.code.replace("void fragment()", """
		vec3 court(vec2 v,float n){
			vec2 local=v+vec2(0.,234.);
			float r=length(local);
			vec2 tile=vec2(v.x*.83+.5*mod(floor(v.y*1.35),2.),v.y*1.35);
			vec2 edge=abs(fract(tile)-.5);
			float joint=smoothstep(.43,.5,max(edge.x,edge.y)+.018*sin(v.x*12.));
			vec3 slab=mix(vec3(.095,.092,.115),vec3(.29,.25,.24),.32*hash(floor(tile))+.68*n);
			float inlay=min(abs(r-7.),min(abs(r-15.),abs(abs(v.x)-4.)));
			slab=mix(slab,vec3(.46,.29,.12),1.-smoothstep(.06,.18,inlay));
			float paving=min(r-17.,min(abs(v.x)-5.,abs(local.y)-3.));
			float moss=smoothstep(-1.,2.,paving+5.*(n-.5));
			return mix(slab*(1.-joint*.55),vec3(.06,.082,.064)*(.5+n),moss);
		}
		void fragment()""")
	if region==0: Marsh.blend_bank(earth,"p")
	land.material_override=earth
	if region!=0: return
	if paced: await get_tree().process_frame
	var blades=prepared_grass if prepared_grass else grass_surface()
	prepared_grass=null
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
var sites_by_item={}
var quest_props={}

func quest_prop(key,model,height):
	if model: quest_props[key]=[model,height]

var fellable={}
var last_spent=null

static func below_ground(x,z):
	return (absf(x+49.)<6.4 and z< -4.) or (x< -30. and x> -46. and absf(z+15.)<5.4)

static func mine_road(x):
	return lerpf(.42*sin(x*.62),-4.25,smoothstep(-23.,-13.,x))

func protected_site(p):
	if p.x< -29 and p.x> -46 and abs(p.z+15)<6: return true
	if p.x< -41 and p.z<5: return true
	if p.x< -41 and p.z>10 and p.z<37: return true
	if p.x< -12 and absf(p.z-mine_road(p.x))<2.2: return true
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
		if i>=sources.size() or not sources[i]: continue
		var mesh=sources[i][0]
		if not mesh.has_meta("full_depth"): mesh.set_meta("full_depth",mesh.position.z)
		mesh.position.z=mesh.get_meta("full_depth")-.42*ratio

func refresh_sites(spent):
	if last_spent==spent: return
	for i in fellable:
		if last_spent!=null and (i in spent)==(i in last_spent): continue
		var record=fellable[i]
		var cut=i in spent
		var height=.38 if cut else 4.
		record.body.position.y=sites[i][1].y+height*.5
		record.body.get_child(0).shape.size.y=height
		if not record.tree: continue
		var tree=record.tree
		if record.motion: record.motion.kill()
		tree.rotation.x=0.
		tree.position.y=sites[i][1].y+.24
		tree.visible=not cut
		if cut and last_spent!=null and i not in last_spent:
			tree.visible=true
			var motion=tree.create_tween()
			record.motion=motion
			motion.tween_property(tree,"rotation:x",PI*.49,1.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			motion.tween_property(tree,"position:y",sites[i][1].y-1.92,.68).set_delay(.55)
			motion.tween_callback(tree.hide)
	last_spent=spent
	for i in sources.size():
		var pair=sources[i]
		if not pair or i in fellable: continue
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
	place("MailChest",T.CACHE-offset,1.,-PI/2)
	barrier(T.CACHE-offset+Vector3.UP*.43,Vector3(.86,.86,1.32))
	if visible_world:
		for j in 3:
			var lamp=OmniLight3D.new()
			add_child(lamp)
			lamp.position=offset+Vector3(-44+j*4.8,2.35,-15)
			lamp.light_color=Color("ffb065") if j==2 else Color("77cfc9")
			lamp.light_energy=2.2
			lamp.omni_range=5.

# A tall crown and two ochre bindings distinguish the forester's marked pines.
func winter_trunk(tree):
	tree.scale.y*=1.17
	var cord=CylinderMesh.new()
	cord.height=.048
	cord.top_radius=.198
	cord.bottom_radius=.198
	cord.radial_segments=12
	cord.material=StandardMaterial3D.new()
	cord.material.albedo_color=Color("df933b")
	for height in [.48,.56]:
		var binding=MeshInstance3D.new()
		binding.mesh=cord
		binding.position.y=height
		binding.rotation.z=.09
		tree.add_child(binding)

func valley_trails():
	var cap_meshes={}
	for i in sites.size():
		if paced and i%6==0: await get_tree().process_frame
		var point=sites[i][1]
		if Hex.region(point)!=region:
			if visible_world: sources.append([])
			continue
		var item=sites[i][0]
		if visible_world:
			for product in T.outputs(sites[i]):
				if not sites_by_item.has(product): sites_by_item[product]=[]
				sites_by_item[product].append(i)
		var spec=T.TYPES[item]
		var job=spec[0]
		var angle=i*2.39
		var resource
		var remnant
		var winter=sites[i].size()>2 and sites[i][2]==T.WINTER_PINE
		if T.gather_rule(sites[i]).get("tree",false):
			var tree=place("RimeFir1" if winter else "Fir",point+Vector3.UP*.24,.91+.11*sin(i),angle)
			if tree and winter: winter_trunk(tree)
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
		if region==0 and sites[i][0] in [44,45,47]:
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
			elif job==2 and T.gather_rule(sites[i]).has("cap"):
				var rule=T.gather_rule(sites[i])
				if rule.source not in cap_meshes:
					cap_meshes[rule.source]=Marsh.Art.new().make("caps",rule.cap)
				resource=MeshInstance3D.new()
				resource.mesh=cap_meshes[rule.source]
				resource.position=point
				resource.rotation.y=angle
				resource.scale=Vector3.ONE*1.35
				add_child(resource)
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
					if point==T.WOOD_SAMPLE: quest_prop("sample",site,1.4)
					place("Fern",point+Vector3(.87,0,.39).rotated(Vector3.UP,angle),.64,angle)
			sources.append([resource,remnant])
	if region in [1,Hex.BOG]: return
	if region==2:
		offset=Hex.SHIFT
		deep_gallery()
		offset=Vector3.ZERO
		return
	quest_prop("bench",place("items/i81",T.BENCH,1.,0.),1.66)
	barrier(T.BENCH+Vector3.UP*.51,Vector3(1.59,1.02,.82))
	place("Schist",Vector3(-49,0,-5),1.,0.)
	for z in [-6,-10]: brace(Vector3(-49,0,z),true)
	for j in 6:
		var p=Vector3(-17-j*4.6,-.14,-7.-sin(j)*1.3)
		place("Stone",p,1.7+.6*sin(j),j)
		barrier(p+Vector3.UP*.65,Vector3(2.3,1.3,2.1))
	for p in [Vector3(-44,0,15),Vector3(-53,0,21)]:
		place("items/i80",p,1.,-.69 if p.z==15 else 2.15)
		barrier(p+Vector3.UP*.68,Vector3(2.1,1.36,1.92))
	Marsh.new().approach(self)
	# Keep paired plinths apart and inside the rock rim, flanking the track.
	for p in [Vector3(-52,0,23),Vector3(-51,0,27),Vector3(-46,0,29),Vector3(-42,0,30)]:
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
		if paced and j%24==0: await get_tree().process_frame
		var p=Vector3(-57+fmod(j*6.79,22.),0,7.+fmod(j*3.23,32.))
		if absf(p.x)*.866+p.z*.5>57.: continue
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
		glow.position=offset+point
		glow.light_color=Color("74efda")
		glow.light_energy=2.1
		glow.omni_range=5.
		var dust=CPUParticles3D.new()
		add_child(dust)
		dust.position=offset+point-Vector3.UP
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

func deep_gallery():
	place("Schist",Vector3(-49,0,-15),1.,0.)
	barrier(Vector3(-49,4.2,-14.5),Vector3(8.,1.5,20.))
	for z in [-14,-18,-22]:
		var entry=Vector3(-49,0,z)
		place("items/i79",entry,1.24,0.)
		for side in [-1,1]:
			barrier(entry+Vector3(2*side,1.5,0),Vector3(.44,3.,.46))
	for j in range(4,14):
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
				mark_vault(roof)
				roof.rotation.y=0.1*sin(j)
				roof.scale*=Vector3(2.4,.51,1.25)
	place("Stone",Vector3(-44,0,-23),2.35,1.2)
	barrier(Vector3(-44,1.7,-23),Vector3(2.,3.4,2.))
	crosscut()
	abandoned_shift()
	for j in [0,1,5]:
		place("Stone",Vector3(-55+j*2,.1,-26),3.,j)
		barrier(Vector3(-55+j*2,1,-26),Vector3(2.,2.,2.))

func brace(p,rails=false,hot=false):
	place("items/i79" if rails else "HaulGate" if hot else "DriftFrame",p,1.24 if rails else 1.,0.)
	if not rails and visible_world:
		var lamp=OmniLight3D.new()
		add_child(lamp)
		lamp.position=p+Vector3(1.34,2.77,0)
		lamp.light_color=Color("ff993b" if hot else "82ddce")
		lamp.light_energy=1.5
		lamp.omni_range=7.
		lamp.distance_fade_enabled=true
		lamp.distance_fade_begin=16.
		lamp.distance_fade_length=6.
	for side in [-1,1]:
		barrier(p+Vector3(2*side,1.5,0),Vector3(.44,3.,.46))

func rim():
	var points=Hex.vertices(region)
	for side in 6:
		if paced and region==0: await get_tree().process_frame
		var start=points[side]
		var end=points[(side+1)%6]
		for j in 34:
			var v=start.lerp(end,(j+.5)/34.)
			var opening=false
			for link in Hex.LINKS:
				if region not in [link[0],link[1]]: continue
				var distance=v.distance_to(link[2])
				if distance>=link[3]: continue
				opening=true
				if region==link[0] and distance>link[4]:
					if link[1]==Hex.BOG:
						# Low, mossy shoulders break up the straight rock rim.
						var base=Vector3(v.x,elevation(v.x,v.y),v.y)
						var factor=1.6+.12*sin(j*4.)
						var stone=place("Stone",base,factor,j*1.42)
						if stone: stone.scale.y*=1.+.25*cos(3.*j)
						barrier(base+Vector3.UP*.94,Vector3(2.5,2.1,2.5))
						place("Alder" if j%2 else "Fir",base,1.+.19*sin(j),j*2.7)
					else: crag(Vector3(v.x,elevation(v.x,v.y),v.y),j)
				break
			if opening: continue
			var normal=(v-Hex.center(region)).normalized()
			var f=j+side*34
			var base=Vector3(v.x,elevation(v.x,v.y),v.y)
			var pos=base+Vector3(normal.x,0,normal.y)*(.96+.48*sin(f*1.67))
			if visible_world:
				var kind="RimeCrag"+str(j%2) if region==1 else "Stone"
				var basis=Basis(Vector3.UP,f*2.7).scaled(Vector3(1.,1.8+.51*sin(f*.44)+.35*cos(f*.17),1.)*(2.6+.43*cos(f*1.9)))
				batch_instance(kind,Transform3D(basis,pos),side)
			barrier(base+Vector3.UP*2.,Vector3(2.35,8.,2.35))
	flush_batches(78.)

func flush_batches(distance):
	for key in batches:
		var transforms=batches[key]
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=key[0]
		mesh.instance_count=transforms.size()
		for j in transforms.size(): mesh.set_instance_transform(j,transforms[j])
		var group=MultiMeshInstance3D.new()
		group.multimesh=mesh
		group.visibility_range_end=distance
		group.visibility_range_end_margin=3.
		add_child(group)
	for rock in templates.values(): rock.free()
	templates.clear()
	batches.clear()

var templates={}
var batches={}
func batch_instance(kind,pose,side):
	if not templates.has(kind):
		templates[kind]=scenery(kind)
	for part in templates[kind].find_children("*","MeshInstance3D",true,false):
		var key=[part.mesh,side]
		var transform_local=part.transform
		var node=part.get_parent()
		while node and node!=templates[kind]:
			transform_local=node.transform*transform_local
			node=node.get_parent()
		if not batches.has(key): batches[key]=[]
		batches[key].append(pose*transform_local)

func frost_garden():
	# Keep the approach from the south road and the tower path open.
	for prop in [
		["WinterStore",13.9,122.9,PI*.5,1.88,3.04,2.38],
		["WoodBay",23.5,123.1,PI,3.03,1.91,2.27],
		["Windbreak",25.5,120.8,-PI*.5,.45,7.53,2.32],
		["SnowSupplies",23.7,120.85,PI,1.96,1.42,.89],
		["FrostNursery",20.95,121.34,PI,2.46,.92,1.8],
		["Lapidary",17.35,121.1,PI,1.82,.86,1.21]]:
		var at=Vector3(prop[1],1.,prop[2])
		place(prop[0],at,1.,prop[3])
		barrier(at+Vector3.UP*prop[6]*.5,Vector3(prop[4],prop[6],prop[5]))
	if visible_world:
		for x in [17.35,20.95]:
			var glow=OmniLight3D.new()
			add_child(glow)
			glow.position=Vector3(x,3.,120.48)
			glow.light_color=Color("ffb65c" if x<19 else "74efff")
			glow.light_energy=1.5
			glow.omni_range=3.8
			glow.distance_fade_enabled=true
			glow.distance_fade_begin=22.

func snowfield():
	frost_garden()
	var tower=Vector3(Hex.SPIRE.x,elevation(Hex.SPIRE.x,Hex.SPIRE.y),Hex.SPIRE.y)
	var spire=place("Watchspire",tower,1.,-.28)
	if spire:
		for part in spire.find_children("*","MeshInstance3D",true,false): part.visibility_range_end=145.
	barrier(tower+Vector3.UP*7.,Vector3(6.7,17,6.7))
	for side in [-1,1]:
		barrier(tower+Vector3(3.43*side,3.,.45*side),Vector3(1.58,9.,2.34))
	for i in 168:
		if paced and i%20==0: await get_tree().process_frame
		var x=rng.randf_range(-57.,57.)
		var z=rng.randf_range(89.,174.)
		if absf(x)*.866+absf(z-2*Hex.H)*.5>55. or absf(x-6.*sin(z*.12))<4.: continue
		var point=Vector3(x,elevation(x,z)-.13,z)
		var fir=i%6!=0
		var scale_factor=rng.randf_range(.85,1.58) if fir else rng.randf_range(1.7,3.)
		var clearing=point.distance_to(tower)<8. or (absf(x-19.)<9. and absf(z-122.)<7.)
		if z>126 and z<155 and absf(x-Hex.SPIRE.x)<4.+sin(z*.42): clearing=true
		for home in Hex.SNOW_CLEARINGS+[Hex.FROST_PATROL]:
			if Vector2(x,z).distance_to(home)<8.: clearing=true
		for grove in T.WINTER_GROVES:
			if Vector2(x,z).distance_squared_to(grove)<12.25: clearing=true
		if clearing: continue
		place(("RimeFir" if fir else "RimeCrag")+str(i%2),point,scale_factor,i*2.32)
		var width=scale_factor*(.36 if fir else 1.8)
		barrier(point+Vector3.UP*1.5,Vector3(width,3.,width))

func tunnel():
	var path=Hex.TRAIL
	for i in range(1,path.size()):
		var distance=path[i-1].distance_to(path[i])
		for j in range(0,int(distance),2):
			if paced and j%10==0: await get_tree().process_frame
			var p=path[i-1].lerp(path[i],j/distance)
			if Hex.region(Vector3(p.x,0,p.y))!=region: continue
			var anchor=Vector3(p.x,0,p.y)
			if i==1 and j>2 and j%8==0: brace(anchor)
			if visible_world and i==2 and j==6:
				var lamp=OmniLight3D.new()
				add_child(lamp)
				lamp.position=anchor+Vector3(1.,2.35,0)
				lamp.light_color=Color("f8b96d") if region==0 else Color("65c7c7")
				lamp.omni_range=7.
				lamp.light_energy=1.6
			cave_roof(anchor,4.6)
			for side in [-1,1]:
				var v=p+Vector2(0,side*4.5) if i==2 else p+Vector2(side*(6.3 if (i==1 and j<4) or (i==3 and j>=4) else 4.5),0)
				if near_path(v,path,3.8): continue
				crag(Vector3(v.x,0,v.y),j)
	if region!=2: return
	for x in [-49,-65]:
		for side in [-1,0,1]:
			crag(Vector3(x+side*2.,0,-52 if x==-49 else -44),x+side)
	# Rejoin the end of the original north gallery through two natural galleries.
	var galleries=Hex.GALLERIES
	for x in range(-160,-55,3):
		if paced and x%2==0: await get_tree().process_frame
		# Preserve the old grid phase and extend only the vault's north wall.
		for z in range(-99 if absf(x-Hex.VAULT.x)<15. else -90,-5 if x<=-64 else -32,3):
			var p=Vector2(x,z)
			if x> -72 and z> -71 and p.distance_to(Hex.HALL)>15.: continue
			if z==-84 and x in [-76,-85]: continue
			var a=Vector3(x,elevation(x,z),z)
			var hot=p.distance_to(Hex.HALL)
			var pit=p.distance_to(Hex.PIT)
			var west=p.distance_to(Hex.CROSSCUT.back())
			var lower=west<12. or near_path(p,Hex.CROSSCUT,8.) or hot<15. or pit<12. or near_path(p,Hex.HAUL,8.)
			if z> -33 and not lower: continue
			var spur=lower or near_path(p,Hex.WINDING,9.5)
			var grotto=Vector2((x+120.)/8.7,(z+54.)/6.7).length()
			if grotto<1.6: spur=true
			var radial=p.distance_to(Hex.VAULT)
			var clear_radius=9.6+.75*sin(x*.52)+.53*cos(z*.74)
			var passage=near_path(p,Hex.DRIFT,4.4)
			if radial<13.9 or near_path(p,Hex.DRIFT,8.2): spur=true
			if spur or near_path(p,galleries,9.):
				cave_roof(a,6.1+2.6*(1.-smoothstep(5.,14.,hot))+.65*cos(x*.3)+2.4*(1.-smoothstep(3.,11.,radial)))
			if west<7.7 or near_path(p,Hex.CROSSCUT,4.7) or hot<11.2+.65*sin(x) or pit<7.6+.5*cos(z) or near_path(p,Hex.HAUL,4.35): continue
			if radial<clear_radius or passage: continue
			if grotto<1. or (absf(x+120.)<3.6 and z> -54 and z< -42): continue
			if near_path(p,galleries,5.1) or p.distance_to(Vector2(-90,-81))<8.: continue
			if near_path(p,Hex.WINDING,5.1) or p.distance_to(Vector2(-132,-54))<7.: continue
			if spur or near_path(p,galleries,9.5):
				crag(a,x+z)
				if visible_world and (x+z)%4!=0:
					var v=Vector3(cos(z*1.14),0,sin(x*.86))
					batch_instance("SlateBeds",Transform3D(Basis(Vector3.UP,x*.73).scaled(Vector3(1.,.88+.34*sin(z),1.)),a+v),int(x/16.))
	foundry()
	choir_vault()
	winding_house()
	flush_batches(38.)
	for i in range(1,galleries.size()-1):
		var point=galleries[i]
		var pos=Vector3(point.x,elevation(point.x,point.y),point.y)
		brace(pos)
		if visible_world:
			var glow=OmniLight3D.new()
			add_child(glow)
			glow.position=pos+Vector3.UP*2.6
			glow.light_color=Color("79bbb6")
			glow.omni_range=12.
			glow.light_energy=.68
			glow.distance_fade_enabled=true
			glow.distance_fade_begin=18.
			glow.distance_fade_length=8.
		if i%2:
			place("OreCart",pos+Vector3.RIGHT*3.,1.,.73*i)
			barrier(pos+Vector3(3,.6,0),Vector3(1.35,1.2,1.5))

func near_path(v,path,width):
	for i in range(1,path.size()):
		if Geometry2D.get_closest_point_to_segment(v,path[i-1],path[i]).distance_to(v)<width: return true
	return false

func crag(p,i):
	var rock=place("Stone",p,2.95+.19*sin(i),i*1.42)
	if rock: rock.scale*=Vector3(.69,2.6,.69)
	barrier(p+Vector3.UP*2.,Vector3(3.35,6.,3.35))

func mark_vault(roof):
	for part in roof.find_children("*","MeshInstance3D",true,false): part.set_meta("roof",true)

func cave_roof(p,h):
	var roof=place("Stone",p+Vector3.UP*h,3.8,p.z*.33)
	if roof: mark_vault(roof)
	if roof: roof.scale*=Vector3(1.9,.31,1.95)
	barrier(p+Vector3.UP*h,Vector3(5.,1.,5.))

var ceilings=[]
var cut_shader=Shader.new()
func install_cutaway(part):
	if ceilings.is_empty():
		cut_shader.code="""shader_type spatial;
		render_mode cull_disabled;
		uniform vec4 tint : source_color;
		uniform vec3 eye_target;
		varying vec3 world;
		void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
		void fragment(){
			vec3 line=CAMERA_POSITION_WORLD-eye_target;
			float t=dot(world-eye_target,line)/max(dot(line,line),0.01);
			float radius=distance(world,eye_target+line*clamp(t,0.,1.));
			if(world.y>3.1 && t>0. && t<1.12 && radius<1.65) discard;
			ALBEDO=tint.rgb;
			ROUGHNESS=.88;
		}"""
	for i in part.mesh.get_surface_count():
		var mat=ShaderMaterial.new()
		mat.shader=cut_shader
		mat.set_shader_parameter("tint",part.get_active_material(i).albedo_color)
		part.set_surface_override_material(i,mat)
		ceilings.append(mat)

var seal
var gate_open=false

func court_lamp(p):
	place("CourtLamp",p,1.,0.)
	barrier(p+Vector3.UP*.73,Vector3(.63,1.52,.63))
	beacon(p+Vector3.UP*1.04,Color("ffb065"),3.65)

func forest_court():
	var bell=Hex.MEMORIAL
	var desk=Hex.LETTER
	var monument=place("ReturnBell",bell,1.,0.)
	if monument:
		# Keep the badge in front of the lintel even at interaction distance.
		var anchor=Node3D.new()
		monument.add_child(anchor)
		anchor.position=Vector3.BACK*1.03
		quest_prop("bell",anchor,3.32)
	barrier(bell+Vector3.UP*1.92,Vector3(2.52,4.,1.83))
	beacon(bell+Vector3(0,1.76,1.15),Color("ffc478"),5.4)
	quest_prop("letter",place("Ledger",desk,.95,0.),1.92)
	barrier(desk+Vector3.UP*.65,Vector3(1.17,1.38,.93))
	var arch=desk+Vector3.FORWARD*1.63
	place("ArchiveArch",arch,1.,0.)
	barrier(arch+Vector3.UP*1.18,Vector3(4.34,2.4,.93))
	barrier(arch+Vector3.UP*3.59,Vector3(4.1,2.4,.65),false)
	beacon(arch+Vector3(0,3.2,.88),Color("72ebde"),5.5)
	beacon(desk+Vector3(0,1.93,.48),Color("ffe0a6"),2.8)
	for side in [-1,1]:
		var seat=bell+Vector3(side*3.53,0,-1.28)
		place("PilgrimSeat",seat,1.,-side*PI/2)
		barrier(seat+Vector3.UP*.5,Vector3(.76,1.05,2.54))
		for center in [bell,desk]:
			var wall=center+Vector3(side*2.15,-.11,-3.18)
			place("BrokenRampart" if center==bell else "Remnant",wall,.82,PI if side>0 else 0.)
			barrier(wall+Vector3.UP*.95,Vector3(3.84,2.04,.76))
			court_lamp(center+Vector3(side*2.13,0,3.26))
			for j in 4:
				var patch=center+Vector3(side*(2.5+.5*j),0,-2.61+.28*sin(2.*j))
				place("Fern",patch,1.1+.23*j,j*side)
			place("Stone",center+Vector3(side*2.32,-.17,-2.33),.75,side)
		var column=desk+Vector3(side*3.38,0,-.4)
		var pillar=place("Pillar",column,.77,0.)
		var h=.53 if side<0 else .86
		if pillar: pillar.scale.y*=h
		barrier(column+Vector3.UP*1.7*h,Vector3(1.14,3.4*h,1.14))
		var root=bell+Vector3(8.+side*1.94,0,-.56)
		court_lamp(root)
		place("Fern",root+Vector3(.42,0,-.37),1.4,side)
	for spec in [[-5.7,-1.6,1.13],[-4.8,5.6,1.24],[3.6,-5.7,1.36],[8.,-6.46,1.12],[12.4,-5.9,1.32],[20.92,-3.8,1.4],[21.,5.8,1.05],[8.,6.1,1.12]]:
		var tree=bell+Vector3(spec[0],0,spec[1])
		tree.y=elevation(tree.x,tree.z)-.07
		place("AshSnag",tree,spec[2],spec[0])
		barrier(tree+Vector3.UP*1.65,Vector3(.54*spec[2],3.4,.54*spec[2]))
		for j in 3:
			var fern=tree+Vector3(.93,0,0).rotated(Vector3.UP,spec[0]+j*1.86)
			fern.y=elevation(fern.x,fern.z)
			place("Fern",fern,.85+j*.18,j+spec[0])

func sanctum():
	forest_court()
	# Three successive postal courts, their colonnades broken by roots.
	for side in [-1,1]:
		for j in 6:
			crag(Vector3(side*(4.8+.65*j),0,-62.-j*2.7),j)
		for z in [-93,-122,-144]:
			var snag=Vector3(side*5.,0,z+10.*side)
			snag.y=elevation(snag.x,snag.z)
			place("AshSnag",snag,1.22,z*.7)
			barrier(snag+Vector3.UP*2,Vector3(.66,4,.66))
			if visible_world:
				var ember=OmniLight3D.new()
				add_child(ember)
				ember.position=snag+Vector3(0,1.1,.4)
				ember.light_color=Color("78e6d5")
				ember.light_energy=1.1
				ember.omni_range=4.3
			for j in 5:
				if (j+z+side)%5==0 or (side==1 and z==-122 and j>2): continue
				var x=side*7.
				var depth=z+j*3.-6.
				var p=Vector3(x,elevation(x,depth),depth)
				var h=.42 if (j+side+z)%3==0 else 1.
				p.x*=1.34 if z==-144 else 1.14
				var pillar=place("Pillar",p,1,PI*j/3.)
				if pillar: pillar.scale.y=h
				barrier(p+Vector3.UP*2*h,Vector3(1.48,4*h,1.48))
				place("Fern",p+Vector3(side*.87,0,.68),1.45,j)
			for j in 3:
				var p=Vector3(side*12.,0,z+4.9*(j-1))
				p.y=elevation(p.x,p.z)-.23
				place("BrokenRampart" if j==1 else "Remnant",p,1.,PI/2*side)
				barrier(p+Vector3.UP,Vector3(.92,2.1,4.88))
			if z==-122 and side==1:
				place("AshSnag",Vector3(7,2,-118),1.6,.6)
				barrier(Vector3(7,4,-118),Vector3(.88,4,.88))
			if paced: await get_tree().process_frame
		for i in 106:
			var p=Vector3(side*rng.randf_range(15.,54.),0,rng.randf_range(-164.,-78.))
			if not Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),Hex.vertices(3)): continue
			p.y=elevation(p.x,p.z)-.12
			var kind=["AshSnag","AshSnag","Stone","Fern","Fern"][i%5]
			var scale_factor=rng.randf_range(.85,1.32)
			if Hex.court_distance(Vector2(p.x,p.z))<8.5: continue
			place(kind,p,scale_factor,i)
			if i%5<3:
				var w=1.48 if kind=="Stone" else .62
				barrier(p+Vector3.UP,Vector3(w,2,w))
			if paced and i%20==0: await get_tree().process_frame
	place("Procession",Vector3(0,1.24,-115.3),1,0)
	var keep=place("HighPassage",Vector3(0,elevation(0,-156),-156),1,0)
	if keep:
		for part in keep.find_children("*","MeshInstance3D",true,false): part.visibility_range_end=120.
	for side in [-1,1]:
		barrier(Vector3(side*5.7,9,-164),Vector3(6.6,17,17))
		barrier(Vector3(side*14,9,-158),Vector3(11,17,5))
		barrier(Vector3(side*11,9,-163),Vector3(6.3,17,6.3))
		for j in 4:
			crag(Vector3(4.5*side,4,-172.-j*1.45),j+side)
		for j in 5:
			var x=side*(8.+j*3.3)
			crag(Vector3(x,elevation(x,-170),-170+.45*cos(j)),j)
		for z in [-159,-166,-173]:
			beacon(Vector3(side*2.15,6.6,z),Color("ffb473"),5.8)
	for side in [-1,1]:
		for x in [6.4,19.]:
			barrier(Vector3(x*side,9,-156),Vector3(6.7,18,6.7))
	flush_batches(46.)

var prepared_grass
static func grass_surface():
	var blades=SurfaceTool.new()
	blades.begin(Mesh.PRIMITIVE_TRIANGLES)
	var random=RandomNumberGenerator.new()
	random.seed=441
	for i in 14500:
		var x=random.randf_range(-58,48)
		var z=random.randf_range(-48,48)
		if z>44 or (x< -43 and z< -4) or absf(x)*.866+absf(z)*.5>57.: continue
		if x< -44 and z< -4 and z> -26: continue
		if (x< -11 and abs(z)<1.5) or (abs(x+49)<1.6 and z<32) or (z>5 and z<34 and abs(x-23.-sin(z*.46))<1.2): continue
		if abs(x-.63*sin(z*.38))<2.1 or Vector2(x,z).length()<5.8 or Vector2(x-19,z-3).length()<6: continue
		if abs(x)<7 and abs(z)<11 and abs(z-9*round(z/9.))<1.2: continue
		var height=random.randf_range(.085,.29)*(1.+.45*sin(x*1.4)*cos(z*.7))
		if below_ground(x,z) or (x< -2 and absf(z-mine_road(x))<1.46): continue
		var pt=Vector3(x,elevation(x,z),z)
		for j in 5:
			var dir=Vector3.RIGHT.rotated(Vector3.UP,j*2.4+x)
			for offset in [dir*.09,dir*.15,dir*.25+Vector3.UP*height]:
				blades.set_uv(Vector2(offset.y,0))
				blades.add_vertex(pt+offset)
	return blades

static func prepare_surfaces(id):
	return [land_surface(id), grass_surface() if id==0 else null]

func beacon(at,tint,radius):
	if not visible_world: return
	var light=OmniLight3D.new()
	light.position=at
	light.light_color=tint
	light.light_energy=1.65
	light.omni_range=radius
	light.distance_fade_enabled=true
	light.distance_fade_begin=16.
	light.distance_fade_length=7.
	add_child(light)

func ledger(index):
	var p=Hex.RECORDS[index]
	quest_prop("record"+str(index),place("Ledger",p,1.,0.),1.86)
	barrier(p+Vector3.UP*.65,Vector3(1.05,1.3,.81))
	beacon(p+Vector3.UP*2.,Color("ffd685"),5.)

func choir_vault():
	# Two choirs of tilted crystals. Leave the southern approach and the inner ring clear.
	for i in 14:
		var az=1.99+i*.416
		var distance=7.06+.55*sin(az*5.)
		var v=Hex.VAULT+Vector2.from_angle(az)*distance
		var p=Vector3(v.x,elevation(v.x,v.y)-.23,v.y)
		var size=.59+.59*(.5+.5*cos(i*2.7))
		var variant=int(i%5 in [0,1])
		place("Choir%d"%variant,p,size,az+.76*i)
		barrier(p+Vector3.UP*1.65,Vector3(2.42*size,3.54,2.42*size))
		if i in [1,5,9]:
			beacon(p+Vector3.UP*2.2-Vector3(cos(az),0,sin(az))*1.6,Color("be94fb" if variant else "61eff2"),8.)
	for site in [Vector3(-110,1.52,-89),Vector3(-112,.52,-88),Vector3(-106,.43,-84),Vector3(-111,.36,-77),Vector3(-106,.28,-74)]:
		var p=Vector3(site.x,elevation(site.x,site.z)-.12,site.z)
		place("Choir1" if site.y>1. else "Choir0",p,site.y,site.x)
		barrier(p+Vector3.UP*site.y,Vector3(2.2,3.,2.2)*site.y)
	beacon(Vector3(-110,2,-86),Color("ab91fa"),7.)

func winding_house():
	# Flush incline from the lowest bank to the deck, independent of movement settings.
	place("PierApproach",Vector3(-120,-1.32,-45.77),1.,0.)
	var ramp=barrier(Vector3(-120,-1.16,-47.02),Vector3(1.7,.1,2.54),false)
	ramp.rotation.x=atan(.168)
	place("GaugePier",Vector3(-120,-1.,-48.4),1.,0.)
	barrier(Vector3(-120,-1.03,-49.7),Vector3(2.07,.26,2.85),false)
	for j in 9:
		var a=j*.48+.14
		var p=Vector3(-120+6.6*cos(a),0,-54-5.1*sin(a))
		p.y=elevation(p.x,p.z)-.23
		place("Stone",p,.67+.18*sin(9*a),a)
		if j%3==0:
			place("BlueDruse",p,.59,a)
			beacon(p+Vector3.UP,Color("54c9de"),5.)
	if visible_world:
		var pool=MeshInstance3D.new()
		var surface=PlaneMesh.new()
		surface.size=Vector2(14.,11.)
		pool.mesh=surface
		pool.position=Vector3(-120,-1.22,-54)
		var water=ShaderMaterial.new()
		water.shader=Shader.new()
		water.shader.code="""shader_type spatial;
		void fragment(){
			vec2 p=UV*vec2(14.,11.);
			float r=length(p-vec2(4.,4.));
			float wave=sin(p.x*4.+sin(p.y*6.+TIME))+sin(12.*r-2.*TIME)/(1.+r);
			NORMAL=normalize(NORMAL+.055*vec3(wave,0.,cos(p.y*9.+TIME)));
			ALBEDO=vec3(.02,.24,.28);
			EMISSION=vec3(.01,.09,.115)*(1.+.45*wave);
			ROUGHNESS=.21;
			ALPHA=.77;
		}"""
		pool.material_override=water
		add_child(pool)
	for j in 5:
		var p=Vector3(-132,-.85,-62.+j*3.9)
		place("PitRails",p,1.,0.)
	for j in 4:
		place("PitRails",Vector3(-129.+j*3.9,-.85,-65),1.,PI/2)
	var winch=Vector3(-136,-.85,-55)
	place("ChainWinch",winch,1.,PI/2)
	barrier(winch+Vector3.UP*2.5,Vector3(2.8,5.6,4.))
	place("OreCart",Vector3(-132,-.72,-57),1.,0.)
	barrier(Vector3(-132,-.12,-57),Vector3(1.4,1.2,1.7))
	for v in [Vector2(-129,-60),Vector2(-135,-45),Vector2(-123,-39),Vector2(-111,-45),Vector2(-116,-62)]:
		var p=Vector3(v.x,elevation(v.x,v.y),v.y)
		place("BlueDruse",p,.83,v.x)
		barrier(p+Vector3.UP*.88,Vector3(1.45,2.,1.43))
		beacon(p+Vector3.UP*1.9,Color("4fc4df"),7.)
	for x in [-125,-116]:
		beacon(Vector3(x,2.,-66),Color("ffac67"),8.)
		beacon(Vector3(x,2.,-43),Color("80bdff"),8.)
	beacon(winch+Vector3(2.,2.85,0),Color("ffb052"),9.)
	ledger(0)

var wreck
func castle_square():
	wreck=preload("res://scripts/wreck.gd").new()
	add_child(wreck)
	wreck.build(self)
	# Two arcades frame a processional avenue. Keep the centre free for combat.
	var center=Vector3(0,4.06,-234)
	place("CourierMonument",center,1.,0.)
	barrier(center+Vector3.UP*1.4,Vector3(5.36,3.2,5.36))
	beacon(center+Vector3(0,5.,-1.),Color("ffc278"),10.)
	for side in [-1,1]:
		for j in 10:
			var z=-179.-j*2.12
			var x=side*(4.4+.12*j*j)
			crag(Vector3(x,4.06,z),j)
		for j in 8:
			var z=-213.-j*5.2
			if j in ([1,5] if side<0 else [3,4]): continue
			var p=Vector3(side*20,4.06,z)
			place("BellWalk",p,1.,side*PI/2)
			for sign_value in [-1,1]:
				barrier(p+Vector3(0,3,sign_value*2.6),Vector3(1.18,7.,1.22))
			if j%2==0: beacon(p+Vector3(-side,4.,0),Color("e59062"),8.)
		if paced: await get_tree().process_frame
		for j in 12:
			var z=-208.-j*5.2
			var x=side*(30.+.4*sin(j))
			var p=Vector3(x,elevation(x,z),z)
			place("BrokenRampart" if j%3 else "Remnant",p,1.,side*PI/2)
			barrier(p+Vector3.UP,Vector3(1.,2.2,4.8))
			if j%3==0:
				place("AshSnag",p+Vector3(-side*2.,0,0),1.25,z)
				barrier(p+Vector3(-side*2.,2.,0),Vector3(.82,4.,.82))
		for z in [-208,-255,-266]:
			var x=side*(10. if z!=-255 else 16.)
			var p=Vector3(x,elevation(x,z),z)
			place("Pillar",p,1.32,0.)
			barrier(p+Vector3.UP*2,Vector3(2.,4.,2.))
		if paced: await get_tree().process_frame
		for j in 62:
			var x=side*rng.randf_range(31.,55.)
			var z=rng.randf_range(-278.,-189.)
			if not Geometry2D.is_point_in_polygon(Vector2(x,z),Hex.vertices(4)): continue
			var p=Vector3(x,elevation(x,z)-.23,z)
			if j%4==0:
				place("AshSnag",p,1.5,j)
				barrier(p+Vector3.UP*2,Vector3(.9,4,.9))
			else: crag(p,j)
			if paced and j%16==0: await get_tree().process_frame
		for j in 38:
			var z=rng.randf_range(-253.,-206.)
			var x=side*rng.randf_range(16.,29.)
			if abs(z+234.)<3.8: continue
			place("Fern",Vector3(x,elevation(x,z),z),rng.randf_range(.65,1.32),j)
	ledger(1)
	quest_prop("record2",place("MailChest",Hex.RECORDS[2],.85,0.),1.4)
	barrier(Hex.RECORDS[2]+Vector3.UP*.37,Vector3(.86,.74,1.07))
	var palace=place("MourningKeep",Vector3(0,5.86,-275),1.,0.)
	if palace:
		for mesh in palace.find_children("*","MeshInstance3D",true,false): mesh.visibility_range_end=118.
	barrier(Vector3(0,13,-279),Vector3(40,20,10))
	for side in [-1,1]:
		for x in [6.4,19.]: barrier(Vector3(x*side,13,-275),Vector3(6.7,18,6.7))
	flush_batches(46.)

func foundry():
	brace(Vector3(-132,elevation(-132,-35),-35),false,true)
	for v in [Vector2(-128,-23.7),Vector2(-123,-30.3),Vector2(-120,-21.7),Vector2(-83,-15.7),Vector2(-145,-32.7),Vector2(-150,-38.3)]:
		var ore=Vector3(v.x,elevation(v.x,v.y),v.y)
		for j in 3:
			place("Stone",ore+Vector3((j-1)*.46,.06,j*.1),.68 if j==1 else .43,j+v.x)
		barrier(ore+Vector3.UP*.43,Vector3(1.62,.86,1.04))
	quest_prop("foundry",place("Bloomery",Hex.FURNACE,1.,0.),5.2)
	barrier(Hex.FURNACE+Vector3.UP*2.35,Vector3(4.5,5.,4.46))
	barrier(Hex.FURNACE+Vector3(0,.4,2.48),Vector3(1.34,1.,.64))
	for v in [Vector2(-127,-22),Vector2(-119,-27),Vector2(-145,-40),Vector2(-102,-15.1),Vector2(-87,-26)]:
		var p=Vector3(v.x,elevation(v.x,v.y),v.y)
		place("OreCart",p,1.,v.x*.79)
		barrier(p+Vector3.UP*.6,Vector3(1.5,1.2,1.5))
	for v in [Vector2(-152,-34),Vector2(-76,-16)]:
		var p=Vector3(v.x,elevation(v.x,v.y),v.y)
		place("ChainWinch",p,1.,.5)
		barrier(p+Vector3.UP,Vector3(1.6,2.,1.6))
	var floor_point=Hex.FURNACE+Vector3(0,.026,3)
	place("SlagFloor",floor_point,1.,0.)
	place("PitBellows",floor_point+Vector3(-4.,0,-3.),1.,-PI/2)
	barrier(floor_point+Vector3(-4.,.77,-3.),Vector3(2.4,1.56,1.54))
	place("AnvilBlock",floor_point+Vector3(3.65,0,-1.3),1.,-.37)
	barrier(floor_point+Vector3(3.65,.55,-1.3),Vector3(1.4,1.1,1.15))
	for v in [Vector2(-86,-18),Vector2(-84,-17),Vector2(-76,-24),Vector2(-96,-23),Vector2(-134,-37)]:
		var p=Vector3(v.x,elevation(v.x,v.y),v.y)
		place("ScrapBin",p,1.,sin(v.x)*.24)
		barrier(p+Vector3.UP*.39,Vector3(1.7,.8,1.25))
	industrial_works()
	if not visible_world: return
	for road in [Hex.HAUL,Hex.CROSSCUT]:
		for i in range(1,road.size()):
			var delta=road[i]-road[i-1]
			var count=maxi(1,roundi(delta.length()/3.9))
			for j in count:
				var pos=road[i-1].lerp(road[i],(j+.5)/count)
				place("PitRails",Vector3(pos.x,elevation(pos.x,pos.y)+.015,pos.y),delta.length()/(3.9*count),atan2(delta.x,delta.y))

func industrial_works():
	# Uprights straddle the tramway. Keep the centre line free for ore carts.
	for mark in [Vector2(-139,-35),Vector2(-116,-24),Vector2(-108,-19),Vector2(-98,-18),Vector2(-91,-22)]:
		var p=Vector3(mark.x,elevation(mark.x,mark.y),mark.y)
		place("GoblinShoring",p,1.,PI/2)
		for side in [-1,1]:
			barrier(p+Vector3(0,1.8,side*2.42),Vector3(.41,5.,.41))
	for mark in [Vector2(-148,-31),Vector2(-124,-20),Vector2(-104,-20),Vector2(-80,-14)]:
		var p=Vector3(mark.x,elevation(mark.x,mark.y),mark.y)
		place("LogStage",p,1.,0.)
		barrier(p+Vector3.UP*.49,Vector3(3.82,1.,1.98))
	var heat
	if visible_world:
		heat=preload("res://scripts/pit_fire.gd").new()
		add_child(heat)
		heat.kindle(Hex.FURNACE+Vector3(0,1.45,2.24),.83,3.8)
	# Positions of actual burning fuel, independent of the wooden shoring.
	for row in [
		["PitchStake",2.,.52,2.15,.62,[Vector2(-130,-38),Vector2(-141,-33),Vector2(-126,-29),Vector2(-113,-24),Vector2(-96,-17),Vector2(-88,-20)]],
		["CinderBasket",1.14,.75,2.8,.87,[Vector2(-137,-37),Vector2(-151,-36),Vector2(-121,-27),Vector2(-106,-16),Vector2(-93,-24),Vector2(-78,-25)]],
		["ShiftHearth",.35,.72,2.65,1.54,[Vector2(-148,-39),Vector2(-122,-22),Vector2(-83,-14)]]]:
		for v in row[5]:
			var p=Vector3(v.x,elevation(v.x,v.y),v.y)
			place(row[0],p,1.,v.x*.72)
			barrier(p+Vector3.UP*.65,Vector3(row[4],1.6,row[4]))
			if heat: heat.kindle(p+Vector3.UP*row[1],row[2],row[3])
