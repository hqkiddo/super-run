extends CharacterBody2D

const CharacterVisual = preload("res://scripts/character_visual.gd")
const PowerEffects = preload("res://scripts/power_effects.gd")

signal died
signal punched_bot(bot: Node2D)

enum FlyState { GROUND, AIR, FLYING, CRASHING }

const GRAVITY := 980.0
const RUN_SPEED := 280.0
const JUMP_VELOCITY := -420.0
const INVINCIBLE_TIME := 2.0
const FLY_RISE_SPEED := -320.0
const FLY_HOVER_GRAVITY := 0.12
const CRASH_SPEED := 1100.0
const SPACE_COMBO_WINDOW := 0.55

@export var max_health: int = 3

var health: int = 3
var is_invincible: bool = false
var is_dead: bool = false
var can_dash: bool = true
var is_dashing: bool = false
var _facing_dir: float = 1.0
var _fly_state: FlyState = FlyState.GROUND
var _space_presses: int = 0
var _last_space_time: float = 0.0
var _can_laser: bool = true
var _can_weather: bool = true

@onready var visual_body: Node2D = $VisualBody
@onready var punch_area: Area2D = $PunchArea
@onready var dash_timer: Timer = $DashCooldown
@onready var invincible_timer: Timer = $InvincibleTimer
@onready var laser_timer: Timer = $LaserCooldown
@onready var weather_timer: Timer = $WeatherCooldown
@onready var dash_particles: CPUParticles2D = $DashParticles
@onready var fly_particles: CPUParticles2D = $FlyParticles


func _ready() -> void:
	health = max_health
	CharacterVisual.build_skinny_noobie(visual_body)
	punch_area.body_entered.connect(_on_punch_hit)
	invincible_timer.timeout.connect(_on_invincible_end)
	dash_timer.timeout.connect(func(): can_dash = true)
	laser_timer.timeout.connect(func(): _can_laser = true)
	weather_timer.timeout.connect(func(): _can_weather = true)
	_setup_dash_particles()
	_setup_fly_particles()


func _setup_dash_particles() -> void:
	dash_particles.emitting = false
	dash_particles.amount = 20
	dash_particles.lifetime = 0.4
	dash_particles.direction = Vector2(-1, 0)
	dash_particles.spread = 25.0
	dash_particles.gravity = Vector2(0, 80)
	dash_particles.initial_velocity_min = 40.0
	dash_particles.initial_velocity_max = 100.0
	dash_particles.scale_amount_min = 2.0
	dash_particles.scale_amount_max = 4.0
	dash_particles.color = Color(0.6, 0.85, 1.0, 0.7)


func _setup_fly_particles() -> void:
	fly_particles.emitting = false
	fly_particles.amount = 16
	fly_particles.lifetime = 0.5
	fly_particles.direction = Vector2(0, 1)
	fly_particles.spread = 40.0
	fly_particles.gravity = Vector2(0, -20)
	fly_particles.initial_velocity_min = 20.0
	fly_particles.initial_velocity_max = 50.0
	fly_particles.color = Color(0.7, 0.9, 1.0, 0.6)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	var was_on_floor := is_on_floor()

	if _fly_state == FlyState.FLYING:
		velocity.y += GRAVITY * FLY_HOVER_GRAVITY * delta
		velocity.y = maxf(velocity.y, -120.0)
		fly_particles.emitting = true
	elif _fly_state == FlyState.CRASHING:
		velocity.y = CRASH_SPEED
		fly_particles.emitting = false
	elif not is_on_floor():
		velocity.y += GRAVITY * delta
		fly_particles.emitting = false
	else:
		fly_particles.emitting = false

	if is_dashing:
		velocity.x = RUN_SPEED * 2.8 * _facing_dir
		dash_particles.emitting = true
		dash_particles.direction = Vector2(-_facing_dir, 0)
	else:
		dash_particles.emitting = false
		var direction := Input.get_axis("move_left", "move_right")
		velocity.x = direction * RUN_SPEED

	if Input.is_action_just_pressed("jump"):
		_handle_space_press()

	if Input.is_action_just_pressed("dash") and can_dash and GameManager.has_power("speed"):
		_start_dash()

	if Input.is_action_just_pressed("punch"):
		_punch()

	if Input.is_action_just_pressed("ice_power") and GameManager.has_power("ice"):
		_use_ice()

	if Input.is_action_just_pressed("fire_power") and GameManager.has_power("fire"):
		_use_fire()

	if Input.is_action_just_pressed("laser_power") and GameManager.has_power("laser"):
		_use_laser()

	if Input.is_action_just_pressed("weather_power") and GameManager.has_power("weather"):
		_use_weather()

	_update_facing()
	move_and_slide()
	_check_obstacle_collision()
	_update_fly_state(was_on_floor)


