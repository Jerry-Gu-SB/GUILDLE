extends Node2D

@export var player_bubble_scene = preload("res://Player/bubble.tscn")
@onready var root_node : CharacterBody2D = $".."

const ANGLE_LIMIT = (PI / 2) - .2
const ROTATION_SPEED = 1.75

var cur_frame_recovery = 0
var recovery_time = 0

func reset_vars():
	cur_frame_recovery = 0
	recovery_time = 0
	
func _enter_tree() -> void:
	EventBus.sonic_boom.connect(handle_sonic_boom_event)
	EventBus.flash_kick.connect(handle_flash_kick_event)
	
func handle_sonic_boom_event(button_type: Enums.BUTTON_TYPE, is_perfect: bool):
	var new_bubble = PlayerBubble.new_bubble(Enums.BUTTON_P_OR_K.PUNCH, button_type, is_perfect, global_rotation - (PI / 2), global_position)
	root_node.add_sibling(new_bubble, true)
	
	rotation = 0
	
	recovery_time = FrameData.recovery_frames_dict["sonic_boom"]
	
func handle_flash_kick_event(button_type: Enums.BUTTON_TYPE, is_perfect: bool):
	var new_bubble = PlayerBubble.new_bubble(Enums.BUTTON_P_OR_K.KICK, button_type, is_perfect, global_rotation - (PI / 2), global_position)
	root_node.add_sibling(new_bubble, true)
	
	rotation = 0
	
	match button_type:
		Enums.BUTTON_TYPE.LIGHT:
			recovery_time = FrameData.recovery_frames_dict["light_kick"]
		Enums.BUTTON_TYPE.MEDIUM:
			recovery_time = FrameData.recovery_frames_dict["medium_kick"]
		Enums.BUTTON_TYPE.HEAVY:
			recovery_time = FrameData.recovery_frames_dict["heavy_kick"]
		_:
			push_error("ERROR: process_flash_kick_event got unexpected value in the button")
	
func _physics_process(delta: float) -> void:
	if cur_frame_recovery > recovery_time:
		reset_vars()
	if recovery_time > 0:
		cur_frame_recovery += 1
	elif recovery_time == 0:
		var x_input = Input.get_axis("ui_left", "ui_right")
		var y_input = Input.get_axis("ui_up", "ui_down")
		if y_input != 1:
			var next_frame_rotation = ROTATION_SPEED * delta * -x_input
			if abs(rotation + next_frame_rotation) < ANGLE_LIMIT:
				rotation += next_frame_rotation
