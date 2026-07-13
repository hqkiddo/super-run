extends CharacterBody2D

const SPEED := 240.0

@onready var cop_mount: Node2D = $CopMount


func _ready() -> void:
	add_to_group("police_boat")


func get_boat_position() -> Vector2:
	return global_position


func _physics_process(_delta: float) -> void:
	var direction := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	velocity = direction * SPEED
	move_and_slide()
