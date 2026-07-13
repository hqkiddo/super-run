class_name CharacterVisual
extends RefCounted

## Detailed block-art characters — handsome prince, beautiful princess, ugly villains.


static func build_prince(parent: Node2D, weapon_id: String = "bare_hands") -> void:
	_clear(parent)
	var skin := Color(0.96, 0.84, 0.72)
	var hair := Color(0.72, 0.52, 0.22)
	var gold := Color(0.92, 0.78, 0.28)
	var navy := Color(0.12, 0.18, 0.42)
	var cape := Color(0.72, 0.1, 0.14)

	# Flowing cape (behind body)
	_poly(parent, PackedVector2Array([
		Vector2(-22, -44), Vector2(-30, 8), Vector2(-8, 4), Vector2(-6, -40)
	]), cape.darkened(0.15))
	_poly(parent, PackedVector2Array([
		Vector2(6, -40), Vector2(8, 4), Vector2(28, 8), Vector2(20, -44)
	]), cape)

	# Legs — tall, athletic
	_rect(parent, Vector2(-9, -22), Vector2(7, 22), navy.darkened(0.1))
	_rect(parent, Vector2(2, -22), Vector2(7, 22), navy.darkened(0.1))
	_rect(parent, Vector2(-11, -2), Vector2(11, 5), Color(0.15, 0.1, 0.08))
	_rect(parent, Vector2(0, -2), Vector2(11, 5), Color(0.15, 0.1, 0.08))
	_rect(parent, Vector2(-10, 0), Vector2(12, 3), gold)  # boot trim
	_rect(parent, Vector2(0, 0), Vector2(12, 3), gold)

	# Torso — broad shoulders, fitted royal coat
	_rect(parent, Vector2(-14, -46), Vector2(28, 26), navy)
	_rect(parent, Vector2(-12, -44), Vector2(24, 22), Color(0.95, 0.96, 0.98))
	_rect(parent, Vector2(-2, -44), Vector2(4, 22), gold)  # coat buttons
	for y in [-40, -34, -28]:
		_rect(parent, Vector2(-1, y), Vector2(2, 2), gold.lightened(0.1))
	_rect(parent, Vector2(-14, -46), Vector2(6, 10), navy.lightened(0.08))  # shoulder
	_rect(parent, Vector2(8, -46), Vector2(6, 10), navy.lightened(0.08))

	# Arms
	_rect(parent, Vector2(-20, -44), Vector2(7, 20), Color(0.94, 0.96, 0.99))
	_rect(parent, Vector2(13, -44), Vector2(7, 20), Color(0.94, 0.96, 0.99))
	if weapon_id == "bare_hands" or weapon_id == "":
		_rect(parent, Vector2(-24, -28), Vector2(10, 10), skin)
		_rect(parent, Vector2(14, -28), Vector2(10, 10), skin)
		_rect(parent, Vector2(-23, -30), Vector2(8, 4), skin.darkened(0.08))
		_rect(parent, Vector2(15, -30), Vector2(8, 4), skin.darkened(0.08))
	else:
		_rect(parent, Vector2(-21, -26), Vector2(8, 6), skin)
		_rect(parent, Vector2(13, -26), Vector2(8, 6), skin)

	if weapon_id != "bare_hands" and weapon_id != "":
		_build_hip_weapon(parent, weapon_id)

	# Neck
	_rect(parent, Vector2(-4, -50), Vector2(8, 6), skin.darkened(0.05))

	# Head — chiseled, handsome proportions
	_rect(parent, Vector2(-10, -68), Vector2(20, 20), skin)
	_rect(parent, Vector2(-9, -66), Vector2(18, 8), skin.lightened(0.04))  # forehead highlight
	# Strong jaw shadow
	_rect(parent, Vector2(-8, -54), Vector2(16, 4), skin.darkened(0.08))
	# Eyes — bright, heroic
	_rect(parent, Vector2(-7, -62), Vector2(5, 4), Color.WHITE)
	_rect(parent, Vector2(2, -62), Vector2(5, 4), Color.WHITE)
	_rect(parent, Vector2(-6, -61), Vector2(3, 3), Color(0.15, 0.45, 0.85))
	_rect(parent, Vector2(3, -61), Vector2(3, 3), Color(0.15, 0.45, 0.85))
	_rect(parent, Vector2(-5, -62), Vector2(1, 1), Color.WHITE)  # eye sparkle
	_rect(parent, Vector2(4, -62), Vector2(1, 1), Color.WHITE)
	# Brows
	_rect(parent, Vector2(-8, -64), Vector2(6, 2), hair.darkened(0.2))
	_rect(parent, Vector2(2, -64), Vector2(6, 2), hair.darkened(0.2))
	# Nose + confident smile
	_rect(parent, Vector2(-1, -58), Vector2(2, 3), skin.darkened(0.06))
	_rect(parent, Vector2(-4, -55), Vector2(8, 2), Color(0.82, 0.38, 0.38))

	# Hair — styled, golden, swept back
	_poly(parent, PackedVector2Array([
		Vector2(-12, -70), Vector2(-14, -58), Vector2(-10, -52), Vector2(-6, -56)
	]), hair)
	_poly(parent, PackedVector2Array([
		Vector2(12, -70), Vector2(14, -58), Vector2(10, -52), Vector2(6, -56)
	]), hair)
	_rect(parent, Vector2(-12, -74), Vector2(24, 10), hair)
	_rect(parent, Vector2(-8, -76), Vector2(16, 5), hair.lightened(0.12))
	# Small golden crown
	_rect(parent, Vector2(-6, -78), Vector2(12, 4), gold)
	_rect(parent, Vector2(-2, -82), Vector2(4, 5), gold.lightened(0.15))

	parent.scale = Vector2(1.05, 1.05)


