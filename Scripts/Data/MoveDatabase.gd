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
	_collect_json_files(data_directory, false, json_files)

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
		if not _validate_move(move_id, move_data):
			continue

		move_data["id"] = move_id
		move_data["is_implemented"] = not bool(file_entry["is_unimplemented"])
		_moves_by_id[lowercase_id] = move_data

	return _load_errors.is_empty()


func _collect_json_files(
	directory_path: String,
	inside_unimplemented_folder: bool,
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
				"is_unimplemented": inside_unimplemented_folder
			})

	var directory_names := directory.get_directories()
	directory_names.sort()
	for directory_name in directory_names:
		var child_is_unimplemented := (
			inside_unimplemented_folder
			or directory_name.to_lower() == "unimplemented"
		)
		_collect_json_files(
			directory_path.path_join(directory_name),
			child_is_unimplemented,
			output
		)


func get_move(identifier: String) -> Dictionary:
	var key := identifier.to_lower()
	if not _moves_by_id.has(key):
		return {}
	var move_data: Dictionary = _moves_by_id[key]
	return move_data.duplicate(true)


func get_all_moves() -> Array:
	var results: Array = []
	for move_id in _moves_by_id.keys():
		var move_data: Dictionary = _moves_by_id[move_id]
		results.append(move_data.duplicate(true))
	results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("name", "")).to_lower() < str(b.get("name", "")).to_lower()
	)
	return results


func get_loaded_count() -> int:
	return _moves_by_id.size()


func get_load_errors() -> Array[String]:
	return _load_errors.duplicate()


func _validate_move(move_id: String, data: Dictionary) -> bool:
	var valid := true
	if typeof(data.get("name")) != TYPE_STRING or str(data.get("name", "")).is_empty():
		_record_error("%s is missing its name." % move_id)
		valid = false
	if typeof(data.get("type")) != TYPE_STRING or str(data.get("type", "")).is_empty():
		_record_error("%s is missing its type." % move_id)
		valid = false
	if not VALID_CATEGORIES.has(str(data.get("category", ""))):
		_record_error("%s has an invalid category." % move_id)
		valid = false

	for numeric_key in ["power", "accuracy", "pp"]:
		var value: Variant = data.get(numeric_key)
		if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
			_record_error("%s is missing numeric %s." % [move_id, numeric_key])
			valid = false
		elif float(value) != floor(float(value)):
			_record_error("%s %s must be a whole number." % [move_id, numeric_key])
			valid = false

	if valid:
		var power := int(data["power"])
		var accuracy := int(data["accuracy"])
		var pp := int(data["pp"])
		if power < 0 or accuracy < 1 or accuracy > 100 or pp < 1:
			_record_error("%s has out-of-range battle values." % move_id)
			valid = false
		if str(data["category"]) == "status" and power != 0:
			_record_error("%s is a status move and must have zero power." % move_id)
			valid = false
		data["power"] = power
		data["accuracy"] = accuracy
		data["pp"] = pp

	if str(data.get("category", "")) == "status":
		if not data.has("target_stat") or not data.has("target_stage_change"):
			_record_error("%s status move needs a stat-stage effect." % move_id)
			valid = false

	return valid


func _record_error(message: String) -> void:
	_load_errors.append(message)
	push_error("[MoveDatabase] " + message)
