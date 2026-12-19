extends RefCounted

const TRUE_CHANCE_PERCENT := 50
const STAT_KEYS: Array[String] = [
	"hp",
	"attack",
	"defense",
	"special_attack",
	"special_defense",
	"speed"
]

const NATURES: Array[Dictionary] = [
	{"name": "Determined", "raised_stat": "hp", "lowered_stat": "hp"},
	{"name": "Hardy", "raised_stat": "attack", "lowered_stat": "attack"},
	{"name": "Docile", "raised_stat": "defense", "lowered_stat": "defense"},
	{"name": "Bashful", "raised_stat": "special_attack", "lowered_stat": "special_attack"},
	{"name": "Quirky", "raised_stat": "special_defense", "lowered_stat": "special_defense"},
	{"name": "Serious", "raised_stat": "speed", "lowered_stat": "speed"},

	# HP nature list. Rarity is intentionally not part of this game's nature data.
	{"name": "Reckless", "raised_stat": "attack", "lowered_stat": "hp"},
	{"name": "Headstrong", "raised_stat": "defense", "lowered_stat": "hp"},
	{"name": "Brash", "raised_stat": "special_attack", "lowered_stat": "hp"},
	{"name": "Stubborn", "raised_stat": "special_defense", "lowered_stat": "hp"},
	{"name": "Impulsive", "raised_stat": "speed", "lowered_stat": "hp"},
	{"name": "Mellow", "raised_stat": "hp", "lowered_stat": "attack"},
	{"name": "Delicate", "raised_stat": "hp", "lowered_stat": "defense"},
	{"name": "Silly", "raised_stat": "hp", "lowered_stat": "special_attack"},
	{"name": "Innocent", "raised_stat": "hp", "lowered_stat": "special_defense"},
	{"name": "Steady", "raised_stat": "hp", "lowered_stat": "speed"}
]

const NEUTRAL_NATURES: Array[String] = [
	"Determined",
	"Hardy",
	"Docile",
	"Bashful",
	"Quirky",
	"Serious"
]


static func generate_nature(
	pokemon: Dictionary,
	synchronize_nature: String = "",
	rng: RandomNumberGenerator = null
) -> String:
	# Priority is sequential. A successful roll stops the remaining checks.
	if _roll_succeeds(rng):
		return _pick(NEUTRAL_NATURES, rng)

	if _roll_succeeds(rng):
		var highest_stats := _get_extreme_stats(pokemon.get("base_stats", {}), true)
		var selected_high_stat := _pick(highest_stats, rng)
		var high_stat_natures := get_natures_reducing_stat(selected_high_stat)
		if not high_stat_natures.is_empty():
			return _pick(high_stat_natures, rng)

	if _roll_succeeds(rng):
		var synchronized := normalize_nature_name(synchronize_nature)
		if not synchronized.is_empty():
			return synchronized

		var lowest_stats := _get_extreme_stats(pokemon.get("base_stats", {}), false)
		var selected_low_stat := _pick(lowest_stats, rng)
		var low_stat_natures := get_natures_reducing_stat(selected_low_stat)
		if not low_stat_natures.is_empty():
			return _pick(low_stat_natures, rng)

	return _pick(get_all_nature_names(), rng)


static func resolve_nature_rolls(
	pokemon: Dictionary,
	neutral_roll_succeeded: bool,
	highest_stat_roll_succeeded: bool,
	lowest_stat_or_synchronize_roll_succeeded: bool,
	synchronize_nature: String = "",
	rng: RandomNumberGenerator = null
) -> String:
	if neutral_roll_succeeded:
		return _pick(NEUTRAL_NATURES, rng)

	if highest_stat_roll_succeeded:
		var highest_stats := _get_extreme_stats(pokemon.get("base_stats", {}), true)
		var selected_high_stat := _pick(highest_stats, rng)
		var high_stat_natures := get_natures_reducing_stat(selected_high_stat)
		if not high_stat_natures.is_empty():
			return _pick(high_stat_natures, rng)

	if lowest_stat_or_synchronize_roll_succeeded:
		var synchronized := normalize_nature_name(synchronize_nature)
		if not synchronized.is_empty():
			return synchronized

		var lowest_stats := _get_extreme_stats(pokemon.get("base_stats", {}), false)
		var selected_low_stat := _pick(lowest_stats, rng)
		var low_stat_natures := get_natures_reducing_stat(selected_low_stat)
		if not low_stat_natures.is_empty():
			return _pick(low_stat_natures, rng)

	return _pick(get_all_nature_names(), rng)


