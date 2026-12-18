extends Control

const STARTER_FAMILIES := [
	{"title": "BULBASAUR LINE", "members": [1, 2, 3]},
	{"title": "CHARMANDER LINE", "members": [4, 5, 6]},
	{"title": "SQUIRTLE LINE", "members": [7, 8, 9]}
]


func _ready() -> void:
	_build_screen()


func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = Color(0.035, 0.047, 0.075, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 18)
	margin.add_child(page)

	var title := Label.new()
	title.text = "KANTO STARTERS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.93, 0.96, 1.0))
	page.add_child(title)

	var subtitle := Label.new()
	subtitle.text = (
		"FIRST DATA VIEWER  |  %d POKÉMON LOADED  |  GL COMPATIBILITY"
		% PokemonDatabase.get_loaded_count()
	)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color(0.58, 0.68, 0.82))
	page.add_child(subtitle)

	var family_row := HBoxContainer.new()
	family_row.add_theme_constant_override("separation", 20)
	family_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(family_row)

	for family in STARTER_FAMILIES:
		family_row.add_child(_build_family_card(family))


func _build_family_card(family: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.075, 0.095, 0.14, 1.0)
	panel_style.set_corner_radius_all(14)
	panel_style.set_content_margin_all(18.0)
	panel.add_theme_stylebox_override("panel", panel_style)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	var heading := Label.new()
	heading.text = str(family.get("title", "POKÉMON"))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 18)
	heading.add_theme_color_override("font_color", Color(0.72, 0.84, 1.0))
	column.add_child(heading)

	var members: Array = family.get("members", [])
	for index in range(members.size()):
		var pokemon: Dictionary = PokemonDatabase.get_pokemon(int(members[index]))

		if pokemon.is_empty():
			var missing_label := Label.new()
			missing_label.text = "Missing data: National Dex #%03d" % int(members[index])
			column.add_child(missing_label)
			continue

		column.add_child(_build_pokemon_row(pokemon))

		if index < members.size() - 1:
			var separator := HSeparator.new()
			column.add_child(separator)

	return panel


func _build_pokemon_row(pokemon: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var sprite := TextureRect.new()
	sprite.custom_minimum_size = Vector2(88, 88)
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	var sprite_path := (
		"res://Assets/Pokemon/Normal/%s.png" % str(pokemon.get("name", "")).to_upper()
	)
	if ResourceLoader.exists(sprite_path):
		var loaded_texture: Resource = load(sprite_path)
		if loaded_texture is Texture2D:
			sprite.texture = loaded_texture
	row.add_child(sprite)

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 4)
	row.add_child(details)

	var name_label := Label.new()
	name_label.text = "#%03d  %s" % [
		int(pokemon.get("nationaldex", 0)),
		str(pokemon.get("name", "Unknown"))
	]
	name_label.add_theme_font_size_override("font_size", 18)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0))
	details.add_child(name_label)

	var species_label := Label.new()
	species_label.text = str(pokemon.get("species", ""))
	species_label.add_theme_font_size_override("font_size", 12)
	species_label.add_theme_color_override("font_color", Color(0.63, 0.70, 0.82))
	details.add_child(species_label)

	var type_names := PackedStringArray()
	for type_name in pokemon.get("types", []):
		type_names.append(str(type_name))

	var types_label := Label.new()
	types_label.text = " / ".join(type_names)
	types_label.add_theme_font_size_override("font_size", 14)
	types_label.add_theme_color_override("font_color", Color(0.69, 0.85, 0.75))
	details.add_child(types_label)

	var stats: Dictionary = pokemon.get("base_stats", {})
	var stats_label := Label.new()
	stats_label.text = (
		"HP %d  ATK %d  DEF %d\nSPA %d  SPD %d  SPE %d"
		% [
			int(stats.get("hp", 0)),
			int(stats.get("attack", 0)),
			int(stats.get("defense", 0)),
			int(stats.get("special_attack", 0)),
			int(stats.get("special_defense", 0)),
			int(stats.get("speed", 0))
		]
	)
	stats_label.add_theme_font_size_override("font_size", 11)
	stats_label.add_theme_color_override("font_color", Color(0.76, 0.80, 0.88))
	details.add_child(stats_label)

	return row
