extends Control

signal exit_requested

const VIEWPORT_SIZE := Vector2i(1920, 1080)
const TILE_SIZE := 16
const CAMERA_ZOOM := 4.0
const PLAYER_SCALE := 0.5
const DEFAULT_SEED := 164208


const TOWN_BUILDING_TEXTURES := {
	"orchard": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/house_small_red.png"),
	"farmstead": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/barn.png"),
	"market": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/shop_bakery.png"),
	"lakeside": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/house_small_blue.png"),
	"woodland": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/inn.png"),
	"garden": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/chapel.png")
}
const TOWN_TREE_PALETTES := {
	"orchard": [
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_apple.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_round_blossom.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak_small.png")
	],
	"farm": [
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_apple.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak_small.png")
	],
	"market": [
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_round_blossom.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak_small.png")
	],
	"lakeside": [
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak_small.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_round_blossom.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_apple.png")
	],
	"woodland": [
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_pine.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_pine_large.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak_large.png")
	],
	"garden": [
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_round_blossom.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_apple.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak.png")
	]
}
const TOWN_TREE_PROP_TEXTURES := {
	"town_tree_apple": preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_apple.png"),
	"town_tree_oak": preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak_small.png"),
	"town_tree_pine": preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_pine.png"),
	"town_tree_blossom": preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_round_blossom.png")
}
const TOWN_PROP_TEXTURES := {
	"bush_berries": preload("res://Assets/Tilesets/FreeStarterVillage/nature/bush_berries.png"),
	"beehive": preload("res://Assets/Tilesets/FreeStarterVillage/props/beehive.png"),
	"barrel_apples": preload("res://Assets/Tilesets/FreeStarterVillage/props/barrel_apples.png"),
	"flowers_red": preload("res://Assets/Tilesets/FreeStarterVillage/nature/flowers_red.png"),
	"hay_bale": preload("res://Assets/Tilesets/FreeStarterVillage/props/hay_bale.png"),
	"scarecrow": preload("res://Assets/Tilesets/FreeStarterVillage/props/scarecrow.png"),
	"wheelbarrow": preload("res://Assets/Tilesets/FreeStarterVillage/props/wheelbarrow.png"),
	"sack_grain": preload("res://Assets/Tilesets/FreeStarterVillage/props/sack_grain.png"),
	"water_trough": preload("res://Assets/Tilesets/FreeStarterVillage/props/water_trough.png"),
	"market_stall_bread": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/market_stall_bread.png"),
	"market_stall_fruit": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/market_stall_fruit.png"),
	"market_stall_green": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/market_stall_green.png"),
	"cart": preload("res://Assets/Tilesets/FreeStarterVillage/props/cart.png"),
	"crate": preload("res://Assets/Tilesets/FreeStarterVillage/props/crate.png"),
	"barrel": preload("res://Assets/Tilesets/FreeStarterVillage/props/barrel.png"),
	"flower_pot_red": preload("res://Assets/Tilesets/FreeStarterVillage/props/flower_pot_red.png"),
	"notice_board": preload("res://Assets/Tilesets/FreeStarterVillage/props/notice_board.png"),
	"reeds": preload("res://Assets/Tilesets/FreeStarterVillage/nature/reeds.png"),
	"rock_mossy": preload("res://Assets/Tilesets/FreeStarterVillage/nature/rock_mossy.png"),
	"barrel_water": preload("res://Assets/Tilesets/FreeStarterVillage/props/barrel_water.png"),
	"bucket": preload("res://Assets/Tilesets/FreeStarterVillage/props/bucket.png"),
	"mushrooms_brown": preload("res://Assets/Tilesets/FreeStarterVillage/nature/mushrooms_brown.png"),
	"mushrooms_red": preload("res://Assets/Tilesets/FreeStarterVillage/nature/mushrooms_red.png"),
	"log_pile": preload("res://Assets/Tilesets/FreeStarterVillage/nature/log_pile.png"),
	"stump": preload("res://Assets/Tilesets/FreeStarterVillage/nature/stump.png"),
	"rose_arch": preload("res://Assets/Tilesets/FreeStarterVillage/props/rose_arch.png"),
	"flower_pot_yellow": preload("res://Assets/Tilesets/FreeStarterVillage/props/flower_pot_yellow.png"),
	"flowers_white_yellow": preload("res://Assets/Tilesets/FreeStarterVillage/nature/flowers_white_yellow.png"),
	"well": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/well.png")
}

