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
	["Strike",1.24,.22,.85,5.6,2.7],
	["Strike",.65,.23,.55,4.2,0.],
	["Crush",.82,.22,.73,3.8,0.],
	["Strike",.55,.22,.45,3.,0.],
	["Rush",.85,.30,1.05,6.6,0.],
	["Kick",.53,.24,.68,2.4,0.],
	["Trample",.67,.28,.88,6.9,0.],
	["Stomp",.78,.26,1.08,5.5,0.],
	["BuckLeft",.50,.24,.77,2.9,0.],
	["BuckRight",.29,.24,.77,2.9,0.]]

# Keep melee engagement distance independent from the footprint.
const ENGAGE=[2.24,3.55,3.32,2.17,2.92,2.55,2.65,2.83,3.75,2.4,3.65,2.65,2.65,4.1,3.05,2.9,6.6,3.35,2.52,3.6,5.6,3.45,7.,3.8,2.7,5.9,4.7,3.5,3.1,2.65,5.3,2.45,5.7,4.5,2.6,2.6]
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
const LABELS=["Ugryzienie","Skok","Wypad","Cięcie","Zamach","Obrót","Rozszarpanie","Ciężkie cięcie","Pchnięcie","Cios kilofem","Wiercenie","Tąpnięcie","Zamach łapą","Szarża","Przygniecenie","Lodowa gałąź","Sopel","Pęknięcie szadzi","Rąbanie","Blok i kontratak","Sztych","Podcięcie","Przeszycie","Wypad zza tarczy","Obrót tarczą","Przebicie","Odprysk","Rozszarpanie pazurami","Krzyżowe cięcie","Zamach półksiężycem","Skok drapieżnika","Kopnięcie","Szarża jednorożca","Fala polany","Wierzganie",""]
# Combat intensity controls damage, sound and warnings independently of book slots.
const IMPACT=[0,1,1,0,0,2,2,2,1,0,1,2,0,1,2,0,1,2,0,2,0,1,2,1,2,1,1,1,2,0,2,0,2,2,1,1]
const LINE=[1,2,8,10,13,16,20,22,23,25]
const CLAW_RAKE=27
const CLAW_CROSS=28
const CLAW_SWEEP=29
const CLAW_LEAP=30
const HOOF_KICK=31
const UNICORN_CHARGE=32
const UNICORN_WAVE=33
const UNICORN_BUCK=34
const UNICORN_BUCK_RIGHT=35
# Every attack has one owner. A follow-up phase is never a separate skill.
const GUARD=-1
const SHATTER=26
const ATTACKS={
	Book.Attribute.WOLF:[0,1,6],
	Book.Attribute.GOBLIN:[3,2,7],
	Book.Attribute.UNDEAD:[4,8,5],
	Book.Attribute.BEAR:[12,13,14],
	Book.Attribute.SNOWMAN:[15,16,17],
	Book.Attribute.UNICORN:[UNICORN_BUCK,UNICORN_CHARGE,UNICORN_WAVE],
	Book.Attribute.WARRIOR:[GUARD],
	Book.Attribute.SHIELD:[18,23,24,19],
	Book.Attribute.SPEAR:[20,25,22,21],
	Book.Attribute.MINER:[9,10,11,SHATTER],
	Book.Attribute.CLAWS:[CLAW_RAKE,CLAW_CROSS,CLAW_SWEEP,CLAW_LEAP],
	Book.Attribute.HOOVES:[HOOF_KICK]}
const FOLLOW_UP={UNICORN_BUCK_RIGHT:UNICORN_BUCK}
static func owner(move):
	return owners[FOLLOW_UP.get(move,move)]

static func label(move):
	return "Garda" if move==GUARD else LABELS[FOLLOW_UP.get(move,move)]

static func clip(variant,move):
	var action=MOVES[move][0]
	return Book.VARIANTS[variant].get("clips",{}).get(action,action)

const DAMAGE_SCALE={CLAW_RAKE:1.04,CLAW_CROSS:1.25,CLAW_SWEEP:.94,CLAW_LEAP:1.38,
	HOOF_KICK:.95,UNICORN_CHARGE:1.32,UNICORN_WAVE:1.16,UNICORN_BUCK:1.08,UNICORN_BUCK_RIGHT:1.08}
