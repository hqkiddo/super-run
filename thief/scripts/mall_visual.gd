class_name MallVisual
extends RefCounted

## Builds a detailed shopping-mall interior for level 1.


static func build(world: Node2D, level_info: Dictionary) -> void:
	_build_sky_ceiling(world)
	_build_tile_floor(world)
	_build_outer_walls(world, level_info)
	_build_entrance(world)
	_build_store_row(world, 130.0, true)
	_build_store_row(world, 590.0, false)
	_build_center_atrium(world)
	_build_food_court(world)
	_build_escalator(world)
	_build_benches(world)
	_build_plants(world)
	_build_directory_kiosk(world)


static func _build_sky_ceiling(world: Node2D) -> void:
	var skylight := ColorRect.new()
	skylight.position = Vector2(420, 0)
	skylight.size = Vector2(440, 90)
	skylight.color = Color(0.75, 0.88, 1.0, 0.35)
	skylight.z_index = -9
	world.add_child(skylight)

	for x in range(160, 1120, 140):
		for y in [50, 110]:
			var light := ColorRect.new()
			light.position = Vector2(x - 18, y)
			light.size = Vector2(36, 12)
			light.color = Color(1.0, 0.98, 0.92, 0.85)
			light.z_index = -8
			world.add_child(light)
			var glow := ColorRect.new()
			glow.position = Vector2(x - 28, y - 8)
			glow.size = Vector2(56, 28)
			glow.color = Color(1.0, 0.95, 0.8, 0.12)
			glow.z_index = -9
			world.add_child(glow)


static func _build_tile_floor(world: Node2D) -> void:
	var base := ColorRect.new()
	base.position = Vector2.ZERO
	base.size = Vector2(1280, 720)
	base.color = Color(0.88, 0.86, 0.82)
	base.z_index = -10
	world.add_child(base)

	var tile := 64
	for x in range(0, 1280, tile):
		for y in range(100, 720, tile):
			var shade := ((x / tile) + (y / tile)) % 2
			var t := ColorRect.new()
			t.position = Vector2(x, y)
			t.size = Vector2(tile - 2, tile - 2)
			t.color = Color(0.92, 0.9, 0.87) if shade == 0 else Color(0.84, 0.82, 0.78)
			t.z_index = -9
			world.add_child(t)

	# Main corridor polish strip
	var corridor := ColorRect.new()
	corridor.position = Vector2(180, 300)
	corridor.size = Vector2(1000, 120)
	corridor.color = Color(0.9, 0.88, 0.85, 0.5)
	corridor.z_index = -9
	world.add_child(corridor)


static func _build_outer_walls(world: Node2D, level_info: Dictionary) -> void:
	var wall_color: Color = level_info.get("wall_color", Color(0.7, 0.68, 0.72))
	_add_wall(world, Vector2(640, 28), Vector2(1240, 36), wall_color)
	_add_wall(world, Vector2(640, 698), Vector2(1240, 36), wall_color)
	_add_wall(world, Vector2(28, 360), Vector2(36, 680), wall_color)
	_add_wall(world, Vector2(1252, 360), Vector2(36, 680), wall_color)


static func _build_entrance(world: Node2D) -> void:
	# Parking lot transition on the left
	var parking := ColorRect.new()
	parking.position = Vector2(0, 280)
	parking.size = Vector2(160, 200)
	parking.color = Color(0.35, 0.36, 0.38)
	parking.z_index = -8
	world.add_child(parking)
	for i in 4:
		var line := ColorRect.new()
		line.position = Vector2(20 + i * 36, 300)
		line.size = Vector2(4, 160)
		line.color = Color(0.95, 0.85, 0.2, 0.7)
		line.z_index = -7
		world.add_child(line)

	# Mall entrance arch
	var arch := ColorRect.new()
	arch.position = Vector2(130, 220)
	arch.size = Vector2(80, 16)
	arch.color = Color(0.55, 0.52, 0.58)
	world.add_child(arch)
	var pillar_l := ColorRect.new()
	pillar_l.position = Vector2(120, 236)
	pillar_l.size = Vector2(14, 120)
	pillar_l.color = Color(0.5, 0.48, 0.52)
	world.add_child(pillar_l)
	var pillar_r := ColorRect.new()
	pillar_r.position = Vector2(206, 236)
	pillar_r.size = Vector2(14, 120)
	pillar_r.color = Color(0.5, 0.48, 0.52)
	world.add_child(pillar_r)
	_add_label(world, "WESTFIELD MALL", Vector2(108, 200), 14, Color(0.2, 0.45, 0.75))
	_add_label(world, "ENTRANCE", Vector2(128, 218), 10, Color(0.4, 0.4, 0.45))


