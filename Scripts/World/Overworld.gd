extends Control

signal exit_requested

# The main game UI is authored in 1920x1080 coordinates. Keep that intact and
# render the overworld in its own low-resolution viewport, then scale it up.
const VIEWPORT_SIZE := Vector2i(480, 270)
const TILE_SIZE := 16
const HUD_BORDER_WIDTH := 2
const NOTICE_DISMISS_DISTANCE := 20.0
const MAP_WIDTH := 64
const MAP_HEIGHT := 44
const MAP_PIXEL_SIZE := Vector2(MAP_WIDTH * TILE_SIZE, MAP_HEIGHT * TILE_SIZE)
const FONT_PIXEL = preload("res://Fonts/power clear.ttf")
const FONT_PIXEL_BOLD = preload("res://Fonts/power clear bold.ttf")
const TrainerCosmeticLayer = preload("res://Scripts/World/TrainerCosmeticLayer.gd")
const TrainerAppearance = preload("res://Scripts/World/TrainerAppearance.gd")
const TrainerCosmeticCatalog = preload("res://Scripts/World/TrainerCosmeticCatalog.gd")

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

# Paired lower fences now sit above the southern canopy line.
const FENCE_POSITIONS := [
	Vector2i(18, 33), Vector2i(20, 33), Vector2i(22, 33),
	Vector2i(40, 33), Vector2i(42, 33), Vector2i(44, 33)
]
# A short fence gives the open east side of the house a defined yard edge.
const YARD_FENCE_POSITIONS := [Vector2i(20, 26), Vector2i(22, 26)]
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


