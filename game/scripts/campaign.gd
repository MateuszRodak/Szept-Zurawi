extends RefCounted

# Stable IDs index the save. Only this sequence defines presentation and progression.
const STORY_ORDER=[0,7,8,9,10,2,11,1,3,12,13,4,14,15,5]
const STORY_END=6
# Event, target, required count, XP, gold, title, objective, journal.
const MAIN={
	0:["talk",0,1,15,2,"Ostatni lot poczty","Porozmawiaj z Mirostem na placu","Wrócił jeden żuraw. Do nogi ma przywiązaną kopertę bez adresu. Mirost rozpozna pieczęć."],
	7:["help",0,5,30,6,"Pięć par rąk","Pomóż mieszkańcom • J","Każdy z pięciorga pamięta inny szczegół ostatniego transportu. Przyjęte prośby znajdziesz w zakładce Poboczne."],
	8:["kit",61,1,15,3,"Kilof kuriera","Pomóż Rucie wykonać kilof","Ruta zachowała żeleźce z dawnej poczty. Przyjmij u niej prośbę „Trzonek z przecinki”. Po siekierę idź do Mirosta."],
	9:["gather",40,1,25,5,"Pierwsza żyła","Wydobądź miedź na zachodzie","Przy wejściu do zachodniej sztolni błyszczy miedź. Podejdź do żyły i rozpocznij wydobycie. Ruch przerwie pracę."],
	10:["make",54,1,25,5,"Ogień pod tyglem","Piec Ruty • wytop sztabkę miedzi","Z rudy powstanie metal na nową klamrę. Podejdź do pieca za moimi plecami i wytop tam sztabkę miedzi."],
	2:["talk",1,1,25,8,"Złamana klamra","Pokaż Rucie ślad z kopalni","Na klamrze z rozbitego wozu widać trzy nacięcia. Kowalka zna rękę, która je zostawiła. Zrób miejsce na dwa kaftany."],
	11:["upgrade",0,1,35,10,"Drugi szew","Spróbuj połączyć dwa przedmioty","Połącz u Ruty dwa kaftany +0 lub inną parę identycznych przedmiotów tego samego stopnia. Drugi przedmiot zużyje się przy próbie. Wynik nie ma znaczenia."],
	1:["hunt",0,2,40,12,"Ślady na trakcie","Północ • pokonaj dwa wilki","Wilki rozszarpały sakwę Żelisa za bramą. Załóż kaftan, sprawdź opatrunek i oczyść drogę do porzuconej poczty."],
	3:["hunt",1,3,55,18,"Zasadzka tarniny","Południe • pokonaj 3 gobliny","Spod wilczych łap wystawał skrawek czerwonej tkaniny. Takie szarfy nosi banda, która napada na wozy na południu."],
	12:["talk",5,1,40,12,"Wieża pośród śniegu","Odszukaj Witosza na południu","Na podszewce jest mapa. Idź południowym traktem przez śnieżną krainę do wieży Witosza. Zabierz prowiant."],
	13:["hunt",5,2,65,20,"Śnieżni listonosze","Pokonaj dwa bałwany na południu","Ktoś zaszył listy w brzuchach śnieżnych wartowników. Uważaj na lodowe włócznie. Witosz odczyta ślad nawet bez pieczęci."],
	4:["hunt",2,1,75,22,"Sygnał z ruin","Pokonaj strażnika na północy","Na północnym szlaku pokonaj strażnika i wróć do Żelisa. Aby przejść przez bramę, trzeba uciszyć obu wartowników."],
	14:["ruins",3,2,85,24,"Warta bez imion","Ruiny • pokonaj 2 nieumarłych","Za północną bramą maszerują dawni gońcy. Przerwij ich wartę w Krainie Ruin. Na zachodzie wciąż stoi ich pomnik."],
	15:["bell",4,1,90,24,"Dzwon powrotu","Uderz w dzwon w lesie Ruin","Przy pomniku w zachodnim lesie stań przed dzwonem i zagraj sygnał powrotu. Niech w dolinie usłyszą, że pamiętamy."],
	5:["handover",27,1,90,28,"Ostatnia pieczęć","Wróć z piórem do Mirosta","W ciszy po ostatnim uderzeniu słychać szelest skrzydeł. Zanieś pióro i wieści rodzinom na placu."],
	6:["end",-1,0,0,0,"Szlak otwarty","Odkrywaj dalsze szlaki","Żurawie znów prowadzą kurierów przez przełęcz. Mieszkańcy mają jeszcze własne sprawy."]
}

