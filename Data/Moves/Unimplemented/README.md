# Unimplemented moves

Move JSON files in this folder are loaded recursively, but the move database marks them as unimplemented based on their folder location.

These moves retain their basic game data, including name, type, category (null when the category is dynamic or unknown), power, accuracy, PP, and priority where available. They are blocked from executing in battle until their complete effects can be represented accurately.

The current battle engine supports ordinary single-target damage, critical-hit ratios, guaranteed-hit accuracy, and single-target one-stat stage changes. Spread moves (including spread stat changes), status conditions, flinching, healing, recoil, multi-hit attacks, variable power or damage category, powder-based effects and immunities, field effects, transformations, Dynamax, and Z-Move logic remain here. A move is not implemented merely because its single-target behavior happens to work in the current one-on-one test battle.

Subfolders under this directory inherit the unimplemented status. `Dexited/` is a separate classification; its moves receive a Dexit-specific rejection instead of the unfinished-effect warning. Move IDs remain based on the JSON filename without its extension and must be unique across all of `Data/Moves`.
