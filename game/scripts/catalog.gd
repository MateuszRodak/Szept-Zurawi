extends RefCounted

const Equipment=preload("res://scripts/equipment.gd")
const SLOTS=Equipment.SLOTS
const BELT_SLOT=7
const MAX_EGG_SLOTS=2
const STACK_LIMIT=200
const ITEM_NOTICE_SECONDS=4.5
const ITEM_MERGE_SECONDS=1.5
enum Category { ALL, WEAPONS, EQUIPMENT, FOOD, MATERIALS, TOOLS, GEMS, EGGS, QUEST, UTILITY, GATHERING, UNKNOWN }
# Display order, label and representative item for both inventory views.
const CATEGORIES=[
	["Wszystkie",78],["Broń",1],["Wyposażenie",2],["Żywność",28],
	["Materiały",23],["Narzędzia",61],["Żurawity",75],["Jaja",79],
	["Zadaniowe",26],["Użytkowe",17],["Zbieralnictwo",46],["Nieznane",0]
]
const HIDE=19
const SILVER_FUR=22
const WOOD=44
const DRY_WOOD=45
const WET_WOOD=127
const RESIN_WOOD=128
const FUR=129
const THICK_FUR=130
const SUPPLE_HIDE=131
const FISH=49
const GOLDEN_FISH=50
const STRIPED_FISH=132
const DARK_FISH=133
const MUSHROOM=47
const YOUNG_CAP=138
const FLESHY_CAP=139
const DRIED_CAP=140
const COURIER=Equipment.COURIER
const PARCEL=142
const MUSHROOMS=[MUSHROOM,YOUNG_CAP,FLESHY_CAP,DRIED_CAP]
const WALKER_BOOTS=136
# Appearance uses a skinned shell and its own material palette.
const ALTERNATE_WEAR={WALKER_BOOTS:{"shell":12,"colors":["aa6336","204e50","d6b065","754023"]}}
const MOVEMENT_BONUS={WALKER_BOOTS:10}
const FISHES=[FISH,STRIPED_FISH,DARK_FISH,GOLDEN_FISH]
const WOODS=[WOOD,DRY_WOOD,WET_WOOD,RESIN_WOOD]
# Classification belongs to the item, even if a different source awards it.
const GATHER_TIERS={
	HIDE:1,SUPPLE_HIDE:1,FUR:1,THICK_FUR:1,38:1,40:1,41:1,42:1,43:1,WOOD:1,DRY_WOOD:1,WET_WOOD:1,RESIN_WOOD:1,
	46:1,MUSHROOM:1,YOUNG_CAP:1,FLESHY_CAP:1,DRIED_CAP:1,48:1,FISH:1,STRIPED_FISH:1,GOLDEN_FISH:1,DARK_FISH:1
}
# Persistent visual identifiers within each family, independent of list order.
const VARIANT_DROPS={
	DRY_WOOD:1,WET_WOOD:2,RESIN_WOOD:3,
	YOUNG_CAP:1,FLESHY_CAP:2,DRIED_CAP:3,
	STRIPED_FISH:1,DARK_FISH:2,GOLDEN_FISH:3,
	THICK_FUR:1,SUPPLE_HIDE:1
}
const TRADE_LOOT=[SILVER_FUR]
const CRAFT_MATERIALS=[20,21,23,24,25,33,34,35,36,37,51,52,53,54,55,56,73]
const EMPTY_EGG=126
const EMPTY_EGG_HP=10
const BELT_POCKETS={14:2}

static func egg_slots(gear):
	return BELT_POCKETS.get(gear[BELT_SLOT],0)

static func active_eggs(gear,eggs):
	return eggs.slice(0,egg_slots(gear))

