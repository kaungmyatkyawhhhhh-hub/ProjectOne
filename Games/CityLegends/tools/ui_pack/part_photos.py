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
    import cv2
    import numpy as np
    from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

    def finish(src, out, size=256, long=230):
        a = np.array(Image.open(src).convert('RGBA')).astype(np.float32) / 255
        al = a[..., 3]
        part = (al > 0.5) & (a[..., :3].max(2) > 0.03)
        ys, xs = np.nonzero(part)
        x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
        # the shadow (black, half clear) fades out with the distance from the part's own outline, none above its middle
        far = cv2.distanceTransform((~part).astype(np.uint8), cv2.DIST_L2, 5) / (0.13 * max(x1 - x0, y1 - y0))
        low = np.clip((np.arange(al.shape[0]) - (y0 + (y1 - y0) * 0.45)) / (0.25 * (y1 - y0)), 0, 1)[:, None]
        shadow = (a[..., :3].max(2) < 0.03) & (al < 0.98)
        k = long / max(x1 - x0, y1 - y0)
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        half = size / 2 / k
        # ... and is gone before the picture's own edge, or the card shows a straight cut
        gx = half - np.abs(np.arange(al.shape[1]) + 0.5 - cx)
        gy = half - np.abs(np.arange(al.shape[0]) + 0.5 - cy)
        rim_ = np.clip((np.minimum(gx[None, :], gy[:, None]) * k - 1.5) / 14, 0, 1)
        al = np.where(shadow, al * 0.85 * np.clip(1 - far, 0, 1) ** 1.6 * low * rim_ * rim_ * (3 - 2 * rim_), al)
        pre = np.dstack([a[..., :3] * al[..., None], al])
        ch = [Image.fromarray(pre[..., i].astype(np.float32), 'F').transform((size * 4, size * 4), Image.EXTENT, (cx - half, cy - half, cx + half, cy + half), Image.BICUBIC).resize((size, size), Image.LANCZOS) for i in range(4)]
        p = np.dstack([np.array(c) for c in ch])
        al = np.clip(p[..., 3], 0, 1)
        rgb = np.where(al[..., None] > 0.004, p[..., :3] / np.maximum(al[..., None], 0.004), 0)
        rgb = 0.5 + (rgb - 0.5) * 1.05  # round a fixed middle: PIL's own takes the mean, which the empty part of the square pulls down
        c = Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8), 'RGB')
        c = ImageEnhance.Color(c).enhance(1.12).filter(ImageFilter.UnsharpMask(0.8, 75, 1))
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
import bmesh
import numpy as np
from mathutils import Matrix, Vector as V

HERE = os.path.dirname(os.path.abspath(__file__))
sc = None
pi, sin, cos = math.pi, math.sin, math.cos


def T(x=0, y=0, z=0):
    return Matrix.Translation((x, y, z))


def R(axis, deg):
    return Matrix.Rotation(math.radians(deg), 4, axis)


def S(k, y=None, z=None):
    return Matrix.Diagonal((k, k if y is None else y, k if z is None else z, 1))


