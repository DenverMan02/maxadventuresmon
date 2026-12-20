extends RefCounted

const IndividualValueRules = preload("res://Scripts/Data/IndividualValueRules.gd")
const NatureRules = preload("res://Scripts/Data/NatureRules.gd")

const TYPE_CHART := {
	"Normal": {"Rock": 0.5, "Ghost": 0.0, "Steel": 0.5},
	"Fire": {"Fire": 0.5, "Water": 0.5, "Grass": 2.0, "Ice": 2.0, "Bug": 2.0, "Rock": 0.5, "Dragon": 0.5, "Steel": 2.0},
	"Water": {"Fire": 2.0, "Water": 0.5, "Grass": 0.5, "Ground": 2.0, "Rock": 2.0, "Dragon": 0.5},
	"Electric": {"Water": 2.0, "Electric": 0.5, "Grass": 0.5, "Ground": 0.0, "Flying": 2.0, "Dragon": 0.5},
	"Grass": {"Fire": 0.5, "Water": 2.0, "Grass": 0.5, "Poison": 0.5, "Ground": 2.0, "Flying": 0.5, "Bug": 0.5, "Rock": 2.0, "Dragon": 0.5, "Steel": 0.5},
	"Ice": {"Fire": 0.5, "Water": 0.5, "Grass": 2.0, "Ice": 0.5, "Ground": 2.0, "Flying": 2.0, "Dragon": 2.0, "Steel": 0.5},
	"Fighting": {"Normal": 2.0, "Ice": 2.0, "Poison": 0.5, "Flying": 0.5, "Psychic": 0.5, "Bug": 0.5, "Rock": 2.0, "Ghost": 0.0, "Dark": 2.0, "Steel": 2.0, "Fairy": 0.5},
	"Poison": {"Grass": 2.0, "Poison": 0.5, "Ground": 0.5, "Rock": 0.5, "Ghost": 0.5, "Steel": 0.0, "Fairy": 2.0},
	"Ground": {"Fire": 2.0, "Electric": 2.0, "Grass": 0.5, "Poison": 2.0, "Flying": 0.0, "Bug": 0.5, "Rock": 2.0, "Steel": 2.0},
	"Flying": {"Electric": 0.5, "Grass": 2.0, "Fighting": 2.0, "Bug": 2.0, "Rock": 0.5, "Steel": 0.5},
	"Psychic": {"Fighting": 2.0, "Poison": 2.0, "Psychic": 0.5, "Dark": 0.0, "Steel": 0.5},
	"Bug": {"Fire": 0.5, "Grass": 2.0, "Fighting": 0.5, "Poison": 0.5, "Flying": 0.5, "Psychic": 2.0, "Ghost": 0.5, "Dark": 2.0, "Steel": 0.5, "Fairy": 0.5},
	"Rock": {"Fire": 2.0, "Ice": 2.0, "Fighting": 0.5, "Ground": 0.5, "Flying": 2.0, "Bug": 2.0, "Steel": 0.5},
	"Ghost": {"Normal": 0.0, "Psychic": 2.0, "Ghost": 2.0, "Dark": 0.5},
	"Dragon": {"Dragon": 2.0, "Steel": 0.5, "Fairy": 0.0},
	"Dark": {"Fighting": 0.5, "Psychic": 2.0, "Ghost": 2.0, "Dark": 0.5, "Fairy": 0.5},
	"Steel": {"Fire": 0.5, "Water": 0.5, "Electric": 0.5, "Ice": 2.0, "Rock": 2.0, "Steel": 0.5, "Fairy": 2.0},
	"Fairy": {"Fire": 0.5, "Fighting": 2.0, "Poison": 0.5, "Dragon": 2.0, "Dark": 2.0, "Steel": 0.5}
}

const STAGE_KEYS := [
	"attack", "defense", "special_attack", "special_defense",
	"speed", "accuracy", "evasion"
]


