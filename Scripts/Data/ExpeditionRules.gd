extends RefCounted

const REGULAR_LEVEL_MIN := 4
const REGULAR_LEVEL_MAX := 6
const BOSS_BASE_LEVEL := 10
const BOSS_LEVEL_PER_DEFAULT_REGION_BADGE := 3

const REGULAR_ENCOUNTERS := [
	{"pokemon": "Skwovet", "chance": 40},
	{"pokemon": "Pidove", "chance": 40},
	{"pokemon": "Kricketot", "chance": 20},
	{"pokemon": "Sunkern", "chance": 0}
]

const BOSS_ENCOUNTERS := [
	{"pokemon": "Skwovet", "chance": 30},
	{"pokemon": "Pidove", "chance": 30},
	{"pokemon": "Kricketot", "chance": 30},
	{"pokemon": "Sunkern", "chance": 10}
]


static func get_regular_encounters() -> Array:
	return REGULAR_ENCOUNTERS.duplicate(true)


static func get_boss_encounters() -> Array:
	return BOSS_ENCOUNTERS.duplicate(true)


static func get_total_chance(encounters: Array) -> int:
	var total := 0
	for encounter_value in encounters:
		if typeof(encounter_value) != TYPE_DICTIONARY:
			continue
		var encounter: Dictionary = encounter_value
		total += maxi(0, int(encounter.get("chance", 0)))
	return total


static func get_species_for_roll(encounters: Array, roll: int) -> String:
	if roll < 1 or roll > 100:
		return ""

	var cumulative_chance := 0
	for encounter_value in encounters:
		if typeof(encounter_value) != TYPE_DICTIONARY:
			continue
		var encounter: Dictionary = encounter_value
		var chance := maxi(0, int(encounter.get("chance", 0)))
		cumulative_chance += chance
		if chance > 0 and roll <= cumulative_chance:
			return str(encounter.get("pokemon", ""))

	return ""


static func roll_regular_encounter() -> Dictionary:
	return {
		"pokemon": get_species_for_roll(REGULAR_ENCOUNTERS, randi_range(1, 100)),
		"level": randi_range(REGULAR_LEVEL_MIN, REGULAR_LEVEL_MAX)
	}


static func get_boss_level(default_region_badges: int) -> int:
	return BOSS_BASE_LEVEL + maxi(0, default_region_badges) * BOSS_LEVEL_PER_DEFAULT_REGION_BADGE


static func roll_boss_encounter(default_region_badges: int) -> Dictionary:
	var boss_level := get_boss_level(default_region_badges)
	var base_species := get_species_for_roll(BOSS_ENCOUNTERS, randi_range(1, 100))
	return {
		"base_pokemon": base_species,
		"pokemon": resolve_level_evolution(base_species, boss_level),
		"level": boss_level
	}


static func get_boss_encounter_for_roll(roll: int, default_region_badges: int) -> Dictionary:
	var boss_level := get_boss_level(default_region_badges)
	var base_species := get_species_for_roll(BOSS_ENCOUNTERS, roll)
	return {
		"base_pokemon": base_species,
		"pokemon": resolve_level_evolution(base_species, boss_level),
		"level": boss_level
	}


static func resolve_level_evolution(pokemon_id: String, level: int) -> String:
	var current_species := pokemon_id
	var visited_species: Array[String] = []

	while not current_species.is_empty() and not visited_species.has(current_species):
		visited_species.append(current_species)
		var pokemon: Dictionary = PokemonDatabase.get_pokemon(current_species)
		if pokemon.is_empty():
			break

		var evolution_data: Dictionary = pokemon.get("evolutions", {})
		var next_species := ""
		for evolution_value in evolution_data.get("to", []):
			if typeof(evolution_value) != TYPE_DICTIONARY:
				continue
			var evolution: Dictionary = evolution_value
			if str(evolution.get("method", "")).to_lower() != "level_up":
				continue
			if level < int(evolution.get("level", 101)):
				continue

			var candidate_species := str(evolution.get("pokemon", ""))
			if not candidate_species.is_empty() and not PokemonDatabase.get_pokemon(candidate_species).is_empty():
				next_species = candidate_species
				break

		if next_species.is_empty():
			break
		current_species = next_species

	return current_species
