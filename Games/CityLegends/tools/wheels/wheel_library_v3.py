"""Wheel maker v3 (27 Dec 2026): real wheel designs, one file each in tools/wheels/designs/. How to: README_v3.md.

    blender -b --factory-startup --python tools/wheels/wheel_library_v3.py -- <out folder> <designs,comma,list|all> [quick] [tyres]

(normally run by  python tools/wheels/build_wheels.py <designs>  which also takes the heavy lock, makes the comparison
sheet, copies the results to imports/sync/wheels3/ and runs the gate)

The frame is v2's: radius 1 = the metal rim's outer edge, X -0.48..0.48, +X = the outer face, every rim piece fills the
same box (hidden slivers in the corners), so in Studio each takes one CFrame and Size. Tyres: radius 1, X -0.5..0.5, the
rim at radius K. Per design: R2_<Name>_Face / Nuts / Cap / Blur and the same with D (deeper, for wide rear wheels).
Shared (argument "tyres"): R2_Barrel3 and R2_Tyre78 / 80 / 82.
"""

import importlib.util
import json
import math
import os
import sys
import time

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import wheelkit as wk  # noqa: E402

argv = sys.argv[sys.argv.index("--") + 1 :]
OUT = os.path.abspath(argv[0])
NAMES = argv[1]
QUICK = "quick" in argv[2:]
TYRES = "tyres" in argv[2:]
RX = wk.RX
TYRE_K = {"78": 0.78, "80": 0.80, "82": 0.82}
PIC = 1024  # the face's picture (the baked shade itself is done at half of it)
T0 = time.time()

for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
sc = bpy.context.scene


def say(*a):
    print("[%5.1fs]" % (time.time() - T0), *a, flush=True)


# ------------------------------------------------------------------ small helpers (from v2)
def lathe(bm, profile, seg, uvl=None, vs=None, uscale=1.0, radius=None, angles=None, flip=False):
    """turn a profile [(x, r)] round the X axis; run it from the outside to the middle and the faces look forward (flip =
    the other way). radius(k, i, r) may change a point's radius (tread grooves, lobes)"""
    angles = angles or [i / seg * math.tau for i in range(seg)]
    seg = len(angles)
    rings = []
    for k, (x, r) in enumerate(profile):
        ring = []
        for i, a in enumerate(angles):
            q = radius(k, i, r) if radius else r
            ring.append(bm.verts.new((x, q * math.cos(a), q * math.sin(a))))
        rings.append(ring)
    faces = []
    for k in range(len(rings) - 1):
        a, b = rings[k], rings[k + 1]
        for i in range(seg):
            j = (i + 1) % seg
            f = bm.faces.new((a[i], b[i], b[j], a[j]) if flip else (a[i], a[j], b[j], b[i]))
            faces.append(f)
            if uvl is not None and vs is not None:
                u0, u1 = angles[i] / math.tau * uscale, (angles[j] / math.tau if j else 1.0) * uscale
                at = ((u0, vs[k]), (u0, vs[k + 1]), (u1, vs[k + 1]), (u1, vs[k])) if flip else ((u0, vs[k]), (u1, vs[k]), (u1, vs[k + 1]), (u0, vs[k + 1]))
                for loop, uv in zip(f.loops, at):
                    loop[uvl].uv = uv
    return faces


def sub_mesh(bm, fill, place):
    """build a piece at the middle and put it at place (a 4x4 matrix)"""
    sub = bmesh.new()
    fill(sub)
    sub.transform(place)
    me = bpy.data.meshes.new("tmp")
    sub.to_mesh(me)
    sub.free()
    bm.from_mesh(me)
    bpy.data.meshes.remove(me)


def slivers(me):
    """tiny hidden triangles that fill the frame's box: at the back under the tyre's bead, in front inside the rim's edge"""
    bm = bmesh.new()
    bm.from_mesh(me)
    for ang in (0, 90, 180, 270):
        c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        bm.faces.new([bm.verts.new(p) for p in ((-RX, c, s), (-RX + 0.01, c * 0.99, s * 0.99), (-RX + 0.01, c * 0.99 - s * 0.004, s * 0.99 + c * 0.004))])
    if max(v.co.x for v in bm.verts) < RX - 1e-5:
        c = s = math.cos(math.radians(45))
        bm.faces.new([bm.verts.new(p) for p in ((RX, c * 0.982, s * 0.982), (RX - 0.012, c * 0.981, s * 0.981), (RX - 0.012, c * 0.983 - s * 0.002, s * 0.983 + c * 0.002))])
    bm.to_mesh(me)
    bm.free()


