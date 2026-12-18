extends Control

const SAVE_PATH := "user://profile.cfg"
const STARTER_IDS: Array[String] = ["Bulbasaur", "Charmander", "Squirtle"]

const COLOR_BACKGROUND := Color(0.035, 0.047, 0.075, 1.0)
const COLOR_PANEL := Color(0.075, 0.095, 0.14, 1.0)
const COLOR_PANEL_HIGHLIGHT := Color(0.09, 0.14, 0.17, 1.0)
const COLOR_ACCENT := Color(0.38, 0.86, 0.68, 1.0)
const COLOR_TEXT := Color(0.93, 0.96, 1.0)
const COLOR_MUTED := Color(0.62, 0.70, 0.82)

const BattleEngineScript = preload("res://Scripts/Battle/BattleEngine.gd")
const STARTING_LEVEL := 7
const SAVE_VERSION := 2

var _selected_starter := ""
var _current_starter := ""
var _selection_return_page := ""
var _starter_cards: Dictionary = {}
var _starter_buttons: Dictionary = {}
var _selection_status: Label
var _player_level: int = STARTING_LEVEL
var _player_experience: int = 0
var _player_moves: Array[String] = []
var _battle_player: Dictionary = {}
var _battle_enemy: Dictionary = {}
var _battle_log_text := ""
var _battle_experience_awarded := 0
var _battle_active := false


func _ready() -> void:
	_current_starter = _load_saved_starter()
	if _current_starter.is_empty():
		_show_starter_selection()
	else:
		_load_player_progress()
		_show_main_menu()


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

	if save_version < SAVE_VERSION:
		var legacy_level := STARTING_LEVEL
		if config.has_section_key("player", "experience"):
			legacy_level = _legacy_level_from_experience(saved_experience)
		_player_level = legacy_level
		_player_experience = ExperienceManager.get_total_experience(growth_rate, _player_level)
	else:
		_player_experience = saved_experience
		_player_level = ExperienceManager.get_level_for_experience(growth_rate, _player_experience)

	_player_moves.clear()
	var saved_moves: Variant = config.get_value("player", "moves", [])
	if typeof(saved_moves) == TYPE_ARRAY:
		for move_value in saved_moves:
			var move_id := str(move_value)
			if not move_id.is_empty() and not MoveDatabase.get_move(move_id).is_empty():
				if not _player_moves.has(move_id):
					_player_moves.append(move_id)

	if _player_moves.is_empty():
		_player_moves = _get_moves_for_level(_current_starter, _player_level)

	_save_starter(_current_starter)


func _reset_player_progress(pokemon_id: String) -> void:
	_player_level = STARTING_LEVEL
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
		if not move_id.is_empty() and not MoveDatabase.get_move(move_id).is_empty():
			if not result.has(move_id):
				result.append(move_id)

	for learn_entry in pokemon.get("level_up_moves", []):
		if typeof(learn_entry) != TYPE_DICTIONARY:
			continue
		if int(learn_entry.get("level", 101)) > level:
			continue
		var move_id := str(learn_entry.get("move", ""))
		if not move_id.is_empty() and not MoveDatabase.get_move(move_id).is_empty():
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

	return str(pokemon.get("name", saved_id))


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
	return config.save(SAVE_PATH)


func _clear_screen() -> void:
	# The previous screen may contain the button whose signal opened the next screen.
	# queue_free() keeps that emitter alive until the current signal has finished.
	for child in get_children():
		child.queue_free()

	_starter_cards.clear()
	_starter_buttons.clear()
	_selection_status = null


func _begin_screen(title_text: String, subtitle_text: String) -> VBoxContainer:
	_clear_screen()

	var background := ColorRect.new()
	background.color = COLOR_BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_top", 34)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_bottom", 34)
	add_child(margin)

	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 20)
	margin.add_child(page)

	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", COLOR_TEXT)
	page.add_child(title)

	var subtitle := Label.new()
	subtitle.text = subtitle_text
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", COLOR_MUTED)
	page.add_child(subtitle)

	page.add_child(HSeparator.new())
	return page


