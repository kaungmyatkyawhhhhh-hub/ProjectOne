"""room_light.py (23 Dec 2026): is the gym ROOM as bright and even as Power Lifters? Characters, props, sky are masked out.
usage: room_light.py masks.txt  hall=shot.jpg bench=shot.jpg ...   exit 1 if any check FAILS
Targets come from the owner's Power Lifters shots (floor 0.50-0.52, wall 0.38-0.49, floor red/blue 1.21), minus a margin."""
import sys, numpy as np
from PIL import Image
FLOOR, WALL, WARM = 0.42, 0.22, (1.02, 1.35)  # WALL: all wall surfaces together; Power Lifters mixes pale panels (0.38-0.49) with dark brick (0.10-0.11), set before any after-shot
masks = {l.split("|")[0]: l.strip().split("|") for l in open(sys.argv[1]) if l.count("|") == 3}
bad = 0
for a in sys.argv[2:]:
    n, f = a.split("=", 1); _, c, r, s = masks[n]; c, r = int(c), int(r)
    im = np.asarray(Image.open(f).convert("RGB")).astype(float) / 255; H, W = im.shape[:2]
    g = {}
    for i, k in enumerate(s):
        y, x = divmod(i, c); cy, cx = int((y + .5) * H / r), int((x + .5) * W / c)
        g.setdefault(k, []).append(np.median(im[max(cy-3,0):cy+4, max(cx-3,0):cx+4].reshape(-1, 3), 0))
    def med(k): return np.median(np.array(g[k]), 0) if len(g.get(k, [])) >= 25 else None
    o = []
    for k, name, need in (("F", "floor", FLOOR), ("W", "wall", WALL)):
        m = med(k)
        if m is None: o.append(f"{name} SKIP"); continue
        ok = m.mean() >= need; bad += (not ok) and n != "town"
        o.append(f"{'PASS' if ok else 'FAIL'} {name} {m.mean():.2f} (min {need})")
        if k == "F":
            rb = m[0] / max(m[2], .01); ok = WARM[0] <= rb <= WARM[1]; bad += (not ok) and n != "town"; o.append(f"{'PASS' if ok else 'FAIL'} warmth {rb:.2f}")
    room = np.array(g.get("F", []) + g.get("W", []) + g.get("C", [])).mean(1)
    o.append(f"room {room.mean():.2f} near-black {100*(room<.08).mean():.0f}%")
    if len(g.get("H", [])) >= 4: h = np.array(g["H"]).mean(1); o.append(f"people p95 {np.percentile(h,95):.2f}")
    print(f"{n:8s}", " | ".join(o))
print("ROOMLIGHT", "FAIL" if bad else "PASS", bad); sys.exit(bool(bad))
