"""board_mesh.py: the two steel billboards from sheet/billboard_sheet.png and the clip photos (0929 at 69 s, 0936 at 31 s).
Studs (3 = 1 m), origin = the ground at the post's middle, front = -Z (Roblox). Writes imports/billboards/billboards.glb
(BBL / BBS = steel, LNL / LNS = lamp glass) and model/boards.npz for the render. Shadows are baked as corner colours.
L 12 x 4 m, printed on both sides, foot walks, 3 lamp arms a side; S 8 x 2.7 m, one side, open steel back, 2 arms, knee braces."""
import json, math, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); G = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(G, "tools/yangon/city"))
from glb import Mesh, write_glb, code, check_glb
V = lambda *a: np.array(a, float)
unit = lambda v: v / np.linalg.norm(v)
ROW = dict(green=(4, 226), galv=(236, 300), lace=(306, 374), grate=(378, 446))
PATCH = dict(conc=(4, 452, 116, 508), dark=(128, 452, 184, 508), cable=(192, 452, 214, 508), back=(222, 452, 508, 508))
WHITE = (255, 255, 255)
class B:
    def __init__(s): s.m = Mesh(); s.k = 0
    def quad(s, a, b, c, d, uv, n=None):
        s.m.quad(tuple(a), tuple(b), tuple(c), tuple(d), *uv, WHITE, [tuple(q) for q in n] if n else None)
    def row_uv(s, row, L, h, scale=22.0, full=False):
        y0, y1 = ROW[row]; s.k += 1
        if full: return (0, y0 / 512, L * scale / 512, y1 / 512)
        span = min(h * scale, y1 - y0); o = (s.k * 37) % max(1, int(y1 - y0 - span) + 1); u = (s.k * 61 % 512) / 512
        return (u, (y0 + o) / 512, u + L * scale / 512, (y0 + o + span) / 512)
    def beam(s, p0, p1, w, h, up=(0, 1, 0), row="green", caps=(1, 1), faces="tbsn", patch=None, full=""):
        """a square bar p0 -> p1, w wide (side), h tall (up); faces t top, b bottom, s / n the two sides"""
        p0, p1 = np.array(p0, float), np.array(p1, float); d = p1 - p0; L = np.linalg.norm(d); d /= L
        up = np.array(up, float); sd = unit(np.cross(d, up)); up = np.cross(sd, d)
        c = lambda e, a, b: (p0 if e == 0 else p1) + sd * a * w / 2 + up * b * h / 2
        def face(a, b, cc, dd, across, key):
            if patch:
                x0, y0, x1, y1 = [q / 512 for q in PATCH[patch]]
            else: x0, y0, x1, y1 = s.row_uv(row, L, across, full=key in full)
            s.quad(a, b, cc, dd, ((x0, y1), (x1, y1), (x1, y0), (x0, y0)))
        if "s" in faces: face(c(0, 1, -1), c(1, 1, -1), c(1, 1, 1), c(0, 1, 1), h, "s")
        if "n" in faces: face(c(1, -1, -1), c(0, -1, -1), c(0, -1, 1), c(1, -1, 1), h, "n")
        if "t" in faces: face(c(0, 1, 1), c(1, 1, 1), c(1, -1, 1), c(0, -1, 1), w, "t")
        if "b" in faces: face(c(0, -1, -1), c(1, -1, -1), c(1, 1, -1), c(0, 1, -1), w, "b")
        r = PATCH[patch] if patch else None
        def cap(q):
            x0, y0, x1, y1 = [v / 512 for v in r] if r else s.row_uv(row, w, h)
            s.quad(*q, ((x0, y1), (x1, y1), (x1, y0), (x0, y0)))
        if caps[0]: cap((c(0, -1, -1), c(0, 1, -1), c(0, 1, 1), c(0, -1, 1)))
        if caps[1]: cap((c(1, 1, -1), c(1, -1, -1), c(1, -1, 1), c(1, 1, 1)))
    def tube(s, p0, p1, r0, r1, n, row="green", rings=1, caps=(0, 0), up=(0, 0, 1), vv=(0.0, 1.0), uspan=.5):
        p0, p1 = np.array(p0, float), np.array(p1, float); d = unit(p1 - p0); a = unit(np.cross(d, np.array(up, float))); b = np.cross(d, a)
        y0, y1 = ROW[row]; slope = (r0 - r1) / np.linalg.norm(p1 - p0)
        P = lambda t, i: p0 + (p1 - p0) * t + (a * math.cos(2 * math.pi * i / n) + b * math.sin(2 * math.pi * i / n)) * (r0 + (r1 - r0) * t)
        N = lambda i: unit(a * math.cos(2 * math.pi * i / n) + b * math.sin(2 * math.pi * i / n) + d * slope)
        for r in range(rings):
            t0, t1 = r / rings, (r + 1) / rings; v = lambda t: (y1 + (y0 - y1) * (vv[0] + (vv[1] - vv[0]) * t)) / 512
            for i in range(n):
                u0, u1 = i / n * uspan, (i + 1) / n * uspan
                s.quad(P(t0, i), P(t0, i + 1), P(t1, i + 1), P(t1, i), ((u0, v(t0)), (u1, v(t0)), (u1, v(t1)), (u0, v(t1))), [N(i), N(i + 1), N(i + 1), N(i)])
        for e, on in enumerate(caps):
            if on:
                m0 = p0 if e == 0 else p1; q = [P(e, i) for i in range(n)]; o = (y0 + y1) / 1024
                uvp = lambda p: (0.3 + np.dot(p - m0, a) * 20 / 512, o + np.dot(p - m0, b) * 20 / 512)
                for i in range(1, n - 1):
                    t = (q[0], q[i], q[i + 1]) if e else (q[0], q[i + 1], q[i]); s.m.tri(*[tuple(x) for x in t], *[uvp(x) for x in t], WHITE)
    def plate(s, tri, t, row="green"):
        """a flat triangular fin, t thick: corners tri (counter-clockwise from its +normal side)"""
        a, b, c = [np.array(q, float) for q in tri]; n = unit(np.cross(b - a, c - a)) * t / 2; k = s.row_uv(row, 2, 2)
        uv = ((k[0], k[3]), (k[0] + .08, k[3]), (k[0], k[1]))
        s.m.tri(tuple(a + n), tuple(b + n), tuple(c + n), *uv, WHITE); s.m.tri(tuple(a - n), tuple(c - n), tuple(b - n), uv[0], uv[2], uv[1], WHITE)
        for p, q in ((a, b), (b, c), (c, a)): s.quad(p - n, q - n, q + n, p + n, ((k[0], k[3]), (k[0] + .1, k[3]), (k[0] + .1, k[3] - .01), (k[0], k[3] - .01)))
