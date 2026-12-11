# Polaris Compass: key the magenta on the Gemini parts sheet, cut each FRONT-view part out, save masks + measurements.
import cv2, numpy as np, json, os, sys
H = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread(os.path.join(H, 'sheet', 'polaris_sheet_gemini_v1.jpg'))
hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
b, g, r = [im[:, :, i].astype(int) for i in range(3)]
mag = (r > 180) & (b > 150) & (g < 120)
# front-view boxes (x0, y0, x1, y1) inside each panel, above the "FRONT VIEW" label
BOX = {'STAR': (25, 125, 225, 310), 'CORE': (440, 125, 620, 310), 'RING_A': (845, 125, 1040, 310),
       'RING_B': (25, 490, 225, 675), 'SHARD': (440, 490, 620, 675), 'SIGIL': (845, 490, 1040, 675),
       'STAR_SIDE': (270, 125, 370, 310), 'SHARD_SIDE': (680, 490, 770, 675)}
out = {}
for k, (x0, y0, x1, y1) in BOX.items():
    m = (~mag[y0:y1, x0:x1]).astype(np.uint8) * 255
    # drop the white dashed lines / labels: keep the biggest component (+ holes stay holes)
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    i = 1 + int(np.argmax(st[1:, cv2.CC_STAT_AREA]))
    part = (lab == i).astype(np.uint8) * 255
    # fill the part's own holes? no: rings keep their hole. Fill only tiny holes (< 40 px)
    inv = cv2.bitwise_not(part); n2, lab2, st2, _ = cv2.connectedComponentsWithStats(inv)
    for j in range(1, n2):
        if st2[j, cv2.CC_STAT_AREA] < 40: part[lab2 == j] = 255
    ys, xs = np.nonzero(part)
    bx = (int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max()))
    crop = part[bx[1]:bx[3] + 1, bx[0]:bx[2] + 1]
    cv2.imwrite(os.path.join(H, 'gate', 'mask_%s.png' % k), crop)
    w, h = bx[2] - bx[0] + 1, bx[3] - bx[1] + 1
    cx, cy = (xs.mean() - bx[0]) / w, (ys.mean() - bx[1]) / h
    out[k] = {'w_px': w, 'h_px': h, 'aspect_w_over_h': round(w / h, 3), 'fill': round(float((crop > 0).mean()), 3),
              'centroid': [round(cx, 3), round(cy, 3)]}
    if k == 'STAR':  # ray lengths from the centre dot (the pivot = the box centre of the 4 long rays)
        c = np.array([w / 2, h / 2]); pts = np.column_stack([xs - bx[0], ys - bx[1]])
        ang = np.degrees(np.arctan2(-(pts[:, 1] - c[1]), pts[:, 0] - c[0])) % 360
        dist = np.hypot(*(pts - c).T)
        rays = {}
        for a in range(0, 360, 45):
            sel = np.abs(((ang - a) + 180) % 360 - 180) < 4
            rays[a] = round(float(dist[sel].max()) / (h / 2), 3)
        out[k]['ray_len_over_halfH'] = rays
        # width of a long ray at 40% out (its base half-width)
        out[k]['ray_halfwidth_at_hub'] = round(float(np.count_nonzero(crop[:, int(w * 0.5)] > 0)) / h, 3)
json.dump(out, open(os.path.join(H, 'gate', 'sheet_measure.json'), 'w'), indent=1)
print(json.dumps(out, indent=1))
