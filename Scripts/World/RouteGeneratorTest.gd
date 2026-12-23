extends Control

signal exit_requested

const VIEWPORT_SIZE := Vector2i(1920, 1080)
const TILE_SIZE := 16
const CAMERA_ZOOM := 4.0
const PLAYER_SCALE := 0.5
const DEFAULT_SEED := 164208

const RouteGenerator = preload("res://Scripts/World/RouteGenerator.gd")
const OverworldScript = preload("res://Scripts/World/Overworld.gd")
const TrainerCosmeticCatalog = preload("res://Scripts/World/TrainerCosmeticCatalog.gd")

var _sub_viewport: SubViewport
var _world_root: Node2D
var _ground_layer: TileMapLayer
var _terrain_layer: TileMapLayer
var _tall_grass_layer: Node2D
var _objects_layer: Node2D
var _player: CharacterBody2D
var _map_size := Vector2i(64, 44)
var _layout: Dictionary = {}
var _seed_input: SpinBox
var _status_label: Label
var _metrics_label: Label
var _texture_cache: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_viewport()
	_build_hud()
	_generate_map(DEFAULT_SEED)


func _build_viewport() -> void:
	_sub_viewport = SubViewport.new()
	_sub_viewport.size = VIEWPORT_SIZE
	_sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_sub_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_sub_viewport.disable_3d = true
	_sub_viewport.snap_2d_transforms_to_pixel = false
	_sub_viewport.snap_2d_vertices_to_pixel = false
	add_child(_sub_viewport)

	var display := TextureRect.new()
	display.texture = _sub_viewport.get_texture()
	display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.stretch_mode = TextureRect.STRETCH_SCALE
	display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(display)
	move_child(display, 0)


func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)

	var hud_root := Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas.add_child(hud_root)

	var panel := PanelContainer.new()
	panel.position = Vector2(28, 28)
	panel.custom_minimum_size = Vector2(740, 0)
	panel.add_theme_stylebox_override("panel", _make_hud_style())
	hud_root.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)

	var title := Label.new()
	title.text = "PROCEDURAL ROUTE TEST"
	title.add_theme_font_override("font", OverworldScript.FONT_PIXEL_BOLD)
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(0.92, 0.97, 0.82, 1.0))
	column.add_child(title)

	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	column.add_child(controls)

	var seed_label := Label.new()
	seed_label.text = "Seed"
	seed_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	seed_label.add_theme_font_override("font", OverworldScript.FONT_PIXEL)
	seed_label.add_theme_font_size_override("font_size", 20)
	seed_label.add_theme_color_override("font_color", Color(0.78, 0.88, 0.75, 1.0))
	controls.add_child(seed_label)

	_seed_input = SpinBox.new()
	_seed_input.min_value = -2147483648.0
	_seed_input.max_value = 2147483647.0
	_seed_input.step = 1.0
	_seed_input.value = DEFAULT_SEED
	_seed_input.custom_minimum_size = Vector2(190, 48)
	_seed_input.add_theme_font_override("font", OverworldScript.FONT_PIXEL)
	_seed_input.add_theme_font_size_override("font_size", 19)
	controls.add_child(_seed_input)

	var generate_button := _make_hud_button("Generate", 116)
	generate_button.pressed.connect(_on_generate_pressed)
	controls.add_child(generate_button)

	var random_button := _make_hud_button("Random seed (R)", 140)
	random_button.pressed.connect(_reroll_seed)
	controls.add_child(random_button)

	var back_button := _make_hud_button("Field Camp", 120)
	back_button.pressed.connect(_on_back_pressed)
	controls.add_child(back_button)

	_status_label = Label.new()
	_status_label.text = "Generating layout..."
	_status_label.add_theme_font_override("font", OverworldScript.FONT_PIXEL_BOLD)
	_status_label.add_theme_font_size_override("font_size", 21)
	_status_label.add_theme_color_override("font_color", Color(0.64, 0.94, 0.66, 1.0))
	column.add_child(_status_label)

	_metrics_label = Label.new()
	_metrics_label.text = "WASD / arrows to move   R to reroll   Esc to return"
	_metrics_label.add_theme_font_override("font", OverworldScript.FONT_PIXEL)
	_metrics_label.add_theme_font_size_override("font_size", 17)
	_metrics_label.add_theme_color_override("font_color", Color(0.76, 0.84, 0.78, 1.0))
	_metrics_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_metrics_label)