func _show_starter_selection() -> void:
	var title_text := "CHOOSE YOUR STARTER"
	var subtitle_text := "Choose your first partner. You can change this later in Settings."
	if not _selection_return_page.is_empty():
		title_text = "CHANGE YOUR STARTER"
		subtitle_text = "Choose a new partner for your expeditions."

	var page := _begin_screen(title_text, subtitle_text)

	var cards_row := HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 22)
	cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(cards_row)

	for starter_id in STARTER_IDS:
		cards_row.add_child(_build_starter_card(starter_id))

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 16)
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(footer)

	_selection_status = Label.new()
	_selection_status.text = "Select a Pokémon to continue."
	_selection_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_selection_status.add_theme_color_override("font_color", COLOR_MUTED)
	footer.add_child(_selection_status)

	if not _selection_return_page.is_empty():
		footer.add_child(_make_button(
			"BACK",
			Callable(self, "_cancel_starter_selection"),
			54.0
		))

	var confirm_button := _make_button(
		"CONFIRM STARTER",
		Callable(self, "_confirm_starter"),
		58.0
	)
	confirm_button.custom_minimum_size.x = 230.0
	confirm_button.disabled = _selected_starter.is_empty()
	footer.add_child(confirm_button)

	_refresh_starter_cards()


func _build_starter_card(starter_id: String) -> Control:
	var pokemon: Dictionary = PokemonDatabase.get_pokemon(starter_id)
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override(
		"panel",
		_make_panel_style(COLOR_PANEL, Color(0.20, 0.27, 0.37, 1.0), 1)
	)
	_starter_cards[starter_id] = card

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 12)
	card.add_child(column)

	var sprite := _create_pokemon_sprite(starter_id, Vector2(190, 190))
	sprite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(sprite)

	var name_label := Label.new()
	name_label.text = "#%03d  %s" % [
		int(pokemon.get("nationaldex", 0)),
		str(pokemon.get("name", starter_id))
	]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 23)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	column.add_child(name_label)

	var species_label := Label.new()
	species_label.text = str(pokemon.get("species", ""))
	species_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	species_label.add_theme_font_size_override("font_size", 13)
	species_label.add_theme_color_override("font_color", COLOR_MUTED)
	column.add_child(species_label)

	var type_label := Label.new()
	type_label.text = _get_type_text(pokemon)
	type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	type_label.add_theme_font_size_override("font_size", 17)
	type_label.add_theme_color_override("font_color", COLOR_ACCENT)
	column.add_child(type_label)

	var stats: Dictionary = pokemon.get("base_stats", {})
	var stat_total := 0
	for stat_value in stats.values():
		stat_total += int(stat_value)

	var stats_label := Label.new()
	stats_label.text = "Base stat total: %d" % stat_total
	stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_label.add_theme_font_size_override("font_size", 13)
	stats_label.add_theme_color_override("font_color", COLOR_MUTED)
	column.add_child(stats_label)

	var select_button := _make_button(
		"SELECT",
		Callable(self, "_on_starter_selected").bind(starter_id),
		52.0
	)
	column.add_child(select_button)
	_starter_buttons[starter_id] = select_button

	return card


func _on_starter_selected(starter_id: String) -> void:
	_selected_starter = starter_id
	if _selection_status != null:
		_selection_status.text = "%s is ready to join your team." % starter_id

	var confirm_button := _find_confirm_button()
	if confirm_button != null:
		confirm_button.disabled = false
	_refresh_starter_cards()


func _find_confirm_button() -> Button:
	for child in get_children():
		if child is MarginContainer and child.get_child_count() > 0:
			var page := child.get_child(0) as VBoxContainer
			if page == null or page.get_child_count() == 0:
				continue

			var footer := page.get_child(page.get_child_count() - 1) as HBoxContainer
			if footer == null:
				continue

			for item in footer.get_children():
				if item is Button and item.text == "CONFIRM STARTER":
					return item
	return null


