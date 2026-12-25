extends RefCounted
func run(s,g):
	g.screen("title")
	g.begin(1)
	s.check(g.mode=="film","opening")
	g.film.finish()
	g.enter("2.5")
	g.hero.warp(Vector2(928,704))
	g.objects.step(0.01)
	s.check(GameState.magic,"altar")
	g.enter("3.2")
	for i in g.room.items:
		if i.kind=="switch": g.strike_object(i.p-Vector2(0,32),true)
		if i.kind=="door": s.check(i.off,"door")
	for id in ["3.7","4.7","6.1"]:
		g.enter(id)
		if g.mode=="dialogue": g.film.finish()
		var pickup=g.room.items[-1]
		if id=="6.1":
			g.story(pickup)
			s.check(not GameState.ember,"early Ember")
		var boss=g.boss
		for tick in 12000:
			boss.step(1.0/60)
			if boss.state=="open" and tick%18==0: boss.damage(2)
			if boss.forced: break
		s.check(boss.forced,id+" boss cycle")
		if id=="6.1": g.story(pickup)
		if g.mode=="dialogue": g.film.finish()
	s.check(GameState.ember and GameState.dash,"rewards")
	g.enter("7.2")
	var beacon=g.room.items.filter(func(i): return i.kind=="beacon")[0]
	GameState.ember=false
	g.story(beacon)
	s.check(g.mode=="play","unlit Beacon")
	GameState.ember=true
	g.story(beacon)
	s.check(g.mode=="film","ending")
	g.film.finish()
	s.check(g.mode=="demo_complete","complete")
	g.begin()
	g.film.finish()
	g.enter("2.5")
	GameState.beaten=["prior"]
	var lantern=g.room.items.filter(func(i): return i.kind=="L")[0]
	GameState.save_at("2.5",lantern.key)
	GameState.beaten.append("after")
	g.die()
	g.retry()
	s.check(GameState.hp==6 and GameState.beaten==["prior"] and g.hero.position==lantern.p,"respawn")
	SaveGame.path="user://test-only.cfg"
	SaveGame.skip=false
	SaveGame.write_run()
	s.check(SaveGame.read_run().get("point")=="2.5","continue")
	var file=FileAccess.open(SaveGame.path,FileAccess.WRITE)
	file.store_string("[run]\ncheckpoint=4")
	file.close()
	s.check(SaveGame.read_run().is_empty(),"bad save")
	DirAccess.remove_absolute(SaveGame.path)
	SaveGame.skip=true
	SaveGame.path="user://save.cfg"
