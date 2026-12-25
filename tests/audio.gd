extends RefCounted
func run(suite):
	var list=FileAccess.get_file_as_string("res://docs/AUDIO_TODO.md")
	for k in Catalog.SFX: suite.check(AudioManager.cache[k].size()==Catalog.SFX[k],k)
	for k in Catalog.MUSIC+Catalog.AMBIENCE:
		var clip=AudioManager.stream(k)
		suite.check(clip or list.contains(k+".ogg"),k)
		if clip: suite.check(clip.loop==(k in Catalog.AMBIENCE or k in Catalog.MUSIC.slice(0,9)),k+" loop")
	for k in ["Music","Ambience","SFX"]:
		var idx=AudioServer.get_bus_index(k)
		GameState.options[k]=0.5
		GameState.options["mute"+k]=true
		AudioManager.mix()
		suite.check(AudioServer.is_bus_mute(idx) and abs(AudioServer.get_bus_volume_db(idx)+6.02)<0.01,"mix "+k)
		GameState.options["mute"+k]=false
		AudioManager.mix()
	suite.check(AudioManager.pool.size()==16,"pool")
