extends Control
class_name GarageBackdrop

## Resolution-independent vector hangar backdrop. No imported menu artwork:
## this remains crisp on mobile and can later be adjusted in Godot.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.055, 0.072, 0.079), true)
	# Receding workshop walls and concrete floor.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(w, 0.0),
		Vector2(w * 0.87, h * 0.69), Vector2(w * 0.13, h * 0.69)
	]), Color(0.13, 0.165, 0.16))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, h), Vector2(w, h),
		Vector2(w * 0.87, h * 0.69), Vector2(w * 0.13, h * 0.69)
	]), Color(0.16, 0.17, 0.15))
	for i: int in range(8):
		var x: float = float(i) * w / 7.0
		draw_line(Vector2(x, 0.0), Vector2(x, h * 0.68), Color(0.05, 0.085, 0.087, 0.70), 7.0)
	# Ceiling beams and angled lights.
	for y_ratio: float in [0.06, 0.12, 0.19]:
		draw_line(Vector2(0.0, h * y_ratio), Vector2(w, h * y_ratio),
			Color(0.025, 0.05, 0.055, 0.85), 12.0)
	for x_ratio: float in [0.18, 0.50, 0.82]:
		draw_rect(Rect2(Vector2(w * x_ratio - 58.0, h * 0.095), Vector2(116.0, 7.0)),
			Color(0.77, 0.86, 0.70, 0.70), true)
		draw_rect(Rect2(Vector2(w * x_ratio - 71.0, h * 0.105), Vector2(142.0, 22.0)),
			Color(0.75, 0.84, 0.72, 0.055), true)
	# Ground guide lines and drainage rails.
	for offset: float in [0.19, 0.5, 0.81]:
		draw_line(Vector2(w * offset, h), Vector2(w * (0.5 + (offset - 0.5) * 0.42), h * 0.69),
			Color(0.36, 0.39, 0.30, 0.38), 2.0)
	draw_line(Vector2(0.0, h * 0.78), Vector2(w, h * 0.78), Color(0.43, 0.43, 0.30, 0.24), 4.0)
	# Hazard-stripe edge of the maintenance pit.
	for i: int in range(24):
		var bx: float = float(i) * 43.0
		if bx < w:
			draw_colored_polygon(PackedVector2Array([
				Vector2(bx, h * 0.85), Vector2(bx + 18.0, h * 0.85),
				Vector2(bx + 36.0, h * 0.865), Vector2(bx + 18.0, h * 0.865)
			]), Color(0.77, 0.57, 0.21, 0.30))
	# Darkening ties the UI panels into the physical setting.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.026, 0.031, 0.27), true)