def foot(b, r, fl):
    b.beam((0, -2.2, 0), (0, .35, 0), fl * 2 + 1.0, fl * 2 + 1.0, (0, 0, 1), patch="conc", caps=(0, 1))
    b.tube((0, .35, 0), (0, .62, 0), fl, fl, 16, caps=(0, 1), vv=(.0, .03))
    for i in range(8):
        a = 2 * math.pi * (i + .5) / 8; d = V(math.cos(a), 0, math.sin(a))
        b.beam(d * (fl - .32) + V(0, .62, 0), d * (fl - .32) + V(0, .9, 0), .26, .26, d, row="galv", caps=(0, 1))
        a = 2 * math.pi * i / 8; d = V(math.cos(a), 0, math.sin(a))
        b.plate((d * (r - .05) + V(0, .62, 0), d * (r - .05) + V(0, 2.3, 0), d * (fl - .12) + V(0, .62, 0)), .14)
def rungs(b, x0, d, side, y0, y1, step, w=.95, out=.55):
    """U step irons on a face at x0 + d, running along `side`"""
    y = y0
    while y < y1:
        a, c = x0 + side * w / 2 + V(0, y, 0), x0 - side * w / 2 + V(0, y, 0)
        b.beam(a - d * .1, a + d * out, .13, .13, row="galv", caps=(0, 0)); b.beam(c - d * .1, c + d * out, .13, .13, row="galv", caps=(0, 0))
        b.beam(a + d * out, c + d * out, .13, .13, row="galv", caps=(1, 1)); y += step
