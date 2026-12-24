"""jewel_photos.py: catalogue photos of the 19 jewels of the MYANMAR GEMS MUSEUM shop window (24 Dec 2026), in the same studio as the
car parts (part_photos.py: its lamps, camera, helpers and its cut-out; this file only adds the jewels, the metals and the stones).
  1. blender -b --factory-startup --python tools/ui_pack/jewel_photos.py -- <raw folder> <picture ...|all> [res=1024] [samples=160]
  2. python tools/ui_pack/jewel_photos.py finish <raw folder> <out folder> [picture ...]      cut out, sharpened, 256 x 256
  3. python tools/ui_pack/jewel_photos.py sheet <out.png> <height px> <folder> [picture ...]  all of them on the dark card
A jewel is a function p_<id>() that builds it and returns its view (see part_photos.studio). Stones are real cuts (planes, not a drawing):
glass with the stone's own refractive index, split in three colours for the fire; they look out on a studio of small bright cards
(gem_light), which the metal does not see."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
try:
    import bpy
except ImportError:  # plain Python: the cut-out and the sheet are part_photos' own
    import runpy
    runpy.run_path(os.path.join(HERE, 'part_photos.py'), run_name='__main__')
    sys.exit()

import itertools
import random
import bmesh
import numpy as np
from mathutils import Matrix, Vector as V
import part_photos as P
from part_photos import T, R, S, put, mesh, dup, ring_of, lathe, cyl, circle, rrect, plate, box, fillet, spline, sweep, loft

pi, sin, cos = math.pi, math.sin, math.cos
FRONT = R('X', 90)  # things are made lying on their back (z = toward the viewer, y = up); this stands them up


# ---------------------------------------------------------------- metals, stones, cloth
def nodes(name):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    P.MATS[name] = m

    def node(kind, **kw):
        n = nt.nodes.new(kind)
        for k, v in kw.items():
            setattr(n, k, v)
        return n
    b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    out = next(n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL')
    return nt, node, nt.links.new, b, out


def metal(name, c, r, bev=0.006, brush=0, sun=0, m=1.0, coat=0, spec=0.5, bump=None, sheen=0):
    """polished metal; brush: fine lines along x; sun: a dial's sunray; bump: (scale, strength) of a grain"""
    nt, node, link, b, _ = nodes(name)
    i = b.inputs
    i['Base Color'].default_value, i['Metallic'].default_value = (*c, 1), m
    i['Clearcoat'].default_value, i['Clearcoat Roughness'].default_value, i['Specular'].default_value = coat, 0.03, spec
    i['Sheen'].default_value = sheen
    co = node('ShaderNodeTexCoord')
    n = node('ShaderNodeTexNoise')
    n.inputs['Scale'].default_value = 7
    link(co.outputs['Object'], n.inputs['Vector'])
    mr = node('ShaderNodeMapRange')
    mr.inputs['To Min'].default_value, mr.inputs['To Max'].default_value = r * 0.8, r * 1.2
    link(n.outputs['Fac'], mr.inputs['Value'])
    link(mr.outputs[0], i['Roughness'])
    be = node('ShaderNodeBevel', samples=6)
    be.inputs['Radius'].default_value = bev
    nor = be.outputs[0]
    if brush or bump:
        q = node('ShaderNodeTexNoise')
        mp = node('ShaderNodeMapping')
        mp.inputs['Scale'].default_value = (2, 90, 90) if brush else (1, 1, 1)
        q.inputs['Scale'].default_value = 1.6 if brush else bump[0]
        link(co.outputs['Object'], mp.inputs[0])
        link(mp.outputs[0], q.inputs['Vector'])
        bp = node('ShaderNodeBump')
        bp.inputs['Strength'].default_value, bp.inputs['Distance'].default_value = (brush, 0.01) if brush else (bump[1], 0.012)
        link(q.outputs['Fac'], bp.inputs['Height'])
        link(nor, bp.inputs['Normal'])
        nor = bp.outputs[0]
    if sun:
        i['Anisotropic'].default_value = sun
        i['Anisotropic Rotation'].default_value = 0.25
        tg = node('ShaderNodeTangent', direction_type='RADIAL', axis='Z')
        link(tg.outputs[0], i['Tangent'])
    link(nor, i['Normal'])


def stone(name, tint, ior, fire=0.018, foil=False):
    """a clear stone. Going in, each of the three colours is bent by its own index (the fire); inside, one index, and tint is what each
    pass or inner reflection leaves. (Three colours at every facet would throw away two of three paths each time: grey, noisy stones.) foil: the underside
    of a coloured stone, a mirror inside as with a foiled setting: below an index of 2 the light would fall out at the bottom"""
    nt, node, link, b, out = nodes(name)
    nt.nodes.remove(b)

    def fresnel():
        n = node('ShaderNodeFresnel')
        n.inputs['IOR'].default_value = ior
        return n.outputs[0]

    def bend(col, n_):
        n = node('ShaderNodeBsdfRefraction')
        n.inputs['Color'].default_value, n.inputs['Roughness'].default_value, n.inputs['IOR'].default_value = (*col, 1), 0, n_
        return n.outputs[0]

    def mirror(col):
        n = node('ShaderNodeBsdfGlossy')
        n.inputs['Color'].default_value, n.inputs['Roughness'].default_value = (*col, 1), 0
        return n.outputs[0]

    def mix(f, x, y):
        n = node('ShaderNodeMixShader')
        link(f, n.inputs[0])
        link(x, n.inputs[1])
        link(y, n.inputs[2])
        return n.outputs[0]

    def plus(x, y):
        n = node('ShaderNodeAddShader')
        link(x, n.inputs[0])
        link(y, n.inputs[1])
        return n.outputs[0]
    t = tint
    split = plus(plus(bend((t[0], 0, 0), ior - fire), bend((0, t[1], 0), ior)), bend((0, 0, t[2]), ior + fire))
    outer, inner = mix(fresnel(), split, mirror((1, 1, 1))), mirror(t) if foil else mix(fresnel(), bend(t, ior), mirror(t))
    link(mix(node('ShaderNodeNewGeometry').outputs['Backfacing'], outer, inner), out.inputs[0])


def spark(name, tint, k, base=(0.02, 0.02, 0.022), floor=0.0):
    """a stone too small to trace: each facet shows the bright or the dark card that lies in its mirror direction; every stone its own"""
    nt, node, link, b, _ = nodes(name)
    i = b.inputs
    i['Base Color'].default_value, i['Metallic'].default_value, i['Roughness'].default_value, i['Specular'].default_value = (*base, 1), 0, 0.02, 1.0
    co, ob, ad, vo, sp, rp, mx = (node(x) for x in ('ShaderNodeTexCoord', 'ShaderNodeObjectInfo', 'ShaderNodeVectorMath', 'ShaderNodeTexVoronoi', 'ShaderNodeSeparateXYZ', 'ShaderNodeValToRGB', 'ShaderNodeMixRGB'))
    mu = node('ShaderNodeVectorMath', operation='SCALE')
    cb = node('ShaderNodeCombineXYZ')
    link(ob.outputs['Random'], cb.inputs[0])
    link(cb.outputs[0], mu.inputs[0])
    mu.inputs['Scale'].default_value = 60
    link(co.outputs['Reflection'], ad.inputs[0])
    link(mu.outputs[0], ad.inputs[1])
    link(ad.outputs[0], vo.inputs['Vector'])
    vo.inputs['Scale'].default_value = 2.6
    link(vo.outputs['Color'], sp.inputs[0])
    link(sp.outputs[0], rp.inputs[0])
    rp.color_ramp.interpolation = 'CONSTANT'
    e = rp.color_ramp.elements
    e.new(0.5), e.new(0.5)
    for x, (q, v) in zip(e, ((0.0, 0.05), (0.22, 0.30), (0.45, 0.62), (0.72, 1.6))):
        v = max(v, floor)
        x.position, x.color = q, (v * 0.96, v, v * 1.05, 1)
    mx.blend_type = 'MULTIPLY'
    mx.inputs[0].default_value = 1
    link(rp.outputs[0], mx.inputs[1])
    mx.inputs[2].default_value = (*tint, 1)
    link(mx.outputs[0], i['Emission'])
    i['Emission Strength'].default_value = k


def crystal(name='crystal', k=0.8):
    """a watch glass: clear, with the reflection a flat glass has"""
    nt, node, link, b, out = nodes(name)
    nt.nodes.remove(b)
    fr = node('ShaderNodeFresnel')
    fr.inputs['IOR'].default_value = 1.35
    mu = node('ShaderNodeMath', operation='MULTIPLY')
    link(fr.outputs[0], mu.inputs[0])
    mu.inputs[1].default_value = k
    tr, gl, ms = node('ShaderNodeBsdfTransparent'), node('ShaderNodeBsdfGlossy'), node('ShaderNodeMixShader')
    gl.inputs['Roughness'].default_value = 0.01
    link(mu.outputs[0], ms.inputs[0])
    link(tr.outputs[0], ms.inputs[1])
    link(gl.outputs[0], ms.inputs[2])
    link(ms.outputs[0], out.inputs[0])


def lens(name, top, low, z0, z1, mirror, coat=0.10):
    """a sunglass lens, dark above and lighter below, with a thin mirror coat"""
    nt, node, link, b, out = nodes(name)
    nt.nodes.remove(b)
    geo, sep, mr, rp = node('ShaderNodeNewGeometry'), node('ShaderNodeSeparateXYZ'), node('ShaderNodeMapRange'), node('ShaderNodeValToRGB')
    link(geo.outputs['Position'], sep.inputs[0])
    link(sep.outputs[2], mr.inputs['Value'])
    mr.inputs['From Min'].default_value, mr.inputs['From Max'].default_value = z0, z1
    link(mr.outputs[0], rp.inputs[0])
    e = rp.color_ramp.elements
    e[0].color, e[1].color = (*low, 1), (*top, 1)
    di, rf, m1 = node('ShaderNodeBsdfDiffuse'), node('ShaderNodeBsdfRefraction'), node('ShaderNodeMixShader')
    rf.inputs['IOR'].default_value, rf.inputs['Roughness'].default_value = 1.0, 0
    link(rp.outputs[0], di.inputs[0])
    hs = node('ShaderNodeGamma')
    hs.inputs[1].default_value = 0.6
    link(rp.outputs[0], hs.inputs[0])
    link(hs.outputs[0], rf.inputs[0])
    m1.inputs[0].default_value = 0.45
    link(rf.outputs[0], m1.inputs[1])
    link(di.outputs[0], m1.inputs[2])
    fr = node('ShaderNodeFresnel')
    fr.inputs['IOR'].default_value = 1.6
    ad = node('ShaderNodeMath', operation='ADD', use_clamp=True)
    link(fr.outputs[0], ad.inputs[0])
    ad.inputs[1].default_value = coat
    gl, m2 = node('ShaderNodeBsdfGlossy'), node('ShaderNodeMixShader')
    gl.inputs[0].default_value, gl.inputs['Roughness'].default_value = (*mirror, 1), 0.015
    link(ad.outputs[0], m2.inputs[0])
    link(m1.outputs[0], m2.inputs[1])
    link(gl.outputs[0], m2.inputs[2])
    link(m2.outputs[0], out.inputs[0])