func _handle_space_press() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_space_time > SPACE_COMBO_WINDOW:
		_space_presses = 0
	_last_space_time = now
	_space_presses += 1

	if GameManager.has_power("fly"):
		if _fly_state == FlyState.FLYING:
			_start_crash()
			return
		if _space_presses >= 2 and not is_on_floor():
			_start_flying()
			return

	if is_on_floor() and _fly_state != FlyState.CRASHING:
		velocity.y = JUMP_VELOCITY
		_fly_state = FlyState.AIR
		_space_presses = 1


func _start_flying() -> void:
	_fly_state = FlyState.FLYING
	velocity.y = FLY_RISE_SPEED
	visual_body.modulate = Color(0.85, 0.95, 1.0)
	PowerEffects.fly_hover_trail(get_tree().current_scene, global_position)


func _start_crash() -> void:
	_fly_state = FlyState.CRASHING
	velocity.y = CRASH_SPEED
	visual_body.modulate = Color(1.0, 0.7, 0.3)
	visual_body.scale = Vector2(_facing_dir * 1.2, 0.8)


func _update_fly_state(was_on_floor: bool) -> void:
	if _fly_state == FlyState.CRASHING and is_on_floor() and not was_on_floor:
		_on_crash_landed()
	elif is_on_floor() and _fly_state != FlyState.CRASHING:
		_fly_state = FlyState.GROUND
		_space_presses = 0
		visual_body.modulate = Color.WHITE
		visual_body.scale = Vector2(_facing_dir * absf(visual_body.scale.x), 1.0)
	elif not is_on_floor() and _fly_state == FlyState.GROUND:
		_fly_state = FlyState.AIR


func _on_crash_landed() -> void:
	var level: int = GameManager.get_power_level("fly")
	var radius: float = 70.0 + level * 12.0
	var hit_bots: Array = []

	PowerEffects.crash_slam(
		get_tree().current_scene,
		global_position,
		radius,
		level,
		func(body: Node2D):
			if body.has_method("take_damage") and body not in hit_bots:
				hit_bots.append(body)
				body.take_damage(3 + level)
	)
	_screen_shake(0.4)
	_fly_state = FlyState.GROUND
	_space_presses = 0
	visual_body.modulate = Color.WHITE
	visual_body.scale = Vector2(_facing_dir, 1.0)


func _update_facing() -> void:
	if Input.is_action_pressed("move_right"):
		_facing_dir = 1.0
	elif Input.is_action_pressed("move_left"):
		_facing_dir = -1.0
	elif velocity.x != 0:
		_facing_dir = signf(velocity.x)
	if _fly_state != FlyState.CRASHING:
		visual_body.scale.x = absf(visual_body.scale.x) * _facing_dir


func _facing() -> float:
	return _facing_dir


func _start_dash() -> void:
	var level: int = GameManager.get_power_level("speed")
	is_dashing = true
	can_dash = false
	dash_timer.wait_time = maxf(0.5, 1.5 - level * 0.15)
	dash_timer.start()
	PowerEffects.speed_dash(get_tree().current_scene, global_position, _facing_dir, level)
	_screen_shake(0.15)
	var tween := create_tween()
	tween.tween_property(self, "is_dashing", false, 0.3 + level * 0.05)


func _punch() -> void:
	punch_area.position.x = 30 * _facing_dir
	punch_area.monitoring = true
	var tween := create_tween()
	tween.tween_property(visual_body, "scale", Vector2(_facing_dir * 1.15, 0.92), 0.06)
	tween.tween_property(visual_body, "scale", Vector2(_facing_dir * 1.0, 1.0), 0.1)
	await get_tree().create_timer(0.15).timeout
	punch_area.monitoring = false


