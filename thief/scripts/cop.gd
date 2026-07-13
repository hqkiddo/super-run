extends CharacterBody2D

const ThiefVisual = preload("res://scripts/thief_visual.gd")

const SPEED := 240.0
const TURN_SPEED := 2.6
const HANDCUFF_RANGE := 58.0
const BOAT_HANDCUFF_RANGE := 110.0
const BOAT_DEPOSIT_RANGE := 140.0
const VIEW_CONE_DEG := 52.0

var escorting: Node2D = null
var _movement_enabled: bool = true
var _topdown_mode: bool = false
var facing_angle: float = 0.0

@onready var visual: Node2D = $Visual
@onready var interact_area: Area2D = $InteractArea


func _ready() -> void:
	add_to_group("cop")
	ThiefVisual.build_cop(visual)


func set_topdown_mode(enabled: bool) -> void:
	_topdown_mode = enabled
	visual.visible = enabled


func set_movement_enabled(enabled: bool) -> void:
	_movement_enabled = enabled


func get_facing_vector() -> Vector2:
	var mount := get_parent()
	if mount and mount.name == "CopMount":
		var boat = mount.get_parent()
		if boat and boat.has_method("get_facing_vector"):
			return boat.get_facing_vector()
	return Vector2.RIGHT.rotated(facing_angle)


func _is_on_boat() -> bool:
	var mount := get_parent()
	return mount != null and mount.name == "CopMount"


func is_target_in_view(target_pos: Vector2) -> bool:
	if _is_on_boat() or _topdown_mode:
		return true
	var to_target := target_pos - global_position
	if to_target.length_squared() < 1.0:
		return true
	var dot := get_facing_vector().dot(to_target.normalized())
	return dot > cos(deg_to_rad(VIEW_CONE_DEG))


func _physics_process(delta: float) -> void:
	if not _movement_enabled:
		velocity = Vector2.ZERO
		return

	if _topdown_mode:
		var direction := Vector2(
			Input.get_axis("move_left", "move_right"),
			Input.get_axis("move_up", "move_down")
		)
		if direction.length_squared() > 1.0:
			direction = direction.normalized()
		velocity = direction * SPEED
		move_and_slide()
		if direction.x != 0.0:
			visual.scale.x = signf(direction.x)
		return

	if Input.is_action_pressed("move_left"):
		facing_angle -= TURN_SPEED * delta
	if Input.is_action_pressed("move_right"):
		facing_angle += TURN_SPEED * delta

	var forward := Vector2.RIGHT.rotated(facing_angle)
	var move_input := Input.get_axis("move_down", "move_up")
	velocity = forward * move_input * SPEED
	move_and_slide()


func try_handcuff() -> Node2D:
	if escorting != null and is_instance_valid(escorting):
		return null
	var closest: Node2D = null
	var range_limit := BOAT_HANDCUFF_RANGE if _is_on_boat() else HANDCUFF_RANGE
	var closest_dist := range_limit
	for node in get_tree().get_nodes_in_group("thief"):
		if not node.has_method("handcuff"):
			continue
		if node.is_caught or node.is_handcuffed or node.is_in_car:
			continue
		if node.get("can_be_caught") == false:
			continue
		var dist := global_position.distance_to(node.global_position)
		if node.get("is_hidden") == true and dist > 100.0:
			continue
		if not is_target_in_view(node.global_position) and dist > 100.0:
			continue
		if dist < closest_dist:
			closest_dist = dist
			closest = node
	if closest:
		closest.handcuff(self)
		escorting = closest
	return closest


func try_deposit_at_car(car: Area2D) -> bool:
	if escorting == null or not is_instance_valid(escorting):
		return false
	var deposit_pos := global_position
	var deposit_range := 80.0
	if _is_on_boat():
		var mount := get_parent()
		var boat = mount.get_parent() if mount else null
		if boat:
			deposit_pos = boat.global_position
		deposit_range = BOAT_DEPOSIT_RANGE
	if deposit_pos.distance_to(car.global_position) > deposit_range:
		return false
	escorting.deliver_to_car()
	escorting = null
	return true


func clear_escort() -> void:
	escorting = null
