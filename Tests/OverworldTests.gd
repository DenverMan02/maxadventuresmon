extends SceneTree

const OverworldScript = preload("res://Scripts/World/Overworld.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var overworld = OverworldScript.new()
	overworld._build_terrain()

	assert(overworld.get_tile_type(Vector2i(31, 31)) == "path")
	assert(overworld.get_tile_type(Vector2i(25, 10)) == "tall_grass")
	assert(overworld.get_tile_type(Vector2i(47, 17)) == "water")
	assert(overworld.get_tile_type(Vector2i(42, 17)) == "sand")
	assert(overworld.get_tile_type(Vector2i(-1, 10)) == "blocked")
	assert(overworld.get_tile_type(Vector2i(64, 10)) == "blocked")

	assert(overworld.is_ground_walkable(Vector2i(31, 31)))
	assert(overworld.is_ground_walkable(Vector2i(25, 10)))
	assert(not overworld.is_ground_walkable(Vector2i(47, 17)))
	assert(not overworld.is_ground_walkable(Vector2i(64, 10)))

	overworld.free()
	print("All overworld layout tests passed.")
	quit()
