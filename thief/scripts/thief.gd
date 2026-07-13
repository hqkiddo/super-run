extends CharacterBody2D
class_name Thief

const ThiefVisual = preload("res://scripts/thief_visual.gd")

enum State { WANDER, FLEE, HIDING, HANDCUFFED, IN_CAR, ON_RIDE, ON_BOAT }

const WANDER_SPEED := 90.0
const FLEE_SPEED := 175.0
const FOLLOW_SPEED := 200.0
const DETECT_RANGE := 160.0
const REVEAL_RANGE := 140.0
const WANDER_TIME := 1.8

var state: State = State.WANDER
var is_handcuffed: bool = false
var is_in_car: bool = false
var is_caught: bool = false
var is_hidden: bool = false
var can_be_caught: bool = true

var behavior: String = "default"
var _cover_spots: Array = []
var _room_zones: Array = []
var _home_cover: Vector2 = Vector2.ZERO
var _exit_pos: Vector2 = Vector2.ZERO
var _ride_time: float = 5.0
var _platform_time: float = 4.0
var _ride_timer: float = 0.0
var _on_boat: bool = false
var _riding_boat: Node2D = null

var _cop: CharacterBody2D = null
var _wander_dir := Vector2.RIGHT
var _wander_timer: float = 0.0
var _thief_index: int = 0

@onready var visual: Node2D = $Visual
@onready var marker: Node2D = $Marker


func _ready() -> void:
	add_to_group("thief")
	ThiefVisual.build_thief(visual, false)
	ThiefVisual.build_thief_marker(marker)
	visual.scale = Vector2(1.35, 1.35)
	_pick_new_wander_dir()


func setup(level_info: Dictionary, thief_index: int) -> void:
	_thief_index = thief_index
	behavior = level_info.get("behavior", "default")
	_cover_spots = level_info.get("covers", [])
	_room_zones = level_info.get("rooms", [])
	_exit_pos = level_info.get("coaster_exit", Vector2.ZERO)

	match behavior:
		"hide_behind_cover":
			if thief_index < _cover_spots.size():
				var cover: Dictionary = _cover_spots[thief_index]
				_home_cover = cover["pos"]
				var offset := Vector2(55, 0) if thief_index % 2 == 0 else Vector2(-55, 0)
				position = _home_cover + offset
			state = State.HIDING
		"boat":
			state = State.ON_BOAT
			_on_boat = true
			can_be_caught = true
			collision_layer = 0
			collision_mask = 0
		"roller_coaster":
			_ride_timer = 2.0 + thief_index * 2.2
			_start_ride()
		"hide_in_rooms":
			if thief_index < _room_zones.size():
				position = _room_zones[thief_index]["pos"] + Vector2(
					randf_range(-20, 20), randf_range(-20, 20)
				)
			state = State.HIDING


func set_riding_boat(boat: Node2D) -> void:
	_riding_boat = boat
	_on_boat = true
	state = State.ON_BOAT
	collision_layer = 0
	collision_mask = 0


func handcuff(cop: CharacterBody2D) -> void:
	if is_handcuffed or is_in_car or not can_be_caught:
		return
	if is_hidden and global_position.distance_to(cop.global_position) > REVEAL_RANGE:
		return
	state = State.HANDCUFFED
	is_handcuffed = true
	_on_boat = false
	if _riding_boat and is_instance_valid(_riding_boat) and _riding_boat.has_method("stop_drifting"):
		_riding_boat.stop_drifting()
	_riding_boat = null
	_cop = cop
	ThiefVisual.build_thief(visual, true)
	visual.modulate = Color.WHITE


func deliver_to_car() -> void:
	state = State.IN_CAR
	is_in_car = true
	is_caught = true
	is_handcuffed = false
	_cop = null
	visible = false
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	if _on_boat and state == State.ON_BOAT:
		_update_marker()
		return

	match state:
		State.WANDER:
			_do_wander(delta)
		State.FLEE:
			_do_flee(delta)
		State.HIDING:
			_do_hiding(delta)
		State.HANDCUFFED:
			_do_follow(delta)
		State.IN_CAR:
			velocity = Vector2.ZERO
		State.ON_RIDE:
			_do_roller_coaster(delta)
		State.ON_BOAT:
			velocity = Vector2.ZERO

	_update_hidden_behind_cover()
	_update_room_hiding()
	_update_marker()


