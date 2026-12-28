extends Control

@onready var sprite_LK: Sprite2D = $Kicks/LK
@onready var sprite_MK: Sprite2D = $Kicks/MK
@onready var sprite_HK: Sprite2D = $Kicks/HK

@onready var sprite_LP: Sprite2D = $Kicks/LP
@onready var sprite_MP: Sprite2D = $Kicks/MP
@onready var sprite_HP: Sprite2D = $Kicks/HP


func _physics_process(delta: float) -> void:
	sprite_LK.self_modulate.v = .5
	sprite_MK.self_modulate.v = .5
	if Input.is_action_pressed("light_kick"):
		sprite_LK.self_modulate.v = 1
	
