extends Node
const ROOMS = ["1.1", "1.2", "1.3", "1.4", "1.5", "2.1", "2.2", "2.3", "2.4", "2.5", "2.6", "2.7", "3.1", "3.2", "3.3", "3.4", "3.5", "3.6", "3.7", "4.1", "4.2", "4.3", "4.4", "4.5", "4.6", "4.7", "4.8", "4.9", "5.1", "5.2", "5.3", "5.4", "5.5", "5.6", "5.7", "6.1", "7.1", "7.2"]

func verify_pack(game):
	for id in ROOMS:
		if not FileAccess.file_exists("res://levels/"+id+".txt"):
			printerr("FAIL missing ",id)
			get_tree().quit(1)
			return
		game.enter(id)
		print("Loaded ",id,"  ",game.room.title)
	print("PASS packaged rooms ",ROOMS.size())
	get_tree().quit()

var files={}
var curtain:ColorRect
func map_text(id):
	if not files.has(id):
		files.clear()
		for key in ROOMS:
			if id[0]==key[0]:
				files[key]=FileAccess.get_file_as_string("res://levels/"+key+".txt")
	return files[id]

func cross_area(game,id):
	game.mode="travel"
	game.pad.clear()
	curtain=ColorRect.new()
	curtain.color=Color("080d21")
	curtain.size=game.view
	curtain.modulate.a=0.0
	game.hud.add_child(curtain)
	var fade=game.create_tween()
	fade.tween_property(curtain,"modulate:a",1.0,0.21)
	fade.tween_callback(func():
		game.mode="play"
		game.enter(id)
		game.area_label=2.5
		game.wait_input=12
	)
	fade.tween_property(curtain,"modulate:a",0.0,0.22)
	fade.tween_callback(curtain.queue_free)
