extends RefCounted
const GOODS=preload("res://scripts/catalog.gd")
const JOBS=["Górnictwo","Drwalstwo","Zielarstwo","Skórowanie","Rybołówstwo"]
const JOB_DESCRIPTIONS=[
	"Wydobywaj rudy i węgiel z żył skalnych.",
	"Ścinaj drzewa i pozyskuj drewno z powalonych pni.",
	"Zbieraj zioła, grzyby i owoce leśne.",
	"Pozyskuj skóry i futra z pokonanych zwierząt.",
	"Łów ryby w ławicach przy brzegu."]
const XP=[0,30,80,150]
# Profession, required rank, seconds per action, replenishment seconds, world asset
const TYPES={
	40:[0,1,3.8,245,72],41:[0,1,3.4,240,73],42:[0,2,4.4,320,74],43:[0,3,5.,680,75],
	44:[1,1,4.1,200,76],45:[1,2,5.2,320,77],
	46:[2,1,1.6,125,46],47:[2,2,2.,185,47],48:[2,3,2.4,605,48],
	GOODS.HIDE:[3,1,3.1,0,0],GOODS.FUR:[3,1,4.1,0,0],49:[4,1,5.,95,0],50:[4,2,6.,160,0]}
# Site IDs 44/45 retain their original model and timing. Append new points in
# sites(), never in POINTS, because the world save stores depletion by index.
const WOOD_SAMPLE=Vector3(-14,0,8)
# Site profiles are independent of coordinates and shared by different trees.
const FALLEN={"source":"fallen","tree":false,"name":"Powalona sosna","base":GOODS.WOOD,"variant":GOODS.DRY_WOOD}
const OAK={"source":"oak","tree":false,"name":"Powalony dąb","base":GOODS.WOOD,"variant":GOODS.DRY_WOOD}
const PINE={"source":"pine","tree":true,"name":"Sosna","base":GOODS.WOOD,"variant":GOODS.RESIN_WOOD}
const BANK_LOG={"source":"bank_log","tree":false,"name":"Pień przy wodzie","base":GOODS.WOOD,"variant":GOODS.WET_WOOD}
const BANK_PINE={"source":"bank_pine","tree":true,"name":"Sosna nad wodą","base":GOODS.WOOD,"variant":GOODS.WET_WOOD}
# Keep school IDs, reach and depletion indices independent of the catch.
const PERCH={"source":"perch","species":0,"name":"Ławica okoni","base":GOODS.FISH,"variant":GOODS.STRIPED_FISH}
const TROUT={"source":"trout","species":1,"name":"Pstrągi strumieniowe","base":GOODS.FISH,"variant":GOODS.GOLDEN_FISH}
const CAVE_TROUT={"source":"cave_trout","species":2,"name":"Pstrągi jaskiniowe","base":GOODS.FISH,"variant":GOODS.DARK_FISH}
const BOLETE={"source":"bolete","name":"Borowik","base":GOODS.MUSHROOM,"variant":GOODS.FLESHY_CAP}
# Append-only order for depletion IDs. Geometry belongs to the source.
const Marsh=preload("res://scripts/marsh.gd")
const MARSH_CAPS=[
	{"source":"mudcap","name":"Błotniak","base":GOODS.MUSHROOM,"variant":GOODS.FLESHY_CAP,"rank":1,"xp":10,"seconds":1.8,"regrow":150,"cap":["d26028",.21,.11,.93]},
	{"source":"moss_cap","name":"Mszak","base":GOODS.MUSHROOM,"variant":GOODS.YOUNG_CAP,"rank":2,"xp":12,"seconds":2.,"regrow":185,"cap":["c4b65b",.116,.13,.86]},
	{"source":"bog_cap","name":"Bagiennik","base":GOODS.MUSHROOM,"variant":GOODS.DRIED_CAP,"rank":3,"xp":16,"seconds":2.4,"regrow":225,"cap":["a95544",.214,.052,1.35]}]
const CAP_BEDS=[
	[-57,35,0],[-60,43,1],[-74,32,1],[-81,51,0],[-97,35,2],[-112,26,1],
	[-123,39,2],[-113,61,0],[-91,69,1],[-106,91,2],[-50.7,36.55,0],[-148,69,2]]