def leather(name, c):
    """alligator strap: square scales with dark furrows"""
    nt, node, link, b, _ = nodes(name)
    uv, vo, rp, bp = node('ShaderNodeUVMap'), node('ShaderNodeTexVoronoi', feature='DISTANCE_TO_EDGE', distance='CHEBYCHEV') if False else node('ShaderNodeTexVoronoi', feature='DISTANCE_TO_EDGE'), node('ShaderNodeValToRGB'), node('ShaderNodeBump')
    link(uv.outputs[0], vo.inputs['Vector'])
    vo.inputs['Scale'].default_value = 1
    vo.inputs['Randomness'].default_value = 0.45
    link(vo.outputs[0], rp.inputs[0])
    e = rp.color_ramp.elements
    e[0].position, e[1].position = 0.0, 0.16
    e[0].color, e[1].color = (0, 0, 0, 1), (1, 1, 1, 1)
    mx = node('ShaderNodeMixRGB')
    mx.inputs[1].default_value, mx.inputs[2].default_value = (*[v * 0.25 for v in c], 1), (*c, 1)
    link(rp.outputs[0], mx.inputs[0])
    link(mx.outputs[0], b.inputs['Base Color'])
    link(rp.outputs[0], bp.inputs['Height'])
    bp.inputs['Strength'].default_value, bp.inputs['Distance'].default_value = 0.9, 0.03
    link(bp.outputs[0], b.inputs['Normal'])
    b.inputs['Roughness'].default_value, b.inputs['Clearcoat'].default_value, b.inputs['Clearcoat Roughness'].default_value = 0.34, 0.4, 0.2


GOLD, WHITE, ROSE = (0.94, 0.59, 0.19), (0.66, 0.675, 0.71), (0.88, 0.43, 0.30)


def materials():
    P.MATS.clear()
    for n, c in (('gold', GOLD), ('white', WHITE), ('rose', ROSE), ('steel_', (0.40, 0.41, 0.435)), ('silver', (0.78, 0.78, 0.79))):
        metal(n, c, 0.15 if n == 'steel_' else 0.10)
        metal(n + '_s', c, 0.30, brush=0.12)  # satin
        metal(n + '_d', [v * 0.45 for v in c], 0.32)  # the ground behind stones, in its own shadow
    stone('diamond', (0.985, 0.985, 0.985), 2.418, 0.045)
    for f in ('', '_foil'):
        stone('ruby' + f, (0.90, 0.13, 0.20), 1.77, foil=bool(f))
        stone('emerald' + f, (0.13, 0.80, 0.42), 1.58, 0.014, foil=bool(f))
        stone('sapphire' + f, (0.20, 0.38, 0.94), 1.77, foil=bool(f))
    stone('pink', (0.975, 0.60, 0.77), 2.418, 0.045)
    spark('ice', (1, 1, 1), 0.85)
    spark('ice_c', (1, 1, 1), 0.80, floor=0.16)
    spark('black_dia', (0.9, 0.95, 1.1), 0.05, (0.004, 0.004, 0.005))
    crystal()
    metal('dial_black', (0.012, 0.013, 0.016), 0.36, sun=0.7, m=0.6, coat=0.6)
    metal('dial_blue', (0.010, 0.035, 0.16), 0.34, sun=0.8, m=0.8, coat=0.5)
    metal('dial_gold', (0.80, 0.50, 0.17), 0.36, sun=0.8, coat=0.3)
    metal('dial_silver', (0.60, 0.61, 0.64), 0.38, sun=0.8, coat=0.3)
    metal('insert', (0.008, 0.009, 0.012), 0.16, m=0.0, coat=1.0)
    metal('lume', (0.86, 0.90, 0.84), 0.35, m=0.0)
    metal('ink', (0.80, 0.80, 0.80), 0.4, m=0.0)
    metal('blued', (0.02, 0.06, 0.42), 0.14)
    metal('gear_', (0.80, 0.55, 0.24), 0.22)
    metal('red_hand', (0.60, 0.012, 0.012), 0.25, m=0.0, coat=0.6)
    metal('velvet_red', (0.22, 0.002, 0.008), 0.9, m=0.0, spec=0.05, bump=(60, 0.25), sheen=0.35)
    metal('velvet_blue', (0.012, 0.022, 0.20), 0.9, m=0.0, spec=0.05, bump=(60, 0.25), sheen=0.4)
    metal('horn', (0.030, 0.014, 0.008), 0.18, m=0.0, coat=1.0)
    metal('black_', (0.012, 0.012, 0.014), 0.2, m=0.0, coat=0.8)
    metal('pad_', (0.55, 0.52, 0.47), 0.15, m=0.0, coat=0.8)
    leather('croc', (0.020, 0.018, 0.020))
    metal('thread', (0.55, 0.30, 0.22), 0.6, m=0.0)


# ---------------------------------------------------------------- stones: the cut as a list of planes (normal, distance)
MESHES = {}


def facet(az, slope, r, z):
    """the plane that passes the point at distance r and height z in direction az, leaning in by slope (degrees; below 0 = pavilion)"""
    a, s = math.radians(az), math.radians(abs(slope))
    n = (sin(s) * cos(a), sin(s) * sin(a), cos(s) * (1 if slope > 0 else -1))
    return n, sin(s) * r + n[2] * z


def cut_planes(kind):
    if kind == 'round':  # the modern brilliant: table 57, crown 34.5, pavilion 40.8 degrees, 57 facets
        g, h = 0.035, 0.43 * math.tan(math.radians(34.5))
        c1, c2 = cos(math.radians(11.25)), cos(math.radians(22.5))
        L = [((0, 0, 1), g + h)]
        L += [facet(45 * k, 34.5, 1, g) for k in range(8)]
        L += [facet(45 * k + 22.5, 21, 0.57 * c2, g + h) for k in range(8)]
        L += [facet(22.5 * k + 11.25, 42, c1, g) for k in range(16)]
        L += [facet(45 * k, -40.8, 1, 0) for k in range(8)]
        L += [facet(22.5 * k + 11.25, -42.2, c1, 0) for k in range(16)]
        return L + [facet(360 / 32 * k, 90, 0.995, 0) for k in range(32)]
    if kind == 'small':  # the little ones: a single cut, 17 facets
        L = [((0, 0, 1), 0.40)] + [facet(45 * k, 36, 0.98, 0.03) for k in range(8)]
        return L + [facet(45 * k, -40.8, 0.98, 0) for k in range(8)] + [facet(22.5 * k, 90, 0.98, 0) for k in range(16)]
    w, h, c = dict(emerald=(0.78, 1.0, 0.18), square=(1.0, 1.0, 0.24), baguette=(0.5, 1.0, 0.0))[kind]  # step cuts: half width, half height, corner
    L = [((0, 0, 1), 0.36)]
    sides = [(0, w), (180, w), (90, h), (270, h)]
    if c:
        sides += [(a, (w + h - c * 1.4) * math.sqrt(0.5)) for a in (45, 135, 225, 315)]
    for a, r in sides:
        L.append(facet(a, 90, r, 0))
        zz, rr = 0.04, r
        for sl, dr in ((52, 0.11), (40, 0.12), (28, 0.14)):
            L.append(facet(a, sl, rr, zz))
            rr, zz = rr - dr, zz + dr * math.tan(math.radians(sl))
        zz, rr = 0.0, r
        for sl, dr in ((56, 0.22), (46, 0.26), (38, 0.5)):
            L.append(facet(a, -sl, rr, zz))
            rr, zz = rr - dr, zz - dr * math.tan(math.radians(sl))
    if kind == 'square':  # its table corners and sides get star facets, so it does not look like a tile
        L += [facet(a + 22.5, 24, 0.66, 0.33) for a in range(0, 360, 45)]
    return L


def squarish(a, p=3.0):
    """how much further out a cushion shape reaches than a circle, in direction a"""
    return (abs(cos(a)) ** p + abs(sin(a)) ** p) ** (-1 / p)


def cushion(r, k=0.0, n=160):
    return [((r * squarish(a) + k) * cos(a), (r * squarish(a) + k) * sin(a)) for a in [2 * pi * i / n for i in range(n)]]


def cut_mesh(kind):
    """the solid all the planes leave: corners = where three planes meet inside all others"""
    if kind in MESHES:
        return MESHES[kind]
    if kind == 'cushion':  # a brilliant pulled into a soft square, a little deeper: a coloured stone leaks light below 41 degrees
        me = cut_mesh('round').copy()
        for v in me.vertices:
            k = squarish(math.atan2(v.co.y, v.co.x))
            v.co = (v.co.x * k, v.co.y * k, v.co.z * 1.08)
        MESHES[kind] = me
        return me
    L = cut_planes(kind)
    N, D = np.array([p[0] for p in L], float), np.array([p[1] for p in L], float)
    ix = np.array(list(itertools.combinations(range(len(L)), 3)))
    a, b, c = N[ix[:, 0]], N[ix[:, 1]], N[ix[:, 2]]
    det = np.einsum('ij,ij->i', a, np.cross(b, c))
    ok = np.abs(det) > 1e-7
    a, b, c, ix, det = a[ok], b[ok], c[ok], ix[ok], det[ok]
    p = (D[ix[:, 0], None] * np.cross(b, c) + D[ix[:, 1], None] * np.cross(c, a) + D[ix[:, 2], None] * np.cross(a, b)) / det[:, None]
    p = p[(p @ N.T <= D + 1e-6).all(1)]
    vs = []
    for q in p:
        if not any(np.abs(q - v).max() < 2e-4 for v in vs):
            vs.append(q)
    vs = np.array(vs)
    fs = []
    for n, d in zip(N, D):
        on = np.nonzero(np.abs(vs @ n - d) < 4e-4)[0]
        if len(on) < 3:
            continue
        m = vs[on].mean(0)
        u = vs[on[0]] - m
        u /= np.linalg.norm(u)
        w = np.cross(n, u)
        an = np.arctan2((vs[on] - m) @ w, (vs[on] - m) @ u)
        f = tuple(int(i) for i in on[np.argsort(an)])
        if f not in fs:
            fs.append(f)
    me = bpy.data.meshes.new(kind)
    me.from_pydata([tuple(v) for v in vs], [], fs)
    me.validate()
    b = bmesh.new()
    b.from_mesh(me)
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    b.to_mesh(me)
    b.free()
    me['made'] = len(fs)
    MESHES[kind] = me
    return me


def gem(kind, mat, r, m=None, sx=1.0, sy=1.0):
    """a stone, its girdle r big round the origin, table toward z; m places it"""
    key = kind + mat
    if key not in MESHES:
        me = cut_mesh(kind).copy()
        me.materials.clear()
        me.materials.append(P.M(mat))
        if mat + '_foil' in P.MATS:
            me.materials.append(P.M(mat + '_foil'))
            for f in me.polygons:
                f.material_index = 1 if f.normal.z < -0.1 else 0
        MESHES[key] = me
    o = bpy.data.objects.new('gem', MESHES[key])
    P.sc.collection.objects.link(o)
    return put(o, (m or Matrix()) @ S(r * sx, r * sy, r))


def copies(o, ms):
    """one thing (or a list) at many places; the first is taken away"""
    a = list(o) if isinstance(o, (list, tuple)) else [o]
    base = [x.matrix_world.copy() for x in a]
    out = []
    for m in ms:
        for x, b in zip(a, base):
            c = x.copy()
            P.sc.collection.objects.link(c)
            c.matrix_world = m @ b
            out.append(c)
    for x in a:
        bpy.data.objects.remove(x)
    return out


def flat(xs):
    out = []
    for x in xs:
        out += flat(x) if isinstance(x, (list, tuple)) else [x]
    return out


def new(before):
    return [o for o in P.sc.objects if o not in before]


def have():
    return set(P.sc.objects)


