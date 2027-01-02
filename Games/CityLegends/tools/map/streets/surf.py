"""surf.py: what lies under a point of the game: R = carriageway, P = pavement, kerb or median. From the last dump of the place's own invisible road
boxes (build/swarm31/floor/data/after_r3b.npz, 1 Jan 2027)."""
import os, numpy as np, shapely
from shapely.strtree import STRtree
ROOT = os.path.dirname(os.path.abspath(__file__))
while not os.path.isdir(ROOT + "/src/client"): ROOT = os.path.dirname(ROOT)
z = np.load(ROOT + "/build/swarm31/floor/data/after_r3b.npz", allow_pickle=True)
P, K = z["P"], z["K"].astype(str)
up = P[:, 6:9]; ok = up[:, 1] > .5
P, K = P[ok], K[ok]; c, r, u, s = P[:, :3], P[:, 3:6], P[:, 6:9], P[:, 9:12]; k = np.cross(r, u)
top = c + u * s[:, 1:2] / 2
q = np.stack([top + r * s[:, :1] * a / 2 + k * s[:, 2:3] * b / 2 for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], 1)[:, :, [0, 2]]
TREE = STRtree(shapely.polygons(q))
isR = (K == "R") | (K == "D")
def look(p, lo=2.5, hi=2.5):
    """p (n, 3) -> height of the highest R box and of the highest P box within lo under .. hi over each point (-inf = none)"""
    p = np.asarray(p, float); R, Q = np.full(len(p), -np.inf), np.full(len(p), -np.inf)
    i, b = TREE.query(shapely.points(p[:, [0, 2]]), predicate="intersects")
    y = top[b, 1] - ((p[i, 0] - top[b, 0]) * u[b, 0] + (p[i, 2] - top[b, 2]) * u[b, 2]) / u[b, 1]
    g = (y > p[i, 1] - lo) & np.where(isR[b], y < p[i, 1] + hi, y - s[b, 1] < p[i, 1] + hi - 1);  # (a wall counts by its foot)
    i, b, y = i[g], b[g], y[g]; m = isR[b]
    np.maximum.at(R, i[m], y[m]); np.maximum.at(Q, i[~m], y[~m])
    return R, Q
def road(p, lo=2.5, hi=2.5, step=.35):
    """True where a car can roll: carriageway there and no kerb standing over it"""
    R, Q = look(p, lo, hi); return (R > -1e9) & (Q < R + step)
