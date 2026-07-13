extends SceneTree

func _init() -> void:
	var scenes := [
		"res://scenes/main_menu.tscn",
		"res://scenes/cutscene.tscn",
		"res://scenes/level.tscn",
		"res://scenes/math_quiz.tscn",
		"res://scenes/element_lab.tscn",
		"res://scenes/player.tscn",
		"res://scenes/bot.tscn",
		"res://scenes/boss.tscn",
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
	if failed:
		quit(1)
	else:
		print("All scenes validated successfully!")
		quit(0)
