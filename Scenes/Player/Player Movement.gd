extends CharacterBody3D

@export var SPEED = 5.0
@export var JUMP_VELOCITY = 4.5

@onready var model = $MeshInstance3D
@onready var chargeManager = $"../Charge"
@export var accelerationTime = 0.5
@export var maxJumpBuffer = 0.5
@export var diveFreezeTime = -0.5
@export var dashForce = 3
@export var dashHeight = 1
@export var chargedJumpMultiplier = 2
@export var chargedDashForceMultiplier = 2
@export var chargedDashHeightMultiplier = 2
@export var chargeDashDuration = 1

var usingControllerInput = true

var input_dir
var direction
var camera_basis
var forward
var right
var bufferJump
var jumpTimer = 0
var diving = false    
var moveIsCharged = false
var secondsMoving = 0
var diveDirection
var secondsChargedDashing = 0



func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	handle_chargeUpdate()
	handle_jump(delta)
	handle_movement(delta)
	handle_dive()
	move_and_slide()



func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		if chargeManager.charging:
			velocity += get_gravity() * delta * 2
		else:
			velocity += get_gravity() * delta
	elif diving:
		diving = false
		model.rotation.z = 0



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



func handle_movement(delta: float) -> void:
	if not diving:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	
	direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	camera_basis = $"../Camera Guide/Camera/TwistPivot/PitchPivot/Camera3D".global_basis
	
	forward = (camera_basis.z - Vector3(0, camera_basis.z.y, 0)).normalized()
	right = (camera_basis.x - Vector3(0, camera_basis.x.y, 0)).normalized()

	direction = (input_dir.x * right + input_dir.y * forward).normalized()

	if direction:
		secondsMoving += delta
		var percentSpeed = clamp(secondsMoving/accelerationTime,0,1)
		velocity.x = direction.x * SPEED * percentSpeed
		velocity.z = direction.z * SPEED * percentSpeed
		
		#temporary since the current model of spinkle has a side be the front
		#commented code makes the model look forward.
		#model.look_at(model.global_transform.origin + direction, Vector3.UP)
		var rotated_direction = direction.rotated(Vector3.UP, deg_to_rad(90))
		model.look_at(model.global_transform.origin + rotated_direction, Vector3.UP)
	
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		if velocity.length() < 0.1:
			secondsMoving = 0



func handle_dive() -> void:

	if (not diving or moveIsCharged) and Input.is_action_just_pressed("dive"):
		diving = true
		
		if direction:
			diveDirection = direction
		else:
			diveDirection = $MeshInstance3D.global_basis.z.rotated(Vector3.UP,deg_to_rad(90))
		
		if not moveIsCharged:
			var height = Vector3.UP
			height.y *= dashHeight
			diveDirection = (diveDirection+height)
		diveDirection.normalized()
		velocity = diveDirection * dashForce
	
	if diving:
		if not moveIsCharged:
			velocity += Vector3(diveDirection.x*dashForce,0,diveDirection.z*dashForce)
		else:
			chargeManager.chargeHoldTime = 0
			velocity += Vector3(diveDirection.x*dashForce*2,-(get_gravity().y*get_process_delta_time()),diveDirection.z*dashForce*2)
			secondsChargedDashing += get_process_delta_time()
			if secondsChargedDashing > chargeDashDuration:
				diving = false
				secondsChargedDashing = 0
				chargeManager.resetCharge()
		model.rotation.z = -45
