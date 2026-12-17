extends MeshInstance3D

# Wind-up, release to contact, recovery. Length in metres, half-angle or half-width.
const MOVES=[
	["Strike",.72,.15,.41,3.15,73.],
	["Pounce",.94,.23,.55,5.65,1.14],
	["Lunge",.87,.19,.52,5.45,1.02],
	["Strike",.78,.17,.47,3.25,69.],
	["Strike",1.14,.24,.68,4.15,56.],
	["Sweep",1.32,.26,.74,4.25,180.],
	["Maul",1.17,.23,.74,3.92,119.],
	["Cleave",1.21,.24,.82,4.75,39.],
	["Pierce",1.03,.22,.59,6.25,1.12],
	["Strike",.93,.19,.52,2.85,72.],
	["Bore",1.07,.23,.63,4.35,.72],
	["Quake",1.41,.26,.92,3.18,180.],
	["Strike",.93,.19,.59,3.55,86.],
	["Rush",1.14,.29,.72,5.75,1.24],
	["Crush",1.52,.28,.96,4.1,129.],
	["Strike",.89,.19,.54,3.64,68.],
	["Lance",1.14,.24,.63,7.1,.88],
	["Burst",1.55,.27,.87,4.35,180.]]
# Keep melee engagement distance independent from the footprint.
const ENGAGE=[2.24,3.55,3.32,2.17,2.92,2.55,2.65,2.83,3.75,2.4,3.65,2.65,2.65,4.1,3.05,2.9,6.6,3.35]
const SNOW_MOVES=[15,16,17]
const BEAR_MOVES=[12,13,14]
const MINE_MOVES=[9,10,11]
const Hex=preload("res://scripts/hex.gd")
const THRESHOLD=-10.55
static func workings():
	var points=PackedVector2Array([Vector2(-54,THRESHOLD),Vector2(-45,THRESHOLD),
		Vector2(-45,-12.1),Vector2(-32.6,-12.1),Vector2(-32.6,-17.9),
		Vector2(-45,-17.9),Vector2(-45,-41.5),Vector2(-74,-41.5),
		Vector2(-74,-32.6),Vector2(-54,-32.6)])
	for j in points.size(): points[j]+=Vector2(Hex.SHIFT.x,Hex.SHIFT.z)
	return points

static func deep(p):
	return Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),workings())

const BY_FAMILY=[[0,1,6],[3,2,7],[4,8,5]]
const LABELS=["Ugryzienie","Skok","Wypad","Cięcie","Zamach","Obrót","Rozszarpanie","Rozłupanie","Pchnięcie","Szpon","Przebicie","Tąpnięcie","Zamach łapą","Szarża","Przygniecenie","Lodowa gałąź","Sopel","Pęknięcie szadzi"]
const TIER=[0,1,1,0,0,2,2,2,1,0,1,2,0,1,2,0,1,2]
const LINE=[1,2,8,10,13,16]

static func choose(kind,distance,previous,serial=0):
	if kind==5:
		if serial%3==2 and distance<3.2: return 17
		return 16 if distance>2.7 or serial%4==1 else 15
	if kind==6:
		if distance>2.65 and previous!=13: return 13
		return 14 if serial%3==1 and distance<2.9 else 12
	if kind==4:
		if serial%3==2 and distance<2.9: return 14
		return 13 if distance>2.45 and previous!=13 else 12
	if kind==3:
		if serial%3==2 and distance<2.5: return 11
		return 10 if distance>2.2 or (serial%3==1 and previous!=10) else 9
	var moves=BY_FAMILY[preload("res://scripts/bestiary.gd").FAMILY[kind]]
	if serial%4==3 and distance<ENGAGE[moves[2]]-.14: return moves[2]
	match kind:
		0: return 1 if distance>2.05 and previous!=1 else 0
		1: return 3 if distance<1.8 and serial%4!=1 else 2
		_: return 8 if distance>2.58 and previous!=8 else 4