static func calculate_stats(
	base_stats: Dictionary,
	level: int,
	ivs: Dictionary = {},
	evs: Dictionary = {},
	nature_modifiers: Dictionary = {}
) -> Dictionary:
	var safe_level := clampi(level, 1, 100)
	var result: Dictionary = {}
	var hp_base := int(base_stats.get("hp", 1))
	var hp_iv := clampi(int(ivs.get("hp", 0)), 0, 31)
	var hp_ev := clampi(int(evs.get("hp", 0)), 0, 252)
	var hp_inner := 2 * hp_base + hp_iv + floori(float(hp_ev) / 4.0)
	var base_hp := floori(float(hp_inner * safe_level) / 100.0) + safe_level + 10
	var hp_nature_multiplier := float(nature_modifiers.get("hp", 1.0))
	result["hp"] = maxi(1, floori(float(base_hp) * hp_nature_multiplier))

	for stat_name in ["attack", "defense", "special_attack", "special_defense", "speed"]:
		var base_value := int(base_stats.get(stat_name, 1))
		var iv_value := clampi(int(ivs.get(stat_name, 0)), 0, 31)
		var ev_value := clampi(int(evs.get(stat_name, 0)), 0, 252)
		var inner_value := 2 * base_value + iv_value + floori(float(ev_value) / 4.0)
		var level_component := floori(float(inner_value * safe_level) / 100.0)
		var nature_multiplier := float(nature_modifiers.get(stat_name, 1.0))
		result[stat_name] = maxi(1, floori(float(level_component + 5) * nature_multiplier))

	return result


static func create_battler(
	pokemon_id: String,
	level: int,
	move_ids: Array,
	ivs: Dictionary = {},
	evs: Dictionary = {},
	nature_modifiers: Dictionary = {},
	nature_name: String = ""
) -> Dictionary:
	var pokemon: Dictionary = PokemonDatabase.get_pokemon(pokemon_id)
	if pokemon.is_empty():
		return {}

	var resolved_ivs := IndividualValueRules.normalize_ivs(ivs)
	var resolved_nature := NatureRules.normalize_nature_name(nature_name)
	if resolved_nature.is_empty():
		resolved_nature = NatureRules.generate_nature(pokemon)
	var resolved_nature_modifiers: Dictionary = nature_modifiers.duplicate(true)
	if resolved_nature_modifiers.is_empty():
		resolved_nature_modifiers = NatureRules.get_nature_modifiers(resolved_nature)

	var calculated_stats := calculate_stats(
		pokemon.get("base_stats", {}),
		level,
		resolved_ivs,
		evs,
		resolved_nature_modifiers
	)
	var move_slots: Array = []
	for move_value in move_ids:
		var move_id := str(move_value)
		if MoveDatabase.is_move_banned_from_pool(move_id):
			continue
		var move: Dictionary = MoveDatabase.get_move(move_id)
		if move.is_empty():
			continue
		var move_pp: Variant = move.get("pp", 1)
		# Unimplemented moves with undefined PP get one attempt so their warning can be shown.
		if move_pp == null and not bool(move.get("is_implemented", true)):
			move_pp = 1
		move_slots.append({"id": move_id, "pp": int(move_pp)})

	if move_slots.is_empty():
		var fallback_move := MoveDatabase.get_move("EverybodyMove")
		if not fallback_move.is_empty():
			move_slots.append({"id": "EverybodyMove", "pp": int(fallback_move.get("pp", 1))})

	var stages: Dictionary = {}
	for stat_name in STAGE_KEYS:
		stages[stat_name] = 0

	return {
		"id": pokemon_id,
		"name": str(pokemon.get("name", pokemon_id)),
		"level": clampi(level, 1, 100),
		"types": pokemon.get("types", []).duplicate(),
		"stats": calculated_stats,
		"ivs": resolved_ivs.duplicate(true),
		"evs": evs.duplicate(true),
		"nature": resolved_nature,
		"nature_modifiers": resolved_nature_modifiers.duplicate(true),
		"current_hp": int(calculated_stats.get("hp", 1)),
		"max_hp": int(calculated_stats.get("hp", 1)),
		"moves": move_slots,
		"stages": stages,
		"action_locks": {}
	}


static func get_action_lock_reason(battler: Dictionary, action: String) -> String:
	if action != "run" and action != "switch":
		return ""
	var locks_value: Variant = battler.get("action_locks", {})
	if typeof(locks_value) != TYPE_DICTIONARY:
		return ""
	var locks: Dictionary = locks_value
	return str(locks.get(action, ""))


static func set_action_lock(battler: Dictionary, action: String, reason: String) -> void:
	if action != "run" and action != "switch":
		return
	var locks_value: Variant = battler.get("action_locks", {})
	var locks: Dictionary = (
		locks_value.duplicate(true)
		if typeof(locks_value) == TYPE_DICTIONARY
		else {}
	)
	var normalized_reason := reason.strip_edges()
	if normalized_reason.is_empty():
		locks.erase(action)
	else:
		locks[action] = normalized_reason
	battler["action_locks"] = locks


