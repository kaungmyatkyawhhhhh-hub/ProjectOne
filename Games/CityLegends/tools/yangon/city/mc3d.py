"""mc3d.py: Myanmar Centre in real 3D geometry (owner, 2026-11-14: "make myanmar plaza 3d, not with textures and decals,
make interior of myanmar plaza too"), from layout_fit.json (landmark_mc_fit.py) and the 3D letters (text3d_blend.py).

    python mc3d.py [y0] [--plane a,b,c]  -> imports/sync/landmarks/mc3d*.glb, build/landmarks/myanmar_centre/mc3d_*.json

Exterior: protruding spandrel bands, recessed glass, real mullion fins, solid crowns, the corner front (screen wall,
entrance canopy, the tilted roof canopy on V struts), the west entrance with standing 3D letters, the dome skylight, the
Melia (C and its terraced D wing), The Lake Suites (balconies), the plinth with bent 3D letters, paving, lamps.
Interior (walkable): five floors round the oval atrium under the skylight, marble floors with ceilings, glass
balustrades, bridges across the atrium on floors 1-3, four escalators zig-zagging up, shop units with glass fronts,
sign bands and partitions, the two entrances (Kabar Aye Pagoda Road and the corner plaza).
Outputs: the meshes (material groups, geom3d / landmark_glb3d), mc3d_collide.txt (YangonBuildingMeshes.collide data),
mc3d_boards.json (picture screens / ad boards, made as parts with SurfaceGui pictures in Studio), mc3d_lights.json.
"""
import json
import math
import os
import sys

from shapely.geometry import Polygon, Point, LineString, box as sbox
from shapely.ops import unary_union

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from geom3d import Geo, ccw, offset_poly, outward, ellipse, raster_boxes, _keep_spans  # noqa: E402
import landmark_glb3d as LG  # noqa: E402

ROOT = os.path.join(HERE, "..", "..", "..", "build", "landmarks", "myanmar_centre")
import geo as GEO  # noqa: E402
# 1:1 (2026-11-16, YANGON_SCALE=1to1): the real layout (p1_refit_layout.py) built through onetoone.py: across x 1.875,
# up the mall 16.5 / 15 studs a floor (5.5 / 5.0 m), towers and the Melia 11.25 (3.75 m); fit-outs stay player scale
ONE = GEO.ONE_TO_ONE
LAY = json.load(open(os.path.join(ROOT, "layout_fit_1to1.json" if ONE else "layout_fit.json")))
LET = json.load(open(os.path.join(HERE, "..", "..", "..", "build", "landmarks", "text3d.json")))
FLOOR = 9.0
SKIRT = -4.0
POD_Z = [0.0, 14.0, 26.0, 38.0, 50.0]  # the mall floors; the roof at 62 + a 4-stud parapet
POD_H = [14.0, 12.0, 12.0, 12.0, 12.0]
POD_TOP = 66.0

if ONE:
    import onetoone as X1  # noqa: E402
    g = X1.XGeo(X1.zmap_factory(14.0, 16.5, 1.25))
    GCOLL = []               # ground boxes that follow the pavement plane (paving, plaza, drives: g.ground())
    COLL = X1.XColl(g, ground=GCOLL)
    LIGHTS = X1.XLights(g)
else:
    g = Geo()
    COLL = []
    GCOLL = []
    LIGHTS = []
BOARDS = []
# 2026-12-24: the mall's atrium and the Melia lobby as in the 2025-2026 clips (mc_int2026.py); MC_INT26=0 builds the old
# insides (city/mc_int26_patch.py takes the difference)
INT26 = ONE and os.environ.get("MC_INT26", "1") != "0"
if INT26:
    import mc_int2026 as I26  # noqa: E402
    I26.M = sys.modules[__name__]


def V(p):
    return (float(p[0]), float(p[1]))


def unit(v):
    l = math.hypot(v[0], v[1])
    return (v[0] / l, v[1] / l)


def edges_of(poly):
    for i in range(len(poly)):
        yield i, poly[i], poly[(i + 1) % len(poly)]


def coll_wall(p, q, z0, h, thick=1.6, inward=None):
    ex, ey = q[0] - p[0], q[1] - p[1]
    L = math.hypot(ex, ey)
    if L < 0.4:
        return
    cx, cy = (p[0] + q[0]) / 2, (p[1] + q[1]) / 2
    if inward:
        cx += inward[0] * thick / 2
        cy += inward[1] * thick / 2
    COLL.append((cx, cy, z0, L + thick * 0.3, thick, h, math.atan2(ey, ex)))


def coll_poly(poly, z0, h, thick=1.6, skip=None):
    poly = ccw(poly)
    for i, p, q in edges_of(poly):
        n = outward(poly, i)
        spans = skip(p, q) if skip else []
        from geom3d import _keep_spans
        for a, b in _keep_spans(spans):
            pa = (p[0] + (q[0] - p[0]) * a, p[1] + (q[1] - p[1]) * a)
            pb = (p[0] + (q[0] - p[0]) * b, p[1] + (q[1] - p[1]) * b)
            coll_wall(pa, pb, z0, h, thick, inward=(-n[0], -n[1]))


def mullions(poly, z0, z1, step, depth, width, grp, recess=0.0, edges=None):
    """Vertical fins along a polygon's walls, `recess` behind the wall line, standing out `depth` from there."""
    poly = ccw(poly)
    for i, p, q in edges_of(poly):
        if edges is not None and i not in edges:
            continue
        L = math.hypot(q[0] - p[0], q[1] - p[1])
        if L < step * 0.6:
            continue
        e = unit((q[0] - p[0], q[1] - p[1]))
        n = outward(poly, i)
        k = max(1, int(round(L / step)))
        for j in range(1, k):
            t = j / k
            cx = p[0] + (q[0] - p[0]) * t + n[0] * (-recess + depth / 2)
            cy = p[1] + (q[1] - p[1]) * t + n[1] * (-recess + depth / 2)
            g.box(grp, cx, cy, z0, width, depth, z1 - z0, math.atan2(e[1], e[0]), faces=("-y", "+x", "-x"))


# ---------------------------------------------------------------------------------------------------------------------
# outlines
POD = ccw([V(p) for p in LAY["podium"]])
FACE = unit(LAY["face"])
DOME = V(LAY["dome_c"])
ATR_RX, ATR_RY = 23.0, 26.0


def tower_A():
    P = [V(p) for p in LAY["A"]]
    P = ccw(P)
    lens = [math.dist(P[i], P[(i + 1) % 4]) for i in range(4)]
    out = []
    notch = 5.0
    Pm = list(P)
    for i in range(4):
        a, b = Pm[i], Pm[(i + 1) % 4]
        out.append(a)
        if lens[i] < 0.7 * max(lens):
            e = unit((b[0] - a[0], b[1] - a[1]))
            inn = (-e[1], e[0])
            m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            if a[0] + a[1] < b[0] + b[1]:
                out[-1] = (a[0] + inn[0] * notch, a[1] + inn[1] * notch)
                out += [(m[0] + inn[0] * notch, m[1] + inn[1] * notch), m]
            else:
                out += [m, (m[0] + inn[0] * notch, m[1] + inn[1] * notch)]
                Pm[(i + 1) % 4] = (b[0] + inn[0] * notch, b[1] + inn[1] * notch)
    return ccw(out)


def tower_B():
    P = [V(p) for p in LAY["B"]]
    a, b = P[0], P[1]
    cen = (sum(p[0] for p in P) / 4, sum(p[1] for p in P) / 4)
    mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    o = unit((b[1] - a[1], -(b[0] - a[0])))
    if (mid[0] - cen[0]) * o[0] + (mid[1] - cen[1]) * o[1] < 0:
        o = (-o[0], -o[1])
    arc = []
    for k in range(1, 8):
        u = k / 8
        h = 10.0 * (1 - (2 * u - 1) ** 2)
        arc.append((a[0] + (b[0] - a[0]) * u + o[0] * h, a[1] + (b[1] - a[1]) * u + o[1] * h))
    P = [P[0]] + arc + P[1:]
    P = ccw(P)
    # a 2 x 2 slot down the middle of each short end
    out = []
    n = len(P)
    lens = [math.dist(P[i], P[(i + 1) % n]) for i in range(n)]
    for i in range(n):
        a, b = P[i], P[(i + 1) % n]
        out.append(a)
        if 25 < lens[i] < 60:
            e = unit((b[0] - a[0], b[1] - a[1]))
            inn = (-e[1], e[0])
            m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            out += [(m[0] - e[0], m[1] - e[1]), (m[0] - e[0] + inn[0] * 2, m[1] - e[1] + inn[1] * 2),
                    (m[0] + e[0] + inn[0] * 2, m[1] + e[1] + inn[1] * 2), (m[0] + e[0], m[1] + e[1])]
    return ccw(out)


A = tower_A()
B = tower_B()


# ---------------------------------------------------------------------------------------------------------------------
def office_tower(poly, z0, nfl, spand, glass, mull_step, band_h=2.9, band_out=0.55, recess=0.35, crown_rows=3,
                 crown_grp="CRN", lip=None, ground=False, night=None):
    """Bands per floor in front of one continuous recessed glass skin with full-height mullion fins."""
    zs = z0
    if ground:
        # the street storey: a lobby of see-through glass set 1.5 back, dark mullions, a band on top
        inner = offset_poly(poly, -1.5)
        g.ring("DRK", poly, SKIRT, 0.0)
        g.ring("GLL", inner, 0.3, 12.5)
        mullions(inner, 0.3, 12.5, 6.0, 0.5, 0.4, "MUL")
        g.ring("DRK", inner, 0.0, 0.3)
        g.ring("DRK", inner, 12.5, 14.0)
        g.annulus("CEL", poly, inner, 14.0, down=True)
        g.cap("MAR", inner, 0.05)
        coll_poly(poly, 0.0, 30.0)
        zs = 14.0
    top_glass = zs + nfl * FLOOR
    skin = offset_poly(poly, -recess)
    g.ring(glass, skin, zs, top_glass)
    mullions(skin, zs, top_glass, mull_step, 0.45, 0.32, "MUL")
    for k in range(nfl):
        z = zs + k * FLOOR
        g.band(spand, poly, z, z + band_h, band_out)
    if night:
        # lit offices at night: night = (share, [(group, weight)], seed, always)
        share, groups, seed, always = night
        g.lit_bays(groups, skin, [(zs + k * FLOOR + band_h, zs + (k + 1) * FLOOR) for k in range(nfl)], mull_step, share,
                   seed=seed, always=always)
    z = top_glass
    for r in range(crown_rows):
        g.band(crown_grp, poly, z, z + 7.0, band_out)
        g.ring("DRK", skin, z + 7.0, z + 8.0)
        z += 8.0
    top = z
    g.band(crown_grp, poly, top, top + 1.2, band_out + (lip or 0.0))
    top += 1.2
    deck = offset_poly(poly, -1.6)
    g.annulus(crown_grp, offset_poly(poly, band_out + (lip or 0.0)), deck, top)
    g.ring("CEL", deck, top - 2.0, top, inward=True)
    g.cap("ROF", deck, top - 2.0)
    # plant room and solar rows
    cx = sum(p[0] for p in poly) / len(poly)
    cy = sum(p[1] for p in poly) / len(poly)
    e0 = unit((poly[1][0] - poly[0][0], poly[1][1] - poly[0][1]))
    yaw = math.atan2(e0[1], e0[0])
    g.box("CRN", cx, cy, top - 2.0, 14.0, 8.0, 7.0, yaw)
    for r in (-3, -2, 2, 3):
        ox, oy = -e0[1] * r * 3.2, e0[0] * r * 3.2
        g.box("SOL", cx + ox, cy + oy, top - 1.8, 30.0, 2.2, 0.5, yaw, faces=("top", "-y", "+y"))
    return top


# ---------------------------------------------------------------------------------------------------------------------
def entrance_spans():
    """The two entrances: the corner front's middle and the west front's middle (Kabar Aye Pagoda Road)."""
    out = []
    best_f, best_w = None, None
    for i, p, q in edges_of(POD):
        n = outward(POD, i)
        L = math.dist(p, q)
        if L > 10 and n[0] * FACE[0] + n[1] * FACE[1] > 0.9 and (best_f is None or L > best_f[2]):
            best_f = (p, q, L, n)
        if L > 12 and n[0] < -0.8 and (best_w is None or L > best_w[2]):
            best_w = (p, q, L, n)
    for b, w in ((best_f, 14.0), (best_w, 14.0)):
        if b:
            p, q, L, n = b
            m = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
            out.append((m, n, w, unit((q[0] - p[0], q[1] - p[1])), L))
    if ONE and out:
        # 1:1 (owner, 2026-11-17: "the canopies are suppose to be at middle"): the corner door sits at the middle of
        # the whole corner front (the run of edges facing the junction), not the middle of its longest edge
        pts, cum = front_chain()
        m, t, n = chain_at(pts, cum, cum[-1] / 2)
        out[0] = (m, n, 14.0, t, cum[-1])
    return out


def front_chain(k=0.85):
    """The corner front: the run of podium edges whose outward normal faces the junction (n . FACE > k), in order
    along the podium -> (points, cumulative lengths)."""
    nE = len(POD)
    good = [outward(POD, i)[0] * FACE[0] + outward(POD, i)[1] * FACE[1] > k for i in range(nE)]
    i0 = next(i for i in range(nE) if good[i] and not good[i - 1])
    pts = [POD[i0]]
    i = i0
    while good[i % nE]:
        pts.append(POD[(i + 1) % nE])
        i += 1
    cum = [0.0]
    for a, b in zip(pts, pts[1:]):
        cum.append(cum[-1] + math.dist(a, b))
    return pts, cum


def chain_at(pts, cum, s):
    """Point, edge direction and outward normal at arc length s along a front chain."""
    for j in range(len(pts) - 1):
        if s <= cum[j + 1] or j == len(pts) - 2:
            a, b = pts[j], pts[j + 1]
            t = unit((b[0] - a[0], b[1] - a[1]))
            u = (s - cum[j]) / max(cum[j + 1] - cum[j], 1e-9)
            return (a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u), t, (t[1], -t[0])


def chain_strip(pts, cum, s0, s1, dep):
    """The canopy slab along the front between arc lengths s0..s1: back edge on the facade (it bends with it), front
    edge `dep` out (mitred) -> polygon."""
    back = [chain_at(pts, cum, s0)[0]] + [pts[j] for j in range(1, len(pts) - 1) if s0 < cum[j] < s1] + [chain_at(pts, cum, s1)[0]]
    norms = []
    for j, p in enumerate(back):
        s = s0 if j == 0 else (s1 if j == len(back) - 1 else cum[pts.index(p)])
        if 0 < j < len(back) - 1:
            n1, n2 = chain_at(pts, cum, s - 1e-6)[2], chain_at(pts, cum, s + 1e-6)[2]
            nn = unit((n1[0] + n2[0], n1[1] + n2[1]))
            k = 1.0 / max(nn[0] * n1[0] + nn[1] * n1[1], 0.5)
            norms.append((nn[0] * k, nn[1] * k))
        else:
            norms.append(chain_at(pts, cum, s)[2])
    front = [(p[0] + v[0] * dep, p[1] + v[1] * dep) for p, v in zip(back, norms)]
    return back + front[::-1], front


ENTR = entrance_spans()


def skip_entrances(p, q, margin=0.0):
    spans = []
    L = math.dist(p, q)
    if L < 1e-6:
        return spans
    e = unit((q[0] - p[0], q[1] - p[1]))
    for (m, n, w, _, _) in ENTR:
        # the entrance middle projected on this edge (only if close to the line)
        t = ((m[0] - p[0]) * e[0] + (m[1] - p[1]) * e[1])
        d = abs((m[0] - p[0]) * e[1] - (m[1] - p[1]) * e[0])
        if d < 4.5 and -w / 2 < t < L + w / 2:
            spans.append(((t - w / 2 - margin) / L, (t + w / 2 + margin) / L))
    return spans


def podium():
    inner = offset_poly(POD, -3.5)
    g.ring("DRK", POD, SKIRT, 0.0)
    # street storey: see-through shopfronts 3.5 back (open at the two entrances), white piers, a dark head
    g.ring("GLS", inner, 0.3, 11.5, skip=skip_entrances)
    g.ring("DRK", inner, 0.0, 0.3, skip=skip_entrances)
    g.ring("DRK", inner, 11.5, 14.0)
    mullions(inner, 0.3, 11.5, 8.0, 0.5, 0.35, "MUL")
    mullions(POD, 0.0, 14.0, 16.0, 1.2, 1.2, "GRN")
    g.annulus("CEL", POD, inner, 14.0, down=True)
    # four mall storeys: granite spandrels topped by a cream sill, proud of a dark glass ribbon with dark mullions
    # (photos: granite 161,151,141, sill 218,207,183, mullions 24,33,35)
    skin = offset_poly(POD, -0.2)
    g.ring("GLP", skin, 14.0, 62.0)
    mullions(skin, 18.0, 62.0, 6.0, 0.6, 0.35, "MUL")
    for z in POD_Z[1:]:
        g.band("GRN", POD, z, z + 4.0, 0.8, top=False)
        g.band("SIL", POD, z + 4.0, z + 4.5, 1.05)
        g.ring("CEL", offset_poly(POD, -0.8), z, z + 4.5, inward=True)
    g.band("GRN", POD, 62.0, POD_TOP, 0.8, bottom=True)
    g.annulus("GRN", offset_poly(POD, 0.8), offset_poly(POD, -0.8), POD_TOP)
    g.ring("GRN", offset_poly(POD, -0.8), 62.0, POD_TOP, inward=True)
    atr = ellipse(DOME[0], DOME[1], ATR_RX, ATR_RY, 40)
    g.cap("ROF", offset_poly(POD, -0.8), 62.0, holes=[atr])
    g.cap("CEL", offset_poly(POD, -0.8), 61.9, down=True)
    # outer collision with openings at the entrances (the street storey) and full walls above
    coll_poly(POD, 0.0, 14.0, skip=lambda p, q: skip_entrances(p, q, -1.0))
    coll_poly(POD, 14.0, POD_TOP - 14.0)
    # ad boards on the long street faces (white frames, pictures as parts in Studio)
    regs = ["bill0", "bill1", "bill2"]
    k = 0
    for i, p, q in edges_of(POD):
        n = outward(POD, i)
        L = math.dist(p, q)
        if L < 40 or n[0] * FACE[0] + n[1] * FACE[1] > 0.9:
            continue
        cnt = 2 if L < 80 else 3
        for j in range(cnt):
            t = (j + 1) / (cnt + 1)
            c = (p[0] + (q[0] - p[0]) * t + n[0] * 0.9, p[1] + (q[1] - p[1]) * t + n[1] * 0.9)
            pass  # (owner, 2026-11-16: "myanmar plaza dont have these on the walls": no ad boards)
            k += 1


def dome():
    cx, cy = DOME
    rx, ry, hz = ATR_RX, ATR_RY, 9.0
    z0 = 62.0
    seg, rings = 24, 5
    outer = ellipse(cx, cy, rx + 4.5, ry + 4.5, seg)
    innr = ellipse(cx, cy, rx + 0.5, ry + 0.5, seg)
    g.ring("HDG", outer, z0, z0 + 2.5)
    g.annulus("HDG", outer, innr, z0 + 2.5)
    g.ring("MUW", innr, z0, z0 + 2.5, inward=True)
    zb = z0 + 2.5
    for j in range(rings):
        a0, a1 = j / rings * math.pi / 2, (j + 1) / rings * math.pi / 2
        for k in range(seg):
            b0, b1 = 2 * math.pi * k / seg, 2 * math.pi * (k + 1) / seg

            def P(a, b):
                return (cx + rx * math.cos(a) * math.cos(b), cy + ry * math.cos(a) * math.sin(b), zb + hz * math.sin(a))
            if j == rings - 1:
                g.tri("MEL", P(a0, b0), P(a0, b1), P(a1, b1))
            else:
                g.quad("MEL", P(a0, b0), P(a0, b1), P(a1, b1), P(a1, b0))
    for k in range(12):
        b = 2 * math.pi * k / 12
        prev = None
        for j in range(rings + 1):
            a = j / rings * math.pi / 2
            pt = (cx + rx * math.cos(a) * math.cos(b), cy + ry * math.cos(a) * math.sin(b), zb + hz * math.sin(a) + 0.15)
            if prev:
                g.tube("MUW", prev, pt, 0.35)
            prev = pt


