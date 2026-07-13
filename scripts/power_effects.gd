class_name PowerEffects
extends RefCounted

const CharacterVisual = preload("res://scripts/character_visual.gd")

## Realistic-looking power VFX using particles, tweens, and layered shapes.


static func speed_dash(parent: Node, from_pos: Vector2, direction: float, level: int) -> void:
	var root := Node2D.new()
	root.global_position = from_pos
	parent.add_child(root)

	# Wind streaks
	for i in 5:
		var streak := Line2D.new()
		streak.width = 3.0 - i * 0.4
		streak.default_color = Color(0.7, 0.9, 1.0, 0.6 - i * 0.1)
		var offset := Vector2(-direction * (20 + i * 18), randf_range(-20, 10))
		streak.add_point(offset)
		streak.add_point(offset + Vector2(-direction * (40 + level * 8), randf_range(-5, 5)))
		root.add_child(streak)
		var tween := root.create_tween()
		tween.tween_property(streak, "modulate:a", 0.0, 0.25 + i * 0.04)

	# Dust puff at feet
	_spawn_burst_particles(root, Vector2(0, 10), Color(0.6, 0.55, 0.45, 0.5), 8, 60.0)

	# Speed aura ring
	var ring := _create_ring(30.0 + level * 4, Color(0.5, 0.85, 1.0, 0.4))
	root.add_child(ring)
	var ring_tween := root.create_tween()
	ring_tween.tween_property(ring, "scale", Vector2(2.5, 1.2), 0.35)
	ring_tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.35)

	await root.get_tree().create_timer(0.5).timeout
	root.queue_free()


static func ice_trap(parent: Node, pos: Vector2, radius: float, level: int, on_hit: Callable) -> void:
	var root := Node2D.new()
	root.global_position = pos
	parent.add_child(root)

	# Ground frost circle — grows outward realistically
	var frost_base := _create_circle(radius * 2, Color(0.55, 0.82, 0.95, 0.35))
	frost_base.position = Vector2(-radius, -radius * 0.3)
	root.add_child(frost_base)
	frost_base.scale = Vector2(0.1, 0.1)
	var grow := root.create_tween()
	grow.tween_property(frost_base, "scale", Vector2(1.0, 0.6), 0.35).set_ease(Tween.EASE_OUT)

	# Icicle spikes shoot up from ground
	var spike_count := 6 + level * 2
	for i in spike_count:
		var angle := (TAU / spike_count) * i
		var dist := radius * randf_range(0.3, 0.9)
		var spike := Polygon2D.new()
		var h := randf_range(18, 35 + level * 5)
		spike.polygon = PackedVector2Array([
			Vector2(0, 0),
			Vector2(-4, 0),
			Vector2(0, -h),
			Vector2(4, 0),
		])
		spike.color = Color(0.65, 0.88, 1.0, 0.9)
		spike.position = Vector2(cos(angle) * dist, sin(angle) * dist * 0.3)
		spike.scale = Vector2(1, 0.01)
		root.add_child(spike)
		var spike_tween := root.create_tween()
		spike_tween.tween_property(spike, "scale:y", 1.0, 0.2 + i * 0.02).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

	# Cold mist particles
	_spawn_burst_particles(root, Vector2.ZERO, Color(0.8, 0.95, 1.0, 0.6), 16, 25.0)

	# Damage / freeze zone
	var zone := Area2D.new()
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	zone.add_child(shape)
	zone.collision_layer = 0
	zone.collision_mask = 4
	root.add_child(zone)
	zone.body_entered.connect(on_hit)

	# Crystalline shimmer
	var shimmer := _create_ring(radius * 1.5, Color(0.7, 0.95, 1.0, 0.25))
	root.add_child(shimmer)
	var shimmer_tween := root.create_tween()
	shimmer_tween.set_loops(3)
	shimmer_tween.tween_property(shimmer, "modulate:a", 0.05, 0.4)
	shimmer_tween.tween_property(shimmer, "modulate:a", 0.3, 0.4)

	await root.get_tree().create_timer(2.0 + level * 0.2).timeout
	root.queue_free()