# Each line runs independently. Event, target, count, prerequisite step, title, objective, dialogue.
const LINES=[
	[["talk",3,1,0,"List bez adresu","Zanieś list Żelisowi przy północnej bramie","Witaj, kurierze. Pomożesz nam odtworzyć drogę poczty? Zanieś list Żelisowi przy północnej bramie. To pismo jego siostry."],
	["deliver",53,1,9,"Skrzynka pocztowa","Przynieś Mirostowi deskę","Deszcz zalał listy. Zrobisz mi z sosny deskę na nowe wieko? Stół Ruty jest tuż obok."],
	["hunt",1,1,1,"Czerwony sznur","Pokonaj goblina na południowym trakcie","Ktoś rozwiesza sznur w poprzek traktu. Przepędź jednego z goblinów, zanim przewróci kolejny wóz."]],
	[["inspect",1,1,0,"Ślady na stole","Obejrzyj stół na południe od Ruty","Obejrzyj mój stół obok kuźni. Widzisz te trzy rysy? Ktoś próbował skopiować klamrę pocztowej sakwy."],
	["deliver",54,2,10,"Okucia do sakw","Oddaj Rucie 2 sztabki miedzi","Jedna klamra do sakwy, druga na zapas. Przynieś dwie sztabki miedzi, a pokażę ci, gdzie szukać dobrych skór."],
	["deliver",51,1,11,"Skórzane mocowania","Oddaj Rucie wyprawioną skórę","Metal sam nie wytrzyma drogi. Poproś Żelisa o naukę skórowania, oskóruj wilka i wypraw skórę przy stole."]],
	[["inspect",2,1,0,"Pierwszy remanent","Sprawdź skrzynię magazynu na południowym zachodzie","Mam w księdze o jedną skrzynię za dużo. Sprawdź znak na magazynie na południowym zachodzie placu."],
	["deliver",49,2,8,"Połów dla Iwa","Przynieś Iwowi 2 ryby dowolnej odmiany","Rybak przysłał pusty kosz. Złów mi dwie ryby. Spróbuj przy wschodnim brzegu stawu, tam biorą okonie."],
	["sell",0,1,8,"Pierwszy utarg","Sprzedaj Iwowi jeden towar","Dobry kupiec zna też drugą stronę lady. Wybierz Sprzedaj i pokaż mi coś, z czym możesz się rozstać."]],
	[["practice",3,1,0,"Próba warty","Stań przodem do Żelisa i wykonaj zamach","Stań o dwa kroki ode mnie, zamknij rozmowę i wykonaj zamach w moją stronę. Na placu nikogo nie zranisz."],
	["hunt",0,1,11,"Wypłoszyć watahę","Pokonaj wilka za północną bramą","Siostra pisała o wilku krążącym przy wozie. Zajmij się nim, a ja zostanę na straży."],
	["hunt",1,2,1,"Bezpieczny trakt","Pokonaj 2 gobliny na południu","Dwie czerwone szarfy widziałem przy tarninie. Oczyść południową drogę, zanim wyślę patrol."]],
	[["deliver",38,2,0,"Zapas dla Malwy","Oddaj Malwie 2 krwawniki z łąki przy północnej bramie","Na wschód od północnej bramy rośnie krwawnik. Weź dwa zioła ze zbiorów, a przygotuję ci posiłek."],
	["deliver",46,3,8,"Mięta dla Malwy","Oddaj Malwie 3 gałązki mięty znad stawu","Gorzki napar trudno przełknąć. Weź swój sierp i przynieś trzy gałązki mięty znad stawu."],
	["cook",0,1,8,"Ciepła strawa","Przygotuj posiłek w kuchni Malwy","Nocna warta czeka na kolację. Wybierz Kuchnię i przy moim palenisku przygotuj pieczyste lub inne danie."]]
]
# One side request per gathering profession, independent of the three trust
# counters. Stable slots: -2 paid, -1 not accepted, >=0 objective progress.
# Optional personal errands follow the original trust line without changing
# contracts. Stable save slots follow the existing profession lessons.
const EXTRA_ERRANDS={
	0:{"slot":10,"item":preload("res://scripts/catalog.gd").WALKER_BOOTS,"compare":12,
		"quest":["deliver",51,1,11,"Każdy krok ma znaczenie","Przynieś Mirostowi wyprawioną skórę",
		"Na kamienistej drodze chronię kostki, ale z pilnym listem liczy się każdy krok. Przynieś wyprawioną skórę. Uszyję ci lekkie buty na szlak."],
		"report":"Miękka i mocna. W tych butach szybciej zaniesiesz list. Na trudną przeprawę zachowaj parę tropiciela. Przymierz obie."}
}
const PICK_SLOT=5
const TRAINED=-2
const MENTORS=[1,0,4,3,2]
const LESSONS=[
	["deliver",44,2,7,"Trzonek z przecinki","Przynieś Rucie 2 sztuki drewna","Mam żeleźce, ale trzonek pękł. Mirost nauczy cię pracować siekierą. Przynieś dwa kawałki drewna, a złożę ci kilof."],
	["inspect",0,1,7,"Znaki na korze","Obejrzyj powalony pień za zachodnią bramą","Na skraju przecinki, za zachodnią bramą, leży pień ze znakiem poczty. Sprawdź nacięcia. Nie tnij go jeszcze."],
	["inspect",4,1,0,"Liście jak piórka","Rozpoznaj krwawnik na wschód od północnej bramy","Krwawnik poznasz po pierzastych liściach. Obejrzyj kępę na wschód od północnej bramy i wróć. Niczego jeszcze nie zrywaj."],
	["hunt",0,1,7,"Ślad na podszyciu","Pokonaj wilka za północną bramą","Wilk rozdarł skórzane pasy przy wozie. Przegoń go na dobre. Po powrocie pokażę ci, jak prowadzić nóż, żeby nie przeciąć skóry."],
	["deliver",18,1,7,"Przynęta na okonie","Przynieś Iwowi chleb z ziarnem","Mam leszczynową wędkę po ojcu. Przynieś chleb z ziarnem na zanętę, a nauczę cię łowić. Bochenek kupisz też u mnie."]]
