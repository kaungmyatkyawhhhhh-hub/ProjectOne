# ABSOLUTE ZERO HALO (8 Dec 2026, worker absolute-zero), from sheet/turnaround_chatgpt.png + sheet/exploded_chatgpt.png +
# sheet/build_spec.json (measured by analyse_sheet.py / analyse_exploded.py). Run:
#   "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --python build_halo.py
# Frame: the halo is built FACE-ON in Blender's XZ plane (Blender +Y = its back, away from the viewer). Units: ring outer
# radius = 1. Roblox: Blender X = X, Blender Z = Y, Blender -Y = the halo's front (faces the same way as the player).
# HIGH detail (rare wearable): 96-segment chamfered band with crystal facet jitter, 6-sided bipyramid spikes, a Neon core
# inside every ice piece (see-through ice over a dim core = depth; Frost Titan lesson), a white-hot inner rim.
# Every piece is a closed solid; pieces are separate objects (one MeshPart per material region), all at the glb origin.
import bpy, bmesh, math, json, os, random
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, 'sheet', 'build_spec.json')))
OUT = os.path.join(HERE, 'mesh')
os.makedirs(OUT, exist_ok=True)
rng = random.Random(7)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

def mat(name, hexc, emit=0.0, alpha=1.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    c = tuple(int(hexc[i:i + 2], 16) / 255 for i in (1, 3, 5))
    c = tuple(x ** 2.2 for x in c)
    bsdf.inputs['Base Color'].default_value = (*c, 1)
    bsdf.inputs['Roughness'].default_value = 0.15
    if emit:
        bsdf.inputs['Emission'].default_value = (*c, 1); bsdf.inputs['Emission Strength'].default_value = emit
    if alpha < 1:
        bsdf.inputs['Alpha'].default_value = alpha; m.blend_method = 'BLEND'
    return m
M_ICE = mat('Ice', '#3FA9E8', 0.12, 0.88)
M_CORE = mat('Core', '#8FE6FF', 1.2)
M_RIM = mat('Rim', '#E8FCFF', 6.0)

def obj_from_bm(bm, name, m):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); scene.collection.objects.link(o)
    me.materials.append(m)
    for p in me.polygons: p.use_smooth = False
    return o

# ---------------------------------------------------------------- ring band: chamfered octagon section swept round Y
def section(w, d, ch):
    # (radial, depth) points of a chamfered rectangle, centred at 0; w radial width, d depth (Y)
    a, b = w / 2, d / 2
    c = ch * min(w, d)
    return [(a, b - c), (a - c, b), (-a + c, b), (-a, b - c), (-a, -b + c), (-a + c, -b), (a - c, -b), (a, -b + c)]

