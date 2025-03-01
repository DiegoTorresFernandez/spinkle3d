extends Node3D

@onready var target_texture = $TargetReticle
@onready var sling_texture = $SlingReticle
@onready var raycast = $VisionRaycast
@onready var found = false
@onready var collider

#these numbers should be negative!
@export var launchAnchorDetectionDistance = -11
@export var slingAnchorDetectionDistance = -5

func _ready() -> void:
	target_texture.setVisibility(false)
	sling_texture.setVisibility(false)

func _process(_delta: float) -> void:
	check_overlaps("Launch Anchor", target_texture, -11)
	check_overlaps("Sling Anchor", sling_texture, -5)

func check_overlaps(anchor_name: String, texture: Node, target_z: float) -> void:
	var overlaps = $"Grapple Collision".get_overlapping_bodies()
	if overlaps.size() > 0:
		found = false
		for overlap in overlaps:
			if overlap.name == anchor_name:
				raycast.target_position.z = target_z
				raycast.look_at(overlap.global_transform.origin, Vector3.UP)
				raycast.force_raycast_update()

				if raycast.is_colliding():
					collider = raycast.get_collider()
					if collider.name == anchor_name:
						texture.setVisibility(true)
						texture.global_transform.origin = collider.global_transform.origin
						found = true
						
					break
		
		if not found:
			texture.setVisibility(false)

func anchor_in_range() -> bool:
	return found

func get_launch_anchor_position() -> Vector3:
	return collider.global_transform.origin

func get_launch_anchor_type() -> int:
	if collider.name == "Launch Anchor":
		return 1
	elif collider.name == "Sling Anchor":
		return 2
	return -1
