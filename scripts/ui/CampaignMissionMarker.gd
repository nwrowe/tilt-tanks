extends Button
class_name CampaignMissionMarker

## Each mission is an illustrated map point, not a generic numbered tile.
## Keep Button.text as its numeric ID for accessibility and existing tests.
const GOLD: Color = Color(1.0, 0.77, 0.20)
const AMBER: Color = Color(0.94, 0.43, 0.08)
const INK: Color = Color(0.095, 0.12, 0.12)

var mission_index: int = 1
var mission_name: String = ""
var star_count: int = 0
var available: bool = false

func configure(number: int, label_text: String, unlocked: bool, best: int) -> void:
	mission_index = number
	mission_name = label_text
	star_count = clampi(best, 0, 3)
	available = unlocked
	text = str(number)
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_PASS if available else Control.MOUSE_FILTER_IGNORE
	disabled = not available
	var empty_style: StyleBoxEmpty = StyleBoxEmpty.new()
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(state, empty_style)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		add_theme_color_override(state, Color.TRANSPARENT)
	queue_redraw()

func _draw() -> void:
	var center: Vector2 = Vector2(size.x * 0.5, 63.0)
	var col: Color = GOLD if star_count > 0 else Color(0.69, 0.80, 0.61) if available else Color(0.40, 0.47, 0.45)
	var face: Color = Color(0.19, 0.30, 0.28) if available else Color(0.17, 0.22, 0.23)
	draw_circle(center + Vector2(3.0, 6.0), 59.0, Color(0.035, 0.073, 0.075, 0.55))
	draw_circle(center, 55.0, INK)
	draw_circle(center, 52.0, col.darkened(0.40))
	draw_circle(center, 46.0, face)
	draw_arc(center, 49.0, PI * 1.13, PI * 1.87, 35, col.lightened(0.27), 2.5, true)
	draw_arc(center, 48.0, 0.06, PI * 0.85, 35, Color(0.06, 0.11, 0.12, 0.70), 3.0, true)
	_draw_mission_glyph(center, col)
	# Small chapter index coin remains secondary to the mission artwork.
	draw_circle(center + Vector2(43, -40), 16.0, INK)
	draw_circle(center + Vector2(43, -40), 13.0, AMBER if available else col.darkened(0.22))
	var font: Font = ThemeDB.fallback_font
	draw_string(font, center + Vector2(34.0, -34.0), str(mission_index),
		HORIZONTAL_ALIGNMENT_CENTER, 18.0, 17, Color(0.11, 0.13, 0.13))
	var names: PackedStringArray = mission_name.split("\n")
	if names.size() == 1:
		draw_string(font, Vector2(3.0, 139.0), names[0], HORIZONTAL_ALIGNMENT_CENTER,
			size.x - 6.0, 16, Color(0.95, 0.93, 0.81) if available else Color(0.66, 0.72, 0.70))
	else:
		draw_string(font, Vector2(3.0, 132.0), names[0], HORIZONTAL_ALIGNMENT_CENTER,
			size.x - 6.0, 16, Color(0.95, 0.93, 0.81) if available else Color(0.66, 0.72, 0.70))
		draw_string(font, Vector2(3.0, 150.0), names[1], HORIZONTAL_ALIGNMENT_CENTER,
			size.x - 6.0, 16, Color(0.95, 0.93, 0.81) if available else Color(0.66, 0.72, 0.70))
	for i: int in range(3):
		_draw_star(Vector2(size.x * 0.5 + float(i - 1) * 37.0, 173.0), 15.0, i < star_count)