# All current regions form the first equipment location. Later locations
# can assign a tier to their own item IDs without changing saved instances.
const FIRST_LOCATION_TIER=1
const EQUIPMENT_TIERS={}
const RARITY=["Zwykły","Niezwykły","Rzadki","Epicki","Legendarny"]
# name, slot, level, grade, price, effect, source
static var D=[
["Sakiewka",-1,1,0,0,"",""],
["Kord kuriera",0,1,0,12,"Równy rytm • 2,45 m","Start"],
["Kaftan gońca",1,1,0,18,"Pancerz +2","Żelis i Ruta"],
["Ostrze świtu",0,4,2,86,"Jednoręczne","Ruta lub goblin"],
["Płaszcz mgły",10,5,2,94,"+18 HP • ochrona przed ruinami","Ruiny / Iwo / warsztat Ruty"],
["Kieł żurawia",0,6,4,320,"Jednoręczne","Dziedzictwo 0.3"],
["Dwuręczny Przełom",0,4,1,68,"Zajmuje obie ręce","Ruta"],
["Sztylet zwiadowcy",0,2,0,24,"Szybkie pchnięcia • 1,95 m","Ruta / goblin"],
["Topór tarniny",0,3,1,47,"Przełamuje gardę","Ruta / goblin"],
["Puklerz przewoźnika",2,2,1,26,"Umożliwia blok • redukcja 72%","Ruta"],
["Hełm wartownika",3,4,1,45,"Pancerz +2","Ruta / ruiny"],
["Rękawice poczty",4,2,0,16,"Atak +1","Ruta / goblin"],
["Buty tropiciela",5,1,0,19,"Pancerz +1 • sprint tańszy o 4 WYT/s","Iwo lub Ruta"],
["Spodnie szlaku",6,2,0,20,"Pancerz +1","Iwo lub Ruta"],
["Pas wędrowca",7,1,0,16,"+12 HP • 2 kieszenie na jaja","Iwo, Ruta lub goblin"],
["Sygnet z fosy",8,3,1,38,"Krytyk +2 pp.","Iwo / ruiny"],
["Serce doliny",9,5,2,72,"+24 HP","Iwo / ruiny"],
["Zestaw opatrunkowy",-1,1,0,0,"30% HP • 2,5 s bez ruchu i obrażeń • odnowa 90 s","Żelis lub Malwa • wielorazowy"],
["Chleb z ziarnem",-1,1,0,4,"+20 najedzenia","Iwo lub Żelis"],
["Skóra",-2,1,0,12,"Wyprawa i szycie u Ruty • pasuje każda odmiana","Skórowanie wilka"],
["Ostry kieł",-2,1,0,9,"Ozdoby pasów i sakw u Ruty","Wilk"],
["Surowe mięso",-2,1,0,6,"Do pieczenia u Malwy","Wilk"],
["Srebrne futro",-2,2,1,32,"Cenny łup na sprzedaż","Sakiewka po walce z niedźwiedziem"],
["Odłamki metalu",-2,1,0,16,"2 odłamki → żelazo • piec goblinów","Goblin / ruiny"],
["Fragment kości",-2,1,0,11,"Towar • rzeźbione guziki","Ruiny"],
["Kryształ mgły",-2,3,1,39,"Naszyjnik u Ruty","Ruiny"],
["List bez adresu",-3,1,0,0,"Zapytaj Mirosta, potem zanieś list Żelisowi","Poczta"],
["Pióro z pieczęcią",-3,1,1,0,"Oddaj Mirostowi dopiero po raporcie o dzwonie","Żelis • Sygnał z ruin"],
["Jabłko",-1,1,0,3,"+10 najedzenia","Łąka na wschód od północnej bramy, Iwo lub Malwa"],
["Suszone mięso",-1,1,0,6,"+30 najedzenia","Goblin / Iwo / palenisko Malwy"],
["Pieczyste",-1,1,0,9,"+40 najedzenia","Palenisko Malwy"],
["Gulasz z ziołami",-1,1,0,17,"+70 najedzenia","Zakup lub gotowanie u Malwy"],
["Posiłek podróżnika",-1,1,1,18,"+80 najedzenia","Malwa • za krwawnik"],
["Wilczy pazur",-2,1,0,6,"Okucia butów u Ruty","Wilk"],
["Wilcza kość",-2,1,0,6,"Zapięcia spodni u Ruty","Wilk"],
["Pęknięta płyta",-2,1,0,12,"Złom pancerza • handel","Goblin / ruiny"],
["Zardzewiały relikt",-2,1,0,15,"Dawny oręż • handel","Ruiny"],
["Dawny grosz",-2,1,1,21,"Moneta kolekcjonerska • handel","Ruiny"],
["Krwawnik",-2,1,0,3,"Gulasz lub wymiana u Malwy","Łąka na wschód od północnej bramy"],
["Skrzydła Przełęczy",9,6,3,138,"+16 HP • Pancerz +1","Warsztat Ruty po otwarciu szlaku"],
["Ruda miedzi", -2, 1, 0, 6, "Wytop sztabek", "Sztolnia i zachodnie skały"],
["Węgiel", -2, 1, 0, 6, "Paliwo hutnicze", "Kopalnia"],
["Ruda żelaza", -2, 1, 1, 12, "Wytop żelaza", "Stara sztolnia"],
["Ruda srebra", -2, 1, 2, 24, "Wytop srebra", "Głęboka sztolnia"],
["Drewno", -2, 1, 0, 6, "Deski i trzonki • pasuje każda odmiana", "Drzewa i powalone pnie"],
["Suche drewno", -2, 1, 1, 15, "Dwa trzonki z jednej sztuki", "Powalone pnie na zachodzie"],
["Mięta", -2, 1, 0, 3, "Do zupy i ryb", "Brzegi wód"],
["Grzyb", -2, 1, 1, 6, "Do zupy i posiłków • pasuje każda odmiana", "Runo leśne"],
["Czarne jagody", -2, 1, 2, 9, "Leśny posiłek", "Zarośnięte ruiny"],
["Ryba", -2, 1, 0, 6, "Do pieczenia i dostaw • pasuje każda odmiana", "Łowiska"],
["Złocista ryba", -2, 1, 1, 15, "Tłuste mięso do wędzenia u Malwy", "Pstrągi w strumieniu"],
["Wyprawiona skóra", -2, 1, 0, 18, "Wykończenie sprzętu", "Stół Ruty"],
["Trzonek", -2, 1, 0, 9, "Do narzędzi i broni", "Stół Ruty"],
["Deska", -2, 1, 0, 9, "Tarcze i naprawy", "Stół Ruty"],
["Miedź", -2, 1, 0, 9, "Do okuć i narzędzi", "Piec Ruty"],
["Żelazo", -2, 1, 1, 21, "Do zbroi i narzędzi", "Piec Ruty"],
["Srebro", -2, 1, 2, 36, "Do biżuterii", "Piec Ruty"],
["Pieczona ryba", -1, 1, 0, 12, "+50 najedzenia", "Palenisko Malwy"],
["Zupa grzybowa", -1, 1, 0, 15, "+60 najedzenia", "Palenisko Malwy"],
["Leśny posiłek", -1, 1, 0, 21, "+90 najedzenia", "Palenisko Malwy"],
["Wędzona ryba", -1, 1, 1, 24, "+100 najedzenia", "Palenisko Malwy"],
["Kilof ucznia", -4, 1, 0, 0, "Nagroda za przysługę", "Ruta • Trzonek z przecinki"],
["Siekiera ucznia", -4, 1, 0, 0, "Nagroda za przysługę", "Mirost • Znaki na korze"],
["Sierp ucznia", -4, 1, 0, 0, "Nagroda za przysługę", "Malwa • Liście jak piórka"],
["Nóż garbarski ucznia", -4, 1, 0, 0, "Nagroda za przysługę", "Żelis • Ślad na podszyciu"],
["Wędka ucznia", -4, 1, 0, 0, "Nagroda za przysługę", "Iwo • Przynęta na okonie"],
["Kilof mistrza", -4, 1, 1, 0, "Szybsza praca i dodatkowy urobek", "Stół Ruty"],
["Siekiera mistrza", -4, 1, 1, 0, "Szybsza praca i dodatkowy urobek", "Stół Ruty"],
["Sierp mistrza", -4, 1, 1, 0, "Szybsza praca i dodatkowy urobek", "Stół Ruty"],
["Nóż garbarski mistrza", -4, 1, 1, 0, "Szybsza praca i dodatkowy urobek", "Stół Ruty"],
["Wędka mistrza", -4, 1, 1, 0, "Szybsza praca i dodatkowy urobek", "Stół Ruty"],
["Kirys przełęczy", 1, 5, 2, 112, "Pancerz +4", "Warsztat Ruty"],
["Topór Przesieki",0,3,1,62,"Zajmuje obie ręce","Warsztat Ruty"],
["Srebrzysty szron",-2,4,2,14,"Dwie grudki i węgiel dają srebro","Kotlina Szadzi"],
["Pieczęć Białego Kuriera",-1,1,3,60,"Otwiera pusty slot Żurawitu","Bałwan Śnieżny"],
["Żurawit Witalności",-5,1,2,18,"+36 maks. HP","Niedźwiedzie i bałwany"],
["Żurawit Ochrony",-5,1,2,18,"+2 pancerza","Strażnicy, tarczownicy i sztygar"],
["Żurawit Precyzji",-5,1,2,18,"+7 pp. szansy na krytyk","Gobliny i włócznicy"],
["Sakwa gościńca",11,2,1,39,"+3 miejsca","Iwo / warsztat Ruty"],
["Jajo echa • Wilk",-6,1,2,20,"Unik ciosu zwraca 6 WYT raz na przewrót","Wilki"],
["Jajo echa • Niedźwiedź",-6,1,2,24,"Cios poniżej połowy HP zwraca 14 WYT co 12 s","Niedźwiedzie"],
["Jajo echa • Szadź",-6,1,2,25,"Pokonanie wroga skraca odnowę II o 2 s","Bałwany"],
["Jajo echa • Goblin",-6,1,1,16,"Trafienie krytyczne zwraca 3 WYT","Gobliny"],
["Jajo echa • Strażnik",-6,1,2,24,"Zabicie przeciwnika zwraca 10 WYT","Strażnicy ruin"],
null,
["Jajo echa • Biały niedźwiedź",-6,1,3,32,"Unik ciosu skraca odnowę uniku o 0,3 s","Niedźwiedzie śnieżne"],
["Jajo echa • Tarczownik",-6,1,2,27,"Blok tarczą zmniejsza koszt o 2 WYT","Szkielety tarczowników"],
null]
static var EGGS={79:[0,6,9],80:[3,14,21],81:[4,2,3],82:[1,3,5],83:[2,10,15],85:[3,3,5],86:[6,2,3]}
# Name, trigger and optional combat modifier. EGGS keeps the original mastery scaling.
const ECHO_TRAITS={
	79:["Wilczy krok","Unik ciosu • zwrot WYT raz na przewrót"],
	80:["Ostatni zryw","Cios poniżej ½ HP • zwrot WYT co 12 s, +%d%% obrażeń na 4 s",10],
	81:["Szron czasu","Pokonanie wroga • krótsza odnowa II (s)"],
	82:["Brudna sztuczka","Krytyk • zwrot WYT i +%d%% obrażeń krytycznych",10],
	83:["Warta poległych","Pokonanie wroga • zwrot WYT"],
	85:["Ślizg po lodzie","Unik ciosu • krótsza odnowa uniku (s)"],
	86:["Odpowiedź stali","Tańszy blok (WYT) • +%d%% do pierwszej riposty w ciągu 3 s",18]}

