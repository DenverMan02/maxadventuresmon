extends SceneTree

const OverworldScript = preload("res://Scripts/World/Overworld.gd")
const TrainerCosmeticLayer = preload("res://Scripts/World/TrainerCosmeticLayer.gd")
const TrainerAppearance = preload("res://Scripts/World/TrainerAppearance.gd")
const TrainerCosmeticCatalog = preload("res://Scripts/World/TrainerCosmeticCatalog.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _assert_character_matrix(rows: Array) -> void:
	assert(rows.size() == 24)
	for row in rows:
		assert(str(row).length() == 16)
		for column in range(str(row).length()):
			var glyph := str(row).substr(column, 1)
			assert(glyph == "." or OverworldScript.ASCII_COLOR_KEYS.has(glyph))


func _run_tests() -> void:
	_test_trainer_cosmetic_resources()
	_test_concept_default_loadout()
	# Nine direction/animation matrices remain 16x24 and use known palette glyphs.
	assert(OverworldScript.PLAYER_ANIMATION_ART.size() == 9)
	for animation_key in OverworldScript.PLAYER_ANIMATION_ART:
		_assert_character_matrix(OverworldScript.PLAYER_ANIMATION_ART[animation_key])

	# Character-only rendering strips the old baked outline glyph.
	var overworld = OverworldScript.new()
	var player_texture := overworld._make_player_texture(OverworldScript.PLAYER_FRONT_IDLE)
	assert(player_texture != null)
	assert(player_texture.get_width() == 16)
	assert(player_texture.get_height() == 24)
	var player_image := player_texture.get_image()
	assert(player_image.get_pixel(3, 0).a == 0.0)
	assert(player_image.get_pixel(6, 0).a > 0.99)
	assert(overworld._make_player_texture(OverworldScript.PLAYER_FRONT_IDLE) == player_texture)

	# Flower decorations contain no opaque grass-fill backing.
	assert(OverworldScript.FLOWER_PATCH_ART.size() == 8)
	for row in OverworldScript.FLOWER_PATCH_ART:
		assert(str(row).length() == 16)
		assert(not str(row).contains("g"))
	var flower_texture := overworld._make_ascii_texture(OverworldScript.FLOWER_PATCH_ART, 2)
	var flower_image := flower_texture.get_image()
	assert(flower_image.get_pixel(0, 0).a == 0.0)
	assert(flower_image.get_pixel(10, 4).a > 0.0)

	# Repeated texture requests reuse the existing content-keyed cache.
	var texture_a := overworld._make_ascii_texture(["..oo..", ".oIIo."], 2)
	var texture_b := overworld._make_ascii_texture(["..oo..", ".oIIo."], 2)
	assert(texture_a == texture_b)

	# Movement-related behaviour, map layout, and route scenery remain intact.
	assert(OverworldScript.PALETTE["grass"] == Color("#60C84C"))
	assert(OverworldScript.PALETTE["path"] == Color("#E5AB42"))
	assert(OverworldScript.PALETTE["sand"] == Color("#F6D98A"))
	assert(OverworldScript.PALETTE["water"] == Color("#27A9E0"))
	assert(OverworldScript.TREE_ART.size() == 20)
	assert(OverworldScript.TREE_ART_VARIANT_B.size() == 20)
	assert(OverworldScript.TREE_ART_VARIANT_C.size() == 20)
	assert(OverworldScript.TREE_SECONDARY_POSITIONS.size() >= 30)
	assert(OverworldScript.BENCH_POSITIONS.size() == 1)
	assert(OverworldScript.LEDGE_POSITIONS.size() == 2)
	assert(OverworldScript.FLOWER_PATCH_POSITIONS.size() >= 8)
	assert(OverworldScript.should_dismiss_notice(Vector2(25, 0), Vector2.ZERO))
	assert(not OverworldScript.should_dismiss_notice(Vector2(10, 0), Vector2.ZERO))
	assert(OverworldScript.should_dismiss_notice(Vector2.ZERO, Vector2.ZERO, true))

	overworld._build_viewport()
	overworld._build_terrain()
	assert(overworld.get_tile_type(Vector2i(31, 31)) == "path")
	for y in range(0, 31):
		assert(overworld.get_tile_type(Vector2i(30, y)) == "path")
		assert(overworld.get_tile_type(Vector2i(31, y)) == "path")
		assert(overworld.get_tile_type(Vector2i(32, y)) == "path")
	assert(overworld.get_tile_type(Vector2i(25, 10)) == "tall_grass")
	assert(overworld.get_tile_type(Vector2i(47, 17)) == "water")
	assert(overworld.get_tile_type(Vector2i(44, 13)) == "sand")
	assert(overworld.get_tile_type(Vector2i(45, 20)) == "sand")
	assert(overworld.get_tile_type(Vector2i(-1, 10)) == "blocked")
	assert(overworld.get_tile_type(Vector2i(64, 10)) == "blocked")

	overworld.free()
	print("All overworld character and layout tests passed.")
	quit()


func _test_trainer_cosmetic_resources() -> void:
	var base_image := Image.create(48, 64, false, Image.FORMAT_RGBA8)
	base_image.fill(Color(1.0, 1.0, 1.0, 1.0))
	var base_texture := ImageTexture.create_from_image(base_image)
	var hat_image := Image.create(48, 64, false, Image.FORMAT_RGBA8)
	hat_image.fill(Color(1.0, 0.0, 0.0, 1.0))
	var hat_texture := ImageTexture.create_from_image(hat_image)

	var base_layer := TrainerCosmeticLayer.new()
	base_layer.cosmetic_id = &"trainer_base"
	base_layer.slot = "base"
	base_layer.draw_order = 0
	base_layer.frame_textures = {
		"front_idle": base_texture,
		"front_step_left": base_texture,
		"front_step_right": base_texture,
		"back_idle": base_texture,
		"side_idle": base_texture
	}
	assert(base_layer.validate_frame_sizes())
	assert(base_layer.get_frame_texture("front", "step_left") == base_texture)
	assert(base_layer.get_frame_texture("back", "step_right") == base_texture)

	var hat_layer := TrainerCosmeticLayer.new()
	hat_layer.cosmetic_id = &"red_cap"
	hat_layer.slot = "hat"
	hat_layer.draw_order = 40
	hat_layer.frame_textures = {
		"front_idle": hat_texture,
		"back_idle": hat_texture,
		"side_idle": hat_texture
	}
	assert(hat_layer.validate_frame_sizes())

	var appearance := TrainerAppearance.new()
	appearance.appearance_id = &"starter_trainer"
	appearance.set_layer(hat_layer)
	appearance.set_layer(base_layer)
	assert(appearance.validate())
	assert(appearance.get_layer("hat") == hat_layer)
	assert(appearance.get_layer("base") == base_layer)
	var ordered := appearance.get_layers_in_draw_order()
	assert(ordered.size() == 2)
	assert(ordered[0] == base_layer)
	assert(ordered[1] == hat_layer)

	var alternate_hat := TrainerCosmeticLayer.new()
	alternate_hat.cosmetic_id = &"blue_beanie"
	alternate_hat.slot = "hat"
	alternate_hat.draw_order = 40
	alternate_hat.frame_textures = {"front_idle": hat_texture}
	appearance.set_layer(alternate_hat)
	assert(appearance.get_layer("hat") == alternate_hat)
	assert(appearance.layers.size() == 2)

	appearance.remove_layer("hat")
	assert(appearance.get_layer("hat") == null)
	assert(appearance.validate())

	var empty_base := TrainerCosmeticLayer.new()
	empty_base.cosmetic_id = &"empty_base"
	empty_base.slot = "base"
	assert(not empty_base.validate_frame_sizes())
	var incomplete_appearance := TrainerAppearance.new()
	incomplete_appearance.set_layer(empty_base)
	assert(not incomplete_appearance.validate())





func _test_concept_default_loadout() -> void:
	var overworld := OverworldScript.new()
	var texture_factory := Callable(overworld, "_make_pixel_texture")
	var appearance := TrainerCosmeticCatalog.create_default_appearance(texture_factory)
	assert(appearance != null)
	assert(appearance.validate())
	assert(appearance.layers.size() == 7)

	for slot_name in ["base", "backpack", "bottom", "shoes", "top", "hair", "hat"]:
		assert(appearance.get_layer(slot_name) != null)

	for layer in appearance.layers:
		assert(layer.validate_frame_sizes())
		for direction in ["front", "back", "side"]:
			for animation in ["idle", "step_left", "step_right"]:
				var frame := layer.get_frame_texture(direction, animation)
				assert(frame != null)
				assert(frame.get_width() == 48)
				assert(frame.get_height() == 64)

	# The new 48x64 art is transparent on its shared canvas and contains
	# substantially more authored pixel detail than the retired 16x24 matrices.
	var front_body := appearance.get_layer("base").get_frame_texture("front", "idle")
	assert(front_body.get_width() == 48 and front_body.get_height() == 64)
	var body_image := front_body.get_image()
	assert(body_image.get_pixel(0, 0).a == 0.0)
	var opaque_pixels := 0
	for y in range(64):
		for x in range(48):
			if body_image.get_pixel(x, y).a > 0.99:
				opaque_pixels += 1
	assert(opaque_pixels > 250)
	assert(appearance.get_layer("top").frame_textures.size() == 9)
	assert(appearance.get_layer("bottom").frame_textures.size() == 9)
	assert(appearance.get_layer("shoes").frame_textures.size() == 9)

	assert(appearance.get_layer("backpack").draw_order > appearance.get_layer("top").draw_order)
	assert(appearance.get_layer("hat").cosmetic_id == &"cap_red")
	var blue_beanie := TrainerCosmeticCatalog.create_layer(&"beanie_blue", texture_factory)
	assert(blue_beanie != null)
	appearance.set_layer(blue_beanie)
	assert(appearance.get_layer("hat").cosmetic_id == &"beanie_blue")
	assert(appearance.layers.size() == 7)

	var red_hoodie := TrainerCosmeticCatalog.create_layer(&"hoodie_red", texture_factory)
	assert(red_hoodie != null)
	assert(red_hoodie.slot == "top")
	appearance.set_layer(red_hoodie)
	assert(appearance.get_layer("top").cosmetic_id == &"hoodie_red")
	assert(appearance.layers.size() == 7)
	overworld.free()
