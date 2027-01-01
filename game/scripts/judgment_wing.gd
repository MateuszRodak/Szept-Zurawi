extends RefCounted

# One mirrored set of three meshes, shared by every courier. X points out of
# the shoulder, Y up, -Z towards the back. Flight feathers bend about the quill.
const BONES=[Vector3(.44,.16,-.21),Vector3(.52,.57,-.09),Vector3(.78,-.17,.09)]
static var sections=[]
static var shader: Shader
static var fragment: ArrayMesh

static func plumage():
	if not shader:
		shader=Shader.new()
		shader.code="""
shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never;
uniform float charge;
uniform float wave;
uniform float critical;
uniform float fan;
uniform float clock;
uniform float fighting;
void vertex() {
	float t = UV.y;
	float reach = UV.x;
	float flutter = sin(clock*3.1 + reach*18.0 + COLOR.b*37.0);
	VERTEX.z += t*t*(0.034*flutter + fan*0.16);
	VERTEX.y += t*t*(0.024*flutter + fan*0.09);
}
void fragment() {
	// The warning meshes are rendered after the plumage. Leave sight
	// lines through the layered vanes during close combat.
	ALPHA = mix(1.0,0.42+0.38*smoothstep(0.65,1.0,UV.y),fighting);
	float edge = COLOR.a;
	float crest = max(0.0,1.0-abs(wave-UV.x)*4.0);
	float glow = charge*(0.86 + 0.14*sin(clock*4.0-UV.x*10.0));
	vec3 coal = COLOR.rgb*(0.76 + 0.34*abs(NORMAL.z));
	vec3 red = vec3(1.0,0.079,0.008);
	vec3 gold = vec3(1.0,0.53,0.095);
	float tip = smoothstep(0.56,1.0,UV.y);
	ALBEDO = coal + red*(0.16*crest + glow*edge*1.12) +
		gold*(glow*edge*edge*(0.17+0.63*tip) + crest*edge + critical*tip*(0.4+edge));
}
"""
		for i in BONES.size(): sections.append(section(i))
		var plume=SurfaceTool.new()
		plume.begin(Mesh.PRIMITIVE_TRIANGLES)
		feather(plume,Vector3.ZERO,Vector3(.02,-.25,0),.052,0.,2,1)
		fragment=plume.commit()
	var material=ShaderMaterial.new()
	material.shader=shader
	material.render_priority=-4
	return material

static func section(index):
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var axis=BONES[index]
	# Long primaries, secondaries under the elbow and short shoulder coverts.
	for layer in 3:
		var count=[6,9,11][index]+layer
		for i in count:
			var u=float(i)/(count-1)
			var start=axis*u
			start.z-=.036*layer+.059*u
			start.y+=.055*layer
			var vane=[
				Vector3(-.015+.105*u,-.51-.30*u,-.09),
				Vector3(.07+.18*u,-.79-.38*u,-.11),
				Vector3(.24+.72*u,-1.23+1.27*pow(u,1.65),-.12+.25*u)
			][index]
			vane*=[1.,.65,.36][layer]*(1.+.083*sin(i*7.9+index))
			if layer>0: vane.x+=.035
			var reach=(start.x+[.12,.56,1.08][index])/2.82
			feather(surface,start,vane,[.108,.133,.153][index]*(1.-layer*.09),reach,i+17*index,layer)
	# A curved leading edge of short, raised pinions covers the joints.
	for i in 9:
		var t=float(i)/9.
		var p=axis*t+Vector3(0,.085,-.073)
		feather(surface,p,axis*.45+Vector3(0,.005,-.05),.096,(p.x+[.12,.56,1.08][index])/2.82,i,3)
	return surface.commit()

static func feather(surface,start,axis,width,reach,seed_id,layer):
	var crosswise=Vector3(-axis.y,axis.x,0).normalized()
	var torn=seed_id%4==1 and layer==0
	var ember=[1.,.72,.47,.29][layer]
	var tint=Color("2b2936") if seed_id%3 else Color("481d26")
	var last=[]
	# Distinct steps in the vane form barbs, a raised shaft and a hot edge.
	for j in 10:
		var t=[0.,.16,.35,.55,.63,.66,.72,.81,.91,1.][j]
		var w=width*[.23,.8,1.,.89,.8,.76,.7,.56,.34,.005][j]
		var spine=start+axis*t+crosswise*(width*.52*sin(PI*t))
		spine.z-=.088*sin(PI*t)
		var line=[]
		for k in 6:
			var a=[-1.,-.84,-.09,.025,.86,1.][k]
			if torn and j==5 and k<2: a*=.23
			var p=spine+crosswise*(w*a)
			p.z+=w*.51*absf(a)
			if k in [0,5] and j in [3,6]: p-=axis*.044
			var color=tint*[.55,.47,1.05,1.34,.66,.7][k]*(.55+.16*layer)
			var crack=seed_id%3==1 and k==3 and j in [2,3,4,5,6,7]
			color.a=ember*(1. if k==5 or j==9 else (.82 if crack or (k==0 and j>=5) else .0))
			if k in [1,4] and j>=6: color.a=ember*.26
			line.append([p,color,Vector2(reach+axis.x*t/2.82,t)])
		if last:
			for k in 5:
				for v in [last[k],line[k],last[k+1],last[k+1],line[k],line[k+1]]:
					surface.set_color(v[1])
					surface.set_uv(v[2])
					surface.add_vertex(v[0])
		last=line

# Faceted, closed cross-section stays visible even when the ring is edge-on.
static func arc(radius,span):
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		for side in 5:
			for v in [0,1,2,2,1,3]:
				var angle=span*((i+(v>>1))/9.-.5)
				var rim=TAU*(side+v%2)/5.
				var r=radius+.018*cos(rim)
				s.add_vertex(Vector3(cos(angle)*r,.018*sin(rim)+.01*sin(angle*5.),sin(angle)*r))
	return s.commit()
