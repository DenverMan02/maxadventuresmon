extends SceneTree

const TownGenerator = preload("res://Scripts/World/TownGenerator.gd")
const STARTER_TILE_SET = preload("res://Assets/Tilesets/FreeStarterVillage/village_ground_16.tres")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_verified_tileset_metadata()
	_test_seeded_generation()
	_test_all_town_styles()
	_test_seasonal_generation()
	_test_additional_exits_and_sizes()
	_test_terrain_layer_rendering()
	_test_winter_terrain_rendering()
	print("All procedural town generator tests passed.")
	quit()


func _test_verified_tileset_metadata() -> void:
	assert(STARTER_TILE_SET.tile_size == Vector2i(16, 16))
	assert(STARTER_TILE_SET.has_source(TownGenerator.GROUND_ATLAS_SOURCE_ID))
	assert(STARTER_TILE_SET.has_source(TownGenerator.WATER_ATLAS_SOURCE_ID))
	assert(TownGenerator.TILESET_TERRAIN_SET == 0)
	assert(TownGenerator.GRASS_TERRAIN_ID == 0)
	assert(TownGenerator.DIRT_TERRAIN_ID == 1)
	assert(TownGenerator.STONE_PATH_TERRAIN_ID == 2)
	assert(TownGenerator.WATER_TERRAIN_ID == 5)
	assert(TownGenerator.SAND_TERRAIN_ID == 3)
	assert(TownGenerator.SNOW_TERRAIN_ID == 4)
	assert(TownGenerator.ICE_TERRAIN_ID == 6)
	assert(TownGenerator.WINTER_ATLAS_SOURCE_ID == 1)
	assert(STARTER_TILE_SET.has_source(TownGenerator.WINTER_ATLAS_SOURCE_ID))
	assert(
		TownGenerator.find_full_terrain_tile(
			STARTER_TILE_SET, TownGenerator.GROUND_ATLAS_SOURCE_ID,
			TownGenerator.SAND_TERRAIN_ID
		) != Vector2i(-1, -1)
	)

	# These are discovered from the imported TileData metadata, not guessed.
	assert(
		TownGenerator.find_full_terrain_tile(
			STARTER_TILE_SET, TownGenerator.GROUND_ATLAS_SOURCE_ID,
			TownGenerator.GRASS_TERRAIN_ID
		) == Vector2i(0, 0)
	)
	assert(
		TownGenerator.find_full_terrain_tile(
			STARTER_TILE_SET, TownGenerator.GROUND_ATLAS_SOURCE_ID,
			TownGenerator.DIRT_TERRAIN_ID
		) == Vector2i(4, 0)
	)
	assert(
		TownGenerator.find_full_terrain_tile(
			STARTER_TILE_SET, TownGenerator.GROUND_ATLAS_SOURCE_ID,
			TownGenerator.STONE_PATH_TERRAIN_ID
		) == Vector2i(8, 0)
	)
	assert(
		TownGenerator.find_full_terrain_tile(
			STARTER_TILE_SET, TownGenerator.WATER_ATLAS_SOURCE_ID,
			TownGenerator.WATER_TERRAIN_ID
		) == Vector2i(0, 0)
	)
	assert(
		TownGenerator.find_full_terrain_tile(
			STARTER_TILE_SET, TownGenerator.WINTER_ATLAS_SOURCE_ID,
			TownGenerator.SNOW_TERRAIN_ID
		) == Vector2i(0, 0)
	)
	assert(
		TownGenerator.find_full_terrain_tile(
			STARTER_TILE_SET, TownGenerator.WINTER_ATLAS_SOURCE_ID,
			TownGenerator.ICE_TERRAIN_ID
		) == Vector2i(7, 0)
	)
	assert(TownGenerator.is_full_terrain_tile(STARTER_TILE_SET, 0, Vector2i(2, 0), TownGenerator.GRASS_TERRAIN_ID))
	assert(TownGenerator.is_full_terrain_tile(STARTER_TILE_SET, 0, Vector2i(9, 0), TownGenerator.STONE_PATH_TERRAIN_ID))
	assert(TownGenerator.is_full_terrain_tile(STARTER_TILE_SET, 1, Vector2i(13, 0), TownGenerator.SNOW_TERRAIN_ID))


