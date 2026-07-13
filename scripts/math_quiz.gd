extends CanvasLayer

var _question: Dictionary = {}
var _answered: bool = false

@onready var question_label: Label = $Panel/VBox/QuestionLabel
@onready var answer_input: LineEdit = $Panel/VBox/AnswerInput
@onready var hint_label: Label = $Panel/VBox/HintLabel
@onready var submit_button: Button = $Panel/VBox/SubmitButton
@onready var restart_button: Button = $Panel/VBox/RestartButton
@onready var streak_label: Label = $Panel/VBox/StreakLabel
@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var penalty_label: Label = $Panel/VBox/PenaltyLabel


func _ready() -> void:
	add_to_group("math_quiz_overlay")
	process_mode = Node.PROCESS_MODE_ALWAYS
	var profile := SaveData.get_profile()
	_question = MathBank.get_question(profile.get("grade", "Early (1-2)"))
	question_label.text = _question.get("question", "2 + 2 = ?")
	hint_label.text = ""

	if GameManager.death_reason == "fall":
		title_label.text = "You fell off the edge!"
		penalty_label.text = "Solve the problem to get back to the arena!"
	else:
		title_label.text = "You died!"
		var lost: int = GameManager.last_death_penalty
		if lost > GameManager.DEATH_COIN_PENALTY:
			penalty_label.text = "You had over %d coins — you lost %d! Solve to respawn." % [
				GameManager.RICH_COIN_THRESHOLD, lost
			]
		else:
			penalty_label.text = "You lost %d coins! Solve to respawn." % lost

	streak_label.text = "Streak: %d / %d for bonus coins!" % [
		profile.get("math_streak", 0),
		GameManager.STREAK_BONUS_THRESHOLD,
	]
	submit_button.pressed.connect(_on_submit)
	restart_button.pressed.connect(_on_restart)
	answer_input.text_submitted.connect(func(_t): _on_submit())
	answer_input.grab_focus()


func _on_restart() -> void:
	GameManager.restart_current_chapter()


func _on_submit() -> void:
	if _answered:
		return
	var correct := MathBank.check_answer(_question, answer_input.text)
	_answered = true

	if correct:
		title_label.text = "Correct! Back to the arena!"
		hint_label.text = ""
		penalty_label.text = ""
		GameManager.on_math_answered(true)
		await get_tree().create_timer(1.0).timeout
		queue_free()
	else:
		title_label.text = "Not quite — try again!"
		hint_label.text = "Hint: " + _question.get("hint", "Think carefully!")
		_answered = false
		GameManager.on_math_answered(false)
		_question = MathBank.get_question(SaveData.get_profile().get("grade", "Early (1-2)"))
		question_label.text = _question.get("question", "")
		answer_input.text = ""
		answer_input.grab_focus()
