"""footway_mesh_a.py (28 Dec 2026): the little mesh kit of footway_mesh.py. Metres in, studs out (x 3). y up, front = -z, back edge at z = 0."""
import json, math, os, struct
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
CELL = json.load(open(os.path.join(ROOT, 'build', 'dress28', 'footway', 'cells.json')))
S, N = 3.0, 2048.0


def turn(y=0., x=0., z=0., at=(0, 0, 0)):
    cy, sy, cx, sx, cz, sz = math.cos(y), math.sin(y), math.cos(x), math.sin(x), math.cos(z), math.sin(z)
    M = np.eye(4)
    M[:3, :3] = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]]) @ np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    M[:3, 3] = at
    return M


class Kit:
    def __init__(s):
        s.v, s.n, s.t, s.f, s.leaf, s.M = [], [], [], [], [], np.eye(4)

    def uv(s, cell, u, v):
        x0, y0, x1, y1 = CELL[cell]; e = 1.5                                     # (inside the cell by a pixel and a half)
        return ((x0 + e + u * (x1 - x0 - 2 * e)) / N, (y0 + e + v * (y1 - y0 - 2 * e)) / N)

    def face(s, P, UV, cell, nm=None, leaf=False):
        """corners counter-clockwise from outside, 3 or 4"""
        P = [(s.M @ np.array([*p, 1.]))[:3] for p in P]
        if nm is None:
            q = np.cross(P[1] - P[0], P[2] - P[0])
            if np.linalg.norm(q) < 1e-9:
                q = np.cross(P[2] - P[0], P[-1] - P[0])
            nm = [q / max(np.linalg.norm(q), 1e-9)] * len(P)
        else:
            nm = [s.M[:3, :3] @ np.asarray(q, float) for q in nm]
        b = len(s.v)
        s.v += P; s.n += [q / max(np.linalg.norm(q), 1e-9) for q in nm]; s.t += [s.uv(cell, *q) for q in UV]
        for k in range(1, len(P) - 1):
            s.f.append((b, b + k, b + k + 1)); s.leaf.append(leaf)

    def quad(s, tl, tr, br, bl, cell, r=(0, 0, 1, 1), two=0., nm=None, leaf=False):
        """as seen from its front; two = the gap to its own back side"""
        u0, v0, u1, v1 = r
        s.face((tl, bl, br, tr), ((u0, v0), (u0, v1), (u1, v1), (u1, v0)), cell, nm, leaf)
        if two:
            q = np.cross(np.subtract(bl, tl), np.subtract(tr, tl)); q = q / np.linalg.norm(q) * two
            a, b, c, d = (np.subtract(p, q) for p in (tl, tr, br, bl))
            s.face((b, c, d, a), ((u1, v0), (u1, v1), (u0, v1), (u0, v0)), cell, None if nm is None else [(-p[0], p[1], -p[2]) for p in nm], leaf)

    def box(s, a, b, cell, skip='', top=None, front=None, r=(0, 0, 1, 1), side=None):
        (x0, y0, z0), (x1, y1, z1) = a, b; side = side or cell
        F = dict(f=((x1, y1, z0), (x0, y1, z0), (x0, y0, z0), (x1, y0, z0)), k=((x0, y1, z1), (x1, y1, z1), (x1, y0, z1), (x0, y0, z1)),
                 r=((x1, y1, z1), (x1, y1, z0), (x1, y0, z0), (x1, y0, z1)), l=((x0, y1, z0), (x0, y1, z1), (x0, y0, z1), (x0, y0, z0)),
                 t=((x1, y1, z1), (x0, y1, z1), (x0, y1, z0), (x1, y1, z0)), b=((x1, y0, z0), (x0, y0, z0), (x0, y0, z1), (x1, y0, z1)))
        for k, q in F.items():
            if k not in skip:
                s.quad(*q, (top or cell) if k == 't' else (front or cell) if k == 'f' else side, r)

    def lathe(s, prof, n, cell, at=(0, 0, 0), wrap=1., v=None, sharp=False, inside=False):
        """prof: [(radius, height)] from the top down (inside = seen from within)"""
        P = np.array(prof, float); d = np.gradient(P, axis=0) if len(P) > 2 else np.repeat(P[1:] - P[:1], 2, 0)
        L = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]; vv = v if v is not None else L / L[-1]
        ring = [(math.cos(2 * math.pi * k / n), math.sin(2 * math.pi * k / n)) for k in range(n + 1)]
        g = -1 if inside else 1
        for i in range(len(P) - 1):
            for k in range(n):
                (a, b), (c, e) = ring[k], ring[k + 1]
                pt = lambda j, q: (at[0] + P[j, 0] * q[0], at[1] + P[j, 1], at[2] + P[j, 0] * q[1])
                nr = lambda j, q: (-d[j, 1] * q[0] * g, d[j, 0] * g, -d[j, 1] * q[1] * g)
                u = lambda q: (q / n * wrap) % 1.0001
                uk, ul = u(k), u(k) + wrap / n
                Q = [pt(i, (c, e)), pt(i + 1, (c, e)), pt(i + 1, (a, b)), pt(i, (a, b))]
                T, W = [(ul, vv[i]), (ul, vv[i + 1]), (uk, vv[i + 1]), (uk, vv[i])], [nr(i, (c, e)), nr(i + 1, (c, e)), nr(i + 1, (a, b)), nr(i, (a, b))]
                if inside:
                    Q, T, W = Q[::-1], T[::-1], W[::-1]
                if P[i, 0] < 1e-6: Q, T, W = Q[:3], T[:3], W[:3]
                s.face(Q, T, cell, None if sharp else W)

    def cap(s, r, y, n, cell, at=(0, 0, 0), up=0., mid=0., z=.96):
        """a lid or a heap seen from above, its picture laid on flat; up = how high the heap is"""
        p = [(math.cos(2 * math.pi * k / n), math.sin(2 * math.pi * k / n)) for k in range(n)]
        P = lambda q, f, h: (at[0] + q[0] * r * f, at[1] + y + h, at[2] + q[1] * r * f)
        T = lambda q, f: (.5 - q[0] * f * z / 2, .5 - q[1] * f * z / 2)
        nn = lambda q, f: (q[0] * f * up / r * 1.6, 1, q[1] * f * up / r * 1.6)
        if not up:
            s.face([P(q, 1, 0) for q in p[::-1]], [T(q, 1) for q in p[::-1]], cell); return
        for k in range(n):
            a, b = p[k], p[(k + 1) % n]; m = mid or .6; h = up * .72
            s.face((P(b, 1, 0), P(a, 1, 0), P(a, m, h), P(b, m, h)), (T(b, 1), T(a, 1), T(a, m), T(b, m)), cell, (nn(b, 1), nn(a, 1), nn(a, m), nn(b, m)))
            s.face((P(b, m, h), P(a, m, h), P(a, 0, up)), (T(b, m), T(a, m), (.5, .5)), cell, (nn(b, m), nn(a, m), (0, 1, 0)))

    def tube(s, a, b, r, cell, n=4, r2=None, ends=False):
        a, b = np.array(a, float), np.array(b, float); d = (b - a) / np.linalg.norm(b - a)
        u = np.cross(d, (0.07, .02, 1) if abs(d[2]) < .9 else (0, 1, .05)); u /= np.linalg.norm(u); w = np.cross(d, u); r2 = r if r2 is None else r2
        q = [u * math.cos(2 * math.pi * (k + .5) / n) + w * math.sin(2 * math.pi * (k + .5) / n) for k in range(n)]
        for k in range(n):
            e, f = q[k], q[(k + 1) % n]
            s.face((b + e * r2, a + e * r, a + f * r, b + f * r2), ((k / n, 0), (k / n, 1), ((k + 1) / n, 1), ((k + 1) / n, 0)), cell, (e, e, f, f))
        if ends:
            s.face([b + e * r2 for e in q], [(.5 + .1 * math.cos(k), .5 + .1 * math.sin(k)) for k in range(n)], cell)

    # ------------------------------------------------ shared pieces
    def stool(s, x, z, a=0., h=.45, col='r', y=0.):
        M = s.M; s.M = M @ turn(a, at=(x, y, z)); b, t, g = .165, .125, .018
        for k in range(4):
            K = s.M; s.M = K @ turn(k * math.pi / 2)
            s.quad((t, h, -t), (-t, h, -t), (-b, 0, -b), (b, 0, -b), 'st' + col, two=g)
            s.quad((t + .012, h + .012, -t - .012), (-t - .012, h + .012, -t - .012), (-t - .018, h - .022, -t - .018), (t + .018, h - .022, -t - .018), 'se' + col, (.1, .02, .9, .1))
            s.M = K
        q = t + .012; s.quad((q, h + .012, q), (-q, h + .012, q), (-q, h + .012, -q), (q, h + .012, -q), 'se' + col); s.M = M

    def crate(s, x, z, w, d, h, cell, y=0., a=0.):
        M = s.M; s.M = M @ turn(a, at=(x, y, z)); w, d = w / 2, d / 2
        for p, q in (((w, -d), (-w, -d)), ((-w, d), (w, d)), ((w, d), (w, -d)), ((-w, -d), (-w, d))):
            s.quad((p[0], h, p[1]), (q[0], h, q[1]), (q[0], 0, q[1]), (p[0], 0, p[1]), cell, two=.018)
        s.M = M

    def shade(s, rays=56):
        """light that reaches each corner, 0.45 to 1 (rays against the mesh itself and the ground)"""
        V, F, Nn = np.array(s.v), np.array(s.f), np.array(s.n); L = np.where(s.leaf, .35, 1.)
        k = np.arange(rays) + .5; ph = np.pi * (1 + 5 ** .5) * k; ct = np.sqrt(1 - k / rays)
        H = np.stack([np.cos(ph) * np.sqrt(1 - ct ** 2), np.sin(ph) * np.sqrt(1 - ct ** 2), ct], 1)
        A, E1, E2 = V[F[:, 0]], V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]
        C = V.copy()
        for f in F: C[f] += (V[f].mean(0) - V[f]) * .06                            # a little inside its own face
        out = np.zeros(len(V))
        for i in range(len(V)):
            n = Nn[i]; t = np.cross(n, (0, 0, 1) if abs(n[2]) < .9 else (1, 0, 0)); t /= np.linalg.norm(t); D = H @ np.stack([t, np.cross(n, t), n])
            o = C[i] + n * .012; P = np.cross(D[:, None], E2[None]); det = (P * E1).sum(-1); det[np.abs(det) < 1e-12] = np.nan
            T = o - A; u = (P * T).sum(-1) / det; Q = np.cross(T, E1); v = (D @ Q.T) / det; w = (Q * E2).sum(-1) / det
            hit = (u >= 0) & (v >= 0) & (u + v <= 1) & (w > 1e-4) & (w < .9)
            occ = np.where(hit, L[None] * (1 - w / .9 * .5), 0).max(1) if len(F) else 0
            g = np.where(D[:, 1] < -.02, .45 * np.exp(-np.maximum(o[1], 0) / np.maximum(-D[:, 1], .05) / .5), 0)
            out[i] = np.maximum(occ, g).mean()
        return np.clip(1 - .85 * out, .4, 1)


