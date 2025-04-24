extends CharacterBody3D

#References
@onready var model = $Spinklemodel1
@onready var chargeManager = $"../../Charge"
@onready var diveManager = $"../../Dive"
@onready var jumpManager = $"../../Jump"
@onready var grindManager = $Grind
#$"../../Camera Guide/Camera/TwistPivot/PitchPivot/Camera3D"
@onready var camera = $"../../Camera Guide/Camera/TwistPivot/PitchPivot/Camera3D"
@onready var grindPoint = $".."

#PLAYER MOVEMENT
@export var playerSpeed = 6.0
@export var stoppingPower = 2.0 #how fast the player can stop

@export var accelerationTime = 0.5 #time (in seconds) to reach full speed
@export var fallAcceleration = 1 #how fast the player accelerates while falling
@export var chargeGravityMultiplier = 3 #gravity is multiplied by this when charging

var usingControllerInput = false

#This is NOT modular! changing it will most likely break everything
var playerHealth = 4

var input_dir
var direction
var camera_basis
var forward
var right
var moveIsCharged = false
var secondsMoving = 0
var newFallingSpeed
var timeFalling = 0





func _ready() -> void:
	GlobalSignal.connect("resetPlayerMovement", _on_resetPlayerMovement)
	GlobalSignal.connect("resetPlayerCharge", _on_resetPlayerCharge)





func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	chargeManager.handle_chargeUpdate()
	jumpManager.handle_jump()
	handle_movement(delta)
	diveManager.handle_dive()
	if not grindManager.grinding:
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
	elif diveManager.diving:
		diveManager.resetDive()
	elif timeFalling>0:
		if timeFalling > 1:
			GlobalSignal.emit_signal("shakeCamera", 0.1)
			$"../../Impact Sound".pitch_scale = 1
			$"../../Impact Sound".play()
		timeFalling = 0





func handle_movement(delta: float) -> void:
	if not diveManager.diving and not grindManager.grinding:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	
	direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	camera_basis = camera.global_basis
	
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



func _on_resetPlayerMovement():
	timeFalling = 0
	jumpManager.resetJump()
	diveManager.resetDive()

func _on_resetPlayerCharge():
	timeFalling = 0
	chargeManager.fillCharge()
