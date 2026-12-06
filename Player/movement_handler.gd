extends CharacterBody2D

const SPEED = 300
var cur_frame_recovery = 0

func get_input():
	var x_axis = Input.get_axis("ui_left", "ui_right")
	var y_axis = Input.get_axis("ui_up", "ui_down")
	
	if y_axis == 1:
		velocity = Vector2(0, 0)
	else:
		var input_vec = Vector2(x_axis, 0)
		velocity = input_vec * SPEED

func _physics_process(delta):
	get_input()
	move_and_collide(velocity * delta)
