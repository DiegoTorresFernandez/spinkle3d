extends Node3D

@onready var grindPoint = $"../.."
@onready var player = $".."
@onready var jumpManager = $"../../../Jump"

var currentRail
var grindFollower
var grinding = false

func _ready() -> void:
	GlobalSignal.connect("playerGrinding", grindRail, 1)
	
func grindRail(rail):
	currentRail = rail
	grindFollower = currentRail.getFollower()
	currentRail.set_progress_at_closest_point(player.global_position)
	grindPoint.global_position = grindFollower.global_position
	player.global_position = grindPoint.global_position + Vector3(0,0.495,0)
	grinding = true
	
func _process(delta: float) -> void:
	if grinding:
		currentRail.advanceFollower()
		grindPoint.global_position = grindFollower.global_position
		var stepSize = delta * currentRail.getSpeed()
		
		var grindComplete = grindFollower.progress_ratio == 1
		var grindOverflow = grindFollower.progress_ratio <= stepSize
		var grindAtZero = grindFollower.progress_ratio == 0
		
		if grindComplete or (grindOverflow and not grindAtZero):
			grindFollower.progress_ratio = 0.95
			grinding = false
			jumpManager.jump()
			grindFollower.progress_ratio = 0

func launch_forward(launchForce, launchHeight):
	# Determine forward direction based on player's current orientation
	var forward_direction = $"../Spinklemodel1".global_basis.z.rotated(Vector3.UP,deg_to_rad(90))

	# Apply the velocity to the player for a forward launch
	player.velocity = forward_direction * launchForce

	# Optional: Add a slight upward component for a more dynamic launch
	var upward_component = Vector3.UP * launchHeight
	player.velocity += upward_component

	# Debugging outputs (optional)
	print("Forward Direction: ", forward_direction)
	print("Player Velocity: ", player.velocity)
