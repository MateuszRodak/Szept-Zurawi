extends RefCounted

# Flat-top axial coordinates; world XZ is also the plane used by navigation.
const SEAL_Z=-55.
const R=68.
const H=R*sqrt(3.)*.5
# Append only: stable indices are used by gates, actor homes and local maps.
const BOG=5
const BOG_GATE=Vector2(-49,2.*H-49.*sqrt(3.))
const BOG_CAMPS=[Vector2(-69,44),Vector2(-101,77),Vector2(-134,47)]
const BOG_TRAILS=[
	[BOG_GATE,Vector2(-55,38),BOG_CAMPS[0],Vector2(-85,60),BOG_CAMPS[1],Vector2(-118,62),BOG_CAMPS[2]],
	[BOG_CAMPS[2],Vector2(-113,30),Vector2(-90,32),BOG_CAMPS[0]],
	[BOG_CAMPS[1],Vector2(-121,95),Vector2(-141,87),Vector2(-150,67),BOG_CAMPS[2]]]
const CELLS=[
	{"axial":Vector2i.ZERO,"title":"Dolina Mgieł","start":true,"color":Color("315947"),"assets":["Wings","SealGate","Rootstock","MailChest","Arch","AnvilBlock","ArmourersTable","RutaHearth","FruitExchange","Apothecary","items/i38","items/i46","items/i47","items/i48","items/i72","items/i73","items/i74","items/i75","items/i76","items/i77","items/i80","items/i81","items/i82","DriftFrame","Fir","Alder","Birch","Sunleaf","Lodge","Fern","Shrine","Schist","Stone","Unicorn"]},
	{"axial":Vector2i(0,1),"title":"Zimowa kraina","finale":{"show":"seal_quest","steps":[["field","seal_quest",2,"Zdaj raport u Witosza"],["field","orb_used",1,"Osadź Żurawit"]]},"color":Color("406686"),"assets":["RimeCrag0","RimeCrag1","RimeFir0","RimeFir1","Rootstock","Watchspire","RimeBear","SnowKeeper","FrostNursery","WoodBay","Windbreak","WinterStore","Lapidary","SnowSupplies"]},
	{"axial":Vector2i(-1,0),"title":"Nawiedzona kopalnia","color":Color("524657"),"assets":["DriftFrame","SlateBeds","Crosscut","OreCart","Choir0","Choir1","GaugePier","items/i50","CinderBasket","GoblinShoring","PitchStake","ShiftHearth","LogStage","HaulGate","PierApproach","PitBellows","ScrapBin","SlagFloor","AnvilBlock","Bloomery","ChainWinch","PitRails","BlueDruse","Ledger","items/i79","items/i75","Schist","Stone"]},
	{"axial":Vector2i(0,-1),"title":"Kraina Ruin","finale":{"after":14,"steps":[["story",15,"Zdaj raport o dzwonie"],["story",5,"Oddaj pióro Mirostowi"]]},"color":Color("786b47"),"assets":["Ledger","ArchiveArch","PilgrimSeat","CourtLamp","ReturnBell","Remnant","Pillar","Procession","AshSnag","Fern","BrokenRampart","Stone","HighPassage","Bulwark","Pikeman"]},
	{"axial":Vector2i(0,-2),"title":"Plac Zamkowy","color":Color("714653"),"assets":["BellWalk","MailChest","MourningKeep","CourierMonument","Ledger","BrokenRampart","AshSnag","Remnant","Stone","Fern","Pillar"]},
	{"axial":Vector2i(-1,1),"title":"Grzęzawisko","color":Color("516444"),"assets":["Stone","Fern","Porter","Porter1","Porter2"]}
]
# Endpoints, shared gate in XZ, setback for peaks, traversable half-width.
const LINKS=[[0,1,Vector2(0,H),14.5,8.],[0,2,Vector2(-49,-2.*H+49.*sqrt(3.)),10.,7.2],[0,3,Vector2(0,-H),8.,3.],[3,4,Vector2(0,-3*H),8.,2.8],[0,BOG,BOG_GATE,16.,5.2]]
const SPIRE=Vector2(19,128)
const UNICORN_GROVE=Vector2(29,-30)
const FROST_PATROL=Vector2(-13,116)
const SNOW_CLEARINGS=[Vector2(-19,97),Vector2(25,106),Vector2(3,151),Vector2(-23,134)]
const WINDING=[Vector2(-113,-65),Vector2(-132,-65),Vector2(-132,-42),Vector2(-105,-42)]
const MEMORIAL=Vector3(-49.,4.1,-121.4)
const LETTER=MEMORIAL+Vector3(16.,0,0)
const COURT_AXIS=Vector2(MEMORIAL.x,MEMORIAL.z)
const ARCHIVE_AXIS=Vector2(LETTER.x,LETTER.z)

