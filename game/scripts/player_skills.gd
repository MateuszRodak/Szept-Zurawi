extends RefCounted

# A catalogue entry describes a move. Only loadout rules in Catalog grant it.
const ACTIVE="active"
const PASSIVE="passive"
const TYPES={ACTIVE:["Aktywne","Aktywna"],PASSIVE:["Pasywne","Pasywna"]}
const CUT={"id":"cut","type":ACTIVE,"title":"Cięcie","icon":1,"combo":[0,2,5],
	"flavor":"Najpierw ostrze. Potem pytania.",
	"effect":"Seria trzech ciosów. Premia drugiego ciosu +{second}, trzeciego +{third}. Zasięg, koszt i tempo zależą od broni.",
	"requires":"Załóż broń i wykonaj zamach."}
const HEAVY={"id":"heavy","type":ACTIVE,"title":"Ciężki atak","icon":"heavy","cost":24,"cooldown":3.8,"bonus":15,
	"flavor":"Kiedy ktoś zamyka drzwi, zdejmij je z zawiasów.",
	"effect":"Cios bronią z premią +{bonus} do obrażeń. Przełamuje gardę."}
const FERVOR={"id":"fervor","type":ACTIVE,"title":"Zapał bojowy","icon":"fervor","cost":30,"duration":30,"cooldown":75.,"bonus":20,
	"flavor":"Dwa oddechy ciszy. Potem niech się dzieje.",
	"effect":"Po skupieniu zadajesz o {bonus}% więcej obrażeń bronią.",
	"animation":"Draw","fx":"flare","time":2.,"movement":true,"damage":true,"message":"Przerwano zapał bojowy"}
const BRAKE={"id":"brake","type":ACTIVE,"title":"Ostatni Hamulec","icon":"brake","cost":20,"duration":20,"cooldown":60.,
	"bonus":35,"speed":25,"armor":-25,"animation":"BreakFree","fx":"embers","stacking":"Jedna aktywacja naraz. Efekt znika po śmierci.",
	"flavor":"Rozsądek kazał uciekać. Na szczęście nikt go nie słuchał.",
	"effect":"Obrażenia fizyczne +{bonus}%, szybkość ataku +{speed}%, pancerz {armor}%. Kara dotyczy pancerza po uwzględnieniu wyposażenia i pasywu.",
	"time":1.,"movement":true,"damage":false,"message":"Przerwano Ostatni Hamulec"}
const JUDGMENT={"id":"judgment","type":ACTIVE,"title":"Sąd Ostateczny","icon":"judgment","duration":180.,"cooldown":30.,
	"speed":75,"movement":20,"crit":15,"critical_damage":30,"animation":"Ascend","fx":"wings",
	"flavor":"Twoi przeciwnicy modlili się o szybki koniec. Właśnie wysłuchano ich próśb.",
	"effect":"Szybkość ataku +{speed}%, ruch +{movement}%.\nSzansa na krytyk +{crit} pp., obrażenia krytyczne +{critical_damage}%.",
	"requires":"Natychmiast, również poza walką. Nie wymaga celu ani broni.",
	"stacking":"Odnowienie biegnie od aktywacji. Ponowne użycie przywraca pełny czas bez kumulacji premii. Śmierć kończy przemianę."}
const BANDAGE={"id":"bandage","type":ACTIVE,"title":"Opatrywanie ran","icon":17,"cooldown":90.,"heal":30,
	"flavor":"Dobra szmata warta więcej od kiepskiej modlitwy.",
	"effect":"Po opatrzeniu odzyskujesz {heal}% maksymalnego zdrowia.","requires":"Brakujące HP i opatrunek w torbie. Opuść tarczę.",
	"animation":"Bandage","time":2.5,"movement":true,"damage":true,"message":"Przerwano opatrywanie ran"}
const MANTLE={"id":"mantle","type":ACTIVE,"title":"Kamienny płaszcz","icon":"mantle","cost":15,"duration":6,"cooldown":35.,"bonus":45,
	"flavor":"Niech najpierw skruszą sobie zęby.",
	"effect":"Zmniejsza obrażenia ciosów o {bonus}% po uwzględnieniu pancerza.","fx":"ring"}
