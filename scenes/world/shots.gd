class_name Shots
extends Node2D
var game
var active=[]
var pool=[]
func reset():
	pool.append_array(active)
	active.clear()
	queue_redraw()
func add(p,v,kind,time,delay=0.0):
	var s={} if pool.is_empty() else pool.pop_back()
	s.merge({"p":p,"v":v,"kind":kind,"time":time,"delay":delay,"gravity":0.0},true)
	active.append(s)
	return s

func lob(p,target,speed):
	var span=0.92/speed
	var s=add(p,(target-p)/span-Vector2(0,520*span),"seed",span)
	s.gravity=1040

func cast():
	var h=game.hero
	var p=h.position-Vector2(0,45)
	var dir=Vector2(h.facing,0)
	var best=B.RANGE
	var targets=[]
	for e in game.foes:
		if e.state!="defeated": targets.append(e.position-Vector2(0,36))
	for item in game.room.items:
		if item.kind in ["switch","tide","keg"] and not item.off: targets.append(item.p-Vector2(0,32))
	for pos in targets:
		var a=Vector2(h.facing,0).angle_to(pos-p)
		if abs(a)<0.65 and pos.distance_to(p)<best:
			dir=Vector2(h.facing,0).rotated(clampf(a,-0.349,0.349))
			best=pos.distance_to(p)
	add(p,dir*B.BOLT,"bolt",B.RANGE/float(B.BOLT))
	AudioManager.play_sfx("bolt_cast")

func step(dt):
	var h=game.hero
	for s in active.duplicate():
		s.delay-=dt
		if s.delay>0: continue
		s.time-=dt
		s.p+=s.v*dt
		s.v.y+=s.gravity*dt
		if s.kind=="bolt":
			for e in game.foes:
				if e.state!="defeated" and (e.position-Vector2(0,35)).distance_to(s.p)<e.radius+13:
					e.damage(2,true)
					s.time=0
					break
			if game.strike_object(s.p,true): s.time=0
			if s.time<=0: game.fx(s.p,"bolt_hit")
		elif s.kind=="orb" and h.reaches(s.p):
			if h.swing<=0.15:
				s.kind="bolt"
				s.v=-s.v*2
				AudioManager.play_sfx("orb_return")
			else: s.time=0
		elif abs(s.p.x-h.position.x)<37 and s.p.y>h.position.y-91 and s.p.y<h.position.y+8:
			h.hurt(s.kind in ["wave","coal"],sign(s.v.x))
			if not s.kind in ["fire","spore"]: s.time=0
		if s.time<=0:
			active.erase(s)
			pool.append(s)
	queue_redraw()

func _draw():
	if game.test: return
	var a=Paper.new(self)
	for s in active:
		if s.delay>0: continue
		var col=Paper.TEAL if s.kind=="bolt" else Paper.VIOLET if s.kind in ["orb","spore"] else Paper.GOLD
		var dir=s.v.normalized()
		for j in range(3,0,-1):
			var pt=s.p-dir*9*j
			a.c(pt.x,pt.y,12-j*2,Color(col,0.65-j*0.12))
		a.c(s.p.x,s.p.y,13,col)
		a.gem(s.p.x,s.p.y,9,Paper.IVORY)
	a.flush()