def arm(b, ln, x, y, z0, s, reach, drop=.0):
    """a white-grey lattice arm from the top edge (z0) out to s * reach, a floodlight looking back down at the print"""
    f = V(0, 0, s); a0, a1 = V(x, y + .25, z0), V(x, y + 1.15, z0 + s * reach); c0, c1 = V(x, y + 1.15, z0), V(x, y + 1.45, z0 + s * reach)
    b.beam(a0, a1, .18, .18, patch="cable", caps=(0, 0)); b.beam(c0, c1, .18, .18, patch="cable", caps=(0, 0)); b.beam(c0 + V(0, .1, 0), a0 - V(0, .5, 0), .3, .3, (0, 0, 1), patch="cable", caps=(1, 0))
    n = 4
    for i in range(n):
        t0, t1 = i / n, (i + 1) / n; lo, hi = a0 + (a1 - a0) * t0, c0 + (c1 - c0) * t1
        b.beam(lo, hi, .07, .07, (1, 0, 0), patch="cable", caps=(0, 0))
        if i < n - 1: b.beam(hi, a0 + (a1 - a0) * t1, .07, .07, (1, 0, 0), patch="cable", caps=(0, 0))
    look = unit(V(0, -.82, -s * .57)); hx = V(1, 0, 0); c = V(x, y + 1.05, z0 + s * (reach + .35)); up = np.cross(hx, look)
    b.beam(c - look * .3, c + look * .22, 1.7, 1.15, up, patch="dark", caps=(1, 1))
    q = c + look * .28; w, h = .72, .46
    pts = [q - hx * w - up * h, q + hx * w - up * h, q + hx * w + up * h, q - hx * w + up * h]
    if np.dot(np.cross(pts[1] - pts[0], pts[2] - pts[0]), look) < 0: pts.reverse()
    ln.quad(*pts, ((0, 1), (1, 1), (1, 0), (0, 0)))
def frame(b, W, H, y0, z, s):
    """the folded vinyl's lip round the print on the face at z (outward s): 4 thin bars, the print sits 0.06 inside them"""
    e, t = .22, .12; n = V(0, 0, s)
    for y in (y0 + e / 2, y0 + H - e / 2): b.beam((-W / 2, y, z + s * t / 2), (W / 2, y, z + s * t / 2), t, e, patch="cable", caps=(1, 1))
    for x in (-W / 2 + e / 2, W / 2 - e / 2): b.beam((x, y0 + e, z + s * t / 2), (x, y0 + H - e, z + s * t / 2), t, e, (1, 0, 0), patch="cable", caps=(0, 0))
def make_L():
    b, ln = B(), B(); W, H, y0, D, r = 36.0, 12.0, 20.0, 2.4, 1.35
    foot(b, r, 2.3); b.tube((0, .62, 0), (0, 16.4, 0), r, r, 16, rings=6)
    rungs(b, V(r, 0, 0), V(1, 0, 0), V(0, 0, 1), 7.0, 17.6, 1.35); b.beam((-.5, .62, r + .1), (-.5, 17.2, r + .1), .2, .2, (0, 0, 1), patch="cable", caps=(0, 0))
    # flared head, square plate, gussets; the torsion pipe across on brackets that carry the box
    b.tube((0, 16.4, 0), (0, 18.0, 0), r, 2.0, 16, vv=(.8, .95)); b.beam((0, 18.0, 0), (0, 18.3, 0), 4.6, 3.4, (0, 0, 1))
    for sx in (-1, 1): b.plate((V(sx * r, 16.0, 0), V(sx * 2.25, 18.0, 0), V(sx * r, 18.0, 0))[::sx], .16)
    b.tube((-9, 18.95, 0), (9, 18.95, 0), .65, .65, 12, uspan=.35, vv=(.1, .9), up=(0, 1, 0))
    for sx in (-1, 1): b.tube((sx * 9, 18.95, 0), (sx * 9.25, 18.95, 0), .95, .95, 12, caps=(1, 1), vv=(0, .04), up=(0, 1, 0))
    for x in (-8, -3.2, 3.2, 8): b.beam((x, 18.3 if abs(x) < 4 else 18.45, 0), (x, 19.72, 0), .22, 2.3, (0, 0, 1), caps=(1, 0))
    # the underside: two long channels and cross members under a closed floor
    for z in (-.95, .95): b.beam((-W / 2 + .3, 19.86, z), (W / 2 - .3, 19.86, z), .34, .28, row="green", caps=(1, 1))
    for x in np.linspace(-W / 2 + 1.2, W / 2 - 1.2, 9): b.beam((x, 19.88, -.78), (x, 19.88, .78), .26, .22, caps=(0, 0), row="green")
    # the box: laced vinyl folded round it
    b.beam((-W / 2, y0 + H / 2, 0), (W / 2, y0 + H / 2, 0), D, H, faces="tb", caps=(0, 0), row="lace", full="tb")
    for sx in (-1, 1): b.beam((sx * W / 2, y0, 0), (sx * W / 2, y0 + H, 0), D, .02, (sx, 0, 0), row="lace", faces="t", caps=(0, 0), full="t")
    for s in (-1, 1): frame(b, W, H, y0, s * D / 2, s)
    rungs(b, V(W / 2, 0, 0), V(1, 0, 0), V(0, 0, 1), y0 + .9, y0 + H - .4, 1.55, w=.9, out=.45)
    # foot walks under each face, on brackets
    for s in (-1, 1):
        zc = s * (D / 2 + .95); b.beam((-W / 2 + .4, 19.5, zc), (W / 2 - .4, 19.5, zc), 1.5, .16, row="grate", full="tb")
        for x in np.linspace(-W / 2 + 1.5, W / 2 - 1.5, 7): b.plate([V(x, 19.42, s * .8), V(x, 19.42, zc + s * .7), V(x, 18.5, s * .8)][::-s], .14)
        for x in (-12, 0, 12): arm(b, ln, x, y0 + H, s * (D / 2 - .15), s, 3.15)
    return b.m, ln.m, dict(face=[W - .5, H - .5, D + .12], at=[0, y0 + H / 2, 0])
