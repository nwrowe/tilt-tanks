extends RefCounted
class_name TankGarageView

## Campaign garage presentation. Purchases are delegated to the progression
## owner; this view never mutates credits or the tank build directly.
const PREVIEW_UPGRADES: Array[String] = [
	"stabilized_barrel_mk1",
	"reinforced_armor_mk1",
	"wide_tracks_mk1",
	"engine_tune_mk1"
]

static func build_ui(
	layer: CanvasLayer,
	viewport_size: Vector2,
	player_index: int,
	build: TankBuildState,
	classes: Dictionary,
	upgrades: Dictionary,
	crew: Dictionary,
	on_back: Callable,
	on_purchase: Callable = Callable()
) -> Array[Control]:
	var controls: Array[Control] = []
	var background: GarageBackdrop = GarageBackdrop.new()
	background.size = viewport_size
	layer.add_child(background)
	controls.append(background)

	# Only the side instrument racks use panels. The chassis itself is
	# composited directly over the illustrated garage background.
	_add_panel(layer, viewport_size, controls, Vector2(0.150, 0.510),
		Vector2(viewport_size.x * 0.258, viewport_size.y * 0.625))
	_add_panel(layer, viewport_size, controls, Vector2(0.846, 0.510),
		Vector2(viewport_size.x * 0.281, viewport_size.y * 0.625))

	var preview: GarageTankPreview = GarageTankPreview.new()
	preview.name = "GarageCenterTank"
	preview.position = Vector2.ZERO
	preview.size = viewport_size
	preview.configure(classes, build.tank_class_id)
	layer.add_child(preview)
	controls.append(preview)

	_add_label(layer, viewport_size, controls, "FIELD WORKSHOP",
		Vector2(0.48, 0.075), Vector2(450, 52), 30, false)
	_add_credit_badge(layer, viewport_size, controls, build.credits)

	var chassis_class: TankClassDefinition = TankProgressionRegistry.get_tank_class(classes, build.tank_class_id)
	var stats: Dictionary = TankProgressionRegistry.effective_stats(build, classes, upgrades, crew)
	var base_hp: float = float(chassis_class.base_stats.get(TankProgressionRegistry.STAT_MAX_HEALTH, 100.0))
	var improved_hp: float = 100.0 + maxf(0.0, float(stats.get(TankProgressionRegistry.STAT_MAX_HEALTH, base_hp)) - base_hp)
	_add_label(layer, viewport_size, controls, "CHASSIS BAY",
		Vector2(0.150, 0.250), Vector2(viewport_size.x * 0.235, 34), 20, false)
	_add_label(layer, viewport_size, controls, chassis_class.display_name.trim_suffix(" Tank").to_upper(),
		Vector2(0.150, 0.340), Vector2(viewport_size.x * 0.235, 34), 18, false)
	_add_label(layer, viewport_size, controls,
		"COMBAT HP    %.0f" % improved_hp,
		Vector2(0.150, 0.440), Vector2(viewport_size.x * 0.230, 28), 16, false)
	_add_label(layer, viewport_size, controls,
		"ARMOR         %.0f%%" % (100.0 * float(stats.get(TankProgressionRegistry.STAT_DAMAGE_RESIST, 0.0))),
		Vector2(0.150, 0.520), Vector2(viewport_size.x * 0.230, 28), 16, false)
	_add_label(layer, viewport_size, controls,
		"ENGINE      %.2fx" % float(stats.get(TankProgressionRegistry.STAT_ENGINE_POWER, 1.0)),
		Vector2(0.150, 0.600), Vector2(viewport_size.x * 0.230, 28), 16, false)
	_add_label(layer, viewport_size, controls,
		"MODS: %d INSTALLED" % build.installed_upgrade_ids.size(),
		Vector2(0.150, 0.700), Vector2(viewport_size.x * 0.230, 30), 14, false)

	_add_carousel_arrow(layer, viewport_size, controls, "‹",
		Vector2(0.296, 0.55), func() -> void: preview.step(-1))
	_add_carousel_arrow(layer, viewport_size, controls, "›",
		Vector2(0.704, 0.55), func() -> void: preview.step(1))

	_add_label(layer, viewport_size, controls, "UPGRADE BENCH",
		Vector2(0.846, 0.250), Vector2(viewport_size.x * 0.260, 34), 20, false)
	var y_anchor: float = 0.354
	for upgrade_id: String in PREVIEW_UPGRADES:
		var upgrade: TankUpgradeDefinition = TankProgressionRegistry.get_upgrade(upgrades, upgrade_id)
		if upgrade == null:
			continue
		var installed: bool = build.has_upgrade(upgrade_id)
		var supported: bool = CampaignProgressionSession.AVAILABLE_UPGRADES.has(upgrade_id)
		var compatible: bool = TankProgressionRegistry.can_install_upgrade(build, upgrade, classes)
		var available: bool = supported and compatible and build.credits >= upgrade.purchase_cost and on_purchase.is_valid()
		var name: String = upgrade.display_name
		var label_text: String = "%s   %d CR" % [name, upgrade.purchase_cost]
		if installed:
			label_text = "%s   ✓" % name
		elif not supported:
			label_text = "%s   •" % name
		var action: Callable = func() -> void:
			on_purchase.call(upgrade_id)
		_add_button(layer, viewport_size, controls, label_text,
			Vector2(0.846, y_anchor), Vector2(viewport_size.x * 0.259, 43.0),
			action, not available)
		y_anchor += 0.101

	_add_button(layer, viewport_size, controls, "Back",
		Vector2(0.145, 0.920), Vector2(170, 48), on_back, false)
	return controls

