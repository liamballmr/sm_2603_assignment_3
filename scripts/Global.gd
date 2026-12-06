extends Node
@export var point : int = 0
@export var speed : float = 170
@export var hp : int = 3

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if hp == 0:
		gameover()

func gameover():
	print("gameover")