static func echo_description(k):
	var trait_data=ECHO_TRAITS[k]
	return trait_data[1]%trait_data[2] if trait_data.size()>2 else trait_data[1]

# Legacy relics supply art and item quality, indexed by effect profile.
const ECHOES={10:82,0:79,1:82,2:83,4:80,5:81,9:79}
const Book=preload("res://scripts/bestiary.gd")
const Threat=preload("res://scripts/threat.gd")
# Keep the original profile and item IDs even where retired entries left gaps.
# Profiles can provide a conditional trait, a flat passive, or both.
const PROFILES={
	Book.Attribute.WOLF:[0],
	Book.Attribute.GOBLIN:[1,10],
	Book.Attribute.UNDEAD:[2],
	Book.Attribute.BEAR:[4],
	Book.Attribute.SNOWMAN:[5],
	Book.Attribute.UNICORN:[9]
}

const FIRST_IMPRINT=Book.FIRST_IMPRINT
# Independent, permanent item IDs for conditional traits and flat bonuses.
const TRAIT_ITEMS={0:88,1:90,2:92,4:96,5:98,9:106,10:137}
const PASSIVE_ITEMS={0:89,1:91,2:93,4:97,5:99,9:107}
const HASTE={10:{"threshold":30,"speed":25,"icon":WALKER_BOOTS,
	"story":"Goblin może nie grzeszy odwagą, ale kiedy robi się gorąco, nagle przypomina sobie, do czego służą nogi."}}
# Style egg art, grade and value are independent of old inventory items.
const STYLE_ART={
	Book.Attribute.WARRIOR:[83,2,24],Book.Attribute.SHIELD:[86,2,27],
	Book.Attribute.SPEAR:[87,2,27],Book.Attribute.MINER:[84,3,36],
	Book.Attribute.CLAWS:[80,2,24],Book.Attribute.HOOVES:[79,2,20],
	Book.Attribute.BITE:[85,2,26],Book.Attribute.PACK:[81,2,26]}
static var lore_eggs={}
static var effect_items={}
static var effect_owner={}
static var imprint_mask=0
# Reserved inventory IDs and their former sale prices. Only echoes fit on a belt.
const RETIRED_ECHO={84:12,87:9,94:12,95:12,100:10,101:10,102:9,103:9,104:9,105:9}
const RETIRED_LORE={109:9,110:9,111:9,113:9,114:9,115:9,117:12,118:12,119:12,122:8,123:8,124:8}
static var retired_mask=0
const TRAITS={
	10:["Nogi za pas","Poniżej %d%% HP • +%d%% szybkości ruchu"%[HASTE[10].threshold,HASTE[10].speed]],
	0:["Zasadzka","Pierwsze trafienie po 5 s bez trafień • +20% obrażeń"],
	1:["Rozpęd","Każdy cios daje +4% obrażeń na 4 s, do 4 ładunków"],
	2:["Kamienna skóra","Po trafieniu +1 pancerza na 5 s, do 3 ładunków"],
	4:["Furia","Poniżej połowy HP • +18% obrażeń"],
	5:["Lodowa skorupa","Powyżej 75% HP • o 20% mniej obrażeń"],
	9:["Zryw polany","Ciężki atak • +15% obrażeń"]}