func _refresh_starter_cards() -> void:
	for starter_id in STARTER_IDS:
		var card: PanelContainer = _starter_cards.get(starter_id)
		var button: Button = _starter_buttons.get(starter_id)
		if card == null or button == null:
			continue

		var selected := starter_id == _selected_starter
		var panel_color := COLOR_PANEL
		var outline := Color(0.20, 0.27, 0.37, 1.0)
		if selected:
			panel_color = COLOR_PANEL_HIGHLIGHT
			outline = COLOR_ACCENT
			button.text = "SELECTED"
		else:
			button.text = "SELECT"

		card.add_theme_stylebox_override(
			"panel",
			_make_panel_style(panel_color, outline, 2 if selected else 1)
		)


func _confirm_starter() -> void:
	if _selected_starter.is_empty():
		return

	if _selected_starter != _current_starter:
		_reset_player_progress(_selected_starter)

	var save_error: int = _save_starter(_selected_starter)
	if save_error != OK:
		if _selection_status != null:
			_selection_status.text = "Couldn't save your choice (error %d)." % save_error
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

	var page := _begin_screen("POKÉMON EXPEDITIONS", "WELCOME BACK, TRAINER")
	var starter_data: Dictionary = PokemonDatabase.get_pokemon(_current_starter)
	_add_starter_summary(page, starter_data)

	var menu_grid := GridContainer.new()
	menu_grid.columns = 2
	menu_grid.add_theme_constant_override("h_separation", 18)
	menu_grid.add_theme_constant_override("v_separation", 18)
	menu_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(menu_grid)

	menu_grid.add_child(_create_menu_tile(
		"TRAINING BATTLE",
		"Fight a one-on-one practice match, use moves, and earn experience.",
		Callable(self, "_show_training_battle")
	))
	menu_grid.add_child(_create_menu_tile(
		"EXPEDITIONS",
		"Explore routes, encounter wild Pokémon, and challenge bosses.",
		Callable(self, "_show_expedition_screen")
	))
	menu_grid.add_child(_create_menu_tile(
		"POKÉMON",
		"View your team and check your current partner.",
		Callable(self, "_show_party_screen")
	))
	menu_grid.add_child(_create_menu_tile(
		"BAG",
		"Your items, Poké Balls, held items, and Z-Crystals.",
		Callable(self, "_show_bag_screen")
	))
	menu_grid.add_child(_create_menu_tile(
		"SETTINGS",
		"Manage your starter and game preferences.",
		Callable(self, "_show_settings_screen")
	))

	var footer := Label.new()
	footer.text = "GL COMPATIBILITY  •  STARTER: %s" % _current_starter.to_upper()
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", COLOR_MUTED)
	page.add_child(footer)


func _add_starter_summary(page: VBoxContainer, pokemon: Dictionary) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(COLOR_PANEL, Color(0.20, 0.27, 0.37, 1.0), 1)
	)
	page.add_child(panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(row)

	row.add_child(_create_pokemon_sprite(_current_starter, Vector2(124, 124)))

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 6)
	row.add_child(details)

	var heading := Label.new()
	heading.text = "YOUR STARTER"
	heading.add_theme_font_size_override("font_size", 13)
	heading.add_theme_color_override("font_color", COLOR_ACCENT)
	details.add_child(heading)

	var name_label := Label.new()
	name_label.text = str(pokemon.get("name", _current_starter))
	name_label.add_theme_font_size_override("font_size", 28)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	details.add_child(name_label)

	var detail_label := Label.new()
	var next_level_xp := ExperienceManager.get_total_experience(
		_get_growth_rate(_current_starter),
		_player_level + 1
	) if _player_level < 100 else _player_experience
	var xp_remaining := maxi(0, next_level_xp - _player_experience)
	detail_label.text = "Lv. %d  •  %d EXP to next level\n%s  •  %s" % [
		_player_level,
		xp_remaining,
		str(pokemon.get("species", "")),
		_get_type_text(pokemon)
	]
	detail_label.add_theme_font_size_override("font_size", 15)
	detail_label.add_theme_color_override("font_color", COLOR_MUTED)
	details.add_child(detail_label)


