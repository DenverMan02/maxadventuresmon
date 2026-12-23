@tool
extends Node2D
class_name TownGenerator

signal layout_generated(layout: Dictionary)

# Logical cell types. FOREST, HOUSE, and PROP are rendered over the selected
# map-wide ground underlay; PATH, WATER, and TALL_GRASS are terrain overlays.
const GRASS := "GRASS"
const PATH := "PATH"
const WATER := "WATER"
const TALL_GRASS := "TALL_GRASS"
const FOREST := "FOREST"
const HOUSE := "HOUSE"
const PROP := "PROP"

# Verified against Assets/Tilesets/FreeStarterVillage/village_ground_16.tres.
const TILESET_TERRAIN_SET := 0
const GRASS_TERRAIN_ID := 0
const DIRT_TERRAIN_ID := 1
const STONE_PATH_TERRAIN_ID := 2
const SAND_TERRAIN_ID := 3
const SNOW_TERRAIN_ID := 4
const WATER_TERRAIN_ID := 5
const ICE_TERRAIN_ID := 6
const GROUND_ATLAS_SOURCE_ID := 0
const WINTER_ATLAS_SOURCE_ID := 1
const WATER_ATLAS_SOURCE_ID := 2
const STARTER_VILLAGE_TILE_SET = preload(
	"res://Assets/Tilesets/FreeStarterVillage/village_ground_16.tres"
)

const CARDINAL_DIRECTIONS: Array[Vector2i] = [
	Vector2i.UP,
	Vector2i.RIGHT,
	Vector2i.DOWN,
	Vector2i.LEFT
]
const NEIGHBOR_OFFSETS: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
	Vector2i(-1, 0), Vector2i(1, 0),
	Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)
]
const VALID_CELL_TYPES := [
	GRASS, PATH, WATER, TALL_GRASS, FOREST, HOUSE, PROP
]


# Each seed selects a town identity, not just a different arrangement of the same props.
# Profiles deliberately change the main silhouette, tree palette, water scale, and local activity.
const TOWN_STYLES := [
	{
		"id": "orchard",
		"display_name": "Orchard Town",
		"main_building": "house_small_red",
		"tree_palette": "orchard",
		"layout_pattern": "orchard_lane",
		"feature_cluster_radius": 8,
		"ground_terrain_id": GRASS_TERRAIN_ID,
		"ground_atlas_source_id": GROUND_ATLAS_SOURCE_ID,
		"ground_fill_coords": Vector2i(0, 0),
		"ground_name": "Meadow grass",
		"road_terrain_id": DIRT_TERRAIN_ID,
		"exits": ["north", "south", "west"],
		"road_width": 1,
		"loop_count": 0,
		"plaza_size": 0,
		"main_building_anchor": Vector2(0.22, 0.65),
		"main_building_size": Vector2i(6, 5),
		"secondary_buildings": ["house_small_green", "shop_bakery", "house_large_red"],
		"crop_types": [],
		"crop_plot_count": 0,
		"background_props": [
			{"type": "bush", "count": 2},
			{"type": "flower_cluster", "count": 3}
		],
		"animal_types": ["chicken", "cat"],
		"ambient_features": ["campfire", "falling_leaves"],
		"pond_scale": 1.0,
		"feature_props": [
			{"type": "town_tree_apple", "count": 3},
			{"type": "bush_berries", "count": 2},
			{"type": "beehive", "count": 1},
			{"type": "barrel_apples", "count": 2},
			{"type": "flowers_red", "count": 2},
			{"type": "mailbox", "count": 2},
			{"type": "birdhouse", "count": 1},
			{"type": "planter_box", "count": 2},
			{"type": "bush_flowers_pink", "count": 2},
			{"type": "town_tree_autumn", "count": 1}
		]
	},
	{
		"id": "farmstead",
		"display_name": "Farmstead",
		"main_building": "barn",
		"tree_palette": "farm",
		"layout_pattern": "farm_lane",
		"feature_cluster_radius": 8,
		"ground_terrain_id": DIRT_TERRAIN_ID,
		"ground_atlas_source_id": GROUND_ATLAS_SOURCE_ID,
		"ground_fill_coords": Vector2i(4, 0),
		"ground_name": "Farm soil",
		"road_terrain_id": STONE_PATH_TERRAIN_ID,
		"exits": ["west", "east"],
		"road_width": 3,
		"loop_count": 0,
		"plaza_size": 0,
		"main_building_anchor": Vector2(0.72, 0.57),
		"main_building_size": Vector2i(7, 6),
		"secondary_buildings": ["house_small_red", "house_small_green", "house_large_red"],
		"crop_types": ["wheat", "corn", "pumpkin", "tomato"],
		"crop_plot_count": 3,
		"background_props": [
			{"type": "bush", "count": 3},
			{"type": "rock", "count": 2},
			{"type": "signpost", "count": 1}
		],
		"animal_types": ["cow", "cow", "sheep", "pig", "chicken"],
		"ambient_features": ["windmill", "campfire", "laundry_line"],
		"pond_scale": 0.78,
		"feature_props": [
			{"type": "town_tree_oak", "count": 2},
			{"type": "hay_bale", "count": 4},
			{"type": "scarecrow", "count": 1},
			{"type": "wheelbarrow", "count": 1},
			{"type": "sack_grain", "count": 2},
			{"type": "water_trough", "count": 1},
			{"type": "milk_churn", "count": 2},
			{"type": "woodpile", "count": 1},
			{"type": "crate_small", "count": 2},
			{"type": "washtub", "count": 1}
		]
	},
	{
		"id": "market",
		"display_name": "Market Town",
		"main_building": "shop_bakery",
		"tree_palette": "market",
		"layout_pattern": "market_square",
		"feature_cluster_radius": 7,
		"ground_terrain_id": STONE_PATH_TERRAIN_ID,
		"ground_atlas_source_id": GROUND_ATLAS_SOURCE_ID,
		"ground_fill_coords": Vector2i(9, 0),
		"ground_name": "Cobblestone",
		"road_terrain_id": DIRT_TERRAIN_ID,
		"exits": ["north", "east", "south", "west"],
		"road_width": 5,
		"loop_count": 2,
		"plaza_size": 7,
		"main_building_anchor": Vector2(0.48, 0.66),
		"main_building_size": Vector2i(6, 5),
		"secondary_buildings": ["shop_potions", "house_small_green", "house_small_red", "house_large_blue"],
		"crop_types": [],
		"crop_plot_count": 0,
		"background_props": [
			{"type": "bench", "count": 2},
			{"type": "signpost", "count": 2},
			{"type": "flower_cluster", "count": 1}
		],
		"animal_types": ["cat", "dog"],
		"ambient_features": ["fountain", "forge", "lamp_post", "flag_banner"],
		"pond_scale": 0.86,
		"feature_props": [
			{"type": "market_stall_bread", "count": 1},
			{"type": "market_stall_fruit", "count": 1},
			{"type": "market_stall_green", "count": 1},
			{"type": "cart", "count": 1},
			{"type": "crate", "count": 2},
			{"type": "barrel", "count": 2},
			{"type": "flower_pot_red", "count": 2},
			{"type": "notice_board", "count": 1},
			{"type": "picnic_basket", "count": 2},
			{"type": "pot_clay", "count": 2},
			{"type": "crate_small", "count": 2},
			{"type": "mailbox", "count": 1}
		]
	},
	{
		"id": "lakeside",
		"display_name": "Lakeside Town",
		"main_building": "house_small_blue",
		"tree_palette": "lakeside",
		"layout_pattern": "shoreline",
		"feature_cluster_radius": 7,
		"ground_terrain_id": GRASS_TERRAIN_ID,
		"ground_atlas_source_id": GROUND_ATLAS_SOURCE_ID,
		"ground_fill_coords": Vector2i(3, 0),
		"ground_name": "Lakeside meadow",
		"road_terrain_id": DIRT_TERRAIN_ID,
		"exits": ["north", "west"],
		"road_width": 1,
		"loop_count": 0,
		"plaza_size": 0,
		"main_building_anchor": Vector2(0.22, 0.52),
		"main_building_size": Vector2i(6, 5),
		"secondary_buildings": ["house_large_blue", "house_small_red", "house_small_green"],
		"crop_types": [],
		"crop_plot_count": 0,
		"background_props": [
			{"type": "rock", "count": 3},
			{"type": "bench", "count": 1},
			{"type": "flower_cluster", "count": 1}
		],
		"animal_types": ["dog"],
		"ambient_features": ["campfire", "fountain", "lamp_post"],
		"pond_scale": 1.42,
		"feature_props": [
			{"type": "town_tree_oak", "count": 2},
			{"type": "reeds", "count": 3},
			{"type": "rock_mossy", "count": 2},
			{"type": "barrel_water", "count": 1},
			{"type": "bucket", "count": 2},
			{"type": "water_trough", "count": 1},
			{"type": "picnic_basket", "count": 2},
			{"type": "stepping_stones", "count": 2},
			{"type": "pot_blue", "count": 1},
			{"type": "washtub", "count": 1}
		]
	},
	{
		"id": "woodland",
		"display_name": "Snowy Woodland",
		"main_building": "inn",
		"tree_palette": "woodland",
		"layout_pattern": "forest_clearing",
		"feature_cluster_radius": 8,
		"ground_terrain_id": SNOW_TERRAIN_ID,
		"ground_atlas_source_id": WINTER_ATLAS_SOURCE_ID,
		"ground_fill_coords": Vector2i(13, 0),
		"ground_name": "Snow",
		"road_terrain_id": DIRT_TERRAIN_ID,
		"exits": ["north", "south", "east"],
		"road_width": 1,
		"loop_count": 1,
		"plaza_size": 0,
		"main_building_anchor": Vector2(0.68, 0.64),
		"main_building_size": Vector2i(7, 7),
		"secondary_buildings": ["house_small_green", "house_small_blue", "shop_potions", "house_large_red"],
		"crop_types": [],
		"crop_plot_count": 0,
		"background_props": [
			{"type": "bush", "count": 4},
			{"type": "rock", "count": 3},
			{"type": "flower_cluster", "count": 1}
		],
		"animal_types": ["cat", "dog", "sheep"],
		"ambient_features": ["campfire", "windmill", "fireflies"],
		"pond_scale": 1.12,
		"feature_props": [
			{"type": "town_tree_pine", "count": 3},
			{"type": "mushrooms_brown", "count": 2},
			{"type": "mushrooms_red", "count": 2},
			{"type": "log_pile", "count": 2},
			{"type": "stump", "count": 1},
			{"type": "rock_mossy", "count": 2},
			{"type": "bush_berries", "count": 1},
			{"type": "woodpile", "count": 3},
			{"type": "birdhouse", "count": 2},
			{"type": "pot_clay", "count": 2},
			{"type": "crate_small", "count": 1}
		]
	},
	{
		"id": "garden",
		"display_name": "Garden Town",
		"main_building": "chapel",
		"tree_palette": "garden",
		"layout_pattern": "garden_boulevard",
		"feature_cluster_radius": 7,
		"ground_terrain_id": GRASS_TERRAIN_ID,
		"ground_atlas_source_id": GROUND_ATLAS_SOURCE_ID,
		"ground_fill_coords": Vector2i(2, 0),
		"ground_name": "Garden grass",
		"road_terrain_id": STONE_PATH_TERRAIN_ID,
		"exits": ["north", "east", "south", "west"],
		"road_width": 3,
		"loop_count": 2,
		"plaza_size": 5,
		"main_building_anchor": Vector2(0.52, 0.61),
		"main_building_size": Vector2i(5, 8),
		"secondary_buildings": ["house_small_blue", "shop_bakery", "house_large_red"],
		"crop_types": ["sunflower", "tomato"],
		"crop_plot_count": 2,
		"background_props": [
			{"type": "flower_cluster", "count": 5},
			{"type": "bench", "count": 2},
			{"type": "bush", "count": 2}
		],
		"animal_types": ["cat", "chicken"],
		"ambient_features": ["fountain", "campfire", "lamp_post"],
		"pond_scale": 0.92,
		"feature_props": [
			{"type": "town_tree_blossom", "count": 3},
			{"type": "rose_arch", "count": 1},
			{"type": "flower_pot_yellow", "count": 2},
			{"type": "flowers_white_yellow", "count": 3},
			{"type": "bench", "count": 1},
			{"type": "well", "count": 1},
			{"type": "planter_box", "count": 3},
			{"type": "pot_blue", "count": 2},
			{"type": "picnic_basket", "count": 1},
			{"type": "birdhouse", "count": 1},
			{"type": "bush_flowers_yellow", "count": 2}
		]
	}
]

