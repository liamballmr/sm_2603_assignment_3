extends Button

const GLYPHS = preload("res://scripts/score_display.gd").GLYPHS
const PIXEL := 5
const BOLD_EXTRA := 2

func _ready() -> void:
    for state in ["normal", "hover", "pressed", "focus", "disabled"]:
        var outline := StyleBoxFlat.new()
        outline.bg_color = Color.TRANSPARENT
        outline.border_color = Color.WHITE
        outline.set_border_width_all(5)
        outline.set_corner_radius_all(18)
        outline.anti_aliasing = true
        # Focus uses the same frame, avoiding a second overlapping border.
        add_theme_stylebox_override(state, outline if state != "focus" else StyleBoxEmpty.new())
    # Keep native Button input and accessibility; draw its text as pixel blocks.
    for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color", "font_hover_pressed_color", "font_outline_color"]:
        add_theme_color_override(state, Color.TRANSPARENT)
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _draw() -> void:
    var x := (size.x - ((text.length() * 6 - 1) * PIXEL + BOLD_EXTRA)) / 2.0
    var top := (size.y - 7 * PIXEL) / 2.0
    for character in text:
        if GLYPHS.has(character):
            var rows: Array = GLYPHS[character]
            for y in range(7):
                for column in range(5):
                    if rows[y][column] == "1":
                        draw_rect(Rect2(x + column * PIXEL, top + y * PIXEL, PIXEL + BOLD_EXTRA, PIXEL), Color.WHITE)
        x += 6 * PIXEL
