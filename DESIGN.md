# UI & Interaction Design Standard

> **Read this before designing, implementing, or polishing any UI in this project.** This is the durable design brief for future contributors and AI agents. The repository's game rules and code remain the source of truth for behavior; this file governs how the interface should communicate that behavior.

## 1. Product and platform

This is a Pokémon expedition / battle RPG built in **Godot 4.8 with GDScript and Godot Control nodes**. It is not a website, SaaS dashboard, React app, or mobile web app.

- Implement interfaces with Godot scenes, Controls, Containers, Themes, StyleBoxes, Tweens, and AnimationPlayers as appropriate.
- Do not introduce React, React Native, Expo, Next.js, Tailwind, CSS, browser components, or web UI libraries.
- Keep the project's GL Compatibility renderer. Do not change the renderer as part of UI work.
- Preserve game mechanics, battle calculations, save data, navigation, and existing working interactions unless the task explicitly asks to change them.
- A visual change must not silently change gameplay behavior or invent features that do not exist.

## 2. The product's visual world

The UI should feel like it belongs to a Pokémon adventure game: a coherent game interface with a world, a battle space, a trainer, a party, moves, types, and expedition context. It should not look like a generic AI-generated productivity dashboard wearing Pokémon labels.

Design each screen around its actual job:
- **Battle:** the battlefield and Pokémon are the stars. HUDs and move controls should support the action without obscuring it.
- **Starter selection:** make the three partner choices feel like meaningful Pokémon choices, with the sprites, identity, typing, and useful comparison details doing the work.
- **Main menu:** establish the player's current adventure and make the next meaningful action easy to find. Do not force every destination into identical cards.
- **Party / Pokédex / move management:** optimize for inspecting Pokémon data and making game decisions.
- **Settings and save management:** prioritize clear labels, predictable controls, confirmation for destructive actions, and understandable error states.

Use visual references from actual Pokémon games and strong game interfaces where helpful. Research the specific interaction before inventing a generic pattern. The project's existing pixel-art sprites, battle backgrounds, type badges, and fonts are useful source material; use them deliberately rather than as decoration.

The final visual identity is not locked to one screenshot or one palette. Improve it through deliberate design choices and rendered review, not by repeatedly applying the same dark panel, rounded-card, and accent-border treatment to every screen.

### Current working art direction

The current UI direction is a **Generation V-inspired Pokémon game interface**: crisp pixel-art content, readable game typography, field scenery, compact parchment/cream status surfaces, and semantic type colors. It is a working direction to validate in-game, not a license to copy a specific Pokémon screen pixel-for-pixel.

- Battle screens prioritize an open battlefield, Pokémon and status HUDs, then a substantial command console along the bottom. Give the battle log a meaningful share of the console rather than squeezing it into a narrow strip. The move grid and buttons expand vertically; keep a two-column grid whose row size comfortably fits the larger move type badges and readable move details.
- Battle HUDs use warm, high-contrast surfaces so the game state remains readable over the field background.
- Move buttons use restrained tints of their move type and show type, category/power, and remaining PP together.
- Starter choice is a deliberate list of three meaningful partners, not a generic marketing-card grid.
- Trainer camp gives the active partner a clear profile area and makes the currently implemented action easy to find. Player-side Pokémon art in field camp, the selected starter preview, and the settings partner profile is horizontally flipped to face into the scene. Only show destinations that actually work; omit unfinished features instead of adding placeholder buttons or "in development" labels.
- Party and settings screens are inspection/task surfaces, with data grouped by meaning instead of being hidden in one large paragraph.
- All interface text uses the existing Power Clear pixel fonts. Use the regular and bold faces to establish hierarchy; do not use WenKai for UI copy.
- Use the project's grass background/platform assets, Pokémon sprites, shadow sprites, type badges, and party portraits. Keep pixel art on nearest-neighbor filtering and size it from native texture dimensions with explicit integer scale factors. Pokémon type badges use their real badge sprites rather than type-colored text; the 64×32 badge art is normally shown at 128×64 (2×) with tight spacing. Battle move buttons also use the full 128×64 badge, with card height and text layout designed around it.
- The party screen prefers `Assets/Pokemon/Portraits/<Pokemon>.png` where a portrait exists, falling back to the normal sprite only when no portrait is available. Show the party portrait in the roster, not a second copy in the summary panel; let the inspection panel use the remaining screen width. Arrange stats and known moves as side-by-side sections on wide viewports, and ensure the grid cells and move rows themselves expand instead of leaving all visible data bunched at the left. Do not add the National Pokédex number to the summary. Keep party art restrained and use whole-number scale factors.
- Screen roots and main content rows should expand to the available viewport width. Avoid layouts that collapse around their minimum content width and leave large unused areas.

