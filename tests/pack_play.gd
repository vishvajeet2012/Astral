extends SceneTree
var fail=0
func check(ok,label):
	if not ok:
		printerr("FAIL ",label)
		fail=1
func _initialize(): call_deferred("run")
func wait(n):
	for i in n: await process_frame
func run():
	var g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	root.get_node("SaveGame").skip=true
	var state=root.get_node("GameState")
	await wait(3)
	for index in [0,1]:
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=true
		e.position=g.get_viewport().get_screen_transform()*g.menu.boxes[index].get_center()
		Input.parse_input_event(e)
		await wait(2)
		e=e.duplicate()
		e.pressed=false
		Input.parse_input_event(e)
		await wait(2)
	check(g.mode=="film","title mouse")
	if fail:
		quit(1)
		return
	g.film.finish()
	await wait(6)
	g.hero.warp(g.room.finish)
	await wait(5)
	check(g.room.id=="1.2","exit")
	g.enter("1.5")
	g.hero.warp(g.room.finish)
	await wait(40)
	check(g.room.id=="2.1" and g.mode=="play","area fade")
	g.hero.warp(Vector2(765,704))
	Input.action_press("sword")
	await wait(90)
	Input.action_release("sword")
	check(g.foes[0].state=="defeated","held combo")
	state.magic=true
	g.enter("3.7")
	g.hero.warp(Vector2(805,704))
	Input.action_press("sword")
	await wait(267)
	Input.action_release("sword")
	check(g.boss.hp<g.boss.full,"boss damaged by sword during opening")
	print("Rendered pack ", "PASS" if fail==0 else "FAIL", " Warden HP ",g.boss.hp)
	root.get_node("AudioManager").shutdown()
	await wait(14)
	quit(fail)
