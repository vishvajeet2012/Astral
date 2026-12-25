class_name Screens
extends Paper
const TITLE=preload("res://art/title.webp")
const LINE=Color("d6af69")
const DEEP=Color("101930ed")
var g
var u
var v
var cx
var top
var time
func plate(r,bg,border,tip=12):
	flush()
	var x=r.position.x
	var y=r.position.y
	var a=r.end.x
	var b=r.end.y
	var pts=PackedVector2Array([Vector2(x+tip,y),Vector2(a-tip,y),Vector2(a,r.get_center().y),Vector2(a-tip,b),Vector2(x+tip,b),Vector2(x,r.get_center().y),Vector2(x+tip,y)])
	n.draw_colored_polygon(pts,bg)
	n.draw_polyline(pts,border,2,true)
func rule(x,y,w):
	for s in [-1,1]:
		l(x+s*18,y,x+s*w,y,LINE,1.5)
		gem(x+s*(w+6),y,4,LINE)
	gem(x,y,8,GOLD)

func paint(ui):
	g=ui.game
	u=ui
	v=g.view
	cx=v.x/2
	top=(v.y-720)/2
	time=u.t
	var page=g.mode
	if page=="travel": return
	if page=="play" or page=="death":
		hud()
		return
	if page in ["film","dialogue","tease"]:
		cinematic()
		return
	if page=="layout":
		text(Words.HEAD[page],cx,top+89,36)
	elif page=="title":
		title()
	else:
		n.draw_texture_rect(TITLE,Rect2(Vector2.ZERO,v),false)
		n.draw_rect(Rect2(Vector2.ZERO,v),Color("050b21cc"))
		var y=top+(80 if page in ["options","touch","controls"] else 110)
		text(Words.HEAD[page],cx,y,55,IVORY,1100,1,FONT)
		rule(cx,y+23,180)
		if page=="controls":
			for j in 8:
				var row=Words.CONTROLS[j]
				var py=top+174+j*55
				l(cx-474,py+14,cx+474,py+14,Color("48536e"),1)
				text(row[0],cx-448,py,28,GOLD,300,0)
				text(row[1],cx-26,py,28,IVORY,320)
				text(row[2],cx+292,py,28,IVORY,315)
		if page=="blessing": text("Two extra flames until the next lantern.",cx,top+300,36,IVORY,980)
		if page=="restart": text("Your current run will be replaced.",cx,top+300,36,IVORY,980)
		if page=="demo_complete":
			aura(cx,top+202,132,GOLD)
			flame(cx,top+209,47)
			text(Words.LEVELS[GameState.lowest],cx,top+322,38,GOLD)
			var stats="%02d:%02d     •     %d deaths     •     %d / 60 crystals     •     %d / 5 secrets"%[int(GameState.time/60),int(GameState.time)%60,GameState.deaths,GameState.collected.size(),GameState.secrets.size()]
			text(stats,cx,top+391,30,IVORY,1190)
	for i in u.items.size(): option(i)

func title():
	n.draw_texture_rect(TITLE,Rect2(Vector2.ZERO,v),false)
	var x=v.x*0.268
	var y=top+100
	aura(x,y-34,96,GOLD)
	flame(x,y-28,32)
	for s in [-1,1]:
		l(x+s*39,y-20,x+s*136,y-20,LINE,1.5)
		gem(x+s*142,y-20,5,GOLD)
	text("The Last",x,y+56,67,IVORY,690,1,FONT)
	text("EMBER",x,y+157,124,Color("ffdc86"),682,1,FONT)
	text("A S T E R F A L L    •    D E M O",x,y+201,28,IVORY,607)
	var foot=Vector2(v.x*0.688,v.y*0.687)
	aura(foot.x,foot.y-148,213,"ffb053",0.32)
	courier(time,foot,2.25)
	for j in 45:
		var xx=fmod(31+j*239.4+sin(time*0.57+j)*24,v.x)
		var yy=v.y-fmod(time*24+j*52,v.y)
		if xx>v.x*0.5:
			aura(xx,yy,15,GOLD)
			c(xx,yy,1.8,GOLD)
func option(i):
	var k=u.items[i]
	var r=u.boxes[i]
	var pos=r.get_center()
	var focus=i==u.chosen
	var val=u.value(k)
	var card=g.mode=="difficulty" and i!=4
	var filled=focus and not card and val==""
	var ink=INK if filled else IVORY
	var color=GOLD if focus else Color("7b8092")
	plate(r,Color("ffda83") if filled else DEEP,color,18 if card else 12)
	if card:
		var col=[TEAL,GOLD,Color("ff8e49"),VIOLET][i]
		aura(pos.x,pos.y-53,105,col)
		ring(pos.x,pos.y-53,57,col,2)
		for j in i+1: flame(pos.x+(j-i*0.5)*18,pos.y-51,25-abs(j-i*0.5)*5,col)
		text(k,pos.x,pos.y+49,34,col,275,1,FONT)
		var s=Words.SUBS[i].split(" ")
		text(" ".join(s.slice(0,-1)),pos.x,pos.y+91,28,IVORY,275)
		text(s[-1],pos.x,pos.y+122,28,IVORY,275)
	elif val!="":
		text(k,r.position.x+38,pos.y+10,28,IVORY,270,0)
		if k in u.SLIDERS:
			var sl=u.SLIDERS[k]
			var ratio=inverse_lerp(sl[1],sl[2],GameState.options[sl[0]])
			var left=r.position.x+305
			l(left,pos.y,left+240,pos.y,"535b6c",6)
			l(left,pos.y,left+240*ratio,pos.y,GOLD,6)
			gem(left+ratio*240,pos.y,12,IVORY)
		text(val,r.end.x-68,pos.y+10,28,GOLD,100)
	else:
		if focus:
			for dir in [-1,1]: gem(pos.x+dir*(r.size.x/2-30),pos.y,8,"97562c")
		flush()
		n.draw_string(ThemeDB.fallback_font,Vector2(r.position.x,pos.y+10),k,1,r.size.x,29,ink)

