class_name ThiefVisual
extends RefCounted


static func build_cop(parent: Node2D) -> void:
	_clear(parent)
	var skin := Color(0.92, 0.78, 0.65)
	var uniform := Color(0.15, 0.28, 0.55)
	var badge := Color(0.95, 0.82, 0.2)

	_rect(parent, Vector2(-14, -8), Vector2(28, 16), Color(0.1, 0.1, 0.12))
	_rect(parent, Vector2(-12, -28), Vector2(24, 22), uniform)
	_rect(parent, Vector2(-10, -26), Vector2(8, 8), badge)
	_rect(parent, Vector2(-8, -42), Vector2(16, 16), skin)
	_rect(parent, Vector2(-7, -40), Vector2(6, 4), Color(0.2, 0.2, 0.25))
	_rect(parent, Vector2(-6, -36), Vector2(4, 3), Color(0.15, 0.4, 0.8))
	_rect(parent, Vector2(2, -36), Vector2(4, 3), Color(0.15, 0.4, 0.8))
	_rect(parent, Vector2(-8, -46), Vector2(16, 6), Color(0.2, 0.2, 0.22))
	_rect(parent, Vector2(-16, -24), Vector2(6, 16), uniform.lightened(0.1))
	_rect(parent, Vector2(10, -24), Vector2(6, 16), uniform.lightened(0.1))
	_rect(parent, Vector2(14, -20), Vector2(8, 4), Color(0.3, 0.3, 0.35))


static func build_thief(parent: Node2D, handcuffed: bool = false) -> void:
	_clear(parent)
	var black := Color(0.08, 0.08, 0.1)
	var hood := Color(0.05, 0.05, 0.07)
	var skin := Color(0.75, 0.6, 0.5)

	_rect(parent, Vector2(-12, -6), Vector2(24, 14), black)
	_rect(parent, Vector2(-11, -26), Vector2(22, 22), black)
	_rect(parent, Vector2(-10, -38), Vector2(20, 14), hood)
	_rect(parent, Vector2(-6, -34), Vector2(5, 4), skin.darkened(0.2))
	_rect(parent, Vector2(1, -34), Vector2(5, 4), skin.darkened(0.2))
	_rect(parent, Vector2(-14, -22), Vector2(6, 14), black)
	_rect(parent, Vector2(8, -22), Vector2(6, 14), black)
	if handcuffed:
		_rect(parent, Vector2(-8, -18), Vector2(16, 4), Color(0.7, 0.72, 0.78))
		parent.modulate = Color(0.85, 0.85, 0.9)
	# Bright red mask so thieves stand out in black outfits
	_rect(parent, Vector2(-10, -40), Vector2(20, 6), Color(0.95, 0.15, 0.15))


static func build_thief_marker(parent: Node2D) -> void:
	_clear(parent)
	_rect(parent, Vector2(-6, -52), Vector2(12, 12), Color(0.95, 0.2, 0.15))
	var lbl := Label.new()
	lbl.text = "!"
	lbl.position = Vector2(-4, -54)
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	parent.add_child(lbl)


static func build_boat(parent: Node2D, color: Color, police: bool = false) -> void:
	_clear(parent)
	_rect(parent, Vector2(-36, -18), Vector2(72, 36), color)
	_rect(parent, Vector2(-30, -22), Vector2(60, 8), color.lightened(0.12))
	if police:
		_rect(parent, Vector2(-8, -28), Vector2(16, 8), Color(0.9, 0.2, 0.15))


static func build_jail_cell(parent: Node2D) -> void:
	_clear(parent)
	_rect(parent, Vector2(-40, -45), Vector2(80, 90), Color(0.28, 0.28, 0.32))
	_rect(parent, Vector2(-36, -41), Vector2(72, 82), Color(0.18, 0.18, 0.22))
	for x in [-28, -12, 4, 20, 36]:
		_rect(parent, Vector2(x, -40), Vector2(4, 80), Color(0.45, 0.45, 0.5))
	_rect(parent, Vector2(-38, -44), Vector2(76, 6), Color(0.35, 0.35, 0.4))
	_rect(parent, Vector2(-38, 38), Vector2(76, 6), Color(0.35, 0.35, 0.4))


static func build_dog(parent: Node2D) -> void:
	_clear(parent)
	var fur := Color(0.55, 0.38, 0.22)
	var fur2 := Color(0.35, 0.28, 0.18)
	_rect(parent, Vector2(-18, -4), Vector2(36, 16), fur)
	_rect(parent, Vector2(-14, -16), Vector2(22, 14), fur)
	_rect(parent, Vector2(8, -12), Vector2(12, 10), fur.lightened(0.08))
	_rect(parent, Vector2(-16, -22), Vector2(8, 8), fur2)
	_rect(parent, Vector2(-12, -26), Vector2(6, 5), Color(0.08, 0.08, 0.1))
	_rect(parent, Vector2(-4, -24), Vector2(4, 3), Color(0.08, 0.08, 0.1))
	_rect(parent, Vector2(-18, 8), Vector2(6, 10), fur2)
	_rect(parent, Vector2(-6, 8), Vector2(6, 10), fur2)
	_rect(parent, Vector2(6, 8), Vector2(6, 10), fur2)
	_rect(parent, Vector2(-22, -10), Vector2(8, 4), fur2)


static func build_police_car(parent: Node2D) -> void:
	_clear(parent)
	_rect(parent, Vector2(-50, -20), Vector2(100, 40), Color(0.12, 0.22, 0.55))
	_rect(parent, Vector2(-30, -32), Vector2(60, 16), Color(0.1, 0.18, 0.45))
	_rect(parent, Vector2(-48, 8), Vector2(18, 14), Color(0.08, 0.08, 0.1))
	_rect(parent, Vector2(30, 8), Vector2(18, 14), Color(0.08, 0.08, 0.1))
	_rect(parent, Vector2(-8, -34), Vector2(16, 6), Color(0.9, 0.2, 0.15))
	_rect(parent, Vector2(8, -34), Vector2(16, 6), Color(0.2, 0.35, 0.95))
	_rect(parent, Vector2(-42, -8), Vector2(84, 4), Color(0.95, 0.82, 0.2))


static func _rect(parent: Node, pos: Vector2, size: Vector2, color: Color) -> void:
	var r := ColorRect.new()
	r.position = pos
	r.size = size
	r.color = color
	parent.add_child(r)


static func _clear(parent: Node) -> void:
	for child in parent.get_children():
		child.queue_free()