# ---------------------------------------------------------------------------------------------------------------------
def corner_front():
    """The corner front (p3): a charcoal screen wall with the LED screen between two portrait billboards (pictures as
    parts in Studio), white frames; the entrance canopy on three columns; the tilted roof canopy on white V struts with a
    glass balustrade; ad boards on the roof at both ends."""
    m, n, w, t, L = ENTR[0]
    yaw = math.atan2(n[1], n[0])
    bw = min(72.0, L - 4.0)
    bd = 4.0
    c = (m[0] + n[0] * bd / 2, m[1] + n[1] * bd / 2)
    # (owner, 2026-11-16: no screen wall with pictures on the corner)
    fc = (m[0] + n[0] * (bd + 0.05), m[1] + n[1] * (bd + 0.05))
    led_w = min(42.0, bw - 32.0)
    for xc, ww, img in ((0.0, led_w, "screen"), (-(led_w / 2 + 8.5), 14.0, "bill0"), (led_w / 2 + 8.5, 14.0, "bill2")):
        pc = (fc[0] + t[0] * xc, fc[1] + t[1] * xc)
        pass  # (no screen / billboard pictures: owner, 2026-11-16)
    # a light line on top of the wall
    lc = (m[0] + n[0] * (bd + 0.06), m[1] + n[1] * (bd + 0.06))
    pass
    # entrance canopy (ground floor) on three columns
    dep = 9.0
    if ONE:
        # 1:1 (owner drone photo + "the canopies are suppose to be at middle", 2026-11-17): 44 studs wide (22 each
        # side of the door, the photo's porch) centred on the whole corner front, its back following the facade's
        # bend, on two columns (city/mc_corner_patch.py made the same swap in Studio)
        pts_, cum_ = front_chain()
        hw = 22.0 / X1.S
        slab, fr = chain_strip(pts_, cum_, cum_[-1] / 2 - hw, cum_[-1] / 2 + hw, dep)
        g.cap("FAS", slab, 14.6)
        g.cap("SOF", slab, 13.0, down=True)
        g.ring("FAS", slab, 13.0, 14.6)
        for u in (0.2, 0.8):
            p_, _t, n_ = chain_at(pts_, cum_, cum_[-1] / 2 - hw + 2 * hw * u)
            cc = (p_[0] + n_[0] * (dep - 1.2), p_[1] + n_[1] * (dep - 1.2))
            g.column("DRK", cc[0], cc[1], SKIRT, 13.0, 0.8)
            COLL.append((cc[0], cc[1], 0.0, 1.6, 1.6, 13.0, 0.0))
            LIGHTS.append({"p": (cc[0] - n_[0] * 4, cc[1] - n_[1] * 4, 12.2), "kind": "soffit"})
        # (no tilted roof canopy at 1:1: the drone photo shows a white pergola there, placed by tools/yangon/MCDrone.luau)
        return
    pts = [(m[0] - t[0] * (w / 2 + 12), m[1] - t[1] * (w / 2 + 12)), (m[0] + t[0] * (w / 2 + 12), m[1] + t[1] * (w / 2 + 12))]
    a, b = pts
    slab = [a, b, (b[0] + n[0] * dep, b[1] + n[1] * dep), (a[0] + n[0] * dep, a[1] + n[1] * dep)]
    g.cap("FAS", slab, 14.6)
    g.cap("SOF", slab, 13.0, down=True)
    g.ring("FAS", slab, 13.0, 14.6)
    for k in range(3):
        u = (k + 0.5) / 3
        cc = (a[0] + (b[0] - a[0]) * u + n[0] * (dep - 1.2), a[1] + (b[1] - a[1]) * u + n[1] * (dep - 1.2))
        g.column("DRK", cc[0], cc[1], SKIRT, 13.0, 0.8)
        COLL.append((cc[0], cc[1], 0.0, 1.6, 1.6, 13.0, 0.0))
        LIGHTS.append({"p": (cc[0] - n[0] * 4, cc[1] - n[1] * 4, 12.2), "kind": "soffit"})
    # roof canopy: a plate tilted up toward the street (soffit glowing), white front fascia, V struts, balustrade
    top = POD_TOP
    back = (m[0] - n[0] * 4.0, m[1] - n[1] * 4.0)
    front = (m[0] + n[0] * 10.0, m[1] + n[1] * 10.0)
    hwb, hwf = 20.0, 29.0
    zb, zf, th = top + 9.0, top + 12.5, 1.6
    P = [(front[0] - t[0] * hwf, front[1] - t[1] * hwf, zf), (front[0] + t[0] * hwf, front[1] + t[1] * hwf, zf),
         (back[0] + t[0] * hwb, back[1] + t[1] * hwb, zb), (back[0] - t[0] * hwb, back[1] - t[1] * hwb, zb)]
    Pt = [(x, y, z + th) for x, y, z in P]

    def up(pts, want_up):
        a_ = (pts[1][0] - pts[0][0]) * (pts[2][1] - pts[0][1]) - (pts[1][1] - pts[0][1]) * (pts[2][0] - pts[0][0])
        return pts if (a_ > 0) == want_up else pts[::-1]
    g.poly3("CHR", up(P, False))
    g.poly3("STR", up(Pt, True))
    cc = ((front[0] + back[0]) / 2, (front[1] + back[1]) / 2)
    for i in range(4):
        a_, b_ = P[i], P[(i + 1) % 4]
        q = [(a_[0], a_[1], a_[2]), (b_[0], b_[1], b_[2]), (b_[0], b_[1], b_[2] + th), (a_[0], a_[1], a_[2] + th)]
        e = (b_[0] - a_[0], b_[1] - a_[1])
        nn = (e[1], -e[0])
        if nn[0] * ((a_[0] + b_[0]) / 2 - cc[0]) + nn[1] * ((a_[1] + b_[1]) / 2 - cc[1]) < 0:
            q = [q[1], q[0], q[3], q[2]]
        g.poly3("STR", q)
    for k in (-2, -1, 0, 1, 2):
        base = (m[0] + t[0] * k * 11.0 - n[0] * 1.0, m[1] + t[1] * k * 11.0 - n[1] * 1.0)
        for s in (-1, 1):
            tip = (m[0] + t[0] * (k * 11.0 + s * 2.5) + n[0] * 7.0, m[1] + t[1] * (k * 11.0 + s * 2.5) + n[1] * 7.0)
            frac = ((tip[0] - back[0]) * n[0] + (tip[1] - back[1]) * n[1]) / 14.0
            g.tube("STR", (base[0], base[1], top), (tip[0], tip[1], zb + (zf - zb) * frac), 0.7)
    bal = (m[0] - n[0] * 0.6, m[1] - n[1] * 0.6)
    g.box("RAL", bal[0], bal[1], top, bw - 6.0, 0.2, 3.2, yaw + math.pi / 2, faces=("+y", "-y"))
    # (no roof billboards: owner, 2026-11-16)


def west_entrance():
    m, n, w, t, L = ENTR[1]
    half = min(26.0, L / 2 - 1.0)
    dep, z, th = 11.0, 13.0, 2.0
    a = (m[0] - t[0] * half, m[1] - t[1] * half)
    b = (m[0] + t[0] * half, m[1] + t[1] * half)
    slab = [a, b, (b[0] + n[0] * dep, b[1] + n[1] * dep), (a[0] + n[0] * dep, a[1] + n[1] * dep)]
    # a cream fascia over a warm-lit soffit (photos: 187,180,156 and 125,110,81), near-black polished columns
    g.cap("FAS", slab, z + th)
    g.cap("SOF", slab, z, down=True)
    g.ring("FAS", slab, z, z + th)
    for k in range(2):
        u = (k + 0.5) / 2
        cc = (a[0] + (b[0] - a[0]) * u + n[0] * (dep - 1.2), a[1] + (b[1] - a[1]) * u + n[1] * (dep - 1.2))
        g.column("DRK", cc[0], cc[1], SKIRT, z, 0.8)
        COLL.append((cc[0], cc[1], 0.0, 1.6, 1.6, z, 0.0))
    for k in range(4):
        u = (k + 0.5) / 4
        LIGHTS.append({"p": (a[0] + (b[0] - a[0]) * u + n[0] * 5, a[1] + (b[1] - a[1]) * u + n[1] * 5, z - 0.6), "kind": "soffit"})
    # MYANMAR PLAZA: 3D letters standing on the canopy's front edge, facing the road
    right = (-t[0], -t[1]) if (t[1] * 1 - t[0] * 0) else t  # placeholder, fixed below
    # reading direction = the viewer's right when facing the building: rotate the outward normal by -90 degrees
    right = (n[1], -n[0])
    right = (-right[0], -right[1])
    org = (m[0] + n[0] * (dep - 0.8), m[1] + n[1] * (dep - 0.8), z + th)
    g.text("WLT", LET, "MYANMAR PLAZA", org, right, 4.2, 0.6, max_w=2 * half - 4)


# ---------------------------------------------------------------------------------------------------------------------
def _arc_disc(grp, centre, R, ang, zc, rad, proud, sink, n=20):
    """A round plate on the curved sign wall (a plain shape where a logo is): true radius R of the wall face, front
    `proud` in front of it, sides `sink` into it (true studs round the scaled centre at 1:1); zc = layout height."""
    c, t = (math.cos(ang), math.sin(ang)), (-math.sin(ang), math.cos(ang))

    def ring(rr):
        return [(centre[0] + c[0] * rr + t[0] * rad * math.cos(2 * math.pi * k / n),
                 centre[1] + c[1] * rr + t[1] * rad * math.cos(2 * math.pi * k / n),
                 zc + rad * math.sin(2 * math.pi * k / n)) for k in range(n)]
    with (g.keep(centre[0], centre[1], zc) if ONE else _null()):
        f, b = ring(R + proud), ring(R - sink)
        _qf(grp, f, (c[0], c[1], 0.0))
        for k in range(n):
            j = (k + 1) % n
            mid = (math.cos(2 * math.pi * (k + 0.5) / n), math.sin(2 * math.pi * (k + 0.5) / n))
            _qf(grp, [f[k], f[j], b[j], b[k]], (t[0] * mid[0], t[1] * mid[0], mid[1]))


def sign_letters(centre, r, mid_a, zg, zt):
    """The corner sign as it stands since ~2019 (photos 2019-2025, vault `City Legends/Owner ref - Myanmar Centre sign
    (real) 1-4`): "HAGL" in green with a round green mark, then "MYANMAR CENTRE" in orange, on the white band; on the
    granite four round logos (plain discs) with their names, and the address line under them. Letters sink 0.05 into
    the wall (no gap, no flicker). Strings come from text3d_blend.py (build/landmarks/text3d.json):
    HAGL, THE LAKE, SUITES, MYANMAR CENTRE, TOWER, MYANMAR, PLAZA, MELIA, YANGON, the address."""
    KZ = 16.5 / 14.0 if ONE else 1.0          # layout height -> true studs (street storey)
    KR = X1.S if ONE else 1.0                 # layout radius -> true
    AK = g.arc_k if ONE else 1.0              # text_arc's own size factor at 1:1
    Rw = r * KR                               # the wall face, true radius

    def arc(grp, text, off, base, cap, depth):
        # text centred `off` true studs along the wall from mid_a (+ = the viewer's right), baseline `base` (true)
        Rf = Rw + depth - 0.05
        g.text_arc(grp, LET, text, centre, Rf / KR, mid_a + off / Rf, base / KZ, cap / AK, depth)

    # band: [disc] HAGL  MYANMAR CENTRE, 67% of the band's height, centred on the band
    cap = 0.67 * (zt - zg) * KZ
    base = (zg + zt) / 2 * KZ - cap / 2
    wH, wM = LET["HAGL"]["w"], LET["MYANMAR CENTRE"]["w"]
    T = 1.0 + 0.35 + wH + 0.75 + wM
    _arc_disc("HGL", centre, Rw, mid_a + (-T / 2 + 0.5) * cap / (Rw + 0.3), (base + cap / 2) / KZ, 0.5 * cap, 0.3, 0.1)
    arc("HGL", "HAGL", (-T / 2 + 1.35 + wH / 2) * cap, base, cap, 0.45)
    arc("ORG", "MYANMAR CENTRE", (T / 2 - wM / 2) * cap, base, cap, 0.45)
    # granite: logo disc + two-line name per tenant, the address line under them
    gz = zg * KZ
    zc, rad, cn = 0.62 * gz, 0.14 * gz, 0.09 * gz
    groups = (("HGL", "THE LAKE", "SUITES"), ("BLU", "MYANMAR CENTRE", "TOWER"), ("ORG", "MYANMAR", "PLAZA"),
              (None, "MELIA", "YANGON"))
    step = 22.0 * (gz / 8.96)
    for i, (dgrp, l1, l2) in enumerate(groups):
        o = (i - 1.5) * step
        x0 = o - 5.0 * cn
        if dgrp:
            _arc_disc(dgrp, centre, Rw, mid_a + (x0 + rad) / (Rw + 0.2), zc / KZ, rad, 0.2, 0.1)
            x0 += 2 * rad + 0.7 * cn
        for text, b in ((l1, zc + 0.25 * cn), (l2, zc - 1.25 * cn)):
            arc("GLD", text, x0 + LET[text]["w"] * cn / 2, b, cn, 0.15)
    arc("GLD", "192 KABA AYE PAGODA ROAD, BAHAN TOWNSHIP, YANGON", 0.0, 0.3 * gz, 0.75 * cn, 0.15)


def plinth():
    cx, cy = V(LAY["plinth_c"])
    r = float(LAY["fit"]["plinth_r"])
    span = math.radians(float(LAY["fit"].get("plinth_span", 104)))
    face = math.atan2(FACE[1], FACE[0])
    a0 = face - span / 2
    zg, zt = 7.6, 12.4
    nb = 40
    band_k = int(round(nb * 0.88))

    def P(b, rr):
        return (cx + rr * math.cos(b), cy + rr * math.sin(b))
    for k in range(nb):
        b0, b1 = a0 + span * k / nb, a0 + span * (k + 1) / nb
        p, q = P(b0, r), P(b1, r)
        if k < band_k:
            g.wall("PGR", p, q, SKIRT, zg)
            g.wall("PBD", p, q, zg, zt)
        else:
            g.wall("PGR", p, q, SKIRT, zt)
        po, qo, pi_, qi_ = P(b0, r + 0.5), P(b1, r + 0.5), P(b0, r - 1.1), P(b1, r - 1.1)
        g.quad("MUW", (po[0], po[1], zt + 0.6), (qo[0], qo[1], zt + 0.6), (qi_[0], qi_[1], zt + 0.6), (pi_[0], pi_[1], zt + 0.6))
        g.wall("MUW", po, qo, zt, zt + 0.6)
        g.quad("MUW", (p[0], p[1], zt), (po[0], po[1], zt), (qo[0], qo[1], zt), (q[0], q[1], zt))
        g.wall("PGR", P(b1, r - 1.1), P(b0, r - 1.1), SKIRT, zt + 0.6)
        # hedge: r + 1.2 .. r + 3.2, rounded top
        A_, B_ = P(b0, r + 3.2), P(b1, r + 3.2)
        Am, Bm = P(b0, r + 2.6), P(b1, r + 2.6)
        Ai, Bi = P(b0, r + 1.8), P(b1, r + 1.8)
        Ai2, Bi2 = P(b0, r + 1.2), P(b1, r + 1.2)
        g.wall("HDG", A_, B_, 0.0, 1.4)
        g.quad("HDG", (A_[0], A_[1], 1.4), (B_[0], B_[1], 1.4), (Bm[0], Bm[1], 1.9), (Am[0], Am[1], 1.9))
        g.quad("HDG", (Am[0], Am[1], 1.9), (Bm[0], Bm[1], 1.9), (Bi[0], Bi[1], 1.9), (Ai[0], Ai[1], 1.9))
        g.quad("HDG", (Bi2[0], Bi2[1], 0.0), (Ai2[0], Ai2[1], 0.0), (Ai[0], Ai[1], 1.9), (Bi[0], Bi[1], 1.9))
        for ra, rb in ((r, r + 1.2), (r + 3.2, r + 6.0)):
            a1, b1_ = P(b0, rb), P(b1, rb)
            a2, b2 = P(b0, ra), P(b1, ra)
            g.quad("LAW", (a1[0], a1[1], 0.14), (b1_[0], b1_[1], 0.14), (b2[0], b2[1], 0.14), (a2[0], a2[1], 0.14))
        COLL.append(((p[0] + q[0]) / 2 - math.cos((b0 + b1) / 2) * 0.4, (p[1] + q[1]) / 2 - math.sin((b0 + b1) / 2) * 0.4,
                     0.0, math.dist(p, q) + 0.3, 1.0, zt + 0.6, math.atan2(q[1] - p[1], q[0] - p[0])))
    # wall ends
    for b, sgn in ((a0, -1), (a0 + span, 1)):
        o, i_ = P(b, r + 0.5), P(b, r - 1.1)
        if sgn < 0:
            g.wall("PGR", i_, o, SKIRT, zt + 0.6)
        else:
            g.wall("PGR", o, i_, SKIRT, zt + 0.6)
    band_span = span * band_k / nb
    mid_a = a0 + band_span / 2
    sign_letters((cx, cy), r, mid_a, zg, zt)
    for k in range(9):
        b = a0 + span * (0.06 + 0.88 * k / 8)
        pp = P(b, r + 0.05)
        g.box("LIT", pp[0], pp[1], 0.3, 0.7, 0.2, 0.45, b + math.pi / 2, faces=("-y", "top"))
    # the raised garden bed behind the wall (inside the arc, closed by the chord)
    if ONE:
        # the teal water channel inside the arc (r - 1.1 .. r - 3.3, 1.2 m wide), granite kerb on its inner side,
        # the round paved plaza (paving()), a 2 x 2 m sculpture plinth in the middle
        ro, ri = r - 1.1, r - 3.3
        for k in range(24):
            b0, b1 = a0 + span * k / 24, a0 + span * (k + 1) / 24
            po, qo, pi_, qi_ = P(b0, ro), P(b1, ro), P(b0, ri), P(b1, ri)
            g.quad("WAT", (po[0], po[1], 0.35), (qo[0], qo[1], 0.35), (qi_[0], qi_[1], 0.35), (pi_[0], pi_[1], 0.35))
            g.quad("POL", (po[0], po[1], -0.4), (qo[0], qo[1], -0.4), (qi_[0], qi_[1], -0.4), (pi_[0], pi_[1], -0.4))
            ki, kq = P(b0, ri - 0.6), P(b1, ri - 0.6)
            g.wall("PGR", pi_, qi_, -0.4, 0.7)
            g.wall("PGR", kq, ki, SKIRT, 0.7)
            g.quad("PGR", (pi_[0], pi_[1], 0.7), (qi_[0], qi_[1], 0.7), (kq[0], kq[1], 0.7), (ki[0], ki[1], 0.7))
        for b, sgn in ((a0, 1), (a0 + span, -1)):
            o_, i_ = P(b, ro), P(b, ri - 0.6)
            g.wall("PGR", o_, i_, -0.4, 0.7)
            g.wall("PGR", i_, o_, -0.4, 0.7)
        g.box("PGR", cx, cy, SKIRT, 3.2, 3.2, 1.0 - SKIRT, 0.0)
        COLL.append((cx, cy, 0.0, 3.2, 3.2, 1.0, 0.0))
    else:
        garden = [P(a0 + span * k / 24, r - 1.1) for k in range(25)]
        g.cap("LAW", garden, 1.2)
        g.wall("PGR", garden[-1], garden[0], SKIRT, 1.2)


def paving():
    tiles = [Polygon(t["outer"], t.get("holes") or []) for t in LAY["paving"]]
    shape = unary_union([t.buffer(0.01) for t in tiles]).buffer(-0.01)
    if ONE:
        shape = shape.difference(_drive_shapes(full=True))
    g.capshape("PAV", shape, 0.06)
    if ONE:
        COLL.extend(raster_boxes(shape, -1.0, 0.06, 2.0))
        drives()


from contextlib import nullcontext as _null  # noqa: E402

RAMP_DEPTH = 10.5      # true studs (3.5 m) down to the basement portals (site audit fix 5)
CARVE = []             # terrain to carve for the ramps: (cx, cy, z0, sx, sy, sz, yaw) model boxes (scaled), ground based


def _site():
    return unary_union([Polygon(r).buffer(0) for r in LAY["site"]])


def _drive_shapes(full=False):
    """The drives clipped to the site (old model frame); ramps included when full."""
    site = _site()
    blds = unary_union([Polygon(POD).buffer(0.5), Polygon(LAY["melia_osm"]).buffer(0.5)])
    out = []
    for name, d in LAY.get("drives", {}).items():
        if d.get("ramp") and not full:
            continue
        L = LineString(d["pts"])
        w = d["w"] * 1.6
        out.append(L.buffer(w / 2, cap_style=2, join_style=2).intersection(site).difference(blds))
    return unary_union(out) if out else Polygon()


def drives():
    """1:1 (site audit fixes 5-8): the Melia drop-off, the service drives round the Melia and from Industrial Road,
    and the two basement ramps from Kabar Aye Pagoda Road (3.5 m down, concrete side walls, a dark portal under a
    slab with a height bar), all on the pavement plane (called in ground mode)."""
    flat = _drive_shapes()
    g.capshape("DRV", flat, 0.06)
    COLL.extend(raster_boxes(flat, -1.0, 0.06, 2.0))
    site = _site()
    KZ = 16.5 / 14.0
    for name, d in LAY.get("drives", {}).items():
        if not d.get("ramp"):
            continue
        L = LineString(d["pts"])
        seg = L.intersection(site.buffer(-0.5))
        if seg.is_empty or seg.length < 8:
            continue
        if seg.geom_type != "LineString":
            seg = max(seg.geoms, key=lambda q: q.length)
        a, b = seg.coords[0], seg.coords[-1]
        # the ramp runs from the site edge (road side, the end nearer the drive's first point) down to the portal
        if math.dist(a, d["pts"][0]) > math.dist(b, d["pts"][0]):
            a, b = b, a
        if "out" in name:      # ramp_out's polyline runs portal -> road
            a, b = b, a
        Lr = math.dist(a, b)
        e = unit((b[0] - a[0], b[1] - a[1]))
        nrm = (-e[1], e[0])
        yaw = math.atan2(e[1], e[0])
        hw = d["w"] * 1.6 / 2
        dep = RAMP_DEPTH / X1.S / KZ * X1.S   # pre-map units (z is mapped by f below 0: z * KZ)
        dep = RAMP_DEPTH / KZ
        n = max(6, int(Lr / 2.0))
        flat_end = 0.18                        # the last 18 % level at the bottom (the portal)

        def zt(t):
            u = min(1.0, t / (1 - flat_end))
            return -dep * (3 * u * u - 2 * u * u * u)

        def P(t, s, z):
            return (a[0] + e[0] * Lr * t + nrm[0] * s, a[1] + e[1] * Lr * t + nrm[1] * s, z)
        for k in range(n):
            t0, t1 = k / n, (k + 1) / n
            z0_, z1_ = zt(t0), zt(t1)
            g.quad("DRV", P(t0, -hw, z0_), P(t1, -hw, z1_), P(t1, hw, z1_), P(t0, hw, z0_))
            for sd in (-1, 1):
                # the side walls: inner face toward the ramp, a coping on top 0.4 over the ground, outer face hidden
                s_in, s_out = sd * hw, sd * (hw + 0.8)
                q = [P(t0, s_in, z0_), P(t1, s_in, z1_), P(t1, s_in, 0.4), P(t0, s_in, 0.4)]
                g.quad("ROF", *(q if sd > 0 else q[::-1]))
                q = [P(t0, s_in, 0.4), P(t1, s_in, 0.4), P(t1, s_out, 0.4), P(t0, s_out, 0.4)]
                g.quad("ROF", *(q[::-1] if sd > 0 else q))
                q = [P(t0, s_out, -0.6), P(t1, s_out, -0.6), P(t1, s_out, 0.4), P(t0, s_out, 0.4)]
                g.quad("ROF", *(q[::-1] if sd > 0 else q))
            tm = (t0 + t1) / 2
            c = P(tm, 0, 0)
            COLL.append((c[0], c[1], zt(tm) - 2.0, Lr / n + 0.2, 2 * hw, 2.0, yaw))
        for sd in (-1, 1):
            c = P(0.5, sd * (hw + 0.4), 0)
            COLL.append((c[0], c[1], -dep, Lr, 0.8, dep + 0.4, yaw))
        # a concrete slab over the last stretch and a height bar; at 1:1 the ramp runs on into the basement car park
        # (tools/yangon/MCBasement.luau), so no dark end wall and no barrier there
        c = P(1.0, 0, 0)
        if not ONE:
            g.box("DRK", c[0] + e[0] * 0.4, c[1] + e[1] * 0.4, -dep, 0.8, 2 * hw + 1.6, dep + 0.4, yaw)
            COLL.append((c[0] + e[0] * 0.4, c[1] + e[1] * 0.4, -dep, 0.8, 2 * hw + 1.6, dep + 0.4, yaw))
        slab_t0 = 1 - flat_end * 0.9
        c = P((slab_t0 + 1) / 2, 0, 0)
        sl = Lr * (1 - slab_t0)
        top = 0.4
        bottom = -dep + 7.0 / KZ          # 2.3 m clear under the slab
        g.box("ROF", c[0], c[1], bottom, sl, 2 * hw + 1.6, top - bottom, yaw)
        COLL.append((c[0], c[1], bottom, sl, 2 * hw + 1.6, top - bottom, yaw))
        hb = P(slab_t0 - 0.02, 0, 0)
        for j in range(6):
            pa, pb = P(slab_t0 - 0.02, -hw + 2 * hw * j / 6, bottom - 0.4), P(slab_t0 - 0.02, -hw + 2 * hw * (j + 1) / 6, bottom - 0.4)
            g.tube("RED" if j % 2 == 0 else "MUW", pa, pb, 0.3)
        if not ONE:
            g.tube("RED", P(1 - flat_end * 0.5, -hw + 0.6, -dep + 3.0 / KZ), P(1 - flat_end * 0.5, hw * 0.2, -dep + 3.0 / KZ), 0.25)
            g.box("DRK", *P(1 - flat_end * 0.5, -hw + 0.6, 0)[:2], -dep, 0.8, 0.8, 3.2 / KZ, yaw)
        c = P(0.5, 0, 0)
        CARVE.append(X1.XGeo.box_x(g, (c[0], c[1], -dep - 1.0, Lr + 2.0, 2 * hw + 2.0, dep + 6.0, yaw)))


