# ABSOLUTE ZERO HALO: gates (8 Dec 2026, worker absolute-zero)
Skill: roblox-3d-model-from-sheet. Each step has its file:
1. Sheets (ChatGPT; Gemini refused the character prompt): `sheet/turnaround_chatgpt.png` (front/side/top/3-4) + `sheet/exploded_chatgpt.png` (ring band + section, inner rim, long/short spike front+side, collar, chips).
2. Analyse: `analyse_sheet.py` -> `sheet/landmarks.json`, `sheet/mask_front|side|top.png`; `analyse_exploded.py` -> `sheet/exploded_measure.json`.
3. Spec: `sheet/build_spec.json` (units: ring outer radius = 1; measured angles, radii, widths; v2 notes in `_gate_v2`).
4. Build: `build_halo.py` (headless Blender 3.6) -> `mesh/AbsoluteZeroHalo.glb`, `mesh/halo.blend`, `mesh/tris.json` (4,990 tris, 11 pieces).
5. Gates: `gate_render.py` + `gate_compare.py` -> `gate/iou.json`, `gate/mismatch_*.png`; `beauty.py` -> `gate/beauty_front.png`, `gate/beauty_34.png`, `gate/sheet_vs_render.png`.

| View | IoU | Note |
|---|---|---|
| FRONT | **0.900** | the view the game camera sees (halo upright behind the head) |
| SIDE | 0.881 | the sheet's side view is drawn 6% SHORTER than its own front (576 vs 614 px): no model can match both (skill 1b). Front wins. |
| TOP | 0.876 | same cause (top band drawn thicker than the side band) |

Iterations: v1 0.837/0.732/0.781 (even 45 deg spacing, depth 0.33) -> v2 measured tip angles, diagonal long spikes 1.22x, depth 0.38, translation-only alignment -> v3 hole 0.69, spike roots 0.37, tips 1.66.
Look: first render milky (pale #6FD3F7 + strong emission, the Frost Titan lesson); now deep #3FA9E8 ice over a dim #8FE6FF core + white-hot rim.
