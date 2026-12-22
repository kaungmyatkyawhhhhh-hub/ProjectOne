---
tags: [gym-arc, christmas-update, review-loop, level-design]
date: 2026-11-28
---
# GYM ARC - Winter Yard review, rounds 1-7 (loop to 9/10 with ChatGPT + Gemini)

| Round | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| ChatGPT | 4.8 | 6.9 | 7.7 | 8.2 | 8.6 | 8.8 | **8.9** |
| Gemini | 3.5 | 5.5 | 7.0 | 8.0 | 8.6 | 9.0 | **9.3** |

Latest save **v2076** (pre-save steps done, not published). Gemini passes. ChatGPT R7: layout 9.2, signage 9.4, navigation 9.4, **model craftsmanship 8.1**, shop 8.2. "The planned model rebuild is what will make the biggest difference now." ChatGPT R3: "Do not rebuild the layout again"; do NOT add 30 random props, improve the existing scenes. Later winter work: [[2026-11-29 GYM ARC - Christmas Phase 3 winter look in the town gyms (WINTER-1..4)]].

## Next (only blocker to ChatGPT 9)
Low-poly rebuild of the Candy Cane Shop, then the tree and the presents (plan step 6). For each:
- Shop: 2 hats + a candy jar, bulbs -18%, wider stripes, crate slats, counter garland.
- Tree: pointed foliage, lighter dark bands, sagging bulb string.
- Arch: garland with pointed silhouettes.
- Lift: present bow with a knot and tails, plus a pulley wheel and brackets.
- Titan: banner snowflakes with side branches.
- Ridge pines: spread 2-3 studs apart.

## New models (rounds 5-7) (YardKit2, `Art/YardKit/props2.py` via `build_yardkit2.py`, asset 116574457390512)
Templates in `ServerStorage.RemodelMeshes.YardKit2`: Sleigh2, BarbellDisplay, DriftA, DriftB, Bow, GiftsB, GiftsC, TreeSnow (pivot at origin, front = -Z).
Import note: the kit-reference MeshParts arrive as `KitRef_Ref` / `KitRefX_Ref`, not `KitRef`.

## Changes in Studio (rounds 5-7)
- Photo corner: Sleigh2 x1.4 replaces the old sleigh (old one is `RemodelBackup.Sleigh_v1`), turned 15 deg more to show the front curl.
- `Decor.SignatureBarbell`: giant candy-cane barbell display x1.3 beside the lift, front facing the plaza.
- `Yard.Islands`: 6 landscaping clusters (drifts, a pine and gifts, gifts on the plaza side) plus `FrontRightMound`.
- Lamps: a premium `LampBow` x1.7 (the old flat `Lamp_Red` is hidden, original value in the `OrigTransparency` attribute) and a `LampSnow` cap on every roof.
- Tree: 7 flattened `SnowPatches`; Star 255,226,125 (old colour in the `OrigColor` attribute).
- Plaza: `Grounds.PlazaFlakes`, 4 modelled snowflake inlays (152,181,202) on the ring diagonals.
- Arch: `SignFaceBack` on the yard side reads **BACK TO GYM**.
- Backdrop:
  - 3 `ShopScreenPine` hide the stadium behind the shop.
  - 4 `RidgeScreenPine` (~33 tall) hide `Town.Buildings.Distant` behind the lift.
  - 3 `LiftScreenPine` close the left corner.
- 115 `Town.EdgeMarkers` FenceRope/FencePost parts inside the yard set to Transparency 1 (old value in the `HiddenForWinterYard` attribute).
- Lift: the present is x1.1. Shop: `WarmFill` PointLight on PromptSpot.
- Sparkle `Glint` ParticleEmitters (sparkles_main) on FreeGift, TitanPedestal, LandmarkTree, Sleigh and SignatureBarbell. AdventClient now turns the FreeGift emitters off once the gift is claimed.
- Lighting: ShadowSoftness 0.45 (old value in `SS_preR5`), Atmosphere Density 0.37 (old value in `D_preR5`).

