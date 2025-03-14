extends CharacterBody3D

@export var SPEED = 5.0
@export var JUMP_VELOCITY = 4.5

@onready var model = $MeshInstance3D
@onready var chargeManager = $"../Charge"
@export var maxJumpBuffer = 0.5
@export var diveFreezeTime = -0.5
@export var dashForce = 40
@export var dashHeight = 3
@export var chargedJumpMultiplier = 2
@export var chargedDashForceMultiplier = 2
@export var chargedDashHeightMultiplier = 2

var usingControllerInput = false

var input_dir
var direction
var camera_basis
var forward
var right
var bufferJump
var jumpTimer = 0
var diving = false    
var hasDived = false
var moveIsCharged = false



func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	handle_chargeUpdate()
	handle_jump(delta)
	handle_movement()
	handle_dive()
	move_and_slide()



func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif hasDived:
		hasDived = false
	
	if diving and (velocity.y < (diveFreezeTime) or is_on_floor()):
		diving = false



func handle_diveReset():
	var playerIsOnFloor = hasDived and is_on_floor()
	var playerIsStoppedInAir = (diving and (velocity.y < (diveFreezeTime) or is_on_floor()))
	if playerIsOnFloor or playerIsStoppedInAir:
		hasDived = false



func handle_chargeUpdate():
	if chargeManager.charged and Input.is_action_just_pressed("charge"):
		moveIsCharged = true
	elif not chargeManager.charged:
		moveIsCharged = false



func handle_jump(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		if moveIsCharged: 
			velocity.y = JUMP_VELOCITY * chargedJumpMultiplier
			moveIsCharged = false
			chargeManager.resetCharge()
		elif is_on_floor():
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
			if jumpTimer >= maxJumpBuffer:
				bufferJump = false
				jumpTimer = 0



func handle_movement() -> void:
	input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	camera_basis = $"../Camera Guide/Camera/TwistPivot/PitchPivot/Camera3D".global_basis
	forward = (camera_basis.z - Vector3(0, camera_basis.z.y, 0)).normalized()
	right = (camera_basis.x - Vector3(0, camera_basis.x.y, 0)).normalized()
	direction = (input_dir.x * right + input_dir.y * forward).normalized()
	
	if direction and not diving:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		model.look_at(model.global_transform.origin + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)



func handle_dive() -> void:
	if (not hasDived or moveIsCharged) and Input.is_action_just_pressed("dive"):
		diving = true
		hasDived = true
		var dive_direction
		if direction:
			dive_direction = (direction + Vector3(0, 1, 0)).normalized()
		else:
			var facing = $MeshInstance3D.global_basis.z
			dive_direction = (-facing.normalized())
		if moveIsCharged:
			velocity = dive_direction * Vector3(dashForce*chargedDashForceMultiplier, dashHeight*chargedDashHeightMultiplier, dashForce*chargedDashForceMultiplier)
			moveIsCharged = false
			chargeManager.resetCharge()
		else:
			velocity = dive_direction * Vector3(dashForce, dashHeight, dashForce)
