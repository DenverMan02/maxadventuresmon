extends Control

class GameSelectionCursor extends Control:
	func _draw() -> void:
		var outline := PackedVector2Array([
			Vector2(0, 0),
			Vector2(18, 10),
			Vector2(0, 20),
			Vector2(4, 10)
		])
		draw_colored_polygon(outline, Color(0.06, 0.12, 0.10, 1.0))
		var fill := PackedVector2Array([
			Vector2(2, 3),
			Vector2(14, 10),
			Vector2(2, 17)
		])
		draw_colored_polygon(fill, Color(1.0, 0.91, 0.63, 1.0))

class SafeSpinBox extends SpinBox:
	func _gui_input(event: InputEvent) -> void:
		if (
			event is InputEventMouseButton
			and event.button_index == MOUSE_BUTTON_RIGHT
		):
			get_viewport().set_input_as_handled()

const SAVE_PATH := "user://profile.cfg"
const STARTER_IDS: Array[String] = ["Bulbasaur", "Charmander", "Squirtle"]

const COLOR_BACKGROUND := Color(0.035, 0.047, 0.075, 1.0)
const COLOR_PANEL := Color(0.075, 0.095, 0.14, 1.0)
const COLOR_PANEL_HIGHLIGHT := Color(0.09, 0.14, 0.17, 1.0)
const COLOR_ACCENT := Color(0.38, 0.86, 0.68, 1.0)
const COLOR_TEXT := Color(0.93, 0.96, 1.0)
const COLOR_MUTED := Color(0.62, 0.70, 0.82)
const COLOR_INK := Color(0.08, 0.13, 0.18, 1.0)
const COLOR_CREAM := Color(0.96, 0.97, 0.90, 0.97)
const COLOR_BORDER := Color(0.13, 0.20, 0.26, 1.0)
const FONT_PIXEL = preload("res://Fonts/power clear.ttf")
const FONT_PIXEL_BOLD = preload("res://Fonts/power clear bold.ttf")
const FONT_BODY = FONT_PIXEL
const FONT_BOLD = FONT_PIXEL_BOLD
const FONT_TEXT = FONT_PIXEL
const POKEMON_SPRITE_PIXEL_SCALE := 4
const BATTLE_ART_PIXEL_SCALE := 2
const POKEMON_SHADOW_OPACITY := 100.0 / 255.0
const ALPHA_EYE_GLOW_TEXTURE_SCALE := 4
const ALPHA_EYE_GLOW_RADIUS := 4.5
const ALPHA_EYE_GLOW_SIGMA := 1.7
const ALPHA_EYE_GLOW_OPACITY := 0.62
const POKEMON_SHADOW_VERTICAL_SCALE := 0.25
const POKEMON_SHADOW_HORIZONTAL_STEP := 0.1
const POKEMON_SHADOW_VERTICAL_STEP := 0.025
const BATTLE_GRASS_BACKGROUND := "res://Assets/Backgrounds/Battles/grass_morning_bg.png"
const BATTLE_GRASS_PLATFORM := "res://Assets/Backgrounds/Battles/grass_morning_base.png"

const BattleEngineScript = preload("res://Scripts/Battle/BattleEngine.gd")
const OverworldScript = preload("res://Scripts/World/Overworld.gd")
const RouteGeneratorTestScript = preload("res://Scripts/World/RouteGeneratorTest.gd")
const ExpeditionRulesScript = preload("res://Scripts/Data/ExpeditionRules.gd")
const IndividualValueRules = preload("res://Scripts/Data/IndividualValueRules.gd")
const NatureRules = preload("res://Scripts/Data/NatureRules.gd")
const STARTING_LEVEL := 7
const SAVE_VERSION := 4
const DEBUG_INPUT_SEQUENCE := [KEY_7, KEY_3, KEY_4, KEY_6]

var debug_enabled := false
var _debug_sequence_progress := 0
var _debug_selection_return_page := ""
var _debug_pokemon_records: Array = []
var _debug_selected_pokemon := ""
var _debug_pokemon_search: LineEdit
var _debug_pokemon_selector: OptionButton
var _debug_level_selector: SpinBox
var _debug_preview_column: VBoxContainer
var _debug_selection_status: Label
var _debug_confirm_button: Button
var _pokemon_editor_records: Array = []
var _pokemon_editor_selected_id := ""
var _pokemon_editor_search: LineEdit
var _pokemon_editor_selector: OptionButton
var _pokemon_editor_scale_input: SpinBox
var _pokemon_editor_shadow_size_input: SpinBox
var _pokemon_editor_offset_x_input: SpinBox
var _pokemon_editor_offset_y_input: SpinBox
var _pokemon_editor_shadow_offset_x_input: SpinBox
var _pokemon_editor_shadow_offset_y_player_input: SpinBox
var _pokemon_editor_shadow_offset_y_opponent_input: SpinBox
var _pokemon_editor_status: Label
var _pokemon_editor_preview_stage: Control
var _pokemon_editor_preview_sprite: TextureRect
var _pokemon_editor_preview_shadow: TextureRect
var _pokemon_editor_preview_missing_label: Label
var _pokemon_editor_preview_species_id := ""
var _pokemon_shadow_texture_cache: Dictionary = {}
var _pokemon_alpha_outline_texture_cache: Dictionary = {}
var _pokemon_alpha_appearance_texture_cache: Dictionary = {}
var _pokemon_editor_controls_populating := false
var _pokemon_editor_migration_message := ""
var _pokemon_editor_migration_failed := false
var _active_screen_title := ""

var _selected_starter := ""
var _current_starter := ""
var _selection_return_page := ""
var _starter_cards: Dictionary = {}
var _starter_buttons: Dictionary = {}
var _selection_status: Label
var _confirm_starter_button: Button
var _player_level: int = STARTING_LEVEL
var _player_experience: int = 0
var _player_moves: Array[String] = []
var _player_ivs: Dictionary = {}
var _player_nature := ""
var _battle_player: Dictionary = {}
var _battle_enemy: Dictionary = {}
var _battle_log_text := ""
var _battle_experience_awarded := 0
var _battle_active := false
var _battle_awards_experience := true
var _battle_menu_state := "commands"
var _battle_escaped := false
var _battle_party: Array[Dictionary] = []
var _battle_active_party_index := 0
var _overworld_active := false
var _game_selection_cursor: Control
var _party_screen_active := false
var _party_selected_section := "Summary"


func _ready() -> void:
	_apply_interface_theme()
	_load_debug_flag()
	_current_starter = _load_saved_starter()
	if _current_starter.is_empty():
		_show_starter_selection()
	else:
		_load_player_progress()
		_show_main_menu()

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	if _overworld_active:
		if key_event.keycode == KEY_ESCAPE:
			_show_main_menu()
			get_viewport().set_input_as_handled()
		return

	if not debug_enabled and _advance_debug_sequence(key_event.keycode):
		if _active_screen_title == "Settings":
			_debug_selection_return_page = "settings"
		elif _current_starter.is_empty():
			_debug_selection_return_page = "starter_selection"
		else:
			_debug_selection_return_page = "main_menu"
		call_deferred("_show_debug_starter_selection")
		get_viewport().set_input_as_handled()
		return

	var direction := Vector2.ZERO
	match key_event.keycode:
		KEY_UP:
			direction = Vector2.UP
		KEY_DOWN:
			direction = Vector2.DOWN
		KEY_LEFT:
			direction = Vector2.LEFT
		KEY_RIGHT:
			direction = Vector2.RIGHT
		_:
			return

	if _party_screen_active:
		if direction == Vector2.LEFT:
			_change_party_section(-1)
			get_viewport().set_input_as_handled()
			return
		if direction == Vector2.RIGHT:
			_change_party_section(1)
			get_viewport().set_input_as_handled()
			return

	if _move_game_selection(direction):
		get_viewport().set_input_as_handled()


func _advance_debug_sequence(keycode: int) -> bool:
	if debug_enabled:
		return false

	var expected_key := int(DEBUG_INPUT_SEQUENCE[_debug_sequence_progress])
	if keycode == expected_key:
		_debug_sequence_progress += 1
	else:
		_debug_sequence_progress = 1 if keycode == int(DEBUG_INPUT_SEQUENCE[0]) else 0

	if _debug_sequence_progress < DEBUG_INPUT_SEQUENCE.size():
		return false

	_debug_sequence_progress = 0
	debug_enabled = true
	_save_debug_flag()
	return true


func _load_debug_flag() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		debug_enabled = bool(config.get_value("developer", "debug_enabled", false))


func _save_debug_flag() -> void:
	var config := ConfigFile.new()
	var load_error := config.load(SAVE_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		return
	config.set_value("developer", "debug_enabled", debug_enabled)
	config.save(SAVE_PATH)


func _change_party_section(direction: int) -> void:
	var sections: Array[String] = ["Summary", "Stats", "Moves", "Abilities", "Other"]
	var current_index := sections.find(_party_selected_section)
	if current_index < 0:
		current_index = 0
	var next_index := posmod(current_index + direction, sections.size())
	_party_selected_section = sections[next_index]
	call_deferred("_show_party_screen", _party_selected_section)

func _move_game_selection(direction: Vector2) -> bool:
	var controls: Array[Control] = []
	_collect_game_controls(self, controls)
	if controls.is_empty():
		return false

	var current: Control = get_viewport().gui_get_focus_owner()
	if current == null or not controls.has(current):
		controls[0].grab_focus()
		return true

	var direction_normalized := direction.normalized()
	var current_center := current.get_global_rect().get_center()
	var best_candidate: Control = null
	var best_score := INF

	for candidate in controls:
		if candidate == current:
			continue
		var delta := candidate.get_global_rect().get_center() - current_center
		var forward_distance := delta.dot(direction_normalized)
		if forward_distance <= 0.0:
			continue

		var lateral_distance := absf(
			delta.x * direction_normalized.y - delta.y * direction_normalized.x
		)
		var score := forward_distance + lateral_distance * 1.5
		if score < best_score:
			best_score = score
			best_candidate = candidate

	if best_candidate != null:
		best_candidate.grab_focus()
	return true


func _collect_game_controls(node: Node, controls: Array[Control]) -> void:
	for child in node.get_children():
		if child is Control:
			var control := child as Control
			var disabled_button := control is BaseButton and (control as BaseButton).disabled
			if (
				control != _game_selection_cursor
				and control.focus_mode != Control.FOCUS_NONE
				and control.is_visible_in_tree()
				and not disabled_button
				and not control.get_global_rect().size.is_zero_approx()
			):
				controls.append(control)
		_collect_game_controls(child, controls)


func _setup_game_navigation() -> void:
	await get_tree().process_frame

	if is_instance_valid(_game_selection_cursor):
		_game_selection_cursor.queue_free()

	var cursor := GameSelectionCursor.new()
	cursor.custom_minimum_size = Vector2(20, 20)
	cursor.size = Vector2(20, 20)
	cursor.z_index = 100
	cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cursor.visible = false
	add_child(cursor)
	_game_selection_cursor = cursor

	var controls: Array[Control] = []
	_collect_game_controls(self, controls)
	for control in controls:
		var mouse_callback := Callable(self, "_on_game_control_mouse_entered").bind(control)
		if not control.mouse_entered.is_connected(mouse_callback):
			control.mouse_entered.connect(mouse_callback)
		var focus_callback := Callable(self, "_on_game_control_focus_entered").bind(control)
		if not control.focus_entered.is_connected(focus_callback):
			control.focus_entered.connect(focus_callback)

	var first_control: Control = null
	if (
		_active_screen_title == "Choose a starter"
		or _active_screen_title == "Choose a different starter"
	) and not _selected_starter.is_empty():
		var selected_starter_value: Variant = _starter_buttons.get(_selected_starter)
		if selected_starter_value is Control:
			first_control = selected_starter_value as Control

	if first_control == null:
		for control in controls:
			if control.is_in_group("game_navigation_primary"):
				first_control = control
				break
	if first_control == null and not controls.is_empty():
		first_control = controls[0]
	if first_control != null:
		first_control.grab_focus()
		_update_game_selection_cursor(first_control)
		if (
			_active_screen_title == "Field Camp"
			or _active_screen_title == "Choose a starter"
			or _active_screen_title == "Choose a different starter"
		):
			_synchronize_menu_highlights(first_control)


func _on_game_control_mouse_entered(control: Control) -> void:
	if is_instance_valid(control) and control.focus_mode != Control.FOCUS_NONE:
		control.grab_focus()


func _on_game_control_focus_entered(control: Control) -> void:
	_update_game_selection_cursor(control)
	if (
		_active_screen_title == "Field Camp"
		or _active_screen_title == "Choose a starter"
		or _active_screen_title == "Choose a different starter"
	):
		_synchronize_menu_highlights(control)


func _synchronize_menu_highlights(selected_control: Control) -> void:
	var controls: Array[Control] = []
	_collect_game_controls(self, controls)
	for control in controls:
		if not (control is Button):
			continue
		var normal_style: StyleBox = control.get_theme_stylebox("normal")
		var focus_style: StyleBox = control.get_theme_stylebox("focus")
		if normal_style == null:
			continue
		var hover_style: StyleBox = (
			focus_style if control == selected_control and focus_style != null else normal_style
		)
		control.add_theme_stylebox_override("hover", hover_style)


func _update_game_selection_cursor(control: Control) -> void:
	if (
		not is_instance_valid(_game_selection_cursor)
		or not is_instance_valid(control)
		or not control.is_visible_in_tree()
	):
		return

	var rect := control.get_global_rect()
	_game_selection_cursor.global_position = Vector2(
		rect.position.x - _game_selection_cursor.size.x - 5.0,
		rect.position.y + (rect.size.y - _game_selection_cursor.size.y) * 0.5
	)
	_game_selection_cursor.visible = true


func _get_growth_rate(pokemon_id: String) -> String:
	var pokemon: Dictionary = PokemonDatabase.get_pokemon(pokemon_id)
	return str(pokemon.get("growth_rate", ExperienceManager.DEFAULT_GROWTH_RATE))


func _load_player_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		_reset_player_progress(_current_starter)
		return

	var growth_rate := _get_growth_rate(_current_starter)
	var save_version := int(config.get_value("player", "save_version", 0))
	var saved_experience := maxi(int(config.get_value("player", "experience", 0)), 0)

	if save_version < 2:
		var legacy_level := STARTING_LEVEL
		if config.has_section_key("player", "experience"):
			legacy_level = _legacy_level_from_experience(saved_experience)
		_player_level = legacy_level
		_player_experience = ExperienceManager.get_total_experience(growth_rate, _player_level)
	else:
		_player_experience = saved_experience
		_player_level = ExperienceManager.get_level_for_experience(growth_rate, _player_experience)

	var saved_ivs_value: Variant = config.get_value("player", "ivs", {})
	var saved_ivs: Dictionary = (
		saved_ivs_value if typeof(saved_ivs_value) == TYPE_DICTIONARY else {}
	)
	_player_ivs = IndividualValueRules.normalize_ivs(saved_ivs)

	_player_nature = str(config.get_value("player", "nature", ""))
	if not NatureRules.is_valid_nature(_player_nature):
		_player_nature = NatureRules.generate_nature(
			PokemonDatabase.get_pokemon(_current_starter)
		)

	_player_moves.clear()
	var saved_moves: Variant = config.get_value("player", "moves", [])
	if typeof(saved_moves) == TYPE_ARRAY:
		for move_value in saved_moves:
			var move_id := str(move_value)
			if (
				not move_id.is_empty()
				and not MoveDatabase.is_move_banned_from_pool(move_id)
				and not MoveDatabase.get_move(move_id).is_empty()
				and not _player_moves.has(move_id)
				and _player_moves.size() < 4
			):
				_player_moves.append(move_id)

	if _player_moves.is_empty():
		_player_moves = _get_moves_for_level(_current_starter, _player_level)

	_save_starter(_current_starter)


func _reset_player_progress(pokemon_id: String) -> void:
	_reset_player_progress_at_level(pokemon_id, STARTING_LEVEL)


func _reset_player_progress_at_level(pokemon_id: String, level: int) -> void:
	_player_ivs = IndividualValueRules.generate_ivs()
	_player_nature = NatureRules.generate_nature(PokemonDatabase.get_pokemon(pokemon_id))
	_player_level = clampi(level, 1, 100)
	var growth_rate := _get_growth_rate(pokemon_id) if not pokemon_id.is_empty() else ExperienceManager.DEFAULT_GROWTH_RATE
	_player_experience = ExperienceManager.get_total_experience(growth_rate, _player_level)
	_player_moves = _get_moves_for_level(pokemon_id, _player_level)


func _level_from_experience(total_experience: int) -> int:
	return ExperienceManager.get_level_for_experience(
		_get_growth_rate(_current_starter),
		total_experience
	)


func _legacy_level_from_experience(total_experience: int) -> int:
	var legacy_level := 1
	while legacy_level < 100 and total_experience >= (legacy_level + 1) * (legacy_level + 1) * (legacy_level + 1):
		legacy_level += 1
	return legacy_level


func _get_moves_for_level(pokemon_id: String, level: int) -> Array[String]:
	var pokemon: Dictionary = PokemonDatabase.get_pokemon(pokemon_id)
	var result: Array[String] = []

	for move_value in pokemon.get("starting_moves", []):
		var move_id := str(move_value)
		if (
			not move_id.is_empty()
			and not MoveDatabase.is_move_banned_from_pool(move_id)
			and not MoveDatabase.get_move(move_id).is_empty()
		):
			if not result.has(move_id):
				result.append(move_id)

	for learn_entry in pokemon.get("level_up_moves", []):
		if typeof(learn_entry) != TYPE_DICTIONARY:
			continue
		if int(learn_entry.get("level", 101)) > level:
			continue
		var move_id := str(learn_entry.get("move", ""))
		if (
			not move_id.is_empty()
			and not MoveDatabase.is_move_banned_from_pool(move_id)
			and not MoveDatabase.get_move(move_id).is_empty()
		):
			if not result.has(move_id):
				result.append(move_id)

	while result.size() > 4:
		result.remove_at(0)
	return result


func _load_saved_starter() -> String:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return ""

	var saved_id := str(config.get_value("player", "starter", ""))
	if saved_id.is_empty():
		return ""

	var pokemon: Dictionary = PokemonDatabase.get_pokemon(saved_id)
	if pokemon.is_empty():
		return ""

	# The save stores the stable filename ID, not the display name. Names such as
	# "Mr. Mime" and "Type: Null" are not valid data IDs.
	return saved_id


func _save_starter(starter_id: String):
	var config := ConfigFile.new()
	var load_error := config.load(SAVE_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		return load_error

	config.set_value("player", "save_version", SAVE_VERSION)
	config.set_value("player", "starter", starter_id)
	config.set_value("player", "level", _player_level)
	config.set_value("player", "experience", _player_experience)
	config.set_value("player", "moves", _player_moves)
	config.set_value("player", "ivs", _player_ivs)
	config.set_value("player", "nature", _player_nature)
	config.set_value("developer", "debug_enabled", debug_enabled)
	return config.save(SAVE_PATH)


func _clear_screen() -> void:
	# The previous screen may contain the button whose signal opened the next screen.
	# queue_free() keeps that emitter alive until the current signal has finished.
	for child in get_children():
		child.queue_free()

	_starter_cards.clear()
	_starter_buttons.clear()
	_selection_status = null
	_confirm_starter_button = null
	_debug_pokemon_search = null
	_debug_pokemon_selector = null
	_debug_level_selector = null
	_debug_preview_column = null
	_debug_selection_status = null
	_debug_confirm_button = null
	_pokemon_editor_search = null
	_pokemon_editor_selector = null
	_pokemon_editor_scale_input = null
	_pokemon_editor_shadow_size_input = null
	_pokemon_editor_offset_x_input = null
	_pokemon_editor_offset_y_input = null
	_pokemon_editor_shadow_offset_x_input = null
	_pokemon_editor_shadow_offset_y_player_input = null
	_pokemon_editor_shadow_offset_y_opponent_input = null
	_pokemon_editor_status = null
	_pokemon_editor_preview_stage = null
	_pokemon_editor_preview_sprite = null
	_pokemon_editor_preview_shadow = null
	_pokemon_editor_preview_missing_label = null
	_pokemon_editor_preview_species_id = ""


func _begin_screen(title_text: String, subtitle_text: String = "") -> VBoxContainer:
	_overworld_active = false
	_active_screen_title = title_text
	_party_screen_active = false
	_clear_screen()

	var background := ColorRect.new()
	background.color = COLOR_BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 64)
	margin.add_theme_constant_override("margin_top", 42)
	margin.add_theme_constant_override("margin_right", 64)
	margin.add_theme_constant_override("margin_bottom", 34)
	add_child(margin)

	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 22)
	var screen_theme := Theme.new()
	screen_theme.default_font = FONT_TEXT
	screen_theme.default_font_size = 20
	page.theme = screen_theme
	margin.add_child(page)

	var header := VBoxContainer.new()
	header.add_theme_constant_override("separation", 2)
	page.add_child(header)

	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_font_override("font", FONT_BOLD)
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", COLOR_TEXT)
	header.add_child(title)

	if not subtitle_text.is_empty():
		var subtitle := Label.new()
		subtitle.text = subtitle_text
		subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		subtitle.add_theme_font_size_override("font_size", 16)
		subtitle.add_theme_color_override("font_color", COLOR_MUTED)
		header.add_child(subtitle)

	call_deferred("_setup_game_navigation")
	return page