func _test_seeded_generation() -> void:
	var config := {
		"width": 64,
		"height": 44,
		"seed": 164208,
		"forest_border_width": 3,
		"exits": ["north", "south"],
		"loop_count": 1,
		"tall_grass_patch_count": 4,
		"trainer_spawn_count": 2
	}
	var first := TownGenerator.generate_layout(config)
	var second := TownGenerator.generate_layout(config)
	assert(first["validation"]["valid"], str(first["validation"]["errors"]))
	assert(second["validation"]["valid"], str(second["validation"]["errors"]))
	assert(first["seed"] == 164208)
	assert(first["town_style"]["id"] == second["town_style"]["id"])
	assert(first["cells"] == second["cells"])
	assert(first["exits"] == second["exits"])
	assert(first["house"] == second["house"])
	assert(first["town_style"] == second["town_style"])
	assert(first["town_buildings"] == second["town_buildings"])
	assert(first["crop_plots"] == second["crop_plots"])
	assert(first["animal_spawns"] == second["animal_spawns"])
	assert(first["animated_features"] == second["animated_features"])
	assert(first["crop_soil_cells"] == second["crop_soil_cells"])
	assert(first["winter_decorations"] == second["winter_decorations"])
	assert(first["butterfly_spawns"] == second["butterfly_spawns"])
	assert(first["winter_town"] == second["winter_town"])
	assert(first["town_layout"] == second["town_layout"])
	for crop_plot in first["crop_plots"]:
		assert(first["town_style"].get("crop_types", []).has(str(crop_plot["type"])))
		assert(crop_plot["plants"].size() == crop_plot["rect"].size.x * crop_plot["rect"].size.y)
		for plant in crop_plot["plants"]:
			assert(first["cells"][plant["position"].y][plant["position"].x] == TownGenerator.PROP)
	for animal in first["animal_spawns"]:
		assert(first["cells"][animal["position"].y][animal["position"].x] == TownGenerator.PROP)
	for feature in first["animated_features"]:
		if str(feature["type"]) == "falling_leaves":
			var tree_anchor_found := false
			for prop in first["props"]:
				if str(prop["type"]) == "town_tree_autumn" and prop["position"] == feature["position"]:
					tree_anchor_found = true
					break
			assert(tree_anchor_found)
			continue
		var feature_rect: Rect2i = feature["rect"]
		for y in range(feature_rect.position.y, feature_rect.end.y):
			for x in range(feature_rect.position.x, feature_rect.end.x):
				assert(first["cells"][y][x] == TownGenerator.PROP)
	assert(first["trainer_spawns"] == second["trainer_spawns"])
	assert(first["props"] == second["props"])
	assert(first["tall_grass_patches"] == second["tall_grass_patches"])
	assert(first["pond_cells"] == second["pond_cells"])
	_test_pond_is_irregular_and_connected(first["pond_cells"])

	assert(first["fence_runs"].is_empty())
	for prop in first["props"]:
		assert(not ["fence", "fence_gate"].has(str(prop["type"])))

	var cells: Array = first["cells"]
	assert(cells.size() == 44)
	assert(cells[0].size() == 64)
	var house_rect: Rect2i = first["house"]["rect"]
	assert(house_rect.size == first["town_style"]["main_building_size"])
	assert(first["house_door"] == first["house"]["door"])
	assert(cells[first["house_door"].y][first["house_door"].x] == TownGenerator.PATH)
	assert(first["tall_grass_patches"].size() >= 3)
	assert(not first["pond_cells"].is_empty())
	assert(not first["forest_tree_positions"].is_empty())

	var allowed_types := [
		TownGenerator.GRASS, TownGenerator.PATH, TownGenerator.WATER,
		TownGenerator.TALL_GRASS, TownGenerator.FOREST, TownGenerator.HOUSE,
		TownGenerator.PROP
	]
	for y in range(first["height"]):
		for x in range(first["width"]):
			assert(allowed_types.has(cells[y][x]))

	for prop in first["props"]:
		var position: Vector2i = prop["position"]
		assert(cells[position.y][position.x] == TownGenerator.PROP)
		assert(maxi(abs(position.x - first["house_door"].x), abs(position.y - first["house_door"].y)) > 2)
		for exit_spec in first["exits"]:
			assert(maxi(abs(position.x - exit_spec["position"].x), abs(position.y - exit_spec["position"].y)) > 2)

	for water_prop in first["water_props"]:
		assert(["duck", "lily_pad"].has(water_prop["type"]))
		assert(first["pond_cells"].has(water_prop["position"]))

	var changed_seed_config := config.duplicate(true)
	changed_seed_config["seed"] = 164209
	var changed_seed := TownGenerator.generate_layout(changed_seed_config)
	assert(changed_seed["validation"]["valid"], str(changed_seed["validation"]["errors"]))
	assert(first["cells"] != changed_seed["cells"])


