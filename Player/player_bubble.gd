class_name PlayerBubble
extends RigidBody2D

const scene = preload("res://Player/bubble.tscn")

@export var sprite_LK : Sprite2D
@export var sprite_MK : Sprite2D
@export var sprite_HK : Sprite2D

@export var sprite_LP : Sprite2D
@export var sprite_MP : Sprite2D
@export var sprite_HP : Sprite2D

var button_K_or_P : Enums.BUTTON_P_OR_K
var button_strength: Enums.BUTTON_TYPE
var perfect : bool
var angle: float
var velocity_scaler: float

var velocity_dict = { "normal" = 250, "perfect" = 500}

static func new_bubble(button_K_or_P_, button_strength_, perfect_, angle_, global_position_):
	var bubble_instance: PlayerBubble = scene.instantiate()
	bubble_instance.button_K_or_P = button_K_or_P_
	bubble_instance.button_strength = button_strength_
	bubble_instance.perfect = perfect_
	bubble_instance.angle = angle_
	bubble_instance.position = global_position_
	
	return bubble_instance

func _enter_tree() -> void:
	if button_K_or_P == Enums.BUTTON_P_OR_K.PUNCH:
		if button_strength == Enums.BUTTON_TYPE.LIGHT:
			sprite_LP.show()
		if button_strength == Enums.BUTTON_TYPE.MEDIUM:
			sprite_MP.show()
		if button_strength == Enums.BUTTON_TYPE.HEAVY:
			sprite_HP.show()

	if button_K_or_P == Enums.BUTTON_P_OR_K.KICK:
		if button_strength == Enums.BUTTON_TYPE.LIGHT:
			sprite_LK.show()
		if button_strength == Enums.BUTTON_TYPE.MEDIUM:
			sprite_MK.show()
		if button_strength == Enums.BUTTON_TYPE.HEAVY:
			sprite_HK.show()

	if perfect:
		velocity_scaler = velocity_dict["perfect"]
	else:
		velocity_scaler = velocity_dict["normal"]
	
	linear_velocity = Vector2.from_angle(angle) * velocity_scaler


func _on_body_entered(body: Node) -> void:
	if body.name == "Bubbles":
		EventBus.bubble_hit.emit(global_position, button_K_or_P, button_strength)
		self.queue_free()
	
