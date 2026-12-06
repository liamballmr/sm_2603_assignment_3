extends StairGenerator

@export var spawn_timer: Timer
@export var base_speed: float = 150.0     
@export var max_speed: float = 400.0      
@export var vertical_gap: float = 110.0   

var screen_size: Vector2
@export var survival_time: float = 0.0

@onready var platform: PackedScene = preload("res://scenes/platform.tscn")
@onready var slime: PackedScene = preload("res://scenes/slime.tscn")
@onready var thorn: PackedScene = preload("res://scenes/thorn.tscn")
@onready var net: PackedScene = preload("res://scenes/net.tscn")
@onready var moving_platform: PackedScene = preload("res://scenes/moving_platform.tscn")


func _ready() -> void:
	scene_normal = platform
	scene_bounce = slime
	scene_conveyor = moving_platform
	scene_fragile = net
	scene_spike = thorn
	

	super._ready()
	
	# Spawn coordinates use this scaled scene's local space.
	screen_size = get_viewport_rect().size / global_scale
	Global.speed = base_speed
	_sync_spawn_timer()


func _process(delta: float) -> void:
	survival_time += delta


func _on_timer_timeout() -> void:
	var spawn_pos := Vector2(randi_range(340, 670), screen_size.y)
	spawn_next_stair(survival_time, spawn_pos, self)


func _on_speedup_timer_timeout() -> void:
	var speed_progress := 1.0 - exp(-survival_time / tau)
	Global.speed = lerpf(base_speed, max_speed, speed_progress)
	
	_sync_spawn_timer()


func _sync_spawn_timer() -> void:
	if spawn_timer != null and Global.speed > 0.0:
		spawn_timer.wait_time = vertical_gap / Global.speed