static func spawn_weapon_slash(root: Node, origin: Vector2, facing: float, weapon_id: String) -> void:
	if weapon_id == "bare_hands" or weapon_id == "":
		_spawn_punch_vfx(root, origin, facing)
		return
	var style := _weapon_style(weapon_id)
	var slash := Node2D.new()
	slash.position = origin
	slash.scale.x = facing
	root.add_child(slash)

	# Sharp slash arc — gleaming cutting edge
	_poly(slash, PackedVector2Array([
		Vector2(8, -6), Vector2(52, -2), Vector2(58, 0), Vector2(52, 2), Vector2(8, 6), Vector2(20, 0)
	]), style.slash_color)
	_poly(slash, PackedVector2Array([
		Vector2(12, -3), Vector2(54, -1), Vector2(56, 0), Vector2(54, 1), Vector2(12, 3)
	]), style.edge.lightened(0.35))
	# Tip spark lines
	for i in 3:
		var spark := ColorRect.new()
		spark.size = Vector2(10, 2)
		spark.position = Vector2(44 + i * 5, -1 + i * 1.5)
		spark.rotation = -0.2 + i * 0.2
		spark.color = Color(1, 1, 1, 0.85)
		slash.add_child(spark)

	if weapon_id == "flame_sword":
		_poly(slash, PackedVector2Array([
			Vector2(24, -10), Vector2(50, 0), Vector2(24, 10)
		]), Color(1.0, 0.45, 0.1, 0.45))

	slash.modulate.a = 0.95
	var tween := slash.create_tween()
	tween.tween_property(slash, "modulate:a", 0.0, 0.18)
	tween.parallel().tween_property(slash, "scale", Vector2(facing * 1.15, 1.15), 0.18)
	tween.finished.connect(slash.queue_free)


static func _spawn_punch_vfx(root: Node, origin: Vector2, facing: float) -> void:
	var punch := Node2D.new()
	punch.position = origin
	punch.scale.x = facing
	root.add_child(punch)
	_poly(punch, PackedVector2Array([
		Vector2(10, -8), Vector2(34, -4), Vector2(38, 0), Vector2(34, 4), Vector2(10, 8)
	]), Color(0.96, 0.84, 0.72, 0.75))
	for i in 3:
		var whoosh := ColorRect.new()
		whoosh.size = Vector2(8, 2)
		whoosh.position = Vector2(16 + i * 6, -2 + i)
		whoosh.color = Color(1, 1, 1, 0.55)
		punch.add_child(whoosh)
	var tween := punch.create_tween()
	tween.tween_property(punch, "modulate:a", 0.0, 0.12)
	tween.parallel().tween_property(punch, "position:x", origin.x + facing * 12, 0.12)
	tween.finished.connect(punch.queue_free)


static func _weapon_style(weapon_id: String) -> Dictionary:
	match weapon_id:
		"silver_blade":
			return {
				"blade": Color(0.82, 0.88, 0.95),
				"edge": Color(0.95, 0.98, 1.0),
				"guard": Color(0.75, 0.78, 0.85),
				"grip": Color(0.25, 0.15, 0.1),
				"pommel": Color(0.7, 0.75, 0.9),
				"slash_color": Color(0.75, 0.85, 1.0, 0.75),
			}
		"flame_sword":
			return {
				"blade": Color(0.95, 0.55, 0.15),
				"edge": Color(1.0, 0.85, 0.35),
				"guard": Color(0.35, 0.12, 0.08),
				"grip": Color(0.15, 0.08, 0.05),
				"pommel": Color(0.9, 0.25, 0.1),
				"slash_color": Color(1.0, 0.5, 0.1, 0.8),
			}
		"royal_lance":
			return {
				"blade": Color(0.88, 0.9, 0.95),
				"edge": Color(1.0, 1.0, 1.0),
				"guard": Color(0.92, 0.78, 0.28),
				"grip": Color(0.45, 0.28, 0.12),
				"pommel": Color(0.92, 0.78, 0.28),
				"slash_color": Color(0.85, 0.9, 1.0, 0.7),
			}
		"holy_hammer":
			return {
				"blade": Color(0.92, 0.88, 0.5),
				"edge": Color(1.0, 0.98, 0.75),
				"guard": Color(0.55, 0.45, 0.2),
				"grip": Color(0.3, 0.2, 0.12),
				"pommel": Color(0.95, 0.85, 0.3),
				"slash_color": Color(1.0, 0.95, 0.5, 0.8),
			}
		_:
			return {
				"blade": Color(0.62, 0.64, 0.68),
				"edge": Color(0.78, 0.8, 0.85),
				"guard": Color(0.92, 0.78, 0.28),
				"grip": Color(0.35, 0.22, 0.12),
				"pommel": Color(0.92, 0.78, 0.28),
				"slash_color": Color(0.85, 0.9, 0.95, 0.7),
			}


