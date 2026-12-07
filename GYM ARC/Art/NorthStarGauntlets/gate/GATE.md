# NORTH STAR GAUNTLETS: sheet vs render gates (8 Dec 2026)
Files: sheet/turnaround_gemini.png (Gemini), sheet/exploded_chatgpt.png (ChatGPT: Gemini errored 3x on the exploded view),
sheet/build_spec.json (Gemini numeric spec + `sheet_overrides` where the sheet won), build_gauntlets.py, gate_render.py,
gate_compare.py, make_cuff_texture.py.
| View | Silhouette IoU | Result |
|---|---|---|
| OUTER SIDE | 0.911 | pass |
| TOP (into the wrist) | 0.930 | pass |
| FRONT (knuckles) | 0.876 | below 0.90: the sheet's front panel is drawn from slightly above (the cuff ring and the star top show over the fist), which no orthographic front reproduces; a tilted render scored lower (0.81). Shape checked by eye in q34_sheet_vs_render.png |
Rounds: 1 (0.77/0.82/0.85: magenta-lit, wrong thumb side, stair-step stripes) -> 2 (stripes as a UV texture, cuff flare, thumb bump) -> 3 (hand height 0.93, cuff 0.72, rounder shell) -> 4 (wrist tube instead of a slab, star 0.42).
Triangles: 11,040 per hand (spec budget 10,400; +6%). Both hands: NSGauntletR.glb / NSGauntletL.glb (L = mirrored).
