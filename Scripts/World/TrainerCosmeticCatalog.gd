extends RefCounted
class_name TrainerCosmeticCatalog

const LayerScript = preload("res://Scripts/World/TrainerCosmeticLayer.gd")
const AppearanceScript = preload("res://Scripts/World/TrainerAppearance.gd")
const CANVAS_SIZE := Vector2i(48, 64)
const DIRECTIONS := ["front", "back", "side"]
const ANIMATIONS := ["idle", "step_left", "step_right"]
const DEFAULT_LOADOUT_IDS := [
	&"base_body",
	&"backpack_small",
	&"pants_navy",
	&"boots_brown",
	&"jacket_blue",
	&"hair_brown",
	&"cap_red"
]

# These are deliberately restrained, layered pixel-art ramps. Edges are painted
# by each garment instead of being generated as one thick silhouette outline.
const P := {
	"ink": Color("#263342"),
	"ink_soft": Color("#3B4652"),
	"skin": Color("#E9B58D"),
	"skin_light": Color("#FFD5A6"),
	"skin_shadow": Color("#BB795F"),
	"skin_deep": Color("#965A4F"),
	"hair": Color("#39282A"),
	"hair_light": Color("#765044"),
	"hair_dark": Color("#251E25"),
	"cap": Color("#C9424B"),
	"cap_light": Color("#F4776A"),
	"cap_dark": Color("#8F303C"),
	"cap_seam": Color("#F3A08A"),
	"blue": Color("#287DA6"),
	"blue_light": Color("#78C3D0"),
	"blue_mid": Color("#3D9AB5"),
	"blue_dark": Color("#1B526F"),
	"blue_deep": Color("#163E58"),
	"zip": Color("#F0CB79"),
	"shirt": Color("#E8E4D6"),
	"pants": Color("#2C405D"),
	"pants_light": Color("#627D9A"),
	"pants_dark": Color("#1D2C43"),
	"pants_seam": Color("#8FA1AE"),
	"boot": Color("#68412F"),
	"boot_light": Color("#B9794D"),
	"boot_high": Color("#DCA16C"),
	"boot_dark": Color("#3F2B29"),
	"bag": Color("#A85D3B"),
	"bag_light": Color("#D68A52"),
	"bag_dark": Color("#713D32"),
	"bag_gold": Color("#E2B66E"),
	"hood": Color("#983E51"),
	"hood_light": Color("#CF6971"),
	"hood_dark": Color("#602F42"),
	"eye": Color("#272C36")
}

const COSMETICS := {
	"base_body": {"slot": "base", "name": "Base body", "draw_order": 10, "animated": false},
	"hair_brown": {"slot": "hair", "name": "Dark brown hair", "draw_order": 50, "animated": false},
	"cap_red": {"slot": "hat", "name": "Red adventure cap", "draw_order": 60, "animated": false},
	"beanie_blue": {"slot": "hat", "name": "Blue knit beanie", "draw_order": 60, "animated": false},
	"jacket_blue": {"slot": "top", "name": "Blue adventure jacket", "draw_order": 30, "animated": true},
	"hoodie_red": {"slot": "top", "name": "Red expedition hoodie", "draw_order": 30, "animated": true},
	"pants_navy": {"slot": "bottom", "name": "Navy utility trousers", "draw_order": 20, "animated": true},
	"boots_brown": {"slot": "shoes", "name": "Brown trail boots", "draw_order": 40, "animated": true},
	"backpack_small": {"slot": "backpack", "name": "Small field backpack", "draw_order": 35, "animated": false}
}


static func create_default_appearance(texture_factory: Callable) -> TrainerAppearance:
	return create_appearance(DEFAULT_LOADOUT_IDS, texture_factory)


