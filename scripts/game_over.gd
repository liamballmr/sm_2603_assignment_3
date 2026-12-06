extends Control

const ScoreDisplay := preload("res://scripts/score_display.gd")
var restart_button: Button
var quit_button: Button
var score: Control
var leaving := false

func _ready() -> void:
    get_tree().paused = false
    AudioManager.bgm_play(AudioManager.BGM.END)
    var background := TextureRect.new()
    background.texture = preload("res://assets/ui/game_over.png")
    background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(background)
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var panel := VBoxContainer.new()
    panel.name = "Results"
    panel.alignment = BoxContainer.ALIGNMENT_CENTER
    panel.add_theme_constant_override("separation", 28)
    add_child(panel)
    panel.anchor_left = 0.5
    panel.anchor_right = 0.5
    panel.anchor_top = 0.72
    panel.anchor_bottom = 0.72
    panel.offset_left = -360
    panel.offset_right = 360
    panel.offset_bottom = 170

    score = ScoreDisplay.new()
    score.name = "FinalScore"
    score.live_score = false
    score.centered = true
    score.custom_minimum_size = Vector2(720, 48)
    panel.add_child(score)
    var buttons := HBoxContainer.new()
    buttons.alignment = BoxContainer.ALIGNMENT_CENTER
    buttons.add_theme_constant_override("separation", 28)
    panel.add_child(buttons)
    restart_button = _button("RESTART", buttons)
    quit_button = _button("QUIT", buttons)
    restart_button.pressed.connect(_restart)
    quit_button.pressed.connect(_quit)
    restart_button.grab_focus()

func _button(caption: String, parent: Node) -> Button:
    var button := (preload("res://scripts/pixel_text_button.gd")).new()
    button.text = caption
    button.custom_minimum_size = Vector2(300, 76)
    parent.add_child(button)
    return button

func _restart() -> void:
    if leaving:
        return
    leaving = true
    restart_button.disabled = true
    quit_button.disabled = true
    Global.reset_run()
    get_tree().change_scene_to_file("res://scenes/main.tscn")

func _quit() -> void:
    get_tree().quit()
