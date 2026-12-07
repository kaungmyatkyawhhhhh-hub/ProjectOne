"""LIFT FX v4 step 4 gate: SHEET | RENDER per piece and view, shape IoU (both silhouettes fitted to the same box, so it
measures shape; sizes are checked against build_spec.json in the build report). Out: gate/v4/gate_<set>.png + .json.
usage: python gate_v4.py frost ..."""
import sys, os, json
import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
N = 160


def fit(mask):
    ys, xs = np.nonzero(mask)
    if len(xs) == 0:
        return np.zeros((N, N), np.uint8)
    c = mask[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    return cv2.resize(c, (N, N), interpolation=cv2.INTER_NEAREST)


def sheet_mask(view):
    m = np.zeros((view["h"], view["w"]), np.uint8)
    polys = [np.array([[x * view["w"], (1 - y) * view["h"]] for x, y in p], np.int32) for p in view["outers"] + view["holes"]]
    cv2.fillPoly(m, polys, 255)  # even-odd: holes cut out
    return m


def render_mask(path):
    im = cv2.imread(path)
    b, g, r = [im[..., i].astype(int) for i in range(3)]
    return (~((r > 200) & (b > 200) & (g < 60))).astype(np.uint8) * 255


def gate(key):
    tr = json.load(open(os.path.join(HERE, "sheet", f"trace_{key}.json")))
    sheet = cv2.resize(cv2.imread(os.path.join(HERE, "sheet", f"{key}_exploded.png")), (1536, 1024))
    spec = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))[key]
    rows, res = [], {}
    for piece, views in tr.items():
        cells = []
        sp = spec[piece]
        for v in ("top", "side"):
            view = views[v]
            if sp.get("build") == "upright" and v == "top":
                view = views[sp.get("face", "top")]  # the face render is compared with the view the face came from
            if sp.get("build") in ("flat", "upright") and v == "side":
                res[f"{piece}_{v}"] = "thin edge: thickness from spec"
            if sp.get("build") in ("flat", "upright") and v == "side":
                continue
            rm = render_mask(os.path.join(HERE, "gate", "v4", f"{key}_{piece}_{v}.png"))
            a, b = fit(sheet_mask(view)) > 0, fit(rm) > 0
            iou = (a & b).sum() / max((a | b).sum(), 1)
            res[f"{piece}_{v}"] = round(float(iou), 3)
            bx, by, W, H = view["box"]
            crop = cv2.resize(sheet[by:by + H, bx:bx + W], (N, N))
            rimg = cv2.resize(cv2.imread(os.path.join(HERE, "gate", "v4", f"{key}_{piece}_{v}.png")), (N, N))
            over = np.dstack([b * 255, a * 255, np.zeros_like(a, np.uint8)]).astype(np.uint8)  # red render, green sheet
            cell = np.hstack([crop, fit(rm)[..., None].repeat(3, 2), over])
            cv2.putText(cell, f"{piece} {v} IoU {iou:.2f}", (4, 14), cv2.FONT_HERSHEY_SIMPLEX, 0.45, (0, 255, 255), 1)
            cells.append(cell)
        while len(cells) < 2:
            cells.append(np.zeros_like(cells[0]))
        rows.append(np.hstack(cells))
    cv2.imwrite(os.path.join(HERE, "gate", "v4", f"gate_{key}.png"), np.vstack(rows))
    json.dump(res, open(os.path.join(HERE, "gate", "v4", f"gate_{key}.json"), "w"), indent=1)
    return res


if __name__ == "__main__":
    for k in sys.argv[1:]:
        print(k, gate(k))
