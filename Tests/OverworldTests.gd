extends SceneTree

const OverworldScript = preload("res://Scripts/World/Overworld.gd")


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
	# Three simple idle directions form the common base for all walk frames.
	assert(OverworldScript.PLAYER_IDLE_ART.size() == 3)
	assert(OverworldScript.PALETTE["trainer_outline"] == Color("#37343A"))
	assert(OverworldScript.PALETTE["trainer_cap"] == Color("#D64A40"))
	assert(OverworldScript.PALETTE["trainer_bag"] == Color("#A65F38"))
	for direction in OverworldScript.PLAYER_IDLE_ART:
		var idle_rows: Array = OverworldScript.PLAYER_IDLE_ART[direction]
		_assert_character_matrix(idle_rows)
		var step_left: Array = OverworldScript._make_player_step_art(idle_rows, str(direction), 1)
		var step_right: Array = OverworldScript._make_player_step_art(idle_rows, str(direction), 2)
		_assert_character_matrix(step_left)
		_assert_character_matrix(step_right)
		assert(step_left != idle_rows)
		assert(step_right != idle_rows)
		assert(step_left != step_right)

	# A side-facing eye is a single dark pixel repeated vertically (1x2).
	assert(OverworldScript.PLAYER_SIDE_IDLE[8].substr(10, 1) == "E")
	assert(OverworldScript.PLAYER_SIDE_IDLE[9].substr(10, 1) == "E")
	# Backpack is a compact block on the back-facing jacket.
	assert(OverworldScript.PLAYER_BACK_IDLE[9].contains("Y"))
	assert(OverworldScript.PLAYER_BACK_IDLE[11].contains("Z"))

	# The border is generated as a separate one-pixel rim, not embedded in the rows.
	var overworld = OverworldScript.new()
	var texture := overworld._make_outlined_character_texture(OverworldScript.PLAYER_FRONT_IDLE)
	assert(texture != null)
	assert(texture.get_width() == 18)
	assert(texture.get_height() == 26)
	var outlined_image := texture.get_image()
	assert(outlined_image.get_pixel(7, 0) == OverworldScript.PALETTE["trainer_outline"])
	assert(outlined_image.get_pixel(8, 1) == OverworldScript.PALETTE["trainer_cap"])

	var cached_texture := overworld._make_outlined_character_texture(OverworldScript.PLAYER_FRONT_IDLE)
	assert(cached_texture == texture)

	# Existing movement interpolation and world-texture caching remain in place.
	var base_texture_a := overworld._make_ascii_texture(["..oo..", ".oIIo."], 2)
	var base_texture_b := overworld._make_ascii_texture(["..oo..", ".oIIo."], 2)
	assert(base_texture_a == base_texture_b)
	assert(overworld._world_texture_cache.size() >= 2)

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
