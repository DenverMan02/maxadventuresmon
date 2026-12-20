extends SceneTree

const ExpeditionRules = preload("res://Scripts/Data/ExpeditionRules.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_encounter_tables()
	_test_regular_rolls()
	_test_boss_levels()
	_test_boss_evolutions()
	print("All expedition rules tests passed.")
	quit()


func _test_encounter_tables() -> void:
	var regular := ExpeditionRules.get_regular_encounters()
	var boss := ExpeditionRules.get_boss_encounters()

	assert(ExpeditionRules.get_total_chance(regular) == 100)
	assert(ExpeditionRules.get_total_chance(boss) == 100)
	assert(regular.size() == 4)
	assert(boss.size() == 4)
	assert(int(regular[0]["chance"]) == 40)
	assert(int(regular[1]["chance"]) == 40)
	assert(int(regular[2]["chance"]) == 20)
	assert(int(regular[3]["chance"]) == 0)
	assert(int(boss[0]["chance"]) == 30)
	assert(int(boss[1]["chance"]) == 30)
	assert(int(boss[2]["chance"]) == 30)
	assert(int(boss[3]["chance"]) == 10)


func _test_regular_rolls() -> void:
	var regular := ExpeditionRules.get_regular_encounters()
	assert(ExpeditionRules.get_species_for_roll(regular, 1) == "Skwovet")
	assert(ExpeditionRules.get_species_for_roll(regular, 40) == "Skwovet")
	assert(ExpeditionRules.get_species_for_roll(regular, 41) == "Pidove")
	assert(ExpeditionRules.get_species_for_roll(regular, 80) == "Pidove")
	assert(ExpeditionRules.get_species_for_roll(regular, 81) == "Kricketot")
	assert(ExpeditionRules.get_species_for_roll(regular, 100) == "Kricketot")
	assert(ExpeditionRules.get_species_for_roll(regular, 0).is_empty())
	assert(ExpeditionRules.get_species_for_roll(regular, 101).is_empty())


func _test_boss_levels() -> void:
	assert(ExpeditionRules.get_boss_level(0) == 10)
	assert(ExpeditionRules.get_boss_level(1) == 13)
	assert(ExpeditionRules.get_boss_level(4) == 22)
	assert(ExpeditionRules.get_boss_level(8) == 34)
	assert(ExpeditionRules.get_boss_level(-1) == 10)


func _test_boss_evolutions() -> void:
	assert(ExpeditionRules.get_boss_encounter_for_roll(1, 0)["pokemon"] == "Skwovet")
	assert(ExpeditionRules.get_boss_encounter_for_roll(61, 0)["pokemon"] == "Kricketune")
	assert(ExpeditionRules.get_boss_encounter_for_roll(31, 1)["pokemon"] == "Pidove")
	assert(ExpeditionRules.get_boss_encounter_for_roll(31, 8)["pokemon"] == "Unfezant")
	assert(ExpeditionRules.get_boss_encounter_for_roll(91, 8)["pokemon"] == "Sunkern")
	assert(ExpeditionRules.get_boss_encounter_for_roll(31, 8)["level"] == 34)
