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

## Arm table 8/10 loop (15 Dec, saved v4088)
Owner: "we need 8/10 target for table". Each round was a blind Gemini review in a fresh temporary chat, rating in-Studio shots only (`Art/ArmTable/gate/studio_r*_hero/close.jpg`).

| Round | Change | Score |
|---|---|---|
| r1-r4 | geometry passes (sheet shape, rings not hulls, darker amber) | 5.5 / 4.5 / 5.5 / 5.5 |
| r5 | rounded 2-segment bevels, thin piping; tiled PBR SurfaceAppearance failed (camo, TexturePack 429), so plain materials | 4.5 |
| r6 | slimmer legs and braces, hourglass knurled grips, thicker dished stool seat, dark seams, lamp 1.6 -> 0.9 | 5.5 |
| r7 | Gemini paintover (`gate/gemini_paintover_r6.png`) colours: black satin pads, gunmetal frame | 5 |
| r8 | baked colour + AO atlas per group (`tex/atlas_table/stool/mat.png`), one SurfaceAppearance each | 5.5 |
| r9 | NEW APPROACH (Replan): ChatGPT recipe (WAF ratios, palette, roughness) + paintover (gate/chatgpt_paintover_r9 in chat "Design Guide"); inflated bulging pads with seam welt, touch pads 2x elbow pad height, straight rubber pegs + silver collars, thin silver mount plates, triangular gussets, square rubber feet; baked colour+normal+roughness+metal atlases; colour x0.5 | 5.5 (owner: "thats good enough") |

- **Result:** NOT at 8. Blind scores plateaued at 4.5-5.5. r8 is clearly the best and is saved (v4088).
- **Asset ids:**
  - kit r7: 75031922391401
  - atlases: table 138047693569263, stool 97519263095130, mat 113944017607860
- **Contract re-checked:** 7 hall tables OK; the stage table has Stage=true and no BullyTable tag. 0 MainBase.
- **Pre-save:** RestoreTemplates returned false ("StageMeshBackup is not a valid member of ReplicatedStorage.Shared.Config"). Reported, not fixed.
- **Not done:** a baked normal atlas (bevels, stitches, leather grain), and judging in Play at max graphics. Lessons are in the skill.

## 15 Dec, r9 accepted
- Owner accepted r9 ("thats good enough") after blind Gemini 5.5. Saved v4100. Kit asset 118821867318722 (ServerStorage.GymAssets.ArmHallKit), hall rebuilt by `Art/ArmTable/ArmHallBuild.luau`.
- Gemini r9 top asks: grained matte top + recessed brass perimeter trim; firmer tailored pad walls with twin stitch, bolted mount plates; stools read detached and low-effort.
- Lesson: the recipe palette (#30-#41) rendered light beige under the warm hall lamps; the colour atlas needed x0.5 (silver parts too) to read as the paintover. Judge colours in the target room, not from hex.

## 16 Dec - Table z-fighting fixed (saved v4172)
- Owner: "the arm wrestling tables have overlapping /flickering parts".
- Cause: faces within 0.004-0.016 studs of the tabletop:
  - mount plates 0.016 above the top;
  - peg flanges 0.004-0.012;
  - the grey centre line 0.004;
  - the side badge 0.005 proud of its plate.
- Fix on all 7 hall tables (`Hall15Dec.ArmTable_0x.Visual`) and on `GymAssets.ArmHallKit`:
  - Mount grows 0.04 upward (now 0.056 proud);
  - Pad/Piping/Stitch/Collar/Grip/Bolt +0.04;
  - the centre line is a 0.03 raised strip;
  - Plate narrowed 0.03 so the Badge stands 0.02 proud.
- `build_armtable.py` carries the same offsets for the next rebuild.
- Unchanged: the HallTable/Top contract parts, TopMesh and the gantry.
- Backups: `Backup_Levels15Dec.ArmHallKit_preZfix16Dec` and `Hall15Dec_preZfix16Dec`.
- The BullyTable story tables are not r9 meshes and were not touched.
