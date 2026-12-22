extends RefCounted
class_name TrainerCosmeticCatalog

const LayerScript = preload("res://Scripts/World/TrainerCosmeticLayer.gd")
const AppearanceScript = preload("res://Scripts/World/TrainerAppearance.gd")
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
const COSMETICS := {
	"base_body": {
		"slot": "base",
		"name": "Base body",
		"draw_order": 10,
		"animated": false,
		"rows": {
			"front": {
				4: ".....OOOOOO.....",
				5: "....OONNNNOO....",
				6: "...ONNNNNNNNO...",
				7: "..ONNNNNNNNNNO..",
				8: "..ONNENNNENNNO..",
				9: "..ONNNNNNNNNNO..",
				10: "...ONNNNNNNNO...",
				11: "....OONNNNOO....",
				12: "......ONNO......",
				13: "......ONNO......",
				16: ".ONN........NNO.",
				17: ".ONN........NNO.",
				18: "..ONn......nNO.."
			},
			"back": {
				12: "......ONNO......",
				13: "......ONNO......",
				14: "......ONNO......",
				16: ".ONN........NNO.",
				17: ".ONN........NNO.",
				18: "..ONn......nNO.."
			},
			"side": {
				4: "........OOONNN..",
				5: ".......ONNNNN...",
				6: "......ONNNNNN...",
				7: "......ONNENNN...",
				8: "......ONNENNN...",
				9: ".......ONNNNN...",
				10: ".......ONNNN....",
				11: "........OONN....",
				12: "........ONNO....",
				13: "........ONNO....",
				16: ".ONN............",
				17: ".ONN............",
				18: "..ONn..........."
			}
		}
	},
	"hair_brown": {
		"slot": "hair",
		"name": "Dark brown hair",
		"draw_order": 50,
		"animated": false,
		"rows": {
			"front": {
				3: ".....HHHHHH.....",
				4: "...HHHHHHHHHH...",
				5: "..HHHHHHHHHHHH..",
				6: ".HHHHHHHHHHHHHH.",
				7: ".HHH............",
				8: ".HH.............",
				9: ".HH.............",
				10: ".HH.............",
				11: "..HH............",
				12: "...HH...........",
				13: "....HH.........."
			},
			"back": {
				3: ".....HHHHHH.....",
				4: "...HHHHHHHHHH...",
				5: "..HHHHHHHHHHHH..",
				6: ".HHHHHHHHHHHHHH.",
				7: "HHHHHHHHHHHHHHHH",
				8: "HHHHHHHHHHHHHHHH",
				9: "HHHHHHHHHHHHHHHH",
				10: "HHHHHHHHHHHHHHHH",
				11: "HHHHHHHHHHHHHHHH",
				12: ".HHHHHHHHHHHHHH.",
				13: "...HHHHHHHHHH...",
				14: "....HHHHHHHH....",
				15: ".....HHHHHH....."
			},
			"side": {
				3: ".....HHHHHH.....",
				4: "...HHHHHHHHHH...",
				5: "..HHHHHHHHHHHH..",
				6: ".HHHHHHHHHHHH...",
				7: ".HHHHHHHHH......",
				8: ".HHHHHHHH.......",
				9: ".HHHHHHH........",
				10: ".HHHHHH.........",
				11: "..HHHHH.........",
				12: "...HHHH.........",
				13: "....HH.........."
			}
		}
	},
	"cap_red": {
		"slot": "hat",
		"name": "Red cap",
		"draw_order": 60,
		"animated": false,
		"rows": {
			"front": {
				1: "......OOOO......",
				2: ".....ORRRRO.....",
				3: "....ORRRRRRO....",
				4: "...ORRRRRRRRO...",
				5: "..ORRRRRRRRRRO..",
				6: "..ORRRRAARRRRO..",
				7: "...OOOOOOOOOO...",
				8: "....IIIIIIII...."
			},
			"back": {
				1: "......OOOO......",
				2: ".....ORRRRO.....",
				3: "....ORRRRRRO....",
				4: "...ORRRRRRRRO...",
				5: "..ORRRRRRRRRRO..",
				6: "..OORRRRRRRROO..",
				7: "...OXXXXXXXXO...",
				8: "....XXXXXXXX...."
			},
			"side": {
				1: ".......OOOO.....",
				2: "......ORRRRO....",
				3: ".....ORRRRRRO...",
				4: "....ORRRRRRRRO..",
				5: "...ORRRRRRRRRRO.",
				6: "...OXXXXXXXXXXOO",
				7: "...........OOOOO"
			}
		}
	},
	"beanie_blue": {
		"slot": "hat",
		"name": "Blue beanie",
		"draw_order": 60,
		"animated": false,
		"rows": {
			"front": {
				1: "......OOOO......",
				2: ".....O1111O.....",
				3: "....O111111O....",
				4: "...O11111111O...",
				5: "..O1111111111O..",
				6: "..O1222222221O..",
				7: "...OOOOOOOOOO..."
			},
			"back": {
				1: "......OOOO......",
				2: ".....O1111O.....",
				3: "....O111111O....",
				4: "...O11111111O...",
				5: "..O1111111111O..",
				6: "..O1111111111O..",
				7: "...O33333333O...",
				8: "....OOOOOOOO...."
			},
			"side": {
				1: ".......OOOO.....",
				2: "......O1111O....",
				3: ".....O111111O...",
				4: "....O11111111O..",
				5: "...O1111111111O.",
				6: "...O3333333333OO",
				7: "...........OOOOO"
			}
		}
	},
	"jacket_blue": {
		"slot": "top",
		"name": "Blue adventure jacket",
		"draw_order": 30,
		"animated": true,
		"rows": {
			"front": {
				12: "......OKKO......",
				13: "....OOKCCKOO....",
				14: "..OKCDDDDDCKO...",
				15: ".OKCDDDIIDDCKO..",
				16: ".OKCDDKIIKDCKO..",
				17: ".OKKCCCCCCCCKO..",
				18: "..OKKKKKKKKKO...",
				19: "....OOOOOOOO...."
			},
			"back": {
				12: "......OKKO......",
				13: "...OOKKKKKOO....",
				14: "..OKCDDDDDCKO...",
				15: ".OKCDDDDDDDCKO..",
				16: ".OKCDDDDDDDCKO..",
				17: ".OKKCCCCCCCCKO..",
				18: "..OKKKKKKKKKO...",
				19: "....OOOOOOOO...."
			},
			"side": {
				12: ".......OKKO.....",
				13: ".....OOKCCKOO...",
				14: "....OKCDDDCKO...",
				15: "...OKCDDDDDCKO..",
				16: "...OKCDDKKDCKO..",
				17: "....OKKCCCCKO...",
				18: ".....OKKKKKO....",
				19: "......OOOO......"
			}
		}
	},
	"hoodie_red": {
		"slot": "top",
		"name": "Red hoodie",
		"draw_order": 30,
		"animated": true,
		"rows": {
			"front": {
				12: "......O44O......",
				13: "...OO45554OO....",
				14: "..O455555554O...",
				15: "..45555555554...",
				16: "..455555II5554..",
				17: "..O4455555554O..",
				18: "..O444444444O...",
				19: "....OOOOOOOO...."
			},
			"back": {
				12: "......O44O......",
				13: "...OO44444OO....",
				14: "..O455555554O...",
				15: "..45555555554...",
				16: "..455555555554..",
				17: "..O4444444444O..",
				18: "..O444444444O...",
				19: "....OOOOOOOO...."
			},
			"side": {
				12: ".......O44O.....",
				13: ".....OO4444OO...",
				14: "....O45554O.....",
				15: "...O4555554O....",
				16: "...O455444O.....",
				17: "....O444444O....",
				18: ".....O4444O.....",
				19: "......OOOO......"
			}
		}
	},
	"pants_navy": {
		"slot": "bottom",
		"name": "Navy trousers",
		"draw_order": 20,
		"animated": true,
		"rows": {
			"front": {
				18: "....OKKKKOO.....",
				19: "...OKVVVVVKO....",
				20: "...OKVV..VVKO...",
				21: "...OKVV..VVKO...",
				22: "....OKV..VKO...."
			},
			"back": {
				18: "....OKKKKOO.....",
				19: "...OKVVVVVKO....",
				20: "...OKVV..VVKO...",
				21: "...OKVV..VVKO...",
				22: "....OKV..VKO...."
			},
			"side": {
				18: ".....OKKKKO.....",
				19: "....OKVVVVKO....",
				20: "....OKVVVVO.....",
				21: ".....OKVVKO.....",
				22: "......OKVVO....."
			}
		}
	},
	"boots_brown": {
		"slot": "shoes",
		"name": "Brown boots",
		"draw_order": 40,
		"animated": true,
		"rows": {
			"front": {
				22: "...OLLL..LLLO...",
				23: "...OQLL..LLQO..."
			},
			"back": {
				22: "...OLLL..LLLO...",
				23: "...OQLL..LLQO..."
			},
			"side": {
				22: ".....OLLLLLO....",
				23: ".....OQQQQQO...."
			}
		}
	},
	"backpack_small": {
		"slot": "backpack",
		"name": "Small backpack",
		"draw_order": 5,
		"animated": false,
		"rows": {
			"front": {

			},
			"back": {
				11: ".....OOOOOO.....",
				12: "....OYYYYYYO....",
				13: "...OYYZZZYYO....",
				14: "...OYYZZZYYO....",
				15: "...OYYYYYYYO....",
				16: "...OYYXYYY.O....",
				17: "....OYYYYYYO....",
				18: ".....OOOOOO....."
			},
			"side": {
				11: ".OOOO...........",
				12: ".OYYYO..........",
				13: ".OYYZO..........",
				14: ".OYYXO..........",
				15: "..OYYO..........",
				16: "...OO..........."
			}
		}
	}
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
	if definition.is_empty() or not texture_factory.is_valid():
		return null
	var layer := LayerScript.new() as TrainerCosmeticLayer
	layer.cosmetic_id = cosmetic_id
	layer.display_name = str(definition["name"])
	layer.slot = str(definition["slot"])
	layer.draw_order = int(definition["draw_order"])
	var directional_rows: Dictionary = definition["rows"]

	for direction in DIRECTIONS:
		var idle_rows := _expand_matrix(directional_rows[direction])
		for animation in ANIMATIONS:
			if animation != "idle" and not bool(definition["animated"]):
				continue
			var frame_rows := _make_frame_variant(idle_rows, layer.slot, animation)
			var texture := texture_factory.call(frame_rows) as Texture2D
			if texture == null:
				return null
			layer.frame_textures["%s_%s" % [direction, animation]] = texture

	if not layer.validate_frame_sizes():
		return null
	return layer


static func _expand_matrix(rows_by_y: Dictionary) -> Array:
	var rows: Array = []
	for _index in range(24):
		rows.append("................")
	for row_index in rows_by_y:
		var row_text := str(rows_by_y[row_index])
		if row_text.length() > 16:
			return []
		while row_text.length() < 16:
			row_text += "."
		rows[int(row_index)] = row_text
	return rows


static func _make_frame_variant(source_rows: Array, slot_name: String, animation: String) -> Array:
	var rows: Array = source_rows.duplicate()
	if animation == "idle":
		return rows
	var shift := -1 if animation == "step_left" else 1
	match slot_name:
		"top":
			rows[16] = _shift_row(str(rows[16]), shift)
			rows[17] = _shift_row(str(rows[17]), shift)
		"bottom":
			rows[20] = _shift_row(str(rows[20]), shift)
			rows[21] = _shift_row(str(rows[21]), shift)
		"shoes":
			rows[22] = _shift_row(str(rows[22]), shift)
			rows[23] = _shift_row(str(rows[23]), shift)
	return rows


static func _shift_row(source_row: String, amount: int) -> String:
	var result := ""
	for column in range(16):
		var source_column := column - amount
		if source_column < 0 or source_column >= source_row.length():
			result += "."
		else:
			result += source_row.substr(source_column, 1)
	return result