const LESSON_REPORTS=[
	"Te słoje wytrzymają niejeden zamach. Osadzę żeleźce i pokażę ci, gdzie uderzać.",
	"Trzy kreski? To nasz pień. Weź siekierę i zacznij od suchego drewna.",
	"Właśnie takie liście! Trzymaj sierp. Tnij nad ziemią, a kępa odrośnie.",
	"Droga znów wolna. Weź nóż. Przy następnym wilku zacznij od łap.",
	"Pokrusz skórkę nad stawem, a miąższ załóż na haczyk. Wędka jest twoja."]
static func lesson_hint(job):
	return resident_name(MENTORS[job])+" • "+LESSONS[job][4]

const INSPECTIONS={0:"Obejrzyj nacięcia",1:"Obejrzyj stół",2:"Sprawdź skrzynię",4:"Rozpoznaj krwawnik"}
# Report entries can override the default action label for explicit handovers.
# Field objectives wait here until an explicit report, including the bell.
const REPORTS={
	7:[0,"Pięcioro świadków, pięć śladów. Co udało ci się ustalić o transporcie?"],
	9:[1,"Jak wyglądała żyła? Jeśli miedź jest czysta, odlejemy z niej klamrę."],
	10:[1,"Powiedz, jak metal płynął z tygla. Po tym poznam, czy nada się na okucie."],
	11:[1,"Jak poszedł drugi szew? Każdy z nas kiedyś zerwał nić."],
	1:[3,"Wilki odeszły od wozu? Powiedz, co zostało z sakwy mojej siostry."],
	3:[3,"Co zostało na trakcie? Gobliny lubią zaszywać łupy w ubraniach."],
	13:[5,"Nawet w topniejącym śniegu potrafię odczytać ślad. Co kryli wartownicy?"],
	4:[3,"Strażnik nie porzuciłby warty bez rozkazu. Opowiedz mi o walce."],
	14:[3,"Pamiętam tych gońców, zanim stali się widmami. Czy ich warta już się skończyła?"],
	15:[0,"Słyszeliśmy dzwon aż tutaj. Jak odpowiedziały mu ruiny?"],
	5:[0,"Przekaż mi pióro strażnika. Przyłożę je do ostatniej pieczęci i odczytam imiona rodzinom.","Oddaj pióro"]
}
const READY="Gotowe do oddania"
const FIRST_SERVICE=["Magazyn poczty","Sklep Ruty","Kupno i sprzedaż","Trening uniku i opatrunki","Zapasy i kuchnia Malwy"]
const SERVICES={
	"storage":[0,0],"smith":[1,0],"trade":[2,0],"practice":[3,0],"kitchen":[4,0],
	"tools":[1,7],"mill":[1,9],"upgrade":[1,2],"forge":[1,2],
	"gems":[-1,12],"dispatch":[-1,9],"echo":[-1,4],"records":[-1,2]
}
const MILESTONES={7:"Nauka profesji u mieszkańców",9:"Obróbka surowców",2:"Warsztat i ulepszanie u Ruty",12:"Szlif Żurawitów u Witosza"}
# Species in other regions can share models with the village enemies.
const HUNT_REGIONS={0:0,1:0,2:0,5:1}
const SIDE_XP=[10,20,30]
const SIDE_GOLD=[3,9,15]

