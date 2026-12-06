extends CanvasLayer

const HEART := preload("res://assets/ui/heart.png")
const HEART_SIZE := Vector2(48, 48)
var displayed_hp := -1
var hearts: Array[TextureRect] = []

func _ready() -> void:
    _update_hearts()

func _process(_delta: float) -> void:
    if displayed_hp != maxi(Global.hp, 0):
        _update_hearts()

func _update_hearts() -> void:
    displayed_hp = maxi(Global.hp, 0)
    var slots := maxi(3, displayed_hp)
    while hearts.size() < slots:
        var heart := TextureRect.new()
        heart.texture = HEART
        heart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
        heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
        heart.position = Vector2(32 + hearts.size() * 60, 32)
        heart.size = HEART_SIZE
        add_child(heart)
        hearts.append(heart)
    for i in range(hearts.size()):
        hearts[i].visible = i < slots
        hearts[i].modulate = Color.WHITE if i < displayed_hp else Color(0.45, 0.4, 0.5, 0.25)