# 16x24 GBA-style chibi trainer matrices. Each frame has a complete
# one-pixel dark silhouette outline; side frames are mirrored when facing left.
const PLAYER_FRONT_IDLE := [
	"...oooeeeeooo...",
	"..ooeaeeeeaeoo..",
	".ooeaeeeeeeaeoo.",
	".oeeeeeeeeeeeeo.",
	".oeeaaaaaaaeeeo.",
	".oooHHHHHHHHooo.",
	"...oHNNNNNNHo...",
	"...oHNENNENHo...",
	"...oHNENNENHo...",
	"...oHNNNNNNHo...",
	"...oHNNNnNNHo...",
	"...oNNNnnNNNo...",
	".oooooNNNNooooo.",
	".oKKKDDDDDDKKKo.",
	".oKDDDDDDDDDDKo.",
	".oKDDCCCCCCDDKo.",
	".oKDDCCCCCCDDKo.",
	".oNNKKKKKKKKNNo.",
	".oNNCKKKKKKCNNo.",
	".ooooVVVVVVoooo.",
	"....oVVVVVVo....",
	"...ooVVVVVVooo..",
	"...oLLLLoLLLLo..",
	"...oQQQQoQQQQo.."
]
const PLAYER_FRONT_STEP_LEFT := [
	"...oooeeeeooo...",
	"..ooeaeeeeaeoo..",
	".ooeaeeeeeeaeoo.",
	".oeeeeeeeeeeeeo.",
	".oeeaaaaaaaeeeo.",
	".oooHHHHHHHHooo.",
	"...oHNNNNNNHo...",
	"...oHNENNENHo...",
	"...oHNENNENHo...",
	"...oHNNNNNNHo...",
	"...oHNNNnNNHo...",
	"...oNNNnnNNNoooo",
	"...oooNNNNoKKKKo",
	"ooooCDDDDDDKDDKo",
	"oKKKKDDDDDDKDDKo",
	"oKDDKCCCCCCKDDKo",
	"oKDDKCCCCCCKKNNo",
	"oKDDKKKKKKKCoNNo",
	"oNNKKKKKKKKCoooo",
	"oNNoVVVooVVVo...",
	"ooooVVVooVVVo...",
	"..ooVVVooVVVoo..",
	".ooLLLLooLLLLoo.",
	".oQQQQQooQQQQQo."
]
const PLAYER_FRONT_STEP_RIGHT := [
	"...oooeeeeooo...",
	"..ooeaeeeeaeoo..",
	".ooeaeeeeeeaeoo.",
	".oeeeeeeeeeeeeo.",
	".oeeaaaaaaaeeeo.",
	".oooHHHHHHHHooo.",
	"...oHNNNNNNHo...",
	"...oHNENNENHo...",
	"...oHNENNENHo...",
	"...oHNNNNNNHo...",
	"...oHNNNnNNHo...",
	".oooNNNnnNNNo...",
	".oKKKKNNNNooo...",
	".oKDDDDDDDDCoooo",
	".oKDDDDDDDDKKKKo",
	".oKDDKCCCCCKDDKo",
	".oNNKKCCCCCKDDKo",
	".oNNCKKKKKKKDDKo",
	".oooCKKKKKKKKNNo",
	"...ooVVVooVVVNNo",
	"....oVVVooVVVooo",
	"...ooVVVooVVVoo.",
	"..ooLLLLooLLLLoo",
	"..oQQQQQooQQQQQo"
]
const PLAYER_BACK_IDLE := [
	"...oooeeeeooo...",
	"..ooeaeeeeaeoo..",
	".ooeaeeeeeeaeoo.",
	".oeeeeeeeeeeeeo.",
	".oeeaaaaaaaeeeo.",
	".oooHHHHHHHHooo.",
	"...oHHHHHHHHo...",
	"...oHHHHHHHHo...",
	"...oHHaHHaHHo...",
	"...oHHHHHHHHo...",
	"...oHHHHHHHHo...",
	"...oHHHHHHHHo...",
	".ooooKDKKDKoooo.",
	".oKKKCDCCDCKKKo.",
	".oKDDCDDDDCDDKo.",
	".oKDDCDKKDCDDKo.",
	".oKDDCDKKDCDDKo.",
	".oNNKCDCCDCKNNo.",
	".oNNCKKKKKKCNNo.",
	".ooooVVVVVVoooo.",
	"....oVVVVVVo....",
	"...ooVVVVVVooo..",
	"...oLLLLoLLLLo..",
	"...oQQQQoQQQQo.."
]
const PLAYER_BACK_STEP_LEFT := [
	"...oooeeeeooo...",
	"..ooeaeeeeaeoo..",
	".ooeaeeeeeeaeoo.",
	".oeeeeeeeeeeeeo.",
	".oeeaaaaaaaeeeo.",
	".oooHHHHHHHHooo.",
	"...oHHHHHHHHo...",
	"...oHHHHHHHHo...",
	"...oHHaHHaHHo...",
	"...oHHHHHHHHo...",
	"...oHHHHHHHHo...",
	"...oHHHHHHHHoooo",
	"...ooKDKKDKKKKKo",
	"ooooCCDCCDCKDDKo",
	"oKKKKCDDDDCKDDKo",
	"oKDDKCDKKDCKDDKo",
	"oKDDKCDKKDCKKNNo",
	"oKDDKCDCCDCCoNNo",
	"oNNKKKKKKKKCoooo",
	"oNNoVVVooVVVo...",
	"ooooVVVooVVVo...",
	"..ooVVVooVVVoo..",
	".ooLLLLooLLLLoo.",
	".oQQQQQooQQQQQo."
]
const PLAYER_BACK_STEP_RIGHT := [
	"...oooeeeeooo...",
	"..ooeaeeeeaeoo..",
	".ooeaeeeeeeaeoo.",
	".oeeeeeeeeeeeeo.",
	".oeeaaaaaaaeeeo.",
	".oooHHHHHHHHooo.",
	"...oHHHHHHHHo...",
	"...oHHHHHHHHo...",
	"...oHHaHHaHHo...",
	"...oHHHHHHHHo...",
	"...oHHHHHHHHo...",
	".oooHHHHHHHHo...",
	".oKKKKDKKDKoo...",
	".oKDDCDCCDCCoooo",
	".oKDDCDDDDCKKKKo",
	".oKDDCDKKDCKDDKo",
	".oNNKCDKKDCKDDKo",
	".oNNCCDCCDCKDDKo",
	".oooCKKKKKKKKNNo",
	"...ooVVVooVVVNNo",
	"....oVVVooVVVooo",
	"...ooVVVooVVVoo.",
	"..ooLLLLooLLLLoo",
	"..oQQQQQooQQQQQo"
]
const PLAYER_SIDE_IDLE := [
	"...oooeeeeooo...",
	"..ooeaeeeeaeoo..",
	"..oeaeeeeeeaeo..",
	"..oeeeeeeeeeeooo",
	"..ooeeeeeeeaaaeo",
	"..oHHHHHHHHNoooo",
	"..oHHHHHNNNNo...",
	"..oHHHHHNNENo...",
	"..oHHHHHNNENo...",
	"..oHHHHHNNNNo...",
	"..oHHHHHNnNNo...",
	"..oNNNNNnNNNo...",
	"..ooooNNNNooo...",
	"..oKKKDDDKKKo...",
	"..oKDDDDDDDKo...",
	"..oKDDCKKDDKo...",
	"..oKDDCKKDDKoo..",
	"..oNNKCKKKKNNo..",
	"..oNNCCCCCoNNo..",
	"..oooVVVVVVooo..",
	"....oVVVVVVo....",
	"...ooVVVVVVooo..",
	"...oLLLLoLLLLo..",
	"...oQQQQoQQQQo.."
]
const PLAYER_SIDE_STEP_LEFT := [
	"...oooeeeeooo...",
	"..ooeaeeeeaeoo..",
	"..oeaeeeeeeaeo..",
	"..oeeeeeeeeeeooo",
	"..ooeeeeeeeaaaeo",
	"..oHHHHHHHHNoooo",
	"..oHHHHHNNNNo...",
	"..oHHHHHNNENo...",
	"..oHHHHHNNENo...",
	"..oHHHHHNNNNo...",
	"..oHHHHHNnNNo...",
	"..oNNNNNnNNNo...",
	"..ooooNNNKKKo...",
	"..oKKKDDDKDDo...",
	"..oDDKDDDKDDo...",
	"..oDDKCKKKDDoo..",
	"..oDDKCKKKKNNo..",
	"..oNNKCKKCoNNo..",
	"..oNNCCCCCoooo..",
	"..oooVVVVVVo....",
	"....oVVVVVVo....",
	"...ooVVVVVVooo..",
	"..ooLLLLoLLLLoo.",
	"..oQQQQQoQQQQQo."
]
const PLAYER_SIDE_STEP_RIGHT := [
	"...oooeeeeooo...",
	"..ooeaeeeeaeoo..",
	"..oeaeeeeeeaeo..",
	"..oeeeeeeeeeeooo",
	"..ooeeeeeeeaaaeo",
	"..oHHHHHHHHNoooo",
	"..oHHHHHNNNNo...",
	"..oHHHHHNNENo...",
	"..oHHHHHNNENo...",
	"..oHHHHHNNNNo...",
	"..oHHHHHNnNNo...",
	"..oNNNNNnNNNo...",
	"..ooKKKNNNooo...",
	"...oDDDDDCooo...",
	"...oDDDDDKKKo...",
	"...oDDKKKKDDo...",
	"...oNNKKKKDDo...",
	"...oNNCKKKDDoo..",
	"...ooCCCCKKNNo..",
	"...oVVVooVVVNo..",
	"...oVVVooVVVoo..",
	"..ooVVVooVVVooo.",
	".ooLLLLoooLLLLoo",
	".oQQQQQo.oQQQQQo"
]
const PLAYER_ANIMATION_ART := {
	"front_idle": PLAYER_FRONT_IDLE,
	"front_step_left": PLAYER_FRONT_STEP_LEFT,
	"front_step_right": PLAYER_FRONT_STEP_RIGHT,
	"back_idle": PLAYER_BACK_IDLE,
	"back_step_left": PLAYER_BACK_STEP_LEFT,
	"back_step_right": PLAYER_BACK_STEP_RIGHT,
	"side_idle": PLAYER_SIDE_IDLE,
	"side_step_left": PLAYER_SIDE_STEP_LEFT,
	"side_step_right": PLAYER_SIDE_STEP_RIGHT
}


