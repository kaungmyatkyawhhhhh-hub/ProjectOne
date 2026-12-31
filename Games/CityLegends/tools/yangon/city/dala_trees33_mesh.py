"""dala_trees33_mesh.py: the light and far trees of Dala (studs, foot at 0,0,0, y up). Leaf cards from the pictures the game already has:
clump_atlas.png (Trees31) and palm_atlas.png (Palms). meshes() -> {name: dict(P=(n,3,3), N=(n,3,3), U=(n,3,2), mat)}; pack() writes the .glb
  dl_rain, dl_broad, dl_palm   near, ~100 triangles, kit templates OKA_dl1..3      df_rain, df_broad, df_palm   far, 16 to 30 triangles"""
import math, random, json, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
from PIL import Image
CELLS = json.load(open(os.path.join(ROOT, 'imports/trees/clump_atlas.json'))); PX = np.array(Image.open(os.path.join(ROOT, 'imports/trees/clump_atlas.png')).convert('RGBA'))[..., 3] > 127
PA = json.load(open(os.path.join(ROOT, 'imports/trees/palm_atlas.json'))); BOX = {}
for k, (x, y, w, h) in CELLS.items():
    a = PX[y:y + h, x:x + w]; c, r = np.where(a.any(0))[0], np.where(a.any(1))[0]; BOX[k] = tuple(v / 1024 for v in (x + c[0], y + r[0], x + c[-1] + 1, y + r[-1] + 1))