static func _add_carousel_arrow(
	layer: CanvasLayer, viewport_size: Vector2, controls: Array[Control],
	caption: String, anchor: Vector2, pressed_action: Callable
) -> void:
	var arrow: Button = Button.new()
	arrow.name = "TankCarouselPrevious" if caption == "‹" else "TankCarouselNext"
	arrow.text = caption
	arrow.size = Vector2(48.0, 68.0)
	arrow.position = _anchored_position(viewport_size, anchor, arrow.size)
	arrow.focus_mode = Control.FOCUS_NONE
	_style_button(arrow)
	arrow.add_theme_font_size_override("font_size", 38)
	arrow.add_theme_color_override("font_color", Color(1.0, 0.80, 0.31))
	arrow.pressed.connect(pressed_action)
	layer.add_child(arrow)
	controls.append(arrow)

static func _add_credit_badge(
	layer: CanvasLayer, viewport_size: Vector2,
	controls: Array[Control], credit_balance: int
) -> void:
	var badge: Panel = Panel.new()
	badge.name = "CreditBadge"
	badge.size = Vector2(198.0, 48.0)
	badge.position = _anchored_position(viewport_size, Vector2(0.79, 0.080), badge.size)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.13, 0.13, 0.97)
	style.border_color = Color(1.0, 0.71, 0.20, 0.93)
	style.set_border_width_all(2)
	style.set_corner_radius_all(22)
	badge.add_theme_stylebox_override("panel", style)
	layer.add_child(badge)
	controls.append(badge)
	var coin: Label = Label.new()
	coin.text = "◆"
	coin.position = Vector2(10, 8)
	coin.size = Vector2(36, 33)
	coin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin.add_theme_color_override("font_color", Color(1.0, 0.78, 0.22))
	coin.add_theme_font_size_override("font_size", 24)
	badge.add_child(coin)
	var amount: Label = Label.new()
	amount.text = "%d CREDITS" % credit_balance
	amount.position = Vector2(43, 11)
	amount.size = Vector2(145, 30)
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	amount.add_theme_font_size_override("font_size", 19)
	amount.add_theme_color_override("font_color", Color(1.0, 0.83, 0.36))
	badge.add_child(amount)

static func _add_panel(
	layer: CanvasLayer, viewport_size: Vector2, controls: Array[Control],
	anchor: Vector2, panel_size: Vector2
) -> void:
	var panel: Panel = Panel.new()
	panel.size = panel_size
	panel.position = _anchored_position(viewport_size, anchor, panel_size)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.081, 0.087, 0.93)
	style.border_color = Color(0.46, 0.56, 0.43, 0.72)
	style.set_border_width_all(2)
	style.set_corner_radius_all(11)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	controls.append(panel)

