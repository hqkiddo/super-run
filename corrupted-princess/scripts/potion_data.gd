class_name PotionData
extends RefCounted

const POTIONS: Array[Dictionary] = [
	{
		"id": "alligator_potion",
		"name": "Alligator Cure Potion",
		"corruption": "alligator",
		"level": 1,
		"cost": 30,
		"desc": "Pour on the princess to cure her alligator half.",
	},
	{
		"id": "snake_potion",
		"name": "Snake Cure Potion",
		"corruption": "snake",
		"level": 2,
		"cost": 45,
		"desc": "Cures the hissing snake curse yourself!",
	},
	{
		"id": "dinosaur_potion",
		"name": "Dinosaur Cure Potion",
		"corruption": "dinosaur",
		"level": 3,
		"cost": 60,
		"desc": "Fixes the spiky dinosaur half.",
	},
	{
		"id": "spider_potion",
		"name": "Spider Cure Potion",
		"corruption": "spider",
		"level": 4,
		"cost": 80,
		"desc": "Removes the creepy spider curse.",
	},
	{
		"id": "wolf_potion",
		"name": "Wolf Cure Potion",
		"corruption": "wolf",
		"level": 5,
		"cost": 95,
		"desc": "Cures the howling wolf half.",
	},
	{
		"id": "dragon_potion",
		"name": "Dragon Cure Potion",
		"corruption": "dragon",
		"level": 6,
		"cost": 110,
		"desc": "Puts out the dragon scales and tail.",
	},
	{
		"id": "crab_potion",
		"name": "Crab Cure Potion",
		"corruption": "crab",
		"level": 7,
		"cost": 125,
		"desc": "Heals the crab claws and shell.",
	},
	{
		"id": "bat_potion",
		"name": "Bat Cure Potion",
		"corruption": "bat",
		"level": 8,
		"cost": 150,
		"desc": "The final cure — removes bat wings!",
	},
]


static func get_potion(potion_id: String) -> Dictionary:
	for p in POTIONS:
		if p["id"] == potion_id:
			return p
	return POTIONS[0]


static func get_potion_for_level(level: int) -> String:
	for p in POTIONS:
		if p["level"] == level:
			return p["id"]
	return POTIONS[0]["id"]


static func get_potion_for_corruption(corruption: String) -> String:
	for p in POTIONS:
		if p["corruption"] == corruption:
			return p["id"]
	return POTIONS[0]["id"]
