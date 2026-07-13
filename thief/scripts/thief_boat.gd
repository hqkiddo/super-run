extends CharacterBody2D

const DRIFT_SPEED := 50.0

var _drift_dir := Vector2.RIGHT
var _drift_timer: float = 0.0
var _thief: Node2D = null
var _drifting := true


func _ready() -> void:
	_drift_dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	_drift_timer = randf_range(2.0, 4.0)


func bind_thief(thief: Node2D) -> void:
	_thief = thief
	if thief and thief.has_method("set_riding_boat"):
		thief.set_riding_boat(self)


func stop_drifting() -> void:
	_drifting = false
	velocity = Vector2.ZERO
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	if not _drifting:
		return
	_drift_timer -= delta
	if _drift_timer <= 0.0:
		_drift_dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		_drift_timer = randf_range(2.5, 5.0)
	velocity = _drift_dir * DRIFT_SPEED
	move_and_slide()
	if get_slide_collision_count() > 0:
		_drift_dir = _drift_dir.bounce(get_slide_collision(0).get_normal())
	if is_instance_valid(_thief):
		_thief.global_position = global_position + Vector2(0, -6)
