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
