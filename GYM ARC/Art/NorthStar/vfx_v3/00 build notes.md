---
tags: [gymarc, vfx, northstar, 3d]
date: 2026-12-23
---
# Polaris Compass v3 (23 Dec 2026, lifting)
Not in the place yet: it goes in after the Christmas publish (Replan, 23 Dec). Replaces the meshes of [[00 plan|v2]]; same 12 piece names.

- **Sheets (Gemini):** `sheet/polaris_sheet_v3_gemini.jpg` (parts), `sheet/polaris_assembled_v3_gemini.jpg` (assembled, grey, close-ups).
- **Build:** `analyse_sheet.py`, `build_polaris_v3.py`, `gate_iou.py`, `render_v3.py`, `pack_pictures.py`. Export: `mesh/PolarisCompass_v3.glb`, 4,510 triangles (v2: 1,286).
- **Game code, prepared, not tested:** `PolarisCompass.luau`. Ring A lies behind the star, ring B turns outside its tips.

## Checks
| Check | Result |
|---|---|
| `model_gate.py --glow glow --max-tris 4600` | PASS on all four |
| Open edges, one-sided shells | none |
| Outline against the parts sheet, front | star 0.92, core 0.97, shard 0.94, sigil 0.86 (under 0.90: thin lines) |
| Outline, side | star 0.87, shard 0.79, core 0.75 |

## Where it leaves the parts sheet, on purpose
- **Ring A:** the two sheets disagree. The assembled one wins: slimmer band, the star reaches past it (outer edge 0.79 of the star, sheet 0.87: pushed further so it reads on a phone)
- **Ticks:** 24 thicker ones, drawn 32.
- **Ring B:** thinner and larger than drawn, so it clears the star tips by 0.07 studs instead of cutting through the rays.
- **Sigil:** 0.12 studs thick, drawn about 0.44. It lies flat on the floor.

## Old against new, by two reviewers who didn't build it
One picture each, not told which was new (`gate/old_vs_new.png`, round 1 in `gate/old_vs_new_round1.png`).

| Normal camera / close / phone / looks expensive | Old | New |
|---|---|---|
| Round 1 | 4 / 3 / 4 / 2.5 | 6 / 6.5 / 4.5 / 6 |
| Round 2, after fixes | 4 / 3 / 4 / 3 | 6.5 / 6.5 / 6 / 6 |

Both picked the new one, about 90% sure. Both also put it under 8, the level of a top limited item. After round 2 the rings got brighter and the gem a deeper blue (not scored again).

## Left for the Studio hold
1. Import the glb, swap `GymAssets.PolarisCompass`, install `PolarisCompass.luau`. Keep the old model and script here for going back.
2. Try Metal against SmoothPlastic on the gold parts in Play: both reviewers called the metal flat.
3. Check: corner colours show, ring B clears the star through a full turn, the serpent doesn't cover the top ray, placement on the back, phone, graphics 1, critical halo.
