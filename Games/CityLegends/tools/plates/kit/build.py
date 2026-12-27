"""build.py: the 3D number plate (27 Dec 2026). Pressed aluminium with a raised white rim, raised letters, two bolts with washers,
the two round seals, a black tray behind it and a bracket that reaches into the bumper. One mesh for the body (corner colours, so
one draw), one small mesh per letter; the game puts them together for any number (shared/Plates.lua mount()).

    python tools/plates/kit/build.py     -> out/PlateKit.glb (gate, pictures), out/PlatePieces.glb + kit_at.luau (for Studio, PlatePlace.luau)
Units: mm; x right as you read it, y up, z towards the reader. 1 mm = 0.003 studs. The relief is 2 to 3 times the real one: at
the distance of a chase camera the real 1.5 mm would not be seen at all."""
import json, math, os, sys
import numpy as np
import shapely
from shapely.geometry import Polygon
from glyphs import poly, HERE

W, H, R = 358., 162., 13.
RELIEF, BEVEL, SBEV = 4.0, 2.3, 1.3
# (27 Dec, owner: "its different in comparison to real life", "it depends on the year too") since the change of 2021 to 2023 a plate has
# THREE lines: YGN-38, the number, the car's name. Middles and heights in mm, read off the official picture of 2023 (sheet/README.txt);
# the name and the tiny RTA are drawn by the game (Plates.mount). Two-line plates of before = the drawn ones on a few street cars.
BIG, SMALL = (37., 70.), (22., 25.)
TOP, STOP = (BIG[0] - 1.6, BIG[1] - 1.6, 7.7), (SMALL[0] - 1., SMALL[1] - 1., 3.5)     # the flat tops; the foot of the slope is wider
BIG_X, BIG_Y, DASH_X = (-127, -80, -11, 32.5, 76, 119.5), -5.5, -46
SMALL_X, SMALL_Y = (33, 58.5), 51
WHITE, ALU = (226, 226, 220), (150, 152, 154)
SKIN = {'black': ((5, 5, 6), (11, 11, 12)), 'red': ((120, 8, 13), (168, 14, 21))}


class M:
    def __init__(s, name): s.name, s.V, s.N, s.C, s.F = name, [], [], [], []
    def v(s, p, n, c):
        s.V.append(tuple(p)); L = math.sqrt(sum(q * q for q in n)) or 1; s.N.append(tuple(q / L for q in n)); s.C.append(tuple(c)); return len(s.V) - 1
    def tri(s, a, b, c):
        A, B, C = (np.array(s.V[i]) for i in (a, b, c)); n = np.cross(B - A, C - A)
        if np.linalg.norm(n) < 1e-6: return
        s.F.append((a, b, c) if np.dot(n, sum(np.array(s.N[i]) for i in (a, b, c))) >= 0 else (a, c, b))
    def ring(s, A, B):
        for i in range(len(A)):
            j = (i + 1) % len(A); s.tri(A[i], A[j], B[j]); s.tri(A[i], B[j], B[i])


def rr(d, z, n=4):
    """the plate's outline, moved in by d"""
    w, h, r = W / 2 - d, H / 2 - d, max(R - d, .8)
    out = []
    for cx, cy, a0 in ((w - r, h - r, 0), (-w + r, h - r, 90), (-w + r, -h + r, 180), (w - r, -h + r, 270)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n); out.append(((cx + r * math.cos(a), cy + r * math.sin(a), z), (math.cos(a), math.sin(a), 0)))
    return out


def band(m, a, b, nz, ca, cb=None, out=1):
    """a sloped strip between two outlines: nz = how much it looks at the reader"""
    A = [m.v(p, (n[0] * out, n[1] * out, nz), ca(n) if callable(ca) else ca) for p, n in a]
    B = [m.v(p, (n[0] * out, n[1] * out, nz), (cb or ca)(n) if callable(cb or ca) else (cb or ca)) for p, n in b]
    m.ring(A, B)