func _show_starter_selection() -> void:
	var title_text := "Choose a starter"
	var subtitle_text := ""
	if not _selection_return_page.is_empty():
		title_text = "Choose a different starter"
		subtitle_text = "Choosing a different starter resets your progress."

	var page := _begin_screen(title_text, subtitle_text)

	var selection_layout := HBoxContainer.new()
	selection_layout.add_theme_constant_override("separation", 32)
	selection_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(selection_layout)

	var gift_column := VBoxContainer.new()
	gift_column.custom_minimum_size.x = 760
	gift_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gift_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gift_column.alignment = BoxContainer.ALIGNMENT_CENTER
	gift_column.add_theme_constant_override("separation", 14)
	selection_layout.add_child(gift_column)

	var choices := HBoxContainer.new()
	choices.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	choices.add_theme_constant_override("separation", 18)
	gift_column.add_child(choices)

	for starter_id in STARTER_IDS:
		choices.add_child(_build_starter_choice_button(starter_id))

	var preview := PanelContainer.new()
	preview.custom_minimum_size = Vector2(460, 540)
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	preview.add_theme_stylebox_override(
		"panel",
		_make_panel_style(Color(0.075, 0.095, 0.135, 1.0), Color(0.27, 0.37, 0.40, 1.0), 1)
	)
	selection_layout.add_child(preview)

	var preview_column := VBoxContainer.new()
	preview_column.alignment = BoxContainer.ALIGNMENT_CENTER
	preview_column.add_theme_constant_override("separation", 12)
	preview.add_child(preview_column)

	if _selected_starter.is_empty():
		var unopened_ball := _create_item_icon("POKEBALL", Vector2(192, 192))
		unopened_ball.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		unopened_ball.modulate = Color(1.0, 1.0, 1.0, 0.55)
		preview_column.add_child(unopened_ball)
	else:
		var pokemon: Dictionary = PokemonDatabase.get_pokemon(_selected_starter)
		var pokemon_types: Array = pokemon.get("types", [])

		var sprite := _create_pokemon_sprite(_selected_starter, Vector2(384, 384))
		sprite.flip_h = true
		sprite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preview_column.add_child(sprite)

		var name_label := Label.new()
		name_label.text = str(pokemon.get("name", _selected_starter))
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_override("font", FONT_BOLD)
		name_label.add_theme_font_size_override("font_size", 32)
		name_label.add_theme_color_override("font_color", COLOR_TEXT)
		preview_column.add_child(name_label)

		var type_row := HBoxContainer.new()
		type_row.alignment = BoxContainer.ALIGNMENT_CENTER
		type_row.add_theme_constant_override("separation", 8)
		preview_column.add_child(type_row)
		_add_type_badges(type_row, pokemon_types)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 16)
	footer.alignment = BoxContainer.ALIGNMENT_END
	page.add_child(footer)

	_selection_status = Label.new()
	_selection_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_selection_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_selection_status.visible = false
	_selection_status.add_theme_font_size_override("font_size", 16)
	_selection_status.add_theme_color_override("font_color", Color(0.95, 0.48, 0.42, 1.0))
	footer.add_child(_selection_status)

	if not _selection_return_page.is_empty():
		var cancel_button := _make_button(
			"Cancel",
			Callable(self, "_cancel_starter_selection"),
			50.0
		)
		cancel_button.custom_minimum_size.x = 150.0
		footer.add_child(cancel_button)

	_confirm_starter_button = _make_button(
		"Choose starter",
		Callable(self, "_confirm_starter"),
		50.0
	)
	_confirm_starter_button.custom_minimum_size.x = 230.0
	_confirm_starter_button.disabled = _selected_starter.is_empty()
	footer.add_child(_confirm_starter_button)

	_refresh_starter_cards()

func _build_starter_choice_button(starter_id: String) -> Button:
	var pokemon: Dictionary = PokemonDatabase.get_pokemon(starter_id)
	var pokemon_types: Array = pokemon.get("types", [])

	var choice := Button.new()
	choice.custom_minimum_size = Vector2(220, 245)
	choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	choice.focus_mode = Control.FOCUS_ALL
	choice.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	choice.add_to_group("game_navigation_primary")
	choice.pressed.connect(
		Callable(self, "_on_starter_selected").bind(starter_id),
		CONNECT_DEFERRED
	)

	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 8)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	choice.add_child(column)

	var ball := _create_item_icon("POKEBALL", Vector2(128, 128))
	ball.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(ball)

	var name_label := Label.new()
	name_label.text = str(pokemon.get("name", starter_id))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_override("font", FONT_BOLD)
	name_label.add_theme_font_size_override("font_size", 24)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(name_label)

	var type_row := HBoxContainer.new()
	type_row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(type_row)
	_add_type_badges(type_row, pokemon_types)

	_starter_buttons[starter_id] = choice
	return choice

func _on_starter_selected(starter_id: String) -> void:
	_selected_starter = starter_id
	_show_starter_selection()

func _refresh_starter_cards() -> void:
	for starter_id in STARTER_IDS:
		var choice: Button = _starter_buttons.get(starter_id)
		if not is_instance_valid(choice):
			continue

		var pokemon: Dictionary = PokemonDatabase.get_pokemon(starter_id)
		var pokemon_types: Array = pokemon.get("types", [])
		var primary_type := str(pokemon_types[0]) if not pokemon_types.is_empty() else "Normal"
		var accent := _get_type_color(primary_type)
		var selected := starter_id == _selected_starter

		var normal_fill := Color(0.12, 0.16, 0.18, 1.0) if selected else Color(0.055, 0.075, 0.105, 0.30)
		var select_fill := normal_fill if selected else Color(0.09, 0.13, 0.16, 0.95)
		var pressed_fill := Color(0.09, 0.13, 0.15, 1.0)
		var normal_border := accent if selected else Color(0.23, 0.31, 0.36, 1.0)
		var select_border := accent if selected else Color(0.91, 0.95, 0.87, 1.0)
		var pressed_border := accent if selected else Color(0.43, 0.51, 0.55, 1.0)
		var select_style := _make_flat_style(select_fill, select_border, 3 if selected else 2, 5)

		choice.add_theme_stylebox_override(
			"normal",
			_make_flat_style(normal_fill, normal_border, 3 if selected else 1, 5)
		)
		choice.add_theme_stylebox_override("hover", select_style)
		choice.add_theme_stylebox_override("focus", select_style)
		choice.add_theme_stylebox_override(
			"pressed",
			_make_flat_style(pressed_fill, pressed_border, 3 if selected else 1, 5)
		)
		choice.add_theme_stylebox_override(
			"hover_pressed",
			_make_flat_style(pressed_fill, pressed_border, 3 if selected else 1, 5)
		)


func _show_debug_starter_selection() -> void:
	_debug_pokemon_records = PokemonDatabase.get_all_pokemon(true)
	if _debug_pokemon_records.is_empty():
		_show_starter_selection()
		return

	if _debug_selected_pokemon.is_empty():
		_debug_selected_pokemon = _current_starter if not _current_starter.is_empty() else "Bulbasaur"
	if PokemonDatabase.get_pokemon(_debug_selected_pokemon).is_empty():
		_debug_selected_pokemon = "Bulbasaur"

	var subtitle := "Choose any species and starting level."
	if not _current_starter.is_empty():
		subtitle = "This replaces your current starter and resets its progress."

	var page := _begin_screen("Debug starter", subtitle)
	var content := HBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 36)
	page.add_child(content)

	var controls := VBoxContainer.new()
	controls.custom_minimum_size.x = 440.0
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	controls.add_theme_constant_override("separation", 14)
	content.add_child(controls)

	var pokemon_label := Label.new()
	pokemon_label.text = "Pokémon"
	pokemon_label.add_theme_font_override("font", FONT_BOLD)
	pokemon_label.add_theme_font_size_override("font_size", 20)
	pokemon_label.add_theme_color_override("font_color", COLOR_TEXT)
	controls.add_child(pokemon_label)

	_debug_pokemon_search = LineEdit.new()
	_debug_pokemon_search.placeholder_text = "Search by name or Pokédex number"
	_debug_pokemon_search.custom_minimum_size.y = 48.0
	_debug_pokemon_search.add_theme_font_override("font", FONT_TEXT)
	_debug_pokemon_search.add_theme_font_size_override("font_size", 18)
	_debug_pokemon_search.text_changed.connect(_on_debug_pokemon_search_changed)
	controls.add_child(_debug_pokemon_search)

	_debug_pokemon_selector = OptionButton.new()
	_debug_pokemon_selector.custom_minimum_size.y = 54.0
	_debug_pokemon_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_debug_pokemon_selector.focus_mode = Control.FOCUS_ALL
	_debug_pokemon_selector.add_theme_font_override("font", FONT_TEXT)
	_debug_pokemon_selector.add_theme_font_size_override("font_size", 18)
	_debug_pokemon_selector.item_selected.connect(_on_debug_pokemon_option_selected)
	controls.add_child(_debug_pokemon_selector)

	var level_row := HBoxContainer.new()
	level_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	level_row.add_theme_constant_override("separation", 16)
	controls.add_child(level_row)

	var level_label := Label.new()
	level_label.text = "Starting level"
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_label.add_theme_font_override("font", FONT_BOLD)
	level_label.add_theme_font_size_override("font_size", 20)
	level_label.add_theme_color_override("font_color", COLOR_TEXT)
	level_row.add_child(level_label)

	_debug_level_selector = SafeSpinBox.new()
	_debug_level_selector.min_value = 1
	_debug_level_selector.max_value = 100
	_debug_level_selector.step = 1
	_debug_level_selector.value = clampi(_player_level, 1, 100)
	_debug_level_selector.custom_minimum_size = Vector2(150.0, 52.0)
	_debug_level_selector.add_theme_font_override("font", FONT_TEXT)
	_debug_level_selector.add_theme_font_size_override("font_size", 20)
	level_row.add_child(_debug_level_selector)

	var note := Label.new()
	note.text = "All National Dex species are available here, including Dexited Pokémon."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 16)
	note.add_theme_color_override("font_color", COLOR_MUTED)
	controls.add_child(note)

	var preview := PanelContainer.new()
	preview.custom_minimum_size = Vector2(440.0, 450.0)
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	preview.add_theme_stylebox_override(
		"panel",
		_make_panel_style(Color(0.075, 0.095, 0.135, 1.0), Color(0.27, 0.37, 0.40, 1.0), 1)
	)
	content.add_child(preview)

	_debug_preview_column = VBoxContainer.new()
	_debug_preview_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_debug_preview_column.add_theme_constant_override("separation", 10)
	preview.add_child(_debug_preview_column)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 14)
	page.add_child(footer)

	_debug_selection_status = Label.new()
	_debug_selection_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_debug_selection_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_debug_selection_status.visible = false
	_debug_selection_status.add_theme_font_size_override("font_size", 16)
	_debug_selection_status.add_theme_color_override("font_color", Color(0.95, 0.48, 0.42, 1.0))
	footer.add_child(_debug_selection_status)

	var cancel_button := _make_button(
		"Cancel",
		Callable(self, "_cancel_debug_starter_selection"),
		50.0
	)
	cancel_button.custom_minimum_size.x = 150.0
	footer.add_child(cancel_button)

	_debug_confirm_button = _make_button(
		"Set starter",
		Callable(self, "_confirm_debug_starter"),
		50.0
	)
	_debug_confirm_button.custom_minimum_size.x = 210.0
	footer.add_child(_debug_confirm_button)

	_refresh_debug_pokemon_options()


func _on_debug_pokemon_search_changed(_search_text: String) -> void:
	_refresh_debug_pokemon_options()


func _refresh_debug_pokemon_options() -> void:
	if not is_instance_valid(_debug_pokemon_selector):
		return

	var previous_selection := _debug_selected_pokemon
	var query := ""
	if is_instance_valid(_debug_pokemon_search):
		query = _debug_pokemon_search.text.strip_edges().to_lower()

	_debug_pokemon_selector.clear()
	var selected_index := -1

	for pokemon_value in _debug_pokemon_records:
		if typeof(pokemon_value) != TYPE_DICTIONARY:
			continue
		var pokemon: Dictionary = pokemon_value
		var pokemon_id := str(pokemon.get("id", ""))
		var pokemon_name := str(pokemon.get("name", pokemon_id))
		var dex_text := str(pokemon.get("nationaldex", ""))
		if pokemon_id.is_empty():
			continue
		if (
			not query.is_empty()
			and not pokemon_name.to_lower().contains(query)
			and not dex_text.contains(query)
		):
			continue

		_debug_pokemon_selector.add_item("%04d  %s" % [int(pokemon.get("nationaldex", 0)), pokemon_name])
		var option_index := _debug_pokemon_selector.item_count - 1
		_debug_pokemon_selector.set_item_metadata(option_index, pokemon_id)
		if pokemon_id == previous_selection:
			selected_index = option_index

	if _debug_pokemon_selector.item_count == 0:
		_debug_pokemon_selector.add_item("No Pokémon found")
		_debug_pokemon_selector.disabled = true
		_debug_selected_pokemon = ""
		if is_instance_valid(_debug_confirm_button):
			_debug_confirm_button.disabled = true
		if is_instance_valid(_debug_selection_status):
			_debug_selection_status.text = "No Pokémon match that search."
			_debug_selection_status.visible = true
		_update_debug_pokemon_preview("")
		return

	_debug_pokemon_selector.disabled = false
	if selected_index < 0:
		selected_index = 0
	_debug_pokemon_selector.select(selected_index)
	_debug_selected_pokemon = str(_debug_pokemon_selector.get_item_metadata(selected_index))
	if is_instance_valid(_debug_confirm_button):
		_debug_confirm_button.disabled = _debug_selected_pokemon.is_empty()
	if is_instance_valid(_debug_selection_status):
		_debug_selection_status.visible = false
	_update_debug_pokemon_preview(_debug_selected_pokemon)


func _on_debug_pokemon_option_selected(index: int) -> void:
	if not is_instance_valid(_debug_pokemon_selector):
		return
	if index < 0 or index >= _debug_pokemon_selector.item_count:
		return
	_debug_selected_pokemon = str(_debug_pokemon_selector.get_item_metadata(index))
	if is_instance_valid(_debug_confirm_button):
		_debug_confirm_button.disabled = _debug_selected_pokemon.is_empty()
	if is_instance_valid(_debug_selection_status):
		_debug_selection_status.visible = false
	_update_debug_pokemon_preview(_debug_selected_pokemon)


func _update_debug_pokemon_preview(pokemon_id: String) -> void:
	if not is_instance_valid(_debug_preview_column):
		return

	for child in _debug_preview_column.get_children():
		child.queue_free()

	var pokemon: Dictionary = PokemonDatabase.get_pokemon(pokemon_id) if not pokemon_id.is_empty() else {}
	if pokemon.is_empty():
		return

	var sprite := _create_pokemon_sprite(pokemon_id, Vector2(288.0, 288.0))
	sprite.flip_h = true
	if sprite.texture == null:
		var fallback := _create_item_icon("POKEBALL", Vector2(160.0, 160.0))
		fallback.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_debug_preview_column.add_child(fallback)
	else:
		sprite.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_debug_preview_column.add_child(sprite)

	var name_label := Label.new()
	name_label.text = str(pokemon.get("name", pokemon_id))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_override("font", FONT_BOLD)
	name_label.add_theme_font_size_override("font_size", 30)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	_debug_preview_column.add_child(name_label)

	var species_label := Label.new()
	species_label.text = str(pokemon.get("species", ""))
	species_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	species_label.add_theme_font_size_override("font_size", 16)
	species_label.add_theme_color_override("font_color", COLOR_MUTED)
	_debug_preview_column.add_child(species_label)

	var type_row := HBoxContainer.new()
	type_row.alignment = BoxContainer.ALIGNMENT_CENTER
	type_row.add_theme_constant_override("separation", 8)
	_debug_preview_column.add_child(type_row)
	_add_type_badges(type_row, pokemon.get("types", []))


