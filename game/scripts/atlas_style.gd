extends RefCounted

# Shared atlas for native controls and immediate-mode HUD drawing.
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

const SELECTED=Color("385346")
const HOVER=Color("435b4c")
const VEIL=Color(PAPER,.95)
const SHADE=Color("101713")
const QUILL=preload("res://assets/atlas/quill.svg")
static var skins={}
static var shared: Theme

static func surface(color=PAPER):
	if not skins.has(color):
		var skin=paper(color,7,5 if color==PAPER else 0)
		skin.set_border_width_all(1)
		skin.border_color=FOREST if color==SELECTED else SAGE
		skins[color]=skin
	return skins[color]

static func tooltip():
	var skin=paper(IVORY,6,9)
	skin.set_content_margin_all(13)
	skin.border_width_left=3
	skin.border_color=FOREST
	return skin

static func control_box(color,border=SAGE):
	var skin=paper(color,5)
	skin.set_border_width_all(1)
	skin.border_color=border
	skin.content_margin_left=6
	skin.content_margin_right=6
	skin.content_margin_top=2
	skin.content_margin_bottom=2
	return skin

static func game_theme():
	if shared: return shared
	var t=Theme.new()
	t.default_font=TEXT
	t.default_font_size=15
	for kind in ["Label","Button","LineEdit","OptionButton","PopupMenu","TooltipLabel","ItemList","TabBar","TabContainer","CheckBox","RichTextLabel","Tree"]:
		t.set_color("font_color",kind,INK)
		t.set_color("font_disabled_color",kind,Color(EARTH,.68))
		t.set_color("font_hover_color",kind,ACTIVE)
		t.set_color("font_hover_pressed_color",kind,ACTIVE)
		t.set_color("font_pressed_color",kind,ACTIVE)
		t.set_color("font_selected_color",kind,ACTIVE)
		t.set_color("font_unselected_color",kind,EARTH)
	t.set_type_variation("AtlasPrimary","Button")
	t.set_type_variation("AtlasHeading","Label")
	t.set_type_variation("AtlasNote","Label")
	t.set_font("font","AtlasHeading",TITLE)
	t.set_font_size("font_size","AtlasHeading",19)
	t.set_color("font_color","AtlasHeading",FOREST)
	t.set_color("font_color","AtlasNote",EARTH)
	for kind in ["Button","AtlasPrimary","OptionButton"]:
		var primary=kind=="AtlasPrimary"
		t.set_font("font",kind,FIGURES)
		t.set_font_size("font_size",kind,17 if primary else 15)
		t.set_stylebox("normal",kind,control_box(SELECTED,FOREST) if primary else control_box(IVORY))
		t.set_stylebox("hover",kind,control_box(HOVER,ACTIVE))
		t.set_stylebox("pressed",kind,control_box(SELECTED,FOREST))
		t.set_stylebox("hover_pressed",kind,control_box(HOVER,ACTIVE))
		t.set_stylebox("disabled",kind,control_box(PAPER))
		t.set_stylebox("focus",kind,StyleBoxEmpty.new())
	for kind in ["Panel","PanelContainer","PopupPanel","PopupMenu","Window","TabContainer","ItemList","Tree"]:
		t.set_stylebox("panel",kind,surface())
	t.set_stylebox("panel","TooltipPanel",tooltip())
	t.set_stylebox("hover","PopupMenu",control_box(HOVER))
	t.set_stylebox("normal","LineEdit",control_box(SHADE))
	t.set_stylebox("focus","LineEdit",control_box(SHADE,FOREST))
	t.set_color("caret_color","LineEdit",ACTIVE)
	t.set_color("font_placeholder_color","LineEdit",EARTH)
	t.set_color("selection_color","LineEdit",SELECTED)
	for kind in ["HSeparator","VSeparator"]:
		t.set_stylebox("separator",kind,paper(SAGE,0))
		t.set_constant("separation",kind,1)
	for kind in ["TabBar","TabContainer"]:
		t.set_stylebox("tab_selected",kind,control_box(SELECTED,FOREST))
		t.set_stylebox("tab_unselected",kind,control_box(IVORY))
		t.set_stylebox("tab_hovered",kind,control_box(HOVER))
	for kind in ["ItemList","Tree"]:
		for state in ["selected","selected_focus","selected_focused","hovered"]:
			t.set_stylebox(state,kind,control_box(HOVER if state=="hovered" else SELECTED))
	for kind in ["VScrollBar","HScrollBar"]:
		for key in ["scroll","scroll_focus","grabber","grabber_highlight","grabber_pressed"]:
			var skin=paper(SHADE if key.begins_with("scroll") else EARTH if key=="grabber" else ACTIVE)
			skin.set_content_margin_all(4)
			t.set_stylebox(key,kind,skin)
	t.set_stylebox("background","ProgressBar",paper(SAGE))
	t.set_stylebox("fill","ProgressBar",paper(FOREST))
	shared=t
	return t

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
