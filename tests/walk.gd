extends RefCounted
# Takeoff columns. Dashes fire near the apex.
const JUMPS={
"1.2":[8,22],"1.3":[7,15,23],"2.1":[24],"2.2":[9,14,19,34],"2.3":[18,23],
"2.4":[9,14,20,26],"2.5":[28,36],"2.7":[12,27,48],"3.1":[28,37],"3.3":[21,29],
"3.4":[],"3.5":[21,34],"3.6":[13,18,23,27],"4.1":[20,27],"4.2":[22],
"4.3":[6,11,17],"4.5":[5,27],"4.6":[11,18,35,42],"4.8":[14],"4.9":[14,29,49,64,79,98],
"5.3":[22],"5.5":[6,11,19,24],"5.6":[13,32,42],"7.1":[7,12,19,29,34,42,49],"7.2":[10,17]}
func action(key,yes):
	if yes and not Input.is_action_pressed(key): Input.action_press(key)
	elif not yes and Input.is_action_pressed(key): Input.action_release(key)

func run(suite,g):
	g.peaceful=true
	var tree=g.get_tree()
	for id in SceneRouter.ROOMS:
		g.enter(id)
		var h=g.hero
		var jumps=JUMPS.get(id,[]).duplicate()
		var held=0
		var elapsed=0
		var dash=false
		var puzzle=0
		var best=0.0
		while g.mode=="play" and g.room.id==id and elapsed<2100:
			await tree.physics_frame
			if g.room.id!=id: break
			var x=h.position.x/64
			elapsed+=1
			best=maxf(x,best)
			if elapsed>best*13+380: break
			var moving=true
			var shoot=false
			if id=="3.2" and x>=10 and g.objects.switches<2:
				moving=false
				puzzle+=1
				if puzzle==32: held=36
				shoot=puzzle in [2,44,53]
			if id=="3.6" and x>=7 and x<12 and g.objects.tide<=0:
				shoot=elapsed%10==0
				moving=false
			if id=="4.3" and x>13 and x<14 and h.position.y>910: moving=false
			if not jumps.is_empty() and x>=jumps[0]+0.55 and h.is_on_floor() and held<=0:
				var take=jumps.pop_front()
				dash=(id=="4.8" or id=="4.9" and take in [29,79] or id=="7.1" and take==29)
				held=36
			if h.is_on_wall() and h.is_on_floor() and held<=0 and id!="3.2": held=36
			action("jump",held>0)
			action("dash",dash and held==16)
			action("sword",id=="1.4")
			action("magic",shoot)
			action("right",moving)
			held-=1
		for k in TouchControls.KEYS: action(k,false)
		suite.check(g.room.id!=id or g.mode=="demo_complete",id+" physics "+str(h.position)+" best "+str(best))
		if id=="2.5": suite.check(GameState.magic,"Spark")
		if id=="4.7": GameState.dash=true
		if id=="3.2": suite.check(puzzle>35,"switches")
	g.peaceful=false
