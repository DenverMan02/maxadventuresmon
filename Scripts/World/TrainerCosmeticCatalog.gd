extends RefCounted
class_name TrainerCosmeticCatalog

const LayerScript = preload("res://Scripts/World/TrainerCosmeticLayer.gd")
const AppearanceScript = preload("res://Scripts/World/TrainerAppearance.gd")

const METADATA_PATH := "res://Assets/Character/metadata.json"
const ASSET_ROOT := "res://Assets/Character/"
const CANVAS_SIZE := Vector2i(96, 96)
const IDLE_SOURCE_SIZE := Vector2i(92, 92)
const DIRECTIONS := ["north", "south", "east", "west"]
const WALK_FRAME_COUNT := 6


static func create_default_appearance(texture_factory: Callable) -> TrainerAppearance:
	return create_appearance([&"base_body"], texture_factory)


static func create_appearance(cosmetic_ids: Array, texture_factory: Callable) -> TrainerAppearance:
	var appearance := AppearanceScript.new() as TrainerAppearance
	for cosmetic_id in cosmetic_ids:
		var layer := create_layer(StringName(cosmetic_id), texture_factory)
		if layer != null:
			appearance.set_layer(layer)
	return appearance


static func create_layer(cosmetic_id: StringName, texture_factory: Callable) -> TrainerCosmeticLayer:
	if cosmetic_id != &"base_body":
		return null

	var metadata := _load_metadata()
	if metadata.is_empty():
		return null
	var states: Array = metadata.get("states", [])
	if states.is_empty() or not states[0] is Dictionary:
		push_error("PixelLab character metadata has no exported state.")
		return null

	var state: Dictionary = states[0]
	var frame_manifest: Dictionary = state.get("frames", {})
	var rotations: Dictionary = frame_manifest.get("rotations", {})
	var animations: Dictionary = frame_manifest.get("animations", {})
	var walking: Dictionary = animations.get("Walking", {})
	if rotations.is_empty() or walking.is_empty():
		push_error("PixelLab character metadata is missing rotations or Walking frames.")
		return null

	var layer := LayerScript.new() as TrainerCosmeticLayer
	layer.cosmetic_id = &"base_body"
	layer.display_name = "PixelLab animated base"
	layer.slot = "base"
	layer.draw_order = 10
	layer.canvas_size = CANVAS_SIZE

	for direction in DIRECTIONS:
		var idle_relative_path := str(rotations.get(direction, ""))
		var idle_texture := _load_frame_texture(idle_relative_path, texture_factory)
		if idle_texture == null:
			push_error("Missing PixelLab idle rotation for direction: " + direction)
			return null
		layer.frame_textures["%s_idle" % direction] = idle_texture

		var frame_paths: Array = walking.get(direction, [])
		if frame_paths.size() != WALK_FRAME_COUNT:
			push_error(
				"Expected %d PixelLab walking frames for %s, found %d."
				% [WALK_FRAME_COUNT, direction, frame_paths.size()]
			)
			return null
		for frame_index in range(WALK_FRAME_COUNT):
			var relative_path := str(frame_paths[frame_index])
			var frame_texture := _load_frame_texture(relative_path, texture_factory)
			if frame_texture == null:
				push_error("Could not load PixelLab frame: " + relative_path)
				return null
			layer.frame_textures["%s_walk_%d" % [direction, frame_index]] = frame_texture

	if not layer.validate_frame_sizes():
		push_error("PixelLab base frames do not share the expected 96x96 canvas.")
		return null
	return layer


static func _load_metadata() -> Dictionary:
	var file := FileAccess.open(METADATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not open PixelLab metadata: " + METADATA_PATH)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("PixelLab metadata is not a valid JSON object.")
		return {}
	return parsed as Dictionary


static func _load_frame_texture(relative_path: String, texture_factory: Callable) -> Texture2D:
	if relative_path.is_empty():
		return null
	var resource_path := ASSET_ROOT.path_join(relative_path)
	var source_texture := ResourceLoader.load(resource_path) as Texture2D
	if source_texture == null:
		push_error("Could not load PixelLab texture: " + resource_path)
		return null

	var source_image := source_texture.get_image()
	if source_image == null or source_image.is_empty():
		push_error("PixelLab texture has no readable image: " + resource_path)
		return null
	if source_image.get_size() == CANVAS_SIZE:
		return source_texture
	if source_image.get_size() != IDLE_SOURCE_SIZE:
		push_error(
			"Unexpected PixelLab frame size for %s: %s"
			% [resource_path, source_image.get_size()]
		)
		return null

	# Idle rotations are 92x92 while walking frames are 96x96.
	# Add two transparent pixels around the idle image; do not rescale or blur it.
	var normalized := Image.create(
		CANVAS_SIZE.x,
		CANVAS_SIZE.y,
		false,
		Image.FORMAT_RGBA8
	)
	normalized.fill(Color(0.0, 0.0, 0.0, 0.0))
	normalized.blit_rect(
		source_image,
		Rect2i(Vector2i.ZERO, IDLE_SOURCE_SIZE),
		Vector2i(2, 2)
	)
	if texture_factory.is_valid():
		return texture_factory.call(normalized) as Texture2D
	return ImageTexture.create_from_image(normalized)
