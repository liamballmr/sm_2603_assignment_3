extends Node2D

@export_group("Rock Physics & Timing")
@export var warning_time: float = 1.2      # 頂部警告持續時間（秒）
@export var initial_speed: float = 200.0   # 開始下墜時的初速度
@export var gravity: float = 650.0         # 下墜重力加速度
@export var rotation_speed: float = 4.0    # 落石自轉角速度
@export var despawn_y: float = 720.0       # 超出底部局部座標後自動釋放

@onready var rock_sprite: Sprite2D = $Sprite2D
@onready var warning_icon: Sprite2D = $WarningIcon
@onready var hitbox: Area2D = $Area2D

var _is_falling: bool = false
var _current_speed: float = 0.0
var _blink_tween: Tween
var duration: float = 4.0


func _ready() -> void:
	_current_speed = initial_speed
	
	# 1. 預警階段：隱藏石頭與碰撞框，顯示頂部 warning.png 並閃爍
	rock_sprite.visible = false
	hitbox.monitoring = false
	hitbox.body_entered.connect(_on_area_2d_body_entered)
	
	warning_icon.visible = true
	_start_warning_blink()
	
	# 2. 等待警告時間結束後開始墜落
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
		
	# 加速下墜並自轉
	_current_speed += gravity * delta
	position.y += _current_speed * delta
	rock_sprite.rotation += rotation_speed * delta
	
	# 掉出螢幕底部後自我銷毀
	if position.y > despawn_y:
		queue_free()


func _start_warning_blink() -> void:
	_blink_tween = create_tween().set_loops()
	_blink_tween.tween_property(warning_icon, "modulate:a", 0.15, 0.15)
	_blink_tween.tween_property(warning_icon, "modulate:a", 1.0, 0.15)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not _is_falling:
		return
		
	# 1. 撞擊玩家角色（Layer 1）
	if body is CharacterBody2D or body.name == "character":
		Global.hp -= 1
		if body.has_method("take_damage"):
			body.take_damage()
		elif body.has_method("die"):
			body.die()
		_shatter_and_destroy()
		
	# 2. 撞擊樓梯方塊的碰撞體（Layer 2 的 StaticBody2D）
	elif body is StaticBody2D:
		# 排除左右兩道黑牆（WallLeft / WallRight），只針對樓梯方塊觸發
		if body.name != "WallLeft" and body.name != "WallRight":
			_shatter_and_destroy()


func _shatter_and_destroy() -> void:
	# 立即關閉碰撞箱，避免同一幀內重複觸發兩次碰撞
	hitbox.set_deferred("monitoring", false)
	
	# 可在此處擴充碎裂粒子或音效
	queue_free()
