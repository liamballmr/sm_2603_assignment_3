extends Node2D

var screen_size
var obstacle_type : int = 0
var obstacle
@onready var platform : PackedScene = preload("res://scenes/platform.tscn")
@onready var slime : PackedScene = preload("res://scenes/slime.tscn")
@onready var thorn : PackedScene = preload("res://scenes/thorn.tscn")
@onready var net : PackedScene = preload("res://scenes/net.tscn")
@onready var moving_platform : PackedScene = preload("res://scenes/moving_platform.tscn")

func _ready() -> void:
	screen_size = get_viewport_rect().size

func _process(delta: float) -> void:
	pass

func _on_timer_timeout() -> void:
	var temp = int(randf_range(1, 6))
	while temp == obstacle_type && temp == 5:
		temp = int(randf_range(1, 6))
	obstacle_type = temp
	if obstacle_type == 1:
		obstacle = platform.instantiate()
	elif obstacle_type == 2:
		obstacle = slime.instantiate()
	elif obstacle_type == 3:
		obstacle = moving_platform.instantiate()
	elif obstacle_type == 4:
		obstacle = net.instantiate()
	elif obstacle_type == 5:
		obstacle = thorn.instantiate()	
	obstacle.position.x = randi_range(340, 670)
	obstacle.position.y = screen_size.y
	add_child(obstacle)

func _on_speedup_timer_timeout() -> void:
	Global.speed += 10
	print("speeded up")
