extends Node3D

@export var grapple_force = 20
@export var grappleDelay = 0.5
@onready var grappleManager = $"../Camera/Grapple Collision"
@onready var playerBody = $".."





func _input(_event: InputEvent) -> void:
	# Check if the left mouse button is pressed and the launch anchor type is 1.
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and grappleManager.get_launch_anchor_type() == 1:
		# Calculate the direction to the current launch anchor.
		var direction = (grappleManager.get_current_launch_anchor_position() - playerBody.global_transform.origin).normalized()
		# Play the stretch animation.
		$"../../stretch".play()
		# Execute the zip_to method to move the player body towards the anchor.
		await playerBody.zip_to(direction, grapple_force, grappleDelay, 0.75)
		# Stop the stretch animation and play the snap animation.
		$"../../stretch".stop()
		$"../../snap".play()