def write(parts, path):
    """parts: [(name, Kit)]: one glb, every mesh its own node, side by side, corner colours = the baked shade"""
    buf, views, acc, meshes, nodes, x = b'', [], [], [], [], 0.
    def add(a, ct, ty, tg):
        nonlocal buf
        buf += b'\0' * (-len(buf) % 4); views.append(dict(buffer=0, byteOffset=len(buf), byteLength=a.nbytes, target=tg)); buf += a.tobytes()
        d = dict(bufferView=len(views) - 1, componentType=ct, count=a.size if ty == 'SCALAR' else len(a), type=ty)
        if ty == 'VEC3': d.update(min=a.min(0).tolist(), max=a.max(0).tolist())
        if ct == 5121: d['normalized'] = True
        acc.append(d); return len(acc) - 1
    for k, (name, m) in enumerate(parts):
        V = np.array(m.v, 'f4') * S; sh = (m.shade() * 255).astype('u1')
        at = dict(POSITION=add(V, 5126, 'VEC3', 34962), NORMAL=add(np.array(m.n, 'f4'), 5126, 'VEC3', 34962), TEXCOORD_0=add(np.array(m.t, 'f4'), 5126, 'VEC2', 34962),
                  COLOR_0=add(np.stack([sh, sh, sh, sh * 0 + 255], 1), 5121, 'VEC4', 34962))
        meshes.append(dict(name=name, primitives=[dict(attributes=at, indices=add(np.array(m.f, 'u2').ravel(), 5123, 'SCALAR', 34963), material=0)]))
        nodes.append(dict(mesh=k, name=name, translation=[x, 0, 0])); x += 12
    buf += b'\0' * (-len(buf) % 4)
    mt = dict(name='footway', alphaMode='MASK', alphaCutoff=.5, pbrMetallicRoughness=dict(metallicFactor=0, roughnessFactor=.8, baseColorTexture=dict(index=0)))
    j = json.dumps(dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes, materials=[mt], textures=[dict(source=0)],
                        images=[dict(uri='footway_c.png')], accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))])).encode()
    j += b' ' * (-len(j) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(buf)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(buf), b'BIN\0') + buf)
