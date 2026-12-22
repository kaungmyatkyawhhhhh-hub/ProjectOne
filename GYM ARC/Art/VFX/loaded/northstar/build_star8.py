# NORTH STAR lift pieces, "LOADED" direction (22 Dec 2026). blender -b -P build_star8.py -- [render]
# Star8 = compass star, 4 long + 4 short rays, each ray split into a light and a shaded facet, on a gold trim, on a dark iron plate.
# Arc   = one broken plate arc (one end square, one end clipped at 45 deg). Chip = knurl diamond 2:1.
# Every layer is its own object at the shared origin, so Roblox can colour each one. Z up = floor normal. Star radius 1.
import bpy, bmesh, math, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, "build_spec.json")))
bpy.ops.wm.read_factory_settings(use_empty=True)
COL = {"Edge": "2A1A08", "Gold": "FFC24A", "Light": "F4FBFF", "Shade": "7CC4EE", "Core": "FFFFFF"}

def lin(h):
    return [((int(h[i:i+2], 16) / 255 + 0.055) / 1.055) ** 2.4 for i in (0, 2, 4)] + [1]
def obj(name, verts, faces, col):
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.validate()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    m = bpy.data.materials.new(name); m.use_nodes = True
    n = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    n.inputs["Base Color"].default_value = lin(COL[col]); n.inputs["Roughness"].default_value = 0.6
    me.materials.append(m); return o
def star_pts(grow):
    # outline of the 8-ray star, pushed outward by `grow`
    L, S, W = SPEC["long"], SPEC["short"], SPEC["waist"]
    out = []
    for i in range(16):
        a = math.radians(90 - i * 22.5)
        r = W + grow * 0.55 if i % 2 else (L if i % 4 == 0 else S) + grow * 1.9
        out.append((r * math.cos(a), r * math.sin(a)))
    return out
def prism(name, pts, z0, z1, inset, col):
    # bevelled plate: base outline, top outline pulled in by `inset`
    n = len(pts)
    top = [(x * (1 - inset), y * (1 - inset)) for x, y in pts]
    v = [(x, y, z0) for x, y in pts] + [(x, y, z1) for x, y in top] + [(0, 0, z1), (0, 0, z0)]
    f = [(i, (i+1) % n, n + (i+1) % n, n + i) for i in range(n)]
    f += [(n + i, n + (i+1) % n, 2*n) for i in range(n)] + [((i+1) % n, i, 2*n+1) for i in range(n)]
    return obj(name, v, f, col)

prism("Star_Edge", star_pts(SPEC["edge"]), 0, 0.05, 0.02, "Edge")
prism("Star_Gold", star_pts(SPEC["gold"]), 0.03, 0.085, 0.03, "Gold")
# faces: each ray = two facets meeting on a raised ridge; one side light, one side shaded (a real compass rose)
P, H = star_pts(0), SPEC["ridge"]
for name, side in (("Star_Light", 0), ("Star_Shade", 1)):
    v, f = [], []
    for i in range(0, 16, 2):
        tip, w = P[i], P[(i + (1 if side else -1)) % 16]
        b = len(v)
        c, t, k = (0, 0, H), (*tip, 0.09), (*w, 0.09)
        v += [c, t, k, (0, 0, 0.05), (tip[0], tip[1], 0.05), (w[0], w[1], 0.05)]
        f += [(b, b+1, b+2), (b+3, b+5, b+4), (b, b+3, b+4, b+1), (b+1, b+4, b+5, b+2), (b+2, b+5, b+3, b)]
    obj(name, v, f, "Light" if side == 0 else "Shade")
c = SPEC["core"]
core = [((c if i % 2 == 0 else c * 0.5) * math.cos(math.radians(90 - i * 45)), (c if i % 2 == 0 else c * 0.5) * math.sin(math.radians(90 - i * 45))) for i in range(8)]
prism("Star_Core", core, H * 0.6, H + 0.05, 0.25, "Core")

def arc(name, r0, r1, a0, a1, clip, z0, z1, bev, col):
    # broken plate arc; the far end is clipped at 45 degrees across the band
    N, v, f = 20, [], []
    for i in range(N + 1):
        for r, z in ((r0, z0), (r1, z0), (r1 - bev, z1), (r0 + bev, z1)):
            end = a1 - (clip * (r1 - r) / (r1 - r0) if True else 0)
            a = math.radians(a0 + (end - a0) * i / N)
            v.append((r * math.cos(a), r * math.sin(a), z))
    for i in range(N):
        for k in range(4):
            a, b = i * 4 + k, i * 4 + (k + 1) % 4
            f.append((a, b, b + 4, a + 4))
    f += [(3, 2, 1, 0), tuple(N * 4 + k for k in range(4))]
    return obj(name, v, f, col)
A = SPEC["arc"]
def arcs(name, inset, z0, z1, bev, col):
    d = math.degrees(inset / ((A["r0"] + A["r1"]) / 2))
    arc(name, A["r0"] + inset, A["r1"] - inset, A["from"] + d, A["to"] - d * 1.6, A["clip"], z0, z1, bev, col)
arcs("Arc_Edge", 0, 0, 0.06, 0.012, "Edge")
arcs("Arc_Gold", A["rim"], 0.05, 0.10, 0.02, "Gold")
arcs("Arc_Core", A["rim"] + A["groove"], 0.095, 0.115, 0.006, "Core")
g = SPEC["chip"]
prism("Chip", [(0, 1), (0.5, 0), (0, -1), (-0.5, 0)], 0, g, 0.35, "Gold")

tris = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in bpy.data.objects}
print("TRIS", tris, sum(tris.values()))
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "mesh", "northstar_lift.glb"), export_format="GLB")

# preview: chip parked aside, second arc = the first turned 180
bpy.data.objects["Chip"].location = (1.75, -1.35, 0); bpy.data.objects["Chip"].scale = (0.22, 0.22, 1)
for n in ("Arc_Edge", "Arc_Gold", "Arc_Core"):
    o = bpy.data.objects[n].copy(); o.rotation_euler = (0, 0, math.pi); bpy.context.collection.objects.link(o)
sc = bpy.context.scene
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
next(n for n in w.node_tree.nodes if n.type == "BACKGROUND").inputs[0].default_value = (1, 0, 1, 1)
next(n for n in w.node_tree.nodes if n.type == "BACKGROUND").inputs[1].default_value = 1
s = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN")); s.data.energy = 3; s.rotation_euler = (0.5, 0.35, 0); sc.collection.objects.link(s)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 4.2
sc.render.resolution_x = sc.render.resolution_y = 900; sc.view_settings.view_transform = "Standard"
for tag, loc, rot in (("top", (0, 0, 6), (0, 0, 0)), ("low", (0, -5.2, 3), (math.radians(60), 0, 0))):
    cam.location, cam.rotation_euler = loc, rot
    sc.render.filepath = os.path.join(HERE, "gate", f"render_{tag}.png"); bpy.ops.render.render(write_still=True)
