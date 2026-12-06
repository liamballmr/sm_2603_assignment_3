extends Node2D

func _ready() -> void:
	AudioManager.sfx_play(AudioManager.SFX.FLASH)

func _process(delta: float) -> void:
	if not $Timer.is_stopped():
		var ratio: float = $Timer.time_left / maxf($Timer.wait_time, 0.001)
		$CanvasLayer/ScreenFlash.modulate = Color(1.0, 1.0, 1.0, ratio)
		


func _on_timer_timeout() -> void:
	$Timer.start()
	queue_free()
