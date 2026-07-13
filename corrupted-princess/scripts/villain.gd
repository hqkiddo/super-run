extends CharacterBody2D

const CharacterVisual = preload("res://scripts/character_visual.gd")

const GRAVITY := 980.0
const CHASE_SPEED := 120.0

signal defeated

@export var max_health: int = 8
@export var is_boss: bool = false

var health: int = 8
var _defeated: bool = false
var _passive: bool = false
var _target: Node2D = null

@onready var visual_body: Node2D = $VisualBody
@onready var attack_timer: Timer = $AttackTimer


func set_passive(passive: bool) -> void:
	_passive = passive


func _ready() -> void:
	if is_boss:
		CharacterVisual.build_villain(visual_body)
		attack_timer.wait_time = 1.4
	else:
		max_health = 4
		CharacterVisual.build_minion(visual_body)
		attack_timer.wait_time = 1.8
	health = max_health
	attack_timer.timeout.connect(_try_attack)


func is_defeated() -> bool:
	return _defeated or health <= 0


func take_damage(amount: int = 1) -> void:
	if _defeated:
		return
	health -= amount
	_flash()
	if health <= 0:
		_mark_defeated()
		await get_tree().create_timer(0.35).timeout
		queue_free()


func _mark_defeated() -> void:
	if _defeated:
		return
	_defeated = true
	defeated.emit()


func _physics_process(delta: float) -> void:
	if _defeated or _passive:
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	_find_target()
	if _target:
		var dir := signf(_target.global_position.x - global_position.x)
		velocity.x = dir * CHASE_SPEED * (0.85 if is_boss else 1.0)
		visual_body.scale.x = absf(visual_body.scale.x) * dir
	else:
		velocity.x = 0.0
	move_and_slide()


func _find_target() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		_target = players[0]


func _try_attack() -> void:
	if _defeated or _passive or _target == null:
		return
	var reach := 65.0 if is_boss else 50.0
	if global_position.distance_to(_target.global_position) < reach:
		if _target.has_method("take_damage"):
			_target.take_damage(2 if is_boss else 1, true)


func _on_hit_area_body_entered(body: Node2D) -> void:
	if _passive:
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(2 if is_boss else 1, true)


func _flash() -> void:
	var tween := create_tween()
	tween.tween_property(visual_body, "modulate", Color.WHITE, 0.05)
	tween.tween_property(visual_body, "modulate", Color(1, 1, 1, 1), 0.1)
