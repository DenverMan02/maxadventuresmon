# Unimplemented moves

Place move JSON files here when their battle effects are not fully implemented.

The move database scans this folder recursively. Every move found inside this folder, including its nested subfolders, is still loaded as data but receives `is_implemented: false`.

When one of these moves is attempted in battle, the battle log reports that its effect has not been implemented. The move has no battle effect and does not consume PP.

Move IDs are still based on the JSON filename (without `.json`), so keep move IDs unique across all of `Data/Moves`.
