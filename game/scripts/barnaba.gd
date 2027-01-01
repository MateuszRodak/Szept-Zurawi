extends RefCounted

const C=preload("res://scripts/catalog.gd")
enum { UNSEEN, INTRO, SEARCH, HUNT, REPAIR, DONE }
const TITLE="Przesyłka zza grobu"
const STAGES=["","Twarde lądowanie","Rozgrabiony rynek","Kurier bez terminu ważności","Druga szansa","Dostarczono"]
const POINTS=[Vector3(-15,4.06,-233),Vector3(-13,4.06,-215),Vector3(12,4.06,-245),Vector3(-10,4.06,-251)]
# Bit zero is reserved for the satchel. Each other site contributes once.
static var all_clues=(1<<POINTS.size())-2
const SITES=["Stara torba kurierska","Przewrócony stragan","Rozbita skrzynia kurierska","Dawny punkt odbioru"]
const CLUES=["","Fragment listu przewozowego. Paczka z czerwonym sznurkiem odbiła się od dachu straganu.",
	"Zerwany pasek od torby. Między drzazgami tkwi guzik pocztowego munduru.",
	"Zniszczone pokwitowanie. Odbiorca zostawił odcisk palców. Samych kości."]
const NEEDS={C.WOOD:20,C.RESIN_WOOD:3,C.THICK_FUR:3,23:10}
const XP=90
const GOLD=15
const INTRODUCTION="Niektóre przedmioty fizyczne mogą stać się nośnikami duchowej mocy. Załóż skrzydła, aby korzystać z kompatybilnych umiejętności duchowych."
const MEETING=[
	["O! Nareszcie ktoś! Możesz mi powiedzieć, która jest godzina?","Dlaczego pytasz?"],
	["Mam przesyłkę do dostarczenia przed zachodem słońca.","Którego dnia?"],
	["No dzisiejszego, rzecz jasna. A dlaczego pytasz?","Bo chyba właśnie stoję na twoim szkielecie."],
	["A więc jednak coś sobie złamałem. Barnaba, konstruktor i kurier. Pierwszy na rynku, który dostarczał pocztę z powietrza!","A ostatni lot?"],
	["Wiatr rozpiął mi torbę. Potem na drodze wyrósł stragan. Poszukaj paczki z czerwonym sznurkiem przy straganie, skrzyni i punkcie odbioru. Ja… jakoś nie mogę się oddalić.","Odszukam twoją przesyłkę."]]
const DELIVERY=[
	["Jest! Cała i zdrowa! Wiedziałem, że odpowiednie opakowanie to podstawa.","Komu miałeś ją dostarczyć?"],
	["Zaraz sprawdzę. Adresat… Barnaba, konstruktor i kurier.","Wiozłeś przesyłkę do samego siebie?"],
	["Przesyłka testowa. Chciałem sprawdzić, czy mój wynalazek jest bezpieczny.","I?"],
	["Wyniki są niejednoznaczne. O, zapasowe zawiasy! A pod nimi… instrukcja bezpiecznego lądowania.","Trochę późno na lekturę."],
	["Chyba pamiętam już wszystko. Ten trzask. Ciszę. Nikt po mnie nie przyszedł. A ja przez te wszystkie lata pilnowałem terminu…","Możemy jeszcze uratować twój wynalazek."],
	["Dajmy mu drugą szansę. Przynieś dwadzieścia sztuk drewna, trzy żywicznego, trzy grube futra i dziesięć odłamków metalu. Zawiasy już mamy.","Oddaję przesyłkę do rąk własnych."]]
const FAREWELL=[
	["Przez całe życie wierzyłem, że wystarczy odpowiednio mocno przywiązać człowiekowi skrzydła, żeby mógł wzbić się w powietrze.","Masz wszystko. Spróbuj jeszcze raz."],
	["Dopiero po śmierci zrozumiałem, że drewno, skóra i pióra to tylko połowa wynalazku. Druga połowa musi pochodzić z czegoś, czego nie da się kupić na targu.","Z duszy?"],
	["Właśnie. Chociaż na twoim miejscu zacząłbym od przeczytania instrukcji lądowania. Zabierz skrzydła. A ten rysunek pokaż Rucie, gdyby trzeba było zrobić następne.","Dziękuję, Barnabo. Koniec służby."]]

static func ready(u):
	for k in NEEDS:
		if C.exact_supply(u,k)<NEEDS[k]: return false
	return true

static func near(u,point):
	if u.barnaba==DONE: return -1
	for i in POINTS.size():
		if i and (u.barnaba!=SEARCH or u.clues & (1<<i)): continue
		if point.distance_to(POINTS[i])<2.45: return i
	return -1

static func stage_title(u):
	return "Przesyłka do rąk własnych" if u.barnaba==HUNT and C.PARCEL in u.bag else STAGES[u.barnaba]

static func goal(u):
	match u.barnaba:
		SEARCH:
			var left=[]
			for i in range(1,SITES.size()):
				if not u.clues & (1<<i): left.append(SITES[i])
			return "Przeszukaj • "+", ".join(left)
		HUNT: return "Wróć z przesyłką do Barnaby." if C.PARCEL in u.bag else "Odzyskaj przesyłkę od Martwego Listonosza na rynku."
		REPAIR: return "Wróć do Barnaby przy wraku." if ready(u) else "Zgromadź materiały do naprawy skrzydeł."
	return "Porozmawiaj z duchem przy torbie."

static func dialogue(u):
	if u.barnaba==INTRO: return MEETING
	if u.barnaba==HUNT and C.PARCEL in u.bag: return DELIVERY
	if u.barnaba==REPAIR and ready(u): return FAREWELL
	return [[["","","Sprawdź jeszcze ślady na rynku. Wiatr był naprawdę silny.","Listonosz z tą paczką krąży na południowy wschód od fontanny. Poznasz go po czapce.","Żywiczne drewno uszczelni płótno, a grube futro osłoni ramiona przed uprzężą."][u.barnaba],"Wracam na rynek."]]
