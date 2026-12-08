# IoU gate: model silhouette (from Blender triangles json) vs the sheet's side + top views.
# usage: python -I gate_iou.py <tris.json> <out_dir>
import sys, json, numpy as np, cv2, os

HERE = os.path.dirname(os.path.abspath(__file__))
tris = np.array(json.load(open(sys.argv[1])), dtype=float)
out = sys.argv[2]
im = cv2.imread(os.path.join(HERE, 'sheet', sys.argv[3] if len(sys.argv) > 3 else 'turnaround.png'))
r, g, b = im[..., 2].astype(int), im[..., 1].astype(int), im[..., 0].astype(int)
fg = ~((r > 200) & (b > 200) & (g < 90))
fg = cv2.morphologyEx(fg.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))


def iou(a, b):
    return (a & b).sum() / max((a | b).sum(), 1)


def view_mask(region):
    y0, y1, x0, x1 = region
    m = np.zeros_like(fg)
    m[y0:y1, x0:x1] = fg[y0:y1, x0:x1]
    n, lab, st, _ = cv2.connectedComponentsWithStats(m, 8)
    keep = np.zeros_like(m)
    for i in range(1, n):
        if st[i][4] > 300:
            keep[lab == i] = 1
    return keep


def model_mask(ax_u, ax_v, flip_v, ref):
    ys, xs = np.where(ref)
    bx0, bx1, by0, by1 = xs.min(), xs.max(), ys.min(), ys.max()
    P = tris.reshape(-1, 3)
    u, v = P[:, ax_u], P[:, ax_v] * (-1 if flip_v else 1)
    s = (bx1 - bx0) / (u.max() - u.min())  # fit by length (the contract: same length)
    m = np.zeros_like(ref)
    vc_model = (v.max() + v.min()) / 2
    for t in tris:
        pu = (t[:, ax_u] - u.min()) * s + bx0
        pv = ((t[:, ax_v] * (-1 if flip_v else 1)) - vc_model) * s
        pts = np.stack([pu, pv], 1)
        cv2.fillPoly(m, [np.round(pts * 4).astype(np.int32)], 1, shift=2) if False else None
    # vertical alignment: centre the model on the ref's spine row (median of the ref's middle third)
    return s


def raster(ax_u, ax_v, ref, vflip):
    ys, xs = np.where(ref)
    bx0, bx1 = xs.min(), xs.max()
    P = tris.reshape(-1, 3)
    U = P[:, ax_u]
    s = (bx1 - bx0) / (U.max() - U.min())
    best = None
    for dy in range(-40, 41, 2):
        pass
    # spine row of the ref = mean row of the body in the middle 40% of its length
    mid = ref[:, int(bx0 + 0.3 * (bx1 - bx0)):int(bx0 + 0.7 * (bx1 - bx0))]
    rows = np.where(mid.any(1))[0]
    spine_ref = (rows.min() + rows.max()) / 2
    V = P[:, ax_v]
    sel = (U > U.min() + 0.3 * (U.max() - U.min())) & (U < U.min() + 0.7 * (U.max() - U.min()))
    spine_m = (V[sel].min() + V[sel].max()) / 2
    m = np.zeros_like(ref)
    for t in tris:
        pu = (t[:, ax_u] - U.min()) * s + bx0
        pv = spine_ref + (-(t[:, ax_v] - spine_m) if vflip else (t[:, ax_v] - spine_m)) * s
        cv2.fillPoly(m, [np.round(np.stack([pu, pv], 1) * 4).astype(np.int32)], 1, lineType=cv2.LINE_8, shift=2)
    # registration: best vertical shift (the spine-row estimate is biased by the gems)
    best, bm = -1, m
    for dy in range(-40, 41, 2):
        mm = np.roll(m, dy, 0)
        v = iou(mm, ref)
        if v > best: best, bm = v, mm
    return bm


side = view_mask((100, 440, 0, 1536))
top = view_mask((580, 830, 0, 1180))
ms = raster(1, 2, side, True)   # side: u = +Y (head right), v = -Z (image rows down)
mt = raster(1, 0, top, False)   # top: u = +Y, v = +X (sheet top view: dragon's left side up? symmetric anyway)
res = {'side': round(float(iou(ms, side)), 3), 'top': round(float(iou(mt, top)), 3)}
print(json.dumps(res))
for name, a, b in (('side', ms, side), ('top', mt, top)):
    vis = np.zeros(a.shape + (3,), np.uint8)
    vis[(a == 1) & (b == 1)] = (255, 255, 255)
    vis[(a == 1) & (b == 0)] = (0, 0, 255)  # model only = red
    vis[(a == 0) & (b == 1)] = (255, 200, 0)  # sheet only = cyan
    cv2.imwrite(os.path.join(out, 'iou_%s.png' % name), vis)
# per-region breakdown (side): tail star, body, head
for nm, x0, x1 in (('tailstar', 0, 115), ('body', 115, 1190), ('head', 1190, 1536)):
    a, b = ms[:, x0:x1], side[:, x0:x1]
    print(nm, round(float(iou(a, b)), 3), 'model-only', int((a & (1 - b)).sum()), 'sheet-only', int((b & (1 - a)).sum()))
