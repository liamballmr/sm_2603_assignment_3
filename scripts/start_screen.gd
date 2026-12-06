extends Node

const MAIN := "res://scenes/main.tscn"
const DESIGN := Vector2(1672, 941)
const FALL := [preload("res://assets/start_screen/fall_0.png"), preload("res://assets/start_screen/fall_1.png"), preload("res://assets/start_screen/fall_2.png")]
var overlay := CanvasLayer.new()
var canvas := Node2D.new()
var elapsed := -1.0
var bed_crack_played := false
var title: Sprite2D
var sky: Sprite2D
var left: Sprite2D
var right: Sprite2D
var bunny: Sprite2D
var game: Node
var player: Node2D
var start_pos := Vector2(835,482)
var bed_scale := 1.0
var bunny_scale := 1.0
var prompt: Control
var prompt_pulse: Tween

func sprite(texture: Texture2D, pos: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	s.position = pos
	canvas.add_child(s)
	return s

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.layer = 100
	add_child(overlay)
	overlay.add_child(canvas)
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sky = sprite(preload("res://assets/start_screen/gradient.png"), DESIGN/2.0)
	left = sprite(preload("res://assets/start_screen/bed_left.png"), Vector2(831.5,532))
	right = sprite(preload("res://assets/start_screen/bed_right.png"), left.position)
	bunny = sprite(FALL[0], start_pos)
	title = sprite(preload("res://assets/start_screen/title.png"), DESIGN/2.0)
	var title_material := ShaderMaterial.new()
	title_material.shader = preload("res://scripts/shaders/resize_title.gdshader")
	title_material.set_shader_parameter("backdrop", preload("res://assets/start_screen/gradient.png"))
	title.material = title_material
	prompt = (preload("res://scripts/start_prompt.gd")).new()
	prompt.name = "StartPrompt"
	prompt.size = Vector2(900, 70)
	prompt.position = Vector2((DESIGN.x - 900) / 2.0, 784)
	prompt.pivot_offset = prompt.size / 2.0
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(prompt)
	prompt_pulse = create_tween().set_loops()
	prompt_pulse.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	prompt_pulse.tween_property(prompt, "scale", Vector2(1.08, 1.08), 0.85)
	prompt_pulse.tween_property(prompt, "scale", Vector2.ONE, 0.85)
	resize_canvas()
	left.hide()
	right.hide()
	bunny.hide()
	get_viewport().size_changed.connect(resize_canvas)

func resize_canvas() -> void:
	var size := get_viewport().get_visible_rect().size
	var factor := minf(size.x/DESIGN.x,size.y/DESIGN.y)
	canvas.scale = Vector2.ONE*factor
	canvas.position = (size-DESIGN*factor)/2.0
	sky.scale = size/(DESIGN*factor)
	# Read the current gameplay scale without starting its scripts or timers.
	var reference := (load(MAIN) as PackedScene).instantiate() as Node2D
	var character := reference.get_node("character") as Node2D
	var visual := character.get_node("BunnyVisual") as Node2D
	bunny_scale = reference.scale.y * character.scale.y * visual.scale.y / factor
	reference.free()
	# Sleeping rabbit in title.png spans approximately 250 source pixels.
	bed_scale = 32.0 * bunny_scale / 250.0
	left.scale = Vector2.ONE * bed_scale
	right.scale = Vector2.ONE * bed_scale
	bunny.scale = Vector2.ONE * bunny_scale
	start_pos = Vector2(831.5,532) + (Vector2(835,482)-Vector2(831.5,532))*bed_scale
	bunny.position = start_pos
	(title.material as ShaderMaterial).set_shader_parameter("bed_scale", bed_scale)

func _input(event: InputEvent) -> void:
	if elapsed < 0 and event is InputEventKey and event.keycode == KEY_SPACE and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		elapsed = 0
		prompt_pulse.kill()
		prompt.hide()
		get_tree().paused = true
		open_game.call_deferred()

func open_game() -> void:
	# Keep the overlay above the real gameplay scene for a continuous handoff.
	var tree := get_tree()
	var gameplay := load(MAIN) as PackedScene
	game = gameplay.instantiate()
	tree.root.add_child(game)
	tree.current_scene = game
	player = game.get_node("character")
	# Align the gameplay spawn with the intro rabbit in viewport coordinates.
	var intro_screen_position := canvas.get_global_transform_with_canvas() * start_pos
	var spawn_position := player.get_canvas_transform().affine_inverse() * intro_screen_position
	player.global_position.x = spawn_position.x
	player.hide()
	left.show()
	right.show()
	bunny.show()

func _process(delta: float) -> void:
	if elapsed < 0 or not is_instance_valid(player):
		return
	elapsed += delta
	var t := elapsed
	if t >= 0.12 and not bed_crack_played:
		bed_crack_played = true
		var crack_sound := AudioStreamPlayer.new()
		crack_sound.name = "IntroBedCrackSound"
		crack_sound.stream = AudioManager.sfx_library.get(AudioManager.SFX.FLASH)
		crack_sound.bus = &"SFX"
		# The intro pauses gameplay; this sound must still play and finish.
		crack_sound.process_mode = Node.PROCESS_MODE_ALWAYS
		get_tree().root.add_child(crack_sound)
		crack_sound.finished.connect(crack_sound.queue_free)
		crack_sound.play()
	title.modulate.a = 1.0-smoothstep(0.03,0.23,t)
	var split := smoothstep(0.12,1.15,t)
	var shake := sin(t*82.0)*4.0*(1.0-smoothstep(0.15,0.45,t))
	left.position = Vector2(831.5+(shake-480*split)*bed_scale,532-520*split*bed_scale)
	right.position = Vector2(831.5+(shake+480*split)*bed_scale,532-520*split*bed_scale)
	left.rotation = -0.46*split
	right.rotation = 0.46*split
	var reveal := smoothstep(0.52,1.72,t)
	sky.modulate.a = 1.0-reveal
	left.modulate.a = 1.0-reveal
	right.modulate.a = 1.0-reveal
	var target := canvas.get_global_transform_with_canvas().affine_inverse()*player.get_global_transform_with_canvas().origin
	var lift := Vector2(target.x, target.y-150)
	if t < 0.85:
		bunny.position = start_pos.lerp(lift,smoothstep(0.17,0.85,t))
	else:
		bunny.position = lift.lerp(target,pow(clampf((t-0.85)/1.05,0,1),1.7))
	bunny.texture = FALL[int(t*9)%3]
	var visual := player.get_node_or_null("BunnyVisual") as Node2D
	var end_scale := 1.0
	if visual:
		end_scale = visual.get_global_transform_with_canvas().get_scale().abs().y/canvas.scale.y
	bunny.scale = Vector2.ONE*end_scale
	if t>=1.9:
		# Transfer the final animated position exactly, including scene transforms.
		var final_screen_position := canvas.get_global_transform_with_canvas() * bunny.position
		player.global_position = player.get_canvas_transform().affine_inverse() * final_screen_position
		player.show()
		get_tree().paused = false
		queue_free()
