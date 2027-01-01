extends RefCounted

# Small faceted props. One vertex-coloured mesh per reusable assembly.
var surface=SurfaceTool.new()
var rng=RandomNumberGenerator.new()
const BARK="503b2b"
const POLE="725036"
const TIMBER="a56b3b"
const CORD="dfb979"
const MOSS="7b843a"

func triangle(a,b,c,tone):
	surface.set_color(tone)
	for point in [a,b,c]: surface.add_vertex(point)

func tube(a,b,r,s,color,n=7,stretch=1.):
	var axis=(b-a).normalized()
	var x=axis.cross(Vector3.BACK if absf(axis.z)<.95 else Vector3.RIGHT).normalized()
	var y=axis.cross(x)*stretch
	var tone=Color(color)
	for j in n:
		var t=TAU*j/n
		var u=x*cos(t)+y*sin(t)
		var v=x*cos(t+TAU/n)+y*sin(t+TAU/n)
		var shade=tone.darkened(rng.randf_range(0.,.16))
		triangle(a+u*r,b+u*s,b+v*s,shade)
		triangle(a+u*r,b+v*s,a+v*r,shade)
		triangle(b,b+v*s,b+u*s,tone)
		triangle(a,a+u*r,a+v*r,tone)

func box(p,size,color,roll=0.):
	var basis=Basis(Vector3.BACK,roll)*Basis.from_scale(size*.5)
	for k in 3:
		for side in [-1,1]:
			var center=p+basis[k]*side
			var x=basis[(k+1)%3]
			var y=basis[(k+2)%3]*side
			triangle(center-x-y,center-x+y,center+x+y,Color(color))
			triangle(center-x-y,center+x+y,center+x-y,Color(color))

func bulb(p,size,color):
	var dy=Vector3.UP*size.y
	tube(p-dy,p,size.x*.33,size.x,color,8,size.z/size.x)
	tube(p,p+dy,size.x,size.x*.45,color,8,size.z/size.x)

func alder(dead):
	var knee=Vector3(.34,1.88,.18)
	var fork=Vector3(-.25,3.55,.14)
	tube(Vector3.DOWN*.28,knee,.56,.31,BARK,9)
	tube(knee,fork,.32,.26,BARK)
	for j in 8:
		var arm=Vector3.RIGHT.rotated(Vector3.UP,j*2.39)
		var root=arm*rng.randf_range(.85,1.52)
		var hump=root*.49+Vector3.UP*rng.randf_range(.4,.98)
		tube(Vector3.UP*.66,hump,.24,.14,BARK)
		tube(hump,root-Vector3.UP*.25,.15,.043,BARK)
		tube(hump+Vector3.UP*.13,root*.83,.067,.028,MOSS,5)
		var elbow=fork+arm*rng.randf_range(.75,1.35)+Vector3.UP*(.2+.22*j)
		var leaf=elbow+arm*.71+Vector3.UP*rng.randf_range(.45,1.6)
		tube(fork,elbow,.18,.112,BARK)
		tube(elbow,leaf,.12,.038,BARK)
		tube(elbow,elbow+arm*.96+Vector3.UP*.33,.079,.016,BARK)
		if dead: continue
		var tone=["354f2e","455e31","627033","76803e","3c593d"][j%5]
		bulb(leaf,Vector3(1.69,1.,1.43),tone)
		for k in 5:
			var start=leaf+arm.rotated(Vector3.UP,k*.78)*1.12
			var end=start-Vector3.UP*rng.randf_range(.88,2.4)
			tube(start,end,.18,.012,"51622b",4)
			tube(start+arm*.26,end+arm*.17,.052,.009,MOSS,4)

func crate(p):
	box(p,Vector3(.97,.88,.92),TIMBER)
	for side in [-1,1]:
		for j in 4:
			box(p+Vector3(0,j*.2-.3,side*.463),Vector3(.93,.18,.03),["87512d","995f33"][j%2])
		box(p+Vector3(0,0,side*.5),Vector3(1.12,.095,.07),CORD,side*.64)
		box(p+Vector3(side*.44,0,0),Vector3(.12,.98,1.04),POLE)
		box(p+Vector3(0,side*.416,0),Vector3(.95,.09,1.),"c29052")

func sack(p):
	bulb(p,Vector3(.36,.44,.32),"c8a05f")
	tube(p+Vector3.UP*.38,p+Vector3.UP*.55,.08,.15,CORD)
	tube(p+Vector3.UP*.38,p+Vector3.UP*.45,.113,.11,BARK)

func pile():
	crate(Vector3(-.56,.5,0))
	crate(Vector3(.56,.5,0))
	crate(Vector3(.34,1.49,0))
	sack(Vector3(-.55,1.4,0))

func shelter():
	pile()
	for x in [-1.6,1.6]:
		for z in [-1.,1.]:
			tube(Vector3(x,0,z),Vector3(x,2.73,z),.106,.084,POLE)
			tube(Vector3(x,2.6,z),Vector3(0,3.36,z),.075,.075,TIMBER)
		for k in 7:
			var z=k*.42-1.26
			var cloth="a3502e" if k in [1,5] else "c3a564"
			box(Vector3(x*.61,2.86,z),Vector3(2.22,.085,.425),cloth,-signf(x)*.445)
			box(Vector3(x*1.22,2.25,z),Vector3(.075,.35,.419),cloth)
	tube(Vector3(0,3.36,-1.7),Vector3(0,3.36,1.7),.09,.09,BARK)

