extends Control

@onready var sprite_LK: Sprite2D = $Kicks/LK
@onready var sprite_MK: Sprite2D = $Kicks/MK
@onready var sprite_HK: Sprite2D = $Kicks/HK

@onready var sprite_LP: Sprite2D = $Punches/LP
@onready var sprite_MP: Sprite2D = $Punches/MP
@onready var sprite_HP: Sprite2D = $Punches/HP

@onready var sprite_up_arrow: Sprite2D = $Direction/Arrow_Up
@onready var sprite_right_arrow: Sprite2D = $Direction/Arrow_Right
@onready var sprite_down_arrow: Sprite2D = $Direction/Arrow_Down
@onready var sprite_left_arrow: Sprite2D = $Direction/Arrow_Left

func _physics_process(delta: float) -> void:
	light_up_buttons()
	light_up_arrows()
	
func light_up_buttons() -> void:
	sprite_LK.self_modulate.v = .5
	sprite_MK.self_modulate.v = .5
	sprite_HK.self_modulate.v = .5
	
	sprite_LP.self_modulate.v = .5
	sprite_MP.self_modulate.v = .5
	sprite_HP.self_modulate.v = .5
	
	if Input.is_action_pressed("light_kick"):
		sprite_LK.self_modulate.v = 1
	if Input.is_action_pressed("medium_kick"):
		sprite_MK.self_modulate.v = 1
	if Input.is_action_pressed("heavy_kick"):
		sprite_HK.self_modulate.v = 1
		
	if Input.is_action_pressed("light_punch"):
		sprite_LP.self_modulate.v = 1
	if Input.is_action_pressed("medium_punch"):
		sprite_MP.self_modulate.v = 1
	if Input.is_action_pressed("heavy_punch"):
		sprite_HP.self_modulate.v = 1

func light_up_arrows() -> void:
	sprite_up_arrow.self_modulate.v = .5
	sprite_right_arrow.self_modulate.v = .5
	sprite_down_arrow.self_modulate.v = .5
	sprite_left_arrow.self_modulate.v = .5
	
	if Input.is_action_pressed("ui_up"):
		sprite_up_arrow.self_modulate.v = 1
	
	if Input.is_action_pressed("ui_right"):
		sprite_right_arrow.self_modulate.v = 1
		
	if Input.is_action_pressed("ui_down"):
		sprite_down_arrow.self_modulate.v = 1
		
	if Input.is_action_pressed("ui_left"):
		sprite_left_arrow.self_modulate.v = 1