def lit(c, up, k=.34):
    """baked light from above: edges that look up are lighter, edges that look down darker"""
    return tuple(max(0, min(255, q * (1 - k * .75 + k * .75 * up))) for q in c)


def blunt(P, r):
    """cuts every sharp outward corner: a press leaves none"""
    out, n = [], len(P)
    for i in range(n):
        p, a, b = P[i], P[i - 1], P[(i + 1) % n]
        la, lb = math.dist(p, a), math.dist(p, b); u = ((a[0] - p[0]) / la, (a[1] - p[1]) / la); v = ((b[0] - p[0]) / lb, (b[1] - p[1]) / lb)
        k = min(r, la * .4, lb * .4)
        if u[0] * v[0] + u[1] * v[1] > -.75 and u[0] * v[1] - u[1] * v[0] < 0:      # (a corner of the solid side, not of a notch)
            out += [(p[0] + u[0] * k, p[1] + u[1] * k), (p[0] + v[0] * k, p[1] + v[1] * k)]
        else: out.append(p)
    return out


def letter(m, g, ox=0., oy=0., col=WHITE, bev=None):
    """g = the flat top. Round it the sheet swells: a wide soft slope down to the ground, no straight side (judge, 27 Dec: the real
    letters are "fatter, with soft rounded edges that swell out of the sheet")"""
    bev = bev or BEVEL
    r = bev * 1.15       # (soft inner corners: the slope has to turn round them)
    o = shapely.geometry.polygon.orient(g.buffer(r, quad_segs=2).buffer(-r, quad_segs=2).simplify(.18))
    rings = [blunt(list(r.coords)[:-1], 1.5) for r in [o.exterior, *o.interiors]]
    top = Polygon(rings[0], rings[1:]); feet, sides = [], []
    for P in rings:
        n = len(P); E = []
        for i in range(n):
            (x0, y0), (x1, y1) = P[i], P[(i + 1) % n]; L = math.hypot(x1 - x0, y1 - y0); E.append(((y1 - y0) / L, -(x1 - x0) / L))
        F = []
        for i in range(n):
            a, b = E[i - 1], E[i]; q = 1 + a[0] * b[0] + a[1] * b[1]; k = bev / max(q, .6); F.append((P[i][0] + (a[0] + b[0]) * k, P[i][1] + (a[1] + b[1]) * k))
        feet.append(F); sides.append((P, E, F))
    if not Polygon(feet[0], feet[1:]).is_valid:
        assert bev > .5, m.name
        return letter(m, g, ox, oy, col, bev * .8)
    for P, E, F in sides:
        n = len(P); N = []
        for i in range(n):
            x, y = E[i - 1][0] + E[i][0], E[i - 1][1] + E[i][1]; L = math.hypot(x, y) or 1; N.append((x / L, y / L))
        up = [m.v((ox + p[0], oy + p[1], RELIEF), (q[0], q[1], 1.5), lit(col, q[1], .28)) for p, q in zip(P, N)]
        lo = [m.v((ox + p[0], oy + p[1], 0), (q[0], q[1], .45), lit(col, q[1] - .35, .62)) for p, q in zip(F, N)]
        m.ring(lo, up)
    idx = {}
    def at(p):
        k = (round(p[0], 4), round(p[1], 4))
        if k not in idx: idx[k] = m.v((ox + p[0], oy + p[1], RELIEF), (0, 0, 1), col)
        return idx[k]
    for t in shapely.constrained_delaunay_triangles(top).geoms:
        m.tri(*[at(p) for p in list(t.exterior.coords)[:3]])


