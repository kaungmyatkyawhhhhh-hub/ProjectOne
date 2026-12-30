"""shwedagon30.py (31 Dec 2026): Shwedagon's SOUTH gate for the road: carved porch, tower of tiers, two lions, forecourt, covered stair up the hill.
    python shwedagon30.py            -> imports/sync/landmarks/sg30/new.glb + build/famous30/shwedagon/place.json
Metres in the frame of the stair's foot: e right for a driver who looks at the gate, d towards the road, y up from the forecourt floor.
Sizes come from five photos solved together (build/famous30/shwedagon/work/cams.py). Pieces: holy_kit30.py, holy_lion30.py; more: sg30_stair.py, sg30_yard.py"""
import json, os, subprocess, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from holy_kit30 import *  # noqa: E402,F403
import holy_lion30  # noqa: E402
from glb import write_glb, check_glb  # noqa: E402
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")); B = ROOT + "/build/famous30/shwedagon/"; GLB = ROOT + "/imports/sync/landmarks/sg30/new.glb"
FLOOR = 110.15; O = (33314.9, FLOOR, 38058.8); OUT = (.2656, .9641); LION_E = 7.34
TIERS = [(3.3, 9.6, .50, 2.3), (2.6, 11.65, .44, 1.88), (2.1, 13.1, .40, 1.5), (1.72, 14.35, .34, 1.22), (1.42, 15.4, .30, 1.02), (1.18, 16.4, .26, .84), (1.0, 17.25, .23, .70), (.84, 18.0, .20, .56)]


def porch(k, f):
    k.to("GAT")
    for sg in (1, -1):                              # three stepped gable boards on each side
        arm(k, f, sg, (0, 6.74), (2.5, 4.85), 6.8, .55, -1.0, side_eave=.42); arm(k, f, sg, (.55, 5.28), (4.0, 3.15), 7.25, .52, .6, side_eave=.42); arm(k, f, sg, (1.75, 3.62), (4.95, 1.45), 7.7, .5, 3.6, end=1.1, side_eave=.40)
        arm(k, f, sg, (0, 8.55), (1.5, 7.45), 1.95, .46, -2.6); arm(k, f, sg, (.2, 8.0), (2.3, 6.1), 1.5, .5, -2.6, side_eave=.36)      # the second gable, behind
        for i, d in enumerate((6.1, 3.4, .7, -2.0, -4.7)): pillar(k, f, sg * 1.96, d, 0 if d > 0 else floor_at(d), 3.0 if i == 0 else 4.4, .27, .25)
        for d in (3.2, .3, -2.6, -5.2): pillar(k, f, sg * 3.75, d, 0, 4.7, .24, .25)
        half = cut("lace", .5, .5 if sg > 0 else 0); a, b = sorted((sg * 2.24, sg * 4.35)); front(k, f, a, b, 6.5, 1.95, 3.05, half, cutout=True)
        side(k, f, sg * 3.75, -5.2, 3.2, 3.55, 4.65, cut("lace", 2), sg > 0, True)                       # carved wood along the hall's sides
        side(k, f, sg * 3.62, -5.2, -.05, 4.3, 6.35, row("wood", 5.2, 1.0), sg > 0)
    top = lambda e: 6.74 - e * .756
    uv = lambda e, y: (e * .16 + .5, (ROWS["plank"][0] + 62 - (y - 3.45) * 18) / N)      # upright boards in the pediment
    for P in ([(-2.4, top(2.4)), (2.4, top(2.4)), (0, 6.72)], [(-3.5, 3.45), (0, 3.45), (-2.4, top(2.4))], [(0, 3.45), (3.5, 3.45), (2.4, top(2.4))], [(0, 3.45), (2.4, top(2.4)), (-2.4, top(2.4))]): k.face(f, [(e, 6.45, y) for e, y in P], (0, 1, 0), [uv(*p) for p in P])
    for a, b, y in ((-2.4, 2.4, top(2.4) - .08), (-3.2, 3.2, 3.52)): box(k, f, a, b, 6.46, 6.56, y, y + .14, "bead", "fbt")
    box(k, f, -1.66, 1.66, 6.32, 6.60, 2.62, 3.5, "maroon", "bt"); front(k, f, -1.66, 1.66, 6.60, 2.62, 3.5, board()); front(k, f, -1.68, 1.68, 6.40, 1.62, 2.66, cut("lace"), cutout=True)
    front(k, f, -.62, .62, 6.62, 4.95, 6.35, cut("niche"), cutout=True); front(k, f, -.26, .26, 6.68, 4.85, 5.95, cut("anti"), cutout=True); box(k, f, -.42, .42, 6.46, 6.84, 4.74, 4.9, "plain", "flrtb")
    level(k, f, -3.62, 3.62, -5.6, -.05, 4.38, row("plank", 7.2, 6.0), False); front(k, f, -3.6, 3.6, -.05, 4.38, 6.35, row("wood", 7.2, 1)); post(k, f, 0, 6.72, 7.0, 2.1, .17); post(k, f, 0, 1.85, 8.75, 1.8, .14)
    front(k, f, -1.4, 1.4, 1.72, 7.0, 8.6, row("wood", 2.8, 1))


