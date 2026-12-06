extends Node
@export var point: int = 0
@export var speed: float = 170
@export var hp: int = 3
var final_score: int = 0
var round_finished := false

func _process(_delta: float) -> void:
    if hp <= 0 and not round_finished:
        gameover()

func reset_run() -> void:
    point = 0
    hp = 3
    round_finished = false

func gameover() -> void:
    if round_finished:
        return
    round_finished = true
    final_score = maxi(point, 0)
    var arena := get_tree().current_scene
    if arena != null and arena.has_method("game_over"):
        arena.game_over()
    AudioManager.sfx_stop_all()
    get_tree().paused = true
    _show_game_over.call_deferred()

func _show_game_over() -> void:
    get_tree().change_scene_to_file("res://scenes/game_over.tscn")
