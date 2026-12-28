"""hang_mesh.py (28 Dec 2026): the hung things of Yangon's house fronts as meshes -> imports/sync/dress28/fronts.glb.
Metres here: x along the wall from the LEFT edge seen from the street, y up from the bottom of the zone, z out of the wall. The file: studs, front to -Z (x and z turned round, as shop_quads.py)."""
import json, struct, numpy as np
REG = json.load(open('build/dress28/fronts/fronts_uv.json')); N = 2048.; S = 3.; GAP = .02
class M:
    def __init__(s): s.p, s.n, s.t, s.i = [], [], [], []
    def add(s, P, NN, T, I):
        b = len(s.p); s.p += [tuple(map(float, q)) for q in P]; s.n += [tuple(map(float, q)) for q in NN]; s.t += [tuple(map(float, q)) for q in T]; s.i += [b + k for k in I]
    def grid(s, rows, nrm, uv, back=False, bname=None):
        """rows of points from bottom to top, each left to right seen from the front; uv the same shape; nrm per point"""
        R, C = len(rows), len(rows[0]); P = np.array(rows, float).reshape(-1, 3); Q = np.array(nrm, float).reshape(-1, 3); Q /= np.linalg.norm(Q, axis=1)[:, None]; T = np.array(uv, float).reshape(-1, 2)
        f = [k for r in range(R - 1) for c in range(C - 1) for a in [r * C + c] for k in (a, a + 1, a + C + 1, a, a + C + 1, a + C)]; s.add(P, Q, T, f)
        if back is not False: s.add(P - Q * GAP, -Q, T if back is True else np.array(back, float).reshape(-1, 2), [f[k + j] for k in range(0, len(f), 3) for j in (0, 2, 1)])
    def quad(s, a, b, c, d, uv, back=False):
        """a b c d = bottom left, bottom right, top right, top left; uv = u0 v0 u1 v1, v0 is the top"""
        a, b, c, d = (np.array(q, float) for q in (a, b, c, d)); n = np.cross(b - a, d - a); u0, v0, u1, v1 = uv; s.grid([[a, b], [d, c]], [[n, n], [n, n]], [[(u0, v1), (u1, v1)], [(u0, v0), (u1, v0)]], back)
    def tube(s, pts, r, name='s_black', k=3):
        pts = np.array(pts, float); d = np.gradient(pts, axis=0) if len(pts) > 2 else np.repeat((pts[1] - pts[0])[None], 2, 0); d /= np.linalg.norm(d, axis=1)[:, None]; u0, v0, u1, v1 = uv(name); P, Q, T = [], [], []
        for j, (p, e) in enumerate(zip(pts, d)):
            h = np.array([0, 1., 0]) if abs(e[1]) < .9 else np.array([1., 0, 0]); a = np.cross(e, h); a /= np.linalg.norm(a); b = np.cross(a, e)
            for q in range(k + 1): w = 2 * np.pi * q / k + .5; m = a * np.cos(w) + b * np.sin(w); P.append(p + m * r); Q.append(m); T.append((u0 + (u1 - u0) * q / k, v0 + (v1 - v0) * (j % 2)))
        f = []
        for j in range(len(pts) - 1):
            for q in range(k): a = j * (k + 1) + q; f += [a, a + k + 1, a + 1, a + 1, a + k + 1, a + k + 2]
        g = []
        for q in range(0, len(f), 3): a, b, c = f[q:q + 3]; g += [a, b, c] if np.cross(P[b] - P[a], P[c] - P[a]) @ (Q[a] + Q[b] + Q[c]) > 0 else [a, c, b]      # every face looks out, at sharp bends too
        s.add(P, Q, T, g)
    def box(s, x0, y0, z0, x1, y1, z1, side='s_steel', front=None, faces='flrtb', tb=None):
        c = lambda x, y, z: (x, y, z); f = uv(front or side); e = uv(side); g = uv(tb or side)
        if 'f' in faces: s.quad(c(x0, y0, z1), c(x1, y0, z1), c(x1, y1, z1), c(x0, y1, z1), f)
        if 'l' in faces: s.quad(c(x0, y0, z0), c(x0, y0, z1), c(x0, y1, z1), c(x0, y1, z0), e)
        if 'r' in faces: s.quad(c(x1, y0, z1), c(x1, y0, z0), c(x1, y1, z0), c(x1, y1, z1), e)
        if 't' in faces: s.quad(c(x0, y1, z1), c(x1, y1, z1), c(x1, y1, z0), c(x0, y1, z0), g)
        if 'b' in faces: s.quad(c(x0, y0, z0), c(x1, y0, z0), c(x1, y0, z1), c(x0, y0, z1), g)
