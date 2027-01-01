extends RefCounted

# Small fittings share materials across the wreck, the rig and the uniform.
static var surfaces={}
static func part(parent,mesh,p,color):
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.position=p
	if not surfaces.has(color):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(color)
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		if color in ["c99852","595860"]: mat.metallic=.55
		surfaces[color]=mat
	node.material_override=surfaces[color]
	parent.add_child(node)
	return node

static func block(parent,p,size,color):
	var mesh=BoxMesh.new()
	mesh.size=size
	return part(parent,mesh,p,color)

static func oval(parent,p,size,color):
	var mesh=SphereMesh.new()
	mesh.radial_segments=10
	mesh.rings=5
	var node=part(parent,mesh,p,color)
	node.scale=size
	return node

static func bar(parent,a,b,r,color):
	var mesh=CylinderMesh.new()
	mesh.radial_segments=8
	mesh.rings=1
	mesh.top_radius=r
	mesh.bottom_radius=r
	mesh.height=a.distance_to(b)
	var node=part(parent,mesh,(a+b)*.5,color)
	node.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return node

static func sheet(parent,points,color):
	var builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1,points.size()-1):
		for vertex in [points[0],points[i],points[i+1]]: builder.add_vertex(vertex)
	builder.generate_normals()
	return part(parent,builder.commit(),Vector3.ZERO,color)

static func feather(parent,p,d,w,color):
	var side=Vector3(-d.y,d.x,0).normalized()*w
	var bend=Vector3(0,0,-.045)
	return sheet(parent,[p,p+d*.26-side,p+d*.73-side*.7+bend,p+d,p+d*.66+side*.77+bend,p+d*.25+side],color)
