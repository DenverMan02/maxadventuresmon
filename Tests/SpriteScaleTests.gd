extends SceneTree

const MainScreen = preload("res://Scripts/Main.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var main_screen = MainScreen.new()
	var image := Image.create(96, 64, false, Image.FORMAT_RGBA8)
	var texture := ImageTexture.create_from_image(image)

	# 1x1 Pokémon art pixels need 4x scaling; 2x2 battle-art pixels need 2x.
	assert(main_screen._get_pokemon_sprite_size(texture) == Vector2(384, 256))
	assert(main_screen._get_pokemon_sprite_size(texture, 6) == Vector2(576, 384))
	assert(main_screen._get_battle_art_size(texture) == Vector2(192, 128))
	assert(MainScreen.POKEMON_SPRITE_PIXEL_SCALE == 4)
	assert(MainScreen.BATTLE_ART_PIXEL_SCALE == 2)

	# Animated Pokémon System projects the source sprite into a black, flattened silhouette.
	assert(main_screen._get_pokemon_shadow_size(Vector2(100, 200), 0) == Vector2.ZERO)
	assert(main_screen._get_pokemon_shadow_size(Vector2(100, 200), 1) == Vector2(100, 50))
	assert(main_screen._get_pokemon_shadow_size(Vector2(100, 200), 2) == Vector2(110, 55))
	assert(main_screen._get_pokemon_shadow_size(Vector2(100, 200), 3) == Vector2(120, 60))
	assert(main_screen._get_pokemon_shadow_size(Vector2(100, 200), -1) == Vector2(90, 45))
	assert(main_screen._get_pokemon_shadow_size(Vector2(100, 200), -9) == Vector2(10, 5))
	assert(main_screen._get_pokemon_shadow_size(Vector2(100, 200), 9) == Vector2(180, 90))

	# Shadows use a bottom-origin ground anchor lifted by one quarter of their height.
	var positioned_shadow := TextureRect.new()
	main_screen._position_pokemon_shadow(
		positioned_shadow,
		Vector2(0.5, 0.78),
		Vector2(100, 200),
		{
			"shadow": 1,
			"offset_x": 12,
			"offset_y": 5,
			"shadow_offset_x": 6,
			"shadow_offset_y_player": -4,
			"shadow_offset_y_opponent": 8
		},
		true
	)
	assert(is_equal_approx(positioned_shadow.offset_left, -32.0))
	assert(is_equal_approx(positioned_shadow.offset_right, 68.0))
	assert(is_equal_approx(positioned_shadow.offset_top, -61.5))
	assert(is_equal_approx(positioned_shadow.offset_bottom, -11.5))
	positioned_shadow.free()

	var opponent_shadow := TextureRect.new()
	main_screen._position_pokemon_shadow(
		opponent_shadow,
		Vector2(0.5, 0.78),
		Vector2(100, 200),
		{
			"shadow": 1,
			"offset_x": 12,
			"offset_y": 5,
			"shadow_offset_x": 6,
			"shadow_offset_y_player": -4,
			"shadow_offset_y_opponent": 8
		},
		false
	)
	assert(is_equal_approx(opponent_shadow.offset_left, -32.0))
	assert(is_equal_approx(opponent_shadow.offset_right, 68.0))
	assert(is_equal_approx(opponent_shadow.offset_top, -49.5))
	assert(is_equal_approx(opponent_shadow.offset_bottom, 0.5))
	opponent_shadow.free()

	var silhouette_image := Image.create(2, 1, false, Image.FORMAT_RGBA8)
	silhouette_image.fill(Color(0.0, 0.0, 0.0, 0.0))
	silhouette_image.set_pixel(0, 0, Color(1.0, 0.2, 0.1, 1.0))
	silhouette_image.set_pixel(1, 0, Color(0.1, 0.8, 0.2, 0.5))
	var silhouette_source := ImageTexture.create_from_image(silhouette_image)
	var silhouette_texture := main_screen._get_pokemon_shadow_texture("SHADOW_TESTMON", silhouette_source)
	var shadow_image := silhouette_texture.get_image()
	assert(is_equal_approx(shadow_image.get_pixel(0, 0).r, 0.0))
	assert(is_equal_approx(shadow_image.get_pixel(0, 0).g, 0.0))
	assert(is_equal_approx(shadow_image.get_pixel(0, 0).b, 0.0))
	assert(is_equal_approx(shadow_image.get_pixel(0, 0).a, 1.0))
	assert(is_equal_approx(shadow_image.get_pixel(1, 0).a, 0.5))

	var preview_shadow := main_screen._create_pokemon_shadow(
		"SHADOW_TESTMON",
		silhouette_source,
		Vector2(100, 200),
		Vector2(0.5, 0.78),
		{"shadow": 2, "offset_x": 0, "offset_y": 0}
	)
	assert(preview_shadow != null)
	assert(preview_shadow.stretch_mode == TextureRect.STRETCH_SCALE)
	assert(is_equal_approx(preview_shadow.modulate.a, MainScreen.POKEMON_SHADOW_OPACITY))
	preview_shadow.free()
	assert(main_screen._create_pokemon_shadow(
		"SHADOW_TESTMON",
		silhouette_source,
		Vector2(100, 200),
		Vector2(0.5, 0.78),
		{"shadow": 0}
	) == null)

	var placed_sprite := TextureRect.new()
	main_screen._position_pokemon_sprite(
		placed_sprite,
		Vector2(0.5, 0.78),
		Vector2(384, 256),
		{"offset_x": 12, "offset_y": -6}
	)
	assert(placed_sprite.offset_left == -180.0)
	assert(placed_sprite.offset_right == 204.0)
	assert(placed_sprite.offset_top == -262.0)
	assert(placed_sprite.offset_bottom == -6.0)
	placed_sprite.free()

	main_screen.free()
	print("All Pokémon, battle-art, and silhouette-shadow tests passed.")
	quit()