def disc(m, x, y, r, z0, z1, col, n=10, side=None, turn=0., ang=.35):
    A = [(x + r * math.cos(2 * math.pi * i / n + turn), y + r * math.sin(2 * math.pi * i / n + turn), math.cos(2 * math.pi * i / n + turn), math.sin(2 * math.pi * i / n + turn)) for i in range(n)]
    lo = [m.v((p[0], p[1], z0), (p[2], p[3], ang), lit(side or col, p[3] - .4, .6)) for p in A]; hi = [m.v((p[0] - p[2] * r * .1, p[1] - p[3] * r * .1, z1), (p[2], p[3], ang), lit(side or col, p[3], .5)) for p in A]
    m.ring(lo, hi); top = [m.v((p[0] - p[2] * r * .1, p[1] - p[3] * r * .1, z1), (p[2] * .15, p[3] * .15, 1), lit(col, p[3], .25)) for p in A]
    for i in range(1, n - 1): m.tri(top[0], top[i], top[i + 1])


def seal(m, x, y, dark, light, n=12):
    r1, r0 = 11.5, 7.2
    pts = lambda r, z: [((x + r * math.cos(2 * math.pi * i / n), y + r * math.sin(2 * math.pi * i / n), z), (math.cos(2 * math.pi * i / n), math.sin(2 * math.pi * i / n), 0)) for i in range(n)]
    hi = tuple(min(255, q * 1.25 + 8) for q in light)
    band(m, pts(r1, 0), pts(r1 - 1.2, 2.2), .6, lambda q: lit(hi, q[1], .7)); band(m, pts(r1 - 1.2, 2.2), pts(r0, 0), 1.2, lambda q: lit(hi, -q[1], .5), out=-1); disc(m, x, y, 4.2, 0, 1.6, hi, 8)


def body(name, skin, words, seals=True):
    m = M(name); dark, light = SKIN[skin]
    # tray and bracket (black plastic and steel)
    T0, T1 = (16, 16, 17), (34, 34, 36)
    band(m, rr(-2.6, -13), rr(-2.6, -4), .05, lambda n: lit(T1, n[1], .7)); band(m, rr(-2.6, -4), rr(-1.0, -2), .8, lambda n: lit((52, 52, 55), n[1], .5)); band(m, rr(-1.0, -2), rr(1.5, -2), 9, T0)
    back = [m.v(p, (0, 0, -1), T0) for p, n in rr(-2.6, -13)]
    for i in range(1, len(back) - 1): m.tri(back[0], back[i], back[i + 1])
    for x0, x1, y0, y1 in ((-92, 92, -40, 34),):
        q = [((x1, y1), (0, 1)), ((x0, y1), (0, 1)), ((x0, y1), (-1, 0)), ((x0, y0), (-1, 0)), ((x0, y0), (0, -1)), ((x1, y0), (0, -1)), ((x1, y0), (1, 0)), ((x1, y1), (1, 0))]
        for k in range(0, 8, 2):
            (a, n), (b, _) = q[k], q[k + 1]
            v = [m.v((*p, z), (*n, 0), lit(T1, n[1], .7)) for p, z in ((a, -13), (b, -13), (b, -62), (a, -62))]; m.tri(v[0], v[1], v[2]); m.tri(v[0], v[2], v[3])
    # the sheet's edge, the raised rim, the painted ground (darker close to the rim: a baked shade)
    band(m, rr(0, -3.2), rr(0, 1.4), .05, lambda n: lit(ALU, n[1], .6)); band(m, rr(0, 1.4), rr(1.7, RELIEF), .8, lambda n: lit(WHITE, n[1], .45))
    band(m, rr(1.7, RELIEF), rr(6.0, RELIEF), 9, WHITE); band(m, rr(6.0, RELIEF), rr(7.8, 0), .8, lambda n: lit(WHITE, -n[1], .62), out=-1)
    band(m, rr(7.8, 0), rr(13, 0), 99, dark, light)
    mid = [m.v(p, (0, 0, 1), light) for p, n in rr(13, 0)]
    for i in range(1, len(mid) - 1): m.tri(mid[0], mid[i], mid[i + 1])
    for x, r in ((-100, 8.2), (108, 10.6)):       # (two bolts that never match, as on every real car)
        disc(m, x, 57, r, 0, 1.7, (176, 177, 178), 14); disc(m, x, 57, r * .58, 1.7, 5.8, (204, 205, 206), 6, turn=r, ang=.2)
    if seals:
        for x in (-148, 148): seal(m, x, 55, dark, light)
    if words:
        for c, x in (('Y', -64), ('G', -37), ('N', -9.5), ('-', 12)): letter(m, poly(c, *STOP), x, SMALL_Y, bev=SBEV)
        letter(m, poly('-', *TOP), DASH_X, BIG_Y)
    return m


