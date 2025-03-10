extends Node3D

var camera

@onready var target_reticle = $TextureRect

@export var reticleSize = 32
var reticle_offset = Vector2(reticleSize, reticleSize)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	camera = get_viewport().get_camera_3d()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if camera.is_position_in_frustum(global_position):
		var reticle_position = camera.unproject_position(global_position)
		target_reticle.set_global_position(reticle_position - reticle_offset)
		
func setVisibility(status : bool) -> void:
	$TextureRect.visible = status