const VARIANT_PER_LEVEL=1
const VARIANT_CAP=50
const WINTER_PINE={"source":"winter_pine","name":"Sosna szadziowa","tree":true,"base":GOODS.WOOD,"variant":GOODS.RESIN_WOOD,"rank":4,"xp":22,"seconds":5.6,"regrow":300,"amount":2}
const WINTER_GROVES=[Vector2(-10,97),Vector2(12,104),Vector2(-26,113),Vector2(-13,127),Vector2(31,137),Vector2(-8,150)]
static func gather_rule(site):
	var spec=TYPES[site[0]]
	var rule={"rank":spec[1],"xp":8+2*spec[1],"seconds":spec[2],"regrow":spec[3]}
	if site[0]==GOODS.MUSHROOM: rule.merge(BOLETE)
	if spec[0]==4:
		rule.merge(PERCH if site[0]==49 else TROUT)
	if site[0] in GOODS.SKIN_VARIANTS:
		rule.base=site[0]
		rule.variant=GOODS.SKIN_VARIANTS[site[0]]
	if site.size()>2: rule.merge(site[2],true)
	return rule

# Stable append-only site IDs. A single receipt represents a source type
# across all of its gathering points in the same region.
static var representatives=[]
static func site_source(index):
	if not representatives:
		var types={}
		var points=sites()
		for i in points.size():
			var point=points[i]
			var key=[gather_rule(point).get("source",point[0]),Hex.region(point[1])]
			if key not in types: types[key]=i
			representatives.append(types[key])
	return "site:"+str(representatives[index] if index>=0 and index<representatives.size() else index)

static func outputs(site):
	var rule=gather_rule(site)
	return [rule.base,rule.variant] if rule.has("variant") else [site[0]]

# A preview never rolls loot or records a discovery.
static func featured(site):
	return outputs(site).back()

static var jobs_with_variants={}
static func variant_jobs():
	if not jobs_with_variants:
		for item in GOODS.VARIANT_DROPS: jobs_with_variants[profession(item)]=true
	return jobs_with_variants

static func variant_chance(level):
	return clampi(level*VARIANT_PER_LEVEL,0,VARIANT_CAP)

static func material_for(rule,level,roll):
	return rule.variant if roll<=variant_chance(level) else rule.base

static func requirement(job,required,current):
	return "%s • masz poz. %d, wymaga %d"%[JOBS[job],current,required]

const POINTS={
	40:[[-17,-5.5],[-53,-5],[-45,-7],[-53,-9],[-45,-11],[-53,-13],[-37,-18],[-53,-17]],
	41:[[-26,-5.5],[-45,-5],[-53,-7],[-40,-12],[-53,-15],[-45,-19]],
	42:[[-36,-5.5],[-45,-9],[-53,-11],[-34,-12],[-53,-19],[-45,-21]],
	43:[[-53,-21],[-34,-18],[-53,-23]],
	44:[[-14,8,FALLEN],[-17,11,PINE],[-20,8,FALLEN],[-24,14,PINE],[-28,11,FALLEN],[-35,10,PINE],
		[-39,16,FALLEN],[-52,13,PINE],[14,12,BANK_LOG],[19,15,BANK_PINE],[27,12,BANK_PINE]],
	45:[[-43,12,OAK],[-46,19,OAK],[-54,12,OAK],[-46,23,OAK]],
	46:[[12.8,1],[16,7.5],[21,7.8],[25.5,4],[24.6,0],[22,-1.7],[17,-1.8],[21.2,13],[25.4,17]],
	47:[[-22,10],[-32,14],[-39,12],[-44,19],[-52,15],[19,18],[26,22]],
	48:[[-44,26],[-43,33],[-40,35],[6,-39]],
	49:[[14,3],[19,6],[24,3],[19,0],[21,5],[16,1]],
	50:[[22.06,11],[23.88,16],[22.36,22],[23.7,29]]}
const DEPOT=Vector3(-5.88,0,7.44)
static func at_depot(p):
	return p.distance_to(DEPOT)<2.35 and p.x>DEPOT.x-.3

# Existing site indices are persistent. Each group shares one active face.
static func veins():
	var end=sites(true).size()
	return [[0],[8],[14],[1,2,3],[4,5,6,7],[9,10],[11,12,13],[15,16,17],[18,19,end-1],[20,22],[21,end-2],[end,end+1],[end+2,end+3],[end+7,end+8]]

const YIELDS={40:[2,5],41:[2,3],42:[2,4],43:[2,3]}
const WORKSHOP=Vector3(-3.85,0,-11.34)
const FORGE=Vector3(-6.07,0,-9.05)
const ANVIL=Vector3(-2.87,0,-8.16)
const BENCH=Vector3(-4,0,-5.7)
const HEARTH=Vector3(-5,0,2)
# A school is the source. Its species is independent of the rolled material.
const FISH_SPECIES=["Okoń","Pstrąg strumieniowy","Pstrąg jaskiniowy"]

