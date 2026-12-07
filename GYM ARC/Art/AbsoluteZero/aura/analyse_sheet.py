# ABSOLUTE ZERO aura: measure sheet/vfx_sheet_chatgpt.png panels -> sheet/landmarks.json + masks (shell front/side, shards, sigil)
import cv2, numpy as np, json, os
H = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread(os.path.join(H, 'sheet', 'vfx_sheet_chatgpt.png'))
b, g, r = [im[:, :, i].astype(int) for i in range(3)]
ice = (((b > r + 15) & (b > 110)) | ((r > 215) & (g > 215) & (b > 215))).astype(np.uint8)
def comp(x0, y0, x1, y1, name, minA=800):
    m = np.zeros_like(ice); m[y0:y1, x0:x1] = ice[y0:y1, x0:x1]
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    keep = np.zeros_like(m)
    for i in range(1, n):
        if st[i, cv2.CC_STAT_AREA] > minA: keep[lab == i] = 1
    cv2.imwrite(os.path.join(H, 'sheet', 'mask_%s.png' % name), keep * 255)
    ys, xs = np.nonzero(keep); return keep, [int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())]
out = {}
shell, sb = comp(40, 125, 375, 440, 'shell_front')
out['shell_front_bbox'] = sb
W = sb[2] - sb[0]; Hh = sb[3] - sb[1]
# top edge height per column (as a share of the shell height), 40 samples across the width
cols = []
for i in range(40):
    x = int(sb[0] + (i + 0.5) * W / 40); ys = np.nonzero(shell[:, x])[0]
    cols.append(round(1 - (ys.min() - sb[1]) / Hh, 3) if len(ys) else 0)
out['shell_top_profile'] = cols
# inner opening (the body hole): width per row share
holes = []
for t in np.linspace(0.15, 0.85, 8):
    y = int(sb[1] + t * Hh); xs = np.nonzero(shell[y, sb[0]:sb[2]])[0]
    gaps = np.diff(xs); holes.append(round(float(gaps.max() / W), 3) if len(gaps) else 0)
out['shell_hole_width_share'] = holes
out['shell_w_over_h'] = round(W / Hh, 3)
side, ssb = comp(395, 115, 540, 440, 'shell_side'); out['shell_side_bbox'] = ssb
for nm, box in [('shard_L', (640, 130, 770, 410)), ('shard_M', (810, 180, 905, 380)), ('shard_S', (950, 230, 1025, 360))]:
    _, bb = comp(*box, nm, 300); out[nm + '_bbox'] = bb; out[nm + '_w_over_h'] = round((bb[2] - bb[0]) / (bb[3] - bb[1]), 3)
sig, gb = comp(80, 550, 440, 865, 'sigil_top'); out['sigil_bbox'] = gb
cx, cy = (gb[0] + gb[2]) / 2, (gb[1] + gb[3]) / 2; R = (gb[2] - gb[0]) / 2
inv = (1 - sig).astype(np.uint8); n, lab, st, cen = cv2.connectedComponentsWithStats(inv)
hole = [i for i in range(1, n) if st[i, cv2.CC_STAT_LEFT] > gb[0] and st[i, cv2.CC_STAT_TOP] > gb[1]]
hole = max(hole, key=lambda i: st[i, cv2.CC_STAT_AREA]); hr = (st[hole, cv2.CC_STAT_WIDTH] + st[hole, cv2.CC_STAT_HEIGHT]) / 4
out['sigil_hole_r_over_R'] = round(hr / R, 3)
json.dump(out, open(os.path.join(H, 'sheet', 'landmarks.json'), 'w'), indent=1)
print(json.dumps(out))