def _lamp(x, y, yaw):
    """A plaza lamp post (1:1, player scale: 16 studs = 5.3 m), no banners (site audit: lamp-post banners removed)."""
    g.box("DRK", x, y, SKIRT, 0.7, 0.7, 16.0 - SKIRT, yaw)
    COLL.append((x, y, 0.0, 0.8, 0.8, 16.0, yaw))
    oct_ = [(x + 2.0 * math.cos(k * math.pi / 4), y + 2.0 * math.sin(k * math.pi / 4)) for k in range(8)]
    g.ring("DRK", oct_, 16.0, 16.8)
    g.cap("DRK", oct_, 16.8)
    g.cap("LIT", oct_, 16.0, down=True)
    LIGHTS.append({"p": (x, y, 15.6), "kind": "street"})


def _palm(x, y, h):
    """A palm: a slightly leaning grey trunk and 9 drooping fronds (kit groups KTW / KTL), player scale."""
    lean = (0.04 * math.cos(x), 0.04 * math.sin(y))
    top = (x + lean[0] * h, y + lean[1] * h, h)
    prev = (x, y, -2.0)
    for k in range(1, 7):
        t = k / 6
        cur = (x + lean[0] * h * t, y + lean[1] * h * t, -2.0 + (h + 2.0) * t)
        g.tube("KTW", prev, cur, 1.3 - 0.4 * t)
        prev = cur
    for j in range(9):
        a = 2 * math.pi * j / 9 + 0.3
        mid = (top[0] + math.cos(a) * 4.5, top[1] + math.sin(a) * 4.5, top[2] + 1.2)
        tip = (top[0] + math.cos(a) * 9.0, top[1] + math.sin(a) * 9.0, top[2] - 2.5)
        sx, sy = -math.sin(a) * 1.4, math.cos(a) * 1.4
        for p0, p1, w0, w1 in ((top, mid, 0.3, 1.0), (mid, tip, 1.0, 0.1)):
            A = (p0[0] - sx * w0, p0[1] - sy * w0, p0[2]); B_ = (p0[0] + sx * w0, p0[1] + sy * w0, p0[2])
            C = (p1[0] + sx * w1, p1[1] + sy * w1, p1[2]); D = (p1[0] - sx * w1, p1[1] - sy * w1, p1[2])
            g.quad("KTL", A, B_, C, D)
    COLL.append((x, y, 0.0, 1.4, 1.4, h, 0.0))


def _rain_tree(x, y, h):
    """A broad tree: trunk, three limbs, a flattened 12-sided crown (KTW / KTL), player scale."""
    g.tube("KTW", (x, y, -2.0), (x, y, h * 0.45), 2.2)
    for j in range(3):
        a = 2 * math.pi * j / 3
        g.tube("KTW", (x, y, h * 0.4), (x + math.cos(a) * 7, y + math.sin(a) * 7, h * 0.7), 1.2)
    R, n = h * 0.55, 12
    zb, zt = h * 0.6, h
    lo = [(x + R * math.cos(2 * math.pi * k / n), y + R * math.sin(2 * math.pi * k / n)) for k in range(n)]
    hi = [(x + R * 0.6 * math.cos(2 * math.pi * (k + 0.5) / n), y + R * 0.6 * math.sin(2 * math.pi * (k + 0.5) / n)) for k in range(n)]
    for k in range(n):
        a_, b_ = lo[k], lo[(k + 1) % n]
        c_ = hi[k]
        g.tri("KTL", (a_[0], a_[1], zb + 2), (b_[0], b_[1], zb + 2), (c_[0], c_[1], zt))
        g.tri("KTL", (b_[0], b_[1], zb + 2), (hi[(k + 1) % n][0], hi[(k + 1) % n][1], zt), (c_[0], c_[1], zt))
        g.tri("KTL", (b_[0], b_[1], zb + 2), (a_[0], a_[1], zb + 2), (x, y, zb))
    g.cap("KTL", hi, zt)
    COLL.append((x, y, 0.0, 2.2, 2.2, h * 0.45, 0.0))


def props():
    pc = V(LAY["plinth_c"])
    for x, y, yaw in LAY.get("lamps", []):
        dv = (x - pc[0], y - pc[1])
        l = math.hypot(*dv)
        if l > 1e-3 and (dv[0] * FACE[0] + dv[1] * FACE[1]) / l > math.cos(math.radians(65)):
            continue
        if ONE:
            with g.keep(x, y, 0.0):
                _lamp(x, y, yaw)
            continue
        g.box("DRK", x, y, SKIRT, 0.7, 0.7, 16.0 - SKIRT, yaw)
        COLL.append((x, y, 0.0, 0.8, 0.8, 16.0, yaw))
        oct_ = [(x + 2.0 * math.cos(k * math.pi / 4), y + 2.0 * math.sin(k * math.pi / 4)) for k in range(8)]
        g.ring("DRK", oct_, 16.0, 16.8)
        g.cap("DRK", oct_, 16.8)
        g.cap("LIT", oct_, 16.0, down=True)
        LIGHTS.append({"p": (x, y, 15.6), "kind": "street"})
        sx, sy = math.cos(yaw), math.sin(yaw)
        for s in (-1, 1):
            g.tube("DRK", (x, y, 14.2), (x + sx * s * 2.4, y + sy * s * 2.4, 14.2), 0.18)
            bc = (x + sx * s * 2.0, y + sy * s * 2.0)
            g.box("RED", bc[0], bc[1], 9.0, 1.7, 0.12, 5.0, yaw + math.pi / 2 * 0 + (math.pi / 2), faces=("+y", "-y", "+x", "-x"))
    for x, y in LAY.get("bollards", []):
        with (g.keep(x, y, 0.0) if ONE else _null()):
            g.box("MUW", x, y, 0.0, 0.5, 0.5, 2.4)
            COLL.append((x, y, 0.0, 0.5, 0.5, 2.4, 0.0))
    if ONE:
        for x, y in LAY.get("palms", []):
            with g.keep(x, y, 0.0):
                _palm(x, y, 24.0 + (abs(x * 7 + y * 3) % 6))
        for x, y in LAY.get("trees", []):
            with g.keep(x, y, 0.0):
                _rain_tree(x, y, 30.0)
    fc0 = V(LAY["front_c"])
    tv = (FACE[1], -FACE[0])
    for along in (-30.0, -19.0, 19.0, 30.0):
        c = (fc0[0] + tv[0] * along + FACE[0] * 11.5, fc0[1] + tv[1] * along + FACE[1] * 11.5)
        yaw = math.atan2(tv[1], tv[0])
        g.box("PGR", c[0], c[1], 0.0, 4.0, 2.0, 1.6, yaw, faces=("+x", "-x", "+y", "-y"))
        g.box("HDG", c[0], c[1], 1.6, 3.6, 1.6, 0.6, yaw)
        COLL.append((c[0], c[1], 0.0, 4.0, 2.0, 1.6, yaw))


# ---------------------------------------------------------------------------------------------------------------------
def melia():
    base = ccw([V(p) for p in LAY["melia_osm"][:-1]])
    inner = offset_poly(base, -2.5)
    g.ring("DRK", base, SKIRT, 0.0)
    # the opaque lobby glass, except in front of the walkable lobby (see-through there: melia_interior)
    fi = _front_edge(inner)[0]
    # 1:1: the lobby is player scale (a KEEP frame at the door), so its openings in the scaled front are 1 / S as long
    KY = (lambda y: DOOR_Y + (y - DOOR_Y) / X1.S) if ONE else (lambda y: y)
    ly0, ly1 = (I26.LY0, I26.LY1) if INT26 else (LOB_Y0, LOB_Y1)
    g.ring("GLL", inner, 0.3, 12.0, skip=_span_skip(fi, inner, KY(ly0), KY(ly1)))
    mullions(inner, 0.3, 12.0, 7.0, 0.5, 0.35, "MUL", edges=[i for i in range(len(inner)) if i != fi])
    g.ring("MEL", inner, 12.0, 14.0)
    g.annulus("CEL", base, inner, 14.0, down=True)
    skin = offset_poly(base, -0.2)
    g.ring("GLP", skin, 14.0, 38.0)
    for z in (14.0, 26.0):
        g.band("MEL", base, z, z + 4.0, 0.6)
    g.band("MEL", base, 38.0, 41.0, 0.6)
    g.annulus("MEL", offset_poly(base, 0.6), base, 41.0)
    g.cap("ROF", base, 40.9)
    # the street storey's collision open at the lobby's door, full walls above
    coll_poly(base, 0.0, 14.0, skip=_span_skip(fi, base, KY(DOOR_Y - DOOR_W / 2 + 0.6), KY(DOOR_Y + DOOR_W / 2 - 0.6)))
    coll_poly(base, 14.0, 27.0)
    # tower C: banded long faces, solid white ends with a dark slot, the name on both long crowns
    C = ccw([V(p) for p in LAY["C"]])
    lens = [math.dist(C[i], C[(i + 1) % 4]) for i in range(4)]
    longs = [i for i in range(4) if lens[i] >= 0.7 * max(lens)]
    shorts = [i for i in range(4) if i not in longs]
    zs, nfl = 41.0, 19
    skin = offset_poly(C, -0.35)
    g.ring("GLM", skin, zs, zs + nfl * FLOOR, edges=longs)
    mullions(skin, zs, zs + nfl * FLOOR, 4.0, 0.45, 0.3, "MUW", edges=longs)
    for k in range(nfl):
        z = zs + k * FLOOR
        g.band("MEL", C, z, z + 3.4, 0.5, edges=longs)
    # hotel rooms at night: few lit (photos 5-10%), warm
    g.lit_bays([("NWH", 1.0)], skin, [(zs + k * FLOOR + 3.4, zs + (k + 1) * FLOOR) for k in range(nfl)], 4.0, 0.08,
               seed=31, edges=longs, run=(1, 2))
    top = zs + nfl * FLOOR
    g.band("MEL", C, zs, top, 0.5, top=False, bottom=False, edges=shorts)
    for i in shorts:
        p, q = C[i], C[(i + 1) % 4]
        n = outward(C, i)
        m = ((p[0] + q[0]) / 2 + n[0] * 0.6, (p[1] + q[1]) / 2 + n[1] * 0.6)
        e = unit((q[0] - p[0], q[1] - p[1]))
        g.box("GLM", m[0], m[1], zs + 3.0, 2.6, 0.2, top - zs - 6.0, math.atan2(e[1], e[0]), faces=("-y",))
    z = top
    g.band("MEL", C, z, z + 16.0, 0.5)
    top = z + 16.0
    g.annulus("MEL", offset_poly(C, 0.5), offset_poly(C, -1.4), top)
    g.ring("CEL", offset_poly(C, -1.4), top - 2.0, top, inward=True)
    g.cap("ROF", offset_poly(C, -1.4), top - 2.0)
    for want in (1, -1):
        best = None
        for i in longs:
            n = outward(C, i)
            if best is None or n[0] * want > best[2][0] * want:
                best = (C[i], C[(i + 1) % 4], n)
        p, q, n = best
        mm = ((p[0] + q[0]) / 2 + n[0] * 0.55, (p[1] + q[1]) / 2 + n[1] * 0.55, top - 13.0)
        right = (-n[1], n[0])
        right = (-right[0], -right[1]) if False else (n[1] * -1 * -1, -n[0]) if False else (-n[1] * -1, n[0] * -1)
        g.text("RDL", LET, "MELIA YANGON", mm, (n[1], -n[0]) if False else (-n[1], n[0]) if False else (n[1] * 0 - n[1], n[0]), 5.0, 0.5, max_w=34)
    # D: the terraced west wing, gardens and a pool on the terraces
    D = [V(p) for p in LAY["D"]]

    def split(poly, a, b):
        p0, p1, p2, p3 = poly
        lerp = lambda u, v, t: (u[0] + (v[0] - u[0]) * t, u[1] + (v[1] - u[1]) * t)
        return [lerp(p0, p1, a), lerp(p0, p1, b), lerp(p3, p2, b), lerp(p3, p2, a)]
    for k, (a, b, nf) in enumerate([(0.0, 0.34, 3), (0.34, 0.67, 6), (0.67, 1.0, 9)]):
        piece = ccw(split(D, a, b))
        sk = offset_poly(piece, -0.3)
        g.ring("GLM", sk, 41.0, 41.0 + nf * FLOOR)
        mullions(sk, 41.0, 41.0 + nf * FLOOR, 4.5, 0.4, 0.3, "MUW")
        for f in range(nf):
            g.band("MEL", piece, 41.0 + f * FLOOR, 41.0 + f * FLOOR + 3.4, 0.5)
        g.lit_bays([("NWH", 1.0)], sk, [(41.0 + f * FLOOR + 3.4, 41.0 + (f + 1) * FLOOR) for f in range(nf)], 4.5, 0.08,
                   seed=40 + k, run=(1, 2))
        z2 = 41.0 + nf * FLOOR
        g.band("MEL", piece, z2, z2 + 2.5, 0.5)
        g.annulus("MEL", offset_poly(piece, 0.5), offset_poly(piece, -0.8), z2 + 2.5)
        tp = offset_poly(piece, -0.8)
        g.ring("RAL", tp, z2 + 2.5, z2 + 4.5)
        g.cap("PAV", tp, z2 + 1.0)
        cxp = sum(p[0] for p in tp) / 4
        cyp = sum(p[1] for p in tp) / 4
        g.box("LAW", cxp - 6, cyp, z2 + 1.0, 10.0, 8.0, 0.5)
        if k == 1:
            g.box("MEL", cxp + 8, cyp, z2 + 1.0, 12.0, 7.0, 0.9)
            g.box("WAT", cxp + 8, cyp, z2 + 1.9, 11.0, 6.0, 0.05, faces=("top",))
    if ONE:
        dN, dS = _front_at(inner, DOOR_Y + DOOR_W / 2), _front_at(inner, DOOR_Y - DOOR_W / 2)
        dm = ((dN[0] + dS[0]) / 2, (dN[1] + dS[1]) / 2)
        with g.keep(dm[0], dm[1], 0.0, zkeep=False):
            melia_interior(base)
        if INT26:
            with g.keep(dm[0], dm[1], 0.0, zkeep=True):
                I26.lobby([g.local(p) for p in base], (_front_at(inner, I26.LY1), _front_at(inner, I26.LY0)))
    else:
        melia_interior(base)


# ---------------------------------------------------------------------------------------------------------------------
# THE MELIÁ INTERIOR (2026-11-16, owner: "myanmar plaza is connected to melia so make melia able to enter too"). Only
# spaces with real photos (vault: "City Legends/2026-11-16 Research - Melia Yangon interior.md"): the lobby with its
# reception, the Lobby Bar, the Elyxr deli, The Market. No corridors, no walkway inside, no Garbo Bar; the link to
# Myanmar Plaza is a CLOSED door. Player scale, about 3 studs a metre.
MELIA_STEP = (LAY.get("ground", {}).get("doors_y", {}).get("melia", 0.0) - LAY.get("ground", {}).get("y0", 0.0)) if ONE else 0.0
MELIA_DROP_X = -133.0                              # the drop-off drive's middle at the door (old model x)
LOB_Y0, LOB_Y1, LOB_X1 = -204.0, -141.0, -22.0   # the lobby: south wall, north wall, east (reception) wall
DOOR_Y, DOOR_W, DOOR_H = -172.5, 12.0, 9.0       # the street door on Kabar Aye Pagoda Road, on the lobby's axis
VOID_Y0, VOID_Y1, VOID_X1 = -192.0, -153.0, -31.0  # the double-height hall; galleries 12 deep N / S, 9 deep E
GAL_Z, GAL_UNDER, CEIL_C, CEIL_G = 18.0, 14.4, 32.0, 29.0


def _front_edge(poly):
    """The edge of the Meliá outline (base or an offset of it) on Kabar Aye Pagoda Road at the lobby (faces west, spans
    the lobby's axis) -> (index, p, q) in ccw order."""
    poly = ccw(poly)
    for i, p, q in edges_of(poly):
        n = outward(poly, i)
        if n[0] < -0.9 and min(p[1], q[1]) < DOOR_Y < max(p[1], q[1]):
            return i, p, q
    raise ValueError("no Melia front edge")


def _front_at(poly, y):
    """The point of the front edge at height y on plan."""
    _, p, q = _front_edge(poly)
    t = (y - p[1]) / (q[1] - p[1])
    return (p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)


def _span_skip(i_edge, poly, ya, yb):
    """skip(p, q) for g.ring / coll_poly: leave open the part of edge i_edge between plan y = ya and yb."""
    poly = ccw(poly)
    P, Q = poly[i_edge], poly[(i_edge + 1) % len(poly)]

    def skip(p, q):
        if math.dist(p, P) > 1e-6 or math.dist(q, Q) > 1e-6:
            return []
        a, b = sorted(((ya - p[1]) / (q[1] - p[1]), (yb - p[1]) / (q[1] - p[1])))
        return [(max(0.0, a), min(1.0, b))]
    return skip


def _qf(grp, pts, nrm):
    """A flat polygon (3+ points, in order) facing nrm."""
    a, b, c = pts[0], pts[1], pts[2]
    u = (b[0] - a[0], b[1] - a[1], b[2] - a[2])
    v = (c[0] - a[0], c[1] - a[1], c[2] - a[2])
    cr = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
    if cr[0] * nrm[0] + cr[1] * nrm[1] + cr[2] * nrm[2] < 0:
        pts = pts[::-1]
    g.poly3(grp, pts)


def _disc_v(grp, c, nrm2, r, n=12):
    """A round plate on a wall: centre c (x, y, z), facing the plan direction nrm2."""
    t = (-nrm2[1], nrm2[0])
    pts = [(c[0] + t[0] * r * math.cos(2 * math.pi * k / n), c[1] + t[1] * r * math.cos(2 * math.pi * k / n),
            c[2] + r * math.sin(2 * math.pi * k / n)) for k in range(n)]
    _qf(grp, pts, (nrm2[0], nrm2[1], 0.0))


def _ngon(cx, cy, r, n=8, a0=0.0):
    return [(cx + r * math.cos(a0 + 2 * math.pi * k / n), cy + r * math.sin(a0 + 2 * math.pi * k / n)) for k in range(n)]


def _cyl(grp, cx, cy, z0, z1, r, n=8, top=True):
    pts = _ngon(cx, cy, r, n, math.pi / n)
    g.ring(grp, pts, z0, z1)
    if top:
        g.cap(grp, pts, z1)


def _L(cx, cy, yaw, dx, dy):
    """A point dx along / dy across a local frame turned by yaw."""
    co, si = math.cos(yaw), math.sin(yaw)
    return (cx + dx * co - dy * si, cy + dx * si + dy * co)


SIDES = ("+x", "-x", "+y", "-y", "top")


def _sofa(cx, cy, face, L, body="SFR", cush="CUS", coll=True):
    """A long low sofa facing the plan angle `face` (seat 0.43 m, back 0.85 m, 0.9 m deep), cushions on it."""
    yaw = face - math.pi / 2
    g.box(body, cx, cy, 0.0, L, 2.7, 1.3, yaw, faces=SIDES)
    p = _L(cx, cy, yaw, 0, -1.05)
    g.box(body, p[0], p[1], 1.3, L, 0.6, 1.3, yaw, faces=SIDES)
    for s in (-1, 1):
        p = _L(cx, cy, yaw, s * (L / 2 - 0.3), 0)
        g.box(body, p[0], p[1], 1.3, 0.6, 2.7, 0.7, yaw, faces=SIDES)
    nc = max(1, int(round((L - 1.2) / 2.6)))
    w = (L - 1.2) / nc
    for k in range(nc):
        u = -(L - 1.2) / 2 + w * (k + 0.5)
        p = _L(cx, cy, yaw, u, 0.25)
        g.box(cush, p[0], p[1], 1.3, w - 0.1, 1.9, 0.35, yaw, faces=SIDES)
        p = _L(cx, cy, yaw, u, -0.55)
        g.box(cush, p[0], p[1], 1.65, w - 0.2, 0.45, 1.0, yaw, faces=SIDES)
    if coll:
        COLL.append((cx, cy, 0.0, L, 2.7, 2.6, yaw))