static func _build_hip_weapon(parent: Node2D, weapon_id: String) -> void:
	if weapon_id == "royal_lance":
		_build_hip_lance(parent, weapon_id)
	elif weapon_id == "holy_hammer":
		_build_hip_hammer(parent, weapon_id)
	else:
		_build_hip_sword(parent, weapon_id)


static func _build_hip_sword(parent: Node2D, weapon_id: String) -> void:
	var style := _weapon_style(weapon_id)
	var sword := Node2D.new()
	sword.position = Vector2(14, -34)
	sword.rotation = 0.35
	parent.add_child(sword)

	# Leather grip
	_rect(sword, Vector2(-10, -2.5), Vector2(9, 5), style.grip)
	_rect(sword, Vector2(-10, -1), Vector2(9, 1), style.grip.lightened(0.08))

	# Gold crossguard — sharp wings
	_poly(sword, PackedVector2Array([
		Vector2(-1, -7), Vector2(5, -7), Vector2(6, -2), Vector2(6, 2), Vector2(5, 7), Vector2(-1, 7), Vector2(0, 0)
	]), style.guard)
	_poly(sword, PackedVector2Array([
		Vector2(5, -8), Vector2(9, -6), Vector2(6, -2)
	]), style.guard.lightened(0.12))
	_poly(sword, PackedVector2Array([
		Vector2(5, 8), Vector2(9, 6), Vector2(6, 2)
	]), style.guard.lightened(0.12))

	# Sharp tapered blade
	_poly(sword, PackedVector2Array([
		Vector2(5, -3), Vector2(28, -1.5), Vector2(34, 0), Vector2(28, 1.5), Vector2(5, 3)
	]), style.blade)
	# Gleaming edge bevel
	_poly(sword, PackedVector2Array([
		Vector2(8, -2.2), Vector2(32, -0.6), Vector2(33, -0.2)
	]), style.edge)
	_poly(sword, PackedVector2Array([
		Vector2(8, 2.2), Vector2(32, 0.6), Vector2(33, 0.2)
	]), style.edge.darkened(0.08))
	# Dark fuller groove (makes blade look sharp)
	_rect(sword, Vector2(10, -0.6), Vector2(18, 1.2), style.blade.darkened(0.18))

	# Jewel pommel
	_poly(sword, PackedVector2Array([
		Vector2(-12, -3.5), Vector2(-8, 0), Vector2(-12, 3.5)
	]), style.pommel)
	_rect(sword, Vector2(-11, -1.5), Vector2(2, 3), Color(1, 1, 1, 0.35))


static func _build_hip_lance(parent: Node2D, weapon_id: String) -> void:
	var style := _weapon_style(weapon_id)
	var lance := Node2D.new()
	lance.position = Vector2(10, -40)
	lance.rotation = -0.5
	parent.add_child(lance)
	_rect(lance, Vector2(-6, -1.5), Vector2(38, 3), style.grip)
	_poly(lance, PackedVector2Array([
		Vector2(32, -2), Vector2(48, 0), Vector2(32, 2)
	]), style.blade)
	_poly(lance, PackedVector2Array([
		Vector2(34, -1.2), Vector2(46, 0), Vector2(34, 1.2)
	]), style.edge)
	_poly(lance, PackedVector2Array([
		Vector2(-8, -5), Vector2(0, -5), Vector2(0, 5), Vector2(-8, 5)
	]), style.guard)


static func _build_hip_hammer(parent: Node2D, weapon_id: String) -> void:
	var style := _weapon_style(weapon_id)
	var hammer := Node2D.new()
	hammer.position = Vector2(12, -36)
	parent.add_child(hammer)
	_rect(hammer, Vector2(-4, -2), Vector2(16, 4), style.grip)
	_rect(hammer, Vector2(10, -8), Vector2(14, 16), style.blade)
	_rect(hammer, Vector2(11, -9), Vector2(4, 14), style.edge)
	_poly(hammer, PackedVector2Array([
		Vector2(22, -6), Vector2(26, 0), Vector2(22, 6)
	]), style.pommel)