# ---------------------------------------------------------------- small jeweller's parts
def torus(R0, r, mat, z=0, seg=96, k=16, flat_=1.0):
    return lathe([(R0 + r * cos(2 * pi * i / k), z + r * flat_ * sin(2 * pi * i / k)) for i in range(k)], mat, seg, closed=True, smooth=60)


def ball(r, mat, at=(0, 0, 0), seg=32):
    k = seg // 2
    return put(lathe([(max(0, r * sin(pi * i / k)), -r * cos(pi * i / k)) for i in range(k + 1)], mat, seg, smooth=60), T(*at))


def frame_at(p, t, face):
    """axes on a path: x along it, z toward face"""
    t = t.normalized()
    n = (face - t * face.dot(t)).normalized()
    b = n.cross(t)
    return Matrix(((t.x, b.x, n.x, p.x), (t.y, b.y, n.y, p.y), (t.z, b.z, n.z, p.z), (0, 0, 0, 1)))


def even(pts, n, closed=True):
    """n points at the same distance along a line, with its direction there; and its length"""
    a = np.array([tuple(q) for q in pts])
    if closed:
        a = np.vstack([a, a[:1]])
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(a, axis=0), axis=1))]
    s = np.linspace(0, d[-1], n, endpoint=not closed)
    f = lambda s_: np.stack([np.interp(s_ % d[-1] if closed else np.clip(s_, 0, d[-1]), d, a[:, i]) for i in range(3)], 1)
    e = d[-1] / n * 0.4
    q, t = f(s), f(s + e) - f(s - e)
    return [V(x) for x in q], [V(x).normalized() for x in t], d[-1]


def neck(w=0.90, h=1.0, d=0.42, top=0.60, vee=0.0, narrow=0.20, n=1440):
    """a chain as it hangs on a neck: a U in front (vee: pulled to a point by a pendant), closing behind the neck, narrower and further
    back; its lowest point comes first"""
    out = []
    for i in range(n):
        t = 2 * pi * i / n
        c = cos(t)
        e = 0.90 + vee * max(0, c) ** 2
        x = w * math.copysign(abs(sin(t)) ** e, sin(t)) * (1 + narrow * min(0, c))
        out.append((x, -d * c, -h * c * (1 if c > 0 else top)))
    return out


def drape(gap, h=1.10):
    """a heavy chain alone: a deep U that closes toward its clasp at the back of the neck; an open line, gap = room for the clasp"""
    half = [(0, 0, -h), (0.40, 0, -h + 0.09), (0.68, 0, -h + 0.37), (0.775, 0, -h + 0.78), (0.70, 0, -h + 1.22), (0.52, 0, -h + 1.60), (0.36, 0, -h + 1.84), (gap, 0, -h + 1.98)]
    half = [(x, -0.32 + 0.30 * (z + h), z) for x, _, z in half]
    p = spline([(-x, y, z) for x, y, z in half[:0:-1]] + half, 60)
    return [tuple(q) for q in p]


def chest(p):
    return V((p.x * 0.42, -1, 0.34 + 0.10 * p.z))


def curb_link(cut_=0.44, a=1.0, b=0.82, h=0.40, r_end=0.33, r_side=0.43, tn=0.40, nu=72, nv=28):
    """one link of a cuban chain: a ring pressed into a saddle, so that it lies in the next one, then filed flat (cut_) on both sides"""
    vs, fs = [], []
    for i in range(nu):
        u = 2 * pi * i / nu
        x, y, z = a * cos(u), b * sin(u), h * sin(2 * u)
        e = V((b * cos(u), a * sin(u), 0)).normalized()
        wr = r_end + (r_side - r_end) * sin(u) ** 2
        for j in range(nv):
            f = 2 * pi * j / nv
            q = e * (wr * cos(f))
            vs.append((x + q.x, y + q.y, min(cut_, max(-cut_, z + tn * sin(f)))))
    for i in range(nu):
        for j in range(nv):
            k, m = (i + 1) % nu, (j + 1) % nv
            fs.append((i * nv + j, k * nv + j, k * nv + m, i * nv + m))
    return vs, fs


def link_field(cut_, r, gap=1.05, edge=0.55, a=1.0, b=0.82, h=0.40, r_end=0.33, r_side=0.43, tn=0.40):
    """where stones of radius r go on the flat of a link: a honeycomb, kept inside its edge"""
    u = np.linspace(0, 2 * pi, 720, endpoint=False)
    c = np.stack([a * np.cos(u), b * np.sin(u)], 1)
    q = np.clip((cut_ - h * np.sin(2 * u)) / tn, 0, 1)
    half = (r_end + (r_side - r_end) * np.sin(u) ** 2) * np.sqrt(1 - q * q) * (h * np.sin(2 * u) + tn > cut_)
    out = []
    s = 2 * r * gap
    for j in range(-12, 13):
        for i in range(-12, 13):
            p = np.array([(i + (0.5 if j % 2 else 0)) * s, j * s * 0.866])
            d = np.linalg.norm(c - p, axis=1)
            k = int(d.argmin())
            if d[k] < half[k] - r * edge:
                out.append(p)
    return out


def curb_chain(path, n, mat, face=chest, ice=None, wide=1.0, closed=True):
    """a cuban chain of n links along a path; ice = the stones' material"""
    ps, ts, L = even(path, n, closed)
    k = L / (n if closed else n - 1) / 1.335
    top = 0.28 if ice else 0.46
    kit = [mesh(*curb_link(top), mat, smooth=32)]
    if ice:
        kit += [gem('small', ice, 0.150, T(x, y, top + 0.015) @ R('Z', 40 * i)) for i, (x, y) in enumerate(link_field(top, 0.145))]
    return copies(kit, [frame_at(p, t, face(p)) @ S(k, k * wide, k) for p, t in zip(ps, ts)])


def rope_chain(path, mat, R1=0.054, r1=0.027, rho=0.066, turn=0.50, face=chest, k=1.0, closed=True):
    """a rope chain: two strands of small rings wound round each other"""
    R1, r1, rho, turn = R1 * k, r1 * k, rho * k, turn * k
    ps, ts, L = even(path, 4000, closed)
    turns = round(L / turn)
    out = []
    for s in (0, 1):
        line = []
        for i, (p, t) in enumerate(zip(ps, ts)):
            f = frame_at(p, t, face(p))
            a = 2 * pi * turns * i / len(ps) + pi * s
            line.append(f @ V((0, rho * cos(a), rho * sin(a))))
        m = int(even(line, 10, closed)[2] / (r1 * 1.95))
        q, d, _ = even(line, m, closed)
        out += copies(torus(R1, r1, mat, seg=28, k=12), [frame_at(x, y, V((0.3, -1, 0.2))) @ R('Y', 90) @ R('X', 18) for x, y in zip(q, d)])
    return out


def cable_chain(path, n, mat, w=0.62, wire=0.21, face=chest):
    """a fine cable chain: oval links, every second one turned"""
    ps, ts, L = even(path, n)
    k = L / n
    a = 0.86
    o = sweep([(a * cos(2 * pi * i / 40), w * sin(2 * pi * i / 40), 0) for i in range(40)], wire, mat, seg=12, closed=True, smooth=60)
    return copies(o, [frame_at(p, t, face(p)) @ R('X', 45 if i % 2 else -45) @ S(k) for i, (p, t) in enumerate(zip(ps, ts))])


def prong(r, a, mat, w=0.075, low=0.62, z0=-0.62, over=0.80, sx=1, sy=1):
    """a claw from under the stone over its edge"""
    p = spline([(low * r, 0, z0 * r), (0.90 * r, 0, -0.28 * r), (1.045 * r, 0, 0.02 * r), (0.98 * r, 0, 0.17 * r), (over * r, 0, 0.275 * r)], 12)
    q = [(x * cos(a) * sx, x * sin(a) * sy, z) for x, _, z in p]
    return sweep(q, lambda t: w * r * (1 if t < 0.94 else math.sqrt(max(0.05, 1 - ((t - 0.94) / 0.06) ** 2))), mat, seg=14, smooth=60)


def basket(r, n, mat, a0=0.0, w=0.075, sx=1, sy=1, rails=(-0.30, -0.60)):
    """claws and the two rails under a stone of radius r"""
    out = [prong(r, a0 + 2 * pi * i / n, mat, w, sx=sx, sy=sy) for i in range(n)]
    for z in rails:
        q = 0.90 if z > -0.45 else 0.66
        out.append(put(torus(q * r, w * r * 0.8, mat, z * r), S(sx, sy, 1)))
    return out


def halo(r, n, d, mat, ice='ice', z=0.0, sx=1, sy=1, bead=True):
    """a ring of small stones of diameter d in a metal channel, middle line at radius r"""
    out = [put(lathe([(r - d * 0.62, z - d * 0.9), (r + d * 0.60, z - d * 0.9), (r + d * 0.66, z - 0.1 * d), (r + d * 0.62, z + d * 0.12), (r + d * 0.50, z + d * 0.10), (r + d * 0.46, z - d * 0.05), (r - d * 0.46, z - d * 0.05), (r - d * 0.50, z + d * 0.10), (r - d * 0.62, z + d * 0.12)], mat, 120, closed=True), S(sx, sy, 1))]
    pts, _, _ = even([(r * cos(2 * pi * i / 720) * sx, r * sin(2 * pi * i / 720) * sy, 0) for i in range(720)], n)
    for i, p in enumerate(pts):
        out.append(gem('small', ice, d * 0.48, T(p.x, p.y, z + d * 0.02) @ R('Z', i * 29)))
    if bead:
        for sg in (1, -1):
            q, _, _ = even([((r + sg * d * 0.42) * cos(2 * pi * (i + 0.5 / n * 720) / 720) * sx, (r + sg * d * 0.42) * sin(2 * pi * (i + 0.5 / n * 720) / 720) * sy, 0) for i in range(720)], n)
            out += copies(ball(d * 0.10, mat, seg=12), [T(p.x, p.y, z + d * 0.14) for p in q])
    return out


# ---------------------------------------------------------------- necklaces
def p_rope_silver():
    """a thick twisted silver rope chain with its lobster clasp behind the neck"""
    path = drape(0.24)
    rope_chain(path, 'silver', closed=False, k=1.12)
    a, b = V(path[-1]), V(path[-1]) - V(path[-12])
    for sg in (1, -1):  # end caps, each with its eye
        e, d = V((sg * a.x, a.y, a.z)), V((sg * b.x, b.y, b.z)).normalized()
        m = T(*e) @ d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
        put(lathe([(0, 0.13), (0.045, 0.125), (0.085, 0.07), (0.128, 0.05), (0.132, 0.03), (0.132, -0.09), (0.120, -0.11), (0, -0.11)], 'silver', 64), m)
        put(put(torus(0.050, 0.016, 'silver', 0, 40, 10), R('X', 90)), m @ T(0, 0, 0.155))
    # the lobster clasp between them: a drop-shaped hook with its lever
    y, z = a.y, a.z + 0.115
    hook = spline([(0.10, 0, 0.02), (0.05, 0, 0.075), (-0.03, 0, 0.082), (-0.09, 0, 0.045), (-0.095, 0, -0.015), (-0.055, 0, -0.050), (-0.01, 0, -0.045)], 8)
    put(sweep(hook, lambda t: 0.034 * (1 - 0.35 * t), 'silver', seg=16, smooth=60), T(-0.03, y, z))
    put(sweep([(0.10, 0, 0.02), (0.05, 0, -0.045), (-0.01, 0, -0.045)], 0.020, 'silver', seg=12, smooth=60), T(-0.03, y, z))
    put(put(torus(0.040, 0.013, 'silver', 0, 40, 10), R('Y', 40)), T(0.115, y, z - 0.005) @ R('X', 90))
    return dict(az=-8, el=5, floor=False, room=1.0, exp=0.25)