func _test_all_town_styles() -> void:
	var seen_styles: Dictionary = {}
	var seen_ground_tiles: Dictionary = {}
	for style_value in TownGenerator.TOWN_STYLES:
		var style: Dictionary = style_value
		var style_id := str(style["id"])
		var layout := TownGenerator.generate_layout({
			"width": 64,
			"height": 44,
			"seed": 164208,
			"town_style": style_id,
			"tall_grass_patch_count": 4,
			"trainer_spawn_count": 2
		})
		assert(str(layout["town_style"]["id"]) == style_id)
		assert(layout["validation"]["valid"], "%s: %s" % [style_id, str(layout["validation"]["errors"])])
		assert(not str(style.get("main_building", "")).is_empty())
		assert(not str(style.get("tree_palette", "")).is_empty())
		assert(not style.get("background_props", []).is_empty())
		assert(int(layout.get("town_feature_prop_count", 0)) > 0)
		assert(int(layout["validation"]["metrics"].get("town_feature_prop_count", 0)) > 0)
		if style_id == "farmstead":
			assert(layout.get("crop_plots", []).size() >= 2)
			assert(layout.get("animal_spawns", []).size() >= 3)
			assert(layout.get("crop_count", 0) >= 24)
		if style_id == "orchard":
			var leaf_effect_attached := false
			for feature in layout["animated_features"]:
				if str(feature["type"]) == "falling_leaves":
					leaf_effect_attached = true
			assert(leaf_effect_attached)
		if style_id == "garden":
			assert(layout.get("crop_plots", []).size() >= 1)
		assert(int(layout["town_ground_terrain_id"]) == int(style["ground_terrain_id"]))
		assert(int(layout["town_ground_atlas_source_id"]) == int(style["ground_atlas_source_id"]))
		assert(layout["town_ground_fill_coords"] == style["ground_fill_coords"])
		assert(
			TownGenerator.is_full_terrain_tile(
				STARTER_TILE_SET,
				int(layout["town_ground_atlas_source_id"]),
				layout["town_ground_fill_coords"],
				int(layout["town_ground_terrain_id"])
			)
		)
		var ground_key := "%d:%d:%d:%d" % [
			int(layout["town_ground_atlas_source_id"]),
			int(layout["town_ground_terrain_id"]),
			layout["town_ground_fill_coords"].x,
			layout["town_ground_fill_coords"].y
		]
		seen_ground_tiles[ground_key] = true
		if style_id == "woodland":
			assert(int(layout["town_ground_terrain_id"]) == TownGenerator.SNOW_TERRAIN_ID)
		if style_id == "lakeside":
			assert(int(layout["town_ground_terrain_id"]) == TownGenerator.GRASS_TERRAIN_ID)
			assert(layout["town_ground_fill_coords"] == Vector2i(3, 0))
			assert(not layout["shoreline_cells"].is_empty())
		assert(layout.get("animated_features", []).size() >= 1)
		assert(layout["exits"].size() == style["exits"].size())
		assert(int(layout.get("town_road_width", 0)) == int(style["road_width"]))
		assert(int(layout.get("town_road_terrain_id", -1)) == int(style["road_terrain_id"]))
		assert(layout.get("town_buildings", []).size() >= 1)

		for crop_soil_cell in layout["crop_soil_cells"]:
			assert(layout["cells"][crop_soil_cell.y][crop_soil_cell.x] == TownGenerator.PROP)
		assert(layout["fence_runs"].is_empty())
		for prop in layout["props"]:
			assert(not ["fence", "fence_gate"].has(str(prop["type"])))
		if style_id == "lakeside":
			assert(int(style["road_terrain_id"]) == TownGenerator.DIRT_TERRAIN_ID)
			assert(int(style["road_width"]) == 1)
			assert(int(style["loop_count"]) == 0)
			assert(layout["exits"].size() == 2)
		if int(style["plaza_size"]) > 0:
			assert(not layout.get("town_plaza", {}).is_empty())
		seen_styles[style_id] = true
	assert(seen_styles.size() == TownGenerator.TOWN_STYLES.size())
	assert(seen_ground_tiles.size() == TownGenerator.TOWN_STYLES.size())