def ring(name, r_in, r_out, depth, segs, jitter, m, chamfer=0.22):
    bm = bmesh.new()
    rc, w = (r_in + r_out) / 2, r_out - r_in
    sec = section(w, depth, chamfer)
    rows = []
    for i in range(segs):
        t = 2 * math.pi * i / segs
        j = 1 + (rng.uniform(-jitter, jitter) if jitter else 0)
        row = []
        for k, (u, v) in enumerate(sec):
            jj = j if u > 0 else 1 + (j - 1) * 0.4  # facets mostly on the outer face (crystal plates), inner edge stays clean
            rr = rc + u * jj
            row.append(bm.verts.new((rr * math.cos(t), v * (1 + (j - 1) * 0.5), rr * math.sin(t))))
        rows.append(row)
    n = len(sec)
    for i in range(segs):
        a, b = rows[i], rows[(i + 1) % segs]
        for k in range(n):
            k2 = (k + 1) % n
            # two triangles, alternating diagonal = crystal facets
            if (i + k) % 2:
                bm.faces.new((a[k], b[k], b[k2])); bm.faces.new((a[k], b[k2], a[k2]))
            else:
                bm.faces.new((a[k], b[k], a[k2])); bm.faces.new((b[k], b[k2], a[k2]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj_from_bm(bm, name, m)

def torus(name, r, tube, segs, tsegs, m):
    bm = bmesh.new(); rows = []
    for i in range(segs):
        t = 2 * math.pi * i / segs
        rows.append([bm.verts.new(((r + tube * math.cos(2 * math.pi * k / tsegs)) * math.cos(t), tube * math.sin(2 * math.pi * k / tsegs),
                                    (r + tube * math.cos(2 * math.pi * k / tsegs)) * math.sin(t))) for k in range(tsegs)])
    for i in range(segs):
        a, b = rows[i], rows[(i + 1) % segs]
        for k in range(tsegs):
            k2 = (k + 1) % tsegs
            bm.faces.new((a[k], b[k], b[k2], a[k2]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj_from_bm(bm, name, m)
    for p in o.data.polygons: p.use_smooth = True
    return o

# ---------------------------------------------------------------- spikes: 6-sided bipyramids along a radius in XZ
def add_bipyramid(bm, ang, r_mid, out_len, in_len, half_w, half_d, sides=6, twist=0.0, scale=1.0):
    d = Vector((math.cos(ang), 0, math.sin(ang)))  # radial (in the ring plane XZ)
    side = Vector((-math.sin(ang), 0, math.cos(ang)))  # tangent in the plane
    y = Vector((0, 1, 0))
    mid = d * r_mid
    ring_v = []
    for k in range(sides):
        a = 2 * math.pi * k / sides + twist
        # elliptical: half_w along the tangent (front view width), half_d along Y (side view)
        p = mid + side * (math.cos(a) * half_w * scale) + y * (math.sin(a) * half_d * scale)
        ring_v.append(bm.verts.new(p))
    tip = bm.verts.new(mid + d * out_len * scale)
    root = bm.verts.new(mid - d * in_len * scale)
    for k in range(sides):
        a, b = ring_v[k], ring_v[(k + 1) % sides]
        bm.faces.new((a, b, tip)); bm.faces.new((b, a, root))

def spikes(name, S, m, core=False):
    bm = bmesh.new()
    for ang in S['angles_deg']:
        L = (S['tip_r'] - S['centre_r']) * 2  # the sheet's spike length (widest in the middle)
        s = 0.55 if core else 1.0
        wm = S.get('diag_width_mult', 1.0) if (ang % 90) > 10 and (ang % 90) < 80 else 1.0
        add_bipyramid(bm, math.radians(ang), S['centre_r'], S['tip_r'] - S['centre_r'], S['inner_len'],
                      S['front_w_over_len'] * L / 2 * wm, S['side_w_over_len'] * L / 2 / 0.866, S.get('sides', 6), twist=0.0, scale=s)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj_from_bm(bm, name, m)

def collars(name, C, angles, r, m):
    bm = bmesh.new()
    for ang in angles:
        a = math.radians(ang)
        d = Vector((math.cos(a), 0, math.sin(a))); side = Vector((-math.sin(a), 0, math.cos(a))); y = Vector((0, 1, 0))
        base = d * (r - 0.01)
        w, h, dp = C['w'] / 2, C['h'], C['depth'] / 2
        # a low faceted crown plate: 8 base points round an ellipse + 1 raised point (closed hull)
        pts = [base + side * (math.cos(t) * w) + y * (math.sin(t) * dp) for t in [2 * math.pi * k / 8 for k in range(8)]]
        pts += [base + d * h * 2.2 + side * (math.cos(t) * w * 0.55) + y * (math.sin(t) * dp * 0.55) for t in [2 * math.pi * k / 8 + 0.39 for k in range(8)]]
        vs = [bm.verts.new(p) for p in pts]
        bmesh.ops.convex_hull(bm, input=vs)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj_from_bm(bm, name, m)

def chip(name, length, wol, m):
    bm = bmesh.new()
    add_bipyramid(bm, math.radians(90), 0, length * 0.55, length * 0.45, wol * length / 2, wol * length / 3, sides=5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj_from_bm(bm, name, m)

R, LS, SS = SPEC['ring'], SPEC['long_spikes'], SPEC['short_spikes']
objs = []
objs.append(ring('AZH_Ring', R['inner_r'], R['outer_r'], R['depth'], R['segments'], R['facet_jitter'], M_ICE))
# the band's dim core: a thinner ring inside the band (never touching the shell: no coplanar faces)
objs.append(ring('AZH_RingCore', R['inner_r'] + 0.07, R['outer_r'] - 0.09, R['depth'] * 0.45, 48, 0, M_CORE, chamfer=0.3))
objs.append(torus('AZH_Rim', SPEC['inner_glow_rim']['r'], SPEC['inner_glow_rim']['tube_r'], SPEC['inner_glow_rim']['segments'], 8, M_RIM))
objs.append(spikes('AZH_SpikesLong', LS, M_ICE))
objs.append(spikes('AZH_SpikesLongCore', LS, M_CORE, core=True))
objs.append(spikes('AZH_SpikesShort', SS, M_ICE))
objs.append(spikes('AZH_SpikesShortCore', SS, M_CORE, core=True))
objs.append(collars('AZH_Collars', SPEC['collar'], LS['angles_deg'], R['outer_r'], M_ICE))
for i, L in enumerate(SPEC['chips']['len']):
    objs.append(chip('AZH_Chip%d' % (i + 1), L, SPEC['chips']['w_over_len'], M_ICE))

tris = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs}
tris['_total'] = sum(tris.values())
json.dump(tris, open(os.path.join(OUT, 'tris.json'), 'w'), indent=1)
print('TRIS', tris)

bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'halo.blend'))
for o in objs: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'AbsoluteZeroHalo.glb'), use_selection=True, export_apply=True)
print('EXPORTED')
