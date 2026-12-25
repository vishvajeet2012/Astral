class_name Story
extends RefCounted
var g
var lines=[]
var index=0
var elapsed=0.0
var clip=""
var skip=0.0
var holding=false
var cooldown=0.0

func start(sequence,film=""):
	if g.peaceful: return
	clip=film
	lines=sequence
	index=0
	elapsed=0
	skip=0
	holding=false
	cooldown=0.22
	g.screen("film" if film!="" else "dialogue")

func input(e):
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if not e.pressed:
			holding=false
			skip=0
		elif e.position.x>g.view.x-200 and e.position.y<110: holding=true
		elif cooldown<=0: advance()
	elif e.is_action_pressed("pause"): finish()
	elif e.is_action_pressed("next") and cooldown<=0: advance()

func step(dt):
	cooldown-=dt
	elapsed+=dt
	if holding:
		skip+=dt
		if skip>=0.6: finish()
	if g.mode=="film" and elapsed>=(18 if clip=="start" else 10): advance()
	elif g.mode=="dialogue" and clip!="" and elapsed>5.2: advance()
	elif g.mode=="tease" and elapsed>3.2: finish()

func advance():
	if g.mode=="film": g.screen("dialogue")
	elif g.mode=="tease": finish()
	else:
		index+=1
		if index>=lines.size():
			if clip=="end": g.screen("tease")
			else: finish()
	cooldown=0.15
	elapsed=0
	AudioManager.play_sfx("dialogue_tick")

func finish():
	if clip=="end":
		GameState.options.scarf=GameState.lowest
		SaveGame.options(true)
		g.screen("demo_complete")
	else:
		g.screen("play")
		g.wait_input=2
		if clip=="start":
			g.enter("1.1")
			GameState.save_at("1.1")
	holding=false

func event(i):
	if g.peaceful or i.key in GameState.flags: return
	match i.kind:
		"talk": start([15])
		"mural": start([5])
		"claws": start([8])
		"L":
			if g.room.id=="4.8": start([7])
		"ember":
			if g.boss and not g.boss.forced: return
			GameState.ember=true
			g.fx(i.p,"ember_pickup",6)
			g.fx(i.p,"ember_recovered")
			i.off=true
			g.objective=12
			g.banner=4
			start([11])
		"beacon":
			if not GameState.ember: return
			g.fx(i.p,"beacon_lit")
			AudioManager.play_music("ending_theme")
			start([13,14],"end")
	GameState.flags.append(i.key)
