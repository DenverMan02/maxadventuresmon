extends Control

const SAVE_PATH := "user://profile.cfg"
const STARTER_IDS: Array[String] = ["Bulbasaur", "Charmander", "Squirtle"]

const COLOR_BACKGROUND := Color(0.035, 0.047, 0.075, 1.0)
const COLOR_PANEL := Color(0.075, 0.095, 0.14, 1.0)
const COLOR_PANEL_HIGHLIGHT := Color(0.09, 0.14, 0.17, 1.0)
const COLOR_ACCENT := Color(0.38, 0.86, 0.68, 1.0)
const COLOR_TEXT := Color(0.93, 0.96, 1.0)
const COLOR_MUTED := Color(0.62, 0.70, 0.82)

var _selected_starter := ""
var _current_starter := ""
var _selection_return_page := ""
var _starter_cards: Dictionary = {}
var _starter_buttons: Dictionary = {}
var _selection_status: Label


func _ready() -> void:
	_current_starter = _load_saved_starter()
	if _current_starter.is_empty():
		_show_starter_selection()
	else:
		_show_main_menu()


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

	config.set_value("player", "starter", starter_id)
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
	detail_label.text = "%s  •  %s" % [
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

	var stats: Dictionary = pokemon.get("base_stats", {})
	var stat_text := (
		"HP %d     ATK %d     DEF %d\nSP. ATK %d     SP. DEF %d     SPEED %d"
		% [
			int(stats.get("hp", 0)),
			int(stats.get("attack", 0)),
			int(stats.get("defense", 0)),
			int(stats.get("special_attack", 0)),
			int(stats.get("special_defense", 0)),
			int(stats.get("speed", 0))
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
		"Your starter choice is saved locally on this device."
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
		"This deletes your local profile and returns you to starter selection. "
		+ "Your current save only contains your starter choice."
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