static func create_appearance(cosmetic_ids: Array, texture_factory: Callable) -> TrainerAppearance:
	var appearance := AppearanceScript.new() as TrainerAppearance
	for cosmetic_id in cosmetic_ids:
		var layer := create_layer(StringName(cosmetic_id), texture_factory)
		if layer != null:
			appearance.set_layer(layer)
	return appearance


static func create_layer(cosmetic_id: StringName, texture_factory: Callable) -> TrainerCosmeticLayer:
	var definition: Dictionary = COSMETICS.get(str(cosmetic_id), {})
	if definition.is_empty():
		return null

	var layer := LayerScript.new() as TrainerCosmeticLayer
	layer.cosmetic_id = cosmetic_id
	layer.display_name = str(definition["name"])
	layer.slot = str(definition["slot"])
	layer.draw_order = int(definition["draw_order"])
	layer.canvas_size = CANVAS_SIZE

	var animations: Array = ANIMATIONS if bool(definition["animated"]) else ["idle"]
	for direction in DIRECTIONS:
		for animation in animations:
			var image := _render_frame(cosmetic_id, direction, animation)
			var texture: Texture2D
			if texture_factory.is_valid():
				texture = texture_factory.call(image) as Texture2D
			else:
				texture = ImageTexture.create_from_image(image)
			if texture == null:
				return null
			layer.frame_textures["%s_%s" % [direction, animation]] = texture

	if not layer.validate_frame_sizes():
		return null
	return layer