# Flat attack, armor, attack rate (%), max HP. Shared by monsters and passive imprints.
const INNATE={
	0:["Łowca",0,0,10,0],1:["Zwinność",1,0,5,0],2:["Żelazna warta",1,1,0,0],
	4:["Gruba skóra",0,2,0,0],5:["Zmarzlina",0,0,0,24],9:["Leśna żywotność",0,1,0,18]}

static func retired_price(item):
	return RETIRED_ECHO.get(item,RETIRED_LORE.get(item,0))

static func passive_text(profile):
	var row=INNATE[profile]
	var parts=[]
	if row[1]: parts.append("+%d obrażeń"%row[1])
	if row[2]: parts.append("+%d pancerza"%row[2])
	if row[3]: parts.append("+%d%% szybkości ataku"%row[3])
	if row[4]: parts.append("+%d maks. HP"%row[4])
	return " • ".join(parts)

static func imprint(profile,passive):
	return (PASSIVE_ITEMS if passive else TRAIT_ITEMS).get(profile,-1)

static func effect_story(item):
	if item not in EGGS or EGGS[item][1]: return ""
	return HASTE.get(EGGS[item][0],{}).get("story","")

static func effect_icon(item):
	if item not in EGGS or EGGS[item][1]: return item
	return HASTE.get(EGGS[item][0],{}).get("icon",item)

static func movement_factor(actor):
	var factor=1.
	for profile in HASTE:
		var rule=HASTE[profile]
		if actor.hp<=0 or actor.hp*100>=actor.get("max",actor.get("maxhp",0))*rule.threshold: continue
		var active=profile in actor.effect_profiles if actor.has("effect_profiles") else imprint(profile,false) in active_eggs(actor.gear,actor.eggs)
		if active: factor*=1.+rule.speed*.01
	return factor

static func combat_profiles(variant):
	var profiles=[]
	for key in Book.VARIANTS[variant].attributes:
		profiles.append_array(PROFILES.get(key,[]))
	return profiles

static func egg_pool(variant,grouped=false):
	var items=[]
	for key in Book.encounter(variant,grouped):
		items.append_array(effect_items.get(key,[]))
	return items

static func imprint_matches_variant(item,variant,grouped=false):
	return variant>=0 and variant<Book.VARIANTS.size() and effect_owner.get(item,-1) in Book.encounter(variant,grouped)

static func effects_known(mask,key):
	for item in effect_items.get(key,[]):
		if imprint_known(mask,item): return true
	return false

static func imprint_type(item):
	if item==EMPTY_EGG: return "Jajo na pas"
	if item in ECHO_TRAITS: return ECHO_TRAITS[item][0]
	if Book.ATTRIBUTES[effect_owner[item]].category=="style": return "Wpis stylu"
	return "Bonus pasywny" if EGGS[item][1] else "Cecha"

static func imprint_name(item):
	if item in lore_eggs: return Threat.label(lore_eggs[item])
	var effect=EGGS[item]
	return INNATE[effect[0]][0] if effect[1] else TRAITS[effect[0]][0]

static func imprint_text(item):
	if item in lore_eggs:
		var move=lore_eggs[item]
		if move in Threat.SPECIALS: return Threat.SPECIALS[move].tip
		return "Przygotowanie %.2f s  •  Zasięg %.1f m"%[Threat.duration(move),Threat.MOVES[move][4]]
	var effect=EGGS[item]
	return passive_text(effect[0]) if effect[1] else TRAITS[effect[0]][1]

static func imprint_known(mask,item):
	return item in effect_owner and Book.knows(mask,item)

static func sealed(mask,item):
	return item in effect_owner and not imprint_known(mask,item)

static func visible_title(mask,item,rank=0):
	return D[item][0].get_slice(" · ",0)+" · ???" if sealed(mask,item) else title(item,rank)

# Belt equipment includes Mira's plain egg, which has no imprint or owner.
static func belt_egg(item):
	return item==EMPTY_EGG or item in EGGS

static func equipment_tier(item):
	var slot=D[item][1]
	if slot>=0 or slot==-4 or item in ORBS or belt_egg(item):
		return EQUIPMENT_TIERS.get(item,FIRST_LOCATION_TIER)
	return 0

static func tier_prefix(item):
	var tier=equipment_tier(item)
	return "T%d · "%tier if tier else ""

static func classification(item):
	return tier_prefix(item)+RARITY[D[item][3]]

static func roll_egg(variant,grouped=false):
	return egg_pool(variant,grouped).pick_random()

static func egg_icon(k):
	if k in lore_eggs: return STYLE_ART[Threat.owner(lore_eggs[k])][0]
	return ECHOES[EGGS[k][0]] if k>=FIRST_IMPRINT else k

static func register_egg(key,item):
	assert(item>=FIRST_IMPRINT)
	if item>=D.size(): D.resize(item+1)
	assert(D[item]==null)
	var owner=Book.ATTRIBUTES[key]
	var lore=item in lore_eggs
	var spec=STYLE_ART[key].slice(1) if lore else D[egg_icon(item)].slice(3,5)
	var name=("Jajo wiedzy • " if lore else "Jajo echa • ")+owner.name+" · "+imprint_name(item)
	var text="Odkrywa wpis w bestiariuszu po zebraniu łupu" if lore else imprint_text(item)
	D[item]=[name,-6,1,spec[0],spec[1],text,owner.plural]
	effect_items[key].append(item)
	effect_owner[item]=key
	imprint_mask|=Book.egg_bit(item)

