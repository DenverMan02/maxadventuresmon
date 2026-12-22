extends Node2D

signal exit_requested

const TILE_SIZE := 48
const MAP_WIDTH := 64
const MAP_HEIGHT := 44
const MAP_PIXEL_SIZE := Vector2(MAP_WIDTH * TILE_SIZE, MAP_HEIGHT * TILE_SIZE)
const FONT_PIXEL = preload("res://Fonts/power clear.ttf")
const FONT_PIXEL_BOLD = preload("res://Fonts/power clear bold.ttf")

const TREE_POSITIONS := [
	Vector2i(4, 5), Vector2i(8, 4), Vector2i(13, 5), Vector2i(19, 4),
	Vector2i(25, 4), Vector2i(39, 4), Vector2i(46, 5), Vector2i(53, 4),
	Vector2i(59, 6), Vector2i(5, 12), Vector2i(20, 12), Vector2i(21, 18),
	Vector2i(7, 20), Vector2i(8, 27), Vector2i(19, 28), Vector2i(21, 34),
	Vector2i(39, 28), Vector2i(40, 33), Vector2i(55, 29), Vector2i(58, 35),
	Vector2i(5, 38), Vector2i(12, 40), Vector2i(19, 41), Vector2i(27, 41),
	Vector2i(37, 41), Vector2i(46, 40), Vector2i(54, 41), Vector2i(60, 39),
	Vector2i(42, 9), Vector2i(55, 10), Vector2i(57, 18), Vector2i(40, 24)
]


class PlayerCharacter extends CharacterBody2D:
	const MOVE_SPEED := 205.0

	var facing := Vector2.DOWN
	var _walk_clock := 0.0

	func _ready() -> void:
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(22, 16)
		collision.shape = shape
		collision.position = Vector2(0, 8)
		add_child(collision)

	func _physics_process(delta: float) -> void:
		var horizontal := (
			Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
		)
		var vertical := (
			Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
		)
		if Input.is_key_pressed(KEY_A):
			horizontal = -1.0
		elif Input.is_key_pressed(KEY_D):
			horizontal = 1.0
		if Input.is_key_pressed(KEY_W):
			vertical = -1.0
		elif Input.is_key_pressed(KEY_S):
			vertical = 1.0

		var direction := Vector2.ZERO
		if absf(horizontal) > 0.1 or absf(vertical) > 0.1:
			# Keep classic four-direction movement instead of diagonal walking.
			if absf(horizontal) > absf(vertical):
				direction = Vector2(signf(horizontal), 0.0)
			else:
				direction = Vector2(0.0, signf(vertical))

		if direction != Vector2.ZERO:
			facing = direction
			velocity = direction * MOVE_SPEED
			_walk_clock += delta
		else:
			velocity = Vector2.ZERO
			_walk_clock = 0.0

		move_and_slide()
		z_index = clampi(roundi(global_position.y), 0, 4095)
		queue_redraw()

	func _draw() -> void:
		var step := 0
		if velocity.length_squared() > 1.0:
			step = int(floor(_walk_clock * 9.0)) % 2

		# Ground shadow and shoes.
		draw_rect(Rect2(-13, 15, 26, 7), Color(0.05, 0.13, 0.08, 0.28))
		draw_rect(Rect2(-10, 10 + step, 8, 7), Color(0.20, 0.16, 0.13, 1.0))
		draw_rect(Rect2(2, 10 + (1 - step), 8, 7), Color(0.20, 0.16, 0.13, 1.0))
		draw_rect(Rect2(-9, 7 + step, 7, 5), Color(0.83, 0.82, 0.72, 1.0))
		draw_rect(Rect2(2, 7 + (1 - step), 7, 5), Color(0.83, 0.82, 0.72, 1.0))

		# Trousers and jacket.
		draw_rect(Rect2(-9, -1, 18, 13), Color(0.13, 0.22, 0.32, 1.0))
		draw_rect(Rect2(-12, -8, 24, 16), Color(0.16, 0.43, 0.31, 1.0))
		draw_rect(Rect2(-12, -5, 4, 11), Color(0.12, 0.34, 0.25, 1.0))
		draw_rect(Rect2(8, -5, 4, 11), Color(0.12, 0.34, 0.25, 1.0))
		draw_rect(Rect2(-2, -7, 4, 13), Color(0.88, 0.81, 0.60, 1.0))

		# Head and hair.
		draw_rect(Rect2(-9, -27, 18, 20), Color(0.24, 0.15, 0.11, 1.0))
		draw_rect(Rect2(-7, -25, 14, 16), Color(0.86, 0.62, 0.43, 1.0))
		if facing == Vector2.UP:
			draw_rect(Rect2(-8, -26, 16, 18), Color(0.20, 0.12, 0.09, 1.0))
			draw_rect(Rect2(-8, -29, 16, 6), Color(0.18, 0.22, 0.30, 1.0))
		else:
			draw_rect(Rect2(-10, -30, 20, 8), Color(0.75, 0.22, 0.18, 1.0))
			draw_rect(Rect2(-6, -33, 12, 4), Color(0.86, 0.31, 0.23, 1.0))
			draw_rect(Rect2(-4, -21, 8, 3), Color(0.20, 0.12, 0.09, 1.0))

		# Face details shift with the direction the trainer is facing.
		if facing == Vector2.DOWN:
			draw_rect(Rect2(-5, -16, 2, 2), Color(0.12, 0.13, 0.15, 1.0))
			draw_rect(Rect2(3, -16, 2, 2), Color(0.12, 0.13, 0.15, 1.0))
		elif facing == Vector2.LEFT:
			draw_rect(Rect2(-7, -17, 2, 3), Color(0.12, 0.13, 0.15, 1.0))
		elif facing == Vector2.RIGHT:
			draw_rect(Rect2(5, -17, 2, 3), Color(0.12, 0.13, 0.15, 1.0))


