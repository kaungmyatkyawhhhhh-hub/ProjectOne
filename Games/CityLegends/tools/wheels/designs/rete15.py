"""lambrini_lp750, the hero car: 20 / 21 inch centre-lock mesh. Fifteen slim stems climb out of a deep hub, lie flat from
0.46 on, fork at 0.6, and every arm meets its neighbour's at the rim. Gloss black, bronze nut with 20 teeth, blank dark cap.
Traced from commons.wikimedia.org File:Lamborghini_Aventador_LP750-4_SV_IMG_9103_(cropped).jpg (front wheel; the rear one
is the same drawing), 15 stems counted on both wheels and on File:Yellow_Lamborghini_-_Montecarlo_03.jpg."""

import math

import numpy as np
import wheelkit as wk
from wheelkit import disc, ring

INFO = dict(
    name="Rete15",
    cars=["lambrini_lp750"],
    repeats=15,
    spokes=15,
    bolts=0,  # centre lock
    machined=False,
    lip="none",
    turn=94,
    tyre_front=(0.255, 0.661, 0.82),  # 255/30 R20: the rim's edge is 543 mm; measured on the photo 0.82
    tyre_rear=(0.355, 0.711, 0.80),  # 355/25 R21: 568 mm
    deep=0.05,
    paint=((21, 21, 23), 0.25, 0.27),
    cap_rgb=(30, 29, 29),
    bolt_rgb=(186, 136, 66),
    barrel_rgb=(24, 24, 26),
    caliper_rgb=(226, 164, 10),
    photo="Rete15",
    tol=0.0012,
)


def build(w):
    # (depth read along seven stems of the photo: flat outside, then a steep fall into the hub)
    w.bowl([(0.12, 0.130), (0.20, 0.122), (0.25, 0.101), (0.30, 0.079), (0.35, 0.055), (0.40, 0.034), (0.45, 0.019), (0.51, 0.014), (0.90, 0.012), (0.955, 0.008), (1.0, 0.0)])
    stem = w.bar([(0.15, 0, 0.039), (0.45, 0, 0.039), (0.545, 0, 0.044)])
    arm = w.bar([(0.545, 0.005, 0.034), (0.585, 0.0185, 0.029), (0.62, 0.0325, 0.0248), (0.93, 0.160, 0.0248)], mirror=True)
    heel = w.bar([(0.597, -0.012, 0.036), (0.597, 0.012, 0.036)]) | w.bar([(0.545, 0, 0.036), (0.597, 0, 0.036)])  # the fork's inner corner is blunt
    # where two neighbours' arms meet, a small web closes the long window just before the rim
    web = w.bar([(0.943, -0.03, 0.034), (0.943, 0.03, 0.034)], turn=w.turn + 12)
    net = stem.join(arm, 0.010).join(heel, 0.004).join(web, 0.012).join(disc(0.209), 0.022).join(ring(0.959, 1.0), 0.016)
    w.layer(net, edge=0.0065, wall=lambda r: 0.155 - 0.09 * r, draft=0.10)
    w.centre_lock(r=0.188, teeth=20, height=0.085)  # (sets where the cap lies; the nut itself is drawn below, the kit's has no flange)
    w.cap(r=0.099, height=0.0, dome=0.006, ring=True)
    own_nut(w)
    finish(w, back=0.007)


def own_nut(w):
    """the bronze nut (no valve: it would turn bronze too): a flat flange, on it a crown of 20 square teeth that lean in to a narrow front ring"""
    import sys

    lib = sys.modules.get("__main__")
    if not hasattr(lib, "nuts_piece"):
        return  # (only the drawing is wanted)

    def fill(bm):
        n, X = 20, 1 / w.sx
        x0 = float(w.bowl_x(0.15))  # the hub's front
        an = [(i + d) / n * math.tau for i in range(n) for d in (-0.25, 0.25, 0.33, 0.67)]
        # x (rim radii in front of the hub), radius of the teeth, radius of the gaps
        prof = [(-0.02, 0.189, 0.189), (0.006, 0.189, 0.189), (0.010, 0.185, 0.185), (0.010, 0.162, 0.162), (0.011, 0.159, 0.122), (0.036, 0.153, 0.119), (0.046, 0.141, 0.1175), (0.053, 0.119, 0.1165), (0.053, 0.105, 0.105), (0.044, 0.1, 0.1)]
        lib.lathe(bm, [(x0 + x * X, r) for x, r, _ in prof], 0, angles=an, radius=lambda k, i, r: prof[k][1 if i % 4 < 2 else 2])

    w.own_nut = fill
    if not hasattr(lib, "kit_nuts_piece"):
        lib.kit_nuts_piece = lib.nuts_piece
        lib.nuts_piece = lambda w, info: w.own_nut if hasattr(w, "own_nut") else lib.kit_nuts_piece(w, info)


# ------------------------------------------------------------------ a cleaner finish of the kit's mesh, for my other designs
# too (from designs.rete15 import Tuck, finish). It works only on a wheel that asks for it; the kit itself stays as it is.
class Tuck(wk.Shape):
    """a front piece the later layers run straight into: where the kit cuts them off under it they get no rounded edge (the cut's
    field is four times steeper, the rounding ends out of sight; steeper still and the line turns into a staircase), so no seams and no specks. Reaching further under it would be
    wrong: both pieces have the same place in the picture, the hidden part would paint its dark shade on the front piece"""

    def __init__(self, shape):
        super().__init__(getattr(shape, "fn", shape))

    def grow(self, d):
        return wk.Shape(lambda y, z: 4 * (self(y, z) - d)) if d == -0.004 else super().grow(d)

    def __or__(self, o):
        return Tuck(super().__or__(o))


