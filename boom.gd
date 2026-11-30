extends Node

var x_input
var y_input
var punch_input
var forward_start

var charge_frame = 0
var buffer_frame = 0
var punch_frame = 0
var forward_frame = 0

const BUFFER_WINDOW: int = 10
const CHARGE_TIME: int = 45
const PERFECT_BUFFER: int = 3

@export var boom_label : Label

# order should be: check charge buffer, run commands, resolve commands, increment frame counter

# logic: charge, then after releasing charge you have must press forward and punch somewhere in an 10f window. 
# if the punch input and forward input must be within 3 frames of each other to get perfect

func _physics_process(delta: float) -> void:
	forward_start = Input.is_action_just_pressed("ui_right")
	x_input = Input.get_axis("ui_left", "ui_right")
	y_input = Input.get_axis("ui_up", "ui_down")
	punch_input = Input.is_action_just_pressed("punch")
	
	if x_input == 1 && y_input == 0 && forward_start:
		forward_frame = buffer_frame
	
	if punch_input:
		punch_frame = buffer_frame

	# Buffer window
	if buffer_frame <= BUFFER_WINDOW:
		if (forward_frame > 0 and punch_frame > 0):
			if abs(forward_frame - punch_frame) <= PERFECT_BUFFER:
				print("PERFECT - forward_frame: " + str(forward_frame) + " punch_frame: " + str(punch_frame))
				EventBus.emit_signal("sonic_boom_PERFECT")
			else:
				print("SONIC BOOM - forward_frame: " + str(forward_frame) + " punch_frame: " + str(punch_frame))
				EventBus.emit_signal("sonic_boom_NORMAL")
			charge_frame = 0
			buffer_frame = 0
			punch_frame = 0
			forward_frame = 0
	
		# lost charge
		# 1. Let go of back, and buffer frame expires
		# 2. in buffer time, press punch before forward
		# 3. in buffer time, forward pressed, but punch pressed outside buffer window
		# 4. press forward you've hit 45 frames charge
	if buffer_frame > BUFFER_WINDOW or (x_input >= 0 and 1 < charge_frame and charge_frame < CHARGE_TIME) or (punch_frame > 0 and forward_frame == 0 and buffer_frame > 0):
		print("LOST CHARGE - " + "forward_frame: " + str(forward_frame) + " punch_frame: " + str(punch_frame))
		charge_frame = 0
		buffer_frame = 0
		punch_frame = 0
		forward_frame = 0
		
	if x_input < 0:
		charge_frame += 1
	if x_input >= 0 && charge_frame > CHARGE_TIME:
		buffer_frame += 1
		
	boom_label.text = "\nCharge Frame: " + str(charge_frame) + " Buffer Frame: " + str(buffer_frame)
