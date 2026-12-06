extends Node2D

@export_group("Rock Physics & Timing")
@export var warning_time: float = 1.2      
@export var initial_speed: float = 200.0  
@export var gravity: float = 650.0         
@export var rotation_speed: float = 4.0    
@export var despawn_y: float = 720.0       

@onready var rock_sprite: Sprite2D = $Sprite2D
@onready var warning_icon: Sprite2D = $WarningIcon
@onready var hitbox: Area2D = $Area2D

var _is_falling: bool = false
var _current_speed: float = 0.0
var _blink_tween: Tween
var duration: float = 4.0


func _ready() -> void:
	_current_speed = initial_speed
	

	rock_sprite.visible = false
	hitbox.monitoring = false
	hitbox.body_entered.connect(_on_area_2d_body_entered)
	
	warning_icon.visible = true
	_start_warning_blink()

	await get_tree().create_timer(warning_time).timeout
	_begin_fall()


func _begin_fall() -> void:
	if not is_instance_valid(self):
		return
		
	_is_falling = true
	if _blink_tween:
		_blink_tween.kill()
	warning_icon.visible = false
	
	rock_sprite.visible = true
	hitbox.monitoring = true


func _process(delta: float) -> void:
	if not _is_falling:
		return
		
	_current_speed += gravity * delta
	position.y += _current_speed * delta
	rock_sprite.rotation += rotation_speed * delta

	if position.y > despawn_y:
		queue_free()


func _start_warning_blink() -> void:
	_blink_tween = create_tween().set_loops()
	_blink_tween.tween_property(warning_icon, "modulate:a", 0.15, 0.15)
	_blink_tween.tween_property(warning_icon, "modulate:a", 1.0, 0.15)
	AudioManager.sfx_play(AudioManager.SFX.WARNING)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not _is_falling:
		return
		
	if body is CharacterBody2D or body.name == "character":
		Global.hp -= 1
		if body.has_method("play_hurt_effect"):
			body.play_hurt_effect()
		if body.has_method("take_damage"):
			body.take_damage()
		elif body.has_method("die"):
			body.die()
		_shatter_and_destroy()
		


func _shatter_and_destroy() -> void:
	hitbox.set_deferred("monitoring", false)
	
	queue_free()
