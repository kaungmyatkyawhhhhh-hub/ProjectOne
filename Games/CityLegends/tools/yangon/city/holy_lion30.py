"""holy_lion30.py (31 Dec 2026): the seated temple lion (chinthe), one shape for every pagoda, its paint is a picture.
    python holy_lion30.py shape                    -> imports/sync/landmarks/sg30/lion.npz (half a lion, metres, feet at y 0, looks along +z)
    python holy_lion30.py paint <folder> [look]    -> lion.png _n _r _m _e in <folder>; look = a name in LOOKS
    from holy_lion30 import put; put(mesh, frame, scale)      both halves into a glb Mesh
The shape is a solid worked out from round pieces (heights read from photos mah032/mah033 of Shwedagon's south pair, 10.8 m with the
crown), cut down to few triangles in Blender, unwrapped; both sides share one half of the picture."""
import math, os, subprocess, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..")); OUT = os.path.join(ROOT, "imports/sync/landmarks/sg30"); FILE = os.path.join(OUT, "lion.npz")
BL = "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe"
V = lambda *a: np.array(a, float)
LOOKS = dict(shwedagon=dict(body=(238, 212, 164), gold=(222, 172, 78), stripe=(240, 230, 206), beard=(34, 34, 38), mouth=(200, 62, 78), tongue=(232, 146, 150)),
             ngahtatgyi=dict(body=(206, 146, 84), gold=(214, 164, 66), stripe=(226, 196, 150), beard=(60, 40, 30), mouth=(168, 44, 50), tongue=(214, 128, 132)),
             chaukhtatgyi=dict(body=(224, 222, 214), gold=(212, 160, 62), stripe=(214, 164, 66), beard=(212, 160, 62), mouth=(168, 44, 50), tongue=(214, 128, 132)))


# ---------------------------------------------------------------- the solid
def ell(p, c, r): q = (p - c) / r; k = np.linalg.norm(q, axis=-1); return (k - 1) * min(r) * .5 + (k - 1) * np.linalg.norm(p - c, axis=-1) / np.maximum(k, 1e-6) * .5
def cone(p, a, b, ra, rb, s=(1, 1, 1)):
    p, a, b = p * s, a * s, b * s; d = b - a; t = np.clip(((p - a) @ d) / (d @ d), 0, 1); return np.linalg.norm(p - a - t[..., None] * d, axis=-1) - (ra + (rb - ra) * t)
def rbox(p, c, h, r, tilt=0.0):
    q = p - c; ct, st = math.cos(tilt), math.sin(tilt); y, z = q[..., 1] * ct - q[..., 2] * st, q[..., 1] * st + q[..., 2] * ct; q = np.abs(np.stack([q[..., 0], y, z], -1)) - (V(*h) - r)
    return np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - r
def smin(a, b, k): h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b * (1 - h) + a * h - k * h * (1 - h)
def smax(a, b, k): return -smin(-a, -b, k)


