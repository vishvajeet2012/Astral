class_name Beasts
extends Paper
const COLORS={"thorn":"458351","pod":"427863","cap":"df6236","rock":"697c98","shade":"453169","burrow":"995742","bat":"664982","wisp":"ff833d","hound":"be4736","hex":"9580dc","sentinel":"527887","soot":"423047","warden":"336888","brute":"873732","moss":"386853"}
func paint(e):
	var k=e.kind
	var t=e.anim
	var warning=e.state=="warn"
	var striking=e.state=="strike"
	var col=Color(COLORS[k])
	if e.umbral: col=Color("7742bc")
	if e.flash>0: col=Color.WHITE
	var glow=GOLD if k in ["cap","brute","hound","soot"] else TEAL
	if e.umbral or e.d==3: glow=Color.WHITE
	if warning: glow=PINK
	var sz=e.radius/34.0
	var ht=0.76 if warning else 1.0
	var gone=e.state=="defeated"
	if gone: ht=0.45
	if e.boss and e.move in ["rush","jaw"] and striking: ht=0.57
	if e.state=="open" and e.boss: ht=0.72
	if k=="cap" and warning: sz*=1.35
	var y=sin(t*5)*3 if k in ["wisp","bat","shade","hex"] else 0.0
	if k=="burrow" and e.state not in ["open","strike","hurt"]: ht=0.33
	at(Vector2(0,y),0,sz*e.side,sz*ht)
	var hidden_body=k=="shade" and e.cracked<=0 and e.state in ["chase","patrol"]
	if not hidden_body:
		if k in ["sentinel","warden","brute"]:
			for j in [-1,1]:
				l(j*10,-22,j*13,-3,INK,14)
				c(j*22,-46,12,col.lightened(0.17))
				l(j*24,-43,j*30,-21 if not warning else -67,col,12)
			p([-26,-48,-13,-60,19,-57,28,-41,15,-12,-16,-12],col)
			p([-15,-55,-18,-72,-9,-80,14,-78,21,-66,17,-51],col.lightened(0.24))
			p([-10,-69,23,-68,17,-58,-10,-59],INK)
			l(-3,-64,16,-64,glow,4)
			gem(4,-36,14,glow)
			if k!="brute":
				var v=-77 if warning else -16
				l(26,-28,51,v,IVORY,4)
				gem(51,v,11,glow)
			else:
				for x in [-16,-3,14]:l(x,-21,x+6,-46,"ff942d",3)
		elif k in ["hound","moss","rock"]:
			for j in [-1,1]:
				l(j*20,-28,j*24+sin(t*9)*3,-5,INK,14)
			p([-38,-18,-32,-40,-14,-56,8,-51,23,-39,33,-17,18,-8,-23,-10],col)
			for j in range(-3,3):
				var x=j*9
				p([x-11,-28,x-7,-48+abs(j)*3,x+5,-54+abs(j)*4,x+10,-33],col.lightened(0.15 if j%2 else 0.04))
			p([10,-35,9,-53,26,-42,38,-36,45,-16,35,-8,11,-12],col.lightened(0.19))
			p([16,-32,36,-35,30,-26],glow)
			p([15,-22,47,-22,42,-10,23,-8],INK)
			for x in [24,32,40]:p([x-3,-22,x+2,-22,x,-16],IVORY)
			if k=="moss":
				for j in range(4-e.phase if not gone else 0):
					var x=j*15-23
					p([x-9,-40,x-13,-76+j*3,x+6,-58,x+8,-41],VIOLET)
				if gone: l(16,-32,30,-29,"689e47",6)
			if k=="hound": p([-35,-22,-54,-50,-38,-42,-43,-67,-10,-41],GOLD)
			if k=="rock" and e.cracked>0: l(-6,-54,2,-25,TEAL,4)
		elif k in ["hex","wisp"]:
			aura(0,-33,75,col)
			if k=="hex":
				ring(0,-34,30,VIOLET,3)
				p([-20,-10,-26,-54,0,-74,25,-54,19,-10,0,2],col)
				gem(0,-34,24,INK)
			else: flame(0,-35,34,col)
			flame(0,-32,15,glow)
		else:
			if k=="bat":
				for j in [-1,1]:
					var z=0 if warning else 29*sin(t*12)
					p([0,-34,37*j,-55+z,67*j,-49+z,48*j,-34+z,43*j,-15+z,27*j,-25,12*j,-16],col)
			if k in ["thorn","burrow","shade","soot","bat"]:
				for x in range(-24,26,12):
					p([x-6,-23,x-14,-65+abs(x),x+14,-29],col.lightened(0.22))
			c(0,-24,25,col)
			c(6,-22,19,INK)
			if k in ["pod","cap"]:
				p([-36,-27,-20,-56,6,-68,27,-54,38,-30,0,-36],col)
				for x in [-13,10,23]: c(x,-49+abs(x)*0.2,4,GOLD)
			for j in [-1,1]: c(j*14,-6,7,col.darkened(0.25))
	if k in ["thorn","bat","pod","cap","burrow","shade","soot"]:
		for x in [0,14]: c(x,-24,3.8,glow)
	at()
	if k=="hex":
		for other in e.links:
			var q=other.position-e.position
			l(0,-36,q.x,q.y-30,VIOLET,4)
	if e.shield: ring(0,-32,53,VIOLET,3)
	if warning:
		aura(0,-35,110,PINK,0.54+0.26*sin(t*28))
		text("!",0,-e.radius*2.1-8,40,Color.WHITE if sin(t*30)>0 else PINK)
	if not e.boss and (warning or striking):
		if k=="cap": ring(0,0,128,PINK,5)
		if k=="pod":
			for x in e.marked: ring(x-e.position.x,e.aim.y-e.position.y-4,23,PINK,4)
		if k in ["rock","sentinel","shade","thorn","hound"]:
			var r={"rock":96,"sentinel":160,"shade":128,"thorn":96,"hound":320}[k]
			l(0,-16,r*e.side,-16,PINK,12 if striking else 3)
	if e.boss: boss_marks(e,warning,striking)
	if e.umbral: aura(0,-35,85,VIOLET,0.42)

	flush()

func boss_marks(e,warning,striking):
	if e.state=="defeated":
		var y=-90-(1.65-e.t)*240
		aura(0,y,75,VIOLET)
		gem(0,y,17,VIOLET)
	if e.state=="open":
		for i in 3: star_mark(i*32-32,-134+sin(e.anim*6+i)*6)
	if not warning and not striking: return
	var color=VIOLET if e.echo else PINK
	if e.move=="sweep": l(0,-26,e.side*320,-26,color,33 if striking else 5)
	if e.move in ["rush","jaw","slam"]:
		for dir in ([-1,1] if e.move=="slam" else [e.side]):
			l(0,-14,dir*430,-14,color,4)
			for x in range(150,430,90): l(dir*x,-24,dir*(x+15),-14,color,6)
	for x in e.marked:
		var dx=x-e.position.x
		ring(dx,-5,26,color,4)
		if striking and e.move in ["roots","columns"]:
			p([dx-31,0,dx-20,-158,dx+12,-231,dx+29,0],TEAL if e.move=="columns" else VIOLET)
			l(dx,-8,dx+9,-205,IVORY,5)

func star_mark(x,y):
	gem(x,y,9,GOLD)
