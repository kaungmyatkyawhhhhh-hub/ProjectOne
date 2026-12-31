"""ss31_geo.py (31 Dec 2026): Shwedagon's west, north and east stairs: where they stand and how high every floor is.
Metres in the frame of the old stair foot: e right for somebody who looks at the gate from the street, d towards the street, y over the hall floor.
Heights were worked out so that the lowest step meets the pavement of the game (numbers: build/swarm31/shwedagon/work/ctx.py)."""
import math
import numpy as np
from holy_kit30 import Frame, Kit, Mesh, S, golden
AX = (33065.661, 37182.889); TOP = 174.0; _C, _S = math.cos(math.radians(17)), math.sin(math.radians(17)); RISE = 1 / 6
_w = lambda E, N: np.array([AX[0] + 3 * (E * _C - N * _S), AX[1] - 3 * (E * _S + N * _C)])
# top and foot of the old stair (OpenStreetMap), hall floor in studs, half width of the walk, of the outer walls, stretches: (d from, d to, floor from, floor to in studs, number of roofs)
SIDE = dict(
    E=dict(top=(110.8, -8.3), foot=(312.9, -26.7), y=89.0, IN=5.6, WALL=8.4, runs=[(-21.0, -70.0, 89.0, 118.6, 5), (-96.0, -202.94, 118.8, TOP, 8)]),
    W=dict(top=(-100.3, 3.8), foot=(-287.1, 11.8), y=107.6, IN=4.0, WALL=6.1, runs=[(-18.0, -186.97, 107.6, TOP, 9)]),
    N=dict(top=(18.4, 175.3), foot=(31.4, 278.7), y=107.0, IN=6.0, WALL=9.15, runs=[(-10.0, -104.21, 107.0, TOP, 7)]))


class Place:
    def __init__(s, k):
        c = SIDE[k]; s.k = k; s.__dict__.update(c); a, b = _w(*c["top"]), _w(*c["foot"]); o = b - a; s.L = float(np.linalg.norm(o)) / 3; s.out = o / np.linalg.norm(o)
        s.O = (float(b[0]), c["y"], float(b[1])); s.f = Frame(s.O, s.out); s.secs, s.steps = [], [(-99.0, -c["runs"][0][0], 0.0)]
        for d1, d0, ya, yb, n in c["runs"]:
            N = round((yb - ya) / 3 / RISE); r = (yb - ya) / 3 / N; cut = np.linspace(d1, d0, n + 1); done = 0; y0 = (ya - s.y) / 3; run = []
            for i in range(n):
                k_ = round(N * (i + 1) / n) - done; x = -cut[i] + .5; t = min(.36, (abs(cut[i] - cut[i + 1]) - 1.2) / k_); s.steps.append((-cut[i], x, y0 + done * r))
                for j in range(k_): s.steps.append((x + t * j, x + t * (j + 1) if j < k_ - 1 else -cut[i + 1], y0 + (done + j + 1) * r))
                done += k_; run.append((cut[i], cut[i + 1], y0 + (done - k_) * r, y0 + done * r))
            s.secs.append(run)
        s.nsteps = len(s.steps) - 1

    def floor(s, d):
        """floor of the walk in metres over the hall floor (d negative up the hill); None in the street between the two parts of the east stair"""
        x = -d
        for a, b, l in s.steps:
            if a - 1e-6 <= x <= b + 1e-6: return l
        return None

    def xz(s, e, d): p = s.f.P(e, d, 0); return float(p[0]), float(p[2])


class Tint(Kit):
    """a Kit that can colour: k.tint = (1, .93, .8) goes into the corner colours of plain faces; k.mute = (.6, .3, .25) turns carved GOLD into painted wood
    (goes to the plain mesh, because a SurfaceAppearance hides corner colours)"""
    def __init__(s): super().__init__(); s.tint, s.mute, s.joinC = (1, 1, 1), None, False
    def tri(s, P, n, uv, cutout=False):
        P = [np.array(p, float) for p in P]; uv = list(uv); x = np.cross(P[1] - P[0], P[2] - P[0])
        if x @ x < 1e-9: return
        if x @ n < 0: P.reverse(); uv.reverse()
        g = not cutout and golden(uv); t = (1, 1, 1) if cutout or (g and not s.mute) else s.mute if g else s.tint
        nm = s.name if cutout else s.name.replace("GAU", "GAT")      # GAU = cards that keep their own colour (gold, white)
        if s.joinC and cutout: nm = "GAT"
        s.M.setdefault(nm + ("C" if cutout else "G" if g and not s.mute else ""), Mesh()).tri(*[tuple(map(float, p)) for p in P], *[tuple(map(float, q)) for q in uv], tuple(255 * v for v in t))


if __name__ == "__main__":
    for k in "EWN":
        p = Place(k); print(k, "foot", [round(v, 1) for v in p.O], "out", p.out.round(4), "L %.1f" % p.L, "steps", p.nsteps, "roofs", [len(r) for r in p.secs], "top %.2f" % (p.O[1] + p.steps[-1][2] * 3), "steep", max((b[2] - a[2]) / max(.01, a[1] - a[0]) for a, b in zip(p.steps, p.steps[1:]) if abs(b[0] - a[1]) < .01))
