extends RefCounted
class_name CampaignProgressionSession

## Local-only campaign profile. All rewards are based on the best star
## result per mission, so replaying improves a record without farming credits.
const DEFAULT_SAVE_PATH: String = "user://tilt_tanks_campaign_v1.json"
const SAVE_VERSION: int = 2
const TRAINING_GROUNDS: int = 1
const RIDGE_AMBUSH: int = 2
const PLAYABLE_LEVEL_COUNT: int = 2
const TRAINING_REWARD: int = 180
const RIDGE_REWARD: int = 240
const TRAINING_STAR_REWARDS: Array[int] = [0, 180, 270, 360]
const RIDGE_STAR_REWARDS: Array[int] = [0, 240, 360, 480]
const AVAILABLE_UPGRADES: Array[String] = [
	"reinforced_armor_mk1"
]

var storage_path: String = DEFAULT_SAVE_PATH
var highest_unlocked_level: int = TRAINING_GROUNDS
var completed_levels: Array[int] = []
var best_stars: Dictionary = {}
var build: TankBuildState = TankProgressionRegistry.default_player_build(0)
var active_level: int = 0

func can_play(level_index: int) -> bool:
	return level_index >= TRAINING_GROUNDS and level_index <= mini(highest_unlocked_level, PLAYABLE_LEVEL_COUNT)

func begin_level(level_index: int) -> bool:
	if not can_play(level_index):
		return false
	active_level = level_index
	return true

static func evaluate_stars(level_index: int, remaining_hp: int, starting_hp: int, elapsed_seconds: float) -> int:
	# Only call for a confirmed human win. A clear always earns one star;
	# health and mission pace add one each.
	if starting_hp <= 0:
		return 1
	var stars: int = 1
	if float(remaining_hp) / float(starting_hp) >= 0.55:
		stars += 1
	var time_target: float = 120.0 if level_index == TRAINING_GROUNDS else 165.0
	if elapsed_seconds <= time_target:
		stars += 1
	return stars

func stars_for_level(level_index: int) -> int:
	return clampi(int(best_stars.get(str(level_index), 0)), 0, 3)

static func total_reward(level_index: int, stars: int) -> int:
	var tier: int = clampi(stars, 0, 3)
	if level_index == TRAINING_GROUNDS:
		return TRAINING_STAR_REWARDS[tier]
	if level_index == RIDGE_AMBUSH:
		return RIDGE_STAR_REWARDS[tier]
	return 0

func award_active_win(stars: int = 1) -> int:
	if not can_play(active_level):
		return 0
	var new_best: int = maxi(stars_for_level(active_level), clampi(stars, 1, 3))
	var old_payout: int = total_reward(active_level, stars_for_level(active_level))
	var reward: int = total_reward(active_level, new_best) - old_payout
	best_stars[str(active_level)] = new_best
	if not completed_levels.has(active_level):
		completed_levels.append(active_level)
	if active_level == TRAINING_GROUNDS:
		highest_unlocked_level = RIDGE_AMBUSH
	build.credits += reward
	return reward

func purchase_upgrade(upgrade_id: String, classes: Dictionary, upgrades: Dictionary) -> bool:
	if not AVAILABLE_UPGRADES.has(upgrade_id):
		return false
	var upgrade: TankUpgradeDefinition = TankProgressionRegistry.get_upgrade(upgrades, upgrade_id)
	if upgrade == null or build.credits < upgrade.purchase_cost:
		return false
	if not TankProgressionRegistry.can_install_upgrade(build, upgrade, classes):
		return false
	build = build.with_upgrade(upgrade_id)
	build.credits -= upgrade.purchase_cost
	return true

func save_progress() -> bool:
	var save_file: FileAccess = FileAccess.open(storage_path, FileAccess.WRITE)
	if save_file == null:
		push_warning("Tilt Tanks campaign save could not be opened: %s" % storage_path)
		return false
	save_file.store_string(JSON.stringify({
		"version": SAVE_VERSION,
		"completed_levels": completed_levels,
		"best_stars": best_stars,
		"build": build.to_dictionary()
	}))
	save_file.close()
	return true

func load_progress() -> bool:
	if not FileAccess.file_exists(storage_path):
		return false
	var decoded: Variant = JSON.parse_string(FileAccess.get_file_as_string(storage_path))
	if not (decoded is Dictionary):
		return false
	var data: Dictionary = decoded as Dictionary
	var version: int = int(data.get("version", -1))
	if (version != 1 and version != SAVE_VERSION) or not (data.get("build") is Dictionary):
		return false
	var saved_build: Dictionary = data["build"] as Dictionary
	var loaded: TankBuildState = TankProgressionRegistry.default_player_build(0)
	loaded.credits = maxi(0, int(saved_build.get("credits", 0)))
	var saved_upgrades: Variant = saved_build.get("installed_upgrade_ids", [])
	if saved_upgrades is Array:
		for item: Variant in saved_upgrades:
			var upgrade_id: String = str(item)
			if AVAILABLE_UPGRADES.has(upgrade_id) and not loaded.has_upgrade(upgrade_id):
				loaded = loaded.with_upgrade(upgrade_id)
	var saved_levels: Variant = data.get("completed_levels", [])
	var restored_levels: Array[int] = []
	if saved_levels is Array:
		for item: Variant in saved_levels:
			var level_index: int = int(item)
			if level_index >= TRAINING_GROUNDS and level_index <= PLAYABLE_LEVEL_COUNT and not restored_levels.has(level_index):
				restored_levels.append(level_index)
	var restored_stars: Dictionary = {}
	var saved_stars: Variant = data.get("best_stars", {})
	if version == SAVE_VERSION and saved_stars is Dictionary:
		for key: Variant in saved_stars:
			var level_index: int = int(str(key))
			if restored_levels.has(level_index):
				restored_stars[str(level_index)] = clampi(int(saved_stars[key]), 1, 3)
	# Version 1 paid the one-star amount on completion. Migrate existing
	# saves at one star instead of re-awarding the full amount on replay.
	for level_index: int in restored_levels:
		if not restored_stars.has(str(level_index)):
			restored_stars[str(level_index)] = 1
	build = loaded
	completed_levels = restored_levels
	best_stars = restored_stars
	highest_unlocked_level = RIDGE_AMBUSH if completed_levels.has(TRAINING_GROUNDS) else TRAINING_GROUNDS
	active_level = 0
	return true
