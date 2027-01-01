extends RefCounted

const NAME_RANGE=2.9
const OFFER_RANGE=14.
const READY_RANGE=25.
const READY_SCALE=1.6
const PULSE=.045
const BOB=.044
const FREQUENCY=3.1
const SMALL=.004
const CLAIM=Color("82ee94")
const OFFER=preload("res://assets/hud/order_new.svg")
const READY=preload("res://assets/hud/order_ready.svg")

static func wave(time):
	return sin(time*FREQUENCY)

static func badge(parent,texture):
	var icon=Sprite3D.new()
	icon.texture=texture
	icon.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	icon.shaded=false
	icon.visible=false
	parent.add_child(icon)
	return icon

static func setup(model):
	var tag=model.get_meta("tag")
	tag.visibility_range_end=0
	model.set_meta("badges",[])
	model.set_meta("scroll",badge(model,OFFER))

# All offsets are in the billboard plane. Counter the villager's idle sway.
static func display(model,distance,origin_y,marks,order,colors,labels,time):
	var tag=model.get_meta("tag")
	var anchor=origin_y-model.position.y+2.42
	tag.position.y=anchor
	var scroll=model.get_meta("scroll")
	scroll.visible=not order.is_empty() and (order.ready or tag.text!="")
	var completed=[]
	var offers=[]
	var badges=model.get_meta("badges")
	for icon in badges: icon.hide()
	for i in marks.size():
		if i>=badges.size(): badges.append(badge(model,OFFER))
		var icon=badges[i]
		icon.modulate=marks[i][0]
		icon.show()
		if marks[i][1]: completed.append(icon)
		else: offers.append(icon)
	if scroll.visible:
		scroll.modulate=CLAIM if order.ready else colors[order.tier-1]
		if order.ready:
			completed.append(scroll)
		else:
			var font=tag.font if tag.font else ThemeDB.fallback_font
			var width=font.get_string_size(tag.text,HORIZONTAL_ALIGNMENT_LEFT,-1,tag.font_size).x*tag.pixel_size
			scroll.texture=OFFER
			scroll.pixel_size=SMALL
			scroll.position.y=anchor
			scroll.no_depth_test=false
			scroll.offset=Vector2(width*.5/SMALL+42,0)
			labels.append(scroll)
	# Turn-ins come first. Reserve the full animated width even at minimum pulse.
	var row=completed+offers
	var base=clampf(distance*.00065,.005,.009)
	var animated=wave(time)
	var pitch=base*74.
	if not completed.is_empty():
		if scroll in completed: pitch=clampf(distance*.0007,.006,.010)*74.
		pitch*=READY_SCALE
	for j in row.size():
		var icon=row[j]
		var ready=j<completed.size()
		var pixels=clampf(distance*.0007,.006,.010) if icon==scroll else base
		if ready: pixels*=READY_SCALE
		icon.texture=READY if ready else OFFER
		icon.no_depth_test=ready
		icon.pixel_size=pixels*(1.+PULSE*animated if ready else 1.)
		icon.position.y=anchor
		var x=(j-(row.size()-1)*.5)*pitch
		var y=(.32 if tag.text!="" else .02)+pixels*34.
		if ready: y+=BOB*animated
		icon.offset=Vector2(x,y)/icon.pixel_size
		labels.append(icon)
