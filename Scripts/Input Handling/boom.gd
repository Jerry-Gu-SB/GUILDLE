extends Node

var game_over: bool = false

var x_input : float
var y_input : float
var punch_input : int
var forward_start : bool
var back_released : bool
var button_type : Enums.BUTTON_TYPE


var charge_frame: int = 0
var buffer_frame: int = 0
var punch_frame: int = 0
var forward_frame: int = 0

var in_buffer = false
var punched = false
var forward_input_pressed = false
var charged = false

const BUFFER_WINDOW: int = 10
const CHARGE_TIME: int = 45
const PERFECT_BUFFER: int = 3

@export var boom_label : Label

var left_right_flag = 0

# order should be: check charge buffer, run commands, resolve commands, increment frame counter

# logic: charge, then after releasing charge you have must press forward and punch somewhere in an 10f window. 
# if the punch input and forward input must be within 3 frames of each other to get perfect
func _ready() -> void:
	EventBus.connect("flash_kick", _process_flash_kick_event)
	EventBus.game_over.connect(handle_game_over_event)

func _process_flash_kick_event(_button_pressed, _perfect):
	reset_vars("flash kicked")
	
func handle_game_over_event():
	game_over = true

func reset_vars(_reason: String):
	#print("VARS RESET: " + reason)
	charge_frame = 0
	buffer_frame = 0
	punch_frame = 0
	forward_frame = 0
	charged = false
	in_buffer = false
	left_right_flag = 0

func get_punch_strength():
	if Input.is_action_just_pressed("heavy_punch"):
		return Enums.BUTTON_TYPE.HEAVY
	elif Input.is_action_just_pressed("medium_punch"):
		return Enums.BUTTON_TYPE.MEDIUM
	elif Input.is_action_just_pressed("light_punch"):
		return Enums.BUTTON_TYPE.LIGHT
	else:
		push_error("ERROR: get_punch_strength")

func is_punch_just_pressed():
	if Input.is_action_just_pressed("light_punch"):
		return true
	elif Input.is_action_just_pressed("medium_punch"):
		return true
	elif Input.is_action_just_pressed("heavy_punch"):
		return true
	else:
		return false

