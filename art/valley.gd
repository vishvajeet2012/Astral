class_name Valley
extends Paper
const MOSS=["","9c91ae","70bd79","70b1b5","c67d49","9872b7","87bd66","a79fc4"]
const SOIL=["","1a2145","0c2a2e","0e2440","28181a","190f34","0f1e1a","141b3f"]
var area
var g
var rim
var soil
var t
func setup(game):
	g=game
	area=int(g.room.id[0])
	rim=Color(MOSS[area])
	soil=Color(SOIL[area])
	t=g.clock

func ground(game):
	setup(game)
	for s in g.room.solids:
		var b=s.box

		var x=b.position.x
		var end=b.end.x
		at(Vector2(x,b.position.y))
		var w=end-x
		var h=b.size.y
		var col=soil.darkened(0.38)
		p([0,0,w,0,w,h,0,h],col)
		if b.position.y>=64:
			var above=g.room.rows[int(b.position.y/64)-1][clampi(int(x/64),0,g.room.width/64-1)]
			if above=="#" and not s.thin: continue
		for j in range(0,int(w),64):
			var m=sin((j+x)*4.11)
			if not s.thin:
				p([j,5,j+63,5,j+59,45+23*m,j+17,60-m*24,j+1,51],soil)
				p([j,66,j+42,74,j+61,57,j+51,91,j+6,125+m*23],soil.darkened(0.18))
				l(j+18,37,j+29,24,rim.darkened(0.58),3)
			p([j,0,j+64,0,j+64,12,j+46,9,j+19,16+m*4,j,10],rim.darkened(0.38))
			for k in range(2,63,14):
				var h2=abs(sin((j+x+k)*0.35))*17
				p([j+k,2,j+k+7,-h2,j+k+6,2],rim.darkened(0.15))
			if m>0.65:
				l(j+34,0,j+31,-25,rim,2)
				c(j+31,-24,3,GOLD)
		l(0,1,w,1,rim,5)
	flush()
func show_world(game):
	setup(game)
	for i in g.room.items:
		if abs(g.camera.position.x-i.p.x)>g.view.x/2+180 or i.kind in Monsters.STATS: continue
		if not i.off or i.kind=="switch": item(i)
	at()
	if g.room.id=="4.3" and g.objects.rock<1:
		var x=g.objects.rock_x
		ring(x,g.hero.position.y-5,34,PINK,4)
		text("!",x,g.hero.position.y-230,40,PINK)
	if g.room.id=="4.9":
		for j in range(-7,6):
			var y=g.room.start.y+j*78
			c(g.dust-110+sin(j+t*6)*32,y,130,"9b6f5a")
			c(g.dust-185,y,165,"644041")
			aura(g.dust,y,104,"ed9e50",0.5)
	if g.room.id!="7.2":
		at(g.room.finish-Vector2(74,60))
		for x in [0,16]:
			l(x,-9,x+9,0,GOLD,5)
			l(x,9,x+9,0,GOLD,5)
		at()

	flush()

