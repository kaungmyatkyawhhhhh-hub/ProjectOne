"""Frost Titan VFX step 4 gate: SHEET | RENDER | overlap per piece and view, shape IoU (LIFT FX gate code).
Out: gate/gate_ft.png + gate/gate_ft.json."""
import os, sys, json
import cv2, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "LiftFX"))
from gate_v4 import fit, sheet_mask, render_mask, N
tr = json.load(open(os.path.join(HERE, "sheet", "trace_ft.json")))
spec = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))
sheet = cv2.resize(cv2.imread(os.path.join(HERE, "sheet", "frosttitan_vfx_sheet_chatgpt.png")), (1536, 1024))
rows, res = [], {}
for piece, views in tr.items():
    cells, sp = [], spec[piece]
    for v in ("top", "side"):
        if sp.get("build") in ("flat", "upright") and v == "side":
            res[f"{piece}_{v}"] = "thin edge: thickness from spec"
            continue
        view = views[v]
        path = os.path.join(HERE, "gate", f"{piece}_{v}.png")
        rm = render_mask(path)
        a, b = fit(sheet_mask(view)) > 0, fit(rm) > 0
        iou = (a & b).sum() / max((a | b).sum(), 1)
        res[f"{piece}_{v}"] = round(float(iou), 3)
        bx, by, W, H = view["box"]
        over = np.dstack([b * 255, a * 255, np.zeros_like(a, np.uint8)]).astype(np.uint8)
        cell = np.hstack([cv2.resize(sheet[by:by + H, bx:bx + W], (N, N)), fit(rm)[..., None].repeat(3, 2), over])
        cv2.putText(cell, f"{piece} {v} IoU {iou:.2f}", (4, 14), cv2.FONT_HERSHEY_SIMPLEX, 0.45, (0, 255, 255), 1)
        cells.append(cell)
    while len(cells) < 2:
        cells.append(np.zeros_like(cells[0]))
    rows.append(np.hstack(cells))
cv2.imwrite(os.path.join(HERE, "gate", "gate_ft.png"), np.vstack(rows))
json.dump(res, open(os.path.join(HERE, "gate", "gate_ft.json"), "w"), indent=1)
print(res)
