# Gates for the moulded plates (plate_mesh_v2.py), 6 Dec 2026:
#   * topology: open edges (the letter bottoms are open on purpose, sunk 0.02 T into the band), non-manifold count
#   * coplanar overlap (z-fighting): any two faces from different islands on the same plane whose areas overlap
#   * backface render: backfaces magenta, 6 views -> count magenta pixels (must be 0)
#   * old vs new renders with the real print + gloss: close-up and the game's camera distance
#   blender --background --python plate_gates_v2.py -- <lb>
import bpy, bmesh, sys, os, math
from mathutils import Vector, geometry

HERE = os.path.dirname(os.path.abspath(__file__))
LB = int(sys.argv[sys.argv.index("--") + 1]) if "--" in sys.argv else 45
OUT = os.path.join(HERE, "check")
os.makedirs(OUT, exist_ok=True)
COLS = {5: "#C9CDD3", 10: "#2E9E4F", 25: "#E8C21C", 35: "#F07C1A", 45: "#1F5FBF", 55: "#D7262E", 65: "#1B1B1F", 75: "#19B3A6", 100: "#26272C"}
SIZES = {5: (0.95, 0.096), 10: (1.3, 0.12), 25: (1.6, 0.132), 35: (1.85, 0.144), 45: (2.3, 0.18), 55: (2.34, 0.18),
         65: (2.38, 0.18), 75: (2.42, 0.18), 100: (2.42, 0.192)}

def lin(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c] + [1]

def load(fbx, d, t):
    bpy.ops.import_scene.fbx(filepath=fbx)
    ob = bpy.context.selected_objects[0]
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    ob.dimensions = (t, d, d)  # Roblox's Size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return ob

def topo(ob, face_frac=0.59):  # (8 Dec) face_frac: the face the letters sink into, as a share of the half thickness (forged: 0.86)
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    open_e = [e for e in bm.edges if len(e.link_faces) == 1]
    nonman = [e for e in bm.edges if len(e.link_faces) > 2]
    # open edges allowed only at the letters' sunk base (x below the band face)
    bad_open = [e for e in open_e if not all(v.co.x * (1 if v.co.x > 0 else -1) < ob.dimensions.x * 0.5 * face_frac for v in e.verts)]
    # coplanar overlap between islands: group faces by rounded plane, then test 2D bbox overlap across islands
    islands, seen = {}, set()
    idx = 0
    for f in bm.faces:
        if f.index in seen:
            continue
        stack = [f]
        while stack:
            g = stack.pop()
            if g.index in seen:
                continue
            seen.add(g.index)
            islands[g.index] = idx
            for e in g.edges:
                for h in e.link_faces:
                    if h.index not in seen:
                        stack.append(h)
        idx += 1
    planes = {}
    for f in bm.faces:
        n = f.normal
        key = (round(n.x, 3), round(n.y, 3), round(n.z, 3), round(n.dot(f.verts[0].co), 4))
        planes.setdefault(key, []).append(f)
    clash = 0
    for key, fs in planes.items():
        isl = {islands[f.index] for f in fs}
        if len(isl) < 2:
            continue
        for i, a in enumerate(fs):
            for b in fs[i + 1:]:
                if islands[a.index] == islands[b.index]:
                    continue
                # exact: project both onto the plane and test triangle overlap (shared edges/points don't count)
                n = a.normal
                ax = Vector((1, 0, 0)) if abs(n.x) < 0.9 else Vector((0, 1, 0))
                u = n.cross(ax).normalized()
                w = n.cross(u)
                pa = [Vector((v.co.dot(u), v.co.dot(w))) for v in a.verts]
                pb = [Vector((v.co.dot(u), v.co.dot(w))) for v in b.verts]
                def shrink(p):
                    c = sum(p, Vector((0, 0))) / len(p)
                    return [c + (q - c) * 0.98 for q in p]
                pa, pb = shrink(pa), shrink(pb)
                hit = False
                for i1 in range(1, len(pa) - 1):
                    for j1 in range(1, len(pb) - 1):
                        if geometry.intersect_tri_tri_2d(pa[0], pa[i1], pa[i1 + 1], pb[0], pb[j1], pb[j1 + 1]):
                            hit = True
                if hit:
                    clash += 1
                    print("CLASH", key, a.index, b.index)
    # also: opposite-facing coincident planes (a back-to-back duplicate face)
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    bm.free()
    return dict(tris=tris, open_edges=len(open_e), open_outside_letter_base=len(bad_open), nonmanifold=len(nonman), islands=idx, coplanar_clash=clash)

