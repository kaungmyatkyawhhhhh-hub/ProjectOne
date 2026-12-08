# Per-part landmark fit of the v3 head on the sheet's side view: each part (skull, horns, blades, crest, whiskers + their
# stars) gets its own small shift (px, |d| <= 10) by coordinate descent on the head IoU. Writes head_offsets.json
# (accumulated on top of the offsets already baked into gate/head_parts_v5.json).
# usage: python -I fit_head_parts.py
import json, os, numpy as np, cv2

HERE = os.path.dirname(os.path.abspath(__file__))
parts = json.load(open(os.path.join(HERE, 'gate', 'head_parts_v5.json')))
im = cv2.imread(os.path.join(HERE, 'sheet', 'turnaround_v5.png'))
r, g, b = im[..., 2].astype(int), im[..., 1].astype(int), im[..., 0].astype(int)
fg = ~((r > 200) & (b > 200) & (g < 90))
fg = cv2.morphologyEx(fg.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)).astype(bool)
X0, Y0, Y1 = 1240, 100, 440
ref = fg[Y0:Y1, X0:]
H, W = ref.shape
PAD = 30


def raster(tris):
    m = np.zeros((H + 2 * PAD, W + 2 * PAD), np.uint8)
    for t in tris:
        pts = np.array([[1231 + 100 * p[0] - X0 + PAD, 300 - 100 * p[1] - Y0 + PAD] for p in t])
        cv2.fillPoly(m, [np.round(pts * 4).astype(np.int32)], 1, shift=2)
    return m.astype(bool)


R = {k: raster(v) for k, v in parts.items()}
_o4 = os.path.join(HERE, 'head_offsets_v5.json')
off = json.load(open(_o4 if os.path.exists(_o4) else os.path.join(HERE, 'head_offsets_v4.json')))
cur = {k: [0, 0] for k in R}


def place(k, d):
    dx, dy = d
    return R[k][PAD - dy:PAD - dy + H, PAD - dx:PAD - dx + W]


def union(skip=None):
    u = np.zeros((H, W), bool)
    for k in R:
        if k != skip: u |= place(k, cur[k])
    return u


def iou(u): return (u & ref).sum() / max((u | ref).sum(), 1)


print('start', round(iou(union()), 4))
for it in range(4):
    for k in R:
        rest = union(k)
        best = (iou(rest | place(k, cur[k])), cur[k])
        lim = 10 - max(abs(off.get(k, [0, 0])[0]), abs(off.get(k, [0, 0])[1]))
        for dx in range(-6, 7):
            for dy in range(-6, 7):
                d = [cur[k][0] + dx, cur[k][1] + dy]
                if max(abs(d[0] + off.get(k, [0, 0])[0]), abs(d[1] + off.get(k, [0, 0])[1])) > 24: continue
                v = iou(rest | place(k, d))
                if v > best[0] + 1e-5: best = (v, d)
        cur[k] = best[1]
    print('iter', it, round(iou(union()), 4))
new = {k: [off.get(k, [0, 0])[0] + cur[k][0], off.get(k, [0, 0])[1] + cur[k][1]] for k in R}
json.dump(new, open(os.path.join(HERE, 'head_offsets_v5.json'), 'w'), indent=1)
print(json.dumps(new))
