extends Control

signal exit_requested

# The overworld uses the original 16px tile grid with the same 64px on-screen framing.
# Native pixel art remains unresampled and is displayed at a clean integer 4x scale.
const VIEWPORT_SIZE := Vector2i(1920, 1080)
const SOURCE_TILE_SIZE := 16
const TILE_SIZE := 16
const WORLD_PIXEL_SCALE := float(TILE_SIZE) / float(SOURCE_TILE_SIZE)
const CAMERA_ZOOM := 4.0
const FINAL_ART_SCALE := WORLD_PIXEL_SCALE * CAMERA_ZOOM
const PLAYER_APPEARANCE_SCALE := float(TILE_SIZE) / 32.0
const HUD_BORDER_WIDTH := 2
const NOTICE_DISMISS_DISTANCE := 20.0 * WORLD_PIXEL_SCALE
const MAP_WIDTH := 64
const MAP_HEIGHT := 44
const MAP_PIXEL_SIZE := Vector2(MAP_WIDTH * TILE_SIZE, MAP_HEIGHT * TILE_SIZE)
const FONT_PIXEL = preload("res://Fonts/power clear.ttf")
const FONT_PIXEL_BOLD = preload("res://Fonts/power clear bold.ttf")
const TrainerCosmeticLayer = preload("res://Scripts/World/TrainerCosmeticLayer.gd")
const TrainerAppearance = preload("res://Scripts/World/TrainerAppearance.gd")
const TrainerCosmeticCatalog = preload("res://Scripts/World/TrainerCosmeticCatalog.gd")
const VILLAGE_GROUND_TILE_SET = preload("res://Assets/Tilesets/FreeStarterVillage/village_ground_16.tres")
const VILLAGE_INTERIOR_TILE_SET = preload("res://Assets/Tilesets/FreeStarterVillage/village_interior_16.tres")
const VILLAGE_TREE_TEXTURES: Array[Texture2D] = [
	preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak_small.png"),
	preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_pine_small.png"),
	preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_apple.png"),
	preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_oak.png")
]
const VILLAGE_TALL_GRASS_TEXTURES: Array[Texture2D] = [
	preload("res://Assets/Tilesets/FreeStarterVillage/nature/tall_grass_a.png"),
	preload("res://Assets/Tilesets/FreeStarterVillage/nature/tall_grass_b.png")
]
const VILLAGE_FLOWERS_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/nature/flowers_mixed.png")
const VILLAGE_BUSH_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/nature/bush_green.png")
const VILLAGE_HOUSE_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/buildings/house_small_green.png")
const VILLAGE_SIGN_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/props/signpost.png")
const VILLAGE_BENCH_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/props/bench.png")
const VILLAGE_FENCE_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/props/fence_h.png")
const VILLAGE_FENCE_VERTICAL_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/props/fence_v.png")
const VILLAGE_FENCE_GATE_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/props/fence_gate.png")
const VILLAGE_FENCE_POST_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/props/fence_post.png")
const VILLAGE_REEDS_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/nature/reeds.png")
const VILLAGE_LILY_PAD_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/nature/lily_pad.png")
const VILLAGE_LILY_PAD_FLOWER_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/nature/lily_pad_flower.png")
const VILLAGE_CHICKEN_IDLE_SHEET = preload("res://Assets/Tilesets/FreeStarterVillage/animals/chicken_idle_left.png")
const VILLAGE_DUCK_SWIM_SHEET = preload("res://Assets/Tilesets/FreeStarterVillage/animals/duck_swim_left.png")
const VILLAGE_DIRT_TERRAIN_ID := 1
const VILLAGE_ROCK_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/nature/rock_medium.png")
const VILLAGE_SMALL_ROCK_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/nature/rock_small.png")
const VILLAGE_LEDGE_TEXTURE = preload("res://Assets/Tilesets/FreeStarterVillage/nature/rock_large.png")
const VILLAGE_BUSH_POSITIONS := [
	Vector2i(8, 18), Vector2i(25, 21), Vector2i(40, 25),
	Vector2i(54, 18), Vector2i(49, 35)
]

# Shared 16-colour pixel-art palette. Sprite-specific colours reuse these
# tones so terrain, characters, trees, and buildings belong to one art style.
const PALETTE := {
	"transparent": Color(0.0, 0.0, 0.0, 0.0),
	"outline": Color("#17452E"),
	"eye": Color("#102019"),
	"trainer_outline": Color("#292D3A"),
	"trainer_cap": Color("#D64A40"),
	"trainer_cap_light": Color("#F58A72"),
	"trainer_cap_dark": Color("#8F3435"),
	"trainer_bag": Color("#A65F38"),
	"trainer_bag_light": Color("#E2A059"),
	"trainer_bag_dark": Color("#6F3C2D"),
	"trainer_hat_blue": Color("#3467A7"),
	"trainer_hat_blue_light": Color("#76A5E0"),
	"trainer_hat_blue_dark": Color("#203A63"),
	"trainer_hoodie": Color("#9A4B56"),
	"trainer_hoodie_light": Color("#CA7780"),
	"trainer_hoodie_dark": Color("#623744"),
	"cap_light": Color("#F27A59"),
	"hair": Color("#49332C"),
	"skin": Color("#F1B88B"),
	"skin_shadow": Color("#C98463"),
	"jacket": Color("#2D89AD"),
	"jacket_light": Color("#67BDD0"),
	"jacket_dark": Color("#1D5877"),
	"pants": Color("#344A5D"),
	"pants_light": Color("#60798A"),
	"boots": Color("#593D32"),
	"boots_light": Color("#916447"),
	"shadow": Color("#28633C"),
	"grass": Color("#60C84C"),
	"grass_dark": Color("#39A53F"),
	"grass_light": Color("#9BE65C"),
	"path": Color("#E5AB42"),
	"path_dark": Color("#B9782D"),
	"path_light": Color("#F6D16C"),
	"sand": Color("#F6D98A"),
	"water": Color("#27A9E0"),
	"water_light": Color("#9AE7FF"),
	"leaf": Color("#278B47"),
	"leaf_light": Color("#64C95C"),
	"wood": Color("#A75B32"),
	"roof": Color("#D64A40"),
	"stone": Color("#AAB9B0"),
	"stone_light": Color("#E5E8D0"),
	"stone_dark": Color("#738B79"),
	"flower": Color("#FFD84D"),
	"flower_light": Color("#FFF1A6")
}

const ASCII_COLOR_KEYS := {
	" ": "transparent",
	".": "transparent",
	"o": "outline",
	"E": "eye",
	"O": "trainer_outline",
	"R": "trainer_cap",
	"A": "trainer_cap_light",
	"X": "trainer_cap_dark",
	"Y": "trainer_bag",
	"Z": "trainer_bag_light",
	"y": "trainer_bag_dark",
	"1": "trainer_hat_blue",
	"2": "trainer_hat_blue_light",
	"3": "trainer_hat_blue_dark",
	"4": "trainer_hoodie",
	"5": "trainer_hoodie_light",
	"6": "trainer_hoodie_dark",
	"a": "cap_light",
	"H": "hair",
	"N": "skin",
	"n": "skin_shadow",
	"C": "jacket",
	"D": "jacket_light",
	"K": "jacket_dark",
	"V": "pants",
	"M": "pants_light",
	"L": "boots",
	"Q": "boots_light",
	"x": "shadow",
	"B": "wood",
	"S": "sand",
	"W": "water",
	"g": "grass",
	",": "grass_dark",
	"+": "grass_light",
	"p": "path",
	"d": "path_dark",
	"P": "path_light",
	"s": "sand",
	"w": "water",
	"~": "water_light",
	"t": "leaf",
	"T": "leaf_light",
	"b": "wood",
	"r": "roof",
	"c": "path_light",
	"h": "sand",
	"j": "water",
	"J": "water_light",
	"u": "path_dark",
	"e": "roof",
	"q": "path_dark",
	"i": "stone",
	"I": "stone_light",
	"m": "stone_dark",
	"F": "flower",
	"f": "flower_light"
}

