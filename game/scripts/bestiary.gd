extends RefCounted

# Array positions are append-only IDs in character saves. A variant references
# a combat kind (model and base stats) and any number of shared attributes.
# One record per combat kind. Keep existing indices stable.
const KINDS=[
	{"model":"Wolf","name":"Wilk mgielny","level":1,"base_hp":145,"power":13,"chase":4.8,"detection":7.0,"period":2.1,"respawn":[60,90],"xp":25,"gold":[0,0],"sound":"growl","pitch":0.82,"scale":0.79},
	{"model":"Goblin","name":"Goblin tarniny","level":3,"base_hp":210,"power":17,"chase":3.8,"detection":7.8,"period":2.4,"respawn":[90,150],"xp":40,"gold":[2,6],"sound":"slash","pitch":1.0,"coin_chance":0.65,"scale":0.83},
	{"model":"Bones","name":"Strażnik ruin","level":5,"base_hp":320,"power":23,"chase":3.1,"detection":8.0,"period":2.8,"respawn":[120,180],"xp":65,"gold":[4,9],"sound":"ore","pitch":1.32},
	{"model":"Foreman","name":"Sztygar Pustej Zmiany","level":6,"base_hp":350,"power":25,"chase":3.35,"detection":8.5,"period":2.65,"respawn":[240,300],"xp":85,"gold":[6,10],"sound":"ore","pitch":0.68},
	{"model":"Bear","name":"Niedźwiedź srebrnogrzywy","level":4,"base_hp":285,"power":21,"chase":4.05,"detection":8.0,"period":2.85,"respawn":[135,185],"xp":54,"gold":[0,0],"sound":"growl","pitch":0.65},
	{"model":"Snowman","name":"Bałwan Śnieżny","level":4,"base_hp":265,"power":20,"chase":3.2,"detection":8.6,"period":2.65,"respawn":[110,160],"xp":55,"gold":[0,0],"sound":"ore","pitch":0.92,"scale":0.86},
	{"model":"RimeBear","name":"Niedźwiedź śnieżny","level":6,"base_hp":365,"power":25,"chase":4.25,"detection":9.0,"period":2.7,"respawn":[175,230],"xp":78,"gold":[0,0],"sound":"growl","pitch":0.59},
	{"model":"Bulwark","name":"Szkielet tarczownik","level":6,"base_hp":335,"power":24,"chase":2.86,"detection":7.6,"period":2.85,"respawn":[135,180],"xp":78,"gold":[4,9],"sound":"ore","pitch":0.78},
	{"model":"Pikeman","name":"Szkielet włócznik","level":6,"base_hp":285,"power":26,"chase":3.32,"detection":9.2,"period":2.95,"respawn":[125,175],"xp":76,"gold":[4,9],"sound":"slash","pitch":1.08},
	{"model":"Unicorn","name":"Mały jednorożec","level":14,"base_hp":510,"power":34,"chase":4.35,"detection":0.0,"period":2.8,"respawn":[330,510],"xp":180,"gold":[12,21],"sound":"slash","pitch":1.02},
	{"model":"RimeWolf","name":"Wilk śnieżny","level":5,"base_hp":160,"power":14,"chase":4.35,"detection":6.5,"period":2.7,"respawn":[130,175],"xp":42,"gold":[0,0],"sound":"growl","pitch":0.92,"scale":0.82},
	{"model":"Porter","loads":["Porter","Porter1","Porter2"],"name":"Goblin Tragarz","level":4,"base_hp":225,"power":17,"chase":3.55,"detection":6.,"period":2.5,"respawn":[90,150],"xp":43,"gold":[2,6],"sound":"slash","pitch":1.0,"coin_chance":0.65,"scale":0.83}
]
static var SPECIES=KINDS.map(func(k): return k.model)
static var NAMES=KINDS.map(func(k): return k.name)
const CATEGORIES={"family":"Rodzaj stworzenia","style":"Styl walki"}
enum Attribute { WOLF, GOBLIN, UNDEAD, BEAR, SNOWMAN, WARRIOR, SHIELD, SPEAR, MINER, UNICORN, CLAWS, HOOVES, BITE, PACK }
const ATTRIBUTES={
	Attribute.WOLF:{"category":"family","name":"Wilk","plural":"Wilki","specialty":"Silny na wilki","portrait":"Wolf","tip":"Wilk poluje z zasadzki. Zejdź z linii skoku, a z bliska uważaj na ugryzienie."},
	Attribute.GOBLIN:{"category":"family","name":"Goblin","plural":"Gobliny","specialty":"Silny na gobliny","portrait":"Goblin","tip":"Goblin nabiera rozpędu z każdym trafieniem. Uskocz w bok i przerwij jego serię."},
	Attribute.UNDEAD:{"category":"family","name":"Nieumarły","plural":"Nieumarli","specialty":"Silny na nieumarłych","portrait":"Bones","tip":"Nieumarłego chronią twardniejące kości. Po jego zamachu uważaj na pełny obrót."},
	Attribute.BEAR:{"category":"family","name":"Niedźwiedź","plural":"Niedźwiedzie","specialty":"Silny na niedźwiedzie","portrait":"Bear","tip":"Niedźwiedź szarżuje na wprost. Gdy unosi obie łapy, wycofaj się poza zasięg przygniecenia."},
	Attribute.SNOWMAN:{"category":"family","name":"Bałwan","plural":"Bałwany","specialty":"Silny na bałwany","portrait":"Snowman","tip":"Bałwana osłania lodowa skorupa. Przed soplem uskocz w bok, nawet z daleka."},
	Attribute.WARRIOR:{"category":"style","name":"Wojownik","plural":"Wojownicy","specialty":"Silny na wojowników","icon":0,"tip":"Wojownik osłania się bronią po uderzeniu. Obejdź go lub przełam gardę ciężkim ciosem."},
	Attribute.SHIELD:{"category":"style","name":"Tarczownik","plural":"Tarczownicy","specialty":"Silny na tarczowników","icon":1,"tip":"Tarczownik czeka na błąd przeciwnika. Przy podniesionej tarczy wstrzymaj serię."},
	Attribute.SPEAR:{"category":"style","name":"Włócznik","plural":"Włócznicy","specialty":"Silny na włóczników","icon":2,"tip":"Włócznik podcina nogi, by spowolnić przeciwnika. Cofnij się, gdy bierze szeroki zamach."},
	Attribute.MINER:{"category":"style","name":"Górnik","plural":"Górnicy","specialty":"Silny na górników","icon":3,"tip":"Górnik kruszy skały kilofem. Zejdź z drogi odłamkom, by zachować wytrzymałość."},
	Attribute.UNICORN:{"category":"family","name":"Jednorożec","plural":"Jednorożce","specialty":"Silny na jednorożce","portrait":"Unicorn","tip":"Płochliwy strażnik polany. Drażniąc go, wywołasz falę, w której środku można się schronić."},
	Attribute.CLAWS:{"category":"style","name":"Pazury","plural":"Pazury","specialty":"Silny przeciw pazurom","icon":4,"tip":"Wypatruj ruchu łapy. Między śladami pazurów jest dość miejsca, by uniknąć ciosu."},
	Attribute.HOOVES:{"category":"style","name":"Kopyta","plural":"Kopyta","specialty":"Silny przeciw kopytom","icon":5,"tip":"Kopytne bronią się gwałtownym kopnięciem obu tylnych nóg. Odskocz w bok od zadu."},
	Attribute.BITE:{"category":"style","name":"Gryzienie","plural":"Gryzienie","specialty":"Silny przeciw gryzieniu","icon":6,"tip":"Kiedy szczęki się rozwierają, zejdź z linii pyska. Zęby zostawiają krwawiące rany."},
	Attribute.PACK:{"category":"style","name":"Grupa","plural":"Grupa","specialty":"Silny przeciw grupom","icon":7,"tip":"Stado trzyma się razem. Skup ataki na jednym przeciwniku, aby osłabić pozostałych."}
}
const VARIANTS=[
	{"kind":0,"attributes":[Attribute.WOLF]},
	{"kind":1,"attributes":[Attribute.GOBLIN]},
	{"kind":2,"attributes":[Attribute.UNDEAD,Attribute.WARRIOR]},
	{"kind":3,"clips":{"Pierce":"Bore","Sweep":"Quake"},"attributes":[Attribute.UNDEAD,Attribute.MINER]},
	{"kind":4,"attributes":[Attribute.BEAR,Attribute.CLAWS]},
	{"kind":5,"attributes":[Attribute.SNOWMAN]},
	{"kind":6,"attributes":[Attribute.BEAR,Attribute.CLAWS]},
	{"kind":7,"clips":{"Pierce":"Strike","Sweep":"Riposte"},"attributes":[Attribute.UNDEAD,Attribute.SHIELD]},
	{"kind":8,"clips":{"Strike":"Arc","Pierce":"Thrust","Sweep":"Arc"},"attributes":[Attribute.UNDEAD,Attribute.SPEAR]},
	{"kind":1,"attributes":[Attribute.GOBLIN,Attribute.MINER],"name":"Goblin górnik","tag":"miner","icon":61},
	{"kind":9,"attributes":[Attribute.UNICORN,Attribute.HOOVES]},
	{"kind":10,"attributes":[Attribute.WOLF,Attribute.BITE]},
	{"kind":11,"attributes":[Attribute.GOBLIN]},
	{"kind":2,"attributes":[Attribute.UNDEAD,Attribute.WARRIOR],"tag":"postman","name":"Martwy Listonosz"}
]
const MINING_GOBLIN=9
const SNOW_WOLF=11
const PORTER=12
const POSTMAN=13

