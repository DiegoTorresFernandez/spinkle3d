extends Node3D

@onready var target_texture = $TargetReticle
@onready var sling_texture = $SlingReticle
@onready var raycast = $VisionRaycast
@onready var found = false
@onready var currentAnchor = null

#these numbers should be negative!
@export var launchAnchorDetectionDistance = -11
@export var slingAnchorDetectionDistance = -5
@export var slingAnchorDetectionDistanceWhenHolding = -8





func _ready() -> void:
	target_texture.setVisibility(false)
	sling_texture.setVisibility(false)





func _input(event: InputEvent) -> void:
	#Less checks, but could bite me in the ass.
	#Does not check if the player is not inputting anything.
	if event is InputEventMouseMotion or event.is_action("WASD"):
		check_overlaps("Launch Anchor", target_texture, launchAnchorDetectionDistance)
		
		if not found:
			if($"../..".isHolding):
				check_overlaps("Sling Anchor", sling_texture, slingAnchorDetectionDistanceWhenHolding)
			else:
				check_overlaps("Sling Anchor", sling_texture, slingAnchorDetectionDistance)





func check_overlaps(anchor_name: String, texture: Node, target_z: float) -> void:
	var overlaps = $"Grapple Collision".get_overlapping_bodies()
	if overlaps.size() > 0:
		found = false
		for overlap in overlaps:
			if overlap.name == anchor_name:
				check_raycast(overlap, target_z, texture, anchor_name)
				if found:
					break
		if not found:
			texture.setVisibility(false)
			currentAnchor = null





func check_raycast(overlap: Node, target_z: float, texture: Node, anchor_name: String) -> void:
	raycast.target_position.z = target_z
	raycast.look_at(overlap.global_transform.origin, Vector3.UP)
	raycast.force_raycast_update()

	if raycast.is_colliding():
		currentAnchor = raycast.get_collider()
		if currentAnchor.name == anchor_name:
			print(currentAnchor.name)
			texture.setVisibility(true)
			texture.global_transform.origin = currentAnchor.global_transform.origin
			found = true





func anchor_in_range() -> bool:
	return found





func get_current_launch_anchor_position() -> Vector3:
	return currentAnchor.global_transform.origin





func get_launch_anchor_type() -> int:
	if currentAnchor != null:
		if currentAnchor.name == "Launch Anchor":
			return 1
		elif currentAnchor.name == "Sling Anchor":
			return 2
	return -1