static func profession(k):
	if k in GOODS.MUSHROOMS: return HERBALISM
	if k in GOODS.FISHES: return 4
	if k in GOODS.WOODS: return 1
	if k in GOODS.SKIN_VARIANTS.values(): return 3
	if TYPES.has(k): return TYPES[k][0]
	for plan in MILL:
		if plan[0]==k: return plan[4]
	return -1

# Output, input units, gold, yield, profession, rank, work station.
const MILL=[
	[54,[40],0,1,0,1,"smelter"],[55,[42,41],0,1,0,2,"smelter"],[56,[43,41],0,1,0,3,"smelter"],
	[52,[44],0,1,1,1,"bench"],[53,[44],0,1,1,1,"bench"],[52,[45],0,2,1,2,"bench"],
	[51,[GOODS.HIDE],0,1,3,1,"bench"],[51,[GOODS.THICK_FUR],1,2,3,2,"bench"],
	[1,[54,52,51],2,1,0,1,"workshop"],[56,[73,73,41],0,1,0,2,"smelter"]]
const MEALS=[[30,0,[21]],[31,0,[21,38]],[32,0,[38,38]]]
const KITCHEN=[
	[30,[21],0,1,3,1],[31,[21,38],0,1,2,1],[57,[GOODS.FISH,46],0,1,4,1],
	[58,[47,46],0,1,2,2],[59,[48,47,18],0,1,2,3],[60,[GOODS.GOLDEN_FISH,46,46],0,1,4,3],
	[29,[21,46],0,2,2,1]]
const HERBALISM=2
const PROFESSION_CAP=30
# Mining, logging, herbalism, skinning, fishing. Preserve the first four ranks.
const CURVES=[[76,15],[65,11],[90,20],[65,7],[70,13]]

static func max_rank(_job):
	return PROFESSION_CAP

static func threshold(job,level):
	if level<=XP.size(): return XP[level-1]
	var n=level-XP.size()
	var curve=CURVES[job if job>=0 else HERBALISM]
	return XP[-1]+curve[0]*n+curve[1]*n*n

static func rank(xp,job=-1):
	if xp<0: return 0
	var result=1
	while result<max_rank(job) and xp>=threshold(job,result+1): result+=1
	return result

static func gather_time(level):
	return 1.-.04*mini(level-1,3)-.005*maxi(0,level-4)

static func work_time_factor(job,level,tool):
	return (.82 if tool>=66 else 1.)*gather_time(mini(level,4) if job==0 else level)

static func guaranteed_extra(level,required):
	return int(level>=4 and required==1)

static func extra_chance(level,tool):
	return .08+.085*mini(level-1,3)+.01*maxi(0,level-4)+(.2 if tool>=66 else 0.)

static func award(skills,job,amount):
	if skills[job]<0: return 0
	var room=maxi(0,threshold(job,max_rank(job))-skills[job])
	var earned=mini(amount,room)
	skills[job]+=earned
	return earned

const Hex=preload("res://scripts/hex.gd")
static func sites(legacy=false):
	var list=[]
	for k in POINTS:
		for pos in POINTS[k]:
			var site=[k,Vector3(pos[0],0,pos[1])]
			if pos.size()>2 and not legacy: site.append(pos[2])
			list.append(site)
	# Append sites to preserve depletion IDs of existing deposits.
	list.append([43,Vector3(-37,0,-12)])
	list.append([42,Vector3(-40,0,-18)])
	if legacy: return list
	for pair in list:
		if pair[0]<=43 and pair[1].z< -10: pair[1]+=Hex.SHIFT
	list[18][1]=Vector3(-76,0,-85)
	list[22][1]=Vector3(-85,0,-85)
	# Two ore pockets alternate faces without reindexing any previous seam.
	for x in [-120,-127]: list.append([42,Vector3(x,-.85,-69)])
	for x in [-126,-118]: list.append([43,Vector3(x,-.85,-46)])
	for x in [-123.,-120.,-117.]: list.append([50,Vector3(x,-1.22,-52.5),CAVE_TROUT])
	for x in [-148,-145]: list.append([42,Vector3(x,-1.,-43)])
	for p in WINTER_GROVES:
		list.append([44,Vector3(p.x,Hex.snow_height(p.x,p.y),p.y),WINTER_PINE])
	for bed in CAP_BEDS:
		var pos=Vector2(bed[0],bed[1])
		list.append([GOODS.MUSHROOM,Vector3(pos.x,Marsh.height(pos),pos.y),MARSH_CAPS[bed[2]]])
	return list