func _confirm_debug_starter() -> void:
	if _debug_selected_pokemon.is_empty() or not is_instance_valid(_debug_level_selector):
		return
	if PokemonDatabase.get_pokemon(_debug_selected_pokemon).is_empty():
		return

	var previous_level := _player_level
	var previous_experience := _player_experience
	var previous_moves: Array[String] = _player_moves.duplicate()
	var previous_ivs: Dictionary = _player_ivs.duplicate(true)
	var previous_nature := _player_nature
	_reset_player_progress_at_level(_debug_selected_pokemon, int(_debug_level_selector.value))

	var save_error: int = _save_starter(_debug_selected_pokemon)
	if save_error != OK:
		_player_level = previous_level
		_player_experience = previous_experience
		_player_moves = previous_moves
		_player_ivs = previous_ivs
		_player_nature = previous_nature
		if is_instance_valid(_debug_selection_status):
			_debug_selection_status.text = "Couldn't save your choice (error %d)." % save_error
			_debug_selection_status.visible = true
		return

	_current_starter = _debug_selected_pokemon
	_selected_starter = _debug_selected_pokemon
	_selection_return_page = ""
	_debug_selection_return_page = ""
	_show_main_menu()


func _cancel_debug_starter_selection() -> void:
	var destination := _debug_selection_return_page
	_debug_selection_return_page = ""
	match destination:
		"settings":
			_show_settings_screen()
		"starter_selection":
			_show_starter_selection()
		_:
			_show_main_menu()


func _confirm_starter() -> void:
	if _selected_starter.is_empty():
		return

	if _selected_starter != _current_starter:
		_reset_player_progress(_selected_starter)

	var save_error: int = _save_starter(_selected_starter)
	if save_error != OK:
		if _selection_status != null:
			_selection_status.text = "Couldn't save your choice (error %d)." % save_error
			_selection_status.visible = true
		return

	_current_starter = _selected_starter
	_selection_return_page = ""
	_show_main_menu()


func _cancel_starter_selection() -> void:
	if _selection_return_page == "settings":
		_show_settings_screen()
	else:
		_show_main_menu()


func _show_main_menu() -> void:
	if _current_starter.is_empty():
		_show_starter_selection()
		return

	var starter_data: Dictionary = PokemonDatabase.get_pokemon(_current_starter)
	var page := _begin_screen("Field Camp")

	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 32)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(content)

	content.add_child(_build_trainer_profile(starter_data))

	var menu := VBoxContainer.new()
	menu.custom_minimum_size.x = 460
	menu.size_flags_horizontal = Control.SIZE_SHRINK_END
	menu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu.alignment = BoxContainer.ALIGNMENT_CENTER
	menu.add_theme_constant_override("separation", 14)
	content.add_child(menu)

	var battle_button := _make_button(
		"Training battle",
		Callable(self, "_show_training_battle"),
		78.0
	)
	battle_button.add_theme_font_size_override("font_size", 25)
	battle_button.add_theme_color_override("font_color", COLOR_INK)
	battle_button.add_theme_color_override("font_hover_color", COLOR_INK)
	battle_button.add_theme_color_override("font_focus_color", COLOR_INK)
	battle_button.add_theme_color_override("font_pressed_color", COLOR_INK)
	battle_button.add_theme_color_override("font_hover_pressed_color", COLOR_INK)
	battle_button.add_theme_color_override("font_disabled_color", COLOR_INK)
	battle_button.add_theme_stylebox_override(
		"normal",
		_make_flat_style(Color(0.62, 0.86, 0.58, 1.0), Color(0.28, 0.53, 0.34, 1.0), 2, 5)
	)
	var battle_select_style := _make_flat_style(
		Color(0.74, 0.92, 0.67, 1.0),
		Color(0.20, 0.45, 0.27, 1.0),
		2,
		5
	)
	battle_button.add_theme_stylebox_override("hover", battle_select_style)
	battle_button.add_theme_stylebox_override("focus", battle_select_style)
	menu.add_child(battle_button)

	var overworld_button := _make_button(
		"Explore Route 1",
		Callable(self, "_show_overworld"),
		58.0
	)
	menu.add_child(overworld_button)

	var procedural_route_button := _make_button(
		"Procedural Route Test",
		Callable(self, "_show_route_generator_test"),
		58.0
	)
	menu.add_child(procedural_route_button)

	var expeditions_button := _make_button(
		"Expeditions",
		Callable(self, "_show_expedition_screen"),
		58.0
	)
	menu.add_child(expeditions_button)

	var pokemon_button := _make_button(
		"Pokémon",
		Callable(self, "_show_party_screen"),
		58.0
	)
	menu.add_child(pokemon_button)

	if debug_enabled:
		var alpha_battle_button := _make_button(
			"Alpha battle",
			Callable(self, "_show_alpha_battle"),
			58.0
		)
		menu.add_child(alpha_battle_button)

		var editor_button := _make_button(
			"Pokémon Editor",
			Callable(self, "_show_pokemon_editor"),
			58.0
		)
		menu.add_child(editor_button)

	var settings_button := _make_button(
		"Settings",
		Callable(self, "_show_settings_screen"),
		58.0
	)
	menu.add_child(settings_button)

func _build_trainer_profile(pokemon: Dictionary) -> Control:
	var pokemon_types: Array = pokemon.get("types", [])
	var graphics := PokemonDatabase.get_graphics_settings(_current_starter)
	var pokemon_path := "res://Assets/Pokemon/Normal/%s.png" % _current_starter.to_upper()
	var pokemon_texture := load(pokemon_path) as Texture2D
	var pokemon_scale := int(graphics.get("scale", POKEMON_SPRITE_PIXEL_SCALE))
	var pokemon_size := _get_pokemon_sprite_size(pokemon_texture, pokemon_scale) if pokemon_texture != null else Vector2(344, 344)

	var platform_texture := load(BATTLE_GRASS_PLATFORM) as Texture2D
	var platform_size := _get_battle_art_size(platform_texture) if platform_texture != null else Vector2(640, 320)

	var pokemon_shadow := _create_pokemon_shadow(
		_current_starter,
		pokemon_texture,
		pokemon_size,
		Vector2(0.50, 0.78),
		graphics,
		true
	)

	var stage := Control.new()
	stage.custom_minimum_size.x = 720
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.clip_contents = true

	var backdrop := TextureRect.new()
	backdrop.texture = load(BATTLE_GRASS_BACKGROUND)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(backdrop)

	var tint := ColorRect.new()
	tint.color = Color(0.07, 0.19, 0.13, 0.10)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(tint)

	var platform := TextureRect.new()
	platform.texture = platform_texture
	platform.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	platform.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	platform.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	platform.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_anchored_rect(platform, Vector2(0.50, 0.78), platform_size)
	stage.add_child(platform)

	if pokemon_shadow != null:
		stage.add_child(pokemon_shadow)

	var sprite := _create_pokemon_sprite(_current_starter, pokemon_size)
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprite.flip_h = true
	_position_pokemon_sprite(sprite, Vector2(0.50, 0.78), pokemon_size, graphics)
	stage.add_child(sprite)

	var profile_strip := PanelContainer.new()
	profile_strip.anchor_left = 0.04
	profile_strip.anchor_right = 0.96
	profile_strip.anchor_top = 0.04
	profile_strip.anchor_bottom = 0.04
	profile_strip.offset_top = 0.0
	profile_strip.offset_bottom = 112.0
	profile_strip.add_theme_stylebox_override(
		"panel",
		_make_panel_style(Color(0.05, 0.10, 0.11, 0.90), Color(0.13, 0.25, 0.22, 0.95), 1)
	)
	stage.add_child(profile_strip)

	var profile_details := VBoxContainer.new()
	profile_details.alignment = BoxContainer.ALIGNMENT_CENTER
	profile_details.add_theme_constant_override("separation", 3)
	profile_strip.add_child(profile_details)

	var name_label := Label.new()
	name_label.text = str(pokemon.get("name", _current_starter))
	name_label.add_theme_font_size_override("font_size", 32)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	profile_details.add_child(name_label)

	var bottom_strip := HBoxContainer.new()
	bottom_strip.anchor_left = 0.04
	bottom_strip.anchor_right = 0.96
	bottom_strip.anchor_top = 0.87
	bottom_strip.anchor_bottom = 0.87
	bottom_strip.offset_top = 0.0
	bottom_strip.offset_bottom = 70.0
	bottom_strip.add_theme_constant_override("separation", 12)
	stage.add_child(bottom_strip)

	var level_label := Label.new()
	level_label.text = "Lv. %d" % _player_level
	level_label.add_theme_font_override("font", FONT_PIXEL_BOLD)
	level_label.add_theme_font_size_override("font_size", 26)
	level_label.add_theme_color_override("font_color", Color(0.07, 0.15, 0.12, 1.0))
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bottom_strip.add_child(level_label)

	var type_row := HBoxContainer.new()
	type_row.add_theme_constant_override("separation", 5)
	type_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_row.alignment = BoxContainer.ALIGNMENT_END
	bottom_strip.add_child(type_row)
	_add_type_badges(type_row, pokemon_types)

	return stage

func _show_training_battle() -> void:
	_battle_experience_awarded = 0
	_battle_awards_experience = true
	var opponent_by_starter := {
		"Bulbasaur": "Squirtle",
		"Charmander": "Bulbasaur",
		"Squirtle": "Charmander"
	}
	var opponent_id := str(opponent_by_starter.get(_current_starter, "Bulbasaur"))
	_battle_player = BattleEngineScript.create_battler(
		_current_starter,
		_player_level,
		_player_moves,
		_player_ivs,
		{},
		NatureRules.get_nature_modifiers(_player_nature),
		_player_nature
	)
	_battle_party.clear()
	_battle_party.append(_battle_player)
	_battle_active_party_index = 0
	_battle_menu_state = "commands"
	_battle_escaped = false
	var opponent_moves := _get_moves_for_level(opponent_id, _player_level)
	_battle_enemy = BattleEngineScript.create_battler(
		opponent_id,
		_player_level,
		opponent_moves
	)
	_battle_log_text = "%s challenged you!\nWhat will you do?" % str(_battle_enemy.get("name", "A Pokémon"))
	_battle_active = true
	_render_training_battle()


func _show_alpha_battle() -> void:
	if _current_starter.is_empty():
		return

	_battle_experience_awarded = 0
	_battle_awards_experience = false
	_battle_player = BattleEngineScript.create_battler(
		_current_starter,
		_player_level,
		_player_moves,
		_player_ivs,
		{},
		NatureRules.get_nature_modifiers(_player_nature),
		_player_nature
	)
	_battle_party.clear()
	_battle_party.append(_battle_player)
	_battle_active_party_index = 0
	_battle_menu_state = "commands"
	_battle_escaped = false

	var alpha_moves := _get_moves_for_level(_current_starter, _player_level)
	_battle_enemy = BattleEngineScript.create_battler(
		_current_starter,
		_player_level,
		alpha_moves
	)
	_battle_enemy["is_alpha"] = true
	_battle_log_text = "An Alpha %s appeared! What will you do?" % str(
		_battle_enemy.get("name", _current_starter)
	)
	_battle_active = true
	_render_training_battle()


func _render_training_battle() -> void:
	_clear_screen()

	var field := Control.new()
	field.anchor_left = 0.0
	field.anchor_top = 0.0
	field.anchor_right = 1.0
	field.anchor_bottom = 0.62
	add_child(field)

	var field_background := TextureRect.new()
	field_background.texture = load(BATTLE_GRASS_BACKGROUND)
	field_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	field_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	field_background.stretch_mode = TextureRect.STRETCH_SCALE
	field_background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	field_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_child(field_background)

	# Opponent occupies the far side of the field; the player's partner is closer.
	_add_battle_platform(field, Vector2(0.70, 0.61))
	_add_battle_platform(field, Vector2(0.21, 0.82))

	var player_graphics := PokemonDatabase.get_graphics_settings(
		str(_battle_player.get("id", ""))
	)
	var shared_shadow_setting := int(player_graphics.get("shadow", 3))
	_add_battlefield_sprite(
		field,
		str(_battle_enemy.get("id", "")),
		Vector2(0.70, 0.61),
		false,
		bool(_battle_enemy.get("is_alpha", false)),
		shared_shadow_setting
	)
	_add_battlefield_sprite(
		field,
		str(_battle_player.get("id", "")),
		Vector2(0.21, 0.82),
		true,
		false,
		shared_shadow_setting
	)

	_add_battle_status_panel(
		field,
		_battle_enemy,
		Vector2(0.22, 0.20),
		Vector2(560, 160)
	)
	_add_battle_status_panel(
		field,
		_battle_player,
		Vector2(0.78, 0.79),
		Vector2(600, 160)
	)

	var console := PanelContainer.new()
	console.anchor_left = 0.0
	console.anchor_top = 0.62
	console.anchor_right = 1.0
	console.anchor_bottom = 1.0
	console.add_theme_stylebox_override(
		"panel",
		_make_panel_style(COLOR_CREAM, Color(0.13, 0.20, 0.20, 1.0), 3)
	)
	add_child(console)

	var command_row := HBoxContainer.new()
	command_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	command_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	command_row.add_theme_constant_override("separation", 28)
	console.add_child(command_row)

	var log_column := VBoxContainer.new()
	log_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_column.custom_minimum_size.x = 500
	log_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_column.size_flags_stretch_ratio = 1.1
	log_column.add_theme_constant_override("separation", 12)
	command_row.add_child(log_column)

	var log_label := Label.new()
	log_label.text = _battle_log_text
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_label.custom_minimum_size = Vector2(0, 170)
	log_label.add_theme_font_size_override("font_size", 26)
	log_label.add_theme_color_override("font_color", COLOR_INK)
	log_column.add_child(log_label)

	var command_column := VBoxContainer.new()
	command_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	command_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	command_column.size_flags_stretch_ratio = 1.35
	command_column.add_theme_constant_override("separation", 9)
	command_row.add_child(command_column)

	var command_heading := Label.new()
	command_heading.text = _get_battle_menu_heading() if _battle_active else "Match result"
	command_heading.add_theme_font_override("font", FONT_BOLD)
	command_heading.add_theme_font_size_override("font_size", 23)
	command_heading.add_theme_color_override("font_color", COLOR_INK)
	command_column.add_child(command_heading)

	if _battle_active:
		match _battle_menu_state:
			"fight":
				_render_battle_moves_menu(command_column)
			"bag":
				_render_battle_bag_menu(command_column)
			"pokemon":
				_render_battle_party_menu(command_column)
			_:
				_battle_menu_state = "commands"
				_render_battle_command_menu(command_column)
	else:
		var won := int(_battle_enemy.get("current_hp", 0)) <= 0
		var result_label := Label.new()
		var player_name := str(_battle_player.get("name", "Your Pokémon"))
		if _battle_escaped:
			result_label.text = "Got away safely!"
		elif bool(_battle_enemy.get("is_alpha", false)):
			result_label.text = (
				"You defeated Alpha %s!" % str(_battle_enemy.get("name", "Pokémon"))
				if won else "%s fainted." % player_name
			)
		else:
			result_label.text = "%s won the match!" % player_name if won else "%s fainted." % player_name
		result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		result_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		result_label.add_theme_font_override("font", FONT_BOLD)
		result_label.add_theme_font_size_override("font_size", 26)
		var result_color := Color(0.68, 0.23, 0.22, 1.0)
		if _battle_escaped:
			result_color = Color(0.20, 0.42, 0.55, 1.0)
		elif won:
			result_color = Color(0.18, 0.48, 0.30, 1.0)
		result_label.add_theme_color_override("font_color", result_color)
		command_column.add_child(result_label)

		if won and _battle_awards_experience:
			var reward_label := Label.new()
			reward_label.text = "Earned %d EXP · Level %d" % [_battle_experience_awarded, _player_level]
			reward_label.add_theme_font_size_override("font_size", 17)
			reward_label.add_theme_color_override("font_color", COLOR_INK)
			command_column.add_child(reward_label)
		elif won and bool(_battle_enemy.get("is_alpha", false)):
			var debug_result_label := Label.new()
			debug_result_label.text = "Debug battle · no progress awarded"
			debug_result_label.add_theme_font_size_override("font_size", 17)
			debug_result_label.add_theme_color_override("font_color", COLOR_MUTED)
			command_column.add_child(debug_result_label)

		if not _battle_escaped:
			var battle_again_callback := (
				Callable(self, "_show_alpha_battle")
				if bool(_battle_enemy.get("is_alpha", false))
				else Callable(self, "_show_training_battle")
			)
			var battle_again := _make_button("Battle again", battle_again_callback, 52.0)
			battle_again.custom_minimum_size.x = 260
			battle_again.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			command_column.add_child(battle_again)

		var return_button := _make_button(
			"Back to camp",
			Callable(self, "_show_main_menu"),
			52.0
		)
		return_button.custom_minimum_size.x = 220
		return_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		command_column.add_child(return_button)

	call_deferred("_setup_game_navigation")


func _get_battle_menu_heading() -> String:
	match _battle_menu_state:
		"fight":
			return "Choose a move"
		"bag":
			return "Bag"
		"pokemon":
			return "Choose a Pokémon"
		_:
			return "What will you do?"


