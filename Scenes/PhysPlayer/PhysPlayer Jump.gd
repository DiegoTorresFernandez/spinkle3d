extends Node3D

@onready var playerBody = $".."
@export var jumpForce = 30

func _input(event: InputEvent) -> void:
	if(event.is_action_pressed("jump")):
		playerBody.update_isOnFloor()
		if playerBody.isOnFloor:
			playerBody.apply_central_impulse(Vector3.UP * jumpForce)
