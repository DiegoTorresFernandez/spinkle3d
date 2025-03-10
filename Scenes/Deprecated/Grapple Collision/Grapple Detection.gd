extends Node3D

#The textures of the anchor targets
@onready var target_texture = $TargetReticle
@onready var sling_texture = $SlingReticle

#a reference to the raycast
@onready var raycast = $VisionRaycast

#keeps track of whether or not an anchor has been found
@onready var found = false

#a reference to the current anchor being targeted
@onready var currentAnchor = null

# These numbers should be negative!
@export var launchAnchorDetectionDistance = -11
@export var slingAnchorDetectionDistance = -5
@export var slingAnchorDetectionDistanceWhenHolding = -8





func _ready() -> void:
	# Initially hide the target and sling textures.
	target_texture.setVisibility(false)
	sling_texture.setVisibility(false)

func _process(delta: float) -> void:
	#check for launch anchors
	check_overlaps("Launch Anchor", target_texture, launchAnchorDetectionDistance)
		
	# If no anchor is found, check for sling anchors.
	if not found:
		if($"../..".isHolding):
			check_overlaps("Sling Anchor", sling_texture, slingAnchorDetectionDistanceWhenHolding)
		else:
			check_overlaps("Sling Anchor", sling_texture, slingAnchorDetectionDistance)

func check_overlaps(anchor_name: String, texture: Node, target_z: float) -> void:
	# Get all overlapping bodies.
	var overlaps = $"Grapple Collision".get_overlapping_bodies()
	if overlaps.size() > 0:
		found = false
		for overlap in overlaps:
			if overlap.name == anchor_name:
				check_raycast(overlap, target_z, texture, anchor_name)
				if found:
					break
		# If no valid anchor is found, hide the texture.
		if not found:
			texture.setVisibility(false)
			currentAnchor = null

func check_raycast(overlap: Node, target_z: float, texture: Node, anchor_name: String) -> void:
	# Adjust raycast to target position and direction.
	raycast.target_position.z = target_z
	raycast.look_at(overlap.global_transform.origin, Vector3.UP)
	raycast.force_raycast_update()

	# Check if the raycast collides with an anchor.
	if raycast.is_colliding():
		currentAnchor = raycast.get_collider()
		if currentAnchor.name == anchor_name:
			# Show the texture at the anchor's position.
			texture.setVisibility(true)
			texture.global_transform.origin = currentAnchor.global_transform.origin
			found = true

func anchor_in_range() -> bool:
	# Return whether an anchor has been found.
	return found

func get_current_launch_anchor_position() -> Vector3:
	# Return the position of the current launch anchor.
	return currentAnchor.global_transform.origin

func get_launch_anchor_type() -> int:
	# Determine and return the type of the current launch anchor.
	if currentAnchor != null:
		if currentAnchor.name == "Launch Anchor":
			return 1
		elif currentAnchor.name == "Sling Anchor":
			return 2
	return -1