def _tub(cx, cy, face, body="TUB", frame="OAK"):
    """A round tub armchair on four light-oak legs, its curved back behind (photos: grey-blue upholstery, oak frame)."""
    yaw = face - math.pi / 2
    for dx, dy in ((-0.8, -0.8), (0.8, -0.8), (0.8, 0.8), (-0.8, 0.8)):
        p = _L(cx, cy, yaw, dx, dy)
        g.box(frame, p[0], p[1], 0.0, 0.25, 0.25, 0.45, yaw, faces=("+x", "-x", "+y", "-y"))
    _cyl(body, cx, cy, 0.45, 1.35, 1.25, 8)
    for k in range(5):
        a0 = math.pi + 0.15 + k * (math.pi - 0.3) / 5
        a1 = a0 + (math.pi - 0.3) / 5
        p = _L(cx, cy, yaw, 1.25 * math.cos(a0), 1.25 * math.sin(a0))
        q = _L(cx, cy, yaw, 1.25 * math.cos(a1), 1.25 * math.sin(a1))
        pi_ = _L(cx, cy, yaw, 0.85 * math.cos(a0), 0.85 * math.sin(a0))
        qi = _L(cx, cy, yaw, 0.85 * math.cos(a1), 0.85 * math.sin(a1))
        g.wall(body, q, p, 1.35, 2.5)
        g.wall(body, pi_, qi, 1.35, 2.5)
        g.quad(body, (p[0], p[1], 2.5), (pi_[0], pi_[1], 2.5), (qi[0], qi[1], 2.5), (q[0], q[1], 2.5))
    COLL.append((cx, cy, 0.0, 2.4, 2.4, 2.5, yaw))


def _armchair(cx, cy, face, body, frame="OAK"):
    """A square upholstered armchair with light-oak arms (sage in the bar, ochre in the lobby)."""
    yaw = face - math.pi / 2
    g.box(body, cx, cy, 0.4, 2.3, 2.3, 0.9, yaw, faces=SIDES)
    p = _L(cx, cy, yaw, 0, -0.95)
    g.box(body, p[0], p[1], 1.3, 2.3, 0.4, 1.3, yaw, faces=SIDES)
    for s in (-1, 1):
        p = _L(cx, cy, yaw, s * 1.25, 0.1)
        g.box(frame, p[0], p[1], 1.55, 0.3, 2.1, 0.2, yaw, faces=SIDES + ("bottom",))
        for dy in (-0.9, 0.9):
            p = _L(cx, cy, yaw, s * 1.25, dy)
            g.box(frame, p[0], p[1], 0.0, 0.22, 0.22, 1.55, yaw, faces=("+x", "-x", "+y", "-y"))
    COLL.append((cx, cy, 0.0, 2.6, 2.3, 2.2, yaw))


def _table_round(cx, cy, d, h=2.25, top="OAK", leg="OAK", coll=True):
    pts = _ngon(cx, cy, d / 2, 12)
    g.ring(top, pts, h - 0.15, h)
    g.cap(top, pts, h)
    g.cap(top, pts, h - 0.15, down=True)
    _cyl(leg, cx, cy, 0.0, h - 0.15, 0.18, 6, top=False)
    _cyl(leg, cx, cy, 0.0, 0.1, d / 4, 8)
    if coll:
        COLL.append((cx, cy, 0.0, d * 0.8, d * 0.8, h, 0.0))


def _chair(cx, cy, face, seat="BOR", leg="BTP"):
    """A dining chair on thin dark legs (The Market: burnt orange)."""
    yaw = face - math.pi / 2
    for dx, dy in ((-0.6, -0.6), (0.6, -0.6), (0.6, 0.6), (-0.6, 0.6)):
        p = _L(cx, cy, yaw, dx, dy)
        g.box(leg, p[0], p[1], 0.0, 0.15, 0.15, 1.3, yaw, faces=("+x", "-x", "+y", "-y"))
    g.box(seat, cx, cy, 1.3, 1.5, 1.5, 0.3, yaw, faces=SIDES + ("bottom",))
    p = _L(cx, cy, yaw, 0, -0.68)
    g.box(seat, p[0], p[1], 1.6, 1.5, 0.22, 1.6, yaw, faces=SIDES)


def _orchids(cx, cy, z, h):
    """A white-orchid arrangement: a low green leaf base, thin stems, small white blooms."""
    g.box("LEF", cx, cy, z, 1.0, 1.0, 0.5, faces=SIDES)
    for k, (dx, dy) in enumerate(((-0.25, -0.2), (0.25, 0.15), (0.0, 0.3))):
        hh = h * (0.8 + 0.2 * k)
        g.box("LEF", cx + dx, cy + dy, z + 0.5, 0.08, 0.08, hh, faces=("+x", "-x", "+y", "-y"))
        for j in range(3):
            zz = z + 0.5 + hh * (0.55 + 0.15 * j)
            g.box("ORC", cx + dx + 0.18 * (j - 1), cy + dy, zz, 0.3, 0.3, 0.22, faces=SIDES + ("bottom",))


def _stool(cx, cy, seat="CUS", leg="OAK", h=2.4):
    _cyl(leg, cx, cy, 0.0, h - 0.2, 0.14, 4, top=False)
    _cyl(leg, cx, cy, 0.8, 0.95, 0.55, 6)
    _cyl(seat, cx, cy, h - 0.2, h, 0.65, 8)


def _room(poly, z1, grp, doors=(), skip_edge=None, frame="TEK", h_coll=None):
    """Inward walls round a room (shapely Polygon) from the floor to z1, with door openings: doors = [(x, y, w, h)]
    (an opening w wide and h high where the point lies on a wall; the wall goes on above it). grp: a group or a
    function (p, q, outward normal) -> group. skip_edge(p, q, n) -> True leaves that wall out."""
    pts = ccw(list(poly.exterior.coords)[:-1])
    for i, p, q in edges_of(pts):
        n = outward(pts, i)
        if skip_edge and skip_edge(p, q, n):
            continue
        gw = grp(p, q, n) if callable(grp) else grp
        L = math.dist(p, q)
        if L < 0.05:
            continue
        e = ((q[0] - p[0]) / L, (q[1] - p[1]) / L)
        spans = []
        for (dx, dy, w, h) in doors:
            d = abs((dx - p[0]) * e[1] - (dy - p[1]) * e[0])
            t = (dx - p[0]) * e[0] + (dy - p[1]) * e[1]
            if d < 0.8 and 0 < t < L:
                spans.append(((t - w / 2) / L, (t + w / 2) / L, h, (dx, dy), w))
        from geom3d import _keep_spans
        for a, b in _keep_spans([(s[0], s[1]) for s in spans]):
            pa = (p[0] + (q[0] - p[0]) * a, p[1] + (q[1] - p[1]) * a)
            pb = (p[0] + (q[0] - p[0]) * b, p[1] + (q[1] - p[1]) * b)
            g.wall(gw, pa, pb, 0.0, z1, inward=True)
            coll_wall(pa, pb, 0.0, h_coll or z1, 0.8, inward=(-n[0], -n[1]))
        for a, b, h, c, w in spans:
            pa = (p[0] + (q[0] - p[0]) * a, p[1] + (q[1] - p[1]) * a)
            pb = (p[0] + (q[0] - p[0]) * b, p[1] + (q[1] - p[1]) * b)
            g.wall(gw, pa, pb, h, z1, inward=True)
            coll_wall(pa, pb, h, (h_coll or z1) - h, 0.8, inward=(-n[0], -n[1]))
            if frame:
                # a timber door frame: jambs and head through the wall
                yaw = math.atan2(e[1], e[0])
                for s in (-1, 1):
                    jc = (c[0] + e[0] * s * (w / 2 + 0.3), c[1] + e[1] * s * (w / 2 + 0.3))
                    g.box(frame, jc[0], jc[1], 0.0, 0.6, 1.6, h + 0.6, yaw, faces=SIDES)
                g.box(frame, c[0], c[1], h, w + 1.2, 1.6, 0.6, yaw, faces=SIDES + ("bottom",))


def _edge_of(poly, test):
    """The longest edge of a polygon whose outward normal passes test(n) -> (p, q, n) or None."""
    pts = ccw(list(poly.exterior.coords)[:-1])
    best = None
    for i, p, q in edges_of(pts):
        n = outward(pts, i)
        if test(n) and (best is None or math.dist(p, q) > math.dist(best[0], best[1])):
            best = (p, q, n)
    return best


def _downlights(shape, z, step, r=0.45, grp="LIT"):
    x0, y0, x1, y1 = shape.bounds
    pp = shape.buffer(-1.5)
    y = y0 + step / 2
    while y < y1:
        x = x0 + step / 2
        while x < x1:
            if pp.contains(Point(x, y)):
                g.cap(grp, _ngon(x, y, r, 8), z - 0.03, down=True)
            x += step
        y += step


