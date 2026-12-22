extends Control
class_name GarageBackdrop

## Retro illustrated workshop. Shapes, light cones and steel highlights scale
## with the game viewport and do not depend on external bitmap artwork.
const STEEL: Color = Color(0.09, 0.15, 0.155)
const GOLD: Color = Color(1.0, 0.74, 0.19)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.045, 0.065, 0.072), true)
	# Ceiling, rear door, structural sidewalls, and old steel roof trusses.
	_quad([Vector2(0, 0), Vector2(w, 0), Vector2(w * 0.86, h * 0.66), Vector2(w * 0.14, h * 0.66)],
		Color(0.13, 0.18, 0.176))
	_quad([Vector2(0, 0), Vector2(w * 0.13, h * 0.13), Vector2(w * 0.13, h * 0.70), Vector2(0, h * 0.84)],
		Color(0.075, 0.117, 0.116))
	_quad([Vector2(w, 0), Vector2(w * 0.87, h * 0.13), Vector2(w * 0.87, h * 0.70), Vector2(w, h * 0.84)],
		Color(0.070, 0.108, 0.11))
	var door: Rect2 = Rect2(Vector2(w * 0.29, h * 0.24), Vector2(w * 0.42, h * 0.45))
	draw_rect(door, Color(0.10, 0.153, 0.155), true)
	for i: int in range(9):
		var py: float = door.position.y + float(i) * door.size.y / 8.0
		draw_line(Vector2(door.position.x, py), Vector2(door.end.x, py),
			Color(0.19, 0.25, 0.235, 0.66) if i % 2 == 0 else Color(0.05, 0.09, 0.09), 3.0)
	draw_rect(door, Color(0.02, 0.065, 0.065, 0.62), false, 7.0)
	for i: int in range(8):
		var x: float = float(i) * w / 7.0
		draw_line(Vector2(x, 0), Vector2(x, h * 0.70), Color(0.04, 0.079, 0.078), 9.0)
		draw_line(Vector2(x + 4, 0), Vector2(x + 4, h * 0.65), Color(0.25, 0.30, 0.27, 0.36), 1.8)
	for ratio: float in [0.06, 0.14, 0.21]:
		draw_line(Vector2(0, h * ratio), Vector2(w, h * ratio),
			Color(0.04, 0.07, 0.075), 16.0)
		draw_line(Vector2(0, h * ratio - 5), Vector2(w, h * ratio - 5),
			Color(0.30, 0.33, 0.29, 0.34), 2.0)
	# Lamp housings with layered light pools. The light is not a uniform wash.
	for ratio: float in [0.18, 0.50, 0.82]:
		var lx: float = w * ratio
		_quad([
			Vector2(lx - 53, h * 0.125), Vector2(lx + 53, h * 0.125),
			Vector2(lx + 194, h * 0.82), Vector2(lx - 194, h * 0.82)
		], Color(1.0, 0.90, 0.51, 0.038))
		_quad([
			Vector2(lx - 53, h * 0.125), Vector2(lx + 53, h * 0.125),
			Vector2(lx + 112, h * 0.67), Vector2(lx - 112, h * 0.67)
		], Color(1.0, 0.92, 0.66, 0.035))
		draw_rect(Rect2(Vector2(lx - 67, h * 0.102), Vector2(134, 14)), Color(0.024, 0.06, 0.07), true)
		draw_rect(Rect2(Vector2(lx - 55, h * 0.12), Vector2(110, 5)), Color(0.98, 0.93, 0.68, 0.97), true)
		draw_line(Vector2(lx - 54, h * 0.13), Vector2(lx + 54, h * 0.13),
			Color(1.0, 0.78, 0.35, 0.43), 3.0)
	# Perspective concrete: softly layered bays, a lit central service pad.
	_quad([Vector2(0, h), Vector2(w, h), Vector2(w * 0.87, h * 0.68), Vector2(w * 0.13, h * 0.68)],
		Color(0.19, 0.21, 0.18))
	_quad([Vector2(w * 0.10, h), Vector2(w * 0.90, h), Vector2(w * 0.71, h * 0.71), Vector2(w * 0.29, h * 0.71)],
		Color(0.27, 0.29, 0.22, 0.67))
	for i: int in range(7):
		var fraction: float = float(i) / 6.0
		draw_line(Vector2(w * fraction, h),
			Vector2(w * (0.5 + (fraction - 0.5) * 0.71), h * 0.69),
			Color(0.055, 0.095, 0.093, 0.55), 2.0)
		draw_line(Vector2(w * fraction + 3, h),
			Vector2(w * (0.5 + (fraction - 0.5) * 0.71) + 3, h * 0.69),
			Color(0.64, 0.60, 0.39, 0.10), 1.0)
	for ratio: float in [0.72, 0.83, 0.955]:
		draw_line(Vector2(0, h * ratio), Vector2(w, h * ratio),
			Color(0.025, 0.056, 0.064, 0.70), 4.0)
		draw_line(Vector2(0, h * ratio - 3), Vector2(w, h * ratio - 3),
			Color(0.48, 0.49, 0.37, 0.22), 1.5)
	# Strong hazard striping on the maintenance-pit edge, with a dark rail.
	draw_rect(Rect2(Vector2(0, h * 0.855), Vector2(w, h * 0.043)),
		Color(0.045, 0.072, 0.075), true)
	for i: int in range(int(w / 38.0) + 1):
		var x: float = float(i) * 38.0
		_quad([
			Vector2(x, h * 0.861), Vector2(x + 19, h * 0.861),
			Vector2(x + 36, h * 0.891), Vector2(x + 17, h * 0.891)
		], Color(0.98, 0.69, 0.16, 0.87))
	draw_line(Vector2(0, h * 0.853), Vector2(w, h * 0.853), Color(0.60, 0.61, 0.48, 0.38), 3.0)
	draw_line(Vector2(0, h * 0.902), Vector2(w, h * 0.902), Color(0.01, 0.035, 0.038), 6.0)
	# Foreground diagonal corner brackets and bolts make the hangar feel built.
	for x: float in [22.0, w - 22.0]:
		draw_circle(Vector2(x, h * 0.19), 6.0, Color(0.08, 0.095, 0.08))
		draw_circle(Vector2(x, h * 0.19), 2.0, GOLD.darkened(0.53))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.013, 0.021, 0.026, 0.16), true)

func _quad(points: Array[Vector2], color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)
