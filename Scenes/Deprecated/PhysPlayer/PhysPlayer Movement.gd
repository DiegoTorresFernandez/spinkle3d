extends CharacterBody3D

#references
@onready var camera = $Camera/TwistPivot/PitchPivot/Camera3D
@onready var mesh = $"Player Mesh"
@onready var grappleCone = $"Camera/Grapple Collision"
@onready var speedLabel = $SpeedLabel
@onready var fpsLabel = $FPSLabel

enum INPUT_SCHEMES {KBM, GAMEPAD}
static var INPUT_SCHEME: INPUT_SCHEMES = INPUT_SCHEMES.KBM

func _physics_process(delta: float) -> void:
	self.velocity = Vector3.LEFT
	move_and_slide()