def put(o, m):
    """moves an object, or a list of them (lists inside lists too), by a matrix; gives it back"""
    if isinstance(o, (list, tuple)):
        for x in o:
            put(x, m)
    else:
        o.matrix_world = m @ o.matrix_world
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
        lay = me.uv_layers.new(name='heat')  # (Cycles read a plain point attribute as 0; a UV layer comes through)
        for k, i in enumerate(i for f in faces for i in f):
            lay.data[k].uv = (heat[i], 0)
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
    if heat:  # steps small enough for the burnt colours to fade
        prof = [tuple(np.array(a) + (np.array(b) - np.array(a)) * i / k) for a, b in zip(prof, prof[1:]) for k in [max(1, int(math.dist(a, b) / 0.025))] for i in range(k)] + [prof[-1]]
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
ALU = (0.66, 0.67, 0.695)
SPEC = {
    'cast': dict(c=(0.46, 0.47, 0.49), r=0.42, grain=(120, 0.20)),
    'cast_bright': dict(c=(0.60, 0.61, 0.63), r=0.36, grain=(130, 0.14)),
    'cast_dark': dict(c=(0.20, 0.205, 0.215), r=0.42, grain=(70, 0.35)),
    'iron': dict(c=(0.23, 0.205, 0.19), r=0.48, grain=(55, 0.55)),
    'alu': dict(c=ALU, r=0.26, brush=(1, 0.10)),
    'alu_t': dict(c=ALU, r=0.24, turned=(90, 0.10), an=0.55),
    'polish': dict(c=(0.88, 0.88, 0.90), r=0.07),
    'steel': dict(c=(0.56, 0.57, 0.60), r=0.24),
    'steel_m': dict(c=(0.62, 0.63, 0.66), r=0.27, turned=(70, 0.08), an=0.5),
    'steel_d': dict(c=(0.24, 0.25, 0.27), r=0.30, turned=(70, 0.08), an=0.4),
    'disc': dict(c=(0.58, 0.59, 0.61), r=0.30, turned=(190, 0.05), an=0.70),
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
    'primer': dict(c=(0.42, 0.44, 0.47), r=0.40, m=0.0, coat=0.35),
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
        e[0].position, e[-1].position = stops[0][0], stops[-1][0]  # (setting them one by one would re-sort them)
        e[0].color, e[-1].color = (*stops[0][1], 1), (*stops[-1][1], 1)
        for p, c in stops[1:-1]:
            e.new(p).color = (*c, 1)
        link(fac, n.inputs[0])
        return n.outputs[0]

    def vary(base, lo, hi, scale):
        n = node('ShaderNodeMapRange')
        n.inputs['From Min'].default_value, n.inputs['From Max'].default_value = 0.3, 0.7
        n.inputs['To Min'].default_value, n.inputs['To Max'].default_value = base * lo, base * hi
        link(noise(scale, 5), n.inputs['Value'])
        link(n.outputs[0], i['Roughness'])

    if name in ('ti_heat', 'ss_heat'):  # titanium burnt by the 'heat' of each point: straw, purple, blue
        hu, at = node('ShaderNodeUVMap', uv_map='heat'), node('ShaderNodeSeparateXYZ')
        link(hu.outputs[0], at.inputs[0])
        add_ = node('ShaderNodeMath', operation='MULTIPLY_ADD')
        link(noise(5, 3), add_.inputs[0])
        add_.inputs[1].default_value = 0.10
        ad = node('ShaderNodeMath', operation='SUBTRACT')
        link(at.outputs[0], ad.inputs[0])
        ad.inputs[1].default_value = 0.05
        link(ad.outputs[0], add_.inputs[2])
        raw = (0.62, 0.59, 0.56) if name == 'ti_heat' else (0.72, 0.71, 0.70)
        link(ramp(add_.outputs[0], [(0.05, raw), (0.25, (0.78, 0.55, 0.24)), (0.42, (0.62, 0.22, 0.16)), (0.55, (0.32, 0.06, 0.36)), (0.70, (0.03, 0.09, 0.62)), (0.86, (0.06, 0.34, 0.72)), (1.0, (0.42, 0.58, 0.64))]), i['Base Color'])
        i['Metallic'].default_value = 1
        vary(0.20, 0.7, 1.35, 7)
    elif name in ('braid', 'braid_f'):  # steel braided hose
        uv = node('ShaderNodeMapping')
        link(co.outputs['UV'], uv.inputs[0])
        uv.inputs['Scale'].default_value = (12, 12, 1) if name == 'braid' else (30, 30, 1)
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
        link(ramp(mx.outputs[0], [(0.0, (0.16, 0.16, 0.17)), (0.30, (0.74, 0.75, 0.77))]), i['Base Color'])
        i['Metallic'].default_value = 1
        i['Roughness'].default_value = 0.26
        bump(mx.outputs[0], 0.9, 0.02)
    elif name in ('carbon', 'carbon_f'):  # twill weave under clear coat
        im = twill()
        mp = node('ShaderNodeMapping')
        link(co.outputs['Object'], mp.inputs[0])
        k = 3.6 if name == 'carbon' else 5.2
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
    v = np.where(warp, 0.018 + 0.125 * s, 0.007 + 0.040 * s)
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
    lathe([(ri - 0.115, 0.20), (ri - 0.115, top - 0.24), (ri - 0.13, top - 0.22), (ri - 0.145, top - 0.25), (0.33, 0.20)], 'alu_t', 128)
    ring_of(put(box(0.05, 0.03, 0.22, 'alu', 0.008), T(ri - 0.085, 0, 0.36)), 5)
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
        p = spline([(x, -1.06, z), (x + 0.02, -1.20, z + 0.02), (0.40 + (x - 0.46) * 0.40, -1.36, 0.14 + (z - 0.15) * 0.6), (0.10 + (x - 0.46) * 0.10, -1.46 + (x - 0.46) * 0.35, 0.13 + (z - 0.15) * 0.6), (-0.34, -1.46 + (x - 0.46) * 0.36, 0.13 + (z - 0.15) * 0.6)], 10)
        sweep(p, 0.026, cols[(i * 5) % 8], seg=12)


def p_ecu():
    ecu()
    return dict(az=-34, el=52, exp=0.35)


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
    for x in (-0.325, 0.325):  # the split line of the cap, either side of the bore
        put(box(0.145, w * 1.36, 0.007, 'hole', 0), T(x, 0, -L - 0.012))
    put(cyl(0.253, w * 1.28, 'brass', z=-w * 0.64, hole=0.232, seg=96), T(0, 0, -L) @ R('X', 90))
    for x in (-0.315, 0.315):
        put([cyl(0.062, 0.14, 'black_m', ch=0.01, seg=40), plate([circle(0.07, 12)], 0.05, 'black_m', 0.004, z=0.02)], T(x, 0, -L - 0.33))
    return [o for o in sc.objects if o not in b]


def p_piston():
    p = piston()
    q = put(rod(), T(0, 0, -0.50) @ R('Y', 13))
    put(p + q, R('Z', 0))
    return dict(az=-32, el=20, roll=-24, floor=False, exp=0.4)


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
    return dict(az=-56, el=28, floor=False, roll=-14, exp=0.3)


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
            for sy, r in ((1, 0.104), (-1, 0.090)):
                v = [lathe([(0, 0.012), (r * 0.55, 0.014), (r * 0.92, 0.012), (r, 0.0), (r, -0.02), (r * 0.7, -0.04)], 'ti_heat' if sy < 0 else 'polish', 64, heat=(lambda q, z: 0.14 + 0.14 * q / 0.1) if sy < 0 else None),
                     lathe([(r * 1.02, -0.02), (r * 1.10, 0.004), (r * 1.16, 0.002), (r * 1.20, -0.03)], 'inside', 64)]
                put(v, T(x + sx * 0.108, sy * 0.106, -0.052) @ R('X', -sy * 11))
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
    return dict(az=-36, el=52, exp=-0.4)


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
    return dict(az=-36, el=33, exp=-0.3)


def injector(col='ano_red'):
    """a fuel injector hanging down from its O-ring at z = 0"""
    b = set(sc.objects)
    lathe([(0, 0.03), (0.055, 0.03), (0.065, 0.02), (0.065, -0.06), (0.052, -0.07), (0.052, -0.20)], 'alu_t', 64)
    put(lathe([(0.062 + 0.026 * cos(a), -0.105 + 0.026 * sin(a)) for a in [2 * pi * i / 20 for i in range(20)]], 'green_pl', 64, closed=True, smooth=80), T())
    lathe([(0.052, -0.14), (0.105, -0.16), (0.115, -0.18), (0.115, -0.30)], 'plastic', 64)
    lathe([(0.115, -0.30), (0.122, -0.305), (0.122, -0.42), (0.115, -0.425)], col, 64)
    lathe([(0.115, -0.425), (0.115, -0.52), (0.10, -0.54), (0.095, -0.54)], 'plastic', 64)
    lathe([(0.095, -0.54), (0.095, -0.66), (0.082, -0.68), (0.082, -0.74), (0.064, -0.76), (0.064, -0.90), (0.052, -0.92), (0, -0.92)], 'alu_t', 64)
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
    return dict(az=-30, el=14, floor=False, roll=-14, exp=0.55)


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
    c = dup(a, T(1.72, 0.42, -0.95) @ S(-1, 1, 1))
    put(a + c, R('X', 90))
    return dict(az=-14, el=16)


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
    return dict(az=-30, el=36)


def shaft_gears(spec, mat='steel_m', r=0.12, L=2.2, spline_=True):
    """gears on a shaft along Z: spec = [(z, radius, teeth, width, helix, material)]"""
    b = set(sc.objects)
    lathe([(0, -L / 2), (r * 0.86, -L / 2), (r, -L / 2 + 0.02), (r, L / 2 - 0.02), (r * 0.86, L / 2), (0, L / 2)], mat, 64)
    if spline_:
        put(gear(r * 1.22, 22, 0.34, mat, bore=r * 0.5), T(0, 0, L / 2 - 0.20))
    for z, rr, n, w, hx, m in spec:
        put(gear(rr, n, w, m, bore=r * 0.9, helix=hx), T(0, 0, z) @ R('Z', 360 / n * random.random() * 0))
        cyl(r * 1.35, w * 1.25, mat, z=z - w * 0.625, seg=64, ch=0.01)
    return [o for o in sc.objects if o not in b]


def dogring(r, w, mat, n=6):
    """a sliding dog ring with its fork groove"""
    b = set(sc.objects)
    lathe([(r * 0.55, -w / 2), (r, -w / 2), (r, -w * 0.18), (r * 0.86, -w * 0.18), (r * 0.86, w * 0.18), (r, w * 0.18), (r, w / 2), (r * 0.55, w / 2)], mat, 96, closed=True)
    for sg in (1, -1):
        ring_of(put(box(r * 0.30, r * 0.34, w * 0.4, mat, 0.012), T(r * 0.76, 0, sg * w * 0.6)), n)
    return [o for o in sc.objects if o not in b]


def p_gear():
    """a close-ratio set: two shafts in mesh"""
    a = [(-0.78, 0.30, 20, 0.22, 14, 'steel'), (-0.42, 0.38, 26, 0.22, 14, 'steel'), (0.14, 0.47, 32, 0.22, 14, 'steel'), (0.50, 0.54, 36, 0.20, 14, 'steel')]
    D = 0.98
    c = [(z, D - r, max(12, round(n * (D - r) / r)), w, -h * r / (D - r), m) for z, r, n, w, h, m in a]
    s1 = shaft_gears(a) + put(dogring(0.27, 0.20, 'ano_gold'), T(0, 0, -0.14))
    s2 = shaft_gears(c) + put(dogring(0.25, 0.20, 'ano_gold'), T(0, 0, -0.14))
    put(s2, T(0.70, -D * 0.70, 0) @ R('Z', 5))
    for z in (-1.0, 0.72):
        for x, y in ((0, 0), (0.70, -D * 0.70)):  # ball bearings
            b = [cyl(0.25, 0.11, 'steel_m', hole=0.215, z=z - 0.055, seg=80, ch=0.01), cyl(0.155, 0.11, 'steel_m', hole=0.11, z=z - 0.055, seg=80, ch=0.01), cyl(0.21, 0.05, 'brass', hole=0.16, z=z - 0.025, seg=80)]
            put(b, T(x, y, 0))
    put(list(sc.objects), R('Y', 90))
    return dict(az=-32, el=30, floor=False, roll=-16)


def gearcase(L, prof, mat, z0=0.0, ribs=9, rib=0.045, seg=48):
    """a cast gearbox case round Z: prof = [(z, half width, half height, corner)], with ribs round it"""
    rings = []
    for z, w, h, r in prof:
        rings.append([(x, y, z0 + z) for x, y in rrect(2 * w, 2 * h, min(r, w, h) * 0.999, n=11)])
    loft(rings, mat, smooth=40)
    zs = [p[0] for p in prof]

    def at(z):
        return [float(np.interp(z, zs, [p[i] for p in prof])) for i in (1, 2, 3)]
    for i in range(ribs):
        z = zs[0] + (zs[-1] - zs[0]) * (i + 0.7) / (ribs + 0.4)
        w, h, r = at(z)
        w, h = w + rib, h + rib
        plate([rrect(2 * w, 2 * h, min(r + rib, w, h) * 0.999, n=11)], 0.040, mat, 0.008, z=z0 + z)
    for a in (0.35, -0.35):  # long ribs
        for sx in (1, -1):
            n = 10
            pts = []
            for i in range(n + 1):
                z = zs[0] + (zs[-1] - zs[0]) * i / n
                w, h, r = at(z)
                pts.append((sx * (w + rib * 0.6), h * a, z0 + z))
            sweep(pts, 0.024, mat, seg=10)


def bellhousing(r0, r1, L, mat, z=0, bolts=11):
    """a bell round Z: its big flange at z + L"""
    lathe([(r1, z), (r1 + 0.03, z + 0.10), (r0 - 0.10, z + L * 0.75), (r0 - 0.03, z + L - 0.07), (r0 + 0.02, z + L - 0.06), (r0 + 0.02, z + L), (r0 - 0.05, z + L), (r0 - 0.07, z + L * 0.8), (r1 - 0.02, z + 0.14), (0.16, z + 0.12)], mat, 160)
    for i in range(bolts):
        a = math.radians(360 / bolts * i + 8)
        x, y = (r0 + 0.02) * cos(a), (r0 + 0.02) * sin(a)
        put([cyl(0.070, 0.12, mat, z=z + L - 0.12, ch=0.01, seg=40), cyl(0.030, 0.004, 'hole', z=z + L, seg=24)], T(x, y, 0))
        put(box(r0 * 0.40, 0.030, 0.045, mat, 0.01), R('Z', math.degrees(a)) @ T(r0 * 0.83, 0, z + L * 0.52) @ R('Y', -math.degrees(math.atan2(L * 0.6, r0 - r1 - 0.05))))


def p_seq():
    """a sequential gearbox along X: bell at -X, billet case, shift tower with its rod"""
    k = 'ano_purple'
    bellhousing(0.72, 0.46, 0.44, 'cast_bright', 0.62)
    put([cyl(0.05, 0.60, 'steel_m', z=0.70, seg=48, ch=0.01), gear(0.075, 16, 0.26, 'steel', bore=0.03, z=1.18)], T())
    lathe([(0.17, 0.72), (0.17, 0.80), (0.10, 0.82), (0.10, 1.0), (0.06, 1.0)], 'alu_t', 64)
    # middle: three milled case sections with flanges and through bolts
    zs = (0.62, 0.12, -0.36, -0.84)
    for i in range(3):
        a, c = zs[i], zs[i + 1]
        plate([rrect(0.92, 1.02, 0.16)], a - c - 0.10, k, 0.02, z=(a + c) / 2)
        for y in (-0.30, 0, 0.30):  # pockets
            for sx in (1, -1):
                put(box(0.05, 0.19, (a - c) * 0.56, 'black_m', 0.02), T(sx * 0.452, y, (a + c) / 2))
                put(box(0.03, 0.12, (a - c) * 0.40, k, 0.012), T(sx * 0.474, y, (a + c) / 2))
    for z in zs:
        plate([rrect(1.06, 1.16, 0.20)], 0.085, k if z not in (zs[0], zs[-1]) else 'alu', 0.014, z=z)
        for x, y in ((-0.47, 0.30), (0.47, 0.30), (-0.47, -0.30), (0.47, -0.30), (-0.47, 0), (0.47, 0), (-0.25, 0.53), (0.25, 0.53), (0, 0.53)):
            put(bolt(0.032), T(x, y, z - 0.042) @ R('X', 180))
    # tail and output flange
    b = set(sc.objects)
    lathe([(0.42, 0), (0.40, 0.06), (0.26, 0.24), (0.22, 0.52), (0.25, 0.54), (0.25, 0.62), (0.12, 0.62)], 'cast_bright', 96)
    ring_of(put(box(0.18, 0.035, 0.42, 'cast_bright', 0.012), T(0.30, 0, 0.20) @ R('Y', -20)), 8)
    lathe([(0, 0.76), (0.16, 0.76), (0.17, 0.74), (0.27, 0.74), (0.28, 0.72), (0.28, 0.66), (0.12, 0.64), (0.12, 0.58)], 'steel_m', 96)
    for i in range(6):
        a = math.radians(60 * i)
        put(cyl(0.028, 0.005, 'hole', z=0.739, seg=24), T(0.215 * cos(a), 0.215 * sin(a), 0))
    put([o for o in sc.objects if o not in b], T(0, 0, zs[-1] - 0.04) @ R('X', 180))
    # shift tower on top (+Y): turned drum housing, rod, sensor
    b = set(sc.objects)
    plate([rrect(0.44, 0.62, 0.08)], 0.07, 'alu', 0.012, z=0.03)
    for x, y in ((-0.17, 0.26), (0.17, 0.26), (-0.17, -0.26), (0.17, -0.26)):
        bolt(0.030, (x, y, 0.065))
    lathe([(0.17, 0.06), (0.17, 0.10), (0.145, 0.12), (0.145, 0.30), (0.10, 0.33), (0, 0.33)], 'alu_t', 80)
    put([cyl(0.045, 0.55, 'steel_m', seg=40, ch=0.006), cyl(0.085, 0.10, 'ano_gold', z=0.50, ch=0.014, seg=48)], T(0, 0.02, 0.22) @ R('X', -90))
    put([cyl(0.05, 0.16, 'black', ch=0.01, seg=40)], T(0.14, 0, 0.20) @ R('Y', 90))
    p = spline([(0.30, 0, 0.20), (0.42, 0.05, 0.22), (0.46, 0.24, 0.12), (0.47, 0.60, 0.02), (0.47, 0.80, 0.02)], 12)
    sweep(p, 0.026, 'rubber', seg=16)
    put([o for o in sc.objects if o not in b], T(0, 0.58, -0.12) @ R('X', -90))
    fitting(0.07, (0.50, -0.38, 0.36), (1, 0, 0), 'ano_blue', 'ano_red')
    fitting(0.07, (0.50, -0.38, -0.60), (1, 0, 0), 'ano_blue', 'ano_red')
    put(list(sc.objects), R('Z', -90) @ R('X', 90))
    return dict(az=-40, el=24)


def p_dct():
    """a dual-clutch gearbox: the open bell with the two clutch packs, one inside the other"""
    bellhousing(0.98, 0.62, 0.52, 'cast_bright', 0.0, bolts=14)
    gearcase(1.2, [(-1.35, 0.42, 0.40, 0.18), (-1.25, 0.52, 0.48, 0.2), (-0.5, 0.60, 0.56, 0.24), (0.0, 0.66, 0.62, 0.4), (0.12, 0.66, 0.66, 0.66)], 'cast_bright', ribs=8)
    # outer pack (blue basket), inner pack (red)
    def pack(r1, r0, col, z, teeth):
        h = []
        for i in range(teeth):
            a = 2 * pi * i / teeth
            h.append([(x * cos(a) - y * sin(a), x * sin(a) + y * cos(a)) for x, y in rrect(0.05, r1 * 0.13, 0.02, r1 - 0.045, 0)])
        plate([circle(r1, 160), circle(r0, 96)] + h, 0.05, col, 0.010, z=z)
        for k in range(5):
            plate([circle(r1 * 0.90, 128), circle(r0 * 1.05, 96)], 0.018, 'friction' if k % 2 else 'steel_m', 0.003, z=z - 0.05 - 0.034 * k)
        ring_of(put(box(0.05, r1 * 0.12, 0.30, col, 0.012), T(r1 - 0.01, 0, z - 0.14)), teeth)
        lathe([(r1 - 0.06, z + 0.03), (r1 + 0.012, z + 0.03), (r1 + 0.018, z + 0.02), (r1 + 0.018, z - 0.02), (r1 - 0.06, z - 0.02)], 'steel_m', 160, closed=True)
    pack(0.80, 0.52, 'ano_blue', 0.44, 18)
    pack(0.50, 0.22, 'ano_red', 0.52, 14)
    lathe([(0.24, 0.50), (0.22, 0.56), (0.13, 0.57), (0.12, 0.62), (0.12, 0.80), (0.07, 0.80), (0.07, 0.70)], 'steel_m', 96)
    gear(0.075, 18, 0.34, 'steel', bore=0.03, z=0.86)
    # control unit on top
    put(box(0.60, 0.18, 0.62, 'black_m', 0.03), T(0.0, 0.66, -0.62))
    for i in range(6):
        put(box(0.50, 0.05, 0.035, 'black_m', 0.01), T(0, 0.765, -0.86 + i * 0.10))
    fitting(0.07, (-0.62, 0.18, -0.30), (-1, 0, 0), 'ano_blue', 'ano_blue')
    fitting(0.07, (-0.62, 0.18, -0.66), (-1, 0, 0), 'ano_red', 'ano_red')
    put(list(sc.objects), R('X', 90))
    return dict(az=-42, el=16)


def p_clutch():
    """a twin-plate clutch: the coloured cover with its spring fingers in front, plates and flywheel behind"""
    col = 'ano_purple'
    h = [circle(0.055, 32, 0.80 * cos(math.radians(60 * i + 30)), 0.80 * sin(math.radians(60 * i + 30))) for i in range(6)]
    out = []
    for i in range(240):  # cover: a round rim with six cut-outs
        a = 2 * pi * i / 240
        k = max(0, cos(6 * a)) ** 0.5
        out.append(((0.96 - 0.085 * k) * cos(a), (0.96 - 0.085 * k) * sin(a)))
    plate([out, circle(0.60, 128)], 0.10, col, 0.02, z=0.38)
    lathe([(0.60, 0.43), (0.74, 0.43), (0.72, 0.47), (0.66, 0.485), (0.59, 0.485), (0.565, 0.46), (0.56, 0.38), (0.60, 0.34)], col, 160, closed=True)
    # diaphragm spring: 18 fingers rising to the middle
    n = 18
    for i in range(n):
        rings = []
        for k in range(8):
            t = k / 7
            r = 0.60 - t * 0.40
            w = r * math.tan(pi / n) * (0.90 if t > 0.25 else 0.99)
            z = 0.40 + 0.085 * t
            rings.append([(r, w, z), (r, -w, z), (r, -w, z - 0.022), (r, w, z - 0.022)])
        put(loft(rings, 'gun', smooth=20), R('Z', 360 / n * i))
    ring_of(put(cyl(0.030, 0.06, 'steel_m', z=0.44, ch=0.01, seg=32), T(0.565, 0, 0)), 9)
    # behind: pressure plate, two discs, the middle plate, the flywheel
    for z, r, m, t in ((0.28, 0.86, 'steel_m', 0.07), (0.215, 0.80, 'friction', 0.045), (0.155, 0.88, 'steel_m', 0.06), (0.095, 0.80, 'friction', 0.045)):
        plate([circle(r, 160), circle(0.30, 64)], t, m, 0.006, z=z)
    ring_of(put(box(0.10, 0.17, 0.30, col, 0.016), T(0.90, 0, 0.20)), 6, start=30)
    for i in range(6):
        a = math.radians(60 * i + 30)
        bolt(0.045, (0.80 * cos(a), 0.80 * sin(a), 0.43), mat='ano_gold')
        for q in (-13, 13):
            bolt(0.034, (0.885 * cos(a + math.radians(q)), 0.885 * sin(a + math.radians(q)), 0.43), mat='steel')
    lathe([(0.3, 0.07), (1.0, 0.07), (1.01, 0.06), (1.01, -0.08), (0.99, -0.10), (0.3, -0.10)], 'steel_m', 160, closed=True)
    gear(1.12, 84, 0.13, 'steel_d', bore=0.90, z=0.03, depth=0.075, face='steel_d')
    # splined hub of the disc in the middle
    lathe([(0.145, 0.42), (0.145, 0.20), (0.24, 0.18)], 'steel_m', 96)
    put(gear(0.150, 20, 0.22, 'steel_m', bore=0.09), T(0, 0, 0.33))
    cyl(0.088, 0.02, 'hole', z=0.30, seg=48)
    put(list(sc.objects), R('X', 90))
    return dict(az=-32, el=14)


def p_fly():
    """a light flywheel: starter teeth, pockets milled out, dowels"""
    gear(1.09, 84, 0.13, 'steel_d', bore=0.93, z=-0.02, depth=0.075, face='steel_d')
    h = []
    for i in range(12):
        a = math.radians(30 * i)
        pts = []
        for k in range(9):
            q = a + math.radians(-10 + 20 * k / 8)
            pts.append((0.80 * cos(q), 0.80 * sin(q)))
        for k in range(9):
            q = a + math.radians(7 - 14 * k / 8)
            pts.append((0.58 * cos(q), 0.58 * sin(q)))
        h.append(pts)
    plate([circle(0.94, 200), circle(0.10, 48)] + h, 0.10, 'alu_t', 0.012)
    lathe([(0.82, 0.05), (0.90, 0.05), (0.925, 0.085), (0.90, 0.10), (0.84, 0.10)], 'alu_t', 200)
    lathe([(0.34, 0.05), (0.57, 0.05), (0.56, 0.095), (0.36, 0.095)], 'disc', 200, closed=True)
    lathe([(0.10, 0.12), (0.115, 0.13), (0.29, 0.13), (0.30, 0.12), (0.30, -0.02), (0.10, -0.02)], 'ano_blue', 128, closed=True)
    for i in range(8):
        a = math.radians(45 * i + 10)
        bolt(0.034, (0.215 * cos(a), 0.215 * sin(a), 0.13), mat='ano_gold')
    for i in range(6):
        a = math.radians(60 * i + 15)
        put(cyl(0.028, 0.08, 'steel_m', z=0.09, ch=0.008, seg=32), T(0.87 * cos(a), 0.87 * sin(a), 0))
        put(cyl(0.022, 0.004, 'hole', z=0.0995, seg=24), T(0.87 * cos(a + 0.2), 0.87 * sin(a + 0.2), 0))
    put(list(sc.objects), R('X', 90))
    return dict(az=-36, el=12)


def p_lsd():
    """a plate limited-slip differential, one side cut open over its plates"""
    b = 'steel_d'
    lathe([(0.24, 1.02), (0.30, 1.0), (0.30, 0.78), (0.34, 0.74), (0.52, 0.66), (0.60, 0.58)], 'steel_m', 128)
    o = lathe([(0.60, 0.60), (0.66, 0.58), (0.68, 0.54), (0.68, -0.36), (0.74, -0.42), (0.58, -0.42), (0.58, 0.60)], b, 160, closed=True)
    win = [put(box(0.60, 0.50, 0.62, 'steel_m', 0.10), R('Z', a) @ T(0.80, 0, 0.10)) for a in (-90, 0, 90, 180)]
    cut(o, win)
    for i in range(14):  # plates seen through the windows
        z = 0.50 - i * 0.034
        if 4 <= i < 9:
            continue
        cyl(0.555 if i % 2 else 0.54, 0.020, 'friction' if i % 2 else 'steel_m', hole=0.25, z=z - 0.1, seg=96)
    lathe([(0.25, 0.30), (0.53, 0.28), (0.53, -0.02), (0.25, -0.02)], 'ano_gold', 96, closed=True)
    ring_of(put(cyl(0.085, 0.62, 'steel_m', z=0.0, seg=48, ch=0.01), T(0, 0, 0.13) @ R('Y', 90)), 4)
    # the ring gear flange with its bolts
    h = [circle(0.050, 32, 0.92 * cos(math.radians(36 * i)), 0.92 * sin(math.radians(36 * i))) for i in range(10)]
    plate([circle(1.05, 200), circle(0.5, 96)] + h, 0.13, 'steel_m', 0.016, z=-0.48)
    for i in range(10):
        a = math.radians(36 * i + 18)
        bolt(0.056, (0.80 * cos(a), 0.80 * sin(a), -0.415), mat='steel', kind='hex')
    lathe([(0.60, -0.55), (0.46, -0.62), (0.36, -0.68), (0.30, -0.70), (0.30, -0.95), (0.24, -0.97)], 'steel_m', 128)
    # bearing on the snout, spline inside
    cyl(0.40, 0.14, 'steel_m', hole=0.36, z=0.80, seg=96, ch=0.012)
    cyl(0.36, 0.10, 'brass', hole=0.33, z=0.82, seg=96)
    cyl(0.33, 0.14, 'steel_m', hole=0.29, z=0.80, seg=96, ch=0.012)
    put(gear(0.245, 26, 0.30, 'steel_m', bore=0.17), T(0, 0, 0.86))
    cyl(0.172, 0.01, 'hole', z=0.72, seg=48)
    put(list(sc.objects), R('X', 62) @ R('Z', 45))
    return dict(az=-36, el=12, floor=False)


def bevel_gear(r1, r0, h, teeth, spiral, mat, body, inside, z=0):
    """a crown wheel / pinion: teeth on a cone from r1 (z) to r0 (z + h)"""
    tooth = [(-0.5, 0), (-0.22, 0.05), (-0.12, 0.95), (0.12, 0.95), (0.22, 0.05)]
    m = 14
    dep = 2.0 * r1 / teeth
    slope = math.atan2(h, r1 - r0)
    nr, nz = sin(slope), cos(slope)
    vs, fs = [], []
    n = teeth * len(tooth)
    for i in range(m + 1):
        t = i / m
        r, zz = r1 + (r0 - r1) * t, z + h * t
        dd = dep * (r / r1) ** 0.5
        for k in range(teeth):
            for x, y in tooth:
                a = 2 * pi * (k + x) / teeth + math.radians(spiral) * t + math.radians(spiral) * 0.35 * t * t
                vs.append(((r + nr * dd * y) * cos(a), (r + nr * dd * y) * sin(a), zz + nz * dd * y))
    for i in range(m):
        for j in range(n):
            fs.append((i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j))
    g = mesh(vs, fs, mat, smooth=25)
    return [g, lathe([(r1 * 1.0, z - 0.0), (r1 * 1.03, z - 0.02), (r1 * 1.03, z - body), (inside, z - body), (inside, z + h * 0.9), (r0 * 0.995, z + h * 0.995)], 'steel_m', 200)]


def p_final():
    """crown wheel and pinion"""
    bevel_gear(1.0, 0.60, 0.13, 41, 32, 'steel', 0.20, 0.52)
    h = 10
    for i in range(h):
        a = math.radians(360 / h * i)
        bolt(0.050, (0.545 * cos(a) * 1.0, 0.545 * sin(a), 0.115), mat='black_m')
    b = set(sc.objects)
    # pinion: round Z, small end at +Z
    bevel_gear(0.36, 0.215, 0.40, 11, -46, 'steel', 0.05, 0.05)
    lathe([(0.30, -0.05), (0.20, -0.10), (0.20, -0.34), (0.17, -0.36), (0.17, -0.80), (0.135, -0.82), (0.135, -0.98)], 'steel_m', 96)
    cyl(0.31, 0.16, 'steel_m', hole=0.27, z=-0.32, seg=96, ch=0.012)
    cyl(0.27, 0.12, 'brass', hole=0.21, z=-0.30, seg=96)
    put(gear(0.140, 22, 0.34, 'steel', bore=0.05), T(0, 0, -1.10))
    cyl(0.10, 0.20, 'steel_m', z=-1.46, seg=48, ch=0.012)
    pin = [o for o in sc.objects if o not in b]
    put(pin, T(0.18, -1.24, 0.335) @ R('X', -90) @ R('Z', 12))
    return dict(az=-34, el=46, exp=-0.4)


def p_shaft():
    """a carbon driveshaft with its joints"""
    L = 0.95
    sweep([(-L / 2, 0, 0), (0, 0, 0), (L / 2, 0, 0)], 0.215, 'carbon', seg=96)
    for sg in (1, -1):
        b = set(sc.objects)
        lathe([(0.217, -0.10), (0.232, -0.09), (0.236, 0.0), (0.225, 0.02), (0.20, 0.10), (0.15, 0.16), (0.12, 0.20), (0, 0.20)], 'alu_t', 96)
        cyl(0.238, 0.035, 'ano_red', z=-0.06, hole=0.21, seg=96, ch=0.005)
        # yoke
        for s_ in (1, -1):
            o = plate([lobes([(0.30, 0, 0.135), (0.0, 0, 0.17)])], 0.105, 'alu', 0.016)
            put(o, T(0, s_ * 0.155, 0.10) @ R('Y', -90) @ R('X', 90))
            put([cyl(0.105, 0.03, 'steel_m', ch=0.008, seg=48), cyl(0.06, 0.034, 'steel', ch=0.006, seg=48)], T(0, s_ * 0.205, 0.40) @ R('X', -90 * s_))
        # cross and the far yoke, turned a quarter
        put(cyl(0.070, 0.46, 'steel_m', z=-0.23, seg=48), T(0, 0, 0.40) @ R('X', 90))
        put(cyl(0.070, 0.46, 'steel_m', z=-0.23, seg=48), T(0, 0, 0.40) @ R('Y', 90))
        put(box(0.17, 0.17, 0.17, 'steel', 0.03), T(0, 0, 0.40))
        for s_ in (1, -1):
            o = plate([lobes([(-0.30, 0, 0.17), (0.0, 0, 0.135)])], 0.105, 'steel_m', 0.016)
            put(o, T(s_ * 0.155, 0, 0.40) @ R('Y', -90) )
            put([cyl(0.105, 0.03, 'steel_m', ch=0.008, seg=48), cyl(0.06, 0.034, 'steel', ch=0.006, seg=48)], T(s_ * 0.205, 0, 0.40) @ R('Y', 90 * s_))
        lathe([(0.14, 0.62), (0.20, 0.66), (0.34, 0.68), (0.35, 0.70), (0.35, 0.78), (0.33, 0.80), (0.12, 0.80), (0.10, 0.76), (0, 0.76)], 'steel_m', 96)
        for i in range(4):
            a = math.radians(90 * i + 45)
            put(cyl(0.034, 0.005, 'hole', z=0.7985, seg=24), T(0.255 * cos(a), 0.255 * sin(a), 0))
            bolt(0.036, (0.255 * cos(a), 0.255 * sin(a), 0.665), (0, 0, -1), kind='hex')
        put([o for o in sc.objects if o not in b], T(sg * L / 2, 0, 0) @ R('Y', 90 * sg))
    return dict(az=-36, el=20, floor=False, roll=42, exp=0.35)


def heat_at(*cs):
    """burnt colours round welds: (place 0..1, strength, width)"""
    def f(t):
        return max(min(1.0, k * math.exp(-((t - c) / w) ** 2)) for c, k, w in cs)
    return f


def vflange(at, axis, r, mat='steel_m'):
    """a V-band lip"""
    o = lathe([(r * 0.94, 0), (r * 1.16, 0), (r * 1.18, 0.02), (r * 1.10, 0.055), (r * 1.0, 0.065), (r * 0.94, 0.065)], mat, 128, closed=True)
    return put(o, T(*at) @ V(axis).to_track_quat('Z', 'Y').to_matrix().to_4x4())


def p_intake():
    """four trumpets on their throttle bodies"""
    n, st = 4, 0.50
    for i in range(n):
        b = set(sc.objects)
        pr = [(0.150, 0.0), (0.150, 0.06), (0.152, 0.40), (0.165, 0.55), (0.195, 0.66), (0.232, 0.715), (0.250, 0.720), (0.258, 0.705), (0.252, 0.690)]
        out = [(0.252, 0.690), (0.235, 0.690), (0.205, 0.645), (0.180, 0.55), (0.168, 0.40), (0.168, 0.02), (0.180, 0.0)]
        lathe(pr, 'polish', 128, smooth=50)
        lathe(out, 'ano_blue', 128, smooth=50)
        lathe([(0.169, 0.10), (0.182, 0.105), (0.182, 0.155), (0.169, 0.16)], 'steel_m', 96)
        # throttle body and its butterfly
        lathe([(0.150, 0.0), (0.21, 0.0), (0.21, -0.05), (0.185, -0.07), (0.185, -0.36), (0.21, -0.38), (0.21, -0.44), (0.150, -0.44)], 'alu', 96)
        lathe([(0.1505, 0.0), (0.1505, -0.44)], 'alu_t', 96)
        put(cyl(0.149, 0.012, 'brass', seg=64), T(0, 0, -0.16) @ R('X', 14))
        for a in (45, 135, 225, 315):
            bolt(0.020, (0.197 * cos(math.radians(a)), 0.197 * sin(math.radians(a)), 0.0))
        put([box(0.12, 0.10, 0.12, 'alu', 0.015), put(cyl(0.035, 0.10, 'ano_red', ch=0.006, seg=6), R('X', 90))], T(0, -0.20, -0.20))
        put([o for o in sc.objects if o not in b], T((i - (n - 1) / 2) * st, 0, 0))
    X = n * st
    put(cyl(0.022, X + 0.1, 'steel', seg=24), T(-X / 2 - 0.05, 0, -0.16) @ R('Y', 90))
    f = plate([rrect(X + 0.06, 0.50, 0.08)] + [circle(0.15, 48, (i - (n - 1) / 2) * st, 0) for i in range(n)], 0.06, 'ano_red', 0.012, z=-0.47)
    for i in range(n + 1):
        for y in (-0.19, 0.19):
            bolt(0.026, ((i - n / 2) * st * 0.965, y, -0.44))
    plate([rrect(X - 0.05, 0.34, 0.12)], 0.16, 'cast_bright', 0.02, z=-0.57)
    put([cyl(0.075, 0.03, 'steel_m', seg=48, ch=0.005), plate([lobes([(0, 0, 0.10), (0.20, 0.05, 0.04)])], 0.02, 'steel', 0.003, z=0.05)], T(-X / 2 - 0.0, 0, -0.16) @ R('Y', -90))
    # fuel rail in front
    put(cyl(0.060, X + 0.02, 'ano_blue', seg=48, ch=0.01), T(-X / 2 - 0.01, -0.34, -0.12) @ R('Y', 90))
    for sx in (1, -1):
        fitting(0.055, (sx * (X / 2 + 0.01), -0.34, -0.12), (sx, 0, 0), 'black_m', 'ano_red')
    for i in range(n):
        put(cyl(0.030, 0.12, 'plastic', seg=32), T((i - (n - 1) / 2) * st, -0.33, -0.15) @ R('X', 150))
    return dict(az=-32, el=30)


def p_filter():
    """a cone filter: red pleats, a wire mesh, chrome cap, rubber collar and clamp; its mouth at -Z"""
    n = 46
    r0, r1, h = 0.62, 0.40, 1.05
    rings = []
    for i in range(17):
        t = i / 16
        r = r0 + (r1 - r0) * t
        rings.append([((r - (0.075 * (j % 2))) * cos(pi * j / n), (r - (0.075 * (j % 2))) * sin(pi * j / n), h * t) for j in range(2 * n)])
    loft(rings, 'gauze', cap=False, smooth=20)
    for i in range(1, 12):  # the wire mesh over the pleats
        t = i / 12
        r = r0 + (r1 - r0) * t + 0.006
        q = []
        for j in range(4 * n):
            k = [0, 0.030, 0.062, 0.030][j % 4]
            q.append(((r - k) * cos(pi * j / 2 / n), (r - k) * sin(pi * j / 2 / n), h * t))
        sweep(q, 0.0055, 'steel', seg=6, closed=True)
    lathe([(0.36, h - 0.02), (0.44, h - 0.02), (0.455, h), (0.455, h + 0.07), (0.44, h + 0.09), (0.40, h + 0.10)], 'rubber', 128)
    lathe([(0.44, h + 0.085), (0.425, h + 0.115), (0.30, h + 0.13), (0.27, h + 0.10), (0.12, h + 0.115), (0, h + 0.12)], 'polish', 128)
    put(cyl(0.035, 0.05, 'steel', seg=6, ch=0.005), T(0, 0, h + 0.11))
    lathe([(0.55, 0.03), (0.66, 0.03), (0.68, 0.01), (0.68, -0.09), (0.66, -0.12), (0.50, -0.15), (0.43, -0.20), (0.41, -0.24), (0.41, -0.46), (0.37, -0.46), (0.37, -0.1)], 'rubber', 128)
    clamp(0.41, (0, 0, -0.36), (0, 0, 1), 0.10, a=60)
    # the pipe it sits on
    p = fillet([(0, 0, -0.30), (0, 0, -0.95), (0.95, 0, -1.25)], 0.40)
    sweep(p, 0.36, 'carbon', wall=0.02, seg=96)
    put(cyl(0.375, 0.07, 'ano_red', hole=0.335, seg=96, ch=0.01), T(0.90, 0, -1.233) @ V((0.95, 0, -0.30)).to_track_quat('Z', 'Y').to_matrix().to_4x4())
    put(list(sc.objects), R('Y', 58) @ R('Z', 0))
    return dict(az=-26, el=22)


def p_down():
    """a downpipe: V-band at the turbo, a bend, a braided flex joint, a long bend to a slotted flange"""
    r = 0.235
    a = fillet([(-0.55, 0, 1.05), (0.12, 0, 1.05), (0.12, 0, 0.30)], 0.42)
    sweep(a, r, 'ss_heat', wall=0.018, seg=80, heat=heat_at((0.0, 0.85, 0.10), (0.42, 0.55, 0.05), (1.0, 0.75, 0.08)))
    vflange((-0.56, 0, 1.05), (1, 0, 0), r)
    weld((-0.49, 0, 1.05), (1, 0, 0), r, 0.020)
    weld((0.12, 0, 0.30), (0, 0, 1), r, 0.022)
    # flex joint
    pr = [(r + 0.005, 0.30), (r + 0.050, 0.27), (r + 0.055, 0.20)]
    lathe(pr, 'steel_m', 96)
    lathe([(r + 0.055, -0.36), (r + 0.050, -0.43), (r + 0.005, -0.46)], 'steel_m', 96)
    put(list(sc.objects)[-2:], T(0.12, 0, 0))
    n = 40
    sweep([(0.12, 0, 0.21 - 0.58 * i / n) for i in range(n + 1)], lambda t: r + 0.052 + 0.022 * sin(pi * t), 'braid_f', seg=96)
    weld((0.12, 0, -0.46), (0, 0, 1), r, 0.022)
    c = fillet([(0.12, 0, -0.46), (0.12, 0, -0.98), (0.85, 0, -1.30), (1.45, 0, -1.30)], [0.34, 0.5])
    sweep(c, r, 'ss_heat', wall=0.018, seg=80, heat=heat_at((0.0, 0.7, 0.05), (0.40, 0.6, 0.035), (1.0, 0.9, 0.08)))
    f = plate([lobes([(0, 0, 0.32), (0.38, 0, 0.10), (-0.38, 0, 0.10)]), circle(r - 0.015, 64), circle(0.05, 24, 0.385, 0), circle(0.05, 24, -0.385, 0)], 0.085, 'steel_m', 0.012)
    put(f, T(1.45, 0, -1.30) @ R('Y', 90) @ R('Z', 40))
    weld((1.40, 0, -1.30), (1, 0, 0), r, 0.020)
    # sensor bung and lambda sensor
    q = [cyl(0.075, 0.08, 'steel_m', ch=0.01, seg=48), plate([circle(0.075, 6)], 0.07, 'steel', 0.008, z=0.12), cyl(0.050, 0.22, 'steel', z=0.15, ch=0.01, seg=40), cyl(0.040, 0.10, 'black', z=0.37, seg=32)]
    put(q, T(0.29, -0.10, 0.88) @ R('Y', 50) @ R('X', 30))
    p = spline([(0.62, -0.32, 1.19), (0.78, -0.42, 1.32), (0.98, -0.40, 1.18), (1.02, -0.36, 0.92)], 12)
    sweep(p, 0.026, 'plastic', seg=16)
    return dict(az=-26, el=16, floor=False)


def p_decat():
    """a metal race catalyst: polished bullet, the honeycomb seen through its open end"""
    r0, r1 = 0.30, 0.46
    pr = [(r0, -1.0), (r0, -0.78), (r0 + 0.012, -0.74), (r1 - 0.02, -0.48), (r1, -0.42), (r1, 0.42)]
    lathe([(r1 + 0.004, -0.20), (r1 + 0.008, -0.18), (r1 + 0.008, 0.18), (r1 + 0.004, 0.20)], 'steel_m', 160)
    for z in (-0.46, 0.46):
        weld((0, 0, z), (0, 0, 1), r1 - 0.004, 0.020)
    weld((0, 0, -0.76), (0, 0, 1), r0, 0.018)
    # open end toward the camera: a wide mouth with the core behind it
    lathe([(r1 - 0.004, 0.44), (r1 + 0.03, 0.47), (r1 + 0.03, 0.55), (r1 - 0.03, 0.55), (r1 - 0.035, 0.30)], 'steel_m', 160)
    lathe(pr, 'ss_heat', 160, smooth=50, heat=lambda r, z: max(0.85 * math.exp(-((abs(z) - 0.46) / 0.12) ** 2), 0.95 * math.exp(-((z + 0.98) / 0.16) ** 2)))
    # honeycomb: wavy foil wound in rings
    k = 13
    R1 = r1 - 0.035
    for i in range(k):
        r = 0.035 + (R1 - 0.035) * i / k
        dr = (R1 - 0.035) / k
        n = max(6, int(2 * pi * (r + dr / 2) / (dr * 0.95)))
        m = n * 8
        w = [((r + dr / 2 + dr * 0.46 * sin(2 * pi * j * n / m)) * cos(2 * pi * j / m), (r + dr / 2 + dr * 0.46 * sin(2 * pi * j * n / m)) * sin(2 * pi * j / m), 0) for j in range(m)]
        vs = [(x, y, 0.47) for x, y, _ in w] + [(x, y, 0.30) for x, y, _ in w]
        o = mesh(vs, [(j, (j + 1) % m, m + (j + 1) % m, m + j) for j in range(m)], 'steel', smooth=60)
        s_ = o.modifiers.new('s', 'SOLIDIFY')
        s_.thickness = 0.0045
        cyl(r + 0.003, 0.17, 'steel', hole=r - 0.003, z=0.30, seg=96)
    cyl(R1, 0.01, 'hole', z=0.29, seg=96)
    vflange((0, 0, -1.03), (0, 0, 1), r0)
    q = [cyl(0.085, 0.07, 'steel_m', ch=0.01, seg=48), plate([circle(0.065, 6)], 0.06, 'steel', 0.006, z=0.10)]
    put(q, T(0, -0.36, -0.64) @ R('X', 90) @ R('X', 25))
    put(list(sc.objects), R('X', 90))
    return dict(az=-48, el=16)


def p_straight():
    """a titanium X-pipe, every weld burnt blue"""
    r = 0.165
    H = heat_at((0.0, 0.95, 0.045), (0.30, 0.85, 0.035), (0.50, 0.9, 0.05), (0.70, 0.85, 0.035), (1.0, 0.95, 0.045))
    X, s_ = 1.25, 0.46
    for sg in (1, -1):
        p = dense(fillet([(-X, sg * s_, 0), (-0.52, sg * s_, 0), (-0.02, sg * 0.10, 0), (0.02, sg * 0.10, 0), (0.52, sg * s_, 0), (X, sg * s_, 0)], [0.55, 0.3, 0.3, 0.55]), 0.03)
        sweep(p, r, 'ti_heat', wall=0.014, seg=72, heat=H)
        for x in (-0.66, 0.66):
            weld((x, sg * s_, 0), (1, 0, 0), r, 0.016)
        for sx in (1, -1):
            weld((sx * (X - 0.09), sg * s_, 0), (1, 0, 0), r, 0.015)
            f = plate([lobes([(0, 0, 0.22), (0.27, 0, 0.075), (-0.27, 0, 0.075)]), circle(r - 0.01, 64), circle(0.036, 24, 0.272, 0), circle(0.036, 24, -0.272, 0)], 0.06, 'steel_m', 0.01)
            put(f, T(sx * X, sg * s_, 0) @ R('Y', 90) @ R('Z', 0))
    # the seam where the two meet
    o = [(0, 0.0, r * 1.02 * sin(a)) for a in [0]]
    n = 90
    p = [(0.27 * cos(2 * pi * i / n), 0, r * 1.0 * sin(2 * pi * i / n)) for i in range(n)]
    sweep(p, lambda t: 0.017 * (0.8 + 0.3 * abs(sin(pi * 30 * t))), 'weld', seg=10, closed=True)
    # hangers
    for sx in (1, -1):
        p = fillet([(sx * 0.86, -s_ - 0.10, 0.08), (sx * 0.86, -s_ - 0.22, 0.20), (sx * 0.62, -s_ - 0.22, 0.20)], 0.05)
        sweep(p, 0.026, 'steel', seg=16)
    return dict(az=-32, el=40, roll=-10, exp=-0.25)


def tip(r, L, mat='ti_heat', slant=12, inner=True):
    """a burnt tip along Z, its mouth at z = L"""
    b = set(sc.objects)
    hot = lambda t: float(np.interp(t, [0, 0.35, 0.55, 0.72, 0.85, 0.95, 1.0], [0, 0.0, 0.25, 0.48, 0.66, 0.78, 0.86]))
    n = 60
    vs, uv, ht, fs = [], [], [], []
    m = 128
    pr = []
    for i in range(n + 1):
        t = i / n
        pr.append((r * (0.80 + 0.20 * min(1, t / 0.18) ** 0.6), t * L, hot(t)))
    pr += [(r * 1.015, L + 0.004, 0.86), (r * 1.018, L + 0.020, 0.84), (r * 1.0, L + 0.034, 0.80), (r * 0.965, L + 0.026, 0.78)]
    for i in range(30):
        t = 1 - i / 30 * 0.8
        pr.append((r * (0.93 - 0.05 * (1 - t)), t * L, 0.72 * t))
    for q, z, h in pr:
        for j in range(m):
            a = 2 * pi * j / m
            vs.append((q * cos(a), q * sin(a), z + math.tan(math.radians(slant)) * q * sin(a) * (z / L) ** 3))
            ht.append(h)
    k = len(pr)
    fs = [(i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j) for i in range(k - 1) for j in range(m)]
    mesh(vs, fs, mat, None, ht, 50)
    # the soot-dark inner pipe with its slots
    lathe([(r * 0.66, L * 0.84), (r * 0.62, L * 0.84), (r * 0.62, 0.0)], 'steel_d', 96)
    lathe([(r * 0.66, L * 0.84), (r * 0.66, 0.0)], 'steel_m', 96)
    cyl(r * 0.9, 0.01, 'hole', z=L * 0.30, seg=64)
    return [o for o in sc.objects if o not in b]


def p_tips():
    """four burnt tips on two Y-pipes"""
    for sx in (1, -1):
        for s_ in (1, -1):
            x = sx * 0.62 + s_ * 0.275
            put(tip(0.245, 0.92), T(x, 0, 0))
            p = fillet([(sx * 0.62, 0, -0.62), (sx * 0.62 + s_ * 0.03, 0, -0.44), (x, 0, -0.14), (x, 0, 0.04)], [0.2, 0.25])
            sweep(p, 0.172, 'ti_heat', seg=64, heat=heat_at((1.0, 0.7, 0.15), (0.2, 0.5, 0.12)))
            weld((x, 0, 0.0), (0, 0, 1), 0.196, 0.016)
        sweep([(sx * 0.62, 0, -1.0), (sx * 0.62, 0, -0.5)], 0.19, 'ti_heat', wall=0.015, seg=72, heat=heat_at((1.0, 0.8, 0.25)))
        weld((sx * 0.62, 0, -0.60), (0, 0, 1), 0.19, 0.016)
        clamp(0.19, (sx * 0.62, 0, -0.82), (0, 0, 1), 0.12, a=200)
    put(list(sc.objects), R('X', 90) @ R('Z', 0))
    return dict(az=-34, el=14)


def p_mdelete():
    """a titanium can with its burnt tip"""
    r = 0.40
    lathe([(0.16, -0.72), (0.20, -0.70), (r - 0.03, -0.60), (r, -0.57)], 'ti_heat', 160, heat=lambda q, z: 0.75 * (1 - (q - 0.16) / 0.3))
    lathe([(r, -0.58), (r, 0.58)], 'ti_heat', 160, heat=lambda q, z: 0)
    for sg in (1, -1):
        lathe([(r + 0.002, sg * 0.44), (r + 0.014, sg * 0.45), (r + 0.014, sg * 0.56), (r + 0.002, sg * 0.57)], 'steel_m', 160)
        ring_of(put(cyl(0.013, 0.012, 'steel_d', seg=16, ch=0.004), T(r + 0.013, 0, sg * 0.505) @ R('Y', 90)), 28)
    lathe([(r, 0.57), (r - 0.03, 0.60), (0.22, 0.70), (0.20, 0.72)], 'ti_heat', 160, heat=lambda q, z: 0.8 * (1 - (q - 0.2) / 0.3))
    lathe([(0.16, -1.0), (0.16, -0.70)], 'ti_heat', 96, heat=lambda q, z: 0.8 * math.exp(-((z + 0.72) / 0.12) ** 2))
    weld((0, 0, -0.71), (0, 0, 1), 0.165, 0.016)
    weld((0, 0, 0.715), (0, 0, 1), 0.205, 0.016)
    put(tip(0.27, 0.62, slant=0), T(0, 0, 0.72))
    # the riveted plain plate and the hanger strap
    put(lathe([(r + 0.005, -0.10), (r + 0.010, -0.09), (r + 0.010, 0.09), (r + 0.005, 0.10)], 'black_m', 48, arc=64), R('Z', -122))
    lathe([(r + 0.003, -0.30), (r + 0.022, -0.295), (r + 0.022, -0.225), (r + 0.003, -0.22)], 'ano_red', 160)
    put([box(0.10, 0.08, 0.07, 'ano_red', 0.012)], T(0, r + 0.05, -0.26))
    f = plate([lobes([(0, 0, 0.21), (0.26, 0, 0.07), (-0.26, 0, 0.07)]), circle(0.145, 64), circle(0.036, 24, 0.262, 0), circle(0.036, 24, -0.262, 0)], 0.055, 'steel_m', 0.01, z=-1.0)
    put(list(sc.objects), R('X', 90))
    return dict(az=-46, el=16)


def knurl(r, h, col, z=0, n=24, notch=True):
    """a slotted spanner collar round Z"""
    b = set(sc.objects)
    o = []
    for i in range(n):
        for x, y in ((-0.5, 0), (-0.22, 0), (-0.16, -1), (0.16, -1), (0.22, 0)) if notch else ((-0.5, 0),):
            a = 2 * pi * (i + x) / n
            o.append(((r + y * r * 0.09) * cos(a), (r + y * r * 0.09) * sin(a)))
    plate([o, circle(r * 0.55, 64)], h, col, 0.008, z=z + h / 2)
    return [q for q in sc.objects if q not in b]


def damper(spring_='spring_red', col='ano_gold', L=2.3):
    """a threaded coilover standing on z = 0"""
    b = set(sc.objects)
    # lower mount with its bush
    put([cyl(0.13, 0.20, 'alu', z=-0.10, hole=0.075, seg=64, ch=0.01), cyl(0.074, 0.22, 'black', z=-0.11, hole=0.045, seg=48), cyl(0.045, 0.26, 'steel_m', z=-0.13, hole=0.028, seg=32)], T(0, 0, 0.10) @ R('X', 90))
    lathe([(0.08, 0.18), (0.13, 0.22), (0.17, 0.26), (0.17, 0.34), (0.155, 0.35)], 'alu_t', 80)
    # threaded body
    pr = [(0.150, 0.34)]
    z = 0.36
    while z < 1.10:
        pr += [(0.156, z), (0.142, z + 0.011)]
        z += 0.022
    lathe(pr + [(0.150, z), (0.10, z + 0.01)], 'steel', 96, smooth=15)
    knurl(0.215, 0.07, col, 0.42)
    knurl(0.215, 0.07, col, 0.505)
    knurl(0.255, 0.09, col, 0.66, n=18)
    lathe([(0.15, 0.75), (0.29, 0.75), (0.29, 0.775), (0.24, 0.79), (0.235, 0.84), (0.15, 0.84)], 'steel_m', 96)
    # spring and its top seat
    put(coil_spring(0.262, 0.042, 6.2, 1.12, spring_), T(0, 0, 0.778))
    lathe([(0.05, 1.90), (0.30, 1.90), (0.31, 1.915), (0.31, 1.95), (0.22, 1.98), (0.05, 1.98)], col, 96)
    # shaft, bump stop, boot
    cyl(0.050, 0.9, 'polish', z=1.05, seg=48)
    lathe([(0.05, 1.62), (0.10, 1.63), (0.115, 1.68), (0.095, 1.72), (0.115, 1.77), (0.095, 1.81), (0.115, 1.86), (0.10, 1.90)], 'yellow_pl', 64, smooth=60)
    # pillow-ball top mount
    plate([lobes([(0.27 * cos(a), 0.27 * sin(a), 0.10) for a in (pi / 2, pi / 2 + 2 * pi / 3, pi / 2 + 4 * pi / 3)]), circle(0.10, 48)], 0.07, 'black_m', 0.012, z=2.03)
    lathe([(0.075, 2.06), (0.13, 2.06), (0.14, 2.075), (0.14, 2.10), (0.125, 2.11), (0.075, 2.11)], col, 64, closed=True)
    lathe([(0.03, 2.13)] + [(0.078 * cos(a), 2.085 + 0.078 * sin(a)) for a in (0.6, 0.4, 0.2, 0, -0.3)], 'polish', 48, smooth=70)
    cyl(0.032, 0.20, 'steel', z=2.08, seg=32, ch=0.004)
    put(plate([circle(0.062, 6)], 0.05, 'steel', 0.005), T(0, 0, 2.17))
    lathe([(0.035, 2.27), (0.048, 2.27), (0.055, 2.28), (0.055, 2.34), (0.045, 2.355), (0, 2.355)], 'ano_red', 40)
    for a in (pi / 2, pi / 2 + 2 * pi / 3, pi / 2 + 4 * pi / 3):
        put(cyl(0.030, 0.17, 'steel', seg=24, ch=0.006), T(0.29 * cos(a), 0.29 * sin(a), 2.06))
    return [q for q in sc.objects if q not in b]


def p_coil():
    a = damper()
    c = dup(a, T(0.72, 0.42, 0) @ R('Z', 70))
    return dict(az=-20, el=10, floor=False, roll=-22)


def p_springs():
    for x, y, a, c in ((-0.50, 0, 20, 'spring_red'), (0.50, 0.05, 200, 'spring_red')):
        put(coil_spring(0.38, 0.060, 5.2, 1.42, c, dead=1.0, seg=32), T(x, y, 0) @ R('Z', a))
    return dict(az=0, el=17)


def p_air():
    """an air strut: the rubber bellows, a threaded body, beside it a polished tank"""
    b = set(sc.objects)
    d = damper()
    for o in list(d):
        if len(o.data.materials) and o.data.materials[0].name in ('spring_red', 'yellow_pl'):
            bpy.data.objects.remove(o)
    pr = [(0.20, 0.80), (0.285, 0.82), (0.30, 0.90), (0.30, 1.0), (0.34, 1.02), (0.38, 1.10)]
    for i in range(3):
        z = 1.10 + i * 0.255
        pr += [(0.385, z + 0.02), (0.415, z + 0.12), (0.385, z + 0.22), (0.325, z + 0.24), (0.325, z + 0.25)]
    lathe(pr[:-2] + [(0.34, 1.85), (0.30, 1.90)], 'rubber', 128, smooth=60)
    for z in (1.348, 1.603):
        lathe([(0.325, z - 0.022), (0.352, z - 0.02), (0.358, z), (0.352, z + 0.02), (0.325, z + 0.022)], 'steel_m', 128, smooth=60)
    lathe([(0.302, 0.90), (0.316, 0.905), (0.316, 0.975), (0.302, 0.98)], 'ano_gold', 128)
    put([o for o in sc.objects if o not in b], T(0, 0, 0))
    b2 = set(sc.objects)
    r = 0.36
    n = 12
    dome = [(r * cos(pi / 2 * i / n), 0.62 + 0.20 * sin(pi / 2 * i / n)) for i in range(n + 1)]
    lathe([(x, -z) for x, z in dome[::-1]] + dome, 'gun', 160, smooth=60)
    for z in (-0.60, 0.60):
        weld((0, 0, z), (0, 0, 1), r, 0.012)
    for sg in (1, -1):
        put(cyl(0.07, 0.05, 'steel_m', seg=48, ch=0.008), T(0, 0, sg * 0.80) @ (R('X', 180) if sg < 0 else Matrix()))
        fitting(0.050, (0, 0, sg * 0.83), (0, 0, sg), 'ano_blue', 'ano_red')
        put(box(0.10, 0.46, 0.05, 'black_m', 0.012), T(-r - 0.09, 0, sg * 0.36) @ R('Z', 0))
    put([o for o in sc.objects if o not in b2], T(0.88, 0.45, 0.40) @ R('Y', 0))
    p = spline([(0.88, 0.45, 1.32), (0.86, 0.40, 1.60), (0.62, 0.20, 1.98), (0.34, 0.02, 2.02), (0.22, 0, 1.98)], 16)
    sweep(p, 0.030, 'silicone_blue', seg=20)
    return dict(az=-22, el=12)


def rose(r, col='ano_red', mat='steel_m', shank=0.7):
    """a rod end: eye round Y at 0, its threaded shank down -Z"""
    b = set(sc.objects)
    put(cyl(r, r * 0.62, mat, z=-r * 0.31, hole=r * 0.70, seg=80, ch=r * 0.05), R('X', 90))
    put(cyl(r * 0.71, r * 0.52, 'brass', z=-r * 0.26, hole=r * 0.60, seg=80, ch=r * 0.03), R('X', 90))
    pr = [(r * 0.32, -r * 0.42)] + [(math.sqrt(max(0, (r * 0.62) ** 2 - z * z)), z) for z in np.linspace(-r * 0.42, r * 0.42, 16)] + [(r * 0.32, r * 0.42)]
    put(lathe(pr, 'polish', 80, closed=True, smooth=60), R('X', 90))
    lathe([(r * 0.62, -r * 0.80), (r * 0.50, -r * 1.05), (r * 0.46, -r * 1.10)], mat, 64)
    pr, z = [], -r * 1.08
    while z > -r * 1.10 - shank:
        pr += [(r * 0.45, z), (r * 0.39, z - r * 0.045)]
        z -= r * 0.09
    lathe(pr + [(0, z)], 'steel', 64, smooth=15)
    put(plate([circle(r * 0.78, 6)], r * 0.36, col, r * 0.04), T(0, 0, -r * 1.55))
    return [o for o in sc.objects if o not in b]


def p_arb():
    """an anti-roll bar: the bent blade-ended bar, its bushes in clamps, two drop links"""
    r = 0.082
    P = [(-1.05, -0.95, 0.05), (-0.86, -0.08, 0), (0.86, -0.08, 0), (1.05, -0.95, 0.05)]
    sweep(fillet(P, 0.24, 24), r, 'red_paint', seg=48)
    for sx in (1, -1):
        e = V((sx * 1.05, -0.95, 0.05))
        d = (e - V((sx * 0.86, -0.08, 0))).normalized()
        q = d.to_track_quat('Y', 'Z').to_matrix().to_4x4()
        o = plate([lobes([(0, -0.06, 0.09), (0, 0.24, 0.10)]), circle(0.034, 24, 0, 0.26), circle(0.034, 24, 0, 0.12)], 0.05, 'red_paint', 0.01)
        put(o, T(*e) @ q)
        # drop link
        b = set(sc.objects)
        put(rose(0.115, 'ano_blue', shank=0.16), T(0, 0, 0))
        put(rose(0.115, 'ano_blue', shank=0.16), T(0, 0, -0.95) @ R('X', 180))
        plate([circle(0.080, 6)], 0.44, 'ano_blue', 0.01, z=-0.475)
        put([cyl(0.045, 0.30, 'steel', z=-0.10, seg=24, ch=0.006), plate([circle(0.075, 6)], 0.05, 'steel', 0.006, z=-0.12)], T(0, 0, 0) @ R('X', 90))
        put([o for o in sc.objects if o not in b], T(sx * 1.05 + sx * 0.11, -0.95 - 0.24, 0.06) @ R('Z', 90) @ R('X', 0))
        # bush and clamp
        b = set(sc.objects)
        out = [(0.17 * cos(a), 0.17 * sin(a)) for a in [pi * i / 24 for i in range(25)]] + [(-0.17, -0.15), (0.17, -0.15)]
        plate([out, circle(r + 0.002, 48)], 0.20, 'yellow_pl', 0.012)
        o2 = [(0.20 * cos(a), 0.20 * sin(a)) for a in [pi * i / 24 for i in range(25)]] + [(-0.20, -0.15), (-0.34, -0.15), (-0.34, -0.185), (0.34, -0.185), (0.34, -0.15), (0.20, -0.15)]
        i2 = [(0.168 * cos(a), 0.168 * sin(a)) for a in [pi * i / 24 for i in range(25)]] + [(-0.168, -0.149), (0.168, -0.149)]
        plate([o2, i2], 0.15, 'alu', 0.008)
        for x in (-0.27, 0.27):
            put(bolt(0.036), T(x, -0.15, 0) @ R('X', -90))
        put([o for o in sc.objects if o not in b], T(sx * 0.46, -0.08, 0) @ R('Z', 90) @ R('X', 90))
    return dict(az=-24, el=36, floor=False, roll=-8)


def p_angle():
    """a steering angle kit: a milled red knuckle with its hub, a long adjustable arm"""
    k = 'ano_red'
    # knuckle: a plate with lightening holes, in the XZ plane
    o = plate([lobes([(0, 0, 0.42), (0.05, 0.95, 0.16)]), circle(0.24, 64), circle(0.085, 32, 0.05, 0.97), circle(0.095, 32, 0.035, 0.60)], 0.24, k, 0.03)
    o2 = plate([lobes([(0, 0, 0.36), (-0.12, -0.72, 0.15)]), circle(0.24, 64), circle(0.07, 32, -0.12, -0.74), circle(0.075, 32, -0.07, -0.50)], 0.22, k, 0.03)
    o3 = plate([lobes([(0, -0.10, 0.28), (0.78, -0.30, 0.12)]), circle(0.24, 64), circle(0.055, 32, 0.80, -0.305), circle(0.06, 32, 0.56, -0.24)], 0.16, k, 0.025)
    put([o, o2, o3], R('X', 90))
    b = set(sc.objects)
    lathe([(0.24, 0.13), (0.34, 0.13), (0.36, 0.15), (0.36, 0.20), (0.33, 0.22), (0.24, 0.22)], 'steel_m', 128)
    lathe([(0.12, 0.24), (0.20, 0.24), (0.22, 0.27), (0.44, 0.27), (0.455, 0.285), (0.455, 0.335), (0.44, 0.35), (0.21, 0.35), (0.20, 0.42), (0.13, 0.42), (0.12, 0.36), (0, 0.36)], 'steel_m', 128)
    for i in range(5):
        a = math.radians(72 * i + 20)
        put([cyl(0.036, 0.30, 'steel', z=0.34, seg=32, ch=0.01), cyl(0.050, 0.02, 'black_m', z=0.35, seg=32)], T(0.335 * cos(a), 0.335 * sin(a), 0))
    put([o for o in sc.objects if o not in b], R('X', 90))
    for x, z in ((0.05, 0.97), (-0.12, -0.74), (0.80, -0.305)):
        put([cyl(0.068, 0.36, 'steel_m', z=-0.18, seg=48, ch=0.008), cyl(0.040, 0.42, 'steel', z=-0.21, seg=32, ch=0.006)], T(x, 0, z) @ R('X', 90))
    # adjustable arm: rod end, coloured hex tube, rod end
    b = set(sc.objects)
    put(rose(0.20, 'ano_gold', shank=0.30), T(0, 0, 0.98))
    put(rose(0.20, 'ano_gold', shank=0.30), T(0, 0, -0.98) @ R('X', 180))
    plate([circle(0.135, 6)], 1.00, 'ano_blue', 0.014, z=0)
    lathe([(0.13, 0.50), (0.105, 0.56), (0.08, 0.56)], 'ano_blue', 48)
    lathe([(0.13, -0.50), (0.105, -0.56), (0.08, -0.56)], 'ano_blue', 48)
    put([o for o in sc.objects if o not in b], T(-0.78, -0.30, 0.02) @ R('Y', 14) @ R('Z', 20))
    return dict(az=-24, el=14, floor=False)


def p_camber():
    """a camber plate: slotted coloured top, sliding bearing carrier, studs"""
    A = [pi / 2 + 2 * pi / 3 * i for i in range(3)]
    slots = [rrect(0.115, 0.44, 0.055, x, 0.02) for x in (-0.40, 0.40)]
    win = rrect(0.44, 0.74, 0.20, 0, 0.02)
    plate([lobes([(0.62 * cos(a), 0.62 * sin(a), 0.36) for a in A])] + [win] + slots + [circle(0.05, 32, 0.80 * cos(a), 0.80 * sin(a)) for a in A], 0.13, 'ano_blue', 0.022)
    plate([lobes([(0.62 * cos(a), 0.62 * sin(a), 0.31) for a in A]), circle(0.50, 64)], 0.05, 'black_m', 0.01, z=-0.10)
    for a in A:
        x, y = 0.80 * cos(a), 0.80 * sin(a)
        put([cyl(0.046, 0.42, 'steel', z=-0.12, seg=40, ch=0.012), cyl(0.10, 0.02, 'steel_m', z=0.066, seg=48), plate([circle(0.088, 6)], 0.08, 'ano_red', 0.01, z=0.13)], T(x, y, 0))
    # carrier with a spherical bearing, four bolts in the slots
    plate([lobes([(-0.40, 0.14, 0.115), (0.40, 0.14, 0.115), (-0.40, -0.10, 0.115), (0.40, -0.10, 0.115), (0, 0.02, 0.36)]), circle(0.24, 80, 0, 0.02)], 0.07, 'alu', 0.012, z=0.105)
    for x in (-0.40, 0.40):
        for y in (0.14, -0.10):
            bolt(0.050, (x, y, 0.14), mat='steel')
    b = set(sc.objects)
    lathe([(0.17, 0.06), (0.25, 0.06), (0.25, 0.17), (0.235, 0.185), (0.185, 0.185), (0.17, 0.17)], 'steel_m', 96, closed=True)
    lathe([(0.075, 0.0)] + [(0.178 * cos(a), 0.12 + 0.178 * sin(a)) for a in np.linspace(-0.7, 0.98, 18)] + [(0.075, 0.27)], 'polish', 96, smooth=60)
    cyl(0.074, 0.30, 'steel_m', z=0.05, hole=0.05, seg=48)
    cyl(0.052, 0.62, 'steel', z=-0.06, seg=40, ch=0.008)
    put(plate([circle(0.105, 6)], 0.085, 'steel', 0.01), T(0, 0, 0.36))
    put([o for o in sc.objects if o not in b], T(0, 0.02, 0) @ R('X', 0))
    for i in range(7):  # degree marks
        put(box(0.012, 0.05 if i % 3 else 0.09, 0.006, 'white_pl', 0), T(-0.09 + i * 0.03, 0.47, 0.067))
    return dict(az=-26, el=40)


def p_strut():
    """a strut brace: a flat carbon bar, coloured end brackets"""
    L = 1.05
    pts = [(-L / 2 + L * i / 40, 0, 0.42 + 0.10 * (1 - (2 * i / 40 - 1) ** 4)) for i in range(41)]
    sweep(pts, 1, 'carbon_f', shape=[(y, x) for x, y in rrect(0.22, 0.13, 0.055)], smooth=40)
    for sx in (1, -1):
        b = set(sc.objects)
        plate([lobes([(0, 0, 0.36), (0.0, 0.30, 0.15), (-0.26, -0.15, 0.15), (0.26, -0.15, 0.15)]), circle(0.215, 80)], 0.07, 'ano_red', 0.014, z=0.035)
        for a in (90, 210, 330):
            x, y = 0.315 * cos(math.radians(a)), 0.315 * sin(math.radians(a))
            put([cyl(0.030, 0.17, 'steel', seg=24, ch=0.006), cyl(0.068, 0.014, 'steel_m', z=0.072, seg=40), plate([circle(0.062, 6)], 0.055, 'steel', 0.006, z=0.115)], T(x, y, 0))
        # two ears up to the bar
        for y in (-0.085, 0.085):
            o = plate([[(-0.16, 0.0), (0.20, 0.0), (0.10, 0.44), (0.02, 0.50), (-0.08, 0.50), (-0.13, 0.42)], circle(0.045, 24, -0.02, 0.41), circle(0.055, 24, 0.02, 0.21)], 0.045, 'ano_red', 0.010)
            put(o, T(-0.24 * 1, y, 0.06) @ R('X', 90))
        put([cyl(0.040, 0.30, 'steel', z=-0.15, seg=32, ch=0.005), plate([circle(0.07, 6)], 0.05, 'steel', 0.006, z=0.135)], T(-0.26, 0, 0.47) @ R('X', 90))
        put([box(0.30, 0.125, 0.17, 'alu', 0.02)], T(-0.36, 0, 0.45))
        put([o for o in sc.objects if o not in b], T(sx * 0.76, 0, 0) @ (R('Z', 180) if sx < 0 else Matrix()))
    return dict(az=-34, el=30, roll=-16, floor=False)


def p_bush():
    """a spherical bearing in its housing and two coloured bushes with their steel sleeves"""
    b = set(sc.objects)
    lathe([(0.40, -0.17), (0.54, -0.17), (0.56, -0.15), (0.56, 0.15), (0.54, 0.17), (0.40, 0.17)], 'ano_blue', 128, closed=True)
    lathe([(0.36, -0.13), (0.41, -0.13), (0.41, 0.178), (0.395, 0.19), (0.375, 0.178), (0.36, 0.13)], 'steel_m', 128, closed=True)
    lathe([(0.17, -0.24)] + [(0.375 * cos(a), 0.375 * sin(a)) for a in np.linspace(-0.72, 0.72, 20)] + [(0.17, 0.24)], 'polish', 128, closed=True, smooth=60)
    cyl(0.17, 0.56, 'steel_m', z=-0.28, hole=0.115, seg=80, ch=0.01)
    put([o for o in sc.objects if o not in b], T(0, 0, 0.56) @ R('Z', -10) @ R('X', 90))
    for x, y, a, c in ((0.86, -0.28, 0, 'red_pl'), (-0.78, -0.42, 0, 'red_pl')):
        b = set(sc.objects)
        lathe([(0.15, 0.0), (0.32, 0.0), (0.34, 0.02), (0.34, 0.09), (0.32, 0.11), (0.26, 0.12), (0.255, 0.20), (0.262, 0.21), (0.262, 0.40), (0.255, 0.41), (0.255, 0.50), (0.15, 0.50)], c, 128, closed=True)
        lathe([(0.108, -0.02), (0.150, -0.02), (0.150, 0.56), (0.140, 0.57), (0.108, 0.57)], 'steel_m', 96, closed=True)
        for k in range(8):
            put(box(0.03, 0.10, 0.012, 'hole', 0.003), R('Z', 45 * k) @ T(0.22, 0, 0.5005) @ R('Z', 90))
        put([o for o in sc.objects if o not in b], T(x, y, 0))
    return dict(az=-18, el=24)


def tyre(kind='slick', R0=1.0, W=0.40, rim_r=0.66, side='white_paint', band=True, wrinkle=0):
    """a tyre round Z; the tread is cut into a fine skin, a pattern per kind"""
    nu, nv = 1536, 88
    u = np.arange(nu) / nu  # round
    v = np.linspace(-1, 1, nv)  # across
    U, Vv = np.meshgrid(u, v, indexing='ij')
    g = np.zeros_like(U)  # 1 = cut to the full depth

    def slot(d, w):  # soft-edged groove, d = distance to its middle
        return np.clip(1.5 - np.abs(d) / w * 1.5, 0, 1)

    def saw(x):
        return np.abs((x % 1) - 0.5)
    dep = 0.035
    if kind == 'slick':
        for c in (-0.34, 0.34):
            g = np.maximum(g, slot(Vv - c, 0.045))
        g = np.maximum(g, slot((saw(U * 26 + np.abs(Vv) * 0.9)) / 26 * 2 * pi, 0.016) * (np.abs(Vv) > 0.46) * (np.abs(Vv) < 0.92))
        g = np.maximum(g, slot((saw(U * 26 + Vv * 1.1 + 0.3)) / 26 * 2 * pi, 0.012) * (np.abs(Vv) < 0.24))
    elif kind == 'street':
        for c in (-0.52, -0.18, 0.18, 0.52):
            g = np.maximum(g, slot(Vv - c, 0.050))
        g = np.maximum(g, slot(saw(U * 62 + np.abs(Vv) * 1.6) / 62 * 2 * pi, 0.014) * (np.abs(Vv) > 0.52))
        g = np.maximum(g, slot(saw(U * 62 + Vv * 2.4) / 62 * 2 * pi, 0.010) * (np.abs(np.abs(Vv) - 0.35) < 0.15))
        dep = 0.038
    elif kind == 'drift':
        g = np.maximum(g, slot(Vv, 0.05))
        for c in (-0.42, 0.42):
            g = np.maximum(g, slot(Vv - c, 0.045))
        g = np.maximum(g, slot(saw(U * 32 + np.abs(Vv) * 2.2) / 32 * 2 * pi, 0.026) * (np.abs(Vv) > 0.10))
        dep = 0.036
    elif kind == 'rally':
        row = np.floor((Vv + 1) / 2 * 5)
        sh = np.where(row % 2 > 0, 0.5, 0)
        vv = ((Vv + 1) / 2 * 5) % 1
        g = np.maximum(g, slot(np.minimum(vv, 1 - vv), 0.16) * (np.abs(Vv) < 0.985))
        g = np.maximum(g, slot((0.5 - saw(U * 34 + sh + Vv * 0.25)) / 34 * 2 * pi, 0.034))
        g = np.maximum(g, 0.35 * slot(saw(U * 34 + sh) / 34 * 2 * pi, 0.010))
        dep = 0.075
    elif kind == 'drag':
        for c in (-0.55, 0, 0.55):
            g = np.maximum(g, slot(Vv - c, 0.030))
        g = np.maximum(g, slot(saw(U * 16 + np.abs(Vv) * 0.8) / 16 * 2 * pi, 0.022) * (np.abs(np.abs(Vv) - 0.30) < 0.16))
        dep = 0.022
    crown = 1 - 0.030 * np.abs(Vv) ** 3.2 - 0.045 * np.clip((np.abs(Vv) - 0.90) / 0.10, 0, 1) ** 2
    rad = R0 * crown - dep * R0 * g
    A = U * 2 * pi
    X = np.dstack([rad * np.cos(A), rad * np.sin(A), Vv * W]).reshape(-1, 3)
    i = np.arange(nu)[:, None] * nv
    j = np.arange(nv - 1)[None, :]
    k = (np.arange(nu)[:, None] + 1) % nu * nv
    F = np.dstack([i + j, k + j, k + j + 1, i + j + 1]).reshape(-1, 4)
    me = bpy.data.meshes.new('tread')
    me.from_pydata(X.tolist(), [], F.tolist())
    add('tread', me, 'rubber', 28)
    e = R0 * 0.925
    for sg in (1, -1):  # side walls: shoulder, bulge, rings, bead
        pr = [(e, W), (e - 0.02, W + 0.012), (e - 0.05, W + 0.022), (e - 0.056, W + 0.018), (e - 0.062, W + 0.024)]
        for q in np.linspace(0.10, 0.90, 14):
            r = e - 0.06 + (rim_r + 0.01 - e + 0.06) * q
            pr.append((r, W + 0.024 + 0.030 * sin(pi * min(1, q * 1.15) ** 0.9)))
        pr += [(rim_r + 0.035, W + 0.030), (rim_r + 0.028, W + 0.036), (rim_r + 0.008, W + 0.030), (rim_r - 0.01, W - 0.03)]
        if wrinkle:
            m = 720
            vs = []
            for a in range(m):
                t = 2 * pi * a / m
                for q, (r, z) in enumerate(pr):
                    k_ = sin(pi * min(1, max(0, (q - 4) / 14)))
                    vs.append((r * cos(t), r * sin(t), sg * (z + wrinkle * k_ * sin(46 * t + 5 * r))))
            n = len(pr)
            mesh(vs, [(a * n + b, (a + 1) % m * n + b, (a + 1) % m * n + b + 1, a * n + b + 1) for a in range(m) for b in range(n - 1)], 'rubber', smooth=60)
        else:
            put(lathe(pr, 'rubber', 256, smooth=60), S(1, 1, sg))
    if band:  # a coloured line round the side wall, broken in two places, no letters
        zf = lambda r: W + 0.058
        r1, r0 = e - 0.075, e - 0.130
        for a in (0, 180):
            pr = []
            for r in np.linspace(r0, r1, 5):
                q = (e - 0.06 - r) / (e - 0.06 - rim_r - 0.01)
                pr.append((r, W + 0.0265 + wrinkle * 1.05 + 0.030 * sin(pi * min(1, max(q, 0) * 1.15) ** 0.9)))
            put(lathe(pr, side, 128, arc=136, smooth=60), R('Z', a + 22))


def wheel_with(kind, rimargs, **kw):
    b = set(sc.objects)
    rr = kw.get('rim_r', 0.66)
    w = kw.get('W', 0.40)
    put(rim(**rimargs), S(rr * 1.0, rr * 1.0, (w * 0.97) / rimargs.get('w', 0.42)))
    tyre(kind, **kw)
    put([o for o in sc.objects if o not in b], R('X', 90))


def p_tyre():
    wheel_with('slick', dict(spokes=10, face='gun', lip='alu_t', barrel='gun', nuts='ano_red'), side='red_paint', rim_r=0.68, W=0.42)
    return dict(az=-46, el=8, exp=0.45)


def p_tyreStreet():
    wheel_with('street', dict(spokes=14, face='cast_bright', pairs=False, lip='alu_t', barrel='gun', sw=0.055, dish=0.08), side='white_paint', rim_r=0.66, W=0.33, band=False)
    return dict(az=-48, el=8, exp=0.55)


def p_tyreDrift():
    wheel_with('drift', dict(spokes=6, face='ano_purple', pairs=False, sw=0.14, lip='polish', barrel='gun', dish=0.24, nuts='ano_gold'), side='white_paint', rim_r=0.68, W=0.40, band=False)
    return dict(az=-46, el=8, exp=0.5)


def p_tyreDrag():
    wheel_with('drag', dict(spokes=5, face='polish', pairs=False, sw=0.13, lip='polish', barrel='gun', dish=0.26, nuts='steel'), side='white_paint', rim_r=0.56, W=0.50, wrinkle=0.006)
    return dict(az=-44, el=8, exp=0.5)


def p_tyreRally():
    wheel_with('rally', dict(spokes=12, face='white_paint', pairs=False, sw=0.075, lip='white_paint', barrel='gun', dish=0.05, nuts='steel'), side='white_paint', rim_r=0.60, W=0.34, band=False)
    return dict(az=-46, el=8, exp=0.5)


def core(X, Z, D, rows, mat_t='alu', fin='steel', z=0, pitch=0.030):
    """a cooler core in the XZ plane: flat tubes along X, wavy fins between them"""
    b = set(sc.objects)
    h = Z / rows
    for i in range(rows + 1):
        put(box(X, D, h * 0.26, mat_t, 0.004), T(0, 0, z - Z / 2 + i * h))
    n = int(X / pitch)
    vs, fs = [], []
    for i in range(rows):
        lo, hi = z - Z / 2 + i * h + h * 0.12, z - Z / 2 + (i + 1) * h - h * 0.12
        for j in range(n + 1):
            x = -X / 2 + X * j / n
            zz = hi if j % 2 else lo
            k = len(vs)
            vs += [(x, -D / 2 + 0.006, zz), (x, D / 2 - 0.006, zz)]
            if j:
                fs.append((k - 2, k, k + 1, k - 1))
    mesh(vs, fs, fin, smooth=0, weld=False)
    put(box(X, 0.004, Z, 'hole', 0), T(0, D * 0.30, z))
    return [o for o in sc.objects if o not in b]


def p_oil():
    """a stacked-plate oil cooler with one braided line looped over it"""
    core(1.30, 0.86, 0.20, 13, 'black_m', 'steel', 0)
    for sx in (1, -1):
        put(cyl(0.115, 0.98, 'black_m', z=-0.49, ch=0.02, seg=64), T(sx * 0.70, 0, 0))
        put(box(0.05, 0.22, 0.98, 'black_m', 0.012), T(sx * 0.60, 0, 0))
        fitting(0.095, (sx * 0.70, 0, 0.49), (0, 0, 1), 'ano_blue', 'ano_red')
        for z in (-0.42, 0.42):
            put([plate([lobes([(0, 0, 0.07), (0.14, 0, 0.06)]), circle(0.032, 24, 0.14, 0)], 0.04, 'black_m', 0.008)], T(sx * 0.80, 0, z) @ R('X', 90) @ R('Z', 0 if sx > 0 else 180))
    p = spline([(-0.70, 0, 0.74), (-0.70, 0, 0.90), (-0.56, 0.02, 1.09), (-0.28, 0.05, 1.17), (0, 0.06, 1.19), (0.28, 0.05, 1.17), (0.56, 0.02, 1.09), (0.70, 0, 0.90), (0.70, 0, 0.74)], 14)
    sweep(p, 0.080, 'braid', seg=28)
    for z in (0.47, -0.47):
        put(box(1.30, 0.24, 0.05, 'black_m', 0.010), T(0, 0, z))
    return dict(az=-28, el=16, exp=0.45)


def p_radiator():
    """an alloy radiator: core, welded tanks, blue hoses, a red fan behind a shroud is left out: the core is the part"""
    core(1.50, 1.12, 0.17, 20, 'alu', 'steel', 0, 0.034)
    for z in (0.585, -0.585):
        put(box(1.52, 0.24, 0.06, 'alu', 0.012), T(0, 0, z))
    for sx in (1, -1):
        o = loft([[(x * 1 + sx * 0.88, y, zz) for x, y in rrect(0.24, 0.27, 0.06)] for zz in (-0.62, 0.62)], 'alu')
        for z in (-0.62, 0.62):
            sweep([(sx * 0.88 + x, y, z * 0.985) for x, y in rrect(0.235, 0.265, 0.06)], lambda t: 0.012 * (0.8 + 0.3 * abs(sin(pi * 46 * t))), 'weld', seg=8, closed=True)
        for i in range(60):  # the bead down to the core
            pass
        sweep([(sx * 0.765, -0.10, -0.55 + 1.1 * i / 200) for i in range(201)], lambda t: 0.012 * (0.8 + 0.35 * abs(sin(pi * 60 * t))), 'weld', seg=8)
        for z in (-0.40, 0.40):
            put([box(0.05, 0.10, 0.10, 'alu', 0.01), cyl(0.028, 0.10, 'steel', z=0.02, seg=24)], T(sx * 1.01, 0, z) @ R('Y', 90 * sx))
    # filler neck with its cap
    q = [cyl(0.095, 0.10, 'alu_t', seg=64), lathe([(0, 0.17), (0.10, 0.165), (0.14, 0.14), (0.15, 0.10), (0.14, 0.09)], 'ano_red', 64), plate([lobes([(-0.17, 0, 0.055), (0.17, 0, 0.055), (0, 0, 0.09)])], 0.035, 'ano_red', 0.008, z=0.15)]
    put(q, T(0.88, 0, 0.61))
    # hoses
    for sx, z, e in ((-1, 0.40, 1), (1, -0.40, -1)):
        put(cyl(0.115, 0.14, 'alu_t', seg=64), T(sx * 0.88, -0.13, z) @ R('X', 90))
        p = fillet([(sx * 0.88, -0.17, z), (sx * 0.88, -0.52, z), (sx * 0.88, -0.52, z - 0.50 * 1)], 0.20) if sx < 0 else fillet([(sx * 0.88, -0.17, z), (sx * 0.88, -0.50, z), (sx * 0.38, -0.50, z)], 0.20)
        sweep(p, 0.140, 'silicone_blue', wall=0.025, seg=64)
        clamp(0.142, (sx * 0.88, -0.235, z), (0, -1, 0), 0.07, a=0)
    fitting(0.06, (-0.88, -0.13, -0.42), (0, -1, 0), 'ano_blue', 'ano_red')
    return dict(az=-26, el=14)


def p_ic():
    """a front-mount intercooler: bar-and-plate core, cast end tanks, red couplers"""
    X, H = 1.24, 0.98
    core(X, H - 0.12, 0.30, 11, 'alu', 'steel', 0, 0.044)
    for z in (H / 2 - 0.03, 0.03 - H / 2):
        put(box(X + 0.02, 0.32, 0.06, 'alu', 0.012), T(0, 0, z))
    n, x0, zc = 48, X / 2, 0.20

    def ov(w, h, c, x, m=2.6):
        return [(x, c[0] + w * math.copysign(abs(cos(2 * pi * i / n)) ** (2 / m), cos(2 * pi * i / n)), c[1] + h * math.copysign(abs(sin(2 * pi * i / n)) ** (2 / m), sin(2 * pi * i / n))) for i in range(n)]
    for sx in (1, -1):
        rings = [ov(0.16, H / 2, (0, 0), x0, 8), ov(0.16, H / 2, (0, 0), x0 + 0.04, 7), ov(0.165, 0.45, (0, 0.015), x0 + 0.10, 5), ov(0.168, 0.35, (0, 0.08), x0 + 0.18, 3.4), ov(0.165, 0.23, (0, 0.16), x0 + 0.26, 2.4), ov(0.160, 0.160, (0, zc), x0 + 0.33, 2), ov(0.160, 0.160, (0, zc), x0 + 0.42, 2)]
        put(loft(rings, 'cast_bright', smooth=60), S(sx, 1, 1))
        sweep([(sx * (x0 + 0.005), y, z) for _, y, z in ov(0.162, H / 2 + 0.002, (0, 0), 0, 8)], lambda t: 0.013 * (0.8 + 0.3 * abs(sin(pi * 50 * t))), 'weld', seg=8, closed=True)
        put(cyl(0.188, 0.26, 'silicone_red', hole=0.16, seg=96, ch=0.01), T(sx * (x0 + 0.38), 0, zc) @ R('Y', 90 * sx))
        for x in (0.43, 0.59):
            clamp(0.190, (sx * (x0 + x), 0, zc), (sx, 0, 0), 0.055, a=90)
        put(cyl(0.160, 0.20, 'polish', hole=0.145, seg=96), T(sx * (x0 + 0.56), 0, zc) @ R('Y', 90 * sx))
        put([plate([lobes([(0, 0, 0.09), (0, 0.16, 0.06)]), circle(0.030, 24, 0, 0.17)], 0.05, 'alu', 0.01)], T(sx * (x0 - 0.10), 0.05, H / 2 + 0.02) @ R('X', 90))
    return dict(az=-27, el=18, roll=-10, floor=False)


def p_bov():
    """a blow-off valve: a trumpet mouth, a coloured body, a finned cap, the flange below"""
    b = set(sc.objects)
    lathe([(0.44, 0.0), (0.46, 0.02), (0.46, 0.10), (0.42, 0.13), (0.40, 0.20), (0.40, 0.62)], 'ano_red', 128)
    for i in range(4):
        cyl(0.445, 0.030, 'ano_red', z=0.24 + i * 0.075, seg=128, ch=0.008)
    lathe([(0.40, 0.60), (0.47, 0.60), (0.48, 0.615), (0.48, 0.70), (0.46, 0.72), (0.36, 0.74), (0.33, 0.80), (0.16, 0.82), (0.15, 0.88), (0, 0.88)], 'polish', 128)
    for i in range(6):
        a = math.radians(60 * i)
        bolt(0.032, (0.42 * cos(a), 0.42 * sin(a), 0.722), mat='steel')
    fitting(0.06, (0, 0, 0.88), (0, 0, 1), 'brass', 'brass')
    lathe([(0.36, 0.02), (0.34, -0.10), (0.33, -0.40)], 'alu_t', 128)
    lathe([(0.30, -0.36), (0.42, -0.36), (0.45, -0.39), (0.45, -0.44), (0.42, -0.47), (0.30, -0.47)], 'steel_m', 128, closed=True)
    # the outlet trumpet to the side
    q = [lathe([(0.24, 0.0), (0.24, 0.42), (0.27, 0.55), (0.34, 0.66), (0.42, 0.72), (0.44, 0.71), (0.43, 0.69), (0.35, 0.62), (0.28, 0.50), (0.21, 0.40), (0.21, 0.10)], 'polish', 128, smooth=60), cyl(0.212, 0.02, 'hole', z=0.12, seg=64), cyl(0.275, 0.05, 'ano_red', z=0.36, hole=0.235, seg=96, ch=0.01)]
    q += [cyl(0.10, 0.16, 'steel_m', z=0.12, seg=48, ch=0.03)]
    put(q, T(0, 0, 0.0) @ R('X', 90) @ T(0, 0.02, 0.20))
    put(sphere_blend(0.375, 'polish'), T(0, 0, 0.0))
    return dict(az=-34, el=16)


def sphere_blend(r, mat):
    return lathe([(0, -r * 0.9)] + [(r * cos(a), r * 0.9 * sin(a)) for a in np.linspace(-pi / 2 + 0.1, pi / 2 - 0.1, 24)] + [(0, r * 0.9)], mat, 128, smooth=60)


def p_wastegate():
    """an external wastegate: two V-band necks, a finned coloured can on top, its hoses"""
    iron = 'steel_m'
    lathe([(0.24, -0.62), (0.24, -0.30), (0.30, -0.20), (0.36, -0.08), (0.36, 0.12), (0.30, 0.22), (0.22, 0.26), (0.22, 0.34)], 'cast_bright', 128, smooth=50)
    vflange((0, 0, -0.66), (0, 0, 1), 0.24)
    lathe([(0.225, -0.60), (0.205, -0.62), (0.20, -0.3)], 'inside', 96)
    q = [lathe([(0.23, 0.10), (0.23, 0.62)], 'cast_bright', 96)]
    put(q, R('X', 90))
    vflange((0, -0.66, 0), (0, 1, 0), 0.23)
    put(lathe([(0.22, 0.64), (0.195, 0.63), (0.19, 0.2), (0, 0.2)], 'inside', 96), R('X', 90))
    put([cyl(0.17, 0.03, 'steel_m', z=0.30, seg=64, ch=0.01), cyl(0.045, 0.3, 'steel', z=0.32, seg=32)], R('X', 90))
    # heat fins and the can
    for i in range(3):
        cyl(0.34, 0.028, 'alu_t', z=0.31 + i * 0.062, seg=128, ch=0.008)
    cyl(0.24, 0.24, 'alu', z=0.28, seg=64)
    for z, r, c in ((0.50, 0.50, 'ano_blue'), (0.72, 0.50, 'ano_blue')):
        lathe([(0.2, z), (r - 0.02, z), (r, z + 0.02), (r, z + 0.13), (r - 0.02, z + 0.15), (0.2, z + 0.15)], c, 160)
    cyl(0.46, 0.09, 'black_m', z=0.64, seg=128)
    lathe([(0.44, 0.86), (0.43, 0.90), (0.36, 0.98), (0.18, 1.03), (0.17, 1.06), (0, 1.06)], 'ano_blue', 160)
    for i in range(8):
        a = math.radians(45 * i + 10)
        put(box(0.02, 0.07, 0.05, 'ano_blue', 0.006), T(0, 0, 0))
        put(sc.objects[-1], R('Z', 0) @ T(0.40 * cos(a), 0.40 * sin(a), 0.90))
        bolt(0.034, (0.455 * cos(a), 0.455 * sin(a), 0.865), mat='steel')
    put(plate([circle(0.09, 6)], 0.07, 'steel', 0.008), T(0, 0, 1.09))
    for a, z in ((-50, 0.57), (-20, 0.80)):
        d = V((cos(math.radians(a)), sin(math.radians(a)), 0))
        fitting(0.060, tuple(d * 0.49 + V((0, 0, z))), tuple(d), 'steel_m', 'ano_red')
        p = spline([d * 0.72 + V((0, 0, z)), d * 0.86 + V((0, 0, z - 0.02)), d * 1.00 + V((0, 0, z - 0.22)), d * 1.02 + V((0, 0, z - 0.60))], 14)
        sweep(p, 0.050, 'silicone_red', seg=24)
    return dict(az=-30, el=16)


def p_pulley():
    put(put(pulley(0.80, 9, 0.50, 'black_m', 'ano_blue'), Matrix()), R('X', 90))
    b = set(sc.objects)
    pulley(0.46, 9, 0.44, 'alu_t', 'ano_red')
    put([o for o in sc.objects if o not in b], T(0.86, -0.42, -0.34) @ R('X', 90))
    # the belt round both, open at the back
    return dict(az=-34, el=16)


def gauge(R0, hand, red, face_glow=(0.9, 0.95, 1.0), n=9, bezel='polish'):
    """a round dial facing +Z: marks, a red zone, a needle; hand = its angle 0..1"""
    b = set(sc.objects)
    lathe([(R0 * 0.93, 0.02), (R0 * 0.96, 0.10), (R0 * 1.0, 0.12), (R0 * 1.06, 0.10), (R0 * 1.08, 0.05), (R0 * 1.08, -0.05), (R0 * 1.02, -0.08), (R0 * 1.0, -0.62), (R0 * 0.94, -0.66), (0, -0.66)], bezel, 160, smooth=40)
    lathe([(R0 * 1.012, -0.12), (R0 * 1.020, -0.13), (R0 * 1.020, -0.62), (R0 * 0.95, -0.67)], 'black_m', 160)
    cyl(R0 * 0.94, 0.01, 'black', z=-0.005, seg=128)
    w = glow('dial_w', face_glow, 2.6)
    rd = glow('dial_r', (1.0, 0.03, 0.02), 4.0)
    a0, a1 = 225, -45
    for i in range((n - 1) * 5 + 1):
        t = i / ((n - 1) * 5)
        a = a0 + (a1 - a0) * t
        big = i % 5 == 0
        L = R0 * (0.17 if big else 0.09)
        put(box(L, R0 * (0.035 if big else 0.016), 0.012, rd if t >= red else w, 0.0), R('Z', a) @ T(R0 * 0.88 - L / 2, 0, 0.012))
    # red zone band
    m = 40
    a2 = a0 + (a1 - a0) * red
    pts = [(R0 * 0.915 * cos(math.radians(a2 + (a1 - a2) * i / m)), R0 * 0.915 * sin(math.radians(a2 + (a1 - a2) * i / m))) for i in range(m + 1)]
    pts += [(R0 * 0.885 * cos(math.radians(a1 + (a2 - a1) * i / m)), R0 * 0.885 * sin(math.radians(a1 + (a2 - a1) * i / m))) for i in range(m + 1)]
    plate([pts], 0.01, rd, 0, z=0.012)
    h = R('Z', a0 + (a1 - a0) * hand)
    o = loft([[(x, y * k_, z) for x, y, z in ((0, 0.040 * R0, 0.05), (0, -0.040 * R0, 0.05), (0, -0.040 * R0, 0.03), (0, 0.040 * R0, 0.03))] for k_ in (1,)] * 1 + [[(R0 * 0.80, 0.010 * R0, 0.05), (R0 * 0.80, -0.010 * R0, 0.05), (R0 * 0.80, -0.010 * R0, 0.03), (R0 * 0.80, 0.010 * R0, 0.03)]], glow('needle', (1.0, 0.10, 0.02), 5.0))
    put(o, h)
    lathe([(0, 0.085), (R0 * 0.10, 0.08), (R0 * 0.125, 0.06), (R0 * 0.125, 0.0)], 'black_m', 64)
    return [o for o in sc.objects if o not in b]


def p_boost():
    put(gauge(0.82, 0.70, 0.80, n=7), R('X', 90))
    return dict(az=-26, el=8, exp=0.3)


def p_limiter():
    put(gauge(0.86, 0.90, 0.78, n=10, bezel='black_m'), R('X', 90))
    # a row of shift lights on top
    for i in range(7):
        c = [(0.05, 1.0, 0.15), (0.05, 1.0, 0.15), (1.0, 0.62, 0.02), (1.0, 0.62, 0.02), (1.0, 0.05, 0.02), (1.0, 0.05, 0.02), (0.10, 0.25, 1.0)][i]
        a = math.radians(128 - i * 76 / 6)
        put([cyl(0.052, 0.05, glow('sl%d' % i, c, 1.6), z=0.0, ch=0.018, seg=40), cyl(0.066, 0.035, 'steel_m', hole=0.053, z=0, seg=40)], T(1.03 * cos(a), -0.02, 1.03 * sin(a)) @ R('X', 90))
    o = arc_plate(0.90, 1.14, 92, 0.20, 'black_m', 0.02)
    put(o, T(0, 0.09, 0) @ R('X', 90) @ R('Z', 90))
    return dict(az=-20, el=8, exp=0.3)


def p_ecuPop():
    ecu('ano_red', (1.0, 0.55, 0.05))
    return dict(az=-34, el=52, exp=0.35)


def p_ecuCrackle():
    ecu('ano_gold', (1.0, 0.25, 0.02))
    return dict(az=-34, el=52, exp=0.35)


def p_ecuBurble():
    ecu('ano_purple', (0.6, 0.2, 1.0))
    return dict(az=-34, el=52, exp=0.35)


def p_antilag():
    ecu('ano_orange', (1.0, 0.15, 0.02))
    return dict(az=-34, el=52, exp=0.35)


def p_battery():
    """a light race battery: carbon case, billet lid, brass posts, a strap"""
    plate([rrect(1.50, 0.86, 0.09)], 0.92, 'carbon', 0.02, z=0.46)
    plate([rrect(1.56, 0.92, 0.10)], 0.07, 'black_m', 0.016, z=0.03)
    plate([rrect(1.56, 0.92, 0.10)], 0.13, 'ano_red', 0.022, z=0.97)
    plate([rrect(0.86, 0.52, 0.06, 0, 0)], 0.03, 'black_m', 0.008, z=1.045)
    for i in range(6):
        plate([rrect(0.045, 0.40, 0.02, -0.30 + i * 0.12, 0)], 0.03, 'alu', 0.006, z=1.065)
    for sx, c in ((-1, 'black'), (1, 'red_pl')):
        x = sx * 0.60
        cyl(0.135, 0.05, c, z=1.03, ch=0.012, seg=64)
        lathe([(0.082, 1.07), (0.078, 1.24), (0.068, 1.255), (0, 1.255)], 'brass', 64)
        # a clamp with its cable
        put([plate([lobes([(0, 0, 0.125), (0.0, -0.20, 0.07)]), circle(0.080, 40)], 0.09, 'brass', 0.012), put(cyl(0.028, 0.24, 'steel', z=-0.12, seg=6), T(0, -0.175, 0) @ R('Y', 90))], T(x, 0, 1.14))
        p = spline([(x, -0.20, 1.14), (x + sx * 0.02, -0.40, 1.17), (x + sx * 0.10, -0.56, 1.02), (x + sx * 0.14, -0.60, 0.70), (x + sx * 0.13, -0.60, 0.30), (x + sx * 0.02, -0.62, 0.04)], 16)
        sweep(p, 0.062, 'silicone_red' if sx > 0 else 'rubber', seg=28)
    for x, y in ((-0.70, 0.38), (0.70, 0.38), (-0.70, -0.38), (0.70, -0.38)):
        bolt(0.036, (x, y, 1.035))
    plate([rrect(0.62, 0.36, 0.04)], 0.012, 'alu', 0.004)
    put(sc.objects[-1], T(0, -0.436, 0.50) @ R('X', 90))
    for i in range(4):  # charge lamps
        put(box(0.085, 0.05, 0.03, glow('bat', (0.05, 1.0, 0.18), 1.6) if i < 3 else 'inside', 0.008), T(-0.17 + i * 0.113, -0.446, 0.50) @ R('X', 90))
    return dict(az=-30, el=24, exp=0.35)


def p_shifter():
    """a billet race shifter: milled side plates, gate, lever with a machined knob"""
    for sx in (1, -1):
        o = plate([[(-0.62, 0), (0.62, 0), (0.56, 0.14), (0.30, 0.50), (-0.30, 0.50), (-0.56, 0.14)], circle(0.075, 32, -0.34, 0.17), circle(0.075, 32, 0.34, 0.17), circle(0.10, 40, 0, 0.17)], 0.07, 'ano_red', 0.014)
        put(o, T(sx * 0.26, 0, 0.06) @ R('Z', 90) @ R('X', 90))
        for y in (-0.22, 0.22):
            bolt(0.040, (sx * 0.298, y, 0.49), (sx, 0, 0))
        put([cyl(0.10, 0.04, 'steel_m', ch=0.01, seg=48), plate([circle(0.062, 6)], 0.05, 'steel', 0.006, z=0.06)], T(sx * 0.295, 0, 0.23) @ R('Y', 90 * sx))
    plate([rrect(0.86, 1.42, 0.10)] + [circle(0.05, 24, x, y) for x in (-0.33, 0.33) for y in (-0.60, 0.60)], 0.07, 'black_m', 0.014, z=0.035)
    for x in (-0.33, 0.33):
        for y in (-0.60, 0.60):
            bolt(0.055, (x, y, 0.07))
    plate([rrect(0.60, 0.70, 0.08), rrect(0.15, 0.48, 0.07)], 0.06, 'alu', 0.012, z=0.585)
    for x in (-0.22, 0.22):
        for y in (-0.28, 0.28):
            bolt(0.032, (x, y, 0.615))
    # lever: ball, collar, bent rod, knob
    p = fillet([(0, 0, 0.18), (0, 0.02, 0.86), (0, -0.16, 1.60)], 0.8)
    sweep(p, 0.052, 'steel', seg=48)
    lathe([(0.052, 0.60), (0.115, 0.61), (0.12, 0.64), (0.115, 0.67), (0.085, 0.74), (0.075, 0.80), (0.052, 0.80)], 'steel_m', 64)
    q = [lathe([(0.055, -0.14), (0.085, -0.13), (0.095, -0.08), (0.10, 0.0)] + [(0.10 + 0.115 * sin(a) ** 1.0, 0.10 - 0.10 * cos(a)) for a in np.linspace(0.05, pi / 2, 10)] + [(0.215, 0.24)] + [(0.215 * cos(a), 0.24 + 0.14 * sin(a)) for a in np.linspace(0.1, pi / 2, 12)], 'ano_red', 96, smooth=60)]
    q += [lathe([(0.0, 0.385), (0.10, 0.378), (0.105, 0.36)], 'steel_m', 64)]
    for i in range(4):
        q.append(cyl(0.2185, 0.012, 'black_m', z=0.14 + i * 0.030, seg=96))
    put(q, T(0, -0.155, 1.58) @ R('X', 13))
    # the linkage out of the front
    put(cyl(0.045, 0.62, 'steel', seg=32, ch=0.006), T(0, 0.10, 0.24) @ R('X', -90))
    put(rose(0.12, 'ano_blue', shank=0.18), T(0, 0.86, 0.24) @ R('X', 90))
    return dict(az=-36, el=20)


def seat_surface(t, u, d_in=0.0, wk=1.0):
    """a point of the seat's shell: t up the middle line (front of the cushion -> head), u across (-1 .. 1)"""
    C = [(-0.66, 0.40), (-0.36, 0.30), (0.02, 0.235), (0.22, 0.29), (0.34, 0.50), (0.42, 0.80), (0.50, 1.10), (0.58, 1.38), (0.64, 1.62), (0.68, 1.82), (0.70, 1.98)]
    Wd = [0.44, 0.47, 0.47, 0.46, 0.45, 0.45, 0.50, 0.55, 0.43, 0.32, 0.27]
    D = [0.13, 0.21, 0.26, 0.33, 0.36, 0.30, 0.26, 0.29, 0.24, 0.22, 0.13]
    x = np.linspace(0, 1, len(C))
    f = lambda a, q: float(np.interp(q, x, a))
    g = lambda a, q: (f(a, q - 0.045) + f(a, q - 0.022) + f(a, q) + f(a, q + 0.022) + f(a, q + 0.045)) / 5
    cy, cz = [c[0] for c in C], [c[1] for c in C]
    y, z = g(cy, t), g(cz, t)
    dy, dz = g(cy, min(1, t + 0.02)) - g(cy, max(0, t - 0.02)), g(cz, min(1, t + 0.02)) - g(cz, max(0, t - 0.02))
    L = math.hypot(dy, dz)
    ny, nz = -dz / L, dy / L  # toward the sitter
    if ny > 0 and nz < 0:
        ny, nz = -ny, -nz
    w, d = g(Wd, t) * wk, g(D, t)
    if t > 0.90:
        w *= 1 - 0.42 * ((t - 0.90) / 0.10) ** 2.4
    if t < 0.06:
        w *= 1 - 0.16 * ((0.06 - t) / 0.06) ** 2
    k = abs(u)
    h = d * max(0, (k - 0.42) / 0.58) ** 1.6
    xx = math.copysign(w * (k if k < 0.75 else 0.75 + 0.25 * sin((k - 0.75) / 0.25 * pi / 2) * 0.80), u)
    h += d_in
    return (xx, y + ny * h, z + nz * h)


def seat_patch(t0, t1, u0, u1, lift, mat, puff=0.03, n=48, m=24, wk=1.0):
    """a cushion on the shell: lifted along the shell's own normal, soft edges, puffed in its middle"""
    vs, fs = [], []
    for i in range(n + 1):
        for j in range(m + 1):
            a, b = i / n, j / m
            tt, uu = t0 + (t1 - t0) * a, u0 + (u1 - u0) * b
            e = min(1, min(a, 1 - a) * n / 5) ** 0.5 * min(1, min(b, 1 - b) * m / 4) ** 0.5
            q = V(seat_surface(tt, uu, 0, wk))
            du = V(seat_surface(tt, min(1, uu + 0.01), 0, wk)) - V(seat_surface(tt, max(-1, uu - 0.01), 0, wk))
            dt = V(seat_surface(min(1, tt + 0.01), uu, 0, wk)) - V(seat_surface(max(0, tt - 0.01), uu, 0, wk))
            nr = du.cross(dt).normalized()  # x across, then up the shell: this points at the sitter
            vs.append(tuple(q + nr * (0.012 + lift * e + puff * e * sin(pi * a) ** 0.4 * sin(pi * b) ** 0.6)))
    for i in range(n):
        for j in range(m):
            k = i * (m + 1) + j
            fs.append((k, k + 1, k + m + 2, k + m + 1))
    return mesh(vs, fs, mat, smooth=60)


def p_seat():
    """a carbon bucket seat with black and red suede cushions"""
    n, m = 110, 60
    vs = [seat_surface(i / n, -1 + 2 * j / m) for i in range(n + 1) for j in range(m + 1)]
    fs = [(i * (m + 1) + j, i * (m + 1) + j + 1, (i + 1) * (m + 1) + j + 1, (i + 1) * (m + 1) + j) for i in range(n) for j in range(m)]
    o = mesh(vs, fs, 'carbon', smooth=60)
    s_ = o.modifiers.new('s', 'SOLIDIFY')
    s_.thickness, s_.offset = 0.030, 0
    # a rolled edge
    e = [seat_surface(i / n, -1) for i in range(n + 1)] + [seat_surface(1, -1 + 2 * j / m) for j in range(1, m)] + [seat_surface(1 - i / n, 1) for i in range(n + 1)] + [seat_surface(0, 1 - 2 * j / m) for j in range(1, m)]
    sweep(e, 0.021, 'black_g', seg=14, closed=True)
    # a dark liner over the whole inside, then the pads
    seat_patch(0.012, 0.985, -0.955, 0.955, 0.022, 'suede', 0.0, 110, 60)
    for t0, t1, c in ((0.03, 0.245, 'suede_red'), (0.335, 0.50, 'suede_red'), (0.515, 0.66, 'suede_red')):
        seat_patch(t0, t1, -0.46, 0.46, 0.050, c)
    seat_patch(0.80, 0.955, -0.52, 0.52, 0.050, 'suede_red')
    for sg in (1, -1):
        for t0, t1 in ((0.05, 0.27), (0.30, 0.56), (0.60, 0.74)):
            a, b = (0.50, 0.93) if sg > 0 else (-0.93, -0.50)
            seat_patch(t0, t1, a, b, 0.045, 'suede', 0.022)
    # belt holes with their bright rims
    for x in (-1, 1):
        q = V(seat_surface(0.735, x * 0.30, 0.012))
        a = V(seat_surface(0.745, x * 0.30, 0.012)) - V(seat_surface(0.725, x * 0.30, 0.012))
        nrm = V((0, -a.z, a.y)).normalized()
        o = [plate([rrect(0.215, 0.115, 0.050), rrect(0.165, 0.068, 0.032)], 0.036, 'ano_red', 0.010), plate([rrect(0.17, 0.07, 0.033)], 0.010, 'hole', 0, z=0.004)]
        put(o, T(*q) @ nrm.to_track_quat('Z', 'Y').to_matrix().to_4x4() @ R('Z', 0))
    for sx in (1, -1):  # side brackets
        o = plate([[(-0.62, 0.0), (0.42, 0.0), (0.42, 0.08), (0.30, 0.44), (0.14, 0.44), (0.02, 0.14), (-0.30, 0.14), (-0.40, 0.46), (-0.56, 0.46), (-0.62, 0.10)], circle(0.042, 24, -0.12, 0.07), circle(0.042, 24, 0.18, 0.09), circle(0.042, 24, -0.46, 0.10)], 0.035, 'alu', 0.008)
        put(o, T(sx * 0.425, 0, 0.02) @ R('Z', 90) @ R('X', 90))
        for y, z in ((-0.48, 0.42), (0.22, 0.40)):
            put(bolt(0.036), T(sx * 0.445, y, z) @ R('Y', 90 * sx))
        put(box(0.10, 1.12, 0.03, 'alu', 0.008), T(sx * 0.445, -0.10, 0.012))
    return dict(az=-27, el=15, exp=0.55)


def p_cage():
    """a bolt-in cage: main hoop with its cross, front legs, roof and door bars, rear stays"""
    r = 0.040
    c = 'cast_bright'
    X, Xt, zt = 0.66, 0.50, 1.16
    b0, f0 = 0.30, -0.42  # main hoop, windscreen bar
    J = []

    def bar(p, rad=0.12, rr=r, mat=c, w=True):
        q = [V(a) for a in p]
        sweep(fillet(q, rad) if len(q) > 2 else q, rr, mat, seg=36)
        if w:
            for a, d in ((q[0], q[1] - q[0]), (q[-1], q[-2] - q[-1])):
                weld(tuple(a + d.normalized() * 0.045), tuple(d), rr, 0.011)
    bar([(-X, b0, 0), (-X * 0.97, b0, 0.72), (-Xt, b0, zt), (Xt, b0, zt), (X * 0.97, b0, 0.72), (X, b0, 0)], [0.25, 0.16, 0.16, 0.25], w=False)
    for s_ in (1, -1):
        bar([(s_ * X, -1.06, 0), (s_ * X * 0.99, -0.98, 0.56), (s_ * Xt * 0.98, f0, zt - 0.03), (s_ * Xt * 0.98, b0, zt - 0.02)], [0.22, 0.16])
        bar([(s_ * X * 0.985, -1.0, 0.50), (s_ * X * 0.99, b0, 0.16)], 0.1, 0.034)
        bar([(s_ * X * 0.99, -1.03, 0.16), (s_ * X * 0.97, b0, 0.62)], 0.1, 0.034)
        bar([(s_ * Xt * 0.92, b0, zt - 0.05), (s_ * 0.52, 1.10, 0.30)])
        for x, y, z, m in ((s_ * X, b0, 0, 1), (s_ * X, -1.06, 0, 1), (s_ * 0.52, 1.13, 0.285, 0)):  # feet
            q = [plate([rrect(0.26, 0.26, 0.04)], 0.030, 'ano_red', 0.008)]
            for a in (-0.085, 0.085):
                for e in (-0.085, 0.085):
                    q.append(bolt(0.022, (a, e, 0.015), kind='hex'))
            put(q, T(x, y, z + 0.005) @ (Matrix() if m else R('X', 34)))
        # gussets
        o = plate([[(0, 0), (0.19, 0), (0, -0.19)], circle(0.026, 20, 0.062, -0.062)], 0.022, 'ano_red', 0.004)
        put(o, T(s_ * Xt * 0.98, b0 - 0.03, zt - 0.055) @ R('Z', -90) @ R('X', 90))
    bar([(-Xt * 0.98, f0, zt - 0.03), (Xt * 0.98, f0, zt - 0.03)])
    bar([(-X * 0.97, b0, 0.66), (X * 0.97, b0, 0.66)])
    bar([(-X * 0.985, b0, 0.10), (Xt * 0.98, b0, zt - 0.05)], 0.1, 0.034)
    bar([(X * 0.985, b0, 0.10), (-Xt * 0.98, b0, zt - 0.05)], 0.1, 0.034)
    bar([(-Xt * 0.9, f0, zt - 0.03), (Xt * 0.92, b0, zt - 0.01)], 0.1, 0.034)
    bar([(Xt * 0.9, f0, zt - 0.03), (-Xt * 0.92, b0, zt - 0.01)], 0.1, 0.034)
    bar([(-X * 0.985, -1.0, 0.47), (X * 0.985, -1.0, 0.47)], 0.1, 0.034)
    bar([(-0.50, 1.06, 0.33), (0.40, b0 + 0.06, zt - 0.10)], 0.1, 0.034)
    return dict(az=-38, el=22, exp=-0.15)


def airfoil(c, th=0.13, camber=0.09, n=40):
    """a wing section (x along the chord, y up), upside down like a race wing"""
    up, lo = [], []
    for i in range(n + 1):
        x = (1 - cos(pi * i / n)) / 2
        t = 5 * th * (0.2969 * math.sqrt(x) - 0.126 * x - 0.3516 * x * x + 0.2843 * x ** 3 - 0.1015 * x ** 4)
        y = camber * 4 * x * (1 - x) * (1.15 - 0.3 * x)
        up.append((x * c, -(y + t) * c))
        lo.append((x * c, -(y - t) * c))
    return up + lo[::-1][1:-1]


def p_wing():
    """a swan-neck carbon wing: the plane hangs from two milled necks, tall end plates"""
    S2, c = 0.92, 0.50
    f = airfoil(c)
    rings = []
    for i in range(41):
        x = -S2 + 2 * S2 * i / 40
        k = 1 - min(1, abs(x) / 0.62) ** 2.0
        a = math.radians(9 - 3 * k)
        rings.append([(x, p * cos(a) + q * sin(a) - 0.0, 0.80 - 0.035 * k + p * sin(a) + q * cos(a)) for p, q in f])
    put(loft(rings, 'carbon_f', smooth=50), Matrix())
    put(box(2 * S2, 0.012, 0.050, 'ano_red', 0.003), T(0, c * 0.985, 0.80 + c * sin(math.radians(9)) + 0.018))  # the lip
    for s_ in (1, -1):
        o = plate([[(-0.10, 0.62), (0.30, 0.56), (0.55, 0.60), (0.60, 0.70), (0.60, 0.96), (0.52, 1.02), (0.10, 0.93), (-0.10, 0.80)]], 0.022, 'black_m', 0.006)
        put(o, T(s_ * S2, 0, 0) @ R('Z', 90) @ R('X', 90))
        for y, z in ((0.10, 0.775), (0.34, 0.80)):
            put(bolt(0.022), T(s_ * (S2 + 0.011), y, z) @ R('Y', 90 * s_))
        # the neck: up from the boot, over the leading edge, onto the top face
        cl = spline([(0.62, 0.02), (0.36, 0.20), (0.02, 0.50), (-0.13, 0.82), (-0.02, 1.00), (0.16, 0.955), (0.29, 0.865)], 14)
        P = [V((p[0], p[1], 0)) for p in cl]
        n = len(P)
        l_, r_ = [], []
        for i in range(n):
            d = (P[min(n - 1, i + 1)] - P[max(0, i - 1)]).normalized()
            w = float(np.interp(i / (n - 1), [0, 0.15, 0.5, 0.75, 1], [0.17, 0.12, 0.080, 0.062, 0.050]))
            l_.append((P[i].x - d.y * w, P[i].y + d.x * w))
            r_.append((P[i].x + d.y * w, P[i].y - d.x * w))
        h = [circle(float(np.interp(i, [10, 50], [0.060, 0.036])), 24, P[i].x, P[i].y) for i in (12, 24, 36, 48)]
        put(plate([l_ + r_[::-1]] + h, 0.040, 'alu', 0.008), T(s_ * 0.36, 0, 0) @ R('Z', 90) @ R('X', 90))
        put([box(0.17, 0.44, 0.030, 'alu', 0.008)] + [bolt(0.030, (sx * 0.052, y, 0.015)) for sx in (1, -1) for y in (-0.15, 0.15)], T(s_ * 0.36, 0.56, 0.0))
        put(box(0.10, 0.18, 0.018, 'alu', 0.005), T(s_ * 0.36, 0.27, 0.842) @ R('X', 4))
    return dict(az=-30, el=24, exp=0.5)


def car_bits(want, k, mat):
    """pieces of our own R34 (imports/new_cars): want(object name, lowest corner, highest corner) says which"""
    before = set(sc.objects)
    bpy.ops.import_scene.fbx(filepath=os.path.join(HERE, '..', '..', 'imports', 'new_cars', 'nisun_r34.fbx'))
    new = [o for o in sc.objects if o not in before]
    got = []
    for o in new:
        if o.type != 'MESH' or not o.name.startswith(('Body_Paint', 'Body_Carbon')):
            continue
        b = bmesh.new()
        b.from_mesh(o.data)
        b.transform(o.matrix_world)
        bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-4)
        b.verts.index_update()
        seen = set()
        for f0 in b.faces:
            if f0 in seen:
                continue
            seen.add(f0)
            st, fs = [f0], []
            while st:
                g = st.pop()
                fs.append(g)
                for e in g.edges:
                    for h in e.link_faces:
                        if h not in seen:
                            seen.add(h)
                            st.append(h)
            vs = {v for f in fs for v in f.verts}
            lo, hi = [min(v.co[i] for v in vs) for i in range(3)], [max(v.co[i] for v in vs) for i in range(3)]
            m = want(o.name, lo, hi)
            if m:
                ix = {v: i for i, v in enumerate(vs)}
                got.append(([tuple(v.co * k) for v in ix], [tuple(ix[v] for v in f.verts) for f in fs], mat if m is True else m))
        b.free()
    for o in new:
        bpy.data.objects.remove(o)
    return [mesh(v, f, m, smooth=40) for v, f, m in got]


