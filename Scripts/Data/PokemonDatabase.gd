extends Node

const DATA_DIRECTORY := "res://Data/Pokemon"
const DEFAULT_GRAPHICS_SETTINGS := {
	"scale": 4,
	"shadow": 3,
	"offset_x": 0,
	"offset_y": 0,
	"shadow_offset_x": 0,
	"shadow_offset_y_player": 0,
	"shadow_offset_y_opponent": 0
}
const VALID_GROWTH_RATES := [
	"erratic", "fast", "medium_fast", "medium_slow", "slow", "fluctuating"
]
const STAT_KEYS := [
	"hp",
	"attack",
	"defense",
	"special_attack",
	"special_defense",
	"speed"
]

var _pokemon_by_id: Dictionary = {}
var _pokemon_file_path_by_id: Dictionary = {}
var _loaded_data_directory := DATA_DIRECTORY
var _last_save_error := ""
var _reload_generation := 0
var _pokemon_key_by_lowercase: Dictionary = {}
var _pokemon_id_by_dex: Dictionary = {}
var _load_errors: Array[String] = []


func _ready() -> void:
	reload_data()


func reload_data(data_directory: String = DATA_DIRECTORY) -> bool:
	_reload_generation += 1
	_loaded_data_directory = data_directory
	_pokemon_by_id.clear()
	_pokemon_file_path_by_id.clear()
	_pokemon_key_by_lowercase.clear()
	_pokemon_id_by_dex.clear()
	_load_errors.clear()

	var json_files: Array[Dictionary] = []
	_collect_json_files(data_directory, false, json_files)
	json_files.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
		return str(first.get("path", "")) < str(second.get("path", ""))
	)

	for file_entry in json_files:
		var file_path := str(file_entry["path"])
		var pokemon_id := file_path.get_file().get_basename()
		var lowercase_id := pokemon_id.to_lower()
		var file := FileAccess.open(file_path, FileAccess.READ)

		if file == null:
			_record_error(
				"Could not open %s (error %s)." % [file_path, FileAccess.get_open_error()]
			)
			continue

		var parser := JSON.new()
		var parse_result := parser.parse(file.get_as_text())
		file.close()

		if parse_result != OK:
			_record_error(
				"Invalid JSON in %s, line %d: %s"
				% [file_path, parser.get_error_line(), parser.get_error_message()]
			)
			continue

		if typeof(parser.data) != TYPE_DICTIONARY:
			_record_error("%s must contain a JSON object." % file_path)
			continue

		var pokemon_data: Dictionary = parser.data
		if pokemon_data.has("graphics"):
			if pokemon_data.has("base_form"):
				pokemon_data["graphics"] = _normalize_graphics_overrides(pokemon_data["graphics"])
			else:
				pokemon_data["graphics"] = _normalize_graphics_settings(pokemon_data["graphics"])
		elif not pokemon_data.has("base_form"):
			pokemon_data["graphics"] = DEFAULT_GRAPHICS_SETTINGS.duplicate(true)

		if _pokemon_key_by_lowercase.has(lowercase_id):
			_record_error("Duplicate Pokémon data ID: %s." % pokemon_id)
			continue

		if not _validate_pokemon_record(pokemon_id, pokemon_data):
			continue

		pokemon_data["id"] = pokemon_id
		pokemon_data["is_dexited"] = bool(file_entry.get("is_dexited", false))

		var dex_number := int(pokemon_data["nationaldex"])
		var is_alternate_form := pokemon_data.has("base_form")

		if not is_alternate_form and _pokemon_id_by_dex.has(dex_number):
			_record_error(
				"More than one base Pokémon record uses National Dex number %d." % dex_number
			)
			continue

		_pokemon_by_id[pokemon_id] = pokemon_data
		_pokemon_file_path_by_id[pokemon_id] = file_path
		_pokemon_key_by_lowercase[lowercase_id] = pokemon_id

		if not is_alternate_form:
			_pokemon_id_by_dex[dex_number] = pokemon_id

	_validate_evolution_references()
	_validate_form_inheritance()
	return _load_errors.is_empty()


func get_pokemon(identifier: Variant) -> Dictionary:
	var pokemon_id := ""

	if typeof(identifier) == TYPE_INT or typeof(identifier) == TYPE_FLOAT:
		pokemon_id = str(_pokemon_id_by_dex.get(int(identifier), ""))
	else:
		pokemon_id = str(
			_pokemon_key_by_lowercase.get(str(identifier).to_lower(), "")
		)

	if pokemon_id.is_empty():
		return {}

	return _resolve_form(pokemon_id, [])


