extends SceneTree

const BattleRules = preload("res://Scripts/Battle/BattleEngine.gd")
const ExperienceRules = preload("res://Scripts/Data/ExperienceManager.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_level_seven_stats()
	_test_scratch_damage_ranges()
	_test_growth_curves()
	_test_base_experience_yields()
	_test_battle_exp_scaling_and_share()
	_test_type_chart()
	_test_battle_action_locks()
	print("All battle rules tests passed.")
	quit()


func _test_level_seven_stats() -> void:
	var charmander_stats := BattleRules.calculate_stats(
		{"hp": 39, "attack": 52, "defense": 43, "special_attack": 60, "special_defense": 50, "speed": 65},
		7
	)
	assert(charmander_stats["attack"] == 12)
	assert(charmander_stats["speed"] == 14)

	var bulbasaur_stats := BattleRules.calculate_stats(
		{"hp": 45, "attack": 49, "defense": 49, "special_attack": 65, "special_defense": 65, "speed": 45},
		7
	)
	assert(bulbasaur_stats["defense"] == 11)


func _test_scratch_damage_ranges() -> void:
	var charmander := {
		"level": 7,
		"types": ["Fire"],
		"stats": {"attack": 12},
		"stages": {"attack": 0}
	}
	var bulbasaur := {
		"types": ["Grass", "Poison"],
		"stats": {"defense": 11},
		"stages": {"defense": 0}
	}
	var scratch := {"power": 40, "category": "physical", "type": "Normal"}

	assert(BattleRules.calculate_damage(charmander, bulbasaur, scratch, 85)["damage"] == 4)
	assert(BattleRules.calculate_damage(charmander, bulbasaur, scratch, 99)["damage"] == 4)
	assert(BattleRules.calculate_damage(charmander, bulbasaur, scratch, 100)["damage"] == 5)

	charmander["stages"] = {"attack": -1}
	assert(BattleRules.calculate_damage(charmander, bulbasaur, scratch, 85)["damage"] == 3)
	assert(BattleRules.calculate_damage(charmander, bulbasaur, scratch, 99)["damage"] == 3)
	assert(BattleRules.calculate_damage(charmander, bulbasaur, scratch, 100)["damage"] == 4)


func _test_growth_curves() -> void:
	var growth := ExperienceRules.new()
	assert(growth.get_total_experience("erratic", 1) == 0)
	assert(growth.get_total_experience("medium_fast", 1) == 0)
	assert(growth.get_total_experience("slow", 1) == 0)
	assert(growth.get_total_experience("medium_slow", 7) == 236)
	assert(growth.get_total_experience("medium_slow", 8) == 314)
	assert(growth.get_total_experience("medium_slow", 100) == 1059860)
	assert(growth.get_total_experience("erratic", 100) == 600000)
	assert(growth.get_total_experience("fast", 100) == 800000)
	assert(growth.get_total_experience("medium_fast", 100) == 1000000)
	assert(growth.get_total_experience("slow", 100) == 1250000)
	assert(growth.get_total_experience("fluctuating", 100) == 1640000)


func _test_base_experience_yields() -> void:
	var bulbasaur := {
		"base_stats": {"hp": 45, "attack": 49, "defense": 49, "special_attack": 65, "special_defense": 65, "speed": 45},
		"evolutions": {"from": null, "to": [{"pokemon": "Ivysaur"}]}
	}
	var ivysaur := {
		"base_stats": {"hp": 60, "attack": 62, "defense": 63, "special_attack": 80, "special_defense": 80, "speed": 60},
		"evolutions": {"from": {"pokemon": "Bulbasaur"}, "to": [{"pokemon": "Venusaur"}]}
	}
	var venusaur := {
		"base_stats": {"hp": 80, "attack": 82, "defense": 83, "special_attack": 100, "special_defense": 100, "speed": 80},
		"evolutions": {"from": {"pokemon": "Ivysaur"}, "to": []}
	}
	var standalone := {
		"base_stats": {"hp": 100, "attack": 100, "defense": 100, "special_attack": 100, "special_defense": 100, "speed": 100},
		"evolutions": {"from": null, "to": []}
	}
	var enhanced := standalone.duplicate(true)
	enhanced["form_type"] = "custom_mega"
	var canonical_mega := standalone.duplicate(true)
	canonical_mega["form_type"] = "mega"
	canonical_mega["evolutions"] = {"from": {"pokemon": "BaseSpecies"}, "to": []}
	var boosted := bulbasaur.duplicate(true)
	boosted["base_experience_multiplier"] = 1.5

	assert(ExperienceRules.calculate_base_experience_from_record(bulbasaur) == 48)
	assert(ExperienceRules.calculate_base_experience_from_record(ivysaur) == 122)
	assert(ExperienceRules.calculate_base_experience_from_record(venusaur) == 236)
	assert(ExperienceRules.calculate_base_experience_from_record(standalone) == 180)
	assert(ExperienceRules.calculate_base_experience_from_record(enhanced) == 330)
	assert(ExperienceRules.calculate_base_experience_from_record(canonical_mega) == 270)
	assert(ExperienceRules.calculate_base_experience_from_record(boosted) == 72)

	var chansey := standalone.duplicate(true)
	chansey["name"] = "Chansey"
	assert(ExperienceRules.calculate_base_experience_from_record(chansey) == 270)


func _test_battle_exp_scaling_and_share() -> void:
	var equal_level_reward := ExperienceRules.calculate_battle_experience_from_yield(100, 20, 20)
	var lower_level_opponent_reward := ExperienceRules.calculate_battle_experience_from_yield(100, 10, 20)
	var higher_level_recipient_reward := ExperienceRules.calculate_battle_experience_from_yield(100, 20, 50)
	assert(lower_level_opponent_reward < equal_level_reward)
	assert(higher_level_recipient_reward < equal_level_reward)

	var experience_rules := ExperienceRules.new()
	experience_rules.exp_share_enabled = false
	assert(experience_rules.distribute_battle_experience(20, 4, [0]) == [20, 0, 0, 0])
	assert(experience_rules.distribute_battle_experience(20, 4, [0, 2]) == [20, 0, 20, 0])

	experience_rules.exp_share_enabled = true
	assert(experience_rules.distribute_battle_experience(20, 4, [0]) == [20, 4, 3, 3])
	assert(experience_rules.distribute_battle_experience(20, 4, [0, 2]) == [20, 5, 20, 5])


func _test_type_chart() -> void:
	assert(BattleRules.get_type_effectiveness("Fire", ["Grass", "Poison"]) == 2.0)
	assert(BattleRules.get_type_effectiveness("Normal", ["Ghost"]) == 0.0)
	assert(BattleRules.get_type_effectiveness("Ground", ["Flying"]) == 0.0)


func _test_battle_action_locks() -> void:
	var battler := {"action_locks": {}}
	assert(BattleRules.can_run(battler))
	assert(BattleRules.can_switch(battler))

	# A trapping effect can independently block escape and switching.
	BattleRules.set_action_lock(battler, "run", "You can't escape!")
	assert(not BattleRules.can_run(battler))
	assert(BattleRules.can_switch(battler))
	assert(BattleRules.get_action_lock_reason(battler, "run") == "You can't escape!")

	BattleRules.set_action_lock(battler, "switch", "It can't be switched out!")
	assert(not BattleRules.can_run(battler))
	assert(not BattleRules.can_switch(battler))
	assert(BattleRules.get_action_lock_reason(battler, "switch") == "It can't be switched out!")

	# Clearing one restriction leaves the other one intact.
	BattleRules.set_action_lock(battler, "run", "")
	assert(BattleRules.can_run(battler))
	assert(not BattleRules.can_switch(battler))
	BattleRules.set_action_lock(battler, "switch", "")
	assert(BattleRules.can_run(battler))
	assert(BattleRules.can_switch(battler))

	# Unsupported action names cannot create arbitrary restrictions.
	BattleRules.set_action_lock(battler, "bag", "No items!")
	assert(BattleRules.get_action_lock_reason(battler, "bag").is_empty())