# These are literal 16x16 tile sprites, not noisy procedural colour blocks.
# Terrain and prop art is authored on a shared 16px tile grid.
const GRASS_VARIANTS := [
	[
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg"
	],
	[
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg",
		"gggggggggggggggg", "ggggggg+gggggggg", "gggggg++gggggggg", "gggggg+,gggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg"
	],
	[
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "gggggggPgggggggg", "ggggggggPggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg"
	],
	[
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "ggggggggggg+gggg", "gggggggggg++gggg",
		"gggggggggg+,gggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg",
		"gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg", "gggggggggggggggg"
	]
]
const PATH_VARIANTS := [
	[
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp"
	],
	[
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"ppppPPpppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp"
	],
	[
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppddppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp"
	],
	[
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"ppdPpppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"ppppppppppppPppp",
		"pppppppppppppppp",
		"pppppppppppppppp",
		"pppppppppppppppp"
	]
]
# Dense, irregular grass blades with scattered root shadows instead of horizontal bars.
# Taller overlapping blades with irregular tips and mixed highlights.
const TALL_GRASS_VARIANTS := [
	[
		"gggggggggggggggg", "gggggggggggggggg", "ggggttTggggTgggg", "ggTTttttggttTggg",
		"gttttTTtTtTTtttg", "ttTTttttTTttTttT", "TttttTttttTTtttt", "ttTTtttTtttttTTt",
		"TttttttTTttTTttt", "ttTTttttttttTttT", "TttttTTttTtttttt", "ttTTttttTTttTTtt",
		"TttttTTttttttTtt", "ttTTttttTttTTttt", "TtttttTTttttttTT", "ttTTttttttTTtttt"
	],
	[
		"gggggggggggggggg", "gggggggggggggggg", "ggTggttttggggTgg", "ggttTTtttTggtttg",
		"gTTttttTTttTTttt", "ttttTTtttTttttTT", "TtttTTttttttTTtt", "ttTTttttTtttttTt",
		"ttttTTtTTttttTTt", "TtttttttTTtttttt", "ttTTtttttTttTTtt", "tTTttTtttttTtttt",
		"tttttTTttTTttttT", "TttTTtttttTttttt", "tttttTttTTttttTt", "tttTTtttTttTTttt"
	],
	[
		"gggggggggggggggg", "gggggggggggggggg", "ggttTggggggTgggg", "gttTTtggggttTtgg",
		"ttttTTttTttTTttt", "TttttttTTtttttTT", "ttTTttttTttTTttt", "tTTtttTTtttttttt",
		"ttttTTtttTTttttT", "TttttttTttTTtttt", "ttTTttTttttttTTt", "ttttTTttTTtttttt",
		"TTttttTttttTtttt", "ttTTtttttTttttTT", "tTTtttTttttttttt", "ttttTTttttTTtttt"
	],
	[
		"gggggggggggggggg", "gggggggggggggggg", "ggggTggggttTgggg", "gtttTggggtttTggg",
		"ttTTttTttTTttttt", "TtttttTTttttTTtt", "ttTTtttttTttTTtt", "tTTtttttTTtttttt",
		"ttttTTttttttTttT", "TttttTTttTtttttt", "ttTTtttttttTtttt", "tTTtttTTtttttTTt",
		"tttttTttTTtttttt", "TTtttttttTttttTT", "ttTTtttttttTtttt", "tTTtttTTtttttttT"
	]
]
const SAND_ART := [
	"ssssssssssssssss", "ssssssssssssssss", "ssssssssssssssss", "ssssssssssssssss",
	"ssssssssssssssss", "ssssssssssssssss", "ssssssssssssssss", "ssssssssssssssss",
	"ssssssssssssssss", "ssssssssssssssss", "ssssssssssssssss", "ssssssssssssssss",
	"ssssssssssssssss", "ssssssssssssssss", "ssssssssssssssss", "ssssssssssssssss"
]
const WATER_ART := [
	"wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww",
	"wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww",
	"wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww",
	"wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww", "wwwwwwwwwwwwwwww"
]
const POND_ART := [
	".....SSSSSS.....", "...SSSSSSSSSS...", "..SSSSSSSSSSSS..", ".SSSSSSSSSSSSSS.",
	"SSSSSSWWWWSSSSSS", "SSSSWWWWWWWWSSSS", "SSSWWWWWWWWWWSSS", "SSWWWWWWWWWWWWSS",
	"SSWWWWWWWWWWWWSS", "SSSWWWWWWWWWWWSS", "SSSSWWWWWWWWSSSS", ".SSSSSWWWWWSSSS.",
	"..SSSSSSSSSSSS..", "...SSSSSSSSSS...", ".....SSSSSS.....", "......SSSS......"
]
const WATER_RIPPLE_FRAMES := [
	[
		"................", "................", "....~~~.........", "................",
		"................", "...........~~...", "................", "................",
		"..~~~~..........", "................", "................", "........~~......",
		"................", "................", "................", "................"
	],
	[
		"................", "................", ".....~~~........", "................",
		"................", "............~~..", "................", "................",
		"...~~~~.........", "................", "................", ".........~~.....",
		"................", "................", "................", "................"
	]
]
const TREE_ART := [
	"......otto......",
	"....oTttTto.....",
	"...ottTttTtto...",
	"..otTttTttTtto..",
	".otTttTttTttTto.",
	"oTttTttTttTttTto",
	"otTttTttTttTttTo",
	"oTttTttTttTttTo.",
	".oTttTttTttTtto.",
	".ottttttttttto..",
	"..ottttttttto...",
	"...ottttttto....",
	".....otttto.....",
	".......bb.......",
	".......bb.......",
	".......bb.......",
	"......bbbb......",
	"......bbbb......",
	"......bbbb......",
	"......bbbb......"
]
const TREE_ART_VARIANT_B := [
	"......oto.......",
	"......otTtto....",
	"...ottTttTto....",
	".ottTttTttTto...",
	".otTttTttTttTto.",
	".ottTttTttTttTto",
	"otTttTttTttTttTo",
	"oTttTttTttTttTto",
	"otTttTttTttTtto.",
	"..otttttttttttto",
	"..otttttttttto..",
	"..otttttttto....",
	"....ottttto.....",
	".......bb.......",
	".......bb.......",
	".......bb.......",
	"......bbbb......",
	"......bbbb......",
	"......bbbb......",
	"......bbbb......"
]
const TREE_ART_VARIANT_C := [
	".....oTtto......",
	"...otTttTto.....",
	"..oTttTttTtto...",
	"..otTttTttTttTo.",
	"ottTttTttTttTto.",
	"oTttTttTttTttTto",
	"otTttTttTttTtto.",
	"..otTttTttTttTto",
	"otTttTttTttTttTo",
	"otttttttttttto..",
	"..otttttttttto..",
	"....ottttttto...",
	".....otttto.....",
	".......bb.......",
	".......bb.......",
	".......bb.......",
	"......bbbb......",
	"......bbbb......",
	"......bbbb......",
	"......bbbb......"
]
const SHADOW_ART := [
	".....xxxxxx.....", "...xxxxxxxxxx...", "..xxxxxxxxxxxx..", "...xxxxxxxxxx..."
]
const PLAYER_SHADOW_ART := ["..xxxx..", ".xxxxxx.", "..xxxx.."]
const CABIN_ART := [
	"..........rrrrrrrrrrrr..........",
	"........rrrrrrrrrrrrrrrr........",
	"......rrrrrrrrrrrrrrrrrrrr......",
	"....rrrrrrrrrrrrrrrrrrrrrrrr....",
	"rrrrdrrrrrdrrrrrdrrrrrdrrrrrdrrr",
	"rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr",
	"rrdrrrrrdrrrrrdrrrrrdrrrrrdrrrdr",
	"oooooooooooooooooooooooooooooooo",
	"oBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBo",
	"oBccccccccccccccccccccccccccccBo",
	"oBccccccccccccccccccccccccccccBo",
	"oBccb~~~~~~bccccccccb~~~~~~bccBo",
	"oBccb~~~~~~bccccccccb~~~~~~bccBo",
	"oBccb~~~~~~bccccccccb~~~~~~bccBo",
	"oBccb~~~~~~bccccccccb~~~~~~bccBo",
	"oBccccccccccccccccccccccccccccBo",
	"oBccccccccccBBBBBBBBccccccccccBo",
	"oBccccccccccbddddddbccccccccccBo",
	"oBccccccccccbddddddbccccccccccBo",
	"oBccccccccccbddddddbccccccccccBo",
	"oBccccccccccbddddPdbccccccccccBo",
	"oBccccccccccbddddddbccccccccccBo",
	"oBccccccccccbddddddbccccccccccBo",
	"oBccccccccccbddddddbccccccccccBo",
	"oBccccccccccbddddddbccccccccccBo"
]
const SIGN_ART := [
	"oooooooooooo",
	"oBBBBBBBBBBo",
	"oBqPPPPPPqBo",
	"oBqqqqqqqqBo",
	"oBqPPPPPPqBo",
	"oBBBBBBBBBBo",
	"oooooooooooo",
	".....bb.....",
	".....bb.....",
	"....bbbb...."
]
const FLOWER_PATCH_ART := [
	"................",
	".....T..........",
	"....tFf...T.....",
	"....ff....tFf...",
	"...,.....,ff....",
	"................",
	"................",
	"................"
]
const BOULDER_ART := [
	"..oooo..",
	".oIIIIo.",
	"oiIIIIio",
	"oImmmIio",
	"oImmmIio",
	".oiIIio.",
	"..oooo..",
	"...mm..."
]
const BOULDER_SHADOW_ART := ["..xxxx.."]
const FENCE_ART := [
	"....oooooooo....",
	"..ooBBBBBBBBoo..",
	"..oBqqqqqqqqBo..",
	"...oBBBBBBBBo...",
	"...bb......bb...",
	"...ob......bo...",
	"...ob......bo...",
	"..oooo......oooo"
]
const BENCH_ART := [
	"..oooooooooooo..",
	".oBBBBBBBBBBBBo.",
	".oBqqqqqqqqqqBo.",
	".oBBBBBBBBBBBBo.",
	"..bb........bb..",
	"..ob........bo..",
	"...oo......oo...",
	"................"
]
const BENCH_SHADOW_ART := [
	"..xxxxxxxxxxxx.."
]