func get_all_pokemon(include_dexited: bool = true) -> Array:
	var pokemon_ids: Array = _pokemon_by_id.keys()
	pokemon_ids.sort_custom(_sort_pokemon_ids)

	var results: Array = []
	for pokemon_id in pokemon_ids:
		var pokemon_data: Dictionary = _pokemon_by_id[pokemon_id]
		if not include_dexited and bool(pokemon_data.get("is_dexited", false)):
			continue
		results.append(_resolve_form(str(pokemon_id), []))

	return results


func is_pokemon_banned_from_pool(identifier: String) -> bool:
	var pokemon_data := get_pokemon(identifier)
	return bool(pokemon_data.get("is_dexited", false))


func get_graphics_settings(identifier: Variant) -> Dictionary:
	var pokemon_data := get_pokemon(identifier)
	return _normalize_graphics_settings(pokemon_data.get("graphics", DEFAULT_GRAPHICS_SETTINGS))


func get_data_path(identifier: String) -> String:
	var pokemon_id := str(_pokemon_key_by_lowercase.get(identifier.to_lower(), ""))
	return str(_pokemon_file_path_by_id.get(pokemon_id, ""))


func get_last_save_error() -> String:
	return _last_save_error


func save_graphics_settings(identifier: String, settings: Dictionary) -> bool:
	_last_save_error = ""
	var pokemon_id := str(_pokemon_key_by_lowercase.get(identifier.to_lower(), ""))
	if pokemon_id.is_empty():
		_last_save_error = "Unknown Pokémon ID: %s" % identifier
		return false
	var file_path := str(_pokemon_file_path_by_id.get(pokemon_id, ""))
	if file_path.is_empty():
		_last_save_error = "No data-file path is registered for %s." % pokemon_id
		return false

	var read_file := FileAccess.open(file_path, FileAccess.READ)
	if read_file == null:
		_last_save_error = "Could not read %s (error %s)." % [file_path, FileAccess.get_open_error()]
		return false
	var parser := JSON.new()
	var parse_result := parser.parse(read_file.get_as_text())
	read_file.close()
	if parse_result != OK or typeof(parser.data) != TYPE_DICTIONARY:
		_last_save_error = "Could not parse the Pokémon data file for %s." % pokemon_id
		return false

	var pokemon_data: Dictionary = parser.data
	var normalized_settings := _normalize_graphics_settings(settings)
	pokemon_data["graphics"] = normalized_settings
	var write_file := FileAccess.open(file_path, FileAccess.WRITE)
	if write_file == null:
		_last_save_error = "Could not write %s (error %s). Run the project from its writable source folder." % [file_path, FileAccess.get_open_error()]
		return false
	write_file.store_string(JSON.stringify(pokemon_data, "  ") + "\n")
	write_file.flush()
	write_file.close()

	# Only this Pokémon's graphics data changed. Keep the loaded database intact;
	# reloading every species on each editor adjustment causes avoidable stutter.
	_pokemon_by_id[pokemon_id]["graphics"] = normalized_settings
	return true