def hall(k, f):
    """the two crossing roofs under the tower"""
    k.to("GAT")
    eave(k, f, -5.15, 5.15, -5.7, .05, 6.3, .44, (-4.0, 4.0, -4.7, -.95), 7.55); eave(k, f, -4.75, 4.75, -5.3, -.35, 8.15, .40, (-2.6, 2.6, -5.1, -.55), 9.5)
    for sg in (1, -1): side(k, f, sg * 4.0, -4.7, -.95, 7.5, 8.2, row("wood", 3.75, .7), sg > 0); gable(k, f.turned(1 if sg > 0 else 3, sg * 0, -2.8), 1.5, 8.55, 1.5, 5.0, .36, 2.4)
    front(k, f, -4.0, 4.0, -.95, 7.5, 8.2, row("wood", 8, .7)); front(k, f, -4.0, 4.0, -4.7, 7.5, 8.2, row("wood", 8, .7), True)


def floor_at(d):
    """height of the old stair (its ramps stay), metres over the forecourt; d is negative up the hill"""
    x = -d; return next((l for a, b, l in STEPS if a - 1e-6 <= x <= b + 1e-6), 0 if x < 1 else STEPS_TOP)


_s = json.load(open(B + "work/steps.json")); STEPS = sorted(_s["steps"]); STEPS_TOP = max(s[2] for s in STEPS); LEN = _s["L"]


def shade(M, f):
    """soft shadow in the corners, worked out once in Blender and kept in the corner colours"""
    names = [n for n in M]; T = np.concatenate([np.array(M[n].P).reshape(-1, 3, 3) for n in names]); L = []
    for sg in (1, -1): m = Mesh(); holy_lion30.put(m, f.turned(0, sg * LION_E)); L.append(np.array(m.P).reshape(-1, 3, 3))
    A = (np.concatenate([T] + L) - np.array(O)); g = np.array([[[-900, -7.2, -900], [900, -7.2, 900], [900, -7.2, -900]], [[-900, -7.2, -900], [-900, -7.2, 900], [900, -7.2, 900]]]); w = B + "work/"
    np.savez(w + "ao_in.npz", T=np.concatenate([A, g]) + [0, 7.2, 0]); subprocess.run([holy_lion30.BL, "-b", "-P", os.path.join(os.path.dirname(os.path.abspath(__file__)), "ch30_ao.py"), "--", w + "ao_in.npz", w + "ao.npy"], check=True, capture_output=True)
    a = np.load(w + "ao.npy").reshape(-1); i = 0
    for n in names:
        q = len(M[n].P); v = np.clip(a[i:i + q] * 1.12, 0, 1); lo = .44; v = lo + (1 - lo) * v if n[-1] not in "GC" else np.ones(q); M[n].C = [tuple([int(255 * x)] * 3) + tuple(c[3:]) for x, c in zip(v, M[n].C)]; i += q


def build():
    import sg30_stair, sg30_yard
    k = Kit(); f = Frame(O, OUT); porch(k, f); hall(k, f); t = f.turned(0, 0, -2.8); tower(k, t, TIERS); spire(k, t, 18.42, .62, 7.58); sg30_stair.build(k, f); sg30_yard.build(k, f)
    return k.M, f


if __name__ == "__main__":
    M, f = build(); M = {n: M[n] for n in sorted(M)}
    if "fast" not in sys.argv: shade(M, f)
    lion = Mesh(); holy_lion30.put(lion, f.turned(0, LION_E)); parts = [("SG30_" + n, m) for n, m in M.items()] + [("SG30_LION", lion)]; os.makedirs(os.path.dirname(GLB), exist_ok=True)
    info = write_glb(GLB, parts, "shwedagon30.py"); check_glb(GLB, info); new = [dict(n=n, c=[round(v, 3) for v in i["centre"]], s=[round(v, 3) for v in i["size"]], tris=i["tris"]) for n, i in info.items()]
    c = np.array(info["SG30_LION"]["centre"]) - f.E * 2 * LION_E * 3; new[-1]["also"] = [[round(float(v), 3) for v in c]]
    for p in new: print(p["n"], p["tris"], p["s"])
    n = sum(p["tris"] * (1 + len(p.get("also", []))) for p in new); print("placed triangles", n, "meshes", len(new) + 1)
    p = B + "place.json"; d = json.load(open(p)) if os.path.exists(p) else {}; d.update(origin=list(O), out=list(OUT), new=new, triangles_placed=n); json.dump(d, open(p, "w"), indent=1)
