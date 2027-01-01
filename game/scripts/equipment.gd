extends RefCounted

# Slot numbers are persistent. Append new ones, never reorder.
const SATCHEL=11
const WINGS=12
const SLOTS=["Broń","Kaftan","Tarcza","Głowa","Dłonie","Stopy","Nogi","Pas","Pierścień","Naszyjnik","Peleryna","Sakwa","Skrzydła"]
const SOCKETS={WINGS:["Chest",Vector3(0,1.34,-.159)]}

# Physical items use their normal Catalog.D keys. A scene's origin is the
# socket in the rest pose. Keep its own materials and any animation player.
const COURIER=141
static var attachments={COURIER:{"type":"wings","scene":"res://courier_wings.tscn","icon":"res://assets/items/courier_wings.svg","stats":{"movement":5,"speed":3}}}

const Skills=preload("res://scripts/player_skills.gd")
const VERDICT={
	"id":"judgment_wings","slot":WINGS,"title":"Skrzydła Sądu Ostatecznego",
	"icon":"res://assets/hud/judgment_wings.svg",
	"flavor":"Nie wyrastają z ciała. Wyrastają z wyroku, który właśnie zapadł.",
	"stats":{},
	"carrier":{"slot":WINGS,"type":"wings","message":"Wymagane założone skrzydła."},
	"model":"res://scripts/judgment_wing.gd","controller":"res://scripts/judgment.gd",
	"overlay":"res://scripts/judgment_overlay.gdshader"
}
# The owner and observers already receive the authoritative source clock.
# Bindings are ordered by priority. A slot never contributes twice.
const SOURCES=[
	{"source":Skills.JUDGMENT,"clock":"judgment","snapshot":20,"item":VERDICT}
]

static func remaining(binding,state):
	if state is Array:
		return state[binding.snapshot] if binding.snapshot<state.size() else 0.
	return state.get(binding.clock,0.)

static func compatible(gear,rule):
	if gear.size()<=rule.slot: return false
	var spec=attachments.get(gear[rule.slot],{})
	if spec.get("type")!=rule.type: return false
	for key in rule.get("conditions",{}):
		if spec.get(key)!=rule.conditions[key]: return false
	return true

static func requirement(skill):
	for binding in SOURCES:
		if binding.source.id==skill: return binding.item.carrier
	return {}

static func reconcile(u):
	for binding in SOURCES:
		if remaining(binding,u)>0 and not compatible(u.gear,binding.item.carrier):
			u[binding.clock]=0.
			u[binding.clock+"_end"]=0.

static func active(state):
	var gear=state[14] if state is Array and state.size()>14 else ([] if state is Array else state.get("gear",[]))
	var layers={}
	for binding in SOURCES:
		if remaining(binding,state)>0 and compatible(gear,binding.item.carrier) and not layers.has(binding.item.slot):
			layers[binding.item.slot]=binding
	return layers

static func add_stats(result,state):
	for binding in active(state).values():
		# Only intrinsic bonuses. The source accounts for its own modifiers.
		for key in binding.item.stats:
			result[key]+=binding.item.stats[key]
