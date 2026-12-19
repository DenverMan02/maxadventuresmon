extends SceneTree

const BattleRules = preload("res://Scripts/Battle/BattleEngine.gd")
const TEST_ROOT := "user://recursive_data_loading_tests"


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_remove_test_directory(TEST_ROOT)

	var moves_root := TEST_ROOT.path_join("Moves")
	var pokemon_root := TEST_ROOT.path_join("Pokemon")
	_make_directory(moves_root.path_join("Nested"))
	_make_directory(moves_root.path_join("Unimplemented/Nested"))
	_make_directory(moves_root.path_join("Dexited/Nested"))
	_make_directory(moves_root.path_join("Debug/Nested"))
	_make_directory(pokemon_root.path_join("Generation999/Nested"))
	_make_directory(pokemon_root.path_join("dExItEd/Nested"))

	_write_json(moves_root.path_join("Nested/RecursiveMove.json"), {
		"name": "Recursive Move",
		"type": "Normal",
		"category": "physical",
		"power": 40,
		"accuracy": 100,
		"pp": 10
	})
	_write_json(moves_root.path_join("Unimplemented/Nested/UnfinishedMove.json"), {
		"name": "Unfinished Move",
		"type": "Normal",
		"category": "physical",
		"power": 40,
		"accuracy": 100,
		"pp": 10
	})

	_write_json(moves_root.path_join("Nested/AlwaysHitMove.json"), {
		"name": "Always Hit Move",
		"type": "Normal",
		"category": "physical",
		"power": 40,
		"accuracy": 101,
		"pp": 10,
		"priority": 0
	})
	_write_json(moves_root.path_join("Unimplemented/Nested/IncompleteMove.json"), {
		"name": "Incomplete Move",
		"type": "Normal",
		"category": null,
		"power": null,
		"accuracy": null,
		"pp": null,
		"priority": 0
	})
	_write_json(moves_root.path_join("Dexited/Nested/DexitedMove.json"), {
		"name": "Dexited Move",
		"type": "Normal",
		"category": "physical",
		"power": 40,
		"accuracy": 100,
		"pp": 10,
		"priority": 0
	})
	_write_json(moves_root.path_join("Debug/Nested/EverybodyMove.json"), {
		"name": "Everybody Move",
		"type": "Normal",
		"type_source": "user_primary",
		"category": "physical",
		"power": 40,
		"accuracy": 100,
		"pp": 35,
		"priority": 0
	})
	_write_json(moves_root.path_join("RevelationDance.json"), {
		"name": "Revelation Dance",
		"type": "Normal",
		"type_source": "user_primary",
		"category": "special",
		"power": 90,
		"accuracy": 100,
		"pp": 15,
		"priority": 0
	})

	_write_json(moves_root.path_join("NumericCritMove.json"), {
		"name": "Numeric Crit Move",
		"type": "Flying",
		"category": "physical",
		"power": 60,
		"accuracy": 100,
		"pp": 15,
		"priority": 0,
		"crit_ratio": 1
	})
	_write_json(moves_root.path_join("NumericStageMove.json"), {
		"name": "Numeric Stage Move",
		"type": "Psychic",
		"category": "status",
		"power": 0,
		"accuracy": null,
		"pp": 20,
		"priority": 0,
		"target_stat": "special_attack",
		"target_stage_change": 2,
		"target": "self"
	})
	_write_json(moves_root.path_join("Unimplemented/Nested/Struggle.json"), {
		"name": "Struggle",
		"type": "Normal",
		"category": "physical",
		"power": 50,
		"accuracy": null,
		"pp": 0,
		"priority": 0
	})
	_write_json(pokemon_root.path_join("Generation999/Nested/RecursiveMon.json"), {
		"nationaldex": 999,
		"name": "RecursiveMon",
		"growth_rate": "medium_fast",
		"types": ["Normal"],
		"base_stats": {
			"hp": 50,
			"attack": 50,
			"defense": 50,
			"special_attack": 50,
			"special_defense": 50,
			"speed": 50
		},
		"abilities": {"normal": [], "hidden": []},
		"evolutions": {"from": null, "to": []}
	})

	_write_json(pokemon_root.path_join("dExItEd/Nested/DexitedMon.json"), {
		"nationaldex": 1000,
		"name": "DexitedMon",
		"growth_rate": "medium_fast",
		"types": ["Normal"],
		"base_stats": {
			"hp": 50, "attack": 50, "defense": 50,
			"special_attack": 50, "special_defense": 50, "speed": 50
		},
		"abilities": {"normal": [], "hidden": []},
		"evolutions": {"from": null, "to": []}
	})

	assert(MoveDatabase.reload_data(moves_root))
	assert(MoveDatabase.get_loaded_count() == 10)
	assert(bool(MoveDatabase.get_move("RecursiveMove").get("is_implemented", false)))
	assert(not bool(MoveDatabase.get_move("RecursiveMove").get("is_dexited", false)))
	assert(bool(MoveDatabase.get_move("AlwaysHitMove").get("is_implemented", false)))
	assert(not bool(MoveDatabase.get_move("UnfinishedMove").get("is_implemented", true)))
	assert(not bool(MoveDatabase.get_move("IncompleteMove").get("is_implemented", true)))
	assert(MoveDatabase.get_move("IncompleteMove").get("category") == null)
	assert(bool(MoveDatabase.get_move("DexitedMove").get("is_dexited", false)))
	assert(not bool(MoveDatabase.get_move("DexitedMove").get("is_implemented", true)))
	assert(bool(MoveDatabase.get_move("EverybodyMove").get("is_debug", false)))
	assert(MoveDatabase.is_move_banned_from_pool("EverybodyMove"))
	assert(not MoveDatabase.is_move_banned_from_pool("RevelationDance"))
	assert(not bool(MoveDatabase.get_move("RevelationDance").get("is_debug", false)))
	assert(bool(MoveDatabase.get_move("RevelationDance").get("is_implemented", false)))
	assert(BattleRules.resolve_move_type(MoveDatabase.get_move("EverybodyMove"), ["Grass", "Poison"]) == "Grass")
	assert(BattleRules.resolve_move_type(MoveDatabase.get_move("RevelationDance"), ["Water", "Flying"]) == "Water")
	assert(int(MoveDatabase.get_move("EverybodyMove").get("power", 0)) == 40)
	assert(int(MoveDatabase.get_move("EverybodyMove").get("accuracy", 0)) == 100)
	assert(int(MoveDatabase.get_move("NumericCritMove").get("crit_ratio", -1)) == 1)
	assert(int(MoveDatabase.get_move("NumericStageMove").get("target_stage_change", 0)) == 2)
	assert(int(MoveDatabase.get_move("Struggle").get("pp", -1)) == 0)
	assert(not bool(MoveDatabase.get_move("NumericStageMove").get("is_implemented", false)))

	var move_pool := MoveDatabase.get_all_moves()
	var debug_move_in_default_pool := false
	for pool_move in move_pool:
		if str(pool_move.get("id", "")).to_lower() == "everybodymove":
			debug_move_in_default_pool = true
	assert(not debug_move_in_default_pool)
	assert(MoveDatabase.get_all_moves(true).size() == 7)

	var revelation_user := {
		"name": "Dancer", "level": 10, "types": ["Water", "Flying"],
		"stats": {"attack": 20, "defense": 20, "special_attack": 50, "special_defense": 20, "speed": 20},
		"stages": {}, "moves": [{"id": "RevelationDance", "pp": 15}]
	}
	var revelation_target := {
		"name": "Target", "level": 10, "types": ["Fire"],
		"stats": {"attack": 20, "defense": 20, "special_attack": 20, "special_defense": 30, "speed": 20},
		"stages": {}, "current_hp": 100
	}
	var revelation_result := BattleRules.perform_move(revelation_user, revelation_target, "RevelationDance")
	assert(str(revelation_result.get("move_type", "")) == "Water")
	assert(float(revelation_result.get("effectiveness", 0.0)) == 2.0)

	var everybody_user := revelation_user.duplicate(true)
	everybody_user["types"] = ["Grass", "Poison"]
	everybody_user["moves"] = [{"id": "EverybodyMove", "pp": 35}]
	var everybody_target := revelation_target.duplicate(true)
	everybody_target["types"] = ["Rock"]
	var everybody_result := BattleRules.perform_move(everybody_user, everybody_target, "EverybodyMove")
	assert(str(everybody_result.get("move_type", "")) == "Grass")
	assert(float(everybody_result.get("effectiveness", 0.0)) == 2.0)

	var dexited_attacker := {
		"name": "Testmon",
		"moves": [{"id": "DexitedMove", "pp": 10}]
	}
	var dexited_defender := {"name": "Target", "current_hp": 30}
	var dexited_result := BattleRules.perform_move(dexited_attacker, dexited_defender, "DexitedMove")
	assert(bool(dexited_result.get("dexited", false)))
	assert(str(dexited_result.get("message", "")).contains("cannot be used"))
	assert(str(dexited_result.get("message", "")).contains("should be forgotten"))
	assert(int(dexited_attacker["moves"][0]["pp"]) == 10)
	assert(int(dexited_defender["current_hp"]) == 30)

	var attacker := {
		"name": "Testmon",
		"moves": [{"id": "UnfinishedMove", "pp": 0}]
	}
	var defender := {"name": "Target", "current_hp": 30}
	var battle_result := BattleRules.perform_move(attacker, defender, "UnfinishedMove")
	assert(bool(battle_result.get("unimplemented", false)))
	assert(str(battle_result.get("message", "")).contains("has not been implemented yet"))
	assert(int(attacker["moves"][0]["pp"]) == 0)
	assert(int(defender["current_hp"]) == 30)

	var accurate_attacker := {
		"name": "Testmon",
		"level": 10,
		"types": ["Normal"],
		"stats": {"attack": 50, "defense": 20, "special_attack": 20, "special_defense": 20, "speed": 20},
		"stages": {"attack": 0, "defense": 0, "special_attack": 0, "special_defense": 0, "speed": 0, "accuracy": -6, "evasion": 0},
		"moves": [{"id": "AlwaysHitMove", "pp": 5}]
	}
	var evasive_defender := {
		"name": "Target",
		"level": 10,
		"types": ["Normal"],
		"stats": {"hp": 20, "attack": 20, "defense": 20, "special_attack": 20, "special_defense": 20, "speed": 20},
		"stages": {"attack": 0, "defense": 0, "special_attack": 0, "special_defense": 0, "speed": 0, "accuracy": 0, "evasion": 6},
		"current_hp": 20
	}
	var accuracy_result := BattleRules.perform_move(accurate_attacker, evasive_defender, "AlwaysHitMove")
	assert(int(accuracy_result.get("damage", 0)) > 0)
	assert(int(evasive_defender.get("current_hp", 20)) < 20)

	assert(PokemonDatabase.reload_data(pokemon_root))
	assert(PokemonDatabase.get_loaded_count() == 2)
	assert(str(PokemonDatabase.get_pokemon("RecursiveMon").get("name", "")) == "RecursiveMon")
	assert(not PokemonDatabase.is_pokemon_banned_from_pool("RecursiveMon"))
	assert(bool(PokemonDatabase.get_pokemon("DexitedMon").get("is_dexited", false)))
	assert(PokemonDatabase.is_pokemon_banned_from_pool("DexitedMon"))
	assert(PokemonDatabase.get_all_pokemon().size() == 2)
	assert(PokemonDatabase.get_all_pokemon(false).size() == 1)
	var unfinished_battler := BattleRules.create_battler("RecursiveMon", 10, [])
	assert(unfinished_battler.get("moves", []).size() == 1)
	assert(str(unfinished_battler["moves"][0].get("id", "")) == "EverybodyMove")
	assert(int(unfinished_battler["moves"][0].get("pp", 0)) == 35)
	var explicit_debug_battler := BattleRules.create_battler("RecursiveMon", 10, ["EverybodyMove"])
	assert(explicit_debug_battler.get("moves", []).size() == 1)
	assert(str(explicit_debug_battler["moves"][0].get("id", "")) == "EverybodyMove")

	assert(MoveDatabase.reload_data())
	assert(PokemonDatabase.reload_data())
	_remove_test_directory(TEST_ROOT)

	print("All recursive data loading tests passed.")
	quit()


func _make_directory(path: String) -> void:
	var error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(path)
	)
	assert(error == OK)


func _write_json(path: String, data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	assert(file != null)
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


func _remove_test_directory(path: String) -> void:
	var directory := DirAccess.open(path)
	if directory == null:
		return

	for file_name in directory.get_files():
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(path.path_join(file_name))
		)

	for directory_name in directory.get_directories():
		_remove_test_directory(path.path_join(directory_name))

	directory = null
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