static func _static_init():
	D.resize(PARCEL+1)
	D[COURIER]=["Skrzydła Upadłego Kuriera I",Equipment.WINGS,1,2,63,"Ostatni właściciel zapewniał, że są całkowicie bezpieczne. Od pewnego czasu trudno uznać go za wiarygodne źródło.","Barnaba • Przesyłka zza grobu"]
	D[PARCEL]=["Niedostarczona przesyłka",-3,1,1,0,"Adres częściowo nieczytelny. Napis NIE RZUCAĆ zachował się w idealnym stanie.","Martwy Listonosz"]
	D[YOUNG_CAP]=["Młody grzyb",-2,1,1,9,"Sprężysty, jeszcze zwinięty kapelusz","Runo leśne"]
	D[FLESHY_CAP]=["Mięsisty grzyb",-2,1,1,15,"Gruby kapelusz o zwartym miąższu","Runo leśne"]
	D[DRIED_CAP]=["Podsuszony grzyb",-2,1,1,12,"Pofałdowane brzegi i mocny leśny zapach","Runo leśne"]
	D[WALKER_BOOTS]=["Buty wędrowca I",5,1,0,22,"Lekka skóra kuriera • szybkość ruchu +10%","Mirost • Każdy krok ma znaczenie"]
	D[STRIPED_FISH]=["Pasiasta ryba",-2,1,1,12,"Jędrne mięso do pieczenia","Okonie w stawie"]
	D[DARK_FISH]=["Ciemnogrzbieta ryba",-2,1,1,18,"Delikatny filet do pieczenia","Pstrągi jaskiniowe"]
	D[FUR]=["Futro",-2,1,0,15,"Podszycie wyposażenia u Ruty • pasuje każda odmiana","Skórowanie niedźwiedzia"]
	D[THICK_FUR]=["Grube futro",-2,1,1,30,"Podwójna wyprawa, sakwy i płaszcze u Ruty","Skórowanie niedźwiedzia"]
	D[SUPPLE_HIDE]=["Elastyczna skóra",-2,1,1,18,"Giętka odmiana skóry do szycia i wyprawy","Skórowanie wilka"]
	D[WET_WOOD]=["Mokre drewno",-2,1,1,9,"Wilgotne, podatne na gięcie • deski lub trzonki","Wschodnie brzegi"]
	D[RESIN_WOOD]=["Żywiczne drewno",-2,1,1,18,"Pachnie żywicą • deski lub trzonki","Sosny zachodnie i szadziowe"]
	D[EMPTY_EGG]=["Puste jajo",-6,1,0,0,"+%d maks. HP tylko w aktywnej kieszeni pasa"%EMPTY_EGG_HP,"Mira • Echo na pasie"]
	for key in Book.ATTRIBUTES:
		effect_items[key]=[]
		if Book.ATTRIBUTES[key].category=="style":
			for move in Threat.ATTACKS[key]:
				var item=Threat.STYLE_EGGS[move]
				lore_eggs[item]=move
				register_egg(key,item)
		for profile in PROFILES.get(key,[]):
			for passive in [false,true]:
				var item=imprint(profile,passive)
				if item<0: continue
				EGGS[item]=[profile,passive]
				register_egg(key,item)
	for item in RETIRED_ECHO.keys()+RETIRED_LORE.keys():
		assert(D[item]==null)
		D[item]=D[0]
		if item>=FIRST_IMPRINT: retired_mask|=Book.egg_bit(item)
	assert(not D.has(null))
	for k in range(1,D.size()):
		if material_level(k): D[k][0]+=" "+MATERIAL_LEVELS[material_level(k)-1]

# Only saves written before egg-based discovery can inherit previously
# visible moves from combat lore. Never infer new wins or variants.
const LEGACY_VISIBLE=[Threat.HOOF_KICK]
static func migrate_style_lore(u):
	for move in Threat.STYLE_EGGS:
		var key=Threat.owner(move)
		var learned=false
		if move in Threat.SPECIALS and Threat.SPECIALS[move].has("key"):
			learned=u.style_lore.get(Threat.SPECIALS[move].key,0)==-1
		elif move in LEGACY_VISIBLE:
			learned=Book.discovered(u,key)
		if learned: u.imprints=Book.learn(u.imprints,Threat.STYLE_EGGS[move])

static func innate_stat(profiles,column):
	var result=0
	for profile in profiles:
		if profile in INNATE: result+=INNATE[profile][column]
	return result

static func belt_stat(eggs,column):
	var result=0
	for k in eggs:
		if k in effect_owner and k in EGGS and EGGS[k][1]: result+=INNATE[EGGS[k][0]][column]
	return result

const Skills=preload("res://scripts/player_skills.gd")
# Assignment is separate from the library. Keep existing loadout indices stable.
const SUPPORT=[Skills.MANTLE,Skills.BREATH]
const FERVOR=1
const BRAKE=2
# Temporary independent hotbar grant. Saved loadout indices stay intact.
const JUDGMENT_SLOT=5
const SPECIALS=[Skills.HEAVY,Skills.FERVOR,Skills.BRAKE]
const REQUIRED_LEVEL={"heavy":2,"fervor":2,"brake":1,"mantle":4,"breath":4}

static func support_description(i):
	var spec=SUPPORT[i]
	return ("−%d%% obrażeń przez %d s" if i==0 else "+%d WYT i ×2 regen. przez %d s")%[spec.bonus,spec.duration]
const SEAL=74
const ORBS={75:{"health":36},76:{"armor":2},77:{"crit":7}}
const PASSIVE_LEVEL=4
const PASSIVE_CHOICES=[Skills.VITALITY,Skills.SACRIFICE]
const PASSIVES=["Bez pasywu",Skills.VITALITY.title,Skills.SACRIFICE.title]
const LONG_AXE=72
const TWO_HANDED=[6,LONG_AXE]
const FOOD={28: 10, 18: 20, 29: 30, 30: 40, 57: 50, 58: 60, 31: 70, 32: 80, 59: 90, 60: 100}
const PATCH=Vector3(3.9,0,-12.1)
static func regen(value):
	return 1. if value>=80 else (.5 if value>=50 else (.2 if value>=20 else 0.))
static func fullness(value):
	return "Najedzony" if value>=80 else ("Syty" if value>=50 else ("Głodny" if value>=20 else "Bardzo głodny"))
const SHOP={1:[7,9,11,8,6,10,3],4:[28,31],2:[28,18,29,78,14,12,13,15,16,4]}
# First strike, reach, interval, windup, stamina, type.
const WEAPONS={
	1:[Vector2i(10,14),2.45,.8,.25,7,"Miecz jednoręczny"],
	3:[Vector2i(13,19),2.6,.8,.26,7,"Miecz jednoręczny"],
	5:[Vector2i(15,21),2.7,.8,.24,7,"Miecz jednoręczny"],
	6:[Vector2i(16,26),3.,1.12,.52,11,"Miecz dwuręczny"],
	7:[Vector2i(7,9),1.95,.58,.16,5,"Sztylet"],
	8:[Vector2i(13,21),2.35,.96,.4,9,"Topór"],
	LONG_AXE:[Vector2i(24,36),3.12,1.52,.73,16,"Topór dwuręczny"]}

static func heavy_wind(k):
	return .91 if k==LONG_AXE else .61

