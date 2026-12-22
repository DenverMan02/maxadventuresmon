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

	assert(OverworldScript.VILLAGE_GROUND_TILE_SET.tile_size == Vector2i(16, 16))
	assert(OverworldScript.VILLAGE_GROUND_TILE_SET.has_source(0))
	assert(OverworldScript.VILLAGE_GROUND_TILE_SET.has_source(1))
	assert(OverworldScript.VILLAGE_GROUND_TILE_SET.has_source(2))
	assert(OverworldScript.VILLAGE_GROUND_TILE_SET.get_source(0) is TileSetAtlasSource)
	assert(OverworldScript.VILLAGE_GROUND_TILE_SET.get_source(2) is TileSetAtlasSource)
	var ground_atlas := OverworldScript.VILLAGE_GROUND_TILE_SET.get_source(0) as TileSetAtlasSource
	assert(ground_atlas.get_tiles_count() > 0)
	assert(ground_atlas.get_tile_id(0) is Vector2i)
	assert(OverworldScript.VILLAGE_INTERIOR_TILE_SET.tile_size == Vector2i(16, 16))

	var overworld = OverworldScript.new()
	assert(OverworldScript.TILE_SIZE == 16)
	assert(OverworldScript.SOURCE_TILE_SIZE == 16)
	assert(OverworldScript.WORLD_PIXEL_SCALE == 1.0)
	assert(OverworldScript.CAMERA_ZOOM == 4.0)
	assert(OverworldScript.FINAL_ART_SCALE == 4.0)
	assert(OverworldScript.PLAYER_APPEARANCE_SCALE == 0.5)
	assert(OverworldScript.PlayerCharacter.WORLD_PIXEL_SCALE == 1.0)
	assert(OverworldScript.PlayerCharacter.MOVE_SPEED == 74.0)
	assert(OverworldScript.NOTICE_DISMISS_DISTANCE == 20.0)
	assert(OverworldScript.MAP_WIDTH == 64)
	assert(OverworldScript.MAP_HEIGHT == 44)
	assert(OverworldScript.MAP_PIXEL_SIZE == Vector2(1024, 704))
	assert(OverworldScript.TILE_SIZE * OverworldScript.MAP_WIDTH == 1024)
	assert(OverworldScript.TILE_SIZE * OverworldScript.MAP_HEIGHT == 704)

	overworld._build_viewport()
	overworld._build_terrain()

	var ground_layer: TileMapLayer = overworld._ground_layer
	var terrain_layer: TileMapLayer = overworld._terrain_layer
	assert(ground_layer != null)
	assert(terrain_layer != null)
	assert(ground_layer.name == "Ground")
	assert(terrain_layer.name == "Terrain")
	assert(overworld._tall_grass_layer.name == "TallGrass")
	assert(overworld._y_sort_objects.name == "YSortObjects")
	assert(overworld._y_sort_objects.y_sort_enabled)
	assert(ground_layer.tile_set.tile_size == Vector2i(16, 16))
	assert(terrain_layer.tile_set.tile_size == Vector2i(16, 16))
	assert(not ground_layer.tile_set.has_source(1))
	assert(not terrain_layer.tile_set.has_source(1))
	assert(ground_layer.tile_set.has_source(0))
	assert(ground_layer.tile_set.has_source(2))

	# Every map cell has an actual plain-grass base tile, including roads and pond.
	assert(ground_layer.get_used_rect() == Rect2i(0, 0, 64, 44))
	assert(ground_layer.get_used_cells().size() == 64 * 44)
	for y in range(OverworldScript.MAP_HEIGHT):
		for x in range(OverworldScript.MAP_WIDTH):
			var cell := Vector2i(x, y)
			assert(ground_layer.get_cell_source_id(cell) == 0)
			assert(ground_layer.get_cell_atlas_coords(cell) == overworld._grass_fill_coords)
			var terrain_type := overworld.get_tile_type(cell)
			assert(terrain_type != "sand")
			if ["path", "water"].has(terrain_type):
				assert(terrain_layer.get_cell_source_id(cell) != -1)

	# Dirt path and water overlays are seeded with valid center tiles before auto-connect.
	assert(overworld._grass_fill_coords != Vector2i(-1, -1))
	assert(overworld._path_fill_coords != Vector2i(-1, -1))
	assert(overworld._water_fill_coords != Vector2i(-1, -1))
	var dirt_atlas := terrain_layer.tile_set.get_source(0) as TileSetAtlasSource
	var dirt_tile_data := dirt_atlas.get_tile_data(overworld._path_fill_coords, 0)
	assert(dirt_tile_data != null)
	assert(dirt_tile_data.get_terrain() == OverworldScript.VILLAGE_DIRT_TERRAIN_ID)
	assert(overworld.get_tile_type(Vector2i(31, 31)) == "path")
	assert(terrain_layer.get_cell_source_id(Vector2i(31, 31)) == 0)
	assert(overworld.get_tile_type(Vector2i(25, 10)) == "tall_grass")
	assert(ground_layer.get_cell_source_id(Vector2i(25, 10)) == 0)
	assert(overworld._tall_grass_layer.get_child_count() > 0)
	assert(overworld.get_tile_type(Vector2i(47, 17)) == "water")
	assert(terrain_layer.get_cell_source_id(Vector2i(47, 17)) == 2)
	# Former sand cells remain grass directly next to water.
	assert(overworld.get_tile_type(Vector2i(48, 13)) == "grass")
	assert(overworld.get_tile_type(Vector2i(49, 13)) == "water")
	assert(terrain_layer.get_cell_source_id(Vector2i(48, 13)) == -1)
	# The moved grass loop has a clear gap before the cottage.
	assert(overworld.get_tile_type(Vector2i(9, 16)) == "tall_grass")
	assert(overworld.get_tile_type(Vector2i(14, 22)) == "grass")
	assert(overworld.get_tile_type(Vector2i(-1, 10)) == "blocked")
	assert(overworld.get_tile_type(Vector2i(64, 10)) == "blocked")

	# Flowers remain sparse; shoreline detail and cottage fencing are intentional.
	assert(OverworldScript.FLOWER_PATCH_POSITIONS.size() == 9)
	assert(OverworldScript.POND_REED_POSITIONS.size() == 4)
	assert(OverworldScript.POND_LILY_PAD_POSITIONS.size() == 3)
	assert(OverworldScript.POND_FLOWER_LILY_POSITIONS.size() == 1)
	assert(OverworldScript.YARD_FENCE_VERTICAL_POSITIONS.size() == 8)
	assert(OverworldScript.YARD_FENCE_HORIZONTAL_POSITIONS.size() == 3)
	assert(OverworldScript.YARD_FENCE_POST_POSITIONS.size() == 4)
	assert(overworld._make_looping_sprite_frames(
		OverworldScript.VILLAGE_CHICKEN_IDLE_SHEET, Vector2i(16, 16), 4, 4.0
	).get_frame_count("idle") == 4)
	assert(overworld._make_looping_sprite_frames(
		OverworldScript.VILLAGE_DUCK_SWIM_SHEET, Vector2i(18, 16), 4, 4.0
	).get_frame_count("idle") == 4)

	assert(OverworldScript.should_dismiss_notice(Vector2(100, 0), Vector2.ZERO))
	assert(not OverworldScript.should_dismiss_notice(Vector2(20, 0), Vector2.ZERO))
	assert(OverworldScript.should_dismiss_notice(Vector2.ZERO, Vector2.ZERO, true))

	overworld.free()
	print("All overworld full-ground, terrain-overlay, character, and layout tests passed.")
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