static func fire_burst(parent: Node, pos: Vector2, direction: float, width: float, level: int, on_hit: Callable) -> void:
	var root := Node2D.new()
	root.global_position = pos
	parent.add_child(root)

	var flame_h := 50.0 + level * 10
	var flame_w := width

	# Layered flame tongues (realistic fire = multiple overlapping shapes)
	var colors := [
		Color(1.0, 0.95, 0.3, 0.9),
		Color(1.0, 0.55, 0.1, 0.85),
		Color(0.9, 0.15, 0.05, 0.8),
	]
	for layer in 3:
		var flame := Polygon2D.new()
		var w := flame_w * (1.0 - layer * 0.15)
		var h := flame_h * (1.0 - layer * 0.1)
		flame.polygon = PackedVector2Array([
			Vector2(0, 0),
			Vector2(-w * 0.3, -h * 0.3),
			Vector2(-w * 0.15, -h),
			Vector2(w * 0.1, -h * 0.85),
			Vector2(w * 0.35, -h * 0.4),
			Vector2(w * 0.2, 0),
		])
		flame.color = colors[layer]
		flame.position = Vector2(direction * (20 + layer * 8), -10)
		flame.scale = Vector2(direction, 1)
		root.add_child(flame)

		var flicker := root.create_tween()
		flicker.set_loops(4)
		flicker.tween_property(flame, "scale:y", 1.15, 0.06)
		flicker.tween_property(flame, "scale:y", 0.9, 0.06)

	# Heat wave distortion ring
	var heat := _create_ring(flame_w * 0.6, Color(1.0, 0.5, 0.1, 0.3))
	heat.position = Vector2(direction * 30, -20)
	root.add_child(heat)
	var heat_tween := root.create_tween()
	heat_tween.tween_property(heat, "scale", Vector2(2.0, 2.5), 0.35)
	heat_tween.parallel().tween_property(heat, "modulate:a", 0.0, 0.35)

	# Embers floating up
	_spawn_burst_particles(root, Vector2(direction * 40, -30), Color(1.0, 0.4, 0.1, 0.8), 20, 40.0, Vector2(0, -1))

	# Smoke
	_spawn_burst_particles(root, Vector2(direction * 30, -10), Color(0.3, 0.3, 0.3, 0.4), 10, 20.0, Vector2(0, -1))

	# Hit zone
	var zone := Area2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(flame_w, flame_h)
	shape.shape = rect
	shape.position = Vector2(direction * rect.size.x * 0.5, -flame_h * 0.5)
	zone.add_child(shape)
	zone.collision_layer = 0
	zone.collision_mask = 4
	root.add_child(zone)
	zone.body_entered.connect(on_hit)

	await root.get_tree().create_timer(0.45).timeout
	root.queue_free()


static func punch_impact(parent: Node, pos: Vector2) -> void:
	var root := Node2D.new()
	root.global_position = pos
	parent.add_child(root)

	# Impact star burst
	for i in 6:
		var line := Line2D.new()
		line.width = 3.0
		line.default_color = Color(1.0, 0.9, 0.3, 0.9)
		var angle := (TAU / 6) * i
		line.add_point(Vector2.ZERO)
		line.add_point(Vector2(cos(angle), sin(angle)) * 20)
		root.add_child(line)
		var tween := root.create_tween()
		tween.tween_property(line, "scale", Vector2(2.0, 2.0), 0.15)
		tween.parallel().tween_property(line, "modulate:a", 0.0, 0.15)

	_spawn_burst_particles(root, Vector2.ZERO, Color(1.0, 0.85, 0.4, 0.7), 6, 80.0)

	await root.get_tree().create_timer(0.2).timeout
	root.queue_free()


static func laser_eyes(parent: Node, from_pos: Vector2, direction: float, level: int, on_hit: Callable) -> void:
	var root := Node2D.new()
	root.global_position = from_pos + Vector2(direction * 10, -50)
	parent.add_child(root)

	var beam_len := 320.0 + level * 40.0
	var beam := Line2D.new()
	beam.width = 6.0 + level
	beam.default_color = Color(1.0, 0.1, 0.15, 0.95)
	beam.add_point(Vector2.ZERO)
	beam.add_point(Vector2(direction * beam_len, 0))
	root.add_child(beam)

	# Inner bright core
	var core := Line2D.new()
	core.width = 2.0 + level * 0.5
	core.default_color = Color(1.0, 0.85, 0.9, 1.0)
	core.add_point(Vector2.ZERO)
	core.add_point(Vector2(direction * beam_len, 0))
	root.add_child(core)

	# Eye glow at origin
	var glow := _create_ring(12.0, Color(1.0, 0.2, 0.3, 0.7))
	root.add_child(glow)
	_spawn_burst_particles(root, Vector2.ZERO, Color(1.0, 0.3, 0.4, 0.8), 10, 30.0)

	# Hit zone along beam
	var zone := Area2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(beam_len, 18.0 + level * 2)
	shape.shape = rect
	shape.position = Vector2(direction * beam_len * 0.5, 0)
	zone.add_child(shape)
	zone.collision_layer = 0
	zone.collision_mask = 4
	root.add_child(zone)
	zone.body_entered.connect(on_hit)

	var tween := root.create_tween()
	tween.tween_property(beam, "modulate:a", 0.0, 0.35)
	tween.parallel().tween_property(core, "modulate:a", 0.0, 0.35)

	await root.get_tree().create_timer(0.4).timeout
	root.queue_free()