def box_clasp(mat, ice=None):
    """the box clasp of a heavy chain, across the back of the neck"""
    x, y, z = drape(0.30)[-1]
    m = T(0, y, z + 0.02) @ FRONT
    put(plate([rrect(0.50, 0.30, 0.07)], 0.15, mat, 0.030), m)
    put(plate([rrect(0.40, 0.20, 0.04), rrect(0.37, 0.17, 0.03)], 0.02, mat, 0.004, 0.076), m)
    put(box(0.10, 0.05, 0.05, mat, 0.012), m @ T(0, 0.155, 0.0))
    if ice:
        for i in range(5):
            for j in (-1, 0, 1):
                gem('small', ice, 0.030, m @ T((i - 2) * 0.066, j * 0.058, 0.080) @ R('Z', 40 * i + 17 * j))


def p_cuban_gold():
    """a heavy gold cuban link chain, filed flat"""
    curb_chain(drape(0.30), 26, 'gold', closed=False)
    box_clasp('gold')
    return dict(az=-8, el=5, floor=False, room=0.9)


def p_cuban_iced():
    """the same chain in white gold, every link paved"""
    curb_chain(drape(0.30), 20, 'white', ice='ice_c', closed=False)
    box_clasp('white', 'ice_c')
    return dict(az=-8, el=5, floor=False, room=0.8, exp=0.15)


def bail(z, d, mat, w=0.075, h=0.13):
    """the loop a pendant hangs from, round the chain at height z, d in front"""
    s = [(-0.012, -w), (0.012, -w), (0.022, 0), (0.012, w), (-0.012, w)]
    pts = [(0, d + 0.085 * sin(2 * pi * i / 40), z + h * cos(2 * pi * i / 40) - 0.03) for i in range(40)]
    o = sweep(pts, 1, mat, closed=True, shape=[(y, x) for x, y in s], smooth=30, up=(1, 0, 0))
    return o


def p_pendant_legend():
    """a large brilliant in gold claws, a halo of small diamonds, on a gold curb chain"""
    h, d = 0.80, 0.42
    curb_chain(neck(0.80, h, d, 0.42, 0.65, 0.34), 58, 'gold')
    b = have()
    r = 0.40
    gem('round', 'diamond', r)
    basket(r, 6, 'gold', pi / 6, 0.085)
    halo(r * 1.27, 24, 0.115, 'gold', z=-0.05)
    torus(r * 1.46, 0.018, 'gold', -0.06)
    lathe([(0.1, -0.30), (r * 1.1, -0.18), (r * 1.4, -0.12)], 'gold_d', 96)
    put(gem('round', 'ice', 0.085), T(0, r * 1.62, -0.02))
    put(halo(0.10, 1, 0.01, 'gold', bead=False)[:1], T(0, r * 1.62, -0.02))
    put(torus(0.095, 0.020, 'gold'), T(0, r * 1.62, -0.04))
    put(new(b), T(0, -d - 0.02, -h - r * 1.86 * 1.2) @ FRONT @ S(1.2))
    bail(-h + 0.01, -d, 'gold')
    return dict(az=-8, el=6, floor=False, room=0.9)


def crown_wall(R0, flare, low, valley, tip, n, mat, th=0.035, seg=960, levels=14, power=1.7, a0=0.0, tilt=0.0):
    """the wall of a crown: a flaring band whose upper edge rises in n points; gives the wall and its upper edge"""
    def top(a):
        v = abs(((a - a0) / (2 * pi / n) + 0.5) % 1 - 0.5) * 2
        return valley + (tip - valley) * (1 - v) ** power

    def at(a, z, dr):
        r = R0 + flare * z + tilt * max(0, z - valley) ** 2 + dr
        return (r * cos(a), r * sin(a), z)
    vs, fs, edge = [], [], []
    m = levels + 1
    for i in range(seg):
        a = 2 * pi * i / seg
        h = top(a)
        edge.append(at(a, h, -th / 2))
        for side in (0, -th):
            vs += [at(a, low + (h - low) * j / levels, side) for j in range(m)]
    for i in range(seg):
        k = (i + 1) % seg
        A, B = i * 2 * m, k * 2 * m
        for j in range(levels):
            fs.append((A + j, B + j, B + j + 1, A + j + 1))
            fs.append((A + m + j, A + m + j + 1, B + m + j + 1, B + m + j))
        fs.append((A + levels, B + levels, B + m + levels, A + m + levels))
        fs.append((A, A + m, B + m, B))
    return mesh(vs, fs, mat, smooth=40), edge, at


def step_outline(w, h, c, k=0.0):
    """a rectangle with cut corners, grown by k"""
    w, h, c = w + k, h + k, c + k * 0.59
    return [(w, h - c), (w - c, h), (-w + c, h), (-w, h - c), (-w, -h + c), (-w + c, -h), (w - c, -h), (w, -h + c)]


def p_pendant_emerald():
    """a step-cut emerald in a gold frame of beads, a small gold crown on it, on a gold rope chain"""
    h, d = 0.78, 0.42
    rope_chain(neck(0.80, h, d, 0.42, 0.65, 0.34), 'gold', k=0.50)
    b = have()
    r = 0.47
    w = 0.78 * r
    gem('emerald', 'emerald', r)
    c = 0.18 * r * 1.35
    plate([step_outline(w, r, c, 0.085), step_outline(w, r, c, -0.012)], 0.10, 'gold', 0.012, -0.03)
    plate([step_outline(w, r, c, 0.05)], 0.02, 'gold_d', 0, -0.50)
    q, _, _ = even([(x, y, 0) for x, y in step_outline(w, r, c, 0.098)], 44)
    copies(ball(0.030, 'gold', seg=18), [T(p.x, p.y, -0.025) for p in q])
    for sx in (1, -1):
        for sy in (1, -1):
            for t in (0.25, 0.75):
                x, y = sx * (w - c * t), sy * (r - c * (1 - t))
                sweep([(x * 1.06, y * 1.04, -0.05), (x * 1.05, y * 1.03, 0.05), (x * 0.96, y * 0.97, 0.115), (x * 0.90, y * 0.93, 0.135)], 0.022, 'gold', seg=12, smooth=60)
    # the crown on it
    k = have()
    wall, edge, at = crown_wall(0.24, 0.16, 0, 0.10, 0.25, 6, 'gold', 0.02, seg=360, levels=6, a0=-pi / 2)
    sweep(edge[::3], 0.012, 'gold', seg=8, closed=True, smooth=60)
    torus(0.245, 0.018, 'gold', 0.012, 72, 10)
    torus(0.258, 0.014, 'gold', 0.085, 72, 10)
    for i in range(6):
        a = -pi / 2 + 2 * pi * i / 6
        x, y, z = at(a, 0.25, 0)
        ball(0.030, 'gold', (x, y, z + 0.018), 20)
        for q_ in (0, 0.5):
            e = a + 2 * pi / 6 * q_
            g = R('Z', math.degrees(e)) @ T(0.258, 0, 0.049) @ R('Y', 82)
            gem('small', 'emerald' if q_ else 'ice', 0.030, g)
    put(new(k), T(0, r + 0.10, -0.04) @ R('X', -90 + 10) @ S(1.12))
    put(new(b), T(0, -d - 0.03, -h - (r + 0.52) * 1.2) @ FRONT @ S(1.2))
    bail(-h + 0.0, -d, 'gold', 0.06, 0.12)
    return dict(az=-8, el=7, floor=False, room=0.9, gems=1.0, cells=5)


def p_pendant_midnight():
    """a white gold star with folded arms, a round sapphire in its middle in a ring of diamonds"""
    h, d = 0.78, 0.42
    cable_chain(neck(0.80, h, d, 0.42, 0.65, 0.34), 74, 'white')
    b = have()
    Ro, Ri, z1, z0 = 0.66, 0.285, 0.17, 0.0
    o_ = [(Ro if i % 2 == 0 else Ri, pi / 2 + i * pi / 5) for i in range(10)]
    vs = [(0, 0, z1)] + [(r * cos(a), r * sin(a), z0) for r, a in o_] + [(r * cos(a), r * sin(a), z0 - 0.09) for r, a in o_] + [(0, 0, -0.10)]
    fs = [(0, 1 + i, 1 + (i + 1) % 10) for i in range(10)] + [(1 + i, 11 + i, 11 + (i + 1) % 10, 1 + (i + 1) % 10) for i in range(10)] + [(21, 11 + (i + 1) % 10, 11 + i) for i in range(10)]
    mesh(vs, fs, 'white', smooth=0)
    # a line of small sapphires down every arm, diamonds round the stone
    for i in range(5):
        a = pi / 2 + i * 2 * pi / 5
        for q, s in ((0.40, 0.040), (0.475, 0.031), (0.535, 0.023)):
            gem('small', 'sapphire', s * 1.15, T(q * cos(a), q * sin(a), z1 * (1 - q / Ro) + 0.008))
            put(torus(s * 1.2, 0.007, 'white', 0, 24, 8), T(q * cos(a), q * sin(a), z1 * (1 - q / Ro) + 0.006))
    r = 0.225
    lathe([(0, -0.05), (r * 1.55, -0.05), (r * 1.55, 0.14), (r * 1.1, 0.155), (r * 0.9, 0.12), (0, -0.03)], 'white', 96)
    gem('round', 'sapphire', r, T(0, 0, 0.20))
    halo(r * 1.32, 20, 0.078, 'white', z=0.175)
    put(basket(r, 4, 'white', pi / 4, 0.09, rails=()), T(0, 0, 0.20))
    put(torus(0.055, 0.016, 'white'), T(0, Ro + 0.03, -0.045))
    put(new(b), T(0, -d - 0.02, -h - (Ro + 0.12) * 1.35 - 0.04) @ FRONT @ S(1.35))
    bail(-h + 0.01, -d, 'white', 0.05, 0.12)
    return dict(az=-8, el=6, floor=False, room=1.0, exp=0.1)


# ---------------------------------------------------------------- watches (12 o'clock = y, the glass toward z, case radius 1)
def watch_path(y0=1.03, A=1.25, B=1.02, n=400):
    """from the upper lugs round behind to the lower lugs"""
    f0 = math.asin(y0 / A)
    out = []
    for i in range(n + 1):
        f = f0 + (2 * pi - 2 * f0) * i / n
        c = cos(f)
        out.append((0, A * sin(f), -1.0 + B * math.copysign(abs(c) ** 0.50, c)))
    return out