class PlayerCharacter extends CharacterBody2D:
	const MOVE_SPEED := 74.0
	const WALK_FRAME_DURATION := 0.14

	var facing := Vector2.DOWN
	var _sprite: Sprite2D
	var _shadow_sprite: Sprite2D
	var _sprite_textures: Dictionary = {}
	var _appearance: TrainerAppearance
	var _appearance_root: Node2D
	var _appearance_layer_nodes: Array[Dictionary] = []
	var _walk_animation_time := 0.0
	var _walk_animation_frame := 0

	func set_sprite_textures(textures: Dictionary) -> void:
		_sprite_textures = textures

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
		shape.size = Vector2(10, 6)
		collision.shape = shape
		collision.position = Vector2(0, -3)
		add_child(collision)
		_shadow_sprite = Sprite2D.new()
		_shadow_sprite.texture = _sprite_textures.get("shadow") as Texture2D
		_shadow_sprite.modulate = Color(0.0, 0.0, 0.0, 0.25)
		_shadow_sprite.position = Vector2(0, 1)
		_shadow_sprite.z_index = -1
		_shadow_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_shadow_sprite)
		_sprite = Sprite2D.new()
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.position = Vector2(0, -12)
		add_child(_sprite)

		_appearance_root = Node2D.new()
		_appearance_root.position = Vector2(0, -32)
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
			_walk_animation_time = fmod(_walk_animation_time + delta, WALK_FRAME_DURATION * 2.0)
			_walk_animation_frame = 1 + int(floor(_walk_animation_time / WALK_FRAME_DURATION))
		else:
			velocity = Vector2.ZERO
			_walk_animation_time = 0.0
			_walk_animation_frame = 0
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
			if _sprite != null:
				_sprite.visible = true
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

		_appearance_root.visible = not _appearance_layer_nodes.is_empty()
		_sprite.visible = _appearance_layer_nodes.is_empty()

	func _update_sprite() -> void:
		if _sprite == null:
			return
		var direction_key := "front"
		_sprite.flip_h = false
		if facing == Vector2.UP:
			direction_key = "back"
		elif facing.x != 0.0:
			direction_key = "side"
			_sprite.flip_h = facing.x < 0.0
		var frame_key := "idle"
		if _walk_animation_frame == 1:
			frame_key = "step_left"
		elif _walk_animation_frame == 2:
			frame_key = "step_right"
		var next_texture := _sprite_textures.get("%s_%s" % [direction_key, frame_key]) as Texture2D
		if _sprite.texture != next_texture:
			_sprite.texture = next_texture
		_sprite.position.y = -13.0 if _walk_animation_frame == 1 else -12.0
		_appearance_root.position.y = -33.0 if _walk_animation_frame == 1 else -32.0

		var use_modular_appearance := not _appearance_layer_nodes.is_empty()
		_appearance_root.visible = use_modular_appearance
		_sprite.visible = not use_modular_appearance
		if use_modular_appearance:
			for layer_entry in _appearance_layer_nodes:
				var layer := layer_entry["layer"] as TrainerCosmeticLayer
				var layer_sprite := layer_entry["sprite"] as Sprite2D
				var layer_texture := layer.get_frame_texture(direction_key, frame_key)
				layer_sprite.texture = layer_texture
				layer_sprite.visible = layer_texture != null
				layer_sprite.flip_h = direction_key == "side" and facing.x < 0.0