def is_bonnet(n, lo, hi):
    return n == 'Body_Carbon_p1' and hi[2] > 0.9 and hi[0] - lo[0] > 1.3


def p_bonnet():
    """a carbon bonnet off our own R34: two louvred vents let into it, quick-release pins, its dark underside"""
    k = 1.25
    o = car_bits(is_bonnet, k, 'carbon')[0]
    me = o.data
    P = np.array([v.co for v in me.vertices])

    def skin(x, y):  # the top skin's height there, from its nearest corners
        d = np.hypot(P[:, 0] - x, P[:, 1] - y)
        near = np.argsort(d)[:14]
        near = near[P[near, 2] > P[near, 2].max() - 0.05]
        w = 1 / (d[near] + 0.01) ** 2
        return float((P[near, 2] * w).sum() / w.sum())
    lo, hi = P.min(0), P.max(0)
    under = dup([o], T(0, 0, -0.045))[0]  # the inner panel
    under.data = under.data.copy()
    under.data.materials.clear()
    under.data.materials.append(M('black_m'))
    for sg in (1, -1):
        cx, cy = sg * 0.44, (lo[1] + hi[1]) / 2 + 0.10
        z0, z1 = skin(cx, cy - 0.28), skin(cx, cy + 0.28)
        zx = skin(cx + sg * 0.16, cy) - skin(cx - sg * 0.16, cy)
        fr = T(cx, cy, (z0 + z1) / 2 + 0.012) @ R('X', math.degrees(math.atan2(z1 - z0, 0.56))) @ R('Y', -math.degrees(math.atan2(zx * sg, 0.32))) @ R('Z', sg * 7)
        put([plate([rrect(0.44, 0.74, 0.07), rrect(0.36, 0.66, 0.05)], 0.030, 'black_m', 0.008), plate([rrect(0.37, 0.67, 0.05)], 0.006, 'hole', 0, z=-0.006)], fr)
        for i in range(6):
            put(box(0.355, 0.085, 0.010, 'carbon', 0.003), fr @ T(0, -0.265 + i * 0.106, 0.012) @ R('X', -26))
    for x in (-0.66, 0.66):  # pins near the front edge
        y = lo[1] + 0.30
        put([cyl(0.066, 0.020, 'ano_red', ch=0.005, seg=48), cyl(0.028, 0.055, 'steel', z=0.01, seg=32, ch=0.006), put(cyl(0.009, 0.15, 'steel', z=-0.075, seg=12), T(0, 0, 0.045) @ R('X', 90))], T(x, y, skin(x, y) + 0.004) @ R('X', 9))
    return dict(az=-32, el=30, exp=0.0, floor=False, roll=-5)


