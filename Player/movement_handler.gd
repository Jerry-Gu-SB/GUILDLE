extends CharacterBody2D

var recovery_frames_dict = {
	"sonic_boom": 30,
	"light_kick": 41,
	"medium_kick": 42,
	"heavy_kick": 43,
}

const SPEED = 150

var cur_frame_recovery = 0
var recovery_time = 0

func reset_vars():
	cur_frame_recovery = 0
	recovery_time = 0
	
func _enter_tree() -> void:
	EventBus.flash_kick.connect(process_flash_kick_event)
	EventBus.sonic_boom.connect(process_sonic_boom_event)

func get_input():
	var x_axis = Input.get_axis("ui_left", "ui_right")
	var y_axis = Input.get_axis("ui_up", "ui_down")
	
	if y_axis == 1:
		velocity = Vector2(0, 0)
	else:
		var input_vec = Vector2(x_axis, 0)
		velocity = input_vec * SPEED

func _physics_process(delta):
	if cur_frame_recovery > recovery_time:
		reset_vars()
	if recovery_time > 0:
		cur_frame_recovery += 1
	elif recovery_time == 0:
		get_input()
		move_and_collide(velocity * delta)


func process_sonic_boom_event(_button: Enums.BUTTON_TYPE, _perfect):
	recovery_time = recovery_frames_dict["sonic_boom"]

func process_flash_kick_event(button: Enums.BUTTON_TYPE, _perfect):
	match button:
		Enums.BUTTON_TYPE.LIGHT:
			recovery_time = recovery_frames_dict["light_kick"]
		Enums.BUTTON_TYPE.MEDIUM:
			recovery_time = recovery_frames_dict["medium_kick"]
		Enums.BUTTON_TYPE.HEAVY:
			recovery_time = recovery_frames_dict["heavy_kick"]
		_:
			push_error("ERROR: process_flash_kick_event got unexpected value in the button")
			
