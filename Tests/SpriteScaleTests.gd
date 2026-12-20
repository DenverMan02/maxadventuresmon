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

	var alpha_shadow_texture := main_screen._get_pokemon_shadow_texture(
		"SHADOW_TESTMON",
		silhouette_source,
		true
	)
	var alpha_shadow_image := alpha_shadow_texture.get_image()
	assert(is_equal_approx(alpha_shadow_image.get_pixel(0, 0).r, 0.12))
	assert(is_equal_approx(alpha_shadow_image.get_pixel(0, 0).g, 0.006))
	assert(is_equal_approx(alpha_shadow_image.get_pixel(0, 0).b, 0.012))

	var eye_test_sprite := Image.create(7, 5, false, Image.FORMAT_RGBA8)
	eye_test_sprite.fill(Color(0.0, 0.0, 0.0, 0.0))
	eye_test_sprite.set_pixel(2, 2, Color.WHITE)
	eye_test_sprite.set_pixel(4, 2, Color.WHITE)
	var eye_test_mask := Image.create(7, 5, false, Image.FORMAT_RGBA8)
	eye_test_mask.fill(Color(0.0, 0.0, 0.0, 0.0))
	eye_test_mask.set_pixel(2, 2, Color.WHITE)
	eye_test_mask.set_pixel(4, 2, Color(0.0, 0.0, 0.0, 1.0))
	var eye_test_result := main_screen._build_alpha_eye_images(
		eye_test_sprite,
		eye_test_mask
	)
	var recolored_eye_image := eye_test_result.get("sprite_image") as Image
	var glow_eye_image := eye_test_result.get("glow_image") as Image
	assert(is_equal_approx(recolored_eye_image.get_pixel(2, 2).r, 1.0))
	assert(is_equal_approx(recolored_eye_image.get_pixel(2, 2).g, 0.28))
	assert(is_equal_approx(recolored_eye_image.get_pixel(4, 2).r, 0.52))
	assert(is_equal_approx(recolored_eye_image.get_pixel(4, 2).g, 0.005))
	assert(glow_eye_image != null)
	assert(is_equal_approx(glow_eye_image.get_pixel(1, 2).r, 1.0))
	assert(glow_eye_image.get_pixel(1, 2).a > 0.5)

	# Check the real Skwovet eye mask, not only the synthetic pixels above.
	var skwovet_texture := load("res://Assets/Pokemon/Normal/SKWOVET.png") as Texture2D
	var skwovet_mask_texture := load("res://Assets/Pokemon/Eyes/SKWOVET.png") as Texture2D
	assert(skwovet_texture != null)
	assert(skwovet_mask_texture != null)
	var skwovet_source_image := skwovet_texture.get_image()
	var skwovet_mask_image := skwovet_mask_texture.get_image()
	assert(skwovet_source_image.get_size() == skwovet_mask_image.get_size())
	var skwovet_eye_result := main_screen._build_alpha_eye_images(
		skwovet_source_image,
		skwovet_mask_image
	)
	var skwovet_recolored_image := skwovet_eye_result.get("sprite_image") as Image
	var skwovet_changed_eye_pixels := 0
	for y in range(skwovet_mask_image.get_height()):
		for x in range(skwovet_mask_image.get_width()):
			if (
				skwovet_mask_image.get_pixel(x, y).a > 0.01
				and skwovet_source_image.get_pixel(x, y).a > 0.01
			):
				var original_pixel := skwovet_source_image.get_pixel(x, y)
				var alpha_pixel := skwovet_recolored_image.get_pixel(x, y)
				assert(not alpha_pixel.is_equal_approx(original_pixel))
				skwovet_changed_eye_pixels += 1
	assert(skwovet_changed_eye_pixels == 8)

	var outline_texture := main_screen._get_alpha_outline_texture(
		"OUTLINE_TESTMON",
		silhouette_source
	)
	var outline_image := outline_texture.get_image()
	assert(outline_image.get_width() == 4)
	assert(outline_image.get_height() == 3)
	assert(is_equal_approx(outline_image.get_pixel(1, 1).a, 0.0))
	assert(is_equal_approx(outline_image.get_pixel(0, 0).a, 1.0))
	assert(is_equal_approx(outline_image.get_pixel(3, 1).a, 0.5))
	assert(is_equal_approx(outline_image.get_pixel(0, 0).r, 0.95))
	assert(is_equal_approx(outline_image.get_pixel(0, 0).g, 0.025))

	var positioned_outline := TextureRect.new()
	main_screen._position_alpha_outline(
		positioned_outline,
		Vector2(0.5, 0.78),
		Vector2(100, 200),
		{"offset_x": 12, "offset_y": -6},
		4
	)
	assert(is_equal_approx(positioned_outline.offset_left, -42.0))
	assert(is_equal_approx(positioned_outline.offset_right, 66.0))
	assert(is_equal_approx(positioned_outline.offset_top, -210.0))
	assert(is_equal_approx(positioned_outline.offset_bottom, -2.0))
	positioned_outline.free()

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
	var alpha_preview_shadow := main_screen._create_pokemon_shadow(
		"SHADOW_TESTMON",
		silhouette_source,
		Vector2(100, 200),
		Vector2(0.5, 0.78),
		{"shadow": 2, "offset_x": 0, "offset_y": 0},
		false,
		true
	)
	assert(alpha_preview_shadow != null)
	assert(alpha_preview_shadow.texture == alpha_shadow_texture)
	alpha_preview_shadow.free()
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
	print("All Pokémon sprite, Alpha eye, battle-art, and silhouette-shadow tests passed.")
	quit()