def p_weight():
    """a bare race shell: our own R34 in primer, no glass, lamps, trim or wheels, a carbon bonnet"""
    car_bits(lambda n, lo, hi: 'carbon_f' if is_bonnet(n, lo, hi) else n.startswith('Body_Paint'), 0.45, 'primer')
    return dict(az=-36, el=17, exp=-0.35)


def throttle(r, col='ano_blue', L=0.17):
    """an open throttle body looking along Z, its plate half shut"""
    return [cyl(r, L, col, hole=r * 0.84, seg=96, ch=0.010), cyl(r * 0.86, 0.02, 'hole', z=0.01, seg=64), put(cyl(r * 0.82, 0.010, 'brass', z=-0.005, seg=64), T(0, 0, L * 0.62) @ R('X', 34)), put(cyl(r * 0.07, r * 1.7, 'steel', z=-r * 0.85, seg=16), T(0, 0, L * 0.62) @ R('Y', 90))] + [bolt(0.016, (r * 0.92 * cos(a), r * 0.92 * sin(a), L)) for a in (pi / 4, 3 * pi / 4, 5 * pi / 4, 7 * pi / 4)]


def engine_front(z0=0.34, col='ano_blue', x=0.0):
    """pulleys and belt on an engine's front (facing -Y): crank below, two above"""
    b = set(sc.objects)
    P = [(0.0, z0, 0.235), (0.36, z0 + 0.46, 0.125), (-0.34, z0 + 0.50, 0.155)]
    for px, pz, r in P:
        put(pulley(r, 5, 0.12, 'black_m', col), T(px, 0, pz) @ R('X', 90))
    L = lobes([(px, pz, r + 0.012) for px, pz, r in P], 60)
    sweep([(p, 0, q) for p, q in L], 1, 'rubber', shape=[(-0.012, -0.050), (0.012, -0.050), (0.012, 0.050), (-0.012, 0.050)], closed=True, smooth=30, up=(0, 1, 0)) if False else None
    n = len(L)
    vs = []
    for p, q in L:
        d = V((p, 0, q - z0 - 0.3)).normalized() * 0.018
        vs += [(p, -0.05, q), (p, 0.05, q), (p + d.x, 0.05, q + d.z), (p + d.x, -0.05, q + d.z)]
    mesh(vs, [(i * 4 + a, i * 4 + (a + 1) % 4, (i + 1) % n * 4 + (a + 1) % 4, (i + 1) % n * 4 + a) for i in range(n) for a in range(4)], 'rubber', smooth=30)
    return [o for o in sc.objects if o not in b]