func _render_battle_command_menu(parent: VBoxContainer) -> void:
	var command_grid := GridContainer.new()
	command_grid.columns = 2
	command_grid.add_theme_constant_override("h_separation", 12)
	command_grid.add_theme_constant_override("v_separation", 10)
	command_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	command_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(command_grid)

	var fight_button := _make_button(
		"Fight",
		Callable(self, "_on_battle_command_selected").bind("fight"),
		88.0
	)
	fight_button.custom_minimum_size.x = 180
	fight_button.add_to_group("game_navigation_primary")
	command_grid.add_child(fight_button)

	var bag_button := _make_button(
		"Bag",
		Callable(self, "_on_battle_command_selected").bind("bag"),
		88.0
	)
	bag_button.custom_minimum_size.x = 180
	command_grid.add_child(bag_button)

	var pokemon_button := _make_button(
		"Pokémon",
		Callable(self, "_on_battle_command_selected").bind("pokemon"),
		88.0
	)
	pokemon_button.custom_minimum_size.x = 180
	pokemon_button.disabled = not BattleEngineScript.can_switch(_battle_player)
	pokemon_button.tooltip_text = BattleEngineScript.get_action_lock_reason(_battle_player, "switch")
	command_grid.add_child(pokemon_button)

	var run_button := _make_button(
		"Run",
		Callable(self, "_on_battle_command_selected").bind("run"),
		88.0
	)
	run_button.custom_minimum_size.x = 180
	run_button.disabled = not BattleEngineScript.can_run(_battle_player)
	run_button.tooltip_text = BattleEngineScript.get_action_lock_reason(_battle_player, "run")
	command_grid.add_child(run_button)

	var blocked_messages: Array[String] = []
	var switch_reason := BattleEngineScript.get_action_lock_reason(_battle_player, "switch")
	var run_reason := BattleEngineScript.get_action_lock_reason(_battle_player, "run")
	if not switch_reason.is_empty():
		blocked_messages.append(switch_reason)
	if not run_reason.is_empty():
		blocked_messages.append(run_reason)
	if not blocked_messages.is_empty():
		var blocked_label := Label.new()
		blocked_label.text = "\n".join(blocked_messages)
		blocked_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		blocked_label.add_theme_font_size_override("font_size", 15)
		blocked_label.add_theme_color_override("font_color", COLOR_MUTED)
		parent.add_child(blocked_label)


func _render_battle_moves_menu(parent: VBoxContainer) -> void:
	var move_grid := GridContainer.new()
	move_grid.columns = 2
	move_grid.add_theme_constant_override("h_separation", 12)
	move_grid.add_theme_constant_override("v_separation", 10)
	move_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	move_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(move_grid)

	for move_slot in _battle_player.get("moves", []):
		var move_id := str(move_slot.get("id", ""))
		var move: Dictionary = MoveDatabase.get_move(move_id)
		if move.is_empty():
			continue
		move["type"] = BattleEngineScript.resolve_move_type(
			move,
			_battle_player.get("types", [])
		)
		move_grid.add_child(_create_move_button(move_slot, move))

	_add_battle_menu_back_button(parent)


func _render_battle_bag_menu(parent: VBoxContainer) -> void:
	var placeholder := Label.new()
	placeholder.text = "Your Bag is empty.\nItem use is not available yet."
	placeholder.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	placeholder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	placeholder.add_theme_font_size_override("font_size", 22)
	placeholder.add_theme_color_override("font_color", COLOR_INK)
	parent.add_child(placeholder)
	_add_battle_menu_back_button(parent)


func _render_battle_party_menu(parent: VBoxContainer) -> void:
	var can_switch := BattleEngineScript.can_switch(_battle_player)
	var has_switch_candidate := false
	for index in range(_battle_party.size()):
		var pokemon: Dictionary = _battle_party[index]
		var pokemon_name := str(pokemon.get("name", pokemon.get("id", "Pokémon")))
		var pokemon_level := int(pokemon.get("level", 1))
		var current_hp := int(pokemon.get("current_hp", 0))
		var maximum_hp := int(pokemon.get("max_hp", 1))
		var member_label := "%s  ·  Lv. %d  ·  HP %d/%d" % [
			pokemon_name, pokemon_level, current_hp, maximum_hp
		]
		if index == _battle_active_party_index:
			member_label += "  ·  In battle"
		elif current_hp <= 0:
			member_label += "  ·  Fainted"
		else:
			has_switch_candidate = true

		var member_button := _make_button(
			member_label,
			Callable(self, "_on_battle_party_member_selected").bind(index),
			64.0
		)
		member_button.disabled = (
			index == _battle_active_party_index
			or current_hp <= 0
			or not can_switch
		)
		member_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		parent.add_child(member_button)

	if not has_switch_candidate:
		var empty_label := Label.new()
		empty_label.text = "You don't have another Pokémon to switch in yet."
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_label.add_theme_font_size_override("font_size", 19)
		empty_label.add_theme_color_override("font_color", COLOR_INK)
		parent.add_child(empty_label)

	var switch_reason := BattleEngineScript.get_action_lock_reason(_battle_player, "switch")
	if not switch_reason.is_empty():
		var blocked_label := Label.new()
		blocked_label.text = switch_reason
		blocked_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		blocked_label.add_theme_color_override("font_color", COLOR_MUTED)
		parent.add_child(blocked_label)

	_add_battle_menu_back_button(parent)


func _add_battle_menu_back_button(parent: VBoxContainer) -> void:
	var back_button := _make_button(
		"Back",
		Callable(self, "_return_to_battle_commands"),
		48.0
	)
	back_button.custom_minimum_size.x = 180
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	parent.add_child(back_button)


func _return_to_battle_commands() -> void:
	if not _battle_active:
		return
	_battle_menu_state = "commands"
	_render_training_battle()


func _on_battle_command_selected(command: String) -> void:
	if not _battle_active:
		return

	match command:
		"fight", "bag":
			_battle_menu_state = command
		"pokemon":
			if not BattleEngineScript.can_switch(_battle_player):
				_battle_log_text = BattleEngineScript.get_action_lock_reason(_battle_player, "switch")
				_render_training_battle()
				return
			_battle_menu_state = "pokemon"
		"run":
			if not BattleEngineScript.can_run(_battle_player):
				_battle_log_text = BattleEngineScript.get_action_lock_reason(_battle_player, "run")
				_render_training_battle()
				return
			_battle_escaped = true
			_battle_active = false
			_battle_menu_state = "commands"
			_battle_log_text = "Got away safely!"
			_render_training_battle()
			return
		_:
			return

	_render_training_battle()


func _on_battle_party_member_selected(party_index: int) -> void:
	if not _battle_active:
		return
	if not BattleEngineScript.can_switch(_battle_player):
		_battle_log_text = BattleEngineScript.get_action_lock_reason(_battle_player, "switch")
		_render_training_battle()
		return
	if party_index < 0 or party_index >= _battle_party.size():
		return
	if party_index == _battle_active_party_index:
		return

	var selected_pokemon: Dictionary = _battle_party[party_index]
	if int(selected_pokemon.get("current_hp", 0)) <= 0:
		_battle_log_text = "A fainted Pokémon can't be switched in."
		_render_training_battle()
		return

	var previous_pokemon_name := str(_battle_player.get("name", "Pokémon"))
	_battle_party[_battle_active_party_index] = _battle_player
	_battle_player = selected_pokemon
	_battle_active_party_index = party_index
	var enemy_move_id := _choose_battle_move(_battle_enemy)
	var enemy_message := _perform_battle_action(_battle_enemy, _battle_player, enemy_move_id)
	_battle_log_text = "Come back, %s!\nGo, %s!\n%s" % [
		previous_pokemon_name,
		str(_battle_player.get("name", "Pokémon")),
		enemy_message
	]
	_battle_party[_battle_active_party_index] = _battle_player
	_battle_menu_state = "commands"

	if int(_battle_player.get("current_hp", 0)) <= 0:
		_battle_active = false
		_battle_log_text += "\nYour Pokémon fainted. The battle is over."

	_render_training_battle()


func _on_battle_move_selected(move_id: String) -> void:
	if not _battle_active:
		return

	var player_move := MoveDatabase.get_move(move_id)
	if bool(player_move.get("is_dexited", false)):
		_battle_log_text = "%s cannot be used and should be forgotten. Choose a different move." % str(
			player_move.get("name", move_id)
		)
		_render_training_battle()
		return

	var enemy_move_id := _choose_battle_move(_battle_enemy)
	var enemy_move := MoveDatabase.get_move(enemy_move_id)
	var player_priority := int(player_move.get("priority", 0))
	var enemy_priority := int(enemy_move.get("priority", 0))
	var player_speed := BattleEngineScript.get_effective_stat(_battle_player, "speed")
	var enemy_speed := BattleEngineScript.get_effective_stat(_battle_enemy, "speed")
	var player_first := player_priority > enemy_priority or (
		player_priority == enemy_priority
		and (player_speed > enemy_speed or (player_speed == enemy_speed and randf() >= 0.5))
	)
	var messages: Array[String] = []

	if player_first:
		messages.append(_perform_battle_action(_battle_player, _battle_enemy, move_id))
		if int(_battle_enemy.get("current_hp", 0)) > 0:
			messages.append(_perform_battle_action(_battle_enemy, _battle_player, enemy_move_id))
	else:
		messages.append(_perform_battle_action(_battle_enemy, _battle_player, enemy_move_id))
		if int(_battle_player.get("current_hp", 0)) > 0:
			messages.append(_perform_battle_action(_battle_player, _battle_enemy, move_id))

	_battle_log_text = "\n".join(messages)
	if _battle_active_party_index >= 0 and _battle_active_party_index < _battle_party.size():
		_battle_party[_battle_active_party_index] = _battle_player
	_battle_menu_state = "commands"
	if int(_battle_enemy.get("current_hp", 0)) <= 0:
		_battle_active = false
		if _battle_awards_experience:
			_award_battle_experience()
		elif bool(_battle_enemy.get("is_alpha", false)):
			_battle_log_text += "\nDebug Alpha battle complete. No progress was saved."
	elif int(_battle_player.get("current_hp", 0)) <= 0:
		_battle_active = false
		_battle_log_text += "\nYou lost the training battle. No experience was earned."

	_render_training_battle()


func _choose_battle_move(battler: Dictionary) -> String:
	var available: Array[String] = []
	for move_slot in battler.get("moves", []):
		var move_id := str(move_slot.get("id", ""))
		var move := MoveDatabase.get_move(move_id)
		if int(move_slot.get("pp", 0)) > 0 and not bool(move.get("is_dexited", false)):
			available.append(move_id)
	if available.is_empty():
		for move_slot in battler.get("moves", []):
			var move_id := str(move_slot.get("id", ""))
			var move := MoveDatabase.get_move(move_id)
			if not bool(move.get("is_dexited", false)):
				available.append(move_id)
	if available.is_empty():
		return ""
	return available[randi_range(0, available.size() - 1)]


func _perform_battle_action(attacker: Dictionary, defender: Dictionary, move_id: String) -> String:
	if move_id.is_empty():
		return "%s couldn't use a move!" % str(attacker.get("name", "Pokémon"))
	var result: Dictionary = BattleEngineScript.perform_move(attacker, defender, move_id)
	return str(result.get("message", "A move was used."))


func _award_battle_experience() -> void:
	var previous_level := _player_level
	var defeated_id := str(_battle_enemy.get("id", ""))
	var defeated_level := int(_battle_enemy.get("level", _player_level))
	var earned_experience := ExperienceManager.calculate_battle_experience(
		defeated_id,
		defeated_level,
		_player_level
	)
	# The current profile has one owned Pokémon; route it through the party distribution rules.
	var party_awards := ExperienceManager.distribute_battle_experience(
		earned_experience,
		1,
		[0]
	)
	earned_experience = party_awards[0] if not party_awards.is_empty() else 0
	_battle_experience_awarded = earned_experience
	_player_experience += earned_experience
	_player_level = _level_from_experience(_player_experience)

	var available_moves := _get_moves_for_level(_current_starter, _player_level)
	for move_id in available_moves:
		if not _player_moves.has(move_id) and _player_moves.size() < 4:
			_player_moves.append(move_id)

	_battle_log_text += "\nVictory! Your Pokémon gained %d EXP." % earned_experience
	if _player_level > previous_level:
		_battle_log_text += "\n%s grew to level %d!" % [_current_starter, _player_level]

	var save_error: int = _save_starter(_current_starter)
	if save_error != OK:
		_battle_log_text += "\nWarning: progress could not be saved (error %d)." % save_error


func _set_anchored_rect(control: Control, anchor_center: Vector2, rect_size: Vector2) -> void:
	control.anchor_left = anchor_center.x
	control.anchor_right = anchor_center.x
	control.anchor_top = anchor_center.y
	control.anchor_bottom = anchor_center.y
	control.offset_left = -rect_size.x * 0.5
	control.offset_right = rect_size.x * 0.5
	control.offset_top = -rect_size.y * 0.5
	control.offset_bottom = rect_size.y * 0.5


func _add_battlefield_sprite(
	parent: Control,
	pokemon_id: String,
	platform_center: Vector2,
	faces_right: bool,
	is_alpha: bool,
	shared_shadow_setting: int
) -> void:
	var pokemon_path := "res://Assets/Pokemon/Normal/%s.png" % pokemon_id.to_upper()
	var pokemon_texture := load(pokemon_path) as Texture2D
	if pokemon_texture == null:
		return

	var graphics := PokemonDatabase.get_graphics_settings(pokemon_id)
	var pokemon_scale := int(graphics.get("scale", POKEMON_SPRITE_PIXEL_SCALE))
	if is_alpha:
		pokemon_scale = mini(pokemon_scale + 1, 16)
	var sprite_size := _get_pokemon_sprite_size(pokemon_texture, pokemon_scale)
	var shadow_graphics := graphics.duplicate(true)
	shadow_graphics["shadow"] = shared_shadow_setting
	var pokemon_shadow := _create_pokemon_shadow(
		pokemon_id,
		pokemon_texture,
		sprite_size,
		platform_center,
		shadow_graphics,
		faces_right,
		is_alpha
	)
	var alpha_outline: TextureRect = null
	if is_alpha:
		alpha_outline = _create_alpha_outline(
			pokemon_id,
			pokemon_texture,
			sprite_size,
			platform_center,
			graphics,
			pokemon_scale,
			faces_right
		)
	var sprite := _create_pokemon_sprite(pokemon_id, sprite_size)
	sprite.flip_h = faces_right
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var alpha_eye_glow: TextureRect = null
	if is_alpha:
		var appearance := _get_alpha_appearance_textures(pokemon_id, pokemon_texture)
		var colored_sprite_texture := appearance.get("sprite") as Texture2D
		if colored_sprite_texture != null:
			sprite.texture = colored_sprite_texture
		var eye_glow_texture := appearance.get("glow") as Texture2D
		if eye_glow_texture != null:
			alpha_eye_glow = _create_alpha_eye_glow(
				eye_glow_texture,
				sprite_size,
				platform_center,
				graphics,
				faces_right
			)
	_position_pokemon_sprite(sprite, platform_center, sprite_size, graphics)

	# Draw the shadow and outline first, then the original Pokémon sprite.
	# The translucent eye halo sits above the face, but is transparent over eye pixels.
	if pokemon_shadow != null:
		parent.add_child(pokemon_shadow)
	if alpha_outline != null:
		parent.add_child(alpha_outline)
	parent.add_child(sprite)
	if alpha_eye_glow != null:
		parent.add_child(alpha_eye_glow)

func _add_battle_platform(
	parent: Control,
	anchor_center: Vector2
) -> void:
	var platform_texture := load(BATTLE_GRASS_PLATFORM) as Texture2D
	if platform_texture == null:
		return

	var platform_size := _get_battle_art_size(platform_texture)
	var platform := TextureRect.new()
	platform.texture = platform_texture
	platform.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	platform.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	platform.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	platform.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_anchored_rect(platform, anchor_center, platform_size)
	parent.add_child(platform)

func _add_battle_status_panel(
	parent: Control,
	battler: Dictionary,
	anchor_center: Vector2,
	panel_size: Vector2
) -> void:
	var panel := PanelContainer.new()
	_set_anchored_rect(panel, anchor_center, panel_size)
	panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(COLOR_CREAM, Color(0.13, 0.20, 0.20, 1.0), 2)
	)
	parent.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)

	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 12)
	column.add_child(heading)

	var name_label := Label.new()
	name_label.text = str(battler.get("name", "Pokémon"))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_font_override("font", FONT_BOLD)
	name_label.add_theme_font_size_override("font_size", 24)
	name_label.add_theme_color_override("font_color", COLOR_INK)
	heading.add_child(name_label)

	var level_label := Label.new()
	level_label.text = "Lv. %d" % int(battler.get("level", 1))
	level_label.add_theme_font_override("font", FONT_PIXEL_BOLD)
	level_label.add_theme_font_size_override("font_size", 19)
	level_label.add_theme_color_override("font_color", COLOR_INK)
	heading.add_child(level_label)

	var hp_row := HBoxContainer.new()
	hp_row.add_theme_constant_override("separation", 9)
	column.add_child(hp_row)

	var hp_tag := Label.new()
	hp_tag.text = "HP"
	hp_tag.add_theme_font_override("font", FONT_PIXEL)
	hp_tag.add_theme_font_size_override("font_size", 15)
	hp_tag.add_theme_color_override("font_color", COLOR_INK)
	hp_row.add_child(hp_tag)

	var hp_bar := _create_hp_bar(battler)
	hp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_row.add_child(hp_bar)

	var hp_label := Label.new()
	hp_label.text = "%d / %d" % [
		int(battler.get("current_hp", 0)),
		int(battler.get("max_hp", 1))
	]
	hp_label.add_theme_font_override("font", FONT_PIXEL_BOLD)
	hp_label.add_theme_font_size_override("font_size", 16)
	hp_label.add_theme_color_override("font_color", COLOR_INK)
	hp_row.add_child(hp_label)

	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 8)
	column.add_child(bottom_row)
	_add_type_badges(bottom_row, battler.get("types", []))



