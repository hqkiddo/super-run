extends Node

## Player profile persistence — up to 3 sibling save slots.

const SAVE_PATH := "user://super_run_saves.json"
const MAX_PROFILES := 3

const DEFAULT_PROFILE := {
	"name": "Player",
	"grade": "Early (1-2)",
	"coins": 0,
	"chapters_completed": 0,
	"math_streak": 0,
	"unlocked_powers": ["speed"],
	"power_levels": {"speed": 1, "ice": 1, "fire": 1, "laser": 1, "weather": 1, "fly": 1},
}

var _profiles: Array = []
var _active_index: int = 0


func _ready() -> void:
	_load()


func _load() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var json := JSON.new()
		if json.parse(file.get_as_text()) == OK:
			var data: Dictionary = json.data
			_profiles = data.get("profiles", [])
			_active_index = data.get("active_index", 0)
	if _profiles.is_empty():
		_profiles = [DEFAULT_PROFILE.duplicate(true)]
		for i in range(1, MAX_PROFILES):
			var slot := DEFAULT_PROFILE.duplicate(true)
			slot["name"] = "Player %d" % (i + 1)
			_profiles.append(slot)
		_save()
	else:
		for i in _profiles.size():
			_profiles[i] = _sync_unlocked_powers(_profiles[i])
		_save()


func _sync_unlocked_powers(profile: Dictionary) -> Dictionary:
	var powers: Array = profile.get("unlocked_powers", ["speed"]).duplicate()
	var completed: int = profile.get("chapters_completed", 0)
	for ch in range(1, completed + 2):
		if ch > 6:
			break
		var power := GameManager.get_chapter_power(ch)
		if power not in powers:
			powers.append(power)
	var levels: Dictionary = profile.get("power_levels", {})
	for p in powers:
		if not levels.has(p):
			levels[p] = 1
	profile["unlocked_powers"] = powers
	profile["power_levels"] = levels
	return profile


func _save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify({"profiles": _profiles, "active_index": _active_index}))


func get_active_index() -> int:
	return _active_index


func set_active_profile(index: int) -> void:
	_active_index = clampi(index, 0, _profiles.size() - 1)
	_save()


func get_profile() -> Dictionary:
	return _profiles[_active_index]


func update_profile(updates: Dictionary) -> void:
	for key in updates:
		_profiles[_active_index][key] = updates[key]
	_save()


func get_all_profiles() -> Array:
	return _profiles


func set_profile_name(index: int, name: String) -> void:
	if index >= 0 and index < _profiles.size():
		_profiles[index]["name"] = name
		_save()


func set_profile_grade(index: int, grade: String) -> void:
	if index >= 0 and index < _profiles.size():
		_profiles[index]["grade"] = grade
		_save()


func upgrade_power(power_name: String, cost: int) -> bool:
	var profile := get_profile()
	if profile.get("coins", 0) < cost:
		return false
	var levels: Dictionary = profile.get("power_levels", {})
	var current: int = levels.get(power_name, 1)
	if current >= 5:
		return false
	levels[power_name] = current + 1
	update_profile({
		"coins": profile.get("coins", 0) - cost,
		"power_levels": levels,
	})
	return true


func get_upgrade_cost(power_name: String) -> int:
	var level: int = get_profile().get("power_levels", {}).get(power_name, 1)
	return level * 15
