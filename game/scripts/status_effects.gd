extends RefCounted

# Presentation only. The server owns all timers, hit counts and damage.
const C=preload("res://scripts/catalog.gd")
const T=C.Threat
static var TIMED={
	"bleed":{"negative":true,"title":"Krwawienie","icon":"bleed","interval":T.BLEED_INTERVAL,
		"tip":"Tracisz %d HP co %s s. Ugryzienie odnawia krwawienie."%[T.BLEED_DAMAGE,str(T.BLEED_INTERVAL).trim_suffix(".0").replace(".",",")]},
	"slow":{"negative":true,"title":"Podcięcie","icon":"slow",
		"tip":"Prędkość ruchu spada o %d%%."%roundi(100*(1.-T.SLOW_FACTOR))},
	"broken":{"negative":true,"title":"Przełamana garda","icon":"broken",
		"tip":"Nie możesz blokować ani używać umiejętności."}
}
const STACKED={
	"rush":{"profile":1,"count":"hits"},
	"shell":{"profile":2,"count":"plates"}
}

static func long_time(seconds):
	var whole=ceili(seconds)
	return "%d:%02d"%[whole/60,whole%60]

static func add(rows,spec,time,tip,stacks=0):
	if time<=0: return
	var row=1 if spec.get("negative",false) else 0
	rows[row].append({"icon":spec.icon,"title":spec.title,"time":time,"tip":tip,"stacks":stacks})

static func rows_for(s):
	var rows=[[],[]]
	if s.hp<=0: return rows
	for key in TIMED:
		var spec=TIMED[key]
		var state=s.get(key,0.)
		var stacks=0
		if state is Dictionary:
			stacks=state.get("stacks",0)
			# Remaining damage pulses are not separate applications.
			state=state.time+(state.get("left",1)-1)*spec.get("interval",0.)
		add(rows,spec,state,spec.tip,stacks)
	if s.get("judgment",0.)>0:
		add(rows,C.Skills.JUDGMENT,s.judgment,C.Skills.effect(C.Skills.JUDGMENT))
	if s.get("brake",0.)>0:
		add(rows,C.Skills.BRAKE,s.brake,C.Skills.effect(C.Skills.BRAKE))
	if s.fervor>0:
		var ability=C.SPECIALS[C.FERVOR]
		add(rows,ability,s.fervor,"Zadajesz o %d%% więcej obrażeń."%ability.bonus)
	if s.aura>0 and s.support>=0:
		add(rows,C.SUPPORT[s.support],s.aura,C.support_description(s.support))
	var equipped=C.active_eggs(s.gear,s.eggs)
	for key in STACKED:
		var state=s.get("instinct",{})
		if state.get(key,0.)<=s.now: continue
		var effect=STACKED[key]
		if C.imprint(effect.profile,false) not in equipped: continue
		var trait_data=C.TRAITS[effect.profile]
		add(rows,{"title":trait_data[0],"icon":C.ECHOES[effect.profile]},state[key]-s.now,trait_data[1],state[effect.count])
	for egg in [80,86]:
		if egg not in equipped: continue
		var time=s.claw-8. if egg==80 else s.riposte
		add(rows,{"title":C.ECHO_TRAITS[egg][0],"icon":egg},time,C.echo_description(egg))
	return rows