func _create_move_button(move_slot: Dictionary, move: Dictionary) -> Button:
	var move_id := str(move_slot.get("id", ""))
	var move_type := str(move.get("type", "Normal"))
	var move_color := _get_type_color(move_type)

	var move_button := Button.new()
	move_button.text = ""
	move_button.custom_minimum_size = Vector2(0, 116)
	move_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	move_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	move_button.focus_mode = Control.FOCUS_ALL
	move_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	move_button.add_to_group("game_navigation_primary")
	var move_select_style := _make_flat_style(
		move_color.lightened(0.79),
		move_color.darkened(0.08),
		3,
		4
	)
	move_button.add_theme_stylebox_override(
		"normal",
		_make_flat_style(move_color.lightened(0.68), move_color.darkened(0.18), 2, 4)
	)
	move_button.add_theme_stylebox_override("hover", move_select_style)
	move_button.add_theme_stylebox_override("focus", move_select_style)
	move_button.add_theme_stylebox_override(
		"pressed",
		_make_flat_style(move_color.lightened(0.54), move_color.darkened(0.28), 3, 4)
	)
	move_button.add_theme_stylebox_override(
		"disabled",
		_make_flat_style(Color(0.78, 0.78, 0.73, 1.0), Color(0.62, 0.62, 0.57, 1.0), 1, 4)
	)
	move_button.pressed.connect(
		Callable(self, "_on_battle_move_selected").bind(move_id),
		CONNECT_DEFERRED
	)
	move_button.disabled = int(move_slot.get("pp", 0)) <= 0

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 10)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	move_button.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)

	var type_path := "res://Assets/UI/Types/types%s.png" % move_type.to_upper().replace(" ", "")
	if ResourceLoader.exists(type_path):
		row.add_child(_create_type_badge(move_type, Vector2(128, 64)))
	else:
		row.add_child(_create_type_badge("Unknown", Vector2(128, 64)))

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.add_theme_constant_override("separation", 1)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(details)

	var name_label := Label.new()
	name_label.text = str(move.get("name", move_id))
	name_label.add_theme_font_override("font", FONT_BOLD)
	name_label.add_theme_font_size_override("font_size", 26)
	name_label.add_theme_color_override("font_color", COLOR_INK)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(name_label)

	var category_value: Variant = move.get("category", "status")
	var category := "Unimplemented" if category_value == null else str(category_value).capitalize()
	var power_value: Variant = move.get("power", 0)
	var power := 0 if power_value == null else int(power_value)
	var detail_text := category
	if power > 0:
		detail_text += " · Power %d" % power
	var detail_label := Label.new()
	detail_label.text = detail_text
	detail_label.add_theme_font_override("font", FONT_PIXEL)
	detail_label.add_theme_font_size_override("font_size", 17)
	detail_label.add_theme_color_override("font_color", Color(0.20, 0.25, 0.25, 1.0))
	detail_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(detail_label)

	var pp_label := Label.new()
	var maximum_pp: Variant = move.get("pp")
	if maximum_pp == null:
		pp_label.text = "PP  —"
	else:
		pp_label.text = "PP  %d/%d" % [
			int(move_slot.get("pp", 0)),
			int(maximum_pp)
		]
	pp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pp_label.add_theme_font_override("font", FONT_PIXEL_BOLD)
	pp_label.add_theme_font_size_override("font_size", 20)
	pp_label.add_theme_color_override("font_color", COLOR_INK)
	pp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pp_label)

	return move_button




func _show_overworld() -> void:
	if _current_starter.is_empty():
		return

	_overworld_active = true
	_active_screen_title = "Route 1"
	_party_screen_active = false
	_clear_screen()

	var overworld := OverworldScript.new()
	overworld.starter_name = str(
		PokemonDatabase.get_pokemon(_current_starter).get("name", _current_starter)
	)
	overworld.exit_requested.connect(_show_main_menu)
	add_child(overworld)


func _show_route_generator_test() -> void:
	if _current_starter.is_empty():
		return

	_overworld_active = true
	_active_screen_title = "Procedural Route Test"
	_party_screen_active = false
	_clear_screen()

	var route_test := RouteGeneratorTestScript.new()
	route_test.exit_requested.connect(_show_main_menu)
	add_child(route_test)


func _show_expedition_screen() -> void:
	var page := _begin_screen(
		"Route 1 Expedition",
		"Regular encounters are low-level; the boss grows stronger with each default-region badge."
	)

	var tables := HBoxContainer.new()
	tables.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tables.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tables.add_theme_constant_override("separation", 18)
	page.add_child(tables)

	_add_expedition_encounter_table(
		tables,
		"Wild encounters",
		"Levels 4–6",
		ExpeditionRulesScript.get_regular_encounters()
	)
	_add_expedition_encounter_table(
		tables,
		"Boss encounter",
		"Level 10 + 3 per default-region badge",
		ExpeditionRulesScript.get_boss_encounters()
	)

	var evolution_note := Label.new()
	evolution_note.text = "Boss Pokémon evolve when their level meets a normal level-up evolution requirement."
	evolution_note.add_theme_font_size_override("font_size", 17)
	evolution_note.add_theme_color_override("font_color", COLOR_MUTED)
	page.add_child(evolution_note)
	_add_back_button(page)


func _add_expedition_encounter_table(
	parent: HBoxContainer,
	title_text: String,
	detail_text: String,
	encounters: Array
) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(COLOR_PANEL, Color(0.20, 0.27, 0.37, 1.0), 1)
	)
	parent.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)

	var heading := Label.new()
	heading.text = title_text
	heading.add_theme_font_override("font", FONT_BOLD)
	heading.add_theme_font_size_override("font_size", 29)
	heading.add_theme_color_override("font_color", COLOR_TEXT)
	column.add_child(heading)

	var detail := Label.new()
	detail.text = detail_text
	detail.add_theme_font_size_override("font_size", 18)
	detail.add_theme_color_override("font_color", COLOR_MUTED)
	column.add_child(detail)

	for encounter_value in encounters:
		if typeof(encounter_value) != TYPE_DICTIONARY:
			continue
		var encounter: Dictionary = encounter_value
		var pokemon_id := str(encounter.get("pokemon", ""))
		var pokemon: Dictionary = PokemonDatabase.get_pokemon(pokemon_id)
		if pokemon.is_empty():
			continue

		var row := HBoxContainer.new()
		row.custom_minimum_size.y = 112
		row.add_theme_constant_override("separation", 12)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_child(row)

		var sprite := _create_pokemon_sprite(pokemon_id, Vector2(104, 104))
		row.add_child(sprite)

		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.alignment = BoxContainer.ALIGNMENT_CENTER
		details.add_theme_constant_override("separation", 3)
		row.add_child(details)

		var name_label := Label.new()
		name_label.text = str(pokemon.get("name", pokemon_id))
		name_label.add_theme_font_override("font", FONT_BOLD)
		name_label.add_theme_font_size_override("font_size", 24)
		name_label.add_theme_color_override("font_color", COLOR_TEXT)
		details.add_child(name_label)

		var type_row := HBoxContainer.new()
		_add_type_badges(type_row, pokemon.get("types", []), Vector2(88, 44))
		details.add_child(type_row)

		var chance_label := Label.new()
		chance_label.text = "%d%%" % int(encounter.get("chance", 0))
		chance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		chance_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		chance_label.add_theme_font_override("font", FONT_BOLD)
		chance_label.add_theme_font_size_override("font_size", 25)
		chance_label.add_theme_color_override(
			"font_color",
			COLOR_MUTED if int(encounter.get("chance", 0)) == 0 else COLOR_TEXT
		)
		chance_label.custom_minimum_size.x = 86
		row.add_child(chance_label)




func _show_party_screen(section: String = "Summary") -> void:
	var valid_sections: Array[String] = ["Summary", "Stats", "Moves", "Abilities", "Other"]
	var selected_section := section if valid_sections.has(section) else "Summary"
	var page := _begin_screen("Pokémon")
	_party_screen_active = true
	_party_selected_section = selected_section

	var pokemon: Dictionary = PokemonDatabase.get_pokemon(_current_starter)
	var pokemon_types: Array = pokemon.get("types", [])
	var primary_type := str(pokemon_types[0]) if not pokemon_types.is_empty() else "Normal"
	var accent := _get_type_color(primary_type)

	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 24)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(content)

	var roster := PanelContainer.new()
	roster.custom_minimum_size.x = 320
	roster.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	roster.size_flags_vertical = Control.SIZE_EXPAND_FILL
	roster.add_theme_stylebox_override(
		"panel",
		_make_panel_style(Color(0.065, 0.085, 0.12, 1.0), Color(0.22, 0.31, 0.36, 1.0), 1)
	)
	content.add_child(roster)

	var roster_column := VBoxContainer.new()
	roster_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	roster_column.add_theme_constant_override("separation", 10)
	roster.add_child(roster_column)

	var roster_heading := Label.new()
	roster_heading.text = "Party · 1 of 6"
	roster_heading.add_theme_font_override("font", FONT_BOLD)
	roster_heading.add_theme_font_size_override("font_size", 20)
	roster_heading.add_theme_color_override("font_color", COLOR_ACCENT)
	roster_column.add_child(roster_heading)

	var active_slot_panel := PanelContainer.new()
	active_slot_panel.custom_minimum_size = Vector2(0, 136)
	active_slot_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	active_slot_panel.add_theme_stylebox_override(
		"panel",
		_make_flat_style(Color(0.13, 0.18, 0.19, 1.0), accent, 2, 4)
	)
	roster_column.add_child(active_slot_panel)

	var active_slot := HBoxContainer.new()
	active_slot.add_theme_constant_override("separation", 10)
	active_slot_panel.add_child(active_slot)

	var active_portrait := _create_party_pokemon_image(_current_starter, Vector2(120, 104))
	active_slot.add_child(active_portrait)

	var active_details := VBoxContainer.new()
	active_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	active_details.alignment = BoxContainer.ALIGNMENT_CENTER
	active_details.add_theme_constant_override("separation", 3)
	active_slot.add_child(active_details)

	var active_name := Label.new()
	active_name.text = str(pokemon.get("name", _current_starter))
	active_name.add_theme_font_override("font", FONT_BOLD)
	active_name.add_theme_font_size_override("font_size", 21)
	active_name.add_theme_color_override("font_color", COLOR_TEXT)
	active_details.add_child(active_name)

	var active_level := Label.new()
	active_level.text = "Lv. %d" % _player_level
	active_level.add_theme_font_override("font", FONT_PIXEL_BOLD)
	active_level.add_theme_font_size_override("font_size", 17)
	active_level.add_theme_color_override("font_color", COLOR_MUTED)
	active_details.add_child(active_level)

	for slot_index in range(1, 6):
		var empty_slot := HBoxContainer.new()
		empty_slot.custom_minimum_size = Vector2(0, 65)
		empty_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
		empty_slot.add_theme_constant_override("separation", 12)
		roster_column.add_child(empty_slot)


	var inspection := VBoxContainer.new()
	inspection.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspection.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspection.add_theme_constant_override("separation", 12)
	content.add_child(inspection)

	# Keep identity visible while the player switches between information pages.
	var identity_panel := PanelContainer.new()
	identity_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity_panel.custom_minimum_size.y = 112
	identity_panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(Color(0.065, 0.085, 0.12, 1.0), accent, 1)
	)
	inspection.add_child(identity_panel)
	_build_party_experience(inspection)

	var identity_row := HBoxContainer.new()
	identity_row.add_theme_constant_override("separation", 20)
	identity_panel.add_child(identity_row)

	var identity_details := VBoxContainer.new()
	identity_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity_details.alignment = BoxContainer.ALIGNMENT_CENTER
	identity_details.add_theme_constant_override("separation", 4)
	identity_row.add_child(identity_details)

	var name_label := Label.new()
	name_label.text = str(pokemon.get("name", _current_starter))
	name_label.add_theme_font_override("font", FONT_BOLD)
	name_label.add_theme_font_size_override("font_size", 34)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	identity_details.add_child(name_label)

	var identity_subrow := HBoxContainer.new()
	identity_subrow.add_theme_constant_override("separation", 12)
	identity_details.add_child(identity_subrow)

	var type_row := HBoxContainer.new()
	type_row.add_theme_constant_override("separation", 4)
	identity_subrow.add_child(type_row)
	_add_type_badges(type_row, pokemon_types, Vector2(64, 32))

	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 6)
	identity_row.add_child(navigation)
	for section_name in valid_sections:
		_add_party_section_button(
			navigation,
			section_name,
			selected_section == section_name
		)

	var content_panel := PanelContainer.new()
	content_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(Color(0.065, 0.085, 0.12, 1.0), Color(0.22, 0.31, 0.36, 1.0), 1)
	)
	inspection.add_child(content_panel)

	var section_content := VBoxContainer.new()
	section_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	section_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	section_content.add_theme_constant_override("separation", 16)
	content_panel.add_child(section_content)

	match selected_section:
		"Summary":
			_build_party_summary(section_content)
		"Stats":
			_build_party_stats(section_content, pokemon)
		"Moves":
			_build_party_moves(section_content)
		"Abilities":
			_build_party_abilities(section_content, pokemon)
		"Other":
			_build_party_other(section_content)

	_add_back_button(page)


func _add_party_section_button(
	parent: HBoxContainer,
	section_name: String,
	is_selected: bool
) -> void:
	var button := Button.new()
	button.text = section_name
	button.custom_minimum_size = Vector2(132, 46)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", FONT_BOLD)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", COLOR_ACCENT if is_selected else COLOR_TEXT)
	var normal_style := _make_flat_style(
		Color(0.12, 0.17, 0.20, 1.0) if is_selected else Color(0.075, 0.098, 0.135, 1.0),
		COLOR_ACCENT if is_selected else Color(0.20, 0.28, 0.32, 1.0),
		2 if is_selected else 1,
		4
	)
	var hover_style := _make_flat_style(
		Color(0.16, 0.23, 0.25, 1.0),
		COLOR_ACCENT,
		2,
		4
	)
	button.add_theme_stylebox_override("normal", normal_style)
	button.add_theme_stylebox_override("hover", normal_style if is_selected else hover_style)
	button.add_theme_stylebox_override("focus", normal_style)
	button.add_theme_stylebox_override("pressed", normal_style)
	button.pressed.connect(
		Callable(self, "_show_party_screen").bind(section_name),
		CONNECT_DEFERRED
	)
	parent.add_child(button)


func _build_party_experience(parent: VBoxContainer) -> void:
	var growth_rate := _get_growth_rate(_current_starter)
	var current_level_total := ExperienceManager.get_total_experience(growth_rate, _player_level)
	var maximum_level := _player_level >= 100
	var next_level_total := current_level_total
	if not maximum_level:
		next_level_total = ExperienceManager.get_total_experience(growth_rate, _player_level + 1)

	var required_experience := maxi(1, next_level_total - current_level_total)
	var gained_this_level := required_experience if maximum_level else clampi(
		_player_experience - current_level_total,
		0,
		required_experience
	)
	var remaining_experience := 0 if maximum_level else maxi(0, next_level_total - _player_experience)

	var experience_panel := PanelContainer.new()
	experience_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var experience_style := _make_flat_style(
		Color(0.065, 0.085, 0.12, 1.0),
		Color(0.16, 0.23, 0.28, 1.0),
		1,
		4
	)
	experience_style.set_content_margin_all(12.0)
	experience_panel.add_theme_stylebox_override("panel", experience_style)
	parent.add_child(experience_panel)

	var experience_column := VBoxContainer.new()
	experience_column.add_theme_constant_override("separation", 7)
	experience_panel.add_child(experience_column)

	var experience_heading := HBoxContainer.new()
	experience_column.add_child(experience_heading)

	var level_label := Label.new()
	level_label.text = "Lv. %d  ·  %s total EXP" % [_player_level, _format_number(_player_experience)]
	level_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_label.add_theme_font_override("font", FONT_BOLD)
	level_label.add_theme_font_size_override("font_size", 18)
	level_label.add_theme_color_override("font_color", COLOR_TEXT)
	experience_heading.add_child(level_label)

	var remaining_label := Label.new()
	remaining_label.text = "MAX LEVEL" if maximum_level else "%s EXP to Lv. %d" % [
		_format_number(remaining_experience),
		_player_level + 1
	]
	remaining_label.add_theme_font_override("font", FONT_PIXEL_BOLD)
	remaining_label.add_theme_font_size_override("font_size", 15)
	remaining_label.add_theme_color_override("font_color", COLOR_ACCENT)
	experience_heading.add_child(remaining_label)

	var experience_bar := ProgressBar.new()
	experience_bar.min_value = 0
	experience_bar.max_value = required_experience
	experience_bar.value = gained_this_level
	experience_bar.show_percentage = false
	experience_bar.custom_minimum_size = Vector2(0, 18)
	experience_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	experience_bar.add_theme_stylebox_override(
		"background",
		StyleBoxEmpty.new() # UNUSED2MINT is reserved for Friendship.
	)
	experience_bar.add_theme_stylebox_override(
		"fill",
		_make_flat_style(Color8(230, 230, 230), Color8(230, 230, 230), 0, 3) # UNUSEDMINT — EXP nature
	)
	experience_column.add_child(experience_bar)

	var progress_label := Label.new()
	progress_label.text = "%s / %s EXP this level" % [
		_format_number(gained_this_level),
		_format_number(required_experience)
	]
	progress_label.add_theme_font_override("font", FONT_PIXEL)
	progress_label.add_theme_font_size_override("font_size", 12)
	progress_label.add_theme_color_override("font_color", COLOR_MUTED)
	experience_column.add_child(progress_label)


func _format_number(value: int) -> String:
	return str(value)


func _build_party_nature(parent: VBoxContainer) -> void:
	var nature_heading := Label.new()
	nature_heading.text = "Nature: %s" % _player_nature
	nature_heading.add_theme_font_override("font", FONT_BOLD)
	nature_heading.add_theme_font_size_override("font_size", 24)
	nature_heading.add_theme_color_override("font_color", COLOR_TEXT)
	parent.add_child(nature_heading)

	var nature_description := Label.new()
	nature_description.text = NatureRules.get_nature_description(_player_nature)
	nature_description.add_theme_font_override("font", FONT_PIXEL)
	nature_description.add_theme_font_size_override("font_size", 17)
	nature_description.add_theme_color_override("font_color", COLOR_MUTED)
	parent.add_child(nature_description)


func _build_party_summary(_parent: VBoxContainer) -> void:
	pass


func _build_party_other(parent: VBoxContainer) -> void:
	var friendship_grid := GridContainer.new()
	friendship_grid.columns = 1
	friendship_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	friendship_grid.add_theme_constant_override("h_separation", 12)
	friendship_grid.add_theme_constant_override("v_separation", 12)
	parent.add_child(friendship_grid)
	_add_party_stat(friendship_grid, "Friendship", 0, 1, Color8(147, 153, 198), "—")


func _build_party_stats(parent: VBoxContainer, pokemon: Dictionary) -> void:
	var heading := Label.new()
	heading.text = "Battle Stats"
	heading.add_theme_font_override("font", FONT_BOLD)
	heading.add_theme_font_size_override("font_size", 22)
	heading.add_theme_color_override("font_color", COLOR_TEXT)
	parent.add_child(heading)
	_build_party_nature(parent)

	var base_stats: Dictionary = pokemon.get("base_stats", {})
	var stats: Dictionary = BattleEngineScript.calculate_stats(
		base_stats,
		_player_level,
		_player_ivs,
		{},
		NatureRules.get_nature_modifiers(_player_nature)
	)
	var stat_info := [
		["HP", "hp", Color8(101, 198, 93)], # Determined Mint
		["Attack", "attack", Color8(247, 73, 66)], # Hardy Mint
		["Defense", "defense", Color8(94, 115, 251)], # Docile Mint
		["Sp. Atk", "special_attack", Color8(41, 182, 222)], # Bashful Mint
		["Sp. Def", "special_defense", Color8(247, 121, 189)], # Quirky Mint
		["Speed", "speed", Color8(247, 235, 165)] # Serious Mint
	]
	var largest_stat := 1
	for entry in stat_info:
		largest_stat = maxi(largest_stat, int(stats.get(entry[1], 0)))

	var stat_grid := GridContainer.new()
	stat_grid.columns = 3
	stat_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stat_grid.add_theme_constant_override("h_separation", 12)
	stat_grid.add_theme_constant_override("v_separation", 12)
	parent.add_child(stat_grid)
	var nature_modifiers: Dictionary = NatureRules.get_nature_modifiers(_player_nature)
	for entry in stat_info:
		var stat_key := str(entry[1])
		var nature_modifier := float(nature_modifiers.get(stat_key, 1.0))
		var stat_text_color := COLOR_TEXT
		if nature_modifier > 1.0:
			stat_text_color = Color8(245, 128, 148)
		elif nature_modifier < 1.0:
			stat_text_color = Color8(135, 190, 245)
		_add_party_stat(
			stat_grid,
			str(entry[0]),
			int(stats.get(stat_key, 0)),
			largest_stat,
			entry[2],
			"",
			"IV %d / 31" % int(_player_ivs.get(stat_key, 0)),
			stat_text_color
		)



