---
tags: [gymarc, plates, research]
---
# Bumper plate measurements (8 Dec 2026)

Source: owner photo `GYM ARC/Screenshots/owner_2026-12-08/plate_100lb_design_ref.webp` (a real blue/black fleck bumper, 45 LB). Measured by Gemini (one image, ellipse-corrected: major axis 910 px = D, foreshortening cos θ ≈ 0.60, θ ≈ 53°).

| Feature | Ratio of D | How |
|---|---|---|
| Plate thickness | 0.16 | rim side-wall width ≈115 px / sin 53° / 910 |
| Outer rim lip | width 0.04; stands 0.07 × thickness above the text face | inner step ≈36 px; shadow on the face |
| Flat text face | r 0.25 → 0.46 | just inside the lip, out to the groove |
| Recessed groove | r 0.25, depth ≈0.01 | thin dark seam inside the text |
| Steel hub insert | r 0.09, sticks out ≈0.01 | flange edge of the silver ring |
| Bore | r 0.06 (standard 50 mm / 450 mm = 0.056) | sleeve exit |
| Outer edge bevel | 0.02 | specular band on the top-left arc |
| Fleck pattern | blobs 0.02–0.05; 55 % black / 45 % colour | upper-right quadrant |

## What we built (plate_mesh_v2.py `forged_profile`, keys f100–f240)
In half-thickness units (lip top = 0.5), radius units (rim = 0.5):
- Steel insert face x 0.49 (proud of the rubber, flush-ish with the lip so stacked plates touch at lip + insert), r 0.056–0.078, bevel to r 0.09.
- Flat inner face x 0.43 (r 0.09–0.243), groove to x 0.37 at r 0.25, flat text face x 0.43 (r 0.257–0.455).
- Rim lip x 0.5 (wall r 0.455→0.462, top to r 0.486), rounded edge to r 0.5.
- Letters (GYM-ARC + weight, our brand) stand at x 0.46, base sunk to 0.40.
- **Thickness kept at the game's** (PlateTiers × PlateLook.Thick, now ×1.05). The photo's 0.16 D would double our plates and halve what a sleeve holds (the "BAR IS FULL with 2 plates" complaint).
- Print: black base + the tier colour only (about 55 % black), weight-band patterns (100 crumb fleck, 120–160 swirl, 180–220 speckle, 240 camo). The rim samples the inner face's pattern ring (r 0.235 → 0.15) twice round.
- Check images: `check/photo_vs_ours.png` (photo vs our 160 at the photo's angle), `check/rim_closeup.png`.
