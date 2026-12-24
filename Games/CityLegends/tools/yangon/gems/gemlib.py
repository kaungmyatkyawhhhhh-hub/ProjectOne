"""gemlib.py: crime_kit/kitlib.py (mesh tools, baked corner shadows, checks) plus places in the picture atlas for each face.
Roblox space in studs: X right, Y up, front = -Z. Faces are counter-clockwise seen from outside."""
import json, math, os, random, struct, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.normpath(os.path.join(HERE, '..', '..', 'crime_kit')))
from kitlib import *
import kitlib
REG = json.load(open(os.path.join(HERE, 'atlas.json'))); WHITE = (255, 255, 255); G = lambda v: (v, v, v); rnd = random.Random(11)


def reg(n, i=1.0):
    x0, y0, x1, y1 = REG[n]; return (x0 + i) / 1024, (y0 + i) / 1024, (x1 - i) / 1024, (y1 - i) / 1024


class M(Mesh):
    def __init__(s, name, tex='atlas'):
        super().__init__(name); s.reg = None; s.px = 48; s.tex = tex

    def face(s, pts, col, nrm=None, cols=None, uv=None):
        P = [s.M @ V(p) for p in pts]; n = None
        for i in range(1, len(P) - 1):
            c = (P[i] - P[0]).cross(P[i + 1] - P[0])
            if c.length > 1e-9 and (n is None or c.length > n.length): n = c
        if n is None: return
        n = n.normalized(); R3 = s.M.to_3x3(); N = [(R3 @ V(q)).normalized() for q in nrm] if nrm else [n] * len(P); C = cols or [col] * len(P)
        U = uv or (s.grain(P, n) if s.reg else None)
        for i in range(1, len(P) - 1):
            if (P[i] - P[0]).cross(P[i + 1] - P[0]).length > 1e-9:
                s.T.append(([P[0], P[i], P[i + 1]], [N[0], N[i], N[i + 1]], [C[0], C[i], C[i + 1]], ('uv', s.tag, (U[0], U[i], U[i + 1])) if U else s.tag))

    def grain(s, P, n):
        """a random cut of the region, its grain (upright in the picture) along the face's longest edge"""
        E = [P[(i + 1) % len(P)] - P[i] for i in range(len(P))]; a = max(E, key=lambda e: e.length).normalized(); b = n.cross(a)
        A, B = [p.dot(a) for p in P], [p.dot(b) for p in P]; x0, y0, x1, y1 = reg(s.reg); w, h = (x1 - x0) * 1024 / s.px, (y1 - y0) * 1024 / s.px
        la, lb = max(max(A) - min(A), 1e-4), max(max(B) - min(B), 1e-4); sa, sb = min(1, la / h), min(1, lb / w); oa, ob = rnd.random() * (1 - sa), rnd.random() * (1 - sb)
        return [(x0 + (x1 - x0) * (ob + (q - min(B)) / lb * sb), y0 + (y1 - y0) * (oa + (p - min(A)) / la * sa)) for p, q in zip(A, B)]

    def pic(s, pts, name, col=WHITE, inset=1.0, part=(0, 0, 1, 1)):
        """one picture on four corners: bottom left, bottom right, top right, top left (seen from outside)"""
        x0, y0, x1, y1 = reg(name, inset); a, b, c, d = part; w, h = x1 - x0, y1 - y0; x0, x1, y0, y1 = x0 + w * a, x0 + w * c, y0 + h * b, y0 + h * d
        s.face(pts, col, uv=[(x0, y1), (x1, y1), (x1, y0), (x0, y0)])

    def tiled(s, o, u, v, w, h, name, tw, th, col=WHITE, x_from=0.0):
        """a flat sheet covered with a repeating picture; looks towards u x v"""
        o, u, v = V(o), V(u), V(v); x0, y0, x1, y1 = reg(name); x = 0.
        while x < w - 1e-6:
            fx = ((x + x_from) / tw) % 1; fx = 0 if fx > 1 - 1e-6 else fx; dx = min(w - x, (1 - fx) * tw); y = 0.
            while y < h - 1e-6:
                fy = (y / th) % 1; fy = 0 if fy > 1 - 1e-6 else fy; dy = min(h - y, (1 - fy) * th); a, b = x0 + (x1 - x0) * fx, x0 + (x1 - x0) * (fx + dx / tw); c, d = y1 - (y1 - y0) * fy, y1 - (y1 - y0) * (fy + dy / th)
                s.face([o + u * x + v * y, o + u * (x + dx) + v * y, o + u * (x + dx) + v * (y + dy), o + u * x + v * (y + dy)], col, uv=[(a, c), (b, c), (b, d), (a, d)]); y += dy
            x += dx

    def sheet(s, o, u, v, xs, ys, col=WHITE, uvs=None):
        """a flat sheet cut at xs and ys (places for soft shadows). col may be a function of the middle. uvs: studs per picture"""
        o, u, v = V(o), V(u), V(v)
        for a, b in zip(xs, xs[1:]):
            for c, d in zip(ys, ys[1:]):
                k = col((a + b) / 2, (c + d) / 2) if callable(col) else col
                if k is None: continue
                s.face([o + u * a + v * c, o + u * b + v * c, o + u * b + v * d, o + u * a + v * d], k, uv=[(x / uvs[0], -y / uvs[1]) for x, y in ((a, c), (b, c), (b, d), (a, d))] if uvs else None)

    def drum(s, c, r0, r1, y0, y1, n, name, around, col=WHITE, part=(0, 0, 1, 1), rows=1):
        """round wall with a picture repeated `around` times (n is a multiple of around)"""
        x0, Y0, x1, Y1 = reg(name); c = V(c); m = n // around; w, h = x1 - x0, Y1 - Y0; Y1 = Y0 + h * part[3]; Y0 = Y0 + h * part[1]
        P = lambda i, t: (V((math.cos(2 * math.pi * i / n), 0, math.sin(2 * math.pi * i / n))), r0 + (r1 - r0) * t, y0 + (y1 - y0) * t)
        for k in range(rows):
            for i in range(n):
                f, N = [], []
                for a, t in ((i + 1, k / rows), (i, k / rows), (i, (k + 1) / rows), (i + 1, (k + 1) / rows)):
                    d, r, y = P(a, t); f.append(c + d * r + V((0, y, 0))); N.append(d)
                j = m - 1 - i % m; s.face(f, col, N, uv=[(x0 + w * j / m, Y1), (x0 + w * (j + 1) / m, Y1), (x0 + w * (j + 1) / m, Y0), (x0 + w * j / m, Y0)])

    def bar(s, a, b, w, h, col):
        """straight bar from a to b: w across (level), h up; no end faces needed inside joints but they are closed"""
        a, b = V(a), V(b); d = (b - a); L = d.length; d.normalize(); up = V((0, 1, 0)) if abs(d.y) < .9 else V((0, 0, 1)); r = d.cross(up).normalized(); up = r.cross(d); F = []
        q = [r * x * w / 2 + up * y * h / 2 for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for i in range(4): F.append([a + q[i], a + q[(i + 1) % 4], b + q[(i + 1) % 4], b + q[i]])
        F += [[a + k for k in q], [b + k for k in q]]; s.solid(F, (a + b) / 2, col)

    def add(s, o, mat=None):
        """another mesh joined in, moved by mat"""
        mat = mat or Matrix.Identity(4); r = mat.to_3x3()
        for p, n, c, t in o.T: s.T.append(([mat @ q for q in p], [(r @ q).normalized() for q in n], c, t))
        return s


def at(x, z, yaw=0, y=0): return Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, 'Y')
def moved(m, mat):
    o = M(m.name, getattr(m, 'tex', 'atlas')); return o.add(m, mat)
