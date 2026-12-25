class_name Foe
extends Node2D
var game
var kind
var key
var umbral=false
var stats
var d
var hp
var full
var state="asleep"
var t=0.0
var total=0.0
var home:Vector2
var aim:Vector2
var origin:Vector2
var side=-1
var limits=Vector2.ZERO
var flash=0.0
var cracked=0.0
var shield=false
var links=[]
var follow=false
var blink=false
var speed
var boss=false
var radius=34
var marked=[]
var hit_once=false
var forced=false
var anim=0.0

func setup(g,item):
	game=g
	d=GameState.d
	kind=item.kind
	key=item.key
	home=item.p
	stats=Monsters.STATS[kind]
	umbral=item.args.size()>2 and d>=int(item.args[2])
	hp=stats[0][d]+int(umbral)
	full=hp
	speed=B.SPEED_MOD[d]
	position=home
	limits=Vector2(24,g.room.width-24)
	for s in g.room.solids:
		if s.box.has_point(home) and s.box.position.y==home.y:
			limits=Vector2(s.box.position.x+22,s.box.end.x-22)
	if kind=="bat": position.y-=156
	if kind in ["wisp","hex"]: position.y-=42
	if kind in ["rock","hound","sentinel"]: radius=43

func change(next,seconds):
	state=next
	total=seconds
	t=seconds

func step(dt):
	if state=="defeated": return
	anim+=dt
	flash-=dt
	cracked-=dt
	queue_redraw()
	if not game.on_screen(position):
		state="asleep"
		return
	var hero=game.hero.position
	var dx=hero.x-position.x
	t-=dt
	match state:
		"asleep":
			change("patrol",0.35)
			if kind=="hex": AudioManager.play_sfx("hexlantern_hum")
		"patrol","chase":
			if kind=="hex":
				position.y=home.y-40+sin(anim*3)*16
				return
			if abs(dx)>440 and not forced:
				travel(sign(home.x+sin(anim)*65-position.x)*stats[3]*0.36*dt)
				return
			side=1 if dx>0 else -1
			if kind=="shade" and d==3 and not blink and abs(dx)<180:
				position.x=clampf(hero.x+side*96,limits.x,limits.y)
				side*=-1
				blink=true
			if (forced or (abs(dx)<=stats[2] and abs(hero.y-home.y)<210)) and t<=0 and game.can_attack():
				warn(hero)
			elif not forced:
				state="chase"
				if abs(dx)>stats[2]*0.8 or kind=="wisp":
					travel(side*dt*stats[3]*speed*(-1 if kind=="wisp" and abs(dx)<290 else 1))
		"warn":
			if kind=="cap" and fmod(sqrt(maxf(t,0))*6,1.0)<dt*5: AudioManager.play_sfx("blastcap_beep")
			if t<=0: strike()
		"strike":
			attack(dt)
			if state=="strike" and t<=0:
				if not follow and ((d>=2 and kind in ["thorn","sentinel","burrow","hound"]) or (d==3 and kind=="soot")):
					follow=true
					if umbral and kind=="thorn": travel(-side*85)
					change("chase",0.12)
				else:
					follow=false
					change("open",stats[4]*B.OPEN[d])
		"open","hurt":
			if kind=="bat": position.y=move_toward(position.y,home.y-156,dt*145)
			if t<=0: change("chase",0.08)

func travel(dx):
	position.x=clampf(position.x+dx,limits.x,limits.y)

func warn(hero):
	aim=hero
	origin=position
	marked=[hero.x]
	if kind=="pod" and d>=2:
		marked.append(hero.x+200)
		if d==3: marked.append(hero.x-200)
	change("warn",B.warn(stats[1],d))
	AudioManager.play_sfx(Monsters.SOUND.get(kind,"warning_heavy" if stats[5] else "warning_light"))

func strike():
	hit_once=false
	change("strike",{"bat":0.42,"thorn":0.23,"soot":0.36,"hound":576.0/560/speed}.get(kind,0.16))
	var p=position-Vector2(0,40)
	match kind:
		"pod":
			for x in marked: game.shots.lob(p,Vector2(x,aim.y-10),speed)
		"wisp":
			var v=p.direction_to(aim-Vector2(0,40))*220*speed
			for angle in ([-0.29,0,0.29] if umbral else [0]): game.shots.add(p,v.rotated(angle),"orb",4)
			if d==3: game.shots.add(p,v,"orb",4,0.5)
		"rock":
			if d==3 or umbral: game.shots.add(position-Vector2(0,14),Vector2(side*310*speed,0),"wave",2)
			if umbral: game.shots.add(position-Vector2(0,14),Vector2(side*310*speed,0),"wave",2,0.68)
		"cap":
			game.blast(position,self)
			if d==3:
				for x in [-74,0,74]: game.shots.add(position+Vector2(x,-12),Vector2.ZERO,"fire",1)
			defeat()

func attack(dt):
	var f=clampf(1-t/total,0,1)
	var reach=38
	var height=65
	match kind:
		"pod","wisp": return
		"bat":
			position=origin.lerp(aim,f)
			if t<=0 and d==3: game.shots.add(position-Vector2(0,24),Vector2.ZERO,"spore",0.8)
		"thorn": travel(side*96*dt/total)
		"soot":
			travel(side*100*dt/total)
			position.y=home.y-54*sin(PI*f)
		"hound":
			travel(side*560*speed*dt)
			if umbral and int(t*20)!=int((t+dt)*20): game.shots.add(position-Vector2(0,9),Vector2.ZERO,"fire",1)
			if position.x in [limits.x,limits.y]: t=0
		"rock": reach=96
		"sentinel":
			reach=160
			if follow: height=26
		"shade": reach=128
		"burrow": height=116
	var delta=game.hero.position-position
	if not hit_once and delta.x*side>=-42 and delta.x*side<reach+24 and delta.y>-height and delta.y<78:
		game.hero.hurt(stats[5],side)
		hit_once=true

func damage(amount,bolt=false,blast=false):
	if state=="defeated" or forced: return false
	var front=(game.hero.position.x-position.x)*side>0
	var guard=front and state!="open" and (kind=="sentinel" and state!="warn" or kind=="rock" and cracked<=0 and not bolt)
	if shield or (not blast and (guard or (kind in ["shade","burrow"] and state in ["patrol","chase","asleep"] and not bolt and cracked<=0))):
		game.fx(position,"sword_blocked")
		return false
	if bolt and kind in ["rock","shade"]: cracked=2 if kind=="rock" else 1.5
	hp-=amount
	flash=0.08
	if kind!="pod": travel(-side*7)
	game.fx(position-Vector2(0,36),"enemy_hurt")
	if hp<=0:
		if kind=="cap":
			forced=true
			if state!="warn": change("chase",0)
		else: defeat()
	elif kind in Monsters.INTERRUPT and state!="strike": change("hurt",0.28)
	return true

func defeat():
	change("defeated",0)
	GameState.beaten.append(key)
	game.fx(position,"enemy_defeat")
	hide()

func _draw():
	if game.test: return
	Beasts.new(self).paint(self)