func ensure_graphics_settings_in_files() -> int:
	_last_save_error = ""
	var changed_count := 0
	var pokemon_ids: Array = _pokemon_file_path_by_id.keys()
	pokemon_ids.sort()
	for pokemon_value in pokemon_ids:
		var pokemon_id := str(pokemon_value)
		var file_path := str(_pokemon_file_path_by_id[pokemon_id])
		var input_file := FileAccess.open(file_path, FileAccess.READ)
		if input_file == null:
			_last_save_error = "Could not read %s (error %s)." % [file_path, FileAccess.get_open_error()]
			return -1
		var parser := JSON.new()
		var parse_result := parser.parse(input_file.get_as_text())
		input_file.close()
		if parse_result != OK or typeof(parser.data) != TYPE_DICTIONARY:
			_last_save_error = "Could not parse the Pokémon data file for %s." % pokemon_id
			return -1

		var pokemon_data: Dictionary = parser.data
		if pokemon_data.has("base_form"):
			continue
		var source_graphics_value: Variant = pokemon_data.get("graphics", {})
		var source_graphics: Dictionary = source_graphics_value if typeof(source_graphics_value) == TYPE_DICTIONARY else {}
		var normalized := _normalize_graphics_settings(source_graphics)
		# New optional shadow offsets default to zero at load time. Do not rewrite
		# every existing Pokémon file just because those optional values are absent.
		var needs_migration := false
		for required_key in ["scale", "shadow", "offset_x", "offset_y"]:
			if not source_graphics.has(required_key) or source_graphics[required_key] != normalized[required_key]:
				needs_migration = true
				break
		if not needs_migration:
			for shadow_offset_key in ["shadow_offset_x", "shadow_offset_y_player", "shadow_offset_y_opponent"]:
				if source_graphics.has(shadow_offset_key) and source_graphics[shadow_offset_key] != normalized[shadow_offset_key]:
					needs_migration = true
					break
		if not needs_migration:
			continue
		pokemon_data["graphics"] = normalized
		var output_file := FileAccess.open(file_path, FileAccess.WRITE)
		if output_file == null:
			_last_save_error = "Could not write %s (error %s). Run the project from its writable source folder." % [file_path, FileAccess.get_open_error()]
			return -1
		output_file.store_string(JSON.stringify(pokemon_data, "  ") + "\n")
		output_file.flush()
		output_file.close()
		changed_count += 1

	if changed_count > 0 and not reload_data(_loaded_data_directory):
		_last_save_error = "Graphics defaults were written, but Pokémon data reload reported errors."
		return -1
	return changed_count


func _normalize_graphics_settings(value: Variant) -> Dictionary:
	var source: Dictionary = value if typeof(value) == TYPE_DICTIONARY else {}
	return {
		"scale": clampi(int(source.get("scale", DEFAULT_GRAPHICS_SETTINGS["scale"])), 1, 16),
		"shadow": clampi(int(source.get("shadow", DEFAULT_GRAPHICS_SETTINGS["shadow"])), -9, 9),
		"offset_x": clampi(int(source.get("offset_x", DEFAULT_GRAPHICS_SETTINGS["offset_x"])), -512, 512),
		"offset_y": clampi(int(source.get("offset_y", DEFAULT_GRAPHICS_SETTINGS["offset_y"])), -512, 512),
		"shadow_offset_x": clampi(int(source.get("shadow_offset_x", DEFAULT_GRAPHICS_SETTINGS["shadow_offset_x"])), -512, 512),
		"shadow_offset_y_player": clampi(int(source.get("shadow_offset_y_player", DEFAULT_GRAPHICS_SETTINGS["shadow_offset_y_player"])), -512, 512),
		"shadow_offset_y_opponent": clampi(int(source.get("shadow_offset_y_opponent", DEFAULT_GRAPHICS_SETTINGS["shadow_offset_y_opponent"])), -512, 512)
	}


func _normalize_graphics_overrides(value: Variant) -> Dictionary:
	var source: Dictionary = value if typeof(value) == TYPE_DICTIONARY else {}
	var result: Dictionary = {}
	if source.has("scale"):
		result["scale"] = clampi(int(source["scale"]), 1, 16)
	if source.has("shadow"):
		result["shadow"] = clampi(int(source["shadow"]), -9, 9)
	if source.has("offset_x"):
		result["offset_x"] = clampi(int(source["offset_x"]), -512, 512)
	if source.has("offset_y"):
		result["offset_y"] = clampi(int(source["offset_y"]), -512, 512)
	if source.has("shadow_offset_x"):
		result["shadow_offset_x"] = clampi(int(source["shadow_offset_x"]), -512, 512)
	if source.has("shadow_offset_y_player"):
		result["shadow_offset_y_player"] = clampi(int(source["shadow_offset_y_player"]), -512, 512)
	if source.has("shadow_offset_y_opponent"):
		result["shadow_offset_y_opponent"] = clampi(int(source["shadow_offset_y_opponent"]), -512, 512)
	return result


func get_loaded_count() -> int:
	return _pokemon_by_id.size()


func get_load_errors() -> Array[String]:
	return _load_errors.duplicate()


