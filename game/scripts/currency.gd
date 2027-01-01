extends RefCounted

const MARK="[coin]"
const ICON=preload("res://assets/hud/coin.svg")

static func draw(canvas,font,text,x,y,size,color,width):
	var chunks=text.split(MARK)
	var length=(chunks.size()-1)*size
	for chunk in chunks: length+=font.get_string_size(chunk,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	if width>0: x+=round((width-length)*.5)
	for i in chunks.size():
		if i:
			canvas.draw_texture_rect(ICON,Rect2(x,y-round(size*.83),size,size),false)
			x+=size
		canvas.draw_string(font,Vector2(x,y),chunks[i],HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
		x+=font.get_string_size(chunks[i],HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

static func on_button(button,title,amount):
	button.text=title+"  "+str(amount)
	button.icon=ICON
	button.icon_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	button.add_theme_constant_override("icon_max_width",18)