def melia_interior(base):
    B = Polygon(base)
    R3 = B.buffer(-3.0, join_style=2)
    R25 = B.buffer(-2.5, join_style=2)
    inner = offset_poly(base, -2.5)
    n_f = outward(ccw(inner), _front_edge(inner)[0])           # the front's outward normal (toward the road)
    e_f = (-n_f[1], n_f[0])                                    # along the front, north -> south is -e_f ... see below
    _, fp, fq = _front_edge(inner)
    e_f = unit((fq[0] - fp[0], fq[1] - fp[1]))                 # along the front, north -> south
    yaw_f = math.atan2(e_f[1], e_f[0])

    # ---- 1. the street front: see-through glass in front of the lobby, the door, granite columns, the canopy ----
    nA, sA = (_front_at(inner, I26.LY1), _front_at(inner, I26.LY0)) if INT26 else (_front_at(inner, LOB_Y1), _front_at(inner, LOB_Y0))
    dN, dS = _front_at(inner, DOOR_Y + DOOR_W / 2), _front_at(inner, DOOR_Y - DOOR_W / 2)
    g.wall("GLS", nA, dN, 0.3, 12.0)
    g.wall("GLS", dS, sA, 0.3, 12.0)
    g.wall("GLS", dN, dS, DOOR_H + 0.6, 12.0)
    g.wall("DRK", nA, sA, 0.0, 0.3)
    for c in (dN, dS):
        g.box("DRK", c[0], c[1], 0.0, 0.6, 1.2, DOOR_H + 0.6, yaw_f, faces=SIDES)
    dm = ((dN[0] + dS[0]) / 2, (dN[1] + dS[1]) / 2)
    g.box("DRK", dm[0], dm[1], DOOR_H, DOOR_W + 0.6, 1.2, 0.6, yaw_f, faces=SIDES + ("bottom",))
    Lf = math.dist(nA, sA)
    s = 3.5
    while s < Lf - 1.0:
        if abs(s - math.dist(nA, dm)) > DOOR_W / 2 + 0.8:
            c = (nA[0] + e_f[0] * s, nA[1] + e_f[1] * s)
            g.box("MUL", c[0], c[1], 0.3, 0.35, 0.5, 11.7, yaw_f, faces=("+x", "-x", "+y", "-y"))
        s += 7.0
    # the band between the ground-floor glass and the upper glass, seen from inside; a sill over the gap behind it
    g.wall("DRK", nA, sA, 11.9, GAL_UNDER, inward=True)
    g.quad("DRK", (nA[0], nA[1], 14.05), (sA[0], sA[1], 14.05),
           (sA[0] + n_f[0] * 2.3, sA[1] + n_f[1] * 2.3, 14.05), (nA[0] + n_f[0] * 2.3, nA[1] + n_f[1] * 2.3, 14.05))
    # a row of dark granite columns (0.8 m) in front of the glass, between the glass and the facade line
    for u in (0.1, 0.3, 0.7, 0.9):
        c = (nA[0] + (sA[0] - nA[0]) * u + n_f[0] * 1.25, nA[1] + (sA[1] - nA[1]) * u + n_f[1] * 1.25)
        g.box("DRK", c[0], c[1], 0.0, 2.4, 2.4, 12.0, yaw_f, faces=("+x", "-x", "+y", "-y"))
    # the deep canopy, its underside lit warm white, MELIA YANGON on its front edge (photo 51241)
    dep, half = 8.0, 13.0
    if ONE:
        # 1:1: the canopy reaches over the drop-off drive (site audit fix 6: the drive along x ~ -133 at the door)
        dep = max(8.0, (dm[0] - MELIA_DROP_X) * X1.S + 9.0)
    ca = (dm[0] - e_f[0] * half, dm[1] - e_f[1] * half)
    cb = (dm[0] + e_f[0] * half, dm[1] + e_f[1] * half)
    out = 2.5 + dep
    slab = [ca, (ca[0] + n_f[0] * out, ca[1] + n_f[1] * out), (cb[0] + n_f[0] * out, cb[1] + n_f[1] * out), cb]
    slab = ccw(slab)
    g.cap("FAS", slab, 12.6)
    g.cap("SOF", slab, 11.2, down=True)
    g.ring("FAS", slab, 11.2, 12.6)
    for c0 in (ca, cb):
        c = (c0[0] + n_f[0] * (out - 1.4) - e_f[0] * 0, c0[1] + n_f[1] * (out - 1.4))
        c = (c[0] + (dm[0] - c0[0]) * 0.12, c[1] + (dm[1] - c0[1]) * 0.12)
        g.box("DRK", c[0], c[1], SKIRT, 1.8, 1.8, 11.2 - SKIRT, yaw_f, faces=("+x", "-x", "+y", "-y"))
        COLL.append((c[0], c[1], 0.0, 1.8, 1.8, 11.2, yaw_f))
    if ONE and MELIA_STEP < -0.3:
        # 1:1: the drive is MELIA_STEP below the floor at the door (the site slopes ~3 m north to south): a landing
        # outside the door and granite steps down to the drop-off, 0.6-0.7 studs each (heights here are pre-map: / KZ)
        KZ = 16.5 / 14.0
        nst = int(math.ceil(-MELIA_STEP / 0.7))
        rz = -MELIA_STEP / nst
        d_land = 6.0
        for k in range(nst):
            d0, d1 = (0.0, 2.5 + d_land) if k == 0 else (2.5 + d_land + (k - 1) * 1.1, 2.5 + d_land + k * 1.1)
            top = -rz * k
            mid = ((d0 + d1) / 2)
            c = (dm[0] + n_f[0] * mid, dm[1] + n_f[1] * mid)
            zb = (-MELIA_STEP - 1.0 + top) * 0 + MELIA_STEP - 1.0
            if k == 0:
                c = (dm[0] + n_f[0] * (2.5 + (2.5 + d_land)) / 2, dm[1] + n_f[1] * (2.5 + (2.5 + d_land)) / 2)
                d0 = 2.5
            g.box("MWH", c[0], c[1], zb / KZ, 2 * half + 4.0, d1 - d0, (top - zb) / KZ, yaw_f,
                  faces=("+x", "-x", "+y", "-y", "top"))
            COLL.append((c[0], c[1], zb / KZ, 2 * half + 4.0, d1 - d0, (top - zb) / KZ, yaw_f))
    for u in (-0.5, 0.5):
        LIGHTS.append({"p": (dm[0] + e_f[0] * half * u + n_f[0] * 6, dm[1] + e_f[1] * half * u + n_f[1] * 6, 10.6),
                       "kind": "soffit"})
    right = (-n_f[1], n_f[0])
    org = (dm[0] + n_f[0] * (out - 0.6), dm[1] + n_f[1] * (out - 0.6), 12.6)
    g.text("RDL", LET, "MELIA YANGON", org, right, 2.4, 0.4, max_w=2 * half - 3)
    if INT26:
        return                                   # the hall itself: mc_int2026.lobby

    # ---- 2. the lobby (photos L1-L3): about 21 x 27 m here (photos ~25 x 30 m; the footprint is 21 m wide) ----
    LOB = sbox(-200.0, LOB_Y0, LOB_X1, LOB_Y1).intersection(R25)
    g.capshape("MWH", sbox(-200.0, LOB_Y0, LOB_X1, LOB_Y1).intersection(B), 0.05)
    COLL.extend(raster_boxes(sbox(-200.0, LOB_Y0, LOB_X1, LOB_Y1).intersection(B), -1.0, 0.05, 4.0))
    lob_doors = [(-35.0, LOB_Y1, 10.0, 10.0), (-85.0, LOB_Y0, 9.0, 9.0)]   # to The Market (N), to the Lobby Bar (S)
    is_front = lambda p, q, n: n[0] < -0.9 and min(p[0], q[0]) < -90
    _room(LOB, CEIL_G, "TEK", lob_doors, skip_edge=is_front)
    xwn, xws = _front_at(inner, VOID_Y1)[0], _front_at(inner, VOID_Y0)[0]
    VOID = Polygon([(xws, VOID_Y0), (VOID_X1, VOID_Y0), (VOID_X1, VOID_Y1), (xwn, VOID_Y1)])
    GAL = LOB.difference(VOID)
    # the gallery on three sides: white marble on top, timber-veneer soffit over the reception, white elsewhere
    g.capshape("MWH", GAL, GAL_Z)
    east = GAL.intersection(sbox(VOID_X1, -300, 0, 0))
    g.capshape("TKC", east, GAL_UNDER, down=True)
    g.capshape("CEL", GAL.difference(east), GAL_UNDER, down=True)
    COLL.extend(raster_boxes(GAL, GAL_UNDER, GAL_Z, 3.0))
    vp = ccw(list(VOID.exterior.coords)[:-1])
    not_front = [i for i in range(4) if outward(vp, i)[0] > -0.9]
    g.ring("TEK", vp, GAL_UNDER, GAL_Z, inward=True, edges=not_front)       # the solid timber gallery band
    g.ring("TEK", vp, GAL_Z, GAL_Z + 0.25, inward=True, edges=not_front)
    # glass balustrade with a timber handrail, open where the stair arrives on the east gallery
    bal = [((xws, VOID_Y0 - 0.3), (VOID_X1 + 0.3, VOID_Y0 - 0.3)),
           ((VOID_X1 + 0.3, VOID_Y0 + 6.0), (VOID_X1 + 0.3, VOID_Y1 + 0.3)),
           ((VOID_X1 + 0.3, VOID_Y1 + 0.3), (xwn, VOID_Y1 + 0.3))]
    for p, q in bal:
        g.wall("RAL", p, q, GAL_Z, GAL_Z + 3.3)
        g.tube("TEK", (p[0], p[1], GAL_Z + 3.4), (q[0], q[1], GAL_Z + 3.4), 0.35)
        coll_wall(p, q, GAL_Z, 3.8, 0.4)
    # ceilings: white flat centre at 32 with a cove of light, 29 over the galleries, round downlights
    g.capshape("CEL", VOID, CEIL_C, down=True)
    g.capshape("CEL", GAL, CEIL_G, down=True)
    g.ring("CEL", vp, CEIL_G, CEIL_C, inward=True, edges=not_front)
    g.ring("LIT", offset_poly(vp, -0.05), CEIL_C - 0.6, CEIL_C - 0.2, inward=True, edges=not_front)
    _downlights(VOID, CEIL_C, 9.0)
    _downlights(GAL, CEIL_G, 9.0)
    _downlights(GAL.intersection(sbox(-200, -300, VOID_X1, 0)), GAL_UNDER, 8.0)
    for x in (-27.0,):
        for y in (-184.0, -178.0, -172.5, -167.0, -161.0):
            g.cap("LIT", _ngon(x, y, 0.4, 4, math.pi / 4), GAL_UNDER - 0.03, down=True)   # square downlights
    # four big square teak columns with a grey stone strip, black-and-gold grid screens between each pair
    for y, ny in ((VOID_Y1, -1), (VOID_Y0, 1)):
        for x in (-80.0, -58.0):
            g.box("TEK", x, y, 0.0, 3.6, 3.6, CEIL_C, faces=("+x", "-x", "+y", "-y"))
            g.box("GST", x, y + ny * 1.8, 0.0, 1.0, 0.16, CEIL_C, faces=("+x", "-x", "+y", "-y"))
            COLL.append((x, y, 0.0, 3.6, 3.6, CEIL_C, 0.0))
        x0s, x1s = -78.2, -59.8
        L = x1s - x0s
        g.box("SBK", (x0s + x1s) / 2, y, 0.0, L, 0.3, 9.0, faces=SIDES)
        ncx, ncz = 12, 6
        for i in range(ncx):
            for j in range(ncz):
                if (i + j) % 2:
                    continue
                xc = x0s + L * (i + 0.5) / ncx
                zc = 9.0 * (j + 0.5) / ncz
                for sgn in (-1, 1):
                    yy = y + sgn * 0.17
                    pts = [(xc - 0.5, yy, zc - 0.5), (xc + 0.5, yy, zc - 0.5), (xc + 0.5, yy, zc + 0.5), (xc - 0.5, yy, zc + 0.5)]
                    _qf("SGD", pts, (0, sgn, 0))
        COLL.append(((x0s + x1s) / 2, y, 0.0, L, 0.4, 9.0, 0.0))
    # the spiral crystal chandelier: an inverted cone of clear glass rods, 12 tall, 10.5 across, bottom at 16.5
    ccx, ccy = -69.0, (VOID_Y0 + VOID_Y1) / 2
    for strand in (0.0, math.pi):
        nrod = 80
        for k in range(nrod):
            sk = k / (nrod - 1)
            ang = strand + 2 * math.pi * 3.0 * sk
            r = 5.25 - 3.75 * sk
            zt = 28.5 - 9.0 * sk
            x, y = ccx + r * math.cos(ang), ccy + r * math.sin(ang)
            g.tube("CRY", (x, y, zt), (x, y, zt - 3.0), 0.2)
    g.cap("STL", _ngon(ccx, ccy, 5.6, 16), 28.6, down=True)
    g.ring("STL", _ngon(ccx, ccy, 5.6, 16), 28.6, 29.0)
    g.tube("STL", (ccx, ccy, 29.0), (ccx, ccy, CEIL_C), 0.3)
    g.cap("LIT", _ngon(ccx, ccy, 1.2, 8), 28.55, down=True)
    # the round rug and the tall flower table with three orchid arrangements
    g.cap("RUG", _ngon(ccx, ccy, 8.0, 20), 0.1)
    # a rectangular frame table about 1 m high: four legs, rails, a top
    for dx, dy in ((-2.35, -0.85), (2.35, -0.85), (2.35, 0.85), (-2.35, 0.85)):
        g.box("OAK", ccx + dx, ccy + dy, 0.1, 0.3, 0.3, 2.8, faces=("+x", "-x", "+y", "-y"))
    g.box("OAK", ccx, ccy, 2.75, 5.0, 2.0, 0.35, faces=SIDES + ("bottom",))
    for dy in (-0.85, 0.85):
        g.box("OAK", ccx, ccy + dy, 0.5, 4.4, 0.2, 0.2, faces=SIDES + ("bottom",))
    COLL.append((ccx, ccy, 0.0, 5.0, 2.0, 3.1, 0.0))
    for dx in (-1.6, 0.0, 1.6):
        _orchids(ccx + dx, ccy, 3.1, 1.6 if dx == 0 else 1.0)
    # the reception: a white marble desk in two sections on a black plinth, the glossy black wall with white lines
    for y0, y1 in ((-183.0, -173.0), (-172.0, -162.0)):
        yc = (y0 + y1) / 2
        g.box("BTP", -30.0, yc, 0.0, 2.1, y1 - y0 - 0.3, 0.3, faces=("+x", "-x", "+y", "-y"))
        g.box("MDK", -30.0, yc, 0.3, 2.4, y1 - y0, 3.0, faces=SIDES)
        COLL.append((-30.0, yc, 0.0, 2.4, y1 - y0, 3.3, 0.0))
    g.box("BKG", LOB_X1 - 0.2, -172.5, 0.0, 0.4, 27.0, GAL_UNDER, faces=("-x", "+y", "-y"))
    for j in range(5):
        prev = None
        for k in range(31):
            u = k / 30
            yy = -185.5 + 25.0 * u
            zz = 0.6 + j * 1.6 + 6.0 * u + 0.9 * math.sin(2 * math.pi * (u * 1.3 + j * 0.17))
            cur = (yy, zz)
            if prev:
                xw = LOB_X1 - 0.43
                _qf("LIT", [(xw, prev[0], prev[1] - 0.12), (xw, cur[0], cur[1] - 0.12), (xw, cur[0], cur[1] + 0.12),
                            (xw, prev[0], prev[1] + 0.12)], (-1, 0, 0))
            prev = cur
    for y in (-187.5, -157.5):
        g.box("BTP", LOB_X1 - 1.0, y, 0.0, 2.0, 2.0, GAL_UNDER, faces=("+x", "-x", "+y", "-y"))
        COLL.append((LOB_X1 - 1.0, y, 0.0, 2.0, 2.0, GAL_UNDER, 0.0))
    # left of the reception: a book-matched white marble wall; tall dark-grey planters with orchids
    g.box("MDK", LOB_X1 - 0.1, -149.0, 0.0, 0.2, 13.0, GAL_UNDER, faces=("-x",))
    for y in (-153.5, -191.0):
        _cyl("GST", -26.0, y, 0.0, 3.6, 1.0, 8)
        _orchids(-26.0, y, 3.6, 1.4)
        COLL.append((-26.0, y, 0.0, 2.0, 2.0, 3.6, 0.0))
    # the white stair up to the gallery (back right in photo L2): along the south side, arriving on the east gallery
    nst, rise = 24, GAL_Z / 24
    sx0 = VOID_X1 - nst * 1.0
    for k in range(nst):
        x0 = sx0 + k * 1.0
        g.box("MWH", x0 + 0.5, VOID_Y0 + 3.0, 0.0, 1.0, 6.0, (k + 1) * rise, faces=("-x", "+y", "-y", "top"))
        COLL.append((x0 + 0.5, VOID_Y0 + 3.0, 0.0, 1.0, 6.0, (k + 1) * rise, 0.0))
    ys = VOID_Y0 + 6.05
    _qf("RAL", [(sx0, ys, rise), (VOID_X1, ys, GAL_Z), (VOID_X1, ys, GAL_Z + 3.3), (sx0, ys, rise + 3.3)], (0, 1, 0))
    _qf("RAL", [(sx0, ys, rise), (VOID_X1, ys, GAL_Z), (VOID_X1, ys, GAL_Z + 3.3), (sx0, ys, rise + 3.3)], (0, -1, 0))
    g.tube("TEK", (sx0, ys, rise + 3.4), (VOID_X1, ys, GAL_Z + 3.4), 0.35)
    for k in range(0, nst, 4):
        COLL.append((sx0 + k + 2.0, ys, 0.0, 4.0, 0.4, (k + 4) * rise + 3.5, 0.0))
    # lounge seating: rust sofas with grey cushions, grey-blue tub chairs, ochre accent chairs, round oak tables
    for y, f in ((LOB_Y1 - 1.6, -math.pi / 2), (LOB_Y0 + 1.6, math.pi / 2)):     # the bays behind the screens
        _sofa(-69.0, y, f, 12.0)
        ty = y + (-1 if f < 0 else 1) * 4.6
        _table_round(-69.0, ty, 2.7)
        for dx in (-3.6, 3.6):
            _tub(-69.0 + dx, ty + (-1 if f < 0 else 1) * 3.2, -f)
    for y, f in ((-160.5, -math.pi / 2), (-184.5, math.pi / 2)):                   # either side of the axis, by the door
        _sofa(-92.0, y + (1.5 if f < 0 else -1.5), f, 10.0)
        _table_round(-92.0, y - (2.2 if f < 0 else -2.2), 3.3)
        _armchair(-86.0, y - (2.2 if f < 0 else -2.2), math.pi, "OCH")
    for (x, y) in ((-46.0, -160.0),):                                              # tub chairs near the reception
        _table_round(x, y, 2.7)
        for a in (0, 1, 2, 3):
            ang = a * math.pi / 2 + math.pi / 4
            _tub(x + 3.2 * math.cos(ang), y + 3.2 * math.sin(ang), ang + math.pi)
    _table_round(-46.0, -180.5, 2.7)
    _armchair(-49.5, -180.5, 0.0, "OCH")
    _armchair(-42.5, -180.5, math.pi, "OCH")
    # the closed door to Myanmar Plaza (owner rule: the covered walkway has no photos, so it stays shut): a pair of
    # teak door panels in a dark frame on the north wall, MYANMAR PLAZA over it
    mx = -90.0
    wy = LOB_Y1 - 0.02
    g.box("DRK", mx, wy - 0.25, 0.0, 9.4, 0.5, 9.0, faces=("-y", "+x", "-x", "top"))
    for s in (-1, 1):
        g.box("TEK", mx + s * 2.1, wy - 0.55, 0.0, 4.0, 0.15, 8.4, faces=("-y", "+x", "-x", "top"))
        g.box("STL", mx + s * 0.45, wy - 0.7, 3.0, 0.2, 0.15, 2.6, faces=("-y", "+x", "-x"))
    g.text("RDL", LET, "MYANMAR PLAZA", (mx, wy - 0.3, 9.6), (1.0, 0.0), 1.1, 0.15, max_w=9.0)
    # lights (warm "lobby" kind)
    for p in ((ccx, ccy, 20.0), (-92.0, ccy, 10.0), (-46.0, ccy, 10.0), (-69.0, -147.0, 11.0), (-69.0, -198.0, 11.0),
              (-27.0, ccy, 11.0), (-69.0, -147.0, 26.0), (-69.0, -198.0, 26.0), (-26.5, ccy, 26.0)):
        LIGHTS.append({"p": p, "kind": "lobby"})

    # ---- 3. the Lobby Bar (photos B1, B2): about 19 x 14 m here (photos ~25 x 10 m) ----
    BAR = sbox(-200.0, -300.0, -50.0, LOB_Y0 - 0.4).intersection(R3)
    g.capshape("TRZ", BAR, 0.05)
    COLL.extend(raster_boxes(BAR, -1.0, 0.05, 4.0))
    zb = 11.4
    window = lambda p, q, n: n[1] < -0.5                       # the long glazed side (south)
    wall_grp = lambda p, q, n: "MDK" if n[1] > 0.9 else "TEK"  # white marble wall opposite the glass

    _room(BAR, zb, wall_grp, [(-85.0, LOB_Y0 - 0.4, 9.0, 9.0), (-50.0, -214.4, 20.0, 9.0)], skip_edge=window,
          frame=None)
    pts = ccw(list(BAR.exterior.coords)[:-1])
    for i, p, q in edges_of(pts):
        n = outward(pts, i)
        if n[1] < -0.5:
            g.wall("GLS", p, q, 0.1, zb)
            coll_wall(p, q, 0.0, zb, 0.6, inward=(-n[0], -n[1]))
            L = math.dist(p, q)
            e = unit((q[0] - p[0], q[1] - p[1]))
            k = 1
            while k * 4.5 < L - 1.0:
                c = (p[0] + e[0] * k * 4.5 - n[0] * 0.3, p[1] + e[1] * k * 4.5 - n[1] * 0.3)
                g.box("MUL", c[0], c[1], 0.1, 0.35, 0.5, zb - 0.1, math.atan2(e[1], e[0]), faces=("+x", "-x", "+y", "-y"))
                k += 1
    g.capshape("CEL", BAR, zb, down=True)
    _downlights(BAR, zb, 8.0)
    # the bar at the far (west) end: amber back-lit onyx front, black stone top, glass shelves behind
    bx_, by0, by1 = -100.0, -229.5, -214.5
    g.box("BTP", bx_, (by0 + by1) / 2, 0.0, 2.4, by1 - by0, 3.0, faces=SIDES)
    g.box("AMB", bx_ + 1.25, (by0 + by1) / 2, 0.3, 0.1, by1 - by0 - 0.4, 2.5, faces=("+x",))
    g.box("BTP", bx_ + 0.2, (by0 + by1) / 2, 3.0, 3.2, by1 - by0 + 0.6, 0.35, faces=SIDES + ("bottom",))
    COLL.append((bx_, (by0 + by1) / 2, 0.0, 2.8, by1 - by0, 3.35, 0.0))
    for k in range(4):
        _stool(bx_ + 3.6, by0 + 2.0 + k * 3.6, seat="CUS")
    shx = -106.2
    for y in (by0 + 0.5, (by0 + by1) / 2, by1 - 0.5):
        g.box("STL", shx, y, 0.0, 0.25, 0.25, 9.5, faces=("+x", "-x", "+y", "-y"))
    for zz in (3.2, 5.2, 7.2, 9.2):
        g.box("RAL", shx, (by0 + by1) / 2, zz, 1.4, by1 - by0, 0.12, faces=("top", "bottom", "+x"))
        if zz < 9:
            for k in range(9):
                gb = ("PRA", "PRE", "PRF", "BTP", "LQG")[(k + int(zz)) % 5]
                g.box(gb, shx, by0 + 1.2 + k * 1.55, zz + 0.12, 0.45, 0.45, 1.3, faces=SIDES)
    COLL.append((shx, (by0 + by1) / 2, 0.0, 1.6, by1 - by0, 9.5, 0.0))
    g.box("TEK", -103.5, by1 + 2.4, 0.0, 2.4, 2.4, zb, faces=("+x", "-x", "+y", "-y"))
    g.box("BTP", -103.5, by0 - 2.4, 0.0, 2.4, 2.4, zb, faces=("+x", "-x", "+y", "-y"))
    COLL.append((-103.5, by1 + 2.4, 0.0, 2.4, 2.4, zb, 0.0))
    COLL.append((-103.5, by0 - 2.4, 0.0, 2.4, 2.4, zb, 0.0))
    # round Burmese lacquer plates on the white marble wall: red, green, black, orange
    wyb = LOB_Y0 - 0.4 - 0.05
    plates = [(-104.0, 6.0, 1.1, "LQR"), (-99.5, 8.2, 0.7, "LQG"), (-96.0, 5.4, 0.9, "BTP"), (-92.5, 8.0, 1.2, "BOR"),
              (-78.0, 6.2, 1.0, "LQG"), (-74.0, 8.4, 0.6, "LQR"), (-70.0, 5.6, 1.2, "BTP"), (-65.0, 7.8, 0.8, "LQR"),
              (-61.0, 5.2, 0.7, "BOR"), (-57.0, 7.4, 1.1, "LQG")]
    for x, z, r, gp in plates:
        _disc_v(gp, (x, wyb, z), (0, -1), r)
    # sage armchairs round light-oak tables; grey sofas by the window; a low slatted oak screen
    for (x, y) in ((-88.0, -215.0), (-68.0, -214.0), (-84.0, -233.0), (-64.0, -229.0)):
        _table_round(x, y, 2.4)
        for a in (0.3, 0.3 + 2.1, 0.3 + 4.2):
            _armchair(x + 3.0 * math.cos(a), y + 3.0 * math.sin(a), a + math.pi, "SAG")
    pw, qw, nw = _edge_of(BAR, lambda n: n[1] < -0.5)
    ew = unit((qw[0] - pw[0], qw[1] - pw[1]))
    Lw = math.dist(pw, qw)
    for u in (0.32, 0.68):
        c = (pw[0] + ew[0] * Lw * u - nw[0] * 3.2, pw[1] + ew[1] * Lw * u - nw[1] * 3.2)
        _sofa(c[0], c[1], math.atan2(-nw[1], -nw[0]), 9.0, body="CUS", cush="TUB")
    for k in range(14):
        g.box("OAK", -76.0, -219.0 - k * 0.75, 0.0, 0.3, 0.3, 3.6, faces=("+x", "-x", "+y", "-y", "top"))
    g.box("OAK", -76.0, -219.0 - 13 * 0.375, 3.5, 0.4, 13 * 0.75 + 0.3, 0.2, faces=SIDES + ("bottom",))
    COLL.append((-76.0, -219.0 - 13 * 0.375, 0.0, 0.5, 13 * 0.75 + 0.3, 3.7, 0.0))
    for p in ((-98.0, -222.0, 9.0), (-78.0, -214.0, 9.0), (-74.0, -232.0, 9.0), (-58.0, -222.0, 9.0)):
        LIGHTS.append({"p": p, "kind": "lobby"})

    # ---- 4. the Elyxr deli (photos B3, B4): a glazed teak-slat shopfront on the lounge, about 6 x 6.5 m ----
    CAF = sbox(-50.0, -224.4, -32.0, LOB_Y0 - 0.4).intersection(R3)
    zc = 9.0
    g.capshape("WTL", CAF, 0.05)
    COLL.extend(raster_boxes(CAF, -1.0, 0.05, 3.0))
    _room(CAF, zc, "PLM", skip_edge=lambda p, q, n: n[0] < -0.9, frame=None)
    g.capshape("CEL", CAF, zc, down=True)
    _downlights(CAF, zc, 6.0)
    fy0, fy1, gy0, gy1 = -224.4, LOB_Y0 - 0.4, -216.6, -212.0
    for a, b in ((fy0, gy0), (gy1, fy1)):
        g.wall("GLS", (-50.0, a), (-50.0, b), 0.1, zc)
        coll_wall((-50.0, a), (-50.0, b), 0.0, zc, 0.4)
    y = fy0 + 0.2
    while y < fy1:
        if not (gy0 - 0.3 < y < gy1 + 0.3):
            g.box("TEK", -50.35, y, 0.0, 0.5, 0.35, zc, faces=("+x", "-x", "+y", "-y"))
        y += 1.6
    for y in (gy0 - 0.2, gy1 + 0.2):
        g.box("TEK", -50.2, y, 0.0, 0.8, 0.4, zc, faces=("+x", "-x", "+y", "-y"))
    g.box("TEK", -50.3, (fy0 + fy1) / 2, zc - 1.2, 0.6, fy1 - fy0, 1.2, faces=("-x", "bottom"))
    # the counter: black stone top on oak, a glass display with pastries; back-lit oak shelves with bread
    g.box("OAK", -39.0, -214.0, 0.0, 2.4, 10.0, 3.0, faces=SIDES)
    g.box("BTP", -39.0, -214.0, 3.0, 2.8, 10.4, 0.25, faces=SIDES + ("bottom",))
    g.box("GLS", -39.6, -214.0, 3.25, 1.4, 9.0, 1.5, faces=SIDES)
    for k in range(6):
        g.box("BRD", -39.6, -217.8 + k * 1.5, 3.3, 0.8, 0.9, 0.45, faces=SIDES)
    COLL.append((-39.0, -214.0, 0.0, 2.8, 10.4, 4.75, 0.0))
    for zz in (3.4, 5.2, 7.0):
        g.box("OAK", -33.6, -214.0, zz, 1.2, 15.0, 0.2, faces=SIDES + ("bottom",))
        g.box("LIT", -33.05, -214.0, zz + 0.25, 0.05, 15.0, 1.3, faces=("-x",))
        for k in range(8):
            g.box("BRD", -33.7, -220.5 + k * 1.85, zz + 0.2, 0.8, 1.2, 0.6, faces=SIDES)
    for (x, y) in ((-45.5, -208.5), (-45.5, -220.0)):
        _table_round(x, y, 2.1, top="WAL", leg="BTP")
        _chair(x, y - 2.3, math.pi / 2, seat="CUS")
        _chair(x, y + 2.3, -math.pi / 2, seat="CUS")
    LIGHTS.append({"p": (-41.0, -214.4, 7.5), "kind": "lobby"})

    # ---- 5. The Market (photos R1-R3): about 21 x 20 m here (photos ~30 x 18 m) ----
    # the mall's white-roof block reaches over the Meliá's north end (to y ~ -98): the two buildings touch there, so
    # the restaurant stops 3 short of it
    WR = Polygon(ccw([V(p) for p in LAY["whiteroof"]])).buffer(3.0, join_style=2)
    MKT = sbox(-48.0, LOB_Y1 + 0.4, 60.0, 0.0).intersection(R3).difference(WR)
    if MKT.geom_type != "Polygon":
        MKT = max(MKT.geoms, key=lambda G: G.area)
    zm = 12.0
    g.capshape("MFL", MKT, 0.05)
    COLL.extend(raster_boxes(MKT, -1.0, 0.05, 4.0))
    _room(MKT, zm, "TEK", [(-35.0, LOB_Y1 + 0.4, 10.0, 10.0)], frame=None)
    g.capshape("MCO", MKT, zm, down=True)
    # the dark-stained timber beam grid
    x0m, y0m, x1m, y1m = MKT.bounds
    for k in range(int((x1m - x0m) / 7.5) + 1):
        x = x0m + 3.0 + k * 7.5
        seg = LineString([(x, y0m - 1), (x, y1m + 1)]).intersection(MKT)
        for G in ([seg] if seg.geom_type == "LineString" else getattr(seg, "geoms", [])):
            if G.geom_type == "LineString" and G.length > 1:
                (ax, ay), (bx2, by2) = G.coords[0], G.coords[-1]
                g.box("MBM", x, (ay + by2) / 2, zm - 1.2, 0.9, abs(by2 - ay), 1.2, faces=("bottom", "+x", "-x"))
    for k in range(int((y1m - y0m) / 7.5) + 1):
        y = y0m + 3.0 + k * 7.5
        seg = LineString([(x0m - 1, y), (x1m + 1, y)]).intersection(MKT)
        for G in ([seg] if seg.geom_type == "LineString" else getattr(seg, "geoms", [])):
            if G.geom_type == "LineString" and G.length > 1:
                (ax, ay), (bx2, by2) = G.coords[0], G.coords[-1]
                g.box("MBM", (ax + bx2) / 2, y, zm - 1.25, abs(bx2 - ax), 0.9, 1.2, faces=("bottom", "+y", "-y"))
    # the bar on the left: dark wood top, blue-and-white tile front; a strip of the same tiles in the floor
    mbx, mby0, mby1 = -44.0, -134.0, -114.0
    g.box("MBM", mbx, (mby0 + mby1) / 2, 0.0, 2.4, mby1 - mby0, 3.0, faces=("-x", "+y", "-y", "top"))
    g.box("MBM", mbx + 0.3, (mby0 + mby1) / 2, 3.0, 3.2, mby1 - mby0 + 0.6, 0.3, faces=SIDES + ("bottom",))
    g.box("TLW", mbx + 1.22, (mby0 + mby1) / 2, 0.0, 0.05, mby1 - mby0, 3.0, faces=("+x",))
    ncol = int((mby1 - mby0) / 1.0)
    for i in range(ncol):
        for j in range(3):
            if (i + j) % 2 == 0:
                yc, zc_ = mby0 + (i + 0.5) * (mby1 - mby0) / ncol, 0.5 + j * 1.0
                xw = mbx + 1.27
                _qf("TLB", [(xw, yc - 0.38, zc_ - 0.38), (xw, yc + 0.38, zc_ - 0.38), (xw, yc + 0.38, zc_ + 0.38),
                            (xw, yc - 0.38, zc_ + 0.38)], (1, 0, 0))
    COLL.append((mbx + 0.3, (mby0 + mby1) / 2, 0.0, 3.2, mby1 - mby0, 3.3, 0.0))
    for i in range(int((mby1 - mby0) / 1.5)):
        for j in range(3):
            gt = "TLB" if (i + j) % 2 == 0 else "TLW"
            xc, yc = mbx + 3.6 + j * 1.5, mby0 + 0.75 + i * 1.5
            g.cap(gt, [(xc - 0.74, yc - 0.74), (xc + 0.74, yc - 0.74), (xc + 0.74, yc + 0.74), (xc - 0.74, yc + 0.74)], 0.09)
    for k in range(5):
        y = mby0 + 2.0 + k * 4.0
        _cyl("BTP", mbx + 3.4, y, 0.0, 2.2, 0.12, 4, top=False)
        _cyl("BTP", mbx + 3.4, y, 2.2, 2.4, 0.65, 8)
        g.box("BTP", mbx + 4.0, y, 2.4, 0.15, 1.1, 1.3, faces=("+x", "-x", "top"))
    # long walnut tables with burnt-orange chairs on thin dark legs, black dome pendants over them
    domes = []
    for tx in (-26.0, -6.0):
        for ty in (-131.0, -117.0, -103.0):
            if not MKT.buffer(-3).contains(sbox(tx - 6, ty - 4, tx + 6, ty + 4)):
                continue
            g.box("WAL", tx, ty, 2.1, 9.0, 3.0, 0.15, faces=SIDES + ("bottom",))
            for sx_ in (-1, 1):
                g.box("WAL", tx + sx_ * 3.9, ty, 0.0, 0.6, 2.4, 2.1, faces=("+x", "-x", "+y", "-y"))
            COLL.append((tx, ty, 0.0, 9.0, 3.0, 2.25, 0.0))
            for k in (-3.0, 0.0, 3.0):
                _chair(tx + k, ty - 2.6, math.pi / 2)
                _chair(tx + k, ty + 2.6, -math.pi / 2)
            domes += [(tx - 2.5, ty), (tx + 2.5, ty)]
    # semi-private booths in black steel grid cages with white slat backs and navy seats, along the east wall
    pe, qe, ne = _edge_of(MKT, lambda n: n[0] > 0.9)
    for k in range(3):
        y = -133.0 + k * 11.0
        ex = pe[0] + (qe[0] - pe[0]) * ((y - pe[1]) / (qe[1] - pe[1]))
        bx2 = ex - 6.0
        if not MKT.contains(sbox(bx2 - 4.2, y - 4.6, bx2 + 4.2, y + 4.6)):
            continue
        for sy_ in (-1, 1):
            g.box("NAV", bx2, y + sy_ * 3.0, 0.0, 6.0, 2.2, 1.4, faces=SIDES)
            g.box("CEL", bx2, y + sy_ * 4.2, 0.0, 6.0, 0.4, 4.2, faces=SIDES)
            COLL.append((bx2, y + sy_ * 3.4, 0.0, 6.0, 3.0, 4.2, 0.0))
        g.box("WAL", bx2, y, 2.1, 5.0, 2.8, 0.15, faces=SIDES + ("bottom",))
        g.box("BTP", bx2, y, 0.0, 0.5, 0.5, 2.1, faces=("+x", "-x", "+y", "-y"))
        hc = 7.8
        for cx_ in (-4.0, 4.0):
            for cy_ in (-4.4, 4.4):
                g.tube("BTP", (bx2 + cx_, y + cy_, 0.0), (bx2 + cx_, y + cy_, hc), 0.25)
        for cy_ in (-4.4, 4.4):
            g.tube("BTP", (bx2 - 4.0, y + cy_, hc), (bx2 + 4.0, y + cy_, hc), 0.25)
        for cx_ in (-4.0, -2.0, 0.0, 2.0, 4.0):
            g.tube("BTP", (bx2 + cx_, y - 4.4, hc), (bx2 + cx_, y + 4.4, hc), 0.2)
        for cy_ in (-4.4, 4.4):
            for zz in (2.6, 5.2):
                g.tube("BTP", (bx2 - 4.0, y + cy_, zz), (bx2 + 4.0, y + cy_, zz), 0.2)
        for dx in (-1.5, 0.0, 1.5):   # a cluster of bare-bulb cord pendants, warm amber
            zz = 9.0 + abs(dx) * 0.4
            g.tube("BTP", (bx2 + dx, y, zz + 0.4), (bx2 + dx, y, zm - 1.2), 0.06)
            g.box("AMB", bx2 + dx, y, zz, 0.4, 0.4, 0.4, faces=SIDES + ("bottom",))
    # the buffet: white stone counters along the north wall under stainless rack frames with jars and bottles
    pn, qn, nn = _edge_of(MKT, lambda n: n[1] > 0.9)
    en = unit((qn[0] - pn[0], qn[1] - pn[1]))
    yawn = math.atan2(en[1], en[0])
    Ln = math.dist(pn, qn)
    for u in (0.3, 0.7):
        c = (pn[0] + en[0] * Ln * u - nn[0] * 2.6, pn[1] + en[1] * Ln * u - nn[1] * 2.6)
        g.box("MDK", c[0], c[1], 0.0, 15.0, 2.6, 2.8, yawn, faces=SIDES)
        COLL.append((c[0], c[1], 0.0, 15.0, 2.6, 2.8, yawn))
        for s in (-7.0, 7.0):
            p = _L(c[0], c[1], yawn, s, 0)
            g.tube("STL", (p[0], p[1], 2.8), (p[0], p[1], 7.6), 0.2)
        a = _L(c[0], c[1], yawn, -7.0, 0)
        b = _L(c[0], c[1], yawn, 7.0, 0)
        for zz in (5.6, 7.6):
            g.tube("STL", (a[0], a[1], zz), (b[0], b[1], zz), 0.2)
        for k in range(10):
            p = _L(c[0], c[1], yawn, -6.3 + k * 1.4, 0)
            g.box(("PRF", "PRE", "PRC", "PRA")[k % 4], p[0], p[1], 5.7, 0.5, 0.5, 0.9, yawn, faces=SIDES)
    # teak-clad columns
    for (x, y) in ((-16.0, -124.0), (-16.0, -110.0)):
        g.box("TEK", x, y, 0.0, 2.4, 2.4, zm, faces=("+x", "-x", "+y", "-y"))
        COLL.append((x, y, 0.0, 2.4, 2.4, zm, 0.0))
    for (x, y) in domes:
        top, bot = zm - 3.0, zm - 4.2   # 0.7 m domes hanging to about 2.6 m
        prof = [(1.05, 0.0), (0.98, 0.45), (0.75, 0.85), (0.3, 1.2)]
        for (r0, h0), (r1, h1) in zip(prof, prof[1:]):
            o = _ngon(x, y, r0, 8)
            i_ = _ngon(x, y, r1, 8)
            for k in range(8):
                a, b = o[k], o[(k + 1) % 8]
                c, d = i_[(k + 1) % 8], i_[k]
                _qf("BTP", [(a[0], a[1], bot + h0), (b[0], b[1], bot + h0), (c[0], c[1], bot + h1), (d[0], d[1], bot + h1)],
                    ((a[0] + b[0]) / 2 - x, (a[1] + b[1]) / 2 - y, (r0 - r1) / max(h1 - h0, 1e-3)))
        g.cap("BTP", _ngon(x, y, 0.3, 8), bot + 1.2)
        top = bot + 1.2
        g.cap("LIT", _ngon(x, y, 0.95, 8), bot + 0.05, down=True)
        g.tube("BTP", (x, y, top), (x, y, zm - 1.2), 0.08)
    for p in ((-26.0, -124.0, 8.0), (-6.0, -124.0, 8.0), (-40.0, -122.0, 8.0), (6.0, -112.0, 8.0), (-12.0, -106.0, 8.0)):
        LIGHTS.append({"p": p, "kind": "lobby"})


