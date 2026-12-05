extends Node2D

@export var x_speed : float = 100

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	position.y -= Global.speed * delta
	position.x += x_speed * delta
	if position.x > 670 or position.x < 340:
		x_speed *= -1

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	Global.point += 1
	queue_free()
