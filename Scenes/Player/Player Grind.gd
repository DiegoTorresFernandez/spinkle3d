extends Node3D

@onready var grindPoint = $"../.."
@onready var player = $".."
@onready var jumpManager = $"../../../Jump"

@export var launch_force = 10

var currentRail
var grindFollower
var grinding = false

func _ready() -> void:
	GlobalSignal.connect("playerGrinding", grindRail, 1)

func grindRail(rail):
	#set up variables and the rail follower
	currentRail = rail
	grindFollower = currentRail.getFollower()
	grindFollower.progress_ratio = currentRail.get_progress_at_closest_point(player.global_position)
	
	#set player position
	player.velocity = Vector3.ZERO
	grindPoint.global_position = grindFollower.global_position
	player.global_position = grindPoint.global_position + Vector3(0,0.495,0)
	grinding = true
	
func _process(delta: float) -> void:
	if grinding:
		
		player.velocity = Vector3.ZERO
		
		#move follower
		currentRail.advanceFollower()
		
		#move player
		grindPoint.global_position = grindFollower.global_position
		
		#check if grind is over
		var stepSize = delta * currentRail.getSpeed()
		var grindComplete = grindFollower.progress_ratio == 1
		var grindOverflow = grindFollower.progress_ratio <= stepSize
		var grindAtZero = grindFollower.progress_ratio == 0
		
		if grindComplete or (grindOverflow and not grindAtZero):
			grindFollower.progress_ratio = 0.95
			grinding = false
			GlobalSignal.emit_signal("makePlayerJump")
			player.velocity += getLaunchDirection()

func getLaunchDirection() -> Vector3:
	grindFollower.progress_ratio = 0.9
	var almostEndPoint = grindFollower.global_position
	grindFollower.progress_ratio = 1
	var endPoint = grindFollower.global_position
	return (endPoint - almostEndPoint).normalized() * launch_force
