extends Node3D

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
			print("Charged!")
			charged = true
			currentCharge = chargeTime
			chargeHoldTime = 0
	
	elif currentCharge>0:
		chargeHoldTime += delta
		if chargeHoldTime >= maxChargeHoldTime:
			print("Charge Lost!")
			resetCharge()



func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("charge"):
		charging = true
		print("Charging!")
	elif Input.is_action_just_released("charge"):
		charging = false
		print("Not Charging!")



func resetCharge():
	charged = false
	currentCharge = 0
	chargeHoldTime = 0
