extends Node2D

@export var dif_coe:float #difficulty coefficient

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	position.y -= Global.speed * delta

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	Global.point += 1
	queue_free()
