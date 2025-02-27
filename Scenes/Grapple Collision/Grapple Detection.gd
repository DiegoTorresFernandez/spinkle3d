extends Node3D

@onready var targetTexture = $TargetReticle
@onready var raycast = $VisionRaycast
@onready var found = false
@onready var collider

func _process(_delta: float) -> void:
	var overlaps = $"Grapple Collision".get_overlapping_bodies()
	found = false;
	if overlaps.size() > 0:
		for overlap in overlaps:
			if overlap.name == "Launch Anchor":
				raycast.look_at(overlap.global_transform.origin, Vector3.UP)
				raycast.force_raycast_update()
				
				if raycast.is_colliding():
					collider = raycast.get_collider()
					
					if collider.name == "Launch Anchor":
						found = true;
						raycast.debug_shape_custom_color = Color(0,0,174)
						raycast.visible = true
						targetTexture.setVisibility(true)
						targetTexture.global_transform.origin = collider.global_transform.origin
		if not found:
			targetTexture.setVisibility(false)
			raycast.visible = false

func anchor_in_range() -> bool:
	return found
	
func get_launch_anchor_position() -> Vector3:
	return collider.global_transform.origin
	
func get_launch_anchor_type() -> int:
	if(collider.name == "Launch Anchor"):
		return 1
	else:
		return -1