static func story_title(id,order=STORY_ORDER):
	var index=order.find(id)
	return "%d. %s"%[index+1,MAIN[id][5]] if index>=0 else MAIN[id][5]

static func next_story_step(id,quests,order=STORY_ORDER):
	for index in range(order.find(id)+1,order.size()):
		var step=order[index]
		if quests[step]<MAIN[step][2]: return step
	return STORY_END

# Opt in only restricted drops. Quest starters and ordinary items remain free.
# Each field rule is [quest state field, active stage, units still owed by
# that stage]. Side deliveries share this budget without listing owners here.
const Barnaba=preload("res://scripts/barnaba.gd")
const QUEST_DROPS={
	Barnaba.C.PARCEL:[["barnaba",Barnaba.HUNT,1]],
	preload("res://scripts/catalog.gd").SEAL:[["seal_quest",1,1]]
}

static func quest_demand(u,item):
	var total=0
	for rule in QUEST_DROPS[item]:
		if u.get(rule[0])==rule[1]: total+=rule[2]
	for owner in LINES.size():
		var row=side(u,owner)
		if row and row[0]=="deliver" and row[1]==item and progress(u,owner)>=0:
			total+=row[2]
	return total

static func seal_ready(u):
	return u.seal_quest==3 or (u.seal_quest==1 and preload("res://scripts/catalog.gd").SEAL in u.bag)

static func finale_step(u,step):
	match step[0]:
		"story": return passed(u,step[1])
		"field": return u.get(step[1],0)==step[2]
	return false

static func finale_progress(u,cell):
	if not cell.has("finale"): return []
	var rule=cell.finale
	if rule.has("show") and not u.get(rule.show,0): return []
	if rule.has("after") and not passed(u,rule.after): return []
	return rule.steps.map(func(step): return [finale_step(u,step),step.back()])

static func passed(u,id):
	return u.chapter!=id and u.quests[id]>=MAIN[id][2]

static func service(u,key):
	if key=="gems" and u.get("seal_quest",0): return true
	if key=="tools":
		for job in MENTORS.size():
			if trained_for(u,job) and not u.kit[job]: return true
	var rule=SERVICES[key]
	return passed(u,rule[1]) and (rule[0]<0 or u.trust[rule[0]]>0)

static func contracts(u,owner):
	return owner>=0 and owner<LINES.size() and u.trust[owner]>=LINES[owner].size()

static func trained_for(u,job):
	return u.errands[PICK_SLOT+job]==TRAINED and u.skills[job]>=0

static func extra_errand(u,owner):
	if not EXTRA_ERRANDS.has(owner) or not contracts(u,owner): return {}
	var extra=EXTRA_ERRANDS[owner]
	if extra.slot>=u.errands.size() or u.errands[extra.slot]==TRAINED or not passed(u,extra.quest[3]): return {}
	return extra

static func shop_items(u,merchant):
	var goods=preload("res://scripts/catalog.gd").SHOP.get(merchant,[]).duplicate()
	for extra in EXTRA_ERRANDS.values():
		if extra.compare in goods and extra.slot<u.errands.size() and u.errands[extra.slot]==TRAINED: goods.append(extra.item)
	return goods

