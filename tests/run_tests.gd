extends Node
var g
var failures=0
func check(ok,what):
	if not ok:
		printerr("FAIL ",what)
		failures+=1
func _ready():
	call_deferred("run")
func run():
	g=preload("res://scenes/main.tscn").instantiate()
	g.test=true
	add_child(g)
	for action in TouchControls.KEYS+["next"]: check(InputMap.has_action(action),action)
	preload("res://tests/geometry.gd").new().analyze(self)
	for id in SceneRouter.ROOMS:
		var m=MapData.new(id)
		for line in m.rows: check(line.length()*64==m.width,id)
		for c in ["P",">"]: check("".join(m.rows).count(c)==1,id+c)
	g.begin()
	g.film.finish()
	for i in [0,1,2]:
		var e=InputEventScreenTouch.new()
		e.pressed=true
		e.index=i
		e.position=g.pad.centers[i+1]
		g.pad.feed(e)
	check(Input.is_action_pressed("right") and Input.is_action_pressed("jump") and Input.is_action_pressed("sword"),"three touches")
	var drag=InputEventScreenDrag.new()
	drag.position=g.pad.centers[0]
	g.pad.feed(drag)
	check(Input.is_action_pressed("left") and not Input.is_action_pressed("right"),"slide")
	g.screen("pause")
	for action in TouchControls.KEYS: check(not Input.is_action_pressed(action),"release")
	g.screen("play")
	for d in 4:
		var counts=[0,0,0,0]
		var dark=0
		var gems=0
		var blossoms=0
		var lights=0
		for id in SceneRouter.ROOMS:
			var m=MapData.new(id)
			for i in m.items:
				if i.kind in Monsters.STATS and int(i.args[1])<=d:
					counts[int(id[0])-2]+=1
					if i.args.size()>2 and int(i.args[2])<=d: dark+=1
				if i.kind=="*": gems+=1
				if i.kind=="+" and (i.args.size()==1 or int(i.args[1])>=d): blossoms+=1
				if i.kind=="L" and not (d==3 and id in ["4.4","5.4"]): lights+=1
		check(counts==[[9,6,9,6],[11,9,14,9],[14,11,17,12],[16,13,22,15]][d],str(counts))
		check(dark==[0,0,4,8][d],"umbral "+str(dark))
		check(gems==60,"gems "+str(gems))
		check(blossoms==[12,9,6,4][d],"blooms "+str(blossoms))
		check(lights==[8,8,8,6][d],"lanterns")
	await preload("res://tests/walk.gd").new().run(self,g)
	check(g.mode=="demo_complete","route")
	g.screen("play")
	var arena=preload("res://tests/arena.gd").new()
	arena.run(self,g)
	arena.free()
	preload("res://tests/story.gd").new().run(self,g)
	preload("res://tests/audio.gd").new().run(self)
	print("PASS • route, encounters, timing, touch, story, save and audio" if not failures else "FAIL "+str(failures))
	get_tree().quit(1 if failures else 0)