class TreeProp extends StaticBody2D:
	func _ready() -> void:
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(28, 18)
		collision.shape = shape
		collision.position = Vector2(0, 15)
		add_child(collision)

	func _draw() -> void:
		draw_rect(Rect2(-24, 15, 48, 11), Color(0.05, 0.15, 0.08, 0.28))
		draw_rect(Rect2(-7, -1, 14, 28), Color(0.34, 0.20, 0.10, 1.0))
		draw_rect(Rect2(-21, -34, 42, 34), Color(0.04, 0.24, 0.13, 1.0))
		draw_rect(Rect2(-27, -26, 54, 25), Color(0.07, 0.34, 0.17, 1.0))
		draw_rect(Rect2(-20, -43, 40, 24), Color(0.10, 0.43, 0.20, 1.0))
		draw_rect(Rect2(-12, -49, 24, 12), Color(0.16, 0.52, 0.24, 1.0))
		draw_rect(Rect2(-19, -28, 9, 8), Color(0.20, 0.60, 0.27, 1.0))
		draw_rect(Rect2(8, -18, 8, 7), Color(0.13, 0.49, 0.21, 1.0))


class CabinProp extends StaticBody2D:
	func _ready() -> void:
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(300, 148)
		collision.shape = shape
		collision.position = Vector2(0, -48)
		add_child(collision)

	func _draw() -> void:
		draw_rect(Rect2(-185, -58, 370, 130), Color(0.05, 0.14, 0.08, 0.20))
		draw_rect(Rect2(-166, -100, 332, 156), Color(0.77, 0.69, 0.48, 1.0))
		draw_rect(Rect2(-174, -111, 348, 20), Color(0.93, 0.84, 0.61, 1.0))
		var roof := PackedVector2Array([
			Vector2(-190, -104), Vector2(0, -190), Vector2(190, -104),
			Vector2(174, -14), Vector2(-174, -14)
		])
		draw_colored_polygon(roof, Color(0.38, 0.17, 0.13, 1.0))
		draw_rect(Rect2(-150, -95, 300, 12), Color(0.53, 0.25, 0.17, 1.0))
		draw_rect(Rect2(-111, -74, 48, 42), Color(0.23, 0.44, 0.52, 1.0))
		draw_rect(Rect2(63, -74, 48, 42), Color(0.23, 0.44, 0.52, 1.0))
		draw_rect(Rect2(-18, -22, 36, 78), Color(0.28, 0.17, 0.11, 1.0))
		draw_rect(Rect2(-12, -15, 24, 28), Color(0.73, 0.83, 0.68, 1.0))