This direction should be assessed against screenshots from the running Godot project. Adjust details when real runtime review or confirmed user feedback shows a better solution.

### Current redesign sequence

For the current screen redesign, the implementation order is explicitly:
1. Starter selection.
2. Pokémon / party inspection.
3. Main menu / field camp.
4. Settings and save management.
5. **Battle screen last.**

Do not move battle ahead of the other screens. Keep the battle mechanics untouched while the non-battle screens are being designed and validated. Review each screen in the running game before treating it as finished.

For the initial party implementation, show the actual party count (currently 1/6), the owned Pokémon, and clearly empty slots. Never fill empty team slots with fake Pokémon or demo data. The starter screen may use the repository's Poké Ball item sprites as the selection objects, with the selected Pokémon's real sprite and data shown in a separate preview.

## 3. Reference library and how to use it

These are standing references for UI work in this repository. Read the relevant material when a task calls for it; do not blindly copy framework-specific code.

### Impeccable — broad design and anti-slop reference

https://github.com/pbakaus/impeccable

Use its design judgment and workflows for:
- establishing a clear design direction before implementation;
- critique, audit, polish, layout, typography, color, UX copy, accessibility, and edge cases;
- distinguishing refinement of an existing design from a genuine redesign;
- checking the rendered experience instead of treating source code as proof of quality;
- finishing the whole interaction path rather than stopping after the first attractive screen.

Its guidance is broader than React, but its CLI/browser tooling may target web workflows. **Adapt the design principles to Godot; do not introduce its web tooling or a web stack into this game.**

### Emil Kowalski's design-engineering skills

https://github.com/emilkowalski/skills

Use the transferable design judgment and workflows:
- `emil-design-eng`: craft, interaction details, and visual / motion review;
- `animate` and `review-animations`: decide whether motion is needed, then evaluate whether it feels correct;
- `prototype`: explore genuinely different design directions in isolation before choosing one;
- `break-ui`: stress-test interfaces with worst-case data and states;
- `learn-taste`: turn confirmed user feedback into durable project design rules.

Some entries are specifically for React Native / Expo or web tooling. In particular, do not use `animate-expo`, web-only implementation recipes, or library recommendations as if this project were a React app. Translate concepts to Godot's native UI and animation systems.

### Anti-vibe-coded UI article

https://www.no404.tr/en/blog/30-reasons-your-website-looks-vibe-coded

Use this as a warning against shipping the first generic AI-generated result. Especially watch for:
- default gradients, neon accents, glow effects, and shadows with no functional purpose;
- identical rounded cards repeated across a screen;
- generic three-card / bento layouts used regardless of the content;
- icons or emojis added to every heading just to fill space;
- arbitrary rainbow colors instead of semantic color;
- decorative motion that does not explain state or interaction;
- generic typography that has no relationship to the game's identity;
- polished-looking placeholders that hide missing or nonfunctional product behavior.

These are warning signs, not a checklist of absolute bans. A gradient, card, icon, rounded corner, or animation is appropriate when it has a specific reason in this game's visual language. Avoid the pattern of using them everywhere by default.

## 4. Design principles

### Anti-AI-UI rules from hands-on critique

These are explicit project requirements, not optional polish:

- **No gratuitous control hints.** Do not plaster screens with keyboard shortcuts, controller legends, or instructions such as "press X to attack" when the interaction is already obvious. Show a hint only when it solves a real usability problem, and only in the context where it is needed.
- **One piece of copy, one job.** Remove repeated explanations, duplicate headings, redundant status labels, and filler subtitles. A title, kicker, subtitle, panel heading, and sentence should not all repeat the same information. Avoid slash-separated location/mode captions and generic role labels such as “Your partner” or “Opponent” when Pokémon names, HUD placement, and sprites already make the sides obvious.
- **Typography uses the game's pixel font throughout.** Use the existing Power Clear regular and bold fonts for all interface text, descriptions, menu labels, buttons, names, headings, and game-state data. Establish hierarchy through size and weight rather than switching to a non-pixel UI face. Use sentence case by default; keep only conventional abbreviations such as HP, PP, and EXP uppercase.
- **No arbitrary decoration.** A green rule, accent stripe, divider, border, or glow is not automatically good design. Keep it only when it establishes grouping, hierarchy, state, or another clear purpose.
- **Use the available space deliberately.** Do not leave huge empty regions because the layout was never composed for the screen. Give important Pokémon art and useful controls room to breathe, scale content appropriately, and arrange related information to fit the viewport. Screen roots and primary rows should expand instead of stopping at their minimum content width. Remove repeated Pokémon art when the same partner is already represented in the roster. Do not fill blank space with random hints, decorative bars, or extra copy.
- **Keep game text readable.** When a screen feels undersized, increase the relevant UI text and hierarchy rather than adding more labels. Keep key field-camp level text prominent.
- **Interaction states must not fight.** Selected, checked, expanded, and active states must remain recognizable while hovered or focused. Mouse hover and keyboard focus use the same game-style select visual; hover must not erase a selected state. Arrow keys move selection spatially between nearby controls based on their on-screen positions, rather than following a generic web-style focus order. Show a clear game selection pointer beside the focused control. Important action labels must retain readable contrast in normal, hover, focus, pressed, hover-pressed, and disabled states.
- **Do not add controls to make a screen look busy.** Each button must lead to a real, meaningful action. Do not use separate VIEW buttons, fake availability labels, or disabled placeholder destinations when a simple action or omission is clearer.

### Purpose before decoration

Every visible element should communicate game information, establish hierarchy, or help the player act. If removing an element makes the screen clearer without losing meaning, remove it.

### A distinct composition per screen

Do not assume every screen needs a centered title, subtitle, separator, and grid of equal cards. Choose a composition that fits the content and interaction. A battle is a battlefield; a party screen is an inspection surface; a settings page is a task-oriented control surface.

### Strong hierarchy and restraint

Make the primary action and most important game state obvious. Use spacing, alignment, size, contrast, and grouping before adding more borders, colors, icons, or effects. Repeated visual emphasis stops being emphasis.

### Semantic color

Use type colors when they identify a Pokémon or a move's type, HP colors when they communicate HP state, and other colors only when they convey a defined meaning. Do not assign every menu tile a different accent merely to make a rainbow. Maintain readable contrast on every surface.

### Purposeful shape and depth

Do not give every panel, button, badge, bar, and container the same oversized rounded corners. Vary shape and grouping when it improves hierarchy. Prefer a clear surface change or meaningful border over a shadow or glow on everything. Use elevation sparingly.

### Real game content and pixel-art scale

Prefer actual Pokémon art, type badges, item artwork, battle backgrounds, and game-specific details over generic icons or decorative placeholders. Preserve pixel-art sharpness with nearest-neighbor filtering.

- Derive displayed sprite and platform dimensions from each source texture's native dimensions multiplied by an explicit scale factor. Use a consistent factor for every Pokémon on the same depth plane.
- Preserve source aspect ratios. Never squash battle bases or Pokémon into arbitrary rectangles to force a layout.
- Use integer pixel-art scale factors for sprites, platforms, shadows, and type badges wherever practical. Anchor Pokémon feet to the platform surface rather than placing the sprite and base independently by eye.
- **Type identity is always represented by the matching type badge sprite, not by type-colored text.** Keep badges grouped tightly. Use a 2× scale for general Pokémon type displays, while retaining the established compact battle move-button icon proportions. Unknown type values use the question-mark type badge.
- In the party screen, prefer `Assets/Pokemon/Portraits/<Pokemon>.png` over full battle sprites when a portrait exists; use the normal Pokémon sprite only as a fallback. Never use the private `Portrait Base.pdn` template.
- Do not invent stats, items, rewards, testimonials, or available gameplay to fill empty space.

### Consistent interaction

