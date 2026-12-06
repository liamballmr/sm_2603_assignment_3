extends CanvasLayer

const LAYER_NAMES := ["sky", "near"]
const PHASES := [
    [preload("res://assets/background/dream_phases/art/phase_1_sky.png"), preload("res://assets/background/dream_phases/art/phase_1_near.png")],
    [preload("res://assets/background/dream_phases/art/phase_2_sky.png"), preload("res://assets/background/dream_phases/art/phase_2_near.png")],
    [preload("res://assets/background/dream_phases/art/phase_3_sky.png"), preload("res://assets/background/dream_phases/art/phase_3_near.png")]
]

## Leave at ".." when instancing directly under the game's Main node.
@export var clock_path: NodePath = ^".."
@export var show_phase_label := false
@onready var artwork: ColorRect = $Screen/Artwork
@onready var phase_label: Label = $Screen/Artwork/PhaseName
@onready var shader_material := artwork.material as ShaderMaterial
var clock: Node
var preview_time := 0.0
var last_pair := Vector2i(-1, -1)

func _ready() -> void:
    var candidate := get_node_or_null(clock_path)
    if candidate != null and "survival_time" in candidate:
        clock = candidate
    _display_time(0.0)

func _process(delta: float) -> void:
    if is_instance_valid(clock):
        _display_time(float(clock.get("survival_time")))
    else:
        preview_time += delta
        _display_time(preview_time)

func _display_time(seconds: float) -> void:
    var first := 0
    var second := 0
    var weight := 0.0
    if seconds >= 42.0:
        first = 2
        second = 2
    elif seconds >= 40.0:
        first = 1
        second = 2
        weight = smoothstep(40.0, 42.0, seconds)
    elif seconds >= 22.0:
        first = 1
        second = 1
    elif seconds >= 20.0:
        second = 1
        weight = smoothstep(20.0, 22.0, seconds)

    var pair := Vector2i(first, second)
    if pair != last_pair:
        for i in range(LAYER_NAMES.size()):
            shader_material.set_shader_parameter(LAYER_NAMES[i] + "_a", PHASES[first][i])
            shader_material.set_shader_parameter(LAYER_NAMES[i] + "_b", PHASES[second][i])
        phase_label.text = "Phase %d" % (first + 1)
        last_pair = pair
    shader_material.set_shader_parameter("blend", weight)
    shader_material.set_shader_parameter("play_seconds", seconds)
    phase_label.visible = show_phase_label