func _collect_json_files(
	directory_path: String,
	inside_dexited_folder: bool,
	output: Array[Dictionary]
) -> void:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		_record_error("Could not open Pokémon data directory: %s" % directory_path)
		return

	var file_names := directory.get_files()
	file_names.sort()
	for file_name in file_names:
		if file_name.to_lower().ends_with(".json"):
			output.append({
				"path": directory_path.path_join(file_name),
				"is_dexited": inside_dexited_folder
			})

	var directory_names := directory.get_directories()
	directory_names.sort()
	for directory_name in directory_names:
		var child_is_dexited := (
			inside_dexited_folder or directory_name.to_lower() == "dexited"
		)
		_collect_json_files(
			directory_path.path_join(directory_name),
			child_is_dexited,
			output
		)


func _validate_pokemon_record(pokemon_id: String, data: Dictionary) -> bool:
	var is_valid := true

	var nationaldex: Variant = data.get("nationaldex")
	if typeof(nationaldex) != TYPE_INT and typeof(nationaldex) != TYPE_FLOAT:
		_record_error("%s is missing a numeric nationaldex value." % pokemon_id)
		is_valid = false
	elif float(nationaldex) != floor(float(nationaldex)):
		_record_error("%s nationaldex value must be a whole number." % pokemon_id)
		is_valid = false
	else:
		# Godot parses every JSON number as a float, so normalize whole Dex IDs.
		data["nationaldex"] = int(nationaldex)

	if typeof(data.get("name")) != TYPE_STRING or str(data.get("name", "")).is_empty():
		_record_error("%s is missing a Pokémon name." % pokemon_id)
		is_valid = false

	var is_alternate_form := data.has("base_form")
	var growth_rate := str(data.get("growth_rate", ""))
	if (not is_alternate_form or data.has("growth_rate")) and not VALID_GROWTH_RATES.has(growth_rate):
		_record_error("%s has an invalid or missing growth_rate." % pokemon_id)
		is_valid = false

	if data.has("form_type"):
		var valid_form_types := ["mega", "custom_mega", "ultra_burst", "gigantamax", "regional", "other"]
		if not valid_form_types.has(str(data["form_type"]).to_lower()):
			_record_error("%s has an invalid form_type." % pokemon_id)
			is_valid = false

	if data.has("base_exp_class"):
		var valid_exp_classes := [
			"legendary", "mythical", "paradox", "ultra_beast",
			"first_stage", "middle_stage", "fully_evolved", "standalone"
		]
		if not valid_exp_classes.has(str(data["base_exp_class"]).to_lower()):
			_record_error("%s has an invalid base_exp_class." % pokemon_id)
			is_valid = false

	if data.has("base_experience_multiplier"):
		var exp_multiplier: Variant = data["base_experience_multiplier"]
		if (typeof(exp_multiplier) != TYPE_INT and typeof(exp_multiplier) != TYPE_FLOAT) or float(exp_multiplier) < 0.0:
			_record_error("%s base_experience_multiplier must be a non-negative number." % pokemon_id)
			is_valid = false

	var types: Variant = data.get("types")
	if typeof(types) != TYPE_ARRAY or types.is_empty():
		_record_error("%s must have at least one type." % pokemon_id)
		is_valid = false

	var base_stats: Variant = data.get("base_stats")
	if typeof(base_stats) != TYPE_DICTIONARY:
		_record_error("%s is missing its base_stats object." % pokemon_id)
		is_valid = false
	else:
		for stat_name in STAT_KEYS:
			if not base_stats.has(stat_name):
				_record_error("%s is missing base_stats.%s." % [pokemon_id, stat_name])
				is_valid = false
			elif (
				typeof(base_stats[stat_name]) != TYPE_INT
				and typeof(base_stats[stat_name]) != TYPE_FLOAT
			):
				_record_error("%s has a non-numeric %s stat." % [pokemon_id, stat_name])
				is_valid = false

	if data.has("base_form") and typeof(data["base_form"]) != TYPE_STRING:
		_record_error("%s base_form must be a string file ID." % pokemon_id)
		is_valid = false

	var abilities: Variant = data.get("abilities")
	if typeof(abilities) != TYPE_DICTIONARY:
		_record_error("%s is missing its abilities object." % pokemon_id)
		is_valid = false
	else:
		for ability_slot in ["normal", "hidden"]:
			if typeof(abilities.get(ability_slot)) != TYPE_ARRAY:
				_record_error(
					"%s abilities.%s must be an array."
					% [pokemon_id, ability_slot]
				)
				is_valid = false

	return is_valid