def main():

    out = [body('Body', 'black', True), body('BodyTaxi', 'red', True), body('Plain', 'black', False, False), body('PlainTaxi', 'red', False, False)]
    for c in '0123456789ABCDEFGHJKLMNPQRSTUVWXYZ':
        m = M('Big_' + c); letter(m, poly(c, *TOP)); out.append(m)
    for c in '0123456789':
        m = M('Small_' + c); letter(m, poly(c, *STOP), bev=SBEV); out.append(m)
    os.makedirs(HERE + '/out', exist_ok=True)
    print({m.name: len(m.F) for m in out})
    # ---- for Studio: all pieces side by side in one glb, ten times as big (tiny numbers get rounded), with two markers that give the
    # import's scale and turn back. The middle of each piece on its plate stands in out/kit_at.luau (studs at real size)
    import trimesh
    from trimesh.visual import ColorVisuals
    K, kit, at = .03, trimesh.Scene(), []
    def add(name, V, N, C, F, where):
        t = trimesh.Trimesh(V, F, vertex_normals=N, process=False); t.visual = ColorVisuals(t, vertex_colors=np.array(C, np.uint8))
        kit.add_geometry(t, geom_name=name, node_name=name, transform=trimesh.transformations.translation_matrix(where))
    for i, m in enumerate(out):
        V = np.array(m.V); mid = (V.min(0) + V.max(0)) / 2
        add(m.name, (V - mid) * K, m.N, [(*[round(q) for q in c], 255) for c in m.C], m.F, (i % 8 * 14, i // 8 * 8, 0))
        at.append(f'{m.name} = Vector3.new({", ".join(f"{q * .003:.5f}" for q in mid)})')
    for n, x in (('KitRef', 0), ('KitRefX', 100)):
        t = trimesh.creation.box((1, 1, 1)); add(n, t.vertices, t.vertex_normals, [(90, 90, 90, 255)] * len(t.vertices), t.faces, (x, -30, 0))
    kit.export(HERE + '/out/PlatePieces.glb', include_normals=True)
    open(HERE + '/out/kit_at.luau', 'w', newline='\n').write('return { ' + ', '.join(at) + ' }\n')
    # ---- a whole plate as one glb, for the gate and the pictures
    def lay(text, town, taxi):
        P = [out[1 if taxi else 0]]; D = {m.name: m for m in out}; put = [(P[0], 0, 0)]
        for c, x in zip(text.replace('-', ''), BIG_X): put.append((D['Big_' + c], x, BIG_Y))
        for c, x in zip(town, SMALL_X): put.append((D['Small_' + c], x, SMALL_Y))
        return put
    sc = trimesh.Scene()
    for k, (text, town, taxi) in enumerate((('9F-2486', '38', False), ('EE-5170', '36', True))):
        V, N, C, F = [], [], [], []
        for m, x, y in lay(text, town, taxi):
            o = len(V); V += [((p[0] + x) / 1000, (p[1] + y - k * 200) / 1000, p[2] / 1000) for p in m.V]; N += m.N; C += [(*[round(q) for q in c], 255) for c in m.C]; F += [tuple(i + o for i in f) for f in m.F]
        t = trimesh.Trimesh(V, F, vertex_normals=N, process=False); t.visual = ColorVisuals(t, vertex_colors=np.array(C, np.uint8)); sc.add_geometry(t, geom_name='Plate' + str(k + 1))
        print(text, len(F), 'triangles')
    sc.export(HERE + '/out/PlateKit.glb')


if __name__ == '__main__':
    main()
