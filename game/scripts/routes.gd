extends RefCounted
var grid=AStarGrid2D.new()
var obstacles=[]
var sectors={}

func bucket(point):
	return Vector2i((point/8.).floor())
var village=PackedVector2Array([Vector2(-12,-11),Vector2(-4,-14),Vector2(4,-14),Vector2(12,-11),Vector2(12,11),Vector2(4,14),Vector2(-4,14),Vector2(-12,11)])

func safe(p):
	return Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),village)

func _init():
	grid.region=Rect2i(preload("res://scripts/hex.gd").bounds().grow(2.))
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in range(-13,14):
		for z in range(-15,16):
			if safe(Vector3(x,0,z)): grid.set_point_solid(Vector2i(x,z))

func add_box(pos,size):
	if size.x>100: return
	var box=Rect2(Vector2(pos.x-size.x*.5,pos.z-size.z*.5),Vector2(size.x,size.z))
	obstacles.append(box)
	var first=bucket(box.position)
	var last=bucket(box.end)
	for x in range(first.x,last.x+1):
		for z in range(first.y,last.y+1):
			var key=Vector2i(x,z)
			if not sectors.has(key): sectors[key]=[]
			sectors[key].append(box)
	box=box.grow(.46)
	for x in range(ceili(box.position.x),floori(box.end.x)+1):
		for z in range(ceili(box.position.y),floori(box.end.y)+1):
			if grid.is_in_bounds(x,z): grid.set_point_solid(Vector2i(x,z))

func clear(a,b,padding=0.):
	var p=Vector2(a.x,a.z)
	var q=Vector2(b.x,b.z)
	var bounds=Rect2(p,q-p).abs().grow(padding+.01)
	var first=bucket(bounds.position)
	var last=bucket(bounds.end)
	var close=[]
	for x in range(first.x,last.x+1):
		for z in range(first.y,last.y+1):
			close.append_array(sectors.get(Vector2i(x,z),[]))
	for rect in close:
		if not rect.grow(padding).intersects(Rect2(p,q-p).abs().grow(.01)): continue
		var r=rect.grow(padding)
		if r.has_point(p) or r.has_point(q): return false
		for i in 4:
			var corners=[r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]
			if Geometry2D.segment_intersects_segment(p,q,corners[i],corners[(i+1)%4])!=null: return false
	return true

func free_cell(p):
	var cell=Vector2i(roundi(p.x),roundi(p.z))
	for r in 5:
		for x in range(-r,r+1):
			for y in range(-r,r+1):
				var c=cell+Vector2i(x,y)
				if grid.is_in_boundsv(c) and not grid.is_point_solid(c): return c
	return cell

func step(p,target,travel):
	var goal=Vector3(target.x,0,target.z)
	if not clear(p,goal,.29) or safe(goal):
		var path=grid.get_id_path(free_cell(p),free_cell(goal))
		if path.is_empty(): return p
		var c=path[mini(1,path.size()-1)]
		goal=Vector3(c.x,0,c.y)
		if not clear(p,goal,.2): goal=Vector3(path[0].x,0,path[0].y)
	var next=p.move_toward(goal,travel)
	return p if safe(next) or not clear(p,next,.15) else next