static func can_run(battler: Dictionary) -> bool:
	return get_action_lock_reason(battler, "run").is_empty()


static func can_switch(battler: Dictionary) -> bool:
	return get_action_lock_reason(battler, "switch").is_empty()


static func resolve_move_type(move: Dictionary, user_types: Array) -> String:
	if str(move.get("type_source", "")) == "user_primary" and not user_types.is_empty():
		return str(user_types[0])
	return str(move.get("type", "Normal"))


static func get_effective_stat(battler: Dictionary, stat_name: String) -> int:
	var stats: Dictionary = battler.get("stats", {})
	var stages: Dictionary = battler.get("stages", {})
	return _apply_stage(int(stats.get(stat_name, 1)), int(stages.get(stat_name, 0)))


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

	if bool(move.get("is_dexited", false)):
		return {
			"message": "%s cannot be used and should be forgotten. Choose a different move."
			% str(move.get("name", move_id)),
			"damage": 0,
			"dexited": true
		}

	if not bool(move.get("is_implemented", true)):
		return {
			"message": "%s tried to use %s, but its effect has not been implemented yet."
			% [attacker.get("name", "Pokémon"), move.get("name", move_id)],
			"damage": 0,
			"unimplemented": true
		}

	move["type"] = resolve_move_type(move, attacker.get("types", []))

	var slot: Dictionary = move_slots[slot_index]
	var current_pp := int(slot.get("pp", 0))
	if current_pp <= 0:
		return {"message": "%s has no PP left!" % move.get("name", move_id), "damage": 0}

	slot["pp"] = current_pp - 1
	move_slots[slot_index] = slot
	attacker["moves"] = move_slots

	var attacker_name := str(attacker.get("name", "Pokémon"))
	var defender_name := str(defender.get("name", "the target"))
	var move_name := str(move.get("name", move_id))
	var move_accuracy: Variant = move.get("accuracy", 100)
	if move_accuracy != null and int(move_accuracy) < 101:
		var hit_chance := _get_accuracy_chance(attacker, defender, int(move_accuracy))
		if float(randi_range(1, 100)) > hit_chance:
			return {"message": "%s used %s, but it missed!" % [attacker_name, move_name], "damage": 0}

	if str(move.get("category", "")) == "status":
		return _apply_status_move(attacker, defender, move, attacker_name, defender_name, move_name)

	var critical_ratio := clampi(int(move.get("crit_ratio", 0)), 0, 3)
	var critical_denominators := [24, 8, 2, 1]
	var is_critical := randi_range(1, int(critical_denominators[critical_ratio])) == 1
	var random_roll := randi_range(85, 100)
	var result := calculate_damage(attacker, defender, move, random_roll, is_critical)

	var damage := int(result.get("damage", 0))
	var effectiveness := float(result.get("effectiveness", 1.0))
	var remaining_hp := maxi(0, int(defender.get("current_hp", 1)) - damage)
	defender["current_hp"] = remaining_hp

	var message := "%s used %s!" % [attacker_name, move_name]
	if is_critical:
		message += " A critical hit!"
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

	result["message"] = message
	result["move_type"] = str(move.get("type", "Normal"))
	result["fainted"] = remaining_hp == 0
	return result


