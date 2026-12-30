"""sedona_wing30.py (30 Dec 2026, owner: "Our sedona looks so bad"): the Garden Wing of the Sedona hotel again, from the
2024-2026 photos in build/places29/sedona/real: real depth (white ledge with a thin rail on every floor, white piers, wide
green windows set back over a tan wall), 7 to 10 room floors stepping down, a two-storey brown base with arches, a tall top
storey with the bow window, stepped tile roofs and the spire; the three-step entrance roof with its gablet.

    python sedona_wing30.py       -> imports/sync/landmarks/sd30/{new,cut}.glb + build/sedona30/place.json

new.glb = the new wing; cut.glb = the old merged meshes (sd1.glb = what stands in Studio) without the old wing.
World studs, 3 a metre; footprint = OSM way 374512164. Floors are level on Y0 (the old wing leaned with the pavement)."""
import json, math, os, random, sys
import numpy as np
import trimesh
from shapely.geometry import Polygon, Point, box as sbox
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from glb import Mesh, write_glb, code

ROOT = os.path.join(HERE, "..", "..", "..")
OUT = os.path.join(ROOT, "imports", "sync", "landmarks", "sd30"); os.makedirs(OUT, exist_ok=True)
Y0, F, BASE, BAY = 47.0, 9.9, 24.0, 13.3
W = lambda p: (34875 + 1.875 * p[0], 27468.75 - 1.875 * p[1])
M = {}
rng = random.Random(7)


def mesh(k): return M.setdefault(k, Mesh())


def quad(k, a, b, c, d, n, uv=None):
    """a b c d round the face, n = the side that shows"""
    a, b, c, d = [np.array(p, float) for p in (a, b, c, d)]
    uv = uv or [(0, 0), (1, 0), (1, 1), (0, 1)]
    if np.dot(np.cross(b - a, c - a) + np.cross(c - a, d - a), n) < 0:
        a, b, c, d = d, c, b, a; uv = uv[::-1]
    mesh(k).quad(tuple(a), tuple(b), tuple(c), tuple(d), *uv, (255, 255, 255))


def tri(k, a, b, c, n, uv=((0, 0), (1, 0), (.5, 1))):
    a, b, c = [np.array(p, float) for p in (a, b, c)]
    uv = list(uv)
    if np.dot(np.cross(b - a, c - a), n) < 0: b, c = c, b; uv = [uv[0], uv[2], uv[1]]
    mesh(k).tri(tuple(a), tuple(b), tuple(c), *uv, (255, 255, 255))


class Edge:
    """a wall line p -> q (world x, z), out = away from `inside`"""
    def __init__(s, p, q, inside):
        s.p, s.L = np.array(p, float), math.dist(p, q)
        s.u = (np.array(q, float) - s.p) / s.L
        n = np.array([-s.u[1], s.u[0]])
        s.n = n if np.dot(np.array(inside) - s.p, n) < 0 else -n

    def P(s, u, d, y):
        v = s.p + s.u * u + s.n * d
        return (v[0], y, v[1])

    def box(s, k, u0, u1, d0, d1, y0, y1, faces="ftbse"):
        U, N = np.array([s.u[0], 0, s.u[1]]), np.array([s.n[0], 0, s.n[1]])
        if "f" in faces: quad(k, s.P(u0, d1, y0), s.P(u1, d1, y0), s.P(u1, d1, y1), s.P(u0, d1, y1), N)
        if "t" in faces: quad(k, s.P(u0, d0, y1), s.P(u1, d0, y1), s.P(u1, d1, y1), s.P(u0, d1, y1), (0, 1, 0))
        if "b" in faces: quad(k, s.P(u0, d0, y0), s.P(u1, d0, y0), s.P(u1, d1, y0), s.P(u0, d1, y0), (0, -1, 0))
        if "s" in faces: quad(k, s.P(u0, d0, y0), s.P(u0, d1, y0), s.P(u0, d1, y1), s.P(u0, d0, y1), -U)
        if "e" in faces: quad(k, s.P(u1, d0, y0), s.P(u1, d1, y0), s.P(u1, d1, y1), s.P(u1, d0, y1), U)

    def face(s, k, u0, u1, d, y0, y1, uv=None):
        quad(k, s.P(u0, d, y0), s.P(u1, d, y0), s.P(u1, d, y1), s.P(u0, d, y1), (s.n[0], 0, s.n[1]), uv)


def cell(i, n=8):          # window atlas: 2 across, 4 down (v 0 = top of the picture)
    x, y = i % 2, i // 2
    e = .004
    return [(x / 2 + e, (y + 1) / 4 - e), ((x + 1) / 2 - e, (y + 1) / 4 - e), ((x + 1) / 2 - e, y / 4 + e), (x / 2 + e, y / 4 + e)]


