extends RefCounted

const Hex=preload("res://scripts/hex.gd")
const Art=preload("res://scripts/marsh_art.gd")
const RADII=[9.,12.,14.]
const DECKS=[[Vector2(-85,60),-PI/4,13],[Vector2(-118,62),.82,16],[Vector2(-131,91),1.2,9]]
var meshes={}
var chunk

static func distance_to_trail(p):
	var best=INF
	for path in Hex.BOG_TRAILS:
		for i in range(1,path.size()):
			best=minf(best,p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,path[i-1],path[i])))
	return sqrt(best)

static func clearing(p):
	var d=INF
	for i in Hex.BOG_CAMPS.size(): d=minf(d,p.distance_to(Hex.BOG_CAMPS[i])-RADII[i])
	return d

# Water lies on the walkable surface. The planks are a thin skin on the same
# level collision strip, so feet, paths and ground warnings agree at the ends.
static func height(p,lane=-1.):
	if lane<0.: lane=distance_to_trail(p)
	var inland=smoothstep(0.,3.,clearing(p))*smoothstep(3.,10.,p.distance_to(Hex.BOG_GATE))
	var noise=.24*sin(.24*p.x+.16*p.y)+.26*cos(.35*p.y-.14*p.x)+.14*sin(.41*p.x)
	for span in DECKS:
		var d=p.distance_squared_to(span[0])
		if d<90.: noise-=.72*(1.-d/90.)
	return maxf(-.11,noise+.11)*inland*smoothstep(1.55,3.8,lane)

# Both meshes sample the same damp track in world coordinates. At the seam
# the contribution of either biome's native ground is zero across the opening.
static func blend_bank(mat,coords):
	var fragment="""
		vec2 bank_pos=BANK_COORDS-crossing;
		float dist=length(bank_pos);
		if(dist<17.0){
			float along=dot(bank_pos,vec2(-.8660254,.5));
			float fleck=noise(bank_pos*1.41)*.37+noise(bank_pos*6.8)*.21+noise(bank_pos*.38)*.42;
			float soil=smoothstep(-7.,9.,along+5.*(fleck-.5));
			float lane=abs(bank_pos.x+smoothstep(-2.,4.,bank_pos.y)*bank_pos.y*1.14+.43*sin(bank_pos.y*.67));
			float tread=1.-smoothstep(.48,1.66,lane+.95*(fleck-.5));
			vec3 mossy=mix(vec3(.135,.234,.071),vec3(.09,.13,.039),soil);
			vec3 loam=mix(vec3(.34,.21,.115),vec3(.164,.089,.036),soil);
			vec3 bank=mix(mossy,loam,tread)*(.46+fleck);
			float pool=smoothstep(.57,.74,noise(bank_pos*vec2(.81,.57))+.25*(fleck-.5))*smoothstep(-5.,3.,along);
			bank=mix(bank,vec3(.033,.117,.092)*(.65+.47*fleck),pool);
			float fade=1.-smoothstep(6.,16.,dist+2.*(fleck-.5));
			ALBEDO=mix(ALBEDO,bank,fade);
			ROUGHNESS=mix(ROUGHNESS,.92-.26*soil-.44*pool,fade);
		}
	}"""
	mat.shader.code=mat.shader.code.trim_suffix("}").replace("void fragment()", "uniform vec2 crossing;\nvoid fragment()")+fragment.replace("BANK_COORDS",coords)
	mat.set_shader_parameter("crossing",Hex.BOG_GATE)

