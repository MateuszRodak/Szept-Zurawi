extends RefCounted

# Probe only, same fixed spawn, graphics and heading on both builds.
static func ticks():
	var file=FileAccess.open("/proc/self/stat",FileAccess.READ)
	if not file: return 0
	var line=file.get_line()
	var fields=line.substr(line.rfind(") ")+2).split(" ")
	return int(fields[11])+int(fields[12])

static func sample(v,label,n):
	for i in 28: await v.get_tree().process_frame
	var frames=[]
	var draws=0.
	var tris=0.
	var gpu=0.
	var reads=0
	var path=OS.get_environment("TOWN_GPU_BUSY")
	var first=ticks()
	var start=Time.get_ticks_usec()
	var prev=start
	for i in n:
		await v.get_tree().process_frame
		var t=Time.get_ticks_usec()
		frames.append(t-prev)
		prev=t
		draws+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		tris+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		if i%5==0 and path:
			var file=FileAccess.open(path,FileAccess.READ)
			if file:
				gpu+=float(file.get_line())
				reads+=1
	var cpu=ticks()-first
	frames.sort()
	print(label," fps %.2f p95 %.2f ms gpu %s draws %.0f prim %.0f cpu_ticks %d frames %d"%[1e6*n/(prev-start),frames[int(n*.95)]*.001,"%.1f%%"%(gpu/reads) if reads else "n/a",draws/n,tris/n,cpu,n])

static func run(v):
	v.hud.options[12]=1
	v.hud.play()
	await v.get_tree().create_timer(2.).timeout
	v.view.yaw=0.
	Engine.max_fps=60
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	print(v.hud.hero,v.view.camera.position,v.get_window().size,v.terrain.chunks.keys(),v.terrain.asleep,v.terrain.warming.keys())
	await sample(v,"town",240)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	await sample(v,"uncapped",185)
	await v.photo("town_profile")
	print("PASS town profile")
	v.get_tree().quit()
