extends Camera3D

var pitch = 0.0
var twist = 0.0
var deadzone = 0
@export var sensitivity = 0.1
@export var controllerSensitivity = 2.5
@export var movementPanSensitivity = 4

@onready var pitchPivot = $".."
@onready var twistPivot = $"../.."
@onready var player = $"../../../../../Grind Point/CharacterBody3D"

var currentInput = Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventMouse or event is InputEventKey:
		player.usingControllerInput = false
	else:
		player.usingControllerInput = true
		
	
	# Check if the event is a mouse motion event.
	if not (player.usingControllerInput) and (event is InputEventMouseMotion):
		
		# Update twist and pitch based on mouse movement and sensitivity.
		twist -= event.relative.x * sensitivity
		pitch -= event.relative.y * sensitivity
		# Clamp the pitch value to prevent excessive vertical rotation.
		pitch = clamp(pitch, -70, 90)
		# Apply the updated rotation to the camera's pivot points.
		twistPivot.rotation_degrees.y = twist
		pitchPivot.rotation_degrees.x = pitch
	else:
		currentInput = Input.get_vector("lookLeft", "lookRight", "lookUp", "lookDown")

	# Check if the escape key is pressed.
	if event.is_action_pressed("escape"):
		# Set the mouse mode to visible to free the cursor.
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _process(_delta: float) -> void:
	if player.usingControllerInput:
		var currentSensitivity = controllerSensitivity * currentInput.length()
		twist -= currentInput.x * currentSensitivity
		pitch -= currentInput.y * currentSensitivity
		pitch = clamp(pitch, -70, 90)
		
		if(abs(player.input_dir.x)>0.5):
			twist -= player.input_dir.x * movementPanSensitivity
			
		twistPivot.rotation_degrees.y = twist
		pitchPivot.rotation_degrees.x = pitch
		

func lookTowards(pos: Vector3) -> void:
	self.look_at(pos, Vector3.UP)

func _ready() -> void:
	# Capture the mouse cursor for camera control.
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