def finish(w, circle=90, back=0.0):
    """circle: every round line near the rim gets this many points at the same angles, and the inner line of a rounded edge
    gets its points opposite those of the outline: the highlight runs on without steps. back: a rounded back edge that wide"""
    w.finish = (circle, back)
    if not hasattr(wk, "plain_build_face"):
        wk.plain_build_face = wk.build_face
        wk.build_face = _build_face


def _build_face(w, tol=0.0016, strips=None):
    if not hasattr(w, "finish"):
        return wk.plain_build_face(w, tol, strips)
    circle, back = w.finish
    thin, walls = wk.thin_out, wk._walls
    outline = []

    def thin_out(P, tl):
        r = np.hypot(P[:, 0], P[:, 1])
        if np.ptp(r) < 1e-3 and r.mean() > 0.5:
            a = np.arctan2(P[:, 1], P[:, 0])
            want = math.radians(w.turn) + np.arange(circle) / circle * math.tau
            if r.mean() > 0.985:  # (the rim's own edge: the corners of the tyre's lip, or the two cut each other into dashes)
                want = ((np.arange(40)[:, None] + np.array([0, 0.11, 0.555])) / 40 * math.tau).ravel()
            keep = np.unique(np.abs((a[None] - want[:, None] + math.pi) % math.tau - math.pi).argmin(1))
        else:
            keep = thin(P, tl)
            if abs(tl - tol * 1.2) < 1e-9 and outline:  # the inner line of a rounded edge
                reach = 2.2 * max(la.edge for la in w.layers)
                Q, A = np.vstack(outline)[:, :2].astype(np.float32), P[:, :2].astype(np.float32)
                Q = Q[((Q > A.min(0) - reach) & (Q < A.max(0) + reach)).all(1)]
                at = []
                for q in np.array_split(Q, len(Q) // 40 + 1):  # (a few at a time: all at once needs half a gigabyte)
                    gap = np.hypot(q[:, None, 0] - A[None, :, 0], q[:, None, 1] - A[None, :, 1])
                    at.append(gap.argmin(1)[gap.min(1) < reach] if len(q) else np.zeros(0, int))
                at = np.concatenate(at)
                rough = thin(P, tl * 1.6)
                pick = sorted(set(at.tolist()))
                far = [k for k in rough if not pick or np.linalg.norm(P[pick, :2] - P[k, :2], axis=1).min() > 0.012]
                every = sorted(set(pick) | set(far))
                keep = [every[0]] if every else []
                for k in every[1:]:
                    if np.linalg.norm(P[k, :2] - P[keep[-1], :2]) > 0.0015:
                        keep.append(k)
                keep = np.array(keep if len(keep) >= 3 else thin(P, tl))
        if tl == tol:
            outline.append(P[keep])
        return keep

    def rounded(w, mesh, loops):
        class Catch:
            @staticmethod
            def add(P, T, N, UV):
                P, T, N, UV = np.array(P), np.asarray(T), np.asarray(N), np.asarray(UV)
                m = len(P) // 2
                nv = np.zeros((2 * m, 3))
                np.add.at(nv, T.ravel(), N.reshape(-1, 3))
                nv = nv[m:, 1:]
                nv /= np.linalg.norm(nv, axis=1, keepdims=True) + 1e-12
                r = np.hypot(P[m:, 1], P[m:, 2])
                k = np.clip((r - 0.22) / 0.06, 0, 1) * np.clip((0.95 - r) / 0.03, 0, 1) * back
                low = P[m:].copy()
                P[m:, 0] += k / w.sx
                mesh.add(P, T, N, UV)
                low[:, 1:] -= nv * k[:, None]
                j = (np.arange(m) + 1) % m
                use = np.nonzero(np.maximum(k, k[j]) > 1e-4)[0]
                if not len(use):
                    return
                up = np.column_stack([np.full(m, 0.05), nv])
                dn = np.column_stack([np.full(m, -0.9), nv * 0.45])
                R = np.vstack([P[m:], low])
                NN = np.vstack([up, dn])
                NN /= np.linalg.norm(NN, axis=1, keepdims=True)
                tri = np.array([t for i in use for t in ((i, j[i], j[i] + m), (i, j[i] + m, i + m))])
                fn = np.cross(R[tri[:, 1]] - R[tri[:, 0]], R[tri[:, 2]] - R[tri[:, 0]])
                bad = (fn * NN[tri].mean(1)).sum(1) < 0
                tri[bad] = tri[bad][:, ::-1]
                v = UV.reshape(-1, 2)
                uv = np.zeros((2 * m, 2))
                uv[T.ravel()] = v  # (the back edge takes the shade of the wall's lower end)
                mesh.add(R, tri, NN[tri], np.vstack([uv[m:], uv[m:]])[tri])

        walls(w, Catch if back else mesh, loops)

    wk.thin_out, wk._walls = thin_out, rounded
    try:
        return wk.plain_build_face(w, tol, strips)
    finally:
        wk.thin_out, wk._walls = thin, walls
