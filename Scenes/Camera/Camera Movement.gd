extends Camera3D

var pitch = 0.0
var twist = 0.0
@export var sensitivity = 0.1

@onready var pitchPivot = self.get_parent()
@onready var twistPivot = self.get_parent().get_parent()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		twist -= event.relative.x * sensitivity
		pitch -= event.relative.y * sensitivity
		pitch = clamp(pitch, -70,90)
		twistPivot.rotation_degrees.y = twist
		pitchPivot.rotation_degrees.x = pitch

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	print("FUCK!")
