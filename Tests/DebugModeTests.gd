extends SceneTree

const MainScreen = preload("res://Scripts/Main.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var main_screen = MainScreen.new()
	assert(not main_screen.debug_enabled)

	var pokemon_records: Array = PokemonDatabase.get_all_pokemon(true)
	assert(pokemon_records.size() == 1025)
	var dexited_pokemon: Dictionary = PokemonDatabase.get_pokemon("Koraidon")
	assert(bool(dexited_pokemon.get("is_dexited", false)))
	assert(not dexited_pokemon.has("starting_moves"))
	assert(not dexited_pokemon.has("level_up_moves"))

	var mr_mime: Dictionary = PokemonDatabase.get_pokemon("MrMime")
	assert(str(mr_mime.get("name", "")) == "Mr. Mime")
	main_screen._reset_player_progress_at_level("MrMime", 42)
	assert(main_screen._player_level == 42)
	assert(main_screen._player_experience == ExperienceManager.get_total_experience(
		str(mr_mime.get("growth_rate", "")), 42
	))
	assert(main_screen._player_moves.is_empty())

	assert(not main_screen._advance_debug_sequence(KEY_7))
	assert(not main_screen._advance_debug_sequence(KEY_3))
	assert(not main_screen._advance_debug_sequence(KEY_5))
	assert(not main_screen._advance_debug_sequence(KEY_3))
	assert(not main_screen._advance_debug_sequence(KEY_7))
	assert(not main_screen._advance_debug_sequence(KEY_3))
	assert(not main_screen._advance_debug_sequence(KEY_4))
	assert(main_screen._advance_debug_sequence(KEY_6))
	assert(main_screen.debug_enabled)
	var restored_screen = MainScreen.new()
	restored_screen._load_debug_flag()
	assert(restored_screen.debug_enabled)
	restored_screen.free()

	# Once enabled, the sequence does not disable debug mode or retrigger the picker.
	assert(not main_screen._advance_debug_sequence(KEY_7))
	assert(main_screen.debug_enabled)

	main_screen.free()
	print("All debug mode tests passed.")
	quit()