func _build_party_moves(parent: VBoxContainer) -> void:
	var moves_heading := HBoxContainer.new()
	parent.add_child(moves_heading)

	var heading := Label.new()
	heading.text = "Known moves"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_font_override("font", FONT_BOLD)
	heading.add_theme_font_size_override("font_size", 22)
	heading.add_theme_color_override("font_color", COLOR_ACCENT)
	moves_heading.add_child(heading)

	var used_slots := mini(_player_moves.size(), 4)
	var slot_count := Label.new()
	slot_count.text = "%d / 4 slots used" % used_slots
	slot_count.add_theme_font_override("font", FONT_PIXEL)
	slot_count.add_theme_font_size_override("font_size", 14)
	slot_count.add_theme_color_override("font_color", COLOR_MUTED)
	moves_heading.add_child(slot_count)

	var pokemon: Dictionary = PokemonDatabase.get_pokemon(_current_starter)
	var pokemon_types: Array = pokemon.get("types", [])

	var moves_grid := GridContainer.new()
	moves_grid.columns = 2
	moves_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	moves_grid.add_theme_constant_override("h_separation", 12)
	moves_grid.add_theme_constant_override("v_separation", 12)
	parent.add_child(moves_grid)

	for slot_index in range(4):
		if slot_index < _player_moves.size():
			var move: Dictionary = MoveDatabase.get_move(_player_moves[slot_index])
			if not move.is_empty():
				move["type"] = BattleEngineScript.resolve_move_type(move, pokemon_types)
				_add_party_move(moves_grid, move)
			else:
				_add_party_empty_move(moves_grid)
		else:
			_add_party_empty_move(moves_grid)


func _add_party_empty_move(parent: GridContainer) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 116)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := _make_flat_style(
		Color(0.055, 0.075, 0.10, 1.0),
		Color(0.14, 0.20, 0.24, 1.0),
		1,
		4
	)
	style.set_content_margin_all(14.0)
	card.add_theme_stylebox_override("panel", style)
	parent.add_child(card)


func _build_party_abilities(parent: VBoxContainer, pokemon: Dictionary) -> void:
	var heading := Label.new()
	heading.text = "Abilities"
	heading.add_theme_font_override("font", FONT_BOLD)
	heading.add_theme_font_size_override("font_size", 22)
	heading.add_theme_color_override("font_color", COLOR_ACCENT)
	parent.add_child(heading)

	var abilities: Dictionary = pokemon.get("abilities", {})
	var ability_grid := GridContainer.new()
	ability_grid.columns = 2
	ability_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ability_grid.add_theme_constant_override("h_separation", 12)
	parent.add_child(ability_grid)

	var normal_abilities: Array = abilities.get("normal", [])
	var hidden_abilities: Array = abilities.get("hidden", [])
	_add_party_ability_group(ability_grid, "Normal abilities", normal_abilities)
	_add_party_ability_group(ability_grid, "Hidden ability", hidden_abilities)


func _add_party_ability_group(parent: GridContainer, heading_text: String, ability_values: Array) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 112)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := _make_flat_style(
		Color(0.075, 0.098, 0.135, 1.0),
		Color(0.16, 0.23, 0.28, 1.0),
		1,
		4
	)
	style.set_content_margin_all(14.0)
	card.add_theme_stylebox_override("panel", style)
	parent.add_child(card)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	card.add_child(column)

	var heading := Label.new()
	heading.text = heading_text
	heading.add_theme_font_override("font", FONT_BOLD)
	heading.add_theme_font_size_override("font_size", 17)
	heading.add_theme_color_override("font_color", COLOR_ACCENT)
	column.add_child(heading)

	var ability_names: PackedStringArray = []
	for ability in ability_values:
		ability_names.append(str(ability))

	var values_label := Label.new()
	values_label.text = ", ".join(ability_names) if not ability_names.is_empty() else "None recorded"
	values_label.add_theme_font_size_override("font_size", 18)
	values_label.add_theme_color_override("font_color", COLOR_TEXT)
	column.add_child(values_label)


func _add_party_stat(
	parent: Container,
	label_text: String,
	value: int,
	maximum: int,
	bar_color: Color = COLOR_ACCENT,
	value_text: String = "",
	detail_text: String = "",
	stat_text_color: Color = COLOR_TEXT
) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 86)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := _make_flat_style(
		Color(0.075, 0.098, 0.135, 1.0),
		Color(0.16, 0.23, 0.28, 1.0),
		1,
		4
	)
	style.set_content_margin_all(12.0)
	card.add_theme_stylebox_override("panel", style)
	parent.add_child(card)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 7)
	card.add_child(column)

	var heading := HBoxContainer.new()
	column.add_child(heading)

	var name_label := Label.new()
	name_label.text = label_text
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_font_override("font", FONT_PIXEL)
	name_label.add_theme_font_size_override("font_size", 17)
	name_label.add_theme_color_override("font_color", stat_text_color)
	heading.add_child(name_label)

	var value_label := Label.new()
	value_label.text = value_text if not value_text.is_empty() else str(value)
	value_label.add_theme_font_override("font", FONT_PIXEL_BOLD)
	value_label.add_theme_font_size_override("font_size", 17)
	value_label.add_theme_color_override("font_color", stat_text_color)
	heading.add_child(value_label)

	if not detail_text.is_empty():
		var detail_label := Label.new()
		detail_label.text = detail_text
		detail_label.add_theme_font_override("font", FONT_PIXEL)
		detail_label.add_theme_font_size_override("font_size", 11)
		detail_label.add_theme_color_override("font_color", COLOR_MUTED)
		column.add_child(detail_label)

	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = maxi(1, maximum)
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 14)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_theme_stylebox_override(
		"background",
		_make_flat_style(Color(0.025, 0.04, 0.055, 1.0), Color(0.18, 0.24, 0.27, 1.0), 1, 2)
	)
	bar.add_theme_stylebox_override(
		"fill",
		_make_flat_style(bar_color, bar_color, 0, 2)
	)
	column.add_child(bar)


func _add_party_move(parent: GridContainer, move: Dictionary) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 116)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := _make_flat_style(
		Color(0.075, 0.098, 0.135, 1.0),
		Color(0.16, 0.23, 0.28, 1.0),
		1,
		4
	)
	style.set_content_margin_all(14.0)
	card.add_theme_stylebox_override("panel", style)
	parent.add_child(card)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	card.add_child(row)

	row.add_child(_create_type_badge(str(move.get("type", "Normal")), Vector2(82, 42)))

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.add_theme_constant_override("separation", 3)
	row.add_child(details)

	var name_label := Label.new()
	name_label.text = str(move.get("name", "Unknown Move"))
	name_label.add_theme_font_override("font", FONT_BOLD)
	name_label.add_theme_font_size_override("font_size", 18)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	details.add_child(name_label)

	var category := str(move.get("category", "physical")).capitalize()
	var power_text := "Status" if category == "Status" else "%s  ·  %d power" % [category, int(move.get("power", 0))]
	var power_label := Label.new()
	power_label.text = power_text
	power_label.add_theme_font_override("font", FONT_PIXEL)
	power_label.add_theme_font_size_override("font_size", 13)
	power_label.add_theme_color_override("font_color", COLOR_MUTED)
	details.add_child(power_label)

	var accuracy: Variant = move.get("accuracy", 100)
	var accuracy_text := "—"
	if accuracy != null and int(accuracy) < 101:
		accuracy_text = "%d%%" % int(accuracy)
	var pp: Variant = move.get("pp")
	var pp_text := "—" if pp == null else str(int(pp))
	var meta_label := Label.new()
	meta_label.text = "Accuracy %s  ·  PP %s" % [accuracy_text, pp_text]
	meta_label.add_theme_font_override("font", FONT_PIXEL)
	meta_label.add_theme_font_size_override("font_size", 12)
	meta_label.add_theme_color_override("font_color", COLOR_MUTED)
	details.add_child(meta_label)


func _show_bag_screen() -> void:
	var page := _begin_screen("Bag")
	_add_information_panel(
		page,
		"Your bag is empty",
		"Items, Poké Balls, held items, and Z-Crystals will appear here once inventory gameplay is implemented."
	)
	_add_back_button(page)


func _show_pokemon_editor() -> void:
	if not debug_enabled:
		_show_main_menu()
		return
	var initialized_count := PokemonDatabase.ensure_graphics_settings_in_files()
	_pokemon_editor_migration_failed = initialized_count < 0
	if initialized_count < 0:
		_pokemon_editor_migration_message = PokemonDatabase.get_last_save_error()
	elif initialized_count > 0:
		_pokemon_editor_migration_message = "Added graphics defaults to %d Pokémon data files." % initialized_count
	else:
		_pokemon_editor_migration_message = "All Pokémon graphics data is already initialized."
	_pokemon_editor_records = PokemonDatabase.get_all_pokemon(true)
	if _pokemon_editor_records.is_empty():
		_show_main_menu()
		return
	if _pokemon_editor_selected_id.is_empty():
		_pokemon_editor_selected_id = _current_starter if not _current_starter.is_empty() else "Bulbasaur"
	if PokemonDatabase.get_pokemon(_pokemon_editor_selected_id).is_empty():
		_pokemon_editor_selected_id = "Bulbasaur"

	var page := _begin_screen("Pokémon Editor", "Graphics changes save directly to each Pokémon's data file.")
	var content := HBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 28)
	page.add_child(content)

	var controls := VBoxContainer.new()
	controls.custom_minimum_size.x = 390.0
	controls.size_flags_horizontal = Control.SIZE_SHRINK_END
	controls.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	controls.add_theme_constant_override("separation", 12)
	content.add_child(controls)

	var species_label := Label.new()
	species_label.text = "Pokémon"
	species_label.add_theme_font_override("font", FONT_BOLD)
	species_label.add_theme_font_size_override("font_size", 20)
	species_label.add_theme_color_override("font_color", COLOR_TEXT)
	controls.add_child(species_label)

	_pokemon_editor_search = LineEdit.new()
	_pokemon_editor_search.placeholder_text = "Search name or National Dex number"
	_pokemon_editor_search.custom_minimum_size.y = 48.0
	_pokemon_editor_search.add_theme_font_override("font", FONT_TEXT)
	_pokemon_editor_search.add_theme_font_size_override("font_size", 17)
	_pokemon_editor_search.text_changed.connect(_on_pokemon_editor_search_changed)
	controls.add_child(_pokemon_editor_search)

	_pokemon_editor_selector = OptionButton.new()
	_pokemon_editor_selector.custom_minimum_size.y = 52.0
	_pokemon_editor_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pokemon_editor_selector.focus_mode = Control.FOCUS_ALL
	_pokemon_editor_selector.add_theme_font_override("font", FONT_TEXT)
	_pokemon_editor_selector.add_theme_font_size_override("font_size", 17)
	_pokemon_editor_selector.item_selected.connect(_on_pokemon_editor_species_selected)
	controls.add_child(_pokemon_editor_selector)

	_pokemon_editor_scale_input = _add_pokemon_editor_spinbox(controls, "Sprite scale", 1, 16, 1, 4)

	_pokemon_editor_shadow_size_input = _add_pokemon_editor_spinbox(
		controls,
		"Shadow size",
		-9,
		9,
		1,
		3
	)

	_pokemon_editor_offset_x_input = _add_pokemon_editor_spinbox(controls, "Pokémon X offset", -512, 512, 1, 0)
	_pokemon_editor_offset_y_input = _add_pokemon_editor_spinbox(controls, "Pokémon Y offset", -512, 512, 1, 0)

	_pokemon_editor_shadow_offset_x_input = _add_pokemon_editor_spinbox(controls, "Shadow X offset", -512, 512, 1, 0)
	_pokemon_editor_shadow_offset_y_player_input = _add_pokemon_editor_spinbox(controls, "Player shadow Y", -512, 512, 1, 0)
	_pokemon_editor_shadow_offset_y_opponent_input = _add_pokemon_editor_spinbox(controls, "Opponent shadow Y", -512, 512, 1, 0)

	var help_text := Label.new()
	help_text.text = "Pokémon offsets move the sprite. Both battle Pokémon use the player's shadow-size setting (the silhouette still scales with its sprite). Shadow offsets move it independently; X is shared, while player and opponent Y offsets are separate."
	help_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help_text.add_theme_font_size_override("font_size", 15)
	help_text.add_theme_color_override("font_color", COLOR_MUTED)
	controls.add_child(help_text)

	var preview_panel := PanelContainer.new()
	preview_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(Color(0.075, 0.095, 0.135, 1.0), Color(0.27, 0.37, 0.40, 1.0), 1)
	)
	content.add_child(preview_panel)

	_pokemon_editor_preview_stage = Control.new()
	_pokemon_editor_preview_stage.custom_minimum_size = Vector2(680.0, 520.0)
	_pokemon_editor_preview_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pokemon_editor_preview_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pokemon_editor_preview_stage.clip_contents = true
	preview_panel.add_child(_pokemon_editor_preview_stage)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 14)
	page.add_child(footer)
	_pokemon_editor_status = Label.new()
	_pokemon_editor_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pokemon_editor_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pokemon_editor_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pokemon_editor_status.add_theme_font_size_override("font_size", 15)
	_pokemon_editor_status.add_theme_color_override("font_color", COLOR_MUTED)
	footer.add_child(_pokemon_editor_status)
	var back_button := _make_button("Back", Callable(self, "_show_main_menu"), 50.0)
	back_button.custom_minimum_size.x = 150.0
	footer.add_child(back_button)

	_refresh_pokemon_editor_options()
	_load_pokemon_editor_values()


func _add_pokemon_editor_spinbox(
	parent: VBoxContainer,
	label_text: String,
	minimum: int,
	maximum: int,
	step: int,
	default_value: int
) -> SpinBox:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", FONT_BOLD)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", COLOR_TEXT)
	row.add_child(label)
	var spin_box := SafeSpinBox.new()
	spin_box.min_value = minimum
	spin_box.max_value = maximum
	spin_box.step = step
	spin_box.value = default_value
	spin_box.custom_minimum_size = Vector2(140.0, 48.0)
	spin_box.add_theme_font_override("font", FONT_TEXT)
	spin_box.add_theme_font_size_override("font_size", 18)
	spin_box.value_changed.connect(_on_pokemon_editor_number_changed)
	row.add_child(spin_box)
	return spin_box


func _on_pokemon_editor_search_changed(_search_text: String) -> void:
	_refresh_pokemon_editor_options()


func _refresh_pokemon_editor_options() -> void:
	if not is_instance_valid(_pokemon_editor_selector):
		return
	var previous_selection := _pokemon_editor_selected_id
	var query := ""
	if is_instance_valid(_pokemon_editor_search):
		query = _pokemon_editor_search.text.strip_edges().to_lower()
	_pokemon_editor_selector.clear()
	var selected_index := -1
	for pokemon_value in _pokemon_editor_records:
		if typeof(pokemon_value) != TYPE_DICTIONARY:
			continue
		var pokemon: Dictionary = pokemon_value
		var pokemon_id := str(pokemon.get("id", ""))
		var pokemon_name := str(pokemon.get("name", pokemon_id))
		var dex_text := str(pokemon.get("nationaldex", ""))
		if pokemon_id.is_empty():
			continue
		if not query.is_empty() and not pokemon_name.to_lower().contains(query) and not dex_text.contains(query) and not pokemon_id.to_lower().contains(query):
			continue
		_pokemon_editor_selector.add_item("%04d  %s" % [int(pokemon.get("nationaldex", 0)), pokemon_name])
		var option_index := _pokemon_editor_selector.item_count - 1
		_pokemon_editor_selector.set_item_metadata(option_index, pokemon_id)
		if pokemon_id == previous_selection:
			selected_index = option_index
	if _pokemon_editor_selector.item_count == 0:
		_pokemon_editor_selector.add_item("No Pokémon found")
		_pokemon_editor_selector.disabled = true
		_pokemon_editor_selected_id = ""
		return
	_pokemon_editor_selector.disabled = false
	if selected_index < 0:
		selected_index = 0
		_pokemon_editor_selected_id = str(_pokemon_editor_selector.get_item_metadata(0))
	_pokemon_editor_selector.select(selected_index)
	if previous_selection != _pokemon_editor_selected_id:
		_load_pokemon_editor_values()


func _on_pokemon_editor_species_selected(index: int) -> void:
	_pokemon_editor_selected_id = str(_pokemon_editor_selector.get_item_metadata(index))
	_load_pokemon_editor_values()


func _load_pokemon_editor_values() -> void:
	if not is_instance_valid(_pokemon_editor_scale_input) or not is_instance_valid(_pokemon_editor_shadow_size_input) or not is_instance_valid(_pokemon_editor_offset_x_input) or not is_instance_valid(_pokemon_editor_offset_y_input) or not is_instance_valid(_pokemon_editor_shadow_offset_x_input) or not is_instance_valid(_pokemon_editor_shadow_offset_y_player_input) or not is_instance_valid(_pokemon_editor_shadow_offset_y_opponent_input):
		return
	var pokemon: Dictionary = PokemonDatabase.get_pokemon(_pokemon_editor_selected_id)
	if pokemon.is_empty():
		return
	var graphics := PokemonDatabase.get_graphics_settings(_pokemon_editor_selected_id)
	_pokemon_editor_controls_populating = true
	_pokemon_editor_scale_input.value = int(graphics.get("scale", 4))
	_pokemon_editor_offset_x_input.value = int(graphics.get("offset_x", 0))
	_pokemon_editor_offset_y_input.value = int(graphics.get("offset_y", 0))
	_pokemon_editor_shadow_size_input.value = int(graphics.get("shadow", 3))
	_pokemon_editor_shadow_offset_x_input.value = int(graphics.get("shadow_offset_x", 0))
	_pokemon_editor_shadow_offset_y_player_input.value = int(graphics.get("shadow_offset_y_player", 0))
	_pokemon_editor_shadow_offset_y_opponent_input.value = int(graphics.get("shadow_offset_y_opponent", 0))
	_pokemon_editor_controls_populating = false
	_update_pokemon_editor_preview()
	var status_text := "Editing %s · %s" % [str(pokemon.get("name", _pokemon_editor_selected_id)), PokemonDatabase.get_data_path(_pokemon_editor_selected_id)]
	if not _pokemon_editor_migration_message.is_empty():
		status_text += "\n" + _pokemon_editor_migration_message
	_update_pokemon_editor_status(status_text, _pokemon_editor_migration_failed)


