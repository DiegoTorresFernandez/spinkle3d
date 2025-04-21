extends Node3D

@export var speed = 1.0

@onready var follower = $StaticBody3D/Path3D/PathFollow3D

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.emit_signal("playerGrinding", self)
		follower.progress_ratio = 0

func getFollower() -> PathFollow3D:
	return follower

func getSpeed() -> float:
	return speed

func advanceFollower():
	if follower.progress_ratio < 1:
		var stepSize = get_process_delta_time() * speed
		follower.progress_ratio = clampf(follower.progress_ratio + stepSize, 0 ,1)



func set_progress_at_closest_point(target_position):
	var closest_distance = INF
	var closest_progress = 0.0

	# Get the Path3D and its length
	var path_length = 5

	# Sample the path directly
	var sample_count = 100  # Number of samples to approximate closest point
	for i in range(sample_count):
		follower.progress_ratio = i/100
		var followerPosition = follower.global_position
		var distance = followerPosition.distance_to(target_position)
		if(distance<closest_distance):
			closest_distance = distance
			closest_progress = i/100
	
	#set the progress 
	follower.progress_ratio = closest_progress