func _create_menu_tile(
	title_text: String,
	description_text: String,
	action: Callable
) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(COLOR_PANEL, Color(0.20, 0.27, 0.37, 1.0), 1)
	)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)

	var heading := Label.new()
	heading.text = title_text
	heading.add_theme_font_size_override("font_size", 21)
	heading.add_theme_color_override("font_color", COLOR_TEXT)
	column.add_child(heading)

	var description := Label.new()
	description.text = description_text
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description.add_theme_font_size_override("font_size", 14)
	description.add_theme_color_override("font_color", COLOR_MUTED)
	column.add_child(description)

	column.add_child(_make_button("OPEN", action, 48.0))
	return panel


func _get_move_names(move_ids: Array[String]) -> String:
	var names: PackedStringArray = []
	for move_id in move_ids:
		var move: Dictionary = MoveDatabase.get_move(move_id)
		if not move.is_empty():
			names.append(str(move.get("name", move_id)))
	return ", ".join(names)


func _show_training_battle() -> void:
	_battle_experience_awarded = 0
	var opponent_by_starter := {
		"Bulbasaur": "Squirtle",
		"Charmander": "Bulbasaur",
		"Squirtle": "Charmander"
	}
	var opponent_id := str(opponent_by_starter.get(_current_starter, "Bulbasaur"))
	_battle_player = BattleEngineScript.create_battler(
		_current_starter,
		_player_level,
		_player_moves
	)
	var opponent_moves := _get_moves_for_level(opponent_id, _player_level)
	_battle_enemy = BattleEngineScript.create_battler(
		opponent_id,
		_player_level,
		opponent_moves
	)
	_battle_log_text = "A training battle began!\nChoose a move."
	_battle_active = true
	_render_training_battle()


func _render_training_battle() -> void:
	var subtitle := "LEVEL %d TRAINING MATCH" % _player_level
	if not _battle_active:
		subtitle = "BATTLE COMPLETE"
	var page := _begin_screen("TRAINING BATTLE", subtitle)

	var combatants := HBoxContainer.new()
	combatants.add_theme_constant_override("separation", 28)
	combatants.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(combatants)
	_add_battle_combatant(combatants, _battle_player, true)
	_add_battle_combatant(combatants, _battle_enemy, false)

	var log_panel := PanelContainer.new()
	log_panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(COLOR_PANEL, Color(0.20, 0.27, 0.37, 1.0), 1)
	)
	page.add_child(log_panel)

	var log_label := Label.new()
	log_label.text = _battle_log_text
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.custom_minimum_size = Vector2(0, 68)
	log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	log_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	log_label.add_theme_color_override("font_color", COLOR_TEXT)
	log_panel.add_child(log_label)

	if _battle_active:
		var move_grid := GridContainer.new()
		move_grid.columns = 3
		move_grid.add_theme_constant_override("h_separation", 12)
		move_grid.add_theme_constant_override("v_separation", 12)
		page.add_child(move_grid)

		for move_slot in _battle_player.get("moves", []):
			var move_id := str(move_slot.get("id", ""))
			var move: Dictionary = MoveDatabase.get_move(move_id)
			if move.is_empty():
				continue
			var move_button := _make_button(
				"%s\nPP %d / %d" % [
					str(move.get("name", move_id)),
					int(move_slot.get("pp", 0)),
					int(move.get("pp", 0))
				],
				Callable(self, "_on_battle_move_selected").bind(move_id),
				68.0
			)
			move_button.disabled = int(move_slot.get("pp", 0)) <= 0
			move_grid.add_child(move_button)
	else:
		var won := int(_battle_enemy.get("current_hp", 0)) <= 0
		var result_label := Label.new()
		result_label.text = "You won the training battle!" if won else "Your Pokémon fainted. Try again!"
		result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		result_label.add_theme_color_override("font_color", COLOR_ACCENT if won else COLOR_MUTED)
		page.add_child(result_label)

		if won:
			var reward_label := Label.new()
			reward_label.text = "Gained %d EXP. Current level: %d" % [_battle_experience_awarded, _player_level]
			reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			reward_label.add_theme_color_override("font_color", COLOR_MUTED)
			page.add_child(reward_label)

		page.add_child(_make_button("BATTLE AGAIN", Callable(self, "_show_training_battle"), 52.0))

	_add_back_button(page)


