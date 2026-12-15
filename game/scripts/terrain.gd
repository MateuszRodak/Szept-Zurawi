extends Node3D

var routes
var visible_world: bool
var models := {}
var flowers=[]
var trees=[]
var obscured=[]
var rng := RandomNumberGenerator.new()

func barrier(p: Vector3, size: Vector3):
	if routes: routes.add_box(p,size)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	body.position = p
	add_child(body)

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
	if kind=="Fir": trees.append(item)
	if kind=="Sunleaf" and p.length()<24: flowers.append(item)

func disc(p: Vector3, radius: float, height: float, color: Color, tip = false):
	if not visible_world:
		return
	var item := MeshInstance3D.new()
	var geo := CylinderMesh.new()
	geo.radial_segments = 12
	geo.bottom_radius = radius
	geo.top_radius = 0.1 if tip else radius
	geo.height = height
	item.mesh = geo
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	item.material_override = mat
	item.position = p
	add_child(item)

func build(render: bool):
	visible_world = render
	rng.seed = 783
	barrier(Vector3(0,-1,0), Vector3(110,2,110))
	disc(Vector3(0,-1,0),83,2,Color("63884a"))
	disc(Vector3(0,0,0),6,0.04,Color("b08963"))
	for i in range(-19,20):
		disc(Vector3(sin(i*.6)*.6,0,i*1.6),2.1,0.025,Color("b08963"))
	for sign_value in [-1,1]:
		barrier(Vector3(49*sign_value,3,0),Vector3(1,8,100))
		barrier(Vector3(0,3,49*sign_value),Vector3(100,8,1))
		for z in [-9,0,9]:
			var p := Vector3(sign_value*9,0,z)
			place("Lodge",p,1,-sign_value*PI/2)
			barrier(p+Vector3.UP*2, Vector3(4.6,4,5.3))
	for i in 30:
		var h := rng.randf_range(13,36)
		disc(Vector3(0,h*.45,65).rotated(Vector3.UP,i*TAU/30),19,h,Color("527784"),true)
	for i in 1050:
		var p := Vector3(rng.randf_range(-48,48),0,rng.randf_range(-48,48))
		var s := rng.randf_range(.65,1.45)
		if p.z< -33 and abs(p.x)<10 and i<420: continue
		if Vector2(p.x-19,p.z-3).length()<6.1 or abs(p.x)<2.9 or (abs(p.x)<12 and abs(p.z)<13):
			continue
		var kind := "Fir" if i<335 else ("Stone" if i<420 else "Sunleaf")
		place(kind,p,s,i*2.42)
		if kind=="Fir":
			barrier(p+Vector3.UP*2,Vector3(.58*s,4,.58*s))
		elif kind=="Stone":
			barrier(p+Vector3.UP*.43*s,Vector3(1.55,.86,1.55)*s)
	for i in 85:
		var p := Vector3(rng.randf_range(3,6.6)*(-1 if i%2 else 1),0,rng.randf_range(-12,12))
		if p.length()>6 and abs(p.z)>1.3 and abs(abs(p.z)-9)>1.3:
			place("Sunleaf",p,.85,i)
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

func _process(_delta):
	if not visible_world: return
	var camera=get_viewport().get_camera_3d()
	if not camera: return
	var p=camera.global_position
	var end=p-camera.global_basis.z*5.
	var hide=[]
	for tree in trees:
		if p.distance_squared_to(tree.position)>160: continue
		var point=Geometry3D.get_closest_point_to_segment(tree.position+Vector3.UP*2.7*tree.scale.x,p,end)
		if Vector2(point.x-tree.position.x,point.z-tree.position.z).length()<1.71*tree.scale.x:
			hide.append(tree)
			if tree.visible: tree.visible=false
	for tree in obscured:
		if tree not in hide: tree.visible=true
	obscured=hide
