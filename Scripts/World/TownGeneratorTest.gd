extends Control

class FenceCornerArt extends Node2D:
	var orientation: String = "corner_top_left"

	const RAIL_OUTLINE := Color(0.20, 0.12, 0.075, 1.0)
	const RAIL_SHADOW := Color(0.35, 0.22, 0.12, 1.0)
	const RAIL_WOOD := Color(0.59, 0.37, 0.20, 1.0)
	const RAIL_HIGHLIGHT := Color(0.82, 0.61, 0.36, 1.0)
	const POST_LIGHT := Color(0.91, 0.70, 0.43, 1.0)

	func _draw() -> void:
		var goes_east := orientation in ["corner_top_left", "corner_bottom_left"]
		var goes_west := orientation in ["corner_top_right", "corner_bottom_right"]
		var goes_north := orientation in ["corner_bottom_left", "corner_bottom_right"]
		var goes_south := orientation in ["corner_top_left", "corner_top_right"]
		var horizontal_start := 0.0 if goes_east else -8.0
		var vertical_start := 0.0 if goes_south else -8.0

		if goes_east or goes_west:
			_draw_horizontal_rail(horizontal_start, 8.0 if goes_east else 0.0, -5.0)
			_draw_horizontal_rail(horizontal_start, 8.0 if goes_east else 0.0, 1.0)
		if goes_north or goes_south:
			_draw_vertical_rail(-5.0, vertical_start, 8.0 if goes_south else 0.0)
			_draw_vertical_rail(1.0, vertical_start, 8.0 if goes_south else 0.0)

		# The central post caps both rails, making the corner a continuous junction.
		draw_rect(Rect2(-4.0, -4.0, 8.0, 8.0), RAIL_OUTLINE)
		draw_rect(Rect2(-3.0, -3.0, 6.0, 6.0), RAIL_WOOD)
		draw_rect(Rect2(-2.0, -3.0, 2.0, 5.0), POST_LIGHT)
		draw_rect(Rect2(1.0, 1.0, 2.0, 2.0), RAIL_SHADOW)

	func _draw_horizontal_rail(x_start: float, x_end: float, y: float) -> void:
		var left := minf(x_start, x_end)
		var rail_width := absf(x_end - x_start)
		if rail_width <= 0.0:
			return
		draw_rect(Rect2(left, y, rail_width, 4.0), RAIL_OUTLINE)
		draw_rect(Rect2(left, y + 1.0, rail_width, 1.0), RAIL_HIGHLIGHT)
		draw_rect(Rect2(left, y + 2.0, rail_width, 1.0), RAIL_WOOD)
		draw_rect(Rect2(left, y + 3.0, rail_width, 1.0), RAIL_SHADOW)

	func _draw_vertical_rail(x: float, y_start: float, y_end: float) -> void:
		var top := minf(y_start, y_end)
		var rail_height := absf(y_end - y_start)
		if rail_height <= 0.0:
			return
		draw_rect(Rect2(x, top, 4.0, rail_height), RAIL_OUTLINE)
		draw_rect(Rect2(x + 1.0, top, 1.0, rail_height), RAIL_HIGHLIGHT)
		draw_rect(Rect2(x + 2.0, top, 1.0, rail_height), RAIL_WOOD)
		draw_rect(Rect2(x + 3.0, top, 1.0, rail_height), RAIL_SHADOW)


class FenceVerticalArt extends Node2D:
	const RAIL_OUTLINE := Color(0.20, 0.12, 0.075, 1.0)
	const RAIL_SHADOW := Color(0.35, 0.22, 0.12, 1.0)
	const RAIL_WOOD := Color(0.59, 0.37, 0.20, 1.0)
	const RAIL_HIGHLIGHT := Color(0.82, 0.61, 0.36, 1.0)

	func _draw() -> void:
		# Two uninterrupted upright rails; the old vertical asset was only a post.
		_draw_vertical_rail(-5.0)
		_draw_vertical_rail(1.0)

	func _draw_vertical_rail(x: float) -> void:
		draw_rect(Rect2(x, -8.0, 4.0, 16.0), RAIL_OUTLINE)
		draw_rect(Rect2(x + 1.0, -8.0, 1.0, 16.0), RAIL_HIGHLIGHT)
		draw_rect(Rect2(x + 2.0, -8.0, 1.0, 16.0), RAIL_WOOD)
		draw_rect(Rect2(x + 3.0, -8.0, 1.0, 16.0), RAIL_SHADOW)


