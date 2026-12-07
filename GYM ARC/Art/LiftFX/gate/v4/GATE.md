# LIFT FX v4 gates (7 Dec 2026, roblox-3d-model-from-sheet)

Pipeline: `sheet/<set>_exploded.png` (ChatGPT, one panel per piece, TOP + SIDE) -> `sheet/build_spec.json` (info-box studs, counts)
-> `trace_sheets.py` (silhouettes, hero crest per crown) -> `build_liftfx_v4.py` -> `gate_v4.py` (SHEET|RENDER IoU) -> `look_v4.py` (EEVEE 3/4) -> `look_all.png`.

| Piece | Gate | Result |
|---|---|---|
| Floor, Spike, Bit, Emblem (20 pieces) | silhouette IoU >= 0.85 both views | pass (0.94-0.999), except Thunder Floor 0.846 (thin cracks) |
| Ring, Aura (10 pieces) | look check, SHEET vs 3/4 render, crest shape traced from the hero crest | pass by eye; ortho IoU 0.56-0.79 (see below) |

Why Ring/Aura IoU stays low: the sheet draws crowns in a cheated perspective (top face of the band visible, back crests hidden, top view a sun-burst oval). An honest 3D crown seen orthographically shows the back crests in the gaps, so the 2D IoU can't reach 0.85. Tried and rejected by the look check: hull (flattened crests), radial (mushy), tiara (exact top silhouette cut by a crest fence: staircase walls). Kept: crown = faceted 16-side band (front-lip height) + `count` crest blades (traced hero crest, chamfered ridge, 12 deg outward lean, alternating 60 % for "6 large + 6 small").

Total 15.8k tris for all 30 pieces (max Thunder_Aura 2.1k). Only one set's pieces show at once.
