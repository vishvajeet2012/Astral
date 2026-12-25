class_name Paper
extends RefCounted
const INK=Color("10162d")
const GOLD=Color("ffd24a")
const TEAL=Color("4fe3d0")
const PINK=Color("ff5c86")
const VIOLET=Color("b388ff")
const IVORY=Color("f4e6c6")
const AURA=preload("res://art/glow.png")
const FONT=preload("res://art/Cinzel.ttf")
var n:CanvasItem
func _init(canvas): n=canvas
var tf=Transform2D.IDENTITY
var verts=PackedVector2Array()
var colors=PackedColorArray()
var indices=PackedInt32Array()

# Keep equal-material paper fragments in a single indexed canvas command.
func flush():
	if indices.is_empty(): return
	RenderingServer.canvas_item_add_triangle_array(n.get_canvas_item(),indices,verts,colors)
	verts.clear()
	colors.clear()
	indices.clear()

func at(pos=Vector2.ZERO,r=0.0,x=1.0,y=1.0):
	tf=Transform2D(r,Vector2(x,y),0,pos)

func shape(points:PackedVector2Array,triangles:PackedInt32Array,col):
	var base=verts.size()
	var tone=Color(col)
	for index in triangles: indices.append(base+index)
	for point in points:
		verts.append(tf*point)
		colors.append(tone)

func c(x,y,r,col):
	var points=PackedVector2Array()
	var triangles=PackedInt32Array()
	var count=clampi(ceili(r*1.25),10,48)
	for j in count:
		points.append(Vector2(x,y)+Vector2.from_angle(j*TAU/count)*r)
		if j>=2: triangles.append_array([0,j-1,j])
	shape(points,triangles,col)

func l(x,y,a,b,col,w=2):
	var start=Vector2(x,y)
	var end=Vector2(a,b)
	var d=(end-start).normalized().orthogonal()*w/2
	shape([start+d,end+d,end-d,start-d],[0,1,2,0,2,3],col)

func p(pts,col):
	var points=PackedVector2Array()
	for i in range(0,pts.size(),2): points.append(Vector2(pts[i],pts[i+1]))
	var tri=PackedInt32Array([0,1,2]) if points.size()==3 else Geometry2D.triangulate_polygon(points)
	if tri.is_empty():
		for i in range(2,points.size()): tri.append_array([0,i-1,i])
	shape(points,tri,col)

func ring(x,y,r,col,w=2,part=1.0):
	var steps=clampi(int(r*part),12,80)
	var points=PackedVector2Array()
	var triangles=PackedInt32Array()
	for j in steps+1:
		var v=Vector2.from_angle(-PI/2+TAU*part*j/steps)
		for side in [-1,1]: points.append(Vector2(x,y)+v*(r+side*w*0.5))
		var i=j*2
		if j>0: triangles.append_array([i-2,i-1,i,i-1,i,i+1])
	shape(points,triangles,col)

func aura(x,y,r,col,alpha=0.65):
	flush()
	var center=tf*Vector2(x,y)
	var size=Vector2.ONE*2*r*tf.get_scale().abs()
	n.draw_texture_rect(AURA,Rect2(center-size/2,size),false,Color(Color(col),alpha))
func text(s,x,y,size=28,col=IVORY,width=500,align=1,font=ThemeDB.fallback_font):
	flush()
	var v=tf*Vector2(x,y)-Vector2(align*width/2.0,0)
	n.draw_string_outline(font,v,s,align,width,size,6,Color("101327"))
	n.draw_string(font,v,s,align,width,size,Color(col))
func gem(x,y,r,col=TEAL):
	p([x,y-r,x+r*0.72,y,x,y+r,x-r*0.72,y],col)
	p([x,y-r,x+r*0.7,y,x,y+r],Color(col).darkened(0.29))
	l(x-r*0.55,y,x,y-r*0.78,Color.WHITE,2)
func flame(x,y,r,col=GOLD):
	var k=r*0.1
	p([x-7*k,y,x-5*k,y-6*k,x-3*k,y-3*k,x+2*k,y-12*k,x+3*k,y-4*k,x+5*k,y-6*k,x+7*k,y,x+5*k,y+6*k,x,y+9*k,x-6*k,y+6*k],col)
	p([x,y-4*k,x+3*k,y+3*k,x,y+8*k,x-3*k,y+3*k],IVORY)
func sword(x,y,a,s):
	at(Vector2(x,y),a,s,s)
	l(0,9,0,-12,"552e2b",6)
	p([-4,-9,-4,-40,0,-53,5,-41,4,-9],"a4c8de")
	p([0,-9,0,-53,5,-41,4,-9],"ffffe1")
	l(-10,-9,10,-9,GOLD,4)
	c(0,-9,3,"b3582d")
	c(0,9,3,GOLD)
	at()

