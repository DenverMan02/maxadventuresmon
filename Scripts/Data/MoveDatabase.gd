extends Node

const DATA_DIRECTORY := "res://Data/Moves"
const VALID_CATEGORIES := ["physical", "special", "status"]

var _moves_by_id: Dictionary = {}
var _load_errors: Array[String] = []


func _ready() -> void:
	reload_data()


func reload_data(data_directory: String = DATA_DIRECTORY) -> bool:
	_moves_by_id.clear()
	_load_errors.clear()

	var json_files: Array[Dictionary] = []
	_collect_json_files(data_directory, false, false, false, json_files)

	for file_entry in json_files:
		var file_path := str(file_entry["path"])
		var move_id := file_path.get_file().get_basename()
		var lowercase_id := move_id.to_lower()
		var file := FileAccess.open(file_path, FileAccess.READ)
		if file == null:
			_record_error("Could not open %s (error %s)." % [file_path, FileAccess.get_open_error()])
			continue

		var parser := JSON.new()
		var parse_error := parser.parse(file.get_as_text())
		file.close()
		if parse_error != OK:
			_record_error(
				"Invalid JSON in %s, line %d: %s"
				% [file_path, parser.get_error_line(), parser.get_error_message()]
			)
			continue
		if typeof(parser.data) != TYPE_DICTIONARY:
			_record_error("%s must contain a JSON object." % file_path)
			continue

		if _moves_by_id.has(lowercase_id):
			_record_error("Duplicate move data ID: %s (%s)." % [move_id, file_path])
			continue

		var move_data: Dictionary = parser.data
		var is_unimplemented := bool(file_entry["is_unimplemented"])
		var is_dexited := bool(file_entry["is_dexited"])
		var is_debug := bool(file_entry["is_debug"])
		if not _validate_move(move_id, move_data, is_unimplemented or is_dexited):
			continue

		move_data["id"] = move_id
		move_data["is_implemented"] = not (is_unimplemented or is_dexited)
		move_data["is_dexited"] = is_dexited
		move_data["is_debug"] = is_debug
		_moves_by_id[lowercase_id] = move_data

	return _load_errors.is_empty()


func _collect_json_files(
	directory_path: String,
	inside_unimplemented_folder: bool,
	inside_dexited_folder: bool,
	inside_debug_folder: bool,
	output: Array[Dictionary]
) -> void:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		_record_error("Could not open move data directory: %s" % directory_path)
		return

	var file_names := directory.get_files()
	file_names.sort()
	for file_name in file_names:
		if file_name.to_lower().ends_with(".json"):
			output.append({
				"path": directory_path.path_join(file_name),
				"is_unimplemented": inside_unimplemented_folder,
				"is_dexited": inside_dexited_folder,
				"is_debug": inside_debug_folder
			})

	var directory_names := directory.get_directories()
	directory_names.sort()
	for directory_name in directory_names:
		var child_is_unimplemented := (
			inside_unimplemented_folder
			or directory_name.to_lower() == "unimplemented"
		)
		var child_is_dexited := (
			inside_dexited_folder
			or directory_name.to_lower() == "dexited"
		)
		var child_is_debug := (
			inside_debug_folder
			or directory_name.to_lower() == "debug"
		)
		_collect_json_files(
			directory_path.path_join(directory_name),
			child_is_unimplemented,
			child_is_dexited,
			child_is_debug,
			output
		)


func get_move(identifier: String) -> Dictionary:
	var key := identifier.to_lower()
	if not _moves_by_id.has(key):
		return {}
	var move_data: Dictionary = _moves_by_id[key]
	return move_data.duplicate(true)


func get_all_moves(include_debug: bool = false) -> Array:
	var results: Array = []
	for move_id in _moves_by_id.keys():
		var move_data: Dictionary = _moves_by_id[move_id]
		if not include_debug and bool(move_data.get("is_debug", false)):
			continue
		results.append(move_data.duplicate(true))
	results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("name", "")).to_lower() < str(b.get("name", "")).to_lower()
	)
	return results


func is_move_banned_from_pool(identifier: String) -> bool:
	var move_data := get_move(identifier)
	return bool(move_data.get("is_debug", false))


func get_loaded_count() -> int:
	return _moves_by_id.size()


func get_load_errors() -> Array[String]:
	return _load_errors.duplicate()


