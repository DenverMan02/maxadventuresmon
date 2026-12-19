# Move data

Move JSON files are loaded recursively. The filename without `.json` is the move's stable ID.

- Basic move data is sourced from [PokémonDB's move database](https://github.com/pokemondb/database/blob/master/data/moves.yaml).
- PokeAPI's move-effect descriptions are used to determine which effects the current battle engine supports.
- The root folder contains moves whose current effects are supported by the battle engine.
- `Unimplemented/` contains moves whose data is imported but whose complete effects are not yet supported.
- `Dexited/` contains the 157 user-approved Dexit moves, with their basic data retained but a separate `is_dexited` flag that prevents use.
- `Debug/` contains testing-only moves. These records are marked `is_debug`, excluded from the normal move pool and move-banlist candidates, and are never learned through ordinary move lists. They can still be injected by the battle test setup when a Pokémon has no usable moves.
- A move with `type_source: "user_primary"` resolves its battle type from the user's first listed type. This is used by `EverybodyMove` and Revelation Dance.
- The catalog contains 934 standard moves: 91 implemented, 686 unimplemented, and 157 user-approved Dexit moves, plus 1 debug-only move in `Debug/`.

Moves in `Dexited/` are intentionally unavailable: attempting one in battle is rejected, consumes no PP, does not advance the turn, and tells the player to forget it and choose another move.

Do not move a move out of `Unimplemented/` until its complete effect is implemented and tested.
