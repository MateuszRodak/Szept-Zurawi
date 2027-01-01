extends RefCounted

const Gear=preload("res://scripts/equipment.gd")
var mounts={}
var models={}
var effects={}
var preview=false

func socket(actor,slot):
	if not mounts.has(slot):
		var anchor=Gear.SOCKETS[slot]
		mounts[slot]=actor.socket(anchor[0],anchor[1])
	return mounts[slot]

func dress(actor,gear):
	for slot in Gear.SOCKETS:
		var id=gear[slot] if slot<gear.size() else 0
		var old=models.get(slot)
		if old and old.get_meta("equipment_id")==id: continue
		if old:
			old.hide()
			old.queue_free()
			models.erase(slot)
		if id and Gear.attachments.has(id):
			var scene=Gear.attachments[id].scene
			var model=(load(scene) if scene is String else scene).instantiate()
			model.set_meta("equipment_id",id)
			socket(actor,slot).add_child(model)
			models[slot]=model

# Controllers survive refreshes and finish their own particles on expiry.
func animate(actor,dt,speed,attack,windup,follow,standing):
	var state=actor.goal
	for model in models.values():
		if model.has_method("rest_pose"): model.rest_pose(dt,speed)
	var active=Gear.active(state)
	for slot in active:
		var binding=active[slot]
		if not effects.has(binding.item.id):
			var fx=load(binding.item.controller).new()
			fx.mount(actor,socket(actor,slot),binding,preview)
			effects[binding.item.id]=fx
	for id in effects:
		var fx=effects[id]
		var slot=fx.binding.item.slot
		var left=Gear.remaining(fx.binding,state) if active.get(slot)==fx.binding else 0.
		if left or fx.is_finishing():
			fx.bind_model(models.get(slot) if left else null)
			fx.update(actor,dt,left,state[21],speed,attack,windup,follow,standing,state[24])
