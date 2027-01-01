extends RefCounted

# Slot numbers are persistent. Append new ones, never reorder.
const SATCHEL=11
const WINGS=12
const SLOTS=["Broń","Kaftan","Tarcza","Głowa","Dłonie","Stopy","Nogi","Pas","Pierścień","Naszyjnik","Peleryna","Sakwa","Skrzydła"]
const SOCKETS={WINGS:["Chest",Vector3(0,1.34,-.159)]}

# Physical items use their normal Catalog.D keys. A scene's origin is the
# socket in the rest pose. Keep its own materials and any animation player.
static var attachments={}

const Skills=preload("res://scripts/player_skills.gd")
const VERDICT={
	"id":"judgment_wings","slot":WINGS,"title":"Skrzydła Sądu Ostatecznego",
	"icon":"res://assets/hud/judgment_wings.svg",
	"flavor":"Nie wyrastają z ciała. Wyrastają z wyroku, który właśnie zapadł.",
	"stats":{},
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

static func active(state):
	var layers={}
	for binding in SOURCES:
		if remaining(binding,state)>0 and not layers.has(binding.item.slot):
			layers[binding.item.slot]=binding
	return layers

static func add_stats(result,state):
	for binding in active(state).values():
		# Only intrinsic bonuses. The source accounts for its own modifiers.
		for key in binding.item.stats:
			result[key]+=binding.item.stats[key]
