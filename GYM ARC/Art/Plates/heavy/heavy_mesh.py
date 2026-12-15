# GYM ARC heavy plates (15 Dec 2026), step 2 of 3: the mesh. A machined steel calibrated plate (diameter 1, real aspect):
# bore, a proud steel hub with a bevel and a V groove, a machined inner ring, a bevelled step down to the recessed field,
# 3 kidney GRIP CUTOUTS through the field (boolean), raised lettering on the +X face (heavy_ink.py glyphs), a raised rim lip
# with a double machined chamfer. UVs: planar along the axis (+X: 0.5 + y, 0.5 + z; -X mirrored), so walls take the colour
# at their own edge (heavy_tex.py paints by radius).
#   blender --background --python heavy_mesh.py -- [300 400 ...]
import bpy, bmesh, sys, os, math, json
from mathutils import Vector, geometry

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "mesh"); os.makedirs(OUT, exist_ok=True)
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
G = json.load(open(os.path.join(HERE, "ink", "glyphs.json")))
# in-game size: diameter (Config.PlateTiers) and thickness (PlateLook.Thickness: 0.175 x 1.05^(tier-1))
TIER = {300: 9, 400: 10, 500: 11, 750: 12, 1000: 13}
DIA = {300: 3.62, 400: 3.68, 500: 3.74, 750: 3.80, 1000: 3.88}
def thick(lb): return 0.175 * 1.05 ** (TIER[lb] - 1)

FIELD, LIP = 0.34, 0.5
LET_TOP, LET_BASE = 0.42, 0.30
SLOT_R0, SLOT_R1, SLOT_SPAN = 0.215, 0.33, math.radians(52)
SLOT_ANG = (math.radians(30), math.radians(150), math.radians(270))
PROFILE = [            # (x, r) front face, bore -> rim (round 4: the tier ring sits recessed between two rubber shoulders)
    (0.46, 0.056), (0.50, 0.064), (0.50, 0.084), (0.47, 0.094), (0.42, 0.098),   # chamfered steel sleeve
    (0.42, 0.160), (0.39, 0.169), (FIELD, 0.176),                   # hub collar face, bevelled step
    (FIELD, 0.440), (0.40, 0.446), (0.47, 0.452), (0.50, 0.458),    # field, rounded inner rubber shoulder
    (0.50, 0.462), (0.46, 0.466), (0.46, 0.484), (0.50, 0.488),     # recessed metal ring
    (0.50, 0.493), (0.47, 0.4985), (0.42, 0.5),                     # outer rubber shoulder, rounded edge
]
SEG_IN, SEG_OUT, OUTER_FROM = 24, 56, 7

def lathe(bm, prof, segs):
    rings = [[bm.verts.new((x, r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n))) for i in range(n)]
             for (x, r), n in zip(prof, segs)]
    for j in range(len(prof)):
        A, B = rings[j], rings[(j + 1) % len(prof)]
        n, m = len(A), len(B)
        if n == m:
            for i in range(n): bm.faces.new((A[i], B[i], B[(i + 1) % n], A[(i + 1) % n]))
            continue
        i = k = 0
        while i < n or k < m:
            if k >= m or (i < n and (i + 1) / n <= (k + 1) / m):
                bm.faces.new((A[i % n], B[k % m], A[(i + 1) % n])); i += 1
            else:
                bm.faces.new((A[i % n], B[k % m], B[(k + 1) % m])); k += 1

def signed_area(l): return 0.5 * sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(l, l[1:] + l[:1]))

def letters(bm, glyphs):
    for g in glyphs:
        loops = []
        for i, l in enumerate(g):
            l = [tuple(p) for p in l]
            if len(l) < 3: continue
            a = signed_area(l)
            if (i == 0 and a < 0) or (i > 0 and a > 0): l = l[::-1]
            loops.append(l)
        if not loops: continue
        tops = [[bm.verts.new((LET_TOP, y, z)) for y, z in l] for l in loops]
        bases = [[bm.verts.new((LET_BASE, y, z)) for y, z in l] for l in loops]
        flat = [v for l in tops for v in l]
        for t in geometry.tessellate_polygon([[Vector((v.co.y, v.co.z, 0)) for v in l] for l in tops]):
            f = bm.faces.new((flat[t[0]], flat[t[1]], flat[t[2]])); f.normal_update()
            if f.normal.x < 0: f.normal_flip()
        for tl, bl in zip(tops, bases):
            for i in range(len(tl)):
                j = (i + 1) % len(tl)
                bm.faces.new((bl[i], bl[j], tl[j], tl[i]))

