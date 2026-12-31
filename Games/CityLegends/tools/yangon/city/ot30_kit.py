"""ot30_kit.py: shared kit of the three old-town places of 31 Dec 2026 (station30, secretariat30, strand30) on top of hc30_kit.py.
setup() gives the frame: u east, y up, v south, studs, y 0 = the place's own floor. Wall picture WAL: v counts down from TOP (the head of the wall
drawn now), so the black rain runs always start at the cornice; u repeats every TILE studs, shifted by OFF."""
import math, os, json, subprocess, sys, numpy as np
import hc30_kit as K
from hc30_kit import M, Edge, quad, tri, prism, ngon, lathe, world, Mesh, W_, rng
from glb import write_glb, check_glb
HERE = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(HERE + "/../../..") + "/"
S = dict(TOP=20.0, OFF=0.0, AT={}, SIZE={}); BOX, FREE = [], []
SHADE = (196, 192, 186)


def setup(deg, O, tile, atlas, sizes):
    """atlas: {mesh: {cell: (x, y, w, h)}}, sizes: {mesh: (W, H)} in px"""
    K.A0 = math.radians(deg); K.O = O; K.Y0 = 0.0; K.TILE.clear(); K.TILE.update(tile); K.pic = lambda n: cell("ART", n); K.orn = lambda n, *a: cell("CUT", n); S["AT"], S["SIZE"] = atlas, sizes; K.auto = auto; M.clear()


def top(y, off=None): S["TOP"] = y; S["OFF"] = rng.random() if off is None else off


def auto(k, P, n):
    n = n / (np.linalg.norm(n) + 1e-9); T = K.TILE.get(k, 24.0); t = np.array([n[2], 0, -n[0]]); l = np.linalg.norm(t); t = t / l if l > .3 else np.array([1.0, 0, 0])
    if k in S["AT"]: q = cell(k, "plain"); u, v = (q[0][0] + q[1][0]) / 2, (q[0][1] + q[2][1]) / 2; return [(u + .0004 * i, v + .0004 * (i % 2)) for i in range(len(P))]
    b = np.cross(n, t); b = b if b[1] >= 0 or l <= .3 else -b
    if k == "WAL" and l > .3: return [(float(p @ t) / T + S["OFF"], (S["TOP"] - float(p[1])) / T) for p in P]
    return [(float(p @ t) / T + (S["OFF"] if k == "WAL" else 0), (.93 if k == "WAL" else 0) - float(p @ b) / T * (.05 if k == "WAL" else 1)) for p in P]


def cell(k, n, x0=0., y0=0., x1=1., y1=1.):
    """corners (left low, right low, right high, left high) of a cell or of a piece of it (0..1, y from the top)"""
    x, y, w, h = S["AT"][k][n]; W, H = S["SIZE"][k]; g = 1.0; a, b = (x + g + (w - 2 * g) * x0) / W, (x + g + (w - 2 * g) * x1) / W; d, c = (y + g + (h - 2 * g) * y0) / H, (y + g + (h - 2 * g) * y1) / H
    return [(a, c), (b, c), (b, d), (a, d)]


def art(e, n, a, b, d, y0, y1, lit=0.0, col=W_, k="ART", part=(0, 0, 1, 1)):
    e.face(k, a, b, d, y0, y1, cell(k, n, *part), col)
    if lit and rng.random() < lit: e.face("LIT", a, b, d + .07, y0, y1, cell("ART", n, *part))


def front(v, face="n"):
    """an endless wall line; north: x = -u, south: x = u, east: x = -v, west: x = v (all read left to right from outside)"""
    return {"n": Edge((0, v), (-100, v)), "s": Edge((0, v), (100, v)), "e": Edge((v, 0), (v, -100)), "w": Edge((v, 0), (v, 100))}[face]


def slope(k, P, n, col=W_): (quad if len(P) == 4 else tri)(k, *P, n, None, col)


