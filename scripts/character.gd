extends CharacterBody2D
<<<<<<< Updated upstream
@export var speed = 300
@export var gravity = 40
@export var max_y = 1000
@export var jump_force = 800
=======

@export var speed: float = 300.0
@export var gravity: float = 2400.0   
@export var max_y: float = 1000.0
@export var jump_force: float = 680.0

>>>>>>> Stashed changes

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, max_y)

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -jump_force
		AudioManager.sfx_play(AudioManager.SFX.JUMP)

	var x_direction := Input.get_axis("left", "right")
	velocity.x = speed * x_direction

	move_and_slide()

	if is_on_floor() and not is_zero_approx(velocity.x):
		AudioManager.sfx_play(AudioManager.SFX.RUN)
	else:
		AudioManager.sfx_stop(AudioManager.SFX.RUN)


func die() -> void:
	AudioManager.sfx_stop_all()
	Global.gameover()


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	die()
