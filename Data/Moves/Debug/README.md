# Debug moves

Moves in this folder exist only for controlled testing. They are marked `is_debug` and excluded from normal move pools and move-banlist candidates. The battle test setup can inject `EverybodyMove` into a Pokémon that otherwise has no moves.

`EverybodyMove` is a 40-power, 100-accuracy physical move whose type resolves to the user's primary type.
