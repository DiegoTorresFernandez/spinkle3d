extends CharacterBody3D

#References
@onready var model = $MeshInstance3D
@onready var chargeManager = $"../Charge"

#PLAYER MOVEMENT
@export var playerSpeed = 6.0
@export var stoppingPower = 2.0 #how fast the player can stop
@export var jumpForce = 5.5
@export var accelerationTime = 0.5 #time (in seconds) to reach full speed
@export var fallAcceleration = 1 #how fast the player accelerates while falling
@export var chargeGravityMultiplier = 3 #gravity is multiplied by this when charging

#JUMP
@export var maxJumpBuffer = 0.3
@export var chargedJumpMultiplier = 2.5

#DASH
@export var dashForce = 3
@export var dashHeight = 1.5
@export var chargedDashForceMultiplier = 15
@export var chargedDashDuration = 0.30

var usingControllerInput = false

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
var newFallingSpeed
var timeFalling = 0



func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	handle_chargeUpdate()
	handle_jump(delta)
	handle_movement(delta)
	handle_dive()
	move_and_slide()



func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		timeFalling += delta
		var gravity = (get_gravity() * delta)
		var fallTimeMultiplier = (1 + timeFalling * fallAcceleration)
		newFallingSpeed = gravity * fallTimeMultiplier
		if chargeManager.charging:
			velocity += newFallingSpeed * chargeGravityMultiplier
		else:
			velocity += newFallingSpeed
	elif diving:
		diving = false
		model.rotation.z = 0
		secondsChargedDashing = 0
	else:
		timeFalling = 0



func handle_chargeUpdate():
	if chargeManager.charged and Input.is_action_just_pressed("charge"):
		moveIsCharged = true
	elif not chargeManager.charged:
		moveIsCharged = false



func handle_jump(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		if moveIsCharged: 
			velocity.y = jumpForce * chargedJumpMultiplier
			moveIsCharged = false
			chargeManager.resetCharge()
		elif is_on_floor():
			velocity.y = jumpForce
		else:
			bufferJump = true
	
	if bufferJump:
		if is_on_floor():
			velocity.y = jumpForce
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
		velocity.x = direction.x * playerSpeed * percentSpeed
		velocity.z = direction.z * playerSpeed * percentSpeed
		
		#temporary since the current model of spinkle has a side be the front
		#commented code makes the model look forward.
		#model.look_at(model.global_transform.origin + direction, Vector3.UP)
		var rotated_direction = direction.rotated(Vector3.UP, deg_to_rad(90))
		model.look_at(model.global_transform.origin + rotated_direction, Vector3.UP)
	
	else:
		velocity.x = move_toward(velocity.x, 0, playerSpeed * delta * stoppingPower)
		velocity.z = move_toward(velocity.z, 0, playerSpeed * delta * stoppingPower)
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
		if secondsChargedDashing>0 or moveIsCharged:
			velocity += Vector3(diveDirection.x*chargedDashForceMultiplier,-newFallingSpeed.y,diveDirection.z*chargedDashForceMultiplier)
			secondsChargedDashing += get_process_delta_time()
			if secondsChargedDashing > chargedDashDuration:
				diving = false
				secondsChargedDashing = 0
				chargeManager.resetCharge()
		else:
			velocity += Vector3(diveDirection.x*dashForce,0,diveDirection.z*dashForce)
		model.rotation.z = -45
