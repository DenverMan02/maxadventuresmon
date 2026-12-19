extends SceneTree

const IndividualValueRules = preload("res://Scripts/Data/IndividualValueRules.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_roll_reduction_rules()
	_test_generation_wide_permission_roll()
	_test_guaranteed_iv_caps()
	_test_generated_iv_ranges()
	_test_iv_normalization()
	print("All individual value tests passed.")
	quit()


func _test_roll_reduction_rules() -> void:
	assert(IndividualValueRules.resolve_iv_roll(0, false) == 0)
	assert(IndividualValueRules.resolve_iv_roll(16, false) == 16)
	assert(IndividualValueRules.resolve_iv_roll(17, true) == 17)
	assert(IndividualValueRules.resolve_iv_roll(17, false) == 1)
	assert(IndividualValueRules.resolve_iv_roll(30, false) == 14)
	assert(IndividualValueRules.resolve_iv_roll(31, true) == 31)
	assert(IndividualValueRules.resolve_iv_roll(31, false, false) == 15)
	assert(IndividualValueRules.resolve_iv_roll(31, false, true) == 16)


func _test_generation_wide_permission_roll() -> void:
	var actual_rng := RandomNumberGenerator.new()
	actual_rng.seed = 19731223
	var expected_rng := RandomNumberGenerator.new()
	expected_rng.seed = 19731223

	# The first random draw is the one global permission roll.
	var global_permission := (
		expected_rng.randi_range(1, 100)
		<= IndividualValueRules.HIGH_IV_SUCCESS_CHANCE_PERCENT
	)
	var expected_ivs: Dictionary = {}
	for stat_name in IndividualValueRules.STAT_KEYS:
		expected_ivs[stat_name] = IndividualValueRules.roll_iv(
			expected_rng,
			global_permission
		)

	var actual_ivs := IndividualValueRules.generate_ivs(0, actual_rng)
	assert(actual_ivs == expected_ivs)

	# Find a seed where an individual high-IV check would pass, then prove
	# a failed global permission still forces that stat down by 16.
	var forced_failure_seed := 0
	var forced_failure_initial := 0
	for seed_value in range(1, 10000):
		var probe := RandomNumberGenerator.new()
		probe.seed = seed_value
		var initial_roll := probe.randi_range(0, 31)
		var individual_roll := probe.randi_range(1, 100)
		if (
			initial_roll > 16
			and initial_roll < 31
			and individual_roll <= IndividualValueRules.HIGH_IV_SUCCESS_CHANCE_PERCENT
		):
			forced_failure_seed = seed_value
			forced_failure_initial = initial_roll
			break
	assert(forced_failure_seed > 0)

	var forced_failure_rng := RandomNumberGenerator.new()
	forced_failure_rng.seed = forced_failure_seed
	assert(
		IndividualValueRules.roll_iv(forced_failure_rng, false)
		== forced_failure_initial - 16
	)


func _test_guaranteed_iv_caps() -> void:
	var expected_order: Array[String] = ["hp", "attack", "defense"]
	assert(IndividualValueRules.get_guaranteed_stat_keys(6, 3) == expected_order)
	assert(
		IndividualValueRules.get_guaranteed_stat_keys(
			IndividualValueRules.MAX_EGG_OR_HUNT_GUARANTEED_PERFECT_IVS,
			3
		) == expected_order
	)
	assert(IndividualValueRules.get_guaranteed_stat_keys(-1, 3).is_empty())


func _test_generated_iv_ranges() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 19731219

	var normal_ivs := IndividualValueRules.generate_ivs(0, rng)
	for stat_name in IndividualValueRules.STAT_KEYS:
		assert(int(normal_ivs[stat_name]) >= 0)
		assert(int(normal_ivs[stat_name]) <= 31)

	var egg_rng := RandomNumberGenerator.new()
	egg_rng.seed = 19731220
	var egg_ivs := IndividualValueRules.generate_egg_ivs(6, egg_rng)
	assert(int(egg_ivs["hp"]) == 31)
	assert(int(egg_ivs["attack"]) == 31)
	assert(int(egg_ivs["defense"]) == 31)

	var hunt_rng := RandomNumberGenerator.new()
	hunt_rng.seed = 19731221
	var hunt_ivs := IndividualValueRules.generate_specialized_hunt_ivs(4, hunt_rng)
	assert(int(hunt_ivs["hp"]) == 31)
	assert(int(hunt_ivs["attack"]) == 31)
	assert(int(hunt_ivs["defense"]) == 31)


func _test_iv_normalization() -> void:
	var source := {"hp": 40, "attack": -4, "defense": 22}
	var rng := RandomNumberGenerator.new()
	rng.seed = 19731222
	var normalized := IndividualValueRules.normalize_ivs(source, rng)
	assert(int(normalized["hp"]) == 31)
	assert(int(normalized["attack"]) == 0)
	assert(int(normalized["defense"]) == 22)
	assert(normalized.size() == 6)
	for stat_name in IndividualValueRules.STAT_KEYS:
		assert(normalized.has(stat_name))
		assert(int(normalized[stat_name]) >= 0)
		assert(int(normalized[stat_name]) <= 31)