@export_range(32, 256, 1) var map_width: int = 64
@export_range(32, 256, 1) var map_height: int = 44
@export_range(2, 3, 1) var forest_border_width: int = 3
@export var map_seed: int = 164208:
	set(value):
		if map_seed == value:
			return
		map_seed = value
		if regenerate_on_seed_change and is_inside_tree():
			rebuild()

@export var regenerate_on_seed_change: bool = true
@export var generate_on_ready: bool = false
@export_range(0, 2, 1) var optional_loop_count: int = 1
@export_range(3, 5, 1) var tall_grass_patch_count: int = 4
@export_range(0, 6, 1) var trainer_spawn_count: int = 2

@export_tool_button("Re-roll Map Seed", "Reload")
var reroll_seed_button = reroll_seed
@export_tool_button("Generate Current Seed", "Play")
var generate_current_seed_button = _editor_generate_current_seed

var last_layout: Dictionary = {}


func _ready() -> void:
	if generate_on_ready:
		rebuild()


func rebuild() -> Dictionary:
	last_layout = generate_layout({
		"width": map_width,
		"height": map_height,
		"seed": map_seed,
		"forest_border_width": forest_border_width,
		"exits": ["north", "south"],
		"loop_count": optional_loop_count,
		"tall_grass_patch_count": tall_grass_patch_count,
		"trainer_spawn_count": trainer_spawn_count
	})
	layout_generated.emit(last_layout)
	return last_layout


func _editor_generate_current_seed() -> void:
	rebuild()


func reroll_seed() -> void:
	var randomizer := RandomNumberGenerator.new()
	randomizer.randomize()
	map_seed = int(randomizer.randi())
	if not regenerate_on_seed_change:
		rebuild()


static func generate_layout(config: Dictionary = {}) -> Dictionary:
	var base_seed := int(config.get("seed", 164208))
	var requested_style := str(config.get("town_style", "auto"))
	var base_style := _select_town_style(base_seed, requested_style)
	var best_candidate: Dictionary = {}
	var best_error_count := 2147483647
	# A failed placement attempt is retried with a deterministic derived seed.
	# This keeps map_seed reproducible without accepting broken layouts.
	for attempt in range(8):
		var attempt_config := config.duplicate(true)
		var attempt_seed := base_seed + attempt * 104729
		attempt_config["seed"] = attempt_seed
		attempt_config["town_style"] = str(base_style.get("id", "orchard"))
		var candidate := _generate_layout_once(attempt_config)
		candidate["seed"] = base_seed
		candidate["attempt_seed"] = attempt_seed
		candidate["seed_attempt"] = attempt
		var validation: Dictionary = candidate.get("validation", {})
		if bool(validation.get("valid", false)):
			return candidate
		var validation_errors: Array = validation.get("errors", [])
		var error_count: int = validation_errors.size()
		if error_count < best_error_count:
			best_error_count = error_count
			best_candidate = candidate
	return best_candidate


static func _select_town_style(seed_value: int, requested_style: String = "auto") -> Dictionary:
	if requested_style != "auto":
		for style_value in TOWN_STYLES:
			var style: Dictionary = style_value
			if str(style.get("id", "")) == requested_style:
				return style.duplicate(true)

	# Use a separate seeded RNG so changing town identity does not consume
	# random values that determine road or building placement.
	var style_rng := RandomNumberGenerator.new()
	style_rng.seed = seed_value ^ 0x5F3759DF
	var selected_index := style_rng.randi_range(0, TOWN_STYLES.size() - 1)
	var selected_style: Dictionary = TOWN_STYLES[selected_index]
	return selected_style.duplicate(true)


static func _generate_layout_once(config: Dictionary = {}) -> Dictionary:
	var width := clampi(int(config.get("width", 64)), 32, 256)
	var height := clampi(int(config.get("height", 44)), 32, 256)
	var seed_value := int(config.get("seed", 164208))
	var border_width := clampi(int(config.get("forest_border_width", 3)), 2, 3)
	var grass_patch_count := clampi(int(config.get("tall_grass_patch_count", 4)), 3, 5)
	var trainer_count := clampi(int(config.get("trainer_spawn_count", 2)), 0, 6)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var town_style := _select_town_style(seed_value, str(config.get("town_style", "auto")))
	var loop_count := clampi(int(config.get("loop_count", town_style.get("loop_count", 1))), 0, 2)
	var road_width := clampi(int(config.get("road_width", town_style.get("road_width", 3))), 1, 5)
	var ground_terrain_id := int(town_style.get("ground_terrain_id", GRASS_TERRAIN_ID))
	var ground_atlas_source_id := int(town_style.get("ground_atlas_source_id", GROUND_ATLAS_SOURCE_ID))
	var ground_fill_coords: Vector2i = town_style.get("ground_fill_coords", Vector2i(0, 0))
	var road_terrain_id := int(config.get("road_terrain_id", town_style.get("road_terrain_id", DIRT_TERRAIN_ID)))
	if not [DIRT_TERRAIN_ID, STONE_PATH_TERRAIN_ID, SAND_TERRAIN_ID].has(road_terrain_id):
		road_terrain_id = DIRT_TERRAIN_ID
	var plaza_size := clampi(int(config.get("plaza_size", town_style.get("plaza_size", 0))), 0, 9)
	var requested_exits: Array = config.get("exits", town_style.get("exits", ["north", "south"]))
	var cells := _make_grid(width, height)

	# Generation stage 1: reserve exits and the forest border.
	var exit_specs := _make_exit_specs(requested_exits, width, height, border_width, rng)
	var forest_tree_positions := _paint_forest_border(
		cells, width, height, border_width, exit_specs
	)

	# Generation stage 2: place the house footprint and its front door first.
	var house := _place_house(cells, width, height, border_width, town_style)
	var house_door: Vector2i = house["door"]

	# Generation stage 3: connect the door to every designated map exit.
	var main_connections: Array = []
	var connection_errors: Array[String] = []
	for exit_spec in exit_specs:
		var exit_position: Vector2i = exit_spec["position"]
		var connection := _find_path(
			cells, house_door, exit_position, width, height, rng, false
		)
		if connection.is_empty():
			connection_errors.append(
				"Could not connect the main building to the %s town boundary." % exit_spec["direction"]
			)
			continue
		_paint_path(cells, connection, width, height, road_width)
		main_connections.append({
			"from": house_door,
			"to": exit_position,
			"exit": exit_spec["direction"],
			"cells": connection
		})

	# Generation stage 4: create optional connected streets through the town.
	var loop_paths := _create_route_loops(
		cells, main_connections, width, height, rng, loop_count, road_width
	)
	var town_plaza := _paint_town_plaza(
		cells, width, height, main_connections, house, plaza_size
	)

	# Generation stage 6: place the organic pond away from roads and buildings.
	var pond_cells: Array[Vector2i] = []
	var pond := _place_pond(cells, width, height, house, town_style, rng)
	if not pond.is_empty():
		pond_cells = pond["cells"]

	# Generation stage 7: add secondary homes/shops with connected doorways.
	var path_cells := _collect_cells(cells, PATH, width, height)
	var town_buildings := _place_town_buildings(
		cells, width, height, border_width, house, house_door, exit_specs,
		path_cells, pond_cells, town_style, rng
	)
	path_cells = _collect_cells(cells, PATH, width, height)

	# Crop plots, livestock and landmark animations give each town actual activity.
	var crop_plots := _place_crop_plots(
		cells, width, height, house, house_door, exit_specs, path_cells,
		pond_cells, town_style, rng
	)
	# Generation stage 8: grow clustered encounter grass, never single-tile noise.
	var tall_grass_patches := _place_tall_grass(
		cells, width, height, house, pond_cells, grass_patch_count, rng
	)

	# Generation stage 9: woodland edges, yards, and town-life props.
	var props: Array[Dictionary] = []
	# Fenced pens are intentionally disabled while town composition is being revised.
	var fence_runs: Array[Array] = []
	_place_scattered_props(
		cells, width, height, house_door, exit_specs, path_cells, town_style, rng, props
	)
	var town_feature_prop_count := _place_town_theme_props(
		cells, width, height, house, house_door, exit_specs, path_cells,
		pond_cells, town_plaza, town_style, rng, props
	)
	var animal_spawns := _place_town_animals(
		cells, width, height, house_door, exit_specs, path_cells,
		town_style, rng, crop_plots
	)
	var animated_features := _place_town_animated_features(
		cells, width, height, house_door, exit_specs, path_cells,
		town_style, rng, crop_plots, props
	)
	var crop_soil_cells := _collect_crop_soil_cells(crop_plots)
	var shoreline_cells: Array[Vector2i] = []
	if str(town_style.get("id", "")) == "lakeside":
		shoreline_cells = _collect_shoreline_cells(cells, pond_cells, width, height)
	var water_props := _place_water_props(pond_cells, rng)
	var trainer_spawns := _place_trainer_spawns(
		cells, path_cells, width, height, trainer_count, house_door, exit_specs, rng
	)

	# Seasonal ambience uses independent seeded RNG streams, so it never shifts roads,
	# buildings, encounters, or the other authored town composition.
	var holiday_rng := RandomNumberGenerator.new()
	holiday_rng.seed = seed_value ^ 0x41C64E6D
	var butterfly_rng := RandomNumberGenerator.new()
	butterfly_rng.seed = seed_value ^ 0x6C8E9CF5
	var winter_decorations := _place_rare_winter_decorations(
		cells, width, height, house_door, exit_specs, path_cells,
		town_buildings, town_style, holiday_rng, props
	)
	var butterfly_spawns := _place_rare_butterflies(
		cells, width, height, house_door, exit_specs, path_cells,
		town_style, butterfly_rng, props
	)

	var spawn: Vector2i = exit_specs[0]["position"] if not exit_specs.is_empty() else house_door
	var layout := {
		"generator_version": 8,
		"seed": seed_value,
		"town_style": town_style,
		"town_layout": str(town_style.get("layout_pattern", "village")),
		"town_ground_terrain_id": ground_terrain_id,
		"town_ground_atlas_source_id": ground_atlas_source_id,
		"town_ground_fill_coords": ground_fill_coords,
		"town_ground_name": str(town_style.get("ground_name", "Grass")),
		"town_road_width": road_width,
		"town_road_terrain_id": road_terrain_id,
		"town_plaza": town_plaza,
		"town_buildings": town_buildings,
		"crop_plots": crop_plots,
		"animal_spawns": animal_spawns,
		"animated_features": animated_features,
		"crop_soil_cells": crop_soil_cells,
		"shoreline_cells": shoreline_cells,
		"winter_town": ground_terrain_id == SNOW_TERRAIN_ID,
		"winter_decorations": winter_decorations,
		"butterfly_spawns": butterfly_spawns,
		"width": width,
		"forest_border_width": border_width,
		"height": height,
		"cells": cells,
		"spawn": spawn,
		"house": house,
		"house_door": house_door,
		"exits": exit_specs,
		"main_connections": main_connections,
		"loop_paths": loop_paths,
		"pond": pond,
		"pond_cells": pond_cells,
		"tall_grass_patches": tall_grass_patches,
		"forest_tree_positions": forest_tree_positions,
		"path_cells": path_cells,
		"props": props,
		"town_feature_prop_count": town_feature_prop_count,
		"town_building_count": town_buildings.size(),
		"crop_plot_count": crop_plots.size(),
		"crop_count": _count_crop_plants(crop_plots),
		"animal_count": animal_spawns.size(),
		"animated_feature_count": animated_features.size(),
		"crop_soil_cell_count": crop_soil_cells.size(),
		"ground_terrain_id": ground_terrain_id,
		"fence_runs": fence_runs,
		"water_props": water_props,
		"trainer_spawns": trainer_spawns,
		"generation_errors": connection_errors
	}
	layout["validation"] = validate_layout(layout)
	return layout


