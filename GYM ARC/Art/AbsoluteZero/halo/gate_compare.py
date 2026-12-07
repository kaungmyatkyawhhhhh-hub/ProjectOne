# IoU of the render silhouettes vs the sheet masks (both 191 px per unit, aligned on the ring centre / bbox centre)
import cv2, numpy as np, json, os
H = os.path.dirname(os.path.abspath(__file__)); L = json.load(open(os.path.join(H, 'sheet', 'landmarks.json')))
res = {}
rows = []
for v in ['front', 'side', 'top']:
    sheet = cv2.imread(os.path.join(H, 'sheet', 'mask_%s.png' % v), 0) > 127
    r = cv2.imread(os.path.join(H, 'gate', 'render_%s.png' % v), 0) > 60
    if v == 'front': cx, cy = L['centre']
    else:
        ys, xs = np.nonzero(sheet); cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
    canvas = np.zeros_like(sheet)
    x0, y0 = int(round(cx - 400)), int(round(cy - 400))
    for yy in range(800):
        Y = y0 + yy
        if 0 <= Y < canvas.shape[0]:
            xs0, xs1 = max(0, x0), min(canvas.shape[1], x0 + 800)
            canvas[Y, xs0:xs1] = r[yy, xs0 - x0:xs1 - x0]
    # align: best translation within +-24 px (no scaling; the sheet's side/top views are drawn off-centre)
    if v != 'front':
        best = (-1, 0, 0)
        for dx in range(-24, 25, 2):
            for dy in range(-24, 25, 2):
                sh = np.roll(np.roll(canvas, dy, 0), dx, 1)
                i = (sheet & sh).sum() / max(1, (sheet | sh).sum())
                if i > best[0]: best = (i, dx, dy)
        canvas = np.roll(np.roll(canvas, best[2], 0), best[1], 1)
    # only compare inside this view's region
    ys, xs = np.nonzero(sheet | canvas)
    box = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
    a, b = sheet[box], canvas[box]
    iou = (a & b).sum() / max(1, (a | b).sum())
    res[v] = round(float(iou), 3)
    vis = np.zeros((*a.shape, 3), np.uint8); vis[a & b] = (255, 255, 255); vis[a & ~b] = (255, 0, 255); vis[~a & b] = (0, 200, 255)
    cv2.imwrite(os.path.join(H, 'gate', 'mismatch_%s.png' % v), vis)
json.dump(res, open(os.path.join(H, 'gate', 'iou.json'), 'w'), indent=1); print(res)
