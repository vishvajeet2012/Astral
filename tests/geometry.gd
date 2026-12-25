extends RefCounted
var points={}
var suite
var room
var rides={}
const MOVERS={"root":2,"bough":2,"sink":2,"lift":2,"raft":2,"crucible":2}
func analyze(s):
	suite=s
	for id in SceneRouter.ROOMS:
		room=MapData.new(id)
		points={}
		rides.clear()
		for y in range(1,room.rows.size()):
			var row=room.rows[y]
			for x in row.length():
				var ch=row[x]
				s.check(ch in "#=^.*+LP>" or room.legend.has(ch),id+" marker "+ch)
				if ch in "#=" and not room.rows[y-1][x] in "#^": points[Vector2i(x,y)]=true
		for i in room.items:
			if i.kind not in MOVERS: continue
			var w=MOVERS[i.kind]
			for j in range(-w,w+1):
				points[Vector2i(i.p.x/64+j,i.p.y/64)]=true
				if i.kind=="lift":
					var bottom=Vector2i(i.p.x/64+j,i.p.y/64)
					var top=bottom-Vector2i(0,6)
					points[top]=true
					rides[bottom]=top
					rides[top]=bottom
		var origin=Vector2i(room.start/64)
		var reach=flood(origin,false)
		var end=Vector2i(room.finish/64)
		s.check(reach.has(end),id+" reach exit")
		var reverse=flood(end,true)
		for p in reach:
			s.check(reverse.has(p),id+" stranded "+str(p))
		for i in room.items:
			if i.kind in ["spark","L","beacon","ember","switch","tide"]:
				var ok=false
				for p in reach:
					var delta=Vector2(p)*64+Vector2(32,0)-i.p
					if abs(delta.x)<64 and abs(delta.y)<=B.HEIGHT: ok=true
				s.check(ok,id+" reach "+i.kind)
	fairness()

func flood(start,reverse):
	var reached={start:true}
	var todo=[start]
	var dash=room.id>="4.8"
	while todo:
		var a=todo.pop_back()
		for b in points:
			if b in reached: continue
			if rides.get(a)==b:
				reached[b]=true
				todo.append(b)
				continue
			var delta=b-a if not reverse else a-b
			if delta.y< -2: continue
			var h=B.HEIGHT+delta.y*64
			var span=B.SPEED*(B.APEX+sqrt(2*h/(1.35*B.GRAVITY)))+40
			if dash: span+=B.DASH_TIME*B.DASH
			if abs(delta.x)*64<=span:
				reached[b]=true
				todo.append(b)
	return reached

func fairness():
	var low=INF
	for d in 4:
		for m in Monsters.STATS:
			if m!="hex": suite.check(B.warn(Monsters.STATS[m][1],d)>=0.4,m+" warn")
		for move in Guardian.TIMING: suite.check(B.warn(Guardian.TIMING[move][0],d)>=0.4,move)
		var spans={"sweep":[43,0.31],"rush":[96,216.0/(620*maxf(B.SPEED_MOD[d],1))],"jaw":[96,216.0/(600*maxf(B.SPEED_MOD[d],1))],"hound":[65,104.0/(560*B.SPEED_MOD[d])],"wave":[32,74.0/(310*B.SPEED_MOD[d])]}
		for move in spans:
			var y=0.0
			var vy=-B.JUMP
			var safe=0
			for frame in 60:
				if frame: vy+=B.GRAVITY/60*(0.5 if abs(vy)<70 else 1.35 if vy>0 else 1.0)
				y-=vy/60
				if y>spans[move][0]: safe+=1
			var margin=safe/60.0-spans[move][1]
			suite.check(margin>=0.15,move+" jump "+str(margin))
			low=minf(low,margin)
	print("Minimum stationary jump slack %.3f s"%low)