const TownGenerator = preload("res://Scripts/World/TownGenerator.gd")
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
	title.text = "TOWN GENERATOR"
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
	_status_label.text = "Building town..."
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
	_layout = TownGenerator.generate_layout(config)
	_map_size = Vector2i(int(_layout["width"]), int(_layout["height"]))
	_rebuild_world()
	_update_status()


func _rebuild_world() -> void:
	if is_instance_valid(_world_root):
		_sub_viewport.remove_child(_world_root)
		_world_root.queue_free()

	_world_root = Node2D.new()
	_world_root.name = "GeneratedTownWorld"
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

	if not TownGenerator.apply_terrain_layers(_layout, _ground_layer, _terrain_layer):
		push_error("Could not render the generated town terrain.")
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
	_build_main_building()
	_build_props()
	_build_pond_decorations()
	_build_water_collision()
	_build_forest_collision()
	_build_map_boundary()
	_build_player()


func _build_forest() -> void:
	var positions: Array = _layout.get("forest_tree_positions", [])
	var town_style: Dictionary = _layout.get("town_style", {})
	var palette_id := str(town_style.get("tree_palette", "market"))
	var textures: Array = TOWN_TREE_PALETTES.get(palette_id, OverworldScript.VILLAGE_TREE_TEXTURES)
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


func _build_main_building() -> void:
	var house: Dictionary = _layout.get("house", {})
	if house.is_empty():
		return
	var rect: Rect2i = house["rect"]
	var anchor := Vector2(
		(float(rect.position.x) + float(rect.size.x) * 0.5) * TILE_SIZE,
		float(rect.end.y) * TILE_SIZE
	)
	var building := StaticBody2D.new()
	building.name = "TownLandmark"
	building.position = anchor
	building.z_index = clampi(roundi(anchor.y), 0, 4095)

	var town_style: Dictionary = _layout.get("town_style", {})
	var style_id := str(town_style.get("id", "orchard"))
	var building_texture: Texture2D = TOWN_BUILDING_TEXTURES.get(
		style_id, OverworldScript.VILLAGE_HOUSE_TEXTURE
	)
	var sprite := Sprite2D.new()
	sprite.texture = building_texture
	sprite.centered = false
	sprite.position = Vector2(
		-float(building_texture.get_width()) * 0.5,
		-float(building_texture.get_height())
	)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	building.add_child(sprite)

	# The main building gets a wide rear wall but leaves the doorway approach open.
	var collision_width := minf(float(building_texture.get_width()) - 12.0, 62.0)
	_add_collision(building, Vector2(0, -24), Vector2(collision_width, 12))
	_add_collision(building, Vector2(-collision_width * 0.5 + 3.0, -8), Vector2(8, 16))
	_add_collision(building, Vector2(collision_width * 0.5 - 3.0, -8), Vector2(8, 16))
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
			_:
				if str(prop.get("type", "")).begins_with("town_tree_"):
					_add_town_tree(tile, str(prop.get("type", "")))
				elif TOWN_PROP_TEXTURES.has(prop_type):
					_add_town_theme_prop(tile, prop_type)
				elif prop_type == "bush":
					_add_simple_prop(tile, OverworldScript.VILLAGE_BUSH_TEXTURE, Vector2(0, -8))
				elif prop_type == "rock":
					_add_collidable_prop(
						tile, OverworldScript.VILLAGE_ROCK_TEXTURE, Vector2(0, -6),
						Vector2(10, 6), Vector2.ZERO
					)
				elif prop_type == "flower_cluster":
					_add_simple_prop(
						tile, OverworldScript.VILLAGE_FLOWERS_TEXTURE, Vector2(0, -7),
						posmod(tile.x + tile.y, 2) == 0
					)
				elif prop_type == "bench":
					_add_collidable_prop(
						tile, OverworldScript.VILLAGE_BENCH_TEXTURE, Vector2(0, -8),
						Vector2(28, 5), Vector2(0, 2)
					)
				elif prop_type == "signpost":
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