def valve_cover(L, w, col, n, h=0.16, coils=True):
    """a cam cover along Y, its middle at 0"""
    b = set(sc.objects)
    plate([rrect(w, L, 0.05)], 0.05, 'alu', 0.010, z=0.025)
    plate([rrect(w - 0.04, L - 0.04, 0.06)], h, col, 0.030, z=0.05 + h / 2)
    for i in range(7):
        x = (i - 3) * w * 0.11
        if abs(x) > w * 0.12:
            put(box(0.018, L * 0.84, 0.03, col, 0.007), T(x, 0, 0.055 + h))
    st = L / n
    for i in range(n):
        y = -L / 2 + st * (i + 0.5)
        if coils:
            put([plate([rrect(0.12, 0.15, 0.03)], 0.10, 'black_m', 0.014, z=0.05), box(0.07, 0.10, 0.05, 'plastic', 0.01, (0.08, 0, 0.06))], T(0, y, 0.05 + h))
    for i in range(n + 1):
        for sx in (1, -1):
            bolt(0.020, (sx * (w / 2 - 0.012), -L / 2 + 0.03 + (L - 0.06) * i / n, 0.05))
    put([cyl(0.062, 0.035, 'black_m', seg=48, ch=0.01), box(0.09, 0.022, 0.03, 'black_m', 0.006, (0, 0, 0.045))], T(w * 0.24, -L * 0.36, 0.05 + h))
    return [o for o in sc.objects if o not in b]


