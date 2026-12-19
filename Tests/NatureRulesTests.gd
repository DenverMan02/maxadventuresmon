extends SceneTree

const NatureRules = preload("res://Scripts/Data/NatureRules.gd")
const BattleRules = preload("res://Scripts/Battle/BattleEngine.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_neutral_natures()
	_test_highest_stat_branch()
	_test_lowest_stat_branch_and_synchronize()
	_test_random_fallback()
	_test_nature_modifiers()
	_test_hp_nature_battle_calculation()
	print("All nature rules tests passed.")
	quit()


func _test_neutral_natures() -> void:
	assert(NatureRules.NEUTRAL_NATURES.size() == 6)
	for nature_name in NatureRules.NEUTRAL_NATURES:
		assert(NatureRules.is_valid_nature(nature_name))
		assert(NatureRules.get_nature_description(nature_name) == "No stat changes.")
	assert(NatureRules.normalize_nature_name("determined") == "Determined")

	var priority_rng := RandomNumberGenerator.new()
	priority_rng.seed = 19731228
	var neutral_priority := NatureRules.resolve_nature_rolls(
		{"base_stats": {"hp": 50, "attack": 100, "defense": 40}},
		true, true, true, "Reckless", priority_rng
	)
	assert(NatureRules.NEUTRAL_NATURES.has(neutral_priority))


func _test_highest_stat_branch() -> void:
	var highest_attack := {
		"base_stats": {
			"hp": 45, "attack": 100, "defense": 50,
			"special_attack": 60, "special_defense": 55, "speed": 70
		}
	}
	var high_rng := RandomNumberGenerator.new()
	high_rng.seed = 19731224
	var result := NatureRules.resolve_nature_rolls(
		highest_attack, false, true, true, "Brash", high_rng
	)
	assert(NatureRules.get_nature_data(result).get("lowered_stat", "") == "attack")

	var tied_highest := {
		"base_stats": {
			"hp": 45, "attack": 100, "defense": 100,
			"special_attack": 60, "special_defense": 55, "speed": 70
		}
	}
	var tie_rng := RandomNumberGenerator.new()
	tie_rng.seed = 19731225
	var tied_result := NatureRules.resolve_nature_rolls(
		tied_highest, false, true, false, "", tie_rng
	)
	assert(["attack", "defense"].has(
		str(NatureRules.get_nature_data(tied_result).get("lowered_stat", ""))
	))


func _test_lowest_stat_branch_and_synchronize() -> void:
	var lowest_attack := {
		"base_stats": {
			"hp": 75, "attack": 20, "defense": 80,
			"special_attack": 65, "special_defense": 70, "speed": 55
		}
	}
	var low_rng := RandomNumberGenerator.new()
	low_rng.seed = 19731226
	var result := NatureRules.resolve_nature_rolls(
		lowest_attack, false, false, true, "", low_rng
	)
	assert(NatureRules.get_nature_data(result).get("lowered_stat", "") == "attack")

	var synchronized := NatureRules.resolve_nature_rolls(
		lowest_attack, false, false, true, "Brash", low_rng
	)
	assert(synchronized == "Brash")


func _test_random_fallback() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 19731227
	var result := NatureRules.resolve_nature_rolls(
		{"base_stats": {"hp": 1, "attack": 2, "defense": 3}},
		false, false, false, "", rng
	)
	assert(NatureRules.get_all_nature_names().has(result))


func _test_nature_modifiers() -> void:
	var reckless := NatureRules.get_nature_modifiers("Reckless")
	assert(is_equal_approx(float(reckless["attack"]), 1.1))
	assert(is_equal_approx(float(reckless["hp"]), 0.9))

	var mellow := NatureRules.get_nature_modifiers("Mellow")
	assert(is_equal_approx(float(mellow["hp"]), 1.1))
	assert(is_equal_approx(float(mellow["attack"]), 0.9))

	var determined := NatureRules.get_nature_modifiers("Determined")
	for stat_name in NatureRules.STAT_KEYS:
		assert(is_equal_approx(float(determined[stat_name]), 1.0))


func _test_hp_nature_battle_calculation() -> void:
	var base_stats := {
		"hp": 100, "attack": 100, "defense": 100,
		"special_attack": 100, "special_defense": 100, "speed": 100
	}
	var ivs := {
		"hp": 0, "attack": 0, "defense": 0,
		"special_attack": 0, "special_defense": 0, "speed": 0
	}
	var reckless_stats := BattleRules.calculate_stats(
		base_stats, 50, ivs, {}, NatureRules.get_nature_modifiers("Reckless")
	)
	var mellow_stats := BattleRules.calculate_stats(
		base_stats, 50, ivs, {}, NatureRules.get_nature_modifiers("Mellow")
	)
	assert(int(reckless_stats["hp"]) == 144)
	assert(int(mellow_stats["hp"]) == 176)