def hip(k, u0, u1, v0, v1, y0, y1, run=None, ends="we", col=W_, eave=.7, ek="WAL", ecol=SHADE, soffit=1.2, flat=None):
    """hipped roof over a rectangle, ridge along the longer side; ends = which short ends are hipped (else gable open/closed by others); flat = cut at that height"""
    lon = u1 - u0 >= v1 - v0; a0, a1, b0, b1 = (u0, u1, v0, v1) if lon else (v0, v1, u0, u1); h = (b1 - b0) / 2; m = (b0 + b1) / 2; r = h if run is None else run
    p = (lambda a, b, y: (a, y, b)) if lon else (lambda a, b, y: (b, y, a)); nn = (lambda a, b, y: (a, y, b)) if lon else (lambda a, b, y: (b, y, a)); dy = y1 - y0
    c0, c1 = a0 + (r if ends[0] != "-" else 0), a1 - (r if ends[1] != "-" else 0)
    quad(k, p(a0, b0, y0), p(a1, b0, y0), p(c1, m, y1), p(c0, m, y1), nn(0, -dy, h), None, col); quad(k, p(a0, b1, y0), p(a1, b1, y0), p(c1, m, y1), p(c0, m, y1), nn(0, dy, h), None, col)
    if ends[0] != "-": tri(k, p(a0, b0, y0), p(a0, b1, y0), p(c0, m, y1), nn(-dy, 0, r), None, col)
    if ends[1] != "-": tri(k, p(a1, b0, y0), p(a1, b1, y0), p(c1, m, y1), nn(dy, 0, r), None, col)
    if eave: rim(ek, u0, u1, v0, v1, y0 - eave, y0, soffit, ecol)


def rim(k, u0, u1, v0, v1, y0, y1, w, col=W_):
    """edge board round a rectangle with its underside, w wide"""
    C = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]; I = [(u0 + w, v0 + w), (u1 - w, v0 + w), (u1 - w, v1 - w), (u0 + w, v1 - w)]; N = [(0, 0, -1), (1, 0, 0), (0, 0, 1), (-1, 0, 0)]
    for i in range(4):
        a, b, c, d = C[i], C[(i + 1) % 4], I[(i + 1) % 4], I[i]; quad(k, (a[0], y0, a[1]), (b[0], y0, b[1]), (b[0], y1, b[1]), (a[0], y1, a[1]), N[i], None, col)
        if w: quad(k, (a[0], y0, a[1]), (b[0], y0, b[1]), (c[0], y0, c[1]), (d[0], y0, d[1]), (0, -1, 0), None, tuple(int(q * .8) for q in col))


def flat(k, u0, u1, v0, v1, y, col=W_, up=1): quad(k, (u0, y, v0), (u1, y, v0), (u1, y, v1), (u0, y, v1), (0, up, 0), None, col)


def solid(n, u0, u1, y0, y1, v0, v1): BOX.append((n, u0, u1, y0, y1, v0, v1))


def plate(n, a, b, c, d, t=2.0):
    """a tilted floor box under a drawn quad a b c d (any corner order round it, u y v)"""
    P = np.array([a, b, c, d], float); x = P[1] - P[0] + P[2] - P[3]; x /= np.linalg.norm(x); z = P[3] - P[0] + P[2] - P[1]; z -= x * (z @ x); z /= np.linalg.norm(z); y = np.cross(z, x)
    if y[1] < 0: y, z = -y, -z
    m = P.mean(0); q = P - m; sx, sz = np.abs(q @ x).max() * 2, np.abs(q @ z).max() * 2; FREE.append((n, (m - y * t / 2).tolist(), x.tolist(), y.tolist(), (sx, t, sz)))


