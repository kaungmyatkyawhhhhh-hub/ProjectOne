---
tags: [gymarc, map, armwrestling, meshes]
created: 2026-12-15
---
# GYM ARC: mesh-text fix (v4054) + Arm Wrestling Hall (v4060)

Checked in Edit only. Not published.

## Mesh text broke into shards at low graphics
- **Cause:** RenderFidelity Automatic decimates small text meshes at low quality, so the text broke into floating triangles.
- **Swapped to SurfaceGui text:**
  - CoachDexShop weight-rail labels (25 / 10 / 35 / 5 LB);
  - COLD DRINKS;
  - the GYM ARC logo plate;
  - the ARM WRESTLING gantry sign (Montserrat).
  - The old meshes are hidden (`PreTxtT` attribute), with copies in `ServerStorage.Backup_MeshText15Dec`.
- **Precise on logos:** 115 logo/label meshes are set to RenderFidelity Precise, about 19k tris in total (`PreRF` attribute holds the old value).

## Arm Wrestling Hall
- **Table kit:** `Art/ArmTable/` holds the Gemini sheet + spec, `build_armtable.py`, and `ArmTable.glb` (asset 102616388128493, stored as `ServerStorage.GymAssets.ArmHallKit`).
  - The sheet wins over the spec: the table is 5.14 x 2.96 with the top at 3.2.
  - Silhouette IoU against the sheet: end 0.92, long side 0.87, stool 0.76 (the sheet draws the stool in perspective).
  - Tris: table ~5.7k, stool ~2.1k. The backface check is clean apart from the thin closed stitch tubes.
- **Review:** a blind Gemini review gave the Blender render 6.5/10. The shape fixes are done; the material notes are handled by the Studio variants. There is no Studio-shot re-review yet, so the 8/10 loop is still open.
- **Placement:** `Art/ArmTable/ArmHallBuild.luau` builds `Gym.Facility.ArmRoom.Hall15Dec`:
  - 7 tables, each with 2 stools, a mat, a warm pendant lamp with a SpotLight, and "01-07" number plates as SurfaceGui text;
  - a wood floor extension for the south row;
  - crowd rails on both long edges of the stage, 2 stage lamps, and a MAIN STAGE riser sign.
- **Arm-ladder contract:** every table is a copy of `Workspace.ArmWrestleTable` (Top, Stool1/Stool2 + ArmWrestlePrompt, tag ArmWrestleTable) with ArmTable / HallTable / TableId and the ArmHallTable tag. The stage table has `Stage = true`.
- **Undo:** destroy `Hall15Dec` and remove `Stage` from `Workspace.ArmWrestleTable`.
- **Space:** the ArmRoom is small, so aisles are about 2-3 studs. A bigger room would allow 8-12 tables.
