extends Control
class_name GarageTankPreview

## A swipable visual tank selector. Chassis beyond Scout are previews only
## until the class purchase / ownership rules are implemented.
const IDS: Array[String] = ["scout", "medium", "heavy", "siege"]
var selected_index: int = 0
var classes: Dictionary = {}
var current_class_id: String = "scout"
var drag_distance: float = 0.0
var touching: bool = false
const SLIDE_SECONDS: float = 0.38
var outgoing_index: int = -1
var slide_fraction: float = 1.0
var slide_direction: int = 1

func configure(available_classes: Dictionary, equipped_id: String) -> void:
	classes = available_classes
	current_class_id = equipped_id
	selected_index = maxi(0, IDS.find(equipped_id))
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func step(direction: int) -> void:
	if direction == 0:
		return
	# Persist selected_index immediately (for label and ownership logic)
	# while retaining the outgoing frame until the slide finishes.
	outgoing_index = selected_index
	slide_direction = 1 if direction > 0 else -1
	selected_index = posmod(selected_index + direction, IDS.size())
	slide_fraction = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	if outgoing_index < 0:
		return
	slide_fraction = minf(1.0, slide_fraction + delta / SLIDE_SECONDS)
	if slide_fraction >= 1.0:
		outgoing_index = -1
	queue_redraw()