var starter_name := ""
var _tiles: Array = []
var _world_texture_cache: Dictionary = {}
var _tile_textures: Dictionary = {}
var _sub_viewport: SubViewport
var _world_root: Node2D
var _player: PlayerCharacter
var _sign_position := Vector2.ZERO
var _route_two_sign_position := Vector2.ZERO
var _notice_panel: PanelContainer
var _notice_label: Label
var _notice_anchor_position := Vector2.ZERO
var _dismiss_notice_on_movement := false
var _water_overlay_frames: Array[Texture2D] = []
var _water_overlay_sprite: Sprite2D
var _water_animation_timer := 0.0
var _water_animation_frame := 0
var _tree_shadow_texture: ImageTexture
var _house_shadow_texture: ImageTexture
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

	# Display the fixed 480x270 render at the full game viewport size.
	# The TextureRect performs nearest-neighbour scaling; it does not resize
	# the SubViewport itself.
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


func _make_player_texture(rows: Array) -> ImageTexture:
	var transparent_rows: Array = []
	for row_value in rows:
		transparent_rows.append(str(row_value).replace("o", "."))
	return _make_ascii_texture(transparent_rows)


func _make_ascii_texture_variants(variants: Array) -> Array:
	var textures: Array = []
	for rows in variants:
		textures.append(_make_ascii_texture(rows))
	return textures


func _build_terrain() -> void:
	_tiles.clear()
	_tile_textures.clear()
	_tile_textures["grass"] = _make_ascii_texture_variants(GRASS_VARIANTS)
	_tile_textures["path"] = _make_ascii_texture_variants(PATH_VARIANTS)
	_tile_textures["tall_grass"] = _make_ascii_texture_variants(TALL_GRASS_VARIANTS)
	_tile_textures["sand"] = [_make_ascii_texture(SAND_ART)]
	_tile_textures["water"] = [_make_ascii_texture(WATER_ART)]

	for y in range(MAP_HEIGHT):
		var row: Array[String] = []
		for x in range(MAP_WIDTH):
			row.append("grass")
		_tiles.append(row)

	_paint_ascii_terrain(Vector2i(18, 8), TALL_GRASS_PATCH_A, {"G": "tall_grass"})
	_paint_ascii_terrain(Vector2i(36, 12), TALL_GRASS_PATCH_B, {"G": "tall_grass"})
	_paint_ascii_terrain(Vector2i(5, 23), TALL_GRASS_PATCH_C, {"G": "tall_grass"})
	_paint_ascii_terrain(Vector2i(43, 9), POND_ART, {"S": "sand", "W": "water"})

	# Main east-west lane, central route, and two-tile doorway lead.
	_paint_rect(Rect2i(30, 0, 3, 31), "path")
	_paint_rect(Rect2i(10, 30, 45, 3), "path")
	_paint_rect(Rect2i(13, 24, 2, 7), "path")
	_paint_rect(Rect2i(30, 20, 15, 2), "path")
	_build_terrain_texture()


func _get_tile_variant_index(tile_type: String, x: int, y: int) -> int:
	var seed := posmod(x * 37 + y * 61 + x * y * 13, 100)
	match tile_type:
		"grass":
			if seed < 4:
				return 2
			if seed < 22:
				return 1
			if seed < 30:
				return 3
		"path":
			if seed < 5:
				return 1
			if seed < 9:
				return 2
			if seed < 12:
				return 3
		"tall_grass":
			return posmod(x * 3 + y * 5, TALL_GRASS_VARIANTS.size())
	return 0


