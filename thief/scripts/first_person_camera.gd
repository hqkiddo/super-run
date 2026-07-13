extends Camera2D


func _ready() -> void:
	zoom = Vector2(1.85, 1.85)
	position_smoothing_enabled = true
	position_smoothing_speed = 12.0
	limit_left = 0
	limit_top = 0
	limit_right = 1280
	limit_bottom = 720


func _process(_delta: float) -> void:
	var parent := get_parent()
	if parent and parent.is_in_group("police_boat"):
		rotation = 0.0
		return
	var cop := get_parent()
	if cop and "facing_angle" in cop:
		rotation = cop.facing_angle
