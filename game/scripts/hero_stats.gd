extends RefCounted
const Realm=preload("res://scripts/realm.gd")
const C=Realm.C
const Effects=preload("res://scripts/status_effects.gd")
const Icon=preload("res://scripts/atlas_style.gd").Sign

static func decimal(value):
	return ("%.2f"%value).trim_suffix("0").trim_suffix("0").trim_suffix(".").replace(".",",")

static func add_source(parts,key,source,value):
	if not value: return
	if not parts.has(key): parts[key]=[]
	parts[key].append("%s    %s%s"%[source,"+" if value>0 else "",decimal(value)])

# The authoritative totals come from the snapshot. Use the same component
# definitions as the server to explain their contributions.
static func sources(s,ranks,t):
	var parts={}
	for slot in s.gear.size():
		var item=s.gear[slot]
		if not item: continue
		var attrs=C.attributes(item,ranks[slot])
		for key in attrs:
			add_source(parts,key,C.title(item,ranks[slot]),attrs[key])
	for binding in C.Equipment.active(s).values():
		for key in binding.item.stats:
			add_source(parts,key,binding.item.title,binding.item.stats[key])
	for egg in C.active_eggs(s.gear,s.eggs):
		if not egg: continue
		var title=C.visible_title(s.imprints,egg)
		if egg==C.EMPTY_EGG: add_source(parts,"health",title,C.EMPTY_EGG_HP)
		for j in 4:
			add_source(parts,["damage","armor","speed","health"][j],title,C.belt_stat([egg],j+1))
	if s.orb:
		add_source(parts,C.ORBS[s.orb].keys()[0],C.title(s.orb,0),C.gem_value(s.orb,s.orb_xp))
	add_source(parts,"armor",C.PASSIVES[s.passive],-t.sacrifice)
	if s.get("brake",0.)>0:
		add_source(parts,"armor",C.Skills.BRAKE.title,t.armor_delta)
		add_source(parts,"speed",C.Skills.BRAKE.title,C.Skills.BRAKE.speed)
	if s.get("judgment",0.)>0:
		for key in ["speed","movement","crit"]:
			add_source(parts,key,C.Skills.JUDGMENT.title,C.Skills.JUDGMENT[key])
	add_source(parts,"damage","Poziom postaci",s.level-1)
	add_source(parts,"health","Poziom postaci",8*(s.level-1))
	return parts

static func explain(parts,key,base,total):
	var lines=PackedStringArray([base])
	lines.append_array(parts.get(key,[]))
	lines.append("Łącznie    "+str(total))
	return "\n".join(lines)

