extends SceneTree

const RouteLayoutGenerator = preload("res://Scripts/World/RouteLayoutGenerator.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var config := {
		"width": 64,
		"height": 44,
		"seed": 164208,
		"branch_count": 2,
		"tall_grass_count": 3,
		"trainer_count": 2,
		"tree_density": 0.16
	}
	var first := RouteLayoutGenerator.generate(config)
	var second := RouteLayoutGenerator.generate(config)
	var changed_seed_config := config.duplicate()
	changed_seed_config["seed"] = 164209
	var changed_seed := RouteLayoutGenerator.generate(changed_seed_config)

	assert(first["validation"]["valid"])
	assert(first["validation"]["errors"].is_empty())
	assert(first["width"] == 64)
	assert(first["height"] == 44)
	assert(first["cells"].size() == 44)
	assert(first["cells"][0].size() == 64)
	assert(first["spawn"] == first["main_path"][0])
	assert(first["exit"] == first["main_path"][-1])
	assert(first["spawn"] in first["path_cells"])
	assert(first["exit"] in first["path_cells"])
	assert(first["validation"]["metrics"]["reachable_path_tiles"] > 0)
	assert(first["side_paths"].size() == 2)
	assert(first["tall_grass_patches"].size() >= 2)
	assert(first["landmarks"].size() <= 1)
	assert(not first["tree_positions"].is_empty())

	# Generation must be reproducible from a seed and respond to seed changes.
	assert(first["cells"] == second["cells"])
	assert(first["main_path"] == second["main_path"])
	assert(first["tree_positions"] == second["tree_positions"])
	assert(first["main_path"] != changed_seed["main_path"])

	# Every side trail starts on a tile reachable from the main route.
	for branch in first["side_paths"]:
		assert(not branch.is_empty())
		assert(branch[0] in first["path_cells"])

	# The generated terrain uses only the renderer's supported terrain vocabulary.
	var allowed_types := ["grass", "path", "water", "tall_grass"]
	for y in range(first["height"]):
		for x in range(first["width"]):
			assert(allowed_types.has(first["cells"][y][x]))

	var alternate_size := RouteLayoutGenerator.generate({
		"width": 48,
		"height": 56,
		"seed": 90210,
		"branch_count": 1,
		"tall_grass_count": 2,
		"trainer_count": 1
	})
	assert(alternate_size["validation"]["valid"])
	assert(alternate_size["width"] == 48)
	assert(alternate_size["height"] == 56)

	print("All procedural route layout generation tests passed.")
	quit()
