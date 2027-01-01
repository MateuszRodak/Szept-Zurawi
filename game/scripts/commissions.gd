extends RefCounted

const T=preload("res://scripts/resources.gd")
const C=T.GOODS
const Book=C.Book
const Quest=preload("res://scripts/campaign.gd")
const Hex=T.Hex

# Balance. Tier numbers are 1..3. Zero bounds exclude a template at that tier.
const WEIGHTS=[10,30,60]
const PAY_PERCENT=[100,110,120]
const BASE_GOLD=100
const GOLD_VARIANCE=5
const ADVANCED_SIZE=Vector2i(3,4)
const MAX_LEVEL_GAP=2
const SURVEY_STEP=12
const STANDARD_SPAWNS=5.
const STANDARD_RESPAWN=60.
const LEVEL_COST=.085
const MIN_HUNT_FACTOR=.065
const STANDARD_REGROW=220.
const SKILL_RATE=.01
const SKILL_STEPS=20
const MEADOW_RATE=.8
const COIN_COST=.5
const BANDS={
	"loot":[[],[60,108],[12,26]],
	"gather":[[100,180],[190,260],[18,44]],
	"mine":[[85,155],[160,230],[20,52]],
	"tree":[[38,66],[85,126],[9,22]],
	"fish":[[55,95],[115,175],[9,24]],
	"species":[[],[55,100],[2,9]],
	"skin":[[],[104,158],[12,32]],
	"rare":[[],[110,180],[18,46]], # Expected harvests before converting to units.
	"family":[[],[155,225],[22,44]],
	"variant":[[],[135,205],[18,38]],
	"make":[[],[34,72],[5,14]],
	"cook":[[],[28,54],[4,10]],
	"smelt":[[],[42,86],[6,16]],
	"survey":[[8,14],[],[4,9]],
}
const TITLES=["Praca na szlaku","Długi dyżur","Wyprawa kurierska"]
const TIERS=["I  ·  Podstawowe","II  ·  Średnie","III  ·  Zaawansowane"]
const COLORS=[Color("a8d98a"),Color("60ad55"),Color("347a43")]
const VERBS={"loot":"Zdobądź z łupu","gather":"Zbierz","mine":"Wydobądź","rare":"Pozyskaj","cook":"Ugotuj","make":"Wytwórz","smelt":"Przetop"}
const ACTIVITIES={"tree":"Zetnij stojące drzewa","fish":"Złów ryby","skin":"Oskóruj zwierzęta","vein":"Wyczerp żyły rudy"}

static func label(g):
	match g.event:
		"family": return "Pokonaj · "+Book.ATTRIBUTES[g.target].plural
		"variant": return "Pokonaj · "+Book.title(g.target)
		"species": return "Złów · "+T.FISH_SPECIES[g.target]
		"survey": return "Zbadaj różne sektory · "+Hex.CELLS[g.target].title
	if ACTIVITIES.has(g.event): return ACTIVITIES[g.event]
	return VERBS[g.event]+" · "+C.D[g.target][0]

static func objective(event,target,total,done=0):
	var g={"event":event,"target":target,"total":total,"done":done}
	if event=="survey": g.cells=[]
	return g

static func offer(tier,goals,gold,ticket):
	return {"tier":tier,"goals":goals,"gold":gold,"ticket":ticket,"ready":goals.all(func(g): return g.done==g.total)}

# Shared spawn and resource metadata. Built once by the server, never per NPC.
var habitats={}
var sites=[]
var residents={}
var rng=RandomNumberGenerator.new()

func configure(mobs,levels,respawns,positions):
	for m in mobs:
		var variant=Book.identify(m)
		if not habitats.has(variant):
			habitats[variant]={"level":levels[m.kind],"delay":respawns[m.kind][0],"zones":[]}
		habitats[variant].zones.append(Hex.region(m.home))
	for site in T.sites():
		sites.append([Hex.region(site[1]),T.TYPES[site[0]][0],T.gather_rule(site),T.outputs(site)])
	for owner in positions.size():
		var key=grid(positions[owner])
		if not residents.has(key): residents[key]=[]
		residents[key].append(owner)

const CELL=20.
const INTEREST=preload("res://scripts/npc_markers.gd").READY_RANGE+2.

static func grid(p):
	return Vector2i(floori(p.x/CELL),floori(p.z/CELL))

func nearby(u,p,positions):
	var result={}
	var center=grid(p)
	var radius=ceili(INTEREST/CELL)
	for x in range(-radius,radius+1):
		for z in range(-radius,radius+1):
			for owner in residents.get(center+Vector2i(x,z),[]):
				if p.distance_squared_to(positions[owner])<INTEREST*INTEREST and u.order_book.rows.has(owner):
					result[owner]=u.order_book.rows[owner]
	return result

