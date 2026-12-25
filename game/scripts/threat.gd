extends MeshInstance3D

# Wind-up, release to contact, recovery. Length in metres, half-angle or half-width.
const MOVES=[
	["Strike",.72,.15,.41,3.85,87.],
	["Pounce",.94,.23,.55,7.7,1.31],
	["Lunge",.87,.19,.52,7.8,1.18],
	["Strike",.78,.17,.47,3.95,84.],
	["Strike",1.14,.24,.68,4.8,76.],
	["Sweep",1.32,.26,.74,5.55,180.],
	["Maul",1.17,.23,.74,4.8,142.],
	["Cleave",1.21,.24,.82,6.1,50.],
	["Pierce",1.03,.22,.59,8.6,1.28],
	["Strike",.93,.19,.52,3.44,88.],
	["Bore",1.07,.23,.63,6.12,.87],
	["Quake",1.41,.26,.92,3.96,180.],
	["Strike",.93,.19,.59,4.28,106.],
	["Rush",1.14,.29,.72,8.35,1.46],
	["Crush",1.52,.28,.96,5.32,151.],
	["Strike",.89,.19,.54,4.32,83.],
	["Lance",1.14,.24,.63,9.45,1.13],
	["Burst",1.55,.27,.87,5.78,180.],
	["Hack",.94,.19,.54,4.05,83.],
	["Riposte",1.17,.23,.91,5.4,180.],
	["Thrust",.96,.21,.56,8.,1.1],
	["Arc",1.14,.25,.7,4.8,83.],
	["Reach",1.46,.29,.95,10.,1.5],
	["Strike",1.07,.2,.61,6.45,1.44],
	["Riposte",1.33,.26,.81,4.85,180.],
	["Thrust",1.12,.24,.63,8.65,1.4],
	["Strike",1.24,.22,.85,5.6,2.7]]
# Keep melee engagement distance independent from the footprint.
const ENGAGE=[2.24,3.55,3.32,2.17,2.92,2.55,2.65,2.83,3.75,2.4,3.65,2.65,2.65,4.1,3.05,2.9,6.6,3.35,2.52,3.6,5.6,3.45,7.,3.8,2.7,5.9,4.7]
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

const Book=preload("res://scripts/bestiary.gd")
const BY_FAMILY=[[0,1,6],[3,2,7],[4,8,5],BEAR_MOVES,SNOW_MOVES]
const LABELS=["Ugryzienie","Skok","Wypad","Cięcie","Zamach","Obrót","Rozszarpanie","Rozłupanie","Pchnięcie","Szpon","Przebicie","Tąpnięcie","Zamach łapą","Szarża","Przygniecenie","Lodowa gałąź","Sopel","Pęknięcie szadzi","Rąbanie","Kontra","Sztych","Łuk włóczni","Przeszycie","Wypad zza tarczy","Obrót tarczą","Przebicie","Odprysk"]
const TIER=[0,1,1,0,0,2,2,2,1,0,1,2,0,1,2,0,1,2,0,2,0,1,2,1,2,1,1]
const LINE=[1,2,8,10,13,16,20,22,23,25]
const STYLE_MOVES={Book.Attribute.SHIELD:[18,23,24],Book.Attribute.SPEAR:[20,25,22]}
const SPECIALS={
	Book.Attribute.WARRIOR:[["Garda",-1,3,"Chroni przód przez 1,15 s. Ciężki cios przełamuje gardę.","guard"]],
	Book.Attribute.SHIELD:[["Blok i kontratak",19,11,"Blok przez 1,72 s. Trafienie wyzwala kontrę po 1,4 s.","riposte"]],
	Book.Attribute.SPEAR:[["Podcięcie",21,6,"Trafienie spowalnia ruch o 35% na 2,5 s.","trip"]],
	Book.Attribute.MINER:[["Odprysk",26,0,"Wachlarz odłamków odbiera 15 pkt wytrzymałości.","shatter"]]}
const SHATTER=26
const PITY=175
static func learned(u,entry):
	return u.style_lore.get(entry[4],0)==-1

static func study(u,entry):
	if learned(u,entry): return false
	var key=entry[4]
	var count=int(u.style_lore.get(key,0))+1
	var unlocked=count>=PITY or randi_range(1,100)==1
	u.style_lore[key]=-1 if unlocked else count
	return unlocked

const SLOW_TIME=2.5
const SLOW_FACTOR=.65
static func special(kind,move):
	for entry in SPECIALS.get(Book.style(kind,move==SHATTER),[]):
		if entry[1]==move: return entry
	return []
