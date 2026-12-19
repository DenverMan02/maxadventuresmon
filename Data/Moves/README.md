# Move data

Move JSON files are loaded recursively. The filename without `.json` is the move's stable ID.

- Basic move data is sourced from [PokémonDB's move database](https://github.com/pokemondb/database/blob/master/data/moves.yaml).
- PokeAPI's move-effect descriptions are used to determine which effects the current battle engine supports.
- The root folder contains moves whose current effects are supported by the battle engine.
- `Unimplemented/` contains moves whose data is imported but whose complete effects are not yet supported.
- `Dexited/` contains the 157 user-approved Dexit moves, with their basic data retained but a separate `is_dexited` flag that prevents use.
- The current catalog contains 934 moves: 90 implemented, 687 unimplemented, and 157 user-approved Dexit moves stored in `Dexited/`.

Moves in `Dexited/` are intentionally unavailable: attempting one in battle is rejected, consumes no PP, does not advance the turn, and tells the player to forget it and choose another move.

Do not move a move out of `Unimplemented/` until its complete effect is implemented and tested.
