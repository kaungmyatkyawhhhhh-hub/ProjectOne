---
date: 2026-10-21
tags: [gymarc, bug]
status: fixed
---
Back to [[00 GYM ARC Home|GYM ARC Home]]

# GYM ARC - Bug - Alter textures only change color

Prompts: [[2026-10-21 GYM ARC Prompt - 38 Alter textures not showing]], [[2026-10-21 GYM ARC Prompt - 38b Bronze tan and head color]]. Feature: [[GYM ARC - Body Alters]].

**What the owner saw:** wearing a Body Alter only changed the skin color; no striations, veins or gloss.

## Cause (checked 21 Oct)
- The right maps were on all 25 skin pieces (Shredded: Color 119513312479015 / Normal 103766752198769 / Roughness 71101897859940; Vascular: 103109392852988 / 72861088552312 / 121431954405592), and all 15 Tier 1 maps were uploaded and matched Config/Alters and `ReplicatedStorage.SkinStages.Alter_<id>`.
- **Main cause, UV scale:** one texture was spread over ~14 studs on the torso, ~10 on the arms, ~8.5 x 17.7 on the thighs, on a 7-stud body (70-120 px per stud). Shredded's striations (12 px apart) became 0.16-stud "wood grain"; Vascular's thin veins with ~3% contrast were nearly invisible.
- Also: the skin pass only ran when the look stage, color or NUMBER of pieces changed (a swapped mesh kept a plain skin); and "preload every skin" loaded nothing (PreloadAsync on a SurfaceAppearance loads nothing), so the first wear showed only tint for seconds.

## Fix
- **New maps** (`Downloads\gym_arc_alters\tier1_human_tiled`, ids in Config/Alters with old ids in a comment): Shredded repeated 2x2 in the image, bumps 1.5x; Vascular same scale, bumps 2.5x, color contrast 3x; Peak 2x2, bumps 2x, contrast 2x. Pumped and Tanned unchanged (mostly color + gloss).
- **MuscleRig:** skin pass also runs when a piece is added and every 2 s (skips pieces already right; a stripped piece got its alter back in 1.3 s). Every skin map is preloaded through an image, using the config ids (a game script can't read a SurfaceAppearance's map ids: it errors).
- Peak's normal map 74285776621086 never loaded in game; re-uploaded as 99012039750322. All 30 skin maps load.

## Bronze tan and head color (owner's answers, prompt 38b)
- **Tanned and Peak are deep bronze** (their orange-brown maps times a light skin came out orange-red, dark skin muddy). Tint is worked out from the skin (`Alters.TanColor` / `Alters.Tint`, numbers in `Alters.Tan`): hue toward bronze (31 deg), saturation 0.36-0.50, light skin darkened to 60%, dark only to 84%. Pumped / Shredded / Vascular keep the plain skin tint. Alters tab and Looks swatches use the same tint.
- **The head follows the alter:** no alter maps on it; its Color becomes the body's average alter tone (`Alters.PlainSkin`), so the face stays. Natural restores the original. Elbow / knee balls, flat skin under a training tint, and forearm / calf stage meshes use the same tone.
- Tested on light and dark (105, 64, 40) skin, Natural / Tanned / Peak, outdoors; no errors.

## Also done the same session (owner)
On a machine the hotbar hides and the item is put away (client and server; taking an item out and drinking are blocked); it comes back when you get off.

## Needs the owner
The owner's avatar face is a **Face accessory** ("7", an opaque head-shaped mesh with skin baked in). A script can't tint it, so that face stays its own skin color with an alter (the head under it is tinted). Normal heads (face decal or dynamic head) tint fine.

![[GYM ARC/Screenshots/alters/alters_side_by_side.jpg]]
![[GYM ARC/Screenshots/alters/alters_bronze_light_dark.jpg]]
