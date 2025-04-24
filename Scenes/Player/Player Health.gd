extends Node3D

@onready var player = $"../Grind Point/CharacterBody3D"
@onready var healthOverlay = $"../Health Overlay"
@onready var mesh = $"../Grind Point/CharacterBody3D/Spinklemodel1"

var invincibilityTime = 2
var timeInvincible = 0
var invincible = false

@export var framesBetweenFlashes = 2



func _ready() -> void:
	GlobalSignal.connect("playerHit", _on_playerHit)





func _on_playerHit():
	if not invincible:
		GlobalSignal.emit_signal("shakeCamera", 0.25)
		$"../Impact Sound".pitch_scale = 0.75
		$"../Impact Sound".play()
		player.playerHealth -= 1
		healthOverlay.loseHealth()
		invincible = true
		if(player.playerHealth == 0):
			get_tree().paused = true





func _process(delta: float) -> void:
	if invincible:
		timeInvincible += delta
		if int(timeInvincible*100) % framesBetweenFlashes == 0:
			mesh.visible = not mesh.visible
		if timeInvincible > invincibilityTime:
			invincible = false
			timeInvincible = 0
			mesh.visible = true
