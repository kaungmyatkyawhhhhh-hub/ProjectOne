---
date: 2026-11-29
tags: [gymarc, plates, alters, vfx, progress]
status: saved to Roblox (v2161, v2163), not published
---
# GYM ARC - Plates v5 + alter ladder pass (29 Nov)

Owner asks: "plates too, theyre ugly rn", "the ones harder to get / the higher the worth, the better the thing will be, and same for looks too", "i dont see u doing changes to the alter skins too". See [[rarer-looks-better]].

## Plates v5 (all plates in the game)
- Generator: `Assets/plates/metal_v5/make_plates_v5.py` (maps per look; `python make_plates_v5.py diamond` regenerates one look). Ids: `metal_v5/ids.json`.
- Meshes: `PlateDisc` (inner) and `PlateDiscOuter` (20 sides, 320 tris, steel rim + hub) in `ReplicatedStorage.GymAssets`; 14 SurfaceAppearances in `GymAssets.PlateLooks`.
- Ladder: standard painted (5 lb chrome) < Bronze brushed < Silver polished < Gold guilloche + glints < Platinum + cyan inlay + glints < Ruby crystal + motes + light < Diamond ice crystal + motes + light (`PlateLook.Fx`).
- Diamond re-coloured 29 Nov: it read as milky white in game. Now deep blue facets (#4FBDF2) on a dark knurled rim (#2E3A52); new colour id 108422848183455.
- **Static prop plates:** all 397 `PlateNN` models (workspace, GymAssets.Plates, ServerStorage.PlateTemplates). Each got a `Disc` (the v5 outer mesh with the std look), its Body hidden, the old Remodel meshes removed, and face prints swapped to the v5 prints (`faces/face5_Plate<lb>.png`: 5=80641146170481, 10=138990310366118, 25=89911321717187, 35=125271405868807, 45=114325357692095, 55=116624166416479, 100=109152790723406). The models are tagged `V5`. Backup: `ServerStorage.StaticPlates_v4_Backup` (+ `Plates_v4_Backup`).
- Checked in Play: bars near/far LOD, tier 13 (bronze) and tier 90 (diamond, 6 PlateFx emitters + lights), plate trees. No console errors.

## Alter ladder pass
- Alters 26-30 (Titan, Galaxy, Royal, Eclipse, Celestial) have no skin or VFX yet, but they are locked (`Alters.LastAvailable = 25`). They are future content, not a bug. **They must get the best looks in the game before they unlock.**
- **Obsidian (#10, tier 2) looked like Lava (#23, tier 5)**: both had glowing orange cracks and embers. Obsidian is now dark violet volcanic glass (cracks recoloured to seams; `alters/stone/alter_obsidian_glass_color_1024.png`; L 76398188076233, T 131295973090109 in `Config.ArtIds`). Its VFX are now a violet breathe light + glass chips on reps; the embers and lava cracks are gone.
- **Chest power cores** (Ruby, Storm, Lava, Toxic, Inferno, Zombie, Patina) were hard Neon dots that looked like stickers on the tank top. In `AlterLookClient` they are now an invisible anchor plus a soft `CoreGlow` billboard: a filled 4-point sparkle in the alter colour with a white centre, about 0.38x the chest width, pulsing with the heartbeat. No rotated layer: that one read as a sunburst.
- **Sunburst removed:** the `sunray_halo` flex (Gold, Black Marble, Olympian) was a spiky ray fan, which breaks the owner's no-sunburst rule. It is now a soft golden halo arc with no rays (`vfx/alters/vfx_alter_soft_halo_512_*.png`, add 87451451702913 / alpha 78243057793512; `ArtIds.AlterVfx.sunray_halo`). Prism beam (one rainbow shaft) and transform burst (shockwave ring) were checked and kept.
- Test path (Play): `PlayerAction:FireServer("EquipAlter", n)` from the Client; `PlayerData` can't be reached from MCP (separate module cache). **Put the test account back on alter 25 afterwards.**
- Not done yet: a full 1-25 side-by-side review (only 1, 10, 23, 25 were checked).

## Loading screen (owner: "especially loading screen")
- **Bug:** `ReplicatedFirst.LoadingScreen` preloaded its picture with `PreloadAsync({ "rbxassetid://…" })`. A bare string returns Failure at once without fetching, so players saw a black screen with a red glow blob and no logo until the images happened to arrive. It now preloads ImageLabel instances (art, logo, glow), and the slides do the same. Verified in Play: logo and art show from the start.
- First picture is now the snowy Christmas yard: a real in-game shot with the HUD hidden (`xmas_art/loading_xmas_yard_v1.png`, 102073350641629), then the town and the Hall of Fame (`Config.UI.LoadingArt`, `LOOK.Art`).
- Until the picture arrives, the screen is a winter-night gradient (#0B1022 → #151B36 → #2A1020), not flat black. The logo's red glow fades in only once the logo has loaded; before that it was a lone red blob.
- The Christmas yard upload was still processing at 04:55, so the town / Hall of Fame slides show until it's ready. **Check that it shows** before the ads.
- Saved v2165 and v2166. Lesson added to the roblox-ui-pro skill.

## Held items: layered VFX ladder (all 16 models in `ServerStorage.HeldItems.Models`)
Before this they had no particles at all (only 3 lights). Backup: `ServerStorage.HeldItemsModels_BeforeVFX29Nov`. Tiers come from Config.Boosts (worth):

| Tier | Items | Layers |
|---|---|---|
| 1 basic | Coconut Water, Pre-Workout, Creatine, Protein Powder, Supplements, Shake | `Glint`: the filled 4-point sparkle pops on the surface, 0.5/s |
| 2 special | BCAA, Mass Gainer, Whey, Elite Pre-Workout, 2x Boost, Gains, Stamina | + `Motes` in the item colour, + a soft PointLight (light pool on the floor); Elite Pre-Workout adds violet sparks |
| 3 Robux serums | Monster Mix (green wisps), Beast Formula (embers), Titan Serum (gold dust) | + themed layer + a breathing `Aura` glow, faster glints, brighter light |

Checked in Play at close range (screenshot: Titan gold sparkles, Beast embers, Monster wisps, Elite violet glow). No texture maps yet (models are flat-colour low-poly); that is the next item step.

## Still to do (plan)
Alter 1-25 full review; loading screen + HUD redo (roblox-ui-pro); textures + layered VFX for all 14 held items; ChatGPT + Gemini review to 10/10; competitor/top-game study (play-roblox).
