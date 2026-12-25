extends Node
func _ready():
	call_deferred("run")
func run():
	var g=preload("res://scenes/main.tscn").instantiate()
	add_child(g)
	SaveGame.skip=true
	GameState.start(3)
	GameState.magic=true
	g.screen("play")
	g.pad.touch=true
	g.enter("4.6")
	g.hero.warp(Vector2(3220,704))
	g.camera.position=g.focus_point()
	g.camera.reset_physics_interpolation()
	g.hero.immune=100.0
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for j in 15: await get_tree().process_frame
	var low=0
	var total=0
	var calls=0
	var start=Time.get_ticks_usec()
	var frames=120
	for i in frames:
		await get_tree().process_frame
		var stamp=Time.get_ticks_usec()
		var dt=stamp-start
		total+=dt
		low=maxi(low,dt)
		start=stamp
		calls=maxi(calls,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	print("Nightmare 4.6 | %s | %d frames | mean %.2f ms | worst %.2f ms | max calls %d"%[RenderingServer.get_video_adapter_name(),frames,total/1000.0/frames,low/1000.0,calls])
	AudioManager.shutdown()
	await get_tree().create_timer(0.25).timeout
	get_tree().quit()
