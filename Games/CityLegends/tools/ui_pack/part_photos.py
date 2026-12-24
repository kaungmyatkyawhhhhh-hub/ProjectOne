"""part_photos.py: product photos of the car parts for the Night Market and the upgrade cards (24 Dec 2026), in the same studio as
studio_car.py (soft box above, strips at the sides, a warm and a cool rim light behind, a dark room). Every part is modelled here.
  1. blender -b --factory-startup --python tools/ui_pack/part_photos.py -- <raw folder> <picture ...|all> [res=1024] [samples=96]
  2. python tools/ui_pack/part_photos.py finish <raw folder> <out folder> [picture ...]      cut out, sharpened, 256 x 256
  3. python tools/ui_pack/part_photos.py sheet <out.png> <height px> <folder> [picture ...]  all of them on the dark card
A part is a function p_<picture>() that builds it about 2 units big and returns its view: az / el of the camera in degrees, floor (a
contact shadow), exp (stops), room (how light the room is)."""
import math
import os
import sys

try:
    import bpy
except ImportError:
    bpy = None

# ---------------------------------------------------------------- plain Python: cut out and sheet
if bpy is None:
    import numpy as np
    from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

    def finish(src, out, size=256, long=238):
        a = np.array(Image.open(src).convert('RGBA')).astype(np.float32) / 255
        al = a[..., 3]
        part = (al > 0.5) & (a[..., :3].max(2) > 0.03)
        ys, xs = np.nonzero(part)
        x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
        h, w = al.shape
        # the shadow (black, half clear) fades out just past the part
        X = np.arange(w)[None, :]
        Y = np.arange(h)[:, None]
        far = np.maximum(np.maximum(x0 - X, X - x1), np.maximum(y0 - Y, (Y - y1) * 1.0)) / (0.05 * max(x1 - x0, y1 - y0))
        shadow = (a[..., :3].max(2) < 0.03) & (al < 0.98)
        al = np.where(shadow, al * 0.8 * np.clip(1 - far, 0, 1), al)
        pre = np.dstack([a[..., :3] * al[..., None], al])
        k = long / max(x1 - x0, y1 - y0)
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        half = size / 2 / k
        ch = [Image.fromarray(pre[..., i].astype(np.float32), 'F').transform((size * 4, size * 4), Image.EXTENT, (cx - half, cy - half, cx + half, cy + half), Image.BICUBIC).resize((size, size), Image.LANCZOS) for i in range(4)]
        p = np.dstack([np.array(c) for c in ch])
        al = np.clip(p[..., 3], 0, 1)
        rgb = np.where(al[..., None] > 0.004, p[..., :3] / np.maximum(al[..., None], 0.004), 0)
        c = Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8), 'RGB')
        c = ImageEnhance.Color(ImageEnhance.Contrast(c).enhance(1.05)).enhance(1.12).filter(ImageFilter.UnsharpMask(0.8, 75, 1))
        Image.merge('RGBA', (*c.split(), Image.fromarray((al * 255).astype(np.uint8), 'L'))).save(out)

    def sheet(out, px, folder, names):
        names = names or sorted(f[:-4] for f in os.listdir(folder) if f.endswith('.png') and not f.startswith('_'))
        cell, cols = px + 34, max(4, min(12, 1400 // (px + 34)))
        rows = -(-len(names) // cols)
        S = Image.new('RGB', (cols * cell, rows * (cell + 14)), (24, 26, 30))
        d = ImageDraw.Draw(S)
        for i, n in enumerate(names):
            x, y = i % cols * cell, i // cols * (cell + 14)
            d.rounded_rectangle((x + 5, y + 5, x + cell - 5, y + cell - 1), 9, fill=(44, 47, 53))
            a = Image.open(os.path.join(folder, n + '.png')).convert('RGBA').resize((px, px), Image.LANCZOS)
            S.paste(a, (x + 17, y + 14), a)
            d.text((x + 9, y + cell), n, fill=(170, 175, 185))
        S.save(out)

    if __name__ == '__main__':
        cmd, *A = sys.argv[1:]
        if cmd == 'finish':
            raw, out, *names = A
            os.makedirs(out, exist_ok=True)
            for n in names or [f[:-4] for f in os.listdir(raw) if f.endswith('.png')]:
                finish(os.path.join(raw, n + '.png'), os.path.join(out, n + '.png'))
        else:
            sheet(A[0], int(A[1]), A[2], A[3:])
    sys.exit()

# ---------------------------------------------------------------- Blender: tools
import random
import numpy as np
from mathutils import Matrix, Vector as V

sc = None
pi, sin, cos = math.pi, math.sin, math.cos


def T(x=0, y=0, z=0):
    return Matrix.Translation((x, y, z))


def R(axis, deg):
    return Matrix.Rotation(math.radians(deg), 4, axis)


def S(k, y=None, z=None):
    return Matrix.Diagonal((k, k if y is None else y, k if z is None else z, 1))


def put(o, m):
    """moves an object, or a list of them, by a matrix; gives it back"""
    for x in (o if isinstance(o, (list, tuple)) else [o]):
        x.matrix_world = m @ x.matrix_world
    return o


def add(name, me, mat, smooth=38):
    o = bpy.data.objects.new(name, me)
    sc.collection.objects.link(o)
    if mat:
        me.materials.clear()
        me.materials.append(M(mat))
    if smooth:
        me.polygons.foreach_set('use_smooth', [True] * len(me.polygons))
        me.use_auto_smooth = True
        me.auto_smooth_angle = math.radians(smooth)
    return o


def mesh(verts, faces, mat, uvs=None, heat=None, smooth=38, weld=True, name='m'):
    import bmesh
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    if uvs is not None:
        lay = me.uv_layers.new(name='UVMap')
        idx = [i for f in faces for i in f]
        for k, i in enumerate(idx):
            lay.data[k].uv = uvs[i]
    if heat is not None:
        at = me.attributes.new('heat', 'FLOAT', 'POINT')
        at.data.foreach_set('value', heat)
    b = bmesh.new()
    b.from_mesh(me)
    if weld:
        bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    b.to_mesh(me)
    b.free()
    return add(name, me, mat, smooth)


def dup(o, m=None):
    """copies (same mesh) of an object or a list, moved by m in the world"""
    out = []
    for x in (o if isinstance(o, (list, tuple)) else [o]):
        c = x.copy()
        sc.collection.objects.link(c)
        c.matrix_world = (m or Matrix()) @ x.matrix_world
        out.append(c)
    return out


def ring_of(o, n, start=0, skip=()):
    """n copies round Z, the thing itself is the first one"""
    a = list(o) if isinstance(o, (list, tuple)) else [o]
    base = [x.matrix_world.copy() for x in a]
    out = []
    for i in range(n):
        m = R('Z', start + 360 / n * i)
        if i in skip:
            continue
        for x, b in zip(a, base):
            c = x.copy()
            sc.collection.objects.link(c)
            c.matrix_world = m @ b
            out.append(c)
    for x in a:
        bpy.data.objects.remove(x)
    return out


def lathe(prof, mat, seg=128, closed=False, arc=360, smooth=30, heat=None):
    """turns a profile [(r, z) ...] round Z; closed: the profile is a loop (a ring)"""
    n = len(prof)
    full = abs(arc) >= 360
    cols = seg if full else seg + 1
    vs, uv = [], []
    for j in range(cols):
        a = math.radians(arc) * j / seg
        for i, (r, z) in enumerate(prof):
            vs.append((r * cos(a), r * sin(a), z))
            uv.append((j / seg, i / n))
    fs = []
    for j in range(seg):
        k = (j + 1) % cols
        for i in range(n if closed else n - 1):
            q = (i + 1) % n
            fs.append((j * n + i, k * n + i, k * n + q, j * n + q))
    h = None if heat is None else [heat(r, z) for _ in range(cols) for r, z in prof]
    return mesh(vs, fs, mat, uv, h, smooth)


def cyl(r, h, mat, r2=None, z=0, seg=96, hole=0, ch=0.0):
    """a cylinder (or cone, or pipe) standing on z, ch = bevelled rims"""
    r2 = r if r2 is None else r2
    if hole:
        return lathe([(hole, z), (r - ch, z), (r, z + ch), (r2, z + h - ch), (r2 - ch, z + h), (hole, z + h)], mat, seg, closed=True)
    return lathe([(0, z), (r - ch, z), (r, z + ch), (r2, z + h - ch), (r2 - ch, z + h), (0, z + h)], mat, seg)


def circle(r, n=48, x=0, y=0, a0=0):
    return [(x + r * cos(a0 + 2 * pi * i / n), y + r * sin(a0 + 2 * pi * i / n)) for i in range(n)]


def rrect(w, h, r, x=0, y=0, n=8):
    out = []
    for cx, cy, a in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        out += [(x + cx + r * cos(math.radians(a + 90 * i / n)), y + cy + r * sin(math.radians(a + 90 * i / n))) for i in range(n + 1)]
    return out


def lobes(cs, n=40):
    """the outline of a flange: a band pulled round circles (x, y, r)"""
    from mathutils.geometry import convex_hull_2d
    p = [q for x, y, r in cs for q in circle(r, n, x, y)]
    return [p[i] for i in convex_hull_2d(p)]


def plate(loops, t, mat, bev=0.0, z=0, smooth=38):
    """a flat piece from outlines (the first outside, the others are holes), t thick, its middle at z"""
    cu = bpy.data.curves.new('p', 'CURVE')
    cu.dimensions = '2D'
    cu.fill_mode = 'BOTH'
    cu.extrude = t / 2 - bev
    cu.bevel_depth = bev
    cu.bevel_resolution = 2
    cu.offset = -bev
    for L in loops:
        s = cu.splines.new('POLY')
        s.points.add(len(L) - 1)
        for p, q in zip(s.points, L):
            p.co = (q[0], q[1], 0, 1)
        s.use_cyclic_u = True
    o = bpy.data.objects.new('p', cu)
    sc.collection.objects.link(o)
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(o)
    import bmesh
    b = bmesh.new()
    b.from_mesh(me)
    bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5)
    b.to_mesh(me)
    b.free()
    return put(add('plate', me, mat, smooth), T(0, 0, z))


def box(x, y, z, mat, bev=0.02, at=(0, 0, 0), seg=3):
    import bmesh
    me = bpy.data.meshes.new('b')
    b = bmesh.new()
    bmesh.ops.create_cube(b, size=1)
    bmesh.ops.scale(b, vec=(x, y, z), verts=b.verts)
    if bev:
        bmesh.ops.bevel(b, geom=b.edges[:], offset=bev, segments=seg, profile=0.5, affect='EDGES')
    b.to_mesh(me)
    b.free()
    return put(add('box', me, mat, 40), T(*at))


def fillet(pts, rad, n=16):
    """a line of points with round corners (rad: one number or one per corner)"""
    p = [V(q) for q in pts]
    out = [p[0]]
    for i in range(1, len(p) - 1):
        a, b, c = p[i - 1], p[i], p[i + 1]
        u, w = (a - b).normalized(), (c - b).normalized()
        ang = u.angle(w)
        r = rad[i - 1] if isinstance(rad, (list, tuple)) else rad
        if ang > 3.10:
            out.append(b)
            continue
        t = r / math.tan(ang / 2)
        ctr = b + (u + w).normalized() * (r / sin(ang / 2))
        v1, v2 = (b + u * t - ctr).normalized(), (b + w * t - ctr).normalized()
        out += [ctr + v1.slerp(v2, k / n) * r for k in range(n + 1)]
    return out + [p[-1]]


def dense(pts, step):
    p = [V(q) for q in pts]
    out = [p[0]]
    for a, b in zip(p, p[1:]):
        k = max(1, int((b - a).length / step))
        out += [a.lerp(b, i / k) for i in range(1, k + 1)]
    return out


def spline(pts, n=24):
    """a smooth curve through points"""
    p = [V(q) for q in pts]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        for k in range(n):
            t = k / n
            out.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [p[-2]]


def sweep(path, r, mat, wall=0.0, seg=40, closed=False, heat=None, shape=None, cap=True, smooth=40, up=None):
    """a pipe along a path. r: number or f(t); wall: a hollow pipe; heat: f(t) 0..1 for burnt titanium; shape: own cross section
    [(x, y) ...] scaled by r"""
    p = [V(q) for q in path]
    n = len(p)
    tan = []
    for i in range(n):
        a = p[(i - 1) % n] if closed or i > 0 else p[i]
        b = p[(i + 1) % n] if closed or i < n - 1 else p[i]
        tan.append((b - a).normalized())
    ref = V(up) if up else (V((0, 0, 1)) if abs(tan[0].z) < 0.9 else V((1, 0, 0)))
    nor = [(ref - tan[0] * ref.dot(tan[0])).normalized()]
    for i in range(1, n):
        q = nor[-1].copy()
        q.rotate(tan[i - 1].rotation_difference(tan[i]))
        nor.append((q - tan[i] * q.dot(tan[i])).normalized())
    twist = 0
    if closed:
        q = nor[-1].copy()
        q.rotate(tan[-1].rotation_difference(tan[0]))
        twist = math.atan2(tan[0].dot(q.cross(nor[0])), q.dot(nor[0]))
    L = [0]
    for a, b in zip(p, p[1:]):
        L.append(L[-1] + (b - a).length)
    sec = shape or circle(1, seg)
    m = len(sec)
    f = r if callable(r) else (lambda t: r)

    def rings(d):
        vs, uv, ht = [], [], []
        for i in range(n):
            t = L[i] / L[-1] if not closed else i / n
            rr = f(t) + d
            u = nor[i].copy()
            if twist:
                u.rotate(__import__('mathutils').Quaternion(tan[i], twist * i / n))
            w = tan[i].cross(u)
            for j, (x, y) in enumerate(sec):
                vs.append(p[i] + (u * x + w * y) * rr)
                uv.append((L[i] / (2 * pi * max(f(0.5), 1e-3)), j / m))
                ht.append(heat(t) if heat else 0.0)
        return vs, uv, ht

    vs, uv, ht = rings(0)
    fs = []

    def skin(o, flip):
        for i in range(n if closed else n - 1):
            for j in range(m):
                q = (o + i * m + j, o + i * m + (j + 1) % m, o + (i + 1) % n * m + (j + 1) % m, o + (i + 1) % n * m + j)
                fs.append(q[::-1] if flip else q)

    skin(0, False)
    if wall:
        a, b, c = rings(-wall)
        o = len(vs)
        vs, uv, ht = vs + a, uv + b, ht + c
        skin(o, True)
        if not closed:
            for e in (0, (n - 1) * m):
                fs += [(e + j, e + (j + 1) % m, o + e + (j + 1) % m, o + e + j) for j in range(m)]
    elif cap and not closed:
        fs += [tuple(range(m)), tuple(range((n - 1) * m, n * m))]
    return mesh(vs, fs, mat, uv, ht if heat else None, smooth, weld=False)


def loft(rings, mat, closed=True, cap=True, smooth=40):
    """a skin over cross sections with the same number of points"""
    m, n = len(rings[0]), len(rings)
    vs = [q for r in rings for q in r]
    fs = [(i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j) for i in range(n - 1) for j in range(m if closed else m - 1)]
    if cap and closed:
        fs += [tuple(range(m)), tuple(range((n - 1) * m, n * m))]
    return mesh(vs, fs, mat, None, None, smooth)


def cut(o, cutters, op='DIFFERENCE', own=True):
    """takes the cutters out of o (their faces keep the cutters' material when own)"""
    dg = bpy.context.evaluated_depsgraph_get
    cs = cutters if isinstance(cutters, (list, tuple)) else [cutters]
    for c in cs:
        m = o.modifiers.new('b', 'BOOLEAN')
        m.object, m.operation, m.solver = c, op, 'EXACT'
        if own:
            m.material_mode = 'TRANSFER'
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg()))
    o.modifiers.clear()
    o.data = me
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.radians(35)
    for c in cs:
        bpy.data.objects.remove(c)
    return o