static func known(u,kind,move):
	var entry=special(kind,move)
	if entry: return learned(u,entry)
	return Book.level(u.bestiary[Book.family(kind)])>=Book.UNLOCK[TIER[move]]

static func knowledge(kind,move):
	if special(kind,move): return Book.style(kind,move==SHATTER)
	return Book.family(kind)

static func choose(kind,distance,previous,serial=0,miner=false):
	var style=Book.style(kind,miner)
	var family=Book.family(kind)
	if style==Book.Attribute.MINER and serial%4==1: return SHATTER
	if style==Book.Attribute.SHIELD:
		var moves=STYLE_MOVES[style]
		if serial%4==3 and distance<2.56: return moves[2]
		if serial%3==1: return BY_FAMILY[family][0]
		return moves[1] if distance>2.36 or serial%4==3 else moves[0]
	if style==Book.Attribute.SPEAR:
		var moves=STYLE_MOVES[style]
		if serial%4==3: return moves[2]
		if distance<3.3 and previous!=21: return 21
		return moves[1] if serial%3==1 else moves[0]
	if family==Book.Attribute.SNOWMAN:
		if serial%3==2 and distance<3.2: return SNOW_MOVES[2]
		return SNOW_MOVES[1] if distance>2.7 or serial%4==1 else SNOW_MOVES[0]
	if family==Book.Attribute.BEAR:
		if serial%3==2 and distance<2.9: return BEAR_MOVES[2]
		return BEAR_MOVES[1] if distance>2.45 and previous!=BEAR_MOVES[1] else BEAR_MOVES[0]
	# The pickaxe attack animations require the undead miner rig.
	if family==Book.Attribute.UNDEAD and style==Book.Attribute.MINER:
		if serial%3==2 and distance<2.5: return MINE_MOVES[2]
		return MINE_MOVES[1] if distance>2.2 or (serial%3==1 and previous!=MINE_MOVES[1]) else MINE_MOVES[0]
	var moves=BY_FAMILY[family]
	if serial%4==3 and distance<ENGAGE[moves[2]]-.14: return moves[2]
	match family:
		Book.Attribute.WOLF: return moves[1] if distance>2.05 and previous!=moves[1] else moves[0]
		Book.Attribute.GOBLIN: return moves[0] if distance<1.8 and serial%4!=1 else moves[1]
		_: return moves[1] if distance>2.58 and previous!=moves[1] else moves[0]

static func duration(id):
	return MOVES[id][1]+MOVES[id][2]

static func outline(id,origin,yaw):
	var length=MOVES[id][4]
	var width=MOVES[id][5]
	var points=PackedVector2Array()
	if id==SHATTER:
		points=PackedVector2Array([Vector2(-.52,0),Vector2(width*-1,length),Vector2(width,length),Vector2(.52,0)])
	elif id in LINE:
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
const WEST=Rect2(-141,-74,36,24)
static func area(id,p,yaw,routes,west=false):
	var center=Vector2(p.x,p.z)
	var parts=[outline(id,center,yaw)]
	if west:
		parts=Geometry2D.intersect_polygons(parts[0],PackedVector2Array([WEST.position,Vector2(WEST.end.x,WEST.position.y),WEST.end,Vector2(WEST.position.x,WEST.end.y)]))
	elif id in MINE_MOVES or (id==SHATTER and deep(p)):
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

var guard_transform=Vector3.INF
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
	if (m.kind==7 or m.get("read_guard",false)) and m.guard and m.hp>0:
		show()
		var key=Vector3(m.p.x,m.yaw,m.p.z)
		if stamp==-2-m.serial and guard_transform==key: return
		guard_transform=key
		stamp=-2-m.serial
		tint.albedo_color=Color.WHITE
		var ring=SurfaceTool.new()
		ring.begin(Mesh.PRIMITIVE_TRIANGLES)
		var center=Vector2(m.p.x,m.p.z)
		var half=acos(.1) if m.kind==2 else PI
		for j in 48:
			var start=PI*.5-m.yaw-half
			var a=Vector2.from_angle(start+j*half/24.)
			var b=Vector2.from_angle(start+(j+1)*half/24.)
			triangle(ring,center,center+a*1.25,center+b*1.25,terrain,Color(.06,.35,1.,.34))
			for v in [a,a*1.1,b*1.1,a,b*1.1,b]: vertex(ring,center+v*1.25,terrain,Color(.21,.76,1.))
		mesh=ring.commit()
		return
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
