extends Node3D

#references
@onready var grappleManager = $"../Camera/Grapple Collision"
@onready var playerBody = $".."
@onready var stretchSound = $"../../stretch"
@onready var snapSound = $"../../snap"

#The position the player was at when the first attached to the node
@onready var startingPosition = null

#whether or not the player has earned a launch
@onready var earnedLaunch = false

#the position of the anchor the player is attached to
@onready var anchorPosition = null

#the player's current distance from the anchor
@onready var newDistanceFromAnchor = 0.0

#percentSlowDownWhenPulling as a percent
@onready var percentMoveSpeed = 0.01 * percentSlowDownWhenPulling

#Self-explanatory
@export var grapple_force = 20

#how far the player has to move back before launching
@export var buildupNeeded = 2

#The % the player should slow down when pulling. 100% is the slowest!
@export var percentSlowDownWhenPulling = 50

#Self-explanatory
@export var minSlowDownWhenPulling = 0
@export var maxSlowDownWhenPulling = 5





func _input(event: InputEvent) -> void:
	# Check if the left mouse button is pressed and the launch anchor type is 2.
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and grappleManager.get_launch_anchor_type() == 2:
		# Initialize the starting position and play the stretch sound.
		if startingPosition == null:
			stretchSound.play()
			startingPosition = playerBody.global_transform.origin
			playerBody.isHolding = true
			
		# Get the player's current position.
		var playerPosition = playerBody.global_transform.origin
		# Initialize the anchor position if not already set.
		if anchorPosition == null:
			anchorPosition = grappleManager.get_current_launch_anchor_position()
		
		# Calculate the distance moved from the anchor.
		var oldDistanceFromAnchor = startingPosition.distance_to(anchorPosition)
		newDistanceFromAnchor = playerPosition.distance_to(anchorPosition)
		var distanceMoved = newDistanceFromAnchor - oldDistanceFromAnchor
		
		# Adjust the player's speed based on the distance moved.
		playerBody.set_speed(playerBody.holdSpeed - clamp(percentMoveSpeed * abs(distanceMoved), minSlowDownWhenPulling, maxSlowDownWhenPulling))
		
		# Check if the player has moved beyond the required buildup distance.
		if distanceMoved > buildupNeeded:
			playerBody.can_move = false
			earnedLaunch = true
	else:
		# Reset when the player releases the mouse button.
		stretchSound.stop()
		if earnedLaunch:
			snapSound.play()
			var direction = (anchorPosition - playerBody.global_transform.origin).normalized()
			playerBody.zip_to(direction, grapple_force * abs(newDistanceFromAnchor), 0, 0.75)
			earnedLaunch = false
		playerBody.isHolding = false
		playerBody.can_move = true
		playerBody.reset_speed()
		startingPosition = null
		anchorPosition = null
