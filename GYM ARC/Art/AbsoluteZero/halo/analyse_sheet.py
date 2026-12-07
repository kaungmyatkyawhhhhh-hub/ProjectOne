# ABSOLUTE ZERO HALO: measure the ChatGPT turnaround (sheet/turnaround_chatgpt.png). Writes sheet/landmarks.json + masks.
import cv2, numpy as np, json, math, os
H = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread(os.path.join(H, 'sheet', 'turnaround_chatgpt.png'))
hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
b, g, r = [im[:, :, i].astype(int) for i in range(3)]
mag = (r > 200) & (b > 200) & (g < 90)
obj = (~mag).astype(np.uint8)
# drop the dark label plates (navy) and their white text: keep icy pixels (blue dominant or bright)
ice = obj & (((b > r + 10) & (b > 120)) | ((r > 200) & (g > 200) & (b > 200))).astype(np.uint8)
ice = cv2.morphologyEx(ice, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
def view(x0, y0, x1, y1, name):
    m = np.zeros_like(ice); m[y0:y1, x0:x1] = ice[y0:y1, x0:x1]
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    keep = np.zeros_like(m)
    for i in range(1, n):
        if st[i, cv2.CC_STAT_AREA] > 4000: keep[lab == i] = 1
    cv2.imwrite(os.path.join(H, 'sheet', f'mask_{name}.png'), keep * 255)
    ys, xs = np.nonzero(keep)
    return keep, (xs.min(), ys.min(), xs.max(), ys.max())
ice[0:90, 0:300] = 0
front, fb = view(90, 0, 800, 640, 'front')
side, sb = view(1080, 0, 1260, 600, 'side')
top, tb = view(90, 700, 800, 900, 'top')
# centre = the hole (magenta enclosed by the ring)
inv = (1 - front).astype(np.uint8); n, lab, st, cen = cv2.connectedComponentsWithStats(inv)
hole = max([i for i in range(1, n) if st[i, cv2.CC_STAT_LEFT] > 0 and st[i, cv2.CC_STAT_TOP] > 0 and st[i, cv2.CC_STAT_AREA] < 200000], key=lambda i: st[i, cv2.CC_STAT_AREA])
cx, cy = map(float, cen[hole])
# hole = magenta inside the ring: radial scan from the centre
def radial(ang):
    hits = []
    for rr in range(0, 400):
        x, y = int(cx + rr * math.cos(ang)), int(cy - rr * math.sin(ang))
        if 0 <= x < im.shape[1] and 0 <= y < im.shape[0]: hits.append(front[y, x])
        else: hits.append(0)
    hits = np.array(hits)
    nz = np.nonzero(hits)[0]
    return (int(nz[0]), int(nz[-1])) if len(nz) else (0, 0)
prof = [(a, *radial(math.radians(a))) for a in range(0, 360, 2)]
inner = float(np.median([p[1] for p in prof]))
outer_all = np.array([p[2] for p in prof])
# ring outer edge: angles between spikes (the low runs)
ring_outer = float(np.percentile(outer_all, 10))
tips = [(a, o) for a, i, o in prof]
long_tip = float(np.percentile(outer_all, 97))
# short spike tips: local maxima below long ones
loc = []
for k in range(len(prof)):
    o = prof[k][2]; prv = prof[k - 1][2]; nxt = prof[(k + 1) % len(prof)][2]
    if o >= prv and o >= nxt and o > ring_outer + 15: loc.append((prof[k][0], o))
short = [o for a, o in loc if o < long_tip * 0.8]
longs = [o for a, o in loc if o >= long_tip * 0.8]
out = {
    'front_bbox': [int(v) for v in fb], 'centre': [cx, cy],
    'ring_inner_r_px': inner, 'ring_outer_r_px': ring_outer,
    'long_tip_r_px': float(np.median(longs)) if longs else long_tip, 'short_tip_r_px': float(np.median(short)) if short else None,
    'tip_angles': [a for a, o in loc], 'n_tips': len(loc),
    'side_bbox': [int(v) for v in sb], 'side_thickness_px': int(sb[2] - sb[0]), 'side_height_px': int(sb[3] - sb[1]),
    'top_bbox': [int(v) for v in tb], 'top_thickness_px': int(tb[3] - tb[1]),
}
# ring band depth: side view width at the middle row band (exclude spike tips): median width over rows
rows = [np.count_nonzero(side[y]) for y in range(sb[1] + 60, sb[3] - 60)]
out['side_ring_depth_px'] = float(np.percentile(rows, 30))
json.dump(out, open(os.path.join(H, 'sheet', 'landmarks.json'), 'w'), indent=1)
print(json.dumps(out, indent=1))
