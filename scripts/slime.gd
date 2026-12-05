extends Node2D

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	position.y -= Global.speed * delta

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	Global.point += 1
	queue_free()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		body.jump_force = 450
		await get_tree().create_timer(1).timeout
		body.jump_force = 680
