extends Node3D

@onready var player = $"../Grind Point/CharacterBody3D"
@onready var model = $"../Grind Point/CharacterBody3D/Spinklemodel1"
@onready var chargeManager = $"../Charge"

#DASH
@export var dashForce = 3
@export var dashHeight = 1.5
@export var chargedDashForceMultiplier = 15
@export var chargedDashDuration = 0.30

var diveDirection
var secondsChargedDashing = 0
var diving = false    
var diveUsed = false

var test = 0



func handle_dive() -> void:
	var diveIsAvailable = not diving and not diveUsed
	var validDiveInput = diveIsAvailable or player.moveIsCharged
	if validDiveInput and Input.is_action_just_pressed("dive"):
		diving = true
		diveUsed = true	
		
		if player.direction:
			diveDirection = player.direction
		else:
			diveDirection = model.global_basis.z.rotated(Vector3.UP,deg_to_rad(90))
		
		if not player.moveIsCharged:
			var height = Vector3.UP
			height.y *= dashHeight
			diveDirection = (diveDirection+height)
		else:
			GlobalSignal.emit_signal("shakeCamera", 0.2)
		diveDirection.normalized()
		player.velocity = diveDirection * dashForce
	
	var delta = get_process_delta_time()
	
	if diving:
		if secondsChargedDashing>0 or player.moveIsCharged:
			player.velocity += Vector3(diveDirection.x*chargedDashForceMultiplier,-player.newFallingSpeed.y,diveDirection.z*chargedDashForceMultiplier)
			secondsChargedDashing += delta
			if secondsChargedDashing > chargedDashDuration:
				secondsChargedDashing = 0
				chargeManager.resetCharge()
		else:
			player.velocity += Vector3(diveDirection.x*dashForce,0,diveDirection.z*dashForce)
			test+=1
		model.rotation.z = -45





func resetDive():
	diving = false
	diveUsed = false
	model.rotation.z = 0
	secondsChargedDashing = 0
	print("DIVE DEBUG:")
	print("Added VELOCITY ", test, " times")
	test = 0
