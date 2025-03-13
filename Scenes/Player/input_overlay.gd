extends Sprite2D

@onready var player = $"../CharacterBody3D"
@onready var leftStick = $"Left Stick"
@onready var rightStick = $"Right Stick"
@onready var camera = $"../Camera Guide/Camera/TwistPivot/PitchPivot/Camera3D"
@onready var buttonPress = $ButtonPress

var leftStickOrigin = Vector2(-45,-35)
var rightStickOrigin = Vector2(21,-8)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.hide()
	if player.usingControllerInput:
		self.show()
		buttonPress.hide()

func _process(delta: float) -> void:
	if player.usingControllerInput:
		leftStick.position.x = leftStickOrigin.x + player.input_dir.x * 5
		leftStick.position.y = leftStickOrigin.y + player.input_dir.y * 5
		rightStick.position.x = rightStickOrigin.x + camera.currentInput.x * 5
		rightStick.position.y = rightStickOrigin.y + camera.currentInput.y * 5

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("jump"):
		buttonPress.global_position = $A.global_position
		buttonPress.show()
	if Input.is_action_just_pressed("TEMPORARY CONTROLLEROVERLAY LEFT BUMPER"):
		buttonPress.global_position = $"Left Bumper".global_position
		buttonPress.show()
	if Input.is_action_just_pressed("TEMPORARY CONTROLLEROVERLAY RIGHT BUMPER"):
		buttonPress.global_position = $"Right Bumper".global_position
		buttonPress.show()
	if Input.is_action_just_released("jump") or Input.is_action_just_released("dive") or Input.is_action_just_released("charge"):
		buttonPress.hide()