def bracelet(kind, mat, n=25, w0=0.98, w1=0.80, ice=None):
    for sg in (1, -1):  # the end piece that fills the space between the lugs
        put(box(0.97, 0.26, 0.12, mat, 0.03), T(0, sg * 0.93, -0.105) @ R('X', sg * -24))
    ps, ts, L = even(watch_path(), n, closed=False)
    p_ = L / (n - 1)
    for i, (p, t) in enumerate(zip(ps, ts)):
        k = have()
        f = min(i, n - 1 - i) / (n / 2)
        w = w0 + (w1 - w0) * min(1, f * 1.5)
        h = 0.13
        if kind == 'president':  # half-round pieces, the middle one polished
            for x, ww, m in ((0, 0.42, mat), (-0.355, 0.285, mat + '_s'), (0.355, 0.285, mat + '_s')):
                put(sweep([(x * w - ww * w / 2, 0, 0), (x * w - ww * w / 2 + 0.02, 0, 0), (x * w + ww * w / 2 - 0.02, 0, 0), (x * w + ww * w / 2, 0, 0)], lambda q: 1 if 0.05 < q < 0.95 else 0.86, m, shape=[(h * 0.85 * cos(a), p_ * 0.49 * sin(a)) for a in [2 * pi * j / 28 for j in range(28)]], smooth=50, up=(0, 0, 1)), Matrix())
        else:
            half = (i % 1) * 0
            for x, ww, m in ((0, 0.40, mat if kind == 'polished' or ice else mat + '_s'), (-0.35, 0.29, mat + '_s' if not ice else mat), (0.35, 0.29, mat + '_s' if not ice else mat)):
                put(box(ww * w, p_ * 0.94, h * (1.12 if x == 0 else 1.0), m, 0.022), T(x * w, half, 0))
            if ice:
                for x in (-0.12, 0, 0.12):
                    for y in (-0.25, 0.25):
                        gem('small', ice, 0.056, T(x * w * 1.05, y * p_, h * 0.58))
        a = frame_at(p, t, V((0, p.y, p.z + 1.0)))
        # frame_at has x along the path: the row lies across it
        put(new(k), a @ R('Z', 90 if True else 0))


def strap(mat='croc', w0=0.98, w1=0.78):
    ps, ts, L = even(watch_path(0.93), 220, closed=False)
    rows, uv = [], []
    prof = [(-1, -0.4), (-1, 0.3), (-0.93, 0.72), (-0.8, 1.0), (-0.4, 1.25), (0, 1.32), (0.4, 1.25), (0.8, 1.0), (0.93, 0.72), (1, 0.3), (1, -0.4), (0.9, -0.6), (-0.9, -0.6)]
    vs, fs = [], []
    m = len(prof)
    n = len(ps)
    for i, (p, t) in enumerate(zip(ps, ts)):
        f = min(i, n - 1 - i) / (n / 2)
        w = (w0 + (w1 - w0) * min(1, f * 1.4)) / 2
        a = frame_at(p, t, V((0, p.y, p.z + 1.0)))
        k = 0.075 * (1.35 - 0.5 * min(1, f * 1.5))
        for x, z in prof:
            vs.append(a @ V((0, x * w, z * k)))
            uv.append((i / n * L / 0.15, x * w / 0.21 + 0.5))
    for i in range(n - 1):
        for j in range(m):
            fs.append((i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j))
    mesh(vs, fs, mat, uv, smooth=60)
    q, d, L = even([tuple(p) for p in ps], int(L / 0.062), closed=False)
    s = put(ball(0.017, 'thread', seg=10), S(1.7, 1, 0.8))
    ms = []
    for i, (p, t) in enumerate(zip(q, d)):
        f = min(i, len(q) - 1 - i) / (len(q) / 2)
        w = (w0 + (w1 - w0) * min(1, f * 1.4)) / 2 * 0.86
        k = 0.075 * (1.35 - 0.5 * min(1, f * 1.5))
        ms += [frame_at(p, t, V((0, p.y, p.z + 1.0))) @ T(0, sg * w, k * 0.98) for sg in (1, -1)]
    copies(s, ms)


def lugs(mat, w=0.50, t=0.17):
    for sx in (1, -1):
        for sy in (1, -1):
            p = spline([(sx * (w + 0.10), sy * 0.62, -0.05), (sx * (w + 0.09), sy * 0.86, -0.06), (sx * (w + 0.07), sy * 1.04, -0.15), (sx * (w + 0.06), sy * 1.13, -0.32)], 10)
            sweep(p, lambda q: 1.12 - 0.40 * q, mat, shape=[(x, y) for x, y in rrect(t, t * 1.25, 0.035)], smooth=35, up=(0, 0, 1))


def case(mat, satin=None):
    lathe([(0, -0.30), (0.80, -0.30), (0.94, -0.20), (0.985, -0.10), (0.985, 0.03), (0.95, 0.075), (0.80, 0.075), (0.77, 0.0), (0, -0.02)], satin or mat, 160)


def wcrown(mat, guard=True, r=0.115):
    n = 26
    g = P.gear(r, n, 0.12, mat, bore=0.02, depth=0.014, face=mat)
    put(flat([g, ball(0.02, mat, (0, 0, 0.06), 16), cyl(r * 0.84, 0.03, mat, z=0.055, ch=0.012, seg=48), cyl(0.05, 0.12, mat, z=-0.14, seg=32)]), T(1.10, 0, -0.06) @ R('Y', 90))
    if guard:
        for sg in (1, -1):
            put(box(0.16, 0.13, 0.17, mat, 0.045), T(0.99, sg * 0.20, -0.07) @ R('Z', sg * -16))


def hand(L, w, mat, clock, z, tail=0.12, lume=None, kind='baton'):
    """a hand toward the clock angle (degrees, clockwise from 12)"""
    if kind == 'baton':
        pts = [(-w / 2, -tail), (-w / 2, L * 0.93), (0, L), (w / 2, L * 0.93), (w / 2, -tail)]
    else:  # a leaf with its widest part near the middle
        pts = [(-w * 0.18, -tail), (-w * 0.18, L * 0.10), (-w / 2, L * 0.42), (0, L), (w / 2, L * 0.42), (w * 0.18, L * 0.10), (w * 0.18, -tail)]
    out = [plate([pts], 0.018, mat, 0.005, z)]
    if lume:
        out.append(plate([[(-w * 0.28, L * 0.38), (-w * 0.28, L * 0.88), (w * 0.28, L * 0.88), (w * 0.28, L * 0.38)]], 0.006, lume, 0, z + 0.011))
    return put(out, R('Z', -clock))


def round_dial(r, a, d, o):
    """an object laid on the dial at clock angle a, distance d from the middle, its y pointing outward"""
    return put(o, R('Z', -a) @ T(0, d, r))


def dial_glass(r=0.77, z=0.17, dome=0.035):
    lathe([(r * i / 24, z + dome * (1 - (i / 24) ** 2)) for i in range(25)], 'crystal', 96, smooth=60)


def p_watch_diver():
    """a steel diver: black ceramic bezel with a minute scale, lume dots, three-row bracelet"""
    case('steel_')
    lugs('steel_s' if False else 'steel_')
    bracelet('oyster', 'steel_')
    wcrown('steel_')
    # bezel: a fluted rim and the ceramic ring with its scale
    g = P.gear(1.00, 60, 0.11, 'steel_', bore=0.80, depth=0.030, face='steel_')
    put(g, T(0, 0, 0.115))
    lathe([(0.775, 0.215), (0.80, 0.225), (0.945, 0.165), (0.965, 0.15), (0.965, 0.11), (0.775, 0.11)], 'insert', 160, closed=True)
    torus(0.772, 0.020, 'steel_', 0.215, 128, 12)
    for m in range(60):
        if m == 0:
            continue
        L, w = (0.105, 0.030) if m % 5 == 0 else (0.045, 0.012)
        round_dial(0.198, m * 6, 0.870 if m % 5 == 0 else 0.90, put(box(w, L, 0.006, 'ink', 0), R('X', -22.5)))
    round_dial(0.200, 0, 0.872, put(plate([[(-0.055, 0.05), (0.055, 0.05), (0, -0.055)]], 0.006, 'ink', 0), R('X', -22.5)))
    cyl(0.775, 0.02, 'dial_black', z=0.045, seg=128)
    lathe([(0.775, 0.19), (0.72, 0.07), (0.775, 0.07)], 'steel_d', 128)
    for h in range(12):
        a = h * 30
        if h == 0:
            o = [plate([[(-0.085, 0.07), (0.085, 0.07), (0, -0.09)]], 0.03, 'steel_', 0.006), plate([[(-0.062, 0.057), (0.062, 0.057), (0, -0.062)]], 0.034, 'lume', 0)]
        elif h in (3, 6, 9):
            o = [box(0.085, 0.19, 0.03, 'steel_', 0.006), box(0.060, 0.165, 0.034, 'lume', 0.002)]
        else:
            o = [cyl(0.062, 0.03, 'steel_', z=-0.015, seg=40, ch=0.006), cyl(0.047, 0.034, 'lume', z=-0.015, seg=40)]
        round_dial(0.072, a, 0.565 if h % 3 or h == 0 else 0.55, o)
    for m in range(60):
        if m % 5:
            round_dial(0.066, m * 6, 0.68, box(0.010, 0.035, 0.004, 'ink', 0))
    hand(0.36, 0.085, 'steel_', 305, 0.105, lume='lume')
    hand(0.60, 0.075, 'steel_', 54, 0.130, lume='lume')
    hand(0.62, 0.018, 'red_hand', 200, 0.150, tail=0.18)
    cyl(0.045, 0.03, 'steel_', z=0.14, seg=40, ch=0.008)
    dial_glass(0.765, 0.195)
    put(list(P.sc.objects), FRONT)
    return dict(az=18, el=12)


def p_watch_presidente():
    """yellow gold: fluted bezel, champagne sunray dial, half-round bracelet links"""
    case('gold')
    lugs('gold')
    bracelet('president', 'gold', 27)
    wcrown('gold', guard=False)
    n, vs, fs = 72, [], []
    lev = [(1.0, 0.07), (0.985, 0.12), (0.80, 0.225), (0.77, 0.225), (0.765, 0.10)]
    for i in range(n * 2):
        a = pi * i / n
        for j, (r, z) in enumerate(lev):
            d = 0.022 if i % 2 and j in (1, 2) else 0
            vs.append((r * cos(a), r * sin(a), z - d))
    m = len(lev)
    for i in range(n * 2):
        k = (i + 1) % (n * 2)
        fs += [(i * m + j, k * m + j, k * m + j + 1, i * m + j + 1) for j in range(m - 1)]
    mesh(vs, fs, 'gold', smooth=0)
    cyl(0.775, 0.02, 'dial_gold', z=0.045, seg=128)
    lathe([(0.77, 0.20), (0.725, 0.07), (0.775, 0.07)], 'gold', 128)
    for h in range(12):
        if h == 3:
            continue
        two = h == 0
        for x in ((-0.045, 0.045) if two else (0,)):
            round_dial(0.075, h * 30, 0.575, put(box(0.050, 0.20 if h % 3 else 0.23, 0.036, 'gold', 0.012), T(x, 0, 0)))
    for m_ in range(60):
        round_dial(0.066, m_ * 6, 0.695, box(0.009, 0.028, 0.004, 'black_', 0))
    # the date window under its lens
    put([box(0.18, 0.15, 0.02, 'gold', 0.006), box(0.145, 0.115, 0.024, 'ink', 0)], T(0.545, 0, 0.066))
    hand(0.38, 0.060, 'gold', 305, 0.105)
    hand(0.61, 0.050, 'gold', 54, 0.130)
    hand(0.66, 0.014, 'gold', 200, 0.150, tail=0.18)
    cyl(0.042, 0.03, 'gold', z=0.14, seg=40, ch=0.008)
    dial_glass(0.765, 0.215)
    put(list(P.sc.objects), FRONT)
    return dict(az=18, el=12)


