"""Frost Titan VFX step 2 (roblox-3d-model-from-sheet): trace each piece's TOP and SIDE view from
sheet/frosttitan_vfx_sheet_chatgpt.png (1536x1024, 3x2 panels, TOP left half / SIDE right half, magenta).
Reuses the LIFT FX tracer (mask + contour code). Writes sheet/trace_ft.json + sheet/trace_ft.png."""
import os, sys, json
import cv2, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "LiftFX"))
from trace_sheets import mask_of, view_shape
# (x0, x1) of each panel's TOP and SIDE half, and the shape rows (below the title chip, above "TOP VIEW")
PANELS = {
    "FT_Shard":     ((25, 268), (275, 495), (165, 415)),
    "FT_Twin":      ((525, 765), (770, 995), (165, 415)),
    "FT_Cluster":   ((1030, 1272), (1278, 1515), (165, 415)),
    "FT_FrostRing": ((20, 280), (280, 497), (605, 855)),
    "FT_Mist":      ((525, 760), (762, 995), (605, 855)),
    "FT_Flake":     ((1030, 1272), (1278, 1515), (605, 855)),
}
img = cv2.resize(cv2.imread(os.path.join(HERE, "sheet", "frosttitan_vfx_sheet_chatgpt.png")), (1536, 1024), interpolation=cv2.INTER_AREA)
fg = mask_of(img)
out, dbg = {}, img.copy()
for name, (t, s, (y0, y1)) in PANELS.items():
    top, side = view_shape(fg, t[0], y0, t[1], y1), view_shape(fg, s[0], y0, s[1], y1)
    out[name] = {"top": top, "side": side}
    for v, col in ((top, (0, 255, 0)), (side, (255, 200, 0))):
        if not v: continue
        bx, by, W, H = v["box"]
        for pts in v["outers"] + v["holes"]:
            cv2.polylines(dbg, [np.array([[bx + x * W, by + (1 - y) * H] for x, y in pts], np.int32)], True, col, 2)
json.dump(out, open(os.path.join(HERE, "sheet", "trace_ft.json"), "w"), indent=0)
cv2.imwrite(os.path.join(HERE, "sheet", "trace_ft.png"), dbg)
for n, v in out.items():
    print(n, [(k, v[k] and (v[k]["w"], v[k]["h"], len(v[k]["outers"]), len(v[k]["holes"]))) for k in ("top", "side")])
