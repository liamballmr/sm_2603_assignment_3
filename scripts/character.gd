extends CharacterBody2D
@export var speed = 300
@export var gravity = 40
@export var max_y = 1000
@export var jump_force = 800

func _physics_process(delta: float) -> void:
	if !is_on_floor():
		velocity.y += gravity
		if velocity.y > max_y:
			velocity.y = max_y
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -jump_force
	var x_direction := Input.get_axis("left", "right")
	velocity.x = speed * x_direction

	move_and_slide()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	Global.gameover()
