# Pokémon data

This directory contains one JSON record for each base National Dex species (#1–#1,025, Bulbasaur through Pecharunt). Alternate forms are separate records and are not part of this 1,025-species import.

Each record contains basic species information: National Dex number, name, generation, growth rate, Pokédex genus, types, height, weight, six base stats, abilities, and evolution references. Pokémon records intentionally contain **no moves or learnsets**; move data belongs under `Data/Moves`.

The JSON filename stem is the stable Pokémon ID. IDs are derived from PokeAPI species identifiers in PascalCase (for example, `mr-mime` becomes `MrMime`). Evolution links refer to those file IDs rather than National Dex numbers.

## Graphics settings

Each loaded Pokémon record has a `graphics` object with these settings:

- `scale`: integer sprite multiplier (1–16; default 4).
- `shadow`: shadow texture number (1, 2, or 3; default 3).
- `offset_x` and `offset_y`: integer screen-pixel offsets for sprite placement (default 0).

The database supplies defaults for existing records that omit `graphics`. The first time the in-game Pokémon Editor is opened, it writes the default `graphics` object into every base Pokémon JSON file (including Dexited species). Subsequent edits are written immediately to the selected Pokémon's own JSON file, then the database is reloaded. Alternate forms inherit the base form's graphics settings unless they explicitly define their own `graphics` object.

## Dexit

`Dexited/` contains the 40 user-confirmed Dexit species. The loader marks every JSON beneath that folder (including nested folders) with `is_dexited: true`; the flag is derived from folder location, not duplicated inside each species record. Dexited Pokémon remain queryable, and the database provides `is_pokemon_banned_from_pool()` for systems that need to exclude them.

Deoxys is included as its base species record in this 1,025-species set. Its alternate formes are also covered by the Dexit designation and must be stored under `Dexited/` when they are added.

## Source

Basic species information was imported from the public [PokeAPI data repository](https://github.com/PokeAPI/pokeapi/tree/master/data/v2/csv), including Pokémon, species, English species-name/genus, stat, type, ability, growth-rate, and evolution tables.