static func heavy_lock(k):
	return 1.65 if k==LONG_AXE else 1.08

static func damage_range(k,power=0,combo=1,heavy=false,quality=0):
	# Apply quality before flat gear, combo and skill bonuses.
	var base=WEAPONS[k][0]
	var factor=1.+quality*.0015
	return Vector2i(roundi(base.x*factor),roundi(base.y*factor))+Vector2i.ONE*(power+(SPECIALS[0].bonus if heavy else Skills.CUT.combo[combo-1]))

static func span(k,power=0,quality=0):
	var v=damage_range(k,power,1,false,quality)
	return "%d–%d"%[v.x,v.y]

# Cooldowns are decremented once per physics step in Realm.tick.
static var intervals={}
static func interval(k,speed=0):
	var hz=Engine.physics_ticks_per_second
	var key=Vector2i(k,speed)
	if not intervals.has(hz): intervals[hz]={}
	if not intervals[hz].has(key):
		var remaining=WEAPONS[k][2]*100./(100+speed)
		var ticks=0
		while remaining>0.:
			remaining-=1./hz
			ticks+=1
		intervals[hz][key]=float(ticks)/hz
	return intervals[hz][key]

static func dps(k,power=0,quality=0,speed=0):
	var v=damage_range(k,power,1,false,quality)
	return (v.x+v.y)*.5/interval(k,speed)

static func quantity(amount):
	return " ×%d"%amount if amount>1 else ""

static func named(k,amount):
	return D[k][0]+quantity(amount)

const CHANCES=[50,45,40,35,30,25,20,15,10]

# Equalize most of the DPS gain, keeping a two-point minimum even for daggers.
static func weapon_bonus(k,rank):
	return roundi(rank*maxf(2.,2.7*interval(k)))

static func upgrade_chance(rank):
	return CHANCES[rank] if rank>=0 and rank<CHANCES.size() else 0
# Cumulative increments by rank. Slot order follows SLOTS.
const STEPS={
	"damage":[0,1,2,3,5,6,8,9,11,13], "armor":[0,1,1,2,2,3,3,4,4,5], "lining":[0,2,6,9,13,17,22,27,33,40],
	"health":[0,8,16,24,34,44,54,66,78,90], "block":[0,4,8,12,15,18,20,22,24,25],
	"crit":[0,1,2,3,5,7,9,11,13,15], "sprint":[0,1,2,3,4,4,4,4,4,4], "boot_health":[0,3,6,9,12,18,24,31,38,46]}
const BASE_ARMOR={12:1,71:4,2:2,10:2,13:1,39:1}
const BASE_HP={14:12,16:24,39:16,4:18}

static func title(k,rank):
	return D[k][0]+(" +%d"%rank if rank else "")

static func attributes(k,rank):
	var values=Equipment.attachments.get(k,{}).get("stats",{}).duplicate()
	if k==COURIER: values.speed+=rank
	if k==78: values["capacity"]=3+rank
	if k in WEAPONS: values["damage"]=weapon_bonus(k,rank)
	if k==11: values["damage"]=STEPS.damage[rank]+1
	if k in BASE_HP: values["health"]=BASE_HP[k]+STEPS.health[rank]
	if k in BASE_ARMOR:
		values["armor"]=BASE_ARMOR[k]+STEPS.armor[rank]
		if k not in BASE_HP: values["health"]=STEPS.lining[rank]
	if k==9: values["block"]=72+STEPS.block[rank]
	if k in MOVEMENT_BONUS:
		values["movement"]=MOVEMENT_BONUS[k]
		values["health"]=STEPS.boot_health[rank]
	if k==12:
		values["sprint"]=4+STEPS.sprint[rank]
		values["health"]=STEPS.boot_health[rank]
	if k==15: values["crit"]=2+STEPS.crit[rank]
	return values

static func totals(gear,ranks):
	var result={"speed":0,"movement":0,"capacity":0,"damage":0,"health":0,"armor":0,"crit":0,"block":0,"sprint":0}
	for i in gear.size():
		if not gear[i]: continue
		var part=attributes(gear[i],ranks[i])
		for key in part: result[key]+=part[key]
	return result

static func detail(k,rank,quality=0):
	if k==PARCEL: return "Przesyłka do rąk własnych • Barnaba"
	if k in EGGS: return D[k][5] if k>=FIRST_IMPRINT else echo_description(k)
	if k==78: return "+%d miejsc • torba %d"%[3+rank,33+rank]+(" → %d po ulepszeniu"%(34+rank) if rank<9 else "")
	if k in FOOD: return summary(k)
	if k in WEAPONS:
		var bonus=weapon_bonus(k,rank)
		return "%s obr. · %.2f s · %.1f DPS"%[span(k,bonus,quality),interval(k),dps(k,bonus,quality)]
	if not rank and k not in Equipment.attachments: return D[k][5]
	var parts=[]
	var labels={"speed":"Tempo ataku +%d%%","movement":"Ruch +%d%%","damage":"Atak +%d","health":"+%d HP","armor":"Pancerz +%d","block":"Blok %d%%","crit":"Krytyk +%d pp.","sprint":"Sprint tańszy o %d WYT/s"}
	var values=attributes(k,rank)
	for key in values:
		if values[key]: parts.append(labels[key]%values[key])
	return " · ".join(parts)

static func summary(k):
	if k in Equipment.attachments: return detail(k,0)
	if k in FOOD: return "+%d najedzenia"%FOOD[k]
	if not WEAPONS.has(k): return D[k][5]
	return "%s obr. · %.2f s · %.1f DPS"%[span(k),interval(k),dps(k)]

const XP=[0,100,260,480,750,1100]
# Total XP at the start of a level. Continue the last interval beyond the table.
static func threshold(level_id):
	if level_id<=XP.size(): return XP[level_id-1]
	return XP.back()+(level_id-XP.size())*(XP.back()-XP[-2])

static func level(xp):
	if xp>=XP.back(): return XP.size()+(xp-XP.back())/(XP.back()-XP[-2])
	var result=1
	while xp>=XP[result]: result+=1
	return result

static func saved_level(data):
	# Legacy saves had only XP and stopped at the last authored threshold.
	return int(data.get("level",mini(XP.size(),level(int(data.xp)))))
