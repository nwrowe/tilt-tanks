extends SceneTree
## First campaign vertical-slice regression: rewards, save, workshop, live match.
const TEST_SAVE_PATH: String = "user://tilt_tanks_campaign_ci_test.json"
const TEST_LEGACY_PATH: String = "user://tilt_tanks_campaign_legacy_ci_test.json"

var checks: int = 0
var failures: Array[String] = []

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	_clear_test_save()
	_check(CampaignProgressionSession.evaluate_stars(100, 100) == 3,
		"full starting HP earns three stars")
	_check(CampaignProgressionSession.evaluate_stars(99, 100) == 2,
		"any damage prevents a perfect three-star clear")
	_check(CampaignProgressionSession.evaluate_stars(50, 100) == 2,
		"exactly half HP earns two stars")
	_check(CampaignProgressionSession.evaluate_stars(49, 100) == 1,
		"less than half HP earns one star")
	_check(CampaignProgressionSession.evaluate_stars(1, 100) == 1,
		"winning with one HP still earns one star")
	_check(CampaignProgressionSession.evaluate_stars(0, 100) == 0,
		"a destroyed tank does not qualify for stars")
	_check(CampaignProgressionSession.evaluate_stars(59, 118) == 2,
		"armor-enhanced HP uses the upgraded full-health baseline")
	var classes: Dictionary = TankProgressionRegistry.build_default_tank_classes()
	var upgrades: Dictionary = TankProgressionRegistry.build_default_upgrades()
	var progress: CampaignProgressionSession = CampaignProgressionSession.new()
	progress.storage_path = TEST_SAVE_PATH

	_check(progress.can_play(1) and not progress.can_play(2), "only Training Grounds is initially open")
	_check(not progress.begin_level(2), "locked mission cannot start")
	_check(progress.award_active_win() == 0, "no reward without a mission")
	_check(not progress.purchase_upgrade("reinforced_armor_mk1", classes, upgrades), "insufficient credits prevent purchase")
	_check(progress.begin_level(1), "Training Grounds starts")
	_check(progress.award_active_win() == CampaignProgressionSession.TRAINING_REWARD, "first victory awards credits")
	_check(progress.award_active_win() == 0, "replaying at the same stars cannot duplicate rewards")
	_check(progress.stars_for_level(1) == 1, "first victory is recorded as one star")
	_check(progress.can_play(2), "Training Grounds completion unlocks Ridge Ambush")
	_check(progress.purchase_upgrade("reinforced_armor_mk1", classes, upgrades), "player can buy reinforced armor")
	_check(progress.build.has_upgrade("reinforced_armor_mk1"), "armor is installed")
	_check(progress.build.credits == 40, "purchase deducts the correct price")
	_check(progress.begin_level(1), "cleared mission can be replayed")
	_check(progress.award_active_win(3) == 180, "higher replay rating pays only the unclaimed star difference")
	_check(progress.award_active_win(2) == 0, "lower replay rating cannot lower record or pay again")
	_check(progress.stars_for_level(1) == 3, "replay best stars are retained")
	_check(progress.build.credits == 220, "replay upgrade adds only unclaimed credits")
	_check(not progress.purchase_upgrade("reinforced_armor_mk1", classes, upgrades), "a slot cannot buy the same armor twice")
	_check(not progress.purchase_upgrade("cope_cage_mk1", classes, upgrades), "future upgrades cannot be bought early")
	_check(progress.save_progress(), "campaign is saved")

	var restored: CampaignProgressionSession = CampaignProgressionSession.new()
	restored.storage_path = TEST_SAVE_PATH
	_check(restored.load_progress(), "campaign reloads from disk")
	_check(restored.can_play(2) and restored.completed_levels.has(1), "mission unlock and completion survive restart")
	_check(restored.build.has_upgrade("reinforced_armor_mk1") and restored.build.credits == 220,
		"owned armor and accumulated credits survive restart")
	_check(restored.stars_for_level(1) == 3, "three-star rating persists across restarts")
	_test_legacy_save_migration()

	var scene: PackedScene = load("res://scenes/Main.tscn") as PackedScene
	_check(scene != null, "active scene is available")
	if scene == null:
		_finish()
		return
	var game: Node2D = scene.instantiate() as Node2D
	_check(game != null, "active scene instantiates")
	if game == null:
		_finish()
		return
	var live_profile: CampaignProgressionSession = game.get("campaign_progression") as CampaignProgressionSession
	live_profile.storage_path = TEST_SAVE_PATH
	root.add_child(game)
	await process_frame
	game.set_process(false)

	# A garage entered directly from the campaign hub must see the saved
	# profile, not a default quick-game build. Exercise the actual button.
	live_profile.build = TankProgressionRegistry.default_player_build(0)
	live_profile.build.credits = CampaignProgressionSession.TRAINING_REWARD
	game.call("_on_campaign_pressed")
	game.call("_show_tank_garage_menu")
	var armor_button: Button = null
	for entry: Variant in (game.get("menu_buttons") as Array):
		if entry is Button and (entry as Button).text.contains("Reinforced Armor"):
			armor_button = entry as Button
			break
	_check(armor_button != null and not armor_button.disabled,
		"earned credits make the actual garage armor button available")
	if armor_button != null:
		armor_button.emit_signal("pressed")
	_check(live_profile.build.has_upgrade("reinforced_armor_mk1") and live_profile.build.credits == 40,
		"garage button purchases armor and debits persistent profile")
	var garage_text: String = TankGarageView.summary_text(
		0, live_profile.build, classes, upgrades, TankProgressionRegistry.build_default_crew()
	)
	_check(garage_text.contains("Combat Health: 118"), "garage reports the same HP as live campaign combat")
	var preview: GarageTankPreview = null
	for entry: Variant in (game.get("menu_buttons") as Array):
		if entry is GarageTankPreview:
			preview = entry as GarageTankPreview
			break
	_check(preview != null and preview.selected_index == 0, "workshop initially previews equipped Scout")
	if preview != null:
		_check(preview.size == game.get_viewport_rect().size,
			"tank drawing is directly over full-screen workshop background")
		preview.step(1)
		_check(preview.selected_index == 1, "workshop can browse locked Medium preview without buying it")
		_check(preview.outgoing_index == 0 and preview.slide_fraction == 0.0,
			"switching chassis begins with an outgoing tank frame")
		preview._process(0.18)
		_check(preview.slide_fraction > 0.0 and preview.slide_fraction < 1.0,
			"tank slide interpolates instead of snapping")
		preview._process(0.26)
		_check(preview.outgoing_index == -1 and preview.slide_fraction == 1.0,
			"tank slide completes and releases the outgoing frame")
		var left_arrow: Button = null
		var right_arrow: Button = null
		var garage_layer: CanvasLayer = game.get("menu_layer") as CanvasLayer
		for node: Node in garage_layer.find_children("*", "Button", true, false):
			var button: Button = node as Button
			if button.is_queued_for_deletion():
				continue
			if button.text == "‹":
				left_arrow = button
			elif button.text == "›":
				right_arrow = button
		_check(left_arrow != null and right_arrow != null,
			"left and right clickable carousel arrows flank the tank")
		if right_arrow != null:
			right_arrow.pressed.emit()
			_check(preview.selected_index == 2 and preview.outgoing_index == 1,
				"right carousel arrow starts the same slide animation as swiping")
	game.call("_show_campaign_hub_menu")
	var map_view: ScrollContainer = game.get("campaign_map_scroll") as ScrollContainer
	_check(map_view != null, "campaign map exists")
	if map_view != null:
		var ridge_button: Button = null
		for candidate: Node in map_view.find_children("*", "Button", true, false):
			var button: Button = candidate as Button
			if button != null and button.text.begins_with("2"):
				ridge_button = button
				break
		_check(ridge_button != null and not ridge_button.disabled, "Ridge Ambush becomes selectable after reload")

	game.call("_start_campaign_level", 2)
	_check((game.get("level_session") as LevelSession).selected_id == LevelRegistry.LEVEL_RIDGE_AMBUSH,
		"Ridge Ambush launches its own terrain definition")
	_check(bool(game.call("_is_active_mode", ModeControllerRegistry.MODE_CAMPAIGN)), "campaign retains realtime mode identity")
	_check((game.get("tank_health") as Array)[0] == 118, "equipped armor adds 18 starting HP")
	game.call("_update_ui")
	var game_hud: CanvasLayer = game.get("ui_layer") as CanvasLayer
	_check(game_hud.find_children("*", "CampaignStarHud", true, false).is_empty(),
		"no stars or timer widget appears during gameplay")
	var pause_menu: Panel = game.get("menu_panel") as Panel
	var pause_filter: ColorRect = game.get("pause_desaturation_mask") as ColorRect
	var live_shells: Array[Dictionary] = game.get("rt_projectiles")
	live_shells.append({"pos": Vector2(360.0, 200.0), "vel": Vector2(0.0, 90.0), "owner": 1})
	var before_shell: Array[Dictionary] = live_shells.duplicate(true)
	game.call("_toggle_menu")
	_check(pause_menu.visible and pause_filter.visible, "hamburger pause applies desaturated screen mask")
	game.call("_process", 4.5)
	_check(live_shells == before_shell, "airborne enemy shells stay frozen during pause")
	var pause_map_button: bool = false
	for child: Node in pause_menu.get_children():
		if child is Button and (child as Button).text == "Campaign Map":
			pause_map_button = true
	_check(pause_map_button, "campaign pause overlay offers Campaign Map")
	game.call("_toggle_menu")
	_check(not pause_filter.visible and not pause_menu.visible, "unpausing removes the grayscale mask")
	live_shells.clear()
	var builds: Array[TankBuildState] = game.get("player_tank_builds")
	_check(builds[0].has_upgrade("reinforced_armor_mk1"), "campaign match receives the saved tank build")

	var impact: Vector2 = (game.get("tank_positions") as Array)[0]
	game.call("_apply_controller_radial_damage", impact, 24.0, 80.0, 50, 40, 4)
	_check((game.get("tank_health") as Array)[0] == 70, "armor absorbs 4% of a direct 50-point hit")
	game.call("reset_match")
	_check((game.get("tank_health") as Array)[0] == 118, "campaign rematch retains armor HP bonus")
	_check(live_profile.build.credits == 40, "rematch does not reset campaign credits")

	# Simulate a completed match only after the full runtime has initialized.
	game.set("tank_health", [118, 0])
	var controller: MatchController = game.get("match_controller") as MatchController
	controller.sync_health_values([118, 0])
	game.set("game_over", true)
	game.call("_show_end_popup")
	_check(live_profile.completed_levels.has(2), "winning Ridge Ambush records campaign progress")
	_check(live_profile.build.credits == 40 + CampaignProgressionSession.total_reward(2, 3),
		"winning Ridge Ambush grants the first three-star reward")
	game.call("_show_end_popup")
	_check(live_profile.build.credits == 40 + CampaignProgressionSession.total_reward(2, 3),
		"repeated end-popup calls cannot duplicate rewards")
	var end_panel: Panel = game.get("end_panel") as Panel
	var retry_present: bool = false
	var map_present: bool = false
	for child: Node in end_panel.get_children():
		if child is Button:
			retry_present = retry_present or (child as Button).text == "Retry Level"
			map_present = map_present or (child as Button).text == "Campaign Map"
	_check(retry_present and map_present, "campaign end dialog offers Retry Level and Campaign Map")
	_check((game.get("end_label") as Label).text.contains("Mission Clear!") and
		not (game.get("end_label") as Label).text.contains("★") and
		not (game.get("end_label") as Label).text.contains("Time"),
		"victory dialog awards credits but reveals stars only on the map")
	game.call("_update_ui")
	_check((game.get("status_label") as Label).text.is_empty(),
		"victory result is not redundantly shown in the top-left status")
	game.call("_return_to_main_menu")
	_check(game.get("campaign_map_scroll") != null, "campaign map action returns to mission selection")
	var result_map: CampaignMapView = game.get("campaign_map_scroll") as CampaignMapView
	var ridge: CampaignMissionMarker = null
	for candidate: Node in result_map.find_children("*", "CampaignMissionMarker", true, false):
		var marker: CampaignMissionMarker = candidate as CampaignMissionMarker
		if marker.mission_index == 2:
			ridge = marker
			break
	_check(ridge != null and ridge.star_count == 3,
		"earned full-health three-star rating is displayed on the campaign map")

	game.call("_on_quick_game_pressed")
	_check((game.get("tank_health") as Array)[0] == 100, "Quick Game has its original health")
	_check((game.get("level_session") as LevelSession).selected_id == LevelRegistry.LEVEL_DEFAULT,
		"campaign terrain and weapons do not leak into Quick Game")
	var quick_builds: Array[TankBuildState] = game.get("player_tank_builds")
	_check(not quick_builds[0].has_upgrade("reinforced_armor_mk1"), "campaign ownership does not affect Quick Game")

	game.queue_free()
	await process_frame
	var after: CampaignProgressionSession = CampaignProgressionSession.new()
	after.storage_path = TEST_SAVE_PATH
	_check(after.load_progress() and after.completed_levels.has(2), "second mission victory was persisted")
	_clear_test_save()
	_finish()

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures.append(description)
		push_error("Campaign regression failed: %s" % description)

