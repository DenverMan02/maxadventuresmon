# Trainer cosmetic assets

The trainer uses a paper-doll stack. A complete appearance is a collection of
TrainerCosmeticLayer resources assembled by a TrainerAppearance resource.

## Layer slots

Use one layer per slot:

- base: skin, head, face, hands, and permanent body details
- top: shirt, jacket, uniform, coat
- bottom: trousers, shorts, skirt
- shoes: boots, sneakers, sandals
- hair: hair visible around or under headwear
- hat: caps, beanies, helmets, hoods
- backpack: backpacks and back-mounted gear
- accessory: glasses, scarves, badges, other wearable details
- held_item: items carried in the hand

## Canvas and alignment

Every texture is a transparent 16x24 image. Do not crop each layer to its
visible pixels. Keep the full shared canvas so every cosmetic aligns to the
same feet/ground anchor. Use nearest-neighbor filtering and no automatic
outline generation. Artwork owns its own edge pixels and shading.

The layer offset is a small pixel adjustment for special cases; keep it at
zero by default. draw_order controls overlap (backpack behind body, base,
clothing, hair, hat, then front accessories or held items).

## Frame keys

Use dictionary keys in the format direction_animation:

- front_idle, front_step_left, front_step_right
- back_idle, back_step_left, back_step_right
- side_idle, side_step_left, side_step_right

The left-facing view reuses side frames with horizontal mirroring. Static
cosmetics only need front_idle, back_idle, and side_idle; missing walk frames
fall back to that direction's idle frame. The base body and moving clothing
should provide all three animation frames per direction.

## Adding a cosmetic

1. Draw transparent 16x24 frames using the shared anchor.
2. Create a TrainerCosmeticLayer resource and set its slot, ID, display name,
   draw order, and frame texture dictionary.
3. Add or replace that layer on a TrainerAppearance resource.
4. Assign the appearance to the player with set_trainer_appearance().

Do not edit the movement controller to add another hat or outfit. Cosmetic
selection belongs in data resources; the controller only selects the current
direction/animation frame and composites the visible layers.


## Built-in concept-based starter sprites

The starter appearance is assembled by
`Scripts/World/TrainerCosmeticCatalog.gd` and assigned automatically when the
overworld player is created. Its independent pieces are the base body, dark
brown hair, red cap, blue adventure jacket, navy trousers, brown boots, and
small backpack.

The catalog also includes an alternative blue beanie and red hoodie. These
replace only their matching slots. Each direction uses a transparent 16x24
canvas. Jacket, trousers, and boots have left/right step variants; static
cosmetics follow the same direction and bob with the player. All textures are
created during initialization through the content-keyed cache.

Use `create_appearance([...], texture_factory)` for a custom loadout or
`create_layer(cosmetic_id, texture_factory)` to replace a single piece. Add
new entries to the catalog's `COSMETICS` dictionary with front/back/side row
maps to expand the cosmetic library without editing the player controller.
