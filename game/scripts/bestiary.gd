extends RefCounted

# Array positions are append-only IDs in character saves. A variant references
# a combat kind (model and base stats) and any number of shared attributes.
const SPECIES=["Wolf","Goblin","Bones","Foreman","Bear","Snowman","RimeBear","Bulwark","Pikeman","Unicorn"]
const NAMES=["Wilk mgielny","Goblin tarniny","Strażnik ruin","Sztygar Pustej Zmiany","Niedźwiedź srebrnogrzywy","Bałwan Śnieżny","Niedźwiedź śnieżny","Szkielet tarczownik","Szkielet włócznik","Mały jednorożec"]
const CATEGORIES={"family":"Rodzaj stworzenia","style":"Styl walki"}
enum Attribute { WOLF, GOBLIN, UNDEAD, BEAR, SNOWMAN, WARRIOR, SHIELD, SPEAR, MINER, UNICORN, CLAWS, HOOVES }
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
	Attribute.HOOVES:{"category":"style","name":"Kopyta","plural":"Kopyta","specialty":"Silny przeciw kopytom","icon":5,"tip":"Kopytne bronią się gwałtownym kopnięciem obu tylnych nóg. Odskocz w bok od zadu."}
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
	{"kind":9,"attributes":[Attribute.UNICORN,Attribute.HOOVES]}
]
const MINING_GOBLIN=9

# The combat kind and optional role tag identify a variant, even after
# adding new base models whose kind no longer equals their catalogue ID.
static var primary={}
static var tagged={}
static func _static_init():
	for id in VARIANTS.size():
		var entry=VARIANTS[id]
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

static func style(mob):
	return attribute(identify(mob),"style")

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
	return 1<<(item-FIRST_IMPRINT)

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

static func award(counts,id):
	var messages=[]
	for key in VARIANTS[id].attributes:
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

static func damage(base,counts,id):
	# Stochastic rounding preserves small bonuses on low-damage attacks.
	var points=3*bonus(level(counts[attribute(id,"family")]))
	var combat_style=attribute(id,"style")
	if combat_style>=0: points+=bonus(level(counts[combat_style]))
	var units=base*points
	return base+units/300+int(units%300>0 and randi_range(1,300)<=units%300)