func _paint_ascii_terrain(origin: Vector2i, rows: Array, char_types: Dictionary) -> void:
	for y in range(rows.size()):
		var row_text := str(rows[y])
		for x in range(row_text.length()):
			var glyph := row_text.substr(x, 1)
			var tile_type := str(char_types.get(glyph, ""))
			if not tile_type.is_empty():
				_set_tile(origin.x + x, origin.y + y, tile_type)


func _build_terrain_texture() -> void:
	var terrain_image := Image.create(
		MAP_WIDTH * TILE_SIZE,
		MAP_HEIGHT * TILE_SIZE,
		false,
		Image.FORMAT_RGBA8
	)
	terrain_image.fill(PALETTE["grass"])
	# Convert each tile variant to an Image exactly once before copying the map.
	var tile_image_cache: Dictionary = {}
	for tile_name in _tile_textures:
		var image_variants: Array = []
		for texture_value in _tile_textures[tile_name]:
			image_variants.append((texture_value as ImageTexture).get_image())
		tile_image_cache[tile_name] = image_variants
	for y in range(MAP_HEIGHT):
		var row: Array = _tiles[y]
		for x in range(MAP_WIDTH):
			var tile_name := str(row[x])
			var image_variants: Array = tile_image_cache[tile_name]
			var variant_index := _get_tile_variant_index(tile_name, x, y)
			var tile_image := image_variants[variant_index] as Image
			terrain_image.blit_rect(
				tile_image,
				Rect2i(0, 0, TILE_SIZE, TILE_SIZE),
				Vector2i(x * TILE_SIZE, y * TILE_SIZE)
			)
	_apply_terrain_edges(terrain_image)
	var terrain_texture := ImageTexture.create_from_image(terrain_image)
	var terrain_sprite := Sprite2D.new()
	terrain_sprite.texture = terrain_texture
	terrain_sprite.centered = false
	terrain_sprite.z_index = -20
	terrain_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_world_root.add_child(terrain_sprite)
	_build_water_overlay_frames()


func _apply_terrain_edges(terrain_image: Image) -> void:
	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			var current := get_tile_type(Vector2i(x, y))
			for direction in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var neighbor := get_tile_type(Vector2i(x, y) + direction)
				if neighbor == current:
					continue
				var edge_color := _get_terrain_edge_color(current, neighbor)
				if edge_color.a <= 0.01:
					continue
				var edge_width := 1
				if current == "water":
					edge_width = 1
				_paint_tile_edge(terrain_image, x, y, direction, edge_color, edge_width)


func _get_terrain_edge_color(current: String, neighbor: String) -> Color:
	if current == "water" and ["sand", "grass", "path"].has(neighbor):
		return PALETTE["water_light"]
	if current == "sand":
		if neighbor == "water":
			return PALETTE["path_light"]
		if ["grass", "tall_grass"].has(neighbor):
			return PALETTE["path_dark"]
		if neighbor == "path":
			return PALETTE["path_light"]
	if current == "path" and ["grass", "tall_grass", "sand"].has(neighbor):
		return PALETTE["path_dark"]
	if current == "grass" and ["path", "sand"].has(neighbor):
		return PALETTE["grass_dark"]
	if current == "tall_grass" and ["path", "sand"].has(neighbor):
		return PALETTE["grass_dark"]
	return PALETTE["transparent"]


func _paint_tile_edge(
	image: Image,
	tile_x: int,
	tile_y: int,
	direction: Vector2i,
	edge_color: Color,
	edge_width: int
) -> void:
	var origin := Vector2i(tile_x * TILE_SIZE, tile_y * TILE_SIZE)
	var edge_rect := Rect2i(origin, Vector2i(TILE_SIZE, edge_width))
	if direction == Vector2i.DOWN:
		edge_rect.position.y += TILE_SIZE - edge_width
	elif direction == Vector2i.LEFT:
		edge_rect.size = Vector2i(edge_width, TILE_SIZE)
	elif direction == Vector2i.RIGHT:
		edge_rect.position.x += TILE_SIZE - edge_width
		edge_rect.size = Vector2i(edge_width, TILE_SIZE)
	image.fill_rect(edge_rect, edge_color)


