extends Camera2D

## Top-down camera for the lake level — see the whole lake while driving.


func _ready() -> void:
	zoom = Vector2(0.62, 0.62)
	position_smoothing_enabled = true
	position_smoothing_speed = 10.0
	limit_left = 0
	limit_top = 0
	limit_right = 1280
	limit_bottom = 720
