extends RefCounted

# Array positions are append-only IDs in character saves. A variant references
# a combat kind (model, stats, egg pool) and any number of shared attributes.
const SPECIES=["Wolf","Goblin","Bones","Foreman","Bear","Snowman","RimeBear","Bulwark","Pikeman","Unicorn"]
const NAMES=["Wilk mgielny","Goblin tarniny","Strażnik ruin","Sztygar Pustej Zmiany","Niedźwiedź srebrnogrzywy","Bałwan Śnieżny","Niedźwiedź śnieżny","Szkielet tarczownik","Szkielet włócznik","Mały jednorożec"]
const CATEGORIES={"family":"Rodzaj stworzenia","style":"Styl walki"}
enum Attribute { WOLF, GOBLIN, UNDEAD, BEAR, SNOWMAN, WARRIOR, SHIELD, SPEAR, MINER, UNICORN, CLAWS, HOOVES }
const ATTRIBUTES={
	Attribute.WOLF:{"category":"family","name":"Wilk","plural":"Wilki","specialty":"Silny na wilki","tip":"Gdy wilk szykuje skok, zejdź z linii ataku. Z bliska uważaj na ugryzienie."},
	Attribute.GOBLIN:{"category":"family","name":"Goblin","plural":"Gobliny","specialty":"Silny na gobliny","tip":"Przy wypadzie uskocz w bok. Gdy goblin skraca dystans, zostaw sobie miejsce na odskok."},
	Attribute.UNDEAD:{"category":"family","name":"Nieumarły","plural":"Nieumarli","specialty":"Silny na nieumarłych","tip":"Zwróć uwagę na broń. Zasięg i kształt ataków zależą od odmiany nieumarłego."},
	Attribute.BEAR:{"category":"family","name":"Niedźwiedź","plural":"Niedźwiedzie","specialty":"Silny na niedźwiedzie","tip":"Unikaj szarży w bok. Gdy niedźwiedź unosi łapy, wycofaj się poza zasięg przygniecenia."},
	Attribute.SNOWMAN:{"category":"family","name":"Bałwan","plural":"Bałwany","specialty":"Silny na bałwany","tip":"Sopel dosięgnie cię z daleka. Zamiast cofać się w linii prostej, rusz w bok."},
	Attribute.WARRIOR:{"category":"style","name":"Wojownik","plural":"Wojownicy","specialty":"Silny na wojowników","tip":"Obserwuj ustawienie broni. Po szerokim zamachu masz chwilę na odpowiedź."},
	Attribute.SHIELD:{"category":"style","name":"Tarczownik","plural":"Tarczownicy","specialty":"Silny na tarczowników","tip":"Przy podniesionej tarczy wstrzymaj serię i przygotuj unik."},
	Attribute.SPEAR:{"category":"style","name":"Włócznik","plural":"Włócznicy","specialty":"Silny na włóczników","tip":"Zachowaj wytrzymałość na unik w poprzek linii pchnięcia."},
	Attribute.MINER:{"category":"style","name":"Górnik","plural":"Górnicy","specialty":"Silny na górników","tip":"Przy szerokim zamachu kilofem odejdź od ściany. Zostaw sobie drogę ucieczki."},
	Attribute.UNICORN:{"category":"family","name":"Jednorożec","plural":"Jednorożce","guide_style":Attribute.HOOVES,"specialty":"Silny na jednorożce","tip":"Nie szuka walki. Sprowokowany broni się zarówno przed sobą, jak i z tyłu."},
	Attribute.CLAWS:{"category":"style","name":"Pazury","plural":"Pazury","specialty":"Silny przeciw pazurom","tip":"Szukaj przerw między śladami pazurów. Przy skoku opuść miejsce lądowania."},
	Attribute.HOOVES:{"category":"style","name":"Kopyta","plural":"Kopyta","specialty":"Silny przeciw kopytom","tip":"Unikaj stref za zadem i bokiem. Przed falą tupnięcia możesz schronić się w jej środku."}
}
const VARIANTS=[
	{"kind":0,"attributes":[Attribute.WOLF]},
	{"kind":1,"attributes":[Attribute.GOBLIN]},
	{"kind":2,"attributes":[Attribute.UNDEAD,Attribute.WARRIOR]},
	{"kind":3,"attributes":[Attribute.UNDEAD,Attribute.MINER]},
	{"kind":4,"attributes":[Attribute.BEAR,Attribute.CLAWS]},
	{"kind":5,"attributes":[Attribute.SNOWMAN]},
	{"kind":6,"attributes":[Attribute.BEAR,Attribute.CLAWS]},
	{"kind":7,"attributes":[Attribute.UNDEAD,Attribute.SHIELD]},
	{"kind":8,"attributes":[Attribute.UNDEAD,Attribute.SPEAR]},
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

static func style(kind,miner=false):
	return attribute(identify({"kind":kind,"miner":miner}),"style")

static func members(counts,key=-1):
	var ids=[]
	for id in VARIANTS.size():
		if counts[id]>0 and (key<0 or key in VARIANTS[id].attributes): ids.append(id)
	return ids

static func attributes(category):
	return ATTRIBUTES.keys().filter(func(key): return ATTRIBUTES[key].category==category)

static func discovered(u,key):
	return u.bestiary[key]>0 or not members(u.species,key).is_empty()

const XP=10
const CAP=31
const UNLOCK=[3,6,11]
const ZONES=["podstawowe","średnie","mocne"]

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
	if ATTRIBUTES[f].category=="family" and rank in UNLOCK: msg+="  •  Strefy "+ZONES[UNLOCK.find(rank)]
	return msg

static func damage(base,counts,id):
	# Stochastic rounding preserves small bonuses on low-damage attacks.
	var points=3*bonus(level(counts[attribute(id,"family")]))
	var combat_style=attribute(id,"style")
	if combat_style>=0: points+=bonus(level(counts[combat_style]))
	var units=base*points
	return base+units/300+int(units%300>0 and randi_range(1,300)<=units%300)