func _build_water_overlay_frames() -> void:
	_water_overlay_frames.clear()
	var ripple_tiles := [
		_make_ascii_texture(WATER_RIPPLE_FRAMES[0]).get_image(),
		_make_ascii_texture(WATER_RIPPLE_FRAMES[1]).get_image()
	]
	for frame_index in range(2):
		var overlay_image := Image.create(
			MAP_WIDTH * TILE_SIZE,
			MAP_HEIGHT * TILE_SIZE,
			false,
			Image.FORMAT_RGBA8
		)
		overlay_image.fill(PALETTE["transparent"])
		for y in range(MAP_HEIGHT):
			for x in range(MAP_WIDTH):
				if get_tile_type(Vector2i(x, y)) != "water":
					continue
				var seed := posmod(x * 17 + y * 29, 11)
				if seed >= 4:
					continue
				var ripple_index := posmod(seed + x + y + frame_index, 2)
				overlay_image.blit_rect(
					ripple_tiles[ripple_index],
					Rect2i(0, 0, TILE_SIZE, TILE_SIZE),
					Vector2i(x * TILE_SIZE, y * TILE_SIZE)
				)
		_water_overlay_frames.append(ImageTexture.create_from_image(overlay_image))
	_water_overlay_sprite = Sprite2D.new()
	_water_overlay_sprite.texture = _water_overlay_frames[0]
	_water_overlay_sprite.centered = false
	_water_overlay_sprite.z_index = -19
	_water_overlay_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_world_root.add_child(_water_overlay_sprite)


func _process(delta: float) -> void:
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

	if _water_overlay_sprite == null or _water_overlay_frames.size() < 2:
		return
	_water_animation_timer += delta
	if _water_animation_timer < 0.42:
		return
	_water_animation_timer = 0.0
	_water_animation_frame = 1 - _water_animation_frame
	_water_overlay_sprite.texture = _water_overlay_frames[_water_animation_frame]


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


