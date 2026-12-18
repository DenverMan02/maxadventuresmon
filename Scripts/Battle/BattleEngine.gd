extends RefCounted

const TYPE_CHART := {
	"Fire": {"Grass": 2.0, "Water": 0.5},
	"Water": {"Fire": 2.0, "Grass": 0.5},
	"Grass": {"Water": 2.0, "Fire": 0.5}
}


static func calculate_stats(base_stats: Dictionary, level: int) -> Dictionary:
	var safe_level := clampi(level, 1, 100)
	var result: Dictionary = {}
	var hp_base := int(base_stats.get("hp", 1))
	result["hp"] = int(floor(2.0 * hp_base * safe_level / 100.0)) + safe_level + 10

	for stat_name in ["attack", "defense", "special_attack", "special_defense", "speed"]:
		var base_value := int(base_stats.get(stat_name, 1))
		result[stat_name] = int(floor(2.0 * base_value * safe_level / 100.0)) + 5

	return result


static func create_battler(pokemon_id: String, level: int, move_ids: Array) -> Dictionary:
	var pokemon: Dictionary = PokemonDatabase.get_pokemon(pokemon_id)
	if pokemon.is_empty():
		return {}

	var calculated_stats := calculate_stats(pokemon.get("base_stats", {}), level)
	var move_slots: Array = []
	for move_id in move_ids:
		var move: Dictionary = MoveDatabase.get_move(str(move_id))
		if move.is_empty():
			continue
		move_slots.append({
			"id": str(move_id),
			"pp": int(move.get("pp", 1))
		})

	return {
		"id": pokemon_id,
		"name": str(pokemon.get("name", pokemon_id)),
		"level": clampi(level, 1, 100),
		"types": pokemon.get("types", []).duplicate(),
		"stats": calculated_stats,
		"current_hp": int(calculated_stats.get("hp", 1)),
		"max_hp": int(calculated_stats.get("hp", 1)),
		"moves": move_slots,
		"attack_stage": 0,
		"defense_stage": 0
	}


static func perform_move(attacker: Dictionary, defender: Dictionary, move_id: String) -> Dictionary:
	var move: Dictionary = MoveDatabase.get_move(move_id)
	if move.is_empty():
		return {"message": "That move could not be found.", "damage": 0}

	var move_slots: Array = attacker.get("moves", [])
	var slot_index := -1
	for index in range(move_slots.size()):
		if str(move_slots[index].get("id", "")).to_lower() == move_id.to_lower():
			slot_index = index
			break
	if slot_index < 0:
		return {"message": "%s doesn't know %s." % [attacker.get("name", "Pokémon"), move.get("name", move_id)], "damage": 0}

	var slot: Dictionary = move_slots[slot_index]
	var current_pp := int(slot.get("pp", 0))
	if current_pp <= 0:
		return {"message": "%s has no PP left for %s!" % [move.get("name", move_id), move.get("name", move_id)], "damage": 0}

	slot["pp"] = current_pp - 1
	move_slots[slot_index] = slot
	attacker["moves"] = move_slots

	var attacker_name := str(attacker.get("name", "Pokémon"))
	var defender_name := str(defender.get("name", "the target"))
	var move_name := str(move.get("name", move_id))
	if randi_range(1, 100) > int(move.get("accuracy", 100)):
		return {"message": "%s used %s, but it missed!" % [attacker_name, move_name], "damage": 0}

	if str(move.get("category", "")) == "status":
		var target_stat := str(move.get("target_stat", ""))
		var stage_key := target_stat + "_stage"
		var stage_change := int(move.get("target_stage_change", 0))
		var current_stage := int(defender.get(stage_key, 0))
		var next_stage := clampi(current_stage + stage_change, -6, 6)
		if next_stage == current_stage:
			return {"message": "%s used %s, but it had no further effect!" % [attacker_name, move_name], "damage": 0}
		defender[stage_key] = next_stage
		var stat_label := "Attack" if target_stat == "attack" else "Defense"
		var direction := "fell" if stage_change < 0 else "rose"
		return {
			"message": "%s used %s! %s's %s %s!" % [attacker_name, move_name, defender_name, stat_label, direction],
			"damage": 0
		}

	var category := str(move.get("category", "physical"))
	var stats: Dictionary = attacker.get("stats", {})
	var defender_stats: Dictionary = defender.get("stats", {})
	var attack_key := "attack" if category == "physical" else "special_attack"
	var defense_key := "defense" if category == "physical" else "special_defense"
	var attack_value := int(stats.get(attack_key, 1))
	var defense_value := int(defender_stats.get(defense_key, 1))
	if category == "physical":
		attack_value = _apply_stage(attack_value, int(attacker.get("attack_stage", 0)))
		defense_value = _apply_stage(defense_value, int(defender.get("defense_stage", 0)))

	var level := int(attacker.get("level", 1))
	var power := int(move.get("power", 0))
	var base_damage := int(floor((((2.0 * level / 5.0 + 2.0) * power * attack_value / maxf(1.0, float(defense_value))) / 50.0) + 2.0))

	var move_type := str(move.get("type", "Normal"))
	var stab := 1.5 if attacker.get("types", []).has(move_type) else 1.0
	var effectiveness := get_type_effectiveness(move_type, defender.get("types", []))
	var random_factor := randf_range(0.85, 1.0)
	var damage := 0
	if effectiveness > 0.0:
		damage = maxi(1, int(floor(base_damage * stab * effectiveness * random_factor)))

	var remaining_hp := maxi(0, int(defender.get("current_hp", 1)) - damage)
	defender["current_hp"] = remaining_hp
	var message := "%s used %s!" % [attacker_name, move_name]
	if effectiveness > 1.0:
		message += " It's super effective!"
	elif effectiveness > 0.0 and effectiveness < 1.0:
		message += " It's not very effective."
	elif effectiveness == 0.0:
		message += " It had no effect."
	if damage > 0:
		message += " (%d damage)" % damage
	if remaining_hp == 0:
		message += " %s fainted!" % defender_name

	return {
		"message": message,
		"damage": damage,
		"effectiveness": effectiveness,
		"fainted": remaining_hp == 0
	}


static func get_type_effectiveness(move_type: String, defender_types: Array) -> float:
	var multiplier := 1.0
	var chart: Dictionary = TYPE_CHART.get(move_type, {})
	for defender_type in defender_types:
		multiplier *= float(chart.get(str(defender_type), 1.0))
	return multiplier


static func _apply_stage(value: int, stage: int) -> int:
	var safe_stage := clampi(stage, -6, 6)
	if safe_stage >= 0:
		return maxi(1, int(floor(float(value) * (2.0 + safe_stage) / 2.0)))
	return maxi(1, int(floor(float(value) * 2.0 / (2.0 - safe_stage))))