static func reroll_layout(config: Dictionary = {}) -> Dictionary:
	var next_config := config.duplicate(true)
	var randomizer := RandomNumberGenerator.new()
	randomizer.randomize()
	next_config["seed"] = int(randomizer.randi())
	return generate_layout(next_config)


static func validate_layout(layout: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	var width := int(layout.get("width", 0))
	var height := int(layout.get("height", 0))
	var cells: Array = layout.get("cells", [])
	if width < 1 or height < 1 or cells.size() != height:
		errors.append("The logical grid dimensions do not match the declared map size.")
		return {"valid": false, "errors": errors, "metrics": {}}

	for y in range(height):
		if cells[y].size() != width:
			errors.append("Logical grid row %d has an unexpected width." % y)
			return {"valid": false, "errors": errors, "metrics": {}}
		for x in range(width):
			if not VALID_CELL_TYPES.has(str(cells[y][x])):
				errors.append("Unknown logical cell type at (%d, %d)." % [x, y])

	var house: Dictionary = layout.get("house", {})
	var house_door: Vector2i = layout.get("house_door", Vector2i(-1, -1))
	if house.is_empty():
		errors.append("The town has no reserved main-building landmark.")
	elif not _in_bounds(house_door, width, height) or _cell(cells, house_door) != PATH:
		errors.append("The main-building entrance is not connected to a town road.")

	var path_cells := _collect_cells(cells, PATH, width, height)
	var exit_specs: Array[Dictionary] = layout.get("exits", [])
	var border_width := int(layout.get("forest_border_width", 3))
	var generation_errors: Array = layout.get("generation_errors", [])
	for generation_error in generation_errors:
		errors.append(str(generation_error))
	if layout.get("pond_cells", []).is_empty():
		errors.append("No organic pond was generated.")
	if layout.get("tall_grass_patches", []).size() < 3:
		errors.append("Fewer than three clustered encounter-grass patches were generated.")
	for y in range(height):
		for x in range(width):
			var border_cell := x < border_width or y < border_width or x >= width - border_width or y >= height - border_width
			if not border_cell:
				continue
			var border_point := Vector2i(x, y)
			if _is_exit_gap(
				border_point, exit_specs, width, height, border_width
			):
				continue
			if _cell(cells, border_point) != FOREST:
				errors.append("The forest border has an unintended opening at (%d, %d)." % [x, y])
				break

	var reachable := _flood_path(cells, house_door, width, height)
	var ground_terrain_id := int(layout.get("town_ground_terrain_id", -1))
	var ground_source_id := int(layout.get("town_ground_atlas_source_id", -1))
	if not [GRASS_TERRAIN_ID, DIRT_TERRAIN_ID, STONE_PATH_TERRAIN_ID, SAND_TERRAIN_ID, SNOW_TERRAIN_ID].has(ground_terrain_id):
		errors.append("The town has an unsupported map-wide ground type.")
	var expected_ground_source := WINTER_ATLAS_SOURCE_ID if ground_terrain_id == SNOW_TERRAIN_ID else GROUND_ATLAS_SOURCE_ID
	if ground_source_id != expected_ground_source:
		errors.append("The map-wide ground type points to the wrong TileSet atlas.")
	var ground_fill_coords: Vector2i = layout.get("town_ground_fill_coords", Vector2i(-1, -1))
	if not is_full_terrain_tile(STARTER_VILLAGE_TILE_SET, ground_source_id, ground_fill_coords, ground_terrain_id):
		errors.append("The map-wide ground type does not use a verified full-fill tile.")

	var pond_lookup: Dictionary = {}
	for pond_value in layout.get("pond_cells", []):
		var pond_cell: Vector2i = pond_value
		pond_lookup[pond_cell] = true
	var shoreline_lookup: Dictionary = {}
	var shoreline_cells: Array = layout.get("shoreline_cells", [])
	if str(layout.get("town_style", {}).get("id", "")) == "lakeside" and shoreline_cells.is_empty():
		errors.append("Lakeside Town has no connected beach around its pond.")
	for shoreline_value in shoreline_cells:
		var shoreline_cell: Vector2i = shoreline_value
		if (
			not _in_bounds(shoreline_cell, width, height)
			or not [GRASS, PROP].has(str(_cell(cells, shoreline_cell)))
		):
			errors.append("A shoreline tile is outside the valid grass/prop ground area.")
			continue
		if shoreline_lookup.has(shoreline_cell):
			errors.append("The shoreline contains a duplicate cell.")
			continue
		shoreline_lookup[shoreline_cell] = true
		var touches_pond := false
		for neighbor_offset in NEIGHBOR_OFFSETS:
			if pond_lookup.has(shoreline_cell + neighbor_offset):
				touches_pond = true
				break
		if not touches_pond:
			errors.append("A shoreline tile does not touch the pond.")

	var winter_town := bool(layout.get("winter_town", false))
	if winter_town != (ground_terrain_id == SNOW_TERRAIN_ID):
		errors.append("Winter town visuals do not match the town's snow ground profile.")
	if winter_town and not layout.get("butterfly_spawns", []).is_empty():
		errors.append("Butterflies should not spawn in snowy towns.")
	if not winter_town and not layout.get("winter_decorations", []).is_empty():
		errors.append("Christmas decorations should only appear in snowy towns.")
	for butterfly_value in layout.get("butterfly_spawns", []):
		var butterfly: Dictionary = butterfly_value
		var butterfly_position: Vector2i = butterfly["position"]
		if (
			not ["butterfly_blue", "butterfly_pink"].has(str(butterfly.get("type", "")))
			or not _in_bounds(butterfly_position, width, height)
			or _cell(cells, butterfly_position) != GRASS
		):
			errors.append("A butterfly is not on a valid open grass tile.")
	for decoration_value in layout.get("winter_decorations", []):
		var decoration: Dictionary = decoration_value
		if str(decoration.get("type", "")) == "door_wreath":
			if not ["main", "secondary"].has(str(decoration.get("target", ""))):
				errors.append("A winter door wreath has an invalid building target.")
			continue
		var decoration_position: Vector2i = decoration.get("position", Vector2i(-1, -1))
		var decoration_found := false
		for prop in layout.get("props", []):
			if (
				str(prop.get("type", "")) == str(decoration.get("type", ""))
				and prop.get("position") == decoration_position
			):
				decoration_found = true
				break
		if not decoration_found:
			errors.append("A winter decoration is missing its reserved prop.")

	for crop_soil_value in layout.get("crop_soil_cells", []):
		var crop_soil_cell: Vector2i = crop_soil_value
		if not _in_bounds(crop_soil_cell, width, height) or _cell(cells, crop_soil_cell) != PROP:
			errors.append("A crop soil cell is not inside a reserved crop plot.")

	for crop_plot_value in layout.get("crop_plots", []):
		var crop_plot: Dictionary = crop_plot_value
		var crop_rect: Rect2i = crop_plot["rect"]
		for plant_value in crop_plot.get("plants", []):
			var plant: Dictionary = plant_value
			var plant_position: Vector2i = plant["position"]
			if not _in_bounds(plant_position, width, height) or _cell(cells, plant_position) != PROP:
				errors.append("A crop plant is outside its reserved field.")
			if int(plant.get("stage", 0)) < 1 or int(plant.get("stage", 0)) > 3:
				errors.append("A crop plant has an invalid growth stage.")
		if crop_plot.get("plants", []).size() != crop_rect.size.x * crop_rect.size.y:
			errors.append("A crop field contains an incomplete planting grid.")

	for animal_value in layout.get("animal_spawns", []):
		var animal: Dictionary = animal_value
		var animal_position: Vector2i = animal["position"]
		if not _in_bounds(animal_position, width, height) or _cell(cells, animal_position) != PROP:
			errors.append("A town animal spawn is not on a reserved tile.")

	for feature_value in layout.get("animated_features", []):
		var feature: Dictionary = feature_value
		var feature_type := str(feature.get("type", ""))
		if feature_type == "falling_leaves":
			var leaf_position: Vector2i = feature.get("position", Vector2i(-1, -1))
			var tree_anchor_found := false
			for prop in layout.get("props", []):
				if str(prop.get("type", "")) == "town_tree_autumn" and prop.get("position") == leaf_position:
					tree_anchor_found = true
					break
			if not _in_bounds(leaf_position, width, height) or _cell(cells, leaf_position) != PROP or not tree_anchor_found:
				errors.append("Falling leaves are not attached to a reserved autumn tree.")
			continue
		var feature_rect: Rect2i = feature["rect"]
		for y in range(feature_rect.position.y, feature_rect.end.y):
			for x in range(feature_rect.position.x, feature_rect.end.x):
				if _cell(cells, Vector2i(x, y)) != PROP:
					errors.append("An animated landmark has an unreserved footprint.")
					break

	for town_building in layout.get("town_buildings", []):
		var building_door: Vector2i = town_building["door"]
		if _cell(cells, building_door) != PATH or not reachable.has(building_door):
			errors.append("A secondary town building has a disconnected entrance.")

	for exit_spec in exit_specs:
		var exit_position: Vector2i = exit_spec["position"]
		if not reachable.has(exit_position):
			errors.append("The %s town boundary is disconnected from the main building." % exit_spec["direction"])
		if not _exit_gap_is_clear(
			exit_spec, cells, width, height, int(layout.get("forest_border_width", 3))
		):
			errors.append("The %s exit does not have a clear three-tile gap through the forest border." % exit_spec["direction"])

	if path_cells.size() < height:
		errors.append("The town road network is too short to connect the town meaningfully.")

	var pond_cells: Array = layout.get("pond_cells", [])
	for pond_cell in pond_cells:
		if _nearest_path_distance(pond_cell, path_cells) < 2.5:
			errors.append("The pond is too close to a path.")
			break
		if _distance_to_rect(pond_cell, house.get("rect", Rect2i())) < 2.5:
			errors.append("The pond is too close to the house.")
			break

	var grass_patch_count := 0
	for y in range(height):
		for x in range(width):
			if _cell(cells, Vector2i(x, y)) == TALL_GRASS:
				grass_patch_count += 1
				var point := Vector2i(x, y)
				if _distance_to_rect(point, house.get("rect", Rect2i())) < 2.0:
					errors.append("Tall grass violates the house-wall buffer.")
					break
				if not pond_cells.is_empty() and _nearest_path_distance(point, pond_cells) < 1.5:
					errors.append("Tall grass violates the pond-edge buffer.")
					break

	for prop in layout.get("props", []):
		var prop_position: Vector2i = prop["position"]
		if not _in_bounds(prop_position, width, height):
			errors.append("A prop is outside the map.")
			continue
		if _cell(cells, prop_position) != PROP:
			errors.append("A placed prop does not occupy a PROP logical cell.")
		if _chebyshev_distance(prop_position, house_door) <= 2:
			errors.append("A prop is within two tiles of the house doorway.")
		for exit_spec in layout.get("exits", []):
			if _chebyshev_distance(prop_position, exit_spec["position"]) <= 2:
				errors.append("A prop is within two tiles of a map exit.")
				break

	for water_prop in layout.get("water_props", []):
		var water_position: Vector2i = water_prop["position"]
		if not ["duck", "lily_pad"].has(str(water_prop["type"])):
			errors.append("Only ducks and lily pads may be placed on water.")
		if not pond_cells.has(water_position):
			errors.append("A water decoration is not placed on a water cell.")

	var metrics := {
		"path_tiles": path_cells.size(),
		"reachable_path_tiles": reachable.size(),
		"forest_tiles": _count_cells(cells, FOREST, width, height),
		"water_tiles": pond_cells.size(),
		"tall_grass_tiles": grass_patch_count,
		"tall_grass_patch_count": layout.get("tall_grass_patches", []).size(),
		"house_tiles": _count_cells(cells, HOUSE, width, height),
		"prop_tiles": _count_cells(cells, PROP, width, height),
		"tree_count": layout.get("forest_tree_positions", []).size(),
		"exit_count": layout.get("exits", []).size(),
		"loop_count": layout.get("loop_paths", []).size(),
		"trainer_count": layout.get("trainer_spawns", []).size(),
		"town_feature_prop_count": int(layout.get("town_feature_prop_count", 0)),
		"town_building_count": layout.get("town_buildings", []).size(),
		"crop_plot_count": layout.get("crop_plots", []).size(),
		"crop_count": _count_crop_plants(layout.get("crop_plots", [])),
		"animal_count": layout.get("animal_spawns", []).size(),
		"animated_feature_count": layout.get("animated_features", []).size(),
		"shoreline_tile_count": layout.get("shoreline_cells", []).size(),
		"winter_town": bool(layout.get("winter_town", false)),
		"winter_decoration_count": layout.get("winter_decorations", []).size(),
		"butterfly_count": layout.get("butterfly_spawns", []).size(),
		"chimney_smoke_enabled": bool(layout.get("winter_town", false)),
		"ground_terrain_id": int(layout.get("town_ground_terrain_id", GRASS_TERRAIN_ID)),
		"ground_name": str(layout.get("town_ground_name", "Grass")),
		"town_road_width": int(layout.get("town_road_width", 3)),
		"town_layout": str(layout.get("town_layout", "village")),
		"town_style": str(layout.get("town_style", {}).get("id", "unknown"))
	}
	return {"valid": errors.is_empty(), "errors": errors, "metrics": metrics}


static func apply_terrain_layers(
	layout: Dictionary,
	ground_layer: TileMapLayer,
	terrain_layer: TileMapLayer,
	tile_set: TileSet = STARTER_VILLAGE_TILE_SET
) -> bool:
	if ground_layer == null or terrain_layer == null or tile_set == null:
		push_error("TownGenerator requires ground, terrain, and TileSet resources.")
		return false

	var runtime_tile_set := tile_set.duplicate() as TileSet
	var ground_terrain_id := int(layout.get("town_ground_terrain_id", GRASS_TERRAIN_ID))
	var ground_source_id := int(layout.get("town_ground_atlas_source_id", GROUND_ATLAS_SOURCE_ID))
	var ground_fill_value: Variant = layout.get("town_ground_fill_coords", Vector2i(0, 0))
	if typeof(ground_fill_value) != TYPE_VECTOR2I:
		push_error("TownGenerator received an invalid map-wide ground tile coordinate.")
		return false
	var ground_fill_coords: Vector2i = ground_fill_value
	var road_terrain_id := int(layout.get("town_road_terrain_id", DIRT_TERRAIN_ID))
	var road_coords := _find_full_terrain_tile(runtime_tile_set, GROUND_ATLAS_SOURCE_ID, road_terrain_id)
	var crop_soil_coords := _find_full_terrain_tile(runtime_tile_set, GROUND_ATLAS_SOURCE_ID, DIRT_TERRAIN_ID)
	var water_coords := _find_full_terrain_tile(runtime_tile_set, WATER_ATLAS_SOURCE_ID, WATER_TERRAIN_ID)
	var shoreline_cells: Array[Vector2i] = []
	for shoreline_value in layout.get("shoreline_cells", []):
		var shoreline_cell: Vector2i = shoreline_value
		shoreline_cells.append(shoreline_cell)
	if (
		not is_full_terrain_tile(runtime_tile_set, ground_source_id, ground_fill_coords, ground_terrain_id)
		or road_coords == Vector2i(-1, -1)
		or crop_soil_coords == Vector2i(-1, -1)
		or water_coords == Vector2i(-1, -1)
		or (not shoreline_cells.is_empty() and _find_full_terrain_tile(runtime_tile_set, GROUND_ATLAS_SOURCE_ID, SAND_TERRAIN_ID) == Vector2i(-1, -1))
	):
		push_error("Starter Village TileSet is missing a valid full-fill map ground, road, crop soil, or water tile.")
		return false

	ground_layer.tile_set = runtime_tile_set
	terrain_layer.tile_set = runtime_tile_set
	ground_layer.clear()
	terrain_layer.clear()

	var width := int(layout.get("width", 0))
	var height := int(layout.get("height", 0))
	var cells: Array = layout.get("cells", [])
	var path_cells: Array[Vector2i] = []
	var water_cells: Array[Vector2i] = []
	var crop_soil_cells: Array[Vector2i] = []
	for crop_soil_value in layout.get("crop_soil_cells", []):
		var crop_soil_cell: Vector2i = crop_soil_value
		crop_soil_cells.append(crop_soil_cell)

	for y in range(height):
		for x in range(width):
			var point := Vector2i(x, y)
			# One consistent full-map surface, chosen by the town identity.
			ground_layer.set_cell(point, ground_source_id, ground_fill_coords)
			match _cell(cells, point):
				PATH:
					path_cells.append(point)
					terrain_layer.set_cell(point, GROUND_ATLAS_SOURCE_ID, road_coords)
				WATER:
					water_cells.append(point)
					terrain_layer.set_cell(point, WATER_ATLAS_SOURCE_ID, water_coords)

	# Lakeside sand is a connected beach terrain on the ground layer, blending into its grass base.
	if not shoreline_cells.is_empty():
		ground_layer.set_cells_terrain_connect(shoreline_cells, TILESET_TERRAIN_SET, SAND_TERRAIN_ID)

	# Crop fields are the only intentional dirt overlay, and remain rectangular plots.
	for crop_soil_cell in crop_soil_cells:
		terrain_layer.set_cell(crop_soil_cell, GROUND_ATLAS_SOURCE_ID, crop_soil_coords)

	terrain_layer.set_cells_terrain_connect(path_cells, TILESET_TERRAIN_SET, road_terrain_id)
	terrain_layer.set_cells_terrain_connect(water_cells, TILESET_TERRAIN_SET, WATER_TERRAIN_ID)
	if not crop_soil_cells.is_empty():
		terrain_layer.set_cells_terrain_connect(crop_soil_cells, TILESET_TERRAIN_SET, DIRT_TERRAIN_ID)
	return true


static func is_full_terrain_tile(
	tile_set: TileSet,
	source_id: int,
	atlas_coords: Vector2i,
	terrain_id: int
) -> bool:
	if not tile_set.has_source(source_id):
		return false
	var atlas_source := tile_set.get_source(source_id) as TileSetAtlasSource
	if atlas_source == null:
		return false
	var tile_data := atlas_source.get_tile_data(atlas_coords, 0)
	if tile_data == null:
		return false
	if tile_data.get_terrain_set() != TILESET_TERRAIN_SET or tile_data.get_terrain() != terrain_id:
		return false
	var corner_bits := [
		TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
		TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER,
		TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER,
		TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER
	]
	for corner_bit in corner_bits:
		if not tile_data.is_valid_terrain_peering_bit(corner_bit):
			return false
		if tile_data.get_terrain_peering_bit(corner_bit) != terrain_id:
			return false
	return true


static func find_full_terrain_tile(
	tile_set: TileSet,
	source_id: int,
	terrain_id: int
) -> Vector2i:
	return _find_full_terrain_tile(tile_set, source_id, terrain_id)


static func _find_full_terrain_tile(
	tile_set: TileSet,
	source_id: int,
	terrain_id: int
) -> Vector2i:
	if not tile_set.has_source(source_id):
		return Vector2i(-1, -1)
	var atlas_source := tile_set.get_source(source_id) as TileSetAtlasSource
	if atlas_source == null:
		return Vector2i(-1, -1)
	for tile_index in range(atlas_source.get_tiles_count()):
		var atlas_coords: Vector2i = atlas_source.get_tile_id(tile_index)
		if is_full_terrain_tile(tile_set, source_id, atlas_coords, terrain_id):
			return atlas_coords
	return Vector2i(-1, -1)


static func _make_grid(width: int, height: int) -> Array:
	var cells: Array = []
	for y in range(height):
		var row := PackedStringArray()
		row.resize(width)
		for x in range(width):
			row[x] = GRASS
		cells.append(row)
	return cells


static func _make_exit_specs(
	requested_exits: Array,
	width: int,
	height: int,
	border_width: int,
	rng: RandomNumberGenerator
) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var seen: Dictionary = {}
	for direction_value in requested_exits:
		var direction := str(direction_value).to_lower()
		if not ["north", "south", "east", "west"].has(direction) or seen.has(direction):
			continue
		seen[direction] = true
		var exit_position := Vector2i.ZERO
		match direction:
			"north":
				exit_position = Vector2i(
					clampi(floori(float(width) / 2.0) + rng.randi_range(-5, 5), border_width + 2, width - border_width - 3),
					0
				)
			"south":
				exit_position = Vector2i(
					clampi(floori(float(width) / 2.0) + rng.randi_range(-5, 5), border_width + 2, width - border_width - 3),
					height - 1
				)
			"east":
				exit_position = Vector2i(
					width - 1,
					clampi(floori(float(height) / 2.0) + rng.randi_range(-4, 4), border_width + 2, height - border_width - 3)
				)
			"west":
				exit_position = Vector2i(
					0,
					clampi(floori(float(height) / 2.0) + rng.randi_range(-4, 4), border_width + 2, height - border_width - 3)
				)
		result.append({
			"direction": direction,
			"position": exit_position,
			"center": exit_position.x if direction in ["north", "south"] else exit_position.y
		})
	if result.is_empty():
		result.append({
			"direction": "north",
			"position": Vector2i(floori(float(width) / 2.0), 0),
			"center": floori(float(width) / 2.0)
		})
	return result


static func _paint_forest_border(
	cells: Array,
	width: int,
	height: int,
	border_width: int,
	exit_specs: Array[Dictionary]
) -> Array[Vector2i]:
	var tree_positions: Array[Vector2i] = []
	for y in range(height):
		for x in range(width):
			if x >= border_width and y >= border_width and x < width - border_width and y < height - border_width:
				continue
			var point := Vector2i(x, y)
			if _is_exit_gap(point, exit_specs, width, height, border_width):
				continue
			cells[y][x] = FOREST
			# Staggered tree crowns fill the border densely without a rigid grid.
			if posmod(x + y, 2) == 0 or posmod(x - y, 5) == 0:
				tree_positions.append(point)
	return tree_positions


static func _is_exit_gap(
	point: Vector2i,
	exit_specs: Array[Dictionary],
	width: int,
	height: int,
	border_width: int
) -> bool:
	for exit_spec in exit_specs:
		var exit_position: Vector2i = exit_spec["position"]
		match str(exit_spec["direction"]):
			"north":
				if point.y < border_width and abs(point.x - exit_position.x) <= 1:
					return true
			"south":
				if point.y >= height - border_width and abs(point.x - exit_position.x) <= 1:
					return true
			"east":
				if point.x >= width - border_width and abs(point.y - exit_position.y) <= 1:
					return true
			"west":
				if point.x < border_width and abs(point.y - exit_position.y) <= 1:
					return true
	return false

static func _place_house(
	cells: Array,
	width: int,
	height: int,
	border_width: int,
	town_style: Dictionary
) -> Dictionary:
	var house_size: Vector2i = town_style.get("main_building_size", Vector2i(6, 5))
	var anchor: Vector2 = town_style.get("main_building_anchor", Vector2(0.24, 0.65))
	var house_x := clampi(
		roundi(float(width) * anchor.x),
		border_width + 4,
		width - border_width - house_size.x - 4
	)
	var house_y := clampi(
		roundi(float(height) * anchor.y),
		border_width + 3,
		height - border_width - house_size.y - 3
	)
	var house_rect := Rect2i(house_x, house_y, house_size.x, house_size.y)
	for y in range(house_rect.position.y, house_rect.end.y):
		for x in range(house_rect.position.x, house_rect.end.x):
			cells[y][x] = HOUSE
	var door := Vector2i(house_rect.position.x + floori(float(house_size.x) / 2.0), house_rect.end.y)
	cells[door.y][door.x] = PATH
	return {
		"rect": house_rect,
		"size": house_size,
		"door": door,
		"door_direction": "south"
	}


static func _find_path(
	cells: Array,
	start: Vector2i,
	goal: Vector2i,
	width: int,
	height: int,
	rng: RandomNumberGenerator,
	avoid_existing_path: bool
) -> Array[Vector2i]:
	if not _in_bounds(start, width, height) or not _in_bounds(goal, width, height):
		return []
	var frontier: Array[Vector2i] = [start]
	var came_from: Dictionary = {}
	var came_direction: Dictionary = {}
	var costs: Dictionary = {start: 0.0}
	var priorities: Dictionary = {start: _manhattan(start, goal)}
	var closed: Dictionary = {}

	while not frontier.is_empty():
		var best_index := 0
		for index in range(1, frontier.size()):
			if float(priorities.get(frontier[index], INF)) < float(priorities.get(frontier[best_index], INF)):
				best_index = index
		var current: Vector2i = frontier.pop_at(best_index)
		if current == goal:
			return _reconstruct_path(came_from, start, goal)
		closed[current] = true
		for direction in _shuffled_directions(rng):
			var neighbor: Vector2i = current + direction
			if not _in_bounds(neighbor, width, height) or closed.has(neighbor):
				continue
			var type := _cell(cells, neighbor)
			if type in [FOREST, HOUSE, WATER, PROP, TALL_GRASS]:
				continue
			var movement_cost := 1.0
			if type == PATH and avoid_existing_path and neighbor != goal:
				movement_cost += 5.0
			var previous_direction: Vector2i = came_direction.get(current, Vector2i.ZERO)
			if previous_direction != Vector2i.ZERO and previous_direction != direction:
				movement_cost += 1.15
			var tentative := float(costs[current]) + movement_cost + rng.randf_range(0.0, 0.08)
			if tentative >= float(costs.get(neighbor, INF)):
				continue
			came_from[neighbor] = current
			came_direction[neighbor] = direction
			costs[neighbor] = tentative
			priorities[neighbor] = tentative + _manhattan(neighbor, goal)
			if not frontier.has(neighbor):
				frontier.append(neighbor)
	return []


static func _reconstruct_path(
	came_from: Dictionary,
	start: Vector2i,
	goal: Vector2i
) -> Array[Vector2i]:
	var path: Array[Vector2i] = [goal]
	var current := goal
	while current != start:
		if not came_from.has(current):
			return []
		current = came_from[current]
		path.push_front(current)
	return path


static func _shuffled_directions(rng: RandomNumberGenerator) -> Array[Vector2i]:
	var result: Array[Vector2i] = CARDINAL_DIRECTIONS.duplicate()
	for index in range(result.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var temporary := result[index]
		result[index] = result[swap_index]
		result[swap_index] = temporary
	return result


static func _paint_town_plaza(
	cells: Array,
	width: int,
	height: int,
	main_connections: Array,
	house: Dictionary,
	plaza_size: int
) -> Dictionary:
	if plaza_size < 3 or main_connections.is_empty():
		return {}
	var route: Array = main_connections[0].get("cells", [])
	if route.size() < plaza_size * 2:
		return {}
	var half_size := floori(float(plaza_size) / 2.0)
	var first_index := int(route.size() * 0.34)
	var last_index := int(route.size() * 0.68)
	for route_index in range(first_index, last_index):
		var center: Vector2i = route[route_index]
		var rect := Rect2i(
			center.x - half_size,
			center.y - half_size,
			plaza_size,
			plaza_size
		)
		if rect.position.x < 3 or rect.position.y < 3:
			continue
		if rect.end.x >= width - 3 or rect.end.y >= height - 3:
			continue
		var valid := true
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				var point := Vector2i(x, y)
				if _cell(cells, point) not in [GRASS, PATH]:
					valid = false
					break
				if _distance_to_rect(point, house["rect"]) < 3.0:
					valid = false
					break
			if not valid:
				break
		if not valid:
			continue
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				if _cell(cells, Vector2i(x, y)) == GRASS:
					cells[y][x] = PATH
		return {"rect": rect, "center": center, "size": plaza_size}
	return {}


static func _create_route_loops(
	cells: Array,
	main_connections: Array,
	width: int,
	height: int,
	rng: RandomNumberGenerator,
	target_count: int,
	road_width: int
) -> Array[Array]:
	var loops: Array[Array] = []
	if target_count <= 0 or main_connections.is_empty():
		return loops
	var source_path: Array = main_connections[0]["cells"]
	if source_path.size() < 20:
		return loops
	for loop_index in range(target_count):
		for attempt in range(32):
			var first_index := rng.randi_range(int(source_path.size() * 0.18), int(source_path.size() * 0.38))
			var second_index := rng.randi_range(int(source_path.size() * 0.62), int(source_path.size() * 0.84))
			var start: Vector2i = source_path[first_index]
			var finish: Vector2i = source_path[second_index]
			var side := -1 if rng.randi_range(0, 1) == 0 else 1
			var midpoint := Vector2i(
				floori(float(start.x + finish.x) / 2.0) + side * rng.randi_range(8, 13),
				floori(float(start.y + finish.y) / 2.0) + rng.randi_range(-5, 5)
			)
			midpoint.x = clampi(midpoint.x, 3, width - 4)
			midpoint.y = clampi(midpoint.y, 3, height - 4)
			if _cell(cells, midpoint) != GRASS:
				continue
			var first_segment := _find_path(
				cells, start, midpoint, width, height, rng, true
			)
			if first_segment.size() < 5:
				continue

			# Temporarily reserve the first arc so the return arc does not simply
			# retrace it. Restore only newly painted cells if the loop cannot finish.
			var original_path: Dictionary = {}
			for point in _collect_cells(cells, PATH, width, height):
				original_path[point] = true
			_paint_path(cells, first_segment, width, height, road_width)
			var second_segment := _find_path(
				cells, midpoint, finish, width, height, rng, true
			)
			if second_segment.size() < 5:
				for point in _collect_cells(cells, PATH, width, height):
					if not original_path.has(point):
						cells[point.y][point.x] = GRASS
				continue

			_paint_path(cells, second_segment, width, height, road_width)
			var full_loop: Array[Vector2i] = first_segment.duplicate()
			for point in second_segment:
				if full_loop.is_empty() or full_loop[full_loop.size() - 1] != point:
					full_loop.append(point)
			loops.append(full_loop)
			break
	return loops

static func _paint_path(
	cells: Array,
	path: Array[Vector2i],
	width: int,
	height: int,
	brush_width: int
) -> void:
	var radius := floori(float(brush_width - 1) / 2.0)
	for point in path:
		for offset_y in range(-radius, radius + 1):
			for offset_x in range(-radius, radius + 1):
				var target := point + Vector2i(offset_x, offset_y)
				if not _in_bounds(target, width, height):
					continue
				var type := _cell(cells, target)
				if type in [HOUSE, FOREST, WATER, PROP, TALL_GRASS]:
					continue
				cells[target.y][target.x] = PATH


static func _place_pond(
	cells: Array,
	width: int,
	height: int,
	house: Dictionary,
	town_style: Dictionary,
	rng: RandomNumberGenerator
) -> Dictionary:
	var path_cells := _collect_cells(cells, PATH, width, height)
	var pond_scale := float(town_style.get("pond_scale", 1.0))
	for attempt in range(120):
		var center := Vector2i(
			rng.randi_range(7, width - 8),
			rng.randi_range(7, height - 8)
		)
		var radius_x := clampi(roundi(float(rng.randi_range(4, 6)) * pond_scale), 3, 8)
		var radius_y := clampi(roundi(float(rng.randi_range(3, 4)) * pond_scale), 2, 6)
		var blob := _make_pond_blob(center, radius_x, radius_y, rng)
		if blob.size() < 12:
			continue
		var valid := true
		for point in blob:
			if not _in_bounds(point, width, height) or _cell(cells, point) != GRASS:
				valid = false
				break
			if _nearest_path_distance(point, path_cells) < 2.5:
				valid = false
				break
			if _distance_to_rect(point, house["rect"]) < 2.5:
				valid = false
				break
		if not valid:
			continue
		for point in blob:
			cells[point.y][point.x] = WATER
		return {
			"center": center,
			"radius": Vector2i(radius_x, radius_y),
			"cells": blob
		}
	return {}


static func _place_tall_grass(
	cells: Array,
	width: int,
	height: int,
	house: Dictionary,
	pond_cells: Array[Vector2i],
	target_count: int,
	rng: RandomNumberGenerator
) -> Array[Dictionary]:
	var patches: Array[Dictionary] = []
	var path_cells := _collect_cells(cells, PATH, width, height)
	for patch_index in range(target_count):
		for attempt in range(160):
			var center := Vector2i(
				rng.randi_range(7, width - 8),
				rng.randi_range(6, height - 7)
			)
			var radius_x := rng.randi_range(3, 5)
			var radius_y := rng.randi_range(2, 3)
			var distance_to_path := _nearest_path_distance(center, path_cells)
			if distance_to_path < 2.0 or distance_to_path > 8.0:
				continue
			var blob := _make_organic_blob(center, radius_x, radius_y, rng)
			if blob.size() < 8:
				continue
			var valid := true
			for point in blob:
				if not _in_bounds(point, width, height) or _cell(cells, point) != GRASS:
					valid = false
					break
				if _distance_to_rect(point, house["rect"]) < 2.0:
					valid = false
					break
				if not pond_cells.is_empty() and _nearest_path_distance(point, pond_cells) < 1.5:
					valid = false
					break
			if not valid:
				continue
			for point in blob:
				cells[point.y][point.x] = TALL_GRASS
			patches.append({
				"center": center,
				"radius": Vector2i(radius_x, radius_y),
				"cells": blob,
				"encounter_zone": true
			})
			break
	return patches


static func _make_pond_blob(
	center: Vector2i,
	radius_x: int,
	radius_y: int,
	rng: RandomNumberGenerator
) -> Array[Vector2i]:
	# Vary the shoreline by angle instead of adding independent square-cell noise.
	# The two-, three-, and five-lobed waves keep the outline asymmetric and soft.
	var phase_two := rng.randf_range(0.0, TAU)
	var phase_three := rng.randf_range(0.0, TAU)
	var phase_five := rng.randf_range(0.0, TAU)
	var cove_angle := rng.randf_range(0.0, TAU)
	var blob: Dictionary = {}

	for y in range(center.y - radius_y - 1, center.y + radius_y + 2):
		for x in range(center.x - radius_x - 1, center.x + radius_x + 2):
			var nx := float(x - center.x) / float(radius_x)
			var ny := float(y - center.y) / float(radius_y)
			var angle := atan2(ny, nx)
			var normalized_distance := sqrt(nx * nx + ny * ny)
			var shoreline_wave := (
				0.17 * sin(angle * 2.0 + phase_two)
				+ 0.12 * sin(angle * 3.0 + phase_three)
				+ 0.07 * sin(angle * 5.0 + phase_five)
			)
			# A shallow, broad indentation gives the pond a natural inlet rather
			# than a uniformly oval or rectangular perimeter.
			var cove_alignment := maxf(0.0, cos(angle - cove_angle))
			var cove := 0.14 * pow(cove_alignment, 8.0)
			var shoreline_jitter := rng.randf_range(-0.035, 0.035)
			var shoreline_radius := 1.0 + shoreline_wave - cove + shoreline_jitter
			if normalized_distance <= shoreline_radius:
				blob[Vector2i(x, y)] = true

	blob[center] = true

	# One majority pass removes tiny teeth while preserving broad coves and lobes.
	var smoothed_blob: Dictionary = {}
	for y in range(center.y - radius_y - 1, center.y + radius_y + 2):
		for x in range(center.x - radius_x - 1, center.x + radius_x + 2):
			var point := Vector2i(x, y)
			var neighbors := 0
			for offset in NEIGHBOR_OFFSETS:
				if blob.has(point + offset):
					neighbors += 1
			var was_inside := blob.has(point)
			if point == center or (was_inside and neighbors >= 3) or (not was_inside and neighbors >= 6):
				smoothed_blob[point] = true

	var result: Array[Vector2i] = []
	for key in smoothed_blob.keys():
		result.append(key)
	result.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if a.y == b.y:
			return a.x < b.x
		return a.y < b.y
	)
	return result


static func _make_organic_blob(
	center: Vector2i,
	radius_x: int,
	radius_y: int,
	rng: RandomNumberGenerator
) -> Array[Vector2i]:
	var blob: Dictionary = {}
	for y in range(center.y - radius_y, center.y + radius_y + 1):
		for x in range(center.x - radius_x, center.x + radius_x + 1):
			var nx := float(x - center.x) / float(radius_x)
			var ny := float(y - center.y) / float(radius_y)
			var edge_noise := rng.randf_range(-0.16, 0.12)
			if nx * nx + ny * ny <= 1.0 + edge_noise:
				blob[Vector2i(x, y)] = true
	blob[center] = true

	# Two small cellular-automata smoothing passes remove jagged single-cell edges.
	for pass_index in range(2):
		var next_blob: Dictionary = {}
		for key in blob.keys():
			var point: Vector2i = key
			var neighbors := 0
			for offset in NEIGHBOR_OFFSETS:
				if blob.has(point + offset):
					neighbors += 1
			if neighbors >= 2 or point == center:
				next_blob[point] = true
		blob = next_blob
		blob[center] = true

	var result: Array[Vector2i] = []
	for key in blob.keys():
		result.append(key)
	result.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if a.y == b.y:
			return a.x < b.x
		return a.y < b.y
	)
	return result


