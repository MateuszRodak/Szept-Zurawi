extends RefCounted

const SLOTS=["Broń","Kaftan","Tarcza","Głowa","Dłonie","Stopy","Nogi","Pas","Pierścień","Naszyjnik","Peleryna"]
const TIER=["Zwykły","Niezwykły","Rzadki","Epicki","Legendarny"]
# name, slot, level, grade, price, effect, source
const D=[
["Sakiewka",-1,1,0,0,"",""],
["Kord kuriera",0,1,0,12,"Równy rytm • 2,45 m","Start"],
["Kaftan gońca",1,1,0,18,"Pancerz +2","Mirost"],
["Ostrze świtu",0,4,2,86,"Atak +4 • 2,6 m","Ruta"],
["Płaszcz mgły",10,5,2,94,"+18 HP • ochrona przed ruinami","Ruiny / Iwo"],
["Kieł żurawia",0,6,4,320,"Atak +6 • 2,7 m","Dziedzictwo 0.3"],
["Dwuręczny Przełom",0,4,1,68,"Atak +9 • 3 m • bez tarczy","Ruta"],
["Sztylet zwiadowcy",0,2,0,24,"Szybkie pchnięcia • 1,95 m","Ruta / goblin"],
["Topór tarniny",0,3,1,47,"Atak +5 • łamie gardę","Ruta / goblin"],
["Puklerz przewoźnika",2,2,1,26,"Umożliwia blok • redukcja 72%","Ruta"],
["Hełm wartownika",3,4,1,45,"Pancerz +2","Ruta / ruiny"],
["Rękawice poczty",4,2,0,16,"Atak +1","Ruta / goblin"],
["Buty tropiciela",5,2,0,19,"Sprint tańszy o 4 WYT/s","Iwo"],
["Spodnie szlaku",6,2,0,20,"Pancerz +1","Iwo"],
["Pas wędrowca",7,1,0,16,"+12 HP","Iwo"],
["Sygnet z fosy",8,3,1,38,"Krytyk +2 pp.","Iwo / ruiny"],
["Serce doliny",9,5,2,72,"+24 HP","Iwo / ruiny"],
["Napar Malwy",-1,1,0,7,"Przywraca 40 HP • 15 s","Żelis • Iwo • goblin • Malwa"],
["Chleb z ziarnem",-1,1,0,4,"Odnawia 45 WYT • 15 s","Iwo"],
["Wilcza skóra",-2,1,0,12,"Składnik rękawic i pasa u Ruty","Wilk"],
["Ostry kieł",-2,1,0,9,"Towar • ozdoby pasów","Wilk"],
["Surowe mięso",-2,1,0,6,"Towar dla karczmarzy","Wilk"],
["Srebrne futro",-2,2,1,32,"Towar • cenny podszerstek","Wilk"],
["Odłamki metalu",-2,1,0,16,"Towar dla kuźni Ruty","Goblin / ruiny"],
["Fragment kości",-2,1,0,11,"Towar • rzeźbione guziki","Ruiny"],
["Kryształ mgły",-2,3,1,39,"Napar Malwy lub naszyjnik Ruty","Ruiny"],
["List bez adresu",-3,1,0,0,"Zapytaj Mirosta o adresata","Poczta"],
["Pióro z pieczęcią",-3,1,1,0,"Dostarcz Mirostowi na plac","Strażnik ruin"]]
const SHOP={1:[7,9,11,8,6,10,3],2:[17,18,14,12,13,15,16,4]}
# damage offset, reach, interval, windup, stamina
const WEAPONS={1:[0,2.45,.8,.25,7],3:[4,2.6,.8,.26,7],5:[6,2.7,.8,.24,7],6:[9,3.,1.12,.52,11],7:[-4,1.95,.58,.16,5],8:[5,2.35,.96,.4,9]}
const XP=[0,100,260,480,750,1100]
static func level(xp):
	var result=1
	while result<XP.size() and xp>=XP[result]: result+=1
	return result
static func price(k):
	return int(D[k][4]/3)
static func stack(k):
	return 20 if D[k][1] in [-1,-2] else 1
static func file(k,ext):
	return "res://assets/items/i%02d."%k+ext
static func roll(kind):
	var items=[]
	var odds=[{19:.35,20:.18,21:.2,22:.05},{19:.25,23:.18,17:.08},{24:.35,23:.22,25:.15}][kind]
	for k in odds:
		if randf()<odds[k]: items.append([k,2 if k==23 and randf()<.3 else 1])
	var die=randf()
	if kind==1:
		if die<.002: items.append([3,1])
		elif die<.017: items.append([8,1])
		elif die<.077: items.append([[7,11].pick_random(),1])
	if kind==2:
		if die<.005: items.append([[4,16].pick_random(),1])
		elif die<.035: items.append([[10,15].pick_random(),1])
		elif die<.115: items.append([11,1])
	return items