func _physics_process(_delta: float) -> void:
	if game_over: return
	
	if left_right_flag == 0:
		if Input.is_action_pressed("ui_left"):
			left_right_flag = -1
			#print("CHARGING LEFT: " + str(left_right_flag))
		elif Input.is_action_pressed("ui_right"):
			left_right_flag = 1
			#print("CHARGING RIGHT: " + str(left_right_flag))
	
	elif left_right_flag == -1:
		forward_start = Input.is_action_just_pressed("ui_right")
		back_released = Input.is_action_just_released("ui_left")
		x_input = Input.get_axis("ui_left", "ui_right")
		y_input = Input.get_axis("ui_up", "ui_down")
		punch_input = is_punch_just_pressed()
		
		# ========= Charge frames ================
		if charge_frame >= CHARGE_TIME:
			charged = true
		
		if back_released and charged:
			in_buffer = true
			charged = false
			charge_frame = 0
		
		if back_released and not in_buffer:
			reset_vars("back released and not in buffer")
			
		# ========= Buffer Frames ===============
		if buffer_frame > BUFFER_WINDOW:
			reset_vars("buffer frame > buffer window")
		
		if in_buffer:
			if punch_input:
				#print("Punched on buffer_frame: " + str(buffer_frame) + "/" + str(BUFFER_WINDOW))
				punched = true
				punch_frame = buffer_frame
				button_type = get_punch_strength()
			
			if not forward_input_pressed and x_input == 1 and y_input == 0:
				forward_input_pressed = true
				forward_frame = buffer_frame
			
			if punched and punch_frame < forward_frame:
				reset_vars("punch pressed before forward in buffer")
			
			if forward_input_pressed and punched:
				if punch_frame - forward_frame < PERFECT_BUFFER:
					#print("SONIC BOOM PERFECT - forward_frame: " + str(forward_frame) + " punch_frame: " + str(punch_frame) + " CHARGE: " + str(charge_frame) + " BUTTON TYPE: " + str(button_type))
					EventBus.emit_signal("sonic_boom", button_type, true)
				else:
					#print("SONIC BOOM - forward_frame: " + str(forward_frame) + " punch_frame: " + str(punch_frame) + " CHARGE: " + str(charge_frame) + " BUTTON TYPE: " + str(button_type))
					EventBus.emit_signal("sonic_boom", button_type, false)
				
				in_buffer = false
				punched = false
				forward_input_pressed = false
				forward_frame = 0
				punch_frame = 0
				buffer_frame = 0
				left_right_flag = 0

		if in_buffer:
			buffer_frame += 1
		if x_input < 0:
			charge_frame += 1
		
		boom_label.text = "\nCharge Frame: " + str(charge_frame) + " Buffer Frame: " + str(buffer_frame)
		boom_label.text += "\nCharged: " + str(charged) + " In Buffer: " + str(in_buffer)
		boom_label.text += "\nPunch frame: " + str(punch_frame) + " Forward frame: " + str(forward_frame)
	
	elif left_right_flag == 1:
		forward_start = Input.is_action_just_pressed("ui_left")
		back_released = Input.is_action_just_released("ui_right")
		x_input = Input.get_axis("ui_left", "ui_right")
		y_input = Input.get_axis("ui_up", "ui_down")
		punch_input = is_punch_just_pressed()
		
		# ========= Charge frames ================
		if charge_frame >= CHARGE_TIME:
			charged = true
		
		if back_released and charged:
			in_buffer = true
			charged = false
			charge_frame = 0
		
		if back_released and not in_buffer:
			reset_vars("back released and not in buffer")
			
		# ========= Buffer Frames ===============
		if buffer_frame > BUFFER_WINDOW:
			reset_vars("buffer frame > buffer window")
		
		if in_buffer:
			if punch_input:
				#print("Punched on buffer_frame: " + str(buffer_frame) + "/" + str(BUFFER_WINDOW))
				punched = true
				punch_frame = buffer_frame
				button_type = get_punch_strength()
			
			if not forward_input_pressed and x_input == -1 and y_input == 0:
				forward_input_pressed = true
				forward_frame = buffer_frame
			
			if punched and punch_frame < forward_frame:
				reset_vars("punch pressed before forward in buffer")
			
			if forward_input_pressed and punched:
				if punch_frame - forward_frame < PERFECT_BUFFER:
					#print("SONIC BOOM PERFECT - forward_frame: " + str(forward_frame) + " punch_frame: " + str(punch_frame) + " CHARGE: " + str(charge_frame), " BUTTON TYPE: " + str(button_type))
					EventBus.emit_signal("sonic_boom", button_type, true)
				else:
					#print("SONIC BOOM - forward_frame: " + str(forward_frame) + " punch_frame: " + str(punch_frame) + " CHARGE: " + str(charge_frame) + " BUTTON TYPE: " + str(button_type))
					EventBus.emit_signal("sonic_boom", button_type, false)

				in_buffer = false
				punched = false
				forward_input_pressed = false
				forward_frame = 0
				punch_frame = 0
				buffer_frame = 0
				left_right_flag = 0

		if in_buffer:
			buffer_frame += 1
		if x_input > 0:
			charge_frame += 1
		
		boom_label.text = "\nCharge Frame: " + str(charge_frame) + " Buffer Frame: " + str(buffer_frame)
		boom_label.text += "\nCharged: " + str(charged) + " In Buffer: " + str(in_buffer)
		boom_label.text += "\nPunch frame: " + str(punch_frame) + " Forward frame: " + str(forward_frame)
	else:
		push_error("ERROR: left_right was a value other than -1, 0, 1: left_right_flag: " + str(left_right_flag))