def make_S():
    b, ln = B(), B(); W, H, y0, r = 24.0, 8.0, 17.0, .9; zf = -1.75
    foot(b, r, 1.7); b.tube((0, .62, 0), (0, y0 + 5.2, 0), r, r, 14, rings=7, caps=(0, 1))
    rungs(b, V(r, 0, 0), V(1, 0, 0), V(0, 0, 1), 7.0, 16.0, 1.35, w=.8); b.beam((-.35, .62, r + .1), (-.35, y0 + 2, r + .1), .18, .18, (0, 0, 1), patch="cable", caps=(0, 0))
    # vinyl sheet: thin edge, its bare back between the bars
    b.beam((-W / 2, y0 + H / 2, zf), (W / 2, y0 + H / 2, zf), .3, H, faces="tb", caps=(1, 1), patch="cable")
    x0, yy0, x1, yy1 = [q / 512 for q in PATCH["back"]]; zb = zf + .15
    b.quad((-W / 2, y0, zb), (W / 2, y0, zb), (W / 2, y0 + H, zb), (-W / 2, y0 + H, zb), ((x0, yy1), (x1, yy1), (x1, yy0), (x0, yy0)))
    frame(b, W, H, y0, zf - .15, -1)
    zt = zb + .3; xs = np.linspace(-W / 2 + .3, W / 2 - .3, 7)
    for y in (y0 + .2, y0 + H / 2, y0 + H - .2): b.beam((-W / 2 + .1, y, zt - .08), (W / 2 - .1, y, zt - .08), .3, .3, row="green")
    for x in xs: b.beam((x, y0 + .1, zt + .24), (x, y0 + H - .1, zt + .24), .3, .26, (0, 0, 1), row="green")
    for i in range(6):
        for ya, yb in ((y0 + .4, y0 + H / 2 - .2), (y0 + H - .4, y0 + H / 2 + .2)):
            lo, hi = (xs[i] + .15, xs[i + 1] - .15) if i % 2 == 0 else (xs[i + 1] - .15, xs[i] + .15)
            b.beam((lo, ya, zt + .16), (hi, yb, zt + .16), .14, .14, (0, 0, 1), row="green", caps=(0, 0))
    # two pipes hang the frame on the post, knee braces hold it up
    for y in (y0 + 1.4, y0 + 4.6):
        b.beam((-7.8, y, zt + .62), (7.8, y, zt + .62), .52, .52, row="green"); 
        for sx in (-1, 1): b.beam((sx * .55, y - .25, zt + .6), (sx * .55, y - .25, .3), .2, .7, row="green", caps=(0, 0))
    for sx in (-1, 1): b.beam((sx * r * .6, y0 - 5.4, -.25), (sx * 7.2, y0 + 1.15, zt + .62), .36, .36, (0, 0, 1), row="green", caps=(0, 0))
    b.beam((-W / 2 + .5, y0 - .55, zf + .1), (W / 2 - .5, y0 - .55, zf + .1), .16, 1.1, (0, 0, 1), row="grate", full="tb", faces="tbsn")
    for x in np.linspace(-W / 2 + 1.4, W / 2 - 1.4, 5): b.beam((x, y0 - .7, zf + .5), (x, y0 + .3, zf + .5), .16, .2, (0, 0, 1), row="green", caps=(1, 0))
    for x in (-6, 6): arm(b, ln, x, y0 + H, zb + .1, -1, 2.7)
    return b.m, ln.m, dict(face=[W - .5, H - .5, .2], at=[0, y0 + H / 2, zf - .11])