func cart():
	for j in 7:
		box(Vector3(0,.72,j*.38-1.14),Vector3(1.74,.19,.367),TIMBER)
	for side in [-1.,1.]:
		var hub=Vector3(side*.96,.61,0)
		for j in 10:
			var spoke=Vector3.UP.rotated(Vector3.RIGHT,TAU*j/10.)
			tube(hub,hub+spoke*.55,.04,.034,TIMBER,5)
			tube(hub+spoke*.55,hub+spoke.rotated(Vector3.RIGHT,TAU/10.)*.55,.085,.085,BARK)
		for j in 3:
			box(Vector3(side*.8,.92+j*.2,0),Vector3(.1,.16,2.78),POLE)
		tube(Vector3(side*.54,.64,1.),Vector3(side*.54,.12,3.),.082,.071,BARK)
	crate(Vector3(0,1.34,-.6))
	sack(Vector3(.18,1.25,.44))

func make(kind):
	rng.seed=1234
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	match kind:
		"tree","snag": alder(kind=="snag")
		"pile": pile()
		"tent": shelter()
		"cart": cart()
		"cask":
			tube(Vector3.ZERO,Vector3.UP*1.3,.5,.5,TIMBER,12)
			for y in [.2,1.1]: tube(Vector3.UP*y,Vector3.UP*(y+.1),.519,.519,"394039",12)
		"stakes":
			for j in 7:
				var p=Vector3(j*.36-1.08,0,0)
				var h=Vector3.UP*rng.randf_range(1.6,2.18)
				tube(p,p+h,.186,.17,POLE)
				tube(p+h,p+h+Vector3.UP*.31,.17,.012,CORD)
			for y in [.5,1.4]: box(Vector3(0,y,-.19),Vector3(2.53,.145,.12),BARK)
		"plank": box(Vector3.ZERO,Vector3(2.64,.055,.407),TIMBER)
		"log":
			tube(Vector3(-1.9,.26,0),Vector3(1.9,.29,0),.34,.26,BARK,10)
			tube(Vector3(-1.81,.55,0),Vector3(1.6,.5,0),.14,.09,MOSS)
			tube(Vector3(.38,.47,0),Vector3(.8,1.,.1),.12,.07,POLE)
		"rock":
			bulb(Vector3.ZERO,Vector3(.82,.66,.68),"596056")
			bulb(Vector3.UP*.46,Vector3(.68,.27,.54),MOSS)
		"pads":
			for j in 6:
				var p=Vector3.RIGHT.rotated(Vector3.UP,2.4*j)*(.108*j)+Vector3.UP*.021
				var r=.22-j*.018
				tube(p,p+Vector3.UP*.014,r,r,["677d32","839345","4e712f"][j%3],9)
			bulb(Vector3.UP*.086,Vector3(.09,.07,.09),"f2d594")
		"grass":
			for j in 21:
				var r=Vector3.RIGHT.rotated(Vector3.UP,j*2.39)
				var p=r*(j%7)*.077-Vector3.UP*.068
				var tip=p+r*.11+Vector3.UP*rng.randf_range(.24,.56)
				triangle(p,p+r.cross(Vector3.UP)*.085,tip,Color(["9c913f","697733","5d813e"][j%3]))
		"reeds":
			for j in 15:
				var p=Vector3(rng.randf_range(-.4,.4),-.09,rng.randf_range(-.4,.4))
				var tip=p+Vector3(p.x*.62,rng.randf_range(.58,1.43),p.z*.62)
				tube(p,tip,.05,.009,["9b943c","6f843e","57682c"][j%3],4)
				if j%4==0: tube(tip,tip+Vector3.UP*.2,.04,.039,"703c27",6)
		"caps":
			for j in 6:
				var p=Vector3.RIGHT.rotated(Vector3.UP,2.4*j)*(.08*j)
				var cap=p+Vector3.UP*(.15+.04*j)
				tube(p,cap,.05,.038,CORD,5)
				bulb(cap,Vector3(.16,.09,.16),"d26028")
		"fire":
			for j in 8:
				var p=Vector3.RIGHT.rotated(Vector3.UP,j*.785)
				bulb(p*.68,Vector3(.28,.26,.25),"5e5547")
				tube(p*.46,p*.33+Vector3.UP*.47,.11,.08,BARK)
				tube(p*.18,p*.11+Vector3.UP*rng.randf_range(.44,.94),.19,.01,"ff8122")
		"post":
			tube(Vector3.ZERO,Vector3.UP*2.66,.114,.11,POLE)
			box(Vector3(0,2.12,0),Vector3(2.45,.54,.13),BARK,.05)
			for x in [-1.,1.]: tube(Vector3(x,1.9,0),Vector3(x,2.36,0),.089,.09,CORD)
	var material=StandardMaterial3D.new()
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo=true
	material.roughness=.91
	surface.set_material(material)
	surface.generate_normals()
	surface.index()
	return surface.commit()