func _test_seasonal_generation() -> void:
	var winter := TownGenerator.generate_layout({
		"width": 64,
		"height": 44,
		"seed": 74123,
		"town_style": "woodland",
		"tall_grass_patch_count": 4,
		"trainer_spawn_count": 0
	})
	assert(winter["validation"]["valid"], str(winter["validation"]["errors"]))
	assert(winter["winter_town"])
	assert(winter["validation"]["metrics"]["chimney_smoke_enabled"])
	assert(winter["butterfly_spawns"].is_empty())
	assert(winter["ground_terrain_id"] == TownGenerator.SNOW_TERRAIN_ID)
	for decoration in winter["winter_decorations"]:
		if str(decoration["type"]) == "door_wreath":
			continue
		assert(winter["cells"][decoration["position"].y][decoration["position"].x] == TownGenerator.PROP)

	var found_holiday_town := false
	for seed_value in range(1, 25):
		var seasonal_winter := TownGenerator.generate_layout({
			"width": 64,
			"height": 44,
			"seed": seed_value,
			"town_style": "woodland",
			"tall_grass_patch_count": 4,
			"trainer_spawn_count": 0
		})
		assert(seasonal_winter["validation"]["valid"], str(seasonal_winter["validation"]["errors"]))
		if not seasonal_winter["winter_decorations"].is_empty():
			found_holiday_town = true
			break
	assert(found_holiday_town, "The seeded woodland sample did not produce a rare decorated holiday town.")

	var found_butterflies := false
	for seed_value in range(1, 25):
		var warm_town := TownGenerator.generate_layout({
			"width": 64,
			"height": 44,
			"seed": seed_value,
			"town_style": "orchard",
			"tall_grass_patch_count": 4,
			"trainer_spawn_count": 0
		})
		assert(warm_town["validation"]["valid"], str(warm_town["validation"]["errors"]))
		assert(not warm_town["winter_town"])
		assert(warm_town["winter_decorations"].is_empty())
		for butterfly in warm_town["butterfly_spawns"]:
			assert(["butterfly_blue", "butterfly_pink"].has(str(butterfly["type"])))
			assert(warm_town["cells"][butterfly["position"].y][butterfly["position"].x] == TownGenerator.GRASS)
		if not warm_town["butterfly_spawns"].is_empty():
			found_butterflies = true
			break
	assert(found_butterflies, "The seeded orchard sample did not produce rare butterflies.")


func _test_additional_exits_and_sizes() -> void:
	var alternate := TownGenerator.generate_layout({
		"width": 48,
		"height": 56,
		"seed": 90210,
		"forest_border_width": 2,
		"exits": ["north", "south", "east"],
		"loop_count": 0,
		"tall_grass_patch_count": 3,
		"trainer_spawn_count": 1
	})
	assert(alternate["validation"]["valid"], str(alternate["validation"]["errors"]))
	assert(alternate["width"] == 48)
	assert(alternate["height"] == 56)
	assert(alternate["exits"].size() == 3)
	assert(alternate["validation"]["metrics"]["exit_count"] == 3)


func _test_pond_is_irregular_and_connected(pond_cells: Array) -> void:
	assert(pond_cells.size() >= 12)
	var water_lookup: Dictionary = {}
	var row_widths: Dictionary = {}
	for value in pond_cells:
		var point: Vector2i = value
		water_lookup[point] = true
		row_widths[point.y] = int(row_widths.get(point.y, 0)) + 1

	var minimum_row_width := 1000
	var maximum_row_width := 0
	for width_value in row_widths.values():
		minimum_row_width = mini(minimum_row_width, int(width_value))
		maximum_row_width = maxi(maximum_row_width, int(width_value))
	assert(maximum_row_width - minimum_row_width >= 2, "Pond shoreline is too uniformly shaped.")

	var visited: Dictionary = {}
	var first_pond_cell: Vector2i = pond_cells[0]
	var queue: Array[Vector2i] = [first_pond_cell]
	visited[first_pond_cell] = true
	var directions: Array[Vector2i] = [
		Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT
	]
	var queue_index := 0
	while queue_index < queue.size():
		var current: Vector2i = queue[queue_index]
		queue_index += 1
		for direction in directions:
			var neighbor: Vector2i = current + direction
			if not water_lookup.has(neighbor) or visited.has(neighbor):
				continue
			visited[neighbor] = true
			queue.append(neighbor)
	assert(visited.size() == pond_cells.size(), "Pond water must be one connected body.")