def tyre_normals(o, k):
    """the notches keep the shading of the smooth tyre round them (their dark is in the picture): no facets"""
    me = o.data
    order = [(x, r) for x, r, _ in TYRE_PROFILE(k)]
    nor = []
    for loop in me.loops:
        co = me.vertices[loop.vertex_index].co
        q = min(range(len(order)), key=lambda i: abs(order[i][0] - co.x) + 0.3 * abs(order[i][1] - math.hypot(co.y, co.z)))
        a, b = order[max(q - 1, 0)], order[min(q + 1, len(order) - 1)]
        dx, dr = b[0] - a[0], b[1] - a[1]
        n = math.hypot(dx, dr)
        r = math.hypot(co.y, co.z)
        nor.append((dr / n, -dx / n * co.y / r, -dx / n * co.z / r))
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.pi
    me.normals_split_custom_set(nor)


def make(name, fill, split=40, uv=None):
    bm = bmesh.new()
    uvl = bm.loops.layers.uv.verify()
    if uv == "own":
        fill(bm, uvl)
    else:
        fill(bm)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    if split:
        me.use_auto_smooth = True
        me.auto_smooth_angle = math.radians(split)
    if uv == "planar":
        lay = me.uv_layers.active
        for li, loop in enumerate(me.loops):
            co = me.vertices[loop.vertex_index].co
            lay.data[li].uv = (0.5 + co.y * 0.498, 0.5 + co.z * 0.498)
    o = bpy.data.objects.new(name, me)
    sc.collection.objects.link(o)
    return o


def split_by_normal(m):
    """a corner per point AND direction of light: Blender mixes the directions round a point where a crease ends, and that glints"""
    n = np.array(m.n).reshape(-1, 3)
    seen, verts, faces, i = {}, [], [], 0
    for f in m.f:
        g = []
        for v in f:
            key = (v, round(float(n[i][0]), 3), round(float(n[i][1]), 3), round(float(n[i][2]), 3))
            if key not in seen:
                seen[key] = len(verts)
                verts.append(tuple(m.v[v]))
            g.append(seen[key])
            i += 1
        faces.append(g)
    return verts, faces


def face_object(name, m):
    me = bpy.data.meshes.new(name)
    verts, faces = split_by_normal(m)
    me.from_pydata(verts, [], faces)
    uv = me.uv_layers.new(name="UVMap")
    flat = np.array(m.uv).reshape(-1, 2)
    uv.data.foreach_set("uv", flat.ravel())
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.pi
    me.normals_split_custom_set(np.array(m.n).reshape(-1, 3).tolist())
    o = bpy.data.objects.new(name, me)
    sc.collection.objects.link(o)
    return o


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


# ------------------------------------------------------------------ shared pieces
# the barrel seen between the spokes: from the rim's edge a slope inwards, a step, the narrow middle, down to the dark
# backing plate (what lies behind that is never seen)
BARREL = [(0.452, 0.968), (0.43, 0.953), (0.37, 0.936), (0.27, 0.925), (0.235, 0.91), (0.2, 0.875), (0.17, 0.868), (-0.08, 0.868), (-0.15, 0.84), (-0.2, 0.772)]


def barrel(bm):
    lathe(bm, BARREL, 72)


def cyl_uv(o):
    lay = o.data.uv_layers.active
    me = o.data
    for poly in me.polygons:
        an = [math.atan2(me.vertices[me.loops[li].vertex_index].co.z, me.vertices[me.loops[li].vertex_index].co.y) % math.tau for li in poly.loop_indices]
        for li, a in zip(poly.loop_indices, an):
            a -= math.tau if a - min(an) > math.pi else 0
            lay.data[li].uv = (a / math.tau, (me.vertices[me.loops[li].vertex_index].co.x + RX) / (2 * RX))


DISC_R, HAT_X, RING_X = 0.74, 0.1, -0.1


def disc_mesh(bm, uvl):
    t = 0.035
    lathe(bm, [(HAT_X, 0.001), (HAT_X, DISC_R * 0.36), (HAT_X - 0.01, DISC_R * 0.4), (RING_X + t, DISC_R * 0.42), (RING_X + t, DISC_R * 0.995), (RING_X - t, DISC_R)][::-1], 72)
    for f in bm.faces:
        for loop in f.loops:
            loop[uvl].uv = (0.5 + loop.vert.co.y / (2 * DISC_R), 0.5 + loop.vert.co.z / (2 * DISC_R))