class WanderingTownAnimal extends CharacterBody2D:
	var _sprite: AnimatedSprite2D
	var _randomizer := RandomNumberGenerator.new()
	var _wander_origin := Vector2.ZERO
	var _target_position := Vector2.ZERO
	var _wander_radius := 48.0
	var _walk_speed := 18.0
	var _wait_remaining := 3.0
	var _walk_remaining := 0.0
	var _walking := false
	var _facing_right := true

	func configure(
		frames: SpriteFrames,
		seed_value: int,
		wander_radius: float,
		walk_speed: float
	) -> void:
		_randomizer.seed = seed_value
		_wander_origin = position
		_wander_radius = wander_radius
		_walk_speed = walk_speed
		_sprite = AnimatedSprite2D.new()
		_sprite.sprite_frames = frames
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_sprite)
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(10.0, 7.0)
		collision.shape = shape
		collision.position = Vector2(0.0, 2.0)
		add_child(collision)
		collision_layer = 0
		collision_mask = 1
		_wait_remaining = _randomizer.randf_range(2.0, 6.0)
		_sprite.play("idle_right")

	func _physics_process(delta: float) -> void:
		if _walking:
			_walk_remaining -= delta
			var to_target := _target_position - position
			if to_target.length() <= 2.0 or _walk_remaining <= 0.0:
				_finish_walk()
				return
			if position.distance_to(_wander_origin) >= _wander_radius:
				_finish_walk()
				return
			velocity = to_target.normalized() * _walk_speed
			_facing_right = velocity.x >= 0.0
			_sprite.play("walk_right" if _facing_right else "walk_left")
			move_and_slide()
			if get_slide_collision_count() > 0:
				_finish_walk()
		else:
			velocity = Vector2.ZERO
			_wait_remaining -= delta
			if _wait_remaining <= 0.0:
				_begin_walk()

	func _begin_walk() -> void:
		for attempt in range(10):
			var offset := Vector2(
				_randomizer.randf_range(-_wander_radius, _wander_radius),
				_randomizer.randf_range(-_wander_radius, _wander_radius)
			)
			if offset.length() < 12.0 or offset.length() > _wander_radius:
				continue
			_target_position = _wander_origin + offset
			_walk_remaining = _randomizer.randf_range(0.8, 2.2)
			_walking = true
			return
		_wait_remaining = _randomizer.randf_range(2.0, 5.0)

	func _finish_walk() -> void:
		velocity = Vector2.ZERO
		_walking = false
		_wait_remaining = _randomizer.randf_range(2.5, 7.0)
		_sprite.play("idle_right" if _facing_right else "idle_left")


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
const TOWN_SECONDARY_BUILDING_TEXTURES := {
	"house_small_red": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/house_small_red.png"),
	"house_small_green": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/house_small_green.png"),
	"house_small_blue": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/house_small_blue.png"),
	"house_large_blue": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/house_large_blue.png"),
	"house_large_red": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/house_large_red.png"),
	"shop_bakery": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/shop_bakery.png"),
	"shop_potions": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/shop_potions.png"),
	"shop_smithy_sign": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/shop_smithy_sign.png")
}
const TOWN_WINTER_MAIN_BUILDING_TEXTURES := {
	"orchard": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_red_winter.png"),
	"farmstead": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/barn_winter.png"),
	"market": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/shop_bakery_winter.png"),
	"lakeside": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_blue_winter.png"),
	"woodland": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/inn_winter.png"),
	"garden": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/chapel_winter.png")
}
const TOWN_WINTER_SECONDARY_BUILDING_TEXTURES := {
	"house_small_red": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_red_winter.png"),
	"house_small_green": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_green_winter.png"),
	"house_small_blue": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_blue_winter.png"),
	"house_large_blue": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_large_blue_winter.png"),
	"house_large_red": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_large_red_winter.png"),
	"shop_bakery": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/shop_bakery_winter.png"),
	"shop_potions": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/shop_potions_winter.png"),
	"shop_smithy_sign": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/shop_smithy_sign_winter.png")
}
const TOWN_WINTER_MAIN_ROOF_TEXTURES := {
	"orchard": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_red_roof_snow.png"),
	"farmstead": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/barn_roof_snow.png"),
	"market": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/shop_bakery_roof_snow.png"),
	"lakeside": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_blue_roof_snow.png"),
	"woodland": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/inn_roof_snow.png"),
	"garden": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/chapel_roof_snow.png")
}
const TOWN_WINTER_SECONDARY_ROOF_TEXTURES := {
	"house_small_red": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_red_roof_snow.png"),
	"house_small_green": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_green_roof_snow.png"),
	"house_small_blue": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_small_blue_roof_snow.png"),
	"house_large_blue": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_large_blue_roof_snow.png"),
	"house_large_red": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/house_large_red_roof_snow.png"),
	"shop_bakery": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/shop_bakery_roof_snow.png"),
	"shop_potions": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/shop_potions_roof_snow.png"),
	"shop_smithy_sign": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/winter/shop_smithy_sign_roof_snow.png")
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
	"town_tree_blossom": preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_round_blossom.png"),
	"town_tree_autumn": preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_round_autumn.png")
}
const TOWN_WINTER_TREE_PALETTES := {
	"woodland": [
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/winter/tree_pine_snow.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/winter/tree_pine_large_snow.png"),
		preload("res://Assets/Tilesets/FreeStarterVillage/nature/winter/tree_oak_large_snow.png")
	]
}
const TOWN_WINTER_TREE_PROP_TEXTURES := {
	"town_tree_apple": preload("res://Assets/Tilesets/FreeStarterVillage/nature/winter/tree_apple_snow.png"),
	"town_tree_oak": preload("res://Assets/Tilesets/FreeStarterVillage/nature/winter/tree_oak_small_snow.png"),
	"town_tree_pine": preload("res://Assets/Tilesets/FreeStarterVillage/nature/winter/tree_pine_snow.png")
}
const TOWN_WINTER_BUSH_TEXTURES := [
	preload("res://Assets/Tilesets/FreeStarterVillage/nature/winter/bush_green_snow.png"),
	preload("res://Assets/Tilesets/FreeStarterVillage/nature/winter/bush_round_snow.png")
]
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
	"well": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/well.png"),
	"mailbox": preload("res://Assets/Tilesets/FreeStarterVillage/props/mailbox.png"),
	"birdhouse": preload("res://Assets/Tilesets/FreeStarterVillage/props/birdhouse.png"),
	"crate_small": preload("res://Assets/Tilesets/FreeStarterVillage/props/crate_small.png"),
	"milk_churn": preload("res://Assets/Tilesets/FreeStarterVillage/props/milk_churn.png"),
	"picnic_basket": preload("res://Assets/Tilesets/FreeStarterVillage/props/picnic_basket.png"),
	"planter_box": preload("res://Assets/Tilesets/FreeStarterVillage/props/planter_box.png"),
	"pot_blue": preload("res://Assets/Tilesets/FreeStarterVillage/props/pot_blue.png"),
	"pot_clay": preload("res://Assets/Tilesets/FreeStarterVillage/props/pot_clay.png"),
	"sack": preload("res://Assets/Tilesets/FreeStarterVillage/props/sack.png"),
	"stepping_stones": preload("res://Assets/Tilesets/FreeStarterVillage/props/stepping_stones.png"),
	"washtub": preload("res://Assets/Tilesets/FreeStarterVillage/props/washtub.png"),
	"woodpile": preload("res://Assets/Tilesets/FreeStarterVillage/props/woodpile.png"),
	"bush_flowers_pink": preload("res://Assets/Tilesets/FreeStarterVillage/nature/bush_flowers_pink.png"),
	"bush_flowers_yellow": preload("res://Assets/Tilesets/FreeStarterVillage/nature/bush_flowers_yellow.png"),
	"tree_round_autumn": preload("res://Assets/Tilesets/FreeStarterVillage/nature/tree_round_autumn.png")
}
const TOWN_WINTER_PROP_TEXTURES := {
	"winter_festive_tree": preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/festive_tree.png"),
	"winter_gift_boxes": preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/gift_boxes.png"),
	"winter_snowman": preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/snowman.png"),
	"winter_candy_cane": preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/candy_cane.png"),
	"winter_sled": preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/sled.png"),
	"winter_snow_drift": preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/snow_drift.png"),
	"winter_snow_drift_large": preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/snow_drift_large.png"),
	"winter_snowy_lamp": preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/snowy_lamp.png"),
	"winter_market_stall": preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/market_stall_winter.png")
}