def solid(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    b = cone(p, V(0, 4.75, .55), V(0, 2.0, -2.5), 1.85, 1.62)                                               # body, chest, back
    b = smin(b, ell(p, V(0, 4.95, .75), V(2.12, 1.35, 1.72)), .5); b = smin(b, cone(p, V(0, 5.5, .45), V(0, 7.7, .55), 1.72, 1.08), .55)
    leg = cone(p, V(1.02, .55, 1.62), V(1.06, 4.4, 1.15), .72, 1.02); b = smin(b, leg, .32)
    b = smin(b, rbox(p, V(0, 2.2, .75), (.5, 2.3, .45), .15), .25)                                         # wall between the legs
    paw = ell(p, V(1.04, .30, 2.35), V(.80, .46, 1.02))
    for i in range(4): paw = smin(paw, ell(p, V(.50 + .36 * i, .24, 3.08 - .10 * abs(i - 1.5)), V(.21, .27, .40)), .07)
    b = smin(b, paw, .22)
    th = ell(p, V(1.62, 1.85, -1.75), V(.98, 1.80, 1.42)); hp = ell(p, V(1.78, .32, -.15), V(.66, .46, 1.05))
    for i in range(4): hp = smin(hp, ell(p, V(1.33 + .30 * i, .22, .72 - .08 * abs(i - 1.5)), V(.17, .24, .34)), .06)
    b = smin(b, smin(th, hp, .25), .16)
    for h, r in ((6.02, 1.93), (6.42, 1.70), (6.82, 1.50), (7.20, 1.33)):                                       # rolls round the neck, higher at the back
        yy = y + (z - .5) * .16; q = np.sqrt((np.hypot(x, z - .5) - r + .10) ** 2 + (yy - h) ** 2) - .17; b = smin(b, q, .10)
    hd = rbox(p, V(0, 8.85, .30), (1.18, 1.05, 1.10), .82); up = rbox(p, V(0, 9.42, 1.60), (1.04, .36, 1.06), .30, -.10); lo = rbox(p, V(0, 7.84, 1.36), (.98, .27, 1.0), .24, .10)
    hd = smin(smin(hd, up, .22), lo, .18); hd = smin(hd, ell(p, V(.90, 9.55, 1.0), V(.42, .40, .52)), .12); hd = smin(hd, ell(p, V(0, 9.90, 2.25), V(.52, .28, .40)), .10); hd = smin(hd, ell(p, V(.40, 9.84, 2.36), V(.27, .24, .30)), .08)
    for cx, cz in ((.16, 2.62), (.50, 2.56), (.82, 2.34), (1.0, 2.0), (1.04, 1.62)): hd = smin(hd, ell(p, V(cx, 9.52, cz), V(.20, .19, .20)), .05)
    hd = smin(hd, cone(p, V(1.06, 7.9, .4), V(1.12, 9.0, .1), .22, .30), .15)
    m = rbox(p, V(0, 8.58, 2.10), (1.4, .47, 1.05), .12, .0); hd = smax(hd, -m, .05)                      # the open mouth
    hd = smin(hd, cone(p, V(0, 8.62, 1.35), V(0, 8.24, 2.25), .62, .36, V(.62, 1.15, 1)), .10)                     # tongue
    hd = smin(hd, cone(p, V(0, 7.95, 1.75), V(0, 5.85, 2.12), .66, .06, V(1, 1, 1.5)), .06)                    # beard
    b = smin(b, hd, .16); return np.maximum(b, -y - .0)


def shape():
    from skimage.measure import marching_cubes
    os.makedirs(OUT, exist_ok=True); h = .075; X, Y, Z = np.arange(-.225, 3.0, h), np.arange(-.15, 10.6, h), np.arange(-4.6, 3.9, h); G = np.stack(np.meshgrid(X, Y, Z, indexing="ij"), -1)
    F = np.concatenate([solid(g[None])[0][None] for g in G])                      # half a lion and a bit; Blender cuts it at x 0
    v, f, _, _ = marching_cubes(F, 0, spacing=(h,) * 3); v += V(X[0], Y[0], Z[0]); np.savez(ROOT + "/build/famous30/shwedagon/work/lion_raw.npz", v=v, f=f)
    subprocess.run([BL, "-b", "-P", os.path.join(HERE, "holy_lion30_unwrap.py"), "--", ROOT + "/build/famous30/shwedagon/work/lion_raw.npz", FILE], check=True, capture_output=True)
    extras(); d = np.load(FILE); print("half a lion:", len(d["T"]), "triangles")


# teeth, eyes and crown flames are small own pieces with a flat colour: kind 0 body, 1 tooth, 2 gold, 3 eye, 4 gold in the middle (whole)
def extras():
    d = np.load(FILE); T, U, K = [d["T"]], [d["U"]], [np.zeros(len(d["T"]), int)]
    def piece(tr, kind, uv=None):
        t = np.array(tr, float); T.append(t); K.append(np.full(len(t), kind)); c = {1: (.03, .985), 2: (.10, .985), 3: (0, 0), 4: (.10, .985)}[kind]; U.append(np.array(uv) if uv is not None else np.tile(np.array(c), (len(t), 3, 1)))
    def spike(c, r, tip, kind, n=4):
        c, tip = V(*c), V(*tip); a = (tip - c) / np.linalg.norm(tip - c); u = np.cross(a, V(.3, .2, .9)); u /= np.linalg.norm(u); w = np.cross(a, u); R = [c + r[0] * u * math.cos(q) + r[1] * w * math.sin(q) for q in np.arange(n) * 2 * math.pi / n]
        piece([[R[i], R[(i + 1) % n], tip] for i in range(n)], kind)
    def tooth(c, sx, sz, h):
        """a block that gets a little narrower; h < 0 hangs down"""
        x, y, z = c; q = [(-1, -1), (1, -1), (1, 1), (-1, 1)]; A = [V(x + sx * i, y, z + sz * j) for i, j in q]; B = [V(x + sx * .74 * i, y + h, z + sz * .7 * j) for i, j in q]; tr = [[A[i], A[(i + 1) % 4], B[(i + 1) % 4]] for i in range(4)] + [[A[i], B[(i + 1) % 4], B[i]] for i in range(4)] + [[B[0], B[1], B[2]], [B[0], B[2], B[3]]]
        m = V(x, y + h / 2, z); piece([[p, r, s] if np.cross(r - p, s - p) @ ((p + r + s) / 3 - m) > 0 else [p, s, r] for p, r, s in tr], 1)
    for i in range(4): x = .10 + .20 * i; z = 2.72 - .10 * (x / .9) ** 4; tooth((x, 9.10, z - .08), .094, .08, -.27); tooth((x, 7.98, z - .36), .094, .08, .33)
    for i in range(5): z = 2.32 - .25 * i; tooth((.94, 9.08, z), .07, .115, -.25); tooth((.88, 7.97, z - .15), .07, .115, .31)
    spike((.86, 9.14, 2.50), (.14, .14), (.90, 8.62, 2.56), 1, 5); spike((.82, 7.98, 2.20), (.14, .14), (.86, 8.56, 2.26), 1, 5)
    def leaf(c, w, tip, bend, th=.13):
        """a flat flame that bends back: wide at the foot, both sides closed"""
        c, tip = V(*c), V(*tip); up = tip - c; L = np.linalg.norm(up); up /= L; ac = np.array(w, float); sd = ac - up * (ac @ up); W = np.linalg.norm(sd); sd /= W; n = np.cross(sd, up); R = []
        for q, k in ((-.25, .8), (.12, 1.0), (.42, .82), (.72, .42)): m = c + up * L * q + n * bend * math.sin(math.pi * max(q, 0)) * L; R.append([m - sd * W * k, m + n * th * k, m + sd * W * k, m - n * th * k])
        R.append([tip] * 4); tr = [x for i in range(4) for j in range(4) for x in ([R[i][j], R[i][(j + 1) % 4], R[i + 1][(j + 1) % 4]], [R[i][j], R[i + 1][(j + 1) % 4], R[i + 1][j]])]; tr = [x for x in tr if np.linalg.norm(np.cross(np.subtract(x[1], x[0]), np.subtract(x[2], x[0]))) > 1e-6]
        def out(p, q, s): g = (p + q + s) / 3; h = np.clip((g - c) @ up / L, 0, 1); d = g - c - up * ((g - c) @ up) - n * bend * math.sin(math.pi * h) * L; return [p, q, s] if np.cross(q - p, s - p) @ d > 0 else [p, s, q]
        piece([out(*x) for x in tr], 4 if abs(c[0]) < 1e-6 else 2)
    for c, w, tip, bd in (((0, 9.80, .75), (0, 0, .85), (0, 11.15, .05), -.10), ((.62, 9.72, .60), (.10, 0, .62), (.78, 10.85, -.05), -.10), ((0, 9.95, 1.45), (0, 0, .46), (0, 10.65, 1.20), 0), ((1.05, 9.55, .15), (.05, 0, .46), (1.40, 10.40, -.40), .1), ((1.14, 9.0, -.15), (0, .3, .42), (1.62, 9.62, -.85), .1), ((1.10, 8.35, -.25), (0, .3, .34), (1.48, 8.72, -.88), .1), ((0, 9.45, -.50), (.0, .30, .40), (0, 10.30, -1.25), 0), ((.62, 9.2, -.55), (.20, .3, .3), (.80, 9.95, -1.20), 0)): leaf(c, w, tip, bd)
    c, r, n = V(1.20, 9.50, 1.22), .30, 10; ax = V(.80, .12, .58); ax /= np.linalg.norm(ax); u = np.cross(V(0, 1, 0), ax); u /= np.linalg.norm(u); w = np.cross(ax, u); tr, uv = [], []      # eye: a flat bowl with rings painted on it
    ring = lambda q, h: [c + ax * h + r * q * (u * math.cos(t) + w * math.sin(t)) for t in np.arange(n) * 2 * math.pi / n]; UV = lambda q: [(.955 + .040 * q * math.cos(t), .955 + .040 * q * math.sin(t)) for t in np.arange(n) * 2 * math.pi / n]
    A, B, ua, ub = ring(1, -.12), ring(.62, .10), UV(1), UV(.62); m, um = c + ax * .16, (.955, .955)
    for i in range(n): j = (i + 1) % n; tr += [[A[i], A[j], B[j]], [A[i], B[j], B[i]], [B[i], B[j], m]]; uv += [[ua[i], ua[j], ub[j]], [ua[i], ub[j], ub[i]], [ub[i], ub[j], um]]
    piece(tr, 3, uv); T, U, K = map(np.concatenate, (T, U, K)); c = T.mean(1); nn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); np.savez(FILE, T=T, U=U, K=K, N=np.concatenate([d["N"], np.repeat((nn / (np.linalg.norm(nn, axis=1)[:, None] + 1e-9))[len(d["T"]):, None], 3, 1)]))