static func ground():
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
	varying vec3 p;
	void vertex(){p=VERTEX;}
	float hash(vec2 v){return fract(sin(dot(v,vec2(12.9898,78.233)))*4375.55);}
	float noise(vec2 v){
		vec2 f=smoothstep(vec2(0.),vec2(1.),fract(v));vec2 i=floor(v);
		return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
	void fragment(){
		float n=noise(p.xz*.6)*.46+noise(p.xz*2.9)*.3+noise(p.xz*17.)*.24;
		float moss=smoothstep(.22,.85,n+.3*p.y);
		float wet=1.-smoothstep(-.104,-.055,p.y+.026*(n-.5));
		float path=1.-smoothstep(.21,.41,COLOR.r+.26*(n-.5));
		vec3 soil=mix(vec3(.051,.055,.022),vec3(.183,.235,.052),moss);
		float rut=1.-smoothstep(.01,.035,abs(COLOR.r-.103+.02*sin(p.z)));
		vec3 mud=vec3(.26,.143,.065)*(.28+1.02*n-.23*rut);
		float wave=noise(vec2(p.x*1.1,p.z*6.)+vec2(.13,.25)*TIME);
		vec3 pool=mix(vec3(.012,.065,.057),vec3(.084,.27,.25),wave*.6+n*.32);
		ALBEDO=mix(mix(soil,mud,path),pool,wet);
		ROUGHNESS=mix(.92,.26,wet);
	}"""
	blend_bank(mat,"p.xz")
	return mat

func prop(kind,p,angle=0.,scale=1.,size=Vector3.ZERO,dy=0.):
	var pos=Vector3(p.x,height(p) if chunk.region==Hex.BOG else 0.,p.y)+Vector3.UP*dy
	if size!=Vector3.ZERO:
		var extent=size*scale
		chunk.barrier(pos+Vector3.UP*(extent.y*.5-.08),extent+Vector3.UP*.16)
	if not chunk.visible_world: return
	if not meshes.has(kind): meshes[kind]=Art.new().make(kind)
	var mesh=meshes[kind]
	var pose=Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*scale),pos)
	if kind in ["tree","snag","tent","cart","stakes","pile"]:
		var part=MeshInstance3D.new()
		part.mesh=mesh
		part.transform=pose
		part.visibility_range_end=57.
		chunk.add_child(part)
		chunk.register_proxy(part,kind in ["tree","snag"])
		if kind in ["tree","snag"]: chunk.trees.append(part)
	else:
		var key=[mesh,Vector2i((p/27.).floor())]
		if not chunk.batches.has(key): chunk.batches[key]=[]
		chunk.batches[key].append(pose)

func approach(terrain):
	chunk=terrain
	prop("cart",Vector2(-45,22),.12,1.,Vector3(1.94,1.64,2.7))
	prop("pile",Vector2(-45,19),0.,.78,Vector3(2.,2.,1.))
	# Keep the old camp, then let the track tighten between the trunks.
	for row in [[-52.5,24.6],[-46.7,25.9],[-51.6,29.3],[-46.9,31.8],[-44.9,35.8]]:
		var p=Vector2(row[0],row[1])
		prop("tree" if p.y>28. else "snag",p,p.y,.92,Vector3(1.,4.,1.))
	prop("log",Vector2(-45.8,30.9),0.,.77,Vector3(3.7,.69,.58))
	prop("rock",Vector2(-50.65,29.9),0.,.87,Vector3(1.37,.68,1.25))
	banks()

func banks():
	# Continue both understoreys through the crossing. Sample the same bank
	# on either side, with each patch owned by exactly one streamed hex.
	if not chunk.visible_world: return
	var rng=RandomNumberGenerator.new()
	rng.seed=4178
	for i in 180:
		var y=rng.randf_range(-10.,7.5)
		var x=(1 if i%2 else -1)*rng.randf_range(1.38,6.)-maxf(0.,y)*1.14
		var p=Hex.BOG_GATE+Vector2(x,y)
		var scale=rng.randf_range(.6,1.24)
		if Hex.region(Vector3(p.x,0,p.y))!=chunk.region: continue
		if i%6==1:
			var h=height(p) if chunk.region==Hex.BOG else 0.
			chunk.place("Fern",Vector3(p.x,h,p.y),scale,i)
		else:
			prop("reeds" if y> -4. and i%3==0 else "grass",p,i,scale)

func camp(index):
	var c=Hex.BOG_CAMPS[index]
	var radius=RADII[index]
	var rack=Vector3(2.,2.,1.)
	for side in [-1,1]:
		prop("pile",c+Vector2(side*(radius-2),2 if index==0 else -2),0.,.89,rack)
		if index>0:
			prop("cart",c+Vector2(side*(radius-3.6),3 if side==1 else 2),0.,1.,Vector3(1.98,1.76,2.75))
			prop("cask",c+Vector2(side*7.7,-3.6),0.,1.,Vector3(1.,1.3,1.))
			for j in 3:
				prop("pile",c+Vector2(side*(1.55+j*2.1),radius-3),0.,1.,rack)
				var platform=c+Vector2(side*(1.55+j*2.1),radius-3)
				for k in range(-2,3):
					prop("plank",platform+Vector2(0,k*.35),0.,.81,Vector3.ZERO,-.006)
	for j in index+1:
		var x=(j-index*.5)*4.6
		prop("tent",c+Vector2(x,-radius+2.7),0.,1.,Vector3(3.35,2.55,2.))
		if index==2: prop("pile",c+Vector2(x,-9),0.,1.,rack)
	for j in (2 if index==2 else 1):
		var hearth=c+Vector2(1. if j else 0.,4.3 if j else -3.32)
		prop("fire",hearth,0.,1.,Vector3(1.3,.57,1.3))
		chunk.beacon(Vector3(hearth.x,1.,hearth.y),Color("ff7e33"),6.)
	if index==2:
		for j in range(-4,5):
			for side in [-1,1]:
				if abs(j) in [2,3]: prop("stakes",c+Vector2(j*2.48,side*13),0.,1.,Vector3(2.48,2.,.38))
				if abs(j) in [2,3] and not (j==-3 and side==1): prop("stakes",c+Vector2(side*12,j*2.48),PI*.5,1.,Vector3(.38,2.,2.48))

func build(terrain):
	chunk=terrain
	banks()
	for row in [[-51.2,32.4],[-46.8,38.2],[-54.9,34.2],[-52.,40.2]]:
		prop("tree",Vector2(row[0],row[1]),row[1],1.,Vector3(1.,4.,1.))
	prop("rock",Vector2(-47.5,36.4),0.,1.22,Vector3(1.3,.65,1.26))
	prop("log",Vector2(-53.,32.),0.,.84,Vector3(3.7,.69,.58))
	for i in Hex.BOG_CAMPS.size(): camp(i)
	for span in DECKS:
		for j in range(-span[2],span[2]+1):
			var p=span[0]+Vector2.DOWN.rotated(-span[1])*j*.431
			prop("plank",p,span[1]+.014*sin(j),1.,Vector3.ZERO,-.008)
			if abs(j)%5==0:
				for side in [-1.,1.]:
					prop("cask",p+Vector2.RIGHT.rotated(-span[1])*1.31*side,0.,.29)
	var rng=RandomNumberGenerator.new()
	rng.seed=57327
	var border=Hex.vertices(Hex.BOG)
	var obstacles=chunk.sites.filter(func(site): return Hex.region(site[1])==Hex.BOG).map(func(site): return Vector2(site[1].x,site[1].z))
	for j in 2450:
		if chunk.paced and j%250==0: await chunk.get_tree().process_frame
		var p=Hex.center(Hex.BOG)+Vector2(rng.randf_range(-63,63),rng.randf_range(-55,55))
		var angle=rng.randf_range(-PI,PI)
		var scale=rng.randf_range(.73,1.26)
		if not Geometry2D.is_point_in_polygon(p,border) or clearing(p)<1.9 or p.distance_to(Hex.BOG_GATE)<5.: continue
		var d=distance_to_trail(p)
		if d<2.45:
			if d>1.91 and chunk.visible_world: prop("grass",p,angle,scale)
			continue
		var y=height(p,d)
		if j<650 and d>4.:
			if obstacles.any(func(v): return p.distance_squared_to(v)<15.): continue
			obstacles.append(p)
			if j%8==0: prop("log",p,0.,scale,Vector3(3.73,.69,.58))
			elif j%5==0: prop("rock",p,angle,scale,Vector3(1.27,.64,1.23))
			else: prop("snag" if j%6==0 else "tree",p,angle,scale,Vector3(1.,4.,1.))
		elif chunk.visible_world:
			if y<=-.109 and j%3==0: prop("pads",p,angle,scale)
			elif y<-.036 or j%4==0: prop("reeds",p,angle,scale)
			elif j%7==0: prop("grass",p,angle,scale)
			else:
				chunk.place("Fern",Vector3(p.x,y,p.y),scale,angle)
				prop("grass",p,angle,scale)
	chunk.flush_batches(42.)