static func discardable(k):
	return k>0 and k<D.size() and k not in [17,SEAL] and D[k][1] not in [-3,-4]

static func price(k):
	return int(D[k][4]/3)
static func bag_stack(character,k):
	if material(k): return Skills.passive_value(character,Skills.MATERIAL_STORAGE)
	return stack(k)

# Standard stack outside the bag (depot) and for non-material goods.
static func stack(k):
	return STACK_LIMIT if k>0 and k not in [17,SEAL] and D[k][1] in [-1,-2] else 1
static func file(k,ext):
	if k==PARCEL: return "res://assets/items/parcel.svg" if ext=="png" else file(26,ext)
	if k in Equipment.attachments:
		var spec=Equipment.attachments[k]
		return spec.icon if ext=="png" else spec.scene
	if k in ALTERNATE_WEAR:
		if ext=="png": return "res://assets/items/i%d.svg"%k
		k=ALTERNATE_WEAR[k].shell
	if k in MUSHROOMS and k!=MUSHROOM:
		if ext=="png": return "res://assets/items/i%d.svg"%k
		k=MUSHROOM
	if k==STRIPED_FISH: k=FISH
	if k==DARK_FISH: k=GOLDEN_FISH
	if k in [FUR,THICK_FUR]: k=SILVER_FUR
	if k==SUPPLE_HIDE: k=HIDE
	if k==WET_WOOD: k=WOOD
	if k==RESIN_WOOD: k=DRY_WOOD
	if k==EMPTY_EGG: return "res://assets/"+("items/" if ext=="png" else "")+"EmptyEgg."+ext
	if k in EGGS or k in lore_eggs: return "res://assets/"+("items/" if ext=="png" else "")+"Echo%d."%egg_icon(k)+ext
	if k==78 or k in ORBS or k==SEAL: return "res://assets/items/i%d."%(k+11)+ext
	if k==73: return "res://assets/RimeSilver.glb" if ext=="glb" else "res://assets/items/i84.png"
	return "res://assets/items/i%02d."%(83 if k==LONG_AXE else k)+ext
# Carcasses yield gathering families. Kill loot is rolled independently.
const SKIN={0:HIDE,4:FUR,6:FUR,10:FUR}
const SKIN_VARIANTS={HIDE:SUPPLE_HIDE,FUR:THICK_FUR}

# One shared die per kill. Each row is an upper bound and its possible rewards.
const BONUS_DROPS={
	1:[[.002,[3]],[.017,[8]],[.077,[7,11]]],
	2:[[.005,[4,16]],[.035,[10,15]],[.115,[11]]]
}

const HEAL_COST=10.
const EGG_ODDS=[.018,.022,.03,.065,.026,.028,.045,.035,.035,.12,.05,.03]
# Raw odds. Pack applies the player’s active quest requirements before spawning.
const SNOW_SEAL_CHANCE=.10
const SNOW_ORB_CHANCE=.012
const SNOW_DROPS={73:.72,41:.32,25:.12,SEAL:SNOW_SEAL_CHANCE,75:SNOW_ORB_CHANCE}
const DROPS=[{20:.14,21:.35,33:.09,34:.09},{35:.12,23:.2,29:.14,14:.03,77:.009},{24:.25,35:.08,36:.11,37:.08,25:.15,23:.05,76:.014},{23:1.,43:1.,76:.03},{SILVER_FUR:.12,21:.68,20:.25,75:.019},SNOW_DROPS,{SILVER_FUR:.12,21:.85,20:.42,25:.15,75:.025},{24:.26,35:.17,36:.14,37:.08,76:.02},{24:.24,35:.1,36:.13,23:.11,77:.02},{28:.45,21:.45},
	{20:.20,21:.48,33:.12,34:.1},{35:.15,23:.28,29:.14,14:.03,77:.009,WOOD:.25}]
const ROLE_LOOT={Book.POSTMAN:{PARCEL:1.}}
static func loot_table(variant):
	var base=DROPS[Book.VARIANTS[variant].kind]
	return base.merged(ROLE_LOOT[variant]) if ROLE_LOOT.has(variant) else base

static func roll(variant,grouped=false):
	var kind=Book.VARIANTS[variant].kind
	var items=[]
	if randf()<EGG_ODDS[kind]: items.append([roll_egg(variant,grouped),1])
	var odds=loot_table(variant)
	for k in odds:
		if randf()<odds[k]: items.append([k,2 if k==23 and (kind==3 or randf()<.3) else 1])
	var die=randf()
	for row in BONUS_DROPS.get(kind,[]):
		if die<row[0]:
			items.append([row[1][0] if row[1].size()==1 else row[1].pick_random(),1])
			break
	return items

static func material(k):
	return k>0 and k<D.size() and D[k][1]==-2

const MATERIAL_LEVELS=["I","II","III","IV","V","VI","VII","VIII","IX","X"]
static func material_level(k):
	return GATHER_TIERS.get(k,1 if k in CRAFT_MATERIALS else 0)

static func category(k):
	if not k: return Category.ALL
	if GATHER_TIERS.has(k): return Category.GATHERING
	if k in CRAFT_MATERIALS or k in TRADE_LOOT: return Category.MATERIALS
	if k in FOOD: return Category.FOOD
	var slot=D[k][1]
	if slot>=0: return Category.WEAPONS if slot==0 else Category.EQUIPMENT
	return {-4:Category.TOOLS,-5:Category.GEMS,-6:Category.EGGS,-3:Category.QUEST,-1:Category.UTILITY}.get(slot,Category.UNKNOWN)

static func category_name(k):
	return CATEGORIES[category(k)][0]

static func stack_token(slot,item,amount):
	# Transient RPC token. Keep the high word free for the full stack count.
	return (amount<<32)|(item<<6)|slot

# A family requirement accepts substitutes. Specific variants and physical
# inventory operations keep their exact IDs.
static func ingredients(k):
	if k==MUSHROOM: return MUSHROOMS
	if k==FISH: return FISHES
	if k in SKIN_VARIANTS: return [k,SKIN_VARIANTS[k]]
	return WOODS if k==WOOD else [k]

static func supply(u,k,bag_only=false):
	var total=0
	for item in ingredients(k): total+=exact_supply(u,item,bag_only)
	return total