const PEBBLE_ART := [
	"...oo...",
	"..oIIo..",
	".oiImio.",
	".oiImio.",
	"..ommo..",
	"...oo..."
]
const LEDGE_ART := [
	"oooooooooooooooo",
	"oTTTTTTTTTTTTTTo",
	"otTTtTTttTTTtTto",
	"oIIIIIIIIIIIIIIo",
	"oiIIImmmmmIIiIio",
	"oiiImmmmmmmmmIio",
	"..oooooooooooo..",
	"....bbbbbbbb...."
]

# Decorative clusters are spread across the quieter lawns as well as the lower route.
const FLOWER_PATCH_POSITIONS := [
	Vector2i(7, 33),
	Vector2i(46, 33),
	Vector2i(5, 16),
	Vector2i(57, 27),
	Vector2i(28, 33),
	Vector2i(56, 33),
	Vector2i(9, 14),
	Vector2i(54, 29),
	Vector2i(25, 27)
]

# A connected three-sided cottage yard leaves an open approach aligned to its path.
const YARD_FENCE_VERTICAL_POSITIONS := [
	Vector2i(11, 25), Vector2i(11, 26), Vector2i(11, 27), Vector2i(11, 28),
	Vector2i(17, 25), Vector2i(17, 26), Vector2i(17, 27), Vector2i(17, 28)
]
const YARD_FENCE_HORIZONTAL_POSITIONS := [
	Vector2i(12, 29), Vector2i(15, 29), Vector2i(16, 29)
]
const YARD_FENCE_POST_POSITIONS := [
	Vector2i(11, 24), Vector2i(17, 24), Vector2i(11, 29), Vector2i(17, 29)
]
const YARD_FENCE_GATE_POSITION := Vector2i(13, 29)
const POND_REED_POSITIONS := [
	Vector2i(48, 13), Vector2i(56, 15), Vector2i(45, 18), Vector2i(54, 20)
]
const POND_LILY_PAD_POSITIONS := [
	Vector2i(50, 15), Vector2i(53, 17), Vector2i(50, 19)
]
const POND_FLOWER_LILY_POSITIONS := [Vector2i(47, 17)]

const BOULDER_POSITIONS := [Vector2i(14, 33), Vector2i(52, 33)]
const PEBBLE_POSITIONS := [
	Vector2i(27, 20), Vector2i(39, 24), Vector2i(16, 33),
	Vector2i(49, 26), Vector2i(26, 33)
]
const LEDGE_POSITIONS := [Vector2i(7, 19), Vector2i(56, 27)]
const BENCH_POSITIONS := [Vector2i(34, 33)]
const TREE_POSITIONS := [
	Vector2i(2, 5),
	Vector2i(4, 5),
	Vector2i(6, 5),
	Vector2i(8, 5),
	Vector2i(10, 5),
	Vector2i(12, 5),
	Vector2i(14, 5),
	Vector2i(16, 5),
	Vector2i(18, 5),
	Vector2i(20, 5),
	Vector2i(22, 5),
	Vector2i(24, 5),
	Vector2i(26, 5),
	Vector2i(28, 5),
	Vector2i(34, 5),
	Vector2i(36, 5),
	Vector2i(38, 5),
	Vector2i(40, 5),
	Vector2i(42, 5),
	Vector2i(44, 5),
	Vector2i(46, 5),
	Vector2i(48, 5),
	Vector2i(50, 5),
	Vector2i(52, 5),
	Vector2i(54, 5),
	Vector2i(56, 5),
	Vector2i(58, 5),
	Vector2i(60, 5),
	Vector2i(62, 5),
	Vector2i(1, 7),
	Vector2i(1, 9),
	Vector2i(1, 11),
	Vector2i(1, 13),
	Vector2i(1, 15),
	Vector2i(1, 17),
	Vector2i(1, 19),
	Vector2i(1, 21),
	Vector2i(1, 23),
	Vector2i(1, 25),
	Vector2i(1, 27),
	Vector2i(1, 29),
	Vector2i(1, 31),
	Vector2i(1, 33),
	Vector2i(1, 35),
	Vector2i(1, 37),
	Vector2i(62, 7),
	Vector2i(62, 9),
	Vector2i(62, 11),
	Vector2i(62, 13),
	Vector2i(62, 15),
	Vector2i(62, 17),
	Vector2i(62, 19),
	Vector2i(62, 21),
	Vector2i(62, 23),
	Vector2i(62, 25),
	Vector2i(62, 27),
	Vector2i(62, 29),
	Vector2i(62, 31),
	Vector2i(62, 33),
	Vector2i(62, 35),
	Vector2i(62, 37),
	Vector2i(2, 39),
	Vector2i(4, 39),
	Vector2i(6, 39),
	Vector2i(8, 39),
	Vector2i(10, 39),
	Vector2i(12, 39),
	Vector2i(14, 39),
	Vector2i(16, 39),
	Vector2i(18, 39),
	Vector2i(20, 39),
	Vector2i(22, 39),
	Vector2i(24, 39),
	Vector2i(26, 39),
	Vector2i(28, 39),
	Vector2i(34, 39),
	Vector2i(36, 39),
	Vector2i(38, 39),
	Vector2i(40, 39),
	Vector2i(42, 39),
	Vector2i(44, 39),
	Vector2i(46, 39),
	Vector2i(48, 39),
	Vector2i(50, 39),
	Vector2i(52, 39),
	Vector2i(54, 39),
	Vector2i(56, 39),
	Vector2i(58, 39),
	Vector2i(60, 39),
	Vector2i(62, 39)
]

