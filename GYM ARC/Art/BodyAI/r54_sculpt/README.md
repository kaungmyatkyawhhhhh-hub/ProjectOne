# r54 sculpt, stages 25 and 8 (step 2-5 of the body brief), 22-23 Dec 2026, body-limbs

One sculpt at stage 25. Stage 8 is the same sculpt carried onto the stage 8 block with lower muscles: 77% of the height relative to limb width, which is 49% to 63% of stage 25's height in studs (the brief asked for half). 11,204 triangles per body, without the stock hands and feet.
The tables that make it: `out/stock_grow_20dec/r54/chart.py` (every muscle: place, size, height, angle) and `blocks.json` (the outline).

Files per stage (`s25_*`, `s8_*`)
- grey, no baked shade: `front, 34, side, back34, back, above`; outline only: `front_black, side_black, back_black`
- with the baked shade: `colour_front, colour_34, colour_back34, colour_back`
- grey close-ups: `close_shoulder_front, close_shoulder_back, close_elbow, close_wrist_hand, close_knee, close_ankle_foot, close_chest_belly, close_back`
- lift poses: `pose_bench_*, pose_over_*, pose_squat_*, pose_curl_*`
- `_overview.jpg`: the main ones on one page

What changed against r53
- Muscles overlap: the upper one has the higher top and ends in a steep edge, the lower one runs on underneath. No crease colour anywhere.
- Shade comes only from real shape and neighbour parts in the rest pose (deepest 66%). Thin dark lines: 4.4% of the area at stage 25, 2.5% at stage 8 (row D had 22.5% and 16.0%; the limit is 5%).
- Elbow, knee and hip have hidden round ends, so a bent joint stays full. The wrist and ankle end in one plain ring. The shorts have one smooth hem.

Not real yet
- Hands, feet and head are rough stand-ins. The game uses the stock Robloxian 2.0 parts.
- Rendered in Blender with studio light. Nothing is in the place, and nobody has seen it in the game camera.
- Three skin tones and heights 5'0" to 6'6" are not tested yet.

## Version 2 (23 Dec, my own polish while the check runs; the s25_* and s8_* files above are still version 1)
- Calf: a wedge that narrows evenly to the foot, not a ball over a pinch. Lat: wide under the armpit, narrower at the waist. Glute: softer lower edge. Shoulder: more triangles.
- Shorts leg opening is always wider than the calf inside it. New check `hem.py`: smallest gap 0.055 stud at stage 25, 0.041 at stage 8 (an in-between try failed at -0.041 and showed skin through the hem).
- 11,336 triangles; thin dark lines 4.2% and 2.5%.
- Three skin tones rendered (light, medium, dark): the muscles stay readable on all three. Blender only.
- Known: at stage 8 in a deep squat two specks of calf show through the side of the shorts.
- Pictures: `_v2_standing_and_squat.jpg`, `_v2_three_skin_tones.jpg`. Version 1 tables are kept as `chart_v1.py`, `blocks_v1.py`, `dec54_v1.py`.
