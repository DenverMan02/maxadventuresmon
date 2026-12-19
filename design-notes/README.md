# Design Notes

This folder collects the game's design decisions and mechanics. Treat confirmed rules as the current design baseline; label future ideas or unresolved details separately rather than silently treating them as finalized.

## Expedition flow and rewards

* Players encounter bosses during expeditions.
* After the boss encounter is resolved—whether the players win or lose—the Pokémon claim/decision phase takes place.
* Available claims are shown to players, and players get time to decide which Pokémon to claim.
* If multiple players try to claim the same Pokémon, the successful claimant is selected randomly.
* Losing means the players do not receive the boss reward.
* A Pokémon that is shiny remains shiny when claimed.

## Wild encounters

* Wild Pokémon are always present.
* Wild encounters are random.
* An encounter reveals one of the Pokémon's types early. The revealed type is randomly selected from that Pokémon's actual type or types.
* Wild encounters are seeded using a seed generated from the time and the player ID.

## NPC allies

* NPC allies claim any Pokémon that players leave unclaimed.
* NPC allies will usually switch out their Pokémon when that Pokémon matches the boss's type.
* NPC allies only receive Leftovers.

## Rental formats

* In rental formats, a claimed Pokémon can replace one of the player's own Pokémon, if the player chooses.

## Dynamax and Z-Moves

* The game includes both Dynamax and Z-Moves.
* A Pokémon holding a Z-Crystal cannot Dynamax. These mechanics are mutually exclusive for that Pokémon.
* The Light Trio have an anti-Z-Move perk on their designated signature moves: when one of these moves targets a Pokémon that is currently attempting to use a Z-Move, it receives infinite priority and resolves first. This does not directly cancel the Z-Move; if the target survives, its Z-Move can still proceed.

  * Solgaleo: Sunsteel Strike.
  * Lunala: Moongeist Beam.
  * Necrozma: Photon Geyser and Prismatic Laser.

## Startup flow and main menu

* A new local profile starts at the starter selection screen and chooses Bulbasaur, Charmander, or Squirtle.
* The selected starter is saved locally in the Godot user data directory and is loaded on later launches.
* After choosing a starter, the player enters the main menu.
* The main menu provides Expeditions, Pokémon, Bag, and Settings sections. Sections whose gameplay systems are not implemented yet show an explanatory placeholder instead of pretending to be playable.
* The starter can be changed from Settings.
* Developer mode is activated by entering the keyboard sequence 7, 3, 4, 6. The `debug_enabled` account flag is stored in the local profile and remains enabled after restarting the game. Developer mode exposes the debug starter picker and Pokémon Editor from the main menu. The starter picker can select any of the 1,025 base National Dex species, including species in `Data/Pokemon/Dexited`, and choose a starting level from 1 through 100. Confirming the choice replaces the current starter and resets its progress; the chosen level is stored using that species' own growth curve. These tools are not normal player-facing settings.
* Settings also provides a confirmed Delete Local Save action. The profile is stored at `user://profile.cfg`; deleting it removes the starter, level, experience, and known moves, then returns to starter selection.
* Button callbacks that can rebuild the interface are connected with deferred signal delivery, and old screen roots are queued for deletion so a pressed button is not freed while its signal is being emitted.

## Battle rules baseline

