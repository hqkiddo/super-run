extends Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 10.0 or h < 10.0:
		return

	var dark := Color(0.0, 0.0, 0.0, 0.55)
	# Vignette frame — clear center works no matter which way you look
	draw_rect(Rect2(0, 0, w, h * 0.12), dark)
	draw_rect(Rect2(0, h * 0.88, w, h * 0.12), dark)
	draw_rect(Rect2(0, 0, w * 0.1, h), dark)
	draw_rect(Rect2(w * 0.9, 0, w * 0.1, h), dark)

	# Hands
	var hand := Color(0.92, 0.78, 0.65, 0.85)
	draw_rect(Rect2(w * 0.42, h * 0.82, 24, 32), hand)
	draw_rect(Rect2(w * 0.54, h * 0.82, 24, 32), hand)

	# Crosshair
	var cx := w * 0.5
	var cy := h * 0.5
	draw_line(Vector2(cx - 12, cy), Vector2(cx + 12, cy), Color(1, 1, 1, 0.4), 1.0)
	draw_line(Vector2(cx, cy - 12), Vector2(cx, cy + 12), Color(1, 1, 1, 0.4), 1.0)
