extends Node3D

@onready var diveManager = $"../Dive"
@onready var player = $"../Grind Point/CharacterBody3D"

@export var chargeTime = 1
@export var maxChargeHoldTime = 3
var currentCharge = 0
var charged = false
var chargeHoldTime = 0
var charging = false





func _process(delta: float) -> void:
	#this currently starts the charge hold timer the moment you're charged
	#may be better to let the player hold the charge indefinitely by
	#getting rid of 'not charged'
	if not charged and charging:
		currentCharge += delta
		if currentCharge >= chargeTime:
			fillCharge()
	
	elif currentCharge>0:
		chargeHoldTime += delta
		if chargeHoldTime >= maxChargeHoldTime:
			resetCharge()





func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("charge"):
		charging = true
	elif Input.is_action_just_released("charge"):
		charging = false





func handle_chargeUpdate():
	if charged and Input.is_action_just_pressed("charge") and not diveManager.diving:
		player.moveIsCharged = true
	elif not charged:
		player.moveIsCharged = false





func resetCharge():
	charged = false
	currentCharge = 0
	chargeHoldTime = 0

func fillCharge():
	charged = true
	currentCharge = chargeTime
	chargeHoldTime = 0
