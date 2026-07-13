extends Control

const LevelData = preload("res://scripts/level_data.gd")

var _line_index: int = 0
var _lines: Array[String] = []


func _ready() -> void:
	_lines = []
	for line in LevelData.get_intro_lines(GameManager.current_level):
		_lines.append(line)
	$Panel/VBox/TitleLabel.text = LevelData.get_level(GameManager.current_level)["title"]
	_show_line()
	$Panel/VBox/NextButton.pressed.connect(_on_next)


func _show_line() -> void:
	if _line_index < _lines.size():
		$Panel/VBox/StoryLabel.text = _lines[_line_index]
		$Panel/VBox/NextButton.text = "Next" if _line_index < _lines.size() - 1 else "Fight!"
	else:
		GameManager.start_gameplay()


func _on_next() -> void:
	_line_index += 1
	if _line_index >= _lines.size():
		GameManager.start_gameplay()
	else:
		_show_line()
