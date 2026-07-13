extends Node

## Loads math questions and generates problems by grade tier.

const GRADE_TIERS := {
	"Kinder": "kinder",
	"Early (1-2)": "early",
	"Middle (3-4)": "middle",
	"Upper (5-6)": "upper",
	"Challenge (7-8)": "challenge",
}

var _questions: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_load_questions()


func _load_questions() -> void:
	var file := FileAccess.open("res://data/math_questions.json", FileAccess.READ)
	if file == null:
		push_error("MathBank: could not load math_questions.json")
		return
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		push_error("MathBank: JSON parse error")
		return
	_questions = json.data


func get_grade_options() -> Array:
	return GRADE_TIERS.keys()


func get_tier_for_grade(grade_label: String) -> String:
	return GRADE_TIERS.get(grade_label, "early")


func get_question(grade_label: String) -> Dictionary:
	var tier: String = get_tier_for_grade(grade_label)
	var pool: Array = _questions.get(tier, [])
	if pool.is_empty():
		return _generate_fallback(tier)
	var entry: Dictionary = pool[_rng.randi_range(0, pool.size() - 1)].duplicate()
	entry["tier"] = tier
	return entry


func check_answer(question: Dictionary, user_input: String) -> bool:
	var expected = question.get("answer")
	var cleaned := user_input.strip_edges()

	if question.has("accept"):
		for alt in question["accept"]:
			if _values_match(alt, cleaned):
				return true

	return _values_match(expected, cleaned)


func _values_match(expected, user_val: String) -> bool:
	if typeof(expected) == TYPE_FLOAT:
		return abs(float(user_val) - expected) < 0.01
	if typeof(expected) == TYPE_INT:
		return int(user_val) == expected
	return str(expected) == user_val


func _generate_fallback(tier: String) -> Dictionary:
	match tier:
		"kinder":
			var a := _rng.randi_range(1, 5)
			var b := _rng.randi_range(1, 3)
			return {"question": "What is %d + %d?" % [a, b], "answer": a + b, "hint": "Count on your fingers!", "tier": tier}
		"early":
			var a := _rng.randi_range(1, 10)
			var b := _rng.randi_range(1, 10)
			return {"question": "What is %d + %d?" % [a, b], "answer": a + b, "hint": "Add the two numbers.", "tier": tier}
		"middle":
			var a := _rng.randi_range(2, 9)
			var b := _rng.randi_range(2, 9)
			return {"question": "What is %d × %d?" % [a, b], "answer": a * b, "hint": "Think of equal groups.", "tier": tier}
		"upper":
			var a := _rng.randi_range(2, 5)
			var b := _rng.randi_range(2, 4)
			var c := _rng.randi_range(1, 3)
			return {"question": "What is %d + %d × %d?" % [a, b, c], "answer": a + b * c, "hint": "Multiply before adding!", "tier": tier}
		_:
			var x := _rng.randi_range(1, 10)
			return {"question": "Solve: x + %d = %d" % [x, x + 7], "answer": 7, "hint": "What plus %d equals %d?" % [x, x + 7], "tier": tier}
