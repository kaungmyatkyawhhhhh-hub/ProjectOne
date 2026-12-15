# Bar redesign: modelled bars (15 Dec)
Owner: "our bar models are ugly so we need to redesign them way better and with full on details on everything and model them".
Status: **modelled and rendered; NOT uploaded** (account moderation warning today). Ready to upload as soon as the owner clears it.

![[Art/Bars/render/bars_showcase.jpg]]

## What was made (skill: roblox-3d-model-from-sheet)
- **Sheets (Gemini, no people):**
  - `Art/Bars/sheet/exploded.jpeg`: exploded view of every part;
  - `lineup.jpeg`: the 6 tiers;
  - `detail.jpeg`: end caps and collars face-on, plus a half section.

  The first try was refused because the attached Silver's frame showed bare-chested avatars; the text-only prompt worked.
- **Numbers:** Gemini wrote the numeric spec, `Art/Bars/build_spec.json`. The game's own sizes win: shaft 6.0 × 0.22, sleeve 0.34 × 1.81.
- **Build:** `Art/Bars/build_bars.py` (Blender 5.2, headless: `blender -b -P build_bars.py -- all`). It rebuilds every mesh, texture and render from the script.
- **Modelled detail, every bar:**
  - raised knurl bands (centre + 2 grip bands) and knurl-mark ring grooves;
  - collar shoulders and a stepped spindle;
  - snap ring + bronze bushing lip at the shaft-to-sleeve joint;
  - inner collar with chamfers;
  - sleeve with an inner flange and an outer lip;
  - a flush end cap with a recess, a stamped GYM ARC and 2 pins;
  - a spring clip (2-turn coil, arms, rubber grips).
- **Premium tiers get real geometry:**
  - **POWER:** stepped collar face, deeper knurl.
  - **BLACK IRON:** hammered, lumpy forged collar + hammered sleeve finish.
  - **TITAN:** brass collar with 3 rim ridges + 3 engraved face rings; brass cap with 2 engraved rings.
  - **JUGGERNAUT:** gold sleeves, gold collar with 24 chevrons engraved round the rim, black cap with a gold ring inlay and gold lettering.
  - **LEGEND:** gold knurled shaft, black sleeves with a gold inlay band, a gold laurel wreath on the collar (22 leaf pairs on stems), black cap with a gold star, 3 small stars, a ring and the GYM ARC mark.
  - Engravings sit on the collar's inner face (the side the lifter sees), not the side the plates cover.
- **Fine surface (normal maps, `Art/Bars/tex/`):**
  - the diamond knurl pattern (`bar_knurl_n` + AO);
  - machined sleeve grooves (`bar_groove_n`);
  - hammered iron (`bar_hammer_n`).

  These are 0.003 to 0.005 studs deep, too fine for geometry at game size.
- **Triangles** (one full shaft + one side's collar, joint, sleeve, cap, clip): GYM 6.5k, POWER 6.3k, IRON 6.5k, TITAN 7.8k, JUGGERNAUT 7.3k, LEGEND 9.6k. The other side reuses the same meshes.

## Gates
- **Sheet | render** side by side: `Art/Bars/gate/compare_lineup.jpg`, `compare_endcaps.jpg`, `compare_collars.jpg`. I judged these by eye; there is no IoU score. The sheet's sleeve and shaft proportions differ from the game's fixed sizes, so a silhouette IoU against the sheet doesn't apply.
- **Backfaces on the exported glbs:** `check_backfaces_bars.py`, a bar-scale copy of the dragon checker. It uses exact volume and a 0.002 minimum extent, because inlays are 0.003-0.008 thick by design. All 6 glbs: `FLAGGED {}`.
  - That checker's original wrote its report into `NorthStarDragon/gate/`. Running it on another model overwrote the dragon's report; I restored it from git.
- **Fixed along the way:**
  - chevrons pointed out radially like spikes (wrong rotation order);
  - smooth shading wrapped round machined corners (now edges over 32° are split);
  - a reversed `ring_solid` range made a self-crossing ring that was inside out;
  - both end-cap pins landed in the centre (moved along the extrude axis);
  - the end caps sat too deep and their text was too small.

## Files ready to upload (once the owner clears the account)
- **Meshes:** `Art/Bars/mesh/Bar_T1_GYMBAR.glb` … `Bar_T6_LEGENDBAR.glb`.
  - One glb per tier, every piece named (Shaft, ShaftKnurl, Collar, CollarInlay, Joint, JointBushing, Sleeve, SleeveInlay, EndCap, EndCapMark/Inlay, Clip, ClipGrip).
  - Each sits at its place on the LEFT half, with the bar centre at the origin.
- **Images:** 4 normal/AO images in `Art/Bars/tex/` for SurfaceAppearance.

## Swap plan (after upload; not done)
- The game's bar today: a plain `Bar` Part (6 × 0.22) on each of ~60 machines. `PlateClient` draws the sleeve, collar, end cap and clamp as cylinders, tinted per tier (`Bars.List`, LEGEND = `HallOfFame.LegendBar`).
- **Swap:**
  - PlateClient clones the tier's MeshParts in place of those cylinders;
  - the Sleeve is stretched along X to the tier's sleeve length (1.81 + 0.4 × tier) × `PlateLook.VisualStretch`. Its grooves are a normal map, so stretching only spaces them a little;
  - the Clip replaces `Clamp`, after the last plate;
  - the Shaft + ShaftKnurl go over the `Bar` part, which becomes transparent.
- **Check in Play:** that the glb import turn (180° about Y) puts the left-half pieces on the right side, and mirror them for the right sleeve.
- **Materials:** Metal + Color per MeshPart, SurfaceAppearance for the knurl and grooves.
- Then test, save, don't publish.

## Final (15 Dec, v6, in game, saved v3966)
- Review loop: Gemini 6.5 → 8.2, ChatGPT 7.5 → 8.6 over 5 scored rounds; the owner stopped at v6 ("this is good").
- Uploaded (group 33151111): models T1 83380095450189, T2 121029578756491, T3 97243990645920, T4 88816672384034, T5 116120420394147, T6 92984098833510; maps in `Art/Bars/mesh/asset_ids.json` (+ bar_gloss_r 127014852597840).
- Studio: templates `ReplicatedStorage.GymAssets.BarMeshes.T1..T6` (colours + SurfaceAppearance, measured attributes CollarIn / SleeveX0 / SleeveX1 / ClipX), module `Shared.BarMesh`, `PlateClient` draws the shaft + both sides (sleeve stretched to the bar's sleeve length, lock-jaw clip after the last plate), plain Bar part hidden on the client. Tier: LEGEND → T6, bought bar k → T(k+1), else T1. Old cylinders stay as fallback. Backup: `ServerStorage.BarMesh_Before15Dec`.
- Checked in Play: 84 bar machines, all 6 tiers drawn; no PlateClient errors.
- Code: `Art/Bars/studio/` (BarMesh.luau, import_templates.luau, colors.luau).
