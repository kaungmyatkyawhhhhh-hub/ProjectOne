"""A picture of the road meshes without Studio (29 Dec 2026): real z-buffer, sun, fine grain, any camera.
    from meshlook import scene, top, eye
scene(box, npz=, kp=, mg=, paint=, bridge=)  -> list of (triangles, kind, vertex colours or None) near a box (x0, z0, x1, z1)
top(S, box, px)      straight from above;   eye(S, pos, target, w, h, fov)   from a camera (studs)"""
import math, os, sys
import numpy as np
from numba import njit
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
OLD = os.path.join(ROOT, 'build', 'road26')
COL = dict(R=(92, 92, 94), RA=(108, 107, 104), RC=(150, 147, 141), RU=(140, 126, 106), P=(150, 146, 138), K=(178, 175, 168), L=(218, 218, 212), LY=(212, 164, 48),
           LZ=(230, 190, 110), MG=(84, 104, 58), MC=(182, 179, 171), B=(160, 157, 149), BR=(140, 143, 146), BG=(255, 255, 255), GROUND=(112, 116, 82), W=(40, 40, 42))
SUN = np.array([-0.45, 0.78, 0.43])


def cut(T, b, C=None):
    lo, hi = T[:, :, [0, 2]].min(1), T[:, :, [0, 2]].max(1)
    m = (hi[:, 0] > b[0]) & (lo[:, 0] < b[2]) & (hi[:, 1] > b[1]) & (lo[:, 1] < b[3])
    return T[m] if C is None else (T[m], C[m])


