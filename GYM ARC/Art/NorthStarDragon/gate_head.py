# Head IoU gate (v3): Head + Seg01 + Head_Glow side silhouette vs the v2 sheet's side view, x >= 1170 px.
# The v3 head is built in sheet units (px = 1231 + 100 y, row = 300 - 100 z), so no length fit: only a +-8 px shift.
# usage: python -I gate_head.py gate/tris_v3_head.json gate
import sys, json, os, numpy as np, cv2

HERE = os.path.dirname(os.path.abspath(__file__))
tris = json.load(open(sys.argv[1]))
out = sys.argv[2]
im = cv2.imread(os.path.join(HERE, 'sheet', 'turnaround_v2_peppermint.png'))
r, g, b = im[..., 2].astype(int), im[..., 1].astype(int), im[..., 0].astype(int)
fg = ~((r > 200) & (b > 200) & (g < 90))
fg = cv2.morphologyEx(fg.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
X0, Y0, Y1 = 1240, 100, 440  # head piece only: the neck joint is at 1231 (the body is slimmed on purpose)
ref = np.zeros_like(fg)
ref[Y0:Y1, X0:] = fg[Y0:Y1, X0:]
m = np.zeros_like(fg)
for t in tris:
    pts = np.array([[1231 + 100 * p[1], 300 - 100 * p[2]] for p in t])
    cv2.fillPoly(m, [np.round(pts * 4).astype(np.int32)], 1, shift=2)
m[:, :X0] = 0
m[:Y0] = 0
m[Y1:] = 0


def iou(a, b):
    return (a & b).sum() / max((a | b).sum(), 1)


best = (-1, 0, 0)
for dx in range(-8, 9):
    for dy in range(-8, 9):
        v = iou(np.roll(np.roll(m, dy, 0), dx, 1), ref)
        if v > best[0]: best = (v, dx, dy)
v, dx, dy = best
mm = np.roll(np.roll(m, dy, 0), dx, 1)
print(json.dumps({'head_iou': round(float(v), 3), 'shift': [dx, dy], 'model_only': int((mm & (1 - ref)).sum()), 'sheet_only': int((ref & (1 - mm)).sum())}))
vis = np.zeros(fg.shape + (3,), np.uint8)
vis[(mm == 1) & (ref == 1)] = (255, 255, 255)
vis[(mm == 1) & (ref == 0)] = (0, 0, 255)
vis[(mm == 0) & (ref == 1)] = (255, 200, 0)
crop = vis[Y0:Y1, X0 - 20:]
sh = im[Y0:Y1, X0 - 20:]
cv2.imwrite(os.path.join(out, 'iou_head_v3.png'), cv2.resize(np.hstack([sh, crop]), None, fx=1.5, fy=1.5))
