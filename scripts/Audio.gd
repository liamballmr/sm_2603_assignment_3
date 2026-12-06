extends Node

enum BGM {
	NONE,
	START,
	GAME,
	END,
}

enum SFX {
	RUN,
	JUMP,
	FLASH,
	WARNING,
	HIT,
}

@export var bgm_library: Dictionary[BGM, AudioStream] = {}
@export var sfx_library: Dictionary[SFX, AudioStream] = {}

var _bgm_player: AudioStreamPlayer
var _active_sfx: Dictionary[SFX, AudioStreamPlayer] = {}


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = &"BGM"
	add_child(_bgm_player)


func bgm_play(bgm_id: BGM) -> void:
	if bgm_id == BGM.NONE:
		bgm_stop()
		return
		
	var target_stream: AudioStream = bgm_library.get(bgm_id)
	if target_stream == null:
		push_warning("AudioManager: bgm_library Missing AudioStream -> ", BGM.keys()[bgm_id])
		bgm_stop()
		return
		
	if _bgm_player.stream == target_stream and _bgm_player.playing:
		return
		
	_bgm_player.stream = target_stream
	_bgm_player.play()


func bgm_stop() -> void:
	if _bgm_player.playing:
		_bgm_player.stop()
	_bgm_player.stream = null


func sfx_play(sfx_id: SFX) -> void:
	var target_stream: AudioStream = sfx_library.get(sfx_id)
	if target_stream == null:
		push_warning("AudioManager: sfx_library Missing AudioStream -> ", SFX.keys()[sfx_id])
		return

	if _active_sfx.has(sfx_id) and is_instance_valid(_active_sfx[sfx_id]):
		return
	
	var sfx_player := AudioStreamPlayer.new()
	sfx_player.bus = &"SFX"
	add_child(sfx_player)
	sfx_player.stream = target_stream
	
	_active_sfx[sfx_id] = sfx_player
	sfx_player.finished.connect(func():
		if _active_sfx.get(sfx_id) == sfx_player:
			_active_sfx.erase(sfx_id)
		if is_instance_valid(sfx_player):
			sfx_player.queue_free()
	)
	
	sfx_player.play()


func sfx_stop(sfx_id: SFX) -> void:
	if not _active_sfx.has(sfx_id):
		return
		
	var sfx_player: AudioStreamPlayer = _active_sfx[sfx_id]
	_active_sfx.erase(sfx_id)
	
	if is_instance_valid(sfx_player):
		sfx_player.stop()
		sfx_player.queue_free()


func sfx_stop_all() -> void:
	for sfx_id in _active_sfx.keys():
		sfx_stop(sfx_id)
