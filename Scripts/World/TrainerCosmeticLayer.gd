extends Resource
class_name TrainerCosmeticLayer

## One independently swappable paper-doll layer.
## Every frame is a transparent 48x64 canvas aligned to the same ground anchor.

@export var cosmetic_id: StringName = &""
@export var display_name: String = ""
@export_enum("base", "top", "bottom", "shoes", "hair", "hat", "backpack", "accessory", "held_item")
var slot: String = "base"
@export var draw_order: int = 0
@export var offset: Vector2 = Vector2.ZERO
@export var canvas_size: Vector2i = Vector2i(48, 64)
@export var frame_textures: Dictionary = {}


func get_frame_texture(direction: String, animation: String) -> Texture2D:
	var exact_key := "%s_%s" % [direction, animation]
	var texture_value: Variant = frame_textures.get(exact_key)
	if texture_value is Texture2D:
		return texture_value as Texture2D

	# A static cosmetic only needs directional idle art. The body can still walk.
	var idle_key := "%s_idle" % direction
	texture_value = frame_textures.get(idle_key)
	if texture_value is Texture2D:
		return texture_value as Texture2D

	# A single front idle frame is a safe fallback for simple generic overlays.
	texture_value = frame_textures.get("front_idle")
	if texture_value is Texture2D:
		return texture_value as Texture2D
	return null


func has_frame(direction: String, animation: String) -> bool:
	return get_frame_texture(direction, animation) != null


func validate_frame_sizes() -> bool:
	if frame_textures.is_empty():
		return false
	for texture_value in frame_textures.values():
		if not texture_value is Texture2D:
			return false
		var texture := texture_value as Texture2D
		if texture.get_width() != canvas_size.x or texture.get_height() != canvas_size.y:
			return false
	return true
