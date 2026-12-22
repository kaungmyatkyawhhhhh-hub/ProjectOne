# r54 sculpt, version 3: stages 25 and 8, 23 Dec 2026, body-limbs

**What changed the target.** The owner saw version 1 on 23 Dec and wrote: "i think the problem is the proportions, the gap between the legs" and "also the proportions". Where that clashes with the checker's outline numbers (shoulder span 2.04x, legs' span 1.0-1.1x at every stage), the owner's words win: legs side by side with no gap, all widths back to row D, the body the owner picked.

Same file names as `r54_sculpt/`. Extra: `_overview.jpg`, `_old_vs_new_outline.jpg` (red = version 1), `_before_now.jpg`, `_three_skin_tones.jpg`, `s*_pose_lean_*`.

## Finished widths, muscles included (share of sole to neck; row D in brackets)
| | chest | band | upper arm | forearm | one thigh | one calf | shoulders |
|---|---|---|---|---|---|---|---|
| 25 | .637 (.640) | .528 (.519) | .348 (.335) | .318 (.328) | .324 (.333) | .282 (.290) | 1.200 (1.194) |
| 8 | .536 (.541) | .405 (.396) | .216 (.209) | .201 (.209) | .243 (.237) | .214 (.212) | .881 (.898) |

**Legs' span, two ways (they differ because of the chest width used):**
| | from the mesh, against the full chest width | on the front picture, against the chest seen between the arms | widest at |
|---|---|---|---|
| 25 | 1.00 x | 1.04 x | .46 of the height |
| 8 | .90 x | .92 x | .44 of the height |

Shoulders are 1.88 x (stage 25) and 1.64 x (stage 8) the full chest width. The calf is .87 / .88 of the thigh.

## The checker's list
- **1-2 hips:** start flush with the band, widest about a third down, front of the hip block is no panel, quads start at the band, inner thighs meet.
- **3 shoulders:** traps slope to the jaw at 25, slightly at 8. Delt top is round.
- **4 arm:** the biceps is an egg that dips into the forearm; the forearm is widest just below the elbow and runs nearly straight to the wrist.
- **5 calves:** flat shin, narrower than the thigh. The two heads behind are there but still faint.
- **6-9:** belly rows run across the middle with a shallow dip; no shards at the bottom corners; side rolls vary and the top one goes under the chest; delt seams are shallow.
- **10-12:** one broad lat narrowing to the waist, lower back in two short columns, glute edge fades to both ends, stage 8 is calmer (belly rows about 40%).
- **13-15 joins:** the torso runs on inside the shorts; bent knees and elbows end round and smooth.
- **16 arms overhead:** 0.44 stud from the head at 25, 0.25 at 8, with the stock head's real size.
- **18:** shorts are matte.

## Checks
- 11,692 triangles per body (limit 12,000, without the stock hands, feet and head). Every part is closed.
- Thin dark lines: 2.2% and 1.1% (limit 5%, version 1 had 4.4% and 2.5%).
- Shorts opening is always wider than the leg inside: smallest gap 0.045 and 0.037 stud.
- Poses looked at: bench, overhead, squat, curl, lean. Three skin tones: readable on all three.

## Not done or not real yet
- **17, real hands, feet and head:** Roblox does not let their meshes be copied out, so the pictures here still use rough stand-ins (the head has the stock shape). The real ones are photographed in Studio, see `_studio_*.jpg` when present.
- Nothing is in the game. Not seen in the game camera yet. Heights 5'0" to 6'6" not tested.
- Small flaws I can see: faint calf heads, a slightly uneven shirt edge at the band when leaning.

Tables: `out/stock_grow_20dec/r54/chart.py`, `blocks.py`, `sculpt54.py`.
