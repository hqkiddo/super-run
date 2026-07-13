extends Node

const SAVE_PATH := "user://thief_save.json"

var _data: Dictionary = {
	"levels_completed": 0,
}


func _ready() -> void:
	_load()


func _load() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			_data = parsed


func save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(_data))


func get_levels_completed() -> int:
	return _data.get("levels_completed", 0)


func is_level_unlocked(level: int) -> bool:
	return level <= get_levels_completed() + 1


func mark_level_complete(level: int) -> void:
	_data["levels_completed"] = maxi(_data.get("levels_completed", 0), level)
	save()
