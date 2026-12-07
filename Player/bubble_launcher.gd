extends Node2D

@export var player_bubble_scene = preload("res://Player/bubble.tscn")

func _enter_tree() -> void:
	EventBus.sonic_boom.connect(handle_sonic_boom_event)
	EventBus.flash_kick.connect(handle_flash_kick_event)
	
func handle_sonic_boom_event(button_type: Enums.BUTTON_TYPE, is_perfect: bool):
	var new_bubble = PlayerBubble.new_bubble(Enums.BUTTON_P_OR_K.PUNCH, button_type, is_perfect, global_rotation)
	add_sibling(new_bubble, true)
	
func handle_flash_kick_event(button_type: Enums.BUTTON_TYPE, is_perfect: bool):
	var new_bubble = PlayerBubble.new_bubble(Enums.BUTTON_P_OR_K.KICK, button_type, is_perfect, global_rotation)
	add_sibling(new_bubble, true)
	
func _physics_process(delta: float) -> void:
	global_rotation += 1 * delta
