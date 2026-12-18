extends Node

const DEFAULT_GROWTH_RATE := "medium_fast"
const VALID_GROWTH_RATES := [
	"erratic", "fast", "medium_fast", "medium_slow", "slow", "fluctuating"
]
const ENHANCED_FORM_TYPES := ["custom_mega", "ultra_burst", "gigantamax"]
const HIGH_YIELD_CLASSES := ["legendary", "mythical", "paradox", "ultra_beast"]
const SPECIES_BASE_EXP_MULTIPLIERS := {
	"Happiny": 1.5,
	"Chansey": 1.5,
	"Blissey": 1.5,
	"Audino": 1.5
}


func get_total_experience(growth_rate: String, level: int) -> int:
	var n := clampi(level, 1, 100)
	# The post-Generation-II games use an EXP table with level 1 fixed at zero.
	if n == 1:
		return 0
	match growth_rate:
		"erratic":
			if n < 50:
				return floori(float(n * n * n * (100 - n)) / 50.0)
			if n < 68:
				return floori(float(n * n * n * (150 - n)) / 100.0)
			if n < 98:
				var factor := floori(float(1911 - 10 * n) / 3.0)
				return floori(float(n * n * n * factor) / 500.0)
			return floori(float(n * n * n * (160 - n)) / 100.0)
		"fast":
			return floori(float(4 * n * n * n) / 5.0)
		"medium_fast":
			return n * n * n
		"medium_slow":
			if n == 1:
				return 0
			return floori(1.2 * n * n * n - 15.0 * n * n + 100.0 * n - 140.0)
		"slow":
			return floori(float(5 * n * n * n) / 4.0)
		"fluctuating":
			if n < 15:
				var factor_low := floori(float(n + 1) / 3.0) + 24
				return floori(float(n * n * n * factor_low) / 50.0)
			if n < 36:
				return floori(float(n * n * n * (n + 14)) / 50.0)
			var factor_high := floori(float(n) / 2.0) + 32
			return floori(float(n * n * n * factor_high) / 50.0)
		_:
			return n * n * n


func get_level_for_experience(growth_rate: String, total_experience: int) -> int:
	var safe_exp := maxi(total_experience, 0)
	var low := 1
	var high := 100
	while low < high:
		var middle := floori(float(low + high + 1) / 2.0)
		if get_total_experience(growth_rate, middle) <= safe_exp:
			low = middle
		else:
			high = middle - 1
	return low


func get_base_experience_yield(pokemon_id: String) -> int:
	var pokemon: Dictionary = PokemonDatabase.get_pokemon(pokemon_id)
	if pokemon.is_empty():
		return 0
	return calculate_base_experience_from_record(pokemon)


static func calculate_base_experience_from_record(pokemon: Dictionary) -> int:
	var base_stats: Dictionary = pokemon.get("base_stats", {})
	var base_stat_total := 0
	for stat_name in ["hp", "attack", "defense", "special_attack", "special_defense", "speed"]:
		base_stat_total += int(base_stats.get(stat_name, 0))
	if base_stat_total <= 0:
		return 0

	var form_type := str(pokemon.get("form_type", "")).to_lower()
	var yield_class := str(pokemon.get("base_exp_class", "")).to_lower()
	var coefficient := 0.35

	if ENHANCED_FORM_TYPES.has(form_type):
		coefficient = 0.60
	elif HIGH_YIELD_CLASSES.has(yield_class):
		coefficient = 0.50
	elif yield_class == "first_stage":
		coefficient = 0.20
	elif yield_class == "middle_stage" or yield_class == "standalone":
		coefficient = 0.35
	elif yield_class == "fully_evolved":
		coefficient = 0.50
	else:
		var evolutions: Dictionary = pokemon.get("evolutions", {})
		var previous: Variant = evolutions.get("from")
		var next_evolutions: Array = evolutions.get("to", [])
		if previous == null and not next_evolutions.is_empty():
			coefficient = 0.20
		elif previous != null and not next_evolutions.is_empty():
			coefficient = 0.35
		elif previous != null:
			coefficient = 0.50
		else:
			coefficient = 0.35

	var species_id := str(pokemon.get("base_form", pokemon.get("name", "")))
	var default_multiplier := float(SPECIES_BASE_EXP_MULTIPLIERS.get(species_id, 1.0))
	var special_multiplier := maxf(
		0.0,
		float(pokemon.get("base_experience_multiplier", default_multiplier))
	)
	return floori(float(base_stat_total) * coefficient * special_multiplier + 0.5)


func calculate_battle_experience(
	defeated_pokemon_id: String,
	defeated_level: int,
	recipient_level: int,
	participated_in_battle: bool = true,
	modifiers: Dictionary = {}
) -> int:
	var base_yield := get_base_experience_yield(defeated_pokemon_id)
	return calculate_battle_experience_from_yield(
		base_yield, defeated_level, recipient_level, participated_in_battle, modifiers
	)


static func calculate_battle_experience_from_yield(
	base_yield: int,
	defeated_level: int,
	recipient_level: int,
	participated_in_battle: bool = true,
	modifiers: Dictionary = {}
) -> int:
	if base_yield <= 0:
		return 0

	var defeated_safe := clampi(defeated_level, 1, 100)
	var recipient_safe := clampi(recipient_level, 1, 100)
	var base_term := floori(float(base_yield * defeated_safe) / 5.0)
	if not participated_in_battle:
		base_term = floori(float(base_term) / 2.0)

	var level_ratio := float(2 * defeated_safe + 10) / float(defeated_safe + recipient_safe + 10)
	var experience := _round_half_down(float(base_term) * pow(level_ratio, 2.5) + 1.0)

	for modifier_key in [
		"ownership_multiplier",
		"lucky_egg_multiplier",
		"evolution_multiplier",
		"friendship_multiplier",
		"exp_power_multiplier"
	]:
		var multiplier := float(modifiers.get(modifier_key, 1.0))
		if multiplier != 1.0:
			experience = _round_half_down(float(experience) * multiplier)

	return maxi(1, experience)


static func _round_half_down(value: float) -> int:
	return int(ceil(value - 0.5))
