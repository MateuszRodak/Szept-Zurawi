extends Node3D
const Hex=preload("res://scripts/hex.gd")
const Terrain=preload("res://scripts/terrain.gd")
var routes
var chunks={}
var asleep={}
var warming={}
var building={}
var workers={}
var waking=[]
# Resume the floor and nearby pass first. Other children retain their
# local transforms and identities, including harvested plants and NPCs.
func wake_valley(chunk):
	var near=[]
	var distant=[]
	for child in chunk.get_children():
		chunk.remove_child(child)
		if child is Node3D and child.position.z>38.: near.append(child)
		else: distant.append(child)
	add_child(chunk)
	waking=distant+near
	# The first child of the terrain is the ground with its collision.
	chunk.add_child(waking.pop_front())
	var count=0
	while waking:
		chunk.add_child(waking.pop_back())
		count+=1
		if chunk.paced and count%84==0 and waking: await get_tree().process_frame

var spent=[]
var veins={}
var patches={}
var observer
var trees=[]
var flowers=[]
var render_client=false

func build(render):
	render_client=render
	for id in Hex.CELLS.size():
		if not render or id==0: activate(id)

func elevation(x,z):
	return Terrain.elevation(x,z)

func prepare(id):
	if chunks.has(id) or warming.has(id) or building.has(id): return
	var worker=Thread.new()
	if worker.start(Terrain.prepare_surfaces.bind(id))==OK: workers[id]=worker
	var files=[]
	for key in Hex.CELLS[id].assets:
		var path="res://assets/"+key+".glb"
		if ResourceLoader.load_threaded_request(path)==OK: files.append(path)
	warming[id]=files

func activate(id,paced=false):
	if building.has(id): return
	if chunks.has(id):
		if asleep.has(id):
			if id==0 and paced and render_client:
				building[id]=chunks[id]
				chunks[id].paced=true
				await wake_valley(chunks[id])
				building.erase(id)
			else:
				add_child(chunks[id])
			asleep.erase(id)
			chunks[id].last_spent=null
			chunks[id].refresh_sites(spent)
			chunks[id].update_veins(veins)
			if id==0 and render_client: flowers.assign(chunks[id].flowers)
		return
	var chunk=Terrain.new()
	if workers.has(id):
		var surfaces=workers[id].wait_to_finish()
		chunk.prepared_land=surfaces[0]
		chunk.prepared_grass=surfaces[1]
		workers.erase(id)
	chunk.routes=routes
	for path in warming.get(id,[]):
		var key=path.trim_prefix("res://assets/").trim_suffix(".glb")
		chunk.models[key]=ResourceLoader.load_threaded_get(path)
	warming.erase(id)
	add_child(chunk)
	building[id]=chunk
	chunk.paced=paced
	await chunk.build(render_client,id)
	building.erase(id)
	chunks[id]=chunk
	chunk.refresh_sites(spent)
	chunk.update_veins(veins)
	if render_client:
		if id==0: flowers.assign(chunk.flowers)
		for n in patches:
			if Hex.region(patches[n])==id: chunk.sources[n][0].position=patches[n]

func stream(body,allow_pacing=true):
	observer=body
	var p=body.position
	var now=Time.get_ticks_msec()
	var warm=Hex.nearby(p,42. if Hex.region(p)==1 else 36.)
	var needed=Hex.nearby(p,24.)
	var retain=Hex.nearby(p,30.)
	# On slow clients finish the pending batch before reaching the seam.
	if building.has(0) and 0 in Hex.nearby(p,8.): building[0].paced=false
	for id in warm: prepare(id)
	for id in needed:
		if id!=needed.front() and allow_pacing and warming.has(id) and id not in Hex.nearby(p,18.):
			if workers.has(id) and workers[id].is_alive(): continue
			if warming[id].any(func(path): return ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS): continue
		activate(id,allow_pacing and needed.front()!=id)
	if not building.is_empty(): retain.append_array(chunks.keys())
	for id in warming.keys():
		if id not in warm:
			if workers.has(id):
				if workers[id].is_alive(): continue
				workers[id].wait_to_finish()
				workers.erase(id)
			for path in warming[id]: ResourceLoader.load_threaded_get(path)
			warming.erase(id)
	for id in chunks.keys():
		var chunk=chunks[id]
		chunk.observer=body
		if id not in retain and not asleep.has(id):
			if id==0: flowers.clear()
			remove_child(chunk)
			asleep[id]=now
	if asleep and now>=memory_check:
		memory_check=now+2500
		if memory_pressure():
			var oldest=-1
			for id in asleep:
				if id in warm or building.has(id): continue
				if oldest<0 or asleep[id]<asleep[oldest]: oldest=id
			if oldest>=0:
				asleep.erase(oldest)
				chunks[oldest].free()
				chunks.erase(oldest)
	var signature=chunks.keys()+[-1]+asleep.keys()
	if signature!=last_visible:
		last_visible=signature
		trees.clear()
		for id in chunks:
			if not asleep.has(id): trees.append_array(chunks[id].trees)

var memory_check=0