static func candidate(pool,event,target,group,factor=1.):
	pool.append({"event":event,"target":target,"group":group,"factor":factor})

static func knows(u,item):
	return u.materials.has(str(item))

static func has_input(available,k):
	return C.ingredients(k).any(func(item): return available.has(item))

# Only known and reproducible sources count. A previous purchase or a recipe
# preview does not prove that the character can harvest a resource.
func pool(u):
	var out=[]
	var available={}
	var families={}
	var loot={}
	var skinnable={}
	for variant in Book.members(u.species):
		if not habitats.has(variant): continue
		var h=habitats[variant]
		if u.level<mini(C.XP.size(),h.level-MAX_LEVEL_GAP): continue
		var count=h.zones.filter(func(z): return z in u.regions).size()
		if count==0: continue
		var kind=Book.VARIANTS[variant].kind
		var family=Book.family(kind)
		var density=sqrt(count/STANDARD_SPAWNS)*sqrt(STANDARD_RESPAWN/h.delay)
		var effort=clampf(density/(1.+LEVEL_COST*(h.level-1)),MIN_HUNT_FACTOR,1.)
		candidate(out,"variant",variant,"combat",effort)
		families[family]=maxf(families.get(family,0.),effort)
		for k in C.DROPS[kind]:
			if not knows(u,k): continue
			available[k]=true
			if C.material(k) and not k in C.GATHER_TIERS:
				loot[k]=maxf(loot.get(k,0.),effort*C.DROPS[kind][k])
		if kind in C.SKIN: skinnable[C.SKIN[kind]]=true
	for k in loot: candidate(out,"loot",k,"combat",loot[k])
	for family in families: candidate(out,"family",family,"combat",families[family])
	var sources={}
	var variants={}
	var schools={}
	var trees=false
	var fishing=false
	for i in sites.size():
		var site=sites[i]
		var job=site[1]
		var rule=site[2]
		if site[0] not in u.regions or not Quest.trained_for(u,job) or not u.kit[job]: continue
		var rank=T.rank(u.skills[job],job)
		if rank<rule.rank: continue
		if rule.get("tree",false): trees=true
		if job==4:
			fishing=true
			for k in site[3]:
				if T.site_source(i) in u.materials.get(str(k),[]): schools[rule.species]=rule.rank
		for k in site[3]:
			if not knows(u,k): continue
			var rate=minf(1.,sqrt(STANDARD_REGROW/rule.regrow))*(1.+SKILL_RATE*mini(SKILL_STEPS,rank-1))
			if k==rule.get("variant",-1):
				variants[k]=T.variant_chance(rank)/100.
				if variants[k]<=0: continue
				rate*=variants[k]
			sources[k]=maxf(sources.get(k,0.),rate)
	if trees: candidate(out,"tree",0,"wood")
	if fishing: candidate(out,"fish",0,"water")
	for species in schools: candidate(out,"species",species,"water",1./schools[species])
	if Quest.trained_for(u,2) and u.kit[2] and knows(u,38): sources[38]=MEADOW_RATE
	if skinnable and Quest.trained_for(u,3) and u.kit[3]:
		candidate(out,"skin",0,"skin")
		for base in skinnable:
			if knows(u,base): available[base]=true
			var rare=C.SKIN_VARIANTS[base]
			if knows(u,rare):
				variants[rare]=T.variant_chance(T.rank(u.skills[3],3))/100.
				if variants[rare]>0: sources[rare]=variants[rare]
	for k in sources:
		available[k]=true
		var job=T.profession(k) if k!=38 else 2
		var event="mine" if job==0 else "gather"
		if k in variants: event="rare"
		if k!=C.FISH: candidate(out,event,k,["ore","wood","herb","skin","water"][job],sources[k])
	if Quest.service(u,"trade"): available[18]=true # Iwo sells the cooking ingredient.
	add_recipes(out,u,available,variants)
	# Known terrain also provides a feasible fallback for an old save without skills.
	for region in u.regions: candidate(out,"survey",region,"travel")
	return out

static func is_smelting(plan):
	return plan[4]==0 and C.material(plan[0])

