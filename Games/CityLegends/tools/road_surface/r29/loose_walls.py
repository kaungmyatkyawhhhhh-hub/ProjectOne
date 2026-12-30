"""python loose_walls.py <work> <nr,nr..>   takes the ends of old kerb walls out that batch c1 left standing on the new road (31 Dec 2026)
Every wall ring_draw.py makes ends at the edge of its circle; so a wall that crosses the edge is an old one and its inner part goes."""
import os, sys
import numpy as np
import shapely
from shapely.geometry import Point
from kit import cut_wall
from ring import RB1, RBS, REACH, SMALL


def main(work, nrs):
    cells = set()
    for n in nrs:
        x, z, ri, ro, _ = RBS[n]
        D = Point(RB1['c']).buffer(RB1['R'], quad_segs=16) if n == 1 else Point(x, z).buffer(ro + 1.0 + REACH.get(n, 58 if ro < SMALL else 172), quad_segs=16)
        b, gone = D.bounds, 0.0
        for c in ['%dx%d' % (i, k) for i in range(int(b[0] // 1536), int(b[2] // 1536) + 1) for k in range(int(b[1] // 1536), int(b[3] // 1536) + 1)]:
            for part in ('kp', 'mg'):
                f = os.path.join(work, part, c + '.npz')
                if not os.path.exists(f):
                    continue
                v = np.load(f)
                o, ch = {k: v[k] for k in v.files}, False
                for k, T in o.items():
                    if not len(T):
                        continue
                    m = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
                    up = np.abs(m[:, 1]) < .02 * np.linalg.norm(m, axis=1)
                    hit = np.flatnonzero(up & shapely.intersects(D.exterior, shapely.box(*T[:, :, [0, 2]].min(1).T, *T[:, :, [0, 2]].max(1).T)))
                    drop, add = [], []
                    for i in hit:
                        t = T[i]
                        a = t[:, [0, 2]]
                        p, q = max(((0, 1), (1, 2), (0, 2)), key=lambda e: np.hypot(*(a[e[0]] - a[e[1]])))
                        w = cut_wall(t, m[i], a[p], a[q], D)
                        ins = [e for e, s in w if s]
                        if not ins or len(w) < 2:
                            continue
                        lot = max(np.ptp(e[:, 0]) + np.ptp(e[:, 2]) for e in ins)
                        if lot < .3:
                            continue
                        gone += lot / 2
                        drop.append(i)
                        add += [e for e, s in w if not s]
                    if drop:
                        o[k], ch = np.concatenate([np.delete(T, drop, 0)] + ([np.array(add)] if add else [])), True
                if ch:
                    np.savez(f, **o)
                    cells.add(c)
        print(n, 'studs of old wall out, about', round(gone))
    print(','.join(sorted(cells)))


if __name__ == '__main__':
    main(sys.argv[1], [int(v) for v in sys.argv[2].split(',')])
