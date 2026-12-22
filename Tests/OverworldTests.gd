extends SceneTree

const OverworldScript = preload("res://Scripts/World/Overworld.gd")
const TrainerCosmeticLayer = preload("res://Scripts/World/TrainerCosmeticLayer.gd")
const TrainerAppearance = preload("res://Scripts/World/TrainerAppearance.gd")
const TrainerCosmeticCatalog = preload("res://Scripts/World/TrainerCosmeticCatalog.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_trainer_cosmetic_resources()
	_test_pixellab_base_import()
	var overworld = OverworldScript.new()

	# Flower decorations contain no opaque grass-fill backing.
	assert(OverworldScript.FLOWER_PATCH_ART.size() == 8)
	for row in OverworldScript.FLOWER_PATCH_ART:
		assert(str(row).length() == 16)
		assert(not str(row).contains("g"))
	var flower_texture := overworld._make_ascii_texture(OverworldScript.FLOWER_PATCH_ART, 2)
	var flower_image := flower_texture.get_image()
	assert(flower_texture.get_width() == 32)
	assert(flower_texture.get_height() == 16)
	assert(flower_image.get_pixel(0, 0).a == 0.0)
	assert(flower_image.get_pixel(8, 4).a > 0.0)

	# Repeated texture requests reuse the existing content-keyed cache.
	var texture_a := overworld._make_ascii_texture(["..oo..", ".oIIo."], 2)
	var texture_b := overworld._make_ascii_texture(["..oo..", ".oIIo."], 2)
	assert(texture_a == texture_b)
	assert(texture_a.get_width() == 12)
	assert(texture_a.get_height() == 4)
	var grass_tile := overworld._make_ascii_texture(OverworldScript.GRASS_VARIANTS[0])
	assert(grass_tile.get_width() == 16 and grass_tile.get_height() == 16)
	assert(OverworldScript.TILE_SIZE == 24)
	assert(OverworldScript.VIEWPORT_SIZE == Vector2i(1920, 1080))
	# Original 16px grid with clean 4x display pixels and matching camera framing.
	assert(OverworldScript.SOURCE_TILE_SIZE == 16)
	assert(OverworldScript.TILE_SIZE == 16)
	assert(OverworldScript.WORLD_PIXEL_SCALE == 1.0)
	assert(OverworldScript.CAMERA_ZOOM == 4.0)
	assert(OverworldScript.FINAL_ART_SCALE == 4.0)
	assert(OverworldScript.PLAYER_APPEARANCE_SCALE == 0.5)
	assert(OverworldScript.PlayerCharacter.WORLD_PIXEL_SCALE == float(OverworldScript.WORLD_PIXEL_SCALE))
	assert(OverworldScript.PlayerCharacter.MOVE_SPEED == 74.0)
	assert(OverworldScript.NOTICE_DISMISS_DISTANCE == 20.0)
	assert(OverworldScript.MAP_WIDTH == 64)
	assert(OverworldScript.MAP_HEIGHT == 44)
	assert(OverworldScript.MAP_PIXEL_SIZE == Vector2(1024, 704))
	assert(OverworldScript.TILE_SIZE * OverworldScript.MAP_WIDTH == 1024)
	assert(OverworldScript.TILE_SIZE * OverworldScript.MAP_HEIGHT == 704)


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
	assert(OverworldScript.should_dismiss_notice(Vector2(100, 0), Vector2.ZERO))
	assert(not OverworldScript.should_dismiss_notice(Vector2(20, 0), Vector2.ZERO))
	assert(OverworldScript.should_dismiss_notice(Vector2.ZERO, Vector2.ZERO, true))

	overworld._build_viewport()
	overworld._build_terrain()

	# The terrain atlas stays on the native 16px source grid and is transformed
	# to 24px world tiles by one exact scale factor.
	var terrain_sprite: Sprite2D = null
	for child in overworld._world_root.get_children():
		if child is Sprite2D and (child as Sprite2D).z_index == -20:
			terrain_sprite = child as Sprite2D
			break
	assert(terrain_sprite != null)
	assert(terrain_sprite.texture.get_width() == OverworldScript.MAP_WIDTH * 16)
	assert(terrain_sprite.texture.get_height() == OverworldScript.MAP_HEIGHT * 16)
	assert(terrain_sprite.scale == Vector2.ONE * OverworldScript.WORLD_PIXEL_SCALE)

	var edge_image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	edge_image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var edge_color := Color(1.0, 0.0, 0.0, 1.0)
	overworld._paint_tile_edge(edge_image, 1, 0, Vector2i.UP, edge_color, 1)
	assert(edge_image.get_pixel(16, 0) == edge_color)
	assert(edge_image.get_pixel(31, 0) == edge_color)
	assert(edge_image.get_pixel(15, 0).a == 0.0)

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
	var base_image := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	base_image.fill(Color(1.0, 1.0, 1.0, 1.0))
	var base_texture := ImageTexture.create_from_image(base_image)
	var hat_image := Image.create(96, 96, false, Image.FORMAT_RGBA8)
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





func _test_pixellab_base_import() -> void:
	var overworld := OverworldScript.new()
	var texture_factory := Callable(overworld, "_make_pixel_texture")
	var appearance := TrainerCosmeticCatalog.create_default_appearance(texture_factory)
	assert(appearance != null)
	assert(appearance.validate())
	assert(appearance.layers.size() == 1)

	var base := appearance.get_layer("base")
	assert(base != null)
	assert(base.cosmetic_id == &"base_body")
	assert(base.canvas_size == Vector2i(96, 96))
	assert(base.frame_textures.size() == 28)

	for direction in ["north", "south", "east", "west"]:
		var idle := base.get_frame_texture(direction, "idle")
		assert(idle != null)
		assert(idle.get_width() == 96)
		assert(idle.get_height() == 96)
		for frame_index in range(6):
			var frame := base.get_frame_texture(direction, "walk_%d" % frame_index)
			assert(frame != null)
			assert(frame.get_width() == 96)
			assert(frame.get_height() == 96)

	var south_idle := base.get_frame_texture("south", "idle")
	var visible_rect := south_idle.get_image().get_used_rect()
	assert(visible_rect.size.x > 0)
	assert(visible_rect.size.y > 0)
	assert(TrainerCosmeticCatalog.create_layer(&"not_a_real_cosmetic", texture_factory) == null)
	overworld.free()