func _add_battle_combatant(parent: HBoxContainer, battler: Dictionary, is_player: bool) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override(
		"panel",
		_make_panel_style(COLOR_PANEL, COLOR_ACCENT if is_player else Color(0.55, 0.32, 0.36, 1.0), 2)
	)
	parent.add_child(panel)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)

	var sprite := _create_pokemon_sprite(str(battler.get("id", "")), Vector2(260, 240))
	sprite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(sprite)

	var name_label := Label.new()
	name_label.text = "%s   Lv. %d" % [
		str(battler.get("name", "Pokémon")),
		int(battler.get("level", 1))
	]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 22)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	column.add_child(name_label)

	var hp_label := Label.new()
	hp_label.text = "HP %d / %d" % [
		int(battler.get("current_hp", 0)),
		int(battler.get("max_hp", 1))
	]
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.add_theme_color_override("font_color", COLOR_MUTED)
	column.add_child(hp_label)

	var hp_bar := ProgressBar.new()
	hp_bar.min_value = 0
	hp_bar.max_value = maxf(1.0, float(battler.get("max_hp", 1)))
	hp_bar.value = int(battler.get("current_hp", 0))
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(0, 24)
	column.add_child(hp_bar)

	var type_label := Label.new()
	type_label.text = _get_type_text({"types": battler.get("types", [])})
	type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	type_label.add_theme_color_override("font_color", COLOR_ACCENT)
	column.add_child(type_label)


func _on_battle_move_selected(move_id: String) -> void:
	if not _battle_active:
		return

	var enemy_move_id := _choose_battle_move(_battle_enemy)
	var player_move := MoveDatabase.get_move(move_id)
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
	if int(_battle_enemy.get("current_hp", 0)) <= 0:
		_battle_active = false
		_award_battle_experience()
	elif int(_battle_player.get("current_hp", 0)) <= 0:
		_battle_active = false
		_battle_log_text += "\nYou lost the training battle. No experience was earned."

	_render_training_battle()


func _choose_battle_move(battler: Dictionary) -> String:
	var available: Array[String] = []
	for move_slot in battler.get("moves", []):
		if int(move_slot.get("pp", 0)) > 0:
			available.append(str(move_slot.get("id", "")))
	if available.is_empty():
		for move_slot in battler.get("moves", []):
			available.append(str(move_slot.get("id", "")))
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
		_player_level,
		true
	)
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


func _show_expedition_screen() -> void:
	var page := _begin_screen("EXPEDITIONS", "YOUR NEXT ADVENTURE AWAITS")
	_add_information_panel(
		page,
		"Expeditions are coming soon",
		"This is where you'll choose an expedition, encounter wild Pokémon, and take on its boss. The expedition flow hasn't been implemented yet."
	)
	_add_back_button(page)


func _show_party_screen() -> void:
	var page := _begin_screen("YOUR POKÉMON", "CURRENT PARTY")
	var pokemon: Dictionary = PokemonDatabase.get_pokemon(_current_starter)
	_add_starter_summary(page, pokemon)

	var base_stats: Dictionary = pokemon.get("base_stats", {})
	var stats: Dictionary = BattleEngineScript.calculate_stats(base_stats, _player_level)
	var next_level_experience := ExperienceManager.get_total_experience(
		_get_growth_rate(_current_starter),
		_player_level + 1
	) if _player_level < 100 else _player_experience
	var experience_remaining := maxi(0, next_level_experience - _player_experience)
	var stat_text := (
		("Level %d   •   %d EXP to next level\n"
		+ "HP %d     ATK %d     DEF %d\nSP. ATK %d     SP. DEF %d     SPEED %d\n\nMoves: %s")
		% [
			_player_level,
			experience_remaining,
			int(stats.get("hp", 0)),
			int(stats.get("attack", 0)),
			int(stats.get("defense", 0)),
			int(stats.get("special_attack", 0)),
			int(stats.get("special_defense", 0)),
			int(stats.get("speed", 0)),
			_get_move_names(_player_moves)
		]
	)

	var abilities: Dictionary = pokemon.get("abilities", {})
	var normal_abilities: PackedStringArray = []
	for ability in abilities.get("normal", []):
		normal_abilities.append(str(ability))

	_add_information_panel(
		page,
		"Party: 1 / 6",
		"%s\n\n%s\nAbility: %s"
		% [
			str(pokemon.get("name", _current_starter)),
			stat_text,
			", ".join(normal_abilities)
		]
	)
	_add_back_button(page)