# Stable recipe indices. Apprentice plans replace missing tools after training.
static func tools():
	var plans=[]
	for j in 5: plans.append([61+j,[],0,1,j,1])
	for j in 5: plans.append([66+j,[[55,52],[55,52],[54,52],[55,51],[52,51,54]][j],5,1,j,3])
	return plans

static var REMELT=MILL.size()+KITCHEN.size()+tools().size()
const CRUCIBLE=Hex.FURNACE+Vector3(0,0,3.05)
const SCRAP_PLAN=[55,[23,23],0,1,0,1]

# Keys also identify the world props and recorded sources. Reach is measured
# from the nearest point of the working edge, not the middle of a long table.
const STATIONS={
	"bench":{"point":BENCH,"title":"Stół Ruty","icon":61},
	"smelter":{"point":FORGE,"title":"Piec Ruty","icon":54,"edge_z":.96},
	"workshop":{"point":WORKSHOP,"title":"Warsztat Ruty","icon":1,"edge_x":.94},
	"anvil":{"point":ANVIL,"title":"Kowadło Ruty","icon":55},
	"hearth":{"point":HEARTH,"title":"Palenisko Malwy","icon":58},
	"foundry":{"point":CRUCIBLE,"title":"Huta goblinów","icon":55,"reach":2.7}
}

static func station(index):
	if index<MILL.size(): return MILL[index][6]
	if index<MILL.size()+KITCHEN.size() or index>REMELT: return "hearth"
	return "foundry" if index==REMELT else "bench"

static func anchor(key,p):
	var spec=STATIONS[key]
	var point=spec.point
	if spec.has("edge_x"): point.x+=clampf(p.x-point.x,-spec.edge_x,spec.edge_x)
	if spec.has("edge_z"): point.z+=clampf(p.z-point.z,-spec.edge_z,spec.edge_z)
	return point

static func in_range(key,p):
	var point=anchor(key,p)
	return absf(p.y-point.y)<=1.45 and p.distance_to(point)<STATIONS[key].get("reach",2.2)

static func recipe(index):
	if index==REMELT: return SCRAP_PLAN
	return (MILL+KITCHEN+tools())[index]

static func reach(job):
	return [2.65,2.55,2.30,2.55,2.70,2.70][job]

# Site origins are at ground level. Ignore small height differences on slopes.
static func within(p,point,job):
	return absf(p.y-point.y)<=1.45 and Vector2(p.x-point.x,p.z-point.z).length()<=reach(job)

const CACHE=Vector3(-33.4,0,-15)+Hex.SHIFT
static func outward(point):
	if point.z< -44: point-=Hex.SHIFT
	if point.z==-12: return Vector3.FORWARD
	if point.z==-18: return Vector3.BACK
	if point.x==-53: return Vector3.RIGHT
	if point.x==-45: return Vector3.LEFT
	return Vector3.BACK

static func mining_hint(position,point):
	var offset=position-point
	if not within(position,point,0) or offset.dot(outward(point))<.2:
		return "Podejdź od odsłoniętej strony"
	return ""

# Partition the shore into catchments sharing the existing school leases.
static func fishing_water(p):
	if absf(p.x+120.)<=4.2 and p.z>=-53. and p.z<=-49.:
		return [50,Vector3(p.x,-1.22,maxf(-54.,p.z-1.85))]
	var delta=Vector2(p.x-19.,(p.z-3.)/.72)
	var radius=delta.length()
	if radius>=3.5 and radius<=7.85:
		var cast=delta.normalized()*(4.42 if radius>=5.4 else 3.2)
		return [49,Vector3(19.+cast.x,0,3.+cast.y*.72)]
	if p.z>=6. and p.z<=32.:
		var center=23.+sin(p.z*.46)
		if absf(p.x-center)<2.57:
			return [50,Vector3(center,0,p.z)]
	return []

static func school(sites,p,water):
	if water.is_empty(): return -1
	var closest=-1
	var best=INF
	for i in sites.size():
		if sites[i][0]!=water[0]: continue
		var distance=sites[i][1].distance_squared_to(p)
		if distance<best:
			best=distance
			closest=i
	return closest
