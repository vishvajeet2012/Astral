extends Node
var bad=0
var g
func verify(ok,label):
	if not ok:
		printerr("FAIL ",label)
		bad+=1
func key(code,down):
	var e=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=down
	Input.parse_input_event(e)
	await get_tree().physics_frame
	await get_tree().physics_frame

func _ready(): call_deferred("run")
func run():
	SaveGame.path="user://session-check.cfg"
	g=preload("res://scenes/main.tscn").instantiate()
	g.test=true
	add_child(g)
	SaveGame.skip=false
	if "--write" in OS.get_cmdline_user_args():
		await key(KEY_ENTER,true)
		await key(KEY_ENTER,false)
		verify(g.mode=="difficulty","new game via Enter")
		await key(KEY_ENTER,true)
		await key(KEY_ENTER,false)
		verify(g.mode=="film","default Normal")
		await key(KEY_ESCAPE,true)
		await key(KEY_ESCAPE,false)
		verify(g.mode=="play" and g.room.id=="1.1","skip")
		await key(KEY_D,true)
		await key(KEY_SPACE,true)
		for i in 18: await get_tree().physics_frame
		verify(g.hero.position.x>150 and g.hero.position.y<590,"D and Space")
		await key(KEY_SPACE,false)
		await key(KEY_D,false)
		await key(KEY_ESCAPE,true)
		await key(KEY_ESCAPE,false)
		verify(g.mode=="pause","pause")
		await key(KEY_ESCAPE,true)
		await key(KEY_ESCAPE,false)
		verify(g.mode=="play","resume")
		g.enter("2.5")
		g.hero.warp(Vector2(352,704))
		for i in 6: await get_tree().physics_frame
		var touch=InputEventScreenTouch.new()
		touch.position=g.pad.centers[1]
		touch.pressed=true
		g.pad.feed(touch)
		g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		verify(g.mode=="pause" and not Input.is_action_pressed("right"),"focus loss")
		verify(GameState.lantern!="","checkpoint lit")
	else:
		verify("Continue" in g.menu.items,"Continue present")
		g.menu.select_item("Continue")
		verify(g.room and g.room.id=="2.5" and g.hero.position.x==352,"cold load")
		g.screen("demo_complete")
		g.menu.select_item("Restart")
		verify(g.mode=="difficulty","Restart")
		g.screen("demo_complete")
		g.menu.select_item("Return to Title")
		verify(g.mode=="title","Return to Title")
		DirAccess.remove_absolute(SaveGame.path)
	print("PASS session" if not bad else "FAIL session")
	get_tree().quit(bad)