const COOLDOWN={CLAW_RAKE:2.45,CLAW_CROSS:3.05,CLAW_SWEEP:1.90,CLAW_LEAP:3.75,
	HOOF_KICK:2.05,UNICORN_CHARGE:3.10,UNICORN_WAVE:3.45,UNICORN_BUCK:2.6}
const PHASES={UNICORN_CHARGE:3,UNICORN_WAVE:3,UNICORN_BUCK:2}
const PHASE_DELAY=.43
const LEAP_DISTANCE=3.35
const CHARGE_STEP=2.05

const SPECIALS={
	GUARD:{"key":"guard","tip":"Chroni przód przez 1,15 s. Ciężki cios przełamuje gardę."},
	19:{"key":"riposte","tip":"Blok przez 1,72 s. Trafienie wyzwala kontrę po 1,4 s."},
	21:{"key":"trip","tip":"Trafienie spowalnia ruch o 35% na 2,5 s."},
	SHATTER:{"key":"shatter","tip":"Wachlarz odłamków odbiera 15 pkt wytrzymałości."}}
# Permanent item IDs. Never derive them from a card's display order.
const STYLE_EGGS={
	GUARD:108,18:109,23:110,24:111,19:112,20:113,25:114,22:115,21:116,
	9:117,10:118,11:119,SHATTER:120,CLAW_RAKE:121,CLAW_CROSS:122,
	CLAW_SWEEP:123,CLAW_LEAP:124,HOOF_KICK:125}
const SLOW_TIME=2.5
const SLOW_FACTOR=.65
static var owners={}
static func _static_init():
	for key in ATTACKS:
		var category=Book.ATTRIBUTES[key].category
		if category=="family": assert(ATTACKS[key].size()==Book.UNLOCK.size())
		for move in ATTACKS[key]:
			assert(not owners.has(move) and move not in FOLLOW_UP)
			assert((category=="style")==STYLE_EGGS.has(move))
			owners[move]=key

static func mastery_rank(move):
	var attack=FOLLOW_UP.get(move,move)
	var key=owner(attack)
	if Book.ATTRIBUTES[key].category!="family": return 0
	return Book.UNLOCK[ATTACKS[key].find(attack)]

static func known(u,move):
	var attack=FOLLOW_UP.get(move,move)
	if attack in STYLE_EGGS: return (u.imprints & Book.egg_bit(STYLE_EGGS[attack]))!=0
	return Book.level(u.bestiary[owner(move)])>=mastery_rank(move)

static func telegraphed(u,move):
	return move in DAMAGE_SCALE or IMPACT[move]==2 or move in SPECIALS or known(u,move)

# A style can propose a move or yield to the family rotation.
static func style_move(style,distance,previous,serial,rear):
	var moves=ATTACKS.get(style,[])
	match style:
		Book.Attribute.HOOVES:
			if rear and distance<2.35: return HOOF_KICK
		Book.Attribute.CLAWS:
			if distance>3.4 and (distance>=4. or previous!=CLAW_LEAP): return CLAW_LEAP
			if distance<=3.4 and serial%5<3: return [CLAW_SWEEP,CLAW_RAKE,CLAW_CROSS][serial%5]
		Book.Attribute.MINER:
			if serial%4==1: return SHATTER
			if serial%8==0: return moves[1] if distance>2.2 else moves[0]
			if serial%4==2 and distance<2.5: return moves[2]
		Book.Attribute.SHIELD:
			if serial%3==1: return null
			if serial%4==3 and distance<2.56: return moves[2]
			return moves[1] if distance>2.36 or serial%4==3 else moves[0]
		Book.Attribute.SPEAR:
			if serial%3==2: return null
			if serial%4==3: return moves[2]
			if distance<3.3 and previous!=21: return 21
			return moves[1] if serial%3==1 else moves[0]
	return null

static func choose(variant,distance,previous,serial=0,rear=false):
	var style=Book.attribute(variant,"style")
	var move=style_move(style,distance,previous,serial,rear)
	if move!=null: return move
	var family=Book.attribute(variant,"family")
	var moves=ATTACKS[family]
	if family==Book.Attribute.UNICORN:
		if distance>2.65: return UNICORN_CHARGE
		return UNICORN_WAVE if serial%2==0 else UNICORN_BUCK
	if family==Book.Attribute.BEAR:
		if distance>3.4: return moves[1]
		return moves[2] if serial%5==4 else moves[0]
	if family==Book.Attribute.SNOWMAN:
		if serial%3==2 and distance<3.2: return moves[2]
		return moves[1] if distance>2.7 or serial%4==1 else moves[0]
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