def bake(m, face, n=128, reach=7.0, dark=.5):
    """soft contact shadows as corner colours: rays over the open half ball of each corner, against the model, print and ground"""
    P = np.array(m.P); N = np.array(m.N); T = np.array(m.T).reshape(-1, 3); tri = P[T]
    sx, sy, sz = [q / 2 for q in face["face"]]; cx, cy, cz = face["at"]; bx = []
    for s in (-1, 1): bx += [[(cx - sx, cy - sy, cz + s * sz), (cx + sx, cy - sy, cz + s * sz), (cx + sx, cy + sy, cz + s * sz)], [(cx - sx, cy - sy, cz + s * sz), (cx + sx, cy + sy, cz + s * sz), (cx - sx, cy + sy, cz + s * sz)]]
    bx += [[(-60, .3, -60), (60, .3, -60), (60, .3, 60)], [(-60, .3, -60), (60, .3, 60), (-60, .3, 60)]]
    tri = np.concatenate([tri, np.array(bx)]); a, e1, e2 = tri[:, 0], tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]
    mid = P[T].mean(1).repeat(3, 0); key = {}; col = np.ones(len(P)); i = np.arange(n) + .5
    ph = np.arccos(1 - 2 * i / n); th = math.pi * (1 + 5 ** .5) * i; D = np.c_[np.cos(th) * np.sin(ph), np.sin(th) * np.sin(ph), np.cos(ph)]
    for v in range(len(P)):
        fn = np.cross(P[v - v % 3 + 1] - P[v - v % 3], P[v - v % 3 + 2] - P[v - v % 3]); fn /= np.linalg.norm(fn) + 1e-12
        o = P[v] + (mid[v] - P[v]) * .06 + fn * .03; k = tuple(np.round(np.r_[P[v], fn], 2))
        if k in key: col[v] = key[k]; continue
        d = D[D @ fn > .05]; w = d @ fn; near = np.linalg.norm(tri.mean(1) - o, axis=1) < 45
        A, E1, E2 = a[near], e1[near], e2[near]
        h = np.cross(d[:, None], E2[None]); det = np.einsum("tk,rtk->rt", E1, h); ok = np.abs(det) > 1e-9; f = np.where(ok, 1 / np.where(ok, det, 1), 0)
        s = o - A; u = f * np.einsum("tk,rtk->rt", s, h); q = np.cross(s, E1); vv = f * (d @ q.T); t = f * np.einsum("tk,tk->t", E2, q)[None]
        hit = ok & (u >= 0) & (vv >= 0) & (u + vv <= 1) & (t > .02) & (t < reach); tt = np.where(hit, t, reach).min(1)
        col[v] = key[k] = 1 - dark * float((w * (1 - (tt / reach)) ** .8).sum() / w.sum())
    m.C = [tuple(int(round(255 * max(.45, c) ** g)) for g in (1.0, .97, 1.02)) for c in col]
    return col
if __name__ == "__main__":
    out, npz, info = [], {}, {}
    for size, fn in (("L", make_L), ("S", make_S)):
        m, ln, face = fn(); col = bake(m, face); ln.C = [(255, 255, 255)] * len(ln.P)
        for kind, q in (("BB", m), ("LN", ln)):
            lo, hi = q.box(); c = [(a + b) / 2 for a, b in zip(lo, hi)]; s = [b - a for a, b in zip(lo, hi)]
            out.append((code(kind, size, c, s), q))
            for k in "PNUCT": npz[f"{kind}{size}_{k}"] = np.array(getattr(q, k))
        info[size] = face; lo, hi = m.box()
        print(size, "steel tris", m.tris, "glass", ln.tris, "box", np.round(lo, 2), np.round(hi, 2), "shade p10 %.2f p90 %.2f" % tuple(np.percentile(col, [10, 90])))
    np.savez(os.path.join(HERE, "model/boards.npz"), **npz); json.dump(info, open(os.path.join(HERE, "model/boards.json"), "w"))
    p = os.path.join(G, "imports/billboards/billboards.glb"); i = write_glb(p, out); print(check_glb(p, i), os.path.getsize(p) // 1024, "KB"); print([n for n, _ in out])
    for k in "LS": write_glb(os.path.join(HERE, f"model/billboard_{k}.glb"), [q for q in out if q[0][3] == k])   # one a size, for model_gate.py