def cells(b):
    return ['%dx%d' % (i, k) for i in range(int(b[0] // 1536), int(b[2] // 1536) + 1) for k in range(int(b[1] // 1536), int(b[3] // 1536) + 1)]


def scene(b, work=OLD, paint=None, bridge=None, ground=True):
    S = []
    br = np.load(bridge or os.path.join(OLD, 'bridge.npz'))
    for c in cells(b):
        for d in ('npz', 'kp', 'mg', paint or 'paint29'):
            f = os.path.join(work, d, c + '.npz')
            if os.path.exists(f):
                z = np.load(f)
                S += [(cut(z[k], b), k, None) for k in z.files]
        for k in ('B', 'BR', 'BG'):
            if k + '_' + c in br.files:
                if k == 'BG':
                    S += [(t, k, q) for t, q in [cut(br[k + '_' + c], b, br[k + '_' + c + '_c'])]]
                else:
                    S.append((cut(br[k + '_' + c], b), k, None))
    S = [s for s in S if len(s[0])]
    if ground:
        S.append((floor(S, b), 'GROUND', None))
    return S


def floor(S, b, step=12.0):
    from scipy.spatial import cKDTree
    P = np.concatenate([s[0].reshape(-1, 3) for s in S if s[1] in ('K', 'P', 'R', 'RC', 'RA')])
    # lowest surface near = the ground
    x, z = np.meshgrid(np.arange(b[0], b[2] + step, step), np.arange(b[1], b[3] + step, step), indexing='ij')
    q = np.column_stack([x.ravel(), z.ravel()])
    d, i = cKDTree(P[:, [0, 2]]).query(q, k=12)
    y = np.percentile(P[i, 1], 10, axis=1).reshape(x.shape) - 0.9
    from scipy.ndimage import minimum_filter, gaussian_filter
    y = gaussian_filter(minimum_filter(y, 5), 1.0)
    g = np.stack([x, y, z], 2)
    a, c, e, f = g[:-1, :-1], g[1:, :-1], g[1:, 1:], g[:-1, 1:]
    return np.concatenate([np.stack([a, f, e], 2).reshape(-1, 3, 3), np.stack([a, e, c], 2).reshape(-1, 3, 3)])


@njit(cache=True)
def _raster(V, W, C, T, H, WW, Z, OUT, grain, Q):
    for t in range(len(V)):
        x0, y0, x1, y1, x2, y2 = V[t, 0, 0], V[t, 0, 1], V[t, 1, 0], V[t, 1, 1], V[t, 2, 0], V[t, 2, 1]
        A = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
        if abs(A) < 1e-9:
            continue
        xa, xb = max(0, int(math.floor(min(x0, x1, x2)))), min(WW - 1, int(math.ceil(max(x0, x1, x2))))
        ya, yb = max(0, int(math.floor(min(y0, y1, y2)))), min(H - 1, int(math.ceil(max(y0, y1, y2))))
        for y in range(ya, yb + 1):
            for x in range(xa, xb + 1):
                px, py = x + .5, y + .5
                b = ((px - x0) * (y2 - y0) - (x2 - x0) * (py - y0)) / A
                c = ((x1 - x0) * (py - y0) - (px - x0) * (y1 - y0)) / A
                a = 1 - b - c
                if a < 0 or b < 0 or c < 0:
                    continue
                w = a * V[t, 0, 2] + b * V[t, 1, 2] + c * V[t, 2, 2]      # 1/depth (persp) or height (top)
                if w <= Z[y, x]:
                    continue
                Z[y, x] = w
                if Q:
                    a, b, c = a * V[t, 0, 2] / w, b * V[t, 1, 2] / w, c * V[t, 2, 2] / w
                wx = a * W[t, 0, 0] + b * W[t, 1, 0] + c * W[t, 2, 0]
                wz = a * W[t, 0, 2] + b * W[t, 1, 2] + c * W[t, 2, 2]
                g = 1.0
                if T[t]:
                    n = grain.shape[0]
                    g = grain[int(wx * 24) % n, int(wz * 24) % n] * grain[int(wx * 2.1) % n, int(wz * 2.1) % n]
                for k in range(3):
                    OUT[y, x, k] = C[t, k] * g


def _shade(S):
    V, C, G = [], [], []
    for t, k, c in S:
        n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
        L = np.maximum(np.linalg.norm(n, axis=1), 1e-9)
        n /= L[:, None]
        s = 0.52 + 0.62 * np.clip(n @ SUN, 0, 1)
        col = np.repeat(np.array(COL[k], float)[None], len(t), 0) if c is None else np.asarray(c, float).reshape(len(t), -1, 3).mean(1)
        V.append(t)
        C.append(col * s[:, None])
        G.append(np.full(len(t), k not in ('L', 'LY', 'LZ', 'BG', 'BR')))
    return np.concatenate(V), np.concatenate(C), np.concatenate(G)


def _grain():
    from scipy.ndimage import gaussian_filter
    r = np.random.default_rng(1)
    a = sum(w * (lambda q: q / q.std())(gaussian_filter(r.standard_normal((512, 512)), s, mode='wrap')) for s, w in ((0.7, .03), (6, .02), (30, .025)))
    return 1 + a


def _finish(OUT, ss):
    h, w = OUT.shape[0] // ss, OUT.shape[1] // ss
    a = OUT.reshape(h, ss, w, ss, 3).mean((1, 3))
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def top(S, b, px=1400, ss=2):
    V, C, G = _shade(S)
    s = px * ss / (b[2] - b[0])
    H = int(round(px * (b[3] - b[1]) / (b[2] - b[0]))) * ss
    P = np.stack([(V[:, :, 0] - b[0]) * s, (V[:, :, 2] - b[1]) * s, V[:, :, 1]], 2)
    OUT = np.zeros((H, px * ss, 3)) + [150, 90, 160]
    _raster(P, V, C, G, H, px * ss, np.full((H, px * ss), -1e9), OUT, _grain(), False)
    return _finish(OUT, ss)


def eye(S, pos, tgt, w=1400, h=790, fov=62, ss=2):
    V, C, G = _shade(S)
    pos, tgt = np.array(pos, float), np.array(tgt, float)
    f = tgt - pos
    f /= np.linalg.norm(f)
    r = np.cross(f, [0, 1, 0])
    r /= np.linalg.norm(r)
    u = np.cross(r, f)
    q = (V - pos) @ np.stack([r, u, f], 1)
    near = 0.6
    # clip at the near plane
    ins = q[:, :, 2] > near
    k = ins.sum(1)
    A = [(q[k == 3], V[k == 3], C[k == 3], G[k == 3])]
    for i in np.flatnonzero((k > 0) & (k < 3)):
        pq, pv = [], []
        for a in range(3):
            c = (a + 1) % 3
            if ins[i, a]:
                pq.append(q[i, a]); pv.append(V[i, a])
            if ins[i, a] != ins[i, c]:
                m = (near - q[i, a, 2]) / (q[i, c, 2] - q[i, a, 2])
                pq.append(q[i, a] + m * (q[i, c] - q[i, a])); pv.append(V[i, a] + m * (V[i, c] - V[i, a]))
        for j in range(1, len(pq) - 1):
            A.append((np.array([[pq[0], pq[j], pq[j + 1]]]), np.array([[pv[0], pv[j], pv[j + 1]]]), C[i:i + 1], G[i:i + 1]))
    q, V, C, G = (np.concatenate([a[j] for a in A]) for j in range(4))
    F = w * ss / 2 / math.tan(math.radians(fov / 2))
    iz = 1 / q[:, :, 2]
    P = np.stack([w * ss / 2 + q[:, :, 0] * iz * F, h * ss / 2 - q[:, :, 1] * iz * F, iz], 2)
    d = 1 / iz.mean(1)
    haze = np.clip(d / 2600, 0, .6)[:, None]
    C = C * (1 - haze) + np.array([200, 208, 216]) * haze
    sky = np.linspace(0, 1, h * ss)[:, None]
    OUT = np.repeat(((1 - sky) * [150, 178, 208] + sky * [222, 224, 222])[:, None], w * ss, 1)
    _raster(P, V, C, G, h * ss, w * ss, np.zeros((h * ss, w * ss)), OUT, _grain(), True)
    return _finish(OUT, ss)
