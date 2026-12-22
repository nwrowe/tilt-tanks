extends Control
class_name CampaignWorldArtwork

## Painted oblique terrain atlas. The ground is seen from an elevated camera,
## while cliffs, trees, rock faces, roads and water retain a little side depth.
const INK: Color = Color(0.075, 0.14, 0.145)
const GOLD: Color = Color(1.0, 0.75, 0.21)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	# Overhead ground plane replaces the old dark-blue sky band.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.27, 0.37, 0.31), true)
	for i: int in range(16):
		var t: float = float(i) / 16.0
		var shade: Color = Color(0.15 + t * 0.16, 0.27 + t * 0.15, 0.26 - t * 0.025)
		draw_rect(Rect2(Vector2(0, float(i) * h / 16.0), Vector2(w, h / 16.0 + 2)), shade, true)
	# Broad mesas have a flat crest (from above) and an extruded southern face.
	for idx: int in range(8):
		_draw_mesa(Vector2(170.0 + float(idx) * 288.0, 155.0 + sin(float(idx) * 1.9) * 28.0),
			175.0 + float(idx % 3) * 23.0, 54.0 + float(idx % 2) * 15.0)
	# Distant foothills and forested patches follow the shape of the plateau.
	for idx: int in range(24):
		var x: float = float(idx) * 106.0
		var y: float = 251.0 + sin(float(idx) * 1.31) * 34.0
		_draw_patch(Vector2(x, y), 82.0 + float(idx % 3) * 12.0, 25.0)
	# A river meanders across the bottom of the oblique terrain plane.
	var river: PackedVector2Array = PackedVector2Array([
		Vector2(-50, 415), Vector2(160, 448), Vector2(375, 413),
		Vector2(585, 450), Vector2(770, 430), Vector2(980, 476),
		Vector2(1220, 434), Vector2(1470, 456), Vector2(1740, 422),
		Vector2(1940, 465), Vector2(2260, 430)
	])
	draw_polyline(river, Color(0.10, 0.20, 0.19, 0.94), 58.0, true)
	draw_polyline(river, Color(0.16, 0.34, 0.36), 45.0, true)
	draw_polyline(river, Color(0.23, 0.43, 0.45), 25.0, true)
	var river_light: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in river:
		river_light.append(p + Vector2(0.0, -7.0))
	draw_polyline(river_light, Color(0.45, 0.62, 0.61, 0.53), 3.0, true)
	# High and low forest density gives depth without procedural noise.
	for idx: int in range(39):
		var fx: float = 24.0 + float(idx) * 59.0
		var fy: float = 290.0 + sin(float(idx) * 3.39) * 44.0 + float(idx % 4) * 11.0
		_draw_tree(Vector2(fx, fy), 0.78 + float(idx % 3) * 0.12)
	for idx: int in range(14):
		var rx: float = 84.0 + float(idx) * 164.0
		var ry: float = 374.0 + sin(float(idx) * 1.71) * 17.0
		_draw_boulder(Vector2(rx, ry), 0.7 + float(idx % 3) * 0.16)
	# Fine contours suggest ridges of different heights and surface strata.
	for idx: int in range(10):
		var x: float = 74.0 + float(idx) * 220.0
		draw_line(Vector2(x - 66.0, 212.0 + float(idx % 3) * 16.0),
			Vector2(x + 53.0, 201.0 + float(idx % 3) * 16.0),
			Color(0.70, 0.75, 0.60, 0.14), 1.5, true)
	# Thin warm border, instead of a giant title/header panel.
	draw_line(Vector2(0, 12), Vector2(w, 12), GOLD.darkened(0.4), 2.0, true)
	draw_line(Vector2(0, h - 11), Vector2(w, h - 11), GOLD.darkened(0.6), 2.0, true)

func _draw_mesa(center: Vector2, width: float, depth: float) -> void:
	var left: Vector2 = center + Vector2(-width * 0.57, 4.0)
	var upper: PackedVector2Array = PackedVector2Array([
		left, center + Vector2(-width * 0.39, -depth * 0.60),
		center + Vector2(width * 0.31, -depth * 0.72),
		center + Vector2(width * 0.58, -depth * 0.12),
		center + Vector2(width * 0.35, depth * 0.30),
		center + Vector2(-width * 0.31, depth * 0.36)
	])
	var face: PackedVector2Array = PackedVector2Array([
		upper[5], upper[4], upper[4] + Vector2(-13, 36),
		upper[5] + Vector2(-17, 30)
	])
	draw_colored_polygon(face, Color(0.22, 0.28, 0.27))
	draw_colored_polygon(upper, Color(0.39, 0.47, 0.40))
	draw_colored_polygon(PackedVector2Array([
		upper[0], upper[1], upper[2], center + Vector2(-4, -depth * 0.34)
	]), Color(0.52, 0.56, 0.46, 0.55))
	draw_polyline(PackedVector2Array([upper[5], upper[4], upper[3]]),
		Color(0.09, 0.17, 0.16, 0.58), 4.0, true)
	draw_line(upper[1], upper[2], Color(0.72, 0.71, 0.57, 0.30), 2.0, true)

func _draw_patch(center: Vector2, width: float, depth: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-width, 9), center + Vector2(-width * 0.3, -depth),
		center + Vector2(width * 0.65, -depth * 0.5),
		center + Vector2(width, 10), center + Vector2(0, depth)
	]), Color(0.19, 0.32, 0.24, 0.32))

func _draw_tree(center: Vector2, scale_factor: float) -> void:
	var height: float = 25.0 * scale_factor
	var half: float = 15.0 * scale_factor
	draw_ellipse_shadow(center, half * 0.88)
	draw_line(center + Vector2(0, 6), center + Vector2(0, -height * 0.45),
		Color(0.14, 0.18, 0.12), 4.0)
	var canopy: PackedVector2Array = PackedVector2Array([
		center + Vector2(0, -height),
		center + Vector2(-half * 0.7, -height * 0.27),
		center + Vector2(-half * 1.04, -height * 0.04),
		center + Vector2(half, -height * 0.04),
		center + Vector2(half * 0.64, -height * 0.33)
	])
	draw_colored_polygon(canopy, Color(0.09, 0.27, 0.20))
	draw_colored_polygon(PackedVector2Array([
		canopy[0], canopy[1], center + Vector2(0, -height * 0.10)
	]), Color(0.24, 0.40, 0.27))
	draw_line(center + Vector2(0, -height * 0.75), center + Vector2(0, -height * 0.12),
		Color(0.41, 0.52, 0.34, 0.40), 1.1)

func draw_ellipse_shadow(center: Vector2, radius: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-radius, 1), center + Vector2(-radius * 0.45, -4),
		center + Vector2(radius * 0.7, -4), center + Vector2(radius, 1),
		center + Vector2(0, 5)
	]), Color(0.075, 0.16, 0.14, 0.38))

func _draw_boulder(center: Vector2, scale_factor: float) -> void:
	var r: float = 24.0 * scale_factor
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-r, r * 0.4), center + Vector2(-r * 0.6, -r * 0.57),
		center + Vector2(r * 0.36, -r * 0.72),
		center + Vector2(r, r * 0.3), center + Vector2(0, r * 0.8)
	]), Color(0.27, 0.32, 0.31))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-r, r * 0.4), center + Vector2(-r * 0.6, -r * 0.57),
		center + Vector2(r * 0.36, -r * 0.72), center + Vector2(-r * 0.1, r * 0.08)
	]), Color(0.52, 0.53, 0.45))
