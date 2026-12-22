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

func configure(available_classes: Dictionary, equipped_id: String) -> void:
	classes = available_classes
	current_class_id = equipped_id
	selected_index = maxi(0, IDS.find(equipped_id))
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func step(direction: int) -> void:
	selected_index = posmod(selected_index + direction, IDS.size())
	queue_redraw()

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
	var w: float = size.x
	var h: float = size.y
	var key: String = IDS[selected_index]
	var tank_class: TankClassDefinition = TankProgressionRegistry.get_tank_class(classes, key)
	var is_equipped: bool = key == current_class_id
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.042, 0.046, 0.25), true)
	draw_line(Vector2(w * 0.08, h * 0.78), Vector2(w * 0.92, h * 0.78),
		Color(0.64, 0.68, 0.48, 0.54), 2.0)
	# Different hull proportions preview the four classes before purchasing.
	var hull_w: float = [214.0, 242.0, 274.0, 302.0][selected_index]
	var hull_h: float = [42.0, 51.0, 59.0, 65.0][selected_index]
	var center: Vector2 = Vector2(w * 0.50, h * 0.54)
	var left: float = center.x - hull_w * 0.5
	var tracks_y: float = center.y + hull_h * 0.38
	var hull_color: Color = Color(0.34, 0.47, 0.36) if is_equipped else Color(0.25, 0.31, 0.33)
	var shadow_color: Color = Color(0.11, 0.16, 0.16)
	draw_rect(Rect2(Vector2(left + 8.0, tracks_y - 1.0), Vector2(hull_w - 16.0, 36.0)),
		Color(0.09, 0.13, 0.13), true)
	for i: int in range(7):
		var wheel_x: float = left + 34.0 + float(i) * (hull_w - 68.0) / 6.0
		draw_circle(Vector2(wheel_x, tracks_y + 16.0), 13.5, Color(0.31, 0.35, 0.32))
		draw_circle(Vector2(wheel_x, tracks_y + 16.0), 7.0, Color(0.12, 0.16, 0.16))
	draw_colored_polygon(PackedVector2Array([
		Vector2(left, center.y + 8.0), Vector2(left + 22.0, center.y - hull_h * 0.6),
		Vector2(left + hull_w - 35.0, center.y - hull_h * 0.54),
		Vector2(left + hull_w, center.y + 3.0),
		Vector2(left + hull_w - 17.0, tracks_y + 9.0),
		Vector2(left + 17.0, tracks_y + 9.0)
	]), hull_color)
	draw_line(Vector2(left + 27.0, center.y - hull_h * 0.34),
		Vector2(left + hull_w - 28.0, center.y - hull_h * 0.27),
		Color(0.66, 0.72, 0.51, 0.51), 3.0)
	var turret_w: float = hull_w * 0.42
	var turret_y: float = center.y - hull_h * 0.83
	draw_colored_polygon(PackedVector2Array([
		Vector2(center.x - turret_w * 0.54, turret_y + 18.0),
		Vector2(center.x - turret_w * 0.36, turret_y - 18.0),
		Vector2(center.x + turret_w * 0.35, turret_y - 18.0),
		Vector2(center.x + turret_w * 0.58, turret_y + 18.0)
	]), hull_color.lightened(0.12))
	draw_line(Vector2(center.x + turret_w * 0.52, turret_y - 3.0),
		Vector2(center.x + turret_w * 0.52 + 77.0, turret_y - 25.0),
		Color(0.24, 0.34, 0.28), 11.0)
	draw_line(Vector2(center.x + turret_w * 0.52, turret_y - 3.0),
		Vector2(center.x + turret_w * 0.52 + 77.0, turret_y - 25.0),
		Color(0.61, 0.70, 0.52), 3.0)
	draw_rect(Rect2(Vector2(center.x - 13.0, turret_y - 14.0), Vector2(26.0, 9.0)), shadow_color, true)
	var font: Font = ThemeDB.fallback_font
	var name_text: String = tank_class.display_name.to_upper()
	var subtext: String = "EQUIPPED • SWIPE TO BROWSE" if is_equipped else "LOCKED PREVIEW • NOT FOR SALE YET"
	draw_string(font, Vector2(20.0, 31.0), name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 23,
		Color(0.93, 0.95, 0.82))
	draw_string(font, Vector2(20.0, 55.0), subtext, HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
		Color(0.75, 0.84, 0.77))