static func _build_store_row(world: Node2D, row_y: float, is_top: bool) -> void:
	var stores := [
		{"name": "FASHION", "color": Color(0.92, 0.35, 0.42), "accent": Color(0.75, 0.15, 0.25), "x": 280},
		{"name": "TECH HUB", "color": Color(0.25, 0.45, 0.85), "accent": Color(0.15, 0.3, 0.65), "x": 480},
		{"name": "JEWELRY", "color": Color(0.15, 0.15, 0.18), "accent": Color(0.85, 0.72, 0.25), "x": 680},
		{"name": "COFFEE", "color": Color(0.55, 0.32, 0.18), "accent": Color(0.35, 0.2, 0.1), "x": 880},
		{"name": "SHOES", "color": Color(0.35, 0.72, 0.45), "accent": Color(0.2, 0.55, 0.32), "x": 1080},
	]
	for store in stores:
		_build_storefront(world, store, row_y, is_top)


static func _build_storefront(world: Node2D, store: Dictionary, row_y: float, is_top: bool) -> void:
	var x: float = store["x"]
	var facade_h := 90.0
	var y := row_y - facade_h / 2 if is_top else row_y - facade_h / 2

	# Store back wall (collision)
	_add_wall(world, Vector2(x, row_y), Vector2(150, 22), store["accent"])

	# Facade body
	var facade := ColorRect.new()
	facade.position = Vector2(x - 70, y)
	facade.size = Vector2(140, facade_h)
	facade.color = store["color"]
	facade.z_index = -2
	world.add_child(facade)

	# Glass window
	var glass := ColorRect.new()
	glass.position = Vector2(x - 58, y + 28)
	glass.size = Vector2(116, 50)
	glass.color = Color(0.65, 0.82, 0.95, 0.45)
	glass.z_index = -1
	world.add_child(glass)
	# Window frame
	for gx in [-58, 58]:
		var frame := ColorRect.new()
		frame.position = Vector2(x + gx - 2, y + 26)
		frame.size = Vector2(4, 54)
		frame.color = Color(0.75, 0.78, 0.82)
		world.add_child(frame)

	# Awning stripe
	var awning := ColorRect.new()
	if is_top:
		awning.position = Vector2(x - 72, y + facade_h - 8)
	else:
		awning.position = Vector2(x - 72, y)
	awning.size = Vector2(144, 10)
	awning.color = store["accent"].lightened(0.15)
	world.add_child(awning)

	var sign_y := y + 8 if is_top else y + facade_h - 22
	_add_label(world, store["name"], Vector2(x - 36, sign_y), 13, Color.WHITE)

	# Display mannequin / shelf hint inside window
	var display := ColorRect.new()
	display.position = Vector2(x - 20, y + 38)
	display.size = Vector2(40, 30)
	display.color = Color(1, 1, 1, 0.25)
	world.add_child(display)


static func _build_center_atrium(world: Node2D) -> void:
	# Open atrium circle feel
	var ring := ColorRect.new()
	ring.position = Vector2(560, 310)
	ring.size = Vector2(160, 100)
	ring.color = Color(0.93, 0.91, 0.88, 0.6)
	ring.z_index = -8
	world.add_child(ring)

	# Fountain
	var basin := ColorRect.new()
	basin.position = Vector2(610, 340)
	basin.size = Vector2(60, 40)
	basin.color = Color(0.55, 0.7, 0.82)
	world.add_child(basin)
	var water := ColorRect.new()
	water.position = Vector2(618, 348)
	water.size = Vector2(44, 24)
	water.color = Color(0.4, 0.65, 0.9, 0.7)
	world.add_child(water)
	_add_label(world, "FOUNTAIN", Vector2(612, 322), 9, Color(0.35, 0.45, 0.55))

	# Planter islands (collision)
	_add_wall(world, Vector2(400, 360), Vector2(50, 50), Color(0.45, 0.55, 0.35))
	_add_wall(world, Vector2(880, 360), Vector2(50, 50), Color(0.45, 0.55, 0.35))
	_build_planter(world, Vector2(400, 360))
	_build_planter(world, Vector2(880, 360))


static func _build_food_court(world: Node2D) -> void:
	_add_label(world, "FOOD COURT", Vector2(720, 455), 18, Color(0.85, 0.35, 0.2))

	var vendors := [
		{"name": "BURGER", "color": Color(0.9, 0.55, 0.15), "x": 560},
		{"name": "PIZZA", "color": Color(0.85, 0.25, 0.2), "x": 700},
		{"name": "TACOS", "color": Color(0.2, 0.65, 0.35), "x": 840},
		{"name": "SUSHI", "color": Color(0.9, 0.3, 0.35), "x": 980},
	]
	for v in vendors:
		var counter := ColorRect.new()
		counter.position = Vector2(v["x"] - 50, 490)
		counter.size = Vector2(100, 36)
		counter.color = v["color"]
		world.add_child(counter)
		var counter_top := ColorRect.new()
		counter_top.position = Vector2(v["x"] - 52, 486)
		counter_top.size = Vector2(104, 8)
		counter_top.color = Color(0.92, 0.92, 0.94)
		world.add_child(counter_top)
		_add_label(world, v["name"], Vector2(v["x"] - 28, 498), 11, Color.WHITE)

	# Tables and chairs
	var table_spots := [
		Vector2(500, 580), Vector2(620, 600), Vector2(740, 580),
		Vector2(860, 610), Vector2(980, 580), Vector2(1100, 600),
	]
	for pos in table_spots:
		_build_table(world, pos)


