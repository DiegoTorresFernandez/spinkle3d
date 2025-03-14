extends Sprite2D

@onready var player = $"../CharacterBody3D"
@onready var leftStick = $"Left Stick"
@onready var rightStick = $"Right Stick"
@onready var camera = $"../Camera Guide/Camera/TwistPivot/PitchPivot/Camera3D"
@onready var buttonPress = $ButtonPress
@onready var chargeDisplay = $"Charge Display"
@onready var chargeManager = $"../Charge"

var leftStickOrigin = Vector2(-45, -35)
var rightStickOrigin = Vector2(21, -8)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.hide()
	if player.usingControllerInput:
		self.show()
		buttonPress.hide()

func _process(delta: float) -> void:
	if player.usingControllerInput:
		update_stick_positions()
		update_charge_display()

func _input(event: InputEvent) -> void:
	if player.usingControllerInput:
		handle_input_actions(event)

func update_stick_positions() -> void:
	leftStick.position = leftStickOrigin + player.input_dir * 5
	rightStick.position = rightStickOrigin + camera.currentInput * 5

func update_charge_display() -> void:
	chargeDisplay.scale = Vector2(chargeManager.currentCharge / 10, chargeManager.currentCharge / 10)
	chargeDisplay.rotation += 360 / chargeManager.maxChargeHoldTime
	if chargeManager.charged:
		chargeDisplay.scale = Vector2(0.1, 0.1)
		chargeDisplay.rotation = 0

func handle_input_actions(event: InputEvent) -> void:
	if Input.is_action_just_pressed("jump"):
		buttonPress.global_position = $A.global_position
		buttonPress.show()
	elif Input.is_action_just_pressed("TEMPORARY CONTROLLEROVERLAY LEFT BUMPER"):
		buttonPress.global_position = $"Left Bumper".global_position
		buttonPress.show()
	elif Input.is_action_just_pressed("TEMPORARY CONTROLLEROVERLAY RIGHT BUMPER"):
		buttonPress.global_position = $"Right Bumper".global_position
		buttonPress.show()
	elif Input.is_action_just_pressed("charge"):
		buttonPress.global_position = $"Right Trigger".global_position
		buttonPress.show()
	elif Input.is_action_just_released("jump") or Input.is_action_just_released("dive") or Input.is_action_just_released("charge"):
		buttonPress.hide()
	elif Input.is_action_just_released("charge"):
		buttonPress.hide()
