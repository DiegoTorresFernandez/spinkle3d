extends Node3D

@onready var player = $"../CharacterBody3D"
@onready var model = $"../CharacterBody3D/MeshInstance3D"

#DASH
@export var dashForce = 3
@export var dashHeight = 1.5
@export var chargedDashForceMultiplier = 15
@export var chargedDashDuration = 0.30

var diveDirection
var secondsChargedDashing = 0
var diving = false    
var diveUsed = false





func handle_dive() -> void:
	if ((not diving and not diveUsed) or player.moveIsCharged) and Input.is_action_just_pressed("dive"):
		diving = true
		diveUsed = true	
		
		if player.direction:
			diveDirection = player.direction
		else:
			diveDirection = $MeshInstance3D.global_basis.z.rotated(Vector3.UP,deg_to_rad(90))
		
		if not player.moveIsCharged:
			var height = Vector3.UP
			height.y *= dashHeight
			diveDirection = (diveDirection+height)
		diveDirection.normalized()
		player.velocity = diveDirection * dashForce
	
	if diving:
		if secondsChargedDashing>0 or player.moveIsCharged:
			player.velocity += Vector3(diveDirection.x*chargedDashForceMultiplier,-player.newFallingSpeed.y,diveDirection.z*chargedDashForceMultiplier)
			secondsChargedDashing += get_process_delta_time()
			if secondsChargedDashing > chargedDashDuration:
				#diving = false
				#diveUsed = false
				secondsChargedDashing = 0
				$"../Charge".resetCharge()
		else:
			player.velocity += Vector3(diveDirection.x*dashForce,0,diveDirection.z*dashForce)
		model.rotation.z = -45





func resetDive():
	diving = false
	diveUsed = false
	model.rotation.z = 0
	secondsChargedDashing = 0
