extends Node2D

@export var fog_rect: ColorRect
var duration: float = 6.0  # 預設持續時間，會被 DisasterGenerator 自動覆蓋

func _ready() -> void:
	if fog_rect == null or fog_rect.material == null:
		queue_free()
		return
		
	var mat := fog_rect.material as ShaderMaterial
	mat = mat.duplicate()
	fog_rect.material = mat
	
	var base_color: Color = mat.get_shader_parameter("color")
	var target_alpha: float = base_color.a if base_color.a > 0.0 else 1.0
	base_color.a = 0.0
	mat.set_shader_parameter("color", base_color)
	
	var hold_time: float = maxf(duration - 3.0, 1.0)
	var tween := create_tween()
	
	tween.tween_method(
		func(a: float): _set_fog_alpha(mat, base_color, a),
		0.0, target_alpha, 1.5
	)
	tween.tween_interval(hold_time)
	tween.tween_method(
		func(a: float): _set_fog_alpha(mat, base_color, a),
		target_alpha, 0.0, 1.5
	)
	tween.tween_callback(queue_free)


func _set_fog_alpha(mat: ShaderMaterial, base_color: Color, alpha: float) -> void:
	base_color.a = alpha
	mat.set_shader_parameter("color", base_color)
