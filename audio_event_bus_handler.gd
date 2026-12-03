extends Node

@export var perfect_audio : AudioStreamPlayer
@export var sonic_boom_audio : AudioStreamPlayer
@export var flash_kick_audio : AudioStreamPlayer
@export var somersault_audio : AudioStreamPlayer

func _enter_tree() -> void:
	EventBus.connect("sonic_boom_NORMAL", _process_sonic_boom_event)
	EventBus.connect("sonic_boom_PERFECT", _process_sonic_boom_PERFECT_event)
	EventBus.connect("flash_kick_NORMAL", _process_flash_kick_NORMAL_event)
	EventBus.connect("flash_kick_PERFECT", _process_flash_kick_PERFECT_event)
	
func _process_sonic_boom_event():
	sonic_boom_audio.play()
	
func _process_sonic_boom_PERFECT_event():
	perfect_audio.play()
	
func _process_flash_kick_NORMAL_event():
	somersault_audio.play()
	
func _process_flash_kick_PERFECT_event():
	flash_kick_audio.play()