def engine_block(L, w, h, z=0):
    """a ribbed block with its sump, along Y"""
    b = set(sc.objects)
    put(box(w, L, h, 'cast', 0.03), T(0, 0, z + h / 2))
    n = 7
    for i in range(n):
        y = -L / 2 + 0.08 + (L - 0.16) * i / (n - 1)
        for sx in (1, -1):
            put(box(0.05, 0.030, h * 0.88, 'cast', 0.010), T(sx * (w / 2 + 0.012), y, z + h / 2))
    for q in (0.22, 0.72):
        for sx in (1, -1):
            put(box(0.045, L * 0.96, 0.030, 'cast', 0.010), T(sx * (w / 2 + 0.010), 0, z + h * q))
    put(box(w + 0.10, L, 0.06, 'cast', 0.012), T(0, 0, z + 0.02))
    put(loft([[(x, y, z) for x, y in rrect(w + 0.02, L - 0.03, 0.05)], [(x, y, z - 0.10) for x, y in rrect(w, L - 0.05, 0.06)], [(x, y - 0.06, z - 0.24) for x, y in rrect(w * 0.82, L * 0.80, 0.08)], [(x, y - 0.06, z - 0.26) for x, y in rrect(w * 0.76, L * 0.76, 0.08)]], 'black_m'), Matrix())
    for i in range(8):
        for sx in (1, -1):
            put(bolt(0.020, kind='hex'), T(sx * (w / 2 + 0.03), -L / 2 + 0.07 + (L - 0.14) * i / 7, z + 0.052))
    return [o for o in sc.objects if o not in b]