def cuts(a, b, step, more=()):
    n = max(1, round((b - a) / step)); L = sorted(set([round(a + (b - a) * i / n, 4) for i in range(n + 1)] + [round(x, 4) for x in more if a < x < b])); out = [L[0]]
    keep = {round(x, 4) for x in more} | {round(a, 4), round(b, 4)}
    for x in L[1:]:
        if x - out[-1] < step * .3 and x not in keep: continue
        if x - out[-1] < step * .3 and out[-1] not in keep: out[-1] = x; continue
        out.append(x)
    return out


def write(path, parts):
    """kitlib.write_glb with the atlas places as TEXCOORD_0"""
    parts = list(parts)
    for n, x in (('KitRef', 0), ('KitRefX', 100)):
        m = M(n, None); m.box((x - .5, -30.5, -.5), (x + .5, -29.5, .5), (90, 90, 90)); parts.append(m)
    w = reg('white'); w = ((w[0] + w[2]) / 2, (w[1] + w[3]) / 2)
    buf = bytearray(); views = []; accs = []; meshes = []; nodes = []; info = {}
    def add(data, ct, n, ty, target, **k):
        while len(buf) % 4: buf.append(0)
        views.append(dict(buffer=0, byteOffset=len(buf), byteLength=len(data), target=target)); buf.extend(data); accs.append(dict(bufferView=len(views) - 1, componentType=ct, count=n, type=ty, **k)); return len(accs) - 1
    for m in parts:
        idx = {}; P = []; I = []; allp = [p for t in m.T for p in t[0]]; lo = [min(p[k] for p in allp) for k in range(3)]; hi = [max(p[k] for p in allp) for k in range(3)]; c = [(a + b) / 2 for a, b in zip(lo, hi)]
        for pts, nrm, col, tag in m.T:
            U = tag[2] if isinstance(tag, tuple) and tag[0] == 'uv' else (w, w, w)
            for p, n, q, uv in zip(pts, nrm, col, U):
                e = (tuple(round(p[k] - c[k], 5) for k in range(3)), tuple(round(x, 3) for x in n), tuple(int(round(x)) for x in q), tuple(round(x, 5) for x in uv))
                if e not in idx: idx[e] = len(P); P.append(e)
                I.append(idx[e])
        assert len(P) < 65536, m.name
        at_ = dict(POSITION=add(b''.join(struct.pack('<3f', *p[0]) for p in P), 5126, len(P), 'VEC3', 34962, min=[min(p[0][k] for p in P) for k in range(3)], max=[max(p[0][k] for p in P) for k in range(3)]),
                   NORMAL=add(b''.join(struct.pack('<3f', *p[1]) for p in P), 5126, len(P), 'VEC3', 34962), TEXCOORD_0=add(b''.join(struct.pack('<2f', *p[3]) for p in P), 5126, len(P), 'VEC2', 34962),
                   COLOR_0=add(b''.join(struct.pack('<4B', *p[2], 255) for p in P), 5121, len(P), 'VEC4', 34962, normalized=True))
        glow = 1 if m.tex == 'glow' else 0
        meshes.append(dict(name=m.name, primitives=[dict(attributes=at_, indices=add(struct.pack('<%dH' % len(I), *I), 5123, len(I), 'SCALAR', 34963), material=glow)])); nodes.append(dict(name=m.name, mesh=len(meshes) - 1, translation=c))
        info[m.name] = dict(centre=[round(x, 4) for x in c], size=[round(b - a, 4) for a, b in zip(lo, hi)], tris=len(m.T), verts=len(P), tex=m.tex)
    mat = lambda n: dict(name=n, pbrMetallicRoughness=dict(baseColorFactor=[1, 1, 1, 1], metallicFactor=0, roughnessFactor=.8))
    g = dict(asset=dict(version='2.0', generator='gems'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes, materials=[mat('solid'), mat('glow')], accessors=accs, bufferViews=views, buffers=[dict(byteLength=len(buf))])
    js = json.dumps(g, separators=(',', ':')).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    with open(path, 'wb') as f: f.write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf))
    return info