def lake_suites():
    E = ccw([V(p) for p in LAY["E"]])
    base = offset_poly(E, 6.0)
    g.ring("DRK", base, SKIRT, 0.0)
    inner = offset_poly(base, -2.0)
    g.ring("GLL", inner, 0.3, 12.0)
    mullions(inner, 0.3, 12.0, 7.0, 0.5, 0.35, "MUL")
    g.ring("RES", inner, 12.0, 14.0)
    g.annulus("CEL", base, inner, 14.0, down=True)
    g.band("GRN", base, 14.0, 26.0, 0.4)
    g.annulus("LAW", offset_poly(base, 0.4), E, 26.0)
    coll_poly(base, 0.0, 26.0)
    zs, nfl = 26.0, 29
    skin = offset_poly(E, -0.8)
    g.ring("GLM", skin, zs, zs + nfl * FLOOR)
    mullions(skin, zs, zs + nfl * FLOOR, 5.0, 0.5, 0.5, "RES")
    for k in range(nfl):
        z = zs + k * FLOOR
        g.band("RES", E, z, z + 1.0, 1.4)       # balcony slab
        g.ring("RAL", offset_poly(E, 1.3), z + 1.0, z + 3.4)  # glass balustrade
    # serviced apartments at night: more rooms lit than the hotel, warm
    g.lit_bays([("NWH", 0.8), ("NWY", 0.2)], skin, [(zs + k * FLOOR + 1.0, zs + (k + 1) * FLOOR) for k in range(nfl)], 5.0,
               0.12, seed=57, run=(1, 3))
    z = zs + nfl * FLOOR
    c1 = offset_poly(E, -3.0)
    c2 = offset_poly(E, -9.0)
    g.annulus("RES", offset_poly(E, 1.4), c1, z)
    g.band("CRN", c1, z, z + 16.0, 0.3)
    g.annulus("CRN", offset_poly(c1, 0.3), c2, z + 16.0)
    g.band("CRN", c2, z + 16.0, z + 23.0, 0.3)
    g.cap("ROF", offset_poly(c2, 0.3), z + 23.0)
    best = None
    for i in range(4):
        n = outward(c1, i)
        if best is None or n[1] > best[2][1]:
            best = (c1[i], c1[(i + 1) % 4], n)
    p, q, n = best
    mm = ((p[0] + q[0]) / 2 + n[0] * 0.35, (p[1] + q[1]) / 2 + n[1] * 0.35, z + 5.0)
    g.text("GLD", LET, "THE LAKE SUITES", mm, (-n[1] * -1 * -1, n[0]) if False else (n[1] * 0 - n[1], n[0]), 4.0, 0.4, max_w=28)


def whiteroof():
    W = ccw([V(p) for p in LAY["whiteroof"]])
    g.ring("DRK", W, SKIRT, 0.0)
    g.ring("GLL", offset_poly(W, -2.0), 0.3, 12.0)
    g.annulus("CEL", W, offset_poly(W, -2.0), 14.0, down=True)
    g.ring("GRN", W, 14.0, 66.0)
    for z in (14.0, 27.0, 40.0, 53.0):
        g.band("GRN", W, z + 9.0, z + 13.0, 0.6)
    g.band("MUW", W, 66.0, 69.0, 0.6)
    g.cap("MUW", offset_poly(W, 0.6), 69.0)


# ---------------------------------------------------------------------------------------------------------------------
# THE INTERIOR (v2, from the 2026-11-14 reference brief: Wikimedia Commons atrium photos 2018-04-06 and a 2021 shopfront)
SIGNS = []
SHOP_NAMES = [
    ["URBAN STYLE", "GOLDEN SHOES", "BEAUTY BAR", "DENIM CO", "LUXE BAGS", "WATCH HOUSE", "SPORT ZONE", "EYE CARE",
     "KIDS WORLD", "GIFT BOX", "TEA HOUSE", "PHONE PLUS"],
    ["FRESH MARKET", "BABY CLUB", "GENERATION", "PIZZA TIME", "BOOK NOOK", "HOME DECO", "TOY TOWN", "SHOE BOX",
     "FASHION HUB", "COFFEE BEAN", "CANDY LAND", "OPTIKA"],
    ["MOBILE CITY", "GADGET HUB", "TECH WORLD", "PHONE PLUS", "LAPTOP LAB", "AUDIO ZONE", "GAME SPOT", "CAMERA SHOP",
     "SMART HOME", "PRINT SHOP", "REPAIR PRO", "SIM CENTRE"],
    ["FOOD COURT", "NOODLE BAR", "BBQ HOUSE", "SUSHI GO", "TEA SHOP", "DIM SUM", "BURGER JOINT", "CURRY POT",
     "ICE CREAM", "JUICE BAR", "HOT POT", "BAKERY"],
]
PRODUCTS = ["PRA", "PRB", "PRC", "PRD", "PRE", "PRF"]
SHOP_KIND = {
    "rack": ("URBAN STYLE", "DENIM CO", "FASHION HUB", "GENERATION", "KIDS WORLD", "BABY CLUB", "SPORT ZONE", "LUXE BAGS"),
    "shoes": ("GOLDEN SHOES", "SHOE BOX"),
    "tech": ("MOBILE CITY", "GADGET HUB", "TECH WORLD", "PHONE PLUS", "LAPTOP LAB", "AUDIO ZONE", "GAME SPOT",
             "CAMERA SHOP", "SMART HOME", "PRINT SHOP", "REPAIR PRO", "SIM CENTRE"),
    "court": ("FOOD COURT",),
    "food": ("NOODLE BAR", "BBQ HOUSE", "SUSHI GO", "TEA SHOP", "DIM SUM", "BURGER JOINT", "CURRY POT", "ICE CREAM",
             "JUICE BAR", "HOT POT", "BAKERY", "TEA HOUSE", "PIZZA TIME", "COFFEE BEAN"),
    "market": ("FRESH MARKET",),
    "counter": ("BEAUTY BAR", "WATCH HOUSE", "EYE CARE", "OPTIKA", "CANDY LAND", "GIFT BOX"),
}


def shop_kind(name):
    for kind, names in SHOP_KIND.items():
        if name in names:
            return kind
    return "shelves"  # BOOK NOOK, HOME DECO, TOY TOWN


