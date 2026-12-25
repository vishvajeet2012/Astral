class_name TouchControls
extends Node2D
const KEYS=["left","right","jump","sword","magic","dash","interact","pause"]
const SIZES=[150,150,160,150,120,120,120,88]
var fingers={}
var centers=[]
var touch=OS.has_feature("mobile")
var enabled=[0,1,2,3,7]
var factor=1.0
var safe_start=Vector2.ZERO
var inset_right=0.0
var opacity=0.55
var flip=false
var layout={}
var editing=false

func arrange():
	var view=get_viewport_rect().size
	var a=Vector2.ZERO
	var b=view
	if OS.has_feature("mobile"):
		var safe=DisplayServer.get_display_safe_area()
		var scale_to=view/Vector2(DisplayServer.screen_get_size())
		a=Vector2(safe.position)*scale_to
		b=Vector2(safe.end)*scale_to
	safe_start=a
	inset_right=view.x-b.x
	centers=[Vector2(a.x+115,b.y-115),Vector2(a.x+285,b.y-115),b-Vector2(110,110),b-Vector2(280,100),b-Vector2(120,285),b-Vector2(270,265),b-Vector2(420,240),Vector2(b.x-60,a.y+60)]
	for i in centers.size():
		var pad=Vector2.ONE*(SIZES[i]*factor/2+4)
		if flip and i!=7: centers[i].x=a.x+b.x-centers[i].x
		centers[i]=layout.get(i,centers[i]/view)*view
		centers[i]=centers[i].clamp(a+pad,b-pad)
	queue_redraw()

func clear():
	for i in fingers.values():
		Input.action_release(KEYS[i])
	fingers.clear()
	queue_redraw()

func feed(e):
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag): return
	touch=true
	var old=fingers.get(e.index,-1)
	var best=-1
	var dist=INF
	if e is InputEventScreenDrag and old>=0:
		if editing:
			layout[old]=e.position/get_viewport_rect().size
			arrange()
			return
		if old>1: return
	if e is InputEventScreenDrag or e.pressed:
		for i in enabled:
			if old in [0,1] and i>1: continue
			var d=centers[i].distance_to(e.position)
			if d<=SIZES[i]*factor*0.6 and d<dist:
				best=i
				dist=d
	if best==old: return
	fingers.erase(e.index)
	if old>=0 and not old in fingers.values(): Input.action_release(KEYS[old])
	if best>=0:
		fingers[e.index]=best
		if not editing: Input.action_press(KEYS[best])
	queue_redraw()

var game
func _draw():
	if not (touch or GameState.options.touch or editing): return
	var a=Paper.new(self)
	for i in enabled:
		var pressed=i in fingers.values()
		var r=SIZES[i]*factor*(0.45 if pressed else 0.5)
		var col=Paper.TEAL if i==4 else Paper.GOLD if i==5 else Paper.IVORY
		var alpha=1.0 if pressed else opacity
		if i in [4,5,6] and not editing and game.room:
			var hp=game.hero.position-game.camera.position+game.view/2
			if hp.distance_to(centers[i])<155 or game.boss and game.boss.state in ["warn","strike"]: alpha*=0.45
		a.at(centers[i])
		a.c(0,0,r,Color(Paper.INK,alpha*0.77))
		a.ring(0,0,r,Color(col,alpha),3)
		a.ring(0,0,r-7,Color(col,alpha*0.5),1)
		var ink=Color(col,alpha)
		var b=r*0.35
		match i:
			0,1,2:
				a.at(centers[i],[-PI/2,PI/2,0][i])
				a.l(-b,0,0,-b,ink,8)
				a.l(b,0,0,-b,ink,8)
				a.l(0,-b,0,b,ink,8)
			3: a.sword(centers[i].x-b*0.62,centers[i].y+b*0.65,0.72,r/67)
			4:
				a.gem(0,0,b*1.4,ink)
				a.ring(0,0,r-4,ink,4,game.hero.charges/3.0)
			5:
				for dx in [-b*0.65,b*0.3]:
					a.l(dx,-b,dx+b,0,ink,6)
					a.l(dx,b,dx+b,0,ink,6)
				a.ring(0,0,r-4,ink,4,clampf(1-game.hero.cooldown/B.COOLDOWN,0,1))
			6: a.text("E",0,12,37,ink,86)
			7:
				for dx in [-8,8]: a.l(dx,-14,dx,14,ink,7)
		a.at()
	a.flush()
