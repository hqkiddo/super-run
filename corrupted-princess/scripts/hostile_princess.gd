extends CharacterBody2D

const CharacterVisual = preload("res://scripts/character_visual.gd")

const GRAVITY := 980.0
const CHASE_SPEED := 210.0
const ATTACK_COOLDOWN := 1.1

var enraged: bool = true
var _corruption: String = "bat"
var _target: Node2D = null
var _attack_timer: float = 0.0

@onready var visual_holder: Node2D = $VisualHolder
@onready var hit_area: Area2D = $HitArea


func setup(corruption: String) -> void:
	_corruption = corruption
	CharacterVisual.build_corrupted_princess(visual_holder, _corruption, false)
	visual_holder.modulate = Color(1.0, 0.45, 0.55)


func _ready() -> void:
	if visual_holder.get_child_count() == 0:
		setup(_corruption)
	hit_area.body_entered.connect(_on_hit_player)


func calm_down() -> void:
	enraged = false
	velocity = Vector2.ZERO
	visual_holder.modulate = Color(1.0, 0.85, 0.9)


func is_enraged() -> bool:
	return enraged


func _physics_process(delta: float) -> void:
	if not enraged:
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	_find_target()
	if _target:
		var dir := signf(_target.global_position.x - global_position.x)
		velocity.x = dir * CHASE_SPEED
		visual_holder.scale.x = absf(visual_holder.scale.x) * dir
	else:
		velocity.x = 0.0

	move_and_slide()

	_attack_timer -= delta
	if _target and _attack_timer <= 0.0:
		var reach := 58.0
		if global_position.distance_to(_target.global_position) < reach:
			if _target.has_method("take_damage"):
				_target.take_damage(1, true)
			_attack_timer = ATTACK_COOLDOWN
			_lunge()


func _find_target() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		_target = players[0]


func _on_hit_player(body: Node2D) -> void:
	if not enraged:
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(1, true)


func _lunge() -> void:
	var tween := create_tween()
	var sx := visual_holder.scale.x
	tween.tween_property(visual_holder, "scale", Vector2(sx * 1.15, 0.9), 0.06)
	tween.tween_property(visual_holder, "scale", Vector2(sx, 1.0), 0.1)
