extends Control
class_name CampaignStarHud

## Small, non-interactive live campaign score forecast. It never grants rewards.
## The one-star baseline assumes the player wins this instant.
const GOLD: Color = Color(1.0, 0.76, 0.20)
const AMBER: Color = Color(0.95, 0.45, 0.08)
const DIM: Color = Color(0.23, 0.26, 0.27)
const OUTLINE: Color = Color(0.12, 0.095, 0.045)

var projected_stars: int = 3
var elapsed_seconds: float = 0.0
var target_seconds: float = 120.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_projection(stars: int, elapsed: float, time_target: float) -> void:
	var new_stars: int = clampi(stars, 1, 3)
	if projected_stars != new_stars or int(elapsed) != int(elapsed_seconds) or target_seconds != time_target:
		projected_stars = new_stars
		elapsed_seconds = elapsed
		target_seconds = time_target
		queue_redraw()

func _draw() -> void:
	var bounds: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(bounds.grow(1.0), Color(0.01, 0.025, 0.031, 0.55), true)
	draw_rect(bounds, Color(0.53, 0.45, 0.24, 0.42), false, 1.5)
	var left: float = 16.0
	var cy: float = size.y * 0.51
	for i: int in range(3):
		_draw_star(Vector2(left + 23.0 + float(i) * 43.0, cy), 19.0, i < projected_stars)
	var seconds: int = maxi(0, ceili(elapsed_seconds))
	var clock: String = "%02d:%02d" % [seconds / 60, seconds % 60]
	var font: Font = ThemeDB.fallback_font
	var time_color: Color = Color(1.0, 0.64, 0.26) if elapsed_seconds > target_seconds else Color(0.93, 0.92, 0.79)
	draw_string(font, Vector2(size.x - 152.0, 34.0), clock, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, time_color)
	draw_string(font, Vector2(size.x - 152.0, 56.0), "TARGET %02d:%02d" % [
		int(target_seconds) / 60, int(target_seconds) % 60
	], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.75, 0.76, 0.67))

func _draw_star(center: Vector2, radius: float, earned: bool) -> void:
	var outer: PackedVector2Array = PackedVector2Array()
	var glint: PackedVector2Array = PackedVector2Array()
	for point_index: int in range(10):
		var r: float = radius if point_index % 2 == 0 else radius * 0.45
		var theta: float = -PI * 0.5 + float(point_index) * PI / 5.0
		outer.append(center + Vector2(cos(theta), sin(theta)) * r)
		glint.append(center + Vector2(cos(theta), sin(theta)) * r * 0.62 + Vector2(-2.0, -2.0))
	draw_colored_polygon(outer, OUTLINE)
	if earned:
		var inset: PackedVector2Array = PackedVector2Array()
		for point: Vector2 in outer:
			inset.append(center + (point - center) * 0.87)
		draw_colored_polygon(inset, AMBER)
		draw_colored_polygon(glint, GOLD)
	else:
		var inset: PackedVector2Array = PackedVector2Array()
		for point: Vector2 in outer:
			inset.append(center + (point - center) * 0.85)
		draw_colored_polygon(inset, DIM)
		draw_polyline(outer, Color(0.50, 0.49, 0.39), 1.7, true)