static func build_villain(parent: Node2D) -> void:
	_clear(parent)
	var rot_skin := Color(0.55, 0.62, 0.42)
	var rot_skin_dark := rot_skin.darkened(0.2)
	var robe := Color(0.18, 0.06, 0.22)
	var wart := Color(0.35, 0.28, 0.2)

	# Hunched back lump
	_poly(parent, PackedVector2Array([
		Vector2(-20, -72), Vector2(-34, -48), Vector2(-28, -20), Vector2(-14, -40)
	]), robe.darkened(0.15))

	# Robe — torn, filthy
	_poly(parent, PackedVector2Array([
		Vector2(-32, -64), Vector2(34, -58), Vector2(38, 10), Vector2(-36, 6)
	]), robe)
	for i in 4:
		_rect(parent, Vector2(-28 + i * 16, 2), Vector2(8, 6), robe.lightened(0.06))

	# Twisted legs
	_rect(parent, Vector2(-18, -18), Vector2(14, 18), robe.darkened(0.1))
	_rect(parent, Vector2(4, -16), Vector2(14, 18), robe.darkened(0.12))
	_rect(parent, Vector2(-20, 0), Vector2(16, 6), Color(0.12, 0.08, 0.1))
	_rect(parent, Vector2(2, 0), Vector2(16, 6), Color(0.12, 0.08, 0.1))

	# One shoulder higher — hunch
	_rect(parent, Vector2(-30, -66), Vector2(20, 28), robe.darkened(0.08))
	_rect(parent, Vector2(10, -60), Vector2(18, 24), robe)

	# Gnarled arms
	_rect(parent, Vector2(-38, -58), Vector2(12, 10), rot_skin_dark)
	_rect(parent, Vector2(-40, -50), Vector2(10, 22), rot_skin)
	_rect(parent, Vector2(26, -56), Vector2(12, 10), rot_skin_dark)
	_rect(parent, Vector2(28, -48), Vector2(10, 24), rot_skin)
	# Claw hands
	_rect(parent, Vector2(-42, -28), Vector2(14, 8), rot_skin.darkened(0.15))
	_rect(parent, Vector2(30, -26), Vector2(14, 8), rot_skin.darkened(0.15))

	# Crooked staff
	_rect(parent, Vector2(34, -90), Vector2(5, 90), Color(0.28, 0.16, 0.08))
	_rect(parent, Vector2(30, -92), Vector2(14, 10), Color(0.5, 0.15, 0.55))

	# Neck — long, creepy
	_rect(parent, Vector2(-6, -82), Vector2(10, 12), rot_skin.darkened(0.1))

	# Ugly head — oversized nose, bulging eyes
	_rect(parent, Vector2(-16, -108), Vector2(30, 28), rot_skin)
	# Warts
	_rect(parent, Vector2(-12, -100), Vector2(4, 4), wart)
	_rect(parent, Vector2(8, -96), Vector2(5, 5), wart)
	_rect(parent, Vector2(-4, -88), Vector2(3, 3), wart)
	# Huge crooked nose
	_poly(parent, PackedVector2Array([
		Vector2(-2, -96), Vector2(10, -90), Vector2(6, -82), Vector2(-4, -86)
	]), rot_skin_dark)
	# Bulging mismatched eyes
	_rect(parent, Vector2(-12, -102), Vector2(8, 7), Color(0.9, 0.95, 0.3))
	_rect(parent, Vector2(4, -100), Vector2(6, 6), Color(0.85, 0.2, 0.2))
	_rect(parent, Vector2(-10, -100), Vector2(3, 3), Color(0.1, 0.1, 0.1))
	_rect(parent, Vector2(5, -98), Vector2(2, 2), Color(0.1, 0.1, 0.1))
	# Evil grin — broken teeth
	_rect(parent, Vector2(-10, -90), Vector2(18, 5), Color(0.15, 0.05, 0.08))
	_rect(parent, Vector2(-8, -89), Vector2(3, 3), Color(0.92, 0.9, 0.82))
	_rect(parent, Vector2(-2, -89), Vector2(2, 2), Color(0.5, 0.45, 0.4))  # missing tooth gap
	_rect(parent, Vector2(2, -89), Vector2(3, 3), Color(0.92, 0.9, 0.82))
	_rect(parent, Vector2(7, -89), Vector2(2, 2), Color(0.92, 0.9, 0.82))
	# Sparse greasy hair
	_rect(parent, Vector2(-14, -112), Vector2(8, 8), Color(0.15, 0.1, 0.08))
	_rect(parent, Vector2(4, -114), Vector2(10, 10), Color(0.12, 0.08, 0.06))
	_rect(parent, Vector2(-6, -116), Vector2(6, 6), Color(0.18, 0.12, 0.08))

	parent.scale = Vector2(1.3, 1.3)


static func build_corrupted_princess(parent: Node2D, corruption_type: String = "alligator", cured: bool = false) -> void:
	_clear(parent)
	_build_princess_beautiful_half(parent)
	if cured:
		_build_princess_cured_right_half(parent)
	else:
		match corruption_type:
			"alligator":
				_build_alligator_half(parent)
			"snake":
				_build_snake_half(parent)
			"dinosaur":
				_build_dinosaur_half(parent)
			"spider":
				_build_spider_half(parent)
			"wolf":
				_build_wolf_half(parent)
			"dragon":
				_build_dragon_half(parent)
			"crab":
				_build_crab_half(parent)
			"bat":
				_build_bat_half(parent)
			_:
				_build_alligator_half(parent)
	parent.scale = Vector2(1.15, 1.15)


