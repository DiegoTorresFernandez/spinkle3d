extends Node3D

@onready var grapple_force = 7500

func _input(event: InputEvent) -> void:
	if(event.is_action_pressed("left_click")):
		if($"../Camera/Grapple Collision".anchor_in_range()):
			var vector_to_anchor = global_position.direction_to($"../Camera/Grapple Collision".get_launch_anchor())
			$"..".apply_force(vector_to_anchor*grapple_force)
			print(12)
