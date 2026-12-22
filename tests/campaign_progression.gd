extends SceneTree
## First campaign vertical-slice regression: rewards, save, workshop, live match.
const TEST_SAVE_PATH: String = "user://tilt_tanks_campaign_ci_test.json"

var checks: int = 0
var failures: Array[String] = []

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	_clear_test_save()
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
	_check(progress.award_active_win() == 0, "replayed level cannot duplicate rewards")
	_check(progress.can_play(2), "Training Grounds completion unlocks Ridge Ambush")
	_check(progress.purchase_upgrade("reinforced_armor_mk1", classes, upgrades), "player can buy reinforced armor")
	_check(progress.build.has_upgrade("reinforced_armor_mk1"), "armor is installed")
	_check(progress.build.credits == 40, "purchase deducts the correct price")
	_check(not progress.purchase_upgrade("reinforced_armor_mk1", classes, upgrades), "a slot cannot buy the same armor twice")
	_check(not progress.purchase_upgrade("cope_cage_mk1", classes, upgrades), "future upgrades cannot be bought early")
	_check(progress.save_progress(), "campaign is saved")

	var restored: CampaignProgressionSession = CampaignProgressionSession.new()
	restored.storage_path = TEST_SAVE_PATH
	_check(restored.load_progress(), "campaign reloads from disk")
	_check(restored.can_play(2) and restored.completed_levels.has(1), "mission unlock and completion survive restart")
	_check(restored.build.has_upgrade("reinforced_armor_mk1") and restored.build.credits == 40,
		"owned armor and credits survive restart")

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
	var builds: Array[TankBuildState] = game.get("player_tank_builds")
	_check(builds[0].has_upgrade("reinforced_armor_mk1"), "campaign match receives the saved tank build")

	var impact: Vector2 = (game.get("tank_positions") as Array)[0]
	game.call("_apply_controller_radial_damage", impact, 24.0, 80.0, 50, 40, 4)
	_check((game.get("tank_health") as Array)[0] == 70, "armor absorbs 4% of a direct 50-point hit")
	game.call("reset_match")
	_check((game.get("tank_health") as Array)[0] == 118, "campaign rematch retains armor HP bonus")
	_check(live_profile.build.credits == 40, "rematch does not reset campaign credits")

	# Simulate a completed match only after the full runtime has initialized.
	game.set("tank_health", [100, 0])
	var controller: MatchController = game.get("match_controller") as MatchController
	controller.sync_health_values([100, 0])
	game.set("game_over", true)
	game.call("_show_end_popup")
	_check(live_profile.completed_levels.has(2), "winning Ridge Ambush records campaign progress")
	_check(live_profile.build.credits == 40 + CampaignProgressionSession.RIDGE_REWARD,
		"winning Ridge Ambush grants its one-time reward")
	game.call("_show_end_popup")
	_check(live_profile.build.credits == 40 + CampaignProgressionSession.RIDGE_REWARD,
		"repeated end-popup calls cannot duplicate rewards")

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

func _clear_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))

func _finish() -> void:
	if failures.is_empty():
		print("Campaign progression regression passed (%d checks)" % checks)
		quit(0)
		return
	printerr("Campaign progression regression: %d/%d failed: %s" % [
		failures.size(), checks, ", ".join(failures)
	])
	quit(1)
