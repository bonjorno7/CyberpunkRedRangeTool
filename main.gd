extends ColorRect

const CELL_FULL = 40.0
const CELL_HALF = CELL_FULL / 2.0

const EDGES = [7, 13, 25, 49, 97, 193, 385, 769]
const CENTERS = [4, 10, 19, 37, 73, 145, 289, 577]

const DIFFS := {
	"Pistol": [13, 15, 20, 25, 30, 30],
	"SMG": [15, 13, 15, 20, 25, 25, 30],
	"Shotgun": [13, 15, 20, 25, 30, 35],
	"Assault Rifle": [17, 16, 15, 13, 15, 20, 25, 30],
	"Sniper Rifle": [30, 25, 25, 20, 15, 16, 17, 20],
	"Bows & Crossbow": [15, 13, 15, 17, 20, 22],
	"Grenade Launcher": [16, 15, 15, 17, 20, 22, 25],
	"Rocket Launcher": [17, 16, 15, 15, 20, 20, 25, 30],
	"SMG (Autofire)": [20, 17, 20, 25, 30],
	"Assault Rifle (Autofire)": [22, 20, 17, 20, 25],
	"Shotgun (Shell)": [13],
	"Grenade / Melee (Throw)": [16, 15, 15],
}

var grid_offset := Vector2(0.0, 0.0)

var line_start := Vector2(0.0, 0.0)
var line_end := Vector2(0.0, 0.0)

@onready var label := %Label


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click"):
		line_start = pixel_to_grid(get_local_mouse_position()).round()
		line_end = line_start
		queue_redraw()

	elif event is InputEventMouseMotion and Input.is_action_pressed("left_click"):
		line_end = pixel_to_grid(get_local_mouse_position()).round()
		queue_redraw()

		var distance := (line_end - line_start).length() * 2.0

		var edge_index := 0
		while edge_index < EDGES.size():
			if distance < EDGES[edge_index]:
				break
			edge_index += 1

		var center_index := 0
		while center_index < CENTERS.size():
			if distance < CENTERS[center_index]:
				break
			center_index += 1

		var factor = 0.0
		if center_index < EDGES.size():
			factor = inverse_lerp(CENTERS[center_index - 1], CENTERS[center_index], distance)

		label.text = ""
		label.text += "Squares: " + str(roundi(distance / 2.0)) + "\n"
		label.text += "Meters / Yards: " + str(roundi(distance)) + "\n"

		for weapon in DIFFS:
			if weapon == "SMG (Autofire)":
				label.text += "\n"

			label.text += "\n" + weapon + ": "

			if edge_index < DIFFS[weapon].size():
				label.text += str(DIFFS[weapon][edge_index])
			else:
				label.text += "00"

			label.text += " | "

			if edge_index == 0:
				label.text += str(DIFFS[weapon][0])
			elif center_index < DIFFS[weapon].size():
				label.text += str(roundi(lerp(DIFFS[weapon][center_index - 1], DIFFS[weapon][center_index], factor)))
			elif edge_index < DIFFS[weapon].size():
				label.text += str(DIFFS[weapon][edge_index])
			else:
				label.text += "00"


func _draw() -> void:
	var points := PackedVector2Array()

	for line in ceili((size.x + 4.0) / CELL_FULL + 1.0):
		points.append(Vector2(line * CELL_FULL + grid_offset.x - CELL_HALF, 0.0))
		points.append(Vector2(line * CELL_FULL + grid_offset.x - CELL_HALF, size.y))

	for line in ceili((size.y + 4.0) / CELL_FULL + 1.0):
		points.append(Vector2(0.0, line * CELL_FULL + grid_offset.y - CELL_HALF))
		points.append(Vector2(size.x, line * CELL_FULL + grid_offset.y - CELL_HALF))

	var start := grid_to_pixel(line_start)
	var end := grid_to_pixel(line_end)

	for center in CENTERS.slice(1):
		draw_circle(start, center * CELL_HALF, Color(0.0, 0.3, 0.0, 1.0), false, 4.0, true)
	draw_multiline(points, Color(0.0, 0.5, 0.0, 1.0), 4.0)
	for distance in EDGES:
		draw_circle(start, distance * CELL_HALF, Color(0.0, 0.7, 0.0, 1.0), false, 4.0, true)

	draw_line(start, end, Color(0.0, 0.9, 0.0, 1.0), 4.0, true)
	draw_circle(start, 8.0, Color(0.0, 0.9, 0.0, 1.0), true, -1.0, true)
	draw_circle(end, 8.0, Color(0.0, 0.9, 0.0, 1.0), true, -1.0, true)


func _on_resized() -> void:
	grid_offset = size.posmod(CELL_FULL * 2.0) / 2.0


func grid_to_pixel(coord: Vector2) -> Vector2:
	return coord * CELL_FULL + grid_offset


func pixel_to_grid(coord: Vector2) -> Vector2:
	return (coord - grid_offset) / CELL_FULL