func _make_hud_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.105, 0.075, 0.94)
	style.border_color = Color(0.48, 0.72, 0.43, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(1)
	style.set_content_margin_all(14.0)
	return style


func _make_hud_button(button_text: String, minimum_width: float = 112.0) -> Button:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(minimum_width, 48)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_override("font", OverworldScript.FONT_PIXEL_BOLD)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color(0.08, 0.14, 0.10, 1.0))
	button.add_theme_stylebox_override(
		"normal",
		_make_button_style(Color(0.65, 0.84, 0.57, 1.0))
	)
	button.add_theme_stylebox_override(
		"hover",
		_make_button_style(Color(0.78, 0.92, 0.67, 1.0))
	)
	button.add_theme_stylebox_override(
		"focus",
		_make_button_style(Color(0.78, 0.92, 0.67, 1.0))
	)
	return button


func _make_button_style(fill_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill_color
	style.border_color = Color(0.25, 0.49, 0.30, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(1)
	style.set_content_margin_all(6.0)
	return style


func _on_generate_pressed() -> void:
	_generate_map(int(_seed_input.value))


func _reroll_seed() -> void:
	var randomizer := RandomNumberGenerator.new()
	randomizer.randomize()
	var new_seed := int(randomizer.randi())
	_seed_input.value = new_seed
	_generate_map(new_seed)


func _on_back_pressed() -> void:
	exit_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_R:
		_reroll_seed()
		get_viewport().set_input_as_handled()
	elif key_event.keycode == KEY_F5:
		_generate_map(int(_seed_input.value))
		get_viewport().set_input_as_handled()


func _generate_map(seed_value: int) -> void:
	var config := {
		"width": 64,
		"height": 44,
		"seed": seed_value,
		"forest_border_width": 3,
		"exits": ["north", "south"],
		"loop_count": 1,
		"tall_grass_patch_count": 4,
		"trainer_spawn_count": 2
	}
	_layout = RouteGenerator.generate_layout(config)
	_map_size = Vector2i(int(_layout["width"]), int(_layout["height"]))
	_rebuild_world()
	_update_status()


func _rebuild_world() -> void:
	if is_instance_valid(_world_root):
		_sub_viewport.remove_child(_world_root)
		_world_root.queue_free()

	_world_root = Node2D.new()
	_world_root.name = "GeneratedRouteWorld"
	_world_root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	_sub_viewport.add_child(_world_root)

	_ground_layer = TileMapLayer.new()
	_ground_layer.name = "Ground"
	_ground_layer.z_index = -20
	_ground_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_world_root.add_child(_ground_layer)

	_terrain_layer = TileMapLayer.new()
	_terrain_layer.name = "Terrain"
	_terrain_layer.z_index = -19
	_terrain_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_world_root.add_child(_terrain_layer)

	if not RouteGenerator.apply_terrain_layers(_layout, _ground_layer, _terrain_layer):
		push_error("Could not render the generated route terrain.")
		return

	_tall_grass_layer = Node2D.new()
	_tall_grass_layer.name = "TallGrass"
	_tall_grass_layer.z_index = -18
	_world_root.add_child(_tall_grass_layer)

	_objects_layer = Node2D.new()
	_objects_layer.name = "YSortObjects"
	_objects_layer.y_sort_enabled = true
	_objects_layer.z_index = -10
	_world_root.add_child(_objects_layer)

	_build_forest()
	_build_tall_grass()
	_build_house()
	_build_props()
	_build_pond_decorations()
	_build_trainer_markers()
	_build_water_collision()
	_build_forest_collision()
	_build_map_boundary()
	_build_player()


func _build_forest() -> void:
	var positions: Array = _layout.get("forest_tree_positions", [])
	var textures: Array = OverworldScript.VILLAGE_TREE_TEXTURES
	for index in range(positions.size()):
		var tile: Vector2i = positions[index]
		var texture: Texture2D = textures[posmod(tile.x * 3 + tile.y, textures.size())]
		var tree := StaticBody2D.new()
		tree.position = _tile_center(tile)
		tree.z_index = clampi(roundi(tree.position.y), 0, 4095)
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.position.y = -float(texture.get_height()) * 0.5
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tree.add_child(sprite)
		_add_collision(tree, Vector2(0, -3), Vector2(14, 7))
		_objects_layer.add_child(tree)


func _build_house() -> void:
	var house: Dictionary = _layout.get("house", {})
	if house.is_empty():
		return
	var rect: Rect2i = house["rect"]
	var anchor := Vector2(
		(float(rect.position.x) + float(rect.size.x) * 0.5) * TILE_SIZE,
		float(rect.end.y) * TILE_SIZE
	)
	var building := StaticBody2D.new()
	building.name = "StarterHouse"
	building.position = anchor
	building.z_index = clampi(roundi(anchor.y), 0, 4095)

	var sprite := Sprite2D.new()
	sprite.texture = OverworldScript.VILLAGE_HOUSE_TEXTURE
	sprite.centered = false
	sprite.position = Vector2(-26, -62)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	building.add_child(sprite)

	# Preserve an open doorway in the bottom wall.
	_add_collision(building, Vector2(0, -24), Vector2(52, 12))
	_add_collision(building, Vector2(-20, -8), Vector2(12, 16))
	_add_collision(building, Vector2(20, -8), Vector2(12, 16))
	_objects_layer.add_child(building)


func _build_props() -> void:
	var props: Array = _layout.get("props", [])
	for prop in props:
		var tile: Vector2i = prop["position"]
		var prop_type := str(prop["type"])
		match prop_type:
			"fence":
				_add_fence(tile, str(prop.get("orientation", "horizontal")))
			"fence_gate":
				_add_fence_gate(tile)
			"bush":
				_add_simple_prop(tile, OverworldScript.VILLAGE_BUSH_TEXTURE, Vector2(0, -8))
			"rock":
				_add_collidable_prop(
					tile, OverworldScript.VILLAGE_ROCK_TEXTURE, Vector2(0, -6),
					Vector2(10, 6), Vector2.ZERO
				)
			"flower_cluster":
				_add_simple_prop(
					tile, OverworldScript.VILLAGE_FLOWERS_TEXTURE, Vector2(0, -7),
					posmod(tile.x + tile.y, 2) == 0
				)
			"bench":
				_add_collidable_prop(
					tile, OverworldScript.VILLAGE_BENCH_TEXTURE, Vector2(0, -8),
					Vector2(28, 5), Vector2(0, 2)
				)
			"signpost":
				_add_collidable_prop(
					tile, OverworldScript.VILLAGE_SIGN_TEXTURE, Vector2(0, -11),
					Vector2(8, 6), Vector2(0, -3)
				)


func _add_fence(tile: Vector2i, orientation: String) -> void:
	var is_corner := orientation == "corner"
	var is_vertical := orientation == "vertical"
	var fence := StaticBody2D.new()
	fence.position = _tile_center(tile)
	fence.z_index = clampi(roundi(fence.position.y), 0, 4095)

	var sprite := Sprite2D.new()
	if is_corner:
		sprite.texture = OverworldScript.VILLAGE_FENCE_POST_TEXTURE
		sprite.z_index = 1
	elif is_vertical:
		# Match the established hand-built overworld fence orientation.
		sprite.texture = OverworldScript.VILLAGE_FENCE_VERTICAL_TEXTURE
	else:
		sprite.texture = OverworldScript.VILLAGE_FENCE_TEXTURE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fence.add_child(sprite)

	var collision_size := Vector2(6, 6)
	if not is_corner:
		collision_size = Vector2(4, 14) if is_vertical else Vector2(14, 4)
	_add_collision(fence, Vector2(0, 2), collision_size)
	_objects_layer.add_child(fence)


func _add_fence_gate(tile: Vector2i) -> void:
	# Use the same gate art and ground anchor as the hand-built Route 1 yard.
	var gate := Sprite2D.new()
	gate.texture = OverworldScript.VILLAGE_FENCE_GATE_TEXTURE
	gate.position = _tile_center(tile) + Vector2(0, -1)
	gate.z_index = clampi(roundi(gate.position.y), 0, 4095)
	gate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_objects_layer.add_child(gate)


func _add_simple_prop(
	tile: Vector2i,
	texture: Texture2D,
	sprite_offset: Vector2,
	flip_h: bool = false
) -> void:
	var prop := Node2D.new()
	prop.position = _tile_center(tile)
	prop.z_index = clampi(roundi(prop.position.y), 0, 4095)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = sprite_offset
	sprite.flip_h = flip_h
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.add_child(sprite)
	_objects_layer.add_child(prop)


func _add_collidable_prop(
	tile: Vector2i,
	texture: Texture2D,
	sprite_offset: Vector2,
	collision_size: Vector2,
	collision_offset: Vector2
) -> void:
	var prop := StaticBody2D.new()
	prop.position = _tile_center(tile)
	prop.z_index = clampi(roundi(prop.position.y), 0, 4095)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = sprite_offset
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.add_child(sprite)
	_add_collision(prop, collision_offset, collision_size)
	_objects_layer.add_child(prop)


func _build_pond_decorations() -> void:
	var water_props: Array = _layout.get("water_props", [])
	var lily_index := 0
	for decoration in water_props:
		var tile: Vector2i = decoration["position"]
		match str(decoration["type"]):
			"duck":
				var duck := AnimatedSprite2D.new()
				duck.sprite_frames = _make_looping_sprite_frames(
					OverworldScript.VILLAGE_DUCK_SWIM_SHEET,
					Vector2i(18, 16),
					4,
				4.0
				)
				duck.position = _tile_center(tile)
				duck.z_index = clampi(roundi(duck.position.y), 0, 4095)
				duck.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				_objects_layer.add_child(duck)
				duck.play("idle")
			"lily_pad":
				var lily := Sprite2D.new()
				lily.texture = (
					OverworldScript.VILLAGE_LILY_PAD_FLOWER_TEXTURE
					if lily_index == 0
					else OverworldScript.VILLAGE_LILY_PAD_TEXTURE
				)
				lily.position = _tile_center(tile)
				lily.z_index = clampi(roundi(lily.position.y), 0, 4095)
				lily.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				_objects_layer.add_child(lily)
				lily_index += 1


func _build_trainer_markers() -> void:
	for tile_value in _layout.get("trainer_spawns", []):
		var tile: Vector2i = tile_value
		var marker := Node2D.new()
		marker.position = _tile_center(tile)
		marker.z_index = clampi(roundi(marker.position.y), 0, 4095)
		var label := Label.new()
		label.text = "!"
		label.position = Vector2(-4, -25)
		label.size = Vector2(12, 18)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_override("font", OverworldScript.FONT_PIXEL_BOLD)
		label.add_theme_font_size_override("font_size", 10)
		label.add_theme_color_override("font_color", Color(1.0, 0.80, 0.30, 1.0))
		label.add_theme_color_override("font_shadow_color", Color(0.12, 0.16, 0.10, 1.0))
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
		marker.add_child(label)
		_objects_layer.add_child(marker)


func _build_tall_grass() -> void:
	var grass_shader := Shader.new()
	grass_shader.code = "shader_type canvas_item;\nvoid fragment() {\nvec4 texel = texture(TEXTURE, UV);\nfloat luminance = dot(texel.rgb, vec3(0.2126, 0.7152, 0.0722));\nfloat shadow_mask = (1.0 - smoothstep(0.035, 0.24, luminance)) * texel.a;\nvec3 forest_green = vec3(0.055, 0.19, 0.075);\ntexel.rgb = mix(texel.rgb, forest_green, shadow_mask * 0.9);\nCOLOR = texel * COLOR;\n}\n"
	var material := ShaderMaterial.new()
	material.shader = grass_shader
	var textures: Array = OverworldScript.VILLAGE_TALL_GRASS_TEXTURES
	for y in range(_map_size.y):
		for x in range(_map_size.x):
			if str(_layout["cells"][y][x]) != RouteGenerator.TALL_GRASS:
				continue
			var tile := Vector2i(x, y)
			var tuft := Sprite2D.new()
			tuft.texture = textures[posmod(x * 7 + y * 11, textures.size())]
			tuft.position = _tile_center(tile)
			tuft.z_index = clampi(roundi(tuft.position.y), 0, 4095)
			tuft.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tuft.material = material
			_tall_grass_layer.add_child(tuft)


func _build_water_collision() -> void:
	for y in range(_map_size.y):
		var x := 0
		while x < _map_size.x:
			if str(_layout["cells"][y][x]) != RouteGenerator.WATER:
				x += 1
				continue
			var run_start := x
			while x < _map_size.x and str(_layout["cells"][y][x]) == RouteGenerator.WATER:
				x += 1
			var run_width := x - run_start
			_add_boundary_wall(
				Vector2(
					(float(run_start) + float(run_width) * 0.5) * TILE_SIZE,
					(float(y) + 0.5) * TILE_SIZE
				),
				Vector2(float(run_width) * TILE_SIZE, TILE_SIZE)
			)


func _build_forest_collision() -> void:
	for y in range(_map_size.y):
		var x := 0
		while x < _map_size.x:
			if str(_layout["cells"][y][x]) != RouteGenerator.FOREST:
				x += 1
				continue
			var run_start := x
			while x < _map_size.x and str(_layout["cells"][y][x]) == RouteGenerator.FOREST:
				x += 1
			var run_width := x - run_start
			_add_boundary_wall(
				Vector2(
					(float(run_start) + float(run_width) * 0.5) * TILE_SIZE,
					(float(y) + 0.5) * TILE_SIZE
				),
				Vector2(float(run_width) * TILE_SIZE, TILE_SIZE)
			)


func _build_map_boundary() -> void:
	var width_px := float(_map_size.x * TILE_SIZE)
	var height_px := float(_map_size.y * TILE_SIZE)
	_add_boundary_wall(Vector2(width_px * 0.5, -6), Vector2(width_px, 12))
	_add_boundary_wall(Vector2(width_px * 0.5, height_px + 6), Vector2(width_px, 12))
	_add_boundary_wall(Vector2(-6, height_px * 0.5), Vector2(12, height_px))
	_add_boundary_wall(Vector2(width_px + 6, height_px * 0.5), Vector2(12, height_px))


func _build_player() -> void:
	var player = OverworldScript.PlayerCharacter.new()
	player.appearance_scale = PLAYER_SCALE
	var appearance = TrainerCosmeticCatalog.create_default_appearance(
		Callable(self, "_make_pixel_texture")
	)
	if appearance != null and appearance.validate():
		player.set_appearance(appearance)
	else:
		push_warning("Could not load the PixelLab player appearance for the procedural route test.")
	player.position = _tile_center(_layout["house_door"])
	player.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	_objects_layer.add_child(player)
	_player = player

	var camera := Camera2D.new()
	camera.position_smoothing_enabled = false
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = _map_size.x * TILE_SIZE
	camera.limit_bottom = _map_size.y * TILE_SIZE
	camera.zoom = Vector2.ONE * CAMERA_ZOOM
	player.add_child(camera)
	camera.make_current()
	player.reset_physics_interpolation()


func _make_pixel_texture(image: Image) -> ImageTexture:
	if image == null or image.is_empty():
		return null
	var key := "%dx%d:%s" % [image.get_width(), image.get_height(), image.get_data().hex_encode()]
	if _texture_cache.has(key):
		return _texture_cache[key] as ImageTexture
	var texture := ImageTexture.create_from_image(image)
	_texture_cache[key] = texture
	return texture


func _make_looping_sprite_frames(
	sheet: Texture2D,
	frame_size: Vector2i,
	frame_count: int,
	frames_per_second: float
) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", frames_per_second)
	frames.set_animation_loop("idle", true)
	for frame_index in range(frame_count):
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = sheet
		atlas_frame.region = Rect2(
			float(frame_index * frame_size.x),
			0.0,
			float(frame_size.x),
			float(frame_size.y)
		)
		frames.add_frame("idle", atlas_frame)
	return frames


func _tile_center(tile: Vector2i) -> Vector2:
	return Vector2(
		(float(tile.x) + 0.5) * TILE_SIZE,
		(float(tile.y) + 0.5) * TILE_SIZE
	)


func _add_collision(
	body: StaticBody2D,
	local_position: Vector2,
	collision_size: Vector2
) -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = collision_size
	collision.shape = shape
	collision.position = local_position
	body.add_child(collision)


func _add_boundary_wall(wall_position: Vector2, wall_size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.position = wall_position
	_add_collision(wall, Vector2.ZERO, wall_size)
	_world_root.add_child(wall)


func _update_status() -> void:
	var validation: Dictionary = _layout.get("validation", {})
	var metrics: Dictionary = validation.get("metrics", {})
	var is_valid := bool(validation.get("valid", false))
	_status_label.text = (
		"LAYOUT VALID  |  seed %d  |  attempt %d"
		% [int(_layout.get("seed", 0)), int(_layout.get("seed_attempt", 0)) + 1]
		if is_valid else
		"LAYOUT NEEDS REVIEW  |  seed %d"
		% int(_layout.get("seed", 0))
	)
	_status_label.add_theme_color_override(
		"font_color",
		Color(0.64, 0.94, 0.66, 1.0) if is_valid else Color(1.0, 0.70, 0.48, 1.0)
	)
	_metrics_label.text = (
		"Paths: %d   Forest: %d   Pond: %d tiles   Grass patches: %d   Trainers: %d\n"
		+ "WASD / arrows: move   R: random seed   F5: regenerate   Esc: Field Camp"
	) % [
		int(metrics.get("path_tiles", 0)),
		int(metrics.get("forest_tiles", 0)),
		int(metrics.get("water_tiles", 0)),
		int(metrics.get("tall_grass_patch_count", 0)),
		int(metrics.get("trainer_count", 0))
	]
	_seed_input.value = int(_layout.get("seed", DEFAULT_SEED))
