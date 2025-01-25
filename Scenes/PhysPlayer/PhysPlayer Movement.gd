extends RigidBody3D

@onready var camera = $Camera/TwistPivot/PitchPivot/Camera3D
@onready var devLabel = $RichTextLabel
@export var SPEED = 1
@export var SLOWDOWN_COEFFICIENT = 2
var forces = Vector3.ZERO

func _physics_process(delta):
	# Get the input direction every physics frame
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	
	# Get the camera's orientation
	var camera_basis = camera.global_transform.basis

	# Project the camera basis to ignore the vertical (y) orientation of the camera
	var forward = (camera_basis.z - Vector3(0, camera_basis.z.y, 0)).normalized()
	var right = (camera_basis.x - Vector3(0, camera_basis.x.y, 0)).normalized()
	
	var direction = (right * input_dir.x + forward * input_dir.y).normalized()

	# Adjust the forces based on input
	if direction != Vector3.ZERO:
		
		forces = direction * SPEED
	else:
		# Gradually reduce the forces to simulate friction
		forces = forces.move_toward(Vector3.ZERO, SPEED * SLOWDOWN_COEFFICIENT * delta)
	
	# Apply forces every physics frame
	apply_central_force(forces)
	devLabel.text = str(forces)