func _build_props() -> void:
	_tree_shadow_texture = _make_ascii_texture(SHADOW_ART, 2)
	_house_shadow_texture = _make_ascii_texture(SHADOW_ART, 2)
	_player_shadow_texture = _make_ascii_texture(PLAYER_SHADOW_ART, 2)
	var tree_textures: Array[ImageTexture] = [
		_make_ascii_texture(TREE_ART, 2),
		_make_ascii_texture(TREE_ART_VARIANT_B, 2),
		_make_ascii_texture(TREE_ART_VARIANT_C, 2)
	]

	for tree_tile in TREE_POSITIONS + TREE_SECONDARY_POSITIONS:
		var tree := StaticBody2D.new()
		tree.position = Vector2(
			(float(tree_tile.x) + 0.5) * TILE_SIZE,
			(float(tree_tile.y) + 0.5) * TILE_SIZE
		)
		tree.z_index = clampi(roundi(tree.position.y), 0, 4095)
		var shadow := Sprite2D.new()
		shadow.texture = _tree_shadow_texture
		shadow.modulate = Color(0.0, 0.0, 0.0, 0.25)
		shadow.position = Vector2(0, 2)
		shadow.z_index = -1
		shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tree.add_child(shadow)
		var sprite := Sprite2D.new()
		sprite.texture = tree_textures[posmod(tree_tile.x * 3 + tree_tile.y, tree_textures.size())]
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.position = Vector2(0, -20)
		tree.add_child(sprite)
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14, 7)
		collision.shape = shape
		collision.position = Vector2(0, -3)
		tree.add_child(collision)
		_world_root.add_child(tree)

	# House origin is the bottom-centre of the doorway. Sprite size is 64x50px.
	# The two-tile path starts at the exact same y coordinate: no grass gap.
	var cabin := StaticBody2D.new()
	cabin.position = Vector2(14.0 * TILE_SIZE, 24.0 * TILE_SIZE)
	cabin.z_index = clampi(roundi(cabin.position.y), 0, 4095)
	var cabin_shadow := Sprite2D.new()
	cabin_shadow.texture = _house_shadow_texture
	cabin_shadow.scale = Vector2(1.9, 1.0)
	cabin_shadow.modulate = Color(0.0, 0.0, 0.0, 0.25)
	cabin_shadow.position = Vector2(0, 2)
	cabin_shadow.z_index = -1
	cabin_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cabin.add_child(cabin_shadow)
	var cabin_sprite := Sprite2D.new()
	cabin_sprite.texture = _make_ascii_texture(CABIN_ART, 2)
	cabin_sprite.centered = false
	cabin_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cabin_sprite.position = Vector2(-32, -50)
	cabin.add_child(cabin_sprite)
	# Block the walls but leave the framed 12x16 doorway open.
	_add_body_collision(cabin, Vector2(0, -24), Vector2(64, 16))
	_add_body_collision(cabin, Vector2(-20, -8), Vector2(24, 16))
	_add_body_collision(cabin, Vector2(20, -8), Vector2(24, 16))
	_world_root.add_child(cabin)

	var sign := StaticBody2D.new()
	_sign_position = Vector2(36.5 * TILE_SIZE, 29.0 * TILE_SIZE)
	sign.position = _sign_position
	sign.z_index = clampi(roundi(sign.position.y), 0, 4095)
	var sign_shadow := Sprite2D.new()
	sign_shadow.texture = _make_ascii_texture(SHADOW_ART, 2)
	sign_shadow.modulate = Color(0.0, 0.0, 0.0, 0.25)
	sign_shadow.position = Vector2(0, 1)
	sign_shadow.z_index = -1
	sign.add_child(sign_shadow)
	var sign_sprite := Sprite2D.new()
	sign_sprite.texture = _make_ascii_texture(SIGN_ART, 2)
	sign_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sign_sprite.position = Vector2(0, -12)
	sign.add_child(sign_sprite)
	var sign_collision := CollisionShape2D.new()
	var sign_shape := RectangleShape2D.new()
	sign_shape.size = Vector2(8, 6)
	sign_collision.shape = sign_shape
	sign_collision.position = Vector2(0, -3)
	sign.add_child(sign_collision)
	_world_root.add_child(sign)

	# Route 2 signpost marks the northern trail beyond the forest opening.
	_route_two_sign_position = Vector2(33.0 * TILE_SIZE, 2.5 * TILE_SIZE)
	var route_sign := StaticBody2D.new()
	route_sign.position = _route_two_sign_position
	route_sign.z_index = clampi(roundi(route_sign.position.y), 0, 4095)
	var route_sign_shadow := Sprite2D.new()
	route_sign_shadow.texture = _make_ascii_texture(SHADOW_ART, 2)
	route_sign_shadow.modulate = Color(0.0, 0.0, 0.0, 0.25)
	route_sign_shadow.position = Vector2(0, 1)
	route_sign_shadow.z_index = -1
	route_sign.add_child(route_sign_shadow)
	var route_sign_sprite := Sprite2D.new()
	route_sign_sprite.texture = _make_ascii_texture(SIGN_ART, 2)
	route_sign_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	route_sign_sprite.position = Vector2(8, -12)
	route_sign.add_child(route_sign_sprite)
	_add_body_collision(route_sign, Vector2(8, -3), Vector2(8, 6))
	_world_root.add_child(route_sign)

	_build_ambient_props()

	# Collision follows only actual water cells, keeping the beach walkable.
	_build_water_collision()
	# Leave a 3-tile opening at the end of the north road.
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
	var flower_texture := _make_ascii_texture(FLOWER_PATCH_ART, 2)
	for tile in FLOWER_PATCH_POSITIONS:
		var flowers := Node2D.new()
		flowers.position = Vector2(
			(float(tile.x) + 1.0) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		flowers.z_index = clampi(roundi(flowers.position.y), 0, 4095)
		var flower_sprite := Sprite2D.new()
		flower_sprite.texture = flower_texture
		flower_sprite.flip_h = posmod(tile.x + tile.y, 2) == 0
		flower_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		flowers.add_child(flower_sprite)
		_world_root.add_child(flowers)

	var boulder_texture := _make_ascii_texture(BOULDER_ART, 2)
	var rock_shadow_texture := _make_ascii_texture(BOULDER_SHADOW_ART, 2)
	for tile in BOULDER_POSITIONS:
		var boulder := StaticBody2D.new()
		boulder.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		boulder.z_index = clampi(roundi(boulder.position.y), 0, 4095)
		var boulder_shadow := Sprite2D.new()
		boulder_shadow.texture = rock_shadow_texture
		boulder_shadow.modulate = Color(0.0, 0.0, 0.0, 0.17)
		boulder_shadow.position = Vector2(0, 5)
		boulder_shadow.z_index = -1
		boulder.add_child(boulder_shadow)
		var boulder_sprite := Sprite2D.new()
		boulder_sprite.texture = boulder_texture
		boulder_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		boulder_sprite.position = Vector2(0, -4)
		boulder.add_child(boulder_sprite)
		_add_body_collision(boulder, Vector2(0, 0), Vector2(12, 7))
		_world_root.add_child(boulder)

	var bench_texture := _make_ascii_texture(BENCH_ART, 2)
	var bench_shadow_texture := _make_ascii_texture(BENCH_SHADOW_ART, 2)
	for tile in BENCH_POSITIONS:
		var bench := StaticBody2D.new()
		bench.position = Vector2(
			(float(tile.x) + 0.5) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		bench.z_index = clampi(roundi(bench.position.y), 0, 4095)
		var bench_shadow := Sprite2D.new()
		bench_shadow.texture = bench_shadow_texture
		bench_shadow.modulate = Color(0.0, 0.0, 0.0, 0.18)
		bench_shadow.position = Vector2(0, 6)
		bench_shadow.z_index = -1
		bench.add_child(bench_shadow)
		var bench_sprite := Sprite2D.new()
		bench_sprite.texture = bench_texture
		bench_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bench_sprite.position = Vector2(0, -3)
		bench.add_child(bench_sprite)
		_add_body_collision(bench, Vector2(0, 2), Vector2(28, 5))
		_world_root.add_child(bench)

	var fence_texture := _make_ascii_texture(FENCE_ART, 2)
	for tile in FENCE_POSITIONS + YARD_FENCE_POSITIONS:
		var fence := StaticBody2D.new()
		fence.position = Vector2(
			(float(tile.x) + 1.0) * TILE_SIZE,
			(float(tile.y) + 0.5) * TILE_SIZE
		)
		fence.z_index = clampi(roundi(fence.position.y), 0, 4095)
		var fence_sprite := Sprite2D.new()
		fence_sprite.texture = fence_texture
		fence_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fence_sprite.position = Vector2(0, -4)
		fence.add_child(fence_sprite)
		_add_body_collision(fence, Vector2(0, 2), Vector2(32, 5))
		_world_root.add_child(fence)

	var pebble_texture := _make_ascii_texture(PEBBLE_ART, 2)
	for tile in PEBBLE_POSITIONS:
		var pebble := Node2D.new()
		pebble.position = Vector2((float(tile.x) + 0.5) * TILE_SIZE, (float(tile.y) + 0.5) * TILE_SIZE)
		pebble.z_index = clampi(roundi(pebble.position.y), 0, 4095)
		var pebble_shadow := Sprite2D.new()
		pebble_shadow.texture = rock_shadow_texture
		pebble_shadow.modulate = Color(0.0, 0.0, 0.0, 0.17)
		pebble_shadow.position = Vector2(0, 4)
		pebble_shadow.z_index = -1
		pebble.add_child(pebble_shadow)
		var pebble_sprite := Sprite2D.new()
		pebble_sprite.texture = pebble_texture
		pebble_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pebble.add_child(pebble_sprite)
		_world_root.add_child(pebble)

	var ledge_texture := _make_ascii_texture(LEDGE_ART, 2)
	for tile in LEDGE_POSITIONS:
		var ledge_position := Vector2((float(tile.x) + 0.5) * TILE_SIZE, (float(tile.y) + 0.5) * TILE_SIZE)
		var ledge := StaticBody2D.new()
		ledge.position = ledge_position
		ledge.z_index = clampi(roundi(ledge.position.y), 0, 4095)
		var ledge_shadow := Sprite2D.new()
		ledge_shadow.texture = _make_ascii_texture(SHADOW_ART, 2)
		ledge_shadow.modulate = Color(0.0, 0.0, 0.0, 0.22)
		ledge_shadow.position = Vector2(0, 3)
		ledge_shadow.z_index = -1
		ledge.add_child(ledge_shadow)
		var ledge_sprite := Sprite2D.new()
		ledge_sprite.texture = ledge_texture
		ledge_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ledge_sprite.position = Vector2(0, -4)
		ledge.add_child(ledge_sprite)
		_add_body_collision(ledge, Vector2.ZERO, Vector2(30, 5))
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
		_world_root.add_child(ledge)


func _on_jump_ledge_entered(body: Node2D, ledge_position: Vector2) -> void:
	if body != _player or _player.facing != Vector2.DOWN:
		return
	if _player.global_position.y >= ledge_position.y:
		return
	_player.global_position = Vector2(_player.global_position.x, ledge_position.y + 12.0)
	_player.velocity = Vector2.ZERO
	_player.reset_physics_interpolation()


func _build_north_exit() -> void:
	var exit_area := Area2D.new()
	exit_area.position = Vector2(31.5 * TILE_SIZE, 1.0 * TILE_SIZE)
	exit_area.collision_layer = 0
	exit_area.collision_mask = 1
	var exit_shape := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(44, 32)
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
	var animation_textures: Dictionary = {}
	for animation_key in PLAYER_ANIMATION_ART:
		animation_textures[str(animation_key)] = _make_player_texture(PLAYER_ANIMATION_ART[animation_key])
	animation_textures["shadow"] = _player_shadow_texture
	_player.set_sprite_textures(animation_textures)
	var default_appearance := TrainerCosmeticCatalog.create_default_appearance(
		Callable(self, "_make_pixel_texture")
	)
	_player.set_appearance(default_appearance)
	_player.position = Vector2(32.0 * TILE_SIZE, 31.5 * TILE_SIZE)
	_player.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	_player.z_index = clampi(roundi(_player.position.y), 0, 4095)
	_world_root.add_child(_player)
	_player.reset_physics_interpolation()
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = false
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(MAP_PIXEL_SIZE.x)
	camera.limit_bottom = int(MAP_PIXEL_SIZE.y)
	camera.zoom = Vector2.ONE
	_player.add_child(camera)
	camera.make_current()


func set_trainer_appearance(appearance: TrainerAppearance) -> void:
	if _player != null:
		_player.set_appearance(appearance)


func _build_hud() -> void:
	# This HUD is drawn in the main viewport over the low-res world texture.
	# Coordinates and font sizes are the 480x270 layout multiplied by four.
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