func _test_terrain_layer_rendering() -> void:
	var layout := TownGenerator.generate_layout({
		"width": 64,
		"height": 44,
		"seed": 55831,
		"exits": ["north", "south"]
	})
	assert(layout["validation"]["valid"], str(layout["validation"]["errors"]))

	var ground_layer := TileMapLayer.new()
	var terrain_layer := TileMapLayer.new()
	root.add_child(ground_layer)
	root.add_child(terrain_layer)
	assert(TownGenerator.apply_terrain_layers(layout, ground_layer, terrain_layer))

	assert(ground_layer.get_used_rect() == Rect2i(0, 0, 64, 44))
	assert(ground_layer.get_used_cells().size() == 64 * 44)
	for ground_cell in ground_layer.get_used_cells():
		assert(ground_layer.get_cell_source_id(ground_cell) == int(layout["town_ground_atlas_source_id"]))
		var ground_data := ground_layer.get_cell_tile_data(ground_cell)
		assert(ground_data != null)
		if layout.get("shoreline_cells", []).has(ground_cell):
			assert(ground_data.get_terrain() == TownGenerator.SAND_TERRAIN_ID)
		else:
			assert(ground_data.get_terrain() == int(layout["town_ground_terrain_id"]))

	var path_cell: Vector2i = layout["path_cells"][0]
	var water_cell: Vector2i = layout["pond_cells"][0]
	var path_data := terrain_layer.get_cell_tile_data(path_cell)
	assert(path_data != null)
	assert(path_data.get_terrain_set() == TownGenerator.TILESET_TERRAIN_SET)
	assert(path_data.get_terrain() == int(layout["town_road_terrain_id"]))
	assert(terrain_layer.get_cell_source_id(path_cell) == TownGenerator.GROUND_ATLAS_SOURCE_ID)
	assert(terrain_layer.get_cell_source_id(water_cell) == TownGenerator.WATER_ATLAS_SOURCE_ID)

	for crop_soil_cell in layout["crop_soil_cells"]:
		var crop_soil_data := terrain_layer.get_cell_tile_data(crop_soil_cell)
		assert(crop_soil_data != null)
		assert(crop_soil_data.get_terrain() == TownGenerator.DIRT_TERRAIN_ID)

	ground_layer.queue_free()
	terrain_layer.queue_free()


func _test_winter_terrain_rendering() -> void:
	var woodland := TownGenerator.generate_layout({
		"width": 64,
		"height": 44,
		"seed": 74123,
		"town_style": "woodland",
		"tall_grass_patch_count": 4,
		"trainer_spawn_count": 0
	})
	assert(woodland["validation"]["valid"], str(woodland["validation"]["errors"]))
	assert(int(woodland["town_ground_terrain_id"]) == TownGenerator.SNOW_TERRAIN_ID)
	assert(int(woodland["town_ground_atlas_source_id"]) == TownGenerator.WINTER_ATLAS_SOURCE_ID)
	assert(woodland["town_ground_fill_coords"] == Vector2i(13, 0))

	var lakeside := TownGenerator.generate_layout({
		"width": 64,
		"height": 44,
		"seed": 74124,
		"town_style": "lakeside",
		"tall_grass_patch_count": 4,
		"trainer_spawn_count": 0
	})
	assert(lakeside["validation"]["valid"], str(lakeside["validation"]["errors"]))
	assert(int(lakeside["town_ground_terrain_id"]) == TownGenerator.GRASS_TERRAIN_ID)
	assert(lakeside["town_ground_fill_coords"] == Vector2i(3, 0))
	assert(not lakeside["shoreline_cells"].is_empty())

	var ground_layer := TileMapLayer.new()
	var terrain_layer := TileMapLayer.new()
	root.add_child(ground_layer)
	root.add_child(terrain_layer)
	assert(TownGenerator.apply_terrain_layers(woodland, ground_layer, terrain_layer))
	var woodland_ground: Vector2i = woodland["spawn"]
	assert(ground_layer.get_cell_source_id(woodland_ground) == TownGenerator.WINTER_ATLAS_SOURCE_ID)
	assert(ground_layer.get_cell_atlas_coords(woodland_ground) == Vector2i(13, 0))
	assert(ground_layer.get_cell_tile_data(woodland_ground).get_terrain() == TownGenerator.SNOW_TERRAIN_ID)

	assert(TownGenerator.apply_terrain_layers(lakeside, ground_layer, terrain_layer))
	var lakeside_ground: Vector2i = lakeside["spawn"]
	assert(ground_layer.get_cell_source_id(lakeside_ground) == TownGenerator.GROUND_ATLAS_SOURCE_ID)
	assert(ground_layer.get_cell_atlas_coords(lakeside_ground) == Vector2i(3, 0))
	assert(ground_layer.get_cell_tile_data(lakeside_ground).get_terrain() == TownGenerator.GRASS_TERRAIN_ID)
	for shoreline_cell in lakeside["shoreline_cells"]:
		var shoreline_data := ground_layer.get_cell_tile_data(shoreline_cell)
		assert(shoreline_data != null)
		assert(shoreline_data.get_terrain_set() == TownGenerator.TILESET_TERRAIN_SET)
		assert(shoreline_data.get_terrain() == TownGenerator.SAND_TERRAIN_ID)

	ground_layer.queue_free()
	terrain_layer.queue_free()
