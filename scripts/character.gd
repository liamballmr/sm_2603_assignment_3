extends CharacterBody2D


@export var speed: float = 300.0
@export var gravity: float = 2400.0   
@export var max_y: float = 1000.0
@export var jump_force: float = 800.0

@onready var bunny_visual: AnimatedSprite2D = $BunnyVisual
@onready var normal_tint: Color = bunny_visual.modulate
var hurt_tween: Tween

func play_hurt_effect() -> void:
	if hurt_tween != null and hurt_tween.is_valid():
		hurt_tween.kill()
	bunny_visual.modulate = Color(1.0, 0.25, 0.25, normal_tint.a)
	hurt_tween = create_tween()
	hurt_tween.tween_interval(0.1)
	hurt_tween.tween_property(bunny_visual, "modulate", normal_tint, 0.3)
	AudioManager.sfx_play(AudioManager.SFX.HIT)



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
