class_name StairGenerator
extends Node2D

class BlockConfig:
	var id: int
	var difficulty: float
	var w_start: float
	var w_end: float
	var scene: PackedScene

	func _init(_id: int, _diff: float, _ws: float, _we: float, _scene: PackedScene = null) -> void:
		id = _id
		difficulty = _diff
		w_start = _ws
		w_end = _we
		scene = _scene

@export_group("Difficulty Curve")
@export var tau: float = 40.0
@export var max_consecutive_hard: int = 2
@export var max_layers_without_safe: int = 4

@export_group("Block Scenes")
@export var scene_normal: PackedScene     
@export var scene_bounce: PackedScene      
@export var scene_conveyor: PackedScene    
@export var scene_fragile: PackedScene     
@export var scene_spike: PackedScene       

var _blocks: Array[BlockConfig] = []
var _consecutive_hard_count: int = 0
var _layers_since_safe: int = 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_init_blocks()


func _init_blocks() -> void:
	_blocks = [
		BlockConfig.new(1, 1.0, 60.0, 15.0, scene_normal),
		BlockConfig.new(2, 1.5, 25.0, 20.0, scene_bounce),
		BlockConfig.new(3, 3.0, 10.0, 25.0, scene_conveyor),
		BlockConfig.new(4, 4.5,  4.0, 25.0, scene_fragile),
		BlockConfig.new(5, 6.0,  1.0, 15.0, scene_spike)
	]


func get_next_block_config(survival_time: float) -> BlockConfig:
	if _consecutive_hard_count >= max_consecutive_hard or _layers_since_safe >= max_layers_without_safe:
		return _record_and_return(_blocks[0])

	var progress: float = 1.0 - exp(-survival_time / maxf(tau, 0.001))

	var weights: PackedFloat32Array = []
	weights.resize(_blocks.size())
	var total_weight: float = 0.0

	for i in range(_blocks.size()):
		var b := _blocks[i]
		var w := lerpf(b.w_start, b.w_end, progress)
		weights[i] = w
		total_weight += w

	var roll: float = _rng.randf() * total_weight
	for i in range(_blocks.size()):
		roll -= weights[i]
		if roll <= 0.0:
			return _record_and_return(_blocks[i])

	return _record_and_return(_blocks[0])


func spawn_next_stair(survival_time: float, spawn_pos: Vector2, parent_node: Node) -> Node2D:
	var config := get_next_block_config(survival_time)
	if config.scene == null:
		return null

	var stair_instance := config.scene.instantiate() as Node2D
	stair_instance.position = spawn_pos
	parent_node.add_child(stair_instance)
	return stair_instance


func _record_and_return(selected: BlockConfig) -> BlockConfig:
	if selected.difficulty >= 4.5:
		_consecutive_hard_count += 1
	else:
		_consecutive_hard_count = 0

	if is_equal_approx(selected.difficulty, 1.0):
		_layers_since_safe = 0
	else:
		_layers_since_safe += 1

	return selected


func reset() -> void:
	_consecutive_hard_count = 0
	_layers_since_safe = 0
