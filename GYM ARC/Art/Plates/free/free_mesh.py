# GYM ARC free plates, step 2: the mesh (diameter 1). Lathe of free_spec's profile (bumper or steel), raised lettering on
# the +X face from free_ink.py, planar UVs along X (-X mirrored); the outer cylinder takes one even texel.
#   blender --background --python free_mesh.py -- [45 35 ...]
import bpy, bmesh, sys, os, math, json
from mathutils import Vector, geometry
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from free_spec import KIND, RATIO, BUMPER, BUMPER_LET, BUMPER_OUTER_FROM, STEEL, STEEL_LET, STEEL_OUTER_FROM
OUT = os.path.join(HERE, "mesh"); os.makedirs(OUT, exist_ok=True)
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
G = json.load(open(os.path.join(HERE, "ink", "glyphs.json")))
SEG_IN, SEG_OUT = 24, 64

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

def letters(bm, glyphs, base, top):
    for g in glyphs:
        loops = []
        for i, l in enumerate(g):
            l = [tuple(p) for p in l]
            if len(l) < 3: continue
            a = signed_area(l)
            if (i == 0 and a < 0) or (i > 0 and a > 0): l = l[::-1]
            loops.append(l)
        if not loops: continue
        tops = [[bm.verts.new((top, y, z)) for y, z in l] for l in loops]
        bases = [[bm.verts.new((base, y, z)) for y, z in l] for l in loops]
        flat = [v for l in tops for v in l]
        for t in geometry.tessellate_polygon([[Vector((v.co.y, v.co.z, 0)) for v in l] for l in tops]):
            f = bm.faces.new((flat[t[0]], flat[t[1]], flat[t[2]])); f.normal_update()
            if f.normal.x < 0: f.normal_flip()
        for tl, bl in zip(tops, bases):
            for i in range(len(tl)):
                j = (i + 1) % len(tl)
                bm.faces.new((bl[i], bl[j], tl[j], tl[i]))

def build(lb):
    steel = KIND[lb] == "steel"
    prof0, (lbase, ltop), of = (STEEL, STEEL_LET, STEEL_OUTER_FROM) if steel else (BUMPER, BUMPER_LET, BUMPER_OUTER_FROM)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    prof = prof0 + [(-x, r) for x, r in reversed(prof0)]
    segs = [SEG_OUT if of <= i < len(prof) - of else SEG_IN for i in range(len(prof))]
    bm = bmesh.new(); lathe(bm, prof, segs)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-7)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    letters(bm, G["glyphs"][str(lb)], lbase, ltop)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], ngon_method="BEAUTY")
    t = RATIO[lb]
    for v in bm.verts: v.co.x *= t
    name = f"GymArcFree_{lb}"
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    uv = me.uv_layers.new(name="UV").data
    for p in me.polygons:
        front = p.center.x >= 0 if abs(p.normal.x) < 0.6 else p.normal.x > 0
        rc = math.hypot(p.center.y, p.center.z)
        rim = abs(p.normal.x) < 0.5 and rc > 0.485
        for li in p.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            uv[li].uv = (0.994, 0.5) if rim else (((0.5 + co.y) if front else (0.5 - co.y)), 0.5 + co.z)
        p.use_smooth = abs(p.normal.x) < 0.97
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    for o in bpy.context.scene.objects: o.select_set(o == ob)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format="GLB", use_selection=True,
                              export_yup=True, export_normals=True, export_texcoords=True, export_materials="NONE")
    print("BUILT", lb, "tris", tris)

for lb in ([int(a) for a in argv] or list(KIND)):
    build(lb)
