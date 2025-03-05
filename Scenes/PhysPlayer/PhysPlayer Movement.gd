extends RigidBody3D

var forces = Vector3.ZERO

# THE PLAYER'S SPEED!!!
@export var SPEED = 10
@onready var holdSpeed = SPEED

#how fast the player slows down when not pressing any movement keys
@export var SLOWDOWN_COEFFICIENT = 5

@onready var can_move = true
@onready var isOnFloor = false

#true when holding LMB
@onready var isHolding = false

#references
@onready var camera = $Camera/TwistPivot/PitchPivot/Camera3D
@onready var mesh = $"Player Mesh"
@onready var grappleCone = $"Camera/Grapple Collision"
@onready var speedLabel = $SpeedLabel
@onready var fpsLabel = $FPSLabel
@onready var input_dir
@onready var camera_basis
@onready var forward
@onready var right
@onready var direction
@onready var slowdown





func _process(delta: float) -> void:
	if can_move == true:
		# Get the input direction every physics frame.
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		camera_basis = camera.global_transform.basis
		
		# Align the grapple cone with the camera's basis.
		grappleCone.global_transform.basis = camera_basis
		
		forward = (camera_basis.z - Vector3(0, camera_basis.z.y, 0)).normalized()
		right = (camera_basis.x - Vector3(0, camera_basis.x.y, 0)).normalized()
		
		direction = (input_dir.x * right + input_dir.y * forward).normalized()
				
		# Adjust the forces based on input.
		if direction != Vector3.ZERO:
			forces = direction * SPEED * delta * 500
			
			# Rotate the mesh to face the direction of movement.
			if forces.length() > 0:
				mesh.global_transform.basis = Basis(forward, Vector3(0, 1, 0), right)
		
		# Apply forces every physics frame.
		apply_central_force(forces)
		
		# Gradually reduce the forces to simulate friction.
		slowdown = SPEED * SLOWDOWN_COEFFICIENT * delta
		forces = forces.move_toward(Vector3.ZERO, slowdown * 10)
	
		# Clamp the linear velocity to prevent exceeding SPEED.
		if abs(linear_velocity.x) > SPEED or abs(linear_velocity.y) > SPEED or abs(linear_velocity.z) > SPEED:
			linear_velocity = linear_velocity.normalized() * SPEED
		elif direction == Vector3.ZERO:
			if abs(linear_velocity.x) < 0.0001 and abs(linear_velocity.y) < 0.0001 and abs(linear_velocity.z) < 0.0001:
				# Stop the linear velocity if it's nearly zero.
				linear_velocity = Vector3.ZERO
			
	# Update the speed and FPS labels.
	speedLabel.text = "Input Speed: " + str(forces.length()) + "   Velocity: " + str(linear_velocity)
	fpsLabel.text = "FPS: %s" % [Engine.get_frames_per_second()]

func update_isOnFloor():
	isOnFloor = $"Floor Checker".is_colliding()
	
func zip_to(vector_to_anchor, grapple_force, seconds, offset_y) -> void:
	can_move = false
	
	# Wait for a specified duration before proceeding.
	if seconds > 0:
		$Timer.start(seconds)
		await $Timer.timeout
	
	var offset = Vector3.UP
	offset.y -= offset_y

	# Calculate the desired velocity for grappling.
	var velocity = (vector_to_anchor + offset).normalized() * grapple_force
	linear_velocity = velocity
	can_move = true

func set_speed(newSpeed):
	# Set a new speed for the player.
	SPEED = newSpeed

func reset_speed():
	# Reset the speed to the original holdSpeed.
	SPEED = holdSpeed