const BREATH={"id":"breath","type":ACTIVE,"title":"Drugi oddech","icon":"breath","cost":0,"duration":6,"cooldown":35.,"bonus":35,
	"flavor":"Płuca już wróciły. Nogi zaraz dołączą.",
	"effect":"Natychmiast odzyskujesz {bonus} WYT. Tempo regeneracji wytrzymałości rośnie dwukrotnie.","fx":"ring"}
const DODGE={"id":"dodge","type":ACTIVE,"title":"Unik","icon":"dodge","stamina":22,"scout":16,"cooldown":2.3,"duration":.32,"animation":"Dodge",
	"flavor":"Czasem warto ustąpić. O krok.",
	"effect":"Uchylasz się przed ciosem w kierunku ruchu lub odskakujesz do tyłu.",
	"requires":"Koszt   {stamina} WYT, dla Tropiciela Mgły {scout} WYT."}
const GUARD={"id":"guard","type":ACTIVE,"title":"Blok tarczą","icon":9,"animation":"Guard","drain":4,"hit":10,"warden":6,
	"flavor":"Za ten kawałek drewna kiedyś jeszcze podziękujesz.",
	"effect":"Osłaniasz przód. Redukcja zależy od tarczy. Blok zużywa {drain} WYT/s oraz {hit} WYT za trafienie, po specjalizacji obronnej {warden}.",
	"requires":"Założona tarcza i przytrzymanie bloku."}
const VITALITY={"id":"vitality","type":PASSIVE,"title":"Potęga witalności","icon":"vitality","percent":1,
	"flavor":"W zdrowym ciele zdrowy zamach.",
	"effect":"Średnia premia do obrażeń na sekundę to {percent}% maksymalnego HP. Siła pojedynczego ciosu zależy od tempa broni."}
const SACRIFICE={"id":"sacrifice","type":PASSIVE,"title":"Ofensywne poświęcenie","icon":"sacrifice","percent":20,"rate":1.45,
	"flavor":"Po co nosić stal, skoro można nią przyłożyć?",
	"effect":"Poświęcasz {percent}% pancerza (co najmniej 1 punkt, jeśli masz pancerz). Każdy punkt daje średnio {rate} obrażeń na sekundę."}
const STORAGE={"id":"storage","type":PASSIVE,"title":"Magazynowanie","icon":78,
	"flavor":"W dobrym pakunku nawet powietrze zna swoje miejsce.",
	"effect":"Umiejętności pakowania określają, ile przedmiotów mieści się w stosach torby."}
const MATERIAL_STORAGE={"id":"material_storage","parent":STORAGE.id,"type":PASSIVE,"title":"Magazynowanie materiałów","icon":53,
	"flavor":"Układaj na przemian. Jeszcze się zmieści.",
	"effect":"Określa, ile sztuk jednego materiału możesz przechowywać w pojedynczym stosie ekwipunku.",
	"parameter":"Aktualna pojemność stosu","base":200}

# Computed values belong to the character. The definition is also the
# fallback for old saves and for characters without any modifier sources.
static func passive_value(character,spec):
	return character.get("passive_values",{}).get(spec.id,spec.base)

const LIBRARY=[CUT,HEAVY,FERVOR,BRAKE,JUDGMENT,BANDAGE,MANTLE,BREATH,DODGE,GUARD,VITALITY,SACRIFICE,STORAGE,MATERIAL_STORAGE]

static func dodge_cost(pathway):
	return DODGE.scout if pathway==2 else DODGE.stamina

static func block_cost(pathway):
	return GUARD.warden if pathway==1 else GUARD.hit

static func effect(spec):
	var values=spec.duplicate()
	if spec.has("combo"):
		values.second=spec.combo[1]
		values.third=spec.combo[2]
	for key in values:
		if values[key] is float: values[key]=str(values[key]).replace(".",",")
	return spec.effect.format(values)
