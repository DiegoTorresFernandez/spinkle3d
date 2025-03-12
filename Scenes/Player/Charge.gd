extends Node3D

var currentCharge = 0
var charged = false
var charging = false
var chargeLost = 0
@export var chargeTime = 1
@export var chargeHoldTime = 0.5

func _process(delta: float) -> void:
	if not charged and charging:
		currentCharge += delta
		
		printPercent(currentCharge, chargeTime, "Charging!")
		
		if(currentCharge >= chargeTime):
			currentCharge = chargeTime
			charged = true
			print("Charged!")
	
	elif 0<currentCharge and not charging:
		currentCharge -= delta
		chargeLost += delta
		
		printPercent(chargeLost, chargeHoldTime,"Losing Charge!")
		
		if(chargeLost >= chargeHoldTime):
			currentCharge = 0
			charged = false	
			print("Charge Lost!")



func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("charge"):
		print("Now Charging!")
		charging = true
		
	if Input.is_action_just_released("charge"):
		print("Now Discharging!")
		charging = false
		chargeLost = 0



func printPercent(numerator,denominator,message)->void:
	var percent = int((numerator/denominator)*100)
	if(percent%10==0):
		print(message+" ",percent,"%")