static func side_slot(u,owner):
	var extra=extra_errand(u,owner)
	if extra: return extra.slot
	var job=MENTORS.find(owner)
	if job<0 or trained_for(u,job) or not passed(u,LESSONS[job][3]): return owner
	if u.errands[owner]>=0: return owner
	return PICK_SLOT+job

static func lesson(u,owner):
	var slot=side_slot(u,owner)
	return slot-PICK_SLOT if owner in MENTORS and slot>=PICK_SLOT and slot<PICK_SLOT+LESSONS.size() else -1

static func side(u,owner):
	if owner<0 or owner>=LINES.size(): return []
	var job=lesson(u,owner)
	if job>=0: return LESSONS[job]
	var extra=extra_errand(u,owner)
	if extra: return extra.quest
	if contracts(u,owner): return []
	var row=LINES[owner][u.trust[owner]]
	return row if passed(u,row[3]) else []

static func side_stage(u,owner):
	return 1 if lesson(u,owner)>=0 or extra_errand(u,owner) else u.trust[owner]

static func progress(u,owner):
	return u.errands[side_slot(u,owner)]

static func side_token(u,owner):
	if extra_errand(u,owner): return 2*side_slot(u,owner)+int(progress(u,owner)>=0)
	var index=LINES[owner].size() if lesson(u,owner)>=0 else u.trust[owner]
	return 2*index+int(progress(u,owner)>=0)

static func ready_side(u,owner):
	var row=side(u,owner)
	if not row or progress(u,owner)<0: return false
	if row[0]!="deliver": return progress(u,owner)>=row[2]
	return preload("res://scripts/catalog.gd").supply(u,row[1])>=row[2]

static func doing(u,owner,event):
	var row=side(u,owner)
	return row and row[0]==event and progress(u,owner)>=0 and progress(u,owner)<row[2]

static func report_label(step):
	var row=REPORTS[step]
	return row[2] if row.size()>2 else "Zdaj raport"

static func reporter(u):
	if u.quests[u.chapter]<MAIN[u.chapter][2]: return -1
	return REPORTS[u.chapter][0] if REPORTS.has(u.chapter) else -1

static func story_target(u,kind):
	var row=MAIN[u.chapter]
	return row[1] if row[0]==kind and reporter(u)<0 else -1

static func story_npc(u):
	var owner=reporter(u)
	return owner if owner>=0 else story_target(u,"talk")

static func smith_tier(u):
	if not service(u,"forge"): return 0
	if passed(u,5): return 6
	return 4 if passed(u,3) else 3

# Upgrade a previous route without paying completed chapters a second time.
static func migrate_campaign(u,saved):
	var old=u.chapter
	var start=[7 if u.delivery else 0,1,2,3,12,12,STORY_END][old]
	for step in STORY_ORDER:
		if step==start: break
		u.quests[step]=MAIN[step][2]
	# The old guardian and final return may already be complete.
	if old>=5: u.quests[4]=MAIN[4][2]
	if u.toll>=2: u.quests[15]=1
	if u.toll==2:
		# The old return to Mirost was still owed. This migration runs once.
		u.gold+=24
		u.toll=3
	elif old==STORY_END and u.toll==1:
		u.quests[15]=0
	if old>0: u.trust.fill(1)
	elif u.delivery: u.errands[0]=0
	if u.herbal==2: u.trust[4]=1
	elif u.herbal==1:
		u.trust[4]=0
		u.errands[4]=0
	for i in [0,1,2,4]:
		var owner=[1,3,4,1,2][i]
		if owner==4 and u.herbal==1: continue
		if saved.get("tickets",[0,0,0,0,0])[i]>0 or saved.get("requests",[0,0,0,0,0])[i]!=0 or saved.get("orders",[0,0,0,0,0])[i]==2:
			u.trust[owner]=LINES[owner].size()
			u.errands[owner]=-1
	if u.trust[4]: u.herbal=2
	if old>0: u.quests[7]=5
	elif u.delivery: u.quests[7]=u.trust.filter(func(n): return n>0).size()
	u.chapter=next_story_step(-1,u.quests)
	if u.chapter==15: u.toll=1

const PEOPLE = ["Mirost • Starszy","Ruta • Kowalka","Iwo • Kupiec","Żelis • Strażnik","Malwa • Uzdrowicielka","Witosz • Czarodziej Szadzi"]
static func resident_name(owner):
	return PEOPLE[owner].split(" •")[0]
