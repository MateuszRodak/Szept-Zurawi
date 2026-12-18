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
	if id==0 and render_client:
		flowers.assign(chunk.flowers)
		for n in patches: chunk.sources[n][0].position=patches[n]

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
	if chunks.has(0): chunks[0].sources[n][0].position=point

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