func _test_legacy_save_migration() -> void:
	var file: FileAccess = FileAccess.open(TEST_LEGACY_PATH, FileAccess.WRITE)
	if file == null:
		_check(false, "legacy-save test file opens")
		return
	file.store_string(JSON.stringify({
		"version": 1,
		"completed_levels": [1],
		"build": {
			"player_index": 0, "tank_class_id": "scout",
			"installed_upgrade_ids": ["reinforced_armor_mk1"], "credits": 40
		}
	}))
	file.close()
	var migrated: CampaignProgressionSession = CampaignProgressionSession.new()
	migrated.storage_path = TEST_LEGACY_PATH
	_check(migrated.load_progress(), "version-one campaign save migrates")
	_check(migrated.stars_for_level(1) == 1 and migrated.build.credits == 40,
		"legacy completion counts as a previously rewarded one-star clear")
	_check(migrated.begin_level(1) and migrated.award_active_win(2) == 90,
		"legacy replay pays only the new star-difference")
	_check(migrated.build.has_upgrade("reinforced_armor_mk1"),
		"legacy purchased armor survives migration")

func _clear_test_save() -> void:
	for file_path: String in [TEST_SAVE_PATH, TEST_LEGACY_PATH]:
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))

func _finish() -> void:
	if failures.is_empty():
		print("Campaign progression regression passed (%d checks)" % checks)
		quit(0)
		return
	printerr("Campaign progression regression: %d/%d failed: %s" % [
		failures.size(), checks, ", ".join(failures)
	])
	quit(1)
