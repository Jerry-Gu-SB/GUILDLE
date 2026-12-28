extends Node

@onready var bubbles_tilemaplayer_node: TileMapLayer = %Bubbles

func _enter_tree() -> void:
	EventBus.game_over.connect(handle_game_over_event)
	
func handle_game_over_event():
	var current_score = bubbles_tilemaplayer_node.current_score
	if current_score > GlobalVariables.high_score:
		GlobalVariables.high_score = current_score
