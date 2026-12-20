extends "res://scripts/village_fx.gd"

# Emissive coals remain readable after the nearest fire effects go to sleep.
const LIMIT=4
var energy=[]
var targets=[]
var delay=0.

func _ready():
	pass

func kindle(at,scale_factor,power):
	fire(at,scale_factor)
	var lamp=fires.back()
	lamp.light_color=Color("ff9c4a")
	lamp.omni_range=8.5 if power<3. else 10.
	lamp.light_energy=0.
	lamp.visible=false
	var fx=effects.back()
	fx.amount=12
	fx.emitting=false
	fx.visible=false
	fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	energy.append(power)

func _process(dt):
	var camera=get_viewport().get_camera_3d()
	if not camera: return
	delay-=dt
	time+=dt
	if delay<=0.:
		delay=.2
		var distance=[]
		var candidates=[]
		for i in fires.size():
			var d=fires[i].position.distance_squared_to(camera.global_position)
			distance.append(d)
			if d<19.*19.: candidates.append(i)
		candidates.sort_custom(func(a,b): return distance[a]<distance[b])
		targets=candidates.slice(0,LIMIT)
		for i in fires.size():
			var active=i in targets
			effects[i].visible=active
			effects[i].emitting=active
			fires[i].visible=active
	for i in targets:
		var lamp=fires[i]
		var fade=1.-smoothstep(12.,19.,lamp.position.distance_to(camera.global_position))
		lamp.light_energy=energy[i]*fade*(1.+.065*sin(time*11.+i))