func _validate_move(
	move_id: String,
	data: Dictionary,
	allow_incomplete_data: bool = false
) -> bool:
	var valid := true
	if typeof(data.get("name")) != TYPE_STRING or str(data.get("name", "")).is_empty():
		_record_error("%s is missing its name." % move_id)
		valid = false
	if typeof(data.get("type")) != TYPE_STRING or str(data.get("type", "")).is_empty():
		_record_error("%s is missing its type." % move_id)
		valid = false

	if data.has("type_source") and str(data.get("type_source", "")) != "user_primary":
		_record_error("%s has an unsupported type_source." % move_id)
		valid = false

	var category: Variant = data.get("category")
	if not VALID_CATEGORIES.has(str(category)):
		if not (allow_incomplete_data and category == null):
			_record_error("%s has an invalid category." % move_id)
			valid = false

	var power: Variant = data.get("power")
	if typeof(power) != TYPE_INT and typeof(power) != TYPE_FLOAT:
		if not (allow_incomplete_data and power == null):
			_record_error("%s is missing numeric power." % move_id)
			valid = false
	elif float(power) != floor(float(power)) or float(power) < 0.0:
		_record_error("%s has invalid power." % move_id)
		valid = false
	else:
		data["power"] = int(power)

	var accuracy: Variant = data.get("accuracy")
	if accuracy != null:
		if typeof(accuracy) != TYPE_INT and typeof(accuracy) != TYPE_FLOAT:
			_record_error("%s has non-numeric accuracy." % move_id)
			valid = false
		elif (
			float(accuracy) != floor(float(accuracy))
			or float(accuracy) < 1.0
			or float(accuracy) > 101.0
		):
			_record_error("%s accuracy must be between 1 and 101, or null for moves that bypass accuracy checks." % move_id)
			valid = false
		else:
			data["accuracy"] = int(accuracy)

	var pp: Variant = data.get("pp")
	if typeof(pp) != TYPE_INT and typeof(pp) != TYPE_FLOAT:
		if not (allow_incomplete_data and pp == null):
			_record_error("%s is missing numeric PP." % move_id)
			valid = false
	else:
		var minimum_pp := 0 if move_id.to_lower() == "struggle" else 1
		if float(pp) != floor(float(pp)) or float(pp) < float(minimum_pp):
			_record_error("%s has invalid PP." % move_id)
			valid = false
		else:
			data["pp"] = int(pp)

	var priority: Variant = data.get("priority", 0)
	if typeof(priority) != TYPE_INT and typeof(priority) != TYPE_FLOAT:
		_record_error("%s has non-numeric priority." % move_id)
		valid = false
	elif float(priority) != floor(float(priority)):
		_record_error("%s priority must be a whole number." % move_id)
		valid = false
	else:
		data["priority"] = int(priority)

	if data.has("crit_ratio"):
		var crit_ratio: Variant = data["crit_ratio"]
		if (
			(typeof(crit_ratio) != TYPE_INT and typeof(crit_ratio) != TYPE_FLOAT)
			or float(crit_ratio) != floor(float(crit_ratio))
			or float(crit_ratio) < 0.0
			or float(crit_ratio) > 3.0
		):
			_record_error("%s has an invalid crit_ratio." % move_id)
			valid = false
		else:
			# JSON whole numbers may be parsed as floats; normalize for battle rules.
			data["crit_ratio"] = int(crit_ratio)

	if category == "status" and (typeof(power) == TYPE_INT or typeof(power) == TYPE_FLOAT) and int(power) != 0:
		_record_error("%s is a status move and must have zero power." % move_id)
		valid = false

	if category == "status" and not allow_incomplete_data:
		var valid_stage_stats := [
			"attack", "defense", "special_attack", "special_defense",
			"speed", "accuracy", "evasion"
		]
		if (
			not data.has("target_stat")
			or not valid_stage_stats.has(str(data.get("target_stat", "")))
			or not data.has("target_stage_change")
		):
			_record_error("%s status move needs a supported stat-stage effect." % move_id)
			valid = false
		else:
			var stage_change: Variant = data.get("target_stage_change")
			if (
				(typeof(stage_change) != TYPE_INT and typeof(stage_change) != TYPE_FLOAT)
				or float(stage_change) != floor(float(stage_change))
				or int(stage_change) == 0
				or abs(int(stage_change)) > 6
			):
				_record_error("%s status move needs a whole-number stage change from -6 to 6." % move_id)
				valid = false
			else:
				# Normalize whole-number JSON floats before the battle engine reads them.
				data["target_stage_change"] = int(stage_change)
		if not ["self", "opponent"].has(str(data.get("target", "opponent"))):
			_record_error("%s has an invalid status-move target." % move_id)
			valid = false

	return valid

func _record_error(message: String) -> void:
	_load_errors.append(message)
	push_error("[MoveDatabase] " + message)
