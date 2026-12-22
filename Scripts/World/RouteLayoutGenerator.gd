extends RefCounted
class_name RouteLayoutGenerator

# High-level Pokémon-style route layout generation.
# This script deliberately does not know about TileSets or textures: it creates
# a playable terrain blueprint that the overworld renderer can turn into tiles.
const GENERATOR_VERSION := 1
const DEFAULT_WIDTH := 64
const DEFAULT_HEIGHT := 44
const CARDINAL_DIRECTIONS := [
	Vector2i.UP,
	Vector2i.RIGHT,
	Vector2i.DOWN,
	Vector2i.LEFT
]


static func generate(config: Dictionary = {}) -> Dictionary:
	var width := clampi(int(config.get("width", DEFAULT_WIDTH)), 32, 256)
	var height := clampi(int(config.get("height", DEFAULT_HEIGHT)), 32, 256)
	var seed_value := int(config.get("seed", 1))
	var branch_count := clampi(int(config.get("branch_count", 2)), 0, 3)
	var tall_grass_count := clampi(int(config.get("tall_grass_count", 3)), 1, 6)
	var trainer_count := clampi(int(config.get("trainer_count", 2)), 0, 6)
	var tree_density := clampf(float(config.get("tree_density", 0.16)), 0.0, 0.5)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var cells := _make_empty_cells(width, height)

	var main_path := _build_main_path(width, height, rng)
	_paint_path(cells, main_path, width, height, 3)

	var side_paths: Array = []
	for branch_index in range(branch_count):
		var branch := _build_side_path(main_path, width, height, rng, branch_index)
		if branch.size() < 2:
			continue
		_paint_path(cells, branch, width, height, 3)
		side_paths.append(branch)

	var landmarks: Array[Dictionary] = []
	var pond := _place_pond(cells, width, height, rng)
	if not pond.is_empty():
		landmarks.append(pond)

	var tall_grass_patches := _place_tall_grass(
		cells, width, height, rng, tall_grass_count
	)
	var path_cells := _collect_path_cells(cells, width, height)
	var trainer_spawns := _place_trainer_spawns(
		cells, main_path, width, height, rng, trainer_count
	)
	var tree_positions := _place_trees(
		cells, path_cells, width, height, rng, tree_density
	)

	var spawn := main_path[0]
	var exit := main_path[main_path.size() - 1]
	var layout := {
		"generator_version": GENERATOR_VERSION,
		"seed": seed_value,
		"width": width,
		"height": height,
		"cells": cells,
		"spawn": spawn,
		"exit": exit,
		"main_path": main_path,
		"side_paths": side_paths,
		"path_cells": path_cells,
		"landmarks": landmarks,
		"tall_grass_patches": tall_grass_patches,
		"trainer_spawns": trainer_spawns,
		"tree_positions": tree_positions
	}
	layout["validation"] = validate_layout(layout)
	return layout