static func _build_princess_beautiful_half(parent: Node2D) -> void:
	var skin := Color(0.99, 0.88, 0.78)
	var hair := Color(0.95, 0.78, 0.35)
	var gown := Color(0.92, 0.35, 0.62)
	var gown_light := Color(0.98, 0.55, 0.75)
	var gold := Color(0.95, 0.82, 0.35)

	# === BEAUTIFUL PRINCESS HALF (left) ===
	# Flowing gown skirt
	_poly(parent, PackedVector2Array([
		Vector2(-48, -18), Vector2(-52, 30), Vector2(-8, 34), Vector2(-6, -16)
	]), gown)
	_poly(parent, PackedVector2Array([
		Vector2(-44, -14), Vector2(-46, 24), Vector2(-12, 26), Vector2(-10, -12)
	]), gown_light)
	# Bodice
	_rect(parent, Vector2(-42, -58), Vector2(22, 42), gown)
	_rect(parent, Vector2(-40, -56), Vector2(8, 36), gown_light)
	_rect(parent, Vector2(-38, -54), Vector2(3, 30), Color.WHITE)  # dress shimmer

	# Graceful arm
	_rect(parent, Vector2(-46, -54), Vector2(7, 22), skin)
	_rect(parent, Vector2(-48, -34), Vector2(6, 6), skin.lightened(0.03))

	# Elegant leg (visible before cure on left)
	_rect(parent, Vector2(-28, -18), Vector2(7, 20), skin)
	_rect(parent, Vector2(-30, 0), Vector2(9, 4), Color(0.92, 0.75, 0.82))  # slipper

	# Neck
	_rect(parent, Vector2(-30, -64), Vector2(8, 8), skin.darkened(0.04))

	# Beautiful face
	_rect(parent, Vector2(-36, -86), Vector2(18, 22), skin)
	_rect(parent, Vector2(-34, -84), Vector2(14, 8), skin.lightened(0.05))
	# Big pretty eyes
	_rect(parent, Vector2(-32, -80), Vector2(5, 5), Color.WHITE)
	_rect(parent, Vector2(-31, -79), Vector2(3, 4), Color(0.25, 0.55, 0.85))
	_rect(parent, Vector2(-30, -80), Vector2(1, 1), Color.WHITE)
	# Soft cheek blush
	_rect(parent, Vector2(-34, -74), Vector2(4, 3), Color(0.95, 0.55, 0.6, 0.55))
	# Gentle smile
	_rect(parent, Vector2(-30, -70), Vector2(6, 2), Color(0.82, 0.42, 0.45))
	# Long flowing hair
	_poly(parent, PackedVector2Array([
		Vector2(-38, -88), Vector2(-44, -40), Vector2(-36, -36), Vector2(-32, -82)
	]), hair)
	_poly(parent, PackedVector2Array([
		Vector2(-20, -88), Vector2(-18, -38), Vector2(-26, -36), Vector2(-28, -82)
	]), hair.lightened(0.08))
	_rect(parent, Vector2(-38, -94), Vector2(22, 12), hair)
	# Tiara
	_rect(parent, Vector2(-32, -96), Vector2(12, 4), gold)
	_rect(parent, Vector2(-28, -100), Vector2(4, 5), gold.lightened(0.2))
	_rect(parent, Vector2(-22, -98), Vector2(3, 4), Color(0.4, 0.75, 0.95))


static func _build_princess_cured_right_half(parent: Node2D) -> void:
	var skin := Color(0.99, 0.88, 0.78)
	var hair := Color(0.95, 0.78, 0.35)
	var gown := Color(0.92, 0.35, 0.62)
	var gown_light := Color(0.98, 0.55, 0.75)
	var gold := Color(0.95, 0.82, 0.35)
	_poly(parent, PackedVector2Array([
		Vector2(-4, -18), Vector2(-2, 30), Vector2(44, 34), Vector2(40, -16)
	]), gown)
	_poly(parent, PackedVector2Array([
		Vector2(0, -14), Vector2(2, 24), Vector2(38, 26), Vector2(36, -12)
	]), gown_light)
	_rect(parent, Vector2(-2, -58), Vector2(22, 42), gown)
	_rect(parent, Vector2(6, -54), Vector2(8, 22), skin)
	_rect(parent, Vector2(18, -18), Vector2(7, 20), skin)
	_rect(parent, Vector2(16, 0), Vector2(9, 4), Color(0.92, 0.75, 0.82))
	_rect(parent, Vector2(-2, -64), Vector2(8, 8), skin.darkened(0.04))
	_rect(parent, Vector2(-2, -86), Vector2(18, 22), skin)
	_rect(parent, Vector2(2, -80), Vector2(5, 5), Color.WHITE)
	_rect(parent, Vector2(3, -79), Vector2(3, 4), Color(0.25, 0.55, 0.85))
	_rect(parent, Vector2(0, -74), Vector2(4, 3), Color(0.95, 0.55, 0.6, 0.55))
	_rect(parent, Vector2(2, -70), Vector2(6, 2), Color(0.82, 0.42, 0.45))
	_poly(parent, PackedVector2Array([
		Vector2(16, -88), Vector2(22, -40), Vector2(14, -36), Vector2(10, -82)
	]), hair)
	_rect(parent, Vector2(-2, -94), Vector2(22, 12), hair)
	_rect(parent, Vector2(2, -96), Vector2(12, 4), gold)