func courier(t,pos,s=1.0,face=1,motion="idle",swing=0.0,combo=0):
	var run=motion=="run"
	var air=motion in ["jump","fall","dash"]
	var step=sin(t*18) if run else 0.0
	var bob=sin(t*3)*1.4-abs(step)*4
	var lean=7 if run else 12 if motion=="dash" else -6 if motion=="hurt" else 0
	var sy=s*(0.86 if motion=="land" else 1.09 if motion=="jump" else 1.0)
	var sx=s*face
	var tilt=1.34 if motion=="death" else 0.0
	at(pos,tilt,sx,sy)
	for i in [-1,1]:
		var x=i*(9+step*14)-lean*0.55
		var y=-maxf(0,step*i)*13-(10 if air and i==1 else 1)
		l(i*6,-32,x,y-6,INK,11)
		p([x-7,y-13,x+4,y-14,x+6,y-6,x+11,y-4,x+11,y,x-7,y],"582d2b")
		l(x-7,y-13,x+5,y-13,"bc6a3b",3)
		l(x-7,y,x+10,y,INK,3)
	at(pos+Vector2(lean*sx,bob*sy),tilt,sx,sy)
	var scarf=Color("ff6a4d")
	var unlock=GameState.options.scarf
	if unlock in range(4): scarf=Color(["5cdbaf","ffac36","74c4ff","ce93ff"][unlock])
	var tail=-66-(25 if run or air else 0)
	var wave=sin(t*6)*6
	p([-10,-55,-31,-56,-49,-50+wave,tail,-55+wave,tail+7,-47+wave,tail-5,-40+wave,-47,-38+wave,-25,-45,-10,-42],scarf.darkened(0.25))
	p([-12,-57,-30,-58,-49,-53+wave,tail,-55+wave,-50,-47+wave,-25,-51,-10,-47],scarf)
	p([-12,-49,10,-50,18,-29,22,-18,3,-20,-15,-17,-25,-23,-18,-30],IVORY)
	p([-11,-46,-8,-25,6,-20,-16,-17,-25,-23],"bf9980")
	l(-17,-29,16,-32,"6b3e32",5)
	l(-13,-49,13,-29,"844630",5)
	c(-15,-29,11,"46232b")
	c(-15,-30,9,"ab5a32")
	l(-23,-32,-7,-32,"e7a548",2)
	c(-15,-30,2,GOLD)
	p([-25,-59,-21,-78,-8,-91,7,-94,18,-85,24,-70,19,-53,4,-48,-13,-49],IVORY)
	p([-25,-59,-21,-78,-8,-90,-13,-73,-9,-57,0,-49,-18,-50],"c4a283")
	p([-10,-73,4,-81,18,-79,24,-72,21,-60,12,-55,-3,-56,-11,-64],INK)
	p([-15,-73,-5,-87,10,-89,23,-80,28,-72,10,-77,3,-70,4,-76],"593137")
	l(-4,-91,7,-94,"fff7c9",2)
	l(7,-94,19,-84,"fff7c9",2)
	for x in [3,17]: l(x,-68,x,-63,"ffdb77",3)
	p([-17,-56,-2,-54,19,-57,20,-48,8,-43,-12,-45,-20,-50],scarf)
	l(-15,-53,6,-51,"ffbb72",2)
	var hand=Vector2(24,-34)
	if motion=="bolt": hand=Vector2(36,-46)
	if swing>0: hand=Vector2(25,-45)
	l(10,-44,hand.x,hand.y,"f5d699",10)
	c(hand.x,hand.y,6,"683734")
	if motion=="bolt": aura(43,-46,54,TEAL)
	if swing>0:
		var a=lerpf(-1.0,2.85,swing)
		if combo==1: a=2.9-a
		var r=104 if combo==2 else 88
		flush()
		n.draw_set_transform_matrix(tf)
		n.draw_arc(Vector2(10,-42),r,a-2.9,a-1.4,24,Color("fff7ce"),8,true)
		n.draw_arc(Vector2(10,-42),r+9,a-3.2,a-1.7,24,GOLD,2,true)
		n.draw_set_transform_matrix(Transform2D.IDENTITY)
		sword(pos.x+(lean+hand.x)*sx,pos.y+(bob+hand.y)*sy,a*face,s*1.38)
	elif motion!="bolt":
		sword(pos.x+(lean+hand.x)*sx,pos.y+(bob+hand.y)*sy,(2.36 if not run else 2.1)*face,s)
	at()