* The primary battle ruleset is Generation IX. Dynamax/Gigantamax use Generation VIII rules; Z-Moves and Ultra Burst use Generation VII rules. Cross-generation interactions must be explicitly designed rather than inferred.
* Species data defines a `growth_rate` chosen from the six official growth groups. All six level thresholds are calculated by `ExperienceManager`; total EXP is stored in the local profile. Level 1 is explicitly zero EXP, matching the Generation III+ game tables.
* Base EXP yield is generated from base-stat total and evolutionary classification: first stage 3/20, intermediate stage 6/20, fully evolved stage 9/20, and non-legendary standalone stage 6/20. Legendary, Mythical, Paradox, and Ultra Beast species use 9/20. Custom/non-canon Mega, Ultra Burst, and Gigantamax forms use the project-specific 11/20 coefficient. Canonical Mega forms retain the species' ordinary evolutionary-stage coefficient (normally 9/20 for a fully evolved species).
* Base EXP yields are calculated, never individually stored. Happiny, Chansey, Blissey, and Audino receive a 1.5× species-family multiplier by default; individual species can override this with `base_experience_multiplier`. Rounding is to the nearest whole number, with halves rounded upward.
* Battle EXP uses the Generation VII–IX scaled formula: floor(base yield × defeated level / 5) × ((2 × defeated level + 10) / (defeated level + recipient level + 10))^2.5 + 1, with half-down rounding. The defeated level and recipient-level ratio create a dropoff when battling opponents below the recipient's level. Held-item, friendship, trade, evolution, and EXP-power modifiers are supported as inputs but default to 1.
* `ExperienceManager.exp_share_enabled` is an internal EXP Share toggle and defaults to `false`. When disabled, only Pokémon that participated in battle gain EXP; switch-trained participants each receive the normal award and reserves receive none. When enabled, participants still receive the normal award, while half of the main Pokémon's final award (after modifiers) is split as evenly as possible among nonparticipants. Any remainder is assigned one EXP at a time in party order.
* Battle stats use the Generation III–IX formulas with explicit IVs, EVs, and nature modifiers. The current training battle uses 0 IVs, 0 EVs, and a neutral nature until individual values are assigned.
* Damage uses the Generation V–IX base-damage floor sequence, Gen IX's 85–100 integer random factor, critical-hit chance/multiplier, STAB, and the complete Generation IX type chart. Physical/special stat stages, accuracy/evasion stages, and Speed stages are supported. Abilities, items, weather, screens, burn, Tera, Dynamax, and Z-Move modifiers remain future modifier passes.
* The local training battle is a one-on-one rules test. Spread-target moves remain unimplemented until multi-target selection and spread-damage modifiers are modeled; they must not be treated as implemented merely because they can hit the sole opponent in a one-on-one battle. Species move definitions are data-driven; the known starter move lists are not yet complete.
* The local profile starts at level 7. Existing temporary cubic-XP saves are migrated by preserving their reached level and moving total EXP to that level's Generation IX growth threshold.

## Recursive data loading and unfinished moves

* Pokémon and move JSON data is loaded recursively from `Data/Pokemon` and `Data/Moves`, including nested subfolders.
* A Pokémon or move's stable ID remains the JSON filename stem, regardless of its subfolder. IDs must therefore remain unique across each entire data root.
* Any move JSON stored inside a folder named `Unimplemented` (including nested folders beneath it; folder matching is case-insensitive) is loaded with `is_implemented: false`. The folder is for moves whose battle effects are not fully implemented.
* Any move JSON stored inside a folder named `Debug` (including nested folders beneath it; folder matching is case-insensitive) is tagged `is_debug`. Debug moves are excluded from normal move pools and move-banlist candidates, and cannot be included through ordinary saved or level-up move lists. The battle test setup may inject `EverybodyMove` when a Pokémon has no remaining moves.
* Attempting to use an unimplemented move produces a battle-log message explaining that its effect has not been implemented. The move does not execute and does not consume PP. Moves outside `Unimplemented` are treated as implemented unless their battle logic says otherwise.

## Move data coverage

* Move JSON files use the filename stem as their stable ID and are loaded recursively from `Data/Moves`.
* Move records preserve the source move name, type, optional `type_source` rule, category (null for dynamic categories not yet modeled), base power, accuracy, PP, and priority.
* `type_source: "user_primary"` resolves a move's type from the first type in the attacking Pokémon's type list. Both the debug-only `EverybodyMove` and Revelation Dance use this rule.
* Status moves use zero power. A null accuracy or accuracy value of 101 means the move bypasses the ordinary accuracy/evasion check.
* `crit_ratio` uses the battle engine's supported critical-hit stages: 1 for an increased critical-hit rate and 3 for guaranteed critical hits.
* The currently implemented move effects are limited to ordinary single-target damage, supported critical-hit behavior, guaranteed-hit behavior, and a single stat-stage change targeting the user or one opponent. Spread-target moves, moves whose damage category or attacking stat is selected dynamically, and moves whose additional move-specific effects are unsupported remain unimplemented.
* Any other move effect or battle-mode-specific behavior remains in `Data/Moves/Unimplemented`. Its basic data is retained, but the move is blocked from executing until its complete effect is implemented.
* If a move in `Unimplemented` has no defined PP, the temporary battle slot allows one attempt solely to display the unfinished-effect warning. The move is still blocked and never consumes PP.
* The 157 user-approved Dexit moves have basic data under `Data/Moves/Dexited`. They are marked `is_dexited`, rejected before turn order and PP consumption, and prompt the player to forget the move and choose a different one. The opponent AI never selects them.
* The 934 standard moves are split into 91 implemented moves, 686 unfinished moves, and 157 Dexit moves. The separate `Debug/` folder contains one testing-only move, `EverybodyMove`. Basic move data comes from PokémonDB's move database; PokeAPI effect descriptions were used to identify effects that the current engine can safely represent.

## Pokémon data and form inheritance