# Optional exclusions on either side of a pair. No implicit limit on styles.
static func compatible(keys,definitions=ATTRIBUTES):
	var families=0
	var seen={}
	for key in keys:
		if key in seen or key not in definitions: return false
		seen[key]=true
		if definitions[key].category=="family": families+=1
		for other in definitions[key].get("excludes",[]):
			if other in keys: return false
	return families==1

static var styles=[]

# The combat kind and optional role tag identify a variant, even after
# adding new base models whose kind no longer equals their catalogue ID.
static var primary={}
static var tagged={}
static func _static_init():
	for id in VARIANTS.size():
		var entry=VARIANTS[id]
		assert(compatible(entry.attributes) and Attribute.PACK not in entry.attributes)
		styles.append(entry.attributes.filter(func(key): return ATTRIBUTES[key].category=="style"))
		if entry.has("tag"):
			if not tagged.has(entry.kind): tagged[entry.kind]={}
			tagged[entry.kind][entry.tag]=id
		else:
			primary[entry.kind]=id

static func identify(mob):
	if tagged.has(mob.kind):
		for tag in tagged[mob.kind]:
			if mob.get(tag,false): return tagged[mob.kind][tag]
	return primary[mob.kind]

static func title(id):
	return VARIANTS[id].get("name",NAMES[VARIANTS[id].kind])

