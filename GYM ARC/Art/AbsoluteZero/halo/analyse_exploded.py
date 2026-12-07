# measure the exploded sheet's spike panels: width profile along the length (front + side), for build_spec.json
import cv2, numpy as np, json, os
H = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread(os.path.join(H, 'sheet', 'exploded_chatgpt.png'))
b, g, r = [im[:, :, i].astype(int) for i in range(3)]
ice = (~((r > 200) & (b > 200) & (g < 90))).astype(np.uint8)
ice[840:, :] = 0  # labels
def part(x0, y0, x1, y1):
    m = ice[y0:y1, x0:x1].copy()
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    i = max(range(1, n), key=lambda k: st[k, cv2.CC_STAT_AREA]); m = (lab == i).astype(np.uint8)
    ys, xs = np.nonzero(m); y0b, y1b = ys.min(), ys.max()
    L = y1b - y0b
    prof = []
    for t in np.linspace(0, 1, 11):
        y = int(y0b + t * L); row = np.nonzero(m[y])[0]
        prof.append(round(float((row.max() - row.min() + 1) / L), 3) if len(row) else 0)
    return {'len_px': int(L), 'width_over_len_from_tip': prof, 'max_w_at': float(np.argmax(prof) / 10)}
out = {'long_front': part(570, 530, 700, 840), 'long_side': part(715, 530, 785, 840),
       'short_front': part(845, 650, 925, 830), 'short_side': part(960, 650, 1005, 830),
       'chip_big': part(1290, 660, 1370, 810)}
json.dump(out, open(os.path.join(H, 'sheet', 'exploded_measure.json'), 'w'), indent=1)
for k, v in out.items(): print(k, v)
