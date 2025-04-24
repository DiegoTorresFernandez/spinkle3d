extends Node3D

@onready var player = $"../Grind Point/CharacterBody3D"
@onready var chargeManager = $"../Charge"
@onready var grindManager = $"../Grind Point/CharacterBody3D/Grind"

#JUMP
@export var maxJumpBuffer = 0.3
@export var chargedJumpMultiplier = 2.5
@export var jumpForce = 5.5

var bufferJump
var jumpTimer = 0
var playerMovementReset = false



func _ready() -> void:
	GlobalSignal.connect("makePlayerJump", jump)



func handle_jump() -> void:
	if Input.is_action_just_pressed("jump"):
		jump()

func jump():
	if grindManager.grinding:
		grindManager.grinding = false
	
	if player.moveIsCharged: 
		player.velocity.y = jumpForce * chargedJumpMultiplier
		player.moveIsCharged = false
		chargeManager.resetCharge()
	elif player.is_on_floor() or playerMovementReset:
		player.velocity.y = jumpForce
		playerMovementReset = false
	else:
		bufferJump = true

func _process(_delta: float) -> void:
	if bufferJump:
		if player.is_on_floor():
			player.velocity.y = jumpForce
			bufferJump = false
			jumpTimer = 0
		else:
			jumpTimer += get_process_delta_time()
			if jumpTimer >= maxJumpBuffer:
				bufferJump = false
				jumpTimer = 0

func resetJump():
	playerMovementReset = true