def caliper(bm, sign=1):
    sec = [(0.125, 0.53), (0.125, 0.752), (0.105, 0.782), (-0.185, 0.782), (-0.205, 0.762), (-0.205, 0.56), (-0.15, 0.56), (-0.15, 0.748), (-0.05, 0.748), (-0.05, 0.53)]
    rings = []
    for k in range(19):
        t = k / 18 * 2 - 1
        a = math.radians(25) + t * math.radians(30)
        e = 0.55 + 0.45 * math.sqrt(max(0.0, 1 - t ** 8))
        rings.append([bm.verts.new((-0.04 + (x + 0.04) * e, (0.66 + (r - 0.66) * e) * math.cos(a) * sign, (0.66 + (r - 0.66) * e) * math.sin(a))) for x, r in sec])
    for a, b in zip(rings, rings[1:]):
        for i in range(10):
            j = (i + 1) % 10
            bm.faces.new((a[i], a[j], b[j], b[i]))
    bm.faces.new(rings[0])
    bm.faces.new(rings[-1][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)


def TYRE_PROFILE(k):
    """x, radius, V of the picture: from the outer bead over the tread to the inner bead"""
    h = 1 - k
    pts = [
        (0.395, k - 0.012, 0.0),
        (0.428, k + 0.002, 0.018),
        (0.462, k + 0.012, 0.035),
        (0.478, k + 0.024, 0.05),
        (0.470, k + 0.036, 0.066),
        (0.476, k + 0.048, 0.08),
        (0.494, k + h * 0.42, 0.15),
        (0.5, k + h * 0.56, 0.19),
        (0.494, k + h * 0.71, 0.24),
        (0.476, k + h * 0.83, 0.285),
        (0.452, 1 - h * 0.088, 0.32),
        (0.418, 1 - h * 0.034, 0.35),
        (0.365, 1 - h * 0.008, 0.38),
        (0.2, 1.0, 0.44),
    ]
    # (the inner side is never seen: half the points)
    return pts + [(-x, r, 1 - v) for x, r, v in reversed([pts[i] for i in (0, 3, 7, 10, 12, 13)])]


def tyre(bm, uvl, k):
    """a low modern tyre: a rib that guards the rim, a nearly flat sidewall, a tight shoulder cut by the tread's grooves (real
    notches in the outline). Picture bands as in wheel_textures3.py: 0-.05 bead, .05-.30 sidewall, .30-.38 shoulder,
    .38-.62 tread"""
    prof = TYRE_PROFILE(k)
    n = 40  # tread blocks round the tyre: the picture shows 20 on its half turn
    ang = []
    for i in range(n):
        a, g = i / n * math.tau, math.tau / n
        ang += [a, a + g * 0.055, a + g * 0.11, a + g * 0.555]
    cut = {9: 0.35, 10: 1.0, 11: 1.0, 12: 1.0}  # how deep the notch goes at each profile point (outer side only)
    lathe(bm, [(x, r) for x, r, _ in prof], 0, uvl=uvl, vs=[1 - v for _, _, v in prof], uscale=2.0, angles=ang, flip=True, radius=lambda p, i, r: r - (0.011 * cut.get(p, 0) if i % 4 == 1 else 0))


# ------------------------------------------------------------------ the pieces of one design
def nuts_piece(w, info):
    def fill(bm):
        if w.lock:
            L = w.lock
            hx = float(w.bowl_x(0.12)) - 0.02
            n, r, H = L["teeth"], L["r"], L["height"] / w.sx
            if L["style"] == "hex":
                lathe(bm, [(hx - 0.02, r), (hx + H * 0.75, r), (hx + H, r * 0.88), (hx + H, r * 0.5), (hx + H * 0.7, r * 0.45), (hx + H * 0.7, 0.001)], 6)
            else:  # ribbed: a round nut with soft teeth, a hollow middle
                an = [(i + d) / n * math.tau for i in range(n) for d in (-0.3, 0.3, 0.37, 0.63)]
                lathe(
                    bm,
                    [(hx - 0.02, r), (hx + H * 0.8, r), (hx + H, r * 0.93), (hx + H, r * 0.68), (hx + H * 0.86, r * 0.64), (hx + H * 0.86, 0.001)],
                    0,
                    angles=an,
                    radius=lambda k, i, q: q * (0.9 if i % 4 in (2, 3) and k < 3 else 1),
                )
        elif w.lug and w.lug["style"] != "none":
            g = w.lug
            for i in range(g["n"]):
                a = math.radians(g["turn"]) + i / g["n"] * math.tau
                x = float(w.bowl_x(g["r"])) - g["level"] / w.sx
                s, X = g["size"], 1 / w.sx
                seg = 6 if g["style"] == "hex" else 14
                prof = [(-0.03, s * 1.18), (0.004 * X, s * 1.18), (0.007 * X, s * 1.05), (0.008 * X, s), (0.026 * X, s * 0.97), (0.031 * X, s * 0.8), (0.031 * X, 0.001)]
                sub_mesh(bm, lambda b: lathe(b, prof, seg), Matrix.Translation((x, g["r"] * math.cos(a), g["r"] * math.sin(a))) @ Matrix.Rotation(a, 4, "X"))
        # the valve: out of the barrel between two spokes
        a = math.radians(info.get("valve", w.turn + 180 / w.n))
        base = Vector((0.335, 0.915 * math.cos(a), 0.915 * math.sin(a)))
        d = Vector((0.8, -0.6 * math.cos(a), -0.6 * math.sin(a))).normalized()
        rot = Vector((1, 0, 0)).rotation_difference(d).to_matrix().to_4x4()
        sub_mesh(bm, lambda b: lathe(b, [(0.0, 0.012), (0.04, 0.012), (0.041, 0.017), (0.075, 0.016), (0.078, 0.001)], 8), Matrix.Translation(base) @ rot)

    return fill


def cap_piece(w):
    c = w.capinfo
    X = 1 / w.sx
    hx = float(w.bowl_x(0.12))
    if w.lock:
        hx += (w.lock["height"] * 0.8) / w.sx - 0.02
    r, H, D = c["r"], c["height"] * X, c["dome"] * X
    if w.lock:
        r = min(r, w.lock["r"] * 0.62)
    prof = [(hx - 0.05, r), (hx + H * 0.6, r), (hx + H, r * 0.955)]
    if c["ring"]:
        prof += [(hx + H + D * 0.15, r * 0.76), (hx + H - 0.002 * X, r * 0.735), (hx + H - 0.002 * X, r * 0.71), (hx + H + D * 0.2, r * 0.69)]
    prof += [(hx + H + D * 0.75, r * 0.4), (hx + H + D, 0.001)]
    seg = 40
    lob = c["lobes"]
    rad = None
    if lob:
        t0 = math.radians(w.turn)
        rad = lambda k, i, q: q * (1 + c["lobe"] * math.cos(lob * (i / seg * math.tau - t0))) if k < 3 else q  # noqa: E731
    return lambda bm: lathe(bm, prof, seg, radius=rad)


def blur_piece(w):
    # (out to the very edge: at speed the game hides the face, and with it the rim's edge)
    pts = [(0.001, 0.02), (0.13, 0.02), (0.3, 0.012), (0.5, 0.01), (0.75, 0.008), (0.955, 0.004), (0.998, 0.0)]

    def fill(bm, uvl):
        lathe(bm, [(min(RX, float(w.bowl_x(r)) + d), r) for r, d in reversed(pts)], 48)
        for f in bm.faces:
            for loop in f.loops:
                loop[uvl].uv = (0.5 + loop.vert.co.y / 2, 0.5 + loop.vert.co.z / 2)

    return fill


# ------------------------------------------------------------------ pictures
def save_png(path, a, alpha=False):
    """a: (h, w), (h, w, 3) or (h, w, 4) in 0..1, sRGB values, row 0 = the bottom"""
    h, wd = a.shape[:2]
    px = np.ones((h, wd, 4), np.float32)
    if a.ndim == 2:
        px[:, :, :3] = a[:, :, None]
    else:
        px[:, :, : a.shape[2]] = a
    img = bpy.data.images.new(os.path.basename(path), wd, h, alpha=alpha)
    img.pixels.foreach_set(px.ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    return img


def use_gpu():
    sc.render.engine = "CYCLES"
    try:
        p = bpy.context.preferences.addons["cycles"].preferences
        p.compute_device_type = "OPTIX"
        p.get_devices()
        for d in p.devices:
            d.use = d.type == "OPTIX"
        sc.cycles.device = "GPU"
    except Exception as e:  # noqa: BLE001
        say("no graphics card for Cycles, using the processor:", e)


def bake_ao(target, size, others, samples=64, distance=0.35):
    for o in bpy.data.objects:
        o.hide_render = o not in others and o is not target
    img = bpy.data.images.new("bake", size, size, alpha=False, float_buffer=True)
    m = bpy.data.materials.new("bake")
    m.use_nodes = True
    n = m.node_tree.nodes.new("ShaderNodeTexImage")
    n.image = img
    m.node_tree.nodes.active = n
    target.data.materials.clear()
    target.data.materials.append(m)
    bpy.ops.object.select_all(action="DESELECT")
    target.select_set(True)
    bpy.context.view_layer.objects.active = target
    sc.world.light_settings.distance = distance
    sc.cycles.samples = samples
    sc.render.bake.margin = 5
    bpy.ops.object.bake(type="AO")
    a = np.empty(size * size * 4, np.float32)
    img.pixels.foreach_get(a)
    bpy.data.images.remove(img)
    target.data.materials.clear()
    return a.reshape(size, size, 4)[:, :, 0]


def soften(a, k=1):
    """a small blur that hides the bake's grain"""
    for _ in range(k):
        a = (a + np.roll(a, 1, 0) + np.roll(a, -1, 0) + np.roll(a, 1, 1) + np.roll(a, -1, 1)) / 5
    return a


def bigger(a, f):
    n = a.shape[0]
    q = (np.arange(n * f) + 0.5) / f - 0.5
    i = np.clip(np.floor(q).astype(int), 0, n - 2)
    t = np.clip(q - i, 0, 1)
    b = a[i] * (1 - t)[:, None] + a[i + 1] * t[:, None]
    return b[:, i] * (1 - t) + b[:, i + 1] * t


# ------------------------------------------------------------------ materials for the pictures we look at
def pbr(name, col, metal, rough, colimg=None, mtl=None, nrm=None, rgh=None):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    lin = [((c / 255 + 0.055) / 1.055) ** 2.4 if c > 10 else c / 255 / 12.92 for c in col]
    b.inputs["Base Color"].default_value = (*lin, 1)

    def tex(img, data):
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = img
        if data:
            img.colorspace_settings.name = "Non-Color"
        return t.outputs[0]

    if colimg:
        if min(col) >= 254:
            nt.links.new(tex(colimg, False), b.inputs["Base Color"])
        else:
            mix = nt.nodes.new("ShaderNodeMixRGB")
            mix.blend_type = "MULTIPLY"
            mix.inputs[0].default_value = 1
            mix.inputs[1].default_value = (*lin, 1)
            nt.links.new(tex(colimg, False), mix.inputs[2])
            nt.links.new(mix.outputs[0], b.inputs["Base Color"])
    if mtl:
        nt.links.new(tex(mtl, True), b.inputs["Metallic"])
    if rgh:
        nt.links.new(tex(rgh, True), b.inputs["Roughness"])
    if nrm:
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(tex(nrm, True), nm.inputs[1])
        nt.links.new(nm.outputs[0], b.inputs["Normal"])
    return m


def dress(o, m):
    o.data.materials.clear()
    o.data.materials.append(m)


def load_design(name):
    p = os.path.join(HERE, "designs", name.lower() + ".py")
    spec = importlib.util.spec_from_file_location("design_" + name.lower(), p)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def lum(rgb):
    return tuple(c / 255 for c in rgb)


# ------------------------------------------------------------------ the shared scene
def world_light():
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    nt = w.node_tree
    bg = next(n for n in nt.nodes if n.type == "BACKGROUND")
    # an overcast sky over darker ground: metal needs something to mirror
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    mp = nt.nodes.new("ShaderNodeMapRange")
    mp.inputs[1].default_value, mp.inputs[2].default_value = -1, 1
    nt.links.new(tc.outputs["Generated"], sep.inputs[0])
    nt.links.new(sep.outputs[2], mp.inputs[0])
    nt.links.new(mp.outputs[0], ramp.inputs[0])
    nt.links.new(ramp.outputs[0], bg.inputs[0])
    e = ramp.color_ramp.elements
    e[0].position, e[0].color = 0.40, (0.16, 0.15, 0.14, 1)
    e[1].position, e[1].color = 0.58, (0.62, 0.66, 0.72, 1)
    q = ramp.color_ramp.elements.new(0.5)
    q.color = (0.3, 0.3, 0.3, 1)
    q = ramp.color_ramp.elements.new(1.0)
    q.color = (1.0, 1.02, 1.05, 1)
    bg.inputs[1].default_value = 1.0
    sun = bpy.data.lights.new("s", "SUN")
    sun.energy = 1.6
    sun.angle = 0.5
    so = bpy.data.objects.new("s", sun)
    sc.collection.objects.link(so)
    so.rotation_euler = (math.radians(40), math.radians(38), 0)
    return so


SUN = world_light()
cam = bpy.data.cameras.new("c")
CAM = bpy.data.objects.new("c", cam)
sc.collection.objects.link(CAM)
sc.camera = CAM
sc.view_settings.view_transform = "Standard"
sc.view_settings.exposure = 0.1
sc.render.image_settings.file_format = "JPEG"
sc.render.image_settings.quality = 93


def shoot(path, size, loc=None, pose=None, samples=48, view=1.5):
    sc.cycles.samples = samples
    sc.cycles.use_denoising = True
    sc.render.resolution_x = sc.render.resolution_y = size
    cam.sensor_width = 36
    cam.shift_x = cam.shift_y = 0
    if pose:  # the photo's own camera (photo_face.py), looking at the middle of the rim's edge
        R = np.array(pose["R"])
        D = pose["D"]
        ex = RX * SCENE_SX  # (the pose's zero is the rim's edge plane)
        rot = Matrix(R.T.tolist()).to_4x4()
        CAM.matrix_world = Matrix.Translation((ex, 0, 0)) @ rot @ Matrix.Translation((0, 0, D))
        cam.lens = 36 * D / (2 * pose.get("view", 1.5))
    else:
        d = Vector(loc)
        z = d.normalized()  # (looks at the middle, the wheel's up stays up)
        x = Vector((0, 0, 1)).cross(z).normalized()
        CAM.matrix_world = Matrix.Translation(d) @ Matrix((x, z.cross(x), z)).transposed().to_4x4()
        cam.lens = 36 * d.length / (2 * view)
    cam.clip_end = 500
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


SCENE_SX = 0.8
use_gpu()
shared = {}


def shared_scene(tex_dir):
    shared["R2_Barrel3"] = make("R2_Barrel3", barrel, split=35)
    cyl_uv(shared["R2_Barrel3"])
    shared["disc"] = make("disc", disc_mesh, split=30, uv="own")
    shared["caliper"] = make("caliper", caliper, split=40)
    shared["shield"] = make("shield", lambda bm: lathe(bm, [(-0.19, 0.785), (-0.225, 0.62), (-0.235, 0.33), (-0.235, 0.001)], 48), split=40)
    for key, k in TYRE_K.items():
        shared["R2_Tyre" + key] = make("R2_Tyre" + key, lambda bm, uvl, k=k: tyre(bm, uvl, k), split=0, uv="own")
        tyre_normals(shared["R2_Tyre" + key], k)

    def pic(n):
        p = os.path.join(tex_dir, n + ".png")
        return bpy.data.images.load(p, check_existing=True) if os.path.exists(p) else None

    dress(shared["disc"], pbr("disc", (150, 150, 154), 0.8, 0.38))
    dress(shared["shield"], pbr("shield", (22, 22, 24), 0.2, 0.7))
    m = pbr("tyre", (255, 255, 255), 0, 0.85, colimg=pic("tyre3_sport_col"), nrm=pic("tyre3_sport_nrm"), rgh=pic("tyre3_sport_rgh"))
    for key in TYRE_K:
        dress(shared["R2_Tyre" + key], m)


def set_size(info, rear):
    """scale the scene's pieces the way the game does: rim width 0.82 of the tyre's, the rim K of its diameter"""
    global SCENE_SX
    W, D, k = info["tyre_rear" if rear else "tyre_front"]
    key = min(TYRE_K, key=lambda q: abs(TYRE_K[q] - k))
    K = TYRE_K[key]
    SCENE_SX = (W * 0.82 / (2 * RX)) / (D * K / 2)
    for nm in TYRE_K:
        t = shared["R2_Tyre" + nm]
        t.scale = (W / (D * K / 2), 1 / K, 1 / K)
        t.hide_viewport = False
    for nm in ("R2_Barrel3", "disc", "caliper", "shield"):
        shared[nm].scale = (SCENE_SX, 1, 1)
    return "R2_Tyre" + key


def sx_of(tyre):
    W, D, k = tyre
    return (W * 0.82 / (2 * RX)) / (D * k / 2)


# ------------------------------------------------------------------ one design from file to finish
def build_design(name):
    t0 = time.time()
    mod = load_design(name)
    info = mod.INFO
    name = info["name"]
    out = os.path.join(OUT, name)
    os.makedirs(out, exist_ok=True)
    wheels, objs = {}, {}
    for suf in ("", "D") if not QUICK else ("",):
        w = wk.Wheel(info["repeats"], info.get("turn", 90), sx=sx_of(info["tyre_rear" if suf else "tyre_front"]), deep=info.get("deep", 0.08) if suf else 0.0)
        mod.build(w)
        wheels[suf] = w
        objs["Face" + suf] = face_object("R2_%s_Face%s" % (name, suf), wk.build_face(w, tol=info.get("tol", 0.0016)))
        objs["Nuts" + suf] = make("R2_%s_Nuts%s" % (name, suf), nuts_piece(w, info), split=35, uv="planar")
        objs["Cap" + suf] = make("R2_%s_Cap%s" % (name, suf), cap_piece(w), split=40, uv="planar")
        objs["Blur" + suf] = make("R2_%s_Blur%s" % (name, suf), blur_piece(w), split=0, uv="own")
        say(name + suf, "mesh", {k: tris(o) for k, o in objs.items() if k.endswith("D") == bool(suf)})
    w = wheels[""]
    paint, bright = info["paint"], info.get("bright")
    machined = bool(info.get("machined"))

    # ---- pictures
    def show(suf, extra=()):
        t = set_size(info, bool(suf))
        parts = [objs[k + suf] for k in ("Face", "Nuts", "Cap")]
        for k, o in objs.items():
            o.scale = (SCENE_SX, 1, 1)
        return parts + [shared["R2_Barrel3"], shared["disc"], shared["shield"], shared[t], *extra]

    half = PIC // 2
    scene = show("")
    if QUICK:
        ao = np.ones((half, half), np.float32)
        bar = np.ones((64, 64), np.float32)
    else:
        ao = soften(bake_ao(objs["Face"], half, scene), 1)
        bar = soften(bake_ao(shared["R2_Barrel3"], 256, scene, samples=48), 3)
        say(name, "shade baked")
    ao = np.clip(0.26 + 0.74 * np.clip(ao, 0, 1) ** 0.9, 0, 1)
    bar = np.clip(0.2 + 0.8 * np.clip(bar, 0, 1) ** 0.9, 0, 1)
    ao = bigger(ao, 2)
    solid, mask, rr, _ = wk.cover(w, PIC)
    # under the cap: the cap's own field, plain
    capr = w.capinfo["r"]
    ao = np.where(rr < max(wk.CAP_R, capr * 0.995 if w.capinfo["r"] < 0.16 else wk.CAP_R), 1.0, ao)
    if machined:
        # shade eats less of the cut metal (it faces outwards), fine turning marks run round the wheel
        lines = 0.5 + 0.5 * np.sin(rr * 620 + 2.5 * np.sin(rr * 47))
        cut = np.array(lum(bright[0]))[None, None] * (0.965 + 0.04 * lines[:, :, None]) * (0.3 + 0.7 * ao[:, :, None])
        dark = np.array(lum(paint[0]))[None, None] * ao[:, :, None]
        col = dark * (1 - mask[:, :, None]) + cut * mask[:, :, None]
        col = np.where(rr[:, :, None] < capr * 0.999, np.array(lum(info.get("cap_rgb", paint[0])))[None, None], col)
        mt = paint[1] * (1 - mask) + bright[1] * mask
        mt = np.where(rr < capr * 0.999, info.get("cap_metal", 0.1), mt)
        mtl = save_png(os.path.join(out, "mtl_%s_face.png" % name), mt.reshape(half, 2, half, 2).mean((1, 3)))
        face_mat = lambda n: pbr(n, (255, 255, 255), 0.5, (paint[2] + bright[2]) / 2, colimg=face_img, mtl=mtl)  # noqa: E731
    else:
        col = ao[:, :, None] * np.ones(3)
        mtl = None
        face_mat = lambda n: pbr(n, paint[0], paint[1], paint[2], colimg=face_img)  # noqa: E731
    face_img = save_png(os.path.join(out, "ao_%s_face.png" % name), col)
    bar_img = save_png(os.path.join(out, "ao_%s_barrel.png" % name), bar)
    # the spinning wheel: at each radius the average of what is there
    b = np.clip((rr * 200).astype(int), 0, 299)
    cnt = np.maximum(np.bincount(b.ravel(), minlength=300), 1)
    cov = np.bincount(b.ravel(), solid.ravel(), 300) / cnt
    cov[:24] = 1
    mean = [np.bincount(b.ravel(), (col[:, :, i] * solid).ravel(), 300) / np.maximum(cnt * cov, 1e-3) for i in range(3)]
    n = 256
    q = (np.arange(n) + 0.5) / n * 2 - 1
    yy, zz = np.meshgrid(q, q)
    r2 = np.hypot(yy, zz)
    at = np.clip(r2 * 200, 0, 298)
    see = np.where(cov > 0.93, 1.0, cov * 0.92)
    see[198:] = see[196]
    for m_ in mean:
        m_[198:] = m_[196]
    blur = np.stack([np.interp(at, np.arange(300), m_) for m_ in mean] + [np.interp(at, np.arange(300), see)], 2)
    save_png(os.path.join(out, "blur_%s.png" % name), blur, alpha=True)

    # ---- look at it
    dress(shared["R2_Barrel3"], pbr("barrel", info.get("barrel_rgb", paint[0]), 0.4, 0.5, colimg=bar_img))
    dress(shared["caliper"], pbr("caliper", info.get("caliper_rgb", (60, 60, 62)), 0.1, 0.35))
    m = face_mat("face")
    for k, o in objs.items():
        if k.startswith(("Face", "Cap")):
            dress(o, m)
    if not machined and info.get("cap_rgb"):
        cm = pbr("cap", info["cap_rgb"], info.get("cap_metal", 0.1), 0.35)
        for k in objs:
            if k.startswith("Cap"):
                dress(objs[k], cm)
    bm_ = pbr("bolt", info.get("bolt_rgb", (170, 172, 176)), 0.9, 0.3)
    for k in objs:
        if k.startswith("Nuts"):
            dress(objs[k], bm_)

    def only(parts):
        for o in bpy.data.objects:
            o.hide_render = o not in parts and o is not SUN and o is not CAM

    only(show("", (shared["caliper"],)))
    pose = os.path.join(HERE, "..", "..", "build", "wheels3", "ref", info.get("photo", name), "pose.json")
    big = 640 if QUICK else 800
    pre = os.path.join(out, name)
    shoot(pre + "_front.jpg", big, loc=(40, 0, 0), samples=24 if QUICK else 64)
    if os.path.exists(pose):
        shoot(pre + "_asphoto.jpg", big, pose=json.load(open(pose)), samples=24 if QUICK else 64)
    if QUICK:
        shoot(pre + "_threequarter.jpg", big, loc=(9, -7, 2.5), samples=24)
        say(name, "quick look done, %.0f s" % (time.time() - t0))
        return
    shoot(pre + "_threequarter.jpg", big, loc=(9, -7, 2.5), samples=64)
    only([objs["Face"], objs["Nuts"], objs["Cap"], shared["R2_Barrel3"]])
    shoot(pre + "_side.jpg", 500, loc=(0.0, -14, 0.0), samples=24, view=1.2)
    shoot(pre + "_back.jpg", 500, loc=(-14, 5, 2), samples=24, view=1.2)
    only(show("D", (shared["caliper"],)))
    shoot(pre + "_threequarterD.jpg", 600, loc=(9, -7, 2.5), samples=48)
    say(name, "pictures done")

    # ---- the files for the game: every piece in the same box, at the origin
    for o in objs.values():
        o.scale = (1, 1, 1)
        slivers_keep_normals(o)
        check_box(o)
    count = {k: tris(o) for k, o in objs.items()}

    def export(path, plain):
        old = {}
        for o in objs.values():
            old[o] = list(o.data.materials)
            if plain:
                dress(o, pbr("m_" + o.name, (204, 204, 204), 0, 0.5))
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs.values():
            o.hide_viewport = False
            o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_format="GLB", export_yup=True)
        for o, mm in old.items():
            o.data.materials.clear()
            for q in mm:
                o.data.materials.append(q)

    export(pre + ".glb", True)  # (for Roblox: no pictures inside, they are uploaded on their own)
    export(pre + "_look.glb", False)  # (with its pictures: for the 3D gate and any viewer)
    kit = {
        "name": name,
        "cars": info["cars"],
        "spokes": info["spokes"],
        "bolts": info["bolts"],
        "machined": machined,
        "lip": info["lip"],
        "tris": count,
        "wheel_tris": {s or "F": sum(count[k + s] for k in ("Face", "Nuts", "Cap", "Blur")) + tris(shared["R2_Barrel3"]) for s in ("", "D")},
        "tyre_front": info["tyre_front"],
        "tyre_rear": info["tyre_rear"],
        "face": {"tint": [255, 255, 255] if machined else list(paint[0]), "metal": "mtl_%s_face" % name if machined else paint[1], "rough": round((paint[2] + bright[2]) / 2, 2) if machined else paint[2]},
        "cap": {"rgb": list(info.get("cap_rgb", paint[0])), "in_face_picture": machined},
        "bolt_rgb": list(info.get("bolt_rgb", (170, 172, 176))),
        "barrel_rgb": list(info.get("barrel_rgb", paint[0])),
        "caliper_rgb": list(info.get("caliper_rgb", (60, 60, 62))),
        "seconds": round(time.time() - t0, 1),
    }
    with open(pre + ".json", "w") as fh:
        json.dump(kit, fh, indent=1)
    for o in objs.values():
        bpy.data.objects.remove(o)
    say(name, "done in %.0f s" % (time.time() - t0), json.dumps(kit["tris"]), "whole wheel", kit["wheel_tris"])


def slivers_keep_normals(o):
    """add the frame's slivers without losing the shading normals"""
    me = o.data
    me.calc_normals_split()
    nor = [tuple(l.normal) for l in me.loops]
    slivers(me)
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.pi
    nor += [(1.0, 0.0, 0.0)] * (len(me.loops) - len(nor))
    me.normals_split_custom_set(nor)


def check_box(o):
    co = np.array([tuple(v.co) for v in o.data.vertices])
    want = np.array([RX, 1, 1])
    if np.abs(co.max(0) - want).max() > 1e-4 or np.abs(co.min(0) + want).max() > 1e-4:
        raise RuntimeError("BOX WRONG %s: %s .. %s (something sticks out of the rim's frame)" % (o.name, co.min(0), co.max(0)))


def export_shared():
    out = os.path.join(OUT, "Shared")
    os.makedirs(out, exist_ok=True)
    sel = [o for k, o in shared.items() if k.startswith("R2_")]
    bpy.ops.object.select_all(action="DESELECT")
    for o in sel:
        o.scale = (1, 1, 1)
        o.hide_viewport = False
        if o.name == "R2_Barrel3":
            slivers_keep_normals(o)
            check_box(o)
        dress(o, pbr("m_" + o.name, (204, 204, 204), 0, 0.5))
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, "wheels3_shared.glb"), use_selection=True, export_format="GLB", export_yup=True)
    say("shared", {o.name: tris(o) for o in sel})


shared_scene(os.path.join(OUT, "tyre3"))
todo = [f[:-3] for f in sorted(os.listdir(os.path.join(HERE, "designs"))) if f.endswith(".py")] if NAMES == "all" else [n for n in NAMES.split(",") if n and n != "none"]
bad = []
for nm in todo:
    try:
        build_design(nm)
    except Exception as e:  # (one broken design must not stop the others)
        import traceback

        traceback.print_exc()
        bad.append("%s: %s" % (nm, e))
if TYRES:
    export_shared()
if bad:
    print("FAILED", bad, flush=True)
    sys.exit(1)