const TREE_SECONDARY_POSITIONS := [
	Vector2i(3, 7), Vector2i(7, 7), Vector2i(11, 7), Vector2i(15, 7),
	Vector2i(19, 7), Vector2i(23, 7), Vector2i(27, 7), Vector2i(35, 7),
	Vector2i(39, 7), Vector2i(43, 7), Vector2i(47, 7), Vector2i(51, 7),
	Vector2i(55, 7), Vector2i(59, 7), Vector2i(3, 37), Vector2i(7, 37),
	Vector2i(11, 37), Vector2i(15, 37), Vector2i(19, 37), Vector2i(23, 37),
	Vector2i(27, 37), Vector2i(35, 37), Vector2i(39, 37), Vector2i(43, 37),
	Vector2i(47, 37), Vector2i(51, 37), Vector2i(55, 37), Vector2i(59, 37),
	Vector2i(3, 11), Vector2i(3, 15), Vector2i(3, 19), Vector2i(3, 23),
	Vector2i(3, 27), Vector2i(3, 31), Vector2i(3, 35),
	Vector2i(60, 11), Vector2i(60, 15), Vector2i(60, 19), Vector2i(60, 23),
	Vector2i(60, 27), Vector2i(60, 31), Vector2i(60, 35)
]

const TALL_GRASS_PATCH_A := [
	"...GGGGGG...", "..GGGGGGGG..", ".GGGGGGGGGG.", "GGGGGGGGGGGG",
	"GGGGGGGGGGGG", ".GGGGGGGGGGG", "..GGGGGGGGGG", "....GGGGGGGG",
	"...GGGGG....", "......GGGG.."
]
const TALL_GRASS_PATCH_B := [
	"...GGGGGG...", ".GGGGGGGGGG.", "GGGGGGGGGGGG", "GGGGGGGGGGGG",
	".GGGGGGGGGG.", "..GGGGGGGG..", "...GGGGGG...", ".....GG....."
]
const TALL_GRASS_PATCH_C := [
	".....GG.....", "...GGGGGG...", "..GGGGGGGG..", ".GGGGGGGGGG.",
	"GGGGGGGGGGGG", "GGGGGGGGGGGG", ".GGGGGGGGGG.", "...GGGGGG..."
]


# Paper-doll frames share a 96x96 canvas; scale them to the original 16px world grid.
class PlayerCharacter extends CharacterBody2D:
	const WORLD_PIXEL_SCALE := 1.0
	const MOVE_SPEED := 74.0
	const WALK_FRAME_DURATION := 0.10
	const WALK_FRAME_COUNT := 6

	var facing := Vector2.DOWN
	var _shadow_sprite: Sprite2D
	var _shadow_texture: Texture2D
	var _appearance: TrainerAppearance
	var appearance_scale := 1.0
	var _appearance_root: Node2D
	var _appearance_layer_nodes: Array[Dictionary] = []
	var _walk_animation_time := 0.0
	var _walk_animation_frame := -1

	func set_shadow_texture(texture: Texture2D) -> void:
		_shadow_texture = texture

	func set_appearance(appearance: TrainerAppearance) -> void:
		if _appearance != null and _appearance.changed.is_connected(_on_appearance_changed):
			_appearance.changed.disconnect(_on_appearance_changed)
		_appearance = appearance
		if _appearance != null and not _appearance.changed.is_connected(_on_appearance_changed):
			_appearance.changed.connect(_on_appearance_changed)
		if is_inside_tree():
			_rebuild_appearance_layers()
			_update_sprite()

	func _on_appearance_changed() -> void:
		_rebuild_appearance_layers()
		_update_sprite()

	func _ready() -> void:
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(10, 6) * WORLD_PIXEL_SCALE
		collision.shape = shape
		collision.position = Vector2(0, -3) * WORLD_PIXEL_SCALE
		add_child(collision)

		_shadow_sprite = Sprite2D.new()
		_shadow_sprite.texture = _shadow_texture
		_shadow_sprite.modulate = Color(0.0, 0.0, 0.0, 0.25)
		_shadow_sprite.position = Vector2(0, 1) * WORLD_PIXEL_SCALE
		_shadow_sprite.scale = Vector2.ONE * WORLD_PIXEL_SCALE
		_shadow_sprite.z_index = -1
		_shadow_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_shadow_sprite)

		_appearance_root = Node2D.new()
		_appearance_root.scale = Vector2.ONE * appearance_scale
		_appearance_root.visible = false
		add_child(_appearance_root)
		_rebuild_appearance_layers()
		_update_sprite()

	func _physics_process(delta: float) -> void:
		var horizontal := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
		var vertical := Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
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
			if absf(horizontal) > absf(vertical):
				direction = Vector2(signf(horizontal), 0.0)
			else:
				direction = Vector2(0.0, signf(vertical))

		if direction != Vector2.ZERO:
			facing = direction
			velocity = direction * MOVE_SPEED
			_walk_animation_time = fmod(
				_walk_animation_time + delta,
				WALK_FRAME_DURATION * WALK_FRAME_COUNT
			)
			_walk_animation_frame = int(floor(_walk_animation_time / WALK_FRAME_DURATION))
		else:
			velocity = Vector2.ZERO
			_walk_animation_time = 0.0
			_walk_animation_frame = -1

		move_and_slide()
		z_index = clampi(roundi(global_position.y), 0, 4095)
		_update_sprite()

	func _rebuild_appearance_layers() -> void:
		if _appearance_root == null:
			return
		for child in _appearance_root.get_children():
			_appearance_root.remove_child(child)
			child.queue_free()
		_appearance_layer_nodes.clear()

		if _appearance == null or not _appearance.validate():
			_appearance_root.visible = false
			push_warning("Player appearance is missing or has incompatible sprite layers.")
			return

		for layer in _appearance.get_layers_in_draw_order():
			if layer == null:
				continue
			var layer_sprite := Sprite2D.new()
			layer_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			layer_sprite.position = layer.offset
			layer_sprite.z_index = layer.draw_order
			layer_sprite.centered = true
			_appearance_root.add_child(layer_sprite)
			_appearance_layer_nodes.append({
				"layer": layer,
				"sprite": layer_sprite
			})

		# Anchor all paper-doll layers to the bottom of the base's visible pixels,
		# not the edge of its transparent canvas padding.
		var base_layer := _appearance.get_layer("base")
		var south_idle := base_layer.get_frame_texture("south", "idle")
		if south_idle != null:
			var base_image := south_idle.get_image()
			var visible_rect := base_image.get_used_rect()
			if visible_rect.size.y > 0:
				var visible_bottom := visible_rect.position.y + visible_rect.size.y
				_appearance_root.position.y = (
					float(base_layer.canvas_size.y) * 0.5 - float(visible_bottom)
				) * appearance_scale

		_appearance_root.visible = not _appearance_layer_nodes.is_empty()

	func _update_sprite() -> void:
		if _appearance_root == null or _appearance_layer_nodes.is_empty():
			return

		var direction_key := "south"
		if facing == Vector2.UP:
			direction_key = "north"
		elif facing.x < 0.0:
			direction_key = "west"
		elif facing.x > 0.0:
			direction_key = "east"

		var frame_key := "idle"
		if _walk_animation_frame >= 0:
			frame_key = "walk_%d" % _walk_animation_frame

		for layer_entry in _appearance_layer_nodes:
			var layer := layer_entry["layer"] as TrainerCosmeticLayer
			var layer_sprite := layer_entry["sprite"] as Sprite2D
			var layer_texture := layer.get_frame_texture(direction_key, frame_key)
			layer_sprite.texture = layer_texture
			layer_sprite.visible = layer_texture != null


var starter_name := ""
var _tiles: Array = []
var _world_texture_cache: Dictionary = {}
var _ground_layer: TileMapLayer
var _terrain_layer: TileMapLayer
var _tall_grass_layer: Node2D
var _y_sort_objects: Node2D
var _grass_fill_coords := Vector2i(-1, -1)
var _path_fill_coords := Vector2i(-1, -1)
var _water_fill_coords := Vector2i(-1, -1)
var _sub_viewport: SubViewport
var _world_root: Node2D
var _player: PlayerCharacter
var _sign_position := Vector2.ZERO
var _route_two_sign_position := Vector2.ZERO
var _notice_panel: PanelContainer
var _notice_label: Label
var _notice_anchor_position := Vector2.ZERO
var _dismiss_notice_on_movement := false
var _player_shadow_texture: ImageTexture


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_viewport()
	_build_terrain()
	_build_props()
	_build_player()
	_build_hud()