static func court_distance(p):
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p,COURT_AXIS,ARCHIVE_AXIS))
const VAULT=Vector2(-110,-86)
const DRIFT=[Vector2(-105,-70),Vector2(-109,-77),VAULT]
const RECORDS=[Vector3(-129,-.85,-51),Vector3(24,4.06,-234),Vector3(0,4.06,-230.7)]
const GALLERIES=[Vector2(-65,-69),Vector2(-65,-81),Vector2(-90,-81),Vector2(-113,-65),Vector2(-105,-42),Vector2(-84,-42),Vector2(-84,-62),Vector2(-90,-81)]
const SHIFT=Vector3(-16,0,-44)
const TRAIL=[Vector2(-49,-9),Vector2(-49,-48),Vector2(-65,-48),Vector2(-65,-56)]
static func center(i):
	var a=CELLS[i].axial
	return Vector2(R*1.5*a.x,H*(2*a.y+a.x))

static func vertices(i):
	var points=PackedVector2Array()
	for j in 6: points.append(center(i)+Vector2.RIGHT.rotated(j*PI/3.)*R)
	return points

static func snow_height(x,z):
	var snow=.68+.56*sin(x*.13+z*.08)+.44*cos(z*.24)+.23*sin(x*.38-z*.18)
	if z>=95.:
		var yard=maxf(absf(x-19.)-7.,absf(z-122.)-5.)
		return lerpf(1.,snow,smoothstep(0.,3.5,yard))
	var banks=smoothstep(2.6,8.,absf(x)-12.*smoothstep(51.,61.,z))
	var drift=.32+.13*sin(.51*x+.22*z)+.12*cos(.74*z-.35*x)+.13*sin(x*.28+z*.33)
	var apron=smoothstep(51.,56.,z)*smoothstep(12.,16.,absf(x))*(.36+.32*cos(.87*z+x))
	var dune=.35*smoothstep(57.,62.,z)*pow(.5+.5*sin(.42*x+.31*z),5.)
	return lerpf(smoothstep(45.,54.,z)*(drift+dune+apron+banks*(4.4+1.5*sin(x*.37+z*.45))),snow,smoothstep(78.,95.,z))

static func region(p):
	var best=INF
	var found=0
	for i in CELLS.size():
		var d=center(i).distance_squared_to(Vector2(p.x,p.z))
		if d<best:
			best=d
			found=i
	return found

static func nearby(p,radius):
	var ids=[region(p)]
	for link in LINKS:
		if Vector2(p.x,p.z).distance_to(link[2])<radius:
			for i in [link[0],link[1]]:
				if i not in ids: ids.append(i)
	return ids

static func bounds():
	var area=Rect2(center(0),Vector2.ZERO)
	for id in CELLS.size():
		for v in vertices(id): area=area.expand(v)
	return area

# A dogleg from the west winch keeps the hot hall out of sight until the last bend.
const HAUL=[Vector2(-132,-42),Vector2(-132,-34),Vector2(-126,-26),Vector2(-118,-25),Vector2(-111,-20),Vector2(-101,-17),Vector2(-94,-21),Vector2(-89,-23),Vector2(-81,-19)]
const CROSSCUT=[HAUL[1],Vector2(-140,-35),Vector2(-147,-36)]
const PIT=Vector2(-124,-25)
const HALL=Vector2(-81,-21)
const FURNACE=Vector3(-81,-.48,-24)