static func _build_alligator_half(parent: Node2D) -> void:
		var scale_green := Color(0.28, 0.58, 0.32)
		var scale_dark := scale_green.darkened(0.2)
		_poly(parent, PackedVector2Array([
			Vector2(-4, -18), Vector2(0, 28), Vector2(46, 32), Vector2(38, -14)
		]), scale_dark)
		# Scales
		for row in 3:
			for col in 4:
				_rect(parent, Vector2(-2 + col * 9, -12 + row * 10), Vector2(6, 7), scale_green if (row + col) % 2 == 0 else scale_dark)
		# Thick reptile arm
		_rect(parent, Vector2(8, -52), Vector2(14, 12), scale_dark)
		_rect(parent, Vector2(10, -42), Vector2(12, 20), scale_green)
		# Clawed foot
		_rect(parent, Vector2(14, -16), Vector2(16, 12), scale_green)
		_rect(parent, Vector2(24, -6), Vector2(18, 8), scale_dark)
		_rect(parent, Vector2(36, -4), Vector2(8, 4), scale_green.darkened(0.15))
		# Long tail
		_poly(parent, PackedVector2Array([
			Vector2(30, 8), Vector2(58, 14), Vector2(72, 8), Vector2(54, 2)
		]), scale_green)
		_poly(parent, PackedVector2Array([
			Vector2(56, 10), Vector2(74, 6), Vector2(70, 2), Vector2(54, 6)
		]), scale_dark)
		# Reptile head half
		_rect(parent, Vector2(-2, -86), Vector2(22, 20), scale_green)
		_rect(parent, Vector2(10, -84), Vector2(14, 10), scale_dark)
		# Yellow reptile eye
		_rect(parent, Vector2(6, -80), Vector2(7, 6), Color(0.95, 0.9, 0.2))
		_rect(parent, Vector2(8, -79), Vector2(3, 4), Color(0.1, 0.1, 0.1))
		# Snout + teeth
		_poly(parent, PackedVector2Array([
			Vector2(14, -78), Vector2(28, -74), Vector2(26, -68), Vector2(12, -72)
		]), scale_dark)
		for i in 4:
			_rect(parent, Vector2(14 + i * 3, -71), Vector2(2, 4), Color(0.92, 0.92, 0.88))


static func _build_snake_half(parent: Node2D) -> void:
	var green := Color(0.2, 0.62, 0.28)
	var green_dark := green.darkened(0.2)
	_poly(parent, PackedVector2Array([
		Vector2(-4, -18), Vector2(2, 30), Vector2(40, 34), Vector2(36, -14)
	]), green_dark)
	for row in 3:
		for col in 4:
			_rect(parent, Vector2(0 + col * 8, -10 + row * 9), Vector2(5, 6), green if (row + col) % 2 == 0 else green_dark)
	# Coiling snake tail
	_poly(parent, PackedVector2Array([
		Vector2(20, 10), Vector2(50, 20), Vector2(70, 6), Vector2(44, -2)
	]), green)
	_poly(parent, PackedVector2Array([
		Vector2(48, 14), Vector2(68, 2), Vector2(58, -4), Vector2(38, 4)
	]), green_dark)
	_rect(parent, Vector2(8, -52), Vector2(12, 18), green)
	_rect(parent, Vector2(-2, -86), Vector2(20, 18), green)
	_rect(parent, Vector2(12, -82), Vector2(16, 8), green_dark)
	_rect(parent, Vector2(8, -78), Vector2(5, 4), Color(0.9, 0.2, 0.2))  # slit eye
	_poly(parent, PackedVector2Array([
		Vector2(18, -76), Vector2(32, -74), Vector2(28, -70), Vector2(16, -72)
	]), green_dark)
	_rect(parent, Vector2(22, -70), Vector2(2, 3), Color(0.95, 0.95, 0.9))


static func _build_dinosaur_half(parent: Node2D) -> void:
	var dino := Color(0.45, 0.55, 0.22)
	var dino_dark := dino.darkened(0.18)
	_poly(parent, PackedVector2Array([
		Vector2(-4, -18), Vector2(0, 32), Vector2(48, 36), Vector2(40, -14)
	]), dino_dark)
	for row in 3:
		for col in 4:
			_rect(parent, Vector2(-2 + col * 10, -8 + row * 10), Vector2(7, 7), dino if (row + col) % 2 == 0 else dino_dark)
	# Spiked dino tail
	_poly(parent, PackedVector2Array([
		Vector2(28, 8), Vector2(62, 16), Vector2(78, 4), Vector2(50, -2)
	]), dino)
	for i in 3:
		_poly(parent, PackedVector2Array([
			Vector2(36 + i * 14, 0), Vector2(40 + i * 14, -10), Vector2(44 + i * 14, 0)
		]), Color(0.6, 0.5, 0.35))
	_rect(parent, Vector2(6, -50), Vector2(16, 22), dino)
	_rect(parent, Vector2(-2, -88), Vector2(24, 22), dino)
	_rect(parent, Vector2(10, -90), Vector2(18, 12), dino_dark)
	_rect(parent, Vector2(6, -82), Vector2(6, 5), Color(0.95, 0.85, 0.2))
	_rect(parent, Vector2(20, -84), Vector2(8, 6), dino_dark)
	for i in 3:
		_rect(parent, Vector2(18 + i * 3, -76), Vector2(2, 4), Color(0.92, 0.9, 0.85))


static func _build_spider_half(parent: Node2D) -> void:
	var spider := Color(0.18, 0.12, 0.14)
	var spider_red := Color(0.55, 0.1, 0.12)
	_poly(parent, PackedVector2Array([
		Vector2(-4, -18), Vector2(0, 28), Vector2(44, 32), Vector2(38, -14)
	]), spider)
	# Spider legs
	for i in 6:
		var angle := -0.8 + i * 0.28
		var leg_len := 28.0 + (i % 2) * 8.0
		var end := Vector2(18 + cos(angle) * leg_len, -8 + sin(angle) * leg_len * 0.5)
		_poly(parent, PackedVector2Array([
			Vector2(12, -8), Vector2(18, -12), end, Vector2(14, -4)
		]), spider.darkened(0.1))
	# Abdomen
	_poly(parent, PackedVector2Array([
		Vector2(8, -4), Vector2(34, 8), Vector2(48, 24), Vector2(20, 20)
	]), spider_red)
	_rect(parent, Vector2(14, 8), Vector2(6, 6), Color(0.9, 0.9, 0.2))  # hourglass mark
	_rect(parent, Vector2(-2, -86), Vector2(22, 20), spider)
	# Multiple eyes
	for ex in [4, 10, 16, 22]:
		_rect(parent, Vector2(ex, -82), Vector2(4, 4), Color(0.95, 0.2, 0.2))
		_rect(parent, Vector2(ex + 1, -81), Vector2(2, 2), Color(0.05, 0.05, 0.05))
	_poly(parent, PackedVector2Array([
		Vector2(14, -76), Vector2(26, -74), Vector2(22, -70), Vector2(12, -72)
	]), spider.darkened(0.15))