def weld(ctr, axis, r, b=0.022, mat='weld', n=None):
    """a TIG bead (a stack of coins) round a pipe"""
    n = n or int(2 * pi * r / (b * 0.95))
    k = 8
    path = [(r * cos(2 * pi * i / (n * k)), r * sin(2 * pi * i / (n * k)), 0) for i in range(n * k)]
    o = sweep(path, lambda t: b * (0.80 + 0.32 * abs(sin(pi * n * t))), mat, seg=10, closed=True, smooth=60)
    return put(o, T(*ctr) @ V(axis).to_track_quat('Z', 'Y').to_matrix().to_4x4())


def bolt(r, at=(0, 0, 0), axis=(0, 0, 1), mat='steel', kind='socket', washer=True):
    """a bolt head standing on a face: socket (cap head), hex, button"""
    out = []
    if washer:
        out.append(cyl(r * 1.28, r * 0.16, mat, ch=r * 0.05, seg=36))
    z = r * 0.16 if washer else 0
    if kind == 'hex':
        out.append(plate([circle(r * 1.12, 6)], r * 0.8, mat, r * 0.08, z + r * 0.4))
        out.append(cyl(r * 0.94, r * 0.05, mat, z=z + r * 0.8, seg=36))
    else:
        h = r * (1.0 if kind == 'socket' else 0.6)
        out.append(lathe([(r * 0.52, z + h * 0.45), (r * 0.52, z + h), (r * 0.88, z + h), (r, z + h * 0.86), (r, z), (0, z)], mat, 36))
        out.append(plate([circle(r * 0.56, 24), circle(r * 0.50, 6)], h * 0.5, mat, 0, z + h * 0.70))
        out.append(cyl(r * 0.5, r * 0.02, 'hole', z=z + h * 0.42, seg=6))
    return put(out, T(*at) @ V(axis).to_track_quat('Z', 'Y').to_matrix().to_4x4())


def gear(r, teeth, w, mat, bore=0.2, helix=0.0, depth=None, z=0, k=None, face='steel_m'):
    """a gear round Z, w wide, helix = twist in degrees over its width"""
    d = depth or 2.1 * r / teeth
    tooth = [(-0.5, -1), (-0.31, -0.96), (-0.25, -0.7), (-0.17, -0.12), (-0.10, 0), (0.10, 0), (0.17, -0.12), (0.25, -0.7), (0.31, -0.96)]
    out = [(r + y * d, 2 * pi * (i + x) / teeth) for i in range(teeth) for x, y in tooth]
    n = len(out)
    k = k or (8 if helix else 1)
    ch = min(0.10 * d, w * 0.1)
    lev = [(-w / 2, -ch * 1.2, -0.5)] + [(-w / 2 + ch + (w - 2 * ch) * i / k, 0, i / k - 0.5) for i in range(k + 1)] + [(w / 2, -ch * 1.2, 0.5)]
    vs = [((rr + dr) * cos(a + math.radians(helix) * tw), (rr + dr) * sin(a + math.radians(helix) * tw), zz) for zz, dr, tw in lev for rr, a in out]
    fs = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(len(lev) - 1) for j in range(n)]
    g = mesh(vs, fs, mat, smooth=30)
    rim = r - d * 1.02
    web = max(bore + (rim - bore) * 0.30, bore * 1.25)
    e = w * 0.16
    side = [(rim * 1.02, -w / 2 + ch * 0.4), (rim * 0.86, -w / 2), (rim * 0.83, -w / 2 + e), (web * 1.05, -w / 2 + e), (web, -w / 2), (bore, -w / 2), (bore, w / 2), (web, w / 2), (web * 1.05, w / 2 - e), (rim * 0.83, w / 2 - e), (rim * 0.86, w / 2), (rim * 1.02, w / 2 - ch * 0.4)]
    return put([g, lathe(side, face, 96)], T(0, 0, z))


def coil_spring(R0, wire, turns, h, mat, dead=0.9, seg=20, top=None):
    """a spring standing on z = 0 with closed, ground ends"""
    n = int(turns * 48)
    p = []
    for i in range(n + 1):
        t = i / n * turns
        a = dead
        lo = min(t, a) * wire * 2.02
        hi = min(turns - t, a) * wire * 2.02
        mid = (h - 2 * a * wire * 2.02 - 2 * wire) * min(max((t - a) / (turns - 2 * a), 0), 1)
        rr = R0 + ((top or R0) - R0) * i / n
        p.append((rr * cos(2 * pi * t), rr * sin(2 * pi * t), wire + lo + mid + (a * wire * 2.02 - hi)))
    return sweep(p, wire, mat, seg=seg)


def fitting(r, at, axis, col='ano_blue', nut='ano_red', tail=None):
    """an AN hose end: a coloured hex nut, a collar, a second hex"""
    out = [cyl(r * 0.82, r * 0.5, col, ch=r * 0.06, seg=40), plate([circle(r * 1.18, 6)], r * 0.75, nut, r * 0.07, r * 0.85),
           cyl(r * 0.92, r * 0.35, col, z=r * 1.2, ch=r * 0.06, seg=40), plate([circle(r * 1.08, 6)], r * 0.6, col, r * 0.07, r * 1.85),
           cyl(r * 0.98, r * 0.9, col, z=r * 2.1, ch=r * 0.12, seg=40)]
    return put(out, T(*at) @ V(axis).to_track_quat('Z', 'Y').to_matrix().to_4x4())


def clamp(r, at, axis, w=0.09, mat='steel_m', a=0):
    """a worm hose clamp"""
    out = [cyl(r + 0.012, w, mat, hole=r - 0.01, z=-w / 2, seg=80, ch=0.004)]
    s = [box(0.17, 0.06, w * 1.12, mat, 0.012, (0, r + 0.035, 0)), put(cyl(w * 0.36, 0.05, 'steel', seg=6, ch=0.004), T(0.085, r + 0.045, 0) @ R('Y', 90))]
    out += s
    return put(out, T(*at) @ V(axis).to_track_quat('Z', 'Y').to_matrix().to_4x4() @ R('Z', a))


# ---------------------------------------------------------------- materials
# colour, metal, rough, then: grain (size, strength) = cast skin; turned = lathe rings; brush = milled lines; coat; spec; wear
ALU = (0.80, 0.81, 0.83)
SPEC = {
    'cast': dict(c=(0.58, 0.59, 0.61), r=0.42, grain=(70, 0.35)),
    'cast_bright': dict(c=(0.78, 0.79, 0.80), r=0.36, grain=(80, 0.22)),
    'cast_dark': dict(c=(0.20, 0.205, 0.215), r=0.42, grain=(70, 0.35)),
    'iron': dict(c=(0.23, 0.205, 0.19), r=0.48, grain=(55, 0.55)),
    'alu': dict(c=ALU, r=0.26, brush=(1, 0.10)),
    'alu_t': dict(c=ALU, r=0.24, turned=(90, 0.10), an=0.55),
    'polish': dict(c=(0.88, 0.88, 0.90), r=0.07),
    'steel': dict(c=(0.56, 0.57, 0.60), r=0.24),
    'steel_m': dict(c=(0.62, 0.63, 0.66), r=0.27, turned=(70, 0.08), an=0.5),
    'steel_d': dict(c=(0.24, 0.25, 0.27), r=0.30, turned=(70, 0.08), an=0.4),
    'disc': dict(c=(0.60, 0.61, 0.63), r=0.25, turned=(60, 0.16), an=0.75),
    'ceramic': dict(c=(0.16, 0.165, 0.17), r=0.33, grain=(26, 0.25), blotch=0.5),
    'black_m': dict(c=(0.045, 0.047, 0.052), r=0.34, m=0.85, grain=(120, 0.10)),
    'black': dict(c=(0.022, 0.023, 0.026), r=0.38, m=0.0, spec=0.6, grain=(130, 0.16)),
    'black_g': dict(c=(0.012, 0.012, 0.014), r=0.12, m=0.0, coat=1.0),
    'plastic': dict(c=(0.028, 0.029, 0.032), r=0.42, m=0.0, spec=0.5),
    'rubber': dict(c=(0.020, 0.020, 0.021), r=0.58, m=0.0, spec=0.42, grain=(60, 0.06)),
    'hole': dict(c=(0.004, 0.004, 0.004), r=0.8, m=0.0, spec=0.1),
    'inside': dict(c=(0.03, 0.03, 0.032), r=0.55, m=0.5),
    'gun': dict(c=(0.13, 0.135, 0.15), r=0.28),
    'bronze': dict(c=(0.46, 0.27, 0.115), r=0.30, coat=0.35, grain=(150, 0.05)),
    'brass': dict(c=(0.80, 0.56, 0.20), r=0.22),
    'copper': dict(c=(0.86, 0.44, 0.26), r=0.25),
    'ano_red': dict(c=(0.62, 0.012, 0.018), r=0.24, coat=0.3),
    'ano_blue': dict(c=(0.012, 0.09, 0.66), r=0.24, coat=0.3),
    'ano_gold': dict(c=(0.86, 0.50, 0.08), r=0.24, coat=0.2),
    'ano_purple': dict(c=(0.26, 0.022, 0.52), r=0.24, coat=0.3),
    'ano_teal': dict(c=(0.01, 0.36, 0.42), r=0.24, coat=0.3),
    'ano_orange': dict(c=(0.85, 0.20, 0.015), r=0.24, coat=0.3),
    'red_paint': dict(c=(0.52, 0.008, 0.010), r=0.26, m=0.0, coat=1.0, spec=0.6),
    'yellow_paint': dict(c=(0.80, 0.42, 0.01), r=0.26, m=0.0, coat=1.0, spec=0.6),
    'white_paint': dict(c=(0.80, 0.80, 0.79), r=0.30, m=0.0, coat=0.8),
    'blue_paint': dict(c=(0.004, 0.055, 0.42), r=0.18, m=0.25, coat=1.0),
    'spring_red': dict(c=(0.55, 0.012, 0.012), r=0.28, m=0.0, coat=0.8),
    'spring_blue': dict(c=(0.008, 0.10, 0.55), r=0.28, m=0.0, coat=0.8),
    'spring_yellow': dict(c=(0.82, 0.46, 0.01), r=0.28, m=0.0, coat=0.8),
    'silicone_blue': dict(c=(0.006, 0.05, 0.36), r=0.36, m=0.0, spec=0.5, coat=0.25),
    'silicone_red': dict(c=(0.42, 0.008, 0.008), r=0.36, m=0.0, spec=0.5, coat=0.25),
    'white_pl': dict(c=(0.72, 0.72, 0.70), r=0.4, m=0.0),
    'red_pl': dict(c=(0.55, 0.012, 0.012), r=0.32, m=0.0, spec=0.5, coat=0.3),
    'green_pl': dict(c=(0.03, 0.30, 0.06), r=0.35, m=0.0),
    'yellow_pl': dict(c=(0.80, 0.45, 0.02), r=0.35, m=0.0),
    'blue_pl': dict(c=(0.02, 0.10, 0.50), r=0.35, m=0.0),
    'grey_pl': dict(c=(0.20, 0.21, 0.22), r=0.4, m=0.0),
    'ceramic_w': dict(c=(0.86, 0.86, 0.84), r=0.10, m=0.0, coat=1.0),
    'gauze': dict(c=(0.50, 0.010, 0.012), r=0.62, m=0.0, spec=0.3),
    'weld': dict(c=(0.62, 0.60, 0.58), r=0.24),
    'gasket': dict(c=(0.10, 0.10, 0.11), r=0.5, m=0.3),
    'suede': dict(c=(0.030, 0.030, 0.033), r=0.95, m=0.0, spec=0.15, grain=(90, 0.35), sheen=0.6),
    'suede_red': dict(c=(0.42, 0.012, 0.014), r=0.95, m=0.0, spec=0.15, grain=(90, 0.35), sheen=0.5),
    'pad': dict(c=(0.10, 0.075, 0.06), r=0.8, m=0.0, grain=(40, 0.6)),
    'friction': dict(c=(0.42, 0.24, 0.12), r=0.55, m=0.35, grain=(50, 0.5)),
    'glass': dict(c=(0.02, 0.02, 0.025), r=0.02, m=0.0, coat=1.0),
}
MATS = {}
BEV = 0.012


