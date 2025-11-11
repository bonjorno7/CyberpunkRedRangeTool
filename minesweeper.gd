extends Node2D


func _ready() -> void:
	for x in range(-100, 100, 2):
		for y in range(-100, 100, 2):
			var label := Label.new()
			#var length = roundi(Vector2(x, y).length())  # Circle: diagonal is 2 * sqrt(2).
			#var length = absi(x) + absi(y)  # Diamond: diagonal is 4.
			var length = roundi(absi(x) + absi(y) - mini(absi(x), absi(y)) / 2.0)  # Octagon: diagonal is 3.
			#var length = absi(x) + absi(y) - mini(absi(x), absi(y))  # Square: diagonal is 2.
			#var length = absi(x) + absi(y) - maxi(absi(x), absi(y))  # Plus: straight is 0.
			#var length = maxi(absi(x), absi(y)) - mini(absi(x), absi(y))  # Cross: diagonal is 0.

			label.text = str(length)
			label.position = Vector2(x, y) * 20.0

			if length == 0:
				label.modulate = Color.WHITE
			elif length <= 6:
				label.modulate = Color.RED
			elif length <= 12:
				label.modulate = Color.GREEN
			elif length <= 24:
				label.modulate = Color.RED
			elif length <= 48:
				label.modulate = Color.GREEN
			elif length <= 96:
				label.modulate = Color.RED
			elif length <= 192:
				label.modulate = Color.GREEN

			add_child(label)