def window(e, u0, u1, d, y0, y1, lit=.13, kind=None):
    if kind is None and rng.random() < lit: e.face("LIT", u0, u1, d, y0, y1, cell(rng.randrange(8)))
    else: e.face("WIN", u0, u1, d, y0, y1, cell(kind if kind is not None else rng.choice([0, 0, 1, 1, 2, 3, 4, 5, 5, 6, 7])))


def rooms(e, y, rows, blank0=False, attic=True, y_from=None):
    """the room floors of one wall; returns the height of the roof's edge"""
    nb = max(1, round(e.L / BAY)); w = e.L / nb; pw = 2.5
    top = y + rows * F
    for k in range(rows):
        z = y + k * F
        if y_from and z + F < y_from: continue
        blank = blank0 and k == 0
        e.face("TAN", 0, e.L, 0, z, z + (F if blank else 4.6))
        if not blank:
            e.box("TAN", 0, e.L, -.6, 0, z + 4.4, z + 4.6, "t")
            for b in range(nb): window(e, b * w + pw / 2, (b + 1) * w - pw / 2, -.6, z + 4.6, z + F)
        if k or not blank0: ledge(e, z, nb, w)
    a = 4.2 if attic else 0
    if attic:
        ledge(e, top, nb, w)
        e.face("TAN", 0, e.L, 0, top, top + a)
        for b in range(nb): e.face("DRK", (b + .5) * w - .8, (b + .5) * w + .8, .08, top + 2.95, top + 4.0)
    for b in range(nb + 1):
        c = b * w
        e.box("WHT", max(0, c - pw / 2) if b else -.9, min(e.L, c + pw / 2) if b < nb else e.L + .9, -.6, .9, y, top + a, "fse")
    return top + a


def ledge(e, z, nb, w):
    e.box("WHT", -2.0, e.L + 2.0, 0, 2.0, z - .3, z + 2.1)
    e.box("WHT", -2.0, e.L + 2.0, 1.7, 2.0, z + 2.42, z + 2.72, "ftb")
    for b in range(nb + 1):
        c = b * w
        e.box("WHT", c - .7, c + .7, 1.7, 1.95, z + 2.1, z + 2.45, "fse")
        if 0 < b < nb: e.face("DRK", c - .09, c + .09, 2.06, z - .3, z + 2.1)