static func validate_layout(layout: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	var width := int(layout.get("width", 0))
	var height := int(layout.get("height", 0))
	var cells: Array = layout.get("cells", [])
	if width < 1 or height < 1 or cells.size() != height:
		errors.append("Terrain grid dimensions do not match the declared map size.")
		return {"valid": false, "errors": errors, "metrics": {}}

	for y in range(height):
		if cells[y].size() != width:
			errors.append("Terrain row %d has an unexpected width." % y)
			return {"valid": false, "errors": errors, "metrics": {}}

	var spawn: Vector2i = layout.get("spawn", Vector2i(-1, -1))
	var exit: Vector2i = layout.get("exit", Vector2i(-1, -1))
	if not _is_in_bounds(spawn, width, height) or _cell_at(cells, spawn) != "path":
		errors.append("The player spawn must be on a path tile.")
	if not _is_in_bounds(exit, width, height) or _cell_at(cells, exit) != "path":
		errors.append("The route exit must be on a path tile.")

	var reachable := _flood_path(cells, spawn, width, height)
	if not reachable.has(exit):
		errors.append("The main route does not connect the player spawn to the exit.")

	var path_count := 0
	var water_count := 0
	var tall_grass_count := 0
	var grass_count := 0
	for y in range(height):
		for x in range(width):
			match str(cells[y][x]):
				"path":
					path_count += 1
				"water":
					water_count += 1
				"tall_grass":
					tall_grass_count += 1
				"grass":
					grass_count += 1
				_:
					errors.append("Unknown terrain type at (%d, %d)." % [x, y])

	if path_count < height:
		errors.append("The route is suspiciously short for the map height.")
	if grass_count < int(width * height * 0.35):
		errors.append("The route does not leave enough open grassland.")
	for branch in layout.get("side_paths", []):
		if branch.is_empty() or not reachable.has(branch[0]):
			errors.append("A side path is not connected to the main route.")
			break

	var metrics := {
		"path_tiles": path_count,
		"water_tiles": water_count,
		"tall_grass_tiles": tall_grass_count,
		"open_grass_tiles": grass_count,
		"reachable_path_tiles": reachable.size(),
		"branch_count": layout.get("side_paths", []).size(),
		"landmark_count": layout.get("landmarks", []).size(),
		"encounter_patch_count": layout.get("tall_grass_patches", []).size(),
		"trainer_count": layout.get("trainer_spawns", []).size(),
		"tree_count": layout.get("tree_positions", []).size()
	}
	return {"valid": errors.is_empty(), "errors": errors, "metrics": metrics}


static func _make_empty_cells(width: int, height: int) -> Array:
	var cells: Array = []
	for y in range(height):
		var row := PackedStringArray()
		row.resize(width)
		for x in range(width):
			row[x] = "grass"
		cells.append(row)
	return cells


static func _build_main_path(width: int, height: int, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var margin := 4
	var start := Vector2i(
		clampi(int(width / 2) + rng.randi_range(-2, 2), margin, width - margin - 1),
		height - 1
	)
	var points: Array[Vector2i] = [start]
	var previous_x := start.x

	# A handful of broad waypoints creates long, readable bends instead of noise.
	for index in range(1, 5):
		var y := height - 1 - roundi(float(index) * float(height - 1) / 5.0)
		var drift_limit := 7 if index == 2 else 6
		var next_x := clampi(
			previous_x + rng.randi_range(-drift_limit, drift_limit),
			margin,
			width - margin - 1
		)
		points.append(Vector2i(next_x, y))
		previous_x = next_x

	var finish := Vector2i(
		clampi(int(width / 2) + rng.randi_range(-3, 3), margin, width - margin - 1),
		0
	)
	points.append(finish)
	return _rasterize_polyline(points)


static func _build_side_path(
	main_path: Array[Vector2i],
	width: int,
	height: int,
	rng: RandomNumberGenerator,
	branch_index: int
) -> Array[Vector2i]:
	if main_path.size() < 8:
		return []
	var lower_index := int(main_path.size() * 0.25)
	var upper_index := int(main_path.size() * 0.78)
	var start_index := rng.randi_range(lower_index, maxi(lower_index, upper_index))
	var start := main_path[start_index]
	var direction := -1 if branch_index % 2 == 0 else 1
	if start.x < 14:
		direction = 1
	elif start.x > width - 15:
		direction = -1

	var distance := rng.randi_range(9, 15)
	var end_x := clampi(start.x + direction * distance, 3, width - 4)
	var end_y := clampi(start.y + rng.randi_range(-6, 6), 3, height - 4)
	var bend := Vector2i(
		clampi(start.x + direction * int(distance * 0.55), 3, width - 4),
		clampi(start.y + rng.randi_range(-4, 4), 2, height - 3)
	)
	return _rasterize_polyline([start, bend, Vector2i(end_x, end_y)])


static func _rasterize_polyline(points: Array[Vector2i]) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for segment_index in range(points.size() - 1):
		var segment := _rasterize_line(points[segment_index], points[segment_index + 1])
		for point in segment:
			if result.is_empty() or result[result.size() - 1] != point:
				result.append(point)
	return result


static func _rasterize_line(start: Vector2i, finish: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var current := start
	var delta_x: int = abs(finish.x - start.x)
	var step_x := 1 if start.x < finish.x else -1
	var delta_y: int = -abs(finish.y - start.y)
	var step_y := 1 if start.y < finish.y else -1
	var error := delta_x + delta_y
	while true:
		result.append(current)
		if current == finish:
			break
		var twice_error := 2 * error
		if twice_error >= delta_y:
			error += delta_y
			current.x += step_x
		if twice_error <= delta_x:
			error += delta_x
			current.y += step_y
	return result


static func _paint_path(
	cells: Array,
	path: Array[Vector2i],
	width: int,
	height: int,
	brush_size: int
) -> void:
	var radius := int((brush_size - 1) / 2)
	for point in path:
		for offset_y in range(-radius, radius + 1):
			for offset_x in range(-radius, radius + 1):
				var target := point + Vector2i(offset_x, offset_y)
				if _is_in_bounds(target, width, height):
					cells[target.y][target.x] = "path"


static func _place_pond(
	cells: Array,
	width: int,
	height: int,
	rng: RandomNumberGenerator
) -> Dictionary:
	var path_cells := _collect_path_cells(cells, width, height)
	for attempt in range(64):
		var center := Vector2i(rng.randi_range(7, width - 8), rng.randi_range(7, height - 8))
		var radius_x := rng.randi_range(3, 4)
		var radius_y := rng.randi_range(2, 3)
		if _nearest_path_distance(center, path_cells) < float(maxi(radius_x, radius_y) + 4):
			continue
		if not _area_is_clear(cells, center, radius_x + 1, radius_y + 1, width, height):
			continue
		_paint_ellipse(cells, center, radius_x, radius_y, "water", width, height)
		return {
			"type": "pond",
			"center": center,
			"radius": Vector2i(radius_x, radius_y)
		}
	return {}


static func _place_tall_grass(
	cells: Array,
	width: int,
	height: int,
	rng: RandomNumberGenerator,
	target_count: int
) -> Array[Dictionary]:
	var patches: Array[Dictionary] = []
	var path_cells := _collect_path_cells(cells, width, height)
	for patch_index in range(target_count):
		for attempt in range(96):
			var center := Vector2i(rng.randi_range(7, width - 8), rng.randi_range(6, height - 7))
			var radius_x := rng.randi_range(3, 5)
			var radius_y := rng.randi_range(2, 3)
			var distance := _nearest_path_distance(center, path_cells)
			if distance < 4.0 or distance > 11.0:
				continue
			if not _area_is_clear(cells, center, radius_x, radius_y, width, height):
				continue
			_paint_ellipse(cells, center, radius_x, radius_y, "tall_grass", width, height)
			patches.append({
				"center": center,
				"radius": Vector2i(radius_x, radius_y),
				"encounter_zone": true
			})
			break
	return patches


static func _paint_ellipse(
	cells: Array,
	center: Vector2i,
	radius_x: int,
	radius_y: int,
	terrain_type: String,
	width: int,
	height: int
) -> void:
	for y in range(center.y - radius_y, center.y + radius_y + 1):
		for x in range(center.x - radius_x, center.x + radius_x + 1):
			var normalized_x := float(x - center.x) / float(radius_x)
			var normalized_y := float(y - center.y) / float(radius_y)
			if normalized_x * normalized_x + normalized_y * normalized_y > 1.0:
				continue
			if _is_in_bounds(Vector2i(x, y), width, height):
				cells[y][x] = terrain_type


static func _area_is_clear(
	cells: Array,
	center: Vector2i,
	radius_x: int,
	radius_y: int,
	width: int,
	height: int
) -> bool:
	for y in range(center.y - radius_y, center.y + radius_y + 1):
		for x in range(center.x - radius_x, center.x + radius_x + 1):
			var point := Vector2i(x, y)
			if not _is_in_bounds(point, width, height):
				return false
			if _cell_at(cells, point) != "grass":
				return false
	return true


static func _place_trainer_spawns(
	cells: Array,
	main_path: Array[Vector2i],
	width: int,
	height: int,
	rng: RandomNumberGenerator,
	target_count: int
) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if target_count == 0 or main_path.size() < 8:
		return result
	var used_indices: Array[int] = []
	for trainer_index in range(target_count):
		var min_index := int(main_path.size() * 0.18)
		var max_index := int(main_path.size() * 0.86)
		for attempt in range(24):
			var path_index := rng.randi_range(min_index, max_index)
			if used_indices.has(path_index) or abs(path_index - int(main_path.size() / 2)) < 3:
				continue
			var path_point := main_path[path_index]
			var offsets := [Vector2i(-3, 0), Vector2i(3, 0), Vector2i(0, -3), Vector2i(0, 3)]
			var start_offset := rng.randi_range(0, offsets.size() - 1)
			for offset_index in range(offsets.size()):
				var target := path_point + offsets[(start_offset + offset_index) % offsets.size()]
				if _is_in_bounds(target, width, height) and _cell_at(cells, target) == "grass":
					result.append(target)
					used_indices.append(path_index)
					break
			if used_indices.has(path_index):
				break
	return result


static func _place_trees(
	cells: Array,
	path_cells: Array[Vector2i],
	width: int,
	height: int,
	rng: RandomNumberGenerator,
	density: float
) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y in range(2, height - 2):
		for x in range(2, width - 2):
			var point := Vector2i(x, y)
			if _cell_at(cells, point) != "grass":
				continue
			if _nearest_path_distance(point, path_cells) < 5.0:
				continue
			if rng.randf() > density:
				continue
			var spaced := true
			for existing in result:
				if Vector2(existing).distance_to(Vector2(point)) < 3.5:
					spaced = false
					break
			if spaced:
				result.append(point)
	return result


static func _collect_path_cells(cells: Array, width: int, height: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y in range(height):
		for x in range(width):
			if str(cells[y][x]) == "path":
				result.append(Vector2i(x, y))
	return result


static func _nearest_path_distance(point: Vector2i, path_cells: Array[Vector2i]) -> float:
	var nearest := INF
	for path_point in path_cells:
		nearest = minf(nearest, Vector2(point).distance_to(Vector2(path_point)))
	return nearest


static func _flood_path(
	cells: Array,
	start: Vector2i,
	width: int,
	height: int
) -> Array[Vector2i]:
	var reachable: Array[Vector2i] = []
	if not _is_in_bounds(start, width, height) or _cell_at(cells, start) != "path":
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
			if not _is_in_bounds(neighbor, width, height):
				continue
			if visited.has(neighbor) or _cell_at(cells, neighbor) != "path":
				continue
			visited[neighbor] = true
			queue.append(neighbor)
	return reachable


static func _cell_at(cells: Array, point: Vector2i) -> String:
	return str(cells[point.y][point.x])


static func _is_in_bounds(point: Vector2i, width: int, height: int) -> bool:
	return point.x >= 0 and point.y >= 0 and point.x < width and point.y < height
