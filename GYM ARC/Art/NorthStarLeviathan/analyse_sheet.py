# Leviathan body profile from sheet/leviathan_turnaround_gemini.jpg -> landmarks.json (pixels of the 1248x832 sheet)
import json, numpy as np, cv2
im = cv2.cvtColor(cv2.imread('sheet/leviathan_turnaround_gemini.jpg'), cv2.COLOR_BGR2RGB).astype(int)
r, g, b = im[..., 0], im[..., 1], im[..., 2]
bg = (r > 185) & (b > 185) & (g < 120)
hsv = cv2.cvtColor(im.astype(np.uint8), cv2.COLOR_RGB2HSV)
navy = (~bg) & (b > r + 12) & (hsv[..., 2] < 190)
def view(y0, y1, x0, x1):
    m = (~bg)[y0:y1, x0:x1].astype(np.uint8)
    n, lab, st, _ = cv2.connectedComponentsWithStats(m); k = 1 + int(np.argmax(st[1:, 4])); return lab == k, st[k]
out = {}
s, st = view(100, 392, 30, 1230); out['side_box'] = [int(v) for v in (st[0] + 30, st[1] + 100, st[2], st[3])]
rows = []
for x in range(130, 1040, 26):
    col = np.where(s[:, x - 30])[0] + 100; nv = np.where(navy[100:392, x])[0] + 100
    if len(col): rows.append((x, int(col.min()), int(nv.min()) if len(nv) else -1, int(nv.max()) if len(nv) else -1, int(col.max())))
out['side'] = rows
t, st = view(480, 850, 30, 900); out['top_box'] = [int(v) for v in (st[0] + 30, st[1] + 480, st[2], st[3])]
rows = []
for x in range(50, 880, 26):
    col = np.where(t[:, x - 30])[0] + 480; nv = np.where(navy[480:832, x])[0] + 480
    if len(col): rows.append((x, int(col.min()), int(nv.min()) if len(nv) else -1, int(nv.max()) if len(nv) else -1, int(col.max())))
out['top'] = rows
json.dump(out, open('landmarks.json', 'w'))
for k, v in out.items(): print(k, v)
