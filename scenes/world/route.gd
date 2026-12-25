extends RefCounted

static func place_boss(g):
	g.boss=null
	g.dust=g.hero.position.x-512 if g.room.id=="4.9" else -INF
	g.objective=12 if GameState.ember else 10 if g.room.id=="6.1" else 4
	if g.peaceful: return
	for i in g.room.items:
		if i.kind in Words.NAMES and not i.key in GameState.beaten:
			g.boss=Guardian.new()
			g.boss.setup(g,i)
			g.world.add_child(g.boss)
			g.foes.append(g.boss)
			if i.kind=="moss" and i.key not in g.intro_seen:
				g.intro_seen.append(i.key)
				g.film.start([9])
			g.banner=2
		if i.kind=="ember" and GameState.ember: i.off=true
	if g.room.id=="4.9": g.objects.note(Words.LINES[18])

static func victory(g,kind):
	g.fx(g.hero.position,"boss_beaten")
	if kind=="warden": g.film.start([6])
	if kind=="brute":
		GameState.dash=true
		g.objects.note(Words.REWARDS[0])
		g.fx(g.hero.position,"ability_gained")
	if kind=="moss":
		for i in g.room.items:
			if i.kind=="ember": i.p.x=clampf(g.boss.position.x+g.boss.side*165,130,1150)
		g.objects.note(Words.REWARDS[1])

static func advance(g,dt):
	g.banner-=dt
	if g.room.id=="4.9":
		g.dust+=B.SPEED*B.DUST[GameState.d]*dt
		if g.hero.position.x<g.dust:
			g.enter("4.9")
			return
	if g.hero.position.x<g.room.finish.x-5: return
	if not g.peaceful:
		if g.boss and not g.boss.forced: return
		if g.room.id=="6.1" and not GameState.ember: return
		if g.room.id=="7.2": return
		if g.room.next[0]!=g.room.id[0] and not g.test:
			SceneRouter.cross_area(g,g.room.next)
			return
	g.enter(g.room.next)

static func combat(g,dt):
	for e in g.foes: e.shield=false
	for e in g.foes:
		if e.kind=="hex" and e.state!="defeated" and g.on_screen(e.position):
			e.links=g.foes.filter(func(f): return f.kind!="hex" and f.state!="defeated" and f.position.distance_to(e.position)<480)
			e.links.sort_custom(func(a,b): return a.position.distance_to(e.position)<b.position.distance_to(e.position))
			e.links=e.links.slice(0,3 if GameState.d==3 else 2)
			for ally in e.links: ally.shield=true
	var awake=0
	for e in g.foes:
		if e.state=="defeated" or e.boss or g.on_screen(e.position) and awake<8:
			e.step(dt)
			if e.state!="defeated": awake+=1
		else: e.state="asleep"
	g.shots.step(dt)

static func blast(g,p,source):
	g.fx(p,"blastcap_blast",8)
	if g.hero.position.distance_to(p)<128: g.hero.hurt(true,sign(g.hero.position.x-p.x))
	for e in g.foes:
		if e!=source and e.position.distance_to(p)<128: e.damage(4,false,true)
	for item in g.room.items:
		if item.kind=="crack" and item.p.distance_to(p)<150: g.objects.remove(item)
