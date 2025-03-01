extends RigidBody3D

var forces = Vector3.ZERO
@export var SPEED = 75
@export var SLOWDOWN_COEFFICIENT = 5
@onready var can_move = true
@onready var camera = $Camera/TwistPivot/PitchPivot/Camera3D
@onready var mesh = $"Player Mesh"
@onready var grappleCone = $"Camera/Grapple Collision"
@onready var devLabel = $RichTextLabel

func _process(delta: float) -> void:
	if can_move == true:
		# Get the input direction every physics frame
		var input_dir = Input.get_vector("move_left","move_right","move_forward","move_back")
		var camera_basis = camera.global_transform.basis
		
		grappleCone.global_transform.basis = camera_basis
		
		var forward = (camera_basis.z - Vector3(0, camera_basis.z.y, 0)).normalized()
		var right = (camera_basis.x - Vector3(0, camera_basis.x.y, 0)).normalized()
		
		var direction = (input_dir.x * right + input_dir.y * forward).normalized()
		
		# Adjust the forces based on input
		if direction != Vector3.ZERO:
			forces = direction * SPEED
			
			if(forces.length() > 0):
				mesh.global_transform.basis = Basis(forward, Vector3(0, 1, 0), right)
			
		else:
			# Gradually reduce the forces to simulate friction
			forces = forces.move_toward(Vector3.ZERO, SPEED * SLOWDOWN_COEFFICIENT * delta)
		
		# Apply forces every physics frame
		apply_central_force(forces)
	devLabel.text = str(forces.length())





func zip_to(vector_to_anchor, grapple_force, seconds, offset_y) -> void:
	can_move = false
	
	if seconds > 0:
		$Timer.start(seconds)
		await $Timer.timeout
	
	var offset = Vector3.UP
	offset.y -= offset_y

	# Calculate the desired velocity
	var velocity = (vector_to_anchor + offset).normalized() * grapple_force
	linear_velocity = velocity
	can_move = true





func set_speed(speed):
	SPEED = speed