const TOWN_CROP_TEXTURES := {
	"wheat_1": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/wheat_stage1.png"),
	"wheat_2": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/wheat_stage2.png"),
	"wheat_3": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/wheat_stage3.png"),
	"corn_1": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/corn_stage1.png"),
	"corn_2": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/corn_stage2.png"),
	"corn_3": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/corn_stage3.png"),
	"pumpkin_1": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/pumpkin_stage1.png"),
	"pumpkin_2": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/pumpkin_stage2.png"),
	"pumpkin_3": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/pumpkin_stage3.png"),
	"tomato_1": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/tomato_stage1.png"),
	"tomato_2": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/tomato_stage2.png"),
	"tomato_3": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/tomato_stage3.png"),
	"sunflower_1": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/sunflower_stage1.png"),
	"sunflower_2": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/sunflower_stage2.png"),
	"sunflower_3": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/sunflower_stage3.png"),
	"cabbage_1": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/cabbage_stage1.png"),
	"cabbage_2": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/cabbage_stage2.png"),
	"cabbage_3": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/cabbage_stage3.png"),
	"carrot_1": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/carrot_stage1.png"),
	"carrot_2": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/carrot_stage2.png"),
	"carrot_3": preload("res://Assets/Tilesets/FreeStarterVillage/farming/crops/carrot_stage3.png")
}
const TOWN_ANIMAL_SHEETS := {
	"cow": {
		"idle_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/cow_idle_left.png"),
		"idle_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/cow_idle_right.png"),
		"walk_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/cow_walk_left.png"),
		"walk_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/cow_walk_right.png")
	},
	"sheep": {
		"idle_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/sheep_idle_left.png"),
		"idle_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/sheep_idle_right.png"),
		"walk_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/sheep_walk_left.png"),
		"walk_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/sheep_walk_right.png")
	},
	"pig": {
		"idle_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/pig_idle_left.png"),
		"idle_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/pig_idle_right.png"),
		"walk_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/pig_walk_left.png"),
		"walk_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/pig_walk_right.png")
	},
	"chicken": {
		"idle_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/chicken_idle_left.png"),
		"idle_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/chicken_idle_right.png"),
		"walk_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/chicken_walk_left.png"),
		"walk_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/chicken_walk_right.png")
	},
	"cat": {
		"idle_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/cat_idle_left.png"),
		"idle_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/cat_idle_right.png"),
		"walk_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/cat_walk_left.png"),
		"walk_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/cat_walk_right.png")
	},
	"dog": {
		"idle_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/dog_idle_left.png"),
		"idle_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/dog_idle_right.png"),
		"walk_left": preload("res://Assets/Tilesets/FreeStarterVillage/animals/dog_walk_left.png"),
		"walk_right": preload("res://Assets/Tilesets/FreeStarterVillage/animals/dog_walk_right.png")
	}
}
const TOWN_ANIMAL_FRAME_SIZES := {
	"cow": Vector2i(36, 28),
	"sheep": Vector2i(28, 24),
	"pig": Vector2i(28, 22),
	"chicken": Vector2i(16, 16),
	"cat": Vector2i(20, 16),
	"dog": Vector2i(26, 22)
}
const TOWN_BUTTERFLY_SHEETS := {
	"butterfly_blue": preload("res://Assets/Tilesets/FreeStarterVillage/animals/butterfly_blue.png"),
	"butterfly_pink": preload("res://Assets/Tilesets/FreeStarterVillage/animals/butterfly_pink.png")
}
const TOWN_AMBIENT_SHEETS := {
	"windmill": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/windmill_anim.png"),
	"fountain": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/fountain_anim.png"),
	"forge": preload("res://Assets/Tilesets/FreeStarterVillage/buildings/blacksmith_forge_anim.png"),
	"campfire": preload("res://Assets/Tilesets/FreeStarterVillage/animations/campfire.png"),
	"lamp_post": preload("res://Assets/Tilesets/FreeStarterVillage/animations/lamp_post.png"),
	"flag_banner": preload("res://Assets/Tilesets/FreeStarterVillage/animations/flag_banner.png"),
	"fireflies": preload("res://Assets/Tilesets/FreeStarterVillage/animations/fireflies.png"),
	"falling_leaves": preload("res://Assets/Tilesets/FreeStarterVillage/animations/falling_leaves.png"),
	"laundry_line": preload("res://Assets/Tilesets/FreeStarterVillage/animations/laundry_line.png")
}
const TOWN_AMBIENT_FRAME_SIZES := {
	"windmill": Vector2i(86, 114),
	"fountain": Vector2i(54, 50),
	"forge": Vector2i(64, 54),
	"campfire": Vector2i(24, 26),
	"lamp_post": Vector2i(16, 34),
	"flag_banner": Vector2i(22, 36),
	"fireflies": Vector2i(32, 32),
	"falling_leaves": Vector2i(32, 32),
	"laundry_line": Vector2i(60, 32)
}
const TOWN_AMBIENT_FRAME_COUNTS := {
	"windmill": 8,
	"fountain": 6,
	"forge": 6,
	"campfire": 6,
	"lamp_post": 3,
	"flag_banner": 6,
	"fireflies": 8,
	"falling_leaves": 8,
	"laundry_line": 5
}
const TOWN_AMBIENT_FRAME_RATES := {
	"windmill": 7.0,
	"fountain": 6.0,
	"forge": 6.0,
	"campfire": 7.0,
	"lamp_post": 3.0,
	"flag_banner": 5.0,
	"fireflies": 8.0,
	"falling_leaves": 5.0,
	"laundry_line": 3.0
}
const CHIMNEY_SMOKE_SHEET = preload(
	"res://Assets/Tilesets/FreeStarterVillage/animations/chimney_smoke.png"
)
const TOWN_CHIMNEY_OFFSETS := {
	"inn": Vector2i(22, 2),
	"barn": Vector2i(47, 2),
	"house_small_red": Vector2i(8, 2),
	"house_small_green": Vector2i(8, 2),
	"house_small_blue": Vector2i(26, 2),
	"house_large_red": Vector2i(8, 2),
	"house_large_blue": Vector2i(34, 2),
	"shop_bakery": Vector2i(8, 2),
	"shop_potions": Vector2i(8, 2),
	"shop_smithy_sign": Vector2i(36, 2)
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
	_build_secondary_town_buildings()
	_build_props()
	_build_crop_plots()
	_build_farm_animals()
	_build_animated_town_features()
	_build_butterflies()
	_build_pond_decorations()
	_build_water_collision()
	_build_forest_collision()
	_build_map_boundary()
	_build_player()


func _build_forest() -> void:
	var positions: Array = _layout.get("forest_tree_positions", [])
	var town_style: Dictionary = _layout.get("town_style", {})
	var palette_id := str(town_style.get("tree_palette", "market"))
	var textures: Array = (
		TOWN_WINTER_TREE_PALETTES.get(palette_id, TOWN_TREE_PALETTES.get(palette_id, OverworldScript.VILLAGE_TREE_TEXTURES))
		if _is_winter_town()
		else TOWN_TREE_PALETTES.get(palette_id, OverworldScript.VILLAGE_TREE_TEXTURES)
	)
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
	var building_id := str(town_style.get("main_building", ""))
	var building_texture: Texture2D = TOWN_BUILDING_TEXTURES.get(
		style_id, OverworldScript.VILLAGE_HOUSE_TEXTURE
	)
	if _is_winter_town():
		var winter_texture: Variant = TOWN_WINTER_MAIN_BUILDING_TEXTURES.get(style_id)
		if winter_texture is Texture2D:
			building_texture = winter_texture as Texture2D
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
	_add_winter_roof_snow(building, style_id, building_texture, true)
	_add_chimney_smoke(building, building_id, building_texture)
	_add_winter_door_wreath(building, "main", -1, building_texture)
	_objects_layer.add_child(building)


func _build_secondary_town_buildings() -> void:
	var town_buildings: Array = _layout.get("town_buildings", [])
	for building_index in range(town_buildings.size()):
		var building_data: Dictionary = town_buildings[building_index]
		var building_type := str(building_data.get("type", ""))
		var texture_value: Variant = TOWN_SECONDARY_BUILDING_TEXTURES.get(building_type)
		if _is_winter_town():
			var winter_texture: Variant = TOWN_WINTER_SECONDARY_BUILDING_TEXTURES.get(building_type)
			if winter_texture is Texture2D:
				texture_value = winter_texture
		if not texture_value is Texture2D:
			continue
		var texture := texture_value as Texture2D
		var rect: Rect2i = building_data["rect"]
		var anchor := Vector2(
			(float(rect.position.x) + float(rect.size.x) * 0.5) * TILE_SIZE,
			float(rect.end.y) * TILE_SIZE
		)
		var building := StaticBody2D.new()
		building.name = "TownBuilding_" + building_type
		building.position = anchor
		building.z_index = clampi(roundi(anchor.y), 0, 4095)
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.centered = false
		sprite.position = Vector2(-float(texture.get_width()) * 0.5, -float(texture.get_height()))
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		building.add_child(sprite)
		var collision_width := minf(float(texture.get_width()) - 10.0, 58.0)
		_add_collision(building, Vector2(0, -20), Vector2(collision_width, 12))
		_add_collision(building, Vector2(-collision_width * 0.5 + 3.0, -8), Vector2(8, 16))
		_add_collision(building, Vector2(collision_width * 0.5 - 3.0, -8), Vector2(8, 16))
		_add_winter_roof_snow(building, building_type, texture, false)
		_add_chimney_smoke(building, building_type, texture)
		_add_winter_door_wreath(building, "secondary", building_index, texture)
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
					if _is_winter_town() and prop_type == "bush_berries":
						_add_simple_prop(
							tile,
							TOWN_WINTER_BUSH_TEXTURES[posmod(tile.x + tile.y, TOWN_WINTER_BUSH_TEXTURES.size())],
							Vector2(0, -8)
						)
					else:
						_add_town_theme_prop(tile, prop_type)
				elif TOWN_WINTER_PROP_TEXTURES.has(prop_type):
					_add_town_theme_prop(tile, prop_type)
				elif prop_type == "bush":
					var bush_texture: Texture2D = (
						TOWN_WINTER_BUSH_TEXTURES[posmod(tile.x + tile.y, TOWN_WINTER_BUSH_TEXTURES.size())]
						if _is_winter_town()
						else OverworldScript.VILLAGE_BUSH_TEXTURE
					)
					_add_simple_prop(tile, bush_texture, Vector2(0, -8))
				elif prop_type == "rock":
					_add_collidable_prop(
						tile, OverworldScript.VILLAGE_ROCK_TEXTURE, Vector2(0, -6),
						Vector2(10, 6), Vector2.ZERO
					)
				elif prop_type == "flower_cluster":
					if _is_winter_town():
						_add_simple_prop(
							tile,
							TOWN_WINTER_PROP_TEXTURES["winter_snow_drift"],
							Vector2(0, -3)
						)
					else:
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
	var is_corner := orientation.begins_with("corner_")
	var is_vertical := orientation == "vertical"
	var fence := StaticBody2D.new()
	fence.position = _tile_center(tile)
	fence.z_index = clampi(roundi(fence.position.y), 0, 4095)

	if is_corner:
		var corner_art := FenceCornerArt.new()
		corner_art.orientation = orientation
		fence.add_child(corner_art)
		var corner_post := Sprite2D.new()
		corner_post.texture = OverworldScript.VILLAGE_FENCE_POST_TEXTURE
		corner_post.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		corner_post.z_index = 1
		fence.add_child(corner_post)
	elif is_vertical:
		var vertical_art := FenceVerticalArt.new()
		fence.add_child(vertical_art)
	else:
		var sprite := Sprite2D.new()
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
	var texture_value: Variant = (
		TOWN_WINTER_TREE_PROP_TEXTURES.get(prop_type, TOWN_TREE_PROP_TEXTURES.get(prop_type))
		if _is_winter_town()
		else TOWN_TREE_PROP_TEXTURES.get(prop_type)
	)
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


func _build_crop_plots() -> void:
	for plot_value in _layout.get("crop_plots", []):
		var plot: Dictionary = plot_value
		for plant_value in plot.get("plants", []):
			var plant: Dictionary = plant_value
			var crop_type := str(plant.get("crop", ""))
			var stage := int(plant.get("stage", 1))
			var texture_value: Variant = TOWN_CROP_TEXTURES.get("%s_%d" % [crop_type, stage])
			if not texture_value is Texture2D:
				continue
			var texture := texture_value as Texture2D
			var tile: Vector2i = plant["position"]
			var crop := Sprite2D.new()
			crop.texture = texture
			crop.position = _tile_center(tile)
			crop.position.y -= maxf(0.0, float(texture.get_height() - TILE_SIZE) * 0.5)
			crop.z_index = clampi(roundi(crop.position.y), 0, 4095)
			crop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_objects_layer.add_child(crop)


func _build_farm_animals() -> void:
	var animal_index := 0
	for animal_value in _layout.get("animal_spawns", []):
		var animal_data: Dictionary = animal_value
		var animal_type := str(animal_data.get("type", ""))
		var frames := _make_animal_sprite_frames(animal_type)
		if frames.get_animation_names().is_empty():
			continue
		var wander_radius := 48.0
		var walk_speed := 16.0
		match animal_type:
			"cow":
				wander_radius = 36.0
				walk_speed = 10.0
			"sheep":
				wander_radius = 40.0
				walk_speed = 12.0
			"pig":
				wander_radius = 40.0
				walk_speed = 13.0
			"chicken":
				wander_radius = 54.0
				walk_speed = 19.0
			"cat":
				wander_radius = 60.0
				walk_speed = 20.0
			"dog":
				wander_radius = 64.0
				walk_speed = 22.0
		var animal := WanderingTownAnimal.new()
		var tile: Vector2i = animal_data["position"]
		animal.position = _tile_center(tile)
		animal.z_index = clampi(roundi(animal.position.y), 0, 4095)
		var animal_seed := int(_layout.get("seed", DEFAULT_SEED)) + animal_index * 7919
		animal.configure(frames, animal_seed, wander_radius, walk_speed)
		_objects_layer.add_child(animal)
		animal_index += 1


func _make_animal_sprite_frames(animal_type: String) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	var sheet_values: Dictionary = TOWN_ANIMAL_SHEETS.get(animal_type, {})
	var frame_size_value: Variant = TOWN_ANIMAL_FRAME_SIZES.get(animal_type)
	if typeof(frame_size_value) != TYPE_VECTOR2I:
		return frames
	var frame_size: Vector2i = frame_size_value
	for animation_name in ["idle_left", "idle_right", "walk_left", "walk_right"]:
		var sheet_value: Variant = sheet_values.get(animation_name)
		if not sheet_value is Texture2D:
			continue
		frames.add_animation(animation_name)
		frames.set_animation_speed(animation_name, 3.5 if animation_name.begins_with("idle") else 7.0)
		frames.set_animation_loop(animation_name, true)
		var sheet := sheet_value as Texture2D
		for frame_index in range(4):
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = sheet
			atlas_frame.region = Rect2(
				float(frame_index * frame_size.x),
				0.0,
				float(frame_size.x),
				float(frame_size.y)
			)
			frames.add_frame(animation_name, atlas_frame)
	return frames


func _is_winter_town() -> bool:
	return bool(_layout.get("winter_town", false))


func _add_winter_roof_snow(
	building: Node2D,
	building_key: String,
	building_texture: Texture2D,
	is_main_building: bool
) -> void:
	if not _is_winter_town():
		return
	var roof_textures: Dictionary = (
		TOWN_WINTER_MAIN_ROOF_TEXTURES
		if is_main_building
		else TOWN_WINTER_SECONDARY_ROOF_TEXTURES
	)
	var roof_value: Variant = roof_textures.get(building_key)
	if not roof_value is Texture2D:
		return
	var roof := Sprite2D.new()
	roof.name = "SnowCoveredRoof"
	roof.texture = roof_value as Texture2D
	roof.centered = false
	roof.position = Vector2(
		-float(building_texture.get_width()) * 0.5,
		-float(building_texture.get_height())
	)
	roof.z_index = 1
	roof.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	building.add_child(roof)


func _add_chimney_smoke(
	building: Node2D,
	building_type: String,
	building_texture: Texture2D
) -> void:
	if not _is_winter_town() or not TOWN_CHIMNEY_OFFSETS.has(building_type):
		return
	var chimney_offset: Vector2i = TOWN_CHIMNEY_OFFSETS[building_type]
	var smoke := AnimatedSprite2D.new()
	smoke.name = "ChimneySmoke"
	smoke.sprite_frames = _make_looping_sprite_frames(
		CHIMNEY_SMOKE_SHEET, Vector2i(16, 24), 7, 4.5
	)
	smoke.centered = true
	smoke.z_index = 3
	smoke.position = Vector2(
		-float(building_texture.get_width()) * 0.5 + float(chimney_offset.x),
		-float(building_texture.get_height()) + float(chimney_offset.y) - 12.0
	)
	smoke.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	building.add_child(smoke)
	smoke.play("idle")


func _add_winter_door_wreath(
	building: Node2D,
	target: String,
	building_index: int,
	building_texture: Texture2D
) -> void:
	if not _is_winter_town():
		return
	for decoration_value in _layout.get("winter_decorations", []):
		var decoration: Dictionary = decoration_value
		if str(decoration.get("type", "")) != "door_wreath":
			continue
		if str(decoration.get("target", "")) != target:
			continue
		if target == "secondary" and int(decoration.get("index", -1)) != building_index:
			continue
		var wreath := Sprite2D.new()
		wreath.texture = preload("res://Assets/Tilesets/FreeStarterVillage/props/winter/door_wreath.png")
		wreath.position = Vector2(0.0, -minf(float(building_texture.get_height()) * 0.20, 20.0))
		wreath.z_index = 2
		wreath.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		building.add_child(wreath)
		return


func _build_butterflies() -> void:
	for butterfly_value in _layout.get("butterfly_spawns", []):
		var butterfly_data: Dictionary = butterfly_value
		var butterfly_type := str(butterfly_data.get("type", ""))
		var sheet_value: Variant = TOWN_BUTTERFLY_SHEETS.get(butterfly_type)
		if not sheet_value is Texture2D:
			continue
		var butterfly := AnimatedSprite2D.new()
		butterfly.sprite_frames = _make_looping_sprite_frames(
			sheet_value as Texture2D, Vector2i(8, 8), 2, 5.0
		)
		var tile: Vector2i = butterfly_data["position"]
		butterfly.position = _tile_center(tile) + Vector2(0.0, -7.0)
		butterfly.z_index = clampi(roundi(butterfly.position.y), 0, 4095)
		butterfly.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_objects_layer.add_child(butterfly)
		butterfly.play("idle")


func _build_animated_town_features() -> void:
	for feature_value in _layout.get("animated_features", []):
		var feature: Dictionary = feature_value
		var feature_type := str(feature.get("type", ""))
		var sheet_value: Variant = TOWN_AMBIENT_SHEETS.get(feature_type)
		var frame_size_value: Variant = TOWN_AMBIENT_FRAME_SIZES.get(feature_type)
		if not sheet_value is Texture2D or typeof(frame_size_value) != TYPE_VECTOR2I:
			continue
		var sheet := sheet_value as Texture2D
		var frame_size: Vector2i = frame_size_value
		var frame_count := int(TOWN_AMBIENT_FRAME_COUNTS.get(feature_type, 1))
		var fps := float(TOWN_AMBIENT_FRAME_RATES.get(feature_type, 5.0))
		if feature_type == "falling_leaves":
			var tree_tile: Vector2i = feature["position"]
			var leaves_body := Node2D.new()
			var leaves_anchor := _tile_center(tree_tile)
			leaves_body.position = leaves_anchor
			leaves_body.z_index = clampi(roundi(leaves_anchor.y), 0, 4095)
			var leaves := AnimatedSprite2D.new()
			leaves.sprite_frames = _make_looping_sprite_frames(sheet, frame_size, frame_count, fps)
			leaves.centered = true
			leaves.position = Vector2(0.0, -22.0)
			leaves.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			leaves_body.add_child(leaves)
			_objects_layer.add_child(leaves_body)
			leaves.play("idle")
			continue

		var rect: Rect2i = feature["rect"]
		var anchor := Vector2(
			(float(rect.position.x) + float(rect.size.x) * 0.5) * TILE_SIZE,
			float(rect.end.y) * TILE_SIZE
		)
		var body := StaticBody2D.new()
		body.position = anchor
		body.z_index = clampi(roundi(anchor.y), 0, 4095)

		if feature_type == "lamp_post":
			# Create a real single-frame texture, not an atlas view into the 3-frame strip.
			var lamp_image := sheet.get_image()
			if lamp_image == null or lamp_image.get_width() < frame_size.x or lamp_image.get_height() < frame_size.y:
				continue
			var lamp_frame_image := lamp_image.get_region(
				Rect2i(0, 0, frame_size.x, frame_size.y)
			)
			var lamp_frame_texture := ImageTexture.create_from_image(lamp_frame_image)
			var lamp := Sprite2D.new()
			lamp.texture = lamp_frame_texture
			lamp.centered = false
			lamp.position = Vector2(-8.0, -float(frame_size.y))
			lamp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			body.add_child(lamp)
			_objects_layer.add_child(body)
			continue

		var animated := AnimatedSprite2D.new()
		animated.sprite_frames = _make_looping_sprite_frames(sheet, frame_size, frame_count, fps)
		animated.centered = false
		animated.position = Vector2(-float(frame_size.x) * 0.5, -float(frame_size.y))
		animated.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		body.add_child(animated)
		if feature_type == "windmill":
			var collision := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(22.0, 12.0)
			collision.shape = shape
			collision.position = Vector2(0.0, -5.0)
			body.add_child(collision)
		elif feature_type == "fountain" or feature_type == "forge":
			var collision := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(24.0, 10.0)
			collision.shape = shape
			collision.position = Vector2(0.0, -4.0)
			body.add_child(collision)
		_objects_layer.add_child(body)
		animated.play("idle")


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
	var layout_name := str(_layout.get("town_layout", "village")).replace("_", " ").capitalize()
	_status_label.text = (
		"%s  |  %s  |  VALID  |  seed %d  |  attempt %d"
		% [town_name, layout_name, int(_layout.get("seed", 0)), int(_layout.get("seed_attempt", 0)) + 1]
		if is_valid else
		"%s  |  %s  |  NEEDS REVIEW  |  seed %d"
		% [town_name, layout_name, int(_layout.get("seed", 0))]
	)
	_status_label.add_theme_color_override(
		"font_color",
		Color(0.64, 0.94, 0.66, 1.0) if is_valid else Color(1.0, 0.70, 0.48, 1.0)
	)
	_metrics_label.text = (
		"Ground: %s   Roads: %d   Forest: %d   Pond: %d tiles   Grass zones: %d   NPC slots: %d   Buildings: %d   Crops: %d   Animals: %d   Animated: %d\n"
		+ "WASD / arrows: move   R: random seed   F5: regenerate   Esc: Field Camp"
	) % [
		str(metrics.get("ground_name", _layout.get("town_ground_name", "Grass"))),
		int(metrics.get("path_tiles", 0)),
		int(metrics.get("forest_tiles", 0)),
		int(metrics.get("water_tiles", 0)),
		int(metrics.get("tall_grass_patch_count", 0)),
		int(metrics.get("trainer_count", 0)),
		int(_layout.get("town_building_count", 0)),
		int(metrics.get("crop_count", 0)),
		int(metrics.get("animal_count", 0)),
		int(metrics.get("animated_feature_count", 0))
	]
	_seed_input.value = int(_layout.get("seed", DEFAULT_SEED))
