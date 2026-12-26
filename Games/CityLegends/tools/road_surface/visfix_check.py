"""Which old patch plates (Roads.VisibleFix_*, visfix.txt) does the new road make needless? (26 Dec 2026)
    python visfix_check.py <work dir>   -> per plate the share of it with new road within 0.6 of its top; prints the ones under 97%"""
import os, sys
import numpy as np
import shapely
import road_drape
W = sys.argv[1]
road_drape.init(W)
cache = {}
low, n = [], 0
for l in open(os.path.join(W, 'visfix.txt')):
    x, y, z, sx, sy, sz, lx, ly, lz = map(float, l.split())
    n += 1
    f = np.array([lx, lz]) / np.hypot(lx, lz)
    r = np.array([-f[1], f[0]])
    a, b = np.meshgrid(np.linspace(-.48, .48, 9) * sx, np.linspace(-.48, .48, max(5, int(sz // 4))) * sz)
    p = np.array([x, z]) + a.reshape(-1, 1) * r + b.reshape(-1, 1) * f
    h = y + sy / 2 + b.reshape(-1) * ly
    ok = np.zeros(len(p), bool)
    for c in {(int(q[0] // 1536), int(q[1] // 1536)) for q in p}:
        if c not in cache:
            cache[c] = road_drape.Road(road_drape.new_road(*c))
        v = cache[c].at(np.stack([p[:, 0], h + road_drape.PAINT, p[:, 1]], 1))
        ok |= np.abs(v - h) < 0.6
    if ok.mean() < 0.97:
        low.append((round(float(ok.mean()), 2), round(x), round(y), round(z), sx, sz))
print(n, 'plates;', len(low), 'not fully on the new road:', sorted(low))