func memory_pressure():
	var info=OS.get_memory_info()
	var remaining=info.get("available",-1)
	# The Linux engine estimate can exclude several GiB of reclaimable cache.
	if OS.get_name()=="Linux" and FileAccess.file_exists("/proc/meminfo"):
		var mem=FileAccess.open("/proc/meminfo",FileAccess.READ)
		if mem:
			for i in 12:
				var line=mem.get_line()
				if line.begins_with("MemAvailable:"):
					remaining=line.get_slice(":",1).strip_edges().to_int()*1024
					break
	var reserve=clampi(int(info.get("physical",0)*.15),512*1024*1024,2*1024*1024*1024)
	return remaining>=0 and remaining<reserve

var last_visible=[]

func refresh_sites(ids):
	spent=ids
	for id in chunks:
		if not asleep.has(id): chunks[id].refresh_sites(ids)

func update_veins(state):
	veins=state
	for id in chunks:
		if not asleep.has(id): chunks[id].update_veins(state)

func patch(n,point):
	patches[n]=point
	var id=Hex.region(point)
	if chunks.has(id): chunks[id].sources[n][0].position=point

func _exit_tree():
	for child in waking: child.free()
	for id in asleep:
		if not building.has(id): chunks[id].free()
	for worker in workers.values(): worker.wait_to_finish()
	for paths in warming.values():
		for path in paths: ResourceLoader.load_threaded_get(path)
	workers.clear()
	warming.clear()

func server_presence(actors):
	var needed={}
	for body in actors.values():
		for id in Hex.nearby(body.position,14.): needed[id]=true
	for id in chunks:
		if needed.has(id) and asleep.has(id): activate(id)
		elif not needed.has(id) and not asleep.has(id):
			remove_child(chunks[id])
			asleep[id]=0

# Only the server records settled movement. Jumping keeps the last foothold.
func remember_location(u,body):
	if u.hp<=0 or not body.is_on_floor(): return
	var p=body.position
	if not p.is_finite() or not is_finite(body.heading): return
	var last=u.location
	if last.get("x")==p.x and last.get("z")==p.z and last.get("heading")==body.heading: return
	if absf(p.y-elevation(p.x,p.z))>.45: return
	var region=Hex.region(p)
	if not Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),Hex.vertices(region)): return
	if u.has("order_book"):
		var step=preload("res://scripts/commissions.gd").SURVEY_STEP
		u.order_book.explore(u,region,"%d,%d"%[floori(p.x/step),floori(p.z/step)])
	u.location={"region":region,"x":p.x,"y":p.y,"z":p.z,"heading":body.heading}

# The navigation grid excludes the village by design. Outside it, require a
# walkable connection to the region's entrance, not just a gap in the rocks.
func connected_floor(p,region):
	if routes.safe(p): return true
	var cell=routes.free_cell(p)
	if not routes.grid.is_in_boundsv(cell) or routes.grid.is_point_solid(cell): return false
	var center=Vector3(cell.x,p.y,cell.y)
	if p.distance_to(center)>1.65 or not routes.clear(p,center,.29): return false
	for link in Hex.LINKS:
		if region not in [link[0],link[1]]: continue
		var gate=routes.free_cell(Vector3(link[2].x,0,link[2].y))
		if not routes.grid.get_id_path(cell,gate).is_empty(): return true
	return false

func landing(body,point,region):
	if Hex.region(point)!=region or not Geometry2D.is_point_in_polygon(Vector2(point.x,point.z),Hex.vertices(region)): return null
	if absf(point.z-Hex.SEAL_Z)<.45 and absf(point.x)<9.: return null
	if not routes.clear(point,point,body.collider.shape.radius): return null
	point.y=elevation(point.x,point.z)
	var space=get_world_3d().direct_space_state
	var ray=PhysicsRayQueryParameters3D.create(point+Vector3.UP*.65,point-Vector3.UP*.65,1,[body.get_rid()])
	var hit=space.intersect_ray(ray)
	if not hit or not hit.collider.has_meta("ground") or hit.normal.y<cos(body.floor_max_angle): return null
	var query=PhysicsShapeQueryParameters3D.new()
	query.shape=body.collider.shape
	query.exclude=[body.get_rid()]
	query.collision_mask=1
	var height=query.shape.radius*(1./hit.normal.y-1.)+.015
	var feet=hit.position+Vector3.UP*height
	query.transform=Transform3D(Basis.IDENTITY,feet+body.collider.position)
	if space.intersect_shape(query,1) or not connected_floor(feet,region): return null
	return feet

func restore_location(u,body,realm):
	var data=u.location
	if u.hp<=0 or not data: return false
	for field in ["region","x","y","z","heading"]:
		var value=data.get(field)
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(value): return false
	var origin=Vector3(data.x,data.y,data.z)
	var region=Hex.region(origin)
	if data.region!=region or not Geometry2D.is_point_in_polygon(Vector2(origin.x,origin.z),Hex.vertices(region)): return false
	# Physics for distant regions can be asleep until the first player returns.
	for id in Hex.nearby(origin,20.): activate(id)
	for ring in range(13):
		var samples=maxi(1,ring*6)
		for j in samples:
			var candidate=origin+Vector3.RIGHT.rotated(Vector3.UP,j*TAU/samples)*(.5*ring)
			if realm.sealed_crossing(origin,candidate): continue
			var feet=landing(body,candidate,region)
			if feet==null: continue
			body.position=feet
			body.heading=wrapf(data.heading,-PI,PI)
			body.facing=body.heading
			return true
	return false
