extends CharacterBody3D

@export var SPEED = 5.0
@export var MIN_JUMP_VELOCITY = 4.5
@export var MAX_JUMP_VELOCITY = 10.0
@export var JUMP_CHARGE_TIME = 1.0
@export var SQUISH_DURATION = 0.2

var SQUISH_Y_SCALE = 0.8 

@onready var camera: Camera3D = $Camera/TwistPivot/PitchPivot/Camera3D
@onready var original_scale: Vector3 = get_scale()

var is_charging_jump: bool = false
var jump_charge_timer: float = 0.0

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump charging.
	if Input.is_action_pressed("ui_accept") and is_on_floor():
		if not is_charging_jump:
			is_charging_jump = true
			squish_y_axis(SQUISH_Y_SCALE, SQUISH_DURATION)
		jump_charge_timer += delta
		jump_charge_timer = clamp(jump_charge_timer, 0, JUMP_CHARGE_TIME)
	elif is_charging_jump and Input.is_action_just_released("ui_accept"):
		var jump_velocity = MIN_JUMP_VELOCITY + (MAX_JUMP_VELOCITY - MIN_JUMP_VELOCITY) * (jump_charge_timer / JUMP_CHARGE_TIME)
		velocity.y = jump_velocity
		is_charging_jump = false
		jump_charge_timer = 0.0
		squish_y_axis(1.0, SQUISH_DURATION)  # Return to original scale

	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var camera_basis: Basis = camera.global_transform.basis
	var direction: Vector3 = (camera_basis.x * input_dir.x + camera_basis.z * input_dir.y).normalized()

	if direction != Vector3.ZERO:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

func squish_y_axis(target_y_scale: float, duration: float) -> void:
	var current_scale: Vector3 = get_scale()
	var target_scale: Vector3 = Vector3(current_scale.x, original_scale.y * target_y_scale, current_scale.z)
	var step: Vector3 = (target_scale - current_scale) / (duration / get_physics_process_delta_time())
	for i in range(int(duration / get_physics_process_delta_time())):
		set_scale(get_scale() + step)
		await get_tree().create_timer(get_physics_process_delta_time()).timeout
	set_scale(target_scale)
