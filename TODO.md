# TODO — Deferred Code Organization

**Status:** Backburner — not currently in progress.

## Goal

Make `Scripts/Main.gd` less intimidating by moving related implementation into smaller, specialized GDScript files.

## Non-negotiable constraint

**Keep the game as one scene.** This task is about splitting code across script files, not creating separate scenes for individual screens.

Preserve existing behavior while extracting code. Avoid a large rewrite.

## Deferred checklist

- [ ] **Pokémon graphics** — Extract sprite sizing/positioning, shadow generation, Alpha outlines, eye recolouring/glow, and graphics caches into a dedicated graphics script.
- [ ] **Battle presentation** — Extract battle screen construction and presentation helpers (battler sprites, platforms, status panels, move buttons, and UI updates).
- [ ] **Party presentation** — Extract the Party screen and its Summary, Stats, Moves, Abilities, and Other sections.
- [ ] **Starter selection** — Extract starter selection and the debug Pokémon picker.
- [ ] **Pokémon graphics editor** — Extract the editor UI, search/selection, preview, and graphics controls.
- [ ] **Settings and supporting screens** — Extract settings and other screen-specific UI/confirmation panels.
- [ ] **Player progress and navigation** — Review save/load, progression state, and screen navigation; split out cohesive responsibilities where appropriate.
- [ ] **Main.gd cleanup** — Leave Main.gd primarily responsible for coordinating the game and shared state rather than implementing every screen and helper.

## Suggested order

1. Start with Pokémon graphics as the first extraction.
2. Move one responsibility at a time.
3. Update or relocate the relevant tests alongside each extraction.
4. Verify each change before continuing.
5. Review the remaining responsibilities in Main.gd at the end.

**No deadline.** This is deferred maintainability work, not a current gameplay feature.