static func calculate_damage(
	attacker: Dictionary,
	defender: Dictionary,
	move: Dictionary,
	random_roll: int,
	is_critical: bool = false
) -> Dictionary:
	var move_power := int(move.get("power", 0))
	if move_power <= 0:
		return {"damage": 0, "base_damage": 0, "effectiveness": 1.0}

	var attacker_stats: Dictionary = attacker.get("stats", {})
	var defender_stats: Dictionary = defender.get("stats", {})
	var attacker_stages: Dictionary = attacker.get("stages", {})
	var defender_stages: Dictionary = defender.get("stages", {})
	var is_physical := str(move.get("category", "physical")) == "physical"
	var attack_key := "attack" if is_physical else "special_attack"
	var defense_key := "defense" if is_physical else "special_defense"

	var attack_stage := int(attacker_stages.get(attack_key, 0))
	var defense_stage := int(defender_stages.get(defense_key, 0))
	if is_critical and attack_stage < 0:
		attack_stage = 0
	if is_critical and defense_stage > 0:
		defense_stage = 0

	var attack_value := _apply_stage(int(attacker_stats.get(attack_key, 1)), attack_stage)
	var defense_value := _apply_stage(int(defender_stats.get(defense_key, 1)), defense_stage)

	var level := clampi(int(attacker.get("level", 1)), 1, 100)
	var level_factor := floori((2.0 * level) / 5.0) + 2
	var attack_division := floori(
		float(level_factor * move_power * attack_value) / maxf(1.0, float(defense_value))
	)
	var base_damage := floori(float(attack_division) / 50.0) + 2

	var damage := base_damage
	if is_critical:
		damage = _round_half_down(float(damage) * 1.5)

	var safe_random_roll := clampi(random_roll, 85, 100)
	damage = floori(float(damage * safe_random_roll) / 100.0)

	var move_type := str(move.get("type", "Normal"))
	var attacker_types: Array = attacker.get("types", [])
	var stab := 1.5 if attacker_types.has(move_type) else 1.0
	if stab != 1.0:
		damage = _round_half_down(float(damage) * stab)

	var effectiveness := get_type_effectiveness(move_type, defender.get("types", []))
	if effectiveness <= 0.0:
		return {
			"damage": 0, "base_damage": base_damage,
			"effectiveness": 0.0, "critical": is_critical,
			"random_roll": safe_random_roll
		}

	var chart_row: Dictionary = TYPE_CHART.get(move_type, {})
	for defender_type in defender.get("types", []):
		damage = _round_half_down(float(damage) * float(chart_row.get(str(defender_type), 1.0)))

	damage = maxi(1, damage)
	return {
		"damage": damage,
		"base_damage": base_damage,
		"effectiveness": effectiveness,
		"critical": is_critical,
		"random_roll": safe_random_roll
	}


static func get_type_effectiveness(move_type: String, defender_types: Array) -> float:
	var multiplier := 1.0
	var chart_row: Dictionary = TYPE_CHART.get(move_type, {})
	for defender_type in defender_types:
		multiplier *= float(chart_row.get(str(defender_type), 1.0))
	return multiplier


static func _apply_status_move(
	attacker: Dictionary,
	defender: Dictionary,
	move: Dictionary,
	attacker_name: String,
	defender_name: String,
	move_name: String
) -> Dictionary:
	var target_stat := str(move.get("target_stat", ""))
	if not STAGE_KEYS.has(target_stat):
		return {"message": "%s used %s, but nothing happened." % [attacker_name, move_name], "damage": 0}

	var target_is_self := str(move.get("target", "opponent")) == "self"
	var target: Dictionary = attacker if target_is_self else defender
	var target_name := attacker_name if target_is_self else defender_name
	var stages: Dictionary = target.get("stages", {}).duplicate(true)
	var current_stage := int(stages.get(target_stat, 0))
	var stage_change := int(move.get("target_stage_change", 0))
	var next_stage := clampi(current_stage + stage_change, -6, 6)
	if next_stage == current_stage:
		return {"message": "%s used %s, but it had no further effect!" % [attacker_name, move_name], "damage": 0}

	stages[target_stat] = next_stage
	target["stages"] = stages

	var stat_label := target_stat.replace("_", " ").capitalize()
	var direction := "fell" if stage_change < 0 else "rose"
	return {
		"message": "%s used %s! %s's %s %s!" % [attacker_name, move_name, target_name, stat_label, direction],
		"damage": 0,
		"stage_change": stage_change
	}


static func _get_accuracy_chance(attacker: Dictionary, defender: Dictionary, base_accuracy: int) -> float:
	var attacker_stages: Dictionary = attacker.get("stages", {})
	var defender_stages: Dictionary = defender.get("stages", {})
	var accuracy_stage := clampi(int(attacker_stages.get("accuracy", 0)), -6, 6)
	var evasion_stage := clampi(int(defender_stages.get("evasion", 0)), -6, 6)
	var accuracy_multiplier := _accuracy_stage_multiplier(accuracy_stage)
	var evasion_multiplier := _accuracy_stage_multiplier(evasion_stage)
	return clampf(float(base_accuracy) * accuracy_multiplier / evasion_multiplier, 1.0, 100.0)


static func _accuracy_stage_multiplier(stage: int) -> float:
	if stage >= 0:
		return float(3 + stage) / 3.0
	return 3.0 / float(3 - stage)


static func _apply_stage(value: int, stage: int) -> int:
	var safe_stage := clampi(stage, -6, 6)
	if safe_stage >= 0:
		return maxi(1, floori(float(value) * float(2 + safe_stage) / 2.0))
	return maxi(1, floori(float(value) * 2.0 / float(2 - safe_stage)))


static func _round_half_down(value: float) -> int:
	return int(ceil(value - 0.5))
