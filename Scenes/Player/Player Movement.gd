extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@onready var model = $MeshInstance3D
@export var maxJumpBuffer = 0.5

const usingControllerInput = true

var input_dir
var direction
var camera_basis
var forward
var right
var bufferJump
var jumpTimer = 0

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump"):
		print("JUMP PRESSED!!!!!!!!!!!!")
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		else:
			bufferJump = true
	
	if bufferJump:
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			bufferJump = false
			jumpTimer = 0
		else:
			jumpTimer += delta
			if(jumpTimer>=maxJumpBuffer):
				bufferJump = false
				jumpTimer = 0
		

	# Get the input direction and handle the movement/deceleration.
	input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	camera_basis = $"../Camera Guide/Camera/TwistPivot/PitchPivot/Camera3D".global_basis
	forward = (camera_basis.z - Vector3(0, camera_basis.z.y, 0)).normalized()
	right = (camera_basis.x - Vector3(0, camera_basis.x.y, 0)).normalized()
	direction = (input_dir.x * right + input_dir.y * forward).normalized()



	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		model.look_at(model.global_transform.origin + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
				
	move_and_slide()
