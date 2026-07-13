extends SceneTree

func _init() -> void:
	var scenes := [
		"res://scenes/main_menu.tscn",
		"res://scenes/level.tscn",
		"res://scenes/cop.tscn",
		"res://scenes/thief.tscn",
		"res://scenes/police_car.tscn",
	]
	var failed := false
	for path in scenes:
		var packed: PackedScene = load(path)
		if packed == null:
			print("FAIL: could not load ", path)
			failed = true
		else:
			var inst = packed.instantiate()
			if inst == null:
				print("FAIL: could not instantiate ", path)
				failed = true
			else:
				print("OK: ", path)
				inst.free()
	quit(1 if failed else 0)