func _build_viewport() -> void:
	_sub_viewport = SubViewport.new()
	_sub_viewport.size = VIEWPORT_SIZE
	_sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_sub_viewport.canvas_item_default_texture_filter = (
		Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	)
	_sub_viewport.disable_3d = true
	# Interpolation and nearest filtering avoid independent player/camera pixel quantization.
	_sub_viewport.snap_2d_transforms_to_pixel = false
	_sub_viewport.snap_2d_vertices_to_pixel = false
	add_child(_sub_viewport)

	_world_root = Node2D.new()
	_world_root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	_sub_viewport.add_child(_world_root)

	# Display the native 1920x1080 world render without a second pixel-scaling pass.
	# Nearest-neighbour filtering keeps the 32px tile artwork crisp.
	var viewport_display := TextureRect.new()
	viewport_display.texture = _sub_viewport.get_texture()
	viewport_display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	viewport_display.stretch_mode = TextureRect.STRETCH_SCALE
	viewport_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	viewport_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(viewport_display)
	move_child(viewport_display, 0)

func _make_ascii_texture(rows: Array, pixel_scale: int = 1) -> ImageTexture:
	if rows.is_empty() or pixel_scale < 1:
		return null

	# Keep these textures at native source resolution. Sprite2D applies the world
	# transform separately so source pixels reach the screen at an exact integer scale.
	var cache_key := str(pixel_scale) + ":"
	for row_value in rows:
		cache_key += str(row_value) + "\n"
	if _world_texture_cache.has(cache_key):
		return _world_texture_cache[cache_key] as ImageTexture

	var width := 0
	for row_value in rows:
		width = maxi(width, str(row_value).length())
	var height := rows.size()
	var image := Image.create(width * pixel_scale, height * pixel_scale, false, Image.FORMAT_RGBA8)
	image.fill(PALETTE["transparent"])
	for y in range(height):
		var row_text := str(rows[y])
		for x in range(row_text.length()):
			var glyph := row_text.substr(x, 1)
			var palette_key := str(ASCII_COLOR_KEYS.get(glyph, "transparent"))
			if palette_key == "transparent":
				continue
			image.fill_rect(
				Rect2i(x * pixel_scale, y * pixel_scale, pixel_scale, pixel_scale),
				PALETTE[palette_key]
			)

	var texture := ImageTexture.create_from_image(image)
	_world_texture_cache[cache_key] = texture
	return texture


func _make_pixel_texture(image: Image) -> ImageTexture:
	if image == null or image.is_empty():
		return null
	# The key includes the exact RGBA bytes, so duplicate cosmetics share textures.
	var cache_key := "pixel:%dx%d:" % [image.get_width(), image.get_height()]
	cache_key += image.get_data().hex_encode()
	if _world_texture_cache.has(cache_key):
		return _world_texture_cache[cache_key] as ImageTexture
	var texture := ImageTexture.create_from_image(image)
	_world_texture_cache[cache_key] = texture
	return texture


func _make_ascii_texture_variants(variants: Array) -> Array:
	var textures: Array = []
	for rows in variants:
		textures.append(_make_ascii_texture(rows))
	return textures


func _build_terrain() -> void:
	_tiles.clear()
	for y in range(MAP_HEIGHT):
		var row: Array[String] = []
		for x in range(MAP_WIDTH):
			row.append("grass")
		_tiles.append(row)

	# Keep the existing Route 1 layout and gameplay cell data; render it through
	# the imported village TileSet rather than procedurally generated ASCII tiles.
	_paint_ascii_terrain(Vector2i(18, 8), TALL_GRASS_PATCH_A, {"G": "tall_grass"})
	_paint_ascii_terrain(Vector2i(36, 12), TALL_GRASS_PATCH_B, {"G": "tall_grass"})
	_paint_ascii_terrain(Vector2i(3, 11), TALL_GRASS_PATCH_C, {"G": "tall_grass"})
	_paint_ascii_terrain(Vector2i(43, 9), POND_ART, {"W": "water"})

	# Main east-west lane, central route, and two-tile doorway lead.
	_paint_rect(Rect2i(30, 0, 3, 31), "path")
	_paint_rect(Rect2i(10, 30, 45, 3), "path")
	_paint_rect(Rect2i(13, 24, 2, 7), "path")
	_paint_rect(Rect2i(30, 20, 15, 2), "path")

	_build_tileset_map()

func _paint_ascii_terrain(origin: Vector2i, rows: Array, char_types: Dictionary) -> void:
	for y in range(rows.size()):
		var row_text := str(rows[y])
		for x in range(row_text.length()):
			var glyph := row_text.substr(x, 1)
			var tile_type := str(char_types.get(glyph, ""))
			if not tile_type.is_empty():
				_set_tile(origin.x + x, origin.y + y, tile_type)


func _find_full_terrain_tile(
	tile_set: TileSet,
	source_id: int,
	terrain_id: int
) -> Vector2i:
	if not tile_set.has_source(source_id):
		return Vector2i(-1, -1)
	var atlas_source := tile_set.get_source(source_id) as TileSetAtlasSource
	if atlas_source == null:
		return Vector2i(-1, -1)

	# Read the real terrain metadata from the imported .tres. A center-fill tile
	# is one whose center and all four terrain peering corners match the terrain.
	var corner_bits := [
		TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
		TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER,
		TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER,
		TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER
	]
	# TileSetAtlasSource inherits tile enumeration from TileSetSource.
	# get_tile_id(index) returns the atlas coordinates for each defined tile.
	for tile_index in range(atlas_source.get_tiles_count()):
		var atlas_coords: Vector2i = atlas_source.get_tile_id(tile_index)
		var tile_data := atlas_source.get_tile_data(atlas_coords, 0)
		if tile_data == null:
			continue
		if tile_data.get_terrain_set() != 0 or tile_data.get_terrain() != terrain_id:
			continue
		var is_full_tile := true
		for corner_bit in corner_bits:
			if (
				not tile_data.is_valid_terrain_peering_bit(corner_bit)
				or tile_data.get_terrain_peering_bit(corner_bit) != terrain_id
			):
				is_full_tile = false
				break
		if is_full_tile:
			return atlas_coords
	return Vector2i(-1, -1)


