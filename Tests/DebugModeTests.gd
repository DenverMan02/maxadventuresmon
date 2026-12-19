extends SceneTree

const MainScreen = preload("res://Scripts/Main.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var main_screen = MainScreen.new()
	assert(not main_screen._debug_mode_enabled)

	assert(not main_screen._advance_debug_sequence(KEY_7))
	assert(not main_screen._advance_debug_sequence(KEY_3))
	assert(not main_screen._advance_debug_sequence(KEY_5))
	assert(not main_screen._advance_debug_sequence(KEY_3))
	assert(not main_screen._advance_debug_sequence(KEY_7))
	assert(not main_screen._advance_debug_sequence(KEY_3))
	assert(not main_screen._advance_debug_sequence(KEY_4))
	assert(main_screen._advance_debug_sequence(KEY_6))
	assert(main_screen._debug_mode_enabled)

	# Once enabled, the sequence does not disable debug mode or retrigger the picker.
	assert(not main_screen._advance_debug_sequence(KEY_7))
	assert(main_screen._debug_mode_enabled)

	main_screen.free()
	print("All debug mode tests passed.")
	quit()
