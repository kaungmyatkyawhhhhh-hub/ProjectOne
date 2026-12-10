---
tags: [gymarc, vfx, northstar, gauntlets]
date: 2026-12-10
---
# North Star GAUNTLETS VFX v3 ("like Blade Ball skins"), mock (worker ns-gauntlets, 10 Dec 2026)
Founder, for the owner: the gauntlets get the same Blade-Ball-skin VFX as north-star's aura + serpent redo. One style and one colour theme for all three: Polaris gold #FFD36A, ice-white #EAF6FF, candy-red #E8243C.

**Status:** mock ONLY. Mock sheet: `gate/vfx_v3_mock_sheet.png`; states: `gate/state_{idle,lifting,rep,crit}.png`; build script: `build_vfx_mock.py` (Blender 3.6 -b on `../v2/mesh/gauntlet_v2_R.blend`).
- Waiting on north-star's `NorthStar/vfx_v2/02 Blade Ball study.md` (asked 10 Dec). Palette, trail style and burst keys will be matched to it before the sheet + build.
- No Studio work until the founder OKs this. The Studio hold goes through the lock after north-star's.

## Layers (all low-poly mesh pieces, MeshPart names NSGV_*, Neon in game)
| Layer | Piece(s) | Idle | Lifting (rep in last 1.6 s) | Rep hit | Crit |
|---|---|---|---|---|---|
| Energy core | NSGV_Core (ice gem on the star), NSGV_CoreHalo (gold 4-point), NSGV_KnuckleSeam | breathes 3 s | brighter | flash | max |
| Wrist wisps | NSGV_WispA (ice), NSGV_WispB (gold), counter-phase ribbons | faint, 1 rev / 4 s | bright, 2x spin | - | - |
| Fist trails | 2 Trails on fist attachments: gold 1.05 wide + ice 0.45, Lifetime 0.18 | off | on while the fist moves | - | - |
| Sparkle dust | NSGV_Dust (4-point shard), pooled | off | 4-6/s | burst 8 | burst 12 + red |
| Hit burst | NSGV_Flash 0.08 s > NSGV_Shock ring 0.6 > 1.4 scale in 0.25 s, fades > dust lingers 0.5 s | - | - | yes, flash capped (skip if < 0.34 s since the last, so never > 3/s) | bigger |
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