func _build_tileset_map() -> void:
	# Keep the supplied warm-season ground and animated-water atlases. The winter
	# atlas is retained in the imported resource but not used for this route.
	var runtime_tileset := VILLAGE_GROUND_TILE_SET.duplicate() as TileSet
	if runtime_tileset.has_source(1):
		runtime_tileset.remove_source(1)

	# Discover center-fill atlas tiles from TileData instead of guessing atlas
	# coordinates. These are guaranteed full-terrain tiles for the base fills.
	_grass_fill_coords = _find_full_terrain_tile(runtime_tileset, 0, 0)
	_path_fill_coords = _find_full_terrain_tile(runtime_tileset, 0, VILLAGE_DIRT_TERRAIN_ID)
	_water_fill_coords = _find_full_terrain_tile(runtime_tileset, 2, 5)
	if (
		_grass_fill_coords == Vector2i(-1, -1)
		or _path_fill_coords == Vector2i(-1, -1)
		or _water_fill_coords == Vector2i(-1, -1)
	):
		push_error("Starter Village TileSet is missing a full center tile for grass, dirt, or water.")
		return

	# Ground is a guaranteed full-map underlay. Never run autoterrain over this
	# layer: every one of the 64x44 cells receives a real grass tile first.
	_ground_layer = TileMapLayer.new()
	_ground_layer.name = "Ground"
	_ground_layer.tile_set = runtime_tileset
	_ground_layer.z_index = -20
	_ground_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_world_root.add_child(_ground_layer)

	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			_ground_layer.set_cell(Vector2i(x, y), 0, _grass_fill_coords)

	# Dirt trails and pond water sit on their own overlay. Each cell is seeded with a
	# known full-terrain tile before Godot chooses its connected corner variant.
	_terrain_layer = TileMapLayer.new()
	_terrain_layer.name = "Terrain"
	_terrain_layer.tile_set = runtime_tileset
	_terrain_layer.z_index = -19
	_terrain_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_world_root.add_child(_terrain_layer)

	var path_cells: Array[Vector2i] = []
	var water_cells: Array[Vector2i] = []
	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			var cell := Vector2i(x, y)
			match get_tile_type(cell):
				"path":
					path_cells.append(cell)
					_terrain_layer.set_cell(cell, 0, _path_fill_coords)
				"water":
					water_cells.append(cell)
					_terrain_layer.set_cell(cell, 2, _water_fill_coords)

	# Terrain ID 1 is "Dirt" in the imported .tres; ID 2 is the grey stone path.
	# Keep center fills where an edge/corner combination has no exact variant.
	_terrain_layer.set_cells_terrain_connect(path_cells, 0, VILLAGE_DIRT_TERRAIN_ID)
	_terrain_layer.set_cells_terrain_connect(water_cells, 0, 5)

	_tall_grass_layer = Node2D.new()
	_tall_grass_layer.name = "TallGrass"
	_tall_grass_layer.z_index = -18
	_world_root.add_child(_tall_grass_layer)

	_y_sort_objects = Node2D.new()
	_y_sort_objects.name = "YSortObjects"
	_y_sort_objects.y_sort_enabled = true
	_world_root.add_child(_y_sort_objects)

	_build_tall_grass_overlays()


func _build_tall_grass_overlays() -> void:
	# Shift only the near-black inner blade shadows toward forest green.
	var grass_shader := Shader.new()
	grass_shader.code = "shader_type canvas_item;\nvoid fragment() {\nvec4 texel = texture(TEXTURE, UV);\nfloat luminance = dot(texel.rgb, vec3(0.2126, 0.7152, 0.0722));\nfloat shadow_mask = (1.0 - smoothstep(0.035, 0.24, luminance)) * texel.a;\nvec3 forest_green = vec3(0.055, 0.19, 0.075);\ntexel.rgb = mix(texel.rgb, forest_green, shadow_mask * 0.9);\nCOLOR = texel * COLOR;\n}\n"
	var grass_material := ShaderMaterial.new()
	grass_material.shader = grass_shader

	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			if get_tile_type(Vector2i(x, y)) != "tall_grass":
				continue
			var tuft := Sprite2D.new()
			tuft.texture = VILLAGE_TALL_GRASS_TEXTURES[
				posmod(x * 7 + y * 11, VILLAGE_TALL_GRASS_TEXTURES.size())
			]
			tuft.position = Vector2(
				(float(x) + 0.5) * TILE_SIZE,
				(float(y) + 0.5) * TILE_SIZE
			)
			tuft.z_index = clampi(roundi(tuft.position.y), 0, 4095)
			tuft.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tuft.material = grass_material
			_tall_grass_layer.add_child(tuft)

func _process(_delta: float) -> void:
	if (
		_notice_panel != null
		and _notice_panel.visible
		and _dismiss_notice_on_movement
		and _player != null
		and should_dismiss_notice(
			_player.global_position,
			_notice_anchor_position,
			_player.velocity.length_squared() > 0.01
		)
	):
		_hide_notice()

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
	return ["grass", "path", "tall_grass"].has(get_tile_type(tile))


func _build_props() -> void:
	# Keep the small player shadow, but use the supplied pack for all environment art.
	_player_shadow_texture = _make_ascii_texture(PLAYER_SHADOW_ART, 2)

	for tree_tile in TREE_POSITIONS + TREE_SECONDARY_POSITIONS:
		var tree := StaticBody2D.new()
		tree.position = Vector2(
			(float(tree_tile.x) + 0.5) * TILE_SIZE,
			(float(tree_tile.y) + 0.5) * TILE_SIZE
		)
		tree.z_index = clampi(roundi(tree.position.y), 0, 4095)
		var tree_texture := VILLAGE_TREE_TEXTURES[
			posmod(tree_tile.x * 3 + tree_tile.y, VILLAGE_TREE_TEXTURES.size())
		]
		var tree_sprite := Sprite2D.new()
		tree_sprite.texture = tree_texture
		tree_sprite.position.y = -float(tree_texture.get_height()) * 0.5
		tree_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tree.add_child(tree_sprite)
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14, 7)
		collision.shape = shape
		collision.position = Vector2(0, -3)
		tree.add_child(collision)
		_y_sort_objects.add_child(tree)

	# The house uses the same bottom-centred doorway anchor as the old cabin.
	var cabin := StaticBody2D.new()
	cabin.position = Vector2(14.0 * TILE_SIZE, 24.0 * TILE_SIZE)
	cabin.z_index = clampi(roundi(cabin.position.y), 0, 4095)
	var cabin_sprite := Sprite2D.new()
	cabin_sprite.texture = VILLAGE_HOUSE_TEXTURE
	cabin_sprite.centered = false
	cabin_sprite.position = Vector2(-26, -62)
	cabin_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cabin.add_child(cabin_sprite)
	_add_body_collision(cabin, Vector2(0, -24), Vector2(52, 12))
	_add_body_collision(cabin, Vector2(-20, -8), Vector2(12, 16))
	_add_body_collision(cabin, Vector2(20, -8), Vector2(12, 16))
	_y_sort_objects.add_child(cabin)

	var sign := StaticBody2D.new()
	_sign_position = Vector2(36.5 * TILE_SIZE, 29.0 * TILE_SIZE)
	sign.position = _sign_position
	sign.z_index = clampi(roundi(sign.position.y), 0, 4095)
	var sign_sprite := Sprite2D.new()
	sign_sprite.texture = VILLAGE_SIGN_TEXTURE
	sign_sprite.position = Vector2(0, -11)
	sign_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sign.add_child(sign_sprite)
	_add_body_collision(sign, Vector2(0, -3), Vector2(8, 6))
	_y_sort_objects.add_child(sign)

	# Route 2 signpost marks the northern trail beyond the forest opening.
	_route_two_sign_position = Vector2(33.0 * TILE_SIZE, 2.5 * TILE_SIZE)
	var route_sign := StaticBody2D.new()
	route_sign.position = _route_two_sign_position
	route_sign.z_index = clampi(roundi(route_sign.position.y), 0, 4095)
	var route_sign_sprite := Sprite2D.new()
	route_sign_sprite.texture = VILLAGE_SIGN_TEXTURE
	route_sign_sprite.position = Vector2(0, -11)
	route_sign_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	route_sign.add_child(route_sign_sprite)
	_add_body_collision(route_sign, Vector2(0, -3), Vector2(8, 6))
	_y_sort_objects.add_child(route_sign)

	_build_ambient_props()
	_build_water_collision()

	# Leave the three-tile opening at the end of the north road.
	_add_boundary_wall(Vector2(15.0 * TILE_SIZE, -6), Vector2(30.0 * TILE_SIZE, 12))
	_add_boundary_wall(Vector2(48.5 * TILE_SIZE, -6), Vector2(31.0 * TILE_SIZE, 12))
	_add_boundary_wall(
		Vector2(MAP_PIXEL_SIZE.x * 0.5, MAP_PIXEL_SIZE.y + 6),
		Vector2(MAP_PIXEL_SIZE.x, 12)
	)
	_add_boundary_wall(Vector2(-6, MAP_PIXEL_SIZE.y * 0.5), Vector2(12, MAP_PIXEL_SIZE.y))
	_add_boundary_wall(
		Vector2(MAP_PIXEL_SIZE.x + 6, MAP_PIXEL_SIZE.y * 0.5),
		Vector2(12, MAP_PIXEL_SIZE.y)
	)
	_build_north_exit()