def p_watch_iced():
    """a white gold chronograph: diamonds round the bezel and down the bracelet, blue dial with three small ones"""
    case('white')
    lugs('white')
    bracelet('polished', 'white', 23, ice='ice')
    wcrown('white', guard=False)
    for sg in (1, -1):  # pushers
        put(flat([cyl(0.055, 0.16, 'white', z=0, seg=32), cyl(0.085, 0.07, 'white', z=0.13, seg=40, ch=0.015)]), R('Z', sg * 30) @ T(0.95, 0, -0.06) @ R('Y', 90))
    lathe([(0.76, 0.21), (0.79, 0.215), (0.80, 0.155), (0.965, 0.135), (0.985, 0.175), (1.0, 0.14), (0.99, 0.06), (0.76, 0.06)], 'white', 160, closed=True)
    for i in range(32):
        a = 360 / 32 * i
        gem('round', 'ice', 0.083, R('Z', a) @ T(0.880, 0, 0.165) @ R('Y', 7) @ R('Z', 11 * i))
    copies(ball(0.014, 'white', seg=12), [R('Z', 360 / 32 * (i + 0.5)) @ T(r, 0, 0.19) for i in range(32) for r in (0.825, 0.945)])
    cyl(0.765, 0.02, 'dial_blue', z=0.045, seg=128)
    lathe([(0.765, 0.19), (0.72, 0.07), (0.765, 0.07)], 'white', 128)
    for a, x, y in ((90, 0.33, 0), (180, 0, -0.33), (270, -0.33, 0)):
        o = [cyl(0.215, 0.008, 'dial_silver', z=0.060, seg=80), torus(0.215, 0.011, 'white', 0.068, 80, 10)]
        o += [put(box(0.009, 0.034, 0.004, 'black_', 0), R('Z', -t * 30) @ T(0, 0.18, 0.070)) for t in range(12)]
        o += [hand(0.15, 0.022, 'blued', {90: 40, 180: 300, 270: 140}[a], 0.080, tail=0.04), cyl(0.018, 0.016, 'white', z=0.076, seg=20)]
        put(flat(o), T(x, y, 0))
    for h in range(12):
        if h in (3, 6, 9):
            continue
        round_dial(0.078, h * 30, 0.60, [box(0.060, 0.13, 0.03, 'white', 0.010)])
    for m in range(60):
        round_dial(0.066, m * 6, 0.695, box(0.010, 0.030, 0.004, 'ink', 0))
    hand(0.36, 0.070, 'white', 305, 0.110, lume='lume')
    hand(0.60, 0.060, 'white', 54, 0.130, lume='lume')
    hand(0.64, 0.016, 'red_hand', 8, 0.150, tail=0.18)
    cyl(0.042, 0.03, 'white', z=0.14, seg=40, ch=0.008)
    dial_glass(0.76, 0.205)
    put(list(P.sc.objects), FRONT)
    return dict(az=18, el=12)


def p_watch_tourbillon():
    """rose gold on a black alligator strap: a ring of baguette rubies, a small black dial, the open tourbillon below it"""
    case('rose')
    lugs('rose')
    strap()
    wcrown('rose', guard=False)
    lathe([(0.755, 0.21), (0.785, 0.215), (0.795, 0.13), (0.955, 0.12), (0.965, 0.185), (0.99, 0.175), (1.0, 0.13), (0.99, 0.06), (0.755, 0.06)], 'rose', 160, closed=True)
    n = 34
    for i in range(n):
        gem('baguette', 'ruby', 0.074, R('Z', 360 / n * i) @ T(0.876, 0, 0.175) @ R('Z', 90), sx=2.1)
    # the movement: a dark plate, wheels, bridges with ruby bearings
    cyl(0.76, 0.02, 'steel__d', z=-0.02, seg=128)
    lathe([(0.76, 0.19), (0.70, 0.085), (0.70, 0.0), (0.76, 0.0)], 'rose', 128)
    for m in range(60):
        round_dial(0.150, m * 6, 0.733, put(box(0.012 if m % 5 else 0.022, 0.034, 0.006, 'black_', 0), R('X', 60)))
    for x, y, r, t in ((-0.43, 0.02, 0.24, 40), (0.43, 0.02, 0.24, 40), (-0.44, -0.40, 0.15, 26), (0.44, -0.40, 0.15, 26)):
        g = [P.gear(r, t, 0.03, 'gear_', bore=r * 0.72, depth=0.024, face='gear_')]
        g += [put(box(r * 1.6, 0.030, 0.022, 'gear_', 0.004), R('Z', q)) for q in (20, 80, 140)]
        g += [cyl(0.045, 0.05, 'rose', z=-0.01, seg=32, ch=0.006), gem('small', 'ruby', 0.032, T(0, 0, 0.042))]
        put(flat(g), T(x, y, 0.045))
    y = 0.26
    b = have()
    cyl(0.425, 0.03, 'dial_black', z=0.075, seg=128)
    torus(0.425, 0.020, 'rose', 0.102, 128, 12)
    for h in range(12):
        round_dial(0.112, h * 30, 0.335, box(0.026, 0.095 if h % 3 else 0.125, 0.016, 'rose', 0.005))
    hand(0.22, 0.062, 'rose', 305, 0.135, kind='leaf', tail=0.05)
    hand(0.355, 0.050, 'rose', 54, 0.155, kind='leaf', tail=0.06)
    cyl(0.032, 0.03, 'rose', z=0.155, seg=32, ch=0.006)
    put(new(b), T(0, y, 0))
    b = have()  # the tourbillon: cage, balance wheel with its weights, spring, ruby
    cyl(0.335, 0.02, 'black_', z=-0.012, seg=96)
    torus(0.345, 0.026, 'rose', 0.095, 128, 12)
    lathe([(0.345, 0.09), (0.335, 0.0)], 'rose', 96)
    put(P.gear(0.30, 60, 0.02, 'gear_', bore=0.255, depth=0.018, face='gear_'), T(0, 0, 0.03))
    torus(0.215, 0.018, 'gear_', 0.085, 96, 10, 1.3)
    ring_of(put(cyl(0.022, 0.034, 'rose', seg=20, ch=0.005), T(0.244, 0, 0.085) @ R('Y', 90)), 8)
    for q in (15, 105):
        put(box(0.42, 0.026, 0.016, 'gear_', 0.004), T(0, 0, 0.085) @ R('Z', q))
    sweep([((0.03 + 0.10 * t / 90) * cos(t * 0.28), (0.03 + 0.10 * t / 90) * sin(t * 0.28), 0.108) for t in range(91)], 0.0045, 'blued', seg=6)
    for i in range(3):
        p = spline([(0.03, 0, 0.135), (0.14, 0.02, 0.135), (0.26, 0, 0.13), (0.325, -0.02, 0.10)], 8)
        put(sweep(p, lambda t: 0.034 - 0.016 * t, 'steel_', seg=14), R('Z', 90 + i * 120))
        put(cyl(0.028, 0.02, 'blued', z=0.115, seg=24, ch=0.005), R('Z', 90 + i * 120) @ T(0.31, -0.015, 0))
    cyl(0.062, 0.022, 'rose', z=0.135, seg=40, ch=0.006)
    gem('small', 'ruby', 0.042, T(0, 0, 0.165))
    put(new(b), T(0, -0.365, 0))
    dial_glass(0.755, 0.205)
    put(list(P.sc.objects), FRONT)
    return dict(az=18, el=12)


# ---------------------------------------------------------------- rings (the finger goes through along y, the stone on top)
def shank(mat, ri=0.80, th=lambda q: 0.15, wd=lambda q: 0.20, n=160, m=28, round_=2.6, gap=0):
    """a band: th / wd = thickness and half width at q (1 = top, 0 = bottom)"""
    vs, fs = [], []
    for i in range(n):
        a = 2 * pi * i / n
        q = (1 + cos(a)) / 2
        t, w = th(q), wd(q)
        for j in range(m):
            f = 2 * pi * j / m
            u = math.copysign(abs(cos(f)) ** (2 / round_), cos(f))
            v = math.copysign(abs(sin(f)) ** (2 / round_), sin(f))
            r = ri + t * (0.5 + 0.5 * v) if v > 0 else ri + t * 0.5 + t * 0.5 * v
            vs.append((r * sin(a), u * w, r * cos(a)))
    for i in range(n):
        k = (i + 1) % n
        fs += [(i * m + j, i * m + (j + 1) % m, k * m + (j + 1) % m, k * m + j) for j in range(m)]
    return mesh(vs, fs, mat, smooth=50)


def lean(deg=30, turn=0):
    put(list(P.sc.objects), R('X', deg) @ R('Z', turn))


def p_ring_signet():
    """a solid gold signet ring: the band swells to an oval face that is cut flat, with a polished rim round a satin field"""
    o = shank('gold', 0.80, lambda q: 0.13 + 0.42 * q ** 4.5, lambda q: 0.19 + 0.47 * q ** 5, n=400, m=96, round_=2.1)
    c = bmesh.new()
    c.from_mesh(o.data)
    zc = 1.17
    r = bmesh.ops.bisect_plane(c, geom=c.verts[:] + c.edges[:] + c.faces[:], plane_co=(0, 0, zc), plane_no=(0, 0, 1), clear_outer=True)
    rim_ = sorted(((v.co.x, v.co.y) for v in r['geom_cut'] if isinstance(v, bmesh.types.BMVert)), key=lambda q: math.atan2(q[1], q[0]))
    bmesh.ops.edgeloop_fill(c, edges=[e for e in r['geom_cut'] if isinstance(e, bmesh.types.BMEdge)])
    c.to_mesh(o.data)
    c.free()
    o.data.polygons.foreach_set('use_smooth', [True] * len(o.data.polygons))
    o.data.auto_smooth_angle = math.radians(30)
    q, _, _ = even([(x, y, 0) for x, y in rim_], 180)
    el = lambda k: [(p.x * k, p.y * k) for p in q]
    plate([el(0.985), el(0.86)], 0.030, 'gold', 0.013, zc + 0.006)
    plate([el(0.87)], 0.004, 'gold_s', 0, zc + 0.001)
    plate([el(0.76), el(0.735)], 0.012, 'gold', 0.004, zc + 0.003)
    lean(34, 24)
    return dict(az=0, el=22)


def claws(r, z, mat, w=0.042, spread=0.20, pairs=True):
    """claws at the corners of a cushion stone"""
    for c in range(4):
        for d in ((-spread, spread) if pairs else (0,)):
            a = pi / 4 + pi / 2 * c + d
            q = r * squarish(a)
            p = spline([((q * f) * cos(a), (q * f) * sin(a), z + zz) for f, zz in ((0.80, -0.44), (1.10, -0.12), (1.10, 0.05), (1.0, 0.13), (0.86, 0.185))], 8)
            sweep(p, lambda t: w * (1 if t < 0.93 else math.sqrt(max(0.05, 1 - ((t - 0.93) / 0.07) ** 2))), mat, seg=14, smooth=60)


def p_ring_ruby():
    """a heavy gold ring with a cushion ruby in four pairs of claws, ribs down its shoulders"""
    shank('gold', 0.80, lambda q: 0.13 + 0.09 * q ** 4, lambda q: 0.18 + 0.20 * q ** 3)
    r, z = 0.50, 1.50
    gem('cushion', 'ruby', r, T(0, 0, z))
    for k, zz, t in ((0.075, -0.06, 0.10), (0.03, -0.20, 0.06), (-0.04, -0.31, 0.09)):
        plate([cushion(r, k), cushion(r, k - 0.10)], t, 'gold', 0.014, z + zz)
    # (nothing may stand inside a stone: it shows through as a milky lump)
    loft([[(x, y, z - 0.30) for x, y in cushion(r, -0.06)], [(x, y, z - 0.52) for x, y in cushion(r * 0.62)]], 'gold', cap=False)
    claws(r, z, 'gold')
    for sx in (1, -1):
        for i in range(4):
            a = sx * (31 + i * 9)
            q = (1 + cos(math.radians(a))) / 2
            w, t = 0.18 + 0.20 * q ** 3, 0.13 + 0.09 * q ** 4
            put(sweep([(0, -w * 0.98, -0.03), (0, -w * 0.7, 0.012), (0, 0, 0.022), (0, w * 0.7, 0.012), (0, w * 0.98, -0.03)], 0.030, 'gold', seg=12, smooth=60), R('Y', a) @ T(0, 0, 0.80 + t))
    lean(38, 24)
    return dict(az=0, el=22, gems=1.0, room=0.7)


