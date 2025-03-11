extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@onready var model = $MeshInstance3D

const usingControllerInput = true

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var camera_basis = $"../Camera Guide/Camera/TwistPivot/PitchPivot/Camera3D".global_basis
	var forward = (camera_basis.z - Vector3(0, camera_basis.z.y, 0)).normalized()
	var right = (camera_basis.x - Vector3(0, camera_basis.x.y, 0)).normalized()
	direction = (input_dir.x * right + input_dir.y * forward).normalized()



	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		model.look_at(model.global_transform.origin + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
				
	move_and_slide()