static func _place_town_buildings(
	cells: Array,
	width: int,
	height: int,
	border_width: int,
	house: Dictionary,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	path_cells: Array[Vector2i],
	pond_cells: Array[Vector2i],
	town_style: Dictionary,
	rng: RandomNumberGenerator
) -> Array[Dictionary]:
	var placed_buildings: Array[Dictionary] = []
	var requested_buildings: Array = town_style.get("secondary_buildings", [])
	var shuffled_buildings: Array = requested_buildings.duplicate()
	for shuffle_index in range(shuffled_buildings.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, shuffle_index)
		var swap_value: Variant = shuffled_buildings[shuffle_index]
		shuffled_buildings[shuffle_index] = shuffled_buildings[swap_index]
		shuffled_buildings[swap_index] = swap_value
	var minimum_buildings := mini(2, shuffled_buildings.size())
	var target_building_count := (
		rng.randi_range(minimum_buildings, shuffled_buildings.size())
		if not shuffled_buildings.is_empty() else 0
	)
	for building_index in range(target_building_count):
		var building_value: Variant = shuffled_buildings[building_index]
		var building_type := str(building_value)
		var footprint := Vector2i(4, 4)
		if building_type.begins_with("house_large"):
			footprint = Vector2i(5, 5)
		elif building_type == "inn":
			footprint = Vector2i(6, 7)
		var placed := false
		for attempt in range(360):
			var max_x := width - border_width - footprint.x - 4
			var max_y := height - border_width - footprint.y - 4
			if max_x <= border_width + 3 or max_y <= border_width + 3:
				break
			var rect := Rect2i(
				rng.randi_range(border_width + 3, max_x),
				rng.randi_range(border_width + 3, max_y),
				footprint.x,
				footprint.y
			)
			var center := Vector2i(
				rect.position.x + floori(float(rect.size.x) / 2.0),
				rect.position.y + floori(float(rect.size.y) / 2.0)
			)
			if _distance_to_rect(center, house["rect"]) < 6.0:
				continue
			var clear := true
			for y in range(rect.position.y, rect.end.y):
				for x in range(rect.position.x, rect.end.x):
					if _cell(cells, Vector2i(x, y)) != GRASS:
						clear = false
					break
				if not clear:
					break
			if not clear:
				continue
			var door := Vector2i(center.x, rect.end.y)
			if not _in_bounds(door, width, height) or _cell(cells, door) != GRASS:
				continue
			if _distance_between(door, house_door) < 7.0:
				continue
			if _nearest_path_distance(door, path_cells) < 2.5 or _nearest_path_distance(door, path_cells) > 8.0:
				continue
			if not pond_cells.is_empty() and _nearest_path_distance(door, pond_cells) < 4.0:
				continue
			var too_close_to_exit := false
			for exit_spec in exit_specs:
				if _distance_between(door, exit_spec["position"]) < 4.0:
					too_close_to_exit = true
					break
			if too_close_to_exit:
				continue
			for existing in placed_buildings:
				var existing_rect: Rect2i = existing["rect"]
				if rect.grow(2).intersects(existing_rect):
					clear = false
					break
			if not clear:
				continue

			var nearest_road := path_cells[0]
			var nearest_distance := INF
			for road_point in path_cells:
				var distance := _distance_between(door, road_point)
				if distance < nearest_distance:
					nearest_distance = distance
					nearest_road = road_point
			var connector := _find_path(
				cells, door, nearest_road, width, height, rng, false
			)
			if connector.size() < 2:
				continue

			for y in range(rect.position.y, rect.end.y):
				for x in range(rect.position.x, rect.end.x):
					cells[y][x] = HOUSE
			cells[door.y][door.x] = PATH
			_paint_path(cells, connector, width, height, 1)
			placed_buildings.append({
				"type": building_type,
				"rect": rect,
				"door": door
			})
			path_cells = _collect_cells(cells, PATH, width, height)
			placed = true
			break
		if not placed:
			continue
	return placed_buildings


