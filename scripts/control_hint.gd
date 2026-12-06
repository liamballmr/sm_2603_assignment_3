extends Control

const EDGE := Color("b8b8b8")
const FACE := Color("424242")
const INK := Color("d8d8d8")
const ARROW := ["00100", "01100", "11111", "01100", "00100"]
var arena: Node

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    arena = get_parent().get_parent()
    _update_visibility()

func _process(_delta: float) -> void:
    _update_visibility()

func _update_visibility() -> void:
    if not is_instance_valid(arena):
        visible = false
        return
    var seconds: float = arena.survival_time
    visible = seconds < 5.0
    modulate.a = 1.0 - smoothstep(4.5, 5.0, seconds)

func _key(rect: Rect2) -> void:
    # Stepped corners keep the keycaps aligned to the pixel grid.
    draw_rect(Rect2(rect.position + Vector2(4, 0), rect.size - Vector2(8, 0)), EDGE)
    draw_rect(Rect2(rect.position + Vector2(0, 4), rect.size - Vector2(0, 8)), EDGE)
    draw_rect(Rect2(rect.position + Vector2(4, 4), rect.size - Vector2(8, 12)), FACE)

func _arrow(origin: Vector2, right: bool) -> void:
    for y in range(5):
        for x in range(5):
            if ARROW[y][x] == "1":
                var column := 4 - x if right else x
                draw_rect(Rect2(origin + Vector2(column * 5, y * 5), Vector2(5,5)), INK)

func _draw() -> void:
    _key(Rect2(0, 0, 64, 60))
    _key(Rect2(80, 0, 64, 60))
    _key(Rect2(168, 0, 180, 60))
    _arrow(Vector2(19, 16), false)
    _arrow(Vector2(99, 16), true)
    # Standard spacebar symbol: wide horizontal stroke with raised ends.
    draw_rect(Rect2(207, 31, 102, 5), INK)
    draw_rect(Rect2(207, 21, 5, 10), INK)
    draw_rect(Rect2(304, 21, 5, 10), INK)
