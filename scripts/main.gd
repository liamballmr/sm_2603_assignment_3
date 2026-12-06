extends Node2D

@export_group("Stair References")
@export var stair_generator: StairGenerator
@export var spawn_timer: Timer
@export var speedup_timer: Timer

@export_group("Disaster References")
@export var disaster_generator: DisasterGenerator
@export var disaster_timer: Timer
@export var disaster_interval_range := Vector2(25, 40)

@export_group("Game Pacing")
@export var base_speed: float = 150.0     
@export var max_speed: float = 400.0      
@export var speed_tau: float = 40.0       
@export var vertical_gap: float = 110.0   
@export var spawn_x_range := Vector2(340.0, 670.0) 

var screen_size: Vector2
var survival_time: float = 0.0
var is_game_active: bool = false


func _ready() -> void:
<<<<<<< Updated upstream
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
=======
	screen_size = get_viewport_rect().size
	start_game()
>>>>>>> Stashed changes


func _process(delta: float) -> void:
	if is_game_active:
		survival_time += delta


func start_game() -> void:
	survival_time = 0.0
	is_game_active = true
	Global.speed = base_speed
	
	if stair_generator:
		stair_generator.reset()
		
	_sync_spawn_timer()
	if spawn_timer:
		spawn_timer.start()
	if speedup_timer:
		speedup_timer.start()
		
	if disaster_generator:
		disaster_generator.reset()
	_schedule_next_disaster()


func game_over() -> void:
	is_game_active = false
	if spawn_timer:
		spawn_timer.stop()
	if speedup_timer:
		speedup_timer.stop()
	if disaster_timer:
		disaster_timer.stop()


func _on_spawn_timer_timeout() -> void:
	if not is_game_active or stair_generator == null:
		return
		
	var spawn_x := randf_range(spawn_x_range.x, spawn_x_range.y)
	var spawn_pos := Vector2(spawn_x, screen_size.y)
	
	stair_generator.spawn_stair(survival_time, spawn_pos)


func _on_speedup_timer_timeout() -> void:
	if not is_game_active:
		return
		
	var progress := 1.0 - exp(-survival_time / maxf(speed_tau, 0.001))
	Global.speed = lerpf(base_speed, max_speed, progress)
	_sync_spawn_timer()


func _sync_spawn_timer() -> void:
	if spawn_timer != null and Global.speed > 0.0:
		spawn_timer.wait_time = vertical_gap / Global.speed
		
func _on_disaster_timer_timeout() -> void:
	if not is_game_active or disaster_generator == null:
		return
		
	var spawn_pos := Vector2.ZERO
	disaster_generator.spawn_random_disaster(spawn_pos)
	
	_schedule_next_disaster()
	
func _schedule_next_disaster() -> void:
	if disaster_timer != null:
		disaster_timer.wait_time = randf_range(disaster_interval_range.x, disaster_interval_range.y)
		disaster_timer.start()