func add_recipes(out,u,available,variants):
	var products={}
	var recipes=[]
	for i in T.MILL.size()+T.KITCHEN.size():
		var cook=i>=T.MILL.size()
		if not Quest.service(u,"kitchen" if cook else "mill"): continue
		var plan=T.recipe(i)
		if T.rank(u.skills[plan[4]],plan[4])<plan[5]: continue
		var event="cook" if cook else "smelt" if is_smelting(plan) else "make"
		recipes.append([plan,event])
	if Quest.service(u,"mill") and Hex.region(T.CRUCIBLE) in u.regions and T.rank(u.skills[0],0)>=1:
		recipes.append([T.SCRAP_PLAN,"smelt"])
	if Quest.service(u,"kitchen"):
		for meal in T.MEALS:
			if u.level>=C.D[meal[0]][2]: recipes.append([[meal[0],meal[2],meal[1],1],"cook"])
	# Reachable recipe closure. A cycle without an available input never enters.
	var changed=true
	while changed:
		changed=false
		for entry in recipes:
			var plan=entry[0]
			var k=plan[0]
			if products.has(k) or (C.material(k) and not knows(u,k)): continue
			if not plan[1].all(func(part): return has_input(available,part)): continue
			products[k]=true
			available[k]=true
			var cost=plan[2]*COIN_COST
			for part in plan[1]: cost+=1./maxf(.01,variants.get(part,1.))
			cost/=plan[3]
			candidate(out,entry[1],k,"kitchen" if entry[1]=="cook" else "workshop",1./maxf(1.,cost))
			changed=true

func options(pool):
	var tiers={}
	for tier in range(1,4):
		var groups={}
		for c in pool:
			if not BANDS[c.event][tier-1]: continue
			if not groups.has(c.group): groups[c.group]=[]
			groups[c.group].append(c)
		if tier==1 and groups.size()>1: groups.erase("travel")
		if groups.size()>=(ADVANCED_SIZE.x if tier==3 else 1): tiers[tier]=groups
	return tiers

func pick_tier(tiers):
	var total=0
	for tier in tiers: total+=WEIGHTS[tier-1]
	var roll=rng.randi_range(1,total)
	for tier in tiers:
		roll-=WEIGHTS[tier-1]
		if roll<=0: return tier
	return 0

static func domain_of(group):
	if group in ["combat","travel"]: return group
	if group in ["kitchen","workshop"]: return "production"
	return "harvest"

func draw(tiers,ticket):
	var tier=pick_tier(tiers)
	var groups=tiers[tier]
	var keys=groups.keys()
	var n=mini(keys.size(),rng.randi_range(ADVANCED_SIZE.x,ADVANCED_SIZE.y)) if tier==3 else 1
	var goals=[]
	var used={}
	for j in n:
		# First mix domains, then allow another profession in the same domain.
		var choices=[]
		var domains={}
		for key in keys:
			var domain=domain_of(key)
			if not domains.has(domain): domains[domain]=[]
			domains[domain].append(key)
		for domain in domains:
			if not used.has(domain): choices.append(domain)
		if not choices: choices=domains.keys()
		var domain=choices[rng.randi_range(0,choices.size()-1)]
		used[domain]=true
		var group=domains[domain][rng.randi_range(0,domains[domain].size()-1)]
		keys.erase(group)
		var list=groups[group]
		var c=list[rng.randi_range(0,list.size()-1)]
		var band=BANDS[c.event][tier-1]
		var scale=c.factor*(float(ADVANCED_SIZE.x)/n if tier==3 else 1.)
		var total=maxi(1,roundi(scale*rng.randi_range(band[0],band[1])))
		goals.append(objective(c.event,c.target,total))
	var base=rng.randi_range(BASE_GOLD-GOLD_VARIANCE,BASE_GOLD+GOLD_VARIANCE)
	return offer(tier,goals,roundi(base*PAY_PERCENT[tier-1]/100.),ticket)

