# v4 sheet analysis: resize Gemini's 1248x832 to the 1536x1024 contract, measure the body profile per column.
import cv2, numpy as np, json, os, sys
H = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread(os.path.join(H, 'sheet', 'turnaround_v5_gemini.png'))
im = cv2.resize(im, (1536, 1024), interpolation=cv2.INTER_LANCZOS4)
cv2.imwrite(os.path.join(H, 'sheet', 'turnaround_v5.png'), im)
r, g, b = [im[..., i].astype(int) for i in (2, 1, 0)]
fg = ~((r > 200) & (b > 200) & (g < 90))
fg = cv2.morphologyEx(fg.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
def comps(y0, y1, x0, x1):
    m = np.zeros_like(fg); m[y0:y1, x0:x1] = fg[y0:y1, x0:x1]
    n, lab, st, _ = cv2.connectedComponentsWithStats(m, 8)
    return [tuple(s) for s in st[1:] if s[4] > 300]
print('side comps', comps(60, 480, 0, 1536))
print('bottom comps', comps(500, 1024, 0, 1536))
side = fg[60:480]
for x in range(0, 1536, 32):
    rows = np.where(side[:, x])[0] + 60
    if len(rows):
        # runs
        runs = []; s = rows[0]; p = rows[0]
        for q in rows[1:]:
            if q != p + 1: runs.append((s, p)); s = q
            p = q
        runs.append((s, p))
        print('S', x, runs)
top = fg[560:840, :1180]
for x in range(0, 1180, 32):
    rows = np.where(top[:, x])[0] + 560
    if len(rows): print('T', x, rows.min(), rows.max())
