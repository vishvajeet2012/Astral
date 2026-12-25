class_name Interface
extends Node2D
var game
var items=[]
var boxes=[]
var chosen=0
var parent_page="title"
var t=0.0
var drag=-1
var recent=false
var motion=0
var data={}
var stamp=0.0
const SLIDERS={"Music":["Music",0,1],"SFX":["SFX",0,1],"Ambience":["Ambience",0,1],"Screen shake":["shake",0,1],"Button size":["size",0.8,1.4],"Visibility":["opacity",0.2,1]}
const BOOLS={"Mute music":"muteMusic","Mute SFX":"muteSFX","Mute ambience":"muteAmbience","Vibration":"vibration","Swap hands":"flip","Show on PC":"touch","Auto-attack":"auto"}
func _process(dt):
	if game.test: return
	t+=dt
	queue_redraw()
	if game.mode=="play": game.pad.queue_redraw()

func sync():
	var o=GameState.options
	var p=game.pad
	p.layout=o.layout
	p.opacity=o.opacity
	p.factor=o.size
	p.flip=o.flip
	p.arrange()
	Input.emulate_touch_from_mouse=o.touch or p.editing
	Engine.max_fps=[30,60,0][clampi(o.fps,0,2)] if not game.test else 0
	AudioManager.mix()

func build():
	var page=game.mode
	chosen=0
	drag=-1
	items=Words.MENU.get(page,[]).duplicate()
	var pad=game.pad
	pad.editing=page=="layout"
	pad.visible=page=="play" or pad.editing
	if pad.editing:
		pad.touch=true
		pad.enabled=range(8)
	if page=="difficulty": chosen=GameState.d if parent_page=="pause" else 1
	if page=="title":
		parent_page="title"
		data=SaveGame.read_run()
		if not data.is_empty(): items.insert(1,"Continue")
		if OS.has_feature("mobile"): items.erase("Quit")
	if page=="pause": parent_page="pause"
	if page=="touch" and OS.has_feature("mobile"): items.erase("Show on PC")
	sync()
	arrange()
	queue_redraw()

func arrange():
	boxes=[]
	var v=game.view
	var cx=v.x/2
	var top=(v.y-720)/2
	for i in items.size():
		var r=Rect2(cx-212,top+172+i*65,424,55)
		match game.mode:
			"title": r=Rect2(v.x*0.268-185,top+332+i*65,370,55)
			"difficulty":
				r=Rect2(cx-586+i*298,top+186,278,300) if i!=4 else Rect2(cx-165,top+562,330,56)
			"controls": r=Rect2(cx-165,top+609,330,56)
			"demo_complete","blessing","restart": r=Rect2(cx-198,top+460+i*68,396,56)
			"options","touch":
				var row=top+116+(10-items.size())*26+i*54
				r=Rect2(cx-336,row,672,49)
			"layout": r=Rect2(cx-225+i*232,top+121,218,55)
		boxes.append(r)

func value(k):
	var o=GameState.options
	if k in SLIDERS: return str(roundi(o[SLIDERS[k][0]]*100))+"%"
	if k in BOOLS: return "On" if o[BOOLS[k]] else "Off"
	if k=="Frame rate": return ["30","60","Max"][o.fps]
	return ""

func adjust(k,dir,x=-1.0):
	var o=GameState.options
	if k in SLIDERS:
		var v=SLIDERS[k]
		var r=boxes[chosen]
		var u=clampf((x-r.position.x-305)/240,0,1)
		o[v[0]]=snappedf(lerpf(v[1],v[2],u) if x>=0 else clampf(o[v[0]]+dir*0.05,v[1],v[2]),0.01)
	elif k in BOOLS: o[BOOLS[k]]=not o[BOOLS[k]]
	elif k=="Frame rate": o.fps=posmod(o.fps+dir,3)
	sync()
	SaveGame.options(true)

func back():
	AudioManager.play_sfx("ui_back")
	match game.mode:
		"layout":
			game.pad.clear()
			SaveGame.options(true)
			game.screen("touch")
		"touch": game.screen("options")
		"pause","blessing": game.screen("play")
		"demo_complete": game.screen("title")
		"title": return
		_: game.screen(parent_page)

func select_item(k):
	AudioManager.play_sfx("ui_confirm")
	var mode=game.mode
	match k:
		"New Game","Difficulty": game.screen("difficulty")
		"Continue":
			GameState.snapshot=data.duplicate(true)
			GameState.restore(data)
			game.screen("play")
			game.enter(GameState.point)
		"Options","Controls": game.screen(k.to_lower())
		"Touch controls": game.screen("touch")
		"Edit layout": game.screen("layout")
		"Reset":
			game.pad.layout.clear()
			game.pad.arrange()
		"Resume","Decline": game.screen("play")
		"Restart from lantern": game.retry()
		"Restart demo": game.screen("restart")
		"Restart":
			parent_page="title"
			game.screen("difficulty")
		"Return to Title":
			SaveGame.write_run()
			game.screen("title")
		"Accept":
			GameState.blessing=2
			GameState.hp=GameState.maximum()
			game.screen("play")
		"Done","Back","Cancel": back()
		"Quit":
			AudioManager.shutdown()
			await get_tree().create_timer(0.15).timeout
			get_tree().quit()
		_:
			if mode=="difficulty":
				var d=Words.LEVELS.find(k)
				if parent_page=="pause":
					GameState.d=d
					GameState.lowest=mini(GameState.lowest,d)
					if d>=2: GameState.blessing=0
					game.retry()
					SaveGame.write_run()
				else: game.begin(d)
			else: adjust(k,1)

func feed(e):
	if items.is_empty(): return
	if e.is_action_pressed("pause") or e.is_action_pressed("ui_cancel"):
		back()
		return
	if e.is_action_pressed("ui_accept") or e.is_action_pressed("next"):
		select_item(items[chosen])
		return
	var d=int(e.is_action_pressed("ui_right"))-int(e.is_action_pressed("ui_left"))
	var vertical=int(e.is_action_pressed("ui_down"))-int(e.is_action_pressed("ui_up"))
	if e is InputEventJoypadMotion:
		if abs(e.axis_value)<0.4: motion=0
		if motion or abs(e.axis_value)<0.65: return
		motion=1
	if d or vertical:
		if d and value(items[chosen])!="": adjust(items[chosen],d)
		else: chosen=posmod(chosen+d+vertical,items.size())
		AudioManager.play_sfx("ui_move")
	if e is InputEventMouse or e is InputEventScreenTouch or e is InputEventScreenDrag:
		if e is InputEventMouse and (e.device==-1 or Input.emulate_touch_from_mouse): return
		var pressed=e is InputEventScreenTouch or e is InputEventMouseButton
		if pressed and not e.pressed:
			drag=-1
			if game.pad.editing: game.pad.feed(e)
			return
		if drag>=0:
			adjust(items[drag],0,e.position.x)
			return
		for i in boxes.size():
			if boxes[i].has_point(e.position):
				chosen=i
				if pressed:
					if items[i] in SLIDERS:
						drag=i
						adjust(items[i],0,e.position.x)
					else: select_item(items[i])
				return
		if game.pad.editing: game.pad.feed(e)

func _draw():
	if not game.test:
		var a=Screens.new(self)
		a.paint(self)
		a.flush()