func item(i):
	at(i.p)
	match i.kind:
		"*":
			var y=-35+sin(t*4+i.p.x)*6
			aura(0,y,58,GOLD)
			gem(0,y,17,GOLD)
			c(11,y-17,2,IVORY)
		"+":
			l(0,0,0,-34,"64ac64",5)
			for j in [-1,1]: p([0,-12,j*24,-24,j*14,-8,0,-6],"65b973")
			aura(0,-38,65,GOLD)
			for j in 5: c(cos(j*TAU/5)*12,-37+sin(j*TAU/5)*12,10,"ff9848")
			c(0,-37,10,GOLD)
			l(0,-44,0,-30,IVORY,4)
			l(-7,-37,7,-37,IVORY,4)
		"L","lamp","talk","hexhint","dashhint","sign","puzzle","train","leap","veilhint","bolt","shell":
			l(-16,0,-16,-125,INK,11)
			l(-20,-122,16,-122,INK,9)
			l(10,-122,10,-100,INK,3)
			var lit=i.kind!="lamp" or GameState.ember and g.hero.position.x>i.p.x
			p([-8,-91,10,-107,28,-91,23,-54,-4,-54],INK)
			if lit:
				aura(10,-76,110,GOLD)
				flame(10,-76,17,TEAL if i.kind=="L" and i.key==GameState.lantern else GOLD)
			if i.kind=="L": gem(-15,-38,10,GOLD)
		"switch","tide","spark","edge","ember":
			var hue=GOLD if i.kind in ["edge","ember"] else TEAL
			aura(0,-45,95,hue)
			ring(0,-38,32,hue,3)
			if i.kind=="ember": flame(0,-38,27)
			elif i.kind=="edge": sword(0,-19,0.25,1.1)
			else: gem(0,-38,21,IVORY if i.off else hue)
		"veil","steam":
			for j in range(-18,20,6):
				l(j,0,j+8*sin(t*6+j),-330,Color(VIOLET if i.kind=="veil" else IVORY,0.58),5)
			for j in range(4): aura(0,-j*90,89,VIOLET)
		"^":
			for x in [-24,-8,8,24]: p([x-13,0,x+4,-41,x+12,0],"ff873c" if area==4 else VIOLET)
		"dummy":
			l(0,0,0,-108,"734a38",12)
			l(-38,-50,38,-50,"be8760",12)
			c(0,-55,26,"ae7341")
			ring(0,-55,20,IVORY,4)
			c(0,-55,9,"ff774c")
		"door","crack","hay","keg":
			var high=i.body.get_child(0).shape.size.y if i.has("body") else 56
			var hay=i.kind in ["hay","keg"]
			for y in range(0,int(high),46):
				p([-28,-y,-31,-y-37,-21,-y-46,26,-y-44,30,-y-5],"c5833d" if hay else "41536b")
				l(-18,-y,-18,-y-43,"724130" if hay else TEAL,4)
				l(18,-y,18,-y-43,"73442e" if hay else TEAL,4)
			if i.kind=="crack": l(-12,-80,19,-32,GOLD,4)
			if i.kind=="keg": flame(0,-33,14)
		"arch","oak","claws","beacon","falls":
			for j in [-1,1]:
				l(82*j,0,66*j,-210,soil,43)
				l(66*j,-210,0,-270,soil,45)
				l(60*j,-40,48*j,-198,rim,4)
			if i.kind=="claws":
				for j in [-1,0,1]: l(j*15,-149,j*15-26,-51,IVORY,5)
			if i.kind=="beacon":
				ring(0,-191,62,GOLD,5)
				aura(0,-191,170,GOLD)
				flame(0,-191,40)
			if i.kind=="falls":
				for x in range(-70,71,10): l(x,0,x,-600,Color(0.45,0.98,1,0.37),9)
			if i.kind=="oak": aura(0,-150,190,GOLD)
		"statue","mural":
			p([-108,0,-89,-44,98,-44,115,0],soil)
			c(7,-109,66,soil)
			c(-42,-85,43,soil)
			for j in [-1,0,1]: p([j*40-36,-125,j*40-26,-201,j*40+33,-122],rim.darkened(0.44))
			c(-43,-116,6,TEAL)
			flame(68,-74,22)
			aura(68,-74,77,GOLD)
		"secret": aura(0,-65,145,GOLD,0.43)
		_:
			if i.kind in Objects.MOVING:
				at(i.body.position)
				var w=i.w/2
				p([-w,-8,w,-8,w-17,13,0,20,-w+17,11],soil)
				var blink=i.kind=="raft" and g.objects.tide<2 or i.t>0 and i.kind in ["root","sink"]
				l(-w,-8,w,-8,IVORY if blink and sin(t*18)>0 else rim,8)
				if i.kind=="lift":
					for j in [-1,1]: l(j*(w-6),0,j*(w-6),-700,INK,5)