class SignProp extends StaticBody2D:
	func _ready() -> void:
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(20, 18)
		collision.shape = shape
		collision.position = Vector2(0, 9)
		add_child(collision)

	func _draw() -> void:
		draw_rect(Rect2(-4, -2, 8, 30), Color(0.35, 0.20, 0.11, 1.0))
		draw_rect(Rect2(-22, -23, 44, 24), Color(0.40, 0.24, 0.12, 1.0))
		draw_rect(Rect2(-18, -19, 36, 16), Color(0.86, 0.75, 0.49, 1.0))
		draw_rect(Rect2(-13, -14, 26, 2), Color(0.42, 0.27, 0.15, 1.0))
		draw_rect(Rect2(-8, -9, 16, 2), Color(0.42, 0.27, 0.15, 1.0))


var starter_name := ""
var _tiles: Array = []
var _player: PlayerCharacter
var _sign_position := Vector2.ZERO
var _notice_panel: PanelContainer
var _notice_label: Label


func _ready() -> void:
	_build_terrain()
	_build_props()
	_build_player()
	_build_hud()
	queue_redraw()


func _build_terrain() -> void:
	_tiles.clear()
	for y in range(MAP_HEIGHT):
		var row: Array[String] = []
		for x in range(MAP_WIDTH):
			row.append("grass")
		_tiles.append(row)

	# A sandy edge frames the pond; a matching physics body blocks the water.
	_paint_rect(Rect2i(41, 10, 15, 15), "sand")
	_paint_rect(Rect2i(43, 12, 11, 11), "water")

	# Tall grass grows north of the main path.
	_paint_rect(Rect2i(22, 7, 19, 12), "tall_grass")

	# The main path crosses the area and leads north through the grass.
	_paint_rect(Rect2i(30, 7, 4, 37), "path")
	_paint_rect(Rect2i(10, 30, 45, 3), "path")
	_paint_rect(Rect2i(14, 24, 3, 8), "path")

	# Shoreline path connects to the pond lookout.
	_paint_rect(Rect2i(34, 20, 9, 2), "path")


func _paint_rect(area: Rect2i, tile_type: String) -> void:
	for y in range(area.position.y, area.position.y + area.size.y):
		for x in range(area.position.x, area.position.x + area.size.x):
			_set_tile(x, y, tile_type)


func _set_tile(x: int, y: int, tile_type: String) -> void:
	if x < 0 or y < 0 or x >= MAP_WIDTH or y >= MAP_HEIGHT:
		return
	var row: Array = _tiles[y]
	row[x] = tile_type


func get_tile_type(tile: Vector2i) -> String:
	if tile.x < 0 or tile.y < 0 or tile.x >= MAP_WIDTH or tile.y >= MAP_HEIGHT:
		return "blocked"
	var row: Array = _tiles[tile.y]
	return str(row[tile.x])


func is_ground_walkable(tile: Vector2i) -> bool:
	return ["grass", "path", "tall_grass", "sand"].has(get_tile_type(tile))


