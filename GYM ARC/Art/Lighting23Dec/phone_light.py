"""phone_light.py (23 Dec 2026): is the room at the LOWEST graphics at least as bright as the same room at high graphics?
usage: phone_light.py masks.txt high_dir phone_dir [room ...]   (hall bench pro members vip; same camera spots, HUD hidden; exit 1 on FAIL)
floor: phone >= high - 0.01. warmth (red/blue) 1.05-1.40: neutral with a little warmth, not sandy (sandy was 1.76)
body.jpg in both dirs (same camera on the player): shirt + skin nearly white (>0.95) at most 2% and p95 <= high + 0.03"""
import sys, os, numpy as np
from PIL import Image
masks = {l.split("|")[0]: l.strip().split("|") for l in open(sys.argv[1]) if l.count("|") == 3}
hi, ph = sys.argv[2:4]; rooms = sys.argv[4:] or ["hall", "bench", "pro", "members", "vip"]; bad = 0
def load(p): return np.asarray(Image.open(p).convert("RGB")).astype(float) / 255
def med(im, n, want):
    _, c, r, s = masks[n]; c, r = int(c), int(r); H, W = im.shape[:2]; v = []
    for i, k in enumerate(s):
        if k in want:
            y, x = divmod(i, c); cy, cx = int((y + .5) * H / r), int((x + .5) * W / c)
            v.append(np.median(im[max(cy-3,0):cy+4, max(cx-3,0):cx+4].reshape(-1, 3), 0))
    return np.median(np.array(v), 0)
def say(ok, t):
    global bad; bad += not ok; return ("PASS " if ok else "FAIL ") + t
for n in rooms:
    a, b = load(f"{hi}/{n}.jpg"), load(f"{ph}/{n}.jpg"); f, g = med(a, n, "F"), med(b, n, "F"); w = g[0] / g[2]
    print(f"{n:8s}", say(g.mean() >= f.mean() - .01, f"floor {g.mean():.2f} (high {f.mean():.2f})"), "|", say(1.05 <= w <= 1.40, f"warmth {w:.2f}"),
          "|", f"wall {med(b, n, 'W').mean():.2f} (high {med(a, n, 'W').mean():.2f}) ceiling {med(b, n, 'C').mean():.2f} (high {med(a, n, 'C').mean():.2f})")
if os.path.exists(f"{hi}/body.jpg") and os.path.exists(f"{ph}/body.jpg"):
    q = []
    for d in (hi, ph):
        im = load(f"{d}/body.jpg"); H, W = im.shape[:2]; z = im[int(.42*H):int(.58*H), int(.32*W):int(.52*W)].mean(2); q.append((np.percentile(z, 95), 100 * (z > .95).mean()))
    print("body    ", say(q[1][0] <= q[0][0] + .03 and q[1][1] <= 2, f"p95 {q[1][0]:.2f} (high {q[0][0]:.2f}), nearly white {q[1][1]:.0f}%"))
print("PHONELIGHT", "FAIL" if bad else "PASS", bad); sys.exit(bool(bad))