func _add_town_tree(tile: Vector2i, prop_type: String) -> void:
	var texture_value: Variant = TOWN_TREE_PROP_TEXTURES.get(prop_type)
	if not texture_value is Texture2D:
		return
	var tree := StaticBody2D.new()
	tree.position = _tile_center(tile)
	tree.z_index = clampi(roundi(tree.position.y), 0, 4095)
	var sprite := Sprite2D.new()
	sprite.texture = texture_value as Texture2D
	sprite.position.y = -float(sprite.texture.get_height()) * 0.5
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tree.add_child(sprite)
	_add_collision(tree, Vector2(0, -3), Vector2(12, 7))
	_objects_layer.add_child(tree)


func _add_town_theme_prop(tile: Vector2i, prop_type: String) -> void:
	var texture_value: Variant = TOWN_PROP_TEXTURES.get(prop_type)
	if not texture_value is Texture2D:
		return
	var texture := texture_value as Texture2D
	var prop := StaticBody2D.new()
	prop.position = _tile_center(tile)
	prop.z_index = clampi(roundi(prop.position.y), 0, 4095)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	# Align the artwork's bottom edge to the same 16px ground anchor.
	sprite.position.y = -maxf(0.0, float(texture.get_height() - TILE_SIZE) * 0.5)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.add_child(sprite)
	if texture.get_width() > TILE_SIZE or texture.get_height() > TILE_SIZE:
		var collision_width := minf(float(texture.get_width()) - 4.0, 18.0)
		_add_collision(prop, Vector2(0, 3), Vector2(collision_width, 8))
	_objects_layer.add_child(prop)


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


func _build_tall_grass() -> void:
	var grass_shader := Shader.new()
	grass_shader.code = "shader_type canvas_item;\nvoid fragment() {\nvec4 texel = texture(TEXTURE, UV);\nfloat luminance = dot(texel.rgb, vec3(0.2126, 0.7152, 0.0722));\nfloat shadow_mask = (1.0 - smoothstep(0.035, 0.24, luminance)) * texel.a;\nvec3 forest_green = vec3(0.055, 0.19, 0.075);\ntexel.rgb = mix(texel.rgb, forest_green, shadow_mask * 0.9);\nCOLOR = texel * COLOR;\n}\n"
	var material := ShaderMaterial.new()
	material.shader = grass_shader
	var textures: Array = OverworldScript.VILLAGE_TALL_GRASS_TEXTURES
	for y in range(_map_size.y):
		for x in range(_map_size.x):
			if str(_layout["cells"][y][x]) != TownGenerator.TALL_GRASS:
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
			if str(_layout["cells"][y][x]) != TownGenerator.WATER:
				x += 1
				continue
			var run_start := x
			while x < _map_size.x and str(_layout["cells"][y][x]) == TownGenerator.WATER:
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
			if str(_layout["cells"][y][x]) != TownGenerator.FOREST:
				x += 1
				continue
			var run_start := x
			while x < _map_size.x and str(_layout["cells"][y][x]) == TownGenerator.FOREST:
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
		push_warning("Could not load the PixelLab player appearance for the town generator.")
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
	var town_style: Dictionary = _layout.get("town_style", {})
	var town_name := str(town_style.get("display_name", "Unnamed Town"))
	_status_label.text = (
		"%s  |  TOWN VALID  |  seed %d  |  attempt %d"
		% [town_name, int(_layout.get("seed", 0)), int(_layout.get("seed_attempt", 0)) + 1]
		if is_valid else
		"%s  |  TOWN NEEDS REVIEW  |  seed %d"
		% [town_name, int(_layout.get("seed", 0))]
	)
	_status_label.add_theme_color_override(
		"font_color",
		Color(0.64, 0.94, 0.66, 1.0) if is_valid else Color(1.0, 0.70, 0.48, 1.0)
	)
	_metrics_label.text = (
		"Roads: %d   Forest: %d   Pond: %d tiles   Grass zones: %d   NPC slots: %d   Local features: %d\n"
		+ "WASD / arrows: move   R: random seed   F5: regenerate   Esc: Field Camp"
	) % [
		int(metrics.get("path_tiles", 0)),
		int(metrics.get("forest_tiles", 0)),
		int(metrics.get("water_tiles", 0)),
		int(metrics.get("tall_grass_patch_count", 0)),
		int(metrics.get("trainer_count", 0)),
		int(_layout.get("town_feature_prop_count", 0))
	]
	_seed_input.value = int(_layout.get("seed", DEFAULT_SEED))