def flicker(parts, gap=.049):
    """the same test as kitlib's (faces looking the same way, closer than `gap`, covering each other), fast enough for the whole hall"""
    import numpy as np
    G = {}; bad = {}
    for m in parts:
        for t in m.T:
            n = (t[0][1] - t[0][0]).cross(t[0][2] - t[0][0])
            if n.length < 1e-7: continue
            n.normalize(); G.setdefault(tuple(round(x * 40) / 40 + 0. for x in n), []).append((m.name, t[0]))
    for n, L in G.items():
        N = V(n).normalized(); u = N.orthogonal().normalized(); w = N.cross(u); P = np.array([[[p.dot(u), p.dot(w), p.dot(N)] for p in t] for _, t in L]); lo, hi = P.min(1), P.max(1); d = P[:, :, 2].mean(1)
        for i in range(len(L) - 1):
            j = i + 1 + np.nonzero((lo[i + 1:, 0] < hi[i, 0] - .01) & (hi[i + 1:, 0] > lo[i, 0] + .01) & (lo[i + 1:, 1] < hi[i, 1] - .01) & (hi[i + 1:, 1] > lo[i, 1] + .01) & (np.abs(d[i + 1:] - d[i]) < gap))[0]
            for k in j:
                A, B = P[i, :, :2], P[k, :, :2]; sep = False
                for q in (A, B):
                    for e in range(3):
                        v = q[(e + 1) % 3] - q[e]; a = np.array((v[1], -v[0])); a = a / (np.hypot(*a) or 1); x, y = A @ a, B @ a
                        if x.max() <= y.min() + .006 or y.max() <= x.min() + .006: sep = True; break
                    if sep: break
                if not sep:
                    c = bad.setdefault((L[i][0], L[k][0], tuple(round(x, 1) for x in n), round(float(abs(d[k] - d[i])), 3)), [0, []]); c[0] += 1
                    if len(c[1]) < 3: s = (L[i][1][0] + L[i][1][1] + L[i][1][2]) / 3; c[1].append(tuple(round(x, 2) for x in s))
    return bad