func _build_ambient_props() -> void:
	# Flowers remain sparse object sprites; they are never used as the ground fill.
	for tile in FLOWER_PATCH_POSITIONS:
		var flowers := Node2D.new()
		flowers.position = Vector2(
			(float(tile.x) + 1.0) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		flowers.z_index = clampi(roundi(flowers.position.y), 0, 4095)
		var flower_sprite := Sprite2D.new()
		flower_sprite.texture = VILLAGE_FLOWERS_TEXTURE
		flower_sprite.position.y = -7
		flower_sprite.flip_h = posmod(tile.x + tile.y, 2) == 0
		flower_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		flowers.add_child(flower_sprite)
		_tall_grass_layer.add_child(flowers)

	for tile in VILLAGE_BUSH_POSITIONS:
		if not ["grass", "tall_grass"].has(get_tile_type(tile)):
			continue
		var bush := Sprite2D.new()
		bush.texture = VILLAGE_BUSH_TEXTURE
		bush.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE - 8
		)
		bush.z_index = clampi(roundi(bush.position.y), 0, 4095)
		bush.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tall_grass_layer.add_child(bush)

	for tile in BOULDER_POSITIONS:
		var boulder := StaticBody2D.new()
		boulder.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		boulder.z_index = clampi(roundi(boulder.position.y), 0, 4095)
		var boulder_sprite := Sprite2D.new()
		boulder_sprite.texture = VILLAGE_ROCK_TEXTURE
		boulder_sprite.position.y = -6
		boulder_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		boulder.add_child(boulder_sprite)
		_add_body_collision(boulder, Vector2.ZERO, Vector2(10, 6))
		_y_sort_objects.add_child(boulder)

	for tile in BENCH_POSITIONS:
		var bench := StaticBody2D.new()
		bench.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		bench.z_index = clampi(roundi(bench.position.y), 0, 4095)
		var bench_sprite := Sprite2D.new()
		bench_sprite.texture = VILLAGE_BENCH_TEXTURE
		bench_sprite.position.y = -8
		bench_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bench.add_child(bench_sprite)
		_add_body_collision(bench, Vector2(0, 2), Vector2(28, 5))
		_y_sort_objects.add_child(bench)

	# Connected three-sided cottage yard, with an open gate facing the path.
	for tile in YARD_FENCE_VERTICAL_POSITIONS:
		_add_yard_fence_segment(tile, VILLAGE_FENCE_VERTICAL_TEXTURE, Vector2(4, 14))
	for tile in YARD_FENCE_HORIZONTAL_POSITIONS:
		_add_yard_fence_segment(tile, VILLAGE_FENCE_TEXTURE, Vector2(14, 4))
	for tile in YARD_FENCE_POST_POSITIONS:
		var post := StaticBody2D.new()
		post.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		post.z_index = clampi(roundi(post.position.y), 0, 4095)
		var post_sprite := Sprite2D.new()
		post_sprite.texture = VILLAGE_FENCE_POST_TEXTURE
		post_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		post.add_child(post_sprite)
		_add_body_collision(post, Vector2.ZERO, Vector2(6, 6))
		_y_sort_objects.add_child(post)

	var yard_gate := Sprite2D.new()
	yard_gate.texture = VILLAGE_FENCE_GATE_TEXTURE
	yard_gate.position = Vector2(
		(float(YARD_FENCE_GATE_POSITION.x) + 0.5) * TILE_SIZE,
		(float(YARD_FENCE_GATE_POSITION.y) + 0.5) * TILE_SIZE - 1
	)
	yard_gate.z_index = clampi(roundi(yard_gate.position.y), 0, 4095)
	yard_gate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_y_sort_objects.add_child(yard_gate)

	for tile in PEBBLE_POSITIONS:
		var pebble := Node2D.new()
		pebble.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		pebble.z_index = clampi(roundi(pebble.position.y), 0, 4095)
		var pebble_sprite := Sprite2D.new()
		pebble_sprite.texture = VILLAGE_SMALL_ROCK_TEXTURE
		pebble_sprite.position.y = -2
		pebble_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pebble.add_child(pebble_sprite)
		_y_sort_objects.add_child(pebble)

	for tile in POND_REED_POSITIONS:
		var reeds := Sprite2D.new()
		reeds.texture = VILLAGE_REEDS_TEXTURE
		reeds.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE - 7
		)
		reeds.z_index = clampi(roundi(reeds.position.y), 0, 4095)
		reeds.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_y_sort_objects.add_child(reeds)

	for tile in POND_LILY_PAD_POSITIONS:
		var lily := Sprite2D.new()
		lily.texture = VILLAGE_LILY_PAD_TEXTURE
		lily.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		lily.z_index = clampi(roundi(lily.position.y), 0, 4095)
		lily.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_y_sort_objects.add_child(lily)

	for tile in POND_FLOWER_LILY_POSITIONS:
		var lily_flower := Sprite2D.new()
		lily_flower.texture = VILLAGE_LILY_PAD_FLOWER_TEXTURE
		lily_flower.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		lily_flower.z_index = clampi(roundi(lily_flower.position.y), 0, 4095)
		lily_flower.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_y_sort_objects.add_child(lily_flower)

	# Genuine four-frame village animals: a chicken by the cottage and a duck in the pond.
	var chicken := AnimatedSprite2D.new()
	chicken.sprite_frames = _make_looping_sprite_frames(
		VILLAGE_CHICKEN_IDLE_SHEET, Vector2i(16, 16), 4, 4.0
	)
	chicken.position = Vector2(16.5 * TILE_SIZE, 27.0 * TILE_SIZE)
	chicken.z_index = clampi(roundi(chicken.position.y), 0, 4095)
	chicken.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_y_sort_objects.add_child(chicken)
	chicken.play("idle")

	var duck := AnimatedSprite2D.new()
	duck.sprite_frames = _make_looping_sprite_frames(
		VILLAGE_DUCK_SWIM_SHEET, Vector2i(18, 16), 4, 4.0
	)
	duck.position = Vector2(52.0 * TILE_SIZE, 17.5 * TILE_SIZE)
	duck.z_index = clampi(roundi(duck.position.y), 0, 4095)
	duck.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_y_sort_objects.add_child(duck)
	duck.play("idle")

	for tile in LEDGE_POSITIONS:
		var ledge_position := Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		var ledge := StaticBody2D.new()
		ledge.position = ledge_position
		ledge.z_index = clampi(roundi(ledge.position.y), 0, 4095)
		var ledge_sprite := Sprite2D.new()
		ledge_sprite.texture = VILLAGE_LEDGE_TEXTURE
		ledge_sprite.position.y = -10
		ledge_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ledge.add_child(ledge_sprite)
		_add_body_collision(ledge, Vector2.ZERO, Vector2(24, 5))
		var ledge_area := Area2D.new()
		ledge_area.collision_layer = 0
		ledge_area.collision_mask = 1
		var ledge_area_shape := CollisionShape2D.new()
		var ledge_trigger := RectangleShape2D.new()
		ledge_trigger.size = Vector2(34, 12)
		ledge_area_shape.shape = ledge_trigger
		ledge_area.add_child(ledge_area_shape)
		ledge_area.body_entered.connect(_on_jump_ledge_entered.bind(ledge_position))
		ledge.add_child(ledge_area)
		_y_sort_objects.add_child(ledge)

func _add_yard_fence_segment(
	tile: Vector2i,
	texture: Texture2D,
	collision_size: Vector2
) -> void:
	var fence := StaticBody2D.new()
	fence.position = Vector2(
		(float(tile.x) + 0.5) * TILE_SIZE,
		(float(tile.y) + 0.5) * TILE_SIZE
	)
	fence.z_index = clampi(roundi(fence.position.y), 0, 4095)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fence.add_child(sprite)
	_add_body_collision(fence, Vector2(0, 2), collision_size)
	_y_sort_objects.add_child(fence)