def uv(name, a=0., b=1., t=0., d=1., pad=3):
    """a piece of a picture: a-b of its width, t-d of its height from the top"""
    x, y, w, h = REG[name]; x += pad; y += pad; w -= 2 * pad; h -= 2 * pad; return ((x + w * a) / N, (y + h * t) / N, (x + w * b) / N, (y + h * d) / N)
def sheet(m, x0, x1, prof, name, a, b, seg=1):
    """a curved tin sheet: prof = (z, y) from the wall to the open edge; dark underside"""
    pr = np.array(prof, float); d = np.gradient(pr, axis=0); L = np.r_[0, np.cumsum(np.hypot(*np.diff(pr, axis=0).T))]; L /= L[-1]; u0, v0, u1, v1 = uv(name, a, b, 0, 1, 1 if b - a < 1 else 0); w0, q0, w1, q1 = uv('under', a, b, 0, 1, 1)
    rows, nn, T, B = [], [], [], []
    for (z, y), (dz, dy), l in list(zip(pr, d, L))[::-1]:
        xs = np.linspace(x0, x1, seg + 1); f = np.linspace(0, 1, seg + 1); rows.append([(x, y, z) for x in xs]); nn.append([(0, dz, -dy)] * (seg + 1)); T.append([(u0 + (u1 - u0) * k, v0 + (v1 - v0) * l) for k in f]); B.append([(w0 + (w1 - w0) * k, q0 + (q1 - q0) * l * .97) for k in f])
    m.grid(rows, nn, T, B)
def save(meshes, path):
    buf = b''; views, acc, ms, nodes, info = [], [], [], [], {}
    def add(a, ct, ty, tg):
        nonlocal buf
        buf += b'\0' * (-len(buf) % 4); views.append(dict(buffer=0, byteOffset=len(buf), byteLength=a.nbytes, target=tg)); buf += a.tobytes(); d = dict(bufferView=len(views) - 1, componentType=ct, count=len(a), type=ty)
        if ty == 'VEC3': d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
        acc.append(d); return len(acc) - 1
    at = 0.
    for k, (name, m) in enumerate(meshes.items()):
        turn = np.array([-1, 1, -1]); P = np.array(m.p) * S * turn; Q = np.array(m.n) * turn; lo, hi = np.array(m.p).min(0), np.array(m.p).max(0)
        ms.append(dict(name=name, primitives=[dict(attributes=dict(POSITION=add(P.astype('f4'), 5126, 'VEC3', 34962), NORMAL=add(Q.astype('f4'), 5126, 'VEC3', 34962), TEXCOORD_0=add(np.array(m.t, 'f4'), 5126, 'VEC2', 34962)), indices=add(np.array(m.i, 'u2'), 5123, 'SCALAR', 34963), material=0)]))
        nodes.append(dict(mesh=k, name=name, translation=[float(-at * S), 0, 0])); at += float(hi[0]) + 1.5
        info[name] = dict(tris=len(m.i) // 3, size_studs=((hi - lo) * S).round(3).tolist(), centre_from_pivot_studs=((hi + lo) / 2 * S).round(3).tolist(), depth_m=float(round(hi[2], 2)))
    imgs = []
    for f in 'cnr': b = open('imports/sync/dress28/fronts_%s.png' % f, 'rb').read(); buf += b'\0' * (-len(buf) % 4); views.append(dict(buffer=0, byteOffset=len(buf), byteLength=len(b))); buf += b; imgs.append(dict(name='fronts_' + f, mimeType='image/png', bufferView=len(views) - 1))
    buf += b'\0' * (-len(buf) % 4)
    mat = dict(name='fronts', alphaMode='BLEND', normalTexture=dict(index=1), pbrMetallicRoughness=dict(baseColorTexture=dict(index=0), metallicFactor=0, roughnessFactor=.85))
    j = json.dumps(dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=ms, materials=[mat], textures=[dict(source=i) for i in range(3)], images=imgs, accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))])).encode(); j += b' ' * (-len(j) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(buf)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(buf), b'BIN\0') + buf); return info
