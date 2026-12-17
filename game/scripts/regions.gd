extends Node3D
const Hex=preload("res://scripts/hex.gd")
const Terrain=preload("res://scripts/terrain.gd")
var routes
var chunks={}
var asleep={}
var warming={}
var building={}
var workers={}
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
	if worker.start(Terrain.land_surface.bind(id))==OK: workers[id]=worker
	var files=[]
	for key in Hex.CELLS[id].assets:
		var path="res://assets/"+key+".glb"
		if ResourceLoader.load_threaded_request(path)==OK: files.append(path)
	warming[id]=files

func activate(id,paced=false):
	if building.has(id): return
	if chunks.has(id):
		if asleep.has(id):
			asleep.erase(id)
			add_child(chunks[id])
			chunks[id].last_spent=null
			chunks[id].refresh_sites(spent)
			chunks[id].update_veins(veins)
			if id==0 and render_client: flowers.assign(chunks[id].flowers)
		return
	var chunk=Terrain.new()
	if workers.has(id):
		chunk.prepared_land=workers[id].wait_to_finish()
		workers.erase(id)
	chunk.routes=routes
	for path in warming.get(id,[]):
		var key=path.trim_prefix("res://assets/").trim_suffix(".glb")
		chunk.models[key]=ResourceLoader.load_threaded_get(path)
	warming.erase(id)
	add_child(chunk)
	building[id]=true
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
	var warm=Hex.nearby(p,36.)
	var needed=Hex.nearby(p,24.)
	var retain=Hex.nearby(p,30.)
	for id in warm: prepare(id)
	for id in needed:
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
		if asleep.has(id) and now-asleep[id]>18000:
			if id==0: flowers.clear()
			asleep.erase(id)
			chunks.erase(id)
			chunk.free()
	var signature=chunks.keys()+[-1]+asleep.keys()
	if signature!=last_visible:
		last_visible=signature
		trees.clear()
		for id in chunks:
			if not asleep.has(id): trees.append_array(chunks[id].trees)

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
	for id in asleep: chunks[id].free()
	for worker in workers.values(): worker.wait_to_finish()

func server_presence(actors):
	var needed={}
	for body in actors.values():
		for id in Hex.nearby(body.position,14.): needed[id]=true
	for id in chunks:
		if needed.has(id) and asleep.has(id): activate(id)
		elif not needed.has(id) and not asleep.has(id):
			remove_child(chunks[id])
			asleep[id]=0
