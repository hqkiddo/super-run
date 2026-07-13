extends CharacterBody2D

const CharacterVisual = preload("res://scripts/character_visual.gd")
const WeaponData = preload("res://scripts/weapon_data.gd")

const GRAVITY := 980.0
const RUN_SPEED := 260.0
const JUMP_VELOCITY := -420.0
const INVINCIBLE_TIME := 1.5
const HIT_COIN_PENALTY := 10

@export var max_health: int = 5

var health: int = 5
var is_dead: bool = false
var is_invincible: bool = false
var input_locked: bool = false
var _facing_dir: float = 1.0

@onready var visual_body: Node2D = $VisualBody
@onready var attack_area: Area2D = $AttackArea
@onready var invincible_timer: Timer = $InvincibleTimer


func _ready() -> void:
	health = max_health
	_refresh_weapon_visual()
	attack_area.body_entered.connect(_on_attack_hit)
	invincible_timer.timeout.connect(func(): is_invincible = false)


func _refresh_weapon_visual() -> void:
	CharacterVisual.build_prince(visual_body, SaveData.get_equipped_weapon())
	visual_body.scale.x = absf(visual_body.scale.x) * _facing_dir


func set_input_locked(locked: bool) -> void:
	input_locked = locked


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if input_locked:
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		velocity.x = 0.0
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * RUN_SPEED

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("attack"):
		_sword_attack()

	if direction != 0:
		_facing_dir = signf(direction)
	visual_body.scale.x = absf(visual_body.scale.x) * _facing_dir

	move_and_slide()


func _sword_attack() -> void:
	attack_area.position.x = 36 * _facing_dir
	attack_area.monitoring = true
	CharacterVisual.spawn_weapon_slash(
		get_tree().current_scene,
		global_position + Vector2(0, -30),
		_facing_dir,
		SaveData.get_equipped_weapon()
	)
	var tween := create_tween()
	tween.tween_property(visual_body, "rotation", 0.45 * _facing_dir, 0.05)
	tween.tween_property(visual_body, "rotation", 0.0, 0.12)
	tween.parallel().tween_property(visual_body, "scale", Vector2(_facing_dir * 1.12, 0.95), 0.06)
	tween.tween_property(visual_body, "scale", Vector2(_facing_dir, 1.0), 0.1)
	await get_tree().create_timer(0.15).timeout
	attack_area.monitoring = false


func _on_attack_hit(body: Node2D) -> void:
	if body.is_in_group("hostile_princess"):
		return
	if body.has_method("take_damage") and body != self:
		body.take_damage(WeaponData.get_equipped_damage())


func take_damage(amount: int = 1, from_enemy: bool = false) -> void:
	if is_invincible or is_dead:
		return
	if from_enemy:
		SaveData.lose_coins(HIT_COIN_PENALTY)
	health -= amount
	_flash_damage()
	velocity.x = -_facing_dir * 180
	if health <= 0:
		is_dead = true
		GameManager.player_died.emit()
	else:
		is_invincible = true
		invincible_timer.start(INVINCIBLE_TIME)


func respawn(pos: Vector2) -> void:
	global_position = pos
	health = max_health
	is_dead = false
	is_invincible = true
	velocity = Vector2.ZERO
	visual_body.modulate = Color.WHITE
	invincible_timer.start(INVINCIBLE_TIME)


func _flash_damage() -> void:
	var tween := create_tween()
	tween.tween_property(visual_body, "modulate", Color.RED, 0.08)
	tween.tween_property(visual_body, "modulate", Color.WHITE, 0.08)