def M(name):
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    MATS[name] = m
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    i, link = b.inputs, nt.links.new

    def node(kind, **kw):
        n = nt.nodes.new(kind)
        for k, v in kw.items():
            setattr(n, k, v)
        return n

    co = node('ShaderNodeTexCoord')
    bev = node('ShaderNodeBevel', samples=6)
    bev.inputs['Radius'].default_value = BEV
    nor = bev.outputs[0]

    def bump(h, strength, dist=0.01):
        nonlocal nor
        n = node('ShaderNodeBump')
        n.inputs['Strength'].default_value = strength
        n.inputs['Distance'].default_value = dist
        link(h, n.inputs['Height'])
        link(nor, n.inputs['Normal'])
        nor = n.outputs[0]

    def noise(scale, detail=3, vec=None):
        n = node('ShaderNodeTexNoise')
        n.inputs['Scale'].default_value = scale
        n.inputs['Detail'].default_value = detail
        link(vec or co.outputs['Object'], n.inputs['Vector'])
        return n.outputs['Fac']

    def ramp(fac, stops, mode='LINEAR'):
        n = node('ShaderNodeValToRGB')
        e = n.color_ramp.elements
        n.color_ramp.interpolation = mode
        while len(e) < len(stops):
            e.new(0.5)
        for x, (p, c) in zip(e, stops):
            x.position, x.color = p, (*c, 1)
        link(fac, n.inputs[0])
        return n.outputs[0]

    def vary(base, lo, hi, scale):
        n = node('ShaderNodeMapRange')
        n.inputs['From Min'].default_value, n.inputs['From Max'].default_value = 0.3, 0.7
        n.inputs['To Min'].default_value, n.inputs['To Max'].default_value = base * lo, base * hi
        link(noise(scale, 5), n.inputs['Value'])
        link(n.outputs[0], i['Roughness'])

    if name in ('ti_heat', 'ss_heat'):  # titanium burnt by the 'heat' of each point: straw, purple, blue
        at = node('ShaderNodeAttribute', attribute_name='heat')
        add_ = node('ShaderNodeMath', operation='MULTIPLY_ADD')
        link(noise(5, 3), add_.inputs[0])
        add_.inputs[1].default_value = 0.10
        ad = node('ShaderNodeMath', operation='SUBTRACT')
        link(at.outputs['Fac'], ad.inputs[0])
        ad.inputs[1].default_value = 0.05
        link(ad.outputs[0], add_.inputs[2])
        raw = (0.62, 0.59, 0.56) if name == 'ti_heat' else (0.72, 0.71, 0.70)
        link(ramp(add_.outputs[0], [(0.05, raw), (0.25, (0.78, 0.55, 0.24)), (0.42, (0.62, 0.22, 0.16)), (0.55, (0.32, 0.06, 0.36)), (0.70, (0.03, 0.09, 0.62)), (0.86, (0.06, 0.34, 0.72)), (1.0, (0.42, 0.58, 0.64))]), i['Base Color'])
        i['Metallic'].default_value = 1
        vary(0.20, 0.7, 1.35, 7)
    elif name == 'braid':  # steel braided hose
        uv = node('ShaderNodeMapping')
        link(co.outputs['UV'], uv.inputs[0])
        uv.inputs['Scale'].default_value = (12, 12, 1)
        wx = []
        for a in (45, -45):
            mp = node('ShaderNodeMapping')
            link(uv.outputs[0], mp.inputs[0])
            mp.inputs['Rotation'].default_value = (0, 0, math.radians(a))
            w = node('ShaderNodeTexWave')
            w.inputs['Scale'].default_value = 0.45
            link(mp.outputs[0], w.inputs[0])
            wx.append(w.outputs['Fac'])
        mx = node('ShaderNodeMath', operation='MULTIPLY')
        link(wx[0], mx.inputs[0])
        link(wx[1], mx.inputs[1])
        link(ramp(mx.outputs[0], [(0.0, (0.10, 0.10, 0.11)), (0.45, (0.70, 0.71, 0.73))]), i['Base Color'])
        i['Metallic'].default_value = 1
        i['Roughness'].default_value = 0.26
        bump(mx.outputs[0], 0.9, 0.02)
    elif name in ('carbon', 'carbon_f'):  # twill weave under clear coat
        im = twill()
        mp = node('ShaderNodeMapping')
        link(co.outputs['Object'], mp.inputs[0])
        k = 2.1 if name == 'carbon' else 3.4
        mp.inputs['Scale'].default_value = (k, k, k)
        t = node('ShaderNodeTexImage', image=im, projection='BOX', projection_blend=0.1)
        link(mp.outputs[0], t.inputs[0])
        link(t.outputs[0], i['Base Color'])
        i['Metallic'].default_value = 0.55
        i['Roughness'].default_value = 0.30
        i['Clearcoat'].default_value = 1
        i['Clearcoat Roughness'].default_value = 0.03
    else:
        s = SPEC[name]
        c = s['c']
        i['Metallic'].default_value = s.get('m', 1.0)
        i['Specular'].default_value = s.get('spec', 0.5)
        i['Clearcoat'].default_value = s.get('coat', 0)
        i['Clearcoat Roughness'].default_value = 0.05
        i['Sheen'].default_value = s.get('sheen', 0)
        i['Base Color'].default_value = (*c, 1)
        k = 0.30 if s.get('blotch') is None else s['blotch']
        if s.get('m', 1) > 0.5 and name not in ('polish',):
            lo, hi = 1 - k * 0.6, 1 + k * 0.35
            link(ramp(noise(2.6 if not s.get('blotch') else 14, 6), [(0.3, [min(1, v * lo) for v in c]), (0.7, [min(1, v * hi) for v in c])]), i['Base Color'])
        vary(s['r'], 0.75, 1.3, 9)
        if 'grain' in s:
            bump(noise(s['grain'][0], 3), s['grain'][1], 0.012)
        if 'turned' in s:
            w = node('ShaderNodeTexWave', wave_type='RINGS', rings_direction='Z')
            w.inputs['Scale'].default_value = s['turned'][0] / 6
            w.inputs['Distortion'].default_value = 0.4
            link(co.outputs['Object'], w.inputs[0])
            bump(w.outputs['Fac'], s['turned'][1], 0.006)
            i['Anisotropic'].default_value = s.get('an', 0.5)
            tg = node('ShaderNodeTangent', direction_type='RADIAL', axis='Z')
            link(tg.outputs[0], i['Tangent'])
        if 'brush' in s:
            mp = node('ShaderNodeMapping')
            link(co.outputs['Object'], mp.inputs[0])
            mp.inputs['Scale'].default_value = (2, 70, 70)
            bump(noise(1.6, 2, mp.outputs[0]), s['brush'][1], 0.01)
    link(nor, i['Normal'])
    return m


def glow(name, col, strength):
    if name not in MATS:
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
        b.inputs['Base Color'].default_value = (*col, 1)
        b.inputs['Emission'].default_value = (*col, 1)
        b.inputs['Emission Strength'].default_value = strength
        MATS[name] = m
    return name


def twill():
    """one tile of 2 x 2 twill, 8 tows each way"""
    n, k = 512, 8
    y, x = np.mgrid[0:n, 0:n] / n * k
    warp = (np.floor(x) + np.floor(y)) % 4 < 2
    fx, fy = x % 1, y % 1
    # each tow is a round bundle: bright along its ridge, dark at its edges, fine threads along it
    across = np.where(warp, fx, fy)
    along = np.where(warp, fy, fx)
    ph = np.where(warp, (np.floor(y) + np.floor(x)) % 4, (np.floor(x) + np.floor(y)) % 4 - 2)
    s = 0.35 + 0.65 * np.sin(np.pi * np.clip(across, 0, 1)) ** 0.6
    s *= 0.6 + 0.4 * np.sin(np.pi * (ph + along) / 2)
    s *= 0.92 + 0.08 * np.sin(across * 40)
    v = np.where(warp, 0.030 + 0.20 * s, 0.012 + 0.065 * s)
    px = np.dstack([v, v * 1.02, v * 1.08, np.ones_like(v)]).astype(np.float32)
    im = bpy.data.images.new('twill', n, n, float_buffer=True)
    im.pixels.foreach_set(px.ravel())
    return im


