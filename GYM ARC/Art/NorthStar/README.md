---
tags: [gymarc, art, vfx]
---
# North Star: VFX + boosts (7 Dec 2026, worker north-star)

The 799 R$ numbered limited aura (max 500). The owner said: "i have a vision for north star, we can use blender for the vfx since its a limited item and boosts are gonna be crazy too". Decision and numbers: [[Decisions]], 7 Dec north-star.

## Pipeline (skill roblox-3d-model-from-sheet)
1. **Design sheet, from Gemini.**
   - `sheet/northstar_vfx_sheet_gemini.jpg`: an exploded view with the star crown front and side, the halo ring, the constellation, the star trail, stardust, the starburst, and a 0-3 timing strip.
   - `sheet/build_spec.json`: Gemini's numeric spec plus Claude's notes.
2. **Measure the sheet.** `analyze_sheet.py` writes `sheet/landmarks.json` (point ratio 0.848, core/long 0.483, palette).
3. **Build the meshes.** `build_northstar.py` runs Blender 3.6 headless and writes `NorthStarVFX.glb`.
   - Pieces: Crown_IceL/M/D and Crown_GoldL/M/D, split by tone; Halo_Ring; Halo_Stars.
   - 672 tris in total.
   - Gates: the gold core sits proud of the ice everywhere (0 / 2349 points behind it); front silhouette IoU against the sheet is **0.91** (`gate_iou.py`, valley sweep 0.30-0.48; the result is in `gate/`).
4. **Render the flipbooks.** `render_flipbooks.py` then `compose_textures.py` make `textures/`:
   - burst 4x4;
   - twinkle 4x4;
   - dust 2x2;
   - trail;
   - constellation.
5. **Upload** through Open Cloud to group 33151111. The ids are in `ids.json`.
   - Model 134895307953648 **loads in Play**: the meshes draw, with no "asset type" error.
6. **Client module.** `NorthStarFX.luau` is the exact copy of `ReplicatedStorage.Shared.VFX.NorthStarFX`.
7. **Studio patch.** `patch_northstar.lua` is the exact find/replace patch, applied in v2959.

## Play-check fixes (sheet → game)
- **Crown sat inside hats.** It now floats over the tallest head accessory, measured when accessories change, capped at 2.5 x the head.
- **Gold gem tone pieces drew inside-out**, so only the rims showed. Set `DoubleSided` on the clones and the template.
  - Next mesh build: recalculate the gold pieces' normals outward in Blender.
- **Sheet's pale ice read pure white in the gym light.** Moved the ice one step deeper (#BDE6FF / #7FC6F0 / #3E86C8) and deepened the gold.
- **Halo ring #FFF1C2 Neon blew out to a white bar.** Now #FFC94D.
- **Constellation was a small print on the shirt.** It now spans 1.25 x the body width and floats 0.9 studs off the back.
- **Burst was a faint chest flash.** It is now 1.7 x body height, brightness 3.2, 2 copies.

## Check media (`check/`)
- `crown_closeup.jpg`
- `constellation_back.jpg`
- `pc_gameplay.jpg`
- `burst_frames.png`
- `northstar_burst_v2959.mp4`: 8.6 s, two bursts.

## Don't
- Don't put the generic AuraVFX flare (star + pillar) back on: the preset sets `noFlare`, because NorthStarFX owns the burst.
- Don't weld the crown to the head: it's anchored and moved on RenderStepped.
- Reduced Motion means a still crown and no burst. The owner's test account has the game's Reduced Motion setting On. Turn it off locally (ClientData) to see the motion.

## v3 MESH (7 Dec, saved v2996)
Every layer is a low-poly Blender mesh (owner: "we gotta make all vfx in blender"): `build_ns_meshvfx.py` -> `mesh/NorthStarMeshVFX.fbx` -> model 130638755999935 -> `GymAssets.NorthStarVFX` (NS_* pieces, FBX 100x scale divided out, offsets from NS_Blade = Blender origin). Code: `NorthStarFX.luau` (pushed by `patch_v3_source.lua`). AuraClient + AuraStandClient use it as the WHOLE aura (no AuraVFX). Lift kit: Config.LiftFX "NorthStar" (worker lift-fx). Play proof in `play/` (idle + collide burst video, lift kit crit, stand, Store card).

## Burst v4 (8 Dec, founder: upgrade for everyone)
- Collide burst + crit rebuilt as soft glow layers on one BillboardGui ("NorthStarBurst" on NS_BurstAnchor): HaloRed, HaloGold, Warm, Core, 10 tapered rays, spark emitter (18, reduced 10). Same K timing and colours.
- Meet point = head + up 1.75 + back 0.55 (SPEC burstUp/burstBack), size 6.5. Textures from `make_burst_v4.py`: ns4_bloom 88882361217312, ns4_halo 100313864898946, ns4_ray 138772716366346.
- Old flash/crown/shard/blade pieces removed. Backup of v3074 source: `scratch_v3074_NorthStarFX.luau.bak`.
