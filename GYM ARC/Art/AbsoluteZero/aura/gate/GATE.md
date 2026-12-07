# ABSOLUTE ZERO aura — mesh gate (8 Dec 2026)
Sheet: sheet/vfx_sheet_chatgpt.png (ChatGPT). Measured: analyse_sheet.py, shell_contour.py. Build: build_aura.py (headless Blender 3.6), numbers in sheet/build_spec.json.
| view | IoU | note |
|---|---|---|
| shell front | 0.888 | traced outline, wrapped round the body (front projection exact) |
| shell side | 0.841 | side flame spans per height from the sheet side view (bound 0.94: sheet has gaps between tongues) |
| sigil top | 0.685 | sheet top view is drawn in slight perspective (w/h 1.143), so a true circle can't go higher |
Tris 9,768 total (ShellA 2,876, ShellB 2,596, Sigil 1,344 + core 1,152, PulseRing 1,728, 6 shard pieces 12 each).
Files: gate/sheet_vs_render.png (orange sheet, blue render, white both), gate/beauty.png.
