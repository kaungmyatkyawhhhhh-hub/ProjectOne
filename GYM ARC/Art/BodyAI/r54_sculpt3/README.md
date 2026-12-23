# r54 bodies, build v14 (23 Dec 2026, body-limbs)

**Status: offline only.** Nothing uploaded, nothing in Studio, nothing in the game. The owner has not said yes. Without a yes by 24 Dec 09:00 the saved bodies stay for Christmas.

**Why this version.** Owner, 23 Dec: "we need to make it so that we can tell that our big guy can beat the silvers gym big guy", "2nd guy looks awkward and insecure and funny and bad proportions", "Our one has to look more defined than the big guy from silvers gym too".

## Pictures (all are renders, not the game)
- `v14/next_to_silver.jpg`: stage 25 beside Silver, sole to chin at the same height; stages 8, 16, 25 at true size.
- `v14/growth_1_to_25.jpg`: every stage at true size.
- `v14/fine_detail_without_and_with.jpg`: stage 25 without and with the fine relief on arms and lower legs.
- `v14/squat_and_curl.jpg`, `v14/s25_*.jpg`, `v14/s8_*.jpg`.

## What changed from v9 (in `old/v9`)
- Shoulders, arms and chest much bigger, waist about the same as stage 16, legs together and thicker, stock foot 28% bigger at stage 25.
- Head at the size the game keeps (1). Older pictures drew it about 38% too big.
- Skin steps out over the real stock hand at the wrist, and the ankle ring follows the real stock foot.
- Shade: hollows a third deeper on skin, and every mass is a little darker underneath. No drawn lines.

## Finished widths, muscles included (share of sole to neck)
| stage | chest | waist | upper arm | forearm | one thigh | one calf | shoulders |
|---|---|---|---|---|---|---|---|
| 25 | .751 | .402 | .463 | .389 | .312 | .288 | 1.255 |
| 16 | .622 | .398 | .342 | .298 | .282 | .251 | 1.073 |
| 8 | .549 | .387 | .240 | .215 | .232 | .207 | .878 |

## Checks
| Check | Result |
|---|---|
| Triangles, all 25 stages | 11,586 each (limit 12,000, stock hands, feet and head not counted) |
| Same triangle list at every stage (`sametris.py`) | PASS, 24 of 24 against stage 25 |
| Every part closed | PASS |
| Shorts wider than the leg inside (`hem.py`) | PASS, tightest is stage 25 at +.015 |
| Hand through the wrist, real hand (`poke.py`) | PASS, 25 of 25, worst .010 at stage 1 (limit .010); FAILS (.043) when the forearm is made 6% thinner |
| Knee bend 0 to 110 degrees through the shorts (`kneepoke.py`, stage 25 sculpt) | PASS |
| Drawn-line share (`outline.py`) at 25, 16, 8 | 7.1%, 5.2%, 3.3% (the look the owner called an outline: 15.6%) |
| Every spurt visible | arm at least +2.7% wider each stage, plus one bigger jump somewhere |
| `model_gate.py` on 25, 16, 8 | PASS (its sheet is the first r54 design sheet; the final build is bigger than that sheet) |

## Weak points
- The lower leg is short between shorts and foot, and the shorts widen quickly under the belt.
- In plain light our matte skin looks softer than Silver's shiny black clothes.
- The version with fine relief has a thin seam line on the back of the forearm.
- Not tested: the step from the stock body (stage 0) to stage 1, the game's own light with this build, low graphics, phone.

## Rules for any upload (owner's decision first)
No picture sheet of chest, belly, back, hips, glutes or thighs, ever. The tank stays the classic shirt, shorts plain charcoal. Fine relief only on arms and lower legs, and not in the first upload.

## Rebuild
Work folder `out/stock_grow_20dec` (not in git); the sources are copied in `v14/src`. `mk.py <folder> ua1 v4` merges the sculptors' work, `_run6.sh` builds 25, 16 and 8, `go54.sh stage <n...>` any other stage.
