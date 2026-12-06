---
tags: [gymarc, art, materials, study]
created: 2026-12-07
---
# GYM ARC - real materials study (every gym)

Owner, 7 Dec: "we can put our custom textures on things like these rn that isnt suppose to be metal. for metal, it should be reflective, glossy and for things like this ... study about them in real life and try to match the materials in game exactly and what makes them special about it."
Example: the dark door frame in the Starter Gym front wall (`Gym.StarterGym.Shell.DoorFrame`, Metal, 36,36,41) read as a flat black slab beside the brick.

Method: skill `roblox-custom-textures` (study -> own procedural maps -> MaterialVariants that keep each part's colour -> phone check). Metal follows the owner's 5-6 Dec rule in [[Decisions]] ("glossy makes the game feel more premium"; newest form: PBR gloss via MaterialVariants, never more Reflectance).

## 1. What is in the gyms now (Studio inventory, 7 Dec, Edit)
Visible parts grouped by material, biggest surface first (Xmas decor, plates and NPCs skipped).

| Gym | Biggest surfaces (material: what they are) |
|---|---|
| Starter | Concrete: ceiling, slabs, sills; Rubber: floor (ground worker); Brick: walls; SmoothPlastic+R: beams, pipes, mirrors (glossed 5 Dec); **Metal (134, flat): window frames, cornice, deck, DoorFrame**; DiamondPlate: ducts, vents, cages; Wood: counters, board frames |
| Entrance | Brick walls; Concrete ceiling; **Metal (12, flat): door leaf frame, jamb, head, divider** |
| Machines (all gyms) | SmoothPlastic+R frames (glossed); Leather: pads, piping, rollers; Wood: pad boards; Plastic: UHMW, step boxes; chrome bars/handles (GA_Knurl, GymArc_Chrome) |
| Pro | Concrete: ceiling, slabs, back wall, panels; Rubber: free-weight / machine / stretch mats; DiamondPlate: platforms; **Metal (24 + 106 with old shine): doors, window rails, frames, stack blocks** |
| Powerlifting + Strongman yard | SmoothPlastic+R: roof, containers (glossed); Concrete: slabs, walks; Asphalt: Floor (indoor!); Brick walls; Rubber: lane / rack mats; **Metal (43): skylight frames, gate, door frame, fence mesh**; Fabric: banners, canopy |
| Court | Concrete play surface; chain link, glass (glossed) |
| Beach | Asphalt: workout mats; Fabric: sails, canvas, rope; Wood/WoodPlanks: slats, posts, deck, plyo boxes; **Metal (110): stack blocks** |
| GoldenEra | Brick walls; Wood: ceiling, wainscot; WoodPlanks: floor, treads; Plaster: walls; Concrete slabs; Fabric: carpet, rugs; Slate/Limestone trim |
| GemMine | Stylised crystal cave (own GemMine_Facet* variants); Wood beams/posts/deck; **Metal (56): mine cart** |
| VIP | Glass/roof (glossed); Marble back wall; **Metal (17): door jamb, sill, head, floor inlay (silver)** |
| Members | Glass/roof (glossed); **Metal (17): floor inlay, door frame, posts (gold)** |
| PumpShop | SmoothPlastic walls; Concrete paving, frames, pilasters; Brick; Slate floor; Fabric awnings; Marble tops; **Metal (12): kickplate, door posts** |
| Gym front / roofs | Concrete parapet, coping; canopy (glossed); **Metal (80): solar frames, skylight bars** |

The flat `Metal` parts (about 640 across the gyms) are the owner's "flat black slab": the 5 Dec gloss pass skipped them, and built-in Metal at roughness ~0.6 shows no highlight in the dark gyms.

## 2. The real materials and what makes each one special

| Real material | Where in the gyms | What makes it read as real | Pattern scale | Finish (roughness) |
|---|---|---|---|---|
| **Painted hollow-metal door / window frame** (steel, factory primer + semi-gloss enamel or powder coat) | DoorFrame, jambs, heads, window frames, cornice, deck edges, gates, stack blocks, cart | Smooth with a faint orange-peel ripple; a sharp bright line along every edge and corner as it catches the ceiling lights; reflections are soft, colourless and stretched; wear = small scuffs and dull rub marks at hand and kick height, never rust in a kept gym | orange peel ~1-3 mm; scuffs 2-20 mm | semi-gloss: 35-70 gloss units at 60°. PBR roughness ~0.25-0.35, metalness 0 (the paint is what you see, not the steel) |
| **Brushed / satin bare metal** (stainless, anodised aluminium, brass) | VIP silver jambs, sills, inlays; Members gold inlay, posts; solar frames, skylight bars, door kickplate | Fine parallel grain lines along the length; the highlight stretches across the grain into a long streak; reflections tinted by the metal's own colour | grain lines 0.05-0.2 mm, streaks along the part | roughness ~0.2-0.35, metalness 1 |
| **Chrome** (bars, handles, sleeves) | already done (GA_Chrome / GymArc_Chrome / GA_Knurl) | mirror reflections | - | roughness ~0.05, metalness 1. Keep. |
| **Cast / board-formed concrete** (walls, ceilings, slabs, sills, coping, parapet, pilasters) | ceilings in Starter / Pro / GoldenEra, slabs, sills, PumpShop frames | Not flat grey: soft cloudy blotches from the pour (lighter/darker patches 0.3-1 m), small bug holes (air pores 1-5 mm, dark, sharp), faint form joints. Ceilings in warehouse gyms are often painted black/charcoal, which hides texture but keeps pores. Matte. | blotches 1-4 studs; pores 1-3 px at 85 px/stud | matte: roughness 0.85-0.95; pores rougher |
| **Upholstery vinyl** (gym pads: 0.8-1 mm expanded PVC "commercial vinyl" over foam) | every bench / machine pad, back pad, roller, piping | A fine pebbled leather-like grain (tiny cells 0.5-1.5 mm), a soft satin sheen that rolls over the curved pad, slight darker wear where the body sits; welted edges | grain cells ~1 mm (needs ~150 px/stud on a 3-stud pad) | satin: roughness 0.45-0.55 (sheen, not mirror) |
| **Rubber gym mat** (vulcanised SBR crumb, 15-20 mm stall mats / tiles) | Pro, Powerlifting, Beach, GoldenEra, GemMine mats; Powerlifting indoor floor | dense small granules, matte, faint scuffs; the floor reads through tile seams (ground worker's lesson) | granules 1-3 mm | matte 0.85-0.95. Reuse **GA_RubberCrumb** (8 studs a tile) |
| **Painted plaster / drywall** (eggshell latex) | GoldenEra plaster walls | almost flat: a very faint roller stipple (orange-peel nap) and soft roller laps; eggshell sheen that shows only at grazing light | stipple ~1-2 mm, laps 0.3-0.5 m | eggshell: 10-25 gloss units, roughness ~0.6-0.7 |
| **Canvas / sailcloth / awning fabric** (cotton duck, acrylic awning) | Beach sails, canvas, PumpShop awnings, banners, canopy | tight plain weave you can just see up close, soft creases; matte | weave ~0.5-1 mm, creases 10-30 cm | roughness ~0.9 |
| **Brick** | walls everywhere | already crisp built-in Brick, world-mapped and lined up across parts | - | **Leave** (task rule: never add Textures over it) |
| **Glass** (shopfront, partition) | glossed 5 Dec (SmoothPlastic + reflectance) | - | - | keep |
| **Wood: lacquered oak / hardwood floor** | platforms (GA_PlatformOak), GoldenEra Floor, treads, landing | boards along the length, staggered end joints, lacquer sheen | boards ~0.1-0.15 m | reuse **GA_PlatformOak** |
| **Wood: furniture / pad boards / beams / tree trunks** | counters, pad boards, beams, trunks | built-in Wood already shows crisp grain at the right scale | - | keep built-in (one clear look; no gain from a variant) |
| **Diamond (tread) plate** | ducts, vents, cages, platforms | built-in DiamondPlate is a real raised-lug pattern, metallic | - | keep built-in |
| **Marble, slate, limestone** | VIP back wall, PumpShop floor/tops, GoldenEra trim | built-in stone already reads right | - | keep |
| **Asphalt (outdoor)** | Beach workout mats (on the sand) | real outdoor gyms (Muscle Beach) lay rubber mats on the sand, not asphalt | - | switch to Rubber + GA_RubberCrumb |

Sources: standard trade figures from my own knowledge (not fetched online this session): paint sheen ranges at 60° (ASTM D523 scale as paint makers use it: semi-gloss ~35-70 GU, eggshell ~10-25 GU); hollow-metal frames are factory primed then painted (SDI practice); commercial upholstery vinyl 0.8-1.0 mm with an embossed grain; bug holes in formed concrete (ACI 347.3R surface classes); recycled SBR stall mats 15-20 mm. Real-life look from commercial gyms: frames catch an edge highlight; pads have a satin roll; concrete ceilings show pour blotches.

## 3. Target per group (one clear idea each)
| Variant | Base material | Studs a tile | px a stud | Look | Applied to |
|---|---|---|---|---|---|
| **GA_PaintedSteel** (new) | Metal | 4 | 256 | semi-gloss enamel: faint orange peel, rare tiny scuffs, roughness 0.22-0.32, metalness 0 | every flat dark/mid `Metal` part in the gyms (frames, jambs, heads, rails, cornice, deck, gate, stack blocks, cart) |
| **GA_BrushedMetal** (new) | Metal | 2 | 512 | brushed grain along U, roughness 0.18-0.34 streaks, metalness 1 | bright `Metal` parts (silver / gold inlays, sills, posts, solar frames, skylight bars, kickplates) |
| **GA_CastConcrete** (new) | Concrete | 16 | 64 | cloudy pour blotches, sharp bug holes, matte | Concrete walls, ceilings, slabs, sills, coping, parapet, pilasters (not paving: GA_Sidewalk / pavers stay) |
| **GA_Vinyl** (new) | Leather | 2 | 512 | pebbled vinyl grain, satin 0.45-0.55 | every pad / piping / roller (Leather) |
| **GA_EggshellPlaster** (new) | Plaster | 16 | 64 | faint roller stipple + laps, eggshell | GoldenEra plaster walls |
| **GA_Canvas** (new) | Fabric | 4 | 256 | plain weave + soft creases, matte | sails, canvas, awnings, banners, canopy (not ropes, carpets, towels) |
| GA_RubberCrumb (reuse) | Rubber | 8 | 128 | crumb rubber | mats in Pro / Powerlifting / Beach / GoldenEra / GemMine (not Starter: ground worker) |
| GA_PlatformOak (reuse) | WoodPlanks | 6 | 170 | lacquered oak | GoldenEra floor / treads / landing |

Not touched: brick, Starter floor / mats / front pavement (ground worker), plates, bars, chrome, cars, Xmas decor, neon, glass, GemMine crystal cave variants.
