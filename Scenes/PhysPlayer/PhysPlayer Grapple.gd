extends Node3D

@onready var grapple_force = 5000
@onready var grappleManager = $"../Camera/Grapple Collision"
@onready var playerBody = $".."

func _input(event: InputEvent) -> void:
	if(event.is_action_pressed("left_click")):
		if(grappleManager.anchor_in_range()):
			var vector_to_anchor = global_position.direction_to(grappleManager.get_launch_anchor_position())
			if(grappleManager.get_launch_anchor_type() == 1):
				zip_to(vector_to_anchor)

func zip_to(vector_to_anchor) -> void:
	var delta = get_physics_process_delta_time()
	playerBody.can_move = false
	await wait(1)
	playerBody.apply_central_impulse(vector_to_anchor*grapple_force*delta)
	playerBody.can_move = true

func wait(seconds: float) -> void:
	$Timer.start(seconds)
	await $Timer.timeout
