extends RigidBody3D
	
func _physics_process(delta: float) -> void:
	
	if Input.is_action_pressed("WASD"):
		print($CharacterBody3D.global_position)
