extends SceneTree

const OverworldScript = preload("res://Scripts/World/Overworld.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	assert(OverworldScript.PALETTE["eye"] == Color("#102019"))
	assert(OverworldScript.PALETTE["hair"] == Color("#49332C"))
	assert(OverworldScript.PALETTE["jacket"] == Color("#2D89AD"))
	assert(OverworldScript.PLAYER_ANIMATION_ART.size() == 9)
	for animation_key in OverworldScript.PLAYER_ANIMATION_ART:
		var frame: Array = OverworldScript.PLAYER_ANIMATION_ART[animation_key]
		assert(frame.size() == 24)
		for row in frame:
			assert(row.length() == 16)
			var first_pixel := -1
			var last_pixel := -1
			for column in range(16):
				if row.substr(column, 1) != ".":
					if first_pixel < 0:
						first_pixel = column
					last_pixel = column
			if first_pixel >= 0:
				assert(row.substr(first_pixel, 1) == "o")
				assert(row.substr(last_pixel, 1) == "o")
	assert(OverworldScript.PLAYER_SIDE_IDLE[7].contains("E"))
	assert(OverworldScript.PLAYER_SIDE_IDLE[8].contains("E"))
	assert(OverworldScript.PLAYER_SIDE_IDLE[4].ends_with("o"))
	assert(OverworldScript.PLAYER_BACK_IDLE[13].contains("C"))
	assert(OverworldScript.PLAYER_BACK_IDLE[13].contains("D"))
	assert(OverworldScript.PLAYER_BACK_IDLE[14].contains("D"))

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

	var overworld = OverworldScript.new()
	var texture_a := overworld._make_ascii_texture(["..oo..", ".oIIo."], 2)
	var texture_b := overworld._make_ascii_texture(["..oo..", ".oIIo."], 2)
	assert(texture_a == texture_b)
	assert(overworld._world_texture_cache.size() == 1)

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
	print("All overworld sprite and layout tests passed.")
	quit()