func _validate_evolution_references() -> void:
	for pokemon_id in _pokemon_by_id:
		var pokemon_data: Dictionary = _pokemon_by_id[pokemon_id]
		var evolution_data: Variant = pokemon_data.get("evolutions", {})

		if typeof(evolution_data) != TYPE_DICTIONARY:
			_record_error("%s has an invalid evolutions object." % pokemon_id)
			continue

		var previous: Variant = evolution_data.get("from")
		if previous != null:
			_validate_evolution_reference(pokemon_id, previous, "from")

		var targets: Variant = evolution_data.get("to", [])
		if typeof(targets) != TYPE_ARRAY:
			_record_error("%s evolutions.to must be an array." % pokemon_id)
			continue

		for target in targets:
			_validate_evolution_reference(pokemon_id, target, "to")


func _validate_evolution_reference(
	source_id: String,
	reference: Variant,
	direction: String
) -> void:
	if typeof(reference) != TYPE_DICTIONARY:
		_record_error(
			"%s has an invalid evolutions.%s reference." % [source_id, direction]
		)
		return

	var target_id: Variant = reference.get("pokemon", "")
	if typeof(target_id) != TYPE_STRING or str(target_id).is_empty():
		_record_error(
			"%s evolutions.%s must identify a Pokémon by its file ID/name."
			% [source_id, direction]
		)
		return

	var target_key := str(
		_pokemon_key_by_lowercase.get(str(target_id).to_lower(), "")
	)
	if target_key.is_empty():
		var warning_message := (
			"[PokemonDatabase] %s evolutions.%s references '%s', "
			+ "but that Pokémon's data file is not loaded yet."
		) % [source_id, direction, str(target_id)]
		push_warning(warning_message)


func _validate_form_inheritance() -> void:
	for pokemon_id in _pokemon_by_id:
		var pokemon_data: Dictionary = _pokemon_by_id[pokemon_id]
		if pokemon_data.has("base_form"):
			_resolve_form(str(pokemon_id), [])


func _resolve_form(pokemon_id: String, resolution_path: Array) -> Dictionary:
	if not _pokemon_by_id.has(pokemon_id):
		return {}

	if resolution_path.has(pokemon_id):
		_record_error("Circular form inheritance detected at %s." % pokemon_id)
		return {}

	var current_data: Dictionary = _pokemon_by_id[pokemon_id].duplicate(true)
	var base_reference: Variant = current_data.get("base_form")

	if base_reference == null or str(base_reference).is_empty():
		return current_data

	var base_id := str(
		_pokemon_key_by_lowercase.get(str(base_reference).to_lower(), "")
	)
	if base_id.is_empty():
		_record_error(
			"%s inherits from unknown base form '%s'."
			% [pokemon_id, str(base_reference)]
		)
		return {}

	var next_path: Array = resolution_path.duplicate()
	next_path.append(pokemon_id)

	var base_data := _resolve_form(base_id, next_path)
	if base_data.is_empty():
		return {}

	return _deep_merge(base_data, current_data)


func _deep_merge(base_data: Dictionary, override_data: Dictionary) -> Dictionary:
	var merged: Dictionary = base_data.duplicate(true)

	for key in override_data:
		var override_value: Variant = override_data[key]
		var existing_value: Variant = merged.get(key)

		if (
			typeof(existing_value) == TYPE_DICTIONARY
			and typeof(override_value) == TYPE_DICTIONARY
		):
			merged[key] = _deep_merge(existing_value, override_value)
		elif typeof(override_value) == TYPE_DICTIONARY:
			merged[key] = override_value.duplicate(true)
		elif typeof(override_value) == TYPE_ARRAY:
			# Explicit arrays replace inherited arrays rather than merging by index.
			merged[key] = override_value.duplicate(true)
		else:
			merged[key] = override_value

	return merged


func _sort_pokemon_ids(first_id: String, second_id: String) -> bool:
	var first_data: Dictionary = _pokemon_by_id[first_id]
	var second_data: Dictionary = _pokemon_by_id[second_id]
	var first_dex := int(first_data.get("nationaldex", 0))
	var second_dex := int(second_data.get("nationaldex", 0))

	if first_dex == second_dex:
		return first_id.to_lower() < second_id.to_lower()

	return first_dex < second_dex


func _record_error(message: String) -> void:
	_load_errors.append(message)
	push_error("[PokemonDatabase] " + message)