* Pokémon sprites default to a 4× integer scale because their source art uses 1×1 texel pixels. Field-camp and battle platforms and shadows use a 2× integer scale because their source art uses 2×2 texel pixels. Each Pokémon record has a `graphics` object containing `scale` (1–16, default 4), `shadow` (1–3, default 3), `offset_x`, and `offset_y` (integer screen-pixel offsets, default 0). The in-game Pokémon Editor writes each change directly to the selected species' JSON file. These settings apply in both field camp and battle. Alternate forms inherit the base form's graphics settings unless they declare their own.

* The base National Pokédex catalogue contains all 1,025 species, from Bulbasaur (#1) through Pecharunt (#1,025). This species-only pass does not add the separate alternate-form records.
* Each species record contains its basic identity, generation, growth rate, Pokédex genus, types, height, weight, base stats, abilities, and evolution references. Pokémon records intentionally contain no move lists; learnsets belong to the separate move data.
* Pokémon files are loaded recursively. Any JSON beneath a folder named `Dexited` (case-insensitive, including nested folders) receives `is_dexited: true` from its folder location. The 40 confirmed Dexit species stay queryable in the catalogue, and `PokemonDatabase.is_pokemon_banned_from_pool()` provides the same central exclusion check used by other pools. Deoxys is represented by its base species record here; all Deoxys formes are covered by the Dexit designation and should also live under `Dexited/` when added.

* Every Pokémon form has its own JSON file, including base forms and alternate forms.
* A form JSON only needs to contain data that differs from its base form. Any omitted field inherits the value from the base form.
* Form data must identify which base form it inherits from.
* Inheritance is resolved field by field. Nested objects are merged recursively, so overriding one base stat does not discard the other five stats or unrelated data.
* When an array is explicitly provided by a form, that array replaces the inherited array; when omitted, the base form's array is inherited.
* The resolved form data is the combination of the base form's data and that form's overrides. Do not duplicate unchanged data in every form file.

* A JSON filename without its extension is the stable ID used to look up that Pokémon form.
* An alternate-form file sets `base_form` to the base form's filename stem (for example, `Charizard`). It may also set `form` to a display label such as `Mega X`.
* Alternate forms keep the same `nationaldex` number as their species. National Dex lookups return the base form; alternate forms are looked up by their file ID.

## Evolution references

* Evolution links use Pokémon file IDs/names rather than National Dex numbers.
* Each `evolutions.to` entry and non-null `evolutions.from` object identifies the species using a `pokemon` field containing the target Pokémon's JSON filename stem (for example, `"Ivysaur"`).
* Evolution references also store the evolution `method` and any conditions such as `level`.
* National Dex numbers remain identity and display data; they are not foreign keys for evolution links.

## Special forms and transformations

* Ultra Burst forms are activated using Z-Crystals.
* The following forms are treated as Ultra Bursts, converting the corresponding Z-Mega concepts:

  * Ultra Lucario.
  * Ultra Garchomp.
  * Ultra Absol.
* Ultra Zygarde is also included as a special form, based on Mega Zygarde.
* Zacian and Zamazenta each have a signature Z-Move. Using the move transforms them into their respective Crowned forms, and they remain in those forms until the Z-Move has been fully used.
* Eternatus can temporarily transform into a nerfed Eternamax form.
* Mega Froslass is converted into a Gigantamax form.

## Gigantamax and Dynamax interactions

* All Gigantamax forms gain +50 base HP, since many of them are otherwise downgrades.
* Dynamaxed Calyrex is immune to the perk that causes moves to deal double damage to Dynamaxed Pokémon.
* This Calyrex exception is lore-informed: Calyrex's Dynamax uses a different, blue energy. Zacian's, Zamazenta's, and Eternatus's anti-Dynamax moves were made to counter Eternatus's Dynamax, not Calyrex's.

## Co-op

* Co-op expeditions are possible only in expeditions where the player already has ally trainers.

## Dexit list

The following Pokémon have been confirmed as dexited:

### Paldea

* Koraidon
* Miraidon
* Terapagos
* Okidogi
* Munkidori
* Fezandipiti

### Regis

* Regirock
* Regice
* Registeel
* Regigigas
* Regieleki
* Regidrago

### Forces of Nature (Genies)

* Tornadus
* Thundurus
* Landorus
* Enamorus

### Swords of Justice

* Cobalion
* Terrakion
* Virizion
* Keldeo

### Eon duo and other individual cuts

* Latias
* Latios
* Cresselia

### Kalos duo

* Xerneas
* Yveltal

### Super-Ancient Pokémon

* Groudon
* Kyogre
* Rayquaza

### Tao trio

* Reshiram
* Zekrom
* Kyurem

### Deoxys

* Deoxys (all formes)

### Mythicals

* Darkrai
* Zeraora
* Magearna
* Diancie
* Hoopa
* Manaphy
* Phione
* Celebi

**Current dexit total: 40 Pokémon.**

