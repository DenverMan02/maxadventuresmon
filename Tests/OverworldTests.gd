extends SceneTree

const OverworldScript = preload("res://Scripts/World/Overworld.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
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
	# Beach branch is continuous with the vertical road and opens onto sand.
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