def put(mesh, f, scale=1.0, ao=None):
    """both halves into a Mesh at the frame's zero, looking out of its front"""
    d = np.load(FILE)
    for sg in (1, -1):
        for t, uv, nn, k in zip(d["T"], d["U"], d["N"], d["K"]):
            if k == 4 and sg < 0: continue
            P = [f.P(sg * p[0] * scale, p[2] * scale, p[1] * scale) for p in t]; Nn = [f.V(sg * q[0], q[2], q[1]) for q in nn]; o = (0, 1, 2); x = np.cross(P[1] - P[0], P[2] - P[0])
            if k in (1, 2, 4):                             # cones: outside = away from their own axis (the winding of the file is right for sg 1)
                if sg < 0: o = (0, 2, 1)
            elif x @ (Nn[0] + Nn[1] + Nn[2]) < 0: o = (0, 2, 1)
            if k: y = np.cross(P[o[1]] - P[o[0]], P[o[2]] - P[o[0]]); y /= np.linalg.norm(y) + 1e-9; Nn = [y] * 3
            mesh.tri(*[tuple(map(float, P[i])) for i in o], *[tuple(map(float, uv[i])) for i in o], (255, 255, 255), [tuple(map(float, Nn[i])) for i in o])


if __name__ == "__main__":
    if sys.argv[1] == "shape": shape()
    else:
        import holy_lion30_paint as q; q.paint(sys.argv[2], LOOKS[sys.argv[3] if len(sys.argv) > 3 else "shwedagon"])
