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
* Settings also provides a confirmed Delete Local Save action. The profile is stored at `user://profile.cfg`; deleting it removes the starter, level, experience, and known moves, then returns to starter selection.
* Button callbacks that can rebuild the interface are connected with deferred signal delivery, and old screen roots are queued for deletion so a pressed button is not freed while its signal is being emitted.

## Battle prototype

* A local training battle is available from the main menu. It is a one-on-one, turn-based fight against another starter selected to give the player's starter a favorable type matchup.
* Starter records define `starting_moves` and `level_up_moves`. Move definitions are separate JSON files in `Data/Moves`, with the filename stem serving as the stable move ID.
* The initial move set includes damaging moves and basic Attack/Defense stage-lowering moves. Move data includes type, category, power, accuracy, and PP. Bulbasaur learns Vine Whip at level 7 and Razor Leaf at level 8; Charmander learns Ember and Fire Fang; Squirtle learns Water Gun and Bite.
* Battle stats are calculated from species base stats and level using the standard neutral baseline formulas, with IVs and EVs treated as zero and neutral natures. IVs, EVs, natures, abilities, held items, critical hits, status conditions, switching, and the full type chart are not implemented in this prototype.
* Damage supports physical/special categories, STAB, random damage variation, and Fire/Water/Grass type interactions.
* The prototype starts the selected starter at level 7. Winning a training battle grants 100 experience. Experience uses a cubic total-experience curve (`level^3`); level and known moves are saved in the local profile. Each new battle restores both Pokémon to full HP.

## Pokémon data and form inheritance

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