BARK = (.02, .87, .98, .98); UP = np.array([0, 1., 0])
nz = lambda v: np.asarray(v, float) / max(1e-9, np.linalg.norm(v))
class G:
    def __init__(s, mat): s.mat = mat; s.P = []; s.N = []; s.U = []
    def tri(s, p, n, u):
        p, n = np.array(p, float), np.array(n, float)
        if np.cross(p[1] - p[0], p[2] - p[0]) @ n.sum(0) < 0: p, n, u = p[[0, 2, 1]], n[[0, 2, 1]], [u[0], u[2], u[1]]
        s.P.append(p); s.N.append(n); s.U.append(np.array(u, float))
    def quad(s, p, n, u):
        for i in ((0, 1, 2), (0, 2, 3)): s.tri([p[k] for k in i], [n[k] for k in i], [u[k] for k in i])
    def tube(s, pts, rad, k, bark, along=.12):
        pts = [np.array(p, float) for p in pts]; R = []
        for i, p in enumerate(pts):
            d = nz(pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]); a = nz(np.cross(d, [0, 0, 1.] if abs(d[2]) < .9 else [1., 0, 0])); b = np.cross(d, a); R.append([(a * math.cos(6.2832 * j / k + .4) + b * math.sin(6.2832 * j / k + .4)) for j in range(k)])
        x0, y0, x1, y1 = bark
        for i in range(len(pts) - 1):
            for j in range(k):
                q = (j + 1) % k; u0, u1 = (x0 + (i * .31) % .6 * (x1 - x0),) * 1 + (0,), 0
                ua = x0 + (x1 - x0) * i / (len(pts) - 1) * .8; ub = x0 + (x1 - x0) * (i + 1) / (len(pts) - 1) * .8; va, vb = y0 + (y1 - y0) * j / k, y0 + (y1 - y0) * (j + 1) / k
                s.quad([pts[i] + R[i][j] * rad[i], pts[i] + R[i][q] * rad[i], pts[i + 1] + R[i + 1][q] * rad[i + 1], pts[i + 1] + R[i + 1][j] * rad[i + 1]], [R[i][j], R[i][q], R[i + 1][q], R[i + 1][j]], [(ua, va), (ua, vb), (ub, vb), (ub, va)])
    def card(s, name, c, face, w, h, roll=0., out=None, flip=False, bend=.8):
        """one-sided leaf picture looking along face; light bends towards out"""
        face = nz(face); side = np.cross(UP, face); side = nz(side) if np.linalg.norm(side) > .05 else np.array([1., 0, 0]); up = np.cross(face, side)
        side, up = side * math.cos(roll) + up * math.sin(roll), up * math.cos(roll) - side * math.sin(roll); c = np.asarray(c, float); x0, y0, x1, y1 = BOX[name]
        if flip: x0, x1 = x1, x0
        q = [c + side * a * w / 2 + up * b * h / 2 for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; o = nz(out if out is not None else face)
        s.quad(q, [nz(face + bend * nz(o + (p - c) * .06)) for p in q], [(x0, y1), (x1, y1), (x1, y0), (x0, y0)])
def light(kind, seed):
    q = random.Random(seed); g = G('clump'); rain = kind == 'rain'
    H, R, fork = (31., 15., 8.) if rain else (29., 11., 7.)
    tip = (q.uniform(-1, 1), fork, q.uniform(-1, 1)); g.tube([(0, -.4, 0), (.2, fork * .45, 0), tip], [1.5, 1.0, .85], 5, BARK)
    n = 5 if rain else 4; L = []
    for i in range(n):
        a = 6.2832 * i / n + q.uniform(-.3, .3); rr = R * q.uniform(.52, .64); y = H * (q.uniform(.58, .74) if rain else q.uniform(.46, .64)); L.append((np.array([math.cos(a) * rr, y, math.sin(a) * rr]), R * q.uniform(.46, .58)))
    L.append((np.array([q.uniform(-1.5, 1.5), H * .80, q.uniform(-1.5, 1.5)]), R * .56))
    if not rain: L.append((np.array([q.uniform(-2, 2), H * .56, q.uniform(-2, 2)]), R * .5))
    for c, r in L[:n]: g.tube([np.array(tip) - [0, .8, 0], c * [1, 1, 1] + [0, -r * .25, 0]], [.62, .22], 3, BARK)
    pics = ('rain', 'rain2', 'rain', 'loose') if rain else ('broad',); mid = np.array([0, H * .6, 0])
    for li, (c, r) in enumerate(L):
        m = 6; a0 = q.uniform(0, 6.28); away = c - mid; away[1] = 0; away = away / R
        for i in range(m):
            a = a0 + 6.2832 * i / m + q.gauss(0, .12); u = np.array([math.cos(a), 0, math.sin(a)]); p = c + u * r * .62 + [0, q.uniform(-.28, .30) * r, 0]
            if li < n and u @ away < -.42: continue             # looks into the crown: never seen
            el = q.uniform(-.38, .10); w = r * q.uniform(1.55, 1.9)
            g.card(q.choice(pics), p, u * math.cos(el) + UP * math.sin(el), w, w * .82, q.gauss(0, .3), u + away * .5 + UP * .55, q.random() < .5)
        w = r * 2.1; b = q.uniform(0, 6.28); g.card(pics[0], c + [0, r * .42, 0], UP + np.array([math.cos(b) * .35, 0, math.sin(b) * .35]), w, w * .85, q.uniform(0, 6.28), UP)
    return g
def far(kind, seed):
    """4 cards look out, one lies on top, a trunk: sky shows between crown and ground"""
    q = random.Random(seed); g = G('clump'); rain = kind == 'rain'; H, R = (31., 15.) if rain else (29., 11.)
    g.tube([(0, -.4, 0), (.4, H * .55, .2)], [1.25, .7], 3, BARK)
    for i in range(4):
        a = 6.2832 * i / 4 + .5 + q.uniform(-.2, .2); u = np.array([math.cos(a), 0, math.sin(a)]); y = H * ((.66, .58, .70, .60)[i] if rain else (.60, .54, .64, .56)[i])
        g.card(('rain', 'loose', 'rain2', 'rain')[i] if rain else 'broad', u * R * .42 + [0, y, 0], u - UP * .12, R * 1.75, H * (.62 if rain else .78), q.gauss(0, .12), u + UP * .7, i % 2 > 0)
    g.card('rain' if rain else 'broad', (0, H * .80, 0), UP + np.array([.25, 0, .1]), R * 1.8, R * 1.6, q.uniform(0, 6), UP); return g
def palm(kind, seed):
    q = random.Random(seed); lt = kind == 'light'; g = G('palm'); H = 36.; hd = np.array([2.6, H, .8]); bk = PA['bark_coco']; bk = (bk[0], 1 - bk[3], bk[2], 1 - bk[1])
    g.tube([(0, -.4, 0), (.5, H * .33, .1), (1.4, H * .7, .4), hd] if lt else [(0, -.4, 0), hd], [1.0, .7, .55, .45] if lt else [.8, .5], 4 if lt else 3, bk)
    n = 10 if lt else 7
    for i in range(n):
        a = 6.2832 * i * (.382 if lt else 1 / n) + q.uniform(-.2, .2); u = np.array([math.cos(a), 0, math.sin(a)]); sd = np.array([-u[2], 0, u[0]]); t = i / n
        L = q.uniform(12, 14) * (1 + .28 * u[0]);   # (the wind leans it: the tool also reads the turn of the upload from this)
        rise = (1.05 - 1.25 * t) if lt else q.uniform(.1, .75); w = 3.7 if lt else 3.3; k = 3 if lt else 2; x0, y0, x1, y1 = PA['frond'][1 if q.random() < .5 else 0]; v0, v1 = 1 - y0 - .02, 1 - y1 + .002
        pt = []; p = hd.copy(); an = math.atan(rise)
        for j in range(k + 1): pt.append((p.copy(), an)); p = p + (u * math.cos(an) + UP * math.sin(an)) * L / k; an -= (.5 if lt else .95)
        for j in range(k):                             # the rib is higher than both edges of the leaf (a shallow roof), so it never shows as a thin ribbon
            (p0, a0_), (p1, a1_) = pt[j], pt[j + 1]; f0, f1 = v0 + (v1 - v0) * j / k, v0 + (v1 - v0) * (j + 1) / k; um = (x0 + x1) / 2; n0, n1 = nz(UP * math.cos(a0_) - u * math.sin(a0_)), nz(UP * math.cos(a1_) - u * math.sin(a1_)); dr = .55 * w
            if not lt:                                 # far: one leaf strip a frond
                a, b = sd * w * .8, UP * .3; g.quad([p0 - a, p0 + a, p1 + a, p1 - a], [nz(m + b) for m in (n0, n0, n1, n1)], [(x0, f0), (x1, f0), (x1, f1), (x0, f1)]); continue
            for sg, ue in ((-1, x0), (1, x1)):
                e0, e1 = p0 + sd * sg * w * .85 - n0 * dr * .45, p1 + sd * sg * w * .85 - n1 * dr * .45
                nn = [nz(m + sd * sg * .4 + UP * .3) for m in (n0, n0, n1, n1)]; g.quad([p0, e0, e1, p1], nn, [(um, f0), (ue, f0), (ue, f1), (um, f1)])
    return g
def meshes():
    g = dict(dl_rain=light('rain', 4), dl_broad=light('broad', 7), dl_palm=palm('light', 3), df_rain=far('rain', 2), df_broad=far('broad', 5), df_palm=palm('far', 3))
    return {n: dict(P=np.array(m.P), N=np.array([[nz(v) for v in t] for t in m.N]), U=np.array(m.U), mat=m.mat) for n, m in g.items()}
def pack(path, MM):
    import struct
    B = b''; V = []; A = []; MS = []; ND = []; T = np.array([-1., 1, -1]); J = {}
    def put(x, ct, ty, mm=False, tg=34962):
        nonlocal B
        B += b'\0' * (-len(B) % 4); V.append(dict(buffer=0, byteOffset=len(B), byteLength=x.nbytes, target=tg)); B += x.tobytes(); A.append(dict(bufferView=len(V) - 1, componentType=ct, count=len(x), type=ty, **(dict(min=x.min(0).tolist(), max=x.max(0).tolist()) if mm else {}))); return len(A) - 1
    for n, m in MM.items():
        v = m['P'].reshape(-1, 3); lo, hi = v.min(0), v.max(0); mid = (lo + hi) / 2; w = np.c_[((v - mid) * T).round(3), (m['N'].reshape(-1, 3) * T).round(3), m['U'].reshape(-1, 2).round(4)]; q, inv = np.unique(w, axis=0, return_inverse=True)
        at = dict(POSITION=put(q[:, :3].astype('<f4'), 5126, 'VEC3', True), NORMAL=put(q[:, 3:6].astype('<f4'), 5126, 'VEC3'), TEXCOORD_0=put(q[:, 6:8].astype('<f4'), 5126, 'VEC2')); i = put(inv.astype('<u4').reshape(-1, 1), 5125, 'SCALAR', tg=34963)
        MS.append(dict(name=n, primitives=[dict(attributes=at, indices=i)])); ND.append(dict(name=n, mesh=len(MS) - 1)); J[n] = dict(mat=m['mat'], tris=len(m['P']), mid=mid.tolist(), size=(hi - lo).tolist())
    B += b'\0' * (-len(B) % 4); j = json.dumps(dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(len(ND))))], nodes=ND, meshes=MS, accessors=A, bufferViews=V, buffers=[dict(byteLength=len(B))])).encode(); j += b' ' * (-len(j) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(B)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(B), 0x4E4942) + B); return J
if __name__ == '__main__':
    M = meshes(); np.savez(os.path.join(ROOT, 'build/swarm31/dalatown/work/trees33.npz'), **{f'{n}|{k}': v for n, m in M.items() for k, v in m.items() if k != 'mat'})
    print(json.dumps({k: (v['tris'], [round(q, 1) for q in v['size']], [round(q, 1) for q in v['mid']]) for k, v in pack(os.path.join(ROOT, 'build/swarm31/dalatown/out/dala_trees33.glb'), M).items()}))
