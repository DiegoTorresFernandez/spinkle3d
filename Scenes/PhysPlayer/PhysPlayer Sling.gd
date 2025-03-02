extends Node3D

@onready var grappleManager = $"../Camera/Grapple Collision"
@onready var playerBody = $".."
@onready var startingPosition = null
@onready var earnedLaunch = false
@onready var stretchSound = $"../../stretch"
@onready var snapSound = $"../../snap"
@onready var anchorPosition = null
@export var grapple_force = 20
@export var buildupNeeded = 2
@export var minSlowDownWhenPulling = 0
@export var maxSlowDownWhenPulling = 5


func _input(event: InputEvent) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and grappleManager.get_launch_anchor_type() == 2:
		if startingPosition == null:
			stretchSound.play()
			startingPosition = playerBody.global_transform.origin
			playerBody.isHolding = true
			
		var playerPosition = playerBody.global_transform.origin
		if anchorPosition == null:
			anchorPosition = grappleManager.get_current_launch_anchor_position()
		
		var oldDistanceFromAnchor = startingPosition.distance_to(anchorPosition)
		var newDistanceFromAnchor = playerPosition.distance_to(anchorPosition)
		var distanceMoved = newDistanceFromAnchor - oldDistanceFromAnchor
			
		playerBody.set_speed(50 - clamp(4*(distanceMoved), 0, 5)) # player should get slower as they move farther away
		
		if distanceMoved > buildupNeeded:
			playerBody.can_move = false
			earnedLaunch = true
	else:
		# reset, the player has let go
		stretchSound.stop()
		if earnedLaunch:
			snapSound.play()
			var direction = (anchorPosition - playerBody.global_transform.origin).normalized()
			playerBody.zip_to(direction, grapple_force, 0, 0.75)
			earnedLaunch = false
		playerBody.isHolding = false
		playerBody.can_move = true
		playerBody.set_speed(75)
		startingPosition = null
		anchorPosition = null