static func _build_table(world: Node2D, pos: Vector2) -> void:
	var table := ColorRect.new()
	table.position = pos - Vector2(22, 10)
	table.size = Vector2(44, 20)
	table.color = Color(0.75, 0.55, 0.32)
	world.add_child(table)
	for offset in [Vector2(-18, 12), Vector2(18, 12), Vector2(-18, -4), Vector2(18, -4)]:
		var chair := ColorRect.new()
		chair.position = pos + offset - Vector2(6, 6)
		chair.size = Vector2(12, 12)
		chair.color = Color(0.55, 0.55, 0.6)
		world.add_child(chair)


static func _build_escalator(world: Node2D) -> void:
	var base_x := 1150.0
	_add_label(world, "LEVEL 2", Vector2(base_x - 30, 140), 11, Color(0.45, 0.45, 0.5))
	for i in 5:
		var step := ColorRect.new()
		step.position = Vector2(base_x - 20 + i * 6, 180 + i * 14)
		step.size = Vector2(40, 10)
		step.color = Color(0.72, 0.72, 0.76)
		world.add_child(step)
	var rail := ColorRect.new()
	rail.position = Vector2(base_x + 22, 170)
	rail.size = Vector2(4, 90)
	rail.color = Color(0.55, 0.55, 0.6)
	world.add_child(rail)
	var rail2 := ColorRect.new()
	rail2.position = Vector2(base_x - 24, 170)
	rail2.size = Vector2(4, 90)
	rail2.color = Color(0.55, 0.55, 0.6)
	world.add_child(rail2)


static func _build_benches(world: Node2D) -> void:
	for x in [320, 640, 960]:
		var bench := ColorRect.new()
		bench.position = Vector2(x - 40, 380)
		bench.size = Vector2(80, 14)
		bench.color = Color(0.6, 0.45, 0.28)
		world.add_child(bench)
		for leg_x in [-30, 30]:
			var leg := ColorRect.new()
			leg.position = Vector2(x + leg_x - 3, 392)
			leg.size = Vector2(6, 10)
			leg.color = Color(0.35, 0.35, 0.38)
			world.add_child(leg)


static func _build_plants(world: Node2D) -> void:
	for pos in [Vector2(240, 160), Vector2(1040, 160), Vector2(240, 640), Vector2(1040, 640)]:
		_build_planter(world, pos)


static func _build_planter(world: Node2D, pos: Vector2) -> void:
	var pot := ColorRect.new()
	pot.position = pos - Vector2(18, 14)
	pot.size = Vector2(36, 22)
	pot.color = Color(0.42, 0.3, 0.2)
	world.add_child(pot)
	var leaves := ColorRect.new()
	leaves.position = pos - Vector2(22, 30)
	leaves.size = Vector2(44, 20)
	leaves.color = Color(0.28, 0.58, 0.28)
	world.add_child(leaves)


static func _build_directory_kiosk(world: Node2D) -> void:
	var kiosk := ColorRect.new()
	kiosk.position = Vector2(250, 300)
	kiosk.size = Vector2(36, 50)
	kiosk.color = Color(0.2, 0.35, 0.65)
	world.add_child(kiosk)
	var screen := ColorRect.new()
	screen.position = Vector2(254, 308)
	screen.size = Vector2(28, 34)
	screen.color = Color(0.5, 0.75, 0.95, 0.8)
	world.add_child(screen)
	_add_label(world, "YOU", Vector2(256, 314), 8, Color(0.1, 0.2, 0.4))
	_add_label(world, "ARE", Vector2(258, 324), 8, Color(0.1, 0.2, 0.4))
	_add_label(world, "HERE", Vector2(254, 334), 8, Color(0.1, 0.2, 0.4))


static func _add_wall(world: Node2D, center: Vector2, size: Vector2, color: Color) -> void:
	var wall := StaticBody2D.new()
	wall.position = center
	wall.collision_layer = 2
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	wall.add_child(shape)
	var visual := ColorRect.new()
	visual.size = size
	visual.position = Vector2(-size.x / 2, -size.y / 2)
	visual.color = color
	wall.add_child(visual)
	world.add_child(wall)


static func _add_label(world: Node2D, text: String, pos: Vector2, font_size: int, color: Color) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	world.add_child(lbl)