func _draw() -> void:
	for y in range(MAP_HEIGHT):
		var row: Array = _tiles[y]
		for x in range(MAP_WIDTH):
			var tile_type := str(row[x])
			var tile_rect := Rect2(x * TILE_SIZE, y * TILE_SIZE, TILE_SIZE + 1, TILE_SIZE + 1)
			var pattern := posmod(x * 17 + y * 29, 11)

			match tile_type:
				"path":
					draw_rect(tile_rect, Color(0.69, 0.53, 0.32, 1.0))
					if pattern < 3:
						draw_rect(
							Rect2(x * TILE_SIZE + 9 + pattern * 7, y * TILE_SIZE + 13, 4, 3),
							Color(0.78, 0.62, 0.39, 1.0)
						)
					if pattern == 7:
						draw_rect(
							Rect2(x * TILE_SIZE + 30, y * TILE_SIZE + 34, 3, 3),
							Color(0.53, 0.39, 0.25, 1.0)
						)
				"sand":
					draw_rect(tile_rect, Color(0.78, 0.70, 0.49, 1.0))
					if pattern < 3:
						draw_rect(
							Rect2(x * TILE_SIZE + 12, y * TILE_SIZE + 20, 3, 3),
							Color(0.88, 0.79, 0.56, 1.0)
						)
				"water":
					draw_rect(tile_rect, Color(0.20, 0.48, 0.62, 1.0))
					if pattern < 4:
						draw_rect(
							Rect2(x * TILE_SIZE + 8, y * TILE_SIZE + 17 + pattern * 3, 19, 3),
							Color(0.38, 0.70, 0.77, 0.9)
						)
					elif pattern == 8:
						draw_rect(
							Rect2(x * TILE_SIZE + 31, y * TILE_SIZE + 9, 7, 3),
							Color(0.58, 0.81, 0.78, 0.8)
						)
				"tall_grass":
					draw_rect(tile_rect, Color(0.22, 0.48, 0.22, 1.0))
					draw_rect(
						Rect2(x * TILE_SIZE + 4, y * TILE_SIZE + 8, 40, 35),
						Color(0.18, 0.42, 0.19, 1.0)
					)
					for blade in range(4):
						var blade_x := x * TILE_SIZE + 7 + blade * 10
						var blade_y := y * TILE_SIZE + 13 + posmod(pattern + blade * 3, 15)
						draw_line(
							Vector2(blade_x, blade_y + 11),
							Vector2(blade_x + 3, blade_y),
							Color(0.48, 0.69, 0.27, 1.0),
							3.0
						)
				_:
					var grass_color := Color(0.27, 0.52, 0.27, 1.0)
					if pattern < 3:
						grass_color = Color(0.29, 0.55, 0.29, 1.0)
					elif pattern > 8:
						grass_color = Color(0.24, 0.48, 0.25, 1.0)
					draw_rect(tile_rect, grass_color)
					if pattern == 4 or pattern == 9:
						draw_rect(
							Rect2(x * TILE_SIZE + 13, y * TILE_SIZE + 18, 3, 3),
							Color(0.39, 0.62, 0.30, 1.0)
						)

			if tile_type == "grass" and pattern == 2:
				draw_rect(
					Rect2(x * TILE_SIZE + 32, y * TILE_SIZE + 27, 3, 3),
					Color(0.88, 0.76, 0.49, 1.0)
				)


func _build_props() -> void:
	for tree_tile in TREE_POSITIONS:
		var tree := TreeProp.new()
		tree.position = Vector2(
			(float(tree_tile.x) + 0.5) * TILE_SIZE,
			(float(tree_tile.y) + 0.5) * TILE_SIZE
		)
		tree.z_index = clampi(roundi(tree.position.y), 0, 4095)
		add_child(tree)

	var cabin := CabinProp.new()
	cabin.position = Vector2(13.5 * TILE_SIZE, 22.5 * TILE_SIZE)
	cabin.z_index = clampi(roundi(cabin.position.y), 0, 4095)
	add_child(cabin)

	var sign := SignProp.new()
	_sign_position = Vector2(36.5 * TILE_SIZE, 31.0 * TILE_SIZE)
	sign.position = _sign_position
	sign.z_index = clampi(roundi(sign.position.y), 0, 4095)
	add_child(sign)

	# The pond is a solid obstacle even though its sandy shore is walkable.
	_add_boundary_wall(
		Vector2(48.5 * TILE_SIZE, 17.5 * TILE_SIZE),
		Vector2(11.0 * TILE_SIZE, 11.0 * TILE_SIZE)
	)

	# Invisible boundary colliders keep the player inside the authored map.
	_add_boundary_wall(
		Vector2(MAP_PIXEL_SIZE.x * 0.5, -12),
		Vector2(MAP_PIXEL_SIZE.x, 24)
	)
	_add_boundary_wall(
		Vector2(MAP_PIXEL_SIZE.x * 0.5, MAP_PIXEL_SIZE.y + 12),
		Vector2(MAP_PIXEL_SIZE.x, 24)
	)
	_add_boundary_wall(
		Vector2(-12, MAP_PIXEL_SIZE.y * 0.5),
		Vector2(24, MAP_PIXEL_SIZE.y)
	)
	_add_boundary_wall(
		Vector2(MAP_PIXEL_SIZE.x + 12, MAP_PIXEL_SIZE.y * 0.5),
		Vector2(24, MAP_PIXEL_SIZE.y)
	)