static func _render_frame(cosmetic_id: StringName, direction: String, animation: String) -> Image:
	var image := Image.create(CANVAS_SIZE.x, CANVAS_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	match str(cosmetic_id):
		"base_body":
			_draw_base_body(image, direction)
		"hair_brown":
			_draw_hair(image, direction)
		"cap_red":
			_draw_red_cap(image, direction)
		"beanie_blue":
			_draw_blue_beanie(image, direction)
		"jacket_blue":
			_draw_blue_jacket(image, direction, animation)
		"hoodie_red":
			_draw_red_hoodie(image, direction, animation)
		"pants_navy":
			_draw_trousers(image, direction, animation)
		"boots_brown":
			_draw_boots(image, direction, animation)
		"backpack_small":
			_draw_backpack(image, direction)
	return image


static func _r(image: Image, x: int, y: int, width: int, height: int, shade: String) -> void:
	image.fill_rect(Rect2i(x, y, width, height), P[shade])


static func _px(image: Image, x: int, y: int, shade: String) -> void:
	image.set_pixel(x, y, P[shade])


static func _draw_base_body(image: Image, direction: String) -> void:
	# The face is a stepped shape rather than a circle with a thick black ring.
	if direction == "front":
		_r(image, 13, 19, 4, 8, "skin_shadow")
		_r(image, 31, 19, 4, 8, "skin_shadow")
		_r(image, 14, 16, 20, 13, "ink_soft")
		_r(image, 16, 13, 16, 19, "ink")
		_r(image, 15, 16, 18, 14, "skin")
		_r(image, 17, 14, 14, 15, "skin")
		_r(image, 18, 15, 9, 3, "skin_light")
		_r(image, 16, 20, 2, 7, "skin_shadow")
		_r(image, 30, 20, 2, 7, "skin_shadow")
		_r(image, 19, 27, 10, 2, "skin_shadow")
		# Brows, eyes, nose, and a tiny smile are intentionally readable at 1x.
		_r(image, 18, 20, 4, 1, "hair_dark")
		_r(image, 27, 20, 4, 1, "hair_dark")
		_r(image, 19, 22, 2, 3, "eye")
		_r(image, 28, 22, 2, 3, "eye")
		_px(image, 19, 22, "skin_light")
		_px(image, 28, 22, "skin_light")
		_r(image, 23, 24, 2, 2, "skin_shadow")
		_r(image, 22, 27, 4, 1, "skin_deep")
		_px(image, 20, 26, "skin_light")
		_px(image, 27, 26, "skin_light")
	elif direction == "side":
		_r(image, 18, 17, 3, 8, "skin_shadow")
		_r(image, 20, 14, 14, 17, "ink")
		_r(image, 21, 15, 12, 15, "skin")
		_r(image, 22, 16, 8, 3, "skin_light")
		_r(image, 31, 21, 5, 4, "skin")
		_r(image, 34, 22, 2, 2, "skin_light")
		_r(image, 28, 21, 2, 3, "eye")
		_px(image, 28, 21, "skin_light")
		_r(image, 31, 27, 3, 1, "skin_deep")
		_r(image, 19, 20, 2, 5, "skin_shadow")
	else:
		# Back-facing head is covered by the separately swappable hair layer.
		_r(image, 20, 28, 8, 6, "skin_shadow")
		_r(image, 21, 28, 6, 5, "skin")

	# Exposed hands sit underneath sleeves, so swapping tops never changes skin.
	if direction == "side":
		_r(image, 33, 43, 5, 7, "skin_shadow")
		_r(image, 34, 43, 3, 5, "skin")
		_px(image, 35, 44, "skin_light")
	else:
		_r(image, 9, 44, 6, 7, "skin_shadow")
		_r(image, 10, 44, 4, 6, "skin")
		_r(image, 33, 44, 6, 7, "skin_shadow")
		_r(image, 34, 44, 4, 6, "skin")
		_px(image, 11, 45, "skin_light")
		_px(image, 35, 45, "skin_light")
	# Wrist creases and fingertip pixels give the hands shape at native resolution.
	_r(image, 10, 49, 2, 1, "skin_deep")
	_r(image, 35, 49, 2, 1, "skin_deep")


static func _draw_hair(image: Image, direction: String) -> void:
	if direction == "back":
		_r(image, 14, 10, 20, 18, "hair_dark")
		_r(image, 12, 14, 24, 13, "hair")
		_r(image, 15, 11, 18, 3, "hair_light")
		_r(image, 13, 18, 3, 8, "hair_dark")
		_r(image, 32, 17, 3, 10, "hair_dark")
		_r(image, 16, 24, 16, 5, "hair")
		_r(image, 18, 27, 12, 3, "hair_dark")
		_r(image, 18, 14, 2, 7, "hair_light")
		_r(image, 27, 15, 2, 8, "hair_light")
		_px(image, 22, 25, "hair_light")
	elif direction == "side":
		_r(image, 16, 11, 18, 9, "hair_dark")
		_r(image, 18, 10, 15, 4, "hair")
		_r(image, 18, 13, 17, 5, "hair_light")
		_r(image, 17, 17, 6, 12, "hair")
		_r(image, 19, 25, 8, 4, "hair_dark")
		_r(image, 21, 12, 3, 5, "hair_light")
		_r(image, 16, 20, 3, 7, "hair_dark")
		_r(image, 31, 17, 4, 8, "hair_dark")
	else:
		# Side locks and separated fringe peek out beneath hats.
		_r(image, 13, 15, 5, 13, "hair_dark")
		_r(image, 30, 15, 5, 13, "hair_dark")
		_r(image, 15, 13, 18, 5, "hair")
		_r(image, 17, 12, 13, 4, "hair_light")
		_r(image, 17, 16, 4, 3, "hair_dark")
		_r(image, 23, 15, 3, 4, "hair_dark")
		_r(image, 28, 16, 3, 3, "hair_light")
		_r(image, 14, 24, 3, 4, "hair")
		_r(image, 32, 23, 3, 5, "hair")


static func _draw_red_cap(image: Image, direction: String) -> void:
	if direction == "back":
		_r(image, 14, 5, 20, 2, "cap_dark")
		_r(image, 12, 7, 24, 7, "cap")
		_r(image, 14, 6, 20, 4, "cap_light")
		_r(image, 11, 12, 26, 4, "cap_dark")
		_r(image, 16, 12, 16, 2, "cap")
		_r(image, 20, 13, 8, 2, "cap_seam")
		_r(image, 21, 14, 6, 1, "cap_dark")
	elif direction == "side":
		_r(image, 17, 6, 16, 3, "cap_dark")
		_r(image, 15, 8, 20, 5, "cap")
		_r(image, 18, 7, 13, 2, "cap_light")
		_r(image, 13, 12, 25, 4, "cap_dark")
		_r(image, 29, 13, 10, 2, "cap")
		_r(image, 32, 14, 7, 1, "cap_light")
		_r(image, 15, 12, 14, 2, "cap_light")
	else:
		_r(image, 17, 4, 14, 3, "cap_dark")
		_r(image, 14, 6, 20, 7, "cap")
		_r(image, 16, 6, 15, 3, "cap_light")
		_r(image, 12, 10, 24, 4, "cap")
		_r(image, 10, 13, 28, 3, "cap_dark")
		_r(image, 12, 13, 24, 2, "cap_light")
		_r(image, 22, 7, 2, 5, "cap_seam")
		_r(image, 22, 13, 4, 1, "cap_dark")
		_px(image, 16, 9, "cap_seam")


static func _draw_blue_beanie(image: Image, direction: String) -> void:
	if direction == "back":
		_r(image, 14, 6, 20, 2, "blue_deep")
		_r(image, 12, 8, 24, 7, "blue")
		_r(image, 15, 7, 17, 3, "blue_light")
		_r(image, 11, 13, 26, 3, "blue_dark")
		_r(image, 15, 13, 18, 2, "blue_mid")
		_r(image, 18, 10, 2, 5, "blue_light")
		_r(image, 27, 10, 2, 5, "blue_light")
	elif direction == "side":
		_r(image, 18, 5, 14, 3, "blue_deep")
		_r(image, 15, 8, 20, 7, "blue")
		_r(image, 18, 7, 12, 3, "blue_light")
		_r(image, 13, 13, 24, 3, "blue_dark")
		_r(image, 17, 11, 2, 4, "blue_light")
		_r(image, 25, 10, 2, 5, "blue_mid")
	else:
		_r(image, 18, 4, 12, 2, "blue_deep")
		_r(image, 14, 6, 20, 8, "blue")
		_r(image, 17, 6, 13, 3, "blue_light")
		_r(image, 12, 12, 24, 4, "blue_dark")
		_r(image, 14, 13, 20, 2, "blue_mid")
		_r(image, 19, 8, 2, 5, "blue_light")
		_r(image, 27, 8, 2, 5, "blue_mid")
		_px(image, 23, 3, "blue_light")


static func _draw_blue_jacket(image: Image, direction: String, animation: String) -> void:
	var swing := -2 if animation == "step_left" else (2 if animation == "step_right" else 0)
	if direction == "side":
		# One near sleeve, a visible front panel, and a back hem create a clear profile.
		_r(image, 18, 29, 18, 21, "blue_deep")
		_r(image, 20, 30, 14, 18, "blue")
		_r(image, 21, 31, 8, 14, "blue_mid")
		_r(image, 29, 32, 5, 15, "blue_dark")
		_r(image, 30, 33, 2, 10, "blue_light")
		_r(image, 17 + swing, 33, 7, 14, "blue_deep")
		_r(image, 18 + swing, 34, 5, 11, "blue")
		_r(image, 19 + swing, 35, 2, 7, "blue_light")
		_r(image, 20, 29, 10, 3, "blue_deep")
		_r(image, 22, 30, 5, 2, "shirt")
		_r(image, 21, 46, 14, 3, "blue_dark")
		_r(image, 24, 33, 2, 14, "zip")
		_r(image, 26, 37, 4, 1, "blue_light")
		_r(image, 28, 43, 3, 3, "blue_mid")
		_r(image, 23, 49, 10, 1, "blue_light")
		return

	# Sleeves are painted first; the torso overlaps them with clean seams.
	_r(image, 8 + swing, 32, 10, 15, "blue_deep")
	_r(image, 9 + swing, 33, 8, 12, "blue")
	_r(image, 10 + swing, 34, 3, 8, "blue_light")
	_r(image, 31 - swing, 32, 10, 15, "blue_deep")
	_r(image, 32 - swing, 33, 8, 12, "blue")
	_r(image, 34 - swing, 34, 3, 8, "blue_mid")
	_r(image, 13, 29, 22, 21, "blue_deep")
	_r(image, 15, 30, 18, 18, "blue")
	_r(image, 16, 31, 7, 14, "blue_mid")
	_r(image, 25, 31, 7, 15, "blue_dark")
	_r(image, 17, 32, 4, 8, "blue_light")
	_r(image, 27, 33, 3, 8, "blue_mid")
	_r(image, 9 + swing, 43, 8, 2, "blue_light")
	_r(image, 32 - swing, 43, 8, 2, "blue_light")
	_r(image, 15, 47, 18, 2, "blue_dark")
	_r(image, 17, 48, 14, 1, "blue_mid")
	if direction == "back":
		# Back panel: no front zipper or chest pockets.
		_r(image, 16, 32, 16, 2, "blue_light")
		_r(image, 18, 35, 12, 1, "blue_mid")
		_r(image, 21, 40, 6, 5, "blue_dark")
		_r(image, 22, 41, 4, 1, "blue_mid")
		_r(image, 19, 31, 2, 5, "blue_light")
		_r(image, 27, 31, 2, 5, "blue_light")
	else:
		# Front-only collar, zipper, welt pockets, and small expedition badge.
		_r(image, 19, 29, 4, 4, "shirt")
		_r(image, 25, 29, 4, 4, "shirt")
		_r(image, 23, 31, 2, 17, "blue_deep")
		_r(image, 24, 32, 1, 14, "zip")
		_r(image, 17, 40, 5, 5, "blue_dark")
		_r(image, 18, 41, 3, 2, "blue_mid")
		_r(image, 27, 40, 5, 5, "blue_dark")
		_r(image, 28, 41, 3, 2, "blue_mid")
		_r(image, 29, 34, 3, 3, "zip")
		_px(image, 30, 35, "shirt")

static func _draw_red_hoodie(image: Image, direction: String, animation: String) -> void:
	var swing := -2 if animation == "step_left" else (2 if animation == "step_right" else 0)
	if direction == "side":
		_r(image, 18, 29, 18, 21, "hood_dark")
		_r(image, 20, 30, 14, 18, "hood")
		_r(image, 22, 31, 8, 12, "hood_light")
		_r(image, 30, 33, 4, 11, "hood_dark")
		_r(image, 17 + swing, 33, 7, 14, "hood_dark")
		_r(image, 19 + swing, 34, 4, 10, "hood")
		_r(image, 20 + swing, 35, 2, 7, "hood_light")
		_r(image, 23, 34, 2, 12, "hood_dark")
		_r(image, 24, 35, 1, 9, "zip")
		_r(image, 29, 44, 3, 3, "hood_light")
		return

	_r(image, 8 + swing, 32, 10, 15, "hood_dark")
	_r(image, 9 + swing, 33, 8, 12, "hood")
	_r(image, 11 + swing, 34, 3, 8, "hood_light")
	_r(image, 31 - swing, 32, 10, 15, "hood_dark")
	_r(image, 32 - swing, 33, 8, 12, "hood")
	_r(image, 34 - swing, 34, 3, 8, "hood_light")
	_r(image, 13, 29, 22, 21, "hood_dark")
	_r(image, 15, 30, 18, 18, "hood")
	_r(image, 17, 31, 6, 14, "hood_light")
	_r(image, 25, 31, 7, 15, "hood_dark")
	_r(image, 9 + swing, 43, 8, 2, "hood_light")
	_r(image, 32 - swing, 43, 8, 2, "hood_light")
	_r(image, 15, 47, 18, 2, "hood_dark")
	if direction == "back":
		# Rear hood seam, shoulder yoke, and stitched utility patch.
		_r(image, 15, 30, 18, 4, "hood_dark")
		_r(image, 17, 32, 14, 1, "hood_light")
		_r(image, 23, 34, 2, 12, "hood_dark")
		_r(image, 27, 40, 4, 5, "hood_dark")
		_r(image, 28, 41, 2, 2, "hood_light")
	else:
		# Front-only drawstrings, zipper, and kangaroo pocket.
		_r(image, 23, 31, 2, 17, "hood_dark")
		_r(image, 24, 33, 1, 13, "zip")
		_r(image, 19, 33, 2, 9, "zip")
		_r(image, 27, 33, 2, 9, "zip")
		_r(image, 17, 40, 14, 6, "hood_dark")
		_r(image, 18, 41, 12, 3, "hood")
		_px(image, 19, 42, "hood_light")
		_px(image, 29, 42, "hood_light")
	# The hood frames the face from the front and remains visible at the rear edge.
	if direction == "front":
		_r(image, 12, 14, 4, 9, "hood_dark")
		_r(image, 14, 13, 3, 4, "hood")
		_r(image, 32, 14, 4, 9, "hood_dark")
		_r(image, 31, 13, 3, 4, "hood_light")
	elif direction == "back":
		_r(image, 14, 13, 20, 5, "hood_dark")
		_r(image, 17, 14, 14, 2, "hood_light")

static func _draw_trousers(image: Image, direction: String, animation: String) -> void:
	var left_shift := -2 if animation == "step_left" else (2 if animation == "step_right" else 0)
	var right_shift := -left_shift
	var left_drop := 2 if animation == "step_left" else 0
	var right_drop := 2 if animation == "step_right" else 0
	if direction == "side":
		var side_shift := -2 if animation == "step_left" else (2 if animation == "step_right" else 0)
		var side_drop := 2 if animation == "step_left" else (0 if animation == "step_right" else 0)
		_r(image, 21, 44, 15, 9, "pants_dark")
		_r(image, 22, 45, 12, 7, "pants")
		_r(image, 24, 46, 6, 5, "pants_light")
		_r(image, 20 + side_shift, 51 + side_drop, 15, 11 - side_drop, "pants_dark")
		_r(image, 22 + side_shift, 52 + side_drop, 11, 9 - side_drop, "pants")
		_r(image, 24 + side_shift, 53 + side_drop, 4, 6 - side_drop, "pants_light")
		_r(image, 31 + side_shift, 54 + side_drop, 2, 5 - side_drop, "pants_dark")
		_r(image, 25 + side_shift, 56 + side_drop, 2, 1, "pants_seam")
		return

	_r(image, 14, 43, 20, 6, "pants_dark")
	_r(image, 15, 44, 18, 4, "pants")
	_r(image, 16, 44, 6, 2, "pants_light")
	_r(image, 26, 44, 6, 2, "pants_light")
	# Independent legs use distinct stride poses instead of shifting the garment texture.
	_r(image, 14 + left_shift, 47 + left_drop, 11, 14 - left_drop, "pants_dark")
	_r(image, 15 + left_shift, 48 + left_drop, 9, 12 - left_drop, "pants")
	_r(image, 16 + left_shift, 49 + left_drop, 3, 8 - left_drop, "pants_light")
	_r(image, 25 + right_shift, 47 + right_drop, 10, 14 - right_drop, "pants_dark")
	_r(image, 26 + right_shift, 48 + right_drop, 8, 12 - right_drop, "pants")
	_r(image, 29 + right_shift, 49 + right_drop, 3, 8 - right_drop, "pants_light")
	_r(image, 23, 48, 2, 9, "pants_dark")
	_r(image, 18 + left_shift, 53 + left_drop, 3, 1, "pants_seam")
	_r(image, 28 + right_shift, 53 + right_drop, 3, 1, "pants_seam")
	if direction == "back":
		_r(image, 17 + left_shift, 48 + left_drop, 4, 4, "pants_dark")
		_r(image, 27 + right_shift, 48 + right_drop, 4, 4, "pants_dark")
		_r(image, 18 + left_shift, 49 + left_drop, 2, 2, "pants_light")
		_r(image, 28 + right_shift, 49 + right_drop, 2, 2, "pants_light")

static func _draw_boots(image: Image, direction: String, animation: String) -> void:
	var left_shift := -2 if animation == "step_left" else (2 if animation == "step_right" else 0)
	var right_shift := -left_shift
	var left_drop := 2 if animation == "step_left" else 0
	var right_drop := 2 if animation == "step_right" else 0
	if direction == "side":
		var side_shift := -2 if animation == "step_left" else (2 if animation == "step_right" else 0)
		var side_drop := 2 if animation == "step_left" else 0
		_r(image, 21 + side_shift, 57 + side_drop, 15, 6 - side_drop, "boot_dark")
		_r(image, 22 + side_shift, 57 + side_drop, 12, 4 - side_drop, "boot")
		_r(image, 24 + side_shift, 58 + side_drop, 7, 2, "boot_light")
		_r(image, 21 + side_shift, 62, 16, 2, "ink")
		_r(image, 25 + side_shift, 57 + side_drop, 4, 1, "boot_high")
	else:
		_r(image, 13 + left_shift, 57 + left_drop, 12, 6 - left_drop, "boot_dark")
		_r(image, 14 + left_shift, 57 + left_drop, 10, 4 - left_drop, "boot")
		_r(image, 15 + left_shift, 58 + left_drop, 6, 2, "boot_light")
		_r(image, 25 + right_shift, 57 + right_drop, 12, 6 - right_drop, "boot_dark")
		_r(image, 26 + right_shift, 57 + right_drop, 10, 4 - right_drop, "boot")
		_r(image, 28 + right_shift, 58 + right_drop, 6, 2, "boot_light")
		_r(image, 13 + left_shift, 62, 12, 2, "ink")
		_r(image, 25 + right_shift, 62, 12, 2, "ink")
		_px(image, 17 + left_shift, 57 + left_drop, "boot_high")
		_px(image, 29 + right_shift, 57 + right_drop, "boot_high")

static func _draw_backpack(image: Image, direction: String) -> void:
	if direction == "front":
		return
	if direction == "side":
		# Profile is drawn behind the trainer; only its rear edge and straps remain visible.
		_r(image, 10, 27, 9, 20, "bag_dark")
		_r(image, 11, 28, 7, 17, "bag")
		_r(image, 12, 29, 4, 7, "bag_light")
		_r(image, 11, 38, 7, 6, "bag_dark")
		_r(image, 12, 39, 4, 3, "bag")
		_r(image, 13, 28, 2, 2, "bag_gold")
	else:
		# The jacket covers the central panel naturally, leaving padded sides visible.
		_r(image, 10, 27, 28, 21, "bag_dark")
		_r(image, 12, 28, 24, 18, "bag")
		_r(image, 14, 29, 20, 5, "bag_light")
		_r(image, 13, 34, 22, 10, "bag")
		_r(image, 15, 44, 18, 2, "bag_dark")
		_r(image, 20, 29, 8, 2, "bag_gold")
		_r(image, 11, 31, 2, 13, "bag_dark")
		_r(image, 35, 31, 2, 13, "bag_dark")
		_r(image, 17, 36, 14, 5, "bag_dark")
		_r(image, 18, 37, 12, 3, "bag")
		_r(image, 21, 37, 6, 1, "bag_gold")