def p_engine_inline():
    """a straight six with a red cover, a turbo on its burnt manifold, belts in front"""
    L, n = 1.55, 6
    engine_block(L, 0.50, 0.50)
    put(box(0.54, L, 0.30, 'cast_bright', 0.025), T(0, 0, 0.66))
    put(valve_cover(L, 0.54, 'ano_red', n), T(0, 0, 0.81))
    put(box(0.56, 0.07, 1.00, 'alu', 0.03), T(0, -L / 2 - 0.02, 0.50))
    for z in (0.20, 0.50, 0.80):
        for sx in (1, -1):
            put(bolt(0.022), T(sx * 0.245, -L / 2 - 0.055, z) @ R('X', 90))
    put(engine_front(0.10), T(0, -L / 2 - 0.13, 0))
    # exhaust side (toward the camera, -X)
    for i in range(n):
        y = -L / 2 + L * (i + 0.5) / n
        p = fillet([(-0.26, y, 0.66), (-0.46, y, 0.64), (-0.50, -0.02 + y * 0.30, 0.46), (-0.50, -0.05 + y * 0.10, 0.30)], 0.09)
        sweep(p, 0.052, 'ti_heat', seg=32, heat=heat_at((0.05, 0.7, 0.2), (0.9, 0.9, 0.35)))
        put(box(0.03, 0.16, 0.14, 'steel_m', 0.01), T(-0.285, y, 0.66))
    b = set(sc.objects)
    turbo()
    put([o for o in sc.objects if o not in b], T(-0.62, -0.18, 0.20) @ S(0.33) @ R('X', 90) @ R('Z', -30))
    # intake side: plenum and runners
    for i in range(n):
        y = -L / 2 + L * (i + 0.5) / n
        sweep(fillet([(0.26, y, 0.66), (0.50, y, 0.68), (0.60, y, 0.90)], 0.12), 0.060, 'cast_bright', seg=32)
    put(cyl(0.14, L * 0.98, 'cast_bright', z=-L * 0.49, seg=64, ch=0.04), T(0.60, 0, 0.98) @ R('X', 90))
    put(throttle(0.135), T(0.60, -L * 0.49, 0.98) @ R('X', 90))
    return dict(az=-44, el=22)


