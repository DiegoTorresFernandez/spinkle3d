extends Node3D

@export var grapple_force = 20
@export var grappleDelay = 0.5
@onready var grappleManager = $"../Camera/Grapple Collision"
@onready var playerBody = $".."

func _input(_event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and grappleManager.get_launch_anchor_type() == 1:
		print(123)
		var direction = (grappleManager.get_current_launch_anchor_position() - playerBody.global_transform.origin).normalized()
		$"../../stretch".play()
		await playerBody.zip_to(direction, grapple_force, grappleDelay, 0.75)
		$"../../stretch".stop()
		$"../../snap".play()
