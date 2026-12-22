# r54 sculpt, version 3: stages 25 and 8, 23 Dec 2026, body-limbs

**What changed the target.** The owner saw version 1 on 23 Dec and wrote: "i think the problem is the proportions, the gap between the legs" and "also the proportions". Where that clashes with the checker's outline numbers (shoulder span 2.04x, legs' span 1.0-1.1x at every stage), the owner's words win: legs side by side with no gap, all widths back to row D, the body the owner picked.

**Update, same day (build v8), after the first Play picture.** In the gym's bright, even light the first build looked blank: stage 8's chest and belly had no detail, and the bare rim of the stock foot read as a slipper. Changed: the soft baked shade is about three times deeper (broad and soft, never a line), stage 8 keeps 90% of the muscle height, the shin covers the whole top of the foot, the wrist closes over the hand, and the checker's fixes A-F are in (`_fixes_A_to_F.jpg`). The `s*_colour_*` pictures now use the gym's flat light.

Same file names as `r54_sculpt/`. Extra: `_overview.jpg`, `_three_skin_tones.jpg`, `s*_pose_lean_*`, `sheet/` (the body's design sheet), `stage25.glb`, `stage8.glb`. Older, from before the update: `_old_vs_new_outline.jpg` (red = version 1), `_before_now.jpg`.

## Finished widths, muscles included (share of sole to neck; row D in brackets)
| | chest | band | upper arm | forearm | one thigh | one calf | shoulders |
|---|---|---|---|---|---|---|---|
| 25 | .635 (.640) | .528 (.519) | .347 (.335) | .328 (.328) | .324 (.333) | .280 (.290) | 1.201 (1.194) |
| 8 | .541 (.541) | .405 (.396) | .217 (.209) | .216 (.209) | .245 (.237) | .215 (.212) | .884 (.898) |

**Legs' span, two ways (they differ because of the chest width used):**
| | from the mesh, against the full chest width | on the front picture, against the chest seen between the arms | widest at |
|---|---|---|---|
| 25 | 1.00 x | 1.04 x | .46 of the height |
| 8 | .90 x | .92 x | .44 of the height |

Shoulders are 1.89 x (stage 25) and 1.63 x (stage 8) the full chest width. The calf is .87 / .88 of the thigh.

## The checker's list
- **1-2 hips:** start flush with the band, widest about a third down, front of the hip block is no panel, quads start at the band, inner thighs meet.
- **3 shoulders:** traps slope to the jaw at 25, slightly at 8. Delt top is round.
- **4 arm:** the biceps is an egg that dips into the forearm; the forearm is widest just below the elbow and runs nearly straight to the wrist.
- **5 calves:** flat shin, narrower than the thigh. The two heads behind are there but still faint.
- **6-9:** belly rows run across the middle with a shallow dip; no shards at the bottom corners; side rolls vary and the top one goes under the chest; delt seams are shallow.
- **10-12:** one broad lat narrowing to the waist, lower back in two short columns, glute edge fades to both ends, stage 8 is a little calmer (belly rows 80-95%, raised from about 40% after the first Play picture).
- **13-15 joins:** the torso runs on inside the shorts; bent knees and elbows end round and smooth.
- **16 arms overhead:** 0.44 stud from the head at 25, 0.25 at 8, with the stock head's real size.
- **18:** shorts are matte.

## Checks
- 11,852 triangles per body (limit 12,000, without the stock hands, feet and head). Every part is closed.
- Thin dark lines: 4.5% and 3.4% (limit 5%; row D, the picked body, had 22.5% and 16.0%). Close to the limit because the shade is deeper.
- Owner's 3D gate (`model_gate.py`, on `stage25.glb` and `stage8.glb`): Shade, Sheet, Views and Tris all pass.
- Hand inside the wrist: passes at both stages (`r54/poke.py`).
- Shorts opening is always wider than the leg inside: smallest gap 0.019 at both stages (`r54/hem.py`).
- Poses looked at: bench, overhead, squat, curl, lean. Three skin tones: readable on all three.

## Not done or not real yet
- **17, real hands, feet and head:** checked in Studio with the real stock parts, arms down, overhead and squat: `_studio_joins.jpg` (taken on the build before the ankle and wrist change).
- Nothing is in the game. Seen in Play as test figures only: `_game_camera.jpg` (with row D below) and `_game_close.jpg`. Heights 5'0" to 6'6" not tested.
- Small flaws I can see: faint calf heads, the forearm's two masses are soft (most at stage 8), a small jagged shirt corner beside the band in a deep squat seen from behind.

Tables: `out/stock_grow_20dec/r54/chart.py`, `blocks.py`, `sculpt54.py`.
