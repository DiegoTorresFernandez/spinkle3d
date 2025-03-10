extends Camera3D

var pitch = 0.0
var twist = 0.0
@export var sensitivity = 0.1

@onready var pitchPivot = $".."
@onready var twistPivot = $"../.."

func _input(event: InputEvent) -> void:
	# Check if the event is a mouse motion event.
	if event is InputEventMouseMotion:
		# Update twist and pitch based on mouse movement and sensitivity.
		twist -= event.relative.x * sensitivity
		pitch -= event.relative.y * sensitivity
		# Clamp the pitch value to prevent excessive vertical rotation.
		pitch = clamp(pitch, -70, 90)
		# Apply the updated rotation to the camera's pivot points.
		twistPivot.rotation_degrees.y = twist
		pitchPivot.rotation_degrees.x = pitch
	
	# Check if the escape key is pressed.
	if event.is_action_pressed("escape"):
		# Set the mouse mode to visible to free the cursor.
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _ready() -> void:
	# Capture the mouse cursor for camera control.
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func getBasis() -> Basis:
	return self.global_basis
