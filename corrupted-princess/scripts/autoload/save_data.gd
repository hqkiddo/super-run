extends Node

signal coins_changed(amount: int)
signal potions_changed()

const SAVE_PATH := "user://corrupted_princess_save.json"

var _data: Dictionary = {
	"levels_completed": 0,
	"cures_found": [],
	"coins": 0,
	"weapons_owned": [],
	"equipped_weapon": "bare_hands",
	"potions": [],
}


func _ready() -> void:
	_load()


func _load() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			_data = parsed
	if _data.get("weapons_owned", null) == null:
		_data["weapons_owned"] = []
	if _data.get("equipped_weapon", "") == "":
		_data["equipped_weapon"] = "bare_hands"
	if _data.get("potions", null) == null:
		_data["potions"] = []


func save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(_data))


func get_coins() -> int:
	return _data.get("coins", 0)


func add_coins(amount: int) -> void:
	_data["coins"] = get_coins() + amount
	save()
	coins_changed.emit(_data["coins"])


func lose_coins(amount: int) -> void:
	_data["coins"] = get_coins() - amount
	save()
	coins_changed.emit(_data["coins"])


func spend_coins(amount: int) -> bool:
	if get_coins() < amount:
		return false
	lose_coins(amount)
	return true


func mark_level_complete(level: int, cure_name: String, coin_reward: int) -> void:
	_data["levels_completed"] = maxi(_data.get("levels_completed", 0), level)
	var cures: Array = _data.get("cures_found", [])
	var cure_key := cure_name.to_lower().replace(" ", "_")
	if cure_key not in cures:
		cures.append(cure_key)
	_data["cures_found"] = cures
	add_coins(coin_reward)
	save()


func get_levels_completed() -> int:
	return _data.get("levels_completed", 0)


func is_level_unlocked(level: int) -> bool:
	return level <= get_levels_completed() + 1


func has_cure(cure_name: String) -> bool:
	return cure_name.to_lower().replace(" ", "_") in _data.get("cures_found", [])


func owns_weapon(weapon_id: String) -> bool:
	return weapon_id in _data.get("weapons_owned", [])


func get_equipped_weapon() -> String:
	return _data.get("equipped_weapon", "bare_hands")


func owns_any_weapon() -> bool:
	return not _data.get("weapons_owned", []).is_empty()


func buy_weapon(weapon_id: String, cost: int) -> bool:
	if owns_weapon(weapon_id):
		return false
	if not spend_coins(cost):
		return false
	var owned: Array = _data.get("weapons_owned", [])
	owned.append(weapon_id)
	_data["weapons_owned"] = owned
	save()
	return true


func equip_weapon(weapon_id: String) -> bool:
	if weapon_id == "bare_hands":
		_data["equipped_weapon"] = weapon_id
		save()
		return true
	if not owns_weapon(weapon_id):
		return false
	_data["equipped_weapon"] = weapon_id
	save()
	return true


func get_potion_count(potion_id: String) -> int:
	var total := 0
	for p in _data.get("potions", []):
		if p == potion_id:
			total += 1
	return total


func has_potion(potion_id: String) -> bool:
	return get_potion_count(potion_id) > 0


func add_potion(potion_id: String) -> void:
	var potions: Array = _data.get("potions", [])
	potions.append(potion_id)
	_data["potions"] = potions
	save()
	potions_changed.emit()


func use_potion(potion_id: String) -> bool:
	var potions: Array = _data.get("potions", [])
	if potion_id not in potions:
		return false
	potions.erase(potion_id)
	_data["potions"] = potions
	save()
	potions_changed.emit()
	return true


func buy_potion(potion_id: String, cost: int) -> bool:
	if not spend_coins(cost):
		return false
	add_potion(potion_id)
	return true