func _on_pokemon_editor_number_changed(_value: float) -> void:
	_save_pokemon_editor_graphics()


func _save_pokemon_editor_graphics() -> void:
	if _pokemon_editor_controls_populating or _pokemon_editor_selected_id.is_empty() or not is_instance_valid(_pokemon_editor_scale_input) or not is_instance_valid(_pokemon_editor_shadow_size_input) or not is_instance_valid(_pokemon_editor_offset_x_input) or not is_instance_valid(_pokemon_editor_offset_y_input) or not is_instance_valid(_pokemon_editor_shadow_offset_x_input) or not is_instance_valid(_pokemon_editor_shadow_offset_y_player_input) or not is_instance_valid(_pokemon_editor_shadow_offset_y_opponent_input):
		return
	var settings := {
		"scale": int(round(_pokemon_editor_scale_input.value)),
		"shadow": int(round(_pokemon_editor_shadow_size_input.value)),
		"offset_x": int(round(_pokemon_editor_offset_x_input.value)),
		"offset_y": int(round(_pokemon_editor_offset_y_input.value)),
		"shadow_offset_x": int(round(_pokemon_editor_shadow_offset_x_input.value)),
		"shadow_offset_y_player": int(round(_pokemon_editor_shadow_offset_y_player_input.value)),
		"shadow_offset_y_opponent": int(round(_pokemon_editor_shadow_offset_y_opponent_input.value))
	}
	if PokemonDatabase.save_graphics_settings(_pokemon_editor_selected_id, settings):
		_update_pokemon_editor_status("Saved · %s" % PokemonDatabase.get_data_path(_pokemon_editor_selected_id))
	else:
		_update_pokemon_editor_status(PokemonDatabase.get_last_save_error(), true)
	_update_pokemon_editor_preview()


func _update_pokemon_editor_status(message: String, is_error: bool = false) -> void:
	if not is_instance_valid(_pokemon_editor_status):
		return
	_pokemon_editor_status.text = message
	_pokemon_editor_status.add_theme_color_override("font_color", Color(0.95, 0.48, 0.42, 1.0) if is_error else COLOR_MUTED)


func _update_pokemon_editor_preview() -> void:
	if not is_instance_valid(_pokemon_editor_preview_stage):
		return

	var pokemon: Dictionary = PokemonDatabase.get_pokemon(_pokemon_editor_selected_id)
	if pokemon.is_empty():
		return
	var graphics := PokemonDatabase.get_graphics_settings(_pokemon_editor_selected_id)
	var platform_center := Vector2(0.50, 0.78)

	# Build the preview scene only once. Controls and their texture resources are
	# reused for every subsequent slider/SpinBox change.
	if not is_instance_valid(_pokemon_editor_preview_sprite):
		var background := TextureRect.new()
		background.texture = load(BATTLE_GRASS_BACKGROUND)
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		background.stretch_mode = TextureRect.STRETCH_SCALE
		background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pokemon_editor_preview_stage.add_child(background)

		var platform_texture := load(BATTLE_GRASS_PLATFORM) as Texture2D
		if platform_texture != null:
			var platform := TextureRect.new()
			platform.texture = platform_texture
			platform.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			platform.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			platform.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			platform.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_set_anchored_rect(platform, platform_center, _get_battle_art_size(platform_texture))
			_pokemon_editor_preview_stage.add_child(platform)

		_pokemon_editor_preview_sprite = TextureRect.new()
		_pokemon_editor_preview_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_pokemon_editor_preview_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_pokemon_editor_preview_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_pokemon_editor_preview_sprite.flip_h = true
		_pokemon_editor_preview_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE

		# Keep the silhouette behind the Pokémon, as in the plugin's battler z-order.
		_pokemon_editor_preview_shadow = TextureRect.new()
		_pokemon_editor_preview_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_pokemon_editor_preview_shadow.stretch_mode = TextureRect.STRETCH_SCALE
		_pokemon_editor_preview_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_pokemon_editor_preview_shadow.modulate = Color(1.0, 1.0, 1.0, POKEMON_SHADOW_OPACITY)
		_pokemon_editor_preview_shadow.flip_h = true
		_pokemon_editor_preview_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pokemon_editor_preview_stage.add_child(_pokemon_editor_preview_shadow)

		_pokemon_editor_preview_stage.add_child(_pokemon_editor_preview_sprite)

		_pokemon_editor_preview_missing_label = Label.new()
		_pokemon_editor_preview_missing_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		_pokemon_editor_preview_missing_label.add_theme_color_override("font_color", COLOR_TEXT)
		_pokemon_editor_preview_stage.add_child(_pokemon_editor_preview_missing_label)

	# Loading the selected species' sprite happens only when the species changes.
	if _pokemon_editor_preview_species_id != _pokemon_editor_selected_id:
		var pokemon_path := "res://Assets/Pokemon/Normal/%s.png" % _pokemon_editor_selected_id.to_upper()
		_pokemon_editor_preview_sprite.texture = load(pokemon_path) as Texture2D
		_pokemon_editor_preview_species_id = _pokemon_editor_selected_id

	var sprite_texture := _pokemon_editor_preview_sprite.texture
	_pokemon_editor_preview_sprite.visible = sprite_texture != null
	_pokemon_editor_preview_missing_label.visible = sprite_texture == null
	var sprite_size := Vector2.ZERO
	if sprite_texture == null:
		_pokemon_editor_preview_missing_label.text = "No sprite found for %s" % str(pokemon.get("name", _pokemon_editor_selected_id))
	else:
		var sprite_scale := int(graphics.get("scale", 4))
		sprite_size = _get_pokemon_sprite_size(sprite_texture, sprite_scale)
		_pokemon_editor_preview_sprite.custom_minimum_size = sprite_size
		_position_pokemon_sprite(_pokemon_editor_preview_sprite, platform_center, sprite_size, graphics)

	var shadow_setting := int(graphics.get("shadow", 3))
	var shadow_texture: Texture2D = null
	if sprite_texture != null and shadow_setting != 0:
		shadow_texture = _get_pokemon_shadow_texture(_pokemon_editor_selected_id, sprite_texture)
	_pokemon_editor_preview_shadow.texture = shadow_texture
	_pokemon_editor_preview_shadow.visible = shadow_texture != null
	if shadow_texture != null:
		_position_pokemon_shadow(
			_pokemon_editor_preview_shadow,
			platform_center,
			sprite_size,
			graphics,
			true
		)


func _show_settings_screen() -> void:
	var page := _begin_screen("Settings")

	var settings_content := VBoxContainer.new()
	settings_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_content.alignment = BoxContainer.ALIGNMENT_CENTER
	settings_content.add_theme_constant_override("separation", 18)
	page.add_child(settings_content)

	var pokemon: Dictionary = PokemonDatabase.get_pokemon(_current_starter)

	var profile_row := HBoxContainer.new()
	profile_row.custom_minimum_size = Vector2(0, 200)
	profile_row.add_theme_constant_override("separation", 20)
	settings_content.add_child(profile_row)

	var sprite := _create_pokemon_sprite(_current_starter, Vector2(192, 192))
	sprite.flip_h = true
	profile_row.add_child(sprite)

	var details := VBoxContainer.new()
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 4)
	profile_row.add_child(details)

	var name_label := Label.new()
	name_label.text = str(pokemon.get("name", _current_starter))
	name_label.add_theme_font_override("font", FONT_BOLD)
	name_label.add_theme_font_size_override("font_size", 30)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	details.add_child(name_label)

	var profile_details := Label.new()
	profile_details.text = "Lv. %d · %d EXP" % [_player_level, _player_experience]
	profile_details.add_theme_font_override("font", FONT_PIXEL_BOLD)
	profile_details.add_theme_font_size_override("font_size", 16)
	profile_details.add_theme_color_override("font_color", COLOR_MUTED)
	details.add_child(profile_details)

	var partner_heading := Label.new()
	partner_heading.text = "Starter"
	partner_heading.add_theme_font_override("font", FONT_BOLD)
	partner_heading.add_theme_font_size_override("font_size", 18)
	partner_heading.add_theme_color_override("font_color", COLOR_ACCENT)
	settings_content.add_child(partner_heading)

	_add_settings_action_row(
		settings_content,
		"Choose a different starter",
		"Change",
		Callable(self, "_change_starter")
	)

	var save_heading := Label.new()
	save_heading.text = "Save data"
	save_heading.add_theme_font_override("font", FONT_BOLD)
	save_heading.add_theme_font_size_override("font_size", 18)
	save_heading.add_theme_color_override("font_color", COLOR_ACCENT)
	settings_content.add_child(save_heading)

	_add_settings_action_row(
		settings_content,
		"Local save",
		"Delete",
		Callable(self, "_show_delete_save_confirmation"),
		true
	)

	_add_back_button(page)

func _add_settings_action_row(
	parent: VBoxContainer,
	title_text: String,
	button_text: String,
	action: Callable,
	is_dangerous: bool = false
) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.custom_minimum_size = Vector2(0, 64)
	parent.add_child(row)

	var title := Label.new()
	title.text = title_text
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_BOLD)
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", COLOR_TEXT)
	row.add_child(title)

	var action_button := _make_button(button_text, action, 48.0)
	action_button.custom_minimum_size.x = 155
	action_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	if is_dangerous:
		action_button.add_theme_stylebox_override(
			"normal",
			_make_flat_style(Color(0.34, 0.14, 0.15, 1.0), Color(0.70, 0.31, 0.30, 1.0), 1, 4)
		)
		var danger_select_style := _make_flat_style(
			Color(0.48, 0.17, 0.18, 1.0),
			Color(0.87, 0.40, 0.37, 1.0),
			2,
			4
		)
		action_button.add_theme_stylebox_override("hover", danger_select_style)
		action_button.add_theme_stylebox_override("focus", danger_select_style)
	row.add_child(action_button)

func _show_delete_save_confirmation(error_message: String = "") -> void:
	var page := _begin_screen("Delete save?", "This cannot be undone.")

	var warning_label := Label.new()
	warning_label.text = "Your starter, level, experience, and known moves will be erased from this device."
	warning_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning_label.add_theme_font_size_override("font_size", 19)
	warning_label.add_theme_color_override("font_color", COLOR_TEXT)
	page.add_child(warning_label)

	if not error_message.is_empty():
		var error_label := Label.new()
		error_label.text = error_message
		error_label.add_theme_color_override("font_color", COLOR_MUTED)
		page.add_child(error_label)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_BEGIN
	actions.add_theme_constant_override("separation", 14)
	page.add_child(actions)

	var cancel_button := _make_button(
		"Cancel",
		Callable(self, "_show_settings_screen"),
		52.0
	)
	cancel_button.custom_minimum_size.x = 160.0
	actions.add_child(cancel_button)

	var confirm_button := _make_button(
		"Delete save",
		Callable(self, "_confirm_delete_save"),
		52.0
	)
	confirm_button.custom_minimum_size.x = 190.0
	confirm_button.add_theme_stylebox_override(
		"normal",
		_make_flat_style(Color(0.34, 0.14, 0.15, 1.0), Color(0.70, 0.31, 0.30, 1.0), 1, 4)
	)
	var danger_select_style := _make_flat_style(
		Color(0.48, 0.17, 0.18, 1.0),
		Color(0.87, 0.40, 0.37, 1.0),
		2,
		4
	)
	confirm_button.add_theme_stylebox_override("hover", danger_select_style)
	confirm_button.add_theme_stylebox_override("focus", danger_select_style)
	actions.add_child(confirm_button)

func _confirm_delete_save() -> void:
	var save_path := ProjectSettings.globalize_path(SAVE_PATH)
	var delete_error: int = OK
	if FileAccess.file_exists(SAVE_PATH):
		delete_error = DirAccess.remove_absolute(save_path)

	if delete_error != OK:
		_show_delete_save_confirmation(
			"Couldn't delete the local save (error %d)." % delete_error
		)
		return

	_current_starter = ""
	_selected_starter = ""
	_selection_return_page = ""
	_reset_player_progress("")
	_show_starter_selection()


func _change_starter() -> void:
	if debug_enabled:
		_debug_selection_return_page = "settings"
		_debug_selected_pokemon = _current_starter
		_show_debug_starter_selection()
		return

	_selection_return_page = "settings"
	_selected_starter = _current_starter
	_show_starter_selection()


func _add_information_panel(
	page: VBoxContainer,
	heading_text: String,
	body_text: String
) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(COLOR_PANEL, Color(0.20, 0.27, 0.37, 1.0), 1)
	)
	page.add_child(panel)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)

	var heading := Label.new()
	heading.text = heading_text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 26)
	heading.add_theme_color_override("font_color", COLOR_TEXT)
	column.add_child(heading)

	var body := Label.new()
	body.text = body_text
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 18)
	body.add_theme_color_override("font_color", COLOR_MUTED)
	column.add_child(body)


func _add_back_button(page: VBoxContainer) -> void:
	var back_button := _make_button(
		"Back",
		Callable(self, "_show_main_menu"),
		48.0
	)
	back_button.custom_minimum_size.x = 132.0
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	page.add_child(back_button)

