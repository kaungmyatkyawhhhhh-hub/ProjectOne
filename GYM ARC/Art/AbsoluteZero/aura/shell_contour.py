# Trace the sheet's FROST SHELL front + side (panel 1) as polygons with holes -> sheet/shell_contours.json
# Coordinates: front in studs, scaled so the body-shaped hole is 4.4 studs wide at its widest (body 4 wide incl. arms + gap);
# x centred on the hole, z = 0 at the shell bottom. Also writes sheet/mask_shell_front_holes.png for the gate.
import cv2, numpy as np, json, os
H = os.path.dirname(os.path.abspath(__file__)); im = cv2.imread(os.path.join(H, 'sheet', 'vfx_sheet_chatgpt.png')).astype(int)
mag = np.abs(im - np.array([255, 0, 255])).sum(2) > 160
def panel(x0, y0, x1, y1):
    m = np.zeros(mag.shape, np.uint8); m[y0:y1, x0:x1] = mag[y0:y1, x0:x1]
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    keep = np.zeros_like(m)
    for i in range(1, n):
        if st[i, 4] > 400: keep[lab == i] = 255
    keep = cv2.morphologyEx(keep, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
    return keep
front = panel(49, 129, 374, 440)
cv2.imwrite(os.path.join(H, 'sheet', 'mask_shell_front_holes.png'), front)
ys, xs = np.nonzero(front); y_bot = ys.max()
# hole = enclosed magenta between the walls: fill the outer shape, subtract
filled = front.copy(); cs, _ = cv2.findContours(front, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
cv2.drawContours(filled, cs, -1, 255, -1)
# the walls may not join at the bottom: close the hole by the bbox of the union
hull = np.zeros_like(front); cv2.fillPoly(hull, [cv2.convexHull(np.vstack(cs))], 255)
hole = (hull > 0) & (front == 0)
n, lab, st, _ = cv2.connectedComponentsWithStats(hole.astype(np.uint8)); big = 1 + np.argmax(st[1:, 4])
hole = lab == big; hy, hx = np.nonzero(hole)
widths = [(hx[hy == y].max() - hx[hy == y].min()) for y in range(hy.min(), hy.max()) if (hy == y).any()]
px_w = max(widths); cx = (hx.min() + hx.max()) / 2; s = 4.4 / px_w
def poly(mask):
    cs, hier = cv2.findContours(mask, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE)
    out = []
    for i, c in enumerate(cs):
        if cv2.contourArea(c) < 150: continue
        c = cv2.approxPolyDP(c, 1.2, True)[:, 0]
        out.append({'hole': bool(hier[0][i][3] >= 0), 'pts': [[round((x - cx) * s, 4), round((y_bot - y) * s, 4)] for x, y in c]})
    return out
side = panel(398, 114, 540, 440); sy, sx = np.nonzero(side)
res = {'front': poly(front), 'scale_studs_per_px': s, 'front_h': (y_bot - ys.min()) * s, 'front_w': (xs.max() - xs.min()) * s,
       'hole_top': (y_bot - hy.min()) * s, 'side_w_over_h': (sx.max() - sx.min()) / (sy.max() - sy.min())}
# side top profile: per height row, how far back (from the front-most pixel) the side silhouette reaches, for the lean
rows = []
for k in range(61):
    y = int(sy.max() - k / 60 * (sy.max() - sy.min())); r = sx[sy == y] if (sy == y).any() else np.array([sx.min()])
    rows.append([round((r.min() - sx.min()) / (sy.max() - sy.min()), 3), round((r.max() - sx.min()) / (sy.max() - sy.min()), 3)])
res['side_rows'] = rows
json.dump(res, open(os.path.join(H, 'sheet', 'shell_contours.json'), 'w')); print({k: v for k, v in res.items() if k not in ('front', 'side_rows')}, len(res['front']), [len(p['pts']) for p in res['front']]); print(rows)
