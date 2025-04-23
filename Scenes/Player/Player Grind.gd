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
