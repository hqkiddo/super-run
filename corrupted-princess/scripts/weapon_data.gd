class_name WeaponData
extends RefCounted

const BARE_HANDS_ID := "bare_hands"

const WEAPONS: Array[Dictionary] = [
	{
		"id": "rusty_sword",
		"name": "Rusty Sword",
		"damage": 2,
		"cost": 100,
		"desc": "Your first real blade — buy it in the shop!",
	},
	{
		"id": "silver_blade",
		"name": "Silver Blade",
		"damage": 3,
		"cost": 240,
		"desc": "Shiny silver cuts deeper.",
	},
	{
		"id": "flame_sword",
		"name": "Flame Sword",
		"damage": 4,
		"cost": 280,
		"desc": "Burns evil minions to ash.",
	},
	{
		"id": "royal_lance",
		"name": "Royal Lance",
		"damage": 5,
		"cost": 330,
		"desc": "A true prince's weapon.",
	},
	{
		"id": "holy_hammer",
		"name": "Holy Hammer",
		"damage": 6,
		"cost": 400,
		"desc": "Smash the ugliest minions flat!",
	},
]


static func get_weapon(weapon_id: String) -> Dictionary:
	for w in WEAPONS:
		if w["id"] == weapon_id:
			return w
	return WEAPONS[0]


static func is_bare_hands(weapon_id: String = "") -> bool:
	if weapon_id == "":
		weapon_id = SaveData.get_equipped_weapon()
	return weapon_id == BARE_HANDS_ID


static func get_equipped_damage() -> int:
	if is_bare_hands():
		return 1
	return get_weapon(SaveData.get_equipped_weapon())["damage"]


static func get_equipped_name() -> String:
	if is_bare_hands():
		return "Bare Hands"
	return get_weapon(SaveData.get_equipped_weapon())["name"]
