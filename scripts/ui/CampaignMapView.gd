extends ScrollContainer
class_name CampaignMapView

## Self-contained visual map and drag handler. The root only supplies a
## level-selection callback; this view does not start matches or own campaign saves.
const MAP_BG_PATH: String = "res://assets/menu/campaign_map_background_wide.png"
const MAP_SIZE: Vector2 = Vector2(2200.0, 540.0)

var level_selected: Callable
var dragging: bool = false
var best_stars: Dictionary = {}

func configure(
	viewport_size: Vector2, on_level_selected: Callable,
	highest_unlocked_level: int = 1, earned_stars: Dictionary = {}
) -> void:
	level_selected = on_level_selected
	best_stars = earned_stars.duplicate()
	position = Vector2.ZERO
	size = viewport_size
	custom_minimum_size = viewport_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(handle_scroll_input)

	var map_root: Control = Control.new()
	map_root.custom_minimum_size = MAP_SIZE
	map_root.size = MAP_SIZE
	map_root.mouse_filter = Control.MOUSE_FILTER_PASS
	map_root.gui_input.connect(handle_scroll_input)
	add_child(map_root)

	_add_campaign_map_background(map_root)
	_add_world_label(map_root, "WORLD 01    /    THE FRONTIER", Vector2(70.0, 136.0), 27)
	_add_world_label(map_root, "THE ROAD TO THE FORTRESS  •  6 MISSION OUTPOSTS", Vector2(72.0, 176.0), 15)
	_add_world_label(map_root, "SWIPE TO FOLLOW THE FRONT LINE", Vector2(1600.0, 150.0), 18)
	_add_campaign_route_segment(map_root, Vector2(175.0, 342.0), Vector2(500.0, 312.0))
	_add_campaign_route_segment(map_root, Vector2(500.0, 312.0), Vector2(825.0, 365.0))
	_add_campaign_route_segment(map_root, Vector2(825.0, 365.0), Vector2(1185.0, 295.0))
	_add_campaign_route_segment(map_root, Vector2(1185.0, 295.0), Vector2(1545.0, 350.0))
	_add_campaign_route_segment(map_root, Vector2(1545.0, 350.0), Vector2(1900.0, 270.0))
	_add_campaign_level_node(map_root, 1, "Training\nGrounds", Vector2(175.0, 342.0), true)
	_add_campaign_level_node(map_root, 2, "Ridge\nAmbush", Vector2(500.0, 312.0), highest_unlocked_level >= 2)
	_add_campaign_level_node(map_root, 3, "Frozen\nPass", Vector2(825.0, 365.0), false)
	_add_campaign_level_node(map_root, 4, "Factory\nSiege", Vector2(1185.0, 295.0), false)
	_add_campaign_level_node(map_root, 5, "Canyon\nRun", Vector2(1545.0, 350.0), false)
	_add_campaign_level_node(map_root, 6, "Final\nFortress", Vector2(1900.0, 270.0), false)
	_add_world_label(map_root, "★ EARNED      ☆ NOT YET EARNED      •      REPLAY TO IMPROVE YOUR RECORD",
		Vector2(75.0, 460.0), 16)

func handle_scroll_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		scroll_by(-drag.relative.x)
		accept_event()
	elif event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		dragging = touch.pressed
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			dragging = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			scroll_by(-90.0)
			accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			scroll_by(90.0)
			accept_event()
	elif event is InputEventMouseMotion and dragging:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			scroll_by(-motion.relative.x)
			accept_event()
		else:
			dragging = false

func scroll_by(delta_x: float) -> void:
	var max_scroll: int = maxi(0, int(MAP_SIZE.x - size.x))
	scroll_horizontal = clampi(scroll_horizontal + int(round(delta_x)), 0, max_scroll)

func _add_campaign_map_background(parent: Control) -> void:
	if ResourceLoader.exists(MAP_BG_PATH):
		var texture_rect: TextureRect = TextureRect.new()
		texture_rect.texture = load(MAP_BG_PATH) as Texture2D
		texture_rect.position = Vector2.ZERO
		texture_rect.size = MAP_SIZE
		texture_rect.stretch_mode = TextureRect.STRETCH_SCALE
		texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(texture_rect)
		return

	_add_map_color_band(parent, Color(0.08, 0.12, 0.24, 1.0), 0.0, 185.0)
	_add_map_color_band(parent, Color(0.12, 0.20, 0.32, 1.0), 185.0, 155.0)
	_add_map_color_band(parent, Color(0.20, 0.34, 0.18, 1.0), 340.0, 200.0)
	_add_campaign_mountain(parent, Vector2(120.0, 270.0), 180.0, 96.0)
	_add_campaign_mountain(parent, Vector2(420.0, 260.0), 230.0, 130.0)
	_add_campaign_mountain(parent, Vector2(760.0, 282.0), 210.0, 106.0)
	_add_campaign_mountain(parent, Vector2(1110.0, 250.0), 270.0, 148.0)
	_add_campaign_mountain(parent, Vector2(1510.0, 286.0), 250.0, 118.0)
	_add_campaign_mountain(parent, Vector2(1910.0, 246.0), 285.0, 150.0)
	# Layered river, wooded hills, and settlement markers. Everything is
	# editable vector geometry and scales cleanly without a background PNG.
	var river_edge: Line2D = Line2D.new()
	river_edge.width = 44.0
	river_edge.default_color = Color(0.13, 0.27, 0.33, 0.95)
	for point: Vector2 in [
		Vector2(0.0, 412.0), Vector2(240.0, 443.0), Vector2(460.0, 400.0),
		Vector2(705.0, 426.0), Vector2(960.0, 470.0), Vector2(1250.0, 414.0),
		Vector2(1540.0, 462.0), Vector2(1860.0, 422.0), Vector2(2200.0, 467.0)
	]:
		river_edge.add_point(point)
	parent.add_child(river_edge)
	var river_glint: Line2D = Line2D.new()
	river_glint.width = 7.0
	river_glint.default_color = Color(0.46, 0.65, 0.69, 0.55)
	for point: Vector2 in river_edge.points:
		river_glint.add_point(point + Vector2(0.0, -8.0))
	parent.add_child(river_glint)
	for location: Vector2 in [
		Vector2(60, 320), Vector2(112, 308), Vector2(260, 286),
		Vector2(360, 335), Vector2(600, 300), Vector2(705, 350),
		Vector2(960, 306), Vector2(1040, 351), Vector2(1300, 328),
		Vector2(1432, 307), Vector2(1735, 325), Vector2(2110, 334)
	]:
		_add_pine(parent, location)
	for location: Vector2 in [Vector2(286, 385), Vector2(650, 385), Vector2(1360, 396), Vector2(1735, 409)]:
		_add_rock(parent, location)

