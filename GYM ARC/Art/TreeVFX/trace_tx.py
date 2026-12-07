"""Tree VFX step 2 (roblox-3d-model-from-sheet): trace each piece's TOP and SIDE view from sheet/treevfx_sheet_chatgpt.png
(1536x1024, 3x2 panels, TOP left half / SIDE right half, magenta). Reuses the LIFT FX tracer. The sheet's small white pivot
dots are painted out first. Writes sheet/trace_tx.json + sheet/trace_tx.png."""
import os, sys, json
import cv2, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "LiftFX"))
from trace_sheets import mask_of, view_shape
PANELS = {
    "TX_Halo":     ((25, 280), (288, 500), (160, 405)),
    "TX_Rays":     ((528, 792), (800, 1012), (160, 405)),
    "TX_Sparkle":  ((1045, 1292), (1300, 1512), (160, 405)),
    "TX_GlowRing": ((22, 278), (285, 495), (615, 862)),
    "TX_Bulb":     ((518, 750), (770, 1000), (615, 862)),
    "TX_Flake":    ((1045, 1290), (1300, 1510), (615, 862)),
}
img = cv2.resize(cv2.imread(os.path.join(HERE, "sheet", "treevfx_sheet_chatgpt.png")), (1536, 1024), interpolation=cv2.INTER_AREA)
fg = mask_of(img)
# paint out the pivot dots: small white (near-grey) blobs with a dark ring sitting on magenta inside a hole
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
n, lab, st, _ = cv2.connectedComponentsWithStats(fg.astype(np.uint8))
for i in range(1, n):
    if st[i, cv2.CC_STAT_AREA] < 250:
        fg[lab == i] = 0
out, dbg = {}, img.copy()
for name, (t, s, (y0, y1)) in PANELS.items():
    top, side = view_shape(fg, t[0], y0, t[1], y1), view_shape(fg, s[0], y0, s[1], y1)
    out[name] = {"top": top, "side": side}
    for v, col in ((top, (0, 255, 0)), (side, (255, 200, 0))):
        if not v: continue
        bx, by, W, H = v["box"]
        for pts in v["outers"] + v["holes"]:
            cv2.polylines(dbg, [np.array([[bx + x * W, by + (1 - y) * H] for x, y in pts], np.int32)], True, col, 2)
json.dump(out, open(os.path.join(HERE, "sheet", "trace_tx.json"), "w"), indent=0)
cv2.imwrite(os.path.join(HERE, "sheet", "trace_tx.png"), dbg)
for n_, v in out.items():
    print(n_, [(k, v[k] and (v[k]["w"], v[k]["h"], len(v[k]["outers"]), len(v[k]["holes"]))) for k in ("top", "side")])
