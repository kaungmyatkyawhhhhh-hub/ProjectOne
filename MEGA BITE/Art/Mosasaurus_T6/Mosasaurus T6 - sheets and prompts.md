---
tags: [mega-bite, 3d, exploded-diagram, mosasaurus]
created: 2026-11-16
---
# Mosasaurus Tier 6 - sheets, prompts and model

Method: [[Brain/Skills/roblox-3d-model-from-sheet/SKILL|3D model from sheet]] step 1a. Ref: the owner's "Mosasaurus - Tier 6" card (green low-poly, cyan crystal dorsal spikes, yellow eye). Files are in `MEGA BITE/Art/Mosasaurus_T6/`.

## Current state: v5, new sheets made straight from the card (16 Nov)
Owner: "Yes, new sheets", after putting card and model side by side: "it have so much difference" (the first sheets had drifted: yellow belly, small even crystals, small flippers, flat skin, slender body).
- **`mosasaurus_turnaround_v2.png`**: new chat with only the card attached; close to the card. Chat https://chatgpt.com/c/6afab42a-1f30-83ec-bd23-ea31be7a1611. Exploded v2 was requested there but NOT captured yet; the build uses the turnaround (side for shape, top for widths, front for head width).
- Pipeline: `analyse.py ../mosasaurus_turnaround_v2.png` -> `crys.py` -> `data_v2.py` (frame 24-1505, top view 25-1029, centre row 755, flipper ranges) -> `data_v2_parts.py` (seams, head lines, 10+10 teeth, eye 58x34, flippers, plates, dark camo palette, head widened 38 % from the neck forward as the front view draws it) -> `mosa6_build.py` (centre row from the data, `yc` 245). `data_exploded.py` / `data_card.py` are the v3/v4 path, not used.
- 30 parts, 6,388 tris (body 5,972 / crystals 336 / eyes 80), gates PASS. IoU vs the v2 sheet: **side 0.919**, top 0.73, front 0.61 (the top view draws the head narrow, the front wide; the wide card head was kept). FBX re-exported.
- Pictures: `checks/mosa6_v2_sheet_vs_model.png`, `checks/mosa6_v2_card_sheet_model.png`.

![[mosasaurus_turnaround_v2.png]]

## Not done
- **Not uploaded** since v1: the owner wants to approve in Blender first: "lets not import yet. lets just view in blender first with everything set up then when its ready lets import into roblox studio". `install_serverstorage.luau` is NOT run; it needs the NEW upload's ASSET_ID.
- Owner: "Studio only, not in play": goes to `ServerStorage.MB_Mosasaurus_T6`, no game wiring.
- Studio import, Neon setting and playing the old clips on it in Play are untested (MEGA BITE, place 131715256145044, was not open).
- Capture exploded v2. Fix the MosaBloom final render (F12 comes out solid white; the live rendered viewport is correct) before using renders for thumbnails.

