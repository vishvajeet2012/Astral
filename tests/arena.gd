extends Node
func run(suite,g):
	for d in 4:
		GameState.start(d)
		for kind in Monsters.STATS:
			g.enter("1.1")
			g.hero.position=Vector2(500,576)
			var e=g.spawn({"p":Vector2(540,576),"kind":kind,"key":kind,"args":[]})
			var seen=[]
			for i in 210:
				e.step(1.0/60)
				if e.state=="warn": suite.check(e.total>=0.4,"warning")
				if e.state not in seen: seen.append(e.state)
			if kind!="hex": suite.check("warn" in seen and ("strike" in seen or (kind=="cap" and "defeated" in seen)),kind+str(seen))
			e.damage(55,true,true)
			suite.check(e.state=="defeated",kind+" defeat")
