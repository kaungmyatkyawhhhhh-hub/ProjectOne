"""python seam_hand.py <work> <force.json>   two patches that no rule catches: the road that goes on keeps its surface (31 Dec 2026)"""
import json, os, sys
import numpy as np
import shapely
from seam_cut import halves
from seam_plan import KINDS, load
# patch, its height, from, to, the edges that are street mouths
HAND = [
    ([(24172.4, 31814), (24250, 31814), (24250.8, 31829.8), (24182.2, 31828.2), (24172.4, 31820.2)], 30.1, 'RC', 'R', [(1, 2), (3, 4), (4, 0)]),
    ([(31687.6, 30346.4), (31692, 30381), (31671, 30384), (31666.6, 30365.8)], 88.4, 'RC', 'RA', [(0, 1)]),
]


def main(work, force):
    T, K, C = load(work)
    G = shapely.polygons(T[:, :, [0, 2]])
    out, spots = {}, []
    for ring, y, a, b, mouths in HAND:
        reg = shapely.Polygon(ring).buffer(.1, join_style='mitre')
        a, b = KINDS.index(a), KINDS.index(b)
        for m in np.flatnonzero(shapely.intersects(G, reg) & (K == a) & (np.abs(T[:, :, 1].mean(1) - y) < 4)):
            ps = [T[m]]
            for i, j in mouths:
                p, q = np.array(ring[i], float), np.array(ring[j], float)
                w = (q - p) / np.hypot(*(q - p))
                ps = [h for t in ps for h, _ in halves(t, p, np.array([-w[1], w[0]]))]
            r = [(t, b if shapely.contains_xy(reg, *t.mean(0)[[0, 2]]) else a) for t in ps]
            if any(k == b for _, k in r):
                out[m] = r
        spots += [((np.array(ring[i]) + ring[j]) / 2).tolist() for i, j in mouths[:1]]
    keep = np.ones(len(T), bool)
    keep[list(out)] = False
    for c in {C[m] for m in out}:
        o = {}
        for k, name in enumerate(KINDS):
            v = [t for m, r in out.items() if C[m] == c for t, e in r if e == k]
            v = np.concatenate([T[(C == c) & keep & (K == k)]] + ([np.array(v)] if v else []))
            if len(v):
                o[name] = v
        np.savez(os.path.join(work, 'npz', c + '.npz'), **o)
    json.dump(spots, open(force, 'w'))
    print('hand patches', len(HAND), 'triangles', len(out))


if __name__ == '__main__':
    main(*sys.argv[1:])
