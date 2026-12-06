extends Node

@export var perfect_audio : AudioStreamPlayer
@export var sonic_boom_audio : AudioStreamPlayer
@export var flash_kick_audio : AudioStreamPlayer
@export var somersault_audio : AudioStreamPlayer

func _enter_tree() -> void:
	EventBus.connect("sonic_boom", _process_sonic_boom_event)
	EventBus.connect("flash_kick", _process_flash_kick_event)
	
func _process_sonic_boom_event(_button: Enums.BUTTON_TYPE, perfect: bool):
	if perfect:
		perfect_audio.play()
	else:
		sonic_boom_audio.play()
	
func _process_flash_kick_event(_button: Enums.BUTTON_TYPE, perfect: bool):
	if perfect:
		flash_kick_audio.play()
	else:
		somersault_audio.play()
	