# Shape coordinates are local X/Z with positive Z pointing along the attack.
static func rectangle(center,width,length,angle=0.):
	var corners=PackedVector2Array()
	for sign_pair in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		var corner=sign_pair*Vector2(width,length)*.5
		corners.append(center+corner.rotated(angle))
	return corners

static func cross(center,width,length,angle=0.):
	return [rectangle(center,width,length,angle),rectangle(center,width,length,angle+PI*.5)]

static func disc(center,radius):
	var points=PackedVector2Array()
	for i in 16: points.append(center+Vector2.from_angle(i*TAU/16.)*radius)
	return points

static func band(center,inner,outer,start,extent,steps):
	var points=PackedVector2Array()
	for i in steps+1: points.append(center+Vector2.from_angle(start+extent*i/steps)*outer)
	for i in range(steps,-1,-1): points.append(center+Vector2.from_angle(start+extent*i/steps)*inner)
	return points

static func pattern(id,phase=0):
	match id:
		CLAW_RAKE:
			var slashes=[]
			for x in [-.91,0.,.91]: slashes.append(rectangle(Vector2(x,2.),.38,3.6))
			return slashes
		CLAW_CROSS: return cross(Vector2(0,1.85),.58,3.85,PI*.25)
		CLAW_SWEEP: return [band(Vector2.ZERO,1.27,2.93,.16,PI-.32,12)]
		CLAW_LEAP: return [disc(Vector2(0,LEAP_DISTANCE),1.65)]
		HOOF_KICK: return [disc(Vector2(-.52,-1.48),.46),disc(Vector2(.52,-1.48),.46)]
		UNICORN_CHARGE: return [rectangle(Vector2(0,CHARGE_STEP*(phase+.5)),1.54,CHARGE_STEP+.18)]
		UNICORN_WAVE:
			var parts=[]
			var inner=1.05+phase*1.17
			for i in 4: parts.append(band(Vector2.ZERO,inner,inner+1.17,i*PI*.5,PI*.5,5))
			return parts
		UNICORN_BUCK,UNICORN_BUCK_RIGHT:
			var side=-1. if id==UNICORN_BUCK else 1.
			return [disc(Vector2(side*1.36,-.52),.76),disc(Vector2(side*.54,.90),.74)]
	return [outline(id,Vector2.ZERO,0.)]

static func subtract(parts,mask):
	var result=[]
	for part in parts:
		result.append_array(Geometry2D.clip_polygons(part,mask))
	return result

# Freeze visibility as well as aim. The server sends these exact polygons to clients.
const WEST=Rect2(-141,-74,36,24)
static func area(id,p,yaw,routes,west=false,phase=0):
	var center=Vector2(p.x,p.z)
	var parts=[]
	if DAMAGE_SCALE.has(id):
		for local in pattern(id,phase):
			var part=PackedVector2Array()
			for q in local: part.append(center+q.rotated(-yaw))
			parts.append(part)
	else: parts.append(outline(id,center,yaw))
	if west:
		var clipped=[]
		var boundary=PackedVector2Array([WEST.position,Vector2(WEST.end.x,WEST.position.y),WEST.end,Vector2(WEST.position.x,WEST.end.y)])
		for part in parts: clipped.append_array(Geometry2D.intersect_polygons(part,boundary))
		parts=clipped
	elif deep(p):
		var clipped=[]
		var boundary=workings()
		for part in parts: clipped.append_array(Geometry2D.intersect_polygons(part,boundary))
		parts=clipped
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
	if absf(p.x)<12+size and absf(p.z)<14+size: parts=subtract(parts,routes.village)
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
	if (Book.style(m)==Book.Attribute.SHIELD or m.get("read_guard",false)) and m.guard and m.hp>0:
		show()
		var key=Vector3(m.p.x,m.yaw,m.p.z)
		if stamp==-2-m.serial and guard_transform==key: return
		guard_transform=key
		stamp=-2-m.serial
		tint.albedo_color=Color.WHITE
		var ring=SurfaceTool.new()
		ring.begin(Mesh.PRIMITIVE_TRIANGLES)
		var center=Vector2(m.p.x,m.p.z)
		var half=acos(.1) if Book.style(m)==Book.Attribute.WARRIOR else PI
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
	var phase_stamp=m.serial*4+int(m.get("phase",0))
	if stamp==phase_stamp: return
	stamp=phase_stamp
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