func _make_looping_sprite_frames(
	sheet: Texture2D,
	frame_size: Vector2i,
	frame_count: int,
	frames_per_second: float
) -> SpriteFrames:
	var sprite_frames := SpriteFrames.new()
	if sprite_frames.has_animation("default"):
		sprite_frames.remove_animation("default")
	sprite_frames.add_animation("idle")
	sprite_frames.set_animation_speed("idle", frames_per_second)
	sprite_frames.set_animation_loop("idle", true)
	for frame_index in range(frame_count):
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = sheet
		atlas_frame.region = Rect2(
			float(frame_index * frame_size.x),
			0.0,
			float(frame_size.x),
			float(frame_size.y)
		)
		sprite_frames.add_frame("idle", atlas_frame)
	return sprite_frames


func _on_jump_ledge_entered(body: Node2D, ledge_position: Vector2) -> void:
	if body != _player or _player.facing != Vector2.DOWN:
		return
	if _player.global_position.y >= ledge_position.y:
		return
	_player.global_position = Vector2(_player.global_position.x, ledge_position.y + 12.0 * WORLD_PIXEL_SCALE)
	_player.velocity = Vector2.ZERO
	_player.reset_physics_interpolation()


func _build_north_exit() -> void:
	var exit_area := Area2D.new()
	exit_area.position = Vector2(31.5 * TILE_SIZE, 1.0 * TILE_SIZE)
	exit_area.collision_layer = 0
	exit_area.collision_mask = 1
	var exit_shape := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(44, 32) * WORLD_PIXEL_SCALE
	exit_shape.shape = shape
	exit_area.add_child(exit_shape)
	exit_area.body_entered.connect(_on_route_two_entered)
	_world_root.add_child(exit_area)


func _on_route_two_entered(body: Node2D) -> void:
	if body != _player:
		return
	_player.global_position = Vector2(31.5 * TILE_SIZE, 3.5 * TILE_SIZE)
	_player.velocity = Vector2.ZERO
	_player.facing = Vector2.DOWN
	_player.reset_physics_interpolation()
	_show_notice("ROUTE 2\nThe northern trail is not open yet.")


static func should_dismiss_notice(
	player_position: Vector2,
	anchor_position: Vector2,
	is_moving: bool = false
) -> bool:
	return is_moving or player_position.distance_to(anchor_position) >= NOTICE_DISMISS_DISTANCE


func _show_notice(message: String) -> void:
	if _notice_label == null or _notice_panel == null or _player == null:
		return
	_notice_label.text = message
	_notice_anchor_position = _player.global_position
	_dismiss_notice_on_movement = true
	_notice_panel.visible = true


func _hide_notice() -> void:
	if _notice_panel != null:
		_notice_panel.visible = false
	_dismiss_notice_on_movement = false


func _add_body_collision(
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


func _build_water_collision() -> void:
	for y in range(MAP_HEIGHT):
		var x := 0
		while x < MAP_WIDTH:
			if get_tile_type(Vector2i(x, y)) != "water":
				x += 1
				continue
			var run_start := x
			while x < MAP_WIDTH and get_tile_type(Vector2i(x, y)) == "water":
				x += 1
			var run_width := x - run_start
			_add_boundary_wall(
				Vector2(
					(float(run_start) + float(run_width) * 0.5) * TILE_SIZE,
					(float(y) + 0.5) * TILE_SIZE
				),
				Vector2(float(run_width) * TILE_SIZE, TILE_SIZE)
			)


func _add_boundary_wall(wall_position: Vector2, wall_size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.position = wall_position
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = wall_size
	collision.shape = shape
	wall.add_child(collision)
	_world_root.add_child(wall)


func _build_player() -> void:
	_player = PlayerCharacter.new()
	_player.appearance_scale = PLAYER_APPEARANCE_SCALE
	_player.set_shadow_texture(_player_shadow_texture)
	var default_appearance := TrainerCosmeticCatalog.create_default_appearance(
		Callable(self, "_make_pixel_texture")
	)
	if default_appearance == null or not default_appearance.validate():
		push_error("Could not load the PixelLab player sprite assets.")
	_player.set_appearance(default_appearance)
	_player.position = Vector2(32.0 * TILE_SIZE, 31.5 * TILE_SIZE)
	_player.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	_player.z_index = clampi(roundi(_player.position.y), 0, 4095)
	_y_sort_objects.add_child(_player)
	_player.reset_physics_interpolation()
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = false
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(MAP_PIXEL_SIZE.x)
	camera.limit_bottom = int(MAP_PIXEL_SIZE.y)
	camera.zoom = Vector2.ONE * CAMERA_ZOOM
	_player.add_child(camera)
	camera.make_current()

func set_trainer_appearance(appearance: TrainerAppearance) -> void:
	if _player != null:
		_player.set_appearance(appearance)


func _build_hud() -> void:
	# This HUD is drawn over the native-resolution world in 1920x1080 coordinates.
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)

	var hud_root := Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(hud_root)

	var info_panel := PanelContainer.new()
	info_panel.position = Vector2(32, 32)
	info_panel.size = Vector2.ZERO
	info_panel.custom_minimum_size = Vector2.ZERO
	var info_panel_style := _make_hud_style(
		Color(0.055, 0.12, 0.085, 0.94),
		Color(0.57, 0.72, 0.47, 1.0)
	)
	info_panel_style.set_content_margin_all(28.0)
	info_panel.add_theme_stylebox_override("panel", info_panel_style)
	hud_root.add_child(info_panel)

	var info_column := VBoxContainer.new()
	info_column.add_theme_constant_override("separation", 0)
	info_panel.add_child(info_column)

	var area_label := Label.new()
	area_label.text = "ROUTE 1"
	area_label.add_theme_font_override("font", FONT_PIXEL_BOLD)
	area_label.add_theme_font_size_override("font_size", 44)
	area_label.add_theme_color_override("font_color", Color(0.91, 0.95, 0.80, 1.0))
	info_column.add_child(area_label)

	var starter_label := Label.new()
	starter_label.text = "%s is ready to explore." % starter_name
	starter_label.add_theme_font_override("font", FONT_PIXEL)
	starter_label.add_theme_font_size_override("font_size", 28)
	starter_label.add_theme_color_override("font_color", Color(0.77, 0.86, 0.72, 1.0))
	info_column.add_child(starter_label)

	# Measure after both labels have their fonts and theme overrides. The panel
	# then fits the text plus the 7px logical padding instead of a fixed height.
	info_panel.size = info_panel.get_combined_minimum_size()

	var exit_button := Button.new()
	exit_button.text = "Field Camp"
	exit_button.position = Vector2(1664, 32)
	exit_button.size = Vector2(224, 80)
	exit_button.custom_minimum_size = exit_button.size
	exit_button.focus_mode = Control.FOCUS_ALL
	exit_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	exit_button.add_to_group("game_navigation_primary")
	exit_button.add_theme_font_override("font", FONT_PIXEL_BOLD)
	exit_button.add_theme_font_size_override("font_size", 32)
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
	_notice_panel.anchor_left = 0.20
	_notice_panel.anchor_right = 0.80
	_notice_panel.anchor_top = 0.82
	_notice_panel.anchor_bottom = 0.97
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
	_notice_label.add_theme_font_size_override("font_size", 28)
	_notice_label.add_theme_color_override("font_color", Color(0.91, 0.95, 0.80, 1.0))
	_notice_panel.add_child(_notice_label)

func _make_hud_style(background_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	# Keep the same crisp, visible outline on the Route 1 panel and Field Camp.
	style.set_border_width_all(HUD_BORDER_WIDTH)
	style.set_corner_radius_all(1)
	style.set_content_margin_all(5.0)
	return style


func _on_exit_pressed() -> void:
	exit_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo or key_event.keycode != KEY_E:
		return

	if _notice_panel != null and _notice_panel.visible:
		_hide_notice()
	elif _player != null and _player.global_position.distance_to(_route_two_sign_position) <= 32.0:
		_show_notice("ROUTE 2\nThe northern trail continues beyond Route 1.")
	elif _player != null and _player.global_position.distance_to(_sign_position) <= 32.0:
		_show_notice("ROUTE 1\nA quiet trail through the grasslands.")

	get_viewport().set_input_as_handled()
