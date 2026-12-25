extends Node
const TRACKS=["","village_path","whisperwood","sunken_shrine","ash_mine","gloomhollow","gloomhollow","ending_theme"]
const AIR=["","village_wind","forest_night","shrine_water","mine_rumble","hollow_breath","hollow_breath","summit_wind"]
var cache={}
var missing=[]
var pool=[]
var channels={}
var active={}
var fades={}
var duck=0.0
var talking=false
var paused=false
var filter_on=false
var silent_test=false

func player(bus):
	var p=AudioStreamPlayer.new()
	add_child(p)
	p.bus=bus
	return p

func _ready():
	var limiter=AudioEffectHardLimiter.new()
	limiter.ceiling_db=-1.5
	AudioServer.add_bus_effect(0,limiter)
	for bus in ["Music","SFX","Ambience"]:
		AudioServer.add_bus()
		var idx=AudioServer.bus_count-1
		AudioServer.set_bus_name(idx,bus)
		AudioServer.set_bus_send(idx,"Master")
		if bus!="SFX":
			channels[bus]=[player(bus),player(bus)]
			active[bus]=""
	var low=AudioEffectLowPassFilter.new()
	low.cutoff_hz=900
	AudioServer.add_bus_effect(1,low)
	AudioServer.set_bus_effect_enabled(1,0,false)
	for j in 16: pool.append(player("SFX"))
	for k in Catalog.SFX:
		var files=[]
		for j in Catalog.SFX[k]:
			var path="res://audio/sfx/"+k+(str(j+1) if Catalog.SFX[k]>1 else "")+".wav"
			if ResourceLoader.exists(path): files.append(load(path))
			else: absent(path)
		cache[k]=files
	mix()

func absent(path):
	if path not in missing:
		print("Audio slot empty • ",path)
		missing.append(path)

func stream(key):
	if key=="silence": return null
	if cache.has(key): return cache[key]
	var path="res://audio/"+("ambience/" if key in Catalog.AMBIENCE else "music/")+key+".ogg"
	if ResourceLoader.exists(path):
		var clip=load(path)
		clip.loop=key in Catalog.AMBIENCE or key in Catalog.MUSIC.slice(0,9)
		cache[key]=clip
		return clip
	absent(path)
	return null

func play_sfx(key):
	if silent_test: return
	var warning=key in Catalog.WARN
	var assets=cache.get(key,[]) if key in Catalog.SFX else [stream(key)]
	if not assets or not assets[0]: return
	var copies=0
	var free=null
	for p in pool:
		if not p.playing: free=p
		elif p.get_meta("key","")==key: copies+=1
	if copies>=3 or not free:
		if not warning: return
		free=pool[0]
		for p in pool:
			if p.get_meta("key","")==key or (copies<3 and not p.get_meta("key","") in Catalog.WARN):
				free=p
				break
	if warning: duck=0.6
	free.set_meta("key",key)
	free.stream=assets.pick_random()
	free.pitch_scale=randf_range(0.94,1.06) if key in Catalog.SFX else 1.0
	free.volume_db=-1 if warning else -11 if key in ["dialogue_tick","ui_move","footstep"] else -6
	free.play()

func area(id):
	var a=int(id[0])
	cross("Ambience",AIR[a])
	if id not in ["3.7","4.7","6.1"]:
		play_music("collapse_escape" if id=="4.9" else TRACKS[a])

func play_music(key):
	if key=="title_theme": cross("Ambience","village_wind")
	cross("Music",key)

func cross(bus,key):
	if active[bus]==key or silent_test: return
	active[bus]=key
	var players=channels[bus]
	if fades.has(bus): fades[bus].kill()
	var tween=create_tween().set_parallel(true)
	fades[bus]=tween
	var old=players[0]
	var next=players[1]
	next.stop()
	next.stream=stream(key)
	var duration=0.3 if key=="silence" else 1.5
	tween.tween_property(old,"volume_linear",0,duration)
	tween.tween_callback(old.stop).set_delay(duration)
	if next.stream:
		next.volume_linear=0
		next.play()
		var target=0.33 if bus=="Ambience" else 0.9
		tween.tween_property(next,"volume_linear",target,duration)
	players.reverse()

func mix():
	var o=GameState.options
	for bus in ["Music","SFX","Ambience"]:
		var idx=AudioServer.get_bus_index(bus)
		AudioServer.set_bus_mute(idx,o["mute"+bus])
		var db=linear_to_db(maxf(0.0001,o[bus]))
		if bus=="Music": db-=6 if talking else 4 if duck>0 else 0
		AudioServer.set_bus_volume_db(idx,db)

func _process(dt):
	if duck>0:
		duck-=dt
		mix()
	if filter_on!=(paused or GameState.hp==1):
		filter_on=not filter_on
		AudioServer.set_bus_effect_enabled(1,0,filter_on)

func shutdown():
	for tween in fades.values(): tween.kill()
	for p in get_children():
		p.stop()
		p.stream=null
	cache.clear()
