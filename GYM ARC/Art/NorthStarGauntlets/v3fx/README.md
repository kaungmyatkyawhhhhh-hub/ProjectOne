---
tags: [gymarc, vfx, northstar, gauntlets]
date: 2026-12-10
---
# North Star GAUNTLETS VFX v3 ("like Blade Ball skins"), mock (worker ns-gauntlets, 10 Dec 2026)
Founder, for the owner: the gauntlets get the same Blade-Ball-skin VFX as north-star's aura + serpent redo. One style and one colour theme for all three: Polaris gold #FFD36A, ice-white #EAF6FF, candy-red #E8243C.

**Status:** mock APPROVED by the founder 10 Dec (layers, one clock with DragonAura, LOD, budget). Notes: rep ring ends at 1.1; match colours/wisp shapes to north-star's Blade Ball study, then build. Studio hold after north-star and great-xmas-event. Mock sheet: `gate/vfx_v3_mock_sheet.png`; states: `gate/state_{idle,lifting,rep,crit}.png`; build script: `build_vfx_mock.py` (Blender 3.6 -b on `../v2/mesh/gauntlet_v2_R.blend`).
- Waiting on north-star's `NorthStar/vfx_v2/02 Blade Ball study.md` (asked 10 Dec). Palette, trail style and burst keys will be matched to it before the sheet + build.
- No Studio work until the founder OKs this. The Studio hold goes through the lock after north-star's.

## Layers (all low-poly mesh pieces, MeshPart names NSGV_*, Neon in game)
| Layer | Piece(s) | Idle | Lifting (rep in last 1.6 s) | Rep hit | Crit |
|---|---|---|---|---|---|
| Energy core | NSGV_Core (ice gem on the star), NSGV_CoreHalo (gold 4-point), NSGV_KnuckleSeam | breathes 3 s | brighter | flash | max |
| Wrist wisps | NSGV_WispA (ice), NSGV_WispB (gold), counter-phase ribbons | faint, 1 rev / 4 s | bright, 2x spin | - | - |
| Fist trails | 2 Trails on fist attachments: gold 1.05 wide + ice 0.45, Lifetime 0.18 | off | on while the fist moves | - | - |
| Sparkle dust | NSGV_Dust (4-point shard), pooled | off | 4-6/s | burst 8 | burst 12 + red |
| Hit burst | NSGV_Flash 0.08 s > NSGV_Shock ring 0.6 > 1.1 scale in 0.25 s (founder 10 Dec: smaller, it fires every rep; the crit stays the big one), fades > dust lingers 0.5 s | - | - | yes, flash capped (skip if < 0.34 s since the last, so never > 3/s) | bigger |
| Crit extra | 8 NSGV_Shard red blades out 0.3 s, NSGV_Shock2 gold ring (16 ticks), gold flash | - | - | - | on the aura's unleash clock |

- **Clock:** DragonAura's rep / unleash moment, so the gauntlet hit, the serpent's unleash and the compass flare land on one frame.
- **LOD:**
  - yours: full;
  - others within 30 studs: core + wisps + trail, half dust, no rings;
  - others to 60 studs: core only;
  - past 60: hidden.
- **Low graphics (quality ≤ 3):** dust and wisps halved.
- **Budget:** peak 930 tris per fist (crit), 290 idle. Pooled parts (the 8 Dec dragon lesson: Clone/Destroy per spark was most of the CPU). On-device StepMs guard like DragonAura.

## Next (after the OK)
1. Gemini/ChatGPT sheet of the VFX pieces + build spec (roblox-3d-model-from-sheet).
2. Final pieces in Blender, then upload.
3. GauntletFX v3, replacing the v2 billboard twinkles + seam pulse.
4. Compile-check and save. No Play test (the owner tests).

## Built offline (10 Dec, after the OK)
- `build_vfx_pieces.py`: the real pieces per side, reading each side's own blend (`-- R` / `-- L`), into `mesh/NSGauntletFX_<side>.glb`.
  - Anchors are boxes for NSG_Shell and NSG_Cuff, plus NSG_Ref. Flat pieces are double-sided with 0.004 studs of thickness. 764 VFX tris per side.
  - Check: `gate/check_glb_RL.png`. Style knobs live in an optional `style.json` (wisp turns and width, halo, ring diameter and width, shard length), to match north-star's study.
- `GauntletFX_v3.luau`: the runtime.
  - The fist frame is rebuilt from the live NSG_Shell and the cuff frame from NSG_Cuff (the live NSG_Ref lacks the fit's `turn`).
  - Hit pieces and dust are pooled. The rep ring goes 0.6 -> 1.1.
  - Crit comes from MachineClient on LiftFX.Critical's frame. The unleash beat (2.5 s, first at 0.4 s) uses the serpent's constants.
  - LOD tiers: yours / near 30 / far 60 / hidden.
- `install_fx.lua` plus `studio_hold.md`: the Studio steps. Not compile-checked yet: no local Luau, and Studio waits for the hold.
- **Aligned with north-star (10 Dec reply):**
  - palette = the Polaris spec: gold #FFC94D, ice #CFEFFF, white #FFFFFF Neon cores, candy red #E0263A;
  - the lifting window is 1.5 s (DragonAura UNLEASH_LIFT);
  - the unleash beat is 2.5 s, first at 0.4 s;
  - dust = small 4-point star meshes, the same as the serpent's sparks.
  - Still to come from its Blade Ball study: trail / wisp / dust widths and lifetimes (knobs in `style.json` and the code's makeTrail).
- **Aligned with north-star's `02 Blade Ball study` (10 Dec):**
  - trail: 1 per fist, gold > white > transparent, 0.35 s, 0.25 studs wide;
  - wisps: thin, 1.5 s a lap; 1 at idle, 2 while lifting, none on low graphics;
  - sparkles: thin 4-point lens stars (waist 0.15); idle 2.5/s, lifting 4/s, others 40%, low graphics half;
  - NEW unleash burst on the 2.5 s beat: a 0.3 s glow build, flash + `NSGV_Streak` horizontal lens streak 0.12 s, gold ring 0 > 2.2x in 0.35 s, sparks out, dust lingers 0.8 s;
  - crit: gold ring 2.5x + flash + streak + halo flare + the approved red blades;
  - the approved small rep hit stays (ring 0.6 > 1.1). One flash cap across all of them.
  - Sheet: `gate/vfx_v3_aligned_sheet.png`. Pieces rebuilt: 780 VFX tris per side.

- **Installed 10 Dec, v3609** (READY TO PUBLISH, not Play-tested): assets R 120237038081153 / L 118105685847791 → `GymAssets.NSGauntletFX_R/_L` (box anchors renamed NSG_ShellBox/CuffBox → NSG_Shell/NSG_Cuff), `Shared.VFX.GauntletFX` = v3 (backup `ServerStorage.Backups.GauntletFX_v2`), MachineClient crit line added. Backface check clean (flat pieces are now 0.02-stud closed shells; 1,516 tris per template, attached pieces under 700).