def shop_fit(name, area, front, centre, z, top_z, seed):
    """Fit out one shop (owner, 2026-11-14: fuller shop interiors). Local frame: u along the shop front, v inward from
    the glass (away from the atrium). Every piece must sit inside the shop with a margin; big pieces collide."""
    r = unit((front[0] - centre[0], front[1] - centre[1]))
    t = (-r[1], r[0])
    yaw = math.atan2(t[1], t[0])
    inner = area.buffer(-1.2)

    def W(u_, v_):
        return (front[0] + t[0] * u_ + r[0] * v_, front[1] + t[1] * u_ + r[1] * v_)

    def fits(u_, v_, su, sv):
        return all(inner.contains(Point(W(u_ + a * su / 2, v_ + b * sv / 2))) for a in (-1, 1) for b in (-1, 1))

    def bx(grp, u_, v_, z0, su, sv, sz, faces=("+x", "-x", "+y", "-y", "top"), coll=False):
        p = W(u_, v_)
        g.box(grp, p[0], p[1], z0, su, sv, sz, yaw, faces=faces)
        if coll:
            COLL.append((p[0], p[1], z0, su, sv, sz, yaw))

    def prod(i):
        return PRODUCTS[(i + seed) % len(PRODUCTS)]

    # how deep the shop runs on its middle line, and how wide it is at a depth
    D = 0.0
    v_ = 1.0
    while v_ < 40.0:
        if inner.contains(Point(W(0, v_))):
            D = v_
        elif D > 0:
            break
        v_ += 0.5
    D = min(D, 30.0)

    def hw(v_):
        u_ = 0.0
        while u_ < 30.0 and inner.contains(Point(W(u_ + 0.5, v_))) and inner.contains(Point(W(-u_ - 0.5, v_))):
            u_ += 0.5
        return u_

    def spread(v_, size, gap):
        """u positions of pieces of width size across the shop at depth v_."""
        h = hw(v_) - size / 2
        if h < 0:
            return []
        n_ = min(5, max(1, int((2 * h) // (size + gap)) + 1))
        if n_ == 1:
            return [0.0]
        return [-h + 2 * h * i / (n_ - 1) for i in range(n_)]

    kind = shop_kind(name)
    if D < 4.0:
        return
    placed = 0
    if kind == "rack":
        # garment rails across the shop, clothes hanging in colour blocks; two mannequins in the window
        v_ = 4.5
        while v_ <= D - 3.5:
            for uu in spread(v_, 7.0, 2.0):
                if not fits(uu, v_, 7.0, 1.6):
                    continue
                a, b = W(uu - 3.2, v_), W(uu + 3.2, v_)
                for p in (a, b):
                    g.tube("STL", (p[0], p[1], z), (p[0], p[1], z + 4.3), 0.18)
                g.tube("STL", (a[0], a[1], z + 4.3), (b[0], b[1], z + 4.3), 0.14)
                for i in range(16):
                    bx(prod(i // 4 + int(v_) + int(uu)), uu - 3.0 + i * 0.4, v_, z + 1.4, 0.22, 1.3, 2.8)
                COLL.append((*W(uu, v_), z, 6.8, 1.4, 4.4, yaw))
                placed += 1
            v_ += 4.0
        for uu in (-4.5, 4.5):
            if fits(uu, 1.8, 1.2, 1.2):
                p = W(uu, 1.8)
                g.box("MUW", p[0], p[1], z, 1.2, 1.2, 0.3, yaw)
                g.tube("STL", (p[0], p[1], z + 0.3), (p[0], p[1], z + 2.2), 0.12)
                bx(prod(seed + 2), uu, 1.8, z + 2.2, 1.0, 0.55, 2.0)
                bx(prod(seed + 3), uu, 1.8, z + 0.8, 0.9, 0.5, 1.4)
                bx("PRC", uu, 1.8, z + 4.2, 0.5, 0.5, 0.6)
        for v_ in (D - 1.5, D - 3.0):
            if fits(0, v_, 3.6, 1.4):
                bx("WOD", 0, v_, z, 3.6, 1.4, 3.2, coll=True)
                bx("MUW", 0, v_, z + 3.2, 3.8, 1.6, 0.12)
                break
    elif kind == "shoes":
        # shelving walls at the back, rows of shoe boxes on them; benches and a low display in front
        for v_ in (D - 1.0, D - 2.5, D - 4.0):
            us = [uu for uu in spread(v_, 8.0, 0.5) if fits(uu, v_, 8.0, 1.0)]
            if not us:
                continue
            for uu in us:
                bx("WOD", uu, v_, z, 8.0, 1.0, 7.2, coll=True)
                for s in range(5):
                    for i in range(7):
                        bx(prod(i + s), uu - 3.3 + i * 1.1, v_ - 0.75, z + 0.6 + s * 1.3, 0.8, 0.5, 0.45)
            placed += 1
            break
        for uu in spread(5.0, 3.0, 2.0):
            if 5.0 < D - 3 and fits(uu, 5.0, 3.0, 1.2):
                bx("MUW", uu, 5.0, z, 3.0, 1.2, 1.4, coll=True)
        if fits(0, 2.5, 3.0, 2.0):
            bx("CHR", 0, 2.5, z, 3.0, 2.0, 1.6, coll=True)
            for i in range(4):
                bx(prod(i), -1.0 + (i % 2) * 2.0, 2.0 + (i // 2) * 1.0, z + 1.6, 0.9, 0.4, 0.4)
    elif kind == "tech":
        # display tables with handsets, a lit screen wall and a service counter at the back
        cv, w_ = None, 7.0
        for ww in (7.0, 3.6):
            for v_ in (D - 1.5, D - 3.0):
                if cv is None and fits(0, v_, ww, 1.6):
                    cv, w_ = v_, ww
        if cv is not None:
            bx("WOD", 0, cv, z, w_, 1.4, 3.2, coll=True)
            bx("MUW", 0, cv, z + 3.2, w_ + 0.2, 1.6, 0.12)
            bx("PRD", 0, cv + 0.9, z + 4.6, w_ - 0.4, 0.25, 3.6)
            bx("LIT", 0, cv + 0.75, z + 4.9, w_ - 0.8, 0.06, 3.0, faces=("-y",))
            placed += 1
        v_ = 4.5
        while v_ <= (cv if cv is not None else D) - 4.0:
            for uu in spread(v_, 4.4, 2.2):
                if not fits(uu, v_, 4.4, 2.2):
                    continue
                bx("CHR", uu, v_, z, 3.8, 1.6, 2.9, coll=True)
                bx("MUW", uu, v_, z + 2.9, 4.4, 2.2, 0.2)
                for i in range(6):
                    bx("PRD", uu - 1.6 + (i % 3) * 1.6, v_ - 0.5 + (i // 3) * 1.0, z + 3.1, 0.6, 0.35, 0.06)
                placed += 1
            v_ += 4.5
    elif kind in ("food", "court"):
        # a counter with a lit menu board at the back, tables with four chairs in front
        cv = None
        for v_ in (D - 1.5, D - 3.0, D - 4.5):
            if cv is None and fits(0, v_, 7.0, 1.8):
                cv = v_
        if cv is not None:
            bx("WOD", 0, cv, z, 7.0, 1.8, 3.4, coll=True)
            bx("MUW", 0, cv, z + 3.4, 7.2, 2.0, 0.14)
            bx("PRD", 0, cv + 1.0, z + 5.6, 6.4, 0.25, 2.6)
            bx("LIT", 0, cv + 0.85, z + 5.8, 6.0, 0.06, 2.2, faces=("-y",))
            for i in range(4):
                bx(prod(i), -2.4 + i * 1.6, cv, z + 3.55, 1.0, 0.8, 0.5)
            placed += 1
        v_ = 4.0
        rows = 0
        while v_ <= (cv if cv is not None else D) - 3.5 and (kind == "court" or rows < 3):
            for uu in spread(v_, 3.6, 1.0):
                if not fits(uu, v_, 3.6, 3.6):
                    continue
                bx("MUW", uu, v_, z + 2.6, 2.2, 2.2, 0.14)
                bx("CHR", uu, v_, z, 0.4, 0.4, 2.6)
                COLL.append((*W(uu, v_), z, 2.2, 2.2, 2.75, yaw))
                for du, dv in ((-1.6, 0), (1.6, 0), (0, -1.6), (0, 1.6)):
                    bx("PRD" if (rows + seed) % 2 else "PRA", uu + du, v_ + dv, z, 0.9, 0.9, 1.5)
                placed += 1
            rows += 1
            v_ += 4.4
    elif kind == "market":
        # a supermarket: checkouts at the front, aisles of stocked shelving running inward
        for uu in spread(2.8, 2.6, 2.0):
            if fits(uu, 2.8, 2.6, 1.2):
                bx("MUW", uu, 2.8, z, 2.6, 1.2, 2.8, coll=True)
                bx("PRD", uu - 0.6, 2.8, z + 2.8, 0.8, 0.6, 0.6)
        v_ = 7.5
        while v_ <= D - 3.0:
            for uu in spread(v_, 1.6, 2.4):
                if not fits(uu, v_, 1.6, 5.0):
                    continue
                bx("SH2", uu, v_, z, 1.6, 5.0, 5.4, coll=True)
                for s in range(4):
                    for side in (-1, 1):
                        bx(prod(s * 2 + int(uu) + (side > 0)), uu + side * 0.85, v_, z + 0.4 + s * 1.25, 0.3, 4.6, 0.9)
                placed += 1
            v_ += 6.0
    elif kind == "counter":
        # glass counters along the sides and the back, lit cases
        L_ = min(7.0, D - 4.0)
        h_ = hw(D / 2)
        pieces = []
        for v_ in (D - 1.5, D - 3.0, D - 4.5):
            for su in (8.0, 6.0, 4.0, 2.4):
                if not pieces and v_ > 3 and fits(0, v_, su, 1.4):
                    pieces.append((0.0, v_, su, 1.4))
        for sgn in (-1, 1):
            for LL in (L_, 5.0, 3.0):
                for off in (1.0, 2.0, 3.0):
                    uu = sgn * (h_ - off)
                    if LL > 2 and h_ > 3 and len([p for p in pieces if p[0] * sgn > 0]) == 0 and fits(uu, 1.5 + LL / 2, 1.4, LL):
                        pieces.append((uu, 1.5 + LL / 2, 1.4, LL))
        for uu, v_, su, sv in pieces:
            if su < 2 or not fits(uu, v_, su, sv):
                continue
            bx("MUW", uu, v_, z, su, sv, 2.0, coll=True)
            bx("GLS", uu, v_, z + 2.0, su, sv, 1.4, faces=("+x", "-x", "+y", "-y", "top"))
            bx("LIT", uu, v_, z + 2.05, su - 0.3, sv - 0.3, 0.05, faces=("top",))
            n_ = int(max(su, sv) / 1.2)
            for i in range(n_):
                du = (-su / 2 + 0.6 + i * 1.2) if su > sv else 0.0
                dv = (-sv / 2 + 0.6 + i * 1.2) if sv >= su else 0.0
                bx(prod(i), uu + du, v_ + dv, z + 2.1, 0.5, 0.5, 0.3)
            placed += 1
        if fits(0, D / 2, 2.0, 2.0):
            bx("CHR", 0, D / 2, z, 1.2, 1.2, 3.2, coll=True)
            bx("PRF", 0, D / 2, z + 3.2, 0.9, 0.9, 0.9)
    else:
        # shelving units with stock and a counter
        v_ = 6.0
        while v_ <= D - 2.0:
            for uu in spread(v_, 2.2, 2.6):
                if not fits(uu, v_, 2.2, 1.2):
                    continue
                bx("WOD", uu, v_, z, 2.2, 1.2, 5.2, coll=True)
                for s in range(4):
                    for side in (-1, 1):
                        bx(prod(s + int(uu) + side), uu, v_ + side * 0.65, z + 0.5 + s * 1.2, 2.0, 0.25, 0.8)
                placed += 1
            v_ += 5.0
        for uu in (-4.0, 4.0, 0.0):
            if fits(uu, 2.5, 3.0, 1.2):
                bx("WOD", uu, 2.5, z, 3.0, 1.2, 3.2, coll=True)
                bx("MUW", uu, 2.5, z + 3.2, 3.2, 1.4, 0.12)
                break
    if placed == 0 and fits(0, D / 2, 2.4, 1.2):
        # a small unit: a kiosk counter
        bx("WOD", 0, D / 2, z, 2.4, 1.2, 3.2, coll=True)
        bx("MUW", 0, D / 2, z + 3.2, 2.6, 1.4, 0.12)
        bx(prod(1), -0.5, D / 2, z + 3.32, 0.6, 0.5, 0.5)

OPEN_FLOORS = 4          # GF, 1F, 2F, 3F open onto the atrium; the 4th (rooftop level) is closed above it
GALLERY = 8.0            # gallery walkway between the void and the shop fronts
# the car-park lift (owner, 19 Nov 2026: "make the escalators & elevators work ... also the one from underground
# parking"): a shaft from the basement core (tools/yangon/MCBasement.luau) up through GF-3F. The floors and ceilings are
# cut here; its walls, doors and car are Parts (tools/yangon/MCLift.luau) run by src/server/MallMovers.lua.
LIFT_W = (20.2, 6.95, 27.8, 14.55)   # 1:1 model x0, y0, x1, y1 (world X 34895.2-34902.8, Z 27454.2-27461.8)


def lift_rect():
    return sbox(*[v / X1.S for v in LIFT_W]) if ONE and LIFT_W else Polygon()


def cut_rect(boxes, r):
    """Axis boxes (cx, cy, z0, sx, sy, sz, 0) with the rectangle r cut out exactly (up to 4 pieces each)."""
    if r.is_empty:
        return boxes
    x0, y0, x1, y1 = r.bounds
    out = []
    for b in boxes:
        cx, cy, z0, sx, sy, sz, yaw = b
        bx0, by0, bx1, by1 = cx - sx / 2, cy - sy / 2, cx + sx / 2, cy + sy / 2
        if bx1 <= x0 or bx0 >= x1 or by1 <= y0 or by0 >= y1:
            out.append(b)
            continue
        mx0, mx1 = max(bx0, x0), min(bx1, x1)
        for ax0, ay0, ax1, ay1 in ((bx0, by0, x0, by1), (x1, by0, bx1, by1), (mx0, by0, mx1, y0), (mx0, y1, mx1, by1)):
            if ax1 - ax0 > 1e-6 and ay1 - ay0 > 1e-6:
                out.append(((ax0 + ax1) / 2, (ay0 + ay1) / 2, z0, ax1 - ax0, ay1 - ay0, sz, yaw))
    return out


TONGUE_GAP = 0.15        # true studs between an escalator's end and its landing tongue (no face shared with the truss)
ESC_HW = 3.0             # half an escalator's width (true studs)
TONGUE_RAIL_CLEAR = 1.2  # true studs of tongue edge left without rail where the escalator's handrail curls over


def landing_tongues(runs, slab, hole):
    """1:1 (owner, 19 Nov 2026: "in myanmar plaza, some part of the elevator is not collidable and i fall off"): the
    true-size escalators end 3-6 studs inside the 1.875x void, short of the gallery. Each upper-floor end gets a landing
    tongue, the floor carried out from the gallery to the escalator's end, as wide as the escalator (ends side by side
    share one). -> {floor k: [tongue]}, old frame; a tongue: "o" end point, "u" away from the escalator, "n" across,
    "s" (s0, s1) across, "g0" / "L" its near / far end along u, "poly" the part over the void."""
    S_ = X1.S
    ends = {}
    for p_lo, p_hi, z0, z1 in runs:
        d = unit((p_hi[0] - p_lo[0], p_hi[1] - p_lo[1]))
        for E, u, z in ((p_lo, (-d[0], -d[1]), z0), (p_hi, d, z1)):
            if POD_Z.index(z) > 0:
                ends.setdefault(POD_Z.index(z), []).append((E, u))
    inner = slab.buffer(-0.45)
    out = {}
    for k, lst in sorted(ends.items()):
        groups = []
        for E, u in lst:
            for gp in groups:
                (E2, u2), n = gp[0], (-u[1], u[0])
                dx, dy = E2[0] - E[0], E2[1] - E[1]
                if u[0] * u2[0] + u[1] * u2[1] > 0.999 and abs(dx * u[0] + dy * u[1]) < 0.05 and \
                        abs(dx * n[0] + dy * n[1]) < (2 * ESC_HW + 1.5) / S_:
                    gp.append((E, u))
                    break
            else:
                groups.append([(E, u)])
        for gp in groups:
            o, u = gp[0]
            n = (-u[1], u[0])
            ss = [(E[0] - o[0]) * n[0] + (E[1] - o[1]) * n[1] for E, _ in gp]
            s0, s1 = min(ss) - ESC_HW / S_, max(ss) + ESC_HW / S_
            g0 = TONGUE_GAP / S_

            def P(t, s):
                return (o[0] + u[0] * t + n[0] * s, o[1] + u[1] * t + n[1] * s)
            L = g0 + 0.5
            while L < 40 and not inner.contains(LineString([P(L, s0), P(L, s1)])):
                L += 0.25
            L += 0.5
            poly = Polygon([P(g0, s0), P(L, s0), P(L, s1), P(g0, s1)]).intersection(hole)
            if poly.geom_type != "Polygon":
                poly = max(poly.geoms, key=lambda G: G.area)
            out.setdefault(k, []).append({"o": o, "u": u, "n": n, "s": (s0, s1), "g0": g0, "L": L, "poly": poly})
    return out


def tongue_skip(tongues, inset):
    """skip(p, q) for the void's ring at a tongue's root: the spans inside a tongue's band (its width less `inset` each
    side) are left open."""
    bands = []
    for T in tongues:
        o, u, n, (s0, s1), L = T["o"], T["u"], T["n"], T["s"], T["L"]
        bands.append(Polygon([(o[0] + u[0] * t + n[0] * s, o[1] + u[1] * t + n[1] * s)
                              for t, s in ((0.0, s0 + inset), (L + 2.0, s0 + inset), (L + 2.0, s1 - inset), (0.0, s1 - inset))]))

    def skip(p, q):
        seg = LineString([p, q])
        spans = []
        for B in bands:
            hit = seg.intersection(B)
            for G in getattr(hit, "geoms", [hit]):
                if G.is_empty or G.geom_type != "LineString":
                    continue
                ts = sorted(seg.project(Point(c)) / seg.length for c in G.coords)
                spans.append((ts[0], ts[-1]))
        return spans
    return skip


def tongue_coll(T, z):
    """A landing tongue's collision: walls along its two sides, a slab reaching back over the gallery."""
    o, u, n, (s0, s1), g0, L = T["o"], T["u"], T["n"], T["s"], T["g0"], T["L"]
    pts = ccw(list(T["poly"].exterior.coords)[:-1])
    for p, q in zip(pts, pts[1:] + pts[:1]):
        sm = ((p[0] + q[0]) / 2 - o[0]) * n[0] + ((p[1] + q[1]) / 2 - o[1]) * n[1]
        tm = ((p[0] + q[0]) / 2 - o[0]) * u[0] + ((p[1] + q[1]) / 2 - o[1]) * u[1]
        if abs(tm - g0) > 1e-4 and min(abs(sm - s0), abs(sm - s1)) <= 1e-4:
            coll_wall(p, q, z, 2.4, 0.3)
    tc = (g0 + L + 2.0) / 2
    c = (o[0] + u[0] * tc + n[0] * (s0 + s1) / 2, o[1] + u[1] * tc + n[1] * (s0 + s1) / 2)
    COLL.append((c[0], c[1], z - 1.5, L + 2.0 - g0, s1 - s0, 1.5, math.atan2(u[1], u[0])))


def tongue_build(T, z, rail_ring):
    """One landing tongue at floor height z (old frame): marble top, ceiling under it, the slab-edge fascia round its
    open sides and end, the lit strip, posts, rail tube and glass along its two sides (glass 0.3 in, up to the void's
    own glass ring `rail_ring`), and its collision (a slab box reaching back over the gallery, walls along the sides)."""
    S_ = X1.S
    o, u, n, (s0, s1), g0, L = T["o"], T["u"], T["n"], T["s"], T["g0"], T["L"]
    poly = T["poly"]
    if INT26:
        return I26.tongue(T, z, tongue_coll)
    g.capshape("MAR", poly, z)
    g.capshape("CEL", poly, z - 1.5, down=True)
    pts = ccw(list(poly.exterior.coords)[:-1])
    hole_edge = LineString(list(rail_ring.exterior.coords))
    for i in range(len(pts)):
        p, q = pts[i], pts[(i + 1) % len(pts)]
        m = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
        tm = (m[0] - o[0]) * u[0] + (m[1] - o[1]) * u[1]
        sm = (m[0] - o[0]) * n[0] + (m[1] - o[1]) * n[1]
        if abs(tm - g0) < 1e-4:
            g.wall("GFA", p, q, z - 1.5, z)                # the end, facing the escalator
            continue
        if min(abs(sm - s0), abs(sm - s1)) > 1e-4:
            continue                                        # the root on the gallery's edge
        g.wall("GFA", p, q, z - 1.5, z)
        g.wall("LIT", p, q, z - 1.7, z - 1.5)
        coll_wall(p, q, z, 2.4, 0.3)
        # posts / tube along the edge, glass 0.3 in; all start clear of the escalator's handrail curl
        e = unit((q[0] - p[0], q[1] - p[1]))
        if (p[0] - o[0]) * u[0] + (p[1] - o[1]) * u[1] > (q[0] - o[0]) * u[0] + (q[1] - o[1]) * u[1]:
            p, q, e = q, p, (-e[0], -e[1])                  # p at the escalator end
        a = g0 + TONGUE_RAIL_CLEAR / S_
        pa = (o[0] + u[0] * a + (p[0] - o[0] - u[0] * ((p[0] - o[0]) * u[0] + (p[1] - o[1]) * u[1])),
              o[1] + u[1] * a + (p[1] - o[1] - u[1] * ((p[0] - o[0]) * u[0] + (p[1] - o[1]) * u[1])))
        g.tube("STL", (pa[0], pa[1], z + 2.05), (q[0], q[1], z + 2.05), 0.22)
        seg = math.dist(pa, q)
        s = 0.0
        while s < seg:
            pp = (pa[0] + e[0] * s, pa[1] + e[1] * s)
            g.box("STL", pp[0], pp[1], z, 0.15, 0.15, 2.0, math.atan2(e[1], e[0]), faces=("+x", "-x", "+y", "-y"))
            s += 2.6
        side = 1 if abs(sm - s1) < 1e-4 else -1             # glass 0.3 in from the edge, to the void's glass ring
        gl = LineString([(pa[0] - n[0] * side * 0.3, pa[1] - n[1] * side * 0.3),
                         (q[0] - n[0] * side * 0.3 + e[0] * 2.0, q[1] - n[1] * side * 0.3 + e[1] * 2.0)])
        cut = gl.intersection(hole_edge)
        if not cut.is_empty:
            c = min(getattr(cut, "geoms", [cut]), key=lambda P_: gl.project(P_))
            gc = list(gl.coords)
            gb = (c.x, c.y)
            # one-sided like the void's ring: the face looks out over the void
            if side > 0:
                g.wall("RAL", gc[0], gb, z, z + 1.9, inward=True)
            else:
                g.wall("RAL", gc[0], gb, z, z + 1.9)
    # walkable: the slab reaching back over the gallery (the gallery's raster boxes stop up to 2 short of the edge)
    tc = (g0 + L + 2.0) / 2
    c = (o[0] + u[0] * tc + n[0] * (s0 + s1) / 2, o[1] + u[1] * tc + n[1] * (s0 + s1) / 2)
    COLL.append((c[0], c[1], z - 1.5, L + 2.0 - g0, s1 - s0, 1.5, math.atan2(u[1], u[0])))


def interior():
    ib_poly = Polygon(offset_poly(POD, -0.8)).buffer(0)
    A_shape = Polygon(A).buffer(0.6, join_style=2)
    Bc = ccw([V(p) for p in LAY["B"]])
    bcx = sum(p[0] for p in Bc) / 4
    bcy = sum(p[1] for p in Bc) / 4
    e0 = unit((Bc[1][0] - Bc[0][0], Bc[1][1] - Bc[0][1]))
    core_poly = [(bcx + e0[0] * dx - e0[1] * dy, bcy + e0[1] * dx + e0[0] * dy) for dx, dy in ((-16, -6), (16, -6), (16, 6), (-16, 6))]
    core = Polygon(core_poly)
    IB = ib_poly.difference(A_shape).difference(core)
    if IB.geom_type != "Polygon":
        IB = max(IB.geoms, key=lambda G: G.area)
    cx, cy = DOME
    ATR = Polygon(ellipse(cx, cy, ATR_RX, ATR_RY, 40))
    # the tower B core through the mall and tower A's walls inside it (charcoal stone, as the columns)
    g.ring("CHR", ccw(core_poly), 0.0, 50.0)
    COLL.append((bcx, bcy, 0.0, 32.0, 12.0, 62.0, math.atan2(e0[1], e0[0])))
    g.ring("CHR", ccw(list(A_shape.exterior.coords)[:-1]), 0.0, 50.0)

    # the west lobby: double height (GF + 1F) behind the Kabar Aye Pagoda Road entrance
    m, n, w, t, L = ENTR[1]
    lob_c = (m[0] - n[0] * 9.0, m[1] - n[1] * 9.0)
    lobby = Polygon([(lob_c[0] + t[0] * sx * 9 + n[0] * sy * 8, lob_c[1] + t[1] * sx * 9 + n[1] * sy * 8)
                     for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]).intersection(IB)

    # escalator runs: a side-by-side up / down pair GF-1F, then single runs crossing the void, direction alternating
    def chord(phi, run, off=0.0, r_out=1.8):
        """Endpoints of a chord of the void (pushed r_out outside the ellipse at each end) centred at angle phi."""
        best = None
        for k in range(1, 400):
            dlt = k * 0.0025
            pa = (cx + (ATR_RX + r_out) * math.cos(phi - dlt), cy + (ATR_RY + r_out) * math.sin(phi - dlt))
            pb = (cx + (ATR_RX + r_out) * math.cos(phi + dlt), cy + (ATR_RY + r_out) * math.sin(phi + dlt))
            if math.dist(pa, pb) >= run:
                best = (pa, pb)
                break
        pa, pb = best
        nrm = unit(((pa[0] + pb[0]) / 2 - cx, (pa[1] + pb[1]) / 2 - cy))
        return ((pa[0] - nrm[0] * off, pa[1] - nrm[1] * off), (pb[0] - nrm[0] * off, pb[1] - nrm[1] * off))
    rise1, rise = POD_Z[1] - POD_Z[0], POD_Z[2] - POD_Z[1]
    run1, run2 = rise1 * 1.73 + 4.8, rise * 1.73 + 4.8  # 30 degrees plus the two flat steps at each end
    offs = (3.4, 9.8)
    if ONE:
        # true rises (16.5 / 15 studs), runs at 30 degrees, as old-frame chord lengths; the pair side by side
        run1 = ((g.f(POD_Z[1]) - g.f(POD_Z[0])) * 1.73 + 4.8) / X1.S
        run2 = ((g.f(POD_Z[2]) - g.f(POD_Z[1])) * 1.73 + 4.8) / X1.S
        offs = (3.4, 3.4 + 6.6 / X1.S)
    RUNS = []                                          # (p_lo, p_hi, z0, z1): bottom -> top
    for off in offs:                                   # GF-1F pair at the void's south end
        pa, pb = chord(-math.pi / 2, run1, off=off)
        RUNS.append((pa, pb, POD_Z[0], POD_Z[1]))
    pa, pb = chord(math.pi / 2, run2, off=3.4)         # 1F-2F at the north end (the other way)
    RUNS.append((pb, pa, POD_Z[1], POD_Z[2]))
    pa, pb = chord(-math.pi / 2, run2, off=3.4)        # 2F-3F back at the south end
    RUNS.append((pb, pa, POD_Z[2], POD_Z[3]))
    LOOK26 = ("GF", "GF", "1F", "2F")
    if INT26:                                          # 2026: every flight is an up / down pair
        for phi, k in ((math.pi / 2, 1), (-math.pi / 2, 2)):
            pa, pb = chord(phi, run2, off=offs[1])
            RUNS.append((pb, pa, POD_Z[k], POD_Z[k + 1]))
        LOOK26 += ("1F", "2F")
    TONGUES = landing_tongues(RUNS, IB.difference(ATR), ATR) if ONE else {}

    # floors: GF marble; slabs at 1F-3F with the void (1F also open over the lobby); the slab at the 4th level closed
    LIFT = lift_rect()
    g.capshape("MAR", IB.difference(LIFT), 0.05)
    COLL.extend(cut_rect(raster_boxes(IB, -1.0, 0.05, 6.0), LIFT))
    for k, z in enumerate(POD_Z):
        if k == 0:
            continue
        if k < OPEN_FLOORS:
            slab = IB.difference(ATR)
            if k == 1:
                slab = slab.difference(lobby)
        else:
            slab = IB
        lift_cut = LIFT if k < OPEN_FLOORS else Polygon()   # the shaft stops under the closed 4th level
        open26 = ATR if INT26 and k == OPEN_FLOORS else Polygon()   # 2026: the ceiling over the void rises into this floor
        g.capshape("MAR", slab.difference(lift_cut).difference(open26), z)
        g.capshape("CEL", slab.difference(lift_cut).difference(open26), z - 1.5, down=True)
        COLL.extend(cut_rect(raster_boxes(slab, z - 1.5, z, 4.0), lift_cut))
        if k >= OPEN_FLOORS:
            continue
        for G in ([slab] if slab.geom_type == "Polygon" else list(slab.geoms)):
            for h in G.interiors:
                hh = ccw(list(h.coords)[:-1])
                # a light-grey fascia 1.5 deep, a warm strip under it, frameless glass on top with steel posts and rail;
                # open where an escalator's landing tongue leaves the gallery (the fascia stays: hidden in the tongue)
                tg = TONGUES.get(k, [])
                cut_w, cut_g = tongue_skip(tg, 0.0), tongue_skip(tg, 0.3)
                if INT26 and Polygon(hh).contains(Point(cx, cy)):
                    spans_w = [cut_w(hh[i], hh[(i + 1) % len(hh)]) for i in range(len(hh))]
                    for i, sp in enumerate(spans_w):
                        p, q = hh[i], hh[(i + 1) % len(hh)]
                        for a_, b_ in _keep_spans(sp):
                            coll_wall((p[0] + (q[0] - p[0]) * a_, p[1] + (q[1] - p[1]) * a_),
                                      (p[0] + (q[0] - p[0]) * b_, p[1] + (q[1] - p[1]) * b_), z, 2.4, 0.3)
                    with g.keep(cx, cy, 0.0):
                        I26.void_edge(k, g.f(z), [g.local(p) for p in hh], spans_w, cx, cy)
                    for T in tg:
                        tongue_build(T, z, None)
                    continue
                g.ring("GFA", hh, z - 1.5, z, inward=True)
                g.ring("LIT", hh, z - 1.7, z - 1.5, inward=True, skip=cut_w)
                g.ring("RAL", offset_poly(hh, 0.3), z, z + 1.9, inward=True, skip=cut_g)
                perim = 0.0
                for i in range(len(hh)):
                    p, q = hh[i], hh[(i + 1) % len(hh)]
                    spans = cut_w(p, q)
                    for a_, b_ in _keep_spans(spans):
                        pa_ = (p[0] + (q[0] - p[0]) * a_, p[1] + (q[1] - p[1]) * a_)
                        pb_ = (p[0] + (q[0] - p[0]) * b_, p[1] + (q[1] - p[1]) * b_)
                        g.tube("STL", (pa_[0], pa_[1], z + 2.05), (pb_[0], pb_[1], z + 2.05), 0.22)
                        coll_wall(pa_, pb_, z, 2.4, 0.3)
                    seg = math.dist(p, q)
                    s = 0.0
                    while s < seg:
                        u = s / seg
                        pp = (p[0] + (q[0] - p[0]) * u, p[1] + (q[1] - p[1]) * u)
                        if not any(a_ - 1e-6 <= u <= b_ + 1e-6 for a_, b_ in spans):
                            g.box("STL", pp[0], pp[1], z, 0.15, 0.15, 2.0, math.atan2(q[1] - p[1], q[0] - p[0]), faces=("+x", "-x", "+y", "-y"))
                        s += 2.6
                for T in tg:
                    if Polygon(hh).contains(T["poly"].representative_point()):
                        tongue_build(T, z, Polygon(offset_poly(hh, 0.3)))
    # the void's ceiling under the closed 4th level: a beige-gold grid with big round lights, ringed by a wood cove
    zc = POD_Z[OPEN_FLOORS] - 1.5
    ring_pts = ccw(ellipse(cx, cy, ATR_RX, ATR_RY, 40))
    if INT26:
        with g.keep(cx, cy, 0.0):
            I26.ceiling([g.local(p) for p in ring_pts], g.f(zc), cx, cy)
            for k in range(OPEN_FLOORS):
                I26.gallery_extras(k, g.f(POD_Z[k]), g.f(POD_Z[k + 1] - 1.5), cx, cy, ATR_RX * X1.S, ATR_RY * X1.S)
            I26.fair(cx, cy)
    else:
        g.cap("GRD", ring_pts, zc - 0.05, down=True)
        for i in range(-3, 4):
            g.box("MUL", cx + i * 6.0, cy, zc - 0.35, 0.25, 2 * ATR_RY, 0.3, 0.0, faces=("bottom", "+x", "-x"))
        for j in range(-4, 5):
            g.box("MUL", cx, cy + j * 6.0, zc - 0.35, 2 * ATR_RX, 0.25, 0.3, 0.0, faces=("bottom", "+y", "-y"))
    for (dx, dy) in ((0, 0), (-10, -12), (10, -12), (-10, 12), (10, 12), (0, -20), (0, 20)):
        disc = [(cx + dx + 2.0 * math.cos(a * math.pi / 8), cy + dy + 2.0 * math.sin(a * math.pi / 8)) for a in range(16)]
        if not INT26:
            g.cap("LIT", disc, zc - 0.45, down=True)
        LIGHTS.append({"p": (cx + dx, cy + dy, zc - 1.5), "kind": "atrium"})
    if not INT26:
        g.ring("WOD", ring_pts, zc - 2.8, zc, inward=True)
    g.annulus("WOD", offset_poly(ring_pts, 0.01), offset_poly(ring_pts, -1.2), zc - 2.8, down=True) if False else None

    # the escalators (RUNS, above)
    def escalator(p_lo, p_hi, z0, z1, wdt=6.0, look=None):
        if ONE:
            # 1:1: built at true size in a KEEP frame at the bottom landing, reaching the scaled top landing
            with g.keep(p_lo[0], p_lo[1], z0):
                ph = g.local(p_hi)
                return _escalator(p_lo, ph, z0, z0 + g.f(z1) - g.f(z0), wdt, look)
        return _escalator(p_lo, p_hi, z0, z1, wdt)

    def _escalator(p_lo, p_hi, z0, z1, wdt=6.0, look=None):
        """A real escalator (owner, 2026-11-16: "its an elevator, not like that"): a truss from p_lo at z0 to p_hi at z1
        (plan points just outside the void, on the galleries) with real steps, red-brown side cladding (photos 61,35,25)
        under a steel deck strip, glass balustrades with black rubber handrails rounded over at both ends, a flat landing
        run of two steps at each end, steel landing plates."""
        d = unit((p_hi[0] - p_lo[0], p_hi[1] - p_lo[1]))
        clad, glass = I26.ESC_LOOK[look] if look else ("ESC", "RAL")

        def q2(grp, a, b, c, e):
            g.quad(grp, a, b, c, e)
            g.quad(grp, e, c, b, a)
        sdx, sdy = -d[1], d[0]
        run = math.dist(p_lo, p_hi)
        yaw = math.atan2(d[1], d[0])
        hw = wdt / 2
        step_hw = hw - 0.9           # the step band between the two skirts
        flat = 2.4                   # level run at each end (two flat steps)
        slope_run = run - 2 * flat
        rise = z1 - z0

        def P(t, s, z):
            """Along t (0 at p_lo), across s (+ = left), height z."""
            return (p_lo[0] + d[0] * t + sdx * s, p_lo[1] + d[1] * t + sdy * s, z)

        def line_z(t):
            if t <= flat:
                return z0
            if t >= run - flat:
                return z1
            return z0 + rise * (t - flat) / slope_run
        # the steps: treads and risers
        nst = max(6, int(round(rise / 0.7)))
        tread = slope_run / nst
        q2("STP", P(0, -step_hw, z0 + 0.1), P(flat, -step_hw, z0 + 0.1), P(flat, step_hw, z0 + 0.1), P(0, step_hw, z0 + 0.1))
        for k in range(nst):
            t0, t1 = flat + k * tread, flat + (k + 1) * tread
            zt = z0 + rise * (k + 1) / nst + 0.1
            zb = z0 + rise * k / nst + 0.1
            q2("STP", P(t0, -step_hw, zb), P(t0, step_hw, zb), P(t0, step_hw, zt), P(t0, -step_hw, zt))   # riser
            q2("STP", P(t0, -step_hw, zt), P(t1, -step_hw, zt), P(t1, step_hw, zt), P(t0, step_hw, zt))  # tread
            if look:                                                  # yellow edge lines on every step (2026)
                for s_ in (-step_hw + 0.08, step_hw - 0.3):
                    g.quad("YLN", P(t0 + 0.06, s_, zt + 0.06), P(t1 - 0.06, s_, zt + 0.06), P(t1 - 0.06, s_ + 0.22, zt + 0.06), P(t0 + 0.06, s_ + 0.22, zt + 0.06))
        q2("STP", P(run - flat, -step_hw, z1 + 0.1), P(run, -step_hw, z1 + 0.1), P(run, step_hw, z1 + 0.1), P(run - flat, step_hw, z1 + 0.1))
        # the truss: side cladding from under the steps to the deck, the deck strip, the underside
        DEP, DECK = 2.6, 1.2
        ts = [0.0, flat, run - flat, run]
        for side in (-1, 1):
            s_out, s_in = side * hw, side * step_hw
            for a, b in zip(ts, ts[1:]):
                za, zb = line_z(a), line_z(b)
                # outer face
                q = [P(a, s_out, za - DEP), P(b, s_out, zb - DEP), P(b, s_out, zb + DECK), P(a, s_out, za + DECK)]
                q2(clad, *(q if side < 0 else q[::-1]))
                # inner skirt (faces the steps)
                q = [P(a, s_in, za + 0.1), P(b, s_in, zb + 0.1), P(b, s_in, zb + DECK), P(a, s_in, za + DECK)]
                q2("STL", *(q[::-1] if side < 0 else q))
                # the deck strip on top
                q = [P(a, s_out, za + DECK), P(b, s_out, zb + DECK), P(b, s_in, zb + DECK), P(a, s_in, za + DECK)]
                q2("STL", *(q if side > 0 else q[::-1]))
                q2("STL", *(q[::-1] if side > 0 else q))
            # the glass balustrade on the deck, the black handrail on top, rounded over each end
            sm = side * (hw - 0.45)
            for a, b in zip(ts, ts[1:]):
                za, zb = line_z(a), line_z(b)
                q = [P(a, sm, za + DECK), P(b, sm, zb + DECK), P(b, sm, zb + DECK + 1.9), P(a, sm, za + DECK + 1.9)]
                (q2 if look else g.quad)(glass, *q)
                g.tube("DRK", P(a, sm, za + DECK + 2.0), P(b, sm, zb + DECK + 2.0), 0.35)
            for (t_end, z_end, dirn) in ((0.0, z0, -1), (run, z1, 1)):
                prev = P(t_end, sm, z_end + DECK + 2.0)
                for k in range(1, 7):
                    ang = math.pi * k / 6
                    cur = P(t_end + dirn * 0.9 * math.sin(ang), sm, z_end + DECK + 1.1 + 0.9 * math.cos(ang))
                    g.tube("DRK", prev, cur, 0.35)
                    prev = cur
            # end caps of the truss
            for (t_end, z_end) in ((0.0, z0), (run, z1)):
                q = [P(t_end, s_out, z_end - DEP), P(t_end, s_in, z_end - DEP), P(t_end, s_in, z_end + DECK), P(t_end, s_out, z_end + DECK)]
                q2(clad, *q)
                if not look:
                    q2(clad, *q[::-1])
        for a, b in zip(ts, ts[1:]):
            za, zb = line_z(a), line_z(b)
            q2(clad, P(a, hw, za - DEP), P(b, hw, zb - DEP), P(b, -hw, zb - DEP), P(a, -hw, za - DEP))
        # landing plates on the floors
        g.box("STL", p_lo[0] - d[0] * 1.6, p_lo[1] - d[1] * 1.6, z0, wdt, 3.2, 0.12, yaw + math.pi / 2)
        g.box("STL", p_hi[0] + d[0] * 1.6, p_hi[1] + d[1] * 1.6, z1, wdt, 3.2, 0.12, yaw + math.pi / 2)
        # collision (owner, 19 Nov 2026: "some part of the elevator is not collidable and i fall off"): one smooth ramp
        # whose top runs through the middle of the step faces and meets each flat end flush, a landing box under the
        # floor plate and the two flat steps at each end, and the two sides
        TH = 1.5
        slope = math.atan2(rise, slope_run)
        ta, tb = flat - tread / 2, run - flat - tread / 2         # the ramp top is at z0 + 0.1 / z1 + 0.1 there
        tm = (ta + tb) / 2 + math.sin(slope) * TH / 2
        zm = z0 + 0.1 + rise / 2 - math.cos(slope) * TH / 2
        c = P(tm, 0, 0)
        COLL.append((c[0], c[1], zm - TH / 2, (tb - ta) / math.cos(slope), 2 * step_hw, TH, yaw, slope))
        for t0, t1, zl in ((-3.2, flat, z0), (tb, run + 3.2, z1)):
            c = P((t0 + t1) / 2, 0, 0)
            COLL.append((c[0], c[1], zl + 0.1 - 1.0, t1 - t0, wdt, 1.0, yaw))
        for sgn in (1, -1):
            for a, b in zip(ts, ts[1:]):
                c = P((a + b) / 2, sgn * (hw - 0.4), 0)
                zl = min(line_z(a), line_z(b))
                COLL.append((c[0], c[1], zl, b - a, 0.8, abs(line_z(b) - line_z(a)) + DECK + 2.0, yaw))

    for i_, (p_lo, p_hi, z0, z1) in enumerate(RUNS):
        escalator(p_lo, p_hi, z0, z1, look=LOOK26[i_] if INT26 else None)

    # shops round the galleries on GF-3F: glass fronts (door in the middle), white fascia with a warm strip and a sign,
    # charcoal square columns, partitions to the outer wall, a caramel floor border, downlights in the gallery ceiling
    usable = IB.buffer(-1.0)
    n_units = 12
    entr_dirs = [math.atan2(m_[1] - cy, m_[0] - cx) for (m_, n_, w_, t_, L_) in ENTR]
    unit_ang = 2 * math.pi / n_units
    shops = []
    RX, RY = ATR_RX + GALLERY, ATR_RY + GALLERY
    for k in range(OPEN_FLOORS):
        z, h = POD_Z[k], POD_H[k]
        top_z = z + h - 1.5
        for u in range(n_units):
            a0_, a1_ = u * unit_ang, (u + 1) * unit_ang
            am = (a0_ + a1_) / 2
            corridor = k == 0 and any(abs(math.atan2(math.sin(am - ed), math.cos(am - ed))) < unit_ang * 0.6 for ed in entr_dirs)
            pts = [(cx + RX * math.cos(a0_ + (a1_ - a0_) * s / 4), cy + RY * math.sin(a0_ + (a1_ - a0_) * s / 4)) for s in range(5)]
            if not all(usable.contains(Point(p)) for p in pts):
                continue
            far = [(cx + 400 * math.cos(a0_), cy + 400 * math.sin(a0_)), (cx + 400 * math.cos(a1_), cy + 400 * math.sin(a1_))]
            area = Polygon(pts + [far[1], far[0]]).buffer(0).intersection(IB)
            if area.is_empty or area.area < 60:
                continue
            for s in range(4):
                p, q = pts[s], pts[s + 1]
                g.quad("CAR", (p[0], p[1], z + 0.07), (q[0], q[1], z + 0.07),
                       (cx + (RX - 0.8) * (q[0] - cx) / RX, cy + (RY - 0.8) * (q[1] - cy) / RY, z + 0.07),
                       (cx + (RX - 0.8) * (p[0] - cx) / RX, cy + (RY - 0.8) * (p[1] - cy) / RY, z + 0.07))
                pc = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2)
                pi_ = (cx + (RX - GALLERY / 2) * (pc[0] - cx) / RX, cy + (RY - GALLERY / 2) * (pc[1] - cy) / RY)
                disc = [(pi_[0] + 0.7 * math.cos(a * math.pi / 4), pi_[1] + 0.7 * math.sin(a * math.pi / 4)) for a in range(8)]
                g.cap("LIT", disc, z + h - 1.55, down=True)
            if corridor:
                continue  # the entrance corridors on the ground floor: open
            shops.append((k, u))
            for s in range(4):
                p, q = pts[s], pts[s + 1]
                segs = [(p, q)]
                if s == 1:
                    e = unit((q[0] - p[0], q[1] - p[1]))
                    segs = [(p, (q[0] - e[0] * 2.4, q[1] - e[1] * 2.4))]
                if s == 2:
                    e = unit((q[0] - p[0], q[1] - p[1]))
                    segs = [((p[0] + e[0] * 2.4, p[1] + e[1] * 2.4), q)]
                for (pa, pb) in segs:
                    g.wall("GLS", pa, pb, z + 0.1, top_z - 2.0, inward=True)
                    coll_wall(pa, pb, z, top_z - 2.0 - z, 0.4)
                if not INT26:
                    g.wall("MUW", p, q, top_z - 2.0, top_z, inward=True)
                g.wall("LIT", p, q, top_z, top_z + 0.25, inward=True)
            if INT26:
                with g.keep(cx, cy, 0.0):
                    I26.shop_band(k, u, [g.local(p) for p in pts], g.f(top_z - 2.0), g.f(top_z), cx, cy)
            for s in (0, 4):
                p = pts[s]
                g.box("GRC" if INT26 else "CHR", p[0], p[1], z, 1.6, 1.6, h - 1.5, math.atan2(p[1] - cy, p[0] - cx))
                COLL.append((p[0], p[1], z, 1.6, 1.6, h - 1.5, math.atan2(p[1] - cy, p[0] - cx)))
            # the sign on the fascia (a SurfaceGui text in Studio), facing the gallery
            sp = pts[2]
            nrm = unit((cx - sp[0], cy - sp[1]))
            if not ONE:  # (1:1: blank sign bands, no invented shop names: invented-content audit 6)
              SIGNS.append({"c": (sp[0] + nrm[0] * 0.08, sp[1] + nrm[1] * 0.08), "z0": top_z - 1.7, "w": 9.0, "h": 1.4,
                          "n": nrm, "text": SHOP_NAMES[k][u % 12], "floor": k})
            for a_, pp in ((a0_, pts[0]), (a1_, pts[4])):
                ray = LineString([pp, (cx + 400 * math.cos(a_), cy + 400 * math.sin(a_))])
                hit = ray.intersection(IB)
                seg = None
                if hit.geom_type == "LineString" and not hit.is_empty:
                    seg = list(hit.coords)
                elif hasattr(hit, "geoms"):
                    parts = [G for G in hit.geoms if G.geom_type == "LineString"]
                    if parts:
                        seg = list(min(parts, key=lambda G: G.distance(Point(pp))).coords)
                if seg and len(seg) >= 2:
                    s0, s1 = seg[0], seg[-1]
                    g.wall("CEL", s0, s1, z + 0.05, top_z)
                    g.wall("CEL", s1, s0, z + 0.05, top_z)
                    coll_wall(s0, s1, z, top_z - z, 0.4)
            cpt = area.representative_point()
            if ONE:
                # player-scale fit-out in a KEEP frame at the shop front; the shop's outline and height in true studs
                from shapely import affinity as _aff
                fr = pts[2]
                with g.keep(fr[0], fr[1], z):
                    shop_fit(SHOP_NAMES[k][u % 12], _aff.scale(area, X1.S, X1.S, origin=(fr[0], fr[1])), fr,
                             (fr[0] + (cx - fr[0]) * X1.S, fr[1] + (cy - fr[1]) * X1.S), z, z + g.f(top_z) - g.f(z),
                             (u * 7 + k * 3) % 6)
            else:
                shop_fit(SHOP_NAMES[k][u % 12], area, pts[2], (cx, cy), z, top_z, (u * 7 + k * 3) % 6)
            g.box("LIT", cpt.x, cpt.y, top_z - 0.15, 6.0, 4.0, 0.1, am, faces=("bottom",))
            LIGHTS.append({"p": (cpt.x, cpt.y, top_z - 1.0), "kind": "shop"})
    # the west lobby: dark granite columns, a three-ring light over a round planter
    for sx, sy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        p = (lob_c[0] + t[0] * sx * 7 + n[0] * sy * 6, lob_c[1] + t[1] * sx * 7 + n[1] * sy * 6)
        if IB.contains(Point(p)):
            g.box("DRK", p[0], p[1], 0.0, 1.6, 1.6, 26.0, math.atan2(t[1], t[0]))
            COLL.append((p[0], p[1], 0.0, 1.6, 1.6, 26.0, math.atan2(t[1], t[0])))
    for r, zz in ((3.2, 19.0), (2.4, 18.0), (1.6, 17.0)):
        pts = [(lob_c[0] + r * math.cos(a * math.pi / 8), lob_c[1] + r * math.sin(a * math.pi / 8), zz) for a in range(17)]
        for i in range(16):
            g.tube("LIT", pts[i], pts[i + 1], 0.25)
        g.tube("STL", (lob_c[0], lob_c[1], zz), (lob_c[0], lob_c[1], 25.0), 0.06)
    pl = [(lob_c[0] + 2.2 * math.cos(a * math.pi / 6), lob_c[1] + 2.2 * math.sin(a * math.pi / 6)) for a in range(12)]
    g.ring("PGR", pl, 0.0, 1.4)
    g.cap("HDG", pl, 1.4)
    COLL.append((lob_c[0], lob_c[1], 0.0, 4.4, 4.4, 1.4, 0.0))
    LIGHTS.append({"p": (lob_c[0], lob_c[1], 16.0), "kind": "lobby"})
    for k in range(OPEN_FLOORS):
        z = POD_Z[k]
        for j in range(6):
            a = 2 * math.pi * j / 6
            LIGHTS.append({"p": (cx + (ATR_RX + 4) * math.cos(a), cy + (ATR_RY + 4) * math.sin(a), z + POD_H[k] - 2.5),
                           "kind": "mall"})
    return len(shops)


# ---------------------------------------------------------------------------------------------------------------------
def build():
    with (g.ground() if ONE else _null()):
        paving()
    podium()
    dome()
    corner_front()
    west_entrance()
    whiteroof()
    # night (photos at blue hour / night): tower B (BIDV, ooredoo) about 20% of its bays lit, amber, pale yellow and
    # cool white mixed; tower A (CB Bank) few windows and one lit bay per floor up one column
    office = [("NWA", 0.45), ("NWY", 0.3), ("NWC", 0.25)]
    tA = office_tower(A, 0.0, 26, "SPA", "GLA", 4.8, ground=True, crown_grp="CRN", lip=0.5,
                      night=(0.07, office, 11, lambda i, k, nb, f: i == 0 and k == nb // 2))
    tB = office_tower(B, POD_TOP - 1.0, 20, "SPB", "GLB", 3.2, band_h=2.2, crown_grp="SPB", lip=1.0,
                      night=(0.2, office, 23, None))
    melia()
    if not ONE:  # (1:1: that lot holds a real OSM building, placed by the buildings agent; Lake Suites not verified)
        lake_suites()
    with (g.ground() if ONE else _null()):
        plinth()
        props()
    nshops = interior()
    return tA, tB, nshops


def main_1to1():
    """YANGON_SCALE=1to1 python mc3d.py -> imports/sync/landmarks/mc1/mc1*.glb + build/landmarks/p1_refit/mc1_*"""
    gr = LAY["ground"]
    y0, plane = gr["y0"], gr["plane"]
    tA, tB, nshops = build()
    cnt = g.count()
    print("tower tops (pre-map)", tA, tB, "-> studs", round(g.f(tA), 1), round(g.f(tB), 1), "shops", nshops,
          "tris", sum(cnt.values()))
    print(sorted(cnt.items(), key=lambda kv: -kv[1]))
    out = os.path.join(HERE, "..", "..", "..", "imports", "sync", "landmarks", "mc1", "mc1.glb")
    files = X1.export(g, y0, plane, out, "mc1")
    for f in files:
        print(f)
    OUTD = os.path.join(HERE, "..", "..", "..", "build", "landmarks", "p1_refit")
    os.makedirs(OUTD, exist_ok=True)
    open(os.path.join(OUTD, "mc1_collide.txt"), "w").write(X1.collide_text(COLL, GCOLL, y0, plane, "mc1") + chr(10))
    json.dump(X1.lights_world(LIGHTS, y0, plane), open(os.path.join(OUTD, "mc1_lights.json"), "w"))
    carve = []
    for cx, cy, z0, sx, sy, sz, yaw in CARVE:
        X, Z = X1.OX1 + cx, X1.OZ1 - cy
        carve.append([round(X, 2), round(X1.plane_y(plane, X, Z) + z0 + sz / 2, 2), round(Z, 2), round(sx, 2), round(sz, 2), round(sy, 2), round(yaw, 4)])
    site = [[list(X1.world_of_model(x * X1.S, yy * X1.S)) for x, yy in r] for r in LAY["site"]]
    foot = [[list(X1.world_of_model(x * X1.S, yy * X1.S)) for x, yy in poly] for poly in (POD, ccw([V(p) for p in LAY["melia_osm"][:-1]]), A, B)]
    json.dump({"y0": y0, "plane": plane, "carve": carve, "site": site, "footprints": foot, "files": [f[0] for f in files]},
              open(os.path.join(OUTD, "mc1_meta.json"), "w"))
    json.dump({"g": g.g, "gg": g.gg, "y0": y0, "plane": plane}, open(os.path.join(OUTD, "mc1_tris.json"), "w"))
    print("collide", len(COLL), "+ ground", len(GCOLL), "lights", len(LIGHTS), "carve", len(carve))


if __name__ == "__main__" and ONE:
    main_1to1()
    sys.exit(0)

if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    plane = None
    for i, a in enumerate(sys.argv):
        if a == "--plane":
            plane = [float(v) for v in sys.argv[i + 1].split(",")]
            args = [x for x in args if x != sys.argv[i + 1]]
    y0 = float(args[0]) if args else 28.8
    tA, tB, nshops = build()
    cnt = g.count()
    print("tower tops", tA, tB, "shops", nshops, "tris", sum(cnt.values()))
    print(sorted(cnt.items(), key=lambda kv: -kv[1]))
    out = os.path.join(HERE, "..", "..", "..", "imports", "sync", "landmarks", "mc3d.glb")
    files = LG.export(g, y0, out, plane=plane, ground_groups=("PAV", "LAW", "HDG", "PGR", "PBD", "ORG", "GLD"), tag="mc")
    for f in files:
        print(f)
    open(os.path.join(ROOT, "mc3d_collide.txt"), "w").write(LG.collide_text(COLL, y0, plane) + chr(10))
    json.dump({"boards": BOARDS, "y0": y0, "plane": plane}, open(os.path.join(ROOT, "mc3d_boards.json"), "w"))
    json.dump(LIGHTS, open(os.path.join(ROOT, "mc3d_lights.json"), "w"))
    json.dump(SIGNS, open(os.path.join(ROOT, "mc3d_signs.json"), "w"))
    print("collide boxes", len(COLL), "boards", len(BOARDS), "lights", len(LIGHTS), "signs", len(SIGNS))
    # the model-coords triangles for the Blender preview
    json.dump({k: v for k, v in g.g.items()}, open(os.path.join(ROOT, "mc3d_tris.json"), "w"))
