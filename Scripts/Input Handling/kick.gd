extends Node

var game_over: bool = false

var x_input: float
var y_input: float
var kick_input: int
var up_start: bool
var down_released: bool
var button_type: Enums.BUTTON_TYPE


var charge_frame: int = 0
var buffer_frame: int = 0
var kick_frame: int = 0
var up_frame: int = 0

var in_buffer = false
var kicked = false
var up_input_pressed = false
var charged = false

const BUFFER_WINDOW: int = 12
const CHARGE_TIME: int = 45
const PERFECT_BUFFER: int = 3

@export var kick_label : Label

# order should be: check charge buffer, run commands, resolve commands, increment frame counter

# logic: charge, then after releasing charge you have must press forward and punch somewhere in an 10f window. 
# if the punch input and forward input must be within 3 frames of each other to get perfect

func _ready() -> void:
	EventBus.connect("sonic_boom", _process_sonic_boom_event)
	EventBus.game_over.connect(handle_game_over_event)

func _process_sonic_boom_event(_button_pressed, _perfect):
	reset_vars("boom")
	
func handle_game_over_event():
	game_over = true

func reset_vars(_reason: String):
	#print("VARS RESET: " + reason)
	charge_frame = 0
	buffer_frame = 0
	kick_frame = 0
	up_frame = 0
	charged = false
	in_buffer = false

func get_kick_strength():
	if Input.is_action_just_pressed("heavy_kick"):
		return Enums.BUTTON_TYPE.HEAVY
	elif Input.is_action_just_pressed("medium_kick"):
		return Enums.BUTTON_TYPE.MEDIUM
	elif Input.is_action_just_pressed("light_kick"):
		return Enums.BUTTON_TYPE.LIGHT
	else:
		push_error("ERROR: get_kick_strength")

func is_kick_just_pressed():
	if Input.is_action_just_pressed("light_kick"):
		return true
	elif Input.is_action_just_pressed("medium_kick"):
		return true
	elif Input.is_action_just_pressed("heavy_kick"):
		return true
	else:
		return false

func _physics_process(_delta: float) -> void:
	if game_over: return
	
	up_start = Input.is_action_just_pressed("ui_up")
	down_released = Input.is_action_just_released("ui_down")
	x_input = Input.get_axis("ui_left", "ui_right")
	y_input = Input.get_axis("ui_up", "ui_down")
	kick_input = is_kick_just_pressed()
	
	# ========= Charge frames ================
	if charge_frame >= CHARGE_TIME:
		charged = true
	
	if down_released and charged:
		in_buffer = true
		charged = false
		charge_frame = 0
	
	if down_released and not in_buffer:
		reset_vars("down released and not in buffer")
		
	# ========= Buffer Frames ===============
	if buffer_frame > BUFFER_WINDOW:
		reset_vars("buffer frame > buffer window")
	
	if in_buffer:
		if kick_input:
			#print("Kicked on buffer_frame: " + str(buffer_frame) + "/" + str(BUFFER_WINDOW))
			kicked = true
			kick_frame = buffer_frame
			button_type = get_kick_strength()
		
		if not up_input_pressed and y_input == -1:
			up_input_pressed = true
			up_frame = buffer_frame
		
		if kicked and kick_frame < up_frame:
			reset_vars("kick pressed before forward in buffer")
		
		if up_input_pressed and kicked:
			if kick_frame - up_frame < PERFECT_BUFFER:
				#print("FLASH_KICK_PERFECT - up_frame: " + str(up_frame) + " kick_frame: " + str(kick_frame) + " CHARGE: " + str(charge_frame) + " BUTTON TYPE: " + str(button_type))
				EventBus.emit_signal("flash_kick", button_type, true)
			else:
				#print("FLASH_KICK - up_frame: " + str(up_frame) + " kick_frame: " + str(kick_frame) + " CHARGE: " + str(charge_frame) + " BUTTON TYPE: " + str(button_type))
				EventBus.emit_signal("flash_kick", button_type, false)
			
			in_buffer = false
			kicked = false
			up_input_pressed = false
			up_frame = 0
			kick_frame = 0
			buffer_frame = 0
			
			
		
	if in_buffer:
		buffer_frame += 1
	if y_input > 0:
		charge_frame += 1
	
	kick_label.text = "\nCharge Frame: " + str(charge_frame) + " Buffer Frame: " + str(buffer_frame)
	kick_label.text += "\nCharged: " + str(charged) + " In Buffer: " + str(in_buffer)
	kick_label.text += "\nKick frame: " + str(kick_frame) + " Up frame: " + str(up_frame)