static func weather_control(parent: Node, center: Vector2, level: int, on_hit: Callable) -> void:
	var root := Node2D.new()
	root.global_position = center
	parent.add_child(root)

	# Dark storm cloud
	var cloud := ColorRect.new()
	cloud.size = Vector2(200 + level * 30, 50)
	cloud.position = Vector2(-cloud.size.x / 2, -120)
	cloud.color = Color(0.2, 0.22, 0.3, 0.85)
	root.add_child(cloud)

	# Rain sheets
	for i in 8:
		var rain := Line2D.new()
		rain.width = 1.5
		rain.default_color = Color(0.6, 0.75, 1.0, 0.5)
		var rx := randf_range(-100, 100)
		rain.add_point(Vector2(rx, -100))
		rain.add_point(Vector2(rx - 10, 80))
		root.add_child(rain)

	# Lightning bolts strike down
	var strike_count := 2 + level
	for i in strike_count:
		var lx := randf_range(-90, 90)
		var bolt := Line2D.new()
		bolt.width = 4.0
		bolt.default_color = Color(1.0, 1.0, 0.6, 1.0)
		var points: Array[Vector2] = [Vector2(lx, -110)]
		var y := -110.0
		while y < 60:
			y += randf_range(15, 30)
			points.append(Vector2(lx + randf_range(-18, 18), y))
		for p in points:
			bolt.add_point(p)
		root.add_child(bolt)
		await root.get_tree().create_timer(0.08).timeout

	# Storm damage zone
	var zone := Area2D.new()
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 110.0 + level * 15.0
	shape.shape = circle
	zone.add_child(shape)
	zone.collision_layer = 0
	zone.collision_mask = 4
	root.add_child(zone)
	zone.body_entered.connect(on_hit)

	_spawn_burst_particles(root, Vector2.ZERO, Color(0.8, 0.85, 1.0, 0.6), 25, 50.0, Vector2(0, 1))

	await root.get_tree().create_timer(0.8).timeout
	root.queue_free()


static func fly_hover_trail(parent: Node, pos: Vector2) -> void:
	var root := Node2D.new()
	root.global_position = pos
	parent.add_child(root)
	_spawn_burst_particles(root, Vector2.ZERO, Color(0.85, 0.95, 1.0, 0.5), 6, 25.0, Vector2(0, 1))
	await root.get_tree().create_timer(0.3).timeout
	root.queue_free()


static func crash_slam(parent: Node, pos: Vector2, radius: float, level: int, on_hit: Callable) -> void:
	var root := Node2D.new()
	root.global_position = pos
	parent.add_child(root)

	# Shockwave rings
	for i in 3:
		var ring := _create_ring(20.0, Color(1.0, 0.6, 0.1, 0.6 - i * 0.15))
		root.add_child(ring)
		var tween := root.create_tween()
		tween.tween_property(ring, "scale", Vector2((radius / 20.0) + i * 0.5, 0.4), 0.25 + i * 0.08)
		tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.35)

	# Crater flash
	var crater := _create_circle(radius * 2, Color(0.4, 0.3, 0.2, 0.5))
	crater.position = Vector2(-radius, -radius * 0.2)
	root.add_child(crater)

	_spawn_burst_particles(root, Vector2.ZERO, Color(0.7, 0.5, 0.3, 0.8), 20, 120.0)
	_spawn_burst_particles(root, Vector2.ZERO, Color(0.9, 0.9, 0.9, 0.6), 15, 80.0)

	var zone := Area2D.new()
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	zone.add_child(shape)
	zone.collision_layer = 0
	zone.collision_mask = 4
	root.add_child(zone)
	zone.body_entered.connect(on_hit)

	await root.get_tree().create_timer(0.5).timeout
	root.queue_free()


static func freeze_character(bot_sprite_parent: Node2D) -> void:
	CharacterVisual.add_frost_overlay(bot_sprite_parent)
	bot_sprite_parent.modulate = Color(0.7, 0.9, 1.0)


static func unfreeze_character(bot_sprite_parent: Node2D, original_color: Color = Color.WHITE) -> void:
	CharacterVisual.remove_frost_overlay(bot_sprite_parent)
	bot_sprite_parent.modulate = original_color


static func _create_circle(diameter: float, color: Color) -> ColorRect:
	var c := ColorRect.new()
	c.size = Vector2(diameter, diameter)
	c.color = color
	return c


static func _create_ring(radius: float, color: Color) -> ColorRect:
	var ring := ColorRect.new()
	ring.size = Vector2(radius * 2, radius * 2)
	ring.position = Vector2(-radius, -radius)
	ring.color = color
	return ring


static func _spawn_burst_particles(parent: Node2D, pos: Vector2, color: Color, count: int, speed: float, bias: Vector2 = Vector2.ZERO) -> void:
	for i in count:
		var p := ColorRect.new()
		var sz := randf_range(2, 5)
		p.size = Vector2(sz, sz)
		p.color = color
		p.position = pos
		parent.add_child(p)
		var dir := Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() + bias
		var tween := parent.create_tween()
		tween.tween_property(p, "position", pos + dir * randf_range(speed * 0.3, speed), randf_range(0.2, 0.5))
		tween.parallel().tween_property(p, "modulate:a", 0.0, randf_range(0.2, 0.5))