## Rig and export (`mosa6_export.py`)
`blender -b mosasaurus_t6.blend -P mosa6_export.py -- mosa6_data.json export`
- `export/Mosasaurus_T6.fbx` (texture embedded), `export/Mosasaurus_T6_tex.png` (512 px palette atlas: each face's flat colour gets an 8 px cell, no light bake), `export/Mosasaurus_T6_rigged.blend` (Swim action: frames 0-23, 24 fps, S-wave, tail +/-8 deg).
- FishKit species rig layout: nose at x=0, body down -X, **Root + Spine0..7 (head to tail) + Jaw** under Spine0, at the old Mosasaurus' bone span (x0 -0.1536, x1 -6.0736), so the existing swim/bite clips should play.
- Three skinned meshes: `Mosasaurus_T6` (body), `Mosasaurus_T6_Crystals` (**Neon** in Studio), `Mosasaurus_T6_Eyes` (Neon yellow; the slit pupil `M6_EyePupil` stays dark on the body). Per-part names live on in `mosasaurus_t6.blend`; the FBX joins them.
- Weights: 3 nearest spine bones (Gaussian, like FishKit); LowerJaw, LowerTeethRow, MouthInterior 100% Jaw; max 3 influences, none unweighted. Checked: FBX re-import (`fbxcheck.py`), bite pose (Jaw -22 deg), static 6 deg-per-bone bend. `checks/mosa6_poses.jpg`, `checks/mosa6_bend_test.png`.

## Build basics
- Blender 5.2, `mosa6_build.py` from `mosa6_data.json` (measured by `analyse.py` + `data.py`). Rebuild from the script, never hand-edit. Headless: `blender -b --factory-startup -P mosa6_build.py -- mosa6_data.json <out_dir> render <out>.blend`. In the owner's Blender: scene **Mosasaurus T6**, collection `Mosasaurus_T6` (exec with `ARGS=[data, out_dir]`).
- Part names follow the exploded sheet: TailTip, TailBase, Torso, Neck, UpperSkull, LowerJaw, MouthInterior, Upper/LowerTeethRow, Eye, Front/BackFlipper Left/Right, DorsalCrystal_NN, ScalePlates. Materials `M6_Body` (vertex colour `Col`), `M6_Glow` (crystals, eye, emission).
- Checks: `compare.py`, `gates.py` (zero open edges, every part faces outward, every flipper and crystal rooted in the body), pictures in `checks/`.

## Preview, pose and VFX (16 Nov)
- **One script for the whole preview:** `mosa6_preview.py` (ARGS = [export/Mosasaurus_T6_rigged.blend, 'card' or 'swim']): model, glow materials (crystals `Mosasaurus_T6_CrystalGlow` emission 1.6), both actions, sparkle VFX, bloom, dark-blue world + one sun, matte body, hero + card cameras, particle pre-roll. EEVEE, Standard view transform (AgX turned the cyan glow white). Copy of the setup: `export/Mosasaurus_T6_preview.blend`.
- **Card pose** (owner asked "Curved card pose"): action `CardPose`, Spine pitch [16,18,13,7,-1,-9,-15,-18] deg, yaw [5,5,3,0,-3,-5,-5,-4], Root -20, Jaw -14; camera `MosaCardCam` (768x1024).
- **Eyes** bigger and almond-shaped like the card (46 x 24 px in v4; 58x34 in v5), glow 3.0 in Blender. `checks/mosa6_eye_vs_sheet.png`.
- **VFX** (owner: "vfx?"), from the card: cyan halo on crystals and eye + trailing cyan sparkles. Blender: `SparkleTrail` (body, 2,600, life 64 fr) and `CrystalGlints` (260) particles instancing `MosaVFX_Sparkle`, compositor group `MosaBloom`, camera `MosaHeroCam`; pre-roll from frame -60, step frames in order. Still `checks/mosa6_vfx_hero.png`.
- Roblox version (in `install_serverstorage.luau`, not run): `MB_SparkleTrail` (rate 70, world space, sinks slowly), `MB_CrystalGlints` (rate 18, up), PointLights `MB_CrystalGlow` (cyan, range 40) and `MB_EyeGlow` (yellow, range 10), sprite 119101480444141, Highlight `MB_CardOutline` (cyan, fill off); halo from Neon + the game's Bloom. The script scales to 165 studs like evolution 9, crystals Neon, DoubleSided on.

## Uploaded (old v1 only)
**Model asset 104031266367399** "MB_Mosasaurus_T6" (group 33151111, Open Cloud, Approved), texture image **95389907506981**. Checked with `InsertService:LoadAsset`: 2 MeshParts + bones Root, Spine0-7, Jaw; comes in 640 studs long (FBX in cm). It is BEFORE the tweaks, eyes mesh, v3-v5.

## Current prompts (v2, copy the CARD, not a generic mosasaur)
Turnaround v2:
> Create an image: a full orthographic TURNAROUND model sheet of the exact creature in the attached card image, copied faithfully from the card (same Roblox low-poly faceted style, same look). Keep EVERY card feature: a HEAVY, CHUNKY body (deepest point about one quarter of the body length, thick neck, thick tail base); a BIG wide crocodile-like head about one quarter of the total length, with the mouth WIDE OPEN showing a dark red-brown mouth and big cream-white fangs; dark mossy green ALL OVER with camo mottling (dark and lighter green patches), the underside only a slightly lighter green - NO yellow or tan belly; dark raised diamond-shaped scutes along the flanks; about 12 LARGE SEPARATE translucent glowing cyan ice-crystal spikes along the spine with clear gaps between them, the biggest at mid-back as tall as the body is deep, getting smaller toward the head and continuing smaller down the tail to its tip; 4 HUGE flat paddle flippers (the front pair about as long as the head); a glowing orange-yellow slit eye. Body straight. Layout on a 1536x1024 landscape canvas: TOP ROW the full SIDE view, nose pointing RIGHT, spanning nearly the full width. BOTTOM LEFT the TOP view looking straight down, nose pointing RIGHT, the SAME LENGTH as the side view and directly under it. BOTTOM RIGHT the FRONT view looking straight at the open mouth. No labels, no text. Flat MAGENTA #FF00FF background, no shadows, no perspective, no glow halo bleeding onto the background, no sparkles.

Exploded v2:
> Create a new image: a technical EXPLODED-VIEW diagram of the same creature, matching the card and the turnaround you just made exactly (same chunky proportions, big head, all-green camo skin with no yellow belly, dark diamond scutes, large separate cyan crystals, huge paddle flippers, orange-yellow eye). Orthographic SIDE view, nose pointing RIGHT, body straight. Every part pulled apart along the long axis with thin dashed alignment lines, each labelled with a short name: UPPER SKULL, LOWER JAW, UPPER TEETH ROW, LOWER TEETH ROW, MOUTH INTERIOR, EYE, NECK, TORSO, TAIL BASE, TAIL TIP, FRONT FLIPPER LEFT, FRONT FLIPPER RIGHT, BACK FLIPPER LEFT, BACK FLIPPER RIGHT, DORSAL CRYSTAL SPIKES (a row of separate crystals, largest at mid-back). Add an ASSEMBLED side view at the bottom with the left and right flippers at the SAME position (one hidden behind the other, not staggered). Flat MAGENTA #FF00FF background, no shadows, no perspective, 1536x1024 landscape.

v1 sheets chat: https://chatgpt.com/c/6afa9256-2cc0-83ec-9825-d714f6e1b01a

## Lessons about the sheets
- ChatGPT ignores "same length" for the top view: measure and rescale it (v1: side 1427 px, top 1008 px, scale 1.416).
- Side view shows only the near flippers; take plan shape from the top view. The exploded sheet staggers left/right flippers so all four show; a symmetric body can't.
- When a front view stacks crystals into a crest and draws the mouth wider, run step 1b (guide lines) before modelling the head.

## History
The first sheets (v1, rejected):
![[mosasaurus_turnaround_v1.png]]
![[mosasaurus_exploded_v1.png]]

- v1 build: 29 parts, 5,568 tris, 6.4 m, 14 crystals (both turnaround views show 14). IoU side 0.922 (passes 0.90), top 0.864, front 0.707. **Owner decision:** keep the flipper compromise (tips halfway between side and top views, 35 deg twist); top/front below 0.90 accepted for flippers only.
- v2 (owner picked): glowing eye mesh, thinner lip band (cream only where |y| > 0.86 of jaw half-width, `checks/mosa6_head_34.png`), flippers 88 -> 112 px wide, 25 % longer (v3 went back to the sheet's flipper size). 30 parts; IoU 0.927 / 0.814 / 0.691.
- v3 (owner: "exactly like the exploded diagram"): contract = exploded sheet's assembled view (`side_ex.png`, `sheet_v2.png`, `data_exploded.py`), 15 crystals, straight belly band, two plate rows; 31 parts, 6,128 tris; IoU 0.908 / 0.757 / 0.662; `checks/mosa6_side_vs_exploded_assembled.png`. Upper lip made green again after (`belly_band=False`).
- v4 (card is the target, `data_card.py`): green all over, mottled skin, `yz_k` 1.22 (same 6.4 m, rig and clips still fit), 22 crystals 1.6x bigger (a 3-shard cluster read as a solid wall), paddle flippers (spread 210, width 140, 1.45x), orange-yellow eye (255,196,40), longer teeth; 38 parts, 6,296 tris; `checks/mosa6_card_vs_model.png`. Inverted-hull outline isn't culled by EEVEE, so Blender has none. Still unlike the card: painted camo detail, stronger S-curve.
- v5: new sheets (above).