func _draw_star(center: Vector2, radius: float, lit: bool) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in range(10):
		var angle: float = -PI * 0.5 + float(i) * PI / 5.0
		var r: float = radius if i % 2 == 0 else radius * 0.46
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	draw_colored_polygon(points, INK)
	var inside: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		inside.append(center + (point - center) * 0.85)
	draw_colored_polygon(inside, AMBER if lit else Color(0.25, 0.31, 0.32))
	if lit:
		var highlight: PackedVector2Array = PackedVector2Array()
		for point: Vector2 in points:
			highlight.append(center + (point - center) * 0.56 + Vector2(-1.5, -1.5))
		draw_colored_polygon(highlight, GOLD)

func _draw_mission_glyph(c: Vector2, accent: Color) -> void:
	var ink: Color = Color(0.76, 0.80, 0.65) if available else Color(0.48, 0.54, 0.53)
	match mission_index:
		1: # Training: artillery target
			draw_circle(c, 30.0, Color(0.10, 0.21, 0.21))
			draw_arc(c, 28.0, 0, TAU, 40, ink, 3.0, true)
			draw_arc(c, 16.0, 0, TAU, 40, accent, 3.0, true)
			draw_circle(c, 5.0, accent)
			draw_line(c + Vector2(-38, 0), c + Vector2(38, 0), ink, 1.6)
			draw_line(c + Vector2(0, -38), c + Vector2(0, 38), ink, 1.6)
		2: # Ambush: broken ridge with a warning pennant
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-35, 23), c + Vector2(-11, -23),
				c + Vector2(5, 0), c + Vector2(17, -28),
				c + Vector2(36, 23)
			]), ink)
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(5, 0), c + Vector2(17, -28),
				c + Vector2(36, 23), c + Vector2(16, 21)
			]), accent.darkened(0.35))
			draw_line(c + Vector2(0, -8), c + Vector2(0, -37), accent, 3.0)
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -38), c + Vector2(19, -31), c + Vector2(0, -23)
			]), accent)
		3: # Frozen pass: snowflake
			for i: int in range(6):
				var theta: float = TAU * float(i) / 6.0
				var direction: Vector2 = Vector2(cos(theta), sin(theta))
				draw_line(c, c + direction * 33.0, ink, 4.0, true)
				var tip: Vector2 = c + direction * 23.0
				var normal: Vector2 = Vector2(-direction.y, direction.x)
				draw_line(tip, tip - direction * 9.0 + normal * 8.0, accent, 3.0, true)
				draw_line(tip, tip - direction * 9.0 - normal * 8.0, accent, 3.0, true)
		4: # Factory: sawtooth roof and two chimneys
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-34, 26), c + Vector2(-34, -2),
				c + Vector2(-12, 9), c + Vector2(3, -3),
				c + Vector2(20, 8), c + Vector2(33, -5),
				c + Vector2(33, 26)
			]), ink)
			draw_rect(Rect2(c + Vector2(-26, -29), Vector2(8, 30)), accent.darkened(0.12))
			draw_rect(Rect2(c + Vector2(-5, -24), Vector2(8, 28)), accent.darkened(0.12))
			for i: int in range(3):
				draw_rect(Rect2(c + Vector2(-23 + i * 19, 14), Vector2(10, 7)), Color(0.23, 0.31, 0.29))
		5: # Canyon: fractured contour gap
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-33, 27), c + Vector2(-33, -21),
				c + Vector2(-13, -31), c + Vector2(-6, -1), c + Vector2(-17, 27)
			]), ink)
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(12, 27), c + Vector2(2, -4),
				c + Vector2(14, -31), c + Vector2(34, -18), c + Vector2(34, 27)
			]), accent.darkened(0.27))
			draw_line(c + Vector2(-6, -2), c + Vector2(9, 24), accent, 2.0, true)
		6: # Fortress: tower battlements
			draw_rect(Rect2(c + Vector2(-27, -12), Vector2(54, 41)), ink)
			for i: int in range(4):
				draw_rect(Rect2(c + Vector2(-29 + i * 17, -31), Vector2(12, 19)), accent)
			draw_rect(Rect2(c + Vector2(-8, 5), Vector2(16, 24)), Color(0.17, 0.25, 0.25))
