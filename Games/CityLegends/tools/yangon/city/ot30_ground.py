"""ot30_ground.py: the game's own ground (4-stud heights of the last terrain build) against our drawn floor: which cells must be dug out"""
import glob, math, numpy as np
from ot30_kit import R, world


def heights():
    from hc30_kit import O
    import hc30_kit as K
    for f in glob.glob(R + "build/city_1to1/terrain_P*_state.npz"):
        z = np.load(f); o = z["origin"]; n = z["H"].shape; i, j = (K.O[0] - o[0]) / 4, (K.O[1] - o[1]) / 4
        if 0 <= i < n[0] and 0 <= j < n[1]: H = z["H"]; return lambda u, v: (lambda p: float(H[int(round((p[0] - o[0]) / 4)), int(round((p[2] - o[1]) / 4))]))(world((u, 0, v)))
    raise SystemExit("no terrain file here")


def cuts(area, low_at, floor, step=10.0, under=.9):
    """area: shapely shape in u v; low_at(u, v) = our surface there. -> rows (u0, u1, v0, v1, height) where the ground comes nearer than `under`"""
    from shapely.geometry import box
    H = heights(); out = []; a, b, c, d = area.bounds; worst = -99
    for i in np.arange(a, c, step):
        run = None
        for j in np.arange(b, d, step):
            q = box(i, j, min(i + step, c), min(j + step, d)); ok = False
            if area.contains(q.buffer(-.2)):
                P = [(u, v) for u in np.linspace(i, i + step, 3) for v in np.linspace(j, j + step, 3)]; low = min(low_at(*p) for p in P); g = max(H(*p) for p in P) - floor - low; worst = max(worst, g); ok = g > -under
            h = round(low - under - .5, 1) if ok else None
            if ok and run and run[4] == h: run[3] = q.bounds[3]
            elif ok:
                if run: out.append(run)
                run = [q.bounds[0], q.bounds[2], q.bounds[1], q.bounds[3], h]
            elif run: out.append(run); run = None
        if run: out.append(run)
    print("ground to dig:", len(out), "rows; highest ground over our floor %.1f" % worst); return [[round(v, 1) for v in r] for r in out]
