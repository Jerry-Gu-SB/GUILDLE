extends Label

var x_input
var y_input
var cur_frame = 0
var cur_time = 0

var back_input
var forward_input
var up_input
var down_input

@export var label_node : Label

func _physics_process(_delta: float) -> void:
	x_input = Input.get_axis("ui_left", "ui_right")
	y_input = Input.get_axis("ui_up", "ui_down")
	label_node.text = "x_input: " + str(x_input) + " y_input: " + str(y_input) 
	
	
	if cur_frame > 60:
		cur_frame = 0
	cur_frame += 1
	
	label_node.text += "\nFrame: " + str(cur_frame) + "/60"
	label_node.text += "\nFPS: " + str(Engine.get_frames_per_second())

	back_input = Input.is_action_just_pressed("ui_left")
	forward_input = Input.is_action_just_pressed("ui_right")
	up_input = Input.is_action_just_pressed("ui_up")
	down_input = Input.is_action_just_pressed("ui_down")
	
	label_node.text += "\n Up: " + str(back_input) + " Down: " + str(down_input) + " Back: " + str(back_input) + " Forward: " + str(forward_input)
