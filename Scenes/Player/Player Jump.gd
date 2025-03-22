extends Node3D

@onready var player = $"../CharacterBody3D"
@onready var chargeManager = $"../Charge"

#JUMP
@export var maxJumpBuffer = 0.3
@export var chargedJumpMultiplier = 2.5
@export var jumpForce = 5.5

var bufferJump
var jumpTimer = 0
var playerMovementReset = false




func handle_jump(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		if player.moveIsCharged: 
			player.velocity.y = jumpForce * chargedJumpMultiplier
			player.moveIsCharged = false
			chargeManager.resetCharge()
		elif player.is_on_floor() or playerMovementReset:
			player.velocity.y = jumpForce
			playerMovementReset = false
		else:
			bufferJump = true
	
	if bufferJump:
		if player.is_on_floor():
			player.velocity.y = jumpForce
			bufferJump = false
			jumpTimer = 0
		else:
			jumpTimer += delta
			if jumpTimer >= maxJumpBuffer:
				bufferJump = false
				jumpTimer = 0

func resetJump():
	playerMovementReset = true