static func duration(id):
	return MOVES[id][1]+MOVES[id][2]

static func outline(id,origin,yaw):
	var length=MOVES[id][4]
	var width=MOVES[id][5]
	var points=PackedVector2Array()
	if id in LINE:
		points=PackedVector2Array([Vector2(-width,0),Vector2(width,0),Vector2(width,length),Vector2(-width,length)])
	else:
		var steps=48 if width==180 else 24
		if width<180: points.append(Vector2.ZERO)
		for j in range(steps+int(width<180)):
			points.append(Vector2.DOWN.rotated(deg_to_rad(width*(2.*j/steps-1.)))*length)
	for j in points.size(): points[j]=origin+points[j].rotated(-yaw)
	return points

static func subtract(parts,mask):
	var result=[]
	for part in parts:
		result.append_array(Geometry2D.clip_polygons(part,mask))
	return result

# Freeze visibility as well as aim. The server sends these exact polygons to clients.
static func area(id,p,yaw,routes):
	var center=Vector2(p.x,p.z)
	var parts=[outline(id,center,yaw)]
	if id in MINE_MOVES:
		parts=Geometry2D.intersect_polygons(parts[0],workings())
	var size=MOVES[id][4]+1.
	for rect in routes.obstacles:
		if not rect.grow(size).has_point(center): continue
		var shadow=PackedVector2Array()
		for q in [rect.position,rect.end,Vector2(rect.position.x,rect.end.y),Vector2(rect.end.x,rect.position.y)]:
			shadow.append(q)
			shadow.append(q+(q-center).normalized()*32.)
		var hull=Geometry2D.convex_hull(shadow)
		hull.resize(hull.size()-1)
		parts=subtract(parts,hull)
	if absf(p.x)<18 and absf(p.z)<20: parts=subtract(parts,routes.village)
	return parts

static func inside(parts,p):
	for part in parts:
		if Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),part): return true
	return false

var stamp=-1
var tint=StandardMaterial3D.new()

func _ready():
	tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	tint.cull_mode=BaseMaterial3D.CULL_DISABLED
	tint.vertex_color_use_as_albedo=true
	tint.render_priority=2
	material_override=tint
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

func vertex(st,p,terrain,color):
	st.set_color(color)
	var clearance=.16 if absf(p.x+65.)<1.2 and p.y< -49. and p.y> -70. else .049
	st.add_vertex(Vector3(p.x,terrain.elevation(p.x,p.y)+clearance,p.y))

func triangle(st,a,b,c,terrain,color):
	if maxf(a.distance_squared_to(b),maxf(b.distance_squared_to(c),c.distance_squared_to(a)))>.48:
		var ab=(a+b)*.5
		var bc=(b+c)*.5
		var ca=(c+a)*.5
		triangle(st,a,ab,ca,terrain,color)
		triangle(st,ab,b,bc,terrain,color)
		triangle(st,ca,bc,c,terrain,color)
		triangle(st,ab,bc,ca,terrain,color)
		return
	for p in [a,b,c]: vertex(st,p,terrain,color)

func show_attack(m,terrain):
	visible=m.hp>0 and m.wind>0 and not m.zone.is_empty()
	if not visible: return
	tint.albedo_color=Color(1.,1.,1.,.68+.32*(1.-m.wind/duration(m.move_id)))
	if stamp==m.serial: return
	stamp=m.serial
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for poly in m.zone:
		var ids=Geometry2D.triangulate_polygon(poly)
		for i in range(0,ids.size(),3):
			triangle(st,poly[ids[i]],poly[ids[i+1]],poly[ids[i+2]],terrain,Color(1.,.18,.065,.37))
		for j in poly.size():
			var a=poly[j]
			var b=poly[(j+1)%poly.size()]
			var side=(b-a).normalized().orthogonal()*.034
			for p in [a-side,a+side,b+side,a-side,b+side,b-side]: vertex(st,p,terrain,Color(1.,.57,.17,.96))
	mesh=st.commit()