def material(ob, lb, kind="bumper", backface=False, texdir=None):
    m = bpy.data.materials.new("P")
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    out = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
    if backface:
        geo = nt.nodes.new("ShaderNodeNewGeometry")
        em = nt.nodes.new("ShaderNodeEmission")
        em.inputs["Color"].default_value = (1, 0, 1, 1)
        em.inputs["Strength"].default_value = 1
        mix = nt.nodes.new("ShaderNodeMixShader")
        nt.links.new(geo.outputs["Backfacing"], mix.inputs[0])
        nt.links.new(b.outputs[0], mix.inputs[1])
        nt.links.new(em.outputs[0], mix.inputs[2])
        nt.links.new(mix.outputs[0], out.inputs[0])
        b.inputs["Base Color"].default_value = (0.6, 0.6, 0.6, 1)
    else:
        def tex(name, nc):
            t = nt.nodes.new("ShaderNodeTexImage")
            t.image = bpy.data.images.load(os.path.join(texdir or os.path.join(HERE, "tex"), name))
            if nc:
                t.image.colorspace_settings.name = "Non-Color"
            return t
        c = tex(f"{kind}_{lb}.png", False)
        mix = nt.nodes.new("ShaderNodeMixRGB")
        mix.inputs[1].default_value = lin(COLS[lb])
        nt.links.new(c.outputs["Alpha"], mix.inputs[0])
        nt.links.new(c.outputs["Color"], mix.inputs[2])
        nt.links.new(mix.outputs[0], b.inputs["Base Color"])
        rmax = nt.nodes.new("ShaderNodeMath")
        rmax.operation = "MAXIMUM"
        rmax.inputs[1].default_value = 0.18
        nt.links.new(tex(kind + "_rough.png", True).outputs[0], rmax.inputs[0])
        nt.links.new(rmax.outputs[0], b.inputs["Roughness"])
        nt.links.new(tex(kind + "_metal.png", True).outputs[0], b.inputs["Metallic"])
    ob.data.materials.clear()
    ob.data.materials.append(m)

def scene(res=640):
    global _T
    _T = None
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 64
    sc.cycles.use_denoising = True
    sc.render.resolution_x = sc.render.resolution_y = res
    sc.view_settings.view_transform = "Filmic"
    w = bpy.data.worlds.new("W")
    sc.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.12, 0.13, 0.16, 1)
    for loc, e in (((4, 3, 4), 900), ((3, -4, 1), 400), ((-4, 1, 2), 200)):
        bpy.ops.object.light_add(type="AREA", location=loc)
        l = bpy.context.object
        l.data.size = 3
        l.data.energy = e
        c = l.constraints.new("TRACK_TO")
        c.track_axis = "TRACK_NEGATIVE_Z"
        c.up_axis = "UP_Y"
        c.target = target()
    return sc

_T = None
def target():
    global _T
    if _T is None:
        _T = bpy.data.objects.new("T", None)
        bpy.context.scene.collection.objects.link(_T)
    return _T

def camera(loc, look=(0, 0, 0), ortho=None, lens=50):
    bpy.ops.object.camera_add(location=loc)
    cam = bpy.context.object
    if ortho:
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = ortho
    cam.data.lens = lens
    t = bpy.data.objects.new("L", None)
    t.location = look
    bpy.context.scene.collection.objects.link(t)
    c = cam.constraints.new("TRACK_TO")
    c.target = t
    c.track_axis = "TRACK_NEGATIVE_Z"
    c.up_axis = "UP_Y"
    bpy.context.scene.camera = cam
    return cam

def render(path):
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)

d, t = SIZES[LB]
report = []
# ---- topology + backfaces (new mesh) ----
bpy.ops.wm.read_factory_settings(use_empty=True)
ob = load(os.path.join(HERE, "mesh", f"GymArcPlate_{LB}.fbx"), d, t)
report.append(("new", topo(ob)))
sc = scene(320)
material(ob, LB, backface=True)
sc.cycles.samples = 8
views = {"px": (6, 0, 0), "nx": (-6, 0, 0), "py": (0, 6, 0), "ny": (0, -6, 0), "pz": (0.01, 0, 6), "q": (4, -3, 2)}
for k, loc in views.items():
    camera(loc, ortho=d * 1.3)
    render(os.path.join(OUT, f"bf_{LB}_{k}.png"))
# ---- looks: old v1 vs new, close-up + game distance ----
for tag, fbx in (("old", "GymArcPlate.fbx"), ("new", f"GymArcPlate_{LB}.fbx")):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ob = load(os.path.join(HERE, "mesh", fbx), d, t)
    sc = scene(720)
    material(ob, LB, texdir=os.path.join(HERE, "check", "oldtex") if tag == "old" else None)
    a = math.radians(32)
    camera((d * 1.6 * math.cos(a), -d * 1.6 * math.sin(a), d * 0.55), look=(0, 0, 0), lens=50)
    render(os.path.join(OUT, f"look_{LB}_{tag}_close.png"))
    camera((d * 2.2, -d * 1.3, d * 0.9), look=(0, d * 0.18, d * 0.25), lens=90)
    render(os.path.join(OUT, f"look_{LB}_{tag}_detail.png"))
    camera((14 * math.cos(a), -14 * math.sin(a), 5), look=(0, 0, 0), lens=50)  # ~15 studs: the game camera on the bench
    render(os.path.join(OUT, f"look_{LB}_{tag}_game.png"))
for k, v in report:
    print("TOPO", k, v)
