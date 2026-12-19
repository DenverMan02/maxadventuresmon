extends SceneTree

const MainScreen = preload("res://Scripts/Main.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var main_screen = MainScreen.new()
	var image := Image.create(96, 64, false, Image.FORMAT_RGBA8)
	var texture := ImageTexture.create_from_image(image)

	# 1x1 Pokémon art pixels need 4x scaling; 2x2 battle-art pixels need 2x.
	assert(main_screen._get_pokemon_sprite_size(texture) == Vector2(384, 256))
	assert(main_screen._get_battle_art_size(texture) == Vector2(192, 128))
	assert(MainScreen.POKEMON_SPRITE_PIXEL_SCALE == 4)
	assert(MainScreen.BATTLE_ART_PIXEL_SCALE == 2)

	main_screen.free()
	print("All Pokémon and battle-art scale tests passed.")
	quit()
