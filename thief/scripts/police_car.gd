extends Area2D

const ThiefVisual = preload("res://scripts/thief_visual.gd")

signal thief_delivered

@onready var visual: Node2D = $Visual


func _ready() -> void:
	add_to_group("police_car")
	ThiefVisual.build_police_car(visual)
	body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node2D) -> void:
	pass
