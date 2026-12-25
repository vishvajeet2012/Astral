class_name Backdrop
extends CanvasLayer
var parts=[]
var area=0
var sky
func _ready():
	layer=-4
	for j in 5:
		var part=Parallax2D.new()
		part.ignore_camera_scroll=true
		var sprite=Sprite2D.new()
		sprite.centered=false
		sprite.region_enabled=true
		sprite.region_filter_clip_enabled=true
		sprite.region_rect=Rect2(1440*(j%2),810*floori(j/2.0),1440,810)
		part.add_child(sprite)
		add_child(part)
		parts.append(part)
func load_area(id,view):
	if area!=id:
		area=id
		sky=load("res://art/area%d.webp"%id)
	for part in parts:
		var sprite=part.get_child(0)
		sprite.texture=sky
		sprite.scale=Vector2(view.x/1440,view.y/810)
		part.repeat_size=Vector2(view.x,0)
		sprite.modulate=Color(0.64,0.47,0.92) if GameState.d==3 else Color.WHITE
		if part==parts[4]: part.z_index=3
func scroll(cam,view):
	for i in parts.size():
		parts[i].scroll_offset=Vector2(-(cam.x-view.x*0.5)*[0.018,0.07,0.18,0.33,0.6][i],0)
