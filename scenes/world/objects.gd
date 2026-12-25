class_name Objects
extends RefCounted
var g
var h
var room
var moving=[]
var switches=0
var tide=0.0
var rock=0.0
var rock_x=0.0
var action=null
var hint=""
var hint_time=0.0
const MOVING=["bough","sink","lift","crucible","raft","root"]

func setup(game):
	g=game
	h=g.hero
	room=g.room
	switches=0
	moving=[]
	rock=2.0
	tide=0
	action=null
	hint=""
	hint_time=0
	for i in room.items:
		var k=i.kind
		if k in Monsters.STATS:
			if not g.peaceful and i.key not in GameState.beaten and int(i.args[1])<=GameState.d: g.spawn(i)
		elif k in MOVING:
			var w=320 if k in ["lift","crucible"] else 256
			i.body=g.block(Rect2(i.p-Vector2(w/2,0),Vector2(w,16)),true)
			i.base=i.body.position
			i.w=w
			moving.append(i)
		elif k in ["door","hay","crack"]:
			var y=128 if k=="crack" else 340
			i.body=g.block(Rect2(i.p-Vector2(25,y),Vector2(50,y)))
		elif k=="L":
			if GameState.d==3 and room.id in ["4.4","5.4"] and i.key!=GameState.lantern: i.off=true
			if i.key==GameState.lantern: h.warp(i.p)
		elif k=="+":
			i.off=i.args.size()>1 and GameState.d>int(i.args[1])
		elif k=="*": i.off=i.key in GameState.collected
		elif k=="spark": i.off=GameState.magic
		elif k=="edge": i.off=GameState.edge

func note(s,duration=3.0):
	hint=s
	hint_time=duration

func hit(p,bolt):
	for i in room.items:
		if i.off or i.p.distance_to(p+Vector2(0,32))>(50 if bolt else 84): continue
		match i.kind:
			"switch":
				if not bolt: continue
				i.off=true
				switches+=1
				g.fx(i.p,"switch_on")
				if switches==2:
					for door in room.items:
						if door.kind=="door":
							remove(door)
							g.fx(door.p,"door_open")
							g.camera.position.x=door.p.x-220
			"tide":
				if not bolt: continue
				tide=7.0
				g.fx(i.p,"switch_on")
			"keg":
				if not bolt: continue
				i.off=true
				g.blast(i.p,null)
			"hay":
				remove(i)
				g.fx(i.p,"wall_break")
			"dummy":
				if not bolt:
					note(str(h.combo+1),0.4)
					g.fx(i.p,"sword_hit")
			_: continue
		return true
	return false

func remove(i):
	i.off=true
	i.body.get_child(0).disabled=true

func platforms(dt):
	tide-=dt
	for i in moving:
		var foot=h.position-i.body.position
		var riding=abs(foot.x)<i.w/2+19 and abs(foot.y+8)<5 and h.velocity.y>=0
		var target=i.base
		match i.kind:
			"raft": target.y+=0 if tide>0 else 256
			"lift":
				if riding and i.t<=0 and h.position.x>=i.p.x-60:
					i.t=0.01
					AudioManager.play_sfx("lift_move")
				if i.t>0:
					i.t=maxf(0.001,fmod(i.t+dt,9))
					target.y-=384*clampf(minf(i.t/3,(9-i.t)/3),0,1)
			"sink","root":
				if riding or i.t>0: i.t+=dt
				if i.t>1: target.y+=330
				if i.t>3: i.t=0
			_:
				target.x+=sin(g.clock*2+i.p.x)*36
				target.y+=sin(g.clock*2)*21
		var dest=i.body.position.move_toward(target,dt*560)
		if riding:
			h.position+=dest-i.body.position
			h.position.y=dest.y-8.1
			h.velocity.y=0
		i.body.position=dest
	if room.id=="4.3" and h.position.x>520 and h.position.x<1450:
		rock-=dt
		if rock<=1 and rock+dt>1:
			rock_x=h.position.x
			g.fx(Vector2(rock_x,h.position.y),"rock_warning")
		if rock<=0:
			g.shots.add(Vector2(rock_x,h.position.y-345),Vector2(0,580),"coal",0.85)
			AudioManager.play_sfx("rock_fall")
			rock=2.5

func step(dt):
	platforms(dt)
	hint_time-=dt
	action=null
	for i in room.items:
		if i.off or i.kind in Monsters.STATS or abs(h.position.x-i.p.x)>180: continue
		var dx=abs(h.position.x-i.p.x)
		var dy=h.position.y-i.p.y
		var contact=dx<48 and dy>=-58 and dy<100
		match i.kind:
			"*":
				if contact:
					GameState.collected.append(i.key)
					i.off=true
					if GameState.collected.size()%20==0: GameState.hp+=1
					g.fx(i.p,"crystal_pickup")
			"+":
				if contact and GameState.hp<GameState.maximum():
					GameState.hp=mini(GameState.maximum(),GameState.hp+2)
					i.off=true
					g.fx(i.p,"blossom_heal")
			"L":
				if dx<55 and GameState.lantern!=i.key:
					GameState.save_at(room.id,i.key)
					g.fx(i.p,"lantern_lit")
					g.story(i)
			"spark","edge":
				if dx<54 and (i.kind=="spark" or contact):
					GameState.set("magic" if i.kind=="spark" else "edge",true)
					i.off=true
					g.fx(i.p,"ability_gained")
					note(Words.REWARDS[2 if i.kind=="spark" else 3])
			"secret":
				if dx<140 and abs(dy)<68 and room.id not in GameState.secrets:
					GameState.secrets.append(room.id)
					note(Words.REWARDS[4])
			"^":
				if dx<43 and dy>=-34 and h.dash<=0:
					var safe=h.safe
					if GameState.d>0: h.hurt(false,0)
					if safe.y>=i.p.y: safe=room.start+Vector2(80,0)
					h.warp(safe)
			"veil","steam":
				if dx<22:
					if h.dash<=0: h.hurt(false,0)
					elif i.t<=0:
						i.t=1
						g.fx(i.p,"veil_pass")
			"beacon","ember":
				if dx<120 and (i.kind!="ember" or not g.boss or g.boss.forced): action=i
			"talk","mural","claws":
				if dx<80: g.story(i)
			_:
				if i.kind in Words.TIPS and dx<179: note(Words.tip(i.kind,g.pad.touch),1.9)
	if action and Input.is_action_just_pressed("interact"): g.story(action)
	g.pad.enabled=[0,1,2,3,7]
	if GameState.magic: g.pad.enabled.append(4)
	if GameState.dash: g.pad.enabled.append(5)
	if action: g.pad.enabled.append(6)
