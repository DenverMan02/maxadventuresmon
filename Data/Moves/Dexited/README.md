# Dexited moves

This folder contains the 157 moves explicitly approved for the project's move Dexit.

Each JSON file preserves the move's basic catalog data: name, type, category, power, accuracy, PP, and priority. Null values are retained where the source catalog does not define a fixed value; status moves use zero power.

MoveDatabase marks these records with `is_dexited: true` and `is_implemented: false`. This is distinct from `Unimplemented/`: Dexit is an intentional exclusion, not merely an unfinished battle effect.

Attempting to use one of these moves is rejected before turn order or PP expenditure. The battle log says the move cannot be used and should be forgotten, and the player must choose another move.
