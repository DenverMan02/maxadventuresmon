# Move data

Move JSON files are loaded recursively. The filename without `.json` is the move's stable ID.

- Basic move data is sourced from [PokémonDB's move database](https://github.com/pokemondb/database/blob/master/data/moves.yaml).
- PokeAPI's move-effect descriptions are used to determine which effects the current battle engine supports.
- The root folder contains moves whose current effects are supported by the battle engine.
- `Unimplemented/` contains moves whose data is imported but whose complete effects are not yet supported.
- The current import contains 777 moves after excluding the 157 approved Dexit moves: 107 currently implementable and 670 quarantined.

Do not move a move out of `Unimplemented/` until its complete effect is implemented and tested.
