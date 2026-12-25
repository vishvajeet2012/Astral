class_name Guardian
extends Foe
const HP={"warden":[24,30,33,36],"brute":[36,48,52,56],"moss":[54,72,78,84]}
const MOVES={"warden":["sweep","columns"],"brute":["slam","rush"],"moss":["roots","jaw","spores"]}
const TIMING={"sweep":[0.75,1.3],"columns":[0.9,1.3],"slam":[0.85,1.2],"rush":[0.75,1.8],"rain":[1.0,1.2],"roots":[0.9,1.3],"jaw":[0.8,1.6],"spores":[1.0,1.2]}
var move=""
var cycle=0
var chain=0
var repeat=false
var echo=false
var phase=1
var music=false

func setup(g,item):
	boss=true
	game=g
	d=GameState.d
	kind=item.kind
	key=item.key
	home=item.p
	position=home
	full=HP[kind][d]
	hp=full
	radius=90 if kind=="moss" else 69
	speed=B.SPEED_MOD[d]
	change("intro",1.0 if GameState.retries else 2.5)
	AudioManager.play_music("silence")
	AudioManager.play_sfx("boss_roar")

func step(dt):
	flash-=dt
	anim+=dt
	queue_redraw()
	t-=dt
	match state:
		"defeated":
			if t<=0 and not forced:
				forced=true
				game.victory(kind)
		"intro","open","chase":
			if state=="chase" and kind=="warden" and abs(position.x-game.hero.position.x)>210:
				position.x=move_toward(position.x,game.hero.position.x,dt*180*speed)
			if t>0: return
			if state=="open":
				change("chase",0.42 if kind=="brute" and hp<full*0.4 else 1.1)
				return
			var list=MOVES[kind].duplicate()
			if d==3 and kind=="brute": list.append("rain")
			move=list[cycle%list.size()]
			cycle+=1
			warn(game.hero.position)
		"warn":
			if move=="columns" and d==3 and marked.size()<5 and t/total<1.0-marked.size()*0.18:
				marked.append(game.hero.position.x)
			if t<=0: strike()
		"strike":
			attack(dt)
			if t<=0: finish_move()
		"again":
			if t<=0: warn(game.hero.position)

func warn(hero):
	if not music:
		AudioManager.play_music("boss_mossjaw" if kind=="moss" else "boss_guardian")
		music=true
	AudioManager.play_sfx("boss_warning")
	side=1 if hero.x>position.x else -1
	if move in ["rush","jaw"] and position.x<150: side=1
	if move in ["rush","jaw"] and position.x>1130: side=-1
	marked=[]
	match move:
		"columns":
			marked=[hero.x] if d==3 else [hero.x-260,hero.x,hero.x+260]
		"roots":
			for x in range(32,1280,64):
				if (x>=256 and x<512) or (x>=832 and x<1088): continue
				marked.append(x)
		"spores": marked=[92,366,640,914,1188]
		"rain": marked=[180,480,780,1080]
	change("warn",B.warn(TIMING[move][0],d))

func strike():
	change("strike",0.31)
	hit_once=false
	match move:
		"rush","jaw":
			t=3
			AudioManager.play_sfx("boss_rush")
		"slam":
			for dir in [-1,1]:
				game.shots.add(position-Vector2(0,15),Vector2(dir*420*speed,0),"wave",3)
		"rain","spores":
			for x in marked: game.shots.add(Vector2(x,home.y-460),Vector2(0,(360 if move=="spores" else 590)*speed),"coal",1.5)
	if move not in ["rush","jaw"]: game.fx(position,"boss_slam",7)

func attack(dt):
	var delta=game.hero.position-position
	var hit=false
	match move:
		"rush","jaw":
			position.x+=side*dt*(620 if move=="rush" else 600)*maxf(speed,1)
			hit=abs(delta.x)<108 and delta.y>-96
			if position.x<92 or position.x>1188:
				t=0
				AudioManager.play_sfx("boss_stunned")
		"sweep": hit=delta.x*side>=-50 and delta.x*side<335 and delta.y>-43
		"columns","roots":
			for x in marked:
				if abs(x-game.hero.position.x)<49 and delta.y>-225: hit=true
	if hit and not hit_once:
		game.hero.hurt(true,side)
		hit_once=true

func finish_move():
	if d>=2 and not repeat and move in ["sweep","roots","slam"]:
		repeat=true
		change("again",0.12)
		return
	if d==3 and kind=="moss" and not echo:
		echo=true
		change("again",maxf(0.1,1.2-B.warn(TIMING[move][0],d)))
		return
	repeat=false
	echo=false
	chain+=1
	if kind=="moss" and chain<mini(phase,2 if not d else 3):
		change("chase",0.25)
	else:
		chain=0
		change("open",maxf(0.9,B.OPEN[d]*TIMING[move][1]))

func damage(amount,_bolt=false,_blast=false):
	if state!="open":
		if state!="defeated": game.fx(position,"sword_blocked")
		return false
	hp=maxi(0,hp-amount)
	flash=0.08
	game.fx(position-Vector2(0,60),"boss_hurt",3)
	var next_phase=1+int(hp<=full*2/3.0)+int(hp<=full/3.0)
	if next_phase>phase and kind=="moss": game.fx(position-Vector2(0,130),"wall_break",6)
	phase=next_phase
	if hp==0:
		change("defeated",1.65)
		GameState.beaten.append(key)
		game.shots.reset()
		game.fx(position,"boss_defeat",10)
		game.freeze=0.20
		AudioManager.play_music("silence")
	return true

func _draw():
	if game.test: return
	Beasts.new(self).paint(self)