def slot_cutter(name):
    bm = bmesh.new()
    for a0 in SLOT_ANG:
        pts, n, m = [], 14, 8
        rm, hw = (SLOT_R0 + SLOT_R1) / 2, (SLOT_R1 - SLOT_R0) / 2
        s0, s1 = a0 - SLOT_SPAN / 2, a0 + SLOT_SPAN / 2
        def cap(ae, sgn):
            c = (rm * math.cos(ae), rm * math.sin(ae)); d = (math.cos(ae), math.sin(ae)); tg = (-math.sin(ae), math.cos(ae))
            for k in range(1, m):
                t = math.pi * k / m
                pts.append((c[0] + hw * sgn * (d[0] * math.cos(t) + tg[0] * math.sin(t)), c[1] + hw * sgn * (d[1] * math.cos(t) + tg[1] * math.sin(t))))
        for k in range(n + 1):
            a = s0 + (s1 - s0) * k / n; pts.append((SLOT_R1 * math.cos(a), SLOT_R1 * math.sin(a)))
        cap(s1, 1)
        for k in range(n + 1):
            a = s1 - (s1 - s0) * k / n; pts.append((SLOT_R0 * math.cos(a), SLOT_R0 * math.sin(a)))
        cap(s0, -1)
        if signed_area(pts) < 0: pts = pts[::-1]
        top = [bm.verts.new((1.0, y, z)) for y, z in pts]
        bot = [bm.verts.new((-1.0, y, z)) for y, z in pts]
        bm.faces.new(top); bm.faces.new(bot[::-1])
        for i in range(len(pts)):
            j = (i + 1) % len(pts)
            bm.faces.new((bot[i], bot[j], top[j], top[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    return ob

def build(lb):
    d, t = DIA[lb], thick(lb)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    prof = PROFILE + [(-x, r) for x, r in reversed(PROFILE)]
    segs = [SEG_OUT if OUTER_FROM <= i < len(prof) - OUTER_FROM else SEG_IN for i in range(len(prof))]
    bm = bmesh.new(); lathe(bm, prof, segs)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-7)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    name = f"GymArcHeavy_{lb}"
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    cut = slot_cutter("cut")
    mod = ob.modifiers.new("slots", "BOOLEAN"); mod.operation = "DIFFERENCE"; mod.object = cut; mod.solver = "EXACT"
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.modifier_apply(modifier="slots")
    bpy.data.objects.remove(cut)
    bm = bmesh.new(); bm.from_mesh(me)
    n0 = len(bm.faces)
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(0.5), verts=bm.verts, edges=bm.edges)   # boolean slivers -> clean ngons
    print("plate faces", n0, "->", len(bm.faces))
    # round the grip slots' mouths only (the lathe profile already carries its own rounded edges)
    def slotwall(f):
        c = f.calc_center_median()
        return abs(f.normal.x) < 0.3 and SLOT_R0 - 0.01 < math.hypot(c.y, c.z) < SLOT_R1 + 0.01
    es = [e for e in bm.edges if len(e.link_faces) == 2 and sum(slotwall(f) for f in e.link_faces) == 1]
    bmesh.ops.bevel(bm, geom=es, offset=0.014, segments=2, profile=0.5, affect="EDGES", clamp_overlap=True)
    print("slot edges bevelled", len(es))
    letters(bm, G["glyphs"][str(lb)])
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], ngon_method="BEAUTY")
    for v in bm.verts: v.co.x *= t / d
    bm.to_mesh(me); bm.free()
    uv = me.uv_layers.new(name="UV").data
    for p in me.polygons:
        front = p.center.x >= 0 if abs(p.normal.x) < 0.6 else p.normal.x > 0
        rc = math.hypot(p.center.y, p.center.z)
        rim = abs(p.normal.x) < 0.5 and rc > 0.485
        if abs(p.normal.x) < 0.5 and SLOT_R0 - 0.02 < rc < SLOT_R1 + 0.02:   # grip-slot walls: one even field texel
            for li in p.loop_indices: uv[li].uv = (0.5, 0.79)
            p.use_smooth = True
            continue
        for li in p.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            if rim:   # the outer cylinder: one even texel of the coated outer band (no smeared projection)
                uv[li].uv = (0.5 + 0.494, 0.5)
                continue
            uv[li].uv = ((0.5 + co.y) if front else (0.5 - co.y), 0.5 + co.z)
        p.use_smooth = abs(p.normal.x) < 0.97  # walls, bevels and the rim smooth; flat faces flat
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    for o in bpy.context.scene.objects: o.select_set(o == ob)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format="GLB", use_selection=True,
                              export_yup=True, export_normals=True, export_texcoords=True, export_materials="NONE")
    print("BUILT", lb, "tris", tris, "t/d %.4f" % (t / d))

for lb in ([int(a) for a in argv] or list(DIA)):
    build(lb)
print("DONE", OUT)
