extends Node3D

var camera

@onready var target_reticle = $TextureRect

@export var reticleSize = 32
@export var horizontal_offset = -30  # Adjust this value to shift the reticle to the right
var reticle_offset = Vector2(reticleSize + horizontal_offset, reticleSize)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Get the camera from the viewport.
	camera = get_viewport().get_camera_3d()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Check if the global position is within the camera's frustum.
	if camera.is_position_in_frustum(global_position):
		# Calculate the reticle's position in screen space and adjust for the offset.
		var reticle_position = camera.unproject_position(global_position)
		target_reticle.set_global_position(reticle_position - reticle_offset)
		
func setVisibility(status : bool) -> void:
	# Set the visibility of the target reticle.
	$TextureRect.visible = status