def p_ring_black():
    """white gold: a large black diamond in a ring of small white ones, stones down the shoulders"""
    th, wd = (lambda q: 0.12 + 0.10 * q ** 3), (lambda q: 0.13 + 0.06 * q ** 2)
    shank('white', 0.80, th, wd)
    for sg in (1, -1):
        for i in range(9):
            a = sg * (28 + i * 8.2)
            q = (1 + cos(math.radians(a))) / 2
            for y in (-0.074, 0.074):
                gem('small', 'ice', 0.066, R('Y', a) @ T(0, y, 0.80 + th(q) + 0.004))
    r, z = 0.50, 1.36
    gem('cushion', 'black_dia', r, T(0, 0, z + 0.03))
    plate([cushion(r, 0.165), cushion(r, -0.03)], 0.10, 'white', 0.012, z - 0.06)
    plate([cushion(r, 0.04), cushion(r, -0.05)], 0.12, 'white', 0.012, z - 0.17)
    plate([cushion(r, 0.10), cushion(r, -0.05)], 0.05, 'white', 0.012, z - 0.27)
    q, _, _ = even([(x, y, 0) for x, y in cushion(r, 0.090)], 31)
    for i, p in enumerate(q):
        gem('small', 'ice', 0.058, T(p.x, p.y, z + 0.0) @ R('Z', i * 23))
    claws(r, z + 0.02, 'white', 0.046, pairs=False)
    lean(38, 24)
    return dict(az=0, el=22)


# ---------------------------------------------------------------- ear studs
def stud(mat, ice, n=4, ring=None):
    """a stone in its claws on a post, the butterfly behind it; the stone faces z"""
    b = have()
    r = 0.50
    gem('round', ice, r, R('Z', 11))
    basket(r, n, mat, pi / 4, 0.095)
    if ring:
        halo(r * 1.26, 22, 0.135, mat, ring, z=-0.04)
        lathe([(0.08, -0.45), (r * 0.95, -0.20), (r * 1.3, -0.14)], mat, 96)
    cyl(0.12, 0.05, mat, z=-0.42, seg=40, ch=0.012)
    cyl(0.034, 0.92, mat, z=-1.30, seg=24, ch=0.012)
    k = have()  # butterfly: two curled wings on a plate
    plate([rrect(0.34, 0.20, 0.07)], 0.025, mat, 0.008)
    for sg in (1, -1):
        p = [(sg * (0.05 + 0.115 * (1 - cos(t))), 0, 0.02 + 0.115 * sin(t) + 0.10 * (t / 4.2)) for t in np.linspace(0, 4.2, 40)]
        sweep(p, 1, mat, shape=[(y, x) for x, y in rrect(0.026, 0.17, 0.012)], smooth=40, up=(0, 1, 0))
    put(new(k), T(0, 0, -1.02) @ R('Z', 20))
    return new(b)


def studs(mat, ice, ring=None):
    put(stud(mat, ice, ring=ring), T(-0.34, -0.30, 0.10) @ R('Z', -14) @ R('X', 78))
    put(stud(mat, ice, ring=ring), T(0.62, 0.42, 0.55) @ R('Z', 48) @ R('X', 72))
    return dict(az=0, el=12, floor=False, room=0.9, gems=0.8)


def p_studs_diamond():
    """a pair of round diamonds in white gold claws, one turned so its post and butterfly show"""
    return studs('white', 'diamond')


def p_studs_pink():
    """a pair of pink diamonds in rose gold, each in a ring of small white ones"""
    return studs('rose', 'pink', 'ice')


# ---------------------------------------------------------------- sunglasses (x across, y up, z toward the viewer)
def closed_spline(pts, n=14):
    p = [V((*q, 0)) for q in pts]
    m = len(p)
    out = []
    for i in range(m):
        a, b, c, d = p[i - 1], p[i], p[(i + 1) % m], p[(i + 2) % m]
        for k in range(n):
            t = k / n
            out.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return [(q.x, q.y) for q in out]


def wrap_z(x, y):
    """the front is bent round the face"""
    return -0.13 * x * x - 0.05 * y * y


def shades(mat, lensmat, outline, wire=0.026, cx=0.62, brow=False):
    for sg in (1, -1):
        o = [(sg * (x + cx), y) for x, y in outline]
        rim_ = [(x, y, wrap_z(x, y)) for x, y in o]
        sweep(rim_, wire, mat, seg=16, closed=True, smooth=60)
        mx, my = sum(p[0] for p in o) / len(o), sum(p[1] for p in o) / len(o)
        vs, fs, K = [], [], 14  # the lens, a little domed
        for k in range(K):
            q = 1 - k / K
            for x, y in o:
                a, b_ = mx + (x - mx) * q, my + (y - my) * q
                vs.append((a, b_, wrap_z(a, b_) + 0.035 * (1 - q * q)))
        n = len(o)
        vs.append((mx, my, wrap_z(mx, my) + 0.035))
        for k in range(K - 1):
            fs += [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for i in range(n)]
        fs += [((K - 1) * n + i, (K - 1) * n + (i + 1) % n, len(vs) - 1) for i in range(n)]
        mesh(vs, fs, lensmat, smooth=80)
        # nose pad on its arm
        sweep(spline([(sg * 0.20, -0.02, -0.03), (sg * 0.17, -0.06, -0.14), (sg * 0.15, -0.12, -0.17)], 8), 0.011, mat, seg=10)
        put(ball(0.06, 'pad_', seg=24), T(sg * 0.145, -0.13, -0.165) @ R('Y', sg * 50) @ S(0.75, 1.35, 0.35))
        # end piece, hinge and the arm to the ear
        x1 = cx + max(p[0] for p in outline)
        y1 = 0.27
        z1 = wrap_z(x1, y1)
        sweep(spline([(sg * (x1 - 0.06), y1 - 0.03, z1 + 0.01), (sg * (x1 + 0.03), y1, z1 - 0.005), (sg * (x1 + 0.075), y1, z1 - 0.07)], 8), 0.034, mat, seg=14)
        put(box(0.045, 0.10, 0.11, mat, 0.012), T(sg * (x1 + 0.078), y1, z1 - 0.12))
        L = 1.42  # (a little short, so that the front fills more of the picture)
        arm = spline([(sg * (x1 + 0.082), y1, z1 - 0.12), (sg * (x1 + 0.085), y1 + 0.005, z1 - 0.5), (sg * (x1 + 0.055), y1, z1 - 0.90), (sg * (x1 + 0.02), y1 - 0.06, z1 - 1.14), (sg * (x1 - 0.02), y1 - 0.28, z1 - L)], 16)
        sweep(arm, 1, mat, shape=[(y, x) for x, y in rrect(0.034 if not brow else 0.045, 0.062 if not brow else 0.11, 0.014)], smooth=40, up=(0, 1, 0))
        sweep(arm[38:], lambda t: 0.047 if t > 0.03 else 0.036, 'horn' if not brow else 'black_', seg=16, smooth=60)
    return outline


AVIATOR = [(-0.44, 0.27), (-0.20, 0.375), (0.14, 0.385), (0.43, 0.31), (0.53, 0.08), (0.49, -0.24), (0.31, -0.53), (0.02, -0.62), (-0.24, -0.46), (-0.40, -0.10)]


def p_shades_gold():
    """gold aviators: drop-shaped lenses, brown fading to amber, a double bridge"""
    shades('gold', 'lens_brown', closed_spline(AVIATOR))
    top = [(x, 0.375 - 0.10 * (x / 0.55) ** 4 * 0.2 + 0.0, wrap_z(x, 0.37) + 0.012) for x in np.linspace(-0.46, 0.46, 24)]
    sweep(top, 0.022, 'gold', seg=14, smooth=60)
    sweep(spline([(-0.20, 0.16, 0), (-0.10, 0.215, 0.04), (0, 0.23, 0.05), (0.10, 0.215, 0.04), (0.20, 0.16, 0)], 10), 0.024, 'gold', seg=14, smooth=60)
    put(list(P.sc.objects), FRONT)
    return dict(az=-22, el=12)


def p_shades_iced():
    """white gold aviators, near-black lenses, a thick brow over each lens paved with two rows of diamonds"""
    o = closed_spline(AVIATOR, 20)
    shades('white', 'lens_grey', o, wire=0.026, brow=True)
    for sg in (1, -1):
        # the upper edge of the lens from the nose to the outer corner
        top = [p for p in o if p[1] > (0.17 if p[0] < 0 else 0.0)]
        top.sort(key=lambda p: math.atan2(p[1] + 0.1, p[0]), reverse=True)
        q, d, L = even([(x, y, 0) for x, y in top], 60, closed=False)
        thick = lambda t: 0.19 * min(1, 0.45 + 2.6 * t, 0.50 + 2.4 * (1 - t))
        rings, line = [], []
        for i, (p, t) in enumerate(zip(q, d)):
            n = V((-t.y, t.x, 0))
            line.append((p, n, thick(i / 59)))
            ring = []
            for a, z in ((-0.022, -0.05), (-0.022, 0.035), (-0.004, 0.050), (thick(i / 59) - 0.014, 0.050), (thick(i / 59), 0.035), (thick(i / 59), -0.05)):
                e = p + n * a
                x, y = sg * (e.x + 0.62), e.y
                ring.append((x, y, wrap_z(x, y) + z))
            rings.append(ring)
        loft(rings, 'white', smooth=30)
        r = 0.042
        for off, t0, t1 in ((0.045, 0.02, 0.98), (0.133, 0.17, 0.84)):
            row = [p + n * off for i, (p, n, w) in enumerate(line) if t0 <= i / 59 <= t1]
            m = int(even(row, 5, closed=False)[2] / (2 * r * 1.06)) + 1
            for j, e in enumerate(even(row, m, closed=False)[0]):
                x, y = sg * (e.x + 0.62), e.y
                gem('small', 'ice', r, T(x, y, wrap_z(x, y) + 0.054) @ R('Y', math.degrees(math.atan(0.26 * x))) @ R('Z', 31 * j))
    sweep(spline([(-0.22, 0.30, 0.0), (-0.10, 0.335, 0.02), (0, 0.34, 0.025), (0.10, 0.335, 0.02), (0.22, 0.30, 0.0)], 10), 0.030, 'white', seg=14, smooth=60)
    sweep(spline([(-0.20, 0.14, 0), (-0.10, 0.195, 0.04), (0, 0.21, 0.05), (0.10, 0.195, 0.04), (0.20, 0.14, 0)], 10), 0.024, 'white', seg=14, smooth=60)
    put(list(P.sc.objects), FRONT)
    return dict(az=-22, el=12)


