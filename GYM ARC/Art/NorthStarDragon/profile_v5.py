# v4: measure the body profile (side top/bottom, top-view half-width) + trace the legs and the tail flame from the sheet.
# out: gate/profile_v5.json  (all in side-view px of the 1536 frame; build converts: y=(px-1231)/100, z=(300-py)/100)
import cv2, numpy as np, json, os
H = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread(os.path.join(H, 'sheet', 'turnaround_v5.png'))
r, g, b = [im[..., i].astype(int) for i in (2, 1, 0)]
fg = ~((r > 200) & (b > 200) & (g < 90))
fg = cv2.morphologyEx(fg.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)).astype(bool)
SX0, SX1, TX0, TX1 = 12, 1510, 12, 1160          # side / top view x extents (gate fits by length)
K = (TX1 - TX0) / (SX1 - SX0)                      # top view px per side view px


def run_at(col, centre):
    rows = np.where(col)[0]
    if not len(rows): return None
    runs, s, p = [], rows[0], rows[0]
    for q in rows[1:]:
        if q != p + 1: runs.append((s, p)); s = q
        p = q
    runs.append((s, p))
    for a, bb in runs:
        if a <= centre <= bb: return a, bb
    return min(runs, key=lambda t: min(abs(t[0] - centre), abs(t[1] - centre)))


def robust(xs, ys, deg, side):
    """poly fit, rejecting points on one side (spikes above: side=-1 rejects ys < fit-3; legs below: side=+1)"""
    keep = np.ones(len(xs), bool)
    for _ in range(8):
        c = np.polyfit(xs[keep], ys[keep], deg)
        f = np.polyval(c, xs)
        keep = (ys - f) * side < 2.5
    return c


xs = np.arange(100, 1161)
T, B = [], []
for x in xs:
    rr = run_at(fg[100:470, x], 313 - 100)
    T.append(rr[0] + 100); B.append(rr[1] + 100)
T, B = np.array(T, float), np.array(B, float)
cT, cB = robust(xs, T, 4, -1), robust(xs, B, 4, +1)
from scipy.ndimage import median_filter, uniform_filter1d
Bs = uniform_filter1d(median_filter(B, 21), 9)  # v5 has no legs: the raw belly line IS the shape (chest keel)
W = []
for x in xs:
    xt = int(round(TX0 + (x - SX0) * K))
    rr = run_at(fg[560:850, xt], 705 - 560)
    W.append((rr[1] - rr[0]) / 2 / K)
W = np.array(W, float)
sel = xs <= 1080
cW = robust(xs[sel], W[sel], 3, +1)  # reject legs (wider); past x 1000 the top view is legs + mane: hold
WX = lambda x: np.polyval(cW, np.minimum(x, 1080))
prof = {'x': xs[::4].tolist(), 'top': np.polyval(cT, xs[::4]).round(2).tolist(),
        'bot': Bs[::4].round(2).tolist(), 'hw': WX(xs[::4]).round(2).tolist()}
for x in (110, 300, 500, 700, 900, 1100, 1160):
    print(x, 'T %.1f B %.1f hw %.1f' % (np.polyval(cT, x), Bs[x - 100], WX(x)))
# spikes: columns where the raw top rises > 6 px over the fit -> local peaks
d = np.polyval(cT, xs) - T
peaks = [int(xs[i]) for i in range(2, len(xs) - 2) if d[i] > 6 and d[i] == d[max(0, i - 25):i + 25].max()]
prof['spikes'] = [[p, float(T[p - 100]), float(np.polyval(cT, p))] for p in peaks]
print('spikes', prof['spikes'])
# legs: side mask below the fitted belly (+3 px), components
below = np.zeros_like(fg)
for x in range(100, 1161):
    y0 = int(np.polyval(cB, x)) + 5
    below[y0:470, x] = fg[y0:470, x]
n, lab, st, _ = cv2.connectedComponentsWithStats(below.astype(np.uint8), 8)
PAL = {'white': (250, 248, 245), 'red': (220, 25, 35), 'gold': (240, 190, 50), 'cream': (200, 182, 140), 'red2': (160, 10, 20)}
def snap(x, y):
    c = im[int(y), int(x)][::-1].astype(int)
    return min(PAL, key=lambda k: sum((c - np.array(PAL[k])) ** 2))
legs = []
for i in range(1, n):
    if st[i][4] < 400: continue
    m = (lab == i).astype(np.uint8)
    cs, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    c = max(cs, key=cv2.contourArea)
    ap = cv2.approxPolyDP(c, 1.6, True)[:, 0, :].tolist()
    legs.append({'bbox': [int(v) for v in st[i][:4]], 'poly': ap, 'belly': float(np.polyval(cB, st[i][0] + st[i][2] / 2))})
    print('leg', st[i][:5], len(ap))
prof['legs'] = legs
# tail flame: side mask x < 112
fl = np.zeros_like(fg); fl[100:470, 0:112] = fg[100:470, 0:112]
cs, _ = cv2.findContours(fl.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
c = max(cs, key=cv2.contourArea)
prof['flame'] = cv2.approxPolyDP(c, 1.5, True)[:, 0, :].tolist()
print('flame pts', len(prof['flame']))
# colour sampler grid for legs (sheet colour snapped), every 2 px inside the leg boxes
cols = {}
for L in legs:
    x0, y0, w, h = L['bbox']
    for yy in range(y0, y0 + h, 2):
        for xx in range(x0, x0 + w, 2):
            if fg[yy, xx]: cols['%d,%d' % (xx, yy)] = snap(xx, yy)
prof['legcol'] = cols
gm = (g > r + 40) & (g > b + 10) & fg
gm[:, 1180:] = False; gm[:100] = False; gm[470:] = False
n2, lab2, st2, cen2 = cv2.connectedComponentsWithStats(gm.astype(np.uint8), 8)
prof['gems'] = sorted(int(cen2[i][0]) for i in range(1, n2) if st2[i][4] > 15)
print('gems', prof['gems'])
json.dump(prof, open(os.path.join(H, 'gate', 'profile_v5.json'), 'w'))
