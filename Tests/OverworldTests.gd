extends SceneTree

const OverworldScript = preload("res://Scripts/World/Overworld.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	# Round 8 sprite, prop-placement, and sign readability regressions.
	assert(OverworldScript.PALETTE["grass"] == Color("#60C84C"))
	assert(OverworldScript.PALETTE["path"] == Color("#E5AB42"))
	assert(OverworldScript.PALETTE["sand"] == Color("#F6D98A"))
	assert(OverworldScript.PALETTE["water"] == Color("#27A9E0"))
	assert(OverworldScript.PALETTE["eye"] == Color("#102019"))
	assert(OverworldScript.ASCII_COLOR_KEYS["E"] == "eye")

	# The mirrored side sprite has a high-contrast 1x2 eye below its cap brim.
	assert(OverworldScript.PLAYER_SIDE_ART.size() == 12)
	assert(OverworldScript.PLAYER_SIDE_ART[0] == "....ee..")
	assert(OverworldScript.PLAYER_SIDE_ART[4] == ".ohhhhEh")
	assert(OverworldScript.PLAYER_SIDE_ART[5] == ".ohhhhEh")
	for row in OverworldScript.PLAYER_SIDE_ART:
		assert(row.length() == 8)

	# Square timber sign with two light horizontal text strokes.
	assert(OverworldScript.SIGN_ART.size() == 10)
	assert(OverworldScript.SIGN_ART[0] == "oooooooooooo")
	assert(OverworldScript.SIGN_ART[2] == "oBqPPPPPPqBo")
	assert(OverworldScript.SIGN_ART[4] == "oBqPPPPPPqBo")

	# Rocks and props are kept out of water, encounter grass, and the south canopy.
	assert(OverworldScript.BOULDER_POSITIONS == [Vector2i(14, 33), Vector2i(52, 33)])
	assert(OverworldScript.PEBBLE_POSITIONS.size() == 5)
	assert(not OverworldScript.PEBBLE_POSITIONS.has(Vector2i(55, 15)))
	assert(not OverworldScript.PEBBLE_POSITIONS.has(Vector2i(24, 16)))
	assert(not OverworldScript.PEBBLE_POSITIONS.has(Vector2i(33, 37)))
	assert(OverworldScript.BOULDER_SHADOW_ART == ["..xxxx.."])
	assert(OverworldScript.LEDGE_POSITIONS[0] == Vector2i(7, 19))
	assert(OverworldScript.BENCH_POSITIONS == [Vector2i(34, 33)])
	for tile in OverworldScript.FENCE_POSITIONS:
		assert(tile.y == 33)
	assert(OverworldScript.YARD_FENCE_POSITIONS == [Vector2i(20, 26), Vector2i(22, 26)])

	# Existing route art and interaction coverage remains intact.
	assert(OverworldScript.TREE_ART.size() == 20)
	assert(OverworldScript.TREE_ART_VARIANT_B.size() == 20)
	assert(OverworldScript.TREE_ART_VARIANT_C.size() == 20)
	assert(OverworldScript.TREE_SECONDARY_POSITIONS.size() >= 30)
	assert(OverworldScript.TALL_GRASS_VARIANTS.size() == 4)
	assert(OverworldScript.FLOWER_PATCH_POSITIONS.size() >= 8)
	assert(OverworldScript.should_dismiss_notice(Vector2(25, 0), Vector2.ZERO))
	assert(not OverworldScript.should_dismiss_notice(Vector2(10, 0), Vector2.ZERO))
	assert(OverworldScript.should_dismiss_notice(Vector2.ZERO, Vector2.ZERO, true))

	var overworld = OverworldScript.new()
	overworld._build_viewport()
	overworld._build_terrain()

	assert(overworld.get_tile_type(Vector2i(31, 31)) == "path")
	for y in range(0, 31):
		assert(overworld.get_tile_type(Vector2i(30, y)) == "path")
		assert(overworld.get_tile_type(Vector2i(31, y)) == "path")
		assert(overworld.get_tile_type(Vector2i(32, y)) == "path")
	assert(overworld.get_tile_type(Vector2i(29, 0)) == "grass")
	assert(overworld.get_tile_type(Vector2i(33, 0)) == "grass")
	assert(overworld.get_tile_type(Vector2i(25, 10)) == "tall_grass")
	assert(overworld.get_tile_type(Vector2i(47, 17)) == "water")
	assert(overworld.get_tile_type(Vector2i(44, 13)) == "sand")
	assert(overworld.get_tile_type(Vector2i(33, 20)) == "path")
	assert(overworld.get_tile_type(Vector2i(30, 20)) == "path")
	assert(overworld.get_tile_type(Vector2i(44, 20)) == "path")
	assert(overworld.get_tile_type(Vector2i(45, 20)) == "sand")
	assert(overworld.get_tile_type(Vector2i(45, 21)) == "sand")

	# Moved environmental props now sit on ordinary grass.
	for tile in OverworldScript.BOULDER_POSITIONS + OverworldScript.PEBBLE_POSITIONS:
		assert(overworld.get_tile_type(tile) == "grass")
	for tile in OverworldScript.LEDGE_POSITIONS:
		assert(overworld.get_tile_type(tile) == "grass")
	for tile in OverworldScript.BENCH_POSITIONS + OverworldScript.YARD_FENCE_POSITIONS:
		assert(overworld.get_tile_type(tile) == "grass")
	for tile in OverworldScript.FLOWER_PATCH_POSITIONS:
		assert(tile.y <= 33)

	assert(overworld.get_tile_type(Vector2i(-1, 10)) == "blocked")
	assert(overworld.get_tile_type(Vector2i(64, 10)) == "blocked")
	assert(overworld.is_ground_walkable(Vector2i(31, 31)))
	assert(overworld.is_ground_walkable(Vector2i(25, 10)))
	assert(overworld.is_ground_walkable(Vector2i(44, 13)))
	assert(overworld.is_ground_walkable(Vector2i(13, 24)))
	assert(not overworld.is_ground_walkable(Vector2i(47, 17)))
	assert(not overworld.is_ground_walkable(Vector2i(64, 10)))

	overworld.free()
	print("All overworld layout tests passed.")
	quit()