static func _place_crop_plots(
	cells: Array,
	width: int,
	height: int,
	house: Dictionary,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	path_cells: Array[Vector2i],
	pond_cells: Array[Vector2i],
	town_style: Dictionary,
	rng: RandomNumberGenerator
) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var crop_types: Array = town_style.get("crop_types", [])
	var shuffled_crop_types: Array = crop_types.duplicate()
	for shuffle_index in range(shuffled_crop_types.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, shuffle_index)
		var swap_value: Variant = shuffled_crop_types[shuffle_index]
		shuffled_crop_types[shuffle_index] = shuffled_crop_types[swap_index]
		shuffled_crop_types[swap_index] = swap_value
	var plot_count := mini(int(town_style.get("crop_plot_count", shuffled_crop_types.size())), shuffled_crop_types.size())
	for crop_index in range(plot_count):
		var crop_type := str(shuffled_crop_types[crop_index])
		var plot_size := Vector2i(4, 3)
		match crop_type:
			"corn":
				plot_size = Vector2i(3, 4)
			"pumpkin", "sunflower":
				plot_size = Vector2i(3, 3)
			"tomato":
				plot_size = Vector2i(4, 2)
		var placed := false
		for attempt in range(260):
			var rect := Rect2i(
				rng.randi_range(4, width - plot_size.x - 4),
				rng.randi_range(4, height - plot_size.y - 4),
				plot_size.x,
				plot_size.y
			)
			var center := Vector2i(
				rect.position.x + floori(float(rect.size.x) / 2.0),
				rect.position.y + floori(float(rect.size.y) / 2.0)
			)
			var road_distance := _nearest_path_distance(center, path_cells)
			if road_distance < 2.0 or road_distance > 8.0:
				continue
			if _distance_to_rect(center, house["rect"]) < 5.0 or _distance_between(center, house_door) < 5.0:
				continue
			if not pond_cells.is_empty() and _nearest_path_distance(center, pond_cells) < 3.0:
				continue
			var valid := true
			for y in range(rect.position.y, rect.end.y):
				for x in range(rect.position.x, rect.end.x):
					var point := Vector2i(x, y)
					if _cell(cells, point) != GRASS:
						valid = false
						break
					for exit_spec in exit_specs:
						if _chebyshev_distance(point, exit_spec["position"]) <= 3:
							valid = false
						break
				if not valid:
					break
			if not valid:
				continue
			var plants: Array[Dictionary] = []
			for y in range(rect.position.y, rect.end.y):
				for x in range(rect.position.x, rect.end.x):
					var point := Vector2i(x, y)
					plants.append({
						"position": point,
						"crop": crop_type,
						"stage": rng.randi_range(1, 3)
					})
					cells[y][x] = PROP
			result.append({"type": crop_type, "rect": rect, "plants": plants})
			placed = true
			break
		if not placed:
			continue
	return result