static func summary_text(
	player_index: int,
	build: TankBuildState,
	classes: Dictionary,
	upgrades: Dictionary,
	crew: Dictionary
) -> String:
	var tank_class: TankClassDefinition = TankProgressionRegistry.get_tank_class(classes, build.tank_class_id)
	var stats: Dictionary = TankProgressionRegistry.effective_stats(build, classes, upgrades, crew)
	var lines: Array[String] = []
	lines.append("Player %d" % (player_index + 1))
	lines.append("Class: %s  (Tier %d)" % [tank_class.display_name.trim_suffix(" Tank"), tank_class.tier])
	lines.append("Credits: %d" % build.credits)
	lines.append("")
	var class_base_hp: float = float(tank_class.base_stats.get(TankProgressionRegistry.STAT_MAX_HEALTH, 100.0))
	var live_hp: float = 100.0 + maxf(0.0, float(stats.get(TankProgressionRegistry.STAT_MAX_HEALTH, class_base_hp)) - class_base_hp)
	lines.append("Combat Health: %.0f" % live_hp)
	lines.append("Armor: %.0f%%" % (100.0 * float(stats.get(TankProgressionRegistry.STAT_DAMAGE_RESIST, 0.0))))
	lines.append("Fire Power: %.2fx" % float(stats.get(TankProgressionRegistry.STAT_FIRE_POWER, 1.0)))
	lines.append("Aim Stability: %.2fx" % float(stats.get(TankProgressionRegistry.STAT_AIM_STABILITY, 1.0)))
	lines.append("Reload: %.2fx" % float(stats.get(TankProgressionRegistry.STAT_RELOAD_SPEED, 1.0)))
	lines.append("Engine: %.2fx" % float(stats.get(TankProgressionRegistry.STAT_ENGINE_POWER, 1.0)))
	lines.append("Tracks: %.2fx" % float(stats.get(TankProgressionRegistry.STAT_TRACK_GRIP, 1.0)))
	lines.append("")
	lines.append("Installed: %s" % _upgrade_summary(build, upgrades))
	return "\n".join(lines)

static func _upgrade_summary(build: TankBuildState, upgrades: Dictionary) -> String:
	if build.installed_upgrade_ids.is_empty():
		return "None"
	var names: Array[String] = []
	for upgrade_id: String in build.installed_upgrade_ids:
		var upgrade: TankUpgradeDefinition = TankProgressionRegistry.get_upgrade(upgrades, upgrade_id)
		if upgrade != null:
			names.append(upgrade.display_name)
	return ", ".join(names) if not names.is_empty() else "None"

static func _add_label(
	layer: CanvasLayer,
	viewport_size: Vector2,
	controls: Array[Control],
	label_text: String,
	anchor: Vector2,
	label_size: Vector2,
	font_size: int,
	multiline: bool
) -> void:
	var label: Label = Label.new()
	label.text = label_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP if multiline else VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if multiline else TextServer.AUTOWRAP_OFF
	label.size = label_size
	label.position = _anchored_position(viewport_size, anchor, label_size)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(label)
	controls.append(label)

static func _add_button(
	layer: CanvasLayer,
	viewport_size: Vector2,
	controls: Array[Control],
	button_text: String,
	anchor: Vector2,
	button_size: Vector2,
	on_pressed: Callable,
	is_disabled: bool
) -> void:
	var button: Button = Button.new()
	button.text = button_text
	button.size = button_size
	button.position = _anchored_position(viewport_size, anchor, button_size)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true
	_style_button(button)
	if not is_disabled and on_pressed.is_valid():
		button.pressed.connect(on_pressed)
	button.disabled = is_disabled
	if is_disabled:
		button.modulate = Color(1.0, 1.0, 1.0, 0.62)
	layer.add_child(button)
	controls.append(button)

static func _anchored_position(viewport_size: Vector2, anchor: Vector2, control_size: Vector2) -> Vector2:
	return Vector2(viewport_size.x * anchor.x - control_size.x * 0.5, viewport_size.y * anchor.y - control_size.y * 0.5)

static func _style_button(button: Button) -> void:
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color(0.08, 0.12, 0.16, 0.88)
	normal.border_color = Color(0.55, 0.82, 0.95, 0.65)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(18)
	var pressed: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.17, 0.28, 0.34, 0.95)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("focus", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_font_size_override("font_size", 17)