static func _build_wolf_half(parent: Node2D) -> void:
	var fur := Color(0.45, 0.42, 0.48)
	var fur_dark := fur.darkened(0.2)
	_poly(parent, PackedVector2Array([
		Vector2(-4, -18), Vector2(0, 30), Vector2(44, 34), Vector2(38, -14)
	]), fur_dark)
	for row in 3:
		for col in 4:
			_rect(parent, Vector2(0 + col * 9, -8 + row * 10), Vector2(6, 7), fur if (row + col) % 2 == 0 else fur_dark)
	# Bushy tail
	_poly(parent, PackedVector2Array([
		Vector2(22, 6), Vector2(50, 12), Vector2(62, 4), Vector2(40, -2)
	]), fur)
	_rect(parent, Vector2(8, -50), Vector2(14, 20), fur)
	# Wolf head — snout, ears
	_rect(parent, Vector2(-2, -88), Vector2(22, 20), fur)
	_poly(parent, PackedVector2Array([
		Vector2(2, -92), Vector2(6, -100), Vector2(10, -92)
	]), fur_dark)
	_poly(parent, PackedVector2Array([
		Vector2(14, -92), Vector2(18, -100), Vector2(22, -92)
	]), fur_dark)
	_rect(parent, Vector2(8, -78), Vector2(6, 5), Color(0.95, 0.85, 0.2))
	_poly(parent, PackedVector2Array([
		Vector2(16, -76), Vector2(30, -74), Vector2(26, -68), Vector2(14, -70)
	]), fur_dark)
	for i in 3:
		_rect(parent, Vector2(18 + i * 3, -69), Vector2(2, 4), Color(0.95, 0.95, 0.9))


static func _build_dragon_half(parent: Node2D) -> void:
	var scale := Color(0.75, 0.18, 0.12)
	var scale_dark := scale.darkened(0.18)
	_poly(parent, PackedVector2Array([
		Vector2(-4, -18), Vector2(0, 32), Vector2(48, 36), Vector2(40, -14)
	]), scale_dark)
	for row in 3:
		for col in 4:
			_rect(parent, Vector2(-2 + col * 10, -8 + row * 10), Vector2(7, 7), scale if (row + col) % 2 == 0 else scale_dark)
	# Wing stub
	_poly(parent, PackedVector2Array([
		Vector2(10, -48), Vector2(42, -56), Vector2(38, -36), Vector2(14, -40)
	]), Color(0.55, 0.12, 0.1, 0.85))
	# Fiery tail
	_poly(parent, PackedVector2Array([
		Vector2(28, 8), Vector2(64, 14), Vector2(76, 2), Vector2(48, -2)
	]), scale)
	_poly(parent, PackedVector2Array([
		Vector2(60, 8), Vector2(72, 0), Vector2(64, -4)
	]), Color(1.0, 0.5, 0.1, 0.7))
	_rect(parent, Vector2(-2, -88), Vector2(24, 22), scale)
	_rect(parent, Vector2(8, -82), Vector2(8, 6), Color(1.0, 0.6, 0.15))
	_rect(parent, Vector2(6, -78), Vector2(6, 5), Color(0.95, 0.9, 0.2))
	_poly(parent, PackedVector2Array([
		Vector2(18, -76), Vector2(32, -72), Vector2(28, -66), Vector2(14, -70)
	]), scale_dark)


static func _build_crab_half(parent: Node2D) -> void:
	var shell := Color(0.85, 0.28, 0.2)
	var shell_dark := shell.darkened(0.15)
	_poly(parent, PackedVector2Array([
		Vector2(-4, -18), Vector2(0, 28), Vector2(44, 32), Vector2(38, -14)
	]), shell_dark)
	# Round shell back
	_poly(parent, PackedVector2Array([
		Vector2(8, -8), Vector2(36, -12), Vector2(46, 8), Vector2(24, 22), Vector2(6, 12)
	]), shell)
	# Big claws
	_poly(parent, PackedVector2Array([
		Vector2(12, -44), Vector2(28, -52), Vector2(32, -44), Vector2(18, -38)
	]), shell_dark)
	_poly(parent, PackedVector2Array([
		Vector2(14, -20), Vector2(30, -28), Vector2(28, -20), Vector2(16, -14)
	]), shell_dark)
	# Legs
	for i in 4:
		_rect(parent, Vector2(10 + i * 8, 4 + (i % 2) * 4), Vector2(4, 12), shell_dark)
	_rect(parent, Vector2(-2, -86), Vector2(20, 18), shell)
	_rect(parent, Vector2(10, -82), Vector2(10, 8), shell_dark)
	_rect(parent, Vector2(8, -76), Vector2(5, 4), Color(0.1, 0.1, 0.1))
	_rect(parent, Vector2(18, -74), Vector2(6, 3), Color(0.1, 0.1, 0.1))


