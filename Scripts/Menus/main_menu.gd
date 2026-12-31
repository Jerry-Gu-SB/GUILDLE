extends BoxContainer

@onready var high_score_text: RichTextLabel = $"High Score"

var game: PackedScene = load("res://root.tscn")

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_packed(game)
	
func _process(_delta: float) -> void:
	high_score_text.text = "High Score: " + str(GlobalVariables.high_score)