static func _count_crop_plants(crop_plots: Array) -> int:
	var total := 0
	for plot_value in crop_plots:
		var plot: Dictionary = plot_value
		total += plot.get("plants", []).size()
	return total


static func _collect_crop_soil_cells(
	crop_plots: Array[Dictionary]
) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for plot_value in crop_plots:
		var plot: Dictionary = plot_value
		for plant_value in plot.get("plants", []):
			var plant: Dictionary = plant_value
			var plant_position: Vector2i = plant["position"]
			if not result.has(plant_position):
				result.append(plant_position)
	return result


static func _collect_shoreline_cells(
	cells: Array,
	pond_cells: Array[Vector2i],
	width: int,
	height: int
) -> Array[Vector2i]:
	var shoreline_lookup: Dictionary = {}
	for pond_cell in pond_cells:
		for neighbor_offset in NEIGHBOR_OFFSETS:
			var shoreline_cell: Vector2i = pond_cell + neighbor_offset
			if not _in_bounds(shoreline_cell, width, height):
				continue
			var cell_type := str(_cell(cells, shoreline_cell))
			if not [GRASS, PROP].has(cell_type):
				continue
			shoreline_lookup[shoreline_cell] = true

	var result: Array[Vector2i] = []
	for shoreline_value in shoreline_lookup.keys():
		var shoreline_cell: Vector2i = shoreline_value
		result.append(shoreline_cell)
	result.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if a.y == b.y:
			return a.x < b.x
		return a.y < b.y
	)
	return result


