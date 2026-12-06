extends AnimatedSprite2D

@onready var body := get_parent() as CharacterBody2D
var was_grounded := false

func _physics_process(_delta: float) -> void:
	if body == null:
		return

	if absf(body.velocity.x) > 1.0:
		flip_h = body.velocity.x < 0.0

	var grounded := body.is_on_floor()
	if not grounded:
		# Hold the raised-ear pose on ascent. Cycle the three fall frames on descent.
		if body.velocity.y < 0.0:
			animation = &"fall"
			pause()
			set_frame_and_progress(0, 0.0)
		else:
			play(&"fall")
	elif not was_grounded:
		play(&"land")
	elif animation != &"land" or not is_playing():
		if absf(body.velocity.x) > 1.0:
			play(&"move")
		else:
			play(&"idle")
	was_grounded = grounded