def split(m, L):
    """halve every edge longer than L so the soft shadow has corners to sit on (bogyoke30.py)"""
    o, st = Mesh(), [[(m.P[i], m.N[i], m.U[i], m.C[i]) for i in m.T[j:j + 3]] for j in range(0, len(m.T), 3)]; mid = lambda a, b: tuple(tuple((p + q) / 2 for p, q in zip(x, y)) for x, y in zip(a, b))
    while st:
        t = st.pop(); d = [round(math.dist(t[i][0], t[(i + 1) % 3][0]), 3) for i in range(3)]; i = d.index(max(d))
        if d[i] > L: a, b, c = t[i], t[(i + 1) % 3], t[(i + 2) % 3]; h = mid(a, b); st += [[a, h, c], [h, b, c]]; continue
        o.tri(*[v[0] for v in t], *[v[2] for v in t], t[0][3], [v[1] for v in t])
    return o


def bake(w, skip=("LIT",), low=.70, soft=()):
    """soft shadow into the corner colours, in Blender (ch30_ao.py); through the queue for heavy jobs"""
    Ks = [k for k in sorted(M) if k not in skip]; np.savez(w + "/ao.npz", T=np.concatenate([np.array(M[k].P, float).reshape(-1, 3, 3) - (K.O[0], 0, K.O[1]) for k in Ks]))
    subprocess.run(["C:/Program Files/Blender Foundation/Blender 3.6/blender.exe", "-b", "-P", HERE + "/ch30_ao.py", "--", w + "/ao.npz", w + "/ao.npy"], capture_output=True, check=True); A = np.load(w + "/ao.npy").reshape(-1); i = 0
    for k in Ks:
        m, lo = M[k], .86 if k in soft else low
        for j in range(len(m.C)): f = lo + (1 - lo) * min(1, A[i] * 1.12); m.C[j] = tuple(int(c * f) for c in m.C[j]); i += 1


def halves(k, names, key):
    """one picture, more meshes: key(u, y, v) says which"""
    w = M.pop(k); [M.setdefault(n, Mesh()) for n in names]; ca, sa = math.cos(K.A0), math.sin(K.A0)
    for i in range(0, len(w.T), 3):
        j = w.T[i:i + 3]; P = [w.P[x] for x in j]; c = np.mean(P, 0) - (K.O[0], 0, K.O[1]); g = M[names[int(key(c[0] * ca + c[2] * sa, c[1], -c[0] * sa + c[2] * ca))]]
        g.tri(*P, *[w.U[x] for x in j], w.C[j[0]], [w.N[x] for x in j]); g.C[-3:] = [w.C[x] for x in j]


def write(pre, out, folder, floor, **more):
    os.makedirs(out, exist_ok=True); named, new = [], []; ca, sa = math.cos(K.A0), math.sin(K.A0); turn = lambda p: (p[0] * ca - p[2] * sa, p[1], p[0] * sa + p[2] * ca)
    for k, m in sorted(M.items()): lo, hi = m.box(); named.append((pre + "_" + k, m)); new.append(dict(n=pre + "_" + k, k=k, c=[round((p + q) / 2, 3) for p, q in zip(lo, hi)], s=[round(q - p, 3) for p, q in zip(lo, hi)], t=m.tris))
    box = [[n, *[round(q, 2) for q in world(((a + b) / 2, (y0 + y1) / 2, (c + d) / 2))], round(b - a, 2), round(y1 - y0, 2), round(d - c, 2)] for n, a, b, y0, y1, c, d in BOX]
    free = [[n, *[round(q, 3) for q in world(m)], *[round(q, 5) for q in (*turn(x), *turn(y))], *[round(q, 2) for q in s]] for n, m, x, y, s in FREE]
    info = write_glb(out + "/new.glb", named, pre.lower()); json.dump(dict(origin=[*K.O], yaw_deg=math.degrees(K.A0), floor=floor, new=new, boxes=box, plates=free, **more), open(folder + "/place.json", "w"), indent=1)
    print({p["k"]: p["t"] for p in new}, "all", sum(p["t"] for p in new), "boxes", len(box), "plates", len(free), "| read back", check_glb(out + "/new.glb", info))
