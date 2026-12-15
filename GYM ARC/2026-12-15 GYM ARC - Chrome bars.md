---
tags: [gymarc, materials, bars]
created: 2026-12-15
---
# GYM ARC: Silver's-style chrome bars (v4052)

Owner: "make the bars look like silvers gym chrome bars". Checked in Edit with the hall's Play lighting (A: Ambient #362E26, exp -0.03, envSpec 0.5, warm grade) and the phone values (Ambient 188,174,154, exp +0.25). Not Play-tested, not published.

## Why the bars glowed
- In Play every barbell is drawn by PlateClient from the template `GymAssets.BarMeshes.T1` (GYM BAR); the plain `Bar` part is hidden.
- T1 had metalness 1 and a near-white tint (#E2E6EA sleeve).
- Roblox metal indoors mirrors the hazy sky, so it renders flat cream-white at ANY tint. Even #4E545E metal came out near-white.
- **Dielectric + baked reflection bands is what reads as chrome here.** Lowering EnvironmentSpecularScale did not fix it.

## What changed
- **T1 template** (all player barbells; bought bars T2-T6 untouched):
  - colour map = baked chrome bands (`Art/Bars/chrome/build_chrome_bands.py`: per quarter turn a dark floor reflection, mid band, one hot streak, a thin second streak; the lathe UVs wrap 4x);
  - metalness off; roughness 0.20 polish / 0.32 on the knurl bands (the knurl normal map stays);
  - sleeve and end cap a step brighter, thin dark seams at the collar joint and end cap.
- **50 plain bars** (barbells in Edit, pull-up, dips, leg raise, hip thrust, cable handles) are now chrome MeshParts (clones of T1.Shaft with the same name, size, CFrame and attributes). The old Parts are in `ServerStorage.Backup_ChromeBars15Dec`.
- **Rack and bench chrome** (rack rails, J-hooks, safety arms, horns, crunch-bench loads, chrome dumbbell heads/handles in the hall) moved from GA_Chrome to the new `GA_ChromeGloss`, #464B53, satin steel. Lockers, dumbbell-rack handles and decor were not touched. GA_Chrome itself is unchanged.
- **Undo:** `Art/Bars/chrome/ChromeApply.luau` (MODE "UNDO"). Old values are in `PreChrome*` attributes.

Screenshots: `Screenshots/chrome_bars_2026-12-15/` (before_bench_glowing, after_bench_chrome, after_rack, after_rack_phone_values, after_pullup).

## Not done
- Not checked in Play or on a real phone at graphics 1. The phone values were previewed in Edit only.
- The rack-mesh `Chrome` part (one mesh for all rails) can't take a SurfaceAppearance, so it is satin steel, not banded chrome.
- No EZ bar exists in the hall.
- VIP black chrome is the lifting session's job.
