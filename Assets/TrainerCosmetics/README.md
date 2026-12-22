# Trainer cosmetic assets

The player uses a transparent paper-doll stack. The first imported layer is the
PixelLab-generated animated base character; clothing, hair, hats, and gear will
be added as separate transparent layers later.

## Current PixelLab base

The source export is stored in `Assets/Character/Idle/` and described by
`Assets/Character/metadata.json`.

- Four independent directions: north, south, east, west.
- Six walking frames per direction.
- One static rotation image per direction for idle.
- Walking PNGs are 96x96. Idle rotation PNGs are 92x92.
- The loader pads the 92x92 idle images by two transparent pixels on each side
  to align them to the 96x96 walking canvas. It does not rescale or blur them.

The renderer reads the metadata manifest and loads imported PNGs. It uses
nearest-neighbour filtering and the actual visible-pixel bounds of the south
idle frame to place the feet on the player's ground anchor. Collision remains
a compact ground-level shape and does not grow to match the art canvas.

## Adding clothing and hair later

Each future cosmetic should be a separate transparent 96x96 layer aligned to
the same canvas and foot anchor. Use one layer per slot:

- `backpack`: back-mounted packs and gear
- `bottom`: trousers, shorts, skirts
- `top`: shirts, jackets, uniforms, coats, hoodies
- `shoes`: boots, sneakers, sandals
- `hair`: hair visible around or under headwear
- `hat`: caps, beanies, helmets
- `accessory`: glasses, scarves, badges, other details
- `held_item`: items carried in the hand

Each layer should provide four directional idle textures and can optionally
provide matching `walk_0` through `walk_5` frames. Missing walk frames fall
back to the matching idle direction. The renderer only selects and stacks
textures; it does not draw or generate pixels.

Use `TrainerAppearance.set_layer()` to replace a slot. The initial player uses
only the imported animated PixelLab base, without placeholder clothing or
hand-authored pixel geometry.
