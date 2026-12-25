extends SceneTree

func _init():
	var actions = {"left":[[KEY_A, KEY_LEFT],13],"right":[[KEY_D, KEY_RIGHT],14],"jump":[[KEY_SPACE],0],"sword":[[KEY_J],2],"magic":[[KEY_K],3],"dash":[[KEY_L,KEY_SHIFT],1],"interact":[[KEY_E],10],"pause":[[KEY_ESCAPE],6],"next":[[KEY_ENTER,KEY_SPACE],0]}
	for action in actions:
		var events = []
		for code in actions[action][0]:
			var k = InputEventKey.new()
			k.keycode = code
			events.append(k)
		var j = InputEventJoypadButton.new()
		j.button_index = actions[action][1]
		events.append(j)
		if action in ["left","right"]:
			var axis = InputEventJoypadMotion.new()
			axis.axis_value = -1 if action=="left" else 1
			events.append(axis)
		ProjectSettings.set_setting("input/"+action, {"events":events,"deadzone":0.3})
	ProjectSettings.save()
	quit()
