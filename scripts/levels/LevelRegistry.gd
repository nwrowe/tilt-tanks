extends RefCounted
class_name LevelRegistry

const LEVEL_DEFAULT: String = "default"
const LEVEL_WIDE_HILLS: String = "wide_hills"
const LEVEL_SNOWY_RIDGE: String = "snowy_ridge"
const LEVEL_WATER_BASIN: String = "water_basin"
const LEVEL_TRAINING_GROUNDS: String = "training_grounds"
const LEVEL_RIDGE_AMBUSH: String = "ridge_ambush"

static func build_default_levels() -> Dictionary:
	return {
		LEVEL_DEFAULT: LevelDefinition.new({
			"id": LEVEL_DEFAULT,
			"display_name": "Default Hills"
		}),
		LEVEL_WIDE_HILLS: LevelDefinition.new({
			"id": LEVEL_WIDE_HILLS,
			"display_name": "Wide Hills",
			"world_width_min": 1800.0,
			"world_width_max": 2300.0,
			"background_id": "hills"
		}),
		LEVEL_SNOWY_RIDGE: LevelDefinition.new({
			"id": LEVEL_SNOWY_RIDGE,
			"display_name": "Snowy Ridge",
			"snow_line_y": 315.0,
			"background_id": "snow"
		}),
		LEVEL_WATER_BASIN: LevelDefinition.new({
			"id": LEVEL_WATER_BASIN,
			"display_name": "Water Basin",
			"pond_chance": 1.0,
			"background_id": "water"
		}),
		LEVEL_TRAINING_GROUNDS: LevelDefinition.new({
			"id": LEVEL_TRAINING_GROUNDS,
			"display_name": "Training Grounds",
			"world_width_min": 1500.0,
			"world_width_max": 1700.0,
			"wind_max_accel": 25.0,
			"pond_chance": 0.0,
			"default_weapon_ids": ["standard", "heavy"],
			"background_id": "hills"
		}),
		LEVEL_RIDGE_AMBUSH: LevelDefinition.new({
			"id": LEVEL_RIDGE_AMBUSH,
			"display_name": "Ridge Ambush",
			"world_width_min": 1900.0,
			"world_width_max": 2300.0,
			"wind_max_accel": 75.0,
			"pond_chance": 0.24,
			"background_id": "hills"
		})
	}

static func get_level(levels: Dictionary, level_id: String) -> LevelDefinition:
	if levels.has(level_id):
		return levels[level_id] as LevelDefinition
	return levels.get(LEVEL_DEFAULT, LevelDefinition.new()) as LevelDefinition

static func all_level_ids(levels: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for id: String in levels.keys():
		ids.append(id)
	ids.sort()
	return ids