func _update_marker() -> void:
	if marker == null or is_caught or is_in_car or state == State.ON_RIDE:
		return
	if is_handcuffed:
		marker.visible = false
		return
	marker.visible = true
	if behavior == "boat" or behavior == "hide_behind_cover":
		if is_hidden:
			marker.modulate = Color(1.0, 0.35, 0.35, 0.8)
		else:
			marker.modulate = Color(1.0, 0.2, 0.2, 0.95)
		return
	if behavior == "roller_coaster":
		if state == State.ON_RIDE:
			marker.visible = false
			return
		marker.modulate = Color(1.0, 0.2, 0.2, 0.95)
		return
	var cop := _find_cop()
	if cop:
		var dist := global_position.distance_to(cop.global_position)
		var in_view := true
		if cop.has_method("is_target_in_view"):
			in_view = cop.is_target_in_view(global_position)
		if not in_view and dist > 80.0:
			marker.visible = false
			return
		if dist < REVEAL_RANGE:
			marker.modulate = Color(1.0, 0.2, 0.2, 0.95)
		elif is_hidden:
			marker.modulate = Color(1.0, 0.35, 0.35, 0.7)
		else:
			marker.modulate = Color(1.0, 0.5, 0.2, 0.85)


func _do_wander(delta: float) -> void:
	_wander_timer -= delta
	if _wander_timer <= 0.0:
		_pick_new_wander_dir()
	var cop := _find_cop()
	if cop and global_position.distance_to(cop.global_position) < DETECT_RANGE:
		if behavior == "hide_behind_cover" or behavior == "hide_in_rooms":
			state = State.HIDING
			return
		state = State.FLEE
		return
	velocity = _wander_dir * WANDER_SPEED
	move_and_slide()
	if get_slide_collision_count() > 0:
		_pick_new_wander_dir()


func _do_flee(_delta: float) -> void:
	var cop := _find_cop()
	if cop == null:
		state = State.WANDER
		return
	var dist := global_position.distance_to(cop.global_position)
	if dist > DETECT_RANGE * 1.4:
		state = State.WANDER if behavior == "default" else State.HIDING
		_wander_timer = 0.5
		return
	var away := (global_position - cop.global_position).normalized()
	velocity = away * FLEE_SPEED
	move_and_slide()
	if velocity.x != 0:
		visual.scale.x = signf(velocity.x)


func _do_hiding(delta: float) -> void:
	var cop := _find_cop()
	var target := _home_cover
	if behavior == "hide_in_rooms" and not _room_zones.is_empty():
		target = _find_nearest_room_center()

	if target != Vector2.ZERO:
		var to_cover := target - global_position
		if to_cover.length() > 12.0:
			velocity = to_cover.normalized() * (WANDER_SPEED * 1.1)
			move_and_slide()
		else:
			velocity = Vector2.ZERO

	if cop and global_position.distance_to(cop.global_position) < DETECT_RANGE:
		if behavior == "hide_behind_cover":
			return
		if behavior == "hide_in_rooms" and not _cop_in_my_room(cop):
			return
		state = State.FLEE
	else:
		if behavior == "hide_behind_cover":
			_wander_timer -= delta
			if _wander_timer <= 0.0:
				_pick_new_wander_dir()
				_wander_timer = WANDER_TIME


func _do_roller_coaster(delta: float) -> void:
	_ride_timer -= delta
	if _ride_timer <= 0.0:
		_start_platform()
	velocity = Vector2.ZERO


func _start_ride() -> void:
	state = State.ON_RIDE
	can_be_caught = false
	is_hidden = true
	visible = false
	_ride_timer = _ride_time + randf_range(0.0, 2.0)