# A section declares its column and visible rows. Each row has an icon,
# caption, value and explanation. No pixel coordinates depend on a stat.
static func sections(s):
	var ranks=s.ranks.slice(s.bag.size())
	var brake=s.get("brake",0.)
	var t=C.build_stats(s.gear,ranks,s.level,s.orb,s.passive,s.orb_xp,s.eggs,brake,s)
	var parts=sources(s,ranks,t)
	var basics=[
		[Icon.HEART,"Zdrowie","%d / %d"%[s.hp,s.maxhp],explain(parts,"health","Podstawa    120 HP",str(s.maxhp)+" HP")],
		[Icon.ENERGY,"Wytrzymałość","%d / 100"%roundi(s.sp),"Zapas na ataki, sprint, unik i blok. Odnawia się po krótkim odpoczynku."],
		[Icon.LEAF,"Najedzenie",C.points(s.satiety)+"%","%s • regeneracja poza walką wynosi %s%% maksymalnego HP na sekundę."%[C.fullness(s.satiety),decimal(C.regen(s.satiety))]]]
	var breath=s.aura>0 and s.support==1
	basics.append([Icon.DROP,"Odnowa zdrowia",decimal(C.regen(s.satiety)*s.maxhp/100.)+" HP/s","Po odpoczynku • "+C.fullness(s.satiety)+" • "+decimal(C.regen(s.satiety))+"% maksymalnego zdrowia na sekundę."])
	basics.append([Icon.WIND,"Odnowa WYT","22 WYT/s" if breath else "11 WYT/s","Po wysiłku odzyskujesz 11 WYT/s."+("\nDrugi oddech podwaja regenerację." if breath else "")])
	var offense=[]
	var weapon=s.gear[0]
	if weapon:
		var q=s.quality[s.bag.size()]
		var interval=C.interval(weapon,t.speed)
		var bounds=C.damage_range(weapon,s.power,1,false,q)
		var low=bounds.x+floori(t.extra)
		var high=bounds.y+ceili(t.extra)
		var power=explain(parts,"damage","Siła dodana do obrażeń broni",s.power)
		var hit=C.title(weapon,ranks[0])+"    "+C.span(weapon,0,q)+"\n"+power
		if t.extra: hit+="\n"+C.PASSIVES[s.passive]+"    śr. +"+decimal(t.extra)
		if s.fervor>0: hit+="\nZapał bojowy    +%d%%"%C.SPECIALS[C.FERVOR].bonus
		if brake>0: hit+="\n%s    +%d%%"%[C.Skills.BRAKE.title,C.Skills.BRAKE.bonus]
		var span="%d–%d"%[Realm.modified_damage(low,false,s.fervor,brake),Realm.modified_damage(high,false,s.fervor,brake)]
		var dps=0.
		var fraction=t.extra-floorf(t.extra)
		# Average the individually rounded rolls, including fractional passive damage.
		for roll in range(low,bounds.y+floori(t.extra)+1):
			dps+=lerpf(Realm.modified_damage(roll,false,s.fervor,brake),Realm.modified_damage(roll+1,false,s.fervor,brake),fraction)
		dps/=interval*(bounds.y-bounds.x+1)
		offense=[
			[Icon.BLADE,"Broń",C.span(weapon,0,q),C.title(weapon,ranks[0])+" • obrażenia broni z uwzględnieniem jakości przed premiami."],
			[Icon.STAR,"Premia do ataku","+"+str(s.power),power],
			[Icon.BLADE,"Pierwszy cios",span,hit+"\nPrzed krytykiem, premiami warunkowymi i obroną celu."],
			[Icon.DAMAGE,"Obrażenia / s",decimal(dps),"Średnia pierwszego ciosu podzielona przez odstęp między atakami. Bez serii, krytyków i premii zależnych od trafienia."],
			[Icon.CLOCK,"Odstęp ataków",decimal(interval)+" s",explain(parts,"speed","Broń    "+decimal(C.interval(weapon))+" s\nPremie do szybkości ataku (%)",decimal(1./interval)+" ataku/s")],
			[Icon.ENERGY,"Koszt ataku",str(C.WEAPONS[weapon][4])+" WYT","Podstawowy zamach • "+C.title(weapon,ranks[0])],
			[Icon.RANGE,"Zasięg",decimal(C.WEAPONS[weapon][1])+" m","Zasięg podstawowego ataku bronią • "+C.title(weapon,ranks[0])]]
	offense.append([Icon.TARGET,"Szansa na krytyk",str(s.crit)+"%",explain(parts,"crit","Podstawa    6% • premie w pp.",str(s.crit)+"%")])
	var critical=Realm.modified_damage(100,true,0,0.,s.get("judgment",0.))/100.
	var crit_tip="Mnożnik obrażeń trafienia krytycznego przed dodatkowymi efektami."
	if s.get("judgment",0.)>0: crit_tip+="\n%s    +%d%%"%[C.Skills.JUDGMENT.title,C.Skills.JUDGMENT.critical_damage]
	if 82 in C.active_eggs(s.gear,s.eggs):
		critical*=1.+C.ECHO_TRAITS[82][2]*.01
		crit_tip+="\n"+C.echo_description(82)
	offense.append([Icon.CRIT,"Cios krytyczny","×"+decimal(critical),crit_tip])
	var armor=s.armor
	var state=s.get("instinct",{})
	if state.get("shell",0)>s.now and C.imprint(2,false) in C.active_eggs(s.gear,s.eggs):
		armor+=state.plates
		add_source(parts,"armor",C.TRAITS[2][0],state.plates)
	var defense=[
		[Icon.SHIELD,"Pancerz",decimal(armor),explain(parts,"armor","Zmniejsza obrażenia ciosu o stałą wartość, do minimum 1. Wynik trafienia jest zaokrąglany.",decimal(armor))],
		[Icon.DODGE,"Koszt uniku",str(C.Skills.dodge_cost(s.pathway))+" WYT",C.Skills.DODGE.requires.format(C.Skills.DODGE)]]
	if s.reduction: defense.append([Icon.ARMOR,"Blok tarczą",str(s.reduction)+"%",explain(parts,"block","Redukcja przy osłonie od przodu",str(s.reduction)+"%")])
	if s.aura>0 and s.support==0: defense.append([Icon.EFFECT,"Redukcja",str(C.SUPPORT[0].bonus)+"%",C.SUPPORT[0].title+" • po uwzględnieniu pancerza."])
	var speed=100.+s.movement_bonus
	var factor=C.movement_factor(s)
	if factor!=1.:
		add_source(parts,"movement","Cechy jaj",speed*(factor-1.))
		speed*=factor
	if s.slow>0:
		add_source(parts,"movement",Effects.TIMED.slow.title,speed*(C.Threat.SLOW_FACTOR-1.))
		speed*=C.Threat.SLOW_FACTOR
	var mobility=[
		[Icon.BOOT,"Szybkość ruchu",decimal(speed)+"%",explain(parts,"movement","Podstawa    100% • zmiany w pp.",decimal(speed)+"%")+"\nMarsz "+decimal(4.*speed/100.)+" m/s • sprint "+decimal(7.*speed/100.)+" m/s. Bez bloku i uniku."],
		[Icon.WIND,"Koszt sprintu",str(s.sprint_cost)+" WYT/s",explain(parts,"sprint","Podstawa    11 WYT/s\nOszczędność wytrzymałości",str(s.sprint_cost)+" WYT/s")]]
	var bonuses=[]
	if s.passive:
		bonuses.append([Icon.STAR,C.PASSIVES[s.passive],"+"+decimal(t.rate)+" DPS",C.PASSIVES[s.passive]+" • średnio +"+decimal(t.extra)+" na cios."])
	if s.orb: bonuses.append([Icon.GEM,C.title(s.orb,0),"Poz. "+str(C.gem_level(s.orb_xp)),C.title(s.orb,0)+"\n"+C.gem_text(s.orb,s.orb_xp)])
	for egg in C.active_eggs(s.gear,s.eggs):
		if not egg or C.sealed(s.imprints,egg): continue
		var title=C.title(egg,0)
		var text=C.detail(egg,0)
		if egg in C.effect_owner: title=C.imprint_name(egg)
		if egg in C.ECHO_TRAITS: title=C.ECHO_TRAITS[egg][0]
		bonuses.append([Icon.FEATHER,title,"Jajo",text])
	var effects=[]
	for lane in Effects.rows_for(s):
		for effect in lane:
			var count="×%d  "%effect.stacks if effect.stacks else ""
			effects.append([Icon.EFFECT,effect.title,count+(Effects.long_time(effect.time) if effect.time>=60 else "%d s"%ceili(effect.time)),effect.tip])
	return [[0,"Kondycja",basics],[0,"Obrona",defense],[0,"Mobilność",mobility],[1,"Ofensywa",offense],[1,"Premie",bonuses],[1,"Aktywne efekty",effects]]
