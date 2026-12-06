# Lift VFX key-pose check (6 Dec)
Rule: every Blender build, VFX animation included, goes through roblox-3d-model-from-sheet.
- Sheet: `../sheet/liftvfx_keypose_sheet_gemini.jpg`, made in Gemini in the same chat as `liftvfx_sheet_gemini.jpg`. 8 frames: 0.00 / 0.03 / 0.10 / 0.27 / 0.40 / 0.50 / 0.60 / 0.73 s.
- Prompt: 1536x1024 on magenta, the same style; a 3/4 camera, the lifter in the centre. Row 1: anticipation aura, impact (small tall ring, star crack, 3 shards), ring halfway out and squashing, ring full and fading. Row 2: ring gone with the aura fading, sweat drop, crack fading dark, clean.
- Renders: `key_*.png` from Blender scene `LiftVFX_KeyCheck`. The pieces are laid out the way `Shared.VFX.LiftFX` spawns them (same sizes, offsets and colours), the curves come from `../lift_vfx_curves.json`, and a 5-stud block lifter stands in the middle.
- Gate result:
  - Timing matches all 8 panels.
  - Size did not: the game's ring was 15 studs (core 10) and the crack 10, against a spec of 7.2 / 8, so the ring read as a white disc. Changed LiftFX to ring 7.6 (core 5.4) and crack 8. `compare_sheet_vs_blender.png` is before, `compare_sheet_vs_blender_fixed.png` is after.
  - Aura shape: a teardrop shell, not the sheet's flame tongues. Kept, because the mesh passed the earlier design-sheet gate.
