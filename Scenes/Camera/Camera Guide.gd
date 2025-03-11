extends RigidBody3D

@export var cameraSpeed = 5
@onready var camera = $Camera/TwistPivot/PitchPivot/Camera3D

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var playerPosition = $"../CharacterBody3D".global_position
	var guidePosition = self.global_position
	var distanceToPlayer = guidePosition.distance_to(playerPosition)
	
	if(distanceToPlayer >= 1):
		var vectorToPlayer = playerPosition - guidePosition
		var force = vectorToPlayer * distanceToPlayer * delta * cameraSpeed
		linear_velocity = Vector3.ZERO
		apply_central_force(force * 500)
	
	#Genuinely have no clue if this works! this effectively stops the camera when it gets to the player
	#However, it does it by setting velocity to the player's vel times 0.8
	#Since the camera reaches the player when stationary, player's vel is 0 and the camera halts.
	#if this EVER starts bugging, just make this zero!
	elif $Area3D.body_entered:
		for collider in $Area3D.get_overlapping_bodies():
			if(collider.name == "CharacterBody3D"):
				linear_velocity = $"../CharacterBody3D".velocity * 0.8
	
	camera.look_at((playerPosition+guidePosition)/2)
