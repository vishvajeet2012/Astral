class_name Motes
extends Node2D
var sparks=[]
var cursor=0
func burst(p,power):
	for j in range(6+mini(6,power)):
		var s=[p,Vector2(randf_range(-160,160),randf_range(-240,5)),randf_range(0.2,0.47)]
		if sparks.size()<130: sparks.append(s)
		else:
			sparks[cursor]=s
			cursor=(cursor+1)%130
func step(dt):
	for s in sparks:
		if s[2]>0:
			s[0]+=s[1]*dt
			s[1].y+=480*dt
			s[2]-=dt
	queue_redraw()
func _draw():
	var a=Paper.new(self)
	for s in sparks:
		if s[2]>0: a.c(s[0].x,s[0].y,s[2]*9,Paper.GOLD)
	a.flush()
