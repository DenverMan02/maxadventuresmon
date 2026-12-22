extends Resource
class_name TrainerAppearance

## A loadout of independently replaceable player-cosmetic layers.
## At most one layer is active per slot; draw_order controls overlap.

@export var appearance_id: StringName = &"default"
@export var display_name: String = "Default trainer"
@export var layers: Array[TrainerCosmeticLayer] = []


func get_layers_in_draw_order() -> Array[TrainerCosmeticLayer]:
	var ordered_layers := layers.duplicate()
	ordered_layers.sort_custom(
		func(a: TrainerCosmeticLayer, b: TrainerCosmeticLayer) -> bool:
			return a.draw_order < b.draw_order
	)
	return ordered_layers


func get_layer(slot_name: String) -> TrainerCosmeticLayer:
	for layer in layers:
		if layer != null and layer.slot == slot_name:
			return layer
	return null


func set_layer(layer: TrainerCosmeticLayer) -> void:
	if layer == null:
		return
	for index in range(layers.size()):
		var existing := layers[index]
		if existing != null and existing.slot == layer.slot:
			layers[index] = layer
			emit_changed()
			return
	layers.append(layer)
	emit_changed()


func remove_layer(slot_name: String) -> void:
	for index in range(layers.size() - 1, -1, -1):
		var existing := layers[index]
		if existing != null and existing.slot == slot_name:
			layers.remove_at(index)
			emit_changed()
			return


func validate() -> bool:
	var seen_slots: Dictionary = {}
	var shared_canvas_size := Vector2i.ZERO
	for layer in layers:
		if layer == null or layer.cosmetic_id.is_empty():
			return false
		if seen_slots.has(layer.slot) or not layer.validate_frame_sizes():
			return false
		if shared_canvas_size == Vector2i.ZERO:
			shared_canvas_size = layer.canvas_size
		elif layer.canvas_size != shared_canvas_size:
			return false
		seen_slots[layer.slot] = true
	var base_layer := get_layer("base")
	return base_layer != null and base_layer.frame_textures.size() > 0
