# Blender 3.6 headless: claws v3 (North Star) from claws_v3/sheet/regions_v3.json (side view = the contract).
# One claw, root at the origin, pointing +X (glb X), up = glb +Y, thickness on glb Z. Px -> studs: 1080 px claw = 4.5 studs.
# Objects (Roblox MeshPart names; the suffix is the look key in NorthStarBig):
#   NSC_Spine_crimson (matte), NSC_Ring_gold, NSC_Mount_dkgold, NSC_Blade_gold (Neon, wedge section, needle tip),
#   NSC_Core_white (Neon stripe on the cutting edge, both faces), NSC_Rim_rim (dark-gold back rim, both faces),
#   (the white hairline edge = a Roblox Highlight outline at runtime, 0 tris; an inverted-hull shell cost 312 tris)
#   Core / rim stripes have no side walls (they sit 2.5 px proud of the blade faces; only their faces show).
import bpy, bmesh, json, os, math, sys
from mathutils import Vector, geometry
HERE = os.path.dirname(os.path.abspath(__file__))
R = json.load(open(os.path.join(HERE, "sheet", "regions_v3.json")))
S = 4.5 / 1080.0
ROOT = (165.0, 225.0)  # root-plate centre (px)
def uv(p): return ((p[0] - ROOT[0]) * S, -(p[1] - ROOT[1]) * S)

J = json.load(open(os.path.join(HERE, "sheet", "claw_loops.json")))
LOOPS = J["loops"]

def signed_area(L): return sum(L[i][0]*L[(i+1)%len(L)][1]-L[(i+1)%len(L)][0]*L[i][1] for i in range(len(L)))/2

def prism(name, loop, flip=False, walls=True):
    if signed_area(loop) > 0: loop = loop[::-1]   # px y is down: make it CCW in (u, v)
    pts = [uv(p) for p in loop]; T = [p[2] * S for p in loop]
    bm = bmesh.new()
    F = [bm.verts.new((u, -t/2, v)) for (u, v), t in zip(pts, T)]
    B = [bm.verts.new((u, t/2, v)) for (u, v), t in zip(pts, T)]
    tris = geometry.tessellate_polygon([[Vector((u, v, 0)) for u, v in pts]])
    for a, b, c in tris:
        pa, pb, pc = Vector((*pts[a], 0)), Vector((*pts[b], 0)), Vector((*pts[c], 0))
        if ((pb-pa).cross(pc-pa)).z < 0: b, c = c, b
        bm.faces.new((F[a], F[c], F[b]))   # front faces -Y
        bm.faces.new((B[a], B[b], B[c]))   # back faces +Y
    n = len(pts)
    for i in (range(n) if walls else []):
        j = (i + 1) % n
        bm.faces.new((F[i], F[j], B[j], B[i]))
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    if flip:
        for f in bm.faces: f.normal_flip()
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for poly in me.polygons: poly.use_smooth = False
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    return ob, len(me.polygons)

bpy.ops.wm.read_factory_settings(use_empty=True)
rep = {}
def tube_obj(name, cl, sides=6, rot0=30):
    # faceted hex tube along a polyline in the side plane (u, v); section plane = (in-plane normal, thickness Y)
    bm = bmesh.new(); rings = []
    P = [Vector((*uv(c[:2]), 0)) for c in cl]
    for i, c in enumerate(cl):
        a = P[max(i - 1, 0)]; b = P[min(i + 1, len(P) - 1)]
        d = (b - a).normalized(); n = Vector((-d.y, d.x, 0))
        r = c[2] * S
        ring = []
        for k in range(sides):
            t = math.radians(rot0 + k * 360 / sides)
            q = P[i] + n * (math.cos(t) * r)
            ring.append(bm.verts.new((q.x, math.sin(t) * r, q.y)))
        rings.append(ring)
    for i in range(len(rings) - 1):
        A, B = rings[i], rings[i + 1]
        for k in range(sides):
            bm.faces.new((A[k], A[(k + 1) % sides], B[(k + 1) % sides], B[k]))
    if name.endswith("collar"):
        bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    bmesh.ops.triangulate(bm, faces=bm.faces[:]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob); return ob
for name, loop in LOOPS.items():
    ob, n = prism(name, loop, walls=name not in ("NSC_Core_white", "NSC_Rim_rim"))
tube_obj("NSC_Tube_crimson", J["tube"], rot0=0)
for i, r in enumerate(J["rings"]):
    a = r["at"]; d = Vector(r["dir"]).normalized() if Vector(r["dir"]).length > 0 else Vector((1, 0))
    h = r["len"] / 2
    tube_obj(f"NSC_Ring{i}_collar", [[a[0] - d.x * h, a[1] - d.y * h, r["r"]], [a[0] + d.x * h, a[1] + d.y * h, r["r"]]], rot0=0)
def join(prefix_list, final):
    obs = [o for o in bpy.data.objects if any(o.name.startswith(p) for p in prefix_list)]
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); obs[0].name = final; obs[0].data.name = final
join(["NSC_Plate", "NSC_Spike", "NSC_Tube"], "NSC_Spine_crimson")
join(["NSC_Ring"], "NSC_Ring_gold")
out = os.path.join(HERE, "mesh", "NorthStarClaw.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=False, export_apply=True)
info = {}
for o in bpy.data.objects:
    xs = [v.co.x for v in o.data.vertices]; ys = [v.co.y for v in o.data.vertices]; zs = [v.co.z for v in o.data.vertices]
    info[o.name] = {"tris": len(o.data.polygons), "c": [(min(xs)+max(xs))/2, (min(zs)+max(zs))/2, -(min(ys)+max(ys))/2],
                    "size": [max(xs)-min(xs), max(zs)-min(zs), max(ys)-min(ys)]}
json.dump(info, open(os.path.join(HERE, "gate", "build_report.json"), "w"), indent=1)
print("TRIS", {k: v["tris"] for k, v in info.items()}, "total", sum(v["tris"] for v in info.values()))
