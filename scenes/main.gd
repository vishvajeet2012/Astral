extends Node2D
const Route=preload("res://scenes/world/route.gd")
var mode="title"
var room:MapData
var hero=Courier.new()
var pad=TouchControls.new()
var ground=Node2D.new()
var camera=Camera2D.new()
var hud=CanvasLayer.new()
var menu=Interface.new()
var bg=Backdrop.new()
var motes=Motes.new()
var shake=0.0
var world=Node2D.new()
var view:Vector2
var clock=0.0
var area_label=0.0
var slow=0.0
var test=false
var peaceful=false
var objects=Objects.new()

func _ready():
	if "--check-maps" in OS.get_cmdline_user_args():
		test=true
		SceneRouter.verify_pack.call_deferred(self)
	film.g=self
	SaveGame.skip=test
	AudioManager.silent_test=test or DisplayServer.get_name()=="headless"
	SaveGame.options()
	pad.game=self
	menu.game=self
	add_child(bg)
	add_child(world)
	world.add_child(motes)
	motes.z_index=8
	world.add_child(ground)
	ground.z_index=-1
	ground.draw.connect(func():
		if room and not test: Valley.new(ground).ground(self)
	)
	world.add_child(hero)
	hero.game=self
	shots.game=self
	world.add_child(shots)
	camera.process_callback=Camera2D.CAMERA2D_PROCESS_PHYSICS
	world.add_child(camera)
	add_child(hud)
	hud.add_child(pad)
	hud.add_child(menu)
	resize()
	get_viewport().size_changed.connect(resize)
	screen("title")

func resize():
	view=get_viewport_rect().size
	pad.arrange()
	menu.arrange()
	if room and not test: bg.load_area(int(room.id[0]),view)

func screen(which):
	mode=which
	AudioManager.paused=which=="pause"
	AudioManager.talking=which=="dialogue"
	AudioManager.mix()
	pad.clear()
	world.visible=mode in ["play","dialogue","pause","death","layout"]
	bg.visible=world.visible
	queue_redraw()
	if which=="play": wait_input=2
	if which=="title": AudioManager.play_music("title_theme")
	menu.build()

func begin(level=1):
	if mode=="pause":
		screen("play")
		return
	GameState.start(level)
	banner=4.0
	area_label=0
	freeze=0
	intro_seen.clear()
	if peaceful:
		enter("1.1")
		screen("play")
	else:
		enter("1.1")
		film.start([0,1,2,3],"start")

func enter(id):
	motes.sparks.clear()
	motes.queue_redraw()
	if id=="end":
		screen("demo_complete")
		return
	for e in foes: e.free()
	foes.clear()
	shots.reset()
	if room and room.id[0]!=id[0] and mode=="play" and not peaceful and id!=GameState.point: GameState.save_at(id)
	room=MapData.new(id)
	for c in ground.get_children(): c.free()
	for s in room.solids: block(s.box,s.thin)
	block(Rect2(-64,-1024,64,4000))
	block(Rect2(room.width,-1024,64,4000))
	hero.facing=1
	hero.warp(room.start+Vector2(64,0))
	if not test: bg.load_area(int(id[0]),view)
	ground.queue_redraw()
	objects.setup(self)
	AudioManager.area(id)
	Route.place_boss(self)
	camera.position=focus_point()
	camera.reset_physics_interpolation()
	if not test: bg.scroll(camera.position,view)
	queue_redraw()

func block(rect,thin=false):
	var body=StaticBody2D.new()
	var shape=CollisionShape2D.new()
	shape.shape=RectangleShape2D.new()
	shape.shape.size=rect.size
	shape.one_way_collision=thin
	body.position=rect.get_center()
	body.add_child(shape)
	ground.add_child(body)
	return body

func focus_point():
	if room.width==1280: return Vector2(640,room.start.y-view.y*0.13)
	return Vector2(clampf(hero.position.x+128*hero.facing,view.x/2,maxf(view.x/2,room.width-view.x/2)),hero.position.y-view.y*0.13)

