extends Node3D

var playerBeingDamaged = false

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		playerBeingDamaged = true



func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		playerBeingDamaged = false


func _process(_delta: float) -> void:
	if playerBeingDamaged:
		GlobalSignal.emit_signal("playerHit")
