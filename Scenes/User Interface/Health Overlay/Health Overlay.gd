extends Sprite2D

func loseHealth():
	if $Health1.visible:
		$Health1.hide()
	elif $Health2.visible:
		$Health2.hide()
	elif $Health3.visible:
		$Health3.hide()
	elif $Health4.visible:
		$Health4.hide()
