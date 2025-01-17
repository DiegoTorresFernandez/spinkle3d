extends RigidBody3D

var mouse_sensitivity := 0.001
var twist_input := 0.0
var pitch_input := 0.0
var speed = 0
@onready var twist_pivot := $TwistPivot
@onready var pitch_pivot := $TwistPivot/PitchPivot
@onready var speed_label := $HUD/SpeedLabel

const moveSpeed = 1200
const jumpForce = 0.5
#runs when object first spawns in (i think)
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

#runs every frame
func _process(delta: float) -> void:
	var input := Vector3.ZERO
	input.x = Input.get_axis("move_left", "move_right")
	input.z = Input.get_axis("move_forward", "move_back")
	if input == Vector3.ZERO:
		speed = Vector3.ZERO
	else:
		if abs(input.x)==abs(input.z):
			speed = (twist_pivot.basis*input*moveSpeed*delta)/2
		else:
			speed = (twist_pivot.basis*input*moveSpeed*delta)
	
	apply_central_force(speed)
	speed_label.set_text(str(speed))
	
	if Input.is_action_just_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	twist_pivot.rotate_y(twist_input)
	pitch_pivot.rotate_x(pitch_input)
	
	#clamp up and down viewangle
	#lock between negative 30 degrees and positive 30 degrees
	pitch_pivot.rotation.x = clamp(pitch_pivot.rotation.x,deg_to_rad(-30),deg_to_rad(30))
	twist_input=0.0
	pitch_input=0.0



func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			#negative so it moves in the same direction as the mouse
			twist_input = -event.relative.x * mouse_sensitivity
			pitch_input = -event.relative.y * mouse_sensitivity