def base(e, y1, skip=()):
    e.face("BAS", 0, e.L, 0, Y0 - 7, y1)
    e.box("BAS", -.6, e.L + .6, 0, .6, Y0 - 7, Y0 + 3.2, "ftse")                       # plinth
    for d, a, b in ((.7, y1 - 4.2, y1 - 3.4), (1.3, y1 - 3.4, y1 - 2.4), (1.9, y1 - .9, y1 + .3)):   # the stepped cornice
        e.box("TAN" if d > 1 else "BAS", -d, e.L + d, 0, d, a, b)
    n = max(1, int(e.L // 24)); w = e.L / n
    if e.L < 14: return
    for i in range(n):
        c = (i + .5) * w
        if any(a < c < b for a, b in skip): continue
        arch(e, c, 6.6, Y0 + 3.2, Y0 + 11.2)


def arch(e, c, r, y0, ys):
    N = (e.n[0], 0, e.n[1]); K = 14
    uv = cell(6)
    e.face("WIN", c - r, c + r, .1, y0, ys, uv)
    A = [(math.cos(math.pi * k / K), math.sin(math.pi * k / K)) for k in range(K + 1)]
    (u0, v1), (u1, _), (_, v0) = uv[0], uv[1], uv[2]
    T = lambda x, y: (u0 + (u1 - u0) * (x + 1) / 2, v1 + (v0 - v1) * y)
    for k in range(K):
        a, b = A[k], A[k + 1]
        tri("WIN", e.P(c, .1, ys), e.P(c + a[0] * r, .1, ys + a[1] * r), e.P(c + b[0] * r, .1, ys + b[1] * r), N, (T(0, 0), T(*a), T(*b)))
        R = r + 1.3
        quad("TAN", e.P(c + a[0] * r, .7, ys + a[1] * r), e.P(c + b[0] * r, .7, ys + b[1] * r), e.P(c + b[0] * R, .7, ys + b[1] * R), e.P(c + a[0] * R, .7, ys + a[1] * R), N)
        m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        D = np.array([e.u[0] * m[0], m[1], e.u[1] * m[0]])
        quad("TAN", e.P(c + a[0] * r, .1, ys + a[1] * r), e.P(c + b[0] * r, .1, ys + b[1] * r), e.P(c + b[0] * r, .7, ys + b[1] * r), e.P(c + a[0] * r, .7, ys + a[1] * r), -D)
        quad("TAN", e.P(c + a[0] * R, 0, ys + a[1] * R), e.P(c + b[0] * R, 0, ys + b[1] * R), e.P(c + b[0] * R, .7, ys + b[1] * R), e.P(c + a[0] * R, .7, ys + a[1] * R), D)
    for s in (-1, 1): e.box("TAN", *sorted((c + s * r, c + s * (r + 1.3))), 0, .7, y0, ys, "fse")
    e.box("DRK", c - r, c + r, .1, .35, ys - .2, ys + .2, "ftb")
    for x in (-r / 3, r / 3): e.box("DRK", c + x - .14, c + x + .14, .1, .35, y0, ys + math.sqrt(r * r - x * x), "fse")


# ---------------------------------------------------------------- roofs
def inset(poly, d):
    """a convex polygon with every side moved in by d (out when d < 0), same corners"""
    n = len(poly); c = np.mean(poly, axis=0); L = []
    for i in range(n):
        p, q = np.array(poly[i], float), np.array(poly[(i + 1) % n], float)
        u = (q - p) / np.linalg.norm(q - p); m = np.array([-u[1], u[0]])
        if np.dot(c - p, m) < 0: m = -m
        L.append((p + m * d, u))
    out = []
    for i in range(n):
        (p, u), (q, v) = L[i - 1], L[i]
        t = np.linalg.solve(np.array([[u[0], -v[0]], [u[1], -v[1]]]), q - p)
        out.append(p + u * t[0])
    return np.array(out)


def inradius(poly):
    P = Polygon(poly); a, b = 0.0, 400.0
    for _ in range(40):
        m = (a + b) / 2
        a, b = (a, m) if P.buffer(-m, join_style=2).is_empty else (m, b)
    return a


TILE = 6.0


def slope(P, Q, k="ROF"):
    """tiles between two rings [(ring xz, y), ...]"""
    (a, ya), (b, yb) = P, Q
    n = len(a); c = np.mean(a, axis=0)
    for i in range(n):
        j = (i + 1) % n
        A, B, C, D = a[i], a[j], b[j], b[i]
        u = (B - A) / np.linalg.norm(B - A); m = (A + B) / 2 - (C + D) / 2
        run = abs(np.dot((D - A), np.array([-u[1], u[0]]))); L = math.hypot(run, yb - ya)
        uv = [(np.dot(p - A, u) / TILE, 0 if q == 0 else -L / TILE) for p, q in ((A, 0), (B, 0), (C, 1), (D, 1))]
        out = (A + B) / 2 - c
        nrm = (out[0], np.linalg.norm(out) * 1.2, out[1])
        quad(k, (A[0], ya, A[1]), (B[0], ya, B[1]), (C[0], yb, C[1]), (D[0], yb, D[1]), nrm, uv)
        # the hip's own row of cap tiles
        h0, h1 = np.array([A[0], ya + .12, A[1]]), np.array([D[0], yb + .12, D[1]])
        w = .55
        if np.linalg.norm(h1 - h0) > 2:
            up = np.array([0, w, 0]); s = np.cross(h1 - h0, [0, 1, 0]); s = s / np.linalg.norm(s) * w
            for sg in (1, -1): quad("CAP", h0 + s * sg - up * .4, h1 + s * sg - up * .4, h1 + up, h0 + up, s * sg + up)


def band(ring, y0, y1, k, out=True):
    c = np.mean(ring, axis=0)
    for i in range(len(ring)):
        A, B = ring[i], ring[(i + 1) % len(ring)]; o = (A + B) / 2 - c
        quad(k, (A[0], y0, A[1]), (B[0], y0, B[1]), (B[0], y1, B[1]), (A[0], y1, A[1]), (o[0], 0, o[1]) if out else (-o[0], 0, -o[1]))


def flat(ring, y, k, up=True):
    c = np.mean(ring, axis=0)
    for i in range(len(ring)):
        A, B = ring[i], ring[(i + 1) % len(ring)]
        tri(k, (c[0], y, c[1]), (A[0], y, A[1]), (B[0], y, B[1]), (0, 1 if up else -1, 0))


def roof(poly, y, over=4.5, pitch=.5, kink=True, frac=.985, soffit=True):
    """two-slope hip roof; the pale line of the step is in every photo. Returns (last ring, y)"""
    poly = np.array(poly, float); r = inradius(poly)
    e0 = inset(poly, -over); lo = y - .2
    band(e0, lo - .9, lo, "EAV")
    if soffit: ring_flat(e0, inset(poly, .5), lo - .9, "EAV", False)
    if not kink:
        e1 = inset(poly, r * frac); y1 = lo + (over + r * frac) * pitch
        slope((e0, lo), (e1, y1)); flat(e1, y1, "ROF"); return e1, y1
    k1 = r * .3; e1 = inset(poly, k1); y1 = lo + (over + k1) * pitch * .85
    slope((e0, lo), (e1, y1))
    band(e1, y1 - .1, y1 + .9, "LIN")
    e1b = inset(poly, k1 - .5); ring_flat(e1b, e1, y1 + .9, "LIN", True); band(e1b, y1 + .3, y1 + .9, "LIN")
    e2 = inset(poly, r * frac); y2 = y1 + .9 + (r * frac - k1) * pitch
    slope((e1, y1 + .95), (e2, y2)); flat(e2, y2, "ROF")
    return e2, y2


def ring_flat(o, i, y, k, up):
    for a in range(len(o)):
        b = (a + 1) % len(o)
        quad(k, (o[a][0], y, o[a][1]), (o[b][0], y, o[b][1]), (i[b][0], y, i[b][1]), (i[a][0], y, i[a][1]), (0, 1 if up else -1, 0))


def rect(c, u, a, b):
    v = np.array([-u[1], u[0]])
    return np.array([c - u * a - v * b, c + u * a - v * b, c + u * a + v * b, c - u * a + v * b])


# ---------------------------------------------------------------- the wing
def part(pts, rows, ext, extra=None, roofed=True, blank0=False, over=4.5, pitch=.5):
    """pts: old-frame corners; ext: which edges (i -> i+1) are outside walls"""
    P = [W(p) for p in pts]; c = np.mean(P, axis=0)
    y = Y0 + BASE; top = y + rows * F + 4.2
    for i in range(len(P)):
        e = Edge(P[i], P[(i + 1) % len(P)], c)
        if i in ext:
            base(e, y, (extra or {}).get(i, ()))
            rooms(e, y, rows, blank0)
        else:
            e.face("TAN", 0, e.L, 0, y, top)
            e.box("WHT", 0, e.L, 0, .5, top - 1.2, top, "ftb")
    if roofed: roof(P, top, over, pitch)
    else: flat(np.array(P), top, "ROF")
    return P, top


def tower(c, u, a, b, y0, h):
    """the plain lift towers that look over the roofs, each with a skirt roof and a small hip roof"""
    c = np.array(W(c)); R = rect(c, u, a, b)
    band(R, y0, y0 + h, "TAN")
    s0, s1 = inset(R, -4.5), inset(R, -.05)
    ys = y0 + h * .55
    slope((s0, ys), (s1, ys + 2.6)); band(s0, ys - .8, ys, "EAV"); ring_flat(s0, s1, ys - .8, "EAV", False)
    band(inset(R, -.35), y0 + h - 2.2, y0 + h, "WHT")
    roof(R, y0 + h, 4.0, .42, kink=False)


u_n = np.array(W((-31.5, 377.1))) - np.array(W((-22.6, 459.5))); u_n = u_n / np.linalg.norm(u_n)
A2, _ = part([(-22.1, 524.9), (-28.1, 460.5), (12, 456), (17.5, 520.6)], 5, {0, 2, 3})
A1, tA = part([(-22.6, 459.5), (-31.5, 377.1), (4.8, 392.6), (10.5, 449.8)], 7, {0, 2}, blank0=True)
CH, tC = part([(-31.5, 377.1), (2.6, 351.0), (34.9, 368.7), (4.8, 392.6)], 8, {0, 2})
J, tJ = part([(2.6, 351.0), (-5.2, 268.4), (30.8, 284.8), (34.9, 368.7)], 10, {0, 2}, {0: ((48, 110),)}, roofed=False)
S1, tS = part([(-5.2, 268.4), (35.5, 235.7), (62, 262), (30.8, 284.8)], 9, {0, 2})
S2, _ = part([(35.5, 235.7), (71.7, 206.6), (94.2, 236.0), (62, 262)], 7, {0, 1, 2})
E1, _ = part([(35.3, 325.7), (71, 344), (62, 381.7), (34.9, 368.7)], 8, {0, 2})
E2, _ = part([(71, 344), (104.3, 361.0), (90.0, 395.1), (62, 381.7)], 6, {0, 1, 2})
# the low block behind the north wing
NB = np.array([W(p) for p in ((11, 449.8), (42.4, 446.7), (43.9, 465.0), (13, 467.9))])
for i in range(4): base(Edge(NB[i], NB[(i + 1) % 4], NB.mean(axis=0)), Y0 + BASE)
roof(NB, Y0 + BASE + .3)

# the top storey over the middle of the entrance front
w = Edge(J[0], J[1], np.mean(J, axis=0)); d = Edge(J[3], J[2], np.mean(J, axis=0))
t0, t1 = .19, .81
c0, c1 = w.P(w.L * t0, 1.0, 0), w.P(w.L * t1, 1.0, 0)
b0, b1 = d.P(d.L * t0, 1.0, 0), d.P(d.L * t1, 1.0, 0)
TOP = [np.array((p[0], p[2])) for p in (c0, c1, b1, b0)]
yT = tJ - 4.2; hT = 20.0
for side, (p, q) in enumerate(((TOP[0], TOP[1]), (TOP[1], TOP[2]), (TOP[2], TOP[3]), (TOP[3], TOP[0]))):
    e = Edge(p, q, np.mean(TOP, axis=0)); L = e.L
    e.face("TAN", 0, L, 0, yT, yT + hT)
    e.box("WHT", -.6, L + .6, 0, .6, yT + hT - 2.4, yT + hT)
    if side % 2: continue
    e.box("WHT", -1.6, L + 1.6, 0, 1.6, yT + .2, yT + 2.4)
    y0, y1 = yT + 4.2, yT + hT - 3.6
    m = L / 2; bw = 11.5
    for s in (-1, 1):
        for k in range(2):
            a = m + s * (bw + 3.0 + k * 14.2); u0, u1 = sorted((a, a + s * 12.0))
            for x in range(3): window(e, u0 + 4 * x, u0 + 4 * x + 4, .1, y0, y1, .2, None if k else 5)
            for x in range(4): e.box("DRK", u0 + 4 * x - .16, u0 + 4 * x + .16, .1, .4, y0, y1, "fse")
            for z in (y0, y0 + 7.8, y1): e.box("DRK", u0, u1, .1, .38, z - .16, z + .16, "ftb")
        for k in range(3):
            a = m + s * (bw + 1.9 + k * 14.2); e.box("WHT", a - 1.0, a + 1.0, 0, 1.0, yT + 2.4, yT + hT - 2.4, "fse")
    K = 10; Rr = [(m - bw * math.cos(math.pi * k / K), 6.2 * math.sin(math.pi * k / K)) for k in range(K + 1)]
    big = [(m - (bw + .9) * math.cos(math.pi * k / K), 7.1 * math.sin(math.pi * k / K)) for k in range(K + 1)]
    for k in range(K):
        def strip(ring, ya, yb, key, uv=None):
            (ua, da), (ub, db) = ring[k], ring[k + 1]
            o = np.array(e.P((ua + ub) / 2, (da + db) / 2 + .01, 0)) - np.array(e.P(m, 0, 0))
            quad(key, e.P(ua, da, ya), e.P(ub, db, ya), e.P(ub, db, yb), e.P(ua, da, yb), o, uv)
        def lid(ring, y, up, key="WHT"):
            (ua, da), (ub, db) = ring[k], ring[k + 1]
            tri(key, e.P(m, 0, y), e.P(ua, da, y), e.P(ub, db, y), (0, 1 if up else -1, 0))
        strip(Rr, y0 - .5, y1 + .6, "WIN", cell(k % 2 * 5))
        strip(big, y0 - 4.6, y0 - .4, "WHT"); lid(big, y0 - 4.6, False); lid(big, y0 - .4, True)
        strip(big, y1 + .5, y1 + 2.6, "WHT"); lid(big, y1 + .5, False); lid(big, y1 + 2.6, True)
        for ring_y in (y0 + 7.8,):
            pass
    for k in range(K + 1):
        ua, da = Rr[k]; a = np.array(e.P(ua, da, 0)); o = a - np.array(e.P(m, 0, 0)); o = o / np.linalg.norm(o); s = np.array([o[2], 0, -o[0]]) * .2
        for v, nn in ((s, o),):
            quad("DRK", a - v + o * .2 + [0, y0 - .4, 0], a + v + o * .2 + [0, y0 - .4, 0], a + v + o * .2 + [0, y1 + .5, 0], a - v + o * .2 + [0, y1 + .5, 0], nn)
# roofs beside the top storey
for a, b in ((0, t0), (t1, 1)):
    ring = [w.P(w.L * a, 0, 0), w.P(w.L * b, 0, 0), d.P(d.L * b, 0, 0), d.P(d.L * a, 0, 0)]
    roof([(p[0], p[2]) for p in ring], tJ, 4.5, .55, kink=False)
# the big roof: hip, two gablet steps, drum, skirt, steep spire (photos 5 and 14)
yR = yT + hT
r = inradius(TOP); e0 = inset(TOP, -6.5); band(e0, yR - 1.1, yR, "EAV"); ring_flat(e0, inset(TOP, .5), yR - 1.1, "EAV", False)
u = w.u; mid = np.mean(TOP, axis=0)
half = np.linalg.norm(TOP[1] - TOP[0]) / 2; dep = np.linalg.norm(TOP[2] - TOP[1]) / 2
def rect(c, u, a, b, _r=rect):          # corners in TOP's order (front left first), or the slopes twist
    R = _r(c, u, a, b); f = (R - c) @ w.n
    return R if f[0] > 0 else R[[3, 2, 1, 0]]


S = [inset(TOP, r * .28), rect(mid, u, 27, 17), rect(mid, u, 17, 12), rect(mid, u, 8.5, 8.5)]
Y = [yR + (6.5 + r * .28) * .42]
slope((e0, yR), (S[0], Y[0]))
def step(ring, y, h, grow, key="CAP"):
    band(ring, y - .5, y + h, key); g_ = inset(ring, -grow); band(g_, y + h - .7, y + h, "EAV"); ring_flat(g_, ring, y + h - .7, "EAV", False); return g_, y + h
g1, y1 = step(S[0], Y[0], 1.6, 1.6); y2 = y1 + 7.5; slope((g1, y1), (S[1], y2))
g2, y3 = step(S[1], y2, 1.8, 2.4); y4 = y3 + 6.0; slope((g2, y3), (S[2], y4))
g3, y5 = step(S[2], y4, 1.8, 2.4); y6 = y5 + 5.0; slope((g3, y5), (S[3], y6))
for (hw, y_, dd, hh) in ((15, y1 - .4, None, 7.0), (10, y3 - .4, 2.4, 5.4)):           # gablets over the front and the garden side
    for sg, ringg in ((1, g1 if dd is None else g2),):
        for v in (w.n, -w.n):
            f = mid + v * (np.max((ringg - mid) @ v) + .6); bk = mid + v * 4
            a, b, t = f - u * hw, f + u * hw, f
            A, B, Tt = (a[0], y_, a[1]), (b[0], y_, b[1]), (t[0], y_ + hh, t[1])
            Ab, Bb, Tb = (a[0] - v[0] * 14, y_, a[1] - v[1] * 14), (b[0] - v[0] * 14, y_, b[1] - v[1] * 14), (bk[0], y_ + hh, bk[1])
            N = np.array((v[0], 0, v[1])); U = np.array((u[0], 0, u[1]))
            tri("TAN", A, B, Tt, N)
            q = hw / TILE
            quad("ROF", A, Tt, Tb, Ab, U * -1 * hh + np.array((0, hw, 0)), [(0, 0), (0, -q), (2, -q), (2, 0)])
            quad("ROF", B, Tt, Tb, Bb, U * hh + np.array((0, hw, 0)), [(0, 0), (0, -q), (2, -q), (2, 0)])
            for X, Yy in ((A, Tt), (B, Tt)):       # barge boards
                X, Yy = np.array(X), np.array(Yy); o = N * .5; dn = np.array((0, 1.3, 0))
                quad("EAV", X + o, Yy + o, Yy + o - dn, X + o - dn * .2, N)
dr = rect(mid, u, 5.6, 5.6); band(dr, y6 - 1, y6 + 7.0, "CAP")
k0, k1 = rect(mid, u, 10.5, 10.5), rect(mid, u, 5.2, 5.2); band(k0, y6 + 5.6, y6 + 6.2, "EAV"); ring_flat(k0, dr, y6 + 5.6, "EAV", False)
slope((k0, y6 + 6.2), (k1, y6 + 10.2)); sp = rect(mid, u, 1.1, 1.1); slope((k1, y6 + 10.2), (sp, y6 + 27.0))
f0 = rect(mid, u, .5, .5); band(sp, y6 + 26.9, y6 + 28, "CAP"); band(f0, y6 + 28, y6 + 37, "CAP"); flat(f0, y6 + 37, "CAP")
tower((11, 372), u_n, 17, 12, tC - 4, 30)
tower((-3, 455), u_n, 12, 10, tA - 14, 30)
tower((70, 236), np.array(w.u), 11, 11, Y0 + BASE + 7 * F, 26)
tower((78, 366), np.array(w.u), 11, 11, Y0 + BASE + 6 * F, 26)

# the glass front behind the drop-off
e = w; a, b = 58, 100
e.box("WOD", a, b, 0, 1.2, Y0 + 11.6, Y0 + 14.2); e.box("WOD", a, a + 1.8, 0, 1.2, Y0 - 1, Y0 + 11.6, "fse"); e.box("WOD", b - 1.8, b, 0, 1.2, Y0 - 1, Y0 + 11.6, "fse")
for i in range(6):
    u0 = a + 1.8 + i * (b - a - 3.6) / 6; window(e, u0, u0 + (b - a - 3.6) / 6, .1, Y0, Y0 + 11.6, 1.0)
    e.box("DRK", u0 - .15, u0 + .15, .1, .5, Y0, Y0 + 11.6, "fse")

# the entrance roof: x 34794..34832, z 26835..26938 in the model (OSM drive), three steps and a gablet to the road
CAN = np.array([W(p) for p in ((-43, 283), (-23, 283), (-23, 338), (-43, 338))]); yc = Y0 + 15.2
c = CAN.mean(axis=0); ux = np.array([0.0, 1.0])
e0 = inset(CAN, -4.5); band(e0, yc - 1.2, yc, "EAV"); ring_flat(e0, inset(CAN, 1.2), yc - 1.2, "EAV", False)
band(inset(CAN, -.6), yc - 3.4, yc - 1.2, "WHT"); band(inset(CAN, 1.2), yc - 3.4, yc - 1.2, "WHT", False); ring_flat(inset(CAN, -.6), inset(CAN, 1.2), yc - 3.4, "WHT", False)
r1 = inset(CAN, 5.0); slope((e0, yc), (r1, yc + 4.4))
g1, y1 = step(r1, yc + 4.4, 1.9, 2.0, "GLD"); r2 = inset(CAN, 9.8); slope((g1, y1), (r2, y1 + 3.6))
g2, y2 = step(r2, y1 + 3.6, 1.9, 1.8, "GLD"); r3 = inset(CAN, 18.0); slope((g2, y2), (r3, y2 + 4.6)); flat(r3, y2 + 4.6, "ROF")
v = np.array([-1.0, 0.0]); f = np.array([e0[:, 0].min() - 1.0, c[1]]); hw, hh = 19, 8.6; y_ = yc - .6
N, U = np.array((v[0], 0, v[1])), np.array((ux[0], 0, ux[1]))
A, B, T = [np.array((p[0], yy, p[1])) for p, yy in ((f - ux * hw, y_), (f + ux * hw, y_), (f, y_ + hh))]; back = N * -22.0
tri("GLD", A + N * -1.2, B + N * -1.2, T + N * -1.2, N); q = hw / TILE
for X, s in ((A, -1), (B, 1)):
    quad("ROF", X, T, T + back, X + back, U * s * hh + np.array((0, hw, 0)), [(0, 0), (0, -q), (4, -q), (4, 0)])
    dn = np.array((0, 1.6, 0)); quad("EAV", X + N * .1, T + N * .1, T + N * .1 - dn, X + N * .1 - dn * .2, N); quad("EAV", X - dn * .1, T - dn * .1, T - dn * .1 + back, X - dn * .1 + back, U * -s * hh - np.array((0, hw, 0)))
# its lower link roof to the front doors
z0, z1 = 26862.0, 26912.0; x0, x1 = 34828.0, 34877.0; yl = yc - 1.0
LK = np.array([(x0, z0), (x1, z0), (x1, z1), (x0, z1)]); cz = (z0 + z1) / 2
for z, s in ((z0, -1), (z1, 1)):
    quad("ROF", (x0, yl, z), (x1, yl, z), (x1, yl + 8, cz), (x0, yl + 8, cz), (0, 25, s * 8), [(0, 0), (8, 0), (8, -4.4), (0, -4.4)])
    quad("EAV", (x0, yl - 1, z), (x1, yl - 1, z), (x1, yl, z), (x0, yl, z), (0, 0, s))
quad("WHT", (x0, yl - 1, z0), (x1, yl - 1, z0), (x1, yl - 1, z1), (x0, yl - 1, z1), (0, -1, 0))

# the fountain on the island (photo 7): a raised bowl of small black and white tiles, water over the rim, low foamy jets
FC, FN = np.array([34762.0, 26878.0]), 40
pt = lambda r, k: FC + r * np.array([math.cos(2 * math.pi * k / FN), math.sin(2 * math.pi * k / FN)])
for k in range(FN):
    a0, a1, b0, b1 = pt(20.2, k), pt(20.2, k + 1), pt(21.6, k), pt(21.6, k + 1); o = pt(1, k + .5) - FC; q = 24 / FN
    quad("CHQ", (a0[0], 45.5, a0[1]), (a1[0], 45.5, a1[1]), (b1[0], 53.0, b1[1]), (b0[0], 53.0, b0[1]), (o[0], -.15, o[1]), [(k * q, 1.3), (k * q + q, 1.3), (k * q + q, 0), (k * q, 0)])
    c0, c1 = pt(20.0, k), pt(20.0, k + 1)
    quad("CHQ", (b0[0], 53.0, b0[1]), (b1[0], 53.0, b1[1]), (c1[0], 53.0, c1[1]), (c0[0], 53.0, c0[1]), (0, 1, 0), [(k * q, .25), (k * q + q, .25), (k * q + q, 0), (k * q, 0)])
    quad("CHQ", (c0[0], 52.0, c0[1]), (c1[0], 52.0, c1[1]), (c1[0], 53.0, c1[1]), (c0[0], 53.0, c0[1]), (-o[0], 0, -o[1]), [(k * q, .2), (k * q + q, .2), (k * q + q, 0), (k * q, 0)])
for k in range(17):
    c_, h_, w_ = (FC + 16.6 * np.array([math.cos(k * math.pi / 8), math.sin(k * math.pi / 8)]), rng.uniform(4.2, 6.0), 1.5) if k < 16 else (FC, 9.5, 2.6)
    for t in (0.3 + k, 0.3 + k + math.pi / 2):
        dv = np.array([math.cos(t), math.sin(t)]) * w_ / 2; A_, B_ = c_ - dv, c_ + dv; uv = [(0, 1), (1, 1), (1, 0), (0, 0)]
        for sg in (1, -1):
            nn = (-dv[1] * sg, 0, dv[0] * sg); off = np.array(nn)[[0, 2]] * .03
            quad("JET", (A_[0] + off[0], 52.3, A_[1] + off[1]), (B_[0] + off[0], 52.3, B_[1] + off[1]), (B_[0] + off[0], 52.3 + h_, B_[1] + off[1]), (A_[0] + off[0], 52.3 + h_, A_[1] + off[1]), nn, uv)

# ---------------------------------------------------------------- write
place = {"new": [], "cut": []}
named = []
for k, m in sorted(M.items()):
    lo, hi = m.box(); n = "SW30_" + k; named.append((n, m))
    place["new"].append(dict(n=n, k=k, c=[(a + b) / 2 for a, b in zip(lo, hi)], s=[b - a for a, b in zip(lo, hi)], t=m.tris))
write_glb(os.path.join(OUT, "new.glb"), named, "sedona_wing30.py")
print({p["k"]: p["t"] for p in place["new"]}, sum(p["t"] for p in place["new"]))

old = Polygon([W(p) for p in json.load(open(os.path.join(ROOT, "build/landmarks/refs/sedona/sedona_model.json")))["374512164"]["m"]]).buffer(7.5, join_style=2)
can = sbox(34788, 26828, 34838, 26945)
g = trimesh.load(os.path.join(ROOT, "imports/sync/landmarks/sd1/sd1.glb"), process=False)
named = []
for name, m in g.geometry.items():
    kind = name.split("_")[0]
    if kind not in ("SEW", "SED", "MUL", "GLL", "CEL", "TER", "EAV", "ROF", "DRK", "NWH", "MUW", "GLD", "POL", "WAT"): continue
    f = [int(v.replace("n", "-")) / 100 for v in name.split("_")[2:]]; cc = np.array(f[:3])
    V = m.vertices * [-1, 1, -1] + cc; T = V[m.faces]; ce = T.mean(axis=1)
    lift = T[:, :, 1].max(axis=1) > 50.5 - .0079 * (ce[:, 2] - 26500) + .8
    ins = np.array([old.contains(Point(x, z)) for x, _, z in ce]) & (lift | (kind in ("SEW", "GLL", "MUL", "DRK")))
    if kind in ("POL", "WAT"): ins = np.hypot(ce[:, 0] - 34762, ce[:, 2] - 26877) < 23           # the first fountain
    if kind in ("TER", "EAV"): ins |= np.array([can.contains(Point(x, z)) for x, _, z in ce])
    if kind in ("TER", "EAV", "SED", "GLL", "MUL", "SEW", "CEL", "MUW"):          # old roof ends and the bow window reach past the walls
        ins |= ce[:, 1] > 95          # nothing else of these kinds stands that high
    if not ins.any(): continue
    keep = T[~ins]
    print(kind, len(T), "->", len(keep), name[:14])
    e = dict(k=kind, c=cc.tolist(), s=(V.max(0) - V.min(0)).tolist(), left=len(keep))
    if len(keep):
        mm = Mesh(); uv = m.visual.uv[m.faces][~ins]
        for t, q in zip(keep, uv): mm.tri(*[tuple(map(float, p)) for p in t], *[(float(a), 1 - float(b)) for a, b in q], (255, 255, 255))
        lo, hi = mm.box(); e.update(n="CUT_%s_%d" % (kind, len(named)), nc=[(a + b) / 2 for a, b in zip(lo, hi)], ns=[b - a for a, b in zip(lo, hi)]); named.append((e["n"], mm))
    place["cut"].append(e)
write_glb(os.path.join(OUT, "cut.glb"), named, "sedona_wing30.py")
json.dump(place, open(os.path.join(ROOT, "build/sedona30/place.json"), "w"))