func hud():
	var x=37.0+g.pad.safe_start.x
	var right=v.x-165-g.pad.inset_right
	var top_y=41.0+g.pad.safe_start.y
	for j in GameState.maximum():
		var col=Color("ff964a") if j<GameState.hp else Color("47475d")
		flame(x+33*j,top_y,17,col)
	if GameState.magic:
		for j in 3: gem(x+j*32,top_y+42,12,TEAL if j<g.hero.charges else Color("536877"))
	gem(right-87,top_y,17,GOLD)
	text("%d / 60"%GameState.collected.size(),right-12,top_y+11,28,IVORY,125)
	if not g.pad.touch and not GameState.options.touch: text("II",v.x-56,top_y+11,32,IVORY,80)
	if g.boss and not g.boss.forced:
		text(Words.NAMES[g.boss.kind],cx,top_y+6,30,GOLD,420,1,FONT)
		l(cx-188,top_y+29,cx+188,top_y+29,INK,20)
		l(cx-186,top_y+29,cx-186+372*g.boss.hp/float(g.boss.full),top_y+29,VIOLET,12)
	if g.banner>0: text(Words.LINES[g.objective],cx,top_y+111,37,IVORY,990)
	else: text(Words.LINES[g.objective],x-12,top_y+89,28,IVORY,650,0)
	if g.objects.hint_time>0: text(g.objects.hint,cx,top_y+161,29,GOLD,1110)
	elif g.area_label>0 and not g.boss:
		text(Words.AREAS[int(g.room.id[0])],cx,top_y+159,36,GOLD,900,1,FONT)
	elif g.objects.action:
		text("Interact" if g.pad.touch else "E    Interact",cx,top_y+159,30,GOLD)
	if g.mode=="death": n.draw_rect(Rect2(Vector2.ZERO,v),Color(0.03,0.03,0.09,1-g.death_time/1.1))

func cinematic():
	var f=g.film
	var start=f.clip=="start"
	var at_time=f.elapsed
	if g.mode!="dialogue":
		var offset=minf(1,at_time/12)
		n.draw_texture_rect(TITLE,Rect2(Vector2(-v.x*0.09*offset,0),v*1.1),false)
		var x=v.x*(0.91-0.09*offset)
		var y=v.y*0.295
		var amount=clampf((at_time-9)/6,0,1) if start else 1-clampf(at_time/7,0,1)
		n.draw_rect(Rect2(Vector2.ZERO,v),Color("0b0c26",0.73*amount))
		if not start: n.draw_rect(Rect2(Vector2.ZERO,v),Color("ffb98a",0.31*(1-amount)))
		if start and at_time>4 and at_time<9:
			var z=at_time-4
			if fmod(z,1.5)<0.14:
				l(x-125,0,x,y,IVORY,8)
				n.draw_rect(Rect2(Vector2.ZERO,v),Color(1,1,1,0.5))
			c(x+170-z*43,y-62,82,INK)
			for j in [-1,0,1]: gem(x+166-z*43+40*j,y-123,48,INK)
		if start and at_time>7: y-=(at_time-7)*119
		if start and at_time>15:
			n.draw_rect(Rect2(Vector2.ZERO,v),Color(0.02,0.04,0.11,(at_time-15)/3))
		aura(x,y,185,GOLD)
		flame(x,y,32)
		for j in 9:
			if j/9.0>=amount:
				aura(v.x*(0.24+j*0.075),v.y*(0.62+sin(j)*0.038),78,GOLD)
		if g.mode=="tease":
			var bx=v.x*0.44
			var by=v.y*0.485
			l(bx,by,bx,by-95,INK,11)
			flame(bx,by-101,12)
			aura(bx,by-101,102+sin(at_time*7)*25,GOLD)
	else:
		var id=f.lines[f.index]
		if f.clip in ["start","end"]:
			var x=cx+147
			var y=v.y*0.63
			if start: x=485
			at(Vector2(x,y))
			p([-14,-79,10,-77,29,0,-34,0],"3e7985")
			p([-9,-55,5,-48,23,-5,-2,-5],"80b6bd")
			c(0,-85,24,IVORY)
			c(-7,-82,18,INK)
			c(-15,-83,2,GOLD)
			c(-4,-83,2,GOLD)
			l(-34,-90,-34,0,"aa7343",5)
			flame(-34,-96,14)
			aura(-34,-95,67,GOLD)
			at()
		var base=v.y-206
		plate(Rect2(cx-580,base,1160,177),DEEP,LINE,18)
		text(Words.SPEAKERS[id],cx-528,base+45,32,GOLD,450,0,FONT)
		var row=""
		var y=base+92
		for word in Words.LINES[id].split(" "):
			if ThemeDB.fallback_font.get_string_size(row+word,0,-1,29).x>944:
				text(row,cx-528,y,29,IVORY,960,0)
				row=""
				y+=41
			row+=word+" "
		text(row,cx-528,y,29,IVORY,960,0)
		text("Next ›",cx+481,base+138,28,GOLD,135)
	text("Hold to skip",v.x-118,62,28,IVORY,210)
	if f.holding: l(v.x-200,78,v.x-200+f.skip*280,78,GOLD,4)
