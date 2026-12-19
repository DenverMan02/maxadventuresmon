extends RefCounted

const STAT_KEYS: Array[String] = [
	"hp",
	"attack",
	"defense",
	"special_attack",
	"special_defense",
	"speed"
]

const MAX_IV := 31
const HIGH_IV_THRESHOLD := 16
const HIGH_IV_SUCCESS_CHANCE_PERCENT := 50
const MAX_EGG_OR_HUNT_GUARANTEED_PERFECT_IVS := 3


static func roll_iv(
	rng: RandomNumberGenerator = null,
	high_iv_permission: bool = true
) -> int:
	var initial_roll := _roll_inclusive(0, MAX_IV, rng)
	if initial_roll <= HIGH_IV_THRESHOLD:
		return initial_roll

	var individual_high_roll_succeeded := (
		_roll_inclusive(1, 100, rng) <= HIGH_IV_SUCCESS_CHANCE_PERCENT
	)
	var high_roll_succeeded := high_iv_permission and individual_high_roll_succeeded
	var boundary_roll_succeeded := false
	if initial_roll == MAX_IV and not high_roll_succeeded:
		boundary_roll_succeeded = (
			_roll_inclusive(1, 100, rng) <= HIGH_IV_SUCCESS_CHANCE_PERCENT
		)

	return resolve_iv_roll(initial_roll, high_roll_succeeded, boundary_roll_succeeded)


static func resolve_iv_roll(
	initial_roll: int,
	high_roll_succeeded: bool,
	boundary_roll_succeeded: bool = false
) -> int:
	var safe_roll := clampi(initial_roll, 0, MAX_IV)
	if safe_roll <= HIGH_IV_THRESHOLD:
		return safe_roll
	if high_roll_succeeded:
		return safe_roll
	if safe_roll == MAX_IV and boundary_roll_succeeded:
		return HIGH_IV_THRESHOLD
	return safe_roll - HIGH_IV_THRESHOLD


static func generate_ivs(
	guaranteed_perfect_count: int = 0,
	rng: RandomNumberGenerator = null,
	guaranteed_limit: int = 6
) -> Dictionary:
	# This single roll happens before any of the six stat IVs are rolled.
	# Failure forces every per-stat "above 16?" check to fail.
	var high_iv_permission := (
		_roll_inclusive(1, 100, rng) <= HIGH_IV_SUCCESS_CHANCE_PERCENT
	)
	var guaranteed_stats := get_guaranteed_stat_keys(guaranteed_perfect_count, guaranteed_limit)
	var result: Dictionary = {}
	for stat_index in range(STAT_KEYS.size()):
		var stat_name := STAT_KEYS[stat_index]
		result[stat_name] = (
			MAX_IV
			if guaranteed_stats.has(stat_name)
			else roll_iv(rng, high_iv_permission)
		)
	return result


static func generate_egg_ivs(
	guaranteed_perfect_count: int = 0,
	rng: RandomNumberGenerator = null
) -> Dictionary:
	return generate_ivs(
		guaranteed_perfect_count,
		rng,
		MAX_EGG_OR_HUNT_GUARANTEED_PERFECT_IVS
	)


static func generate_specialized_hunt_ivs(
	guaranteed_perfect_count: int = 0,
	rng: RandomNumberGenerator = null
) -> Dictionary:
	return generate_ivs(
		guaranteed_perfect_count,
		rng,
		MAX_EGG_OR_HUNT_GUARANTEED_PERFECT_IVS
	)


static func get_guaranteed_stat_keys(
	guaranteed_perfect_count: int,
	guaranteed_limit: int = 6
) -> Array[String]:
	var safe_limit := clampi(guaranteed_limit, 0, STAT_KEYS.size())
	var safe_count := clampi(guaranteed_perfect_count, 0, safe_limit)
	var guaranteed_stats: Array[String] = []
	for stat_index in range(safe_count):
		guaranteed_stats.append(STAT_KEYS[stat_index])
	return guaranteed_stats


static func normalize_ivs(
	ivs: Dictionary,
	rng: RandomNumberGenerator = null
) -> Dictionary:
	var has_all_stats := true
	for stat_name in STAT_KEYS:
		if not ivs.has(stat_name):
			has_all_stats = false
			break

	var result: Dictionary = (
		ivs.duplicate(true)
		if has_all_stats
		else generate_ivs(0, rng)
	)
	for stat_name in STAT_KEYS:
		result[stat_name] = clampi(int(result.get(stat_name, 0)), 0, MAX_IV)
		if ivs.has(stat_name):
			result[stat_name] = clampi(int(ivs[stat_name]), 0, MAX_IV)
	return result


static func _roll_inclusive(
	minimum: int,
	maximum: int,
	rng: RandomNumberGenerator = null
) -> int:
	if rng == null:
		return randi_range(minimum, maximum)
	return rng.randi_range(minimum, maximum)