func _add_world_label(parent: Control, label_text: String, at: Vector2, font_size: int) -> void:
	var label: Label = Label.new()
	label.text = label_text
	label.position = at
	label.size = Vector2(930.0, 46.0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.93, 0.91, 0.75, 0.96))
	label.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.04, 0.85))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	parent.add_child(label)

func _add_pine(parent: Control, point: Vector2) -> void:
	var trunk: Line2D = Line2D.new()
	trunk.width = 4.0
	trunk.default_color = Color(0.17, 0.18, 0.12)
	trunk.add_point(point + Vector2(0, 4))
	trunk.add_point(point + Vector2(0, 29))
	parent.add_child(trunk)
	var tree: Polygon2D = Polygon2D.new()
	tree.polygon = PackedVector2Array([
		point + Vector2(0, -38), point + Vector2(-22, 5),
		point + Vector2(-12, 2), point + Vector2(-31, 20),
		point + Vector2(29, 20), point + Vector2(12, 2),
		point + Vector2(22, 5)
	])
	tree.color = Color(0.11, 0.29, 0.23, 0.92)
	parent.add_child(tree)

func _add_rock(parent: Control, point: Vector2) -> void:
	var rock: Polygon2D = Polygon2D.new()
	rock.polygon = PackedVector2Array([
		point + Vector2(-30, 14), point + Vector2(-12, -15),
		point + Vector2(12, -22), point + Vector2(34, 12)
	])
	rock.color = Color(0.35, 0.38, 0.33, 0.85)
	parent.add_child(rock)

func _add_map_color_band(parent: Control, color: Color, y: float, height: float) -> void:
	var band: ColorRect = ColorRect.new()
	band.color = color
	band.position = Vector2(0.0, y)
	band.size = Vector2(MAP_SIZE.x, height)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(band)

func _add_campaign_mountain(parent: Control, center: Vector2, width: float, height: float) -> void:
	var mountain: Polygon2D = Polygon2D.new()
	mountain.polygon = PackedVector2Array([
		center + Vector2(-width * 0.50, height * 0.55),
		center + Vector2(-width * 0.20, -height * 0.35),
		center + Vector2(0.0, -height * 0.55),
		center + Vector2(width * 0.28, -height * 0.22),
		center + Vector2(width * 0.55, height * 0.55)
	])
	mountain.color = Color(0.14, 0.13, 0.22, 0.92)
	parent.add_child(mountain)

func _add_campaign_route_segment(parent: Control, start: Vector2, finish: Vector2) -> void:
	var route: Line2D = Line2D.new()
	route.width = 9.0
	route.default_color = Color(0.92, 0.75, 0.38, 0.90)
	route.add_point(start)
	route.add_point(start.lerp(finish, 0.32) + Vector2(0.0, -35.0))
	route.add_point(start.lerp(finish, 0.66) + Vector2(0.0, 28.0))
	route.add_point(finish)
	parent.add_child(route)

func _add_campaign_level_node(parent: Control, level_index: int, label_text: String, center: Vector2, unlocked: bool) -> void:
	var button: Button = Button.new()
	var star_count: int = clampi(int(best_stars.get(str(level_index), 0)), 0, 3)
	var rating: String = "★".repeat(star_count) + "☆".repeat(3 - star_count)
	button.text = "%d\n%s\n%s" % [level_index, label_text, rating if star_count > 0 else "LOCKED" if not unlocked else "NEW"]
	button.position = center - Vector2(58.0, 57.0)
	button.size = Vector2(116.0, 114.0)
	button.focus_mode = Control.FOCUS_NONE
	button.disabled = not unlocked
	button.mouse_filter = Control.MOUSE_FILTER_PASS if unlocked else Control.MOUSE_FILTER_IGNORE
	_style_campaign_level_button(button, unlocked, star_count > 0)
	parent.add_child(button)
	if unlocked:
		button.pressed.connect(func() -> void:
			level_selected.call(level_index)
		)

func _style_campaign_level_button(button: Button, unlocked: bool, completed: bool = false) -> void:
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color(0.28, 0.27, 0.13, 0.96) if completed else Color(0.12, 0.29, 0.24, 0.96) if unlocked else Color(0.13, 0.15, 0.17, 0.88)
	normal.border_color = Color(0.99, 0.83, 0.34, 0.96) if completed else Color(0.72, 0.87, 0.64, 0.85) if unlocked else Color(0.55, 0.61, 0.61, 0.53)
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(22)
	var pressed: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.20, 0.48, 0.28, 0.98)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("focus", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color.WHITE if unlocked else Color(0.82, 0.82, 0.86, 0.75))
	button.add_theme_font_size_override("font_size", 15)