static func _place_town_animals(
	cells: Array,
	width: int,
	height: int,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	path_cells: Array[Vector2i],
	town_style: Dictionary,
	rng: RandomNumberGenerator,
	crop_plots: Array[Dictionary]
) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var occupied: Dictionary = {}
	for plot_value in crop_plots:
		var plot: Dictionary = plot_value
		for plant_value in plot.get("plants", []):
			var plant: Dictionary = plant_value
			occupied[plant["position"]] = true
	for animal_value in town_style.get("animal_types", []):
		var animal_type := str(animal_value)
		for attempt in range(180):
			var anchor: Vector2i = path_cells[rng.randi_range(0, path_cells.size() - 1)] if not path_cells.is_empty() else house_door
			var point := anchor + Vector2i(rng.randi_range(-6, 6), rng.randi_range(-5, 5))
			if not _in_bounds(point, width, height) or _cell(cells, point) != GRASS:
				continue
			if _distance_between(point, house_door) < 4.0 or _nearest_path_distance(point, path_cells) > 7.0:
				continue
			var too_close := false
			for exit_spec in exit_specs:
				if _distance_between(point, exit_spec["position"]) < 4.0:
					too_close = true
					break
			for existing in result:
				if _distance_between(point, existing["position"]) < 3.0:
					too_close = true
					break
			if too_close or occupied.has(point):
				continue
			occupied[point] = true
			cells[point.y][point.x] = PROP
			result.append({"type": animal_type, "position": point})
			break
	return result


static func _place_town_animated_features(
	cells: Array,
	width: int,
	height: int,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	path_cells: Array[Vector2i],
	town_style: Dictionary,
	rng: RandomNumberGenerator,
	crop_plots: Array[Dictionary],
	props: Array[Dictionary]
) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var crop_occupied: Dictionary = {}
	for plot_value in crop_plots:
		var plot: Dictionary = plot_value
		for plant_value in plot.get("plants", []):
			var plant: Dictionary = plant_value
			crop_occupied[plant["position"]] = true
	for feature_value in town_style.get("ambient_features", []):
		var feature_type := str(feature_value)
		if feature_type == "falling_leaves":
			for prop in props:
				if str(prop.get("type", "")) == "town_tree_autumn":
					result.append({
						"type": "falling_leaves",
						"position": prop["position"]
					})
					break
			continue
		var footprint := Vector2i(2, 2)
		match feature_type:
			"windmill":
				footprint = Vector2i(6, 8)
			"fountain":
				footprint = Vector2i(4, 3)
			"forge":
				footprint = Vector2i(4, 4)
			"campfire":
				footprint = Vector2i(2, 2)
			"lamp_post":
				footprint = Vector2i(1, 3)
			"flag_banner":
				footprint = Vector2i(2, 3)
			"fireflies", "falling_leaves":
				footprint = Vector2i(2, 2)
			"laundry_line":
				footprint = Vector2i(4, 2)
		var placed := false
		for attempt in range(240):
			var rect := Rect2i(
				rng.randi_range(4, width - footprint.x - 4),
				rng.randi_range(4, height - footprint.y - 4),
				footprint.x,
				footprint.y
			)
			var center := Vector2i(rect.position.x + floori(float(rect.size.x) / 2.0), rect.position.y + floori(float(rect.size.y) / 2.0))
			var road_distance := _nearest_path_distance(center, path_cells)
			if road_distance < 2.0 or road_distance > 9.0 or _distance_between(center, house_door) < 5.0:
				continue
			var clear := true
			for y in range(rect.position.y, rect.end.y):
				for x in range(rect.position.x, rect.end.x):
					var point := Vector2i(x, y)
					if _cell(cells, point) != GRASS or crop_occupied.has(point):
						clear = false
						break
					for exit_spec in exit_specs:
						if _chebyshev_distance(point, exit_spec["position"]) <= 3:
							clear = false
						break
				if not clear:
					break
			if not clear:
				continue
			for y in range(rect.position.y, rect.end.y):
				for x in range(rect.position.x, rect.end.x):
					cells[y][x] = PROP
			result.append({"type": feature_type, "rect": rect, "position": center})
			placed = true
			break
		if not placed:
			continue
	return result


static func _place_scattered_props(
	cells: Array,
	width: int,
	height: int,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	path_cells: Array[Vector2i],
	town_style: Dictionary,
	rng: RandomNumberGenerator,
	props: Array[Dictionary]
) -> void:
	# Each town gets a different background dressing recipe rather than
	# the same bushes/rocks/flowers/benches shuffled into new coordinates.
	var requests: Array = town_style.get("background_props", [])
	for request in requests:
		var placed := 0
		for attempt in range(100):
			if placed >= int(request["count"]):
				break
			var point := Vector2i(
				rng.randi_range(3, width - 4),
				rng.randi_range(3, height - 4)
			)
			if _nearest_path_distance(point, path_cells) > 8.0:
				continue
			if not _valid_prop_cell(cells, point, width, height, house_door, exit_specs, props):
				continue
			_add_prop(cells, props, point, str(request["type"]))
			placed += 1


static func _town_feature_anchor(
	cells: Array,
	width: int,
	height: int,
	house_door: Vector2i,
	path_cells: Array[Vector2i],
	pond_cells: Array[Vector2i],
	town_plaza: Dictionary,
	town_style: Dictionary
) -> Vector2i:
	var layout_pattern := str(town_style.get("layout_pattern", ""))
	match layout_pattern:
		"market_square", "garden_boulevard":
			if not town_plaza.is_empty():
				return town_plaza["center"]
			return house_door
		"orchard_lane":
			return Vector2i(
				clampi(house_door.x + 7, 4, width - 5),
				clampi(house_door.y - 4, 4, height - 5)
			)
		"farm_lane":
			return Vector2i(
				clampi(house_door.x - 8, 4, width - 5),
				clampi(house_door.y - 4, 4, height - 5)
			)
		"forest_clearing":
			return Vector2i(
				clampi(house_door.x - 7, 4, width - 5),
				clampi(house_door.y - 7, 4, height - 5)
			)
		"shoreline":
			var best_candidate := Vector2i(-1, -1)
			var best_score := INF
			for water_point in pond_cells:
				for direction in CARDINAL_DIRECTIONS:
					for distance in range(2, 5):
						var candidate: Vector2i = water_point + direction * distance
						if not _in_bounds(candidate, width, height) or _cell(cells, candidate) != GRASS:
							continue
						var path_distance := _nearest_path_distance(candidate, path_cells)
						if path_distance > 10.0 or path_distance >= best_score:
							continue
						best_candidate = candidate
						best_score = path_distance
			if _in_bounds(best_candidate, width, height):
				return best_candidate
	return house_door


