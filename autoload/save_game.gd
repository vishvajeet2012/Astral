extends Node
var path="user://save.cfg"
var skip=false
func write_run():
	if skip or GameState.snapshot.is_empty(): return
	var c=ConfigFile.new()
	var record=GameState.snapshot.duplicate(true)
	for k in ["deaths","time","lowest","retries","blessing"]: record[k]=GameState.get(k)
	c.set_value("run","checkpoint",record)
	c.save(path+".new")
	DirAccess.rename_absolute(path+".new",path)

func read_run():
	if not FileAccess.file_exists(path): return {}
	var c=ConfigFile.new()
	if c.parse(FileAccess.get_file_as_string(path))!=OK: return {}
	var data=c.get_value("run","checkpoint",{})
	if not data is Dictionary: return {}
	for k in GameState.FIELDS:
		if not data.has(k) or typeof(data[k])!=typeof(GameState.get(k)): return {}
		if data[k] is Array:
			for value in data[k]:
				if not value is String: return {}
	if not data.point in SceneRouter.ROOMS or data.d not in range(4) or data.lowest not in range(4): return {}
	return data

func options(save=false):
	if skip: return
	var c=ConfigFile.new()
	if save:
		c.set_value("settings","options",GameState.options)
		c.save("user://options.cfg")
	elif FileAccess.file_exists("user://options.cfg") and c.load("user://options.cfg")==OK:
		var o=c.get_value("settings","options",{})
		if o is Dictionary:
			for k in GameState.options:
				if k in o and typeof(o[k])==typeof(GameState.options[k]): GameState.options[k]=o[k]