def p_engine_v():
    """a V8: two red covers, a cross-plane intake with its throttle, headers, belts in front"""
    L, n = 1.20, 4
    engine_block(L, 0.56, 0.34)
    for sg in (1, -1):
        b = set(sc.objects)
        put(box(0.46, L, 0.36, 'cast', 0.025), T(0, 0, 0.42))
        put(box(0.50, L, 0.22, 'cast_bright', 0.02), T(0, 0, 0.70))
        put(valve_cover(L, 0.44, 'ano_red', n, 0.14, coils=False), T(0, 0, 0.81))
        for i in range(n):
            y = -L / 2 + L * (i + 0.5) / n
            p = fillet([(-0.25, y, 0.70), (-0.40, y, 0.66), (-0.40, y * 0.62 + 0.10, 0.40), (-0.34, y * 0.18 + 0.30, 0.10)], 0.10)
            sweep(p, 0.055, 'ti_heat', seg=32, heat=heat_at((0.0, 0.8, 0.25), (1.0, 0.9, 0.3)))
            put(box(0.03, 0.18, 0.15, 'steel_m', 0.01), T(-0.265, y, 0.70))
            sweep(spline([(-0.02, y, 0.96), (-0.10, y + 0.02, 1.05), (-0.24, y + 0.02, 0.98), (-0.30, y, 0.80)], 10), 0.020, 'silicone_blue', seg=14)
            put(cyl(0.032, 0.07, 'plastic', seg=20), T(-0.02, y, 0.93))
        put([o for o in sc.objects if o not in b], S(sg, 1, 1) @ T(-0.10, 0, 0.14) @ R('Y', -45) @ T(0, 0, 0))
    put(box(0.86, 0.06, 0.62, 'alu', 0.03), T(0, -L / 2 - 0.02, 0.36))
    put(engine_front(0.10), T(0, -L / 2 - 0.12, 0))
    # intake: runners into a plenum with a carbon lid
    for i in range(n):
        y = -L / 2 + L * (i + 0.5) / n
        for sg in (1, -1):
            sweep(spline([(sg * 0.36, y, 0.66), (sg * 0.30, y, 0.86), (sg * 0.16, y, 0.98)], 12), 0.075, 'cast_bright', seg=32)
    put(plate([rrect(0.50, L * 0.96, 0.12)], 0.20, 'cast_bright', 0.05), T(0, 0, 1.02))
    put(plate([rrect(0.38, L * 0.80, 0.09)], 0.04, 'carbon_f', 0.012), T(0, 0, 1.13))
    put(throttle(0.16), T(0, -L * 0.48, 1.03) @ R('X', 90))
    return dict(az=-34, el=22)


def p_engine_rotary():
    """a rotary laid open: the figure-eight housing with its three-sided rotor"""
    e, R1 = 0.095, 0.66
    tro = [(e * cos(3 * a) + R1 * cos(a), e * sin(3 * a) + R1 * sin(a)) for a in [2 * pi * i / 240 for i in range(240)]]
    out = [(x * 1.27, y * 1.32) for x, y in tro]
    hs = [(1.13, a) for a in range(0, 360, 30)]
    hol = [circle(0.034, 20, (e * cos(3 * q) + R1 * cos(q)) * 1.165, (e * sin(3 * q) + R1 * sin(q)) * 1.19) for q in [math.radians(a + 15) for _, a in hs]]
    for z, m, t in ((0, 'alu', 0.34), (-0.27, 'ano_blue', 0.16), (-0.54, 'alu', 0.34), (-0.80, 'ano_blue', 0.14)):
        plate([out] + ([tro] if z == 0 else []) + (hol if z == 0 else []), t, m, 0.012, z=z)
    plate([tro], 0.02, 'steel_d', 0, z=-0.18)
    n = len(tro)
    vs = [(x * 0.999, y * 0.999, z) for z in (0.165, -0.17) for x, y in tro]
    mesh(vs, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], 'polish', smooth=60)
    for h in hol:
        cx, cy = sum(p[0] for p in h) / 20, sum(p[1] for p in h) / 20
        bolt(0.030, (cx, cy, 0.165), mat='ano_gold' if False else 'steel')
    # rotor: three bowed sides with a pocket in each, gear and bearing in its middle
    a0, th = math.radians(24), math.radians(24) * 3
    cx, cy = e * cos(th), e * sin(th)
    tri = []
    for k in range(3):
        a, b = a0 + 2 * pi * k / 3, a0 + 2 * pi * (k + 1) / 3
        p, q = V((R1 * 0.985 * cos(a), R1 * 0.985 * sin(a))), V((R1 * 0.985 * cos(b), R1 * 0.985 * sin(b)))
        mid = (p + q) / 2
        for i in range(24):
            t = i / 24
            v = p.lerp(q, t) + mid.normalized() * 0.135 * 4 * t * (1 - t)
            tri.append((v.x, v.y))
    b = set(sc.objects)
    plate([tri, circle(0.27, 80)], 0.30, 'cast_bright', 0.014)
    plate([[(x * 0.86, y * 0.86) for x, y in tri], [(x * 0.80, y * 0.80) for x, y in tri]], 0.02, 'steel_d', 0.004, z=0.146)
    put(gear(0.285, 30, 0.10, 'steel', bore=0.20), T(0, 0, 0.09)) if False else None
    cyl(0.29, 0.03, 'steel_m', hole=0.235, z=0.14, seg=96, ch=0.006)
    cyl(0.235, 0.24, 'brass', hole=0.205, z=-0.10, seg=96)
    for k in range(3):
        a = a0 + 2 * pi * k / 3
        put(box(0.07, 0.022, 0.30, 'ano_red', 0.004), R('Z', math.degrees(a)) @ T(R1 * 0.96, 0, 0))
        for q in (-1, 1):
            put(cyl(0.050, 0.02, 'hole', z=0.142, seg=32), R('Z', math.degrees(a) + q * 0 + 60) @ T(0.40, 0.0 + q * 0.09, 0))
    put([o for o in sc.objects if o not in b], T(cx, cy, 0))
    # the eccentric shaft
    cyl(0.200, 0.20, 'steel_m', z=0.0, seg=80, ch=0.012)
    put(sc.objects[-1], T(cx, cy, 0))
    cyl(0.115, 1.60, 'polish', z=-1.05, seg=64, ch=0.012)
    put(plate([circle(0.095, 6)], 0.10, 'ano_gold', 0.01), T(0, 0, 0.58))
    for y in (-0.10, 0.10):  # twin plugs
        q = [plate([circle(0.055, 6)], 0.06, 'steel', 0.006, z=0.03), cyl(0.034, 0.16, 'ceramic_w', z=0.06, seg=32, ch=0.006), cyl(0.045, 0.14, 'silicone_red', z=0.17, seg=32, ch=0.014)]
        put(q, T(0.86, y * 1.3, 0) @ R('Y', 90))
    put(list(sc.objects), R('X', 90))
    return dict(az=-32, el=14)


def p_engine_flat():
    """a boxer engine: two flat banks, a coloured cover on each side, the intake on top"""
    L = 1.05
    put(box(0.62, L, 0.46, 'cast', 0.04), T(0, 0, 0.30))
    for y in np.linspace(-L / 2 + 0.08, L / 2 - 0.08, 6):
        put(box(0.66, 0.03, 0.42, 'cast', 0.01), T(0, y, 0.30))
    for sg in (1, -1):
        put(box(0.34, L * 0.96, 0.42, 'cast_bright', 0.025), T(sg * 0.46, 0, 0.30))
        put(valve_cover(L * 0.96, 0.44, 'ano_red', 3, 0.13, coils=True), T(sg * 0.62, 0, 0.30) @ R('Y', 90 * sg))
        for i in range(3):
            y = -L / 2 + L * (i + 0.5) / 3
            sweep(fillet([(sg * 0.46, y, 0.50), (sg * 0.46, y, 0.80), (sg * 0.16, y, 0.88)], 0.17), 0.075, 'cast_bright', seg=32)
            sweep(fillet([(sg * 0.46, y, 0.10), (sg * 0.46, y, -0.08), (sg * 0.30, y * 0.4 + 0.10, -0.14), (sg * 0.24, 0.50, -0.14)], 0.10), 0.052, 'ti_heat', seg=32, heat=heat_at((0.0, 0.8, 0.3), (1, 0.9, 0.3)))
    put(plate([rrect(0.46, L * 0.98, 0.14)], 0.24, 'cast_bright', 0.07), T(0, 0, 0.94))
    put(plate([rrect(0.32, L * 0.74, 0.09)], 0.04, 'carbon_f', 0.012), T(0, 0, 1.07))
    put(throttle(0.15), T(0, -L * 0.48, 0.94) @ R('X', 90))
    put(box(0.70, 0.06, 0.50, 'alu', 0.03), T(0, -L / 2 - 0.02, 0.32))
    put(engine_front(0.10), T(0, -L / 2 - 0.12, 0.05))
    put(loft([[(x, y, 0.09) for x, y in rrect(0.56, L * 0.9, 0.06)], [(x, y, -0.10) for x, y in rrect(0.44, L * 0.7, 0.08)]], 'black_m'), Matrix())
    return dict(az=-34, el=24)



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
