class_name DisasterGenerator
extends Node2D

class DisasterConfig:
	var id: int
	var name: String
	var weight: float
	var duration: float
	var scene: PackedScene

	func _init(_id: int, _name: String, _weight: float, _duration: float, _scene: PackedScene) -> void:
		id = _id
		name = _name
		weight = _weight
		duration = _duration
		scene = _scene

@export_group("Disaster Scenes")
@export var scene_flash: PackedScene
@export var scene_fog: PackedScene      # 新增：迷霧場景
@export var scene_rock: PackedScene

@export_group("Disaster Weights & Durations")
@export var weight_flash: float = 33.3
@export var duration_flash: float = 3.0

@export var weight_fog: float = 33.3    # 新增：迷霧出現權重
@export var duration_fog: float = 8.0   # 新增：迷霧持續秒數（含淡入淡出）

@export var weight_rock: float = 33.3

@export_group("Spawn Settings")
@export var prevent_repeat: bool = true

var _disasters: Array[DisasterConfig] = []
var _last_disaster_id: int = -1
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_init_disasters()


func _init_disasters() -> void:
	_disasters = [
		DisasterConfig.new(1, "Flash", weight_flash, duration_flash, scene_flash),
		DisasterConfig.new(2, "Fog", weight_fog, duration_fog, scene_fog), 
		DisasterConfig.new(2, "Rock", weight_rock, 1, scene_rock)
	]


func spawn_random_disaster(spawn_pos: Vector2 = Vector2.ZERO) -> Node2D:
	var config := _pick_disaster_config()
	if config == null or config.scene == null:
		push_warning("DisasterGenerator: 災難場景尚未設定")
		return null

	var disaster := config.scene.instantiate() as Node2D
	disaster.position = spawn_pos
	
	if "duration" in disaster:
		disaster.duration = config.duration
		
	add_child(disaster)
	return disaster


func reset() -> void:
	_last_disaster_id = -1
	for child in get_children():
		# 確保不會誤刪還在底下的 Timer
		if not child is Timer:
			child.queue_free()


func _pick_disaster_config() -> DisasterConfig:
	if _disasters.is_empty():
		return null

	var pool: Array[DisasterConfig] = []
	var total_weight: float = 0.0

	for d in _disasters:
		if prevent_repeat and _disasters.size() > 1 and d.id == _last_disaster_id:
			continue
		pool.append(d)
		total_weight += d.weight

	var roll: float = _rng.randf() * total_weight
	for d in pool:
		roll -= d.weight
		if roll <= 0.0:
			_last_disaster_id = d.id
			return d

	_last_disaster_id = pool[0].id
	return pool[0]
