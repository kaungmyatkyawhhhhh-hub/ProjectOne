---
tags: [gymarc, research, skins]
---
# Muscle skin textures study (7 Dec 2026)

Owner, on a close-up of the Frost Titan's legs: "the muscle skin texture. those type of muscle skin textures are always ugly, there is alot in the game like those rn and i dont like them". Example of ugly: `Art/FrostTitanVFX/owner/owner_ugly_feet_ground_2026-12-07.png`.

## What we have (inventory)
39 textured body looks, all SurfaceAppearances in `ReplicatedStorage.SkinStages`, cloned onto the body by `Shared.MuscleRig` (`setSkin`, torso pieces wear `<name>_T`):
- 5 natural stages (Stage1-5, tinted by the player's skin colour; Config.SkinStages).
- 25 Body Alters (Human, Stone, Metal, Gem, Elements; Config.Alters + Config.ArtIds.Skins).
- 6 Robux skins (Inferno, Frostbite, Zombie, Black Marble, Patina, Rose Gold) and 3 earned skins (Olympian, Gingerbread, Frost Titan).

Every one is a 1024 map set (colour + normal + roughness, metalness on metals) with drawn detail: ChatGPT/Gemini art made seamless, or our 3 Nov "soft separation lines".

## Why they look cheap (the tells)
- **Painted detail at the wrong scale.** The body's UVs spread one tile over 5-14 studs, so the pattern is the same size on a forearm, a thigh and a chest, and it ignores the muscles under it. Crack webs, veins, striations and facets run straight across muscle bellies. Real detail follows the form; ours is wallpaper.
- **High-frequency noise.** Crack networks, flecks and grain at a few px per stud read as dirt, fur or "AI texture" at the phone camera (same lesson as the starter floor's white dust).
- **The normal map fights the mesh.** Drawn bumps and lines in the normal map add fake creases on top of the real muscle shapes, so the body reads lumpy and noisy instead of sculpted. Normal maps also show the UV seams (the zigzag on the upper arm).
- **Busy colour hides the silhouette.** Big contrast inside the skin (light cracks on dark ice) breaks up the shape. From 15 studs the muscles flatten out.
- **Seams.** Every hard pattern breaks at the UV seams (arms, torso cap, joint balls without the texture).

## Owner correction (7 Dec, same day)
The first fix (flat colour + roughness, no normal map) was wrong. Owner: "smooth blue look even worse, no vascularity or anything or gradients or texture-materials". The target is RICH: veins that follow the muscle as normal-map relief (not drawn lines), gradients (dark creases, light peaks, rim), and a real material (colour + normal + roughness). The tells above stay true: the problem was painted, wrong-scale, noisy detail, not detail itself.

## How top games do it (veins + gradient + material)
- **Hulk (Marvel Rivals, Fortnite Marvel skins):** forearm and bicep veins are raised relief in the normal map, running along the limb and forking; the skin goes darker green in the creases and lighter on the peaks; roughness makes the highs sheen. No drawn lines.
- **Kratos (God of War 2018 / Ragnarok):** arm veins and tendons as soft relief, ash-pale skin with darker creases; the material reads as skin because of the roughness change, not the colour.
- **Frost (Mortal Kombat 1) and ice characters in fighting games:** deep blue in the hollows, pale frosted peaks, glossy wet highs and matte frosty hollows: the ice reads from the gradient + roughness, not from crack lines.
- **Roblox body-alter games (Gym League alters such as Magma, Plasma, Diamond):** alter feeling from colour gradient, sheen and VFX. Not checked in game this session, so treat as a lead, not a fact.
- **Engine practice (Unreal digital humans, Reallusion skin):** detail is stacked in layers: muscle form, then sinew/veins, then fine grain, each its own normal layer; veins mostly in the normal, a little in colour.
(The game names are from general knowledge of those games; no in-game capture was made this session.)

## Target recipe v3 (every body look)
1. **Stud space first.** Limb UVs stretch the tile ~3.7x along the limb (forearm ~90 px long, ~450 px around). So forms and veins are made on a 560 x 2048 canvas (1 px = 1/60 stud, square on the body) and squashed into the 1024 tile. Anything drawn square in the tile shows as long straight stripes in game (v2's mistake).
2. **Veins = normal-map relief.** Long trunks (5-10 studs) run along the limb, meander, fork at 25-45 deg, spread evenly around the limb, and JOIN another vein instead of running beside it (no rope bundles). Tapered ends, ~0.15-0.3 stud thick. Colour only a little darker, with a soft shadow beside each vein.
3. **Gradient from a soft form field** (~2 studs): deep colour in the hollows, light on the highs, plus frost or sheen per material. (A true per-mesh AO/curvature bake is impossible on the shared tiled UVs: limitation.)
4. **Material from roughness:** glossy highs and veins, matte hollows (ice 0.08/0.45, skin 0.35-0.6, stone 0.4-0.8, metals with metalness 1).
5. **Fine grain** only as a faint normal (no colour speckle: speckle read as dirt).
6. **Preload** every skin's maps before it is shown (MuscleRig `whenSkinReady`): an unloaded SurfaceAppearance shows the smooth placeholder.
7. **Judge in Play**, at the owner's angle (legs close-up) and full body, next to the old look.

Generator: `Art/SkinTextures/rich/make_rich.py` (the first flat attempt: `Art/SkinTextures/make_skin_maps.py`, superseded). Before shots: `Art/SkinTextures/before/`. Play checks: `Art/SkinTextures/rich/play/`.