func _start_platform() -> void:
	state = State.WANDER
	can_be_caught = true
	is_hidden = false
	visible = true
	if _exit_pos != Vector2.ZERO:
		var slot := Vector2((_thief_index % 3) * 40.0 - 40.0, int(_thief_index / 3) * 35.0 - 17.0)
		global_position = _exit_pos + slot + Vector2(randf_range(-12, 12), randf_range(-12, 12))
	_ride_timer = _platform_time + randf_range(1.0, 3.0) + _thief_index * 0.5


func _do_follow(_delta: float) -> void:
	if _cop == null or not is_instance_valid(_cop):
		return
	var behind := Vector2(-40, 0)
	if _cop.velocity.length_squared() > 1.0:
		behind = -_cop.velocity.normalized() * 36.0
	elif _cop.has_node("Visual"):
		behind.x *= signf(_cop.get_node("Visual").scale.x)
	var target := _cop.global_position + behind

	# On the lake level the cop rides the police boat — skip separate physics.
	if _cop.get_parent() and _cop.get_parent().name == "CopMount":
		global_position = target
		velocity = Vector2.ZERO
		return

	var to_target := target - global_position
	if to_target.length() > 8.0:
		velocity = to_target.normalized() * FOLLOW_SPEED
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	if velocity.x != 0:
		visual.scale.x = signf(velocity.x)


func _update_hidden_behind_cover() -> void:
	if behavior != "hide_behind_cover" or state == State.HANDCUFFED or state == State.IN_CAR:
		is_hidden = false
		if state != State.ON_RIDE:
			visual.modulate = Color.WHITE
		return

	var cop := _find_cop()
	if cop and global_position.distance_to(cop.global_position) < REVEAL_RANGE:
		is_hidden = false
		visual.modulate = Color.WHITE
		return

	is_hidden = false
	for cover in _cover_spots:
		if _near_cover(global_position, cover):
			if cop == null or not _near_cover(cop.global_position, cover):
				is_hidden = true
				break

	if is_hidden and state != State.ON_RIDE:
		visual.modulate = Color(1.0, 1.0, 1.0, 0.6)
	elif state != State.ON_RIDE:
		visual.modulate = Color.WHITE


func _update_room_hiding() -> void:
	if behavior != "hide_in_rooms" or state == State.HANDCUFFED or state == State.IN_CAR:
		return
	var cop := _find_cop()
	if cop and global_position.distance_to(cop.global_position) < REVEAL_RANGE:
		is_hidden = false
		visual.modulate = Color.WHITE
		return
	if cop == null:
		is_hidden = true
		visual.modulate = Color(1.0, 1.0, 1.0, 0.55)
		return
	if _cop_in_my_room(cop):
		is_hidden = false
		visual.modulate = Color.WHITE
	else:
		is_hidden = true
		visual.modulate = Color(1.0, 1.0, 1.0, 0.55)


func _cop_in_my_room(cop: CharacterBody2D) -> bool:
	for room in _room_zones:
		if _point_in_rect(cop.global_position, room["pos"], room["size"]):
			if _point_in_rect(global_position, room["pos"], room["size"]):
				return true
	return false


func _find_nearest_room_center() -> Vector2:
	var best := Vector2.ZERO
	var best_dist := 99999.0
	for room in _room_zones:
		var dist := global_position.distance_to(room["pos"])
		if dist < best_dist:
			best_dist = dist
			best = room["pos"]
	return best


func _near_cover(point: Vector2, cover: Dictionary) -> bool:
	return _point_in_rect(point, cover["pos"], cover["size"])


func _point_in_rect(point: Vector2, center: Vector2, size: Vector2) -> bool:
	var half := size / 2
	return absf(point.x - center.x) <= half.x and absf(point.y - center.y) <= half.y


func _find_cop() -> CharacterBody2D:
	var cops := get_tree().get_nodes_in_group("cop")
	if cops.is_empty():
		return null
	return cops[0]


func _pick_new_wander_dir() -> void:
	_wander_timer = WANDER_TIME + randf_range(-0.4, 0.4)
	var angle := randf_range(0, TAU)
	_wander_dir = Vector2(cos(angle), sin(angle)).normalized()


func _process(delta: float) -> void:
	if behavior == "roller_coaster" and state == State.WANDER and not is_handcuffed:
		_ride_timer -= delta
		if _ride_timer <= 0.0:
			_start_ride()