static func attribute(id,category):
	for key in VARIANTS[id].attributes:
		if ATTRIBUTES[key].category==category: return key
	return -1

static func family(kind):
	return attribute(primary[kind],"family")

# Membership is fixed at spawn. Living peers only change the health multiplier.
static func encounter(id,grouped):
	var base=VARIANTS[id].attributes
	return base+[Attribute.PACK] if grouped else base

static func has_style(mob,key):
	if key==Attribute.PACK: return mob.has("group_id")
	return key in styles[identify(mob)]

static func families(counts):
	var groups={}
	for id in members(counts):
		var key=attribute(id,"family")
		if key not in groups: groups[key]=[]
		groups[key].append(id)
	return groups

static func members(counts,key=-1):
	var ids=[]
	for id in VARIANTS.size():
		if id<counts.size() and counts[id]>0 and (key<0 or key in VARIANTS[id].attributes): ids.append(id)
	return ids

static func attributes(category):
	return ATTRIBUTES.keys().filter(func(key): return ATTRIBUTES[key].category==category)

# Older saves can have only one of the two kill histories. Never count an egg
# as a victory or infer individual variants from shared mastery.
static func victories(u,key):
	var count=u.bestiary[key] if key<u.bestiary.size() else 0
	var recorded=0
	for id in members(u.species,key): recorded+=u.species[id]
	return maxi(count,recorded)

static func discovered(u,key):
	return victories(u,key)>0

const FIRST_IMPRINT=88
static func egg_bit(item):
	return 1<<(item-FIRST_IMPRINT) if item-FIRST_IMPRINT<53 else 0

# Retain exact JSON integers for old saves. Grow into sparse pages as needed.
static func knows(mask,item):
	var page=(item-FIRST_IMPRINT)/53
	var bits=mask.get(str(page),0) if mask is Dictionary else (mask if page==0 else 0)
	return (int(bits) & (1<<((item-FIRST_IMPRINT)%53)))!=0

static func learn(mask,item):
	if not mask is Dictionary:
		if egg_bit(item): return mask|egg_bit(item)
		mask={"0":mask}
	var page=str((item-FIRST_IMPRINT)/53)
	mask[page]=int(mask.get(page,0))|(1<<((item-FIRST_IMPRINT)%53))
	return mask

const XP=10
const CAP=31
const UNLOCK=[3,6,11]
const ATTACK_NAMES=["Atak podstawowy","Atak średni","Atak mocny"]

static func empty():
	var counts=[]
	counts.resize(ATTRIBUTES.size())
	counts.fill(0)
	return counts

# Fixed award per qualifying defeat. One counter is sufficient to reconstruct XP.
static func threshold(level):
	return XP*2*(level-1)*(level-1)

static func level(kills):
	return mini(CAP,1+floori(sqrt(kills/2.)))

static func bonus(rank):
	return mini(rank,CAP)-1

static func award(counts,id,grouped=false):
	var messages=[]
	for key in encounter(id,grouped):
		messages.append(award_group(counts,key))
	return "\n".join(messages)

static func percent(key,rank):
	match ATTRIBUTES[key].category:
		"family": return float(bonus(rank))
		"style": return bonus(rank)/3.
	return 0.

static func award_group(counts,f):
	var before=level(counts[f])
	counts[f]+=1
	var rank=level(counts[f])
	if rank==before:
		return ATTRIBUTES[f].plural+("  +%d PD"%XP if rank<CAP else "  •  %d zwycięstw"%counts[f])
	var msg="%s  •  poz. %d  •  +%.2f%% obrażeń"%[ATTRIBUTES[f].plural,rank,percent(f,rank)]
	if ATTRIBUTES[f].category=="family" and rank in UNLOCK: msg+="  •  "+ATTACK_NAMES[UNLOCK.find(rank)]
	return msg

static func damage(base,counts,id,grouped=false):
	# Stochastic rounding preserves small bonuses on low-damage attacks.
	var points=3*bonus(level(counts[attribute(id,"family")]))
	for key in styles[id]: points+=bonus(level(counts[key]))
	if grouped: points+=bonus(level(counts[Attribute.PACK]))
	var units=base*points
	return base+units/300+int(units%300>0 and randi_range(1,300)<=units%300)
