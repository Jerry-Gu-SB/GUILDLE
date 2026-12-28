extends Control

var main_menu_scene: PackedScene = load("res://Main Menu.tscn")

func _ready() -> void:
	EventBus.game_over.connect(handle_game_over_event)

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_packed(main_menu_scene)

func handle_game_over_event():
	self.show()


func _on_retry_pressed() -> void:
	get_tree().reload_current_scene()
