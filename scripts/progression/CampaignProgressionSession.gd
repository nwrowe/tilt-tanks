extends RefCounted
class_name CampaignProgressionSession

## Small, local-only campaign profile. The active match keeps a separate copy
## of the tank build; menu progression is never reset by rematch/hotseat.
const DEFAULT_SAVE_PATH: String = "user://tilt_tanks_campaign_v1.json"
const TRAINING_GROUNDS: int = 1
const RIDGE_AMBUSH: int = 2
const PLAYABLE_LEVEL_COUNT: int = 2
const TRAINING_REWARD: int = 180
const RIDGE_REWARD: int = 240
const AVAILABLE_UPGRADES: Array[String] = [
	"reinforced_armor_mk1"
]

var storage_path: String = DEFAULT_SAVE_PATH
var highest_unlocked_level: int = TRAINING_GROUNDS
var completed_levels: Array[int] = []
var build: TankBuildState = TankProgressionRegistry.default_player_build(0)
var active_level: int = 0

func can_play(level_index: int) -> bool:
	return level_index >= TRAINING_GROUNDS and level_index <= mini(highest_unlocked_level, PLAYABLE_LEVEL_COUNT)

func begin_level(level_index: int) -> bool:
	if not can_play(level_index):
		return false
	active_level = level_index
	return true

func award_active_win() -> int:
	if not can_play(active_level) or completed_levels.has(active_level):
		return 0
	var reward: int = TRAINING_REWARD if active_level == TRAINING_GROUNDS else RIDGE_REWARD
	completed_levels.append(active_level)
	build.credits += reward
	if active_level == TRAINING_GROUNDS:
		highest_unlocked_level = RIDGE_AMBUSH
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
		"version": 1,
		"completed_levels": completed_levels,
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
	if int(data.get("version", -1)) != 1 or not (data.get("build") is Dictionary):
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
	build = loaded
	completed_levels = restored_levels
	highest_unlocked_level = RIDGE_AMBUSH if completed_levels.has(TRAINING_GROUNDS) else TRAINING_GROUNDS
	active_level = 0
	return true