static func exact_supply(u,k,bag_only=false):
	var total=0 if bag_only else u.stock[k]
	for i in u.bag.size():
		if u.bag[i]==k: total+=u.qty[i]
	return total

static func group(k):
	if not material(k): return category_name(k)
	if k in WOODS: return "Drewno"
	if k in FISHES: return "Ryby"
	if k in [FUR,THICK_FUR]: return "Futra"
	if k in [HIDE,SUPPLE_HIDE]: return "Skóry"
	if k in [40,42,43]: return "Rudy"
	if k==41: return "Minerały"
	if k in [38,46]: return "Zioła"
	if k in MUSHROOMS: return "Grzyby"
	if k==48: return "Runo leśne"
	if k in GATHER_TIERS: return "Pozostałe surowce"
	if k in [51,52,53]: return "Półprodukty"
	if k in [54,55,56]: return "Materiały przetworzone"
	if DROPS.any(func(drop): return drop.has(k)): return "Materiały z przeciwników"
	return "Pozostałe materiały"

static func meal(k,satiety):
	var gain=0. if satiety>=99.95 else minf(FOOD[k],100.-satiety)
	return [gain,satiety+gain,FOOD[k]-gain]

static func points(value):
	return str(roundi(value))

# Mass per million, inclusive bounds. Bias each positive band toward its low end.
const QUALITY_BANDS=[
	[-100,-81,20000],[-80,-1,640000],[0,49,300000],
	[50,80,38000],[81,95,1900],[96,99,90],[100,100,10]]
static func roll_quality():
	var ticket=randi_range(1,1000000)
	for band in QUALITY_BANDS:
		ticket-=band[2]
		if ticket<=0:
			if band[0]>=0:
				# Linear taper within a band. The last few scores remain progressively rarer.
				var width=band[1]-band[0]+1
				var draw=randi_range(1,2*width*width)
				for i in width:
					draw-=3*width-1-2*i
					if draw<=0: return band[0]+i
			var value=randi_range(band[0],band[1])
			if band[0]==-100: return maxi(value,randi_range(band[0],band[1]))
			return value
	return 0

const INTERRUPTED_COOLDOWN=0.30
const CAST_CLOCKS={
	"special":{"timer":"lock","slot":1,"ready":"special_ready"},
	"supply":{"timer":"bandage","slot":3,"ready":"ready_at"}}
static var CASTS=cast_rules()

static func cast_rules():
	var rules={}
	var bindings={"special":SPECIALS,"supply":[Skills.BANDAGE]}
	for channel in bindings:
		for spec in bindings[channel]:
			if spec.has("time"): rules[spec.id]=spec.merged(CAST_CLOCKS[channel])
	return rules

static func cast_cooldown(u,base,interrupted=false):
	var effective=base*(1.-clampf(u.get("cooldown_reduction",0.),0.,1.))
	return effective*INTERRUPTED_COOLDOWN if interrupted else effective

# Each row owns an independent selection and a shared cooldown across its choices.
const ACTIVE_GROUPS={
	"assign_special":{"field":"special","choices":SPECIALS,"key":"heavy","cd":1,"label":"I","weapon":true},
	"assign_support":{"field":"support","choices":SUPPORT,"key":"support","cd":4,"label":"II","weapon":false}}
static func skill_description(group,index):
	return special_description(index) if group.field=="special" else support_description(index)

static func special_description(index):
	var spec=SPECIALS[index]
	if index==FERVOR: return "%d s skupienia · +%d%% przez %d s"%[spec.time,spec.bonus,spec.duration]
	if index==BRAKE: return "+%d%% obrażeń · +%d%% tempa · %d%% pancerza"%[spec.bonus,spec.speed,spec.armor]
	return "+%d obrażeń, łamie gardę"%spec.bonus


# Resolve once from base values, including hypothetical loadouts for comparisons.
static func build_stats(gear,ranks,level_value,orb,passive,charge=0,eggs=[],brake=0.,sources={}):
	var result=totals(gear,ranks)
	eggs=active_eggs(gear,eggs)
	result.damage+=belt_stat(eggs,1)
	result.armor+=belt_stat(eggs,2)
	result.speed+=belt_stat(eggs,3)
	Equipment.add_stats(result,sources)
	result.health+=belt_stat(eggs,4)
	if EMPTY_EGG in eggs: result.health+=EMPTY_EGG_HP
	for key in ORBS.get(orb,{}): result[key]+=gem_value(orb,charge)
	result.health+=120+8*(level_value-1)
	result.crit+=6
	result.damage+=level_value-1
	result.sacrifice=maxi(1,roundi(result.armor*Skills.SACRIFICE.percent*.01)) if passive==2 and result.armor>0 else 0
	result.armor-=result.sacrifice
	result.rate=0.
	if passive==1: result.rate=result.health*Skills.VITALITY.percent*.01
	if passive==2: result.rate=result.sacrifice*Skills.SACRIFICE.rate
	result.armor_delta=0
	if brake>0:
		result.armor_delta=result.armor*Skills.BRAKE.armor*.01
		result.armor+=result.armor_delta
		result.speed+=Skills.BRAKE.speed
	if sources.get("judgment",0.)>0 and Equipment.compatible(gear,Equipment.VERDICT.carrier):
		for key in ["speed","movement","crit"]: result[key]+=Skills.JUDGMENT[key]
	result.extra=result.rate*interval(gear[0],result.speed) if gear[0] else 0.
	return result

static func build_span(k,stats,q):
	var bounds=damage_range(k,stats.damage,1,false,q)
	return "%d–%d"%[bounds.x+floori(stats.extra),bounds.y+ceili(stats.extra)]

const GEM_XP=[0,10,30,70,130]
static func gem_level(xp):
	return GEM_XP.bsearch(xp,false)

static func gem_value(k,xp):
	var key=ORBS[k].keys()[0]
	return ORBS[k][key]+(gem_level(xp)-1)*(9 if k==75 else 1)

static func gem_text(k,xp):
	var lv=gem_level(xp)
	var unit={75:" HP",76:" pancerza",77:" pp. krytyka"}[k]
	var progress="MAX" if lv==GEM_XP.size() else "%d/%d PD  →  +%d"%[xp,GEM_XP[lv],gem_value(k,GEM_XP[lv])]
	return "Poz. %d   +%d%s   ·   %s"%[lv,gem_value(k,xp),unit,progress]
