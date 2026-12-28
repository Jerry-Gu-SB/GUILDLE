extends Area2D

func _ready():
	self.monitoring  = true
	self.body_entered.connect(handle_body_entered_event)

func handle_body_entered_event(body: Node2D):
	if body.name == "Bubbles":
		EventBus.game_over.emit() 
