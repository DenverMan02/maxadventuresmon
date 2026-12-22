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
