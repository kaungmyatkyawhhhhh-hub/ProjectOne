# 2026-11-29 GYM ARC: held-item PBR test, Benny aesthetic body, toon DrinkFX

Saved as place v2188 (not published).

## Held items: PBR textures tested, then reverted
- All 14 held items now have **box-projected UVs** (`Art/HeldItems/build_helditems_uv.py`, 1 UV = 1 stud). The per-item glbs went up through Open Cloud and were swapped in with `ApplyMesh` (100 parts, Size kept). The geometry is unchanged.
- Tileable metal, gold and plastic maps (`Art/HeldItems/make_held_maps.py`) were added as SurfaceAppearances, tinted with `SurfaceAppearance.Color`.
- **In Play they lost to the originals.** Shiny faceted surfaces each reflect one patch of the warm town, so the items look like a blotchy brown checker. This happened with and without normal maps. The matte flat-colour SmoothPlastic looked cleaner.
- All 66 SurfaceAppearances were removed. The backup is `ServerStorage.HeldItemsModels_BeforeUV29Nov`.
- The lesson is in the roblox-3d-model-from-sheet skill (vault copy).

## Benny (owner: "old muscle meshes, use the new one and the aesthetic build, fix his clothes glitching")
- **Cause:** Benny is one of the story giants. `GymGoerService.makeGiant` encoded his muscles at about 1.3 to 2.9, which picks the old puffy `gmon` mass-monster stage meshes. His classic camo Shirt and Pants images also stretched and tore over the giant meshes.
- **Fix:** a new `AESTHETIC_GIANTS = { Benny = { top = "TankGreen", shorts = "Black" } }` table.
  - Muscles: Benny is drawn at the full aesthetic look (0.997), which uses the `g100` meshes with a V-taper.
  - Clothes: his Shirt, Pants and BodyColors are removed. He now wears the game's green tank top and black gym shorts, the same fix the yard regulars got.
  - Checked in Play on the StoryBullies copy that the intro uses.
- **Still on gmon:** the other giants and bullies (Coral, Hank, Vince, Dante and the rest) use the same puffy meshes. To fix them, add their names to `AESTHETIC_GIANTS`.

## DrinkFX: toon flipbook burst when an item is used
- **Blender flipbooks:** `Art/VFX/toon_flipbooks.py` and `make_sheets.py` render two cel-shaded white 4x4 sheets, in `Assets/vfx/toon/`:
  - a puff cloud that swells and then breaks up (rbxassetid 132700133873791);
  - a flat ring that widens (71788574644249).

  The bands come from a normal-dot-light calculation, so the sheets need no lights. (The first render was black because the mix node was not linked to the Material Output.)
- **Module:** `ReplicatedStorage.Shared.VFX.DrinkFX` (vault copy `Scripts/DrinkFX.luau`). `BoostsClient` calls it on `ItemUsed`. The effect is tinted with the item's colour and follows the rarity ladder:

  | Tier | Items | Effect |
  |---|---|---|
  | 1 | everyday items | puff + ring |
  | 2 | `special` items | adds sparkles and a second ring |
  | 3 | Titan, Monster, Beast | bigger puffs, rising motes, a light pulse |

  There is no spiky flash. With reduced motion only the puff plays.
- **Checked in Play:** the puff and sparkles render. Screenshots need `TimeScale` 0.04, because the puff only lasts 0.6 s.

## References from the owner
- Silver's Gym is the benchmark for animations.
- Gym League is outdated; use current gym games as references too.