# ---------------------------------------------------------------- crowns
def puff(R0, z0, top, mat, folds=16, depth=0.07, sink=0.0):
    """a velvet cap: gathered folds that run to its middle"""
    n, K = 320, 40
    vs, fs = [], []
    for k in range(K + 1):
        q = k / K  # 0 at the wall, 1 in the middle
        for i in range(n):
            a = 2 * pi * i / n
            f = 1 - depth * (0.5 + 0.5 * cos(folds * a + 2.2 * sin(3 * a))) * sin(pi * min(1, q * 1.05)) ** 0.7
            r = R0 * (1 - q ** 1.6) + 0.004
            z = z0 + top * sin(pi / 2 * min(1, q * 1.35)) ** 0.8 * f - sink * max(0, q - 0.74) ** 1.5 * 6
            vs.append((r * cos(a), r * sin(a), z))
    for k in range(K):
        fs += [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for i in range(n)]
    return mesh(vs, fs, mat, smooth=80)


def on_wall(at, a, z, dr=0.0, lean_=8):
    """a place on the crown's wall whose z looks outward"""
    x, y, zz = at(a, z, dr)
    return T(x, y, zz) @ R('Z', math.degrees(a)) @ R('Y', 90 + lean_)  # (a wall that flares looks down a little)


def set_stone(kind, mat, metal_, r, m, sx=1.0, sy=1.0):
    """a stone in a rubbed-over collar"""
    out = [gem(kind, mat, r, m @ T(0, 0, r * 0.48) @ S(1, 1, 0.50), sx, sy)]  # shallow and proud: the wall must not reach into the stone
    c = [(r * 0.96, r * 0.40), (r * 1.02, r * 0.57), (r * 1.14, r * 0.50), (r * 1.24, -r * 0.10), (r * 1.0, -r * 0.10)]
    if kind == 'round':
        out.append(put(lathe(c, metal_, 64, closed=True), m @ S(sx, sy, 1)))
    else:
        w, h, k = dict(emerald=(0.78, 1.0, 0.18), square=(1, 1, 0.24))[kind]
        o = lambda e: step_outline(w * r * sx, h * r * sy, k * r * 1.35, e)
        out.append(put(plate([o(r * 0.20), o(-r * 0.04)], r * 0.62, metal_, r * 0.07), m @ T(0, 0, r * 0.21)))
    return out


def p_crown_gold():
    """a gold crown with eight points, rubies on its band and points, a red velvet cap inside"""
    n, a0 = 8, -pi / 2
    wall, edge, at = crown_wall(0.84, 0.20, 0.0, 0.50, 1.16, n, 'gold', 0.035, a0=a0, tilt=0.10)
    sweep(edge[::2], 0.026, 'gold', seg=12, closed=True, smooth=60)
    for z, r in ((0.02, 0.042), (0.10, 0.018), (0.36, 0.018), (0.42, 0.030)):
        torus(0.84 + 0.20 * z + 0.008, r, 'gold', z, 200, 14)
    copies(ball(0.024, 'gold', seg=16), [on_wall(at, 2 * pi * i / 88, 0.42, 0.034) for i in range(88)])
    for i in range(n):
        a = a0 + 2 * pi * i / n
        x, y, z = at(a, 1.16, -0.02)
        ball(0.075, 'gold', (x, y, z + 0.060), 32)
        torus_ = put(torus(0.040, 0.014, 'gold', 0, 32, 10), T(x, y, z - 0.004))
        set_stone('round', 'ruby', 'gold', 0.088, on_wall(at, a, 0.64, 0.004, 12))
        set_stone('round', 'ruby', 'gold', 0.048, on_wall(at, a, 0.86, 0.004, 14))
        set_stone('emerald', 'ruby', 'gold', 0.115, on_wall(at, a, 0.23, 0.006) @ R('Z', 90))
        set_stone('round', 'ice', 'gold', 0.058, on_wall(at, a + pi / n, 0.23, 0.006))
        for q in (-1, 1):
            copies(ball(0.018, 'gold', seg=14), [on_wall(at, a + pi / n + q * 0.115, 0.23 + dz, 0.006) for dz in (-0.05, 0, 0.05)])
    puff(0.80, 0.20, 0.62, 'velvet_red')
    ball(0.05, 'gold', (0, 0, 0.80), 24)
    return dict(az=-10, el=17)


def p_crown_imperial():
    """a closed crown in white gold: sapphires in a paved band, four paved arches that meet under a globe, blue velvet"""
    n, a0 = 8, -pi / 2
    wall, edge, at = crown_wall(0.84, 0.10, 0.0, 0.46, 0.80, n, 'white', 0.035, a0=a0, power=1.5)
    sweep(edge[::2], 0.024, 'white', seg=12, closed=True, smooth=60)
    for z, r in ((0.02, 0.040), (0.42, 0.026)):
        torus(0.84 + 0.10 * z + 0.008, r, 'white', z, 200, 14)
    for z in (0.095, 0.350):
        for i in range(60):
            gem('small', 'ice', 0.042, on_wall(at, 2 * pi * i / 60, z, 0.010))
    for i in range(n):
        a = a0 + 2 * pi * i / n
        set_stone('emerald', 'sapphire', 'white', 0.115, on_wall(at, a, 0.222, 0.006) @ R('Z', 90))
        set_stone('round', 'ice', 'white', 0.066, on_wall(at, a + pi / n, 0.222, 0.006))
        if i % 2:
            set_stone('round', 'sapphire', 'white', 0.075, on_wall(at, a, 0.58, 0.004))
            x, y, z = at(a, 0.80, -0.02)
            ball(0.050, 'white', (x, y, z + 0.035), 28)
    # arches
    for i in range(4):
        a = a0 + pi / 2 * i
        line = spline([(0.925, 0, 0.44), (0.985, 0, 0.72), (0.90, 0, 1.00), (0.64, 0, 1.17), (0.32, 0, 1.18), (0.05, 0, 1.10)], 20)
        k = have()
        sweep(line, 1, 'white', shape=[(x, y) for x, y in rrect(0.17, 0.05, 0.018)] if False else [(y, x) for x, y in rrect(0.17, 0.05, 0.018)], smooth=40, up=(1, 0, 0))
        q, t, _ = even([tuple(p) for p in line], 14, closed=False)
        for j, (p, d) in enumerate(zip(q[:-1], t)):
            m = frame_at(p, d, V((p.x, 0, p.z - 0.45)))
            gem('round', 'ice', 0.060, m @ T(0, 0, 0.030))
            for sg in (1, -1):
                put(ball(0.016, 'white', seg=12), m @ T(0.055, sg * 0.062, 0.030))
        put(new(k), R('Z', math.degrees(a)))
    lathe([(0, 1.08), (0.16, 1.10), (0.17, 1.14), (0.08, 1.18), (0.05, 1.22), (0.07, 1.235)], 'white', 64)
    ball(0.115, 'white', (0, 0, 1.33), 48)
    copies(gem('small', 'ice', 0.024), [T(0, 0, 1.33) @ R('Z', 360 / 20 * i) @ T(0.112, 0, 0) @ R('Y', 90) for i in range(20)])
    lathe([(0.045, 1.43), (0.06, 1.45), (0.03, 1.47)], 'white', 32)
    put(set_stone('round', 'sapphire', 'white', 0.085, Matrix()) + [put(basket(0.085, 4, 'white', pi / 4, 0.10, rails=()), T(0, 0, 0.02))], T(0, 0, 1.55) @ FRONT)
    puff(0.80, 0.24, 0.66, 'velvet_blue', depth=0.09)
    return dict(az=-20, el=12)


# ---------------------------------------------------------------- the room the stones see
def gem_light(k=1.0, k_scale=3.6):
    """rays that leave a stone (two or more refractions) see small bright cards on black, so that every facet shows another one"""
    nt = P.sc.world.node_tree
    link = nt.links.new
    out = next(n for n in nt.nodes if n.type == 'OUTPUT_WORLD')
    bg = next(n for n in nt.nodes if n.type == 'BACKGROUND')
    co, vo, rp, b2 = (nt.nodes.new(x) for x in ('ShaderNodeTexCoord', 'ShaderNodeTexVoronoi', 'ShaderNodeValToRGB', 'ShaderNodeBackground'))
    vo.inputs['Scale'].default_value = k_scale
    link(co.outputs['Generated'], vo.inputs['Vector'])
    sp = nt.nodes.new('ShaderNodeSeparateXYZ')
    link(vo.outputs['Color'], sp.inputs[0])
    link(sp.outputs[0], rp.inputs[0])
    rp.color_ramp.interpolation = 'CONSTANT'
    e = rp.color_ramp.elements
    e.new(0.5), e.new(0.5)
    for x, (p, v) in zip(e, ((0.0, 0.01), (0.33, 0.16), (0.50, 0.42), (0.76, 1.0))):
        x.position, x.color = p, (v * 0.97, v, v * 1.03, 1)
    link(rp.outputs[0], b2.inputs[0])
    b2.inputs[1].default_value = 3.5 * k
    lp, gt, mx = nt.nodes.new('ShaderNodeLightPath'), nt.nodes.new('ShaderNodeMath'), nt.nodes.new('ShaderNodeMixShader')
    gt.operation = 'GREATER_THAN'
    gt.inputs[1].default_value = 1.5
    link(lp.outputs['Transmission Depth'], gt.inputs[0])
    link(gt.outputs[0], mx.inputs[0])
    link(bg.outputs[0], mx.inputs[1])
    link(b2.outputs[0], mx.inputs[2])
    link(mx.outputs[0], out.inputs[0])


ORDER = 'rope_silver cuban_gold cuban_iced pendant_legend pendant_emerald pendant_midnight watch_diver watch_presidente watch_iced watch_tourbillon ring_signet ring_ruby ring_black studs_diamond studs_pink shades_gold shades_iced crown_gold crown_imperial'.split()

if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    P.sc = bpy.context.scene
    A = sys.argv[sys.argv.index('--') + 1:]
    K = dict(a.split('=', 1) for a in A if '=' in a)
    raw, *names = [a for a in A if '=' not in a]
    names = ORDER if names == ['all'] else names
    os.makedirs(raw, exist_ok=True)
    P.setup(int(K.get('res', 1024)), int(K.get('samples', 160)))
    cy = P.sc.cycles
    cy.max_bounces, cy.transmission_bounces, cy.glossy_bounces, cy.transparent_max_bounces = 20, 18, 10, 12
    cy.caustics_reflective = cy.caustics_refractive = False
    cy.sample_clamp_indirect = 8
    materials()
    lens('lens_brown', (0.012, 0.004, 0.0015), (0.24, 0.075, 0.009), -0.45, 0.30, (1.0, 0.86, 0.66), 0.05)
    lens('lens_grey', (0.002, 0.0025, 0.004), (0.014, 0.022, 0.045), -0.40, 0.30, (0.82, 0.90, 1.0), 0.03)
    import time
    for n in names:
        for o in list(bpy.data.objects):
            bpy.data.objects.remove(o)
        random.seed(n)
        t0 = time.time()
        try:
            view = globals()['p_' + n]() or {}
            view.update({k: float(v) for k, v in K.items() if k in ('az', 'el', 'roll', 'exp', 'room', 'key', 'gems', 'cells')})
            P.studio(view)
            gem_light(view.get('gems', 1.0), view.get('cells', 3.6))
            P.sc.render.filepath = os.path.join(raw, n + '.png')
            t1 = time.time()
            bpy.ops.render.render(write_still=True)
            print('OK', n, 'built %.1f s, drawn %.1f s' % (t1 - t0, time.time() - t1))
        except Exception:
            import traceback
            traceback.print_exc()
            print('FAILED', n)
