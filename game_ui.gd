extends Control

@onready var bubbles_tilemaplayer_node: TileMapLayer = %Bubbles
@onready var current_score_text: RichTextLabel = $"Current Score"
@onready var level_text: RichTextLabel = $Level

const SCORE_LENGTH: int = 10

func _process(_delta: float) -> void:
	var bubbles_tilemaplayer_score = str(bubbles_tilemaplayer_node.current_score)
	var score_text: String = ""
	
	for i in range(SCORE_LENGTH - len(bubbles_tilemaplayer_score)):
		if len(bubbles_tilemaplayer_score) > SCORE_LENGTH: break
		score_text += "0"
	score_text += bubbles_tilemaplayer_score
	current_score_text.text = "Current Score: " + score_text
	
	level_text.text = "Level: " + str(bubbles_tilemaplayer_node.LEVEL_NUMBER)	
