# Design Notes

This folder collects the game's design decisions and mechanics. Treat confirmed rules as the current design baseline; label future ideas or unresolved details separately rather than silently treating them as finalized.

## Expedition flow and rewards

- Players encounter bosses during expeditions.
- After the boss encounter is resolved—whether the players win or lose—the Pokémon claim/decision phase takes place.
- Available claims are shown to players, and players get time to decide which Pokémon to claim.
- If multiple players try to claim the same Pokémon, the successful claimant is selected randomly.
- Losing means the players do not receive the boss reward.
- A Pokémon that is shiny remains shiny when claimed.

## Wild encounters

- Wild Pokémon are always present.
- Wild encounters are random.
- An encounter reveals one of the Pokémon's types early. The revealed type is randomly selected from that Pokémon's actual type or types.
- Wild encounters are seeded using a seed generated from the time and the player ID.

## NPC allies

- NPC allies claim any Pokémon that players leave unclaimed.
- NPC allies will usually switch out their Pokémon when that Pokémon matches the boss's type.
- NPC allies only receive Leftovers.

## Rental formats

- In rental formats, a claimed Pokémon can replace one of the player's own Pokémon, if the player chooses.

## Dynamax and Z-Moves

- The game includes both Dynamax and Z-Moves.
- A Pokémon holding a Z-Crystal cannot Dynamax. These mechanics are mutually exclusive for that Pokémon.

## Co-op

- Co-op expeditions are possible only in expeditions where the player already has ally trainers.
