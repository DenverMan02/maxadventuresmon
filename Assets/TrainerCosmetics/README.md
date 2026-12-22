# Trainer cosmetic assets

The trainer is a modular paper-doll stack. A complete appearance is assembled
from independent `TrainerCosmeticLayer` resources in a
`TrainerAppearance` resource.

## Layer slots

Use one layer per slot:

- `base`: face, skin, neck, and hands
- `backpack`: back-mounted packs and gear
- `bottom`: trousers, shorts, skirts
- `top`: shirts, jackets, uniforms, coats, hoodies
- `shoes`: boots, sneakers, sandals
- `hair`: hair visible around or under headwear
- `hat`: caps, beanies, helmets, hoods
- `accessory`: glasses, scarves, badges, other wearable details
- `held_item`: items carried in the hand

## Canvas and alignment

Every cosmetic frame uses one transparent **48x64 pixel** canvas. Keep every
layer on this shared canvas; do not crop layers to their visible pixels. The
canvas is centered horizontally and its bottom edge is aligned to the player's
ground anchor. The visible trainer occupies a narrower portion of the canvas,
so the extra horizontal room is for hair, backpacks, sleeves, and future gear,
not a wider collision body.

Textures use nearest-neighbour filtering. Artwork owns its own edge pixels and
shading: do not add a generated thick outline. The player collision shape stays
at ground level and does not expand to match the visual canvas.

## Frame keys

Frame keys use the format `direction_animation`:

- `front_idle`, `front_step_left`, `front_step_right`
- `back_idle`, `back_step_left`, `back_step_right`
- `side_idle`, `side_step_left`, `side_step_right`

The left-facing view mirrors the side frame. Static cosmetics need only one idle
frame per direction. Moving layers author separate step poses; do not simulate
walking by shifting a row or the entire texture. The current catalog paints all
frames during appearance creation and stores the resulting textures on each
layer. Nothing creates a new texture inside the movement or render loop.

## Adding a cosmetic

Add a definition to `Scripts/World/TrainerCosmeticCatalog.gd`, implement its
pixel-coordinate painter, and assign a slot and draw order. Use the shared
48x64 canvas and ground anchor. Replace a single slot with
`TrainerAppearance.set_layer()`; the player controller does not need to know
which hat, hair style, or outfit is equipped.

The built-in default loadout contains a brown-haired trainer wearing a red
adventure cap, blue expedition jacket, navy utility trousers, brown trail boots,
and a small field backpack. A blue knit beanie and red expedition hoodie are
included as independent alternatives.
