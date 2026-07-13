class_name CharacterVisual
extends RefCounted

## Builds character silhouettes from shapes — skinny Noobie vs buff enemies.

static func build_skinny_noobie(parent: Node2D) -> Dictionary:
	_clear_children(parent)
	var parts: Dictionary = {}

	# Tiny head
	parts["head"] = _rect(parent, Vector2(-7, -58), Vector2(14, 14), Color(0.95, 0.82, 0.68))
	# Scruffy hair tuft
	parts["hair"] = _rect(parent, Vector2(-8, -62), Vector2(16, 6), Color(0.35, 0.22, 0.12))

	# Super skinny torso
	parts["torso"] = _rect(parent, Vector2(-6, -44), Vector2(12, 22), Color(0.3, 0.7, 1.0))
	# Visible ribs hint (skinny!)
	parts["rib"] = _rect(parent, Vector2(-1, -38), Vector2(2, 10), Color(0.25, 0.55, 0.85, 0.5))

	# Stick-thin arms
	parts["arm_l"] = _rect(parent, Vector2(-14, -42), Vector2(6, 18), Color(0.95, 0.82, 0.68))
	parts["arm_r"] = _rect(parent, Vector2(8, -42), Vector2(6, 18), Color(0.95, 0.82, 0.68))

	# Skinny legs
	parts["leg_l"] = _rect(parent, Vector2(-6, -22), Vector2(5, 22), Color(0.2, 0.25, 0.55))
	parts["leg_r"] = _rect(parent, Vector2(1, -22), Vector2(5, 22), Color(0.2, 0.25, 0.55))

	# Big sneakers (funny contrast with skinny legs)
	parts["shoe_l"] = _rect(parent, Vector2(-8, -2), Vector2(9, 5), Color(0.9, 0.2, 0.3))
	parts["shoe_r"] = _rect(parent, Vector2(1, -2), Vector2(9, 5), Color(0.9, 0.2, 0.3))

	parent.scale = Vector2(1.0, 1.0)
	return parts


static func build_buff_enemy(parent: Node2D, tint: Color = Color(0.75, 0.18, 0.15)) -> Dictionary:
	_clear_children(parent)
	var parts: Dictionary = {}
	var skin := Color(0.72, 0.48, 0.38)
	var muscle := tint

	# Small head on MASSIVE body (funny proportion)
	parts["head"] = _rect(parent, Vector2(-10, -78), Vector2(20, 18), skin)
	parts["brow"] = _rect(parent, Vector2(-11, -76), Vector2(22, 5), Color(0.3, 0.15, 0.1))

	# HUGE chest / shoulders
	parts["chest"] = _rect(parent, Vector2(-28, -60), Vector2(56, 30), muscle)
	parts["pec_l"] = _rect(parent, Vector2(-24, -56), Vector2(22, 14), muscle.lightened(0.08))
	parts["pec_r"] = _rect(parent, Vector2(2, -56), Vector2(22, 14), muscle.lightened(0.08))

	# Abs blocks
	for i in 3:
		parts["ab_%d" % i] = _rect(parent, Vector2(-10, -30 - i * 8), Vector2(20, 6), muscle.darkened(0.05))

	# MASSIVE arms (wider than player is tall)
	parts["arm_l"] = _rect(parent, Vector2(-42, -58), Vector2(16, 38), muscle)
	parts["bicep_l"] = _rect(parent, Vector2(-44, -52), Vector2(18, 16), muscle.lightened(0.12))
	parts["arm_r"] = _rect(parent, Vector2(26, -58), Vector2(16, 38), muscle)
	parts["bicep_r"] = _rect(parent, Vector2(24, -52), Vector2(18, 16), muscle.lightened(0.12))

	# Thick trunk
	parts["waist"] = _rect(parent, Vector2(-18, -30), Vector2(36, 14), muscle.darkened(0.08))

	# Tree-trunk legs
	parts["leg_l"] = _rect(parent, Vector2(-20, -16), Vector2(16, 16), muscle.darkened(0.12))
	parts["leg_r"] = _rect(parent, Vector2(4, -16), Vector2(16, 16), muscle.darkened(0.12))

	parent.scale = Vector2(1.15, 1.15)
	return parts


static func build_mega_boss(parent: Node2D) -> Dictionary:
	var parts := build_buff_enemy(parent, Color(0.55, 0.2, 0.15))
	parent.scale = Vector2(1.55, 1.55)

	# Boss crown / spikes
	_rect(parent, Vector2(-14, -88), Vector2(8, 12), Color(0.9, 0.75, 0.1))
	_rect(parent, Vector2(-4, -92), Vector2(8, 16), Color(0.9, 0.75, 0.1))
	_rect(parent, Vector2(6, -88), Vector2(8, 12), Color(0.9, 0.75, 0.1))

	# Glowing eyes
	_rect(parent, Vector2(-7, -72), Vector2(5, 4), Color(1.0, 0.2, 0.1))
	_rect(parent, Vector2(2, -72), Vector2(5, 4), Color(1.0, 0.2, 0.1))

	return parts


static func add_frost_overlay(parent: Node2D) -> Node2D:
	var frost := Node2D.new()
	frost.name = "FrostOverlay"
	for i in 6:
		var spike := _rect(frost, Vector2(randf_range(-20, 10), randf_range(-70, -10)),
			Vector2(4, randf_range(8, 18)), Color(0.7, 0.92, 1.0, 0.85))
		spike.rotation = randf_range(-0.4, 0.4)
	parent.add_child(frost)
	return frost


static func remove_frost_overlay(parent: Node2D) -> void:
	var frost = parent.get_node_or_null("FrostOverlay")
	if frost:
		frost.queue_free()


static func _rect(parent: Node, pos: Vector2, size: Vector2, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = size
	r.color = color
	parent.add_child(r)
	return r


static func _clear_children(parent: Node) -> void:
	for child in parent.get_children():
		child.queue_free()