Controls must look interactive when they are interactive and static when they are not. Provide distinct normal, hover, pressed, focused, and disabled states where relevant. Keyboard/controller focus must remain visible. Destructive actions need confirmation. Errors must explain what happened and what the player can do next.

## 5. Motion and feedback

Motion is optional. A static interface is better than unnecessary animation.

Animate only when motion:
- communicates a state change (HP loss, selection, fainting, level-up);
- gives direct feedback to an input;
- preserves spatial continuity during navigation;
- helps the player understand an event or gives a rare, meaningful moment extra impact.

Avoid animating every panel on entry, making everything bounce or glow on hover, or delaying common actions for spectacle. Frequently repeated actions should feel immediate. Motion should be brief, purposeful, and interruptible; avoid large scale-from-zero entrances and sluggish ease-in movement. Use Godot Tweens or AnimationPlayers, not CSS or JavaScript examples copied from web skills.

## 6. Godot implementation constraints

- Prefer responsive Containers, anchors, size flags, and theme tokens over hardcoded positions for general UI. Fixed coordinates may be appropriate inside a deliberately composed battlefield, but verify how the scene behaves at different aspect ratios and window sizes.
- Build reusable helpers only for patterns that are genuinely repeated. Do not turn every distinct screen into the same reusable card.
- Keep UI presentation code separate from battle rules and save/progression logic as the project grows.
- Do not replace working navigation or input behavior while changing appearance.
- Keep pixel-art filtering intentional; use nearest-neighbor filtering and native-size-derived integer scaling for pixel assets.
- Never load, import, reference, or otherwise use Assets/Pokemon/Portraits/Portrait Base.pdn in the game or its UI. It is the user's private portrait-authoring template, like a seed-packet design sheet, not a runtime asset or a source for generated game textures. Leave the .pdn file untouched.
- Do not add plugins or packages simply to solve a visual problem that Godot can handle natively.

## 7. Required design-review workflow

Treat the first generated implementation as a prototype, not a finished result.

1. **Inspect the product first.** Read this file, inspect the relevant scene and scripts, identify existing assets and patterns, and understand the full interaction path.
2. **Set the direction.** State the screen's purpose, the player task, hierarchy, and visual concept before writing UI code. For a major redesign, explore genuinely different directions rather than three superficial color variations.
3. **Implement without changing mechanics.** Keep presentation changes scoped and preserve existing behavior.
4. **Run the actual Godot project.** Inspect the rendered interface at the intended resolution and at narrower / alternate aspect ratios. A code-only review is not a visual QA pass.
5. **Review real states.** Check normal, hover, pressed, focused, disabled, empty, error, selected, and completed states as applicable. For battle, check low/empty HP, long Pokémon names, move names, zero PP, and all four move slots.
6. **Break the layout.** Try long labels, small windows, missing or optional data, unusually large numbers, empty lists, and edge states. Fix clipping, overlap, jitter, unreadable text, and controls that become unreachable.
7. **Compare screenshots and refine.** Look at the rendered result, not just the code. Batch related improvements, then capture and inspect again. Do not claim the UI is finished if it has not been run and visually reviewed.
8. **Learn from confirmed feedback.** When the user corrects a design choice, record the rule and its reason here so future work does not repeat the mistake. Do not turn an inferred preference into a permanent rule without confirmation.

## 8. Final ship checklist

Before calling a UI task complete, confirm:

- [ ] The screen has a clear purpose and a visual identity related to the game.
- [ ] The composition fits its content; it is not a generic repeated card layout.
- [ ] The primary information and action are immediately clear.
- [ ] Colors, type, shapes, spacing, and depth are deliberate and consistent.
- [ ] Actual game assets are used where they add meaning; pixel art remains sharp.
- [ ] All visible controls work and have appropriate focus / disabled / pressed states.
- [ ] Destructive actions, errors, and empty states are understandable.
- [ ] Text, names, bars, and panels do not clip at tested sizes.
- [ ] Motion has a reason and does not make repeated actions slower.
- [ ] The project was run and the rendered screen was inspected, or the lack of runtime verification is explicitly disclosed.

---

**Standing instruction:** When asked to build or improve UI for this repository, consult this file and the relevant reference skill first. Do not default to the first familiar AI-generated layout.