## Kept on purpose (reviewers flagged)
- "LEGENDARY ALTER" is the game's own word for skins.
- The lift's dark floor is the standing mat; there are no hazard stripes left.
- The 8 lamps are 4 mirrored pairs.

## Built earlier: round 3 (after the R2 review; saved v2069)
- Paths v2 (`Art/YardKit/build_paths.py`): an even grid with 0.1 gaps and no jitter. Muted gold curb 188,153,77 (0.6 wide). Each branch ends in a 12x10 plaza. New photo-corner branch. Asset **111300721809087**; old meshes are in `RemodelBackup.Paths_v1`.
- **Entrance arch** "WINTER YARD" (`Art/YardKit/build_arch.py`, 3,680 tris): candy columns (one ring per tilted band), wood beam, red board with gold frame, pine garland, baubles and bows. Asset **104179125689501**; model `Xmas.Yard.EntranceArch`. The SurfaceGui text sits on the invisible `SignFace` part.
- Terrain: grass, leafy grass, ground and mud turned to Snow in x -120..288, z -400..-140.
- Pines: 16 `EastRidgePine` on the east crest (hide the city); 10 `ScreenPine` outside the south fence hide `ProGym.Shell.BackWall` (dark wall, 18 tall, z -90); 2 `ShopPine` behind the shop.
- Photo corner recomposed around S=(85.6,-116.8): sleigh x1.1 angled 30° to the approach, snowman spotter x1.2 facing players, gift stacks beside it, benches angled in. Backup: `RemodelBackup.PhotoCorner_preR3`.
- Lift: LR_Hazard 208,166,39, LR_Gold 198,151,54, canes 2.5 studs outward. Fence bulbs: green turned warm white 255,236,200, yellow turned 239,186,70. Star 245,193,60. OutdoorAmbient 128,136,155 (old value kept in the Lighting attribute `OA_preR2`).
- Lamps pushed 2.5-3 studs outward; signpost moved off the main path; snowbanks x1.35 wide and x0.65 high, plus 12 more; crates x1.25; 2 counter props (`ShopCounterProp`).

## Round 4 feedback list (from R3; not ticked in the note)
R4 then scored 8.2 / 8.0; partly built in rounds 5-7 (above); the rest is not recorded.
- Signpost labels (SHOP / GIFT LIFT / FROST TITAN / PHOTO SPOT), cream Montserrat. Gemini still sees the signpost too close to the path: move it 8-10 studs out.
- Arch: garland made of faceted pine clumps in 3 greens (22,71,46 / 36,106,62 / 57,131,79), gold stems on the baubles, volumetric bows. Shoot the sign from 15-25 studs outside.
- Lift: hazard trim to candy red/white or gold; remove the 2 stray red ticks beside "MEGA GIFT LIFT"; fewer canopy bulbs; pulley wheel; 5x4 standing mat; barbell rack 4 studs from a column; cane bases.
- Shop: wider column stripes (+30%), smaller bulbs (-20-25%), snow strip on the awning, counter garland, 2 wreaths + 3 swags on the gym wall, warm fill light (0.4 / 6), vary the 3 hats, crates with slats.
- Photo corner: oval snow base 18x14 (210,226,238), sleigh with real curved runners and a gift load, bench snow as patches, a string of bulbs between the back pines, stagger the pine hedge.
- Titan: circular blue-grey base 20-24 wide; plaque -15-20% and squared to the approach, text "FROST TITAN / LEGENDARY ALTER / 750 CANDY CANES"; real snowflake emblem; crystals in 2 side + 2 rear clusters; ice dumbbells on a navy rack; pines clear of the crown.
- Tree: 8-12 snow patches, baubles +10-15%, 3 gift clusters, free gift 1.4x on a gold-trimmed plinth (no text).
- Ground: 4 landscaping islands (pine + gifts + snowbank) in the empty snow; path foundation edge 176,192,207; vary the row-like hill pines; rocks at the hill bases; brighter snowbank crests.
- Lighting: ClockTime ~13, light haze, less blue in OutdoorAmbient. Test the gym too.
- Signs: "LIFT FOR REWARDS"; shop sub "EXCHANGE CANDY CANES"; 8-10% padding on the lift title.