static func _build_bat_half(parent: Node2D) -> void:
	var bat := Color(0.22, 0.16, 0.28)
	var bat_dark := bat.darkened(0.15)
	_poly(parent, PackedVector2Array([
		Vector2(-4, -18), Vector2(0, 28), Vector2(44, 32), Vector2(38, -14)
	]), bat_dark)
	# Huge wings
	_poly(parent, PackedVector2Array([
		Vector2(6, -50), Vector2(50, -70), Vector2(44, -40), Vector2(12, -42)
	]), Color(0.28, 0.2, 0.35, 0.9))
	_poly(parent, PackedVector2Array([
		Vector2(8, -20), Vector2(48, -36), Vector2(40, -12), Vector2(14, -14)
	]), Color(0.25, 0.18, 0.32, 0.85))
	_rect(parent, Vector2(-2, -86), Vector2(22, 20), bat)
	_rect(parent, Vector2(6, -80), Vector2(6, 5), Color(0.9, 0.15, 0.2))
	_rect(parent, Vector2(16, -80), Vector2(5, 5), Color(0.9, 0.15, 0.2))
	_poly(parent, PackedVector2Array([
		Vector2(4, -92), Vector2(8, -102), Vector2(12, -92)
	]), bat)
	_poly(parent, PackedVector2Array([
		Vector2(14, -92), Vector2(18, -102), Vector2(22, -92)
	]), bat)
	_poly(parent, PackedVector2Array([
		Vector2(14, -74), Vector2(26, -72), Vector2(22, -68), Vector2(12, -70)
	]), bat_dark)


static func build_minion(parent: Node2D) -> void:
	_clear(parent)
	var slime := Color(0.42, 0.55, 0.28)
	var slime_dark := slime.darkened(0.22)
	var pus := Color(0.78, 0.82, 0.35)

	# Blob body — lumpy, gross
	_poly(parent, PackedVector2Array([
		Vector2(-20, -44), Vector2(-24, -8), Vector2(-8, 6), Vector2(16, 2), Vector2(22, -36), Vector2(8, -52)
	]), slime)
	_poly(parent, PackedVector2Array([
		Vector2(-16, -40), Vector2(-18, -10), Vector2(-4, 0), Vector2(12, -4), Vector2(14, -34)
	]), slime_dark)
	# Pus bubbles
	_rect(parent, Vector2(-10, -28), Vector2(8, 8), pus)
	_rect(parent, Vector2(4, -20), Vector2(6, 6), pus.darkened(0.1))
	_rect(parent, Vector2(-4, -14), Vector2(5, 5), Color(0.6, 0.2, 0.2, 0.7))

	# Stubby twisted legs
	_rect(parent, Vector2(-14, -2), Vector2(12, 10), slime_dark)
	_rect(parent, Vector2(2, 0), Vector2(12, 10), slime.darkened(0.15))
	_rect(parent, Vector2(-16, 6), Vector2(8, 4), Color(0.2, 0.15, 0.1))
	_rect(parent, Vector2(4, 8), Vector2(8, 4), Color(0.2, 0.15, 0.1))

	# Droopy arms
	_rect(parent, Vector2(-24, -36), Vector2(10, 8), slime_dark)
	_rect(parent, Vector2(-26, -30), Vector2(8, 16), slime)
	_rect(parent, Vector2(16, -34), Vector2(10, 8), slime_dark)
	_rect(parent, Vector2(18, -28), Vector2(8, 18), slime)

	# Ugly head — one eye huge
	_rect(parent, Vector2(-14, -64), Vector2(26, 22), slime)
	_rect(parent, Vector2(-12, -62), Vector2(10, 10), Color(1.0, 0.95, 0.2))  # huge eye
	_rect(parent, Vector2(-8, -58), Vector2(4, 5), Color(0.05, 0.05, 0.05))
	_rect(parent, Vector2(6, -58), Vector2(5, 4), Color(0.9, 0.3, 0.3))  # tiny red eye
	# Dripping mouth
	_rect(parent, Vector2(-8, -50), Vector2(14, 4), Color(0.2, 0.08, 0.08))
	_rect(parent, Vector2(-2, -46), Vector2(3, 6), Color(0.55, 0.75, 0.2, 0.8))  # drool
	_rect(parent, Vector2(4, -44), Vector2(2, 5), Color(0.55, 0.75, 0.2, 0.8))
	# Warts / lumps on head
	_rect(parent, Vector2(-14, -66), Vector2(5, 5), slime_dark)
	_rect(parent, Vector2(8, -64), Vector2(6, 6), slime_dark)
	_rect(parent, Vector2(0, -68), Vector2(4, 4), pus)

	parent.scale = Vector2(0.95, 0.95)


static func _clear(parent: Node2D) -> void:
	for child in parent.get_children():
		child.queue_free()


static func _rect(parent: Node2D, pos: Vector2, size: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.position = pos
	rect.size = size
	rect.color = color
	parent.add_child(rect)
	return rect


static func _poly(parent: Node2D, points: PackedVector2Array, color: Color) -> Polygon2D:
	var poly := Polygon2D.new()
	poly.polygon = points
	poly.color = color
	parent.add_child(poly)
	return poly
