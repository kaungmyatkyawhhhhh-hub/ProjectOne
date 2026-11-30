# Gem Mine machine room: ChatGPT's build spec for its paintover (30 Nov 2026)

Picture: `chatgpt_paintover_A.png` (paintover of `Review/2026-11-30 gem mine room/before_A_west_to_east.jpg`, same camera). Prop sheet: `chatgpt_prop_sheet.png`. This note is ChatGPT's own build list, shortened; sizes are its estimates from the picture (a character is 5 studs, the ceiling 18).

**Art direction:** "Enchanted Crystal Mine". Chunky faceted geometry, deep violet rock, warm timber, amber lanterns, cyan and magenta crystals. "A valuable underground discovery rather than a grey basement containing gym equipment."

## Colours
| Use | Hex |
|---|---|
| Wall light / mid / dark facet | `#51466F` / `#382E53` / `#211A38` |
| Floor light patches / floor | `#59496F` / `#3A304E` |
| Ceiling / ceiling highlights | `#29213F` / `#45345F` |
| Deep crevice (behind seams) | `#171326` |
| Timber / light / shadow | `#96512C` / `#B86A37` / `#542B23` |
| Iron / bolt | `#343044` / `#777181` |
| Magenta crystal light / main / dark | `#F49DFF` / `#D83BFF` / `#8225BA` |
| Cyan crystal light / main / dark | `#B0F9FF` / `#27DFFF` / `#168BBE` |
| Lantern glow / body | `#FFD475` / `#30232B` |
| Gold ore | `#FFCC42` / `#FFE783` |
| Geode inner recess | `#163A54` / `#1F2547` |
| Pool basin / water / glints | `#10344D` / `#159ABD` / `#75F4FF` |

Rock: SmoothPlastic, no textures, flat hard facets, 3 to 9 studs wide. Floor stays flat (0.05 studs at most).

## Props (W x H x D in studs, copies)
- **Timber shoring frame:** uprights 0.9 x 15.5, top beam, two diagonal braces, iron plates with bolts, a hanging lantern (0.9 x 1.5) on a chain. 6 sets, 3 per side, staggered round the machines. Lantern bottoms 12 to 13 studs up.
- **Giant geode** (the room's permanent landmark, far wall behind the tree): rock shell 16 x 15 x 3.5, dark inner recess 12 x 12, one giant cyan crystal 3.2 x 8, 6 large magenta crystals round the rim, 4 medium cyan, 4 small clusters, 5 base rocks. Six-sided crystals with three facet tones; only some facets Neon.
- **Gem seams:** 3 large magenta (7 x 1.2) and 2 large cyan (8 x 0.9) on the ceiling, 3 small magenta, 3 branching cyan seams on the far wall. Each has a dark recess 20% wider than the glow, 5 to 9 angular segments, flush with the rock, no light of its own.
- **Wall ledges:** 3 large (6 x 1.8 x 1.6), 4 medium, at about 3.5, 7 and 10.5 studs up; cyan and magenta clusters on them (3 sizes). One large cluster under the stairs. Never the same ledge + crystal pair at the same height behind every machine.
- **Stalagmites** (4 tall, 6 medium, 8 small) at the wall bases; **stalactites** (6 plain, 5 magenta-tipped, 2 cyan-tipped), the last quarter of a lit one is crystal.
- **Mining props:** 3 plain crates (X bracing), 2 gold ore crates, 2 crystal ore crates, 3 barrels (8 sides, 2 iron bands), 2 loose ore piles.
- **Floor:** 4 long plank strips, 3 short plank patches, 5 large + 6 medium rubble clusters ("every group must look like it fell from a nearby rock"), nothing loose in the main aisle.
- **Small glowing pool** by the wall behind the benches: flat water in a ring of rocks, no terrain water, no transparency, no digging.

## Light
Three zones even when standing still: **near = amethyst** (dark violet, calm), **middle = forge** (warm amber), **far = geode** (electric cyan, magenta accents).

| Light | Hex | Range | Brightness |
|---|---|---|---|
| Geode core | `#27DFFF` | 22 | 2.0 |
| Forge | `#FF9B43` | 16 | 1.4 |
| Middle lanterns (2) | `#FFBC58` | 15 | 1.2 |
| Geode magenta rim | `#D83BFF` | 15 | 0.9 |
| Near lanterns (2) | `#FFBC58` | 13 | 0.85 |
| Far lanterns (2) | `#FFD08A` | 12 | 0.65 |
| Fills (near violet `#AD70F5`, neutral `#D5DFFF`, crystal shelf `#37DFFF`) | | 11 to 20 | 0.55 |
| Pool | `#27DFFF` | 7 | 0.35 |

15 added lights at most, no shadows. "Avoid purple lighting on every surface": machines, skin and clothes must stay readable.

## Motion and particles
- Lantern light ±5% over 3 to 5 s, staggered. Geode core ±8% on a 6 s sine. Seam glow on an 8 s cycle. Forge light flicker.
- Particles: geode sparkle `#B0F9FF` 2/s, magenta glints 0.8/s, cyan shelf glints 0.5/s on two ledges, gold sparkle 0.5/s on one crate, pool glints 0.5/s. Size 0.08 to 0.22, slow, fade in and out.
- "No floating dust across the whole room, no smoke clouds, no sunburst rays, no god rays."

## The three changes that matter most
1. The giant geode landmark (a destination and an identity; it must hold after the tree is gone).
2. Timber bays + three contrasting light zones (violet, amber, cyan).
3. Faceted wall ledges and floor colour variation: broad rock shapes matter more than many small props.

## The three mistakes that would ruin it
1. Making everything glow (keep 85% non-emissive).
2. Decorating every empty space (central aisle 6+ studs, 3 studs clear in front of machines).
3. Repeating identical props (three crystal sizes, three ledge heights, never the same bay twice).

## Phone budget it set
Under 12,000 added triangles, under 180 added parts, 15 lights, 25 particles on screen, 0 to 2 textures, no decorative collision.
