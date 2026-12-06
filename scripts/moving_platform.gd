extends Node2D

const CLOUD_LEFT = preload("res://assets/platforms/platforms/moving_cloud_moving_left.png")
const CLOUD_RIGHT = preload("res://assets/platforms/platforms/moving_cloud_moving_right.png")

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
	# Pendants lean opposite to the platform movement.
	$PlatformArt0.texture = CLOUD_LEFT if x_speed > 0 else CLOUD_RIGHT

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	Global.point += 1
	queue_free()