func _add_boundary_wall(wall_position: Vector2, wall_size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.position = wall_position
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = wall_size
	collision.shape = shape
	wall.add_child(collision)
	add_child(wall)


func _build_player() -> void:
	_player = PlayerCharacter.new()
	_player.position = Vector2(32.0 * TILE_SIZE, 31.5 * TILE_SIZE)
	_player.z_index = clampi(roundi(_player.position.y), 0, 4095)

	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(MAP_PIXEL_SIZE.x)
	camera.limit_bottom = int(MAP_PIXEL_SIZE.y)
	add_child(_player)
	_player.add_child(camera)
	camera.make_current()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var hud_root := Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(hud_root)

	var info_panel := PanelContainer.new()
	info_panel.position = Vector2(28, 24)
	info_panel.custom_minimum_size = Vector2(410, 106)
	info_panel.add_theme_stylebox_override(
		"panel",
		_make_hud_style(Color(0.055, 0.12, 0.085, 0.94), Color(0.57, 0.72, 0.47, 1.0))
	)
	hud_root.add_child(info_panel)

	var info_column := VBoxContainer.new()
	info_column.add_theme_constant_override("separation", 2)
	info_panel.add_child(info_column)

	var area_label := Label.new()
	area_label.text = "ROUTE 1"
	area_label.add_theme_font_override("font", FONT_PIXEL_BOLD)
	area_label.add_theme_font_size_override("font_size", 26)
	area_label.add_theme_color_override("font_color", Color(0.91, 0.95, 0.80, 1.0))
	info_column.add_child(area_label)

	var starter_label := Label.new()
	starter_label.text = "%s is ready to explore." % starter_name
	starter_label.add_theme_font_override("font", FONT_PIXEL)
	starter_label.add_theme_font_size_override("font_size", 17)
	starter_label.add_theme_color_override("font_color", Color(0.77, 0.86, 0.72, 1.0))
	info_column.add_child(starter_label)

	var exit_button := Button.new()
	exit_button.text = "Field Camp"
	exit_button.position = Vector2(1640, 28)
	exit_button.custom_minimum_size = Vector2(240, 62)
	exit_button.focus_mode = Control.FOCUS_ALL
	exit_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	exit_button.add_to_group("game_navigation_primary")
	exit_button.add_theme_font_override("font", FONT_PIXEL_BOLD)
	exit_button.add_theme_font_size_override("font_size", 20)
	exit_button.add_theme_color_override("font_color", Color(0.91, 0.95, 0.80, 1.0))
	exit_button.add_theme_stylebox_override(
		"normal",
		_make_hud_style(Color(0.055, 0.12, 0.085, 0.94), Color(0.57, 0.72, 0.47, 1.0))
	)
	exit_button.add_theme_stylebox_override(
		"hover",
		_make_hud_style(Color(0.10, 0.20, 0.12, 0.98), Color(0.78, 0.88, 0.61, 1.0))
	)
	exit_button.pressed.connect(_on_exit_pressed)
	hud_root.add_child(exit_button)
	exit_button.grab_focus()

	_notice_panel = PanelContainer.new()
	_notice_panel.anchor_left = 0.24
	_notice_panel.anchor_right = 0.76
	_notice_panel.anchor_top = 0.78
	_notice_panel.anchor_bottom = 0.94
	_notice_panel.add_theme_stylebox_override(
		"panel",
		_make_hud_style(Color(0.055, 0.12, 0.085, 0.96), Color(0.57, 0.72, 0.47, 1.0))
	)
	_notice_panel.visible = false
	hud_root.add_child(_notice_panel)

	_notice_label = Label.new()
	_notice_label.text = "ROUTE 1\nA quiet trail through the grasslands."
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice_label.add_theme_font_override("font", FONT_PIXEL)
	_notice_label.add_theme_font_size_override("font_size", 21)
	_notice_label.add_theme_color_override("font_color", Color(0.91, 0.95, 0.80, 1.0))
	_notice_panel.add_child(_notice_label)


func _make_hud_style(background_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	style.set_content_margin_all(14.0)
	return style


func _on_exit_pressed() -> void:
	exit_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode != KEY_E and key_event.keycode != KEY_ENTER:
		return

	if _notice_panel != null and _notice_panel.visible:
		_notice_panel.visible = false
	elif _player != null and _player.global_position.distance_to(_sign_position) <= 112.0:
		_notice_panel.visible = true

	get_viewport().set_input_as_handled()
