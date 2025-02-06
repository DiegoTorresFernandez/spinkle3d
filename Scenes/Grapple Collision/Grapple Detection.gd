extends Node3D

func _on_vision_timer_timeout() -> void:
	var overlaps = $"Grapple Collision".get_overlapping_bodies()
	if overlaps.size() > 0:
		for overlap in overlaps:
			if overlap.name == "Launch Anchor":
				var position = overlap.global_transform.origin
				$VisionRaycast.look_at(position, Vector3.UP)
				$VisionRaycast.force_raycast_update()
				
				if $VisionRaycast.is_colliding():
					var collider = $VisionRaycast.get_collider()
					
					if collider.name == "Launch Anchor":
						$VisionRaycast.debug_shape_custom_color = Color(0,0,174)
						print("I see! (WIN!)")