func _show_bag_screen() -> void:
	var page := _begin_screen("BAG", "YOUR ITEMS")
	_add_information_panel(
		page,
		"Your bag is empty",
		"Items, Poké Balls, held items, and Z-Crystals will appear here once inventory gameplay is implemented."
	)
	_add_back_button(page)


func _show_settings_screen() -> void:
	var page := _begin_screen("SETTINGS", "GAME PREFERENCES")
	_add_information_panel(
		page,
		"Your current starter: %s" % _current_starter,
		"Your starter, level, experience, and known moves are saved locally on this device."
	)

	var change_button := _make_button(
		"CHANGE STARTER",
		Callable(self, "_change_starter"),
		56.0
	)
	change_button.custom_minimum_size.x = 260.0
	page.add_child(change_button)

	var delete_button := _make_button(
		"DELETE LOCAL SAVE",
		Callable(self, "_show_delete_save_confirmation"),
		56.0
	)
	delete_button.custom_minimum_size.x = 260.0
	page.add_child(delete_button)
	_add_back_button(page)


func _show_delete_save_confirmation(error_message: String = "") -> void:
	var page := _begin_screen("DELETE LOCAL SAVE?", "THIS ACTION CANNOT BE UNDONE")
	_add_information_panel(
		page,
		"Start over?",
		"This permanently erases your local profile, including your starter, level, experience, and known moves."
	)

	if not error_message.is_empty():
		var error_label := Label.new()
		error_label.text = error_message
		error_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		error_label.add_theme_color_override("font_color", COLOR_MUTED)
		page.add_child(error_label)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 16)
	page.add_child(actions)

	var cancel_button := _make_button(
		"CANCEL",
		Callable(self, "_show_settings_screen"),
		56.0
	)
	cancel_button.custom_minimum_size.x = 180.0
	actions.add_child(cancel_button)

	var confirm_button := _make_button(
		"DELETE SAVE",
		Callable(self, "_confirm_delete_save"),
		56.0
	)
	confirm_button.custom_minimum_size.x = 180.0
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
	heading.add_theme_font_size_override("font_size", 24)
	heading.add_theme_color_override("font_color", COLOR_TEXT)
	column.add_child(heading)

	var body := Label.new()
	body.text = body_text
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 16)
	body.add_theme_color_override("font_color", COLOR_MUTED)
	column.add_child(body)


func _add_back_button(page: VBoxContainer) -> void:
	var back_button := _make_button(
		"BACK TO MAIN MENU",
		Callable(self, "_show_main_menu"),
		54.0
	)
	back_button.custom_minimum_size.x = 240.0
	page.add_child(back_button)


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


func _get_type_text(pokemon: Dictionary) -> String:
	var type_names: PackedStringArray = []
	for type_name in pokemon.get("types", []):
		type_names.append(str(type_name))
	return " / ".join(type_names)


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
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", COLOR_TEXT)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", COLOR_ACCENT)
	button.add_theme_stylebox_override(
		"normal",
		_make_panel_style(Color(0.12, 0.17, 0.24, 1.0), Color(0.25, 0.34, 0.46, 1.0), 1)
	)
	button.add_theme_stylebox_override(
		"hover",
		_make_panel_style(Color(0.16, 0.24, 0.30, 1.0), COLOR_ACCENT, 1)
	)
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


func _make_panel_style(
	background_color: Color,
	border_color: Color,
	border_width: int
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(18.0)
	return style