func _slide_ease(value: float) -> float:
	var t: float = clampf(value, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not (event as InputEventScreenTouch).pressed:
			_commit_drag()
		else:
			touching = true
			drag_distance = 0.0
	elif event is InputEventScreenDrag and touching:
		drag_distance += (event as InputEventScreenDrag).relative.x
		accept_event()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if (event as InputEventMouseButton).pressed:
			touching = true
			drag_distance = 0.0
		else:
			_commit_drag()
	elif event is InputEventMouseMotion and touching:
		drag_distance += (event as InputEventMouseMotion).relative.x

func _commit_drag() -> void:
	if absf(drag_distance) > 46.0:
		step(-1 if drag_distance < 0.0 else 1)
	touching = false
	drag_distance = 0.0

func _draw() -> void:
	if outgoing_index >= 0:
		var eased: float = _slide_ease(slide_fraction)
		var distance: float = size.x * 0.58
		_draw_chassis(outgoing_index, -float(slide_direction) * distance * eased)
		_draw_chassis(selected_index, float(slide_direction) * distance * (1.0 - eased))
	else:
		_draw_chassis(selected_index, 0.0)

func _draw_chassis(chassis_index: int, x_offset: float) -> void:
	draw_set_transform(Vector2(x_offset, 0.0))
	var w: float = size.x
	var h: float = size.y
	var equipped: bool = IDS[chassis_index] == current_class_id
	var font: Font = ThemeDB.fallback_font
	if not equipped:
		# No silhouette or chassis name appears before unlocking.
		draw_circle(Vector2(w * 0.50, h * 0.54), 67.0, Color(0.02, 0.055, 0.060, 0.48))
		draw_arc(Vector2(w * 0.50, h * 0.54), 66.0, 0.3, TAU - 0.3,
			70, Color(0.37, 0.43, 0.39, 0.60), 2.0, true)
		draw_string(font, Vector2(w * 0.5 - 53.0, h * 0.54 + 31.0), "?",
			HORIZONTAL_ALIGNMENT_CENTER, 106.0, 95, Color(0.97, 0.78, 0.27))
		draw_set_transform(Vector2.ZERO)
		return

	# Original Scout artwork remains, now standing directly on the workshop
	# concrete rather than floating inside a dark display window.
	draw_string(font, Vector2(w * 0.5 - 94.0, h * 0.815), "SCOUT",
		HORIZONTAL_ALIGNMENT_CENTER, 188.0, 25, Color(1.0, 0.83, 0.42))
	var center: Vector2 = Vector2(w * 0.50, h * 0.575)
	var width: float = minf(w * 0.36, 318.0)
	var left: float = center.x - width * 0.5
	var track_y: float = center.y + 23.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(left - 13, track_y + 34), Vector2(left + width + 23, track_y + 34),
		Vector2(left + width + 12, track_y + 48), Vector2(left + 12, track_y + 48)
	]), Color(0.012, 0.032, 0.034, 0.57))
	# Tread band and individually readable roadwheels.
	draw_rect(Rect2(Vector2(left + 4, track_y - 1), Vector2(width - 4, 36)),
		Color(0.055, 0.078, 0.069), true)
	draw_rect(Rect2(Vector2(left + 11, track_y + 4), Vector2(width - 19, 27)),
		Color(0.17, 0.205, 0.16), true)
	for n: int in range(13):
		var tx: float = left + 10 + float(n) * (width - 20) / 12.0
		draw_line(Vector2(tx, track_y), Vector2(tx - 5, track_y + 33),
			Color(0.027, 0.056, 0.051, 0.70), 3.0)
	for n: int in range(7):
		var wx: float = left + 29.0 + float(n) * (width - 58.0) / 6.0
		var wheel: Vector2 = Vector2(wx, track_y + 17)
		draw_circle(wheel + Vector2(1, 1.5), 15.0, Color(0.03, 0.055, 0.048))
		draw_circle(wheel, 12.7, Color(0.34, 0.38, 0.30))
		draw_circle(wheel + Vector2(-2, -2), 9.7, Color(0.47, 0.49, 0.36))
		draw_circle(wheel, 5.5, Color(0.085, 0.13, 0.105))
		draw_circle(wheel + Vector2(-1.5, -1.4), 2.4, Color(0.73, 0.71, 0.48))
	# Hull silhouette, undercut and dark lower bevel.
	draw_colored_polygon(PackedVector2Array([
		Vector2(left - 3, center.y + 8), Vector2(left + 24, center.y - 23),
		Vector2(left + width - 37, center.y - 26),
		Vector2(left + width + 10, center.y + 3),
		Vector2(left + width - 12, track_y + 13), Vector2(left + 17, track_y + 13)
	]), Color(0.11, 0.23, 0.17))
	draw_colored_polygon(PackedVector2Array([
		Vector2(left + 6, center.y + 2), Vector2(left + 28, center.y - 21),
		Vector2(left + width - 43, center.y - 22),
		Vector2(left + width - 15, center.y + 3),
		Vector2(left + width - 32, track_y + 1), Vector2(left + 15, track_y + 1)
	]), Color(0.33, 0.46, 0.33))
	draw_colored_polygon(PackedVector2Array([
		Vector2(left + 24, center.y - 23), Vector2(left + width - 43, center.y - 23),
		Vector2(left + width - 65, center.y - 9), Vector2(left + 12, center.y - 4)
	]), Color(0.56, 0.61, 0.42, 0.78))
	draw_colored_polygon(PackedVector2Array([
		Vector2(left + width - 66, center.y - 7),
		Vector2(left + width - 40, center.y - 24),
		Vector2(left + width - 13, center.y + 4),
		Vector2(left + width - 31, track_y + 1)
	]), Color(0.13, 0.27, 0.20, 0.91))
	draw_line(Vector2(left + 24, center.y - 15), Vector2(left + width - 39, center.y - 15),
		Color(0.81, 0.77, 0.47, 0.47), 2.0, true)
	for n: int in range(5):
		var bx: float = left + 37.0 + float(n) * (width - 77.0) / 4.0
		draw_circle(Vector2(bx, center.y + 1.0), 2.1, Color(0.12, 0.20, 0.15))
		draw_circle(Vector2(bx - 0.65, center.y + 0.25), 0.9, Color(0.83, 0.81, 0.51))
	# Turret, roof panels, hatch, and long elevated barrel.
	var turret_y: float = center.y - 35.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(center.x - 56, turret_y + 18), Vector2(center.x - 39, turret_y - 17),
		Vector2(center.x + 30, turret_y - 19), Vector2(center.x + 56, turret_y + 16)
	]), Color(0.13, 0.28, 0.21))
	draw_colored_polygon(PackedVector2Array([
		Vector2(center.x - 51, turret_y + 11), Vector2(center.x - 36, turret_y - 16),
		Vector2(center.x + 23, turret_y - 17), Vector2(center.x + 46, turret_y + 11)
	]), Color(0.40, 0.52, 0.36))
	draw_colored_polygon(PackedVector2Array([
		Vector2(center.x - 36, turret_y - 16), Vector2(center.x + 23, turret_y - 17),
		Vector2(center.x + 8, turret_y - 8), Vector2(center.x - 43, turret_y - 7)
	]), Color(0.62, 0.65, 0.44, 0.74))
	draw_line(Vector2(center.x + 40, turret_y - 3), Vector2(center.x + 120, turret_y - 31),
		Color(0.09, 0.17, 0.14), 14.0, true)
	draw_line(Vector2(center.x + 40, turret_y - 6), Vector2(center.x + 118, turret_y - 33),
		Color(0.51, 0.58, 0.38), 6.5, true)
	draw_line(Vector2(center.x + 103, turret_y - 30), Vector2(center.x + 119, turret_y - 35),
		Color(0.22, 0.29, 0.21), 9.0, true)
	draw_circle(Vector2(center.x - 8, turret_y - 16), 9.5, Color(0.20, 0.29, 0.24))
	draw_line(Vector2(center.x - 17, turret_y - 18), Vector2(center.x + 1, turret_y - 18),
		Color(0.81, 0.75, 0.46, 0.44), 2.0)
	draw_line(Vector2(center.x - 10, turret_y - 23), Vector2(center.x - 16, turret_y - 45),
		Color(0.15, 0.26, 0.22), 2.0)
	draw_circle(Vector2(center.x - 16, turret_y - 45), 2.5, Color(0.99, 0.74, 0.22))
	draw_set_transform(Vector2.ZERO)