static func _place_town_theme_props(
	cells: Array,
	width: int,
	height: int,
	house: Dictionary,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	path_cells: Array[Vector2i],
	pond_cells: Array[Vector2i],
	town_plaza: Dictionary,
	town_style: Dictionary,
	rng: RandomNumberGenerator,
	props: Array[Dictionary]
) -> int:
	var total_placed := 0
	var feature_anchor := _town_feature_anchor(
		cells, width, height, house_door, path_cells, pond_cells, town_plaza, town_style
	)
	var cluster_radius := int(town_style.get("feature_cluster_radius", 8))
	var requests: Array = town_style.get("feature_props", [])
	for request_value in requests:
		var request: Dictionary = request_value
		var prop_type := str(request.get("type", ""))
		var desired_count := maxi(int(request.get("count", 0)), 0)
		var placed := 0
		for attempt in range(maxi(100, desired_count * 72)):
			if placed >= desired_count:
				break
			var point := feature_anchor + Vector2i(
				rng.randi_range(-cluster_radius, cluster_radius),
				rng.randi_range(-cluster_radius, cluster_radius)
			)
			point.x = clampi(point.x, 4, width - 5)
			point.y = clampi(point.y, 4, height - 5)
			if _nearest_path_distance(point, path_cells) > 10.0:
				continue
			if prop_type == "reeds":
				if pond_cells.is_empty():
					continue
				var distance_to_shore := _nearest_path_distance(point, pond_cells)
				if distance_to_shore < 1.0 or distance_to_shore > 2.5:
					continue
			if not _valid_prop_cell(cells, point, width, height, house_door, exit_specs, props):
				continue
			_add_prop(cells, props, point, prop_type)
			placed += 1
			total_placed += 1
	return total_placed


static func _valid_prop_cell(
	cells: Array,
	point: Vector2i,
	width: int,
	height: int,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	props: Array[Dictionary]
) -> bool:
	if not _in_bounds(point, width, height) or _cell(cells, point) != GRASS:
		return false
	if _chebyshev_distance(point, house_door) <= 2:
		return false
	for exit_spec in exit_specs:
		if _chebyshev_distance(point, exit_spec["position"]) <= 2:
			return false
	for existing in props:
		if _distance_between(point, existing["position"]) < 2.5:
			return false
	return true


static func _add_prop(
	cells: Array,
	props: Array[Dictionary],
	point: Vector2i,
	prop_type: String,
	run_id: String = "",
	orientation: String = ""
) -> void:
	cells[point.y][point.x] = PROP
	props.append({
		"type": prop_type,
		"position": point,
		"run_id": run_id,
		"orientation": orientation
	})


static func _place_rare_winter_decorations(
	cells: Array,
	width: int,
	height: int,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	path_cells: Array[Vector2i],
	town_buildings: Array[Dictionary],
	town_style: Dictionary,
	rng: RandomNumberGenerator,
	props: Array[Dictionary]
) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if int(town_style.get("ground_terrain_id", GRASS_TERRAIN_ID)) != SNOW_TERRAIN_ID or rng.randf() >= 0.24:
		return result

	# A festive town is uncommon, but when it happens it has a readable little cluster.
	result.append({"type": "door_wreath", "target": "main"})
	if not town_buildings.is_empty() and rng.randf() < 0.55:
		result.append({
			"type": "door_wreath",
			"target": "secondary",
			"index": rng.randi_range(0, town_buildings.size() - 1)
		})

	var extra_types: Array[String] = [
		"gift_boxes", "snowman", "candy_cane", "sled", "snow_drift", "snow_drift_large", "snowy_lamp", "market_stall"
	]
	for index in range(extra_types.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var swap_value := extra_types[index]
		extra_types[index] = extra_types[swap_index]
		extra_types[swap_index] = swap_value
	var desired_count := rng.randi_range(3, 4)
	var selected_types: Array[String] = ["festive_tree"]
	for extra_index in range(mini(desired_count - 1, extra_types.size())):
		selected_types.append(extra_types[extra_index])

	for decoration_type in selected_types:
		var placed := false
		for attempt in range(180):
			if path_cells.is_empty():
				break
			var anchor: Vector2i = path_cells[rng.randi_range(0, path_cells.size() - 1)]
			var point := anchor + Vector2i(
				rng.randi_range(-5, 5),
				rng.randi_range(-4, 4)
			)
			if _nearest_path_distance(point, path_cells) < 2.0 or _nearest_path_distance(point, path_cells) > 8.0:
				continue
			if not _valid_prop_cell(cells, point, width, height, house_door, exit_specs, props):
				continue
			var prop_type := "winter_" + decoration_type
			_add_prop(cells, props, point, prop_type)
			result.append({"type": prop_type, "position": point})
			placed = true
			break
		if not placed:
			continue
	return result


static func _place_rare_butterflies(
	cells: Array,
	width: int,
	height: int,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	path_cells: Array[Vector2i],
	town_style: Dictionary,
	rng: RandomNumberGenerator,
	props: Array[Dictionary]
) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if int(town_style.get("ground_terrain_id", GRASS_TERRAIN_ID)) == SNOW_TERRAIN_ID or rng.randf() >= 0.24:
		return result

	var flower_anchors: Array[Vector2i] = []
	var flower_types := [
		"flower_cluster", "flowers_red", "flowers_white_yellow",
		"bush_flowers_pink", "bush_flowers_yellow", "town_tree_blossom"
	]
	for prop in props:
		if flower_types.has(str(prop.get("type", ""))):
			flower_anchors.append(prop["position"])
	if flower_anchors.is_empty():
		return result

	var desired_count := rng.randi_range(1, 2)
	for butterfly_index in range(desired_count):
		for attempt in range(100):
			var flower_anchor: Vector2i = flower_anchors[rng.randi_range(0, flower_anchors.size() - 1)]
			var point := flower_anchor + Vector2i(
				rng.randi_range(-3, 3),
				rng.randi_range(-3, 3)
			)
			if not _in_bounds(point, width, height) or _cell(cells, point) != GRASS:
				continue
			if _nearest_path_distance(point, path_cells) < 1.5 or _nearest_path_distance(point, path_cells) > 8.0:
				continue
			if _distance_between(point, house_door) < 4.0:
				continue
			var too_close := false
			for exit_spec in exit_specs:
				if _distance_between(point, exit_spec["position"]) < 4.0:
					too_close = true
					break
			for existing in result:
				if _distance_between(point, existing["position"]) < 4.0:
					too_close = true
					break
			if too_close:
				continue
			result.append({
				"type": "butterfly_blue" if rng.randf() < 0.5 else "butterfly_pink",
				"position": point
			})
			break
	return result


static func _place_water_props(
	pond_cells: Array[Vector2i],
	rng: RandomNumberGenerator
) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if pond_cells.is_empty():
		return result
	var sorted_cells := pond_cells.duplicate()
	sorted_cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if a.y == b.y:
			return a.x < b.x
		return a.y < b.y
	)
	var center: Vector2i = sorted_cells[floori(float(sorted_cells.size()) / 2.0)]
	result.append({"type": "duck", "position": center})
	if sorted_cells.size() >= 8:
		var first_index := rng.randi_range(0, floori(float(sorted_cells.size()) / 3.0))
		var last_index := rng.randi_range(floori(float(sorted_cells.size() * 2) / 3.0), sorted_cells.size() - 1)
		result.append({"type": "lily_pad", "position": sorted_cells[first_index]})
		result.append({"type": "lily_pad", "position": sorted_cells[last_index]})
	return result


static func _place_trainer_spawns(
	cells: Array,
	path_cells: Array[Vector2i],
	width: int,
	height: int,
	target_count: int,
	house_door: Vector2i,
	exit_specs: Array[Dictionary],
	rng: RandomNumberGenerator
) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for attempt in range(180):
		if result.size() >= target_count:
			break
		if path_cells.is_empty():
			break
		var anchor: Vector2i = path_cells[rng.randi_range(0, path_cells.size() - 1)]
		var offset := CARDINAL_DIRECTIONS[rng.randi_range(0, CARDINAL_DIRECTIONS.size() - 1)]
		var candidate := anchor + offset * rng.randi_range(3, 5)
		if not _in_bounds(candidate, width, height) or _cell(cells, candidate) != GRASS:
			continue
		if _distance_between(candidate, house_door) <= 2.0:
			continue
		var too_close := false
		for exit_spec in exit_specs:
			if _distance_between(candidate, exit_spec["position"]) <= 2.0:
				too_close = true
				break
		if too_close:
			continue
		for existing in result:
			if _distance_between(candidate, existing) < 7.0:
				too_close = true
				break
		if not too_close:
			result.append(candidate)
	return result


static func _collect_cells(
	cells: Array,
	cell_type: String,
	width: int,
	height: int
) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y in range(height):
		for x in range(width):
			if _cell(cells, Vector2i(x, y)) == cell_type:
				result.append(Vector2i(x, y))
	return result


static func _count_cells(cells: Array, cell_type: String, width: int, height: int) -> int:
	var count := 0
	for y in range(height):
		for x in range(width):
			if _cell(cells, Vector2i(x, y)) == cell_type:
				count += 1
	return count


static func _flood_path(
	cells: Array,
	start: Vector2i,
	width: int,
	height: int
) -> Array[Vector2i]:
	var reachable: Array[Vector2i] = []
	if not _in_bounds(start, width, height) or _cell(cells, start) != PATH:
		return reachable
	var visited: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	var queue_index := 0
	while queue_index < queue.size():
		var current := queue[queue_index]
		queue_index += 1
		reachable.append(current)
		for direction in CARDINAL_DIRECTIONS:
			var neighbor: Vector2i = current + direction
			if not _in_bounds(neighbor, width, height):
				continue
			if visited.has(neighbor) or _cell(cells, neighbor) != PATH:
				continue
			visited[neighbor] = true
			queue.append(neighbor)
	return reachable


static func _exit_gap_is_clear(
	exit_spec: Dictionary,
	cells: Array,
	width: int,
	height: int,
	border_width: int
) -> bool:
	var exit_origin: Vector2i = exit_spec["position"]
	var direction := str(exit_spec["direction"])
	for offset in range(-1, 2):
		for depth in range(border_width):
			var point := exit_origin
			match direction:
				"north":
					point.x += offset
					point.y = depth
				"south":
					point.x += offset
					point.y = height - 1 - depth
				"east":
					point.y += offset
					point.x = width - 1 - depth
				"west":
					point.y += offset
					point.x = depth
			if not _in_bounds(point, width, height) or _cell(cells, point) == FOREST:
				return false
	return true

static func _nearest_path_distance(point: Vector2i, path_cells: Array) -> float:
	if path_cells.is_empty():
		return INF
	var nearest := INF
	for path_point in path_cells:
		nearest = minf(nearest, _distance_between(point, path_point))
	return nearest


static func _distance_to_rect(point: Vector2i, rect: Rect2i) -> float:
	if rect.size == Vector2i.ZERO:
		return INF
	var nearest_x := clampi(point.x, rect.position.x, rect.end.x - 1)
	var nearest_y := clampi(point.y, rect.position.y, rect.end.y - 1)
	return _distance_between(point, Vector2i(nearest_x, nearest_y))


static func _distance_between(first: Vector2i, second: Vector2i) -> float:
	return Vector2(first).distance_to(Vector2(second))


static func _chebyshev_distance(first: Vector2i, second: Vector2i) -> int:
	return maxi(abs(first.x - second.x), abs(first.y - second.y))


static func _manhattan(first: Vector2i, second: Vector2i) -> float:
	return float(abs(first.x - second.x) + abs(first.y - second.y))


static func _cell(cells: Array, point: Vector2i) -> String:
	return str(cells[point.y][point.x])


static func _in_bounds(point: Vector2i, width: int, height: int) -> bool:
	return point.x >= 0 and point.y >= 0 and point.x < width and point.y < height