func _create_item_icon(item_id: String, target_size: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.custom_minimum_size = target_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var item_path := "res://Assets/Items/%s.png" % item_id.to_upper()
	if ResourceLoader.exists(item_path):
		var texture := load(item_path)
		if texture is Texture2D:
			icon.texture = texture

	return icon


func _get_scaled_texture_size(texture: Texture2D, pixel_scale: int) -> Vector2:
	return Vector2(texture.get_size()) * pixel_scale


func _get_battle_art_size(battle_art_texture: Texture2D) -> Vector2:
	return _get_scaled_texture_size(battle_art_texture, BATTLE_ART_PIXEL_SCALE)


func _get_pokemon_sprite_size(
	pokemon_texture: Texture2D,
	pixel_scale: int = POKEMON_SPRITE_PIXEL_SCALE
) -> Vector2:
	return _get_scaled_texture_size(pokemon_texture, clampi(pixel_scale, 1, 16))


func _get_pokemon_shadow_size(sprite_size: Vector2, shadow_setting: int) -> Vector2:
	var normalized_setting := clampi(shadow_setting, -9, 9)
	if normalized_setting == 0:
		return Vector2.ZERO
	# The Essentials plugin subtracts one from positive values before applying its zoom adjustments.
	var adjusted_setting := normalized_setting - 1 if normalized_setting > 0 else normalized_setting
	var adjusted_float := float(adjusted_setting)
	return Vector2(
		sprite_size.x * (1.0 + adjusted_float * POKEMON_SHADOW_HORIZONTAL_STEP),
		sprite_size.y * (POKEMON_SHADOW_VERTICAL_SCALE + adjusted_float * POKEMON_SHADOW_VERTICAL_STEP)
	)


func _get_pokemon_shadow_texture(
	pokemon_id: String,
	sprite_texture: Texture2D,
	is_alpha: bool = false
) -> Texture2D:
	if sprite_texture == null:
		return null
	var cache_key := "%s:%s" % [pokemon_id.to_upper(), "ALPHA" if is_alpha else "NORMAL"]
	if _pokemon_shadow_texture_cache.has(cache_key):
		return _pokemon_shadow_texture_cache[cache_key] as Texture2D

	var silhouette_image := sprite_texture.get_image()
	if silhouette_image == null or silhouette_image.is_empty():
		return null
	silhouette_image.convert(Image.FORMAT_RGBA8)
	var shadow_color := Color(0.12, 0.006, 0.012, 1.0) if is_alpha else Color.BLACK
	for y in range(silhouette_image.get_height()):
		for x in range(silhouette_image.get_width()):
			var source_alpha := silhouette_image.get_pixel(x, y).a
			silhouette_image.set_pixel(
				x,
				y,
				Color(shadow_color.r, shadow_color.g, shadow_color.b, source_alpha)
			)

	var shadow_texture := ImageTexture.create_from_image(silhouette_image)
	_pokemon_shadow_texture_cache[cache_key] = shadow_texture
	return shadow_texture


func _get_alpha_outline_texture(pokemon_id: String, sprite_texture: Texture2D) -> Texture2D:
	if sprite_texture == null:
		return null
	var cache_key := pokemon_id.to_upper()
	if _pokemon_alpha_outline_texture_cache.has(cache_key):
		return _pokemon_alpha_outline_texture_cache[cache_key] as Texture2D

	var source_image := sprite_texture.get_image()
	if source_image == null or source_image.is_empty():
		return null
	source_image.convert(Image.FORMAT_RGBA8)

	var source_width := source_image.get_width()
	var source_height := source_image.get_height()
	var outline_image := Image.create(
		source_width + 2,
		source_height + 2,
		false,
		Image.FORMAT_RGBA8
	)
	outline_image.fill(Color(0.0, 0.0, 0.0, 0.0))

	# Build a one-source-pixel, eight-neighbour alpha dilation as a separate image.
	# Original opaque pixels stay transparent here; the Pokémon sprite covers them.
	for source_y in range(-1, source_height + 1):
		for source_x in range(-1, source_width + 1):
			var current_alpha := 0.0
			if (
				source_x >= 0
				and source_x < source_width
				and source_y >= 0
				and source_y < source_height
			):
				current_alpha = source_image.get_pixel(source_x, source_y).a
			if current_alpha > 0.01:
				continue

			var border_alpha := 0.0
			for neighbor_y in range(-1, 2):
				for neighbor_x in range(-1, 2):
					var sample_x := source_x + neighbor_x
					var sample_y := source_y + neighbor_y
					if (
						sample_x < 0
						or sample_x >= source_width
						or sample_y < 0
						or sample_y >= source_height
					):
						continue
					border_alpha = maxf(
						border_alpha,
						source_image.get_pixel(sample_x, sample_y).a
					)
			if border_alpha > 0.01:
				outline_image.set_pixel(
					source_x + 1,
					source_y + 1,
					Color(0.95, 0.025, 0.075, border_alpha)
				)

	var outline_texture := ImageTexture.create_from_image(outline_image)
	_pokemon_alpha_outline_texture_cache[cache_key] = outline_texture
	return outline_texture


func _create_alpha_outline(
	pokemon_id: String,
	sprite_texture: Texture2D,
	sprite_size: Vector2,
	platform_center: Vector2,
	graphics: Dictionary,
	display_pixel_scale: int,
	flip_h: bool
) -> TextureRect:
	var outline_texture := _get_alpha_outline_texture(pokemon_id, sprite_texture)
	if outline_texture == null:
		return null

	var outline := TextureRect.new()
	outline.texture = outline_texture
	outline.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	outline.stretch_mode = TextureRect.STRETCH_SCALE
	outline.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outline.flip_h = flip_h
	_position_alpha_outline(
		outline,
		platform_center,
		sprite_size,
		graphics,
		display_pixel_scale
	)
	return outline


func _position_alpha_outline(
	outline: TextureRect,
	platform_center: Vector2,
	sprite_size: Vector2,
	graphics: Dictionary,
	display_pixel_scale: int
) -> void:
	var padding := float(maxi(1, display_pixel_scale))
	var outline_size := sprite_size + Vector2.ONE * padding * 2.0
	_set_anchored_rect(outline, platform_center, outline_size)

	var offset_x := int(graphics.get("offset_x", 0))
	var offset_y := int(graphics.get("offset_y", 0))
	outline.offset_left += offset_x
	outline.offset_right += offset_x
	# The new texture's transparent one-pixel border surrounds the original sprite.
	outline.offset_top = -sprite_size.y + offset_y - padding
	outline.offset_bottom = offset_y + padding


func _create_pokemon_shadow(
	pokemon_id: String,
	sprite_texture: Texture2D,
	sprite_size: Vector2,
	platform_center: Vector2,
	graphics: Dictionary,
	flip_h: bool = false,
	is_alpha: bool = false
) -> TextureRect:
	var shadow_setting := int(graphics.get("shadow", 3))
	if shadow_setting == 0:
		return null
	var shadow_texture := _get_pokemon_shadow_texture(pokemon_id, sprite_texture, is_alpha)
	if shadow_texture == null:
		return null

	var shadow := TextureRect.new()
	shadow.texture = shadow_texture
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_SCALE
	shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow.modulate = Color(1.0, 1.0, 1.0, POKEMON_SHADOW_OPACITY)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.flip_h = flip_h
	_position_pokemon_shadow(shadow, platform_center, sprite_size, graphics, flip_h)
	return shadow


func _position_pokemon_shadow(
	shadow: TextureRect,
	platform_center: Vector2,
	sprite_size: Vector2,
	graphics: Dictionary,
	is_player_side: bool = false
) -> void:
	var shadow_setting := int(graphics.get("shadow", 3))
	var shadow_rect_size := _get_pokemon_shadow_size(sprite_size, shadow_setting)
	if shadow_rect_size == Vector2.ZERO:
		shadow.visible = false
		return
	shadow.visible = true
	_set_anchored_rect(shadow, platform_center, shadow_rect_size)
	# The silhouette follows the Pokémon's own metrics, then adds the plugin-style
	# independent shadow metrics on top.
	var offset_x := int(graphics.get("offset_x", 0)) + int(graphics.get("shadow_offset_x", 0))
	var shadow_y_key := "shadow_offset_y_player" if is_player_side else "shadow_offset_y_opponent"
	var offset_y := int(graphics.get("offset_y", 0)) + int(graphics.get(shadow_y_key, 0))
	shadow.offset_left += offset_x
	shadow.offset_right += offset_x
	# Align the sprite's projected silhouette with the battler's ground position.
	# RPG Maker battler sprites use a bottom-center origin. The plugin shifts the
	# shadow up by one quarter of its rendered height from that ground anchor.
	var shadow_bottom_offset := float(offset_y) - (shadow_rect_size.y * 0.25)
	shadow.offset_top = shadow_bottom_offset - shadow_rect_size.y
	shadow.offset_bottom = shadow_bottom_offset


func _position_pokemon_sprite(
	sprite: TextureRect,
	platform_center: Vector2,
	sprite_size: Vector2,
	graphics: Dictionary
) -> void:
	_set_anchored_rect(sprite, platform_center, sprite_size)
	var offset_x := int(graphics.get("offset_x", 0))
	var offset_y := int(graphics.get("offset_y", 0))
	sprite.offset_left += offset_x
	sprite.offset_right += offset_x
	sprite.offset_top = -sprite_size.y + offset_y
	sprite.offset_bottom = offset_y


func _get_alpha_appearance_textures(
	pokemon_id: String,
	sprite_texture: Texture2D
) -> Dictionary:
	if sprite_texture == null:
		return {}
	var cache_key := pokemon_id.to_upper()
	if _pokemon_alpha_appearance_texture_cache.has(cache_key):
		return _pokemon_alpha_appearance_texture_cache[cache_key]

	var result := {"sprite": sprite_texture, "glow": null}
	var eye_mask_path := "res://Assets/Pokemon/Eyes/%s.png" % cache_key
	if not ResourceLoader.exists(eye_mask_path):
		_pokemon_alpha_appearance_texture_cache[cache_key] = result
		return result

	var eye_mask_texture := load(eye_mask_path) as Texture2D
	if eye_mask_texture == null:
		_pokemon_alpha_appearance_texture_cache[cache_key] = result
		return result

	var sprite_image := sprite_texture.get_image()
	var eye_mask_image := eye_mask_texture.get_image()
	if (
		sprite_image == null
		or sprite_image.is_empty()
		or eye_mask_image == null
		or eye_mask_image.is_empty()
	):
		_pokemon_alpha_appearance_texture_cache[cache_key] = result
		return result

	var colored_sprite_image := _build_alpha_eye_sprite_image(sprite_image, eye_mask_image)
	if colored_sprite_image != null:
		result["sprite"] = ImageTexture.create_from_image(colored_sprite_image)

	var glow_image := _build_alpha_eye_glow_image(sprite_image, eye_mask_image)
	if glow_image != null:
		result["glow"] = ImageTexture.create_from_image(glow_image)

	_pokemon_alpha_appearance_texture_cache[cache_key] = result
	return result


func _build_alpha_eye_sprite_image(sprite_source: Image, eye_mask_source: Image) -> Image:
	if (
		sprite_source == null
		or sprite_source.is_empty()
		or eye_mask_source == null
		or eye_mask_source.is_empty()
	):
		return null

	var sprite_image := sprite_source.duplicate() as Image
	var eye_mask_image := eye_mask_source.duplicate() as Image
	sprite_image.convert(Image.FORMAT_RGBA8)
	eye_mask_image.convert(Image.FORMAT_RGBA8)
	if (
		eye_mask_image.get_width() != sprite_image.get_width()
		or eye_mask_image.get_height() != sprite_image.get_height()
	):
		eye_mask_image.resize(
			sprite_image.get_width(),
			sprite_image.get_height(),
			Image.INTERPOLATE_NEAREST
		)

	var dark_eye_color := Color(0.52, 0.005, 0.035, 1.0)
	var bright_eye_color := Color(1.0, 0.28, 0.40, 1.0)
	for y in range(sprite_image.get_height()):
		for x in range(sprite_image.get_width()):
			var sprite_pixel := sprite_image.get_pixel(x, y)
			var mask_pixel := eye_mask_image.get_pixel(x, y)
			if sprite_pixel.a <= 0.01 or mask_pixel.a <= 0.01:
				continue

			var mask_luminance := (
				mask_pixel.r * 0.299
				+ mask_pixel.g * 0.587
				+ mask_pixel.b * 0.114
			)
			var eye_color := dark_eye_color.lerp(
				bright_eye_color,
				clampf(mask_luminance, 0.0, 1.0)
			)
			sprite_image.set_pixel(
				x,
				y,
				Color(eye_color.r, eye_color.g, eye_color.b, sprite_pixel.a)
			)

	return sprite_image


func _build_alpha_eye_glow_image(sprite_source: Image, eye_mask_source: Image) -> Image:
	if (
		sprite_source == null
		or sprite_source.is_empty()
		or eye_mask_source == null
		or eye_mask_source.is_empty()
	):
		return null

	var sprite_image := sprite_source.duplicate() as Image
	var eye_mask_image := eye_mask_source.duplicate() as Image
	sprite_image.convert(Image.FORMAT_RGBA8)
	eye_mask_image.convert(Image.FORMAT_RGBA8)
	if (
		eye_mask_image.get_width() != sprite_image.get_width()
		or eye_mask_image.get_height() != sprite_image.get_height()
	):
		eye_mask_image.resize(
			sprite_image.get_width(),
			sprite_image.get_height(),
			Image.INTERPOLATE_NEAREST
		)

	var image_width := sprite_image.get_width()
	var image_height := sprite_image.get_height()
	var glow_width := image_width * ALPHA_EYE_GLOW_TEXTURE_SCALE
	var glow_height := image_height * ALPHA_EYE_GLOW_TEXTURE_SCALE
	var glow_image := Image.create(glow_width, glow_height, false, Image.FORMAT_RGBA8)
	glow_image.fill(Color(0.0, 0.0, 0.0, 0.0))

	var glow_color := Color(1.0, 0.035, 0.12, 1.0)
	var radius_squared := ALPHA_EYE_GLOW_RADIUS * ALPHA_EYE_GLOW_RADIUS
	var gaussian_denominator := 2.0 * ALPHA_EYE_GLOW_SIGMA * ALPHA_EYE_GLOW_SIGMA
	var glow_found := false

	# Render a smooth, high-resolution Gaussian halo from the marked eye pixels.
	# The original sprite is rendered above this layer, so its eyes and face stay untouched.
	for y in range(glow_height):
		var source_y := (float(y) + 0.5) / float(ALPHA_EYE_GLOW_TEXTURE_SCALE)
		var minimum_source_y := maxi(0, floori(source_y - ALPHA_EYE_GLOW_RADIUS))
		var maximum_source_y := mini(image_height - 1, ceili(source_y + ALPHA_EYE_GLOW_RADIUS))
		for x in range(glow_width):
			var source_x := (float(x) + 0.5) / float(ALPHA_EYE_GLOW_TEXTURE_SCALE)
			var minimum_source_x := maxi(0, floori(source_x - ALPHA_EYE_GLOW_RADIUS))
			var maximum_source_x := mini(image_width - 1, ceili(source_x + ALPHA_EYE_GLOW_RADIUS))

			# TEST: allow the glow to render over the marked eye pixels as well.
			var halo_strength := 0.0
			for eye_y in range(minimum_source_y, maximum_source_y + 1):
				for eye_x in range(minimum_source_x, maximum_source_x + 1):
					var eye_alpha := eye_mask_image.get_pixel(eye_x, eye_y).a
					if eye_alpha <= 0.01:
						continue
					var distance_squared := (
						pow(source_x - (float(eye_x) + 0.5), 2.0)
						+ pow(source_y - (float(eye_y) + 0.5), 2.0)
					)
					if distance_squared > radius_squared:
						continue
					var falloff := exp(-distance_squared / gaussian_denominator)
					halo_strength = maxf(halo_strength, eye_alpha * falloff)

			if halo_strength > 0.005:
				glow_image.set_pixel(
					x,
					y,
					Color(
						glow_color.r,
						glow_color.g,
						glow_color.b,
						halo_strength * ALPHA_EYE_GLOW_OPACITY
					)
				)
				glow_found = true

	return glow_image if glow_found else null


func _create_alpha_eye_glow(
	glow_texture: Texture2D,
	sprite_size: Vector2,
	platform_center: Vector2,
	graphics: Dictionary,
	flip_h: bool
) -> TextureRect:
	var glow := TextureRect.new()
	glow.texture = glow_texture
	glow.custom_minimum_size = sprite_size
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# The glow texture is supersampled and linearly filtered for a soft halo.
	glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.flip_h = flip_h
	_position_pokemon_sprite(glow, platform_center, sprite_size, graphics)
	return glow


func _create_pokemon_sprite(pokemon_id: String, target_size: Vector2) -> TextureRect:
	var sprite := TextureRect.new()
	sprite.custom_minimum_size = target_size
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var sprite_path := "res://Assets/Pokemon/Normal/%s.png" % pokemon_id.to_upper()
	if ResourceLoader.exists(sprite_path):
		var texture := load(sprite_path)
		if texture is Texture2D:
			sprite.texture = texture

	return sprite


func _create_party_pokemon_image(pokemon_id: String, maximum_size: Vector2) -> TextureRect:
	var portrait_path := "res://Assets/Pokemon/Portraits/%s.png" % pokemon_id
	var sprite_path := "res://Assets/Pokemon/Normal/%s.png" % pokemon_id.to_upper()
	var image_path := portrait_path if ResourceLoader.exists(portrait_path) else sprite_path
	var image := TextureRect.new()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	image.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	if not ResourceLoader.exists(image_path):
		return image
	var texture := load(image_path) as Texture2D
	if texture == null:
		return image

	var source_size := Vector2(texture.get_size())
	var fit_ratio := minf(maximum_size.x / source_size.x, maximum_size.y / source_size.y)
	var integer_scale := maxi(1, floori(fit_ratio))
	var display_size := source_size * float(integer_scale)
	image.texture = texture
	image.custom_minimum_size = display_size
	image.size = display_size
	return image


func _make_button(
	label_text: String,
	action: Callable,
	minimum_height: float = 52.0
) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(0, minimum_height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", FONT_BOLD)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", COLOR_TEXT)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", COLOR_ACCENT)
	button.add_theme_stylebox_override(
		"normal",
		_make_panel_style(Color(0.12, 0.17, 0.24, 1.0), Color(0.25, 0.34, 0.46, 1.0), 1)
	)
	var select_style := _make_panel_style(
		Color(0.12, 0.17, 0.24, 1.0),
		Color(0.80, 0.94, 0.87, 1.0),
		2
	)
	button.add_theme_stylebox_override("hover", select_style)
	button.add_theme_stylebox_override("focus", select_style)
	button.add_theme_stylebox_override(
		"pressed",
		_make_panel_style(Color(0.09, 0.16, 0.18, 1.0), COLOR_ACCENT, 2)
	)

	button.add_theme_stylebox_override(
		"disabled",
		_make_panel_style(Color(0.08, 0.10, 0.14, 1.0), Color(0.16, 0.19, 0.25, 1.0), 1)
	)
	# Screen-changing callbacks must not free the button during its pressed signal.
	button.pressed.connect(action, CONNECT_DEFERRED)
	return button

func _create_hp_bar(battler: Dictionary) -> ProgressBar:
	var hp_bar := ProgressBar.new()
	var max_hp := maxi(1, int(battler.get("max_hp", 1)))
	var current_hp := clampi(int(battler.get("current_hp", 0)), 0, max_hp)
	var ratio := float(current_hp) / float(max_hp)
	var fill_color := Color(0.30, 0.78, 0.40, 1.0)
	if ratio <= 0.25:
		fill_color = Color(0.88, 0.28, 0.25, 1.0)
	elif ratio <= 0.50:
		fill_color = Color(0.92, 0.74, 0.24, 1.0)

	hp_bar.min_value = 0
	hp_bar.max_value = max_hp
	hp_bar.value = current_hp
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(0, 18)
	hp_bar.add_theme_stylebox_override(
		"background",
		_make_flat_style(Color(0.16, 0.19, 0.17, 1.0), Color(0.16, 0.19, 0.17, 1.0), 0, 8)
	)
	hp_bar.add_theme_stylebox_override(
		"fill",
		_make_flat_style(fill_color, fill_color, 0, 8)
	)
	return hp_bar


func _create_type_badge(type_name: String, badge_size: Vector2 = Vector2(128, 64)) -> TextureRect:
	var normalized_type := type_name.to_upper().replace(" ", "")
	var type_path := "res://Assets/UI/Types/types%s.png" % normalized_type
	if not ResourceLoader.exists(type_path):
		type_path = "res://Assets/UI/Types/typesQMARKS.png"

	var badge := TextureRect.new()
	badge.texture = load(type_path) as Texture2D
	badge.custom_minimum_size = badge_size
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return badge


func _add_type_badges(
	parent: HBoxContainer,
	pokemon_types: Array,
	badge_size: Vector2 = Vector2(128, 64)
) -> void:
	parent.add_theme_constant_override("separation", 3)
	for type_value in pokemon_types:
		parent.add_child(_create_type_badge(str(type_value), badge_size))

func _get_type_color(type_name: String) -> Color:
	var colors := {
		"Normal": Color(0.67, 0.66, 0.58, 1.0),
		"Fire": Color(0.95, 0.39, 0.22, 1.0),
		"Water": Color(0.30, 0.55, 0.91, 1.0),
		"Electric": Color(0.95, 0.79, 0.22, 1.0),
		"Grass": Color(0.39, 0.72, 0.35, 1.0),
		"Ice": Color(0.43, 0.77, 0.82, 1.0),
		"Fighting": Color(0.77, 0.25, 0.25, 1.0),
		"Poison": Color(0.63, 0.35, 0.69, 1.0),
		"Ground": Color(0.80, 0.61, 0.29, 1.0),
		"Flying": Color(0.59, 0.64, 0.85, 1.0),
		"Psychic": Color(0.93, 0.39, 0.56, 1.0),
		"Bug": Color(0.60, 0.68, 0.20, 1.0),
		"Rock": Color(0.73, 0.62, 0.35, 1.0),
		"Ghost": Color(0.42, 0.36, 0.61, 1.0),
		"Dragon": Color(0.39, 0.31, 0.83, 1.0),
		"Dark": Color(0.40, 0.35, 0.32, 1.0),
		"Steel": Color(0.60, 0.64, 0.72, 1.0),
		"Fairy": Color(0.87, 0.57, 0.71, 1.0),
		"Stellar": Color(0.40, 0.63, 0.82, 1.0)
	}
	return colors.get(type_name, COLOR_ACCENT)


func _apply_interface_theme() -> void:
	var interface_theme := Theme.new()
	interface_theme.default_font = FONT_BODY
	interface_theme.default_font_size = 20
	theme = interface_theme


func _make_flat_style(
	background_color: Color,
	border_color: Color,
	border_width: int,
	corner_radius: int
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(corner_radius)
	style.set_content_margin_all(0.0)
	return style



func _make_panel_style(
	background_color: Color,
	border_color: Color,
	border_width: int
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(16.0)
	return style
