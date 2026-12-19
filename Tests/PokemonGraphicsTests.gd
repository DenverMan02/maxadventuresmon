extends SceneTree

const PokemonDatabaseScript = preload("res://Scripts/Data/PokemonDatabase.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var root := "user://pokemon_graphics_tests"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root))
	var file_path := root.path_join("Testmon.json")
	var initial_data := {
		"nationaldex": 1,
		"name": "Testmon",
		"generation": 1,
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
		"abilities": {"normal": ["Run Away"], "hidden": []},
		"evolutions": {"from": null, "to": []},
		"forms": []
	}
	var output := FileAccess.open(file_path, FileAccess.WRITE)
	assert(output != null)
	output.store_string(JSON.stringify(initial_data, "  ") + "\n")
	output.close()

	var database = PokemonDatabaseScript.new()
	assert(database.reload_data(root))
	assert(database.get_graphics_settings("Testmon") == {
		"scale": 4,
		"shadow": 3,
		"offset_x": 0,
		"offset_y": 0,
		"shadow_offset_x": 0,
		"shadow_offset_y_player": 0,
		"shadow_offset_y_opponent": 0
	})
	assert(database._normalize_graphics_settings({"shadow": -9})["shadow"] == -9)
	assert(database._normalize_graphics_settings({"shadow": 0})["shadow"] == 0)
	assert(database._normalize_graphics_settings({"shadow": 12})["shadow"] == 9)
	assert(database._normalize_graphics_settings({"shadow_offset_x": 900})["shadow_offset_x"] == 512)
	assert(database._normalize_graphics_settings({"shadow_offset_y_player": -900})["shadow_offset_y_player"] == -512)
	assert(database._normalize_graphics_settings({"shadow_offset_y_opponent": 900})["shadow_offset_y_opponent"] == 512)
	assert(database.ensure_graphics_settings_in_files() == 1)

	var migrated_file := FileAccess.open(file_path, FileAccess.READ)
	assert(migrated_file != null)
	var migrated_parser := JSON.new()
	assert(migrated_parser.parse(migrated_file.get_as_text()) == OK)
	migrated_file.close()
	assert(migrated_parser.data["graphics"] == {
		"scale": 4,
		"shadow": 3,
		"offset_x": 0,
		"offset_y": 0
	})

	var requested_settings := {
		"scale": 7,
		"shadow": -4,
		"offset_x": -18,
		"offset_y": 26,
		"shadow_offset_x": 34,
		"shadow_offset_y_player": -21,
		"shadow_offset_y_opponent": 17
	}
	var reload_generation_before_save: int = database._reload_generation
	assert(database.save_graphics_settings("Testmon", requested_settings))
	assert(database._reload_generation == reload_generation_before_save)
	assert(database.get_graphics_settings("Testmon") == requested_settings)

	var saved_file := FileAccess.open(file_path, FileAccess.READ)
	assert(saved_file != null)
	var parser := JSON.new()
	assert(parser.parse(saved_file.get_as_text()) == OK)
	saved_file.close()
	assert(parser.data["graphics"] == requested_settings)

	database.free()
	print("All Pokémon graphics data tests passed.")
	quit()
