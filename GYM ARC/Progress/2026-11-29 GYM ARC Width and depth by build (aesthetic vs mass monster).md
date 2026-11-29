# 2026-11-29 GYM ARC: width and depth by build (aesthetic vs mass monster)

Saved as place v2198 (not published).

Owner: "remember width and depth changes when u get bigger too, so aesthetic build dont have the same width and depth as mass monster".

## The bug
`BodyService.WidthFactors` blends each region (shoulders, hips, arms, legs, depth) from `Body.Widths` Skinny to Maxed with muscle progress, then on to MassMonster with monster progress. `GymGoerService.giantData` built the giants' levels against their own spurt goal (`GrowthSpurts.GetGoal(spurts)`). `WidthFactors`, however, read `Muscles.LookGoal(data)`, the alter goal at max spurts, which is far higher. This is the same mismatch the MuscleG attribute had earlier. The result:
- the "mass monster" giants never reached MassMonster widths, and their depth sat almost at the aesthetic value (90 in tall: depth 1.39 vs 1.35);
- the aesthetic bosses didn't quite reach Maxed either.

## Fix
- `BodyService.goalOf(data)`: when `data.lookGoal` is a number (giant NPC data only, like `heightInches`), return it. The player path is unchanged.
- `GymGoerService.giantData` sets `lookGoal = goal`.
- `Config/Body.Widths.MassMonster.shoulders` was briefly raised to 1.15 from the review, then **set back to 1.05** (owner, 29 Nov: keep the settings from the start). Hip and lower-torso widths are also back to the owner's 19 Oct values.

## Result (same height 1.80x: Magnus aesthetic vs Sal mass monster)
| | Magnus (aesthetic) | Sal (mass monster) |
|---|---|---|
| torso width | 4.53 | 5.36 |
| torso depth | 1.73 | 2.36 |
| arms factor | 1.62 | 2.13 |

- The aesthetic bosses now sit on full Maxed widths, about 10% wider than before.
- Players were already fine: past the aesthetic look, width and depth grow with monster progress. At 3 spurts, depth goes from 1.11 to 1.22. With alters, the alter look scale applies.

## Review (ChatGPT / Gemini)
| Image | Round | Scores |
|---|---|---|
| Width/depth front + side (`Review/2026-11-29 widths/widths_r1-2.jpg`) | r1 | 9.5 / 8.5 |
| | r2 | **10 / 10** |
| Boss lineup re-check after the wider frame (`Review/2026-11-29 bosses/bosses_r8.jpg`) | — | **10 / 10** |

Gemini's request to pinch Magnus's waist 10–15% was declined: it goes against the owner's no-pinched-waist rule (memory: aesthetic-muscle-build), and Gemini accepted the explanation.
