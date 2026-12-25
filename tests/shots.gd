extends Node
var g
var prefix
func _ready(): call_deferred("run")
func snap(key):
	g.camera.force_update_scroll()
	g.queue_redraw()
	g.menu.queue_redraw()
	for j in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(prefix+key+".png")
	print("Captured ",key)
func run():
	g=preload("res://scenes/main.tscn").instantiate()
	add_child(g)
	SaveGame.skip=true
	Engine.max_fps=0
	g.set_physics_process(false)
	var folder=OS.get_environment("ASTERFALL_GALLERY")
	if folder=="": folder=ProjectSettings.globalize_path("user://screenshots")
	DirAccess.make_dir_recursive_absolute(folder)
	prefix=folder.path_join(str(get_window().size.x)+"_")
	for page in ["title","difficulty","options","pause","controls","touch","demo_complete"]:
		g.screen(page)
		await snap(page)
	g.begin()
	g.film.finish()
	g.film.start([0],"start")
	g.screen("dialogue")
	await snap("dialogue")
	g.film.finish()
	g.pad.touch=true
	GameState.magic=true
	GameState.dash=true
	for id in ["1.1","2.2","3.2","3.7","4.6","4.7","5.4","6.1","7.2"]:
		g.enter(id)
		if g.mode=="dialogue": g.film.finish()
		g.objects.step(0.01)
		if g.boss:
			g.boss.move=Guardian.MOVES[g.boss.kind][0]
			g.boss.warn(g.hero.position)
		g.banner=0
		g.hero.immune=0
		g.hero.queue_redraw()
		g.menu.queue_redraw()
		g.pad.queue_redraw()
		await snap(id)
	AudioManager.shutdown()
	await get_tree().create_timer(0.25).timeout
	get_tree().quit()