func _on_punch_hit(body: Node2D) -> void:
	if body.has_method("take_damage") and body != self:
		body.take_damage(1)
		punched_bot.emit(body)
		PowerEffects.punch_impact(get_tree().current_scene, body.global_position)
		if body.has_method("is_bot") and body.is_bot():
			GameManager.add_coins(5)


func _use_ice() -> void:
	var level: int = GameManager.get_power_level("ice")
	PowerEffects.ice_trap(
		get_tree().current_scene,
		global_position + Vector2(_facing_dir * 70, 0),
		45.0 + level * 10.0,
		level,
		func(body: Node2D):
			if body.has_method("freeze_bot"):
				body.freeze_bot(1.5 + level * 0.3)
	)


func _use_fire() -> void:
	var level: int = GameManager.get_power_level("fire")
	PowerEffects.fire_burst(
		get_tree().current_scene,
		global_position + Vector2(_facing_dir * 30, -10),
		_facing_dir,
		80.0 + level * 15.0,
		level,
		func(body: Node2D):
			if body.has_method("take_damage"):
				body.take_damage(2)
	)
	_screen_shake(0.2)


func _use_laser() -> void:
	if not _can_laser:
		return
	_can_laser = false
	var level: int = GameManager.get_power_level("laser")
	laser_timer.wait_time = maxf(0.8, 1.8 - level * 0.15)
	laser_timer.start()
	var hit_bots: Array = []
	PowerEffects.laser_eyes(
		get_tree().current_scene,
		global_position,
		_facing_dir,
		level,
		func(body: Node2D):
			if body.has_method("take_damage") and body not in hit_bots:
				hit_bots.append(body)
				body.take_damage(2 + level)
	)
	_screen_shake(0.1)


func _use_weather() -> void:
	if not _can_weather:
		return
	_can_weather = false
	var level: int = GameManager.get_power_level("weather")
	weather_timer.wait_time = maxf(2.0, 4.0 - level * 0.3)
	weather_timer.start()
	var hit_bots: Array = []
	PowerEffects.weather_control(
		get_tree().current_scene,
		global_position,
		level,
		func(body: Node2D):
			if body.has_method("take_damage") and body not in hit_bots:
				hit_bots.append(body)
				body.take_damage(1 + level)
				if body.has_method("freeze_bot"):
					body.freeze_bot(0.5)
	)
	_screen_shake(0.25)


func take_damage(amount: int = 1) -> void:
	if is_invincible:
		return
	health -= amount
	_flash_damage()
	velocity.x = -_facing_dir * 200
	if _fly_state == FlyState.FLYING:
		_fly_state = FlyState.AIR
	if health <= 0:
		is_dead = true
		died.emit()
		GameManager.on_player_died("combat")
	else:
		is_invincible = true
		invincible_timer.start(INVINCIBLE_TIME)


func _flash_damage() -> void:
	var tween := create_tween()
	tween.tween_property(visual_body, "modulate", Color.RED, 0.1)
	tween.tween_property(visual_body, "modulate", Color.WHITE, 0.1)


func _on_invincible_end() -> void:
	is_invincible = false


func respawn(pos: Vector2) -> void:
	global_position = pos
	health = max_health
	is_dead = false
	is_invincible = true
	velocity = Vector2.ZERO
	_fly_state = FlyState.GROUND
	_space_presses = 0
	visual_body.modulate = Color.WHITE
	invincible_timer.start(INVINCIBLE_TIME)


func _check_obstacle_collision() -> void:
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var collider = col.get_collider()
		if collider and collider.has_meta("obstacle"):
			take_damage(1)
			collider.queue_free()
			break


func _screen_shake(duration: float) -> void:
	var camera := get_node_or_null("Camera2D")
	if camera == null:
		return
	var orig: Vector2 = camera.offset
	var tween := create_tween()
	for i in 4:
		tween.tween_property(camera, "offset", Vector2(randf_range(-4, 4), randf_range(-3, 3)), duration / 4.0)
	tween.tween_property(camera, "offset", orig, 0.05)