static func get_all_nature_names() -> Array[String]:
	var result: Array[String] = []
	for nature in NATURES:
		result.append(str(nature["name"]))
	return result


static func get_natures_reducing_stat(stat_name: String) -> Array[String]:
	var result: Array[String] = []
	for nature in NATURES:
		var raised_stat := str(nature.get("raised_stat", ""))
		var lowered_stat := str(nature.get("lowered_stat", ""))
		if lowered_stat == stat_name and raised_stat != lowered_stat:
			result.append(str(nature["name"]))
	return result


static func get_nature_data(nature_name: String) -> Dictionary:
	var normalized := normalize_nature_name(nature_name)
	if normalized.is_empty():
		return {}
	for nature in NATURES:
		if str(nature["name"]) == normalized:
			return nature.duplicate(true)
	return {}


static func is_valid_nature(nature_name: String) -> bool:
	return not normalize_nature_name(nature_name).is_empty()


static func normalize_nature_name(nature_name: String) -> String:
	var target := nature_name.strip_edges().to_lower().replace("_", "").replace(" ", "").replace("-", "")
	if target.is_empty():
		return ""
	for nature in NATURES:
		var candidate := str(nature["name"])
		var candidate_key := candidate.to_lower().replace(" ", "").replace("-", "")
		if candidate_key == target:
			return candidate
	return ""


static func get_nature_modifiers(nature_name: String) -> Dictionary:
	var result: Dictionary = {}
	for stat_name in STAT_KEYS:
		result[stat_name] = 1.0

	var nature := get_nature_data(nature_name)
	if nature.is_empty():
		return result

	var raised_stat := str(nature.get("raised_stat", ""))
	var lowered_stat := str(nature.get("lowered_stat", ""))
	if raised_stat.is_empty() or lowered_stat.is_empty() or raised_stat == lowered_stat:
		return result

	result[raised_stat] = 1.1
	result[lowered_stat] = 0.9
	return result


static func get_nature_description(nature_name: String) -> String:
	var nature := get_nature_data(nature_name)
	if nature.is_empty():
		return "Nature information unavailable."

	var raised_stat := str(nature.get("raised_stat", ""))
	var lowered_stat := str(nature.get("lowered_stat", ""))
	if raised_stat == lowered_stat:
		return "No stat changes."

	return "Raises %s by 10%%, lowers %s by 10%%." % [
		_format_stat_name(raised_stat),
		_format_stat_name(lowered_stat)
	]


static func _get_extreme_stats(base_stats: Dictionary, find_highest: bool) -> Array[String]:
	var extreme_value := -INF if find_highest else INF
	var result: Array[String] = []
	for stat_name in STAT_KEYS:
		if not base_stats.has(stat_name):
			continue
		var stat_value := float(base_stats[stat_name])
		if find_highest:
			if stat_value > extreme_value:
				extreme_value = stat_value
				result.clear()
				result.append(stat_name)
			elif is_equal_approx(stat_value, extreme_value):
				result.append(stat_name)
		else:
			if stat_value < extreme_value:
				extreme_value = stat_value
				result.clear()
				result.append(stat_name)
			elif is_equal_approx(stat_value, extreme_value):
				result.append(stat_name)
	return result


static func _format_stat_name(stat_name: String) -> String:
	match stat_name:
		"hp":
			return "HP"
		"special_attack":
			return "Special Attack"
		"special_defense":
			return "Special Defense"
		_:
			return stat_name.capitalize()


static func _roll_succeeds(rng: RandomNumberGenerator = null) -> bool:
	var roll := randi_range(1, 100) if rng == null else rng.randi_range(1, 100)
	return roll <= TRUE_CHANCE_PERCENT


static func _pick(options: Array, rng: RandomNumberGenerator = null) -> String:
	if options.is_empty():
		return ""
	var index := randi_range(0, options.size() - 1) if rng == null else rng.randi_range(0, options.size() - 1)
	return str(options[index])
