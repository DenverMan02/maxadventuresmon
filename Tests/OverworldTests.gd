extends SceneTree

const OverworldScript = preload("res://Scripts/World/Overworld.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	# Round 7 palette, sprite, grass, prop, and notice regressions.
	assert(OverworldScript.PALETTE["grass"] == Color("#60C84C"))
	assert(OverworldScript.PALETTE["path"] == Color("#E5AB42"))
	assert(OverworldScript.PALETTE["sand"] == Color("#F6D98A"))
	assert(OverworldScript.PALETTE["water"] == Color("#27A9E0"))
	assert(OverworldScript.TREE_ART.size() == 20)
	assert(OverworldScript.TREE_ART_VARIANT_B.size() == 20)
	assert(OverworldScript.TREE_ART_VARIANT_C.size() == 20)
	assert(OverworldScript.TREE_SECONDARY_POSITIONS.size() >= 30)
	assert(OverworldScript.FENCE_POSITIONS.size() >= 6)
	assert(OverworldScript.PEBBLE_POSITIONS.size() >= 4)
	assert(OverworldScript.LEDGE_POSITIONS.size() == 2)
	assert(OverworldScript.FLOWER_PATCH_POSITIONS.size() >= 8)
	assert(OverworldScript.BENCH_POSITIONS.size() >= 1)
	assert(OverworldScript.BENCH_ART.size() == 8)
	assert(OverworldScript.BOULDER_SHADOW_ART.size() == 1)
	assert(OverworldScript.SIGN_ART.size() == 10)
	assert(OverworldScript.SIGN_ART[2] == "oBqqqqqqqqBo")

	# Tall-grass blades rise into the top quarter of each 16x16 tile.
	assert(OverworldScript.TALL_GRASS_VARIANTS.size() == 4)
	for variant in OverworldScript.TALL_GRASS_VARIANTS:
		assert(variant.size() == 16)
		var first_blade_row := 16
		for row_index in range(variant.size()):
			assert(variant[row_index].length() == 16)
			if variant[row_index].contains("t") or variant[row_index].contains("T"):
				first_blade_row = row_index
				break
		assert(first_blade_row <= 3)
	assert(OverworldScript.TALL_GRASS_PATCH_A.size() >= 10)
	assert(OverworldScript.TALL_GRASS_PATCH_A[0] != OverworldScript.TALL_GRASS_PATCH_A[-1])

	# The side sprite faces right before horizontal mirroring and has a 1x2 eye.
	assert(OverworldScript.PLAYER_SIDE_ART.size() == 12)
	assert(OverworldScript.PLAYER_SIDE_ART[0] == "....ee..")
	assert(OverworldScript.PLAYER_SIDE_ART[1] == "...eeee.")
	assert(OverworldScript.PLAYER_SIDE_ART[2] == "..eeeeee")
	assert(OverworldScript.PLAYER_SIDE_ART[3] == ".ohhhhho")
	assert(OverworldScript.PLAYER_SIDE_ART[4] == ".ohhhhoh")
	assert(OverworldScript.PLAYER_SIDE_ART[5] == ".ohhhhoh")
	assert(OverworldScript.PLAYER_SIDE_ART[6] == "..jjj...")
	assert(OverworldScript.PLAYER_SIDE_ART[8] == "...jj...")
	for row in OverworldScript.PLAYER_SIDE_ART:
		assert(row.length() == 8)

	# Preserve the cap, hairline, and backpack from the back view.
	assert(OverworldScript.PLAYER_BACK_ART[0] == "..eeee..")
	assert(OverworldScript.PLAYER_BACK_ART[4] == "..oooo..")
	assert(OverworldScript.PLAYER_BACK_ART[6] == ".jJjjJj.")
	assert(OverworldScript.PLAYER_BACK_ART[7] == ".jJJJJj.")

	assert(OverworldScript.should_dismiss_notice(Vector2(25, 0), Vector2.ZERO))
	assert(not OverworldScript.should_dismiss_notice(Vector2(10, 0), Vector2.ZERO))
	assert(OverworldScript.should_dismiss_notice(Vector2.ZERO, Vector2.ZERO, true))

	var overworld = OverworldScript.new()
	overworld._build_viewport()
	overworld._build_terrain()

	assert(overworld.get_tile_type(Vector2i(31, 31)) == "path")
	# North trail passes through the three-tile forest opening to the map edge.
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
	assert(overworld.get_tile_type(Vector2i(-1, 10)) == "blocked")
	assert(overworld.get_tile_type(Vector2i(64, 10)) == "blocked")

	# The two-tile doorway lead touches the house at its north end and the main road.
	for y in range(24, 31):
		assert(overworld.get_tile_type(Vector2i(13, y)) == "path")
		assert(overworld.get_tile_type(Vector2i(14, y)) == "path")

	assert(overworld.is_ground_walkable(Vector2i(31, 31)))
	assert(overworld.is_ground_walkable(Vector2i(25, 10)))
	assert(overworld.is_ground_walkable(Vector2i(44, 13)))
	assert(overworld.is_ground_walkable(Vector2i(13, 24)))
	assert(not overworld.is_ground_walkable(Vector2i(47, 17)))
	assert(not overworld.is_ground_walkable(Vector2i(64, 10)))

	overworld.free()
	print("All overworld layout tests passed.")
	quit()
