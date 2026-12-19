extends Node

const LOG_PATH := "user://game.log"


class SessionFileLogger extends Logger:
	var _file: FileAccess
	var _mutex := Mutex.new()

	func _init(log_file: FileAccess) -> void:
		_file = log_file

	func _log_message(message: String, is_stderr: bool) -> void:
		var level := "STDERR" if is_stderr else "INFO"
		_mutex.lock()
		if _file != null:
			_file.store_line("[%s] %s" % [level, message.trim_suffix("\n")])
			_file.flush()
		_mutex.unlock()

	func _log_error(
		function_name: String,
		file_path: String,
		source_line: int,
		code: String,
		rationale: String,
		_editor_notify: bool,
		error_type: int,
		_script_backtraces: Array[ScriptBacktrace]
	) -> void:
		var level := "ERROR"
		match error_type:
			Logger.ERROR_TYPE_WARNING:
				level = "WARNING"
			Logger.ERROR_TYPE_SCRIPT:
				level = "SCRIPT ERROR"
			Logger.ERROR_TYPE_SHADER:
				level = "SHADER ERROR"

		var message := rationale if not rationale.is_empty() else code
		if not code.is_empty() and code != message:
			message += "\n  Code: " + code

		if not file_path.is_empty():
			message += "\n  At: %s:%d" % [file_path, source_line]
		if not function_name.is_empty():
			message += " (%s)" % function_name

		_mutex.lock()
		if _file != null:
			_file.store_line("[%s] %s" % [level, message])
			_file.flush()
		_mutex.unlock()


func _init() -> void:
	# WRITE mode truncates the previous session's log on every game launch.
	var log_file := FileAccess.open(LOG_PATH, FileAccess.WRITE)
	if log_file == null:
		printerr("Could not create the game log at %s (error %s)." % [
			LOG_PATH,
			FileAccess.get_open_error()
		])
		return

	log_file.store_line("Game log started: %s" % Time.get_datetime_string_from_system())
	log_file.store_line("Log path: %s" % LOG_PATH)
	log_file.flush()
	OS.add_logger(SessionFileLogger.new(log_file))