func _input(e):
	if e is InputEventKey or e is InputEventJoypadButton or e is InputEventJoypadMotion and abs(e.axis_value)>0.5: pad.touch=false
	if e is InputEventScreenTouch: pad.touch=true
	if mode in ["film","dialogue","tease"]:
		film.input(e)
		get_viewport().set_input_as_handled()
	elif mode=="play":
		if e is InputEventMouseButton and e.pressed and not Input.emulate_touch_from_mouse and e.position.distance_to(pad.centers[7])<=56: screen("pause")
		else: pad.feed(e)
	elif mode!="death": menu.feed(e)

func _notification(what):
	if not is_node_ready(): return
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		SaveGame.write_run()
		AudioManager.shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		if mode=="play": screen("pause")
		SaveGame.write_run()
		pad.clear()
		for key in TouchControls.KEYS: Input.action_release(key)
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if mode=="play": screen("pause")
		elif mode in ["film","tease","dialogue"]: film.finish()
		else: menu.back()


func _physics_process(dt):
	if mode in ["film","dialogue","tease"]:
		film.step(dt)
		return
	if wait_input>0:
		wait_input-=1
		return
	if Input.is_action_just_pressed("pause") and mode=="play":
		screen("pause")
		return
	if mode=="death":
		death_time-=dt
		if death_time<=0:
			retry()
			if GameState.retries==4 and GameState.d<=1: screen("blessing")
		return
	if freeze>0:
		freeze-=dt
		return
	if mode!="play": return
	area_label-=dt
	if slow>0:
		slow-=dt
		dt*=0.45
	clock+=dt
	GameState.time+=dt
	objects.step(dt)
	if mode!="play": return
	Route.combat(self,dt)
	if mode!="play": return
	hero.step(dt)
	queue_redraw()
	camera.position=camera.position.lerp(focus_point(),0.1)
	if not test:
		bg.scroll(camera.position,view)
		motes.step(dt)
		shake=move_toward(shake,0,dt*35)
		camera.offset=Vector2.RIGHT.rotated(randf()*TAU)*shake*GameState.options.shake
	Route.advance(self,dt)

func _draw():
	if room and not test and world.visible: Valley.new(self).show_world(self)

var foes=[]
var shots=Shots.new()
var death_time=0.0
var freeze=0.0
func on_screen(p):
	return abs(p.x-camera.position.x)<view.x*0.5-32 and abs(p.y-camera.position.y)<view.y*0.5

func spawn(item):
	var e=Foe.new()
	e.setup(self,item)
	world.add_child(e)
	foes.append(e)
	return e

func can_attack():
	var count=0
	for e in foes:
		if e.state in ["warn","strike"]: count+=1
	return count<B.LIMIT[GameState.d]

func blast(p,source): Route.blast(self,p,source)
func victory(kind): Route.victory(self,kind)
func fx(_p,key,power=0):
	AudioManager.play_sfx(key)
	if not test:
		motes.burst(_p,power)
		shake=maxf(power,shake)
		if power and OS.has_feature("mobile") and GameState.options.vibration: Input.vibrate_handheld(60 if key=="boss_slam" else 35 if key=="hurt" else 15)
	if power: freeze=maxf(freeze,0.09 if key=="sword_hit" and power>=5 else 0.05)
	if key=="boss_defeat": slow=0.26

func die():
	GameState.deaths+=1
	GameState.retries+=1
	death_time=1.05
	mode="death"
	hero.queue_redraw()
	pad.clear()
	AudioManager.play_sfx("death")
	AudioManager.play_sfx("defeat")

func retry():
	GameState.reload()
	screen("play")
	enter(GameState.point)

func strike_object(p,bolt): return objects.hit(p,bolt)
var boss
var film=Story.new()
var wait_input=0
var dust=-INF
var objective=4
var banner=4.0
var intro_seen=[]
func story(item): film.event(item)