# ---------------------------------------------------------------- the studio
def studio(view):
    az, el = math.radians(view.get('az', -30)), math.radians(view.get('el', 14))
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    pts = []
    for o in sc.objects:
        if o.type == 'MESH' and not o.hide_render:
            me = o.evaluated_get(dg).data
            a = np.empty(len(me.vertices) * 3)
            me.vertices.foreach_get('co', a)
            a = a.reshape(-1, 3)[::max(1, len(me.vertices) // 6000)]
            w = np.array(o.matrix_world)
            pts.append(a @ w[:3, :3].T + w[:3, 3])
    P = np.vstack(pts)
    lo, hi = P.min(0), P.max(0)
    c = V((lo + hi) / 2)
    size = float(np.linalg.norm(hi - lo)) / 2.6
    d = V((sin(az) * cos(el), -cos(az) * cos(el), sin(el)))
    flat = V((sin(az), -cos(az), 0))
    s = V((cos(az), sin(az), 0))
    Z = V((0, 0, 1))
    if view.get('floor', True):
        bpy.ops.mesh.primitive_plane_add(size=60, location=(c.x, c.y, lo[2] - 0.002))
        bpy.context.object.is_shadow_catcher = True

    def lamp(v, wide, tall, watts, col=(1, 1, 1)):
        l = bpy.data.lights.new('a', 'AREA')
        l.shape, l.size, l.size_y, l.color = 'RECTANGLE', wide * size, tall * size, col
        l.energy = watts * size * size
        o = bpy.data.objects.new('a', l)
        sc.collection.objects.link(o)
        o.location = c + v * size
        o.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler()

    k = view.get('key', 1.0)
    lamp(Z * 3.3 - flat * 0.9 - s * 0.4, 4.2, 1.7, 210 * k)  # the long box above
    lamp(-s * 3.0 + flat * 2.4 + Z * 1.9, 1.5, 2.6, 130 * k)  # key, camera left
    lamp(s * 3.6 + flat * 1.0 + Z * 0.7, 0.45, 3.6, 95 * k)  # strip, camera right
    lamp(-flat * 3.0 + s * 2.4 + Z * 1.5, 0.9, 2.8, 230, (1, 0.84, 0.64))  # behind: warm, cool
    lamp(-flat * 3.0 - s * 2.4 + Z * 1.5, 0.9, 2.8, 230, (0.66, 0.83, 1))
    lamp(flat * 3.6 - Z * 0.3 + s * 0.8, 2.6, 0.5, 26 * k)  # low, so the front's underside reads
    w = bpy.data.worlds.get('w') or bpy.data.worlds.new('w')
    sc.world = w
    w.use_nodes = True
    nt = w.node_tree
    nt.nodes.clear()
    co, sep, rp = nt.nodes.new('ShaderNodeTexCoord'), nt.nodes.new('ShaderNodeSeparateXYZ'), nt.nodes.new('ShaderNodeValToRGB')
    mr = nt.nodes.new('ShaderNodeMapRange')
    mr.inputs['From Min'].default_value = -1
    bg, out = nt.nodes.new('ShaderNodeBackground'), nt.nodes.new('ShaderNodeOutputWorld')
    e = rp.color_ramp.elements
    e.new(0.5), e.new(0.5), e.new(0.5)
    for x, (p, v) in zip(e, ((0.0, 0.10), (0.44, 0.16), (0.50, 0.03), (0.62, 0.22), (1.0, 0.60))):
        x.position, x.color = p, (v * 0.94, v, v * 1.08, 1)
    nt.links.new(co.outputs['Generated'], sep.inputs[0])
    nt.links.new(sep.outputs[2], mr.inputs['Value'])
    nt.links.new(mr.outputs[0], rp.inputs[0])
    nt.links.new(rp.outputs[0], bg.inputs[0])
    nt.links.new(bg.outputs[0], out.inputs[0])
    bg.inputs[1].default_value = view.get('room', 0.55)
    cd = bpy.data.cameras.new('c')
    cd.lens, cd.sensor_width = 85, 36
    cam = bpy.data.objects.new('c', cd)
    sc.collection.objects.link(cam)
    sc.camera = cam
    rot = d.to_track_quat('Z', 'Y').to_matrix().to_4x4() @ R('Z', view.get('roll', 0))
    inv = np.array(rot.inverted())[:3, :3]
    Q = (P - np.array(c)) @ inv.T  # camera axes: x right, y up, z to the camera
    tx = ty = 0.0
    dist = 8.0
    for _ in range(12):
        dep = dist - Q[:, 2]
        x, y = (Q[:, 0] - tx) / dep, (Q[:, 1] - ty) / dep
        tx += (x.min() + x.max()) / 2 * dist
        ty += (y.min() + y.max()) / 2 * dist
        half = max(x.max() - x.min(), y.max() - y.min()) / 2
        dist *= half / (0.5 * 36 / 85 * 0.90)
    cam.matrix_world = T(*(c + rot.to_3x3() @ V((tx, ty, dist)))) @ rot
    sc.view_settings.exposure = view.get('exp', 0)


def setup(res, samples):
    r = sc.render
    r.engine = 'CYCLES'
    r.film_transparent = True
    r.resolution_x = r.resolution_y = res
    r.image_settings.file_format, r.image_settings.color_mode = 'PNG', 'RGBA'
    p = bpy.context.preferences.addons['cycles'].preferences
    for kind in ('OPTIX', 'CUDA'):
        try:
            p.compute_device_type = kind
            p.get_devices()
            for dev in p.devices:
                dev.use = dev.type == kind
            sc.cycles.device = 'GPU'
            break
        except Exception as e:
            print(e)
    cy = sc.cycles
    cy.samples, cy.use_denoising, cy.max_bounces = samples, True, 8
    sc.view_settings.view_transform, sc.view_settings.look = 'Filmic', 'High Contrast'


# ---------------------------------------------------------------- the parts
def impeller(rh, rt, ro, h, n, mat, wrap=70, split=True, tip=0.10, zsh=None):
    """a compressor wheel round Z: nose at z = h, open side up"""
    hub = [(0, h), (rh * 0.9, h)] + [(rh + (ro - rh) * (1 - cos(t * pi / 2 / 14)), h * 0.95 * (1 - sin(t * pi / 2 / 14))) for t in range(15)] + [(ro, -0.03), (0, -0.03)]
    lathe(hub, mat, 96)
    out = []
    for kind in range(2 if split else 1):
        vs, fs = [], []
        a, b = (0.0, 1.0) if kind == 0 else (0.38, 1.0)
        nu, nv = 18, 6
        for i in range(nu + 1):
            s_ = a + (b - a) * i / nu
            f = s_ * pi / 2
            hr, hz = rh + (ro - rh) * (1 - cos(f)), h * 0.95 * (1 - sin(f))
            sr, sz = rt + (ro - rt) * (1 - cos(f)) ** 1.3, tip + (h * 0.90 - tip) * (1 - sin(f)) ** 1.1
            ph = math.radians(wrap) * (1 - s_) ** 1.7 - math.radians(24) * s_ ** 2
            for j in range(nv + 1):
                q = j / nv
                r, z = hr * 0.98 + (sr - hr * 0.98) * q, hz + (sz - hz) * q
                aa = ph + math.radians(14) * q * (1 - s_)
                vs.append((r * cos(aa), r * sin(aa), z))
        for i in range(nu):
            for j in range(nv):
                k = i * (nv + 1) + j
                fs.append((k, k + 1, k + nv + 2, k + nv + 1))
        o = mesh(vs, fs, mat, smooth=60)
        m = o.modifiers.new('s', 'SOLIDIFY')
        m.thickness, m.offset = 0.012 * ro / 0.45, 0
        out += ring_of(o, n, 0 if kind == 0 else 180 / n)
    return out


def scroll(r0, s0, s1, mat, a0=0, turn=350, out=0.6, z=0, side=1, wall=0.0, heat=None):
    """a volute: a growing pipe wound round Z, leaving straight; gives the end point and its direction"""
    p, rr = [], []
    n = 90
    for i in range(n + 1):
        t = i / n
        a = math.radians(a0 + side * turn * t)
        s_ = s0 + (s1 - s0) * t
        p.append(V(((r0 + s_) * cos(a), (r0 + s_) * sin(a), z)))
        rr.append(s_)
    d = V((-sin(a) * side, cos(a) * side, 0))
    d = (d + V((cos(a), sin(a), 0)) * 0.08).normalized()
    end = p[-1] + d * out
    p.append(p[-1] + d * out * 0.5)
    p.append(end)
    rr += [s1, s1]
    L = [0]
    for a_, b_ in zip(p, p[1:]):
        L.append(L[-1] + (b_ - a_).length)

    def rad(t):
        return float(np.interp(t * L[-1], L, rr))
    sweep(p, rad, mat, seg=48)
    return end, d


def pipe_end(end, d, r, mat='alu_t', long=0.16, bore='inside'):
    """a machined, beaded pipe end"""
    o = lathe([(r * 0.86, 0), (r * 1.02, 0), (r * 1.02, long * 0.55), (r * 1.07, long * 0.68), (r * 1.07, long * 0.76), (r * 1.02, long * 0.88), (r * 1.0, long), (r * 0.88, long)], mat, 96, closed=True)
    q = cyl(r * 0.87, long * 0.1, bore, z=long * 0.25)
    put([o, q], T(*end) @ d.to_track_quat('Z', 'Y').to_matrix().to_4x4())


def turbo(big=False, sleeve='ano_blue', cover='cast_bright', fin=6):
    """round Z, the air mouth at +Z"""
    k0 = len(sc.objects)
    before = set(sc.objects)
    # compressor cover
    e, d = scroll(0.60, 0.10, 0.265, cover, a0=100, turn=345, out=0.62, side=-1)
    pipe_end(e, d, 0.262)
    top = 0.86 if big else 0.74
    ri = 0.54 if big else 0.44
    lathe([(ri - 0.05, top), (ri, top), (ri + 0.012, top - 0.02), (ri + 0.012, top - 0.09), (ri - 0.015, top - 0.11), (ri - 0.015, 0.30), (ri + 0.06, 0.20), (0.80, 0.10), (0.88, -0.10), (0.92, -0.16), (0.92, -0.27), (0.4, -0.27)], cover, 160)
    lathe([(ri + 0.013, top - 0.10), (ri + 0.013, top), (ri - 0.012, top + 0.012), (ri - 0.05, top), (ri - 0.09, top - 0.20), (ri - 0.10, 0.32), (0.34, 0.20)], 'alu_t', 160)
    # ported shroud ring with its struts
    lathe([(0.375, 0.20), (0.375, top - 0.24), (0.355, top - 0.22), (0.335, top - 0.25), (0.33, 0.20)], 'alu_t', 128)
    ring_of(put(box(0.10, 0.03, 0.30, 'alu', 0.008), T(0.40, 0, 0.28)), 5)
    g = impeller(0.085, 0.322, 0.46, 0.44, fin, 'polish', wrap=62)
    lathe([(0, 0.545), (0.035, 0.54), (0.055, 0.50), (0.06, 0.44)], 'steel_m', 48)
    put(plate([circle(0.075, 6)], 0.07, 'ano_red' if big else 'steel', 0.008), T(0, 0, 0.47))
    # bolt ring
    for i in range(8):
        a = math.radians(45 * i + 12)
        x, y = 0.86 * cos(a), 0.86 * sin(a)
        put(cyl(0.075, 0.18, cover, z=-0.26, ch=0.01, seg=40), T(x, y, 0))
        bolt(0.042, (x, y, -0.08), mat='steel')
    lathe([(0.3, -0.27), (0.90, -0.27), (0.93, -0.29), (0.93, -0.33), (0.90, -0.35), (0.40, -0.40), (0.3, -0.40)], 'steel_m', 128)
    # the middle: bearing housing with its oil and water ports
    lathe([(0.55, -0.40), (0.40, -0.44), (0.29, -0.52), (0.27, -0.70), (0.34, -0.80), (0.56, -0.84), (0.58, -0.90)], 'iron', 96)
    put(box(0.34, 0.30, 0.26, 'iron', 0.03), T(0, 0.28, -0.62))
    put(plate([rrect(0.40, 0.24, 0.05)], 0.06, 'alu', 0.008), T(0, 0.45, -0.62) @ R('X', 90))
    fitting(0.075, (0, 0.46, -0.62), (0, 1, 0), 'ano_blue', 'ano_red')
    for q in (-0.14, 0.14):
        bolt(0.032, (q, 0.48, -0.62), (0, 1, 0))
    fitting(0.07, (0.27, 0.02, -0.62), (1, 0, 0), 'ano_blue', 'ano_blue')
    fitting(0.07, (-0.27, 0.02, -0.62), (-1, 0, 0), 'ano_blue', 'ano_blue')
    # V-band
    lathe([(0.62, -0.83), (0.66, -0.86), (0.66, -0.94), (0.62, -0.97)], 'steel', 128)
    put(box(0.20, 0.10, 0.14, 'steel', 0.02), T(-0.50, 0.47, -0.90) @ R('Z', 45))
    # turbine housing
    e, d = scroll(0.42, 0.13, 0.29, 'iron', a0=60, turn=330, out=0.42, z=-1.18, side=1)
    lathe([(0.58, -0.92), (0.62, -1.0), (0.60, -1.10), (0.55, -1.36), (0.46, -1.45), (0.46, -1.62), (0.50, -1.65), (0.50, -1.72), (0.40, -1.72), (0.38, -1.4)], 'iron', 128)
    q = d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    fl = plate([rrect(0.78, 0.66, 0.07), rrect(0.44, 0.36, 0.09)], 0.10, 'iron', 0.012)
    put(fl, T(*e) @ q @ R('Z', 90))
    for x in (-1, 1):
        for y in (-1, 1):
            put(cyl(0.045, 0.102, 'hole', z=-0.05, seg=24), T(*e) @ q @ R('Z', 90) @ T(x * 0.31, y * 0.25, 0.002))
    return [o for o in sc.objects if o not in before]


def p_turbo():
    put(turbo(), R('X', 90))
    return dict(az=-38, el=16)


def rim(R0=1.0, w=0.42, spokes=10, face='bronze', lip='alu_t', barrel='gun', pairs=True, nuts='steel', dish=0.16, thick=0.11, sw=0.085, cap=None):
    """a forged wheel round Z, its face at +Z"""
    b = set(sc.objects)
    lathe([(R0 * 1.0, w), (R0 * 1.0, w - 0.035), (R0 * 0.965, w - 0.045), (R0 * 0.955, w - 0.14), (R0 * 0.90, w - 0.20), (R0 * 0.88, w - 0.40), (R0 * 0.93, -w + 0.12), (R0 * 0.94, -w + 0.04), (R0, -w + 0.03), (R0, -w)], barrel, 200)
    lathe([(R0 * 1.0, w - 0.035), (R0 * 1.0, w), (R0 * 0.985, w + 0.008), (R0 * 0.965, w), (R0 * 0.945, w - 0.05), (R0 * 0.915, w - 0.085), (R0 * 0.885, w - 0.095)], lip, 200)
    lathe([(R0 * 0.885, w - 0.095), (R0 * 0.86, w - 0.13), (R0 * 0.845, w - 0.22), (R0 * 0.85, -w)], barrel, 200)
    zr, zh = w - 0.135, w - 0.135 - dish
    for i in range(spokes):
        a = 360 / spokes * i
        off = 0
        if pairs:
            a = 360 / (spokes / 2) * (i // 2) + (1 if i % 2 else -1) * 360 / spokes * 0.36
            off = (1 if i % 2 else -1)
        rings = []
        for k in range(15):
            t = k / 14
            r = 0.17 * R0 + t * 0.71 * R0
            zz = zh + (zr - zh) * t ** 1.8 + 0.035 * sin(pi * t)
            ww = sw * (1.02 - 0.42 * sin(pi * min(1, t * 1.02)) ** 0.8 + 0.45 * t ** 7)
            th = thick * (1.25 - 0.45 * t)
            skew = -off * 0.055 * R0 * (1 - t) ** 1.5
            sec = [(-ww * 0.72, 0), (-ww * 0.45, 0.004), (0, 0.010), (ww * 0.45, 0.004), (ww * 0.72, 0), (ww, -th * 0.35), (ww * 1.02, -th), (0, -th * 1.05), (-ww * 1.02, -th), (-ww, -th * 0.35)]
            rings.append([(r, y + skew, zz + z) for y, z in sec])
        put(loft(rings, face, smooth=32), R('Z', a))
    lathe([(0, zh + 0.012), (0.10, zh + 0.012), (0.115, zh + 0.0), (0.12, zh - 0.02), (0.135, zh + 0.012), (0.255, zh + 0.006), (0.285, zh - 0.03), (0.29, zh - 0.17), (0, zh - 0.17)], face, 96)
    lathe([(0, zh + 0.045), (0.085, zh + 0.040), (0.105, zh + 0.022), (0.112, zh - 0.02)], cap or face, 64)
    for i in range(5):
        a = math.radians(72 * i + 18)
        x, y = 0.198 * cos(a), 0.198 * sin(a)
        put(lathe([(0.044, zh + 0.012), (0.036, zh + 0.0115), (0.034, zh - 0.05), (0, zh - 0.05)], 'hole', 32), T(x, y, 0.001))
        put([plate([circle(0.026, 6)], 0.07, nuts, 0.004, zh + 0.0), cyl(0.020, 0.012, nuts, z=zh + 0.034, ch=0.004, seg=24)], T(x, y, 0))
    put([cyl(0.013, 0.09, 'steel', seg=20), cyl(0.018, 0.035, 'black_g', z=0.07, seg=20)], T(0.885 * R0 * cos(0.3), 0.885 * R0 * sin(0.3), w - 0.16) @ R('Y', -25))
    return [o for o in sc.objects if o not in b]


def p_forged():
    put(rim(), R('X', 90))
    return dict(az=-40, el=9)


def disc(R0=1.0, bell=0.42, mat='disc', t=0.10, hat='black_m', rows=4, n=12, bob='steel'):
    """a drilled, vented, two-piece brake disc round Z"""
    b = set(sc.objects)
    holes = []
    for i in range(n):
        for j in range(rows):
            r = bell + 0.10 + (R0 - bell - 0.17) * j / (rows - 1)
            a = 2 * pi / n * (i + 0.16 * j + (0.5 if j % 2 else 0) * 0.55)
            holes.append(circle(0.021, 16, r * cos(a), r * sin(a)))
    f = plate([circle(R0, 256), circle(bell, 160)] + holes, 0.045, mat, 0.005, smooth=30)
    put(f, T(0, 0, t))
    put(plate([circle(R0, 256), circle(bell, 160)] + holes, 0.045, mat, 0.005, smooth=30), T(0, 0, -t))
    ring_of(put(box((R0 - bell) * 0.92, 0.020, t * 2 - 0.045, 'iron', 0), T((R0 + bell) / 2, 0, 0) @ R('Z', 22)), 54)
    lathe([(bell * 0.36, 0.26), (bell * 0.80, 0.26), (bell * 0.88, 0.235), (bell * 0.93, 0.15), (bell * 1.0, 0.13), (bell * 1.10, 0.13), (bell * 1.10, 0.06), (bell * 0.86, 0.06), (bell * 0.80, 0.20), (bell * 0.36, 0.20)], hat, 160, closed=True)
    for i in range(10):
        a = math.radians(36 * i)
        put([cyl(0.040, 0.05, bob, z=0.12, ch=0.008, seg=32), cyl(0.020, 0.052, 'hole', z=0.12, seg=24)], T(bell * 1.06 * cos(a), bell * 1.06 * sin(a), 0))
    for i in range(5):
        a = math.radians(72 * i + 10)
        put(cyl(0.038, 0.004, 'hole', z=0.2595, seg=32), T(bell * 0.62 * cos(a), bell * 0.62 * sin(a), 0))
    return [o for o in sc.objects if o not in b]


def arc_plate(r0, r1, span, t, mat, bev=0.02, extra=None, n=40):
    a0, a1 = -span / 2, span / 2
    o = [(r1 * cos(math.radians(a0 + (a1 - a0) * i / n)), r1 * sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]
    o += [(r0 * cos(math.radians(a1 + (a0 - a1) * i / n)), r0 * sin(math.radians(a1 + (a0 - a1) * i / n))) for i in range(n + 1)]
    return plate([o] + (extra or []), t, mat, bev)


def caliper(col='red_paint', R0=1.0, span=74, pots=3, line=True):
    """a fixed caliper over the disc's rim, middle at +X"""
    b = set(sc.objects)
    for sg in (1, -1):
        # each half: a thick body with stepped ends
        put(arc_plate(0.60 * R0, 1.10 * R0, span, 0.17, col, 0.030), T(0, 0, sg * 0.255))
        put(arc_plate(0.66 * R0, 1.04 * R0, span * 0.80, 0.08, col, 0.025), T(0, 0, sg * 0.36))
        for i in range(pots):
            a = math.radians((i - (pots - 1) / 2) * span * 0.255)
            r = 0.84 * R0
            rr = 0.118 - 0.008 * i
            put(lathe([(rr + 0.02, 0.36), (rr + 0.012, 0.405), (rr * 0.86, 0.425), (rr * 0.80, 0.41), (rr * 0.5, 0.415), (0, 0.418)], col, 64), T(r * cos(a), r * sin(a), 0) @ S(1, 1, sg))
    for a in (-span * 0.44, -span * 0.16, span * 0.16, span * 0.44):
        put(box(0.13, 0.11 if abs(a) < span * 0.3 else 0.16, 0.50, col, 0.022), R('Z', a) @ T(1.075 * R0, 0, 0))
    for a in (-span * 0.44, span * 0.44):
        bolt(0.045, tuple(R('Z', a) @ V((1.0 * R0, 0, 0.342))), mat='steel')
        bolt(0.045, tuple(R('Z', a) @ V((0.72 * R0, 0, 0.342))), mat='steel')
    # pads and their steel backs, a pin
    for sg in (1, -1):
        put(arc_plate(0.66 * R0, 1.13 * R0, span * 0.62, 0.030, 'steel_d', 0.004), T(0, 0, sg * 0.162))
        put(arc_plate(0.68 * R0, 0.99 * R0, span * 0.60, 0.030, 'pad', 0.004), T(0, 0, sg * 0.138))
    for a in (-span * 0.10, span * 0.10):
        put(cyl(0.017, 0.52, 'steel', z=-0.26, seg=24), R('Z', a) @ T(1.115 * R0, 0, 0))
    if line:
        p = spline([R('Z', -span * 0.40) @ V((1.02, 0, 0.36)), R('Z', -span * 0.47) @ V((1.12, 0, 0.30)), R('Z', -span * 0.50) @ V((1.15, 0, 0)), R('Z', -span * 0.47) @ V((1.12, 0, -0.30)), R('Z', -span * 0.40) @ V((1.02, 0, -0.36))])
        sweep(p, 0.016, 'steel', seg=16)
    put([plate([circle(0.026, 6)], 0.05, 'steel', 0.004), cyl(0.015, 0.07, 'steel', z=0.02, seg=20)], R('Z', span * 0.45) @ T(1.15 * R0, 0, 0.26) @ R('Y', 90))
    return [o for o in sc.objects if o not in b]


def p_brake():
    d = disc()
    c = put(caliper(), R('Z', 28))
    put(d + c, R('X', 90))
    return dict(az=-34, el=8)


def connector(nx, ny, w, h, mat='black', pins=True, frame=None):
    """a plug socket facing +Z, middle at 0"""
    b = set(sc.objects)
    plate([rrect(w, h, 0.03), rrect(w - 0.05, h - 0.05, 0.02)], 0.20, frame or mat, 0.006, z=0.10)
    put(box(w - 0.04, h - 0.04, 0.02, 'plastic', 0), T(0, 0, 0.03))
    if pins:
        for i in range(nx):
            for j in range(ny):
                put(box(0.016, 0.016, 0.11, 'brass', 0.002), T((i - (nx - 1) / 2) * (w - 0.10) / nx, (j - (ny - 1) / 2) * (h - 0.08) / ny, 0.08))
    return [o for o in sc.objects if o not in b]


def ecu(lid='ano_blue', led=(0.1, 1.0, 0.25)):
    """an engine computer lying flat, its plugs at -Y"""
    plate([rrect(1.9, 1.35, 0.10)], 0.13, 'black_m', 0.014, z=0.065)
    plate([rrect(1.9, 1.35, 0.10)], 0.16, 'black_m', 0.014, z=0.215)
    # coloured lid with cooling fins cut in it
    plate([rrect(1.62, 1.02, 0.09)], 0.05, lid, 0.012, z=0.315, smooth=30)
    for i in range(11):
        x = -0.36 + i * 0.105
        plate([rrect(0.048, 0.86, 0.02, x, 0)], 0.075, lid, 0.010, z=0.375)
    plate([rrect(0.30, 0.86, 0.04, -0.60, 0)], 0.018, lid, 0.005, z=0.348)
    put(cyl(0.026, 0.03, glow('led%s' % (led,), led, 9), z=0.345, ch=0.008, seg=32), T(-0.60, 0.30, 0))
    put(cyl(0.036, 0.018, 'steel_m', hole=0.027, z=0.348, seg=32), T(-0.60, 0.30, 0))
    put(cyl(0.026, 0.03, glow('led_r', (1.0, 0.10, 0.03), 7), z=0.345, ch=0.008, seg=32), T(-0.60, 0.17, 0))
    put(cyl(0.036, 0.018, 'steel_m', hole=0.027, z=0.348, seg=32), T(-0.60, 0.17, 0))
    fitting(0.05, (-0.60, -0.22, 0.35), (0, 0, 1), 'brass', 'brass')
    for x in (-0.88, 0.88):
        for y in (-0.60, 0.60):
            bolt(0.034, (x, y, 0.295), mat='steel')
    # ears
    for x in (-1, 1):
        plate([lobes([(x * 0.93, 0.42, 0.10), (x * 1.06, 0.42, 0.09)]), circle(0.045, 24, x * 1.07, 0.42)], 0.05, 'black_m', 0.008, z=0.03)
        plate([lobes([(x * 0.93, -0.42, 0.10), (x * 1.06, -0.42, 0.09)]), circle(0.045, 24, x * 1.07, -0.42)], 0.05, 'black_m', 0.008, z=0.03)
    # sockets and the plugs in them with their looms
    for x, w, c in ((-0.46, 0.74, 'grey_pl'), (0.46, 0.74, 'black')):
        put(connector(12, 3, w, 0.24, c), T(x, -0.665, 0.15) @ R('X', 90))
    cols = ['red_pl', 'yellow_pl', 'blue_pl', 'green_pl', 'white_pl', 'plastic', 'ano_orange', 'red_pl']
    put([box(0.70, 0.20, 0.30, 'plastic', 0.03), box(0.62, 0.05, 0.10, 'yellow_pl', 0.012, (0, 0.11, 0))], T(0.46, -0.98, 0.15))
    for i in range(16):
        x = 0.18 + i % 8 * 0.08
        z = 0.10 if i < 8 else 0.20
        p = spline([(x, -1.06, z), (x + 0.02, -1.20, z + 0.02), (0.62 + (x - 0.46) * 0.35, -1.36, 0.14 + (z - 0.15) * 0.5), (0.95 + (x - 0.46) * 0.10, -1.45, 0.12 + (z - 0.15) * 0.5), (1.32, -1.40 + (x - 0.46) * 0.16, 0.10 + (z - 0.15) * 0.6)], 10)
        sweep(p, 0.026, cols[(i * 5) % 8], seg=12)


def p_ecu():
    ecu()
    return dict(az=-28, el=40, exp=0.35)


def bottle(col='blue_paint', L=1.75, r=0.36):
    """a nitrous bottle along X, its valve at +X"""
    b = set(sc.objects)
    n = 14
    dome = [(r * cos(pi / 2 * i / n) ** 0.85 if i < n else 0.115, L / 2 - 0.30 + 0.30 * sin(pi / 2 * i / n)) for i in range(n + 1)]
    dome = [(max(x, 0.115), z) for x, z in dome]
    lathe([(0, -L / 2), (r * 0.80, -L / 2), (r * 0.93, -L / 2 + 0.03), (r, -L / 2 + 0.11), (r, L / 2 - 0.30)] + dome + [(0.115, L / 2 + 0.05), (0, L / 2 + 0.05)], col, 160, smooth=50)
    z = L / 2 + 0.05
    cyl(0.10, 0.06, 'steel_m', z=z, ch=0.01, seg=48)
    plate([circle(0.10, 6)], 0.09, 'steel', 0.008, z=z + 0.10)
    cyl(0.072, 0.24, 'steel_m', z=z + 0.14, ch=0.01, seg=48)
    put(cyl(0.050, 0.20, 'steel_m', ch=0.01, seg=40), T(0, 0, z + 0.24) @ R('Y', 90))  # outlet
    put(cyl(0.040, 0.14, 'brass', ch=0.01, seg=40), T(0, 0, z + 0.24) @ R('Y', -90))
    cyl(0.030, 0.10, 'steel', z=z + 0.36, seg=32)
    # hand wheel
    lathe([(0.19 + 0.030 * cos(a), z + 0.46 + 0.030 * sin(a)) for a in [2 * pi * i / 16 for i in range(16)]], 'black', 64, closed=True, smooth=70)
    ring_of(put(box(0.36, 0.045, 0.035, 'black', 0.012), T(0, 0, z + 0.46)), 3)
    cyl(0.055, 0.06, 'black', z=z + 0.43, ch=0.012, seg=32)
    return put([o for o in sc.objects if o not in b], R('Y', 90))


def solenoid(col, at):
    b = set(sc.objects)
    cyl(0.155, 0.30, col, z=0.14, ch=0.025, seg=64)
    for k in range(4):
        cyl(0.158, 0.010, 'black_m', z=0.20 + k * 0.05, seg=64)
    plate([circle(0.15, 6)], 0.13, 'steel_m', 0.012, z=0.065)
    plate([circle(0.055, 6)], 0.05, 'steel', 0.006, z=0.465)
    fitting(0.055, (0.13, 0, 0.065), (1, 0, 0), 'ano_blue', 'ano_blue')
    fitting(0.055, (-0.13, 0, 0.065), (-1, 0, 0), 'ano_red', 'ano_red')
    return put([o for o in sc.objects if o not in b], T(*at))


def p_nos():
    r = 0.36
    put(bottle(), T(0, 0, 0.52))
    # a band with a plain silver line, no name
    for x, w in ((0.02, 0.44),):
        put(cyl(r + 0.004, w, 'white_paint', z=-w / 2, hole=r - 0.01, seg=160), T(x, 0, 0.52) @ R('Y', 90))
        put(cyl(r + 0.007, w * 0.72, 'ano_red', z=-w * 0.36, hole=r - 0.01, seg=160), T(x, 0, 0.52) @ R('Y', 90))
    for x in (-0.52, 0.50):
        put(cyl(r + 0.028, 0.13, 'black_m', z=-0.065, hole=r + 0.002, seg=128, ch=0.006), T(x, 0, 0.52) @ R('Y', 90))
        put(cyl(r + 0.010, 0.15, 'rubber', z=-0.075, hole=r, seg=128), T(x, 0, 0.52) @ R('Y', 90))
        put(box(0.13, 0.80, 0.05, 'black_m', 0.012), T(x, 0, 0.03))
        for y in (-0.30, 0.30):
            put(box(0.13, 0.06, 0.20, 'black_m', 0.012), T(x, y, 0.13))
            bolt(0.036, (x, y * 1.22, 0.055))
        put(box(0.10, 0.10, 0.10, 'black_m', 0.012), T(x, 0, 0.93))
        put(bolt(0.034, (0, 0, 0)), T(x, -0.05, 0.93) @ R('X', 90))
    # braided hose from the valve to two solenoids in front
    p = spline([(1.17, 0.0, 0.32), (1.16, -0.03, 0.18), (1.02, -0.32, 0.075), (0.62, -0.62, 0.06), (0.10, -0.66, 0.06), (-0.10, -0.66, 0.065)], 20)
    sweep(p, 0.045, 'braid', seg=24)
    solenoid('ano_blue', (-0.36, -0.66, 0))
    solenoid('ano_red', (-0.86, -0.66, 0))
    return dict(az=-24, el=20)


def piston(col=None):
    """a forged piston round Z (crown up, its pin along Y), crown at z = 0"""
    b = set(sc.objects)
    r, g = 0.46, []
    prof = [(0, -0.030), (0.25, -0.030), (0.30, -0.004), (0.43, 0.0), (0.452, -0.010), (r, -0.02), (r, -0.075)]
    for z in (0.075, 0.155, 0.235):  # three ring grooves
        prof += [(r, -z), (r - 0.05, -z - 0.002), (r - 0.05, -z - 0.036), (r, -z - 0.038)]
    prof += [(r, -0.30), (r + 0.002, -0.32), (r + 0.004, -0.74), (r - 0.015, -0.76), (r - 0.055, -0.76), (r - 0.06, -0.33), (0.0, -0.30)]
    o = lathe(prof, 'alu_t', 160)
    # slipper sides cut away, valve pockets, the pin's bore
    c = [put(box(0.70, 0.34, 0.60, 'cast_bright', 0.05), T(0, sy * 0.50, -0.68)) for sy in (1, -1)]
    c += [put(cyl(0.155, 0.10, 'alu', seg=48), T(sx * 0.21, sy * 0.19, -0.035) @ R('Y', sx * 9)) for sx in (1, -1) for sy in (1, -1)]
    cut(o, c)
    for sy in (1, -1):
        q = put(cyl(0.175, 0.20, 'alu_t', hole=0.112, z=0.135, seg=64, ch=0.012), T(0, 0, -0.50) @ R('X', -90 * sy))
        put(box(0.30, 0.16, 0.20, 'cast_bright', 0.03), T(0, sy * 0.24, -0.38))
        put(cyl(0.121, 0.018, 'steel', hole=0.10, z=0.325, seg=48), T(0, 0, -0.50) @ R('X', -90 * sy))
    put(cyl(0.108, 0.64, 'polish', z=-0.32, hole=0.062, seg=64, ch=0.01), T(0, 0, -0.50) @ R('X', 90))
    for z, m, gap in ((0.094, 'steel', 20), (0.174, 'gun', 140), (0.256, 'brass', 250)):
        put(lathe([(r - 0.04, -z + 0.012), (r + 0.004, -z + 0.012), (r + 0.006, -z), (r + 0.004, -z - 0.012), (r - 0.04, -z - 0.012)], m, 160, closed=True, arc=357), R('Z', gap))
    # the dark sliding coat on both skirts
    for a in (0, 180):
        put(lathe([(r + 0.0065, -0.37), (r + 0.0065, -0.70)], 'gasket', 40, arc=64), R('Z', a - 32))
    return [o for o in sc.objects if o not in b]


def rod(L=1.30, mat='steel'):
    """an H-beam rod: small end at z = 0, big end at z = -L, its bores along Y"""
    b = set(sc.objects)
    w = 0.17
    put(cyl(0.175, w * 1.3, mat, z=-w * 0.65, hole=0.118, seg=80, ch=0.012), R('X', 90))
    put(cyl(0.120, w * 1.32, 'brass', z=-w * 0.66, hole=0.100, seg=80, ch=0.004), R('X', 90))
    n = 14
    for sx in (1, -1):  # the two flanges
        rings = []
        for i in range(n + 1):
            t = i / n
            z = -0.10 - t * (L - 0.36)
            x = 0.115 + 0.055 * t + 0.10 * max(0, (t - 0.78) / 0.22) ** 2 + 0.03 * max(0, (0.12 - t) / 0.12) ** 2
            h = w * (0.58 + 0.12 * t)
            rings.append([(sx * (x + 0.026), h, z), (sx * (x + 0.026), -h, z), (sx * (x - 0.026), -h, z), (sx * (x - 0.026), h, z)])
        loft(rings, mat)
    put(box(0.30, 0.055, L - 0.34, mat, 0.01), T(0, 0, -(L) / 2 + 0.05))
    # big end: rod half, cap, two bolts
    o = plate([lobes([(0, 0, 0.335), (0.315, 0.06, 0.09), (-0.315, 0.06, 0.09), (0.315, -0.12, 0.09), (-0.315, -0.12, 0.09)]), circle(0.250, 80)], w * 1.35, mat, 0.014)
    put(o, T(0, 0, -L) @ R('X', 90))
    put(box(0.86, w * 1.4, 0.007, 'hole', 0), T(0, 0, -L - 0.012))
    put(cyl(0.253, w * 1.28, 'brass', z=-w * 0.64, hole=0.232, seg=96), T(0, 0, -L) @ R('X', 90))
    for x in (-0.315, 0.315):
        put([cyl(0.062, 0.14, 'black_m', ch=0.01, seg=40), plate([circle(0.07, 12)], 0.05, 'black_m', 0.004, z=0.02)], T(x, 0, -L - 0.33))
    return [o for o in sc.objects if o not in b]


def p_piston():
    p = piston()
    q = put(rod(), T(0, 0, -0.50) @ R('Y', 13))
    put(p + q, R('Z', 0))
    return dict(az=-32, el=20, roll=-24, floor=False)


def lobe(r=0.13, lift=0.095, a=0, n=64):
    out = []
    for i in range(n):
        t = 2 * pi * i / n - pi
        k = max(0, cos(t)) ** 2.2
        out.append((r + lift * k, t + math.radians(a)))
    return [(q * cos(t), q * sin(t)) for q, t in out]


def cam_gear(col, R0=0.46, teeth=40):
    """a belt sprocket with a coloured slotted centre, round Z"""
    b = set(sc.objects)
    d = 0.035
    o = []
    for i in range(teeth):
        for x, y in ((-0.30, 0), (-0.18, -1), (0.18, -1), (0.30, 0)):
            a = 2 * pi * (i + x) / teeth
            o.append(((R0 + y * d) * cos(a), (R0 + y * d) * sin(a)))
    plate([o, circle(R0 * 0.80, 96)], 0.17, 'steel_d', 0.006)
    plate([circle(R0 * 1.03, 128), circle(R0 * 0.80, 96)], 0.016, 'steel_m', 0.003, z=0.088)
    plate([circle(R0 * 1.03, 128), circle(R0 * 0.80, 96)], 0.016, 'steel_m', 0.003, z=-0.088)
    holes = []
    for i in range(5):
        a = math.radians(72 * i)
        holes.append([(x * cos(a) - y * sin(a), x * sin(a) + y * cos(a)) for x, y in rrect(0.135, 0.13, 0.045, R0 * 0.50, 0)])
    plate([circle(R0 * 0.84, 96), circle(0.05, 24)] + holes, 0.09, col, 0.012, z=0.02)
    for i in range(5):
        a = math.radians(72 * i + 36)
        bolt(0.030, (R0 * 0.66 * cos(a), R0 * 0.66 * sin(a), 0.065))
    lathe([(0, 0.13), (0.06, 0.13), (0.075, 0.115), (0.11, 0.07), (0.11, 0.0)], 'steel_m', 48)
    put(plate([circle(0.062, 6)], 0.06, 'steel', 0.006), T(0, 0, 0.15))
    return [o for o in sc.objects if o not in b]


def camshaft(col, n=3, seed=0):
    """along Z going down from its gear at z = 0"""
    b = set(sc.objects)
    cam_gear(col)
    L = 0.24 + n * 0.62 + 0.10
    cyl(0.085, L, 'steel_m', z=-L, seg=64)
    lathe([(0.085, -0.10), (0.15, -0.12), (0.16, -0.14), (0.16, -0.24), (0.15, -0.26), (0.085, -0.27)], 'steel_m', 80)
    for i in range(n):
        z = -0.36 - i * 0.62
        a = (seed + i * 120) % 360
        for dz in (0, -0.20):
            plate([lobe(a=a)], 0.115, 'polish', 0.008, z=z + dz)
        zz = z - 0.40
        lathe([(0.085, zz + 0.075), (0.150, zz + 0.07), (0.158, zz + 0.06), (0.158, zz - 0.06), (0.150, zz - 0.07), (0.085, zz - 0.075)], 'steel_m', 80)
    return [o for o in sc.objects if o not in b]


def p_cam():
    a = put(camshaft('ano_purple', seed=20), R('Y', -90))
    c = put(camshaft('ano_purple', seed=200), T(0.22, 0.80, 0.10) @ R('Y', -90))
    return dict(az=-52, el=26, floor=False, roll=-14)


def p_head():
    """from below: the chambers with their valves, the exhaust ports on the side"""
    X, Y, Z = 2.1, 0.98, 0.52
    o = plate([rrect(X, Y, 0.05)], Z, 'cast_bright', 0.012, z=-Z / 2)
    deck = plate([rrect(X, Y, 0.05)], 0.02, 'alu', 0.003, z=0.004)
    cs, ds = [], []
    cx = [-0.75, -0.25, 0.25, 0.75]
    for x in cx:
        ds.append(put(lathe([(0, 0.10), (0.232, 0.10), (0.232, -0.012), (0.18, -0.055), (0.10, -0.085), (0, -0.095)], 'alu', 96), T(x, 0, 0)))
    for x in (-1.0, -0.5, 0, 0.5, 1.0):  # head bolts, water and oil ways
        for y in (-0.31, 0.31):
            ds.append(put(cyl(0.038, 0.4, 'hole', z=-0.25, seg=32), T(x * 0.985, y, 0)))
    for x in cx:
        for y in (-0.36, 0.36):
            for q in (-0.10, 0.10):
                ds.append(put(plate([rrect(0.085, 0.036, 0.017)], 0.3, 'hole'), T(x + q, y, 0)))
    c2 = [dup(q)[0] for q in ds]
    cut(o, ds, own=True)
    cut(deck, c2, own=True)
    for x in cx:
        for sx in (1, -1):
            for sy, r in ((1, 0.098), (-1, 0.082)):
                v = [lathe([(0, 0.012), (r * 0.55, 0.014), (r * 0.92, 0.012), (r, 0.0), (r, -0.02), (r * 0.7, -0.04)], 'ti_heat' if sy < 0 else 'polish', 64, heat=(lambda q, z: 0.32 + 0.5 * q / 0.1) if sy < 0 else None),
                     lathe([(r * 1.02, -0.02), (r * 1.10, 0.004), (r * 1.18, 0.002), (r * 1.22, -0.03)], 'brass', 64)]
                put(v, T(x + sx * 0.103, sy * 0.100, -0.066) @ R('X', -sy * 13))
        put([cyl(0.036, 0.02, 'steel', seg=32, ch=0.004), cyl(0.013, 0.05, 'white_pl', seg=20)], T(x, 0, -0.088))
    # side: a flange with four exhaust ports and their studs
    f = plate([rrect(X * 0.965, 0.34, 0.06)], 0.05, 'alu', 0.006)
    ports = [plate([rrect(0.27, 0.17, 0.075, x, 0)], 0.5, 'inside') for x in cx]
    f2 = put(ports, T(0, 0, 0))
    cut(f, ports)
    put(f, T(0, -Y / 2 - 0.02, -0.27) @ R('X', 90))
    for x in cx:
        put(plate([rrect(0.265, 0.165, 0.072)], 0.02, 'hole'), T(x, -Y / 2 - 0.022, -0.27) @ R('X', 90))
    for x in (-1.0, -0.5, 0, 0.5, 1.0):
        for z in (-0.16, -0.38):
            put([cyl(0.024, 0.16, 'steel', ch=0.006, seg=24), plate([circle(0.045, 6)], 0.045, 'copper', 0.005, z=0.028)], T(x * 0.965, -Y / 2 - 0.045, z) @ R('X', 90))
    # end face: a core plug, bosses
    for y, z, r in ((-0.22, -0.26, 0.10), (0.22, -0.26, 0.10)):
        put([cyl(r * 1.35, 0.03, 'cast_bright', ch=0.01, seg=48), cyl(r, 0.036, 'steel_m', hole=r * 0.86, seg=48), cyl(r * 0.86, 0.012, 'steel_m', seg=48)], T(-X / 2, y, z) @ R('Y', -90))
    for y in (-0.42, 0, 0.42):
        for z in (-0.10, -0.42):
            put([cyl(0.055, 0.04, 'cast_bright', ch=0.008, seg=32), cyl(0.026, 0.042, 'hole', seg=24)], T(-X / 2, y, z) @ R('Y', -90))
    return dict(az=-33, el=40)


def p_block():
    """a billet four-cylinder block, open deck up"""
    X, Y, Z = 2.0, 0.86, 1.06
    prof = [(-Y / 2, 0), (Y / 2, 0), (Y / 2, -0.52), (Y / 2 + 0.10, -0.66), (Y / 2 + 0.10, -Z), (-Y / 2 - 0.10, -Z), (-Y / 2 - 0.10, -0.66), (-Y / 2, -0.52)]
    o = put(plate([prof], X, 'alu', 0.0), R('Z', 90) @ R('X', 90))
    cx = [-0.72, -0.24, 0.24, 0.72]
    c = []
    for x in cx:
        c.append(put(cyl(0.202, 1.2, 'steel_m', z=-0.9, seg=96), T(x, 0, 0.02)))
    for x in (-0.96, -0.48, 0, 0.48, 0.96):
        for y in (-0.33, 0.33):
            c.append(put(cyl(0.036, 0.3, 'hole', z=-0.22, seg=24), T(x * 0.975, y, 0)))
    for x in cx:
        for y in (-0.285, 0.285):
            c.append(put(plate([rrect(0.15, 0.036, 0.017)], 0.3, 'hole'), T(x, y, 0)))
    # milled pockets in the side
    for x in cx:
        for sy in (1, -1):
            c.append(put(box(0.36, 0.16, 0.34, 'alu', 0.05), T(x, sy * (Y / 2 + 0.02), -0.27)))
            c.append(put(box(0.36, 0.12, 0.17, 'alu', 0.04), T(x, sy * (Y / 2 + 0.13), -0.83)))
    c.append(put(cyl(0.20, 0.5, 'steel_m', z=-0.25, seg=80), T(-X / 2, 0, -Z) @ R('Y', 90)))
    cut(o, c)
    for x in cx:  # iron sleeves, a coloured ring on each
        put(lathe([(0.196, 0.004), (0.228, 0.004), (0.232, -0.004), (0.232, -0.02), (0.196, -0.9)], 'steel_m', 128), T(x, 0, 0.001))
        for sy in (1, -1):
            put([cyl(0.085, 0.03, 'alu_t', ch=0.008, seg=48), cyl(0.062, 0.034, 'ano_red', ch=0.006, seg=48), cyl(0.028, 0.036, 'hole', seg=6)], T(x, sy * (Y / 2 - 0.062), -0.28) @ R('X', 90 * -sy))
    for x, z in ((cx[0], -0.10), (cx[1], -0.42), (cx[2], -0.42), (cx[3], -0.10)):  # pistons on their way
        put(lathe([(0, -0.012), (0.10, -0.012), (0.12, 0.0), (0.185, 0.0), (0.194, -0.01), (0.194, -0.08), (0, -0.08)], 'alu_t', 96), T(x, 0, z))
    # front: timing cover face with its bolts and the crank's bearing cap
    f = plate([[(-0.40, -0.06), (0.40, -0.06), (0.40, -0.56), (0.50, -0.70), (0.50, -1.02), (0.24, -1.02), (0.24, -1.0)] + [(0.24 * cos(a), -Z + 0.24 * sin(a)) for a in [pi * i / 24 for i in range(1, 24)]] + [(-0.24, -1.0), (-0.24, -1.02), (-0.50, -1.02), (-0.50, -0.70), (-0.40, -0.56)]], 0.05, 'alu', 0.008)
    put(f, T(-X / 2 - 0.018, 0, 0) @ R('Z', -90) @ R('X', 90))
    for y, z in ((-0.33, -0.13), (0.33, -0.13), (-0.33, -0.36), (0.33, -0.36), (-0.43, -0.74), (0.43, -0.74), (-0.43, -0.95), (0.43, -0.95), (0, -0.13)):
        bolt(0.030, (-X / 2 - 0.043, y, z), (-1, 0, 0), 'steel')
    put([cyl(0.105, 0.03, 'steel_m', hole=0.085, seg=64, ch=0.005), cyl(0.085, 0.012, 'inside', seg=48)], T(-X / 2 - 0.043, 0, -0.42) @ R('Y', -90))
    # main girdle at the bottom
    for sy in (1, -1):
        put(box(X, 0.16, 0.08, 'ano_red', 0.012), T(0, sy * 0.46, -Z - 0.045))
        for i in range(9):
            put(bolt(0.026, kind='hex'), T(-0.9 + i * 0.225, sy * 0.537, -Z + 0.16) @ R('X', -90 * sy))
    return dict(az=-36, el=33)


def injector(col='ano_red'):
    """a fuel injector hanging down from its O-ring at z = 0"""
    b = set(sc.objects)
    lathe([(0, 0.03), (0.055, 0.03), (0.065, 0.02), (0.065, -0.06), (0.052, -0.07), (0.052, -0.20)], 'steel_m', 64)
    put(lathe([(0.062 + 0.026 * cos(a), -0.105 + 0.026 * sin(a)) for a in [2 * pi * i / 20 for i in range(20)]], 'green_pl', 64, closed=True, smooth=80), T())
    lathe([(0.052, -0.14), (0.105, -0.16), (0.115, -0.18), (0.115, -0.30)], 'plastic', 64)
    lathe([(0.115, -0.30), (0.122, -0.305), (0.122, -0.42), (0.115, -0.425)], col, 64)
    lathe([(0.115, -0.425), (0.115, -0.52), (0.10, -0.54), (0.095, -0.54)], 'plastic', 64)
    lathe([(0.095, -0.54), (0.095, -0.66), (0.082, -0.68), (0.082, -0.74), (0.064, -0.76), (0.064, -0.90), (0.052, -0.92), (0, -0.92)], 'steel_m', 64)
    put(lathe([(0.072 + 0.026 * cos(a), -0.80 + 0.026 * sin(a)) for a in [2 * pi * i / 20 for i in range(20)]], 'green_pl', 64, closed=True, smooth=80), T())
    cyl(0.045, 0.012, 'brass', z=-0.926, seg=32)
    # its plug, angled up
    q = [box(0.17, 0.15, 0.20, 'plastic', 0.02, (0, 0, 0.10)), plate([rrect(0.20, 0.17, 0.03), rrect(0.16, 0.13, 0.02)], 0.16, 'plastic', 0.006, z=0.26), box(0.15, 0.12, 0.02, 'hole', 0, (0, 0, 0.21))]
    q += [box(0.018, 0.05, 0.13, 'brass', 0.003, (x, 0, 0.25)) for x in (-0.035, 0.035)]
    put(q, T(0, -0.06, -0.24) @ R('X', 62))
    return [o for o in sc.objects if o not in b]


def p_inj():
    n, st = 3, 0.52
    X = n * st + 0.14
    # fuel rail: a milled bar with a groove and a coloured skin
    sec = [(-0.13, -0.10), (0.13, -0.10), (0.15, -0.08), (0.15, 0.02), (0.10, 0.05), (0.10, 0.09), (0.15, 0.12), (0.13, 0.17), (-0.13, 0.17), (-0.15, 0.12), (-0.10, 0.09), (-0.10, 0.05), (-0.15, 0.02), (-0.15, -0.08)]
    put(plate([sec], X, 'ano_blue', 0.0), R('Z', 90) @ R('X', 90))
    for sx in (1, -1):
        put(cyl(0.085, 0.03, 'alu_t', ch=0.006, seg=48), T(sx * X / 2, 0, 0.03) @ R('Y', 90 * sx))
        fitting(0.075, (sx * (X / 2 + 0.02), 0, 0.03), (sx, 0, 0), 'black_m', 'ano_red')
    for i in range(n):
        x = (i - (n - 1) / 2) * st
        cyl(0.115, 0.10, 'ano_blue', hole=0.07, z=-0.19, ch=0.012, seg=64)
        put(sc.objects[-1], T(x, 0, 0))
        put(injector(), T(x, 0, -0.14))
    for x in (-st / 2, st / 2):
        put(box(0.10, 0.10, 0.30, 'black_m', 0.012), T(x, 0.12, -0.16))
        bolt(0.040, (x, 0, 0.17), mat='steel')
    return dict(az=-30, el=14, floor=False)


def p_pump():
    """a surge tank with two billet pumps on its side"""
    cyl(0.42, 1.30, 'black_m', ch=0.02, seg=128)
    for z in (0.04, 1.22):
        cyl(0.455, 0.09, 'ano_red', z=z, ch=0.014, seg=128)
    cyl(0.44, 0.05, 'black_m', z=1.31, ch=0.012, seg=128)
    for i in range(8):
        a = math.radians(45 * i + 22)
        bolt(0.028, (0.385 * cos(a), 0.385 * sin(a), 1.36))
    for x, y, c in ((-0.18, -0.12, 'ano_blue'), (0.18, -0.12, 'ano_red'), (0.0, 0.18, 'ano_blue')):
        fitting(0.075, (x, y, 1.36), (0, 0, 1), c, c)
    put(cyl(0.05, 0.05, 'brass', ch=0.01, seg=6), T(0, -0.02, 1.36))
    # the pumps, upright in a bracket, a hose between tank and pumps
    for i, x in enumerate((0.64, 1.02)):
        b = set(sc.objects)
        lathe([(0, 0.18), (0.10, 0.18), (0.155, 0.20), (0.17, 0.23), (0.17, 1.02), (0.155, 1.05), (0.10, 1.07), (0, 1.07)], 'alu_t', 96)
        lathe([(0.172, 0.34), (0.174, 0.35), (0.174, 0.44), (0.172, 0.45)], 'ano_red', 96)
        for z in (0.55, 0.86):
            cyl(0.185, 0.075, 'black_m', z=z, ch=0.01, seg=96)
        fitting(0.075, (0, 0, 1.07), (0, 0, 1), 'ano_blue', 'ano_blue')
        fitting(0.075, (0, 0, 0.18), (0, 0, -1), 'ano_blue', 'ano_blue')
        for sx, m in ((-0.10, 'ano_red'), (0.10, 'black')):
            put([cyl(0.022, 0.06, 'brass', seg=24), plate([circle(0.035, 6)], 0.03, 'steel', 0.004, z=0.03)], T(sx, -0.07, 1.055))
        put([o for o in sc.objects if o not in b], T(x, -0.10, 0.10))
    put(box(0.72, 0.05, 0.10, 'black_m', 0.012), T(0.70, 0.10, 0.69))
    put(box(0.72, 0.05, 0.10, 'black_m', 0.012), T(0.70, 0.10, 1.00))
    for x in (0.64, 1.02):
        p = spline([(x, -0.10, 1.40), (x - 0.02, -0.10, 1.60), (x * 0.55 + 0.02, -0.08, 1.78 + (x - 0.64) * 0.35), ((0.18 if x < 0.8 else 0.0) + 0.02, -0.12 if x < 0.8 else 0.18, 1.72 + (x - 0.64) * 0.3), (0.18 if x < 0.8 else 0.0, -0.12 if x < 0.8 else 0.18, 1.52)], 16)
        sweep(p, 0.062, 'braid', seg=24)
    plate([rrect(1.62, 0.90, 0.08)], 0.05, 'black_m', 0.01, z=-0.02)
    put(sc.objects[-1], T(0.36, 0, 0))
    return dict(az=-24, el=17, exp=0.35)


def coilpack(col='red_pl'):
    """a coil-on-plug: head at the top, spring end down; round Z, about 1.9 long"""
    b = set(sc.objects)
    plate([rrect(0.46, 0.40, 0.07)], 0.34, col, 0.03, z=0.62)
    plate([rrect(0.36, 0.30, 0.05)], 0.03, 'black_m', 0.008, z=0.80)
    for i in range(3):
        put(box(0.26, 0.026, 0.02, 'steel', 0.006), T(0, -0.08 + i * 0.08, 0.818))
    # bolt ear
    plate([lobes([(0.10, 0, 0.12), (0.36, 0, 0.085)]), circle(0.045, 32, 0.37, 0)], 0.09, col, 0.012, z=0.55)
    put(cyl(0.050, 0.10, 'brass', hole=0.036, seg=32), T(0.37, 0, 0.50))
    # plug
    q = [box(0.24, 0.20, 0.10, 'plastic', 0.02, (0, 0, 0.05)), plate([rrect(0.26, 0.21, 0.04), rrect(0.20, 0.15, 0.03)], 0.22, 'plastic', 0.008, z=0.18), box(0.20, 0.15, 0.02, 'hole', 0, (0, 0, 0.10))]
    q += [box(0.022, 0.05, 0.16, 'brass', 0.003, (x, 0, 0.18)) for x in (-0.055, 0, 0.055)]
    put(q, T(0, -0.18, 0.60) @ R('X', 90))
    # stem
    lathe([(0.17, 0.46), (0.17, 0.40), (0.135, 0.36), (0.135, 0.22), (0.13, 0.20)], 'plastic', 80)
    lathe([(0.13, 0.22), (0.135, 0.21), (0.135, -0.10), (0.13, -0.11)], 'alu_t', 80)
    pr = [(0.13, -0.10)]
    for i in range(4):
        z = -0.14 - i * 0.075
        pr += [(0.122, z), (0.145, z - 0.02), (0.145, z - 0.04), (0.122, z - 0.055)]
    lathe(pr + [(0.115, -0.46), (0.115, -0.82), (0.128, -0.84), (0.128, -0.92), (0.115, -0.94), (0.075, -0.94), (0.075, -0.80)], 'rubber', 80)
    put(coil_spring(0.045, 0.010, 8, 0.24, 'steel', seg=10), T(0, 0, -1.06))
    return [o for o in sc.objects if o not in b]


def p_coils():
    for i, (x, y, a) in enumerate(((-0.62, 0.10, 10), (0.0, -0.05, 0), (0.62, 0.10, -10))):
        put(coilpack(), T(x, y, 0) @ R('Y', -a) @ R('Z', -20))
    return dict(az=-14, el=26, floor=False)


def sparkplug():
    b = set(sc.objects)
    lathe([(0, 1.0), (0.055, 1.0), (0.075, 0.98), (0.075, 0.90), (0.05, 0.87), (0.05, 0.84), (0.075, 0.82), (0.075, 0.80)], 'steel_m', 64)
    pr = [(0.085, 0.80)]
    for i in range(5):
        z = 0.76 - i * 0.075
        pr += [(0.105, z), (0.118, z - 0.015), (0.118, z - 0.035), (0.100, z - 0.050)]
    lathe(pr + [(0.115, 0.36), (0.135, 0.33), (0.135, 0.20)], 'ceramic_w', 96, smooth=50)
    lathe([(0.135, 0.22), (0.19, 0.20), (0.205, 0.17)], 'steel_m', 80)
    plate([circle(0.245, 6)], 0.24, 'steel_m', 0.022, z=0.05)
    lathe([(0.20, -0.07), (0.215, -0.09), (0.215, -0.15), (0.16, -0.17)], 'steel_m', 80)
    lathe([(0.17, -0.165), (0.225, -0.17), (0.235, -0.19), (0.225, -0.21), (0.17, -0.215)], 'copper', 80)
    pr = [(0.155, -0.20)]
    for i in range(15):
        z = -0.23 - i * 0.036
        pr += [(0.160, z), (0.138, z - 0.018)]
    lathe(pr + [(0.145, -0.785), (0.140, -0.81), (0.11, -0.815), (0.105, -0.74)], 'steel', 96, smooth=20)
    lathe([(0, -0.88), (0.040, -0.87), (0.062, -0.80), (0.075, -0.72)], 'ceramic_w', 48, smooth=60)
    cyl(0.020, 0.09, 'steel_m', z=-0.955, seg=24, ch=0.003)
    p = fillet([(0.125, 0, -0.78), (0.125, 0, -1.01), (-0.02, 0, -1.01)], 0.07, 12)
    sweep(p, 0.034, 'steel', shape=[(x * 0.7, y * 1.35) for x, y in rrect(2, 2, 0.4)])
    return [o for o in sc.objects if o not in b]


def p_plug():
    put(sparkplug(), T(-0.30, 0.20, 0) @ R('Y', -24))
    put(sparkplug(), T(0.30, -0.20, 0) @ R('Y', 24) @ R('Z', 40))
    return dict(az=0, el=10, floor=False)


def p_bigTurbo():
    put(turbo(big=True, cover='polish', fin=7), R('X', 90))
    return dict(az=-20, el=12)


def p_twinTurbo():
    a = turbo()
    c = dup(a, T(2.05, 0, 0.0) @ S(-1, 1, 1))
    put(a + c, R('X', 90))
    return dict(az=-24, el=16)


def pulley(r, n, w, mat='black_m', col='ano_blue', z=0, spokes=6):
    """a ribbed belt wheel round Z, its front at +Z"""
    b = set(sc.objects)
    pr = [(r * 0.80, z + w / 2), (r * 1.02, z + w / 2), (r * 1.04, z + w / 2 - 0.02)]
    for i in range(n):
        q = z + w / 2 - 0.03 - (w - 0.06) * i / n
        s_ = (w - 0.06) / n
        pr += [(r, q), (r - 0.032, q - s_ / 2)]
    pr += [(r, z - w / 2 + 0.03), (r * 1.04, z - w / 2 + 0.02), (r * 1.02, z - w / 2), (r * 0.80, z - w / 2)]
    lathe(pr, mat, 160, closed=True, smooth=20)
    h = []
    for i in range(spokes):
        a = math.radians(360 / spokes * i)
        h.append(circle(r * 0.145, 32, r * 0.52 * cos(a), r * 0.52 * sin(a)))
    plate([circle(r * 0.82, 96), circle(r * 0.10, 24)] + h, w * 0.35, col, 0.012, z=z + w * 0.10)
    lathe([(0, z + w * 0.40), (r * 0.17, z + w * 0.40), (r * 0.21, z + w * 0.36), (r * 0.24, z + w * 0.2)], 'steel_m', 64)
    put(plate([circle(r * 0.16, 6)], 0.07, 'steel', 0.008), T(0, 0, z + w * 0.42 + 0.02))
    return [o for o in sc.objects if o not in b]


def p_centri():
    b = set(sc.objects)
    e, d = scroll(0.60, 0.10, 0.275, 'polish', a0=30, turn=345, out=0.55, side=-1)
    pipe_end(e, d, 0.272)
    lathe([(0.42, 0.56), (0.46, 0.56), (0.475, 0.54), (0.475, 0.44), (0.455, 0.42), (0.455, 0.28), (0.52, 0.18), (0.78, 0.11), (0.90, -0.08), (0.94, -0.16), (0.94, -0.26), (0.4, -0.26)], 'polish', 160)
    lathe([(0.42, 0.56), (0.40, 0.50), (0.36, 0.30), (0.345, 0.16)], 'alu_t', 160)
    impeller(0.09, 0.33, 0.46, 0.42, 7, 'polish', wrap=58)
    lathe([(0, 0.52), (0.04, 0.51), (0.06, 0.47), (0.06, 0.40)], 'ano_blue', 48)
    for i in range(6):  # ribs from the mouth to the scroll
        a = 60 * i + 10
        put(box(0.36, 0.035, 0.14, 'polish', 0.012), R('Z', a) @ T(0.62, 0, 0.20) @ R('Y', 22))
    for i in range(10):
        a = math.radians(36 * i)
        put(cyl(0.07, 0.10, 'polish', z=-0.26, ch=0.01, seg=32), T(0.90 * cos(a), 0.90 * sin(a), 0))
        bolt(0.040, (0.90 * cos(a), 0.90 * sin(a), -0.16))
    # gear case, the drive shaft off centre, its pulley behind
    plate([lobes([(0, 0, 0.92), (0.28, 0.10, 0.72)])], 0.10, 'alu', 0.012, z=-0.32)
    plate([lobes([(0, 0, 0.60), (0.30, 0.10, 0.52)])], 0.34, 'cast_bright', 0.03, z=-0.54)
    put(lathe([(0.34, -0.70), (0.34, -0.76), (0.24, -0.78), (0.24, -0.96), (0, -0.96)], 'alu_t', 96), T(0.30, 0.10, 0))
    put(put(pulley(0.44, 8, 0.36), R('X', 180)), T(0.30, 0.10, -1.16))
    put([o for o in sc.objects if o not in b], R('X', 90))
    return dict(az=-42, el=12)


def screw(r, L, lobes_, twist, mat, z=0):
    """a supercharger rotor round Z"""
    n = 120
    def prof(a):
        k = (cos(lobes_ * a) + 1) / 2
        return r * (0.52 + 0.48 * k ** 0.62)
    m = 60
    rings = []
    for i in range(m + 1):
        t = i / m
        tw = math.radians(twist) * t
        rings.append([(prof(2 * pi * j / n) * cos(2 * pi * j / n + tw), prof(2 * pi * j / n) * sin(2 * pi * j / n + tw), z + L * t) for j in range(n)])
    return loft(rings, mat, smooth=45)


def p_sc():
    """a twin-screw supercharger along X, its top cut open over the two rotors, the pulley at -X"""
    L, w = 1.62, 0.80
    # case: two round bores side by side, thick, ribs outside
    def shell(q, up=1.0):
        return [(0.50 * q + 0.02) * 1 for _ in range(1)]
    outer = lobes([(-0.26, 0, 0.44), (0.26, 0, 0.44)], 64)
    foot = [(-0.72, -0.44), (0.72, -0.44), (0.72, -0.56), (-0.72, -0.56)]
    o = plate([outer], L, 'cast_bright', 0.0)
    base = plate([foot], L, 'cast_bright', 0.0)
    c = [put(cyl(0.375, L * 1.02, 'alu', z=-L * 0.46, seg=96), T(x, 0, 0)) for x in (-0.255, 0.255)]
    win = plate([rrect(0.98, 0.92, 0.10, 0, 0)], 0.9, 'alu', 0.0)
    put(win, T(0, 0.55, 0.02) @ R('X', 90))
    cut(o, c + [win])
    fl = plate([rrect(1.14, 1.10, 0.14), rrect(0.94, 0.90, 0.10)], 0.07, 'alu', 0.010)  # the machined frame of the window
    put(fl, T(0, 0.405, 0.02) @ R('X', 90))
    for x in (-0.51, 0, 0.51):
        for z in (-0.47, 0.51):
            put(bolt(0.034), T(x, 0.44, z) @ R('X', -90))
    for z in (-0.22, 0.24):
        for x in (-0.52, 0.52):
            put(bolt(0.034), T(x, 0.44, z) @ R('X', -90))
    put(screw(0.355, L * 0.86, 4, 165, 'polish', -L * 0.42), T(-0.245, 0, 0))
    put(screw(0.355, L * 0.86, 5, -132, 'ano_blue', -L * 0.42), T(0.262, 0, 0) @ R('Z', 36))
    for i in range(11):  # cooling ribs
        z = -L / 2 + 0.14 + i * (L - 0.28) / 10
        for sx in (1, -1):
            r = [(sx * (0.26 + 0.43 * cos(a)), 0.43 * sin(a)) for a in [math.radians(-55 + 90 * k / 14) for k in range(15)]]
            r += [(sx * (0.26 + 0.50 * cos(a)), 0.50 * sin(a)) for a in [math.radians(35 - 90 * k / 14) for k in range(15)]]
            plate([r], 0.035, 'cast_bright', 0.006, z=z)
    for sg in (1, -1):  # end plates
        plate([lobes([(-0.30, 0.0, 0.47), (0.30, 0.0, 0.47), (-0.62, -0.46, 0.10), (0.62, -0.46, 0.10)])], 0.11, 'alu', 0.016, z=sg * (L / 2 + 0.04))
        for x, y in ((-0.62, 0.22), (0.62, 0.22), (-0.30, 0.40), (0.30, 0.40), (-0.62, -0.46), (0.62, -0.46), (0, -0.46), (-0.70, -0.12), (0.70, -0.12)):
            put(bolt(0.036), T(x, y, sg * (L / 2 + 0.095)) @ (R('X', 180) if sg < 0 else Matrix()))
    put([cyl(0.20, 0.05, 'ano_blue', ch=0.012, seg=64), cyl(0.05, 0.07, 'steel', seg=6)], T(-0.28, 0, L / 2 + 0.09))
    # nose: a cone with ribs, a pulley
    b = set(sc.objects)
    lathe([(0.42, 0), (0.42, 0.06), (0.30, 0.10), (0.20, 0.36), (0.19, 0.62), (0.23, 0.63), (0.23, 0.72), (0, 0.72)], 'cast_bright', 96)
    ring_of(put(box(0.16, 0.035, 0.40, 'cast_bright', 0.012), T(0.27, 0, 0.24) @ R('Y', -14)), 8)
    pulley(0.40, 8, 0.36, z=0.92, col='ano_blue')
    put([o for o in sc.objects if o not in b], T(0.24, 0, L / 2 + 0.09))
    # feet
    for sx in (1, -1):
        for z in (-0.6, -0.2, 0.2, 0.6):
            put(bolt(0.040, kind='hex'), T(sx * 0.66, -0.435, z) @ R('X', -90))
    put(list(sc.objects), R('Z', -90) @ R('X', 90))
    return dict(az=-38, el=34)


#PARTS#

if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    A = sys.argv[sys.argv.index('--') + 1:]
    K = dict(a.split('=', 1) for a in A if '=' in a)
    raw, *names = [a for a in A if '=' not in a]
    if names == ['all']:
        names = [k[2:] for k in list(globals()) if k.startswith('p_')]
    os.makedirs(raw, exist_ok=True)
    setup(int(K.get('res', 1024)), int(K.get('samples', 96)))
    for n in names:
        for o in list(bpy.data.objects):
            bpy.data.objects.remove(o)
        random.seed(n)
        try:
            view = globals()['p_' + n]() or {}
            view.update({k: float(v) for k, v in K.items() if k in ('az', 'el', 'roll', 'exp', 'room', 'key')})
            studio(view)
            sc.render.filepath = os.path.join(raw, n + '.png')
            bpy.ops.render.render(write_still=True)
            print('OK', n)
        except Exception:
            import traceback
            traceback.print_exc()
            print('FAILED', n)
        bpy.data.orphans_purge(do_local_ids=True, do_recursive=False) if False else None
