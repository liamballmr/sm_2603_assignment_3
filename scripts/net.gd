extends Node2D

var breaking := false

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
		if breaking:
			return
		breaking = true
		# Four poses over the existing half-second lifetime.
		for frame_index in range(4):
			for i in range(3):
				get_node("PlatformArt%d" % i).frame = frame_index
			await get_tree().create_timer(0.125).timeout
		queue_free()