# Shared by inventory drafts so a deep copy of a bag never copies thousands of
# orders. Only changed rows are staged on the draft until its save succeeds.
class Journal:
	var rows={}
	var index={}
	var last_sector=""
	# Drops already waiting on the ground do not belong to a new assignment.
	# Drop IDs are session-local and old piles do not survive a reconnect.
	var drop_floor={}

	func install(owner,row):
		if rows.has(owner):
			for g in rows[owner].goals:
				var key=g.event+":"+str(g.target)
				if index.has(key):
					index[key].erase(owner)
					if not index[key]: index.erase(key)
		rows[owner]=row
		for i in row.goals.size():
			var g=row.goals[i]
			if g.done>=g.total: continue
			var key=g.event+":"+str(g.target)
			if not index.has(key): index[key]={}
			index[key][owner]=i

	func apply_changes(u):
		for owner in u.order_delta:
			if not rows.has(owner) or rows[owner].ticket!=u.order_delta[owner].ticket:
				drop_floor[owner]=u.loot.back()[3] if u.loot else 0
			install(owner,u.order_delta[owner])
		u.order_delta={}

	func record(u,event,target=0,amount=1,sector="",drop_id=0):
		var key=event+":"+str(target)
		if not index.has(key) or amount<=0: return
		for owner in index[key]:
			if drop_id and drop_id<=drop_floor.get(owner,0): continue
			var i=index[key][owner]
			var row=u.order_delta.get(owner,rows[owner])
			var g=row.goals[i]
			if g.done==g.total or (sector and sector in g.cells): continue
			if not u.order_delta.has(owner):
				row=row.duplicate(true)
				u.order_delta[owner]=row
				g=row.goals[i]
			if sector: g.cells.append(sector)
			g.done=mini(g.total,g.done+amount)
			if g.done==g.total: row.ready=row.goals.all(func(goal): return goal.done==goal.total)

	func explore(u,region,sector):
		if region not in u.regions: u.regions.append(region)
		if sector==last_sector: return
		var moving=last_sector!=""
		last_sector=sector
		if moving:
			record(u,"survey",region,1,sector)
			apply_changes(u)

func valid_target(event,target):
	if target<0: return false
	match event:
		"family": return target in Book.attributes("family")
		"variant": return target<Book.VARIANTS.size()
		"species": return target<T.FISH_SPECIES.size()
		"survey": return target<Hex.CELLS.size()
	if ACTIVITIES.has(event): return target==0
	return VERBS.has(event) and target>0 and target<C.D.size()

func restore(book,stored):
	if not stored is Dictionary: return false
	for key in stored:
		var row=stored[key]
		if not str(key).is_valid_int() or int(key)<0 or not row is Dictionary or not row.has_all(["tier","ticket","gold","goals","ready"]): return false
		if not row.goals is Array or not row.goals or int(row.tier) not in [1,2,3] or row.ticket<1 or row.gold<1: return false
		var goals=[]
		for g in row.goals:
			if not g is Dictionary or not g.has_all(["event","target","total","done"]): return false
			if not valid_target(g.event,int(g.target)) or g.total<1 or g.done<0 or g.done>g.total: return false
			var goal=objective(g.event,int(g.target),int(g.total),int(g.done))
			if g.event=="survey":
				if not g.get("cells") is Array or g.cells.size()!=goal.done: return false
				goal.cells=g.cells
			goals.append(goal)
		book.install(int(key),offer(int(row.tier),goals,int(row.gold),int(row.ticket)))
	return true

# Old deliveries described inventory, not activity. Preserve one actual active
# counter per owner, prioritising the most complete hunt, including unpaid ones.
const OLD_ACTIONS={
	104:[0,"tree",0,15,35],208:[1,"vein",0,12,45],308:[2,"fish",0,15,36],
	401:[3,"family",Book.Attribute.WOLF,20,60],402:[3,"family",Book.Attribute.GOBLIN,18,85],
	403:[3,"family",Book.Attribute.UNDEAD,15,110]}
func migrate(u,old):
	# A gathered sample points to a visited site. Only infer a creature's
	# region if every spawn of that precise variant belongs to the same one.
	for sources in u.materials.values():
		for source in sources:
			if not source.begins_with("site:"): continue
			var i=int(source.get_slice(":",1))
			if i>=0 and i<sites.size() and sites[i][0] not in u.regions: u.regions.append(sites[i][0])
	for variant in Book.members(u.species):
		if not habitats.has(variant): continue
		var zones=habitats[variant].zones
		if zones[0] not in u.regions and zones.all(func(z): return z==zones[0]): u.regions.append(zones[0])
	for id in OLD_ACTIONS:
		var state=old.get(str(id),[0,0])
		var spec=OLD_ACTIONS[id]
		var owner=spec[0]
		if not state is Array or state.size()!=2 or not Quest.contracts(u,owner): continue
		var done=clampi(int(state[0]),0,spec[3])
		if not done: continue
		if u.order_book.rows.has(owner):
			var previous=u.order_book.rows[owner].goals[0]
			if done*previous.total<=previous.done*spec[3]: continue
		var g=objective(spec[1],spec[2],spec[3],done)
		u.order_book.install(owner,offer(2 if spec[1]=="family" else 1,[g],spec[4],1))

func fill(u):
	var tiers={}
	for owner in Quest.LINES.size():
		if not Quest.contracts(u,owner) or u.order_book.rows.has(owner): continue
		if not tiers: tiers=options(pool(u))
		u.order_delta[owner]=draw(tiers,1)
	return not u.order_delta.is_empty()
