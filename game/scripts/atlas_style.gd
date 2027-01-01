extends RefCounted

# Local theme for illustrated sheets. Never replace the project's default theme.
const PAPER=Color("202624")
const IVORY=Color("2b3330")
const INK=Color("e8e5d9")
const FOREST=Color("91b69b")
const SAGE=Color("424d47")
const EARTH=Color("abb7ad")
const ACTIVE=Color("c4ddc8")
const TITLE=preload("res://assets/atlas/NotoSerif-Bold.ttf")
const TEXT=preload("res://assets/atlas/NotoSans-Regular.ttf")
const FIGURES=preload("res://assets/atlas/NotoSans-Bold.ttf")
const SIGNS=preload("res://assets/atlas/signs.svg")
enum Sign { HEART, ENERGY, LEAF, BLADE, CLOCK, TARGET, CRIT, SHIELD, ARMOR, FEATHER, BOOT, WIND, DODGE, GEM, DROP, RANGE, DAMAGE, STAR, BAG, EFFECT, PATH }

static func paper(color,radius=4,shadow=0):
	var style=StyleBoxFlat.new()
	style.bg_color=color
	style.set_corner_radius_all(radius)
	style.shadow_size=shadow
	style.shadow_color=Color("202e2940")
	style.shadow_offset=Vector2(1,3)
	return style

static func label(parent,text,font=TEXT,points=15,tint=INK):
	var node=Label.new()
	node.text=text
	node.add_theme_font_override("font",font)
	node.add_theme_font_size_override("font_size",points)
	node.add_theme_color_override("font_color",tint)
	node.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node

static func button(parent,text,action):
	var b=Button.new()
	b.text=text
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_override("font",FIGURES)
	b.add_theme_font_size_override("font_size",14)
	for state in ["normal","hover","pressed","disabled"]:
		var shade={"normal":IVORY,"hover":SAGE,"pressed":PAPER,"disabled":PAPER}[state]
		b.add_theme_stylebox_override(state,paper(shade,6))
		b.add_theme_color_override("font_"+("" if state=="normal" else state+"_")+"color",EARTH if state=="disabled" else FOREST if state=="normal" else ACTIVE)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

static func scroll(parent,rect):
	var pane=ScrollContainer.new()
	pane.position=rect.position
	pane.size=rect.size
	pane.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	pane.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	parent.add_child(pane)
	var bar=pane.get_v_scroll_bar()
	for key in ["scroll","grabber","grabber_hover","grabber_highlight","grabber_pressed"]:
		var skin=paper(PAPER if key=="scroll" else SAGE if key=="grabber" else FOREST)
		skin.content_margin_left=4
		skin.content_margin_top=6
		bar.add_theme_stylebox_override(key,skin)
	return pane

static func add_sign(parent,index):
	var node=TextureRect.new()
	var atlas=AtlasTexture.new()
	atlas.atlas=SIGNS
	atlas.region=Rect2(index*48,0,48,48)
	atlas.filter_clip=true
	node.texture=atlas
	node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	node.custom_minimum_size=Vector2(19,19)
	node.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)

static func heading(parent,title):
	var line=HBoxContainer.new()
	line.add_theme_constant_override("separation",10)
	parent.add_child(line)
	label(line,title,TITLE,19,FOREST)
	var rule=ColorRect.new()
	rule.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	rule.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	rule.custom_minimum_size.y=1
	rule.color=SAGE
	line.add_child(rule)

static func stat_line(parent,icon,title):
	var panel=PanelContainer.new()
	var on=paper(Color(FOREST,.16))
	var off=StyleBoxEmpty.new()
	panel.add_theme_stylebox_override("panel",off)
	panel.mouse_entered.connect(panel.add_theme_stylebox_override.bind("panel",on))
	panel.mouse_exited.connect(panel.add_theme_stylebox_override.bind("panel",off))
	panel.custom_minimum_size.y=29
	parent.add_child(panel)
	var row=HBoxContainer.new()
	row.mouse_filter=Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation",7)
	panel.add_child(row)
	add_sign(row,icon)
	var name_label=label(row,title)
	name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	var value=label(row,"",FIGURES)
	value.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	return [panel,value]
