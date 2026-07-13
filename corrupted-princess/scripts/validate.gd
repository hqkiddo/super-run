extends SceneTree

func _init() -> void:
	var scenes := [
		"res://scenes/main_menu.tscn",
		"res://scenes/intro.tscn",
		"res://scenes/level.tscn",
		"res://scenes/shop.tscn",
		"res://scenes/prince.tscn",
		"res://scenes/villain.tscn",
		"res://scenes/minion.tscn",
		"res://scenes/hostile_princess.tscn",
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
