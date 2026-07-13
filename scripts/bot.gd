extends CharacterBody2D

const CharacterVisual = preload("res://scripts/character_visual.gd")
const PowerEffects = preload("res://scripts/power_effects.gd")

const GRAVITY := 980.0
const CHASE_SPEED := 140.0

@export var max_health: int = 4
@export var is_boss: bool = false

signal defeated


var health: int = 4
var frozen: bool = false
var _defeated: bool = false
var _target: Node2D = null
var _base_tint: Color = Color(0.75, 0.18, 0.15)

@onready var visual_body: Node2D = $VisualBody
@onready var attack_timer: Timer = $AttackTimer


func _ready() -> void:
	if is_boss:
		max_health = 12
		_base_tint = Color(0.55, 0.2, 0.15)
		CharacterVisual.build_mega_boss(visual_body)
		attack_timer.wait_time = 1.2
	else:
		max_health = 4
		CharacterVisual.build_buff_enemy(visual_body, _base_tint)
	health = max_health
	attack_timer.timeout.connect(_try_attack_player)


func is_bot() -> bool:
	return true


func is_defeated() -> bool:
	return _defeated or health <= 0


func defeat_from_fall() -> void:
	if _defeated:
		return
	_mark_defeated()
	queue_free()


func _mark_defeated() -> void:
	if _defeated:
		return
	_defeated = true
	remove_from_group("enemy")
	set_collision_layer_value(4, false)
	defeated.emit()


func _physics_process(delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	_find_target()
	if _target:
		var dir := signf(_target.global_position.x - global_position.x)
		var speed := CHASE_SPEED if not is_boss else CHASE_SPEED * 0.85
		velocity.x = dir * speed
		visual_body.scale.x = absf(visual_body.scale.x) * dir
	else:
		velocity.x = 0

	move_and_slide()


func _find_target() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		_target = players[0]


func take_damage(amount: int = 1) -> void:
	if _defeated:
		return
	health -= amount
	_flash()
	var orig_scale := visual_body.scale
	var tween := create_tween()
	tween.tween_property(visual_body, "scale", orig_scale * 1.05, 0.05)
	tween.tween_property(visual_body, "scale", orig_scale, 0.1)
	if health <= 0:
		_mark_defeated()
		_defeat_vfx()
		if is_boss:
			GameManager.add_coins(50)
		else:
			GameManager.add_coins(10)
		await get_tree().create_timer(0.3, true).timeout
		queue_free()


func freeze_bot(duration: float) -> void:
	frozen = true
	PowerEffects.freeze_character(visual_body)
	await get_tree().create_timer(duration).timeout
	frozen = false
	PowerEffects.unfreeze_character(visual_body)


func _try_attack_player() -> void:
	var reach := 55.0 if not is_boss else 70.0
	if _target and global_position.distance_to(_target.global_position) < reach:
		if _target.has_method("take_damage"):
			_target.take_damage(2 if is_boss else 1)
			_lunge_attack()


func _lunge_attack() -> void:
	var tween := create_tween()
	var orig_x := visual_body.scale.x
	tween.tween_property(visual_body, "scale", Vector2(orig_x * 1.2, visual_body.scale.y * 1.1), 0.08)
	tween.tween_property(visual_body, "scale", Vector2(orig_x, visual_body.scale.y), 0.12)


func _flash() -> void:
	var tween := create_tween()
	tween.tween_property(visual_body, "modulate", Color.WHITE, 0.05)
	tween.tween_property(visual_body, "modulate", Color(1, 1, 1, 1), 0.1)


func _defeat_vfx() -> void:
	for i in 5:
		var chunk := ColorRect.new()
		chunk.size = Vector2(randf_range(8, 16), randf_range(8, 16))
		chunk.color = _base_tint
		chunk.global_position = global_position + Vector2(randf_range(-30, 30), randf_range(-60, 0))
		get_tree().current_scene.add_child(chunk)
		var tween := chunk.create_tween()
		tween.tween_property(chunk, "position:y", chunk.position.y + 60, 0.4)
		tween.parallel().tween_property(chunk, "modulate:a", 0.0, 0.4)
		tween.finished.connect(chunk.queue_free)


func _on_hit_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(2 if is_boss else 1)
