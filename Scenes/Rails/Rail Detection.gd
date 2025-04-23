extends Node3D

@export var speed = 1.0

@onready var follower = $StaticBody3D/Path3D/PathFollow3D

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.emit_signal("playerGrinding", self)

func getFollower() -> PathFollow3D:
	return follower

func getSpeed() -> float:
	return speed

func advanceFollower():
	if follower.progress_ratio < 1:
		var stepSize = get_process_delta_time() * speed
		follower.progress_ratio = clampf(follower.progress_ratio + stepSize, 0,1)



func get_progress_at_closest_point(target_position) -> float:
	var closest_distance = INF
	var closest_progress = 0.0

	# Sample the path directly
	var sample_count = 100  # Number of samples to approximate closest point
	for i in range(sample_count):
		var progress = i/100.0
		follower.progress_ratio = progress
		var followerPosition = follower.global_position
		var distance = followerPosition.distance_to(target_position)
		if(distance<closest_distance):
			closest_distance = distance
			closest_progress = progress
	
	#set the progress 
	return closest_progress
