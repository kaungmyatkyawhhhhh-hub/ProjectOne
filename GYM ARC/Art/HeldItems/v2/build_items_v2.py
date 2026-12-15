# GYM ARC held items v2 (16 Dec 2026). Owner: "we need to remodel our items too cuz they look bad".
# The v1 items were faceted toy tubs (Art/HeldItems). v2 = real products, smooth-shaded with hard edges kept (edge split),
# printed wrap labels (make_labels.py), ridged screw lids, glass serums with glowing liquid. Held items are worn-type
# objects (one per player): smooth, lean budget (~1-3.5k tris each).
# Contract with ItemService.buildHeld: each item = Model, bottom centre at the pivot, front toward -Z in Roblox
# (Blender -Y), part names Glass (made 0.78 see-through) and Liquid* (made Neon) for the serums and shaker.
# Objects are named "<Item>__<Piece>"; "<Item>__Org" is a tiny marker at the item origin (bottom centre).
# Headless: blender -b --factory-startup --python build_items_v2.py
import bpy, bmesh, math, os

HERE = os.path.dirname(os.path.abspath(__file__))

def hexc(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c) + (1,)

OBJS = []

def mesh_obj(name, verts, faces, color, uvs=None, smooth=True, split=35):
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.validate()
    if uvs:
        uvl = me.uv_layers.new(name="UV")
        for poly in me.polygons:
            for li, vi in zip(poly.loop_indices, poly.vertices): uvl.data[li].uv = uvs[vi]
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = smooth
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    if smooth and split:
        m = o.modifiers.new("ES", "EDGE_SPLIT"); m.split_angle = math.radians(split)
    mat = bpy.data.materials.new(name); mat.use_nodes = True
    bs = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bs.inputs["Base Color"].default_value = hexc(color); mat.diffuse_color = hexc(color)
    o.data.materials.append(mat); o["item"] = 1
    OBJS.append(o); return o

def lathe(name, prof, color, n=48, ridge=None, uvband=None):
    """prof: [(r, z)] bottom to top; r == 0 points become a single pole. ridge: (count, depth) radial lid grip on the
    points whose index is in ridge[2]. uvband: (z0, z1) gives a wrap UV (u 0.5 = front -Y)."""
    verts, faces, uvs, rings = [], [], [], []
    for k, (r, z) in enumerate(prof):
        if r <= 1e-6:
            rings.append([len(verts)]); verts.append((0, 0, z)); uvs.append((0.5, 0)); continue
        ring = []
        for i in range(n):
            th = 2 * math.pi * i / n
            rr = r
            if ridge and k in ridge[2]:
                rr = r * (1 - ridge[1] * (1 if (i // 2) % 2 else 0))
            ring.append(len(verts)); verts.append((rr * math.cos(th), rr * math.sin(th), z))
            u = ((math.degrees(th) - 90) % 360) / 360
            v = (z - uvband[0]) / (uvband[1] - uvband[0]) if uvband else 0
            uvs.append((u, v))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        if len(a) == 1 and len(b) == 1: continue
        if len(a) == 1: faces += [(a[0], b[i], b[(i + 1) % n]) for i in range(n)]
        elif len(b) == 1: faces += [(a[i], b[0], a[(i + 1) % n]) for i in range(n)]
        else: faces += [(a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]) for i in range(n)]
    return mesh_obj(name, verts, faces, color, uvs if uvband else None)

def band(name, r, z0, z1, color, n=64, t=0.004):
    """a printed label wrap: a thin closed shell; outer face carries the wrap UV (u 0.5 = front)"""
    verts, faces, uvs = [], [], []
    for (rr, z) in ((r, z0), (r, z1), (r - t, z1), (r - t, z0)):
        for i in range(n + 1):                          # n+1: a UV seam at the back
            th = 2 * math.pi * i / n + math.pi / 2       # seam at +Y (the back)
            verts.append((rr * math.cos(th), rr * math.sin(th), z))
            u = i / n
            uvs.append(((u + 0.5) % 1.0 if i < n else 0.5 + 1e-4, (z - z0) / (z1 - z0) if rr == r else 0.5))
    R = n + 1
    for ring in range(4):
        a, b = ring * R, ((ring + 1) % 4) * R
        faces += [(a + i, a + i + 1, b + i + 1, b + i) for i in range(n)]
    # fix uv at the seam so it doesn't jump: u runs 0.5 .. 1 .. 0 .. 0.5 is wrong; use plain u = i/n shifted so i = n/2 is front
    for ring in (0, 1):
        for i in range(n + 1):
            uvs[ring * R + i] = (i / n, uvs[ring * R + i][1])
    o = mesh_obj(name, verts, faces, color, uvs, smooth=True, split=60)
    return o

def boxm(name, cx, cy, cz, sx, sy, sz, color, rz=0):
    v = []
    for z in (-1, 1):
        for y in (-1, 1):
            for x in (-1, 1):
                px, py = x * sx / 2, y * sy / 2
                c, s = math.cos(rz), math.sin(rz)
                v.append((cx + px * c - py * s, cy + px * s + py * c, cz + z * sz / 2))
    f = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
    return mesh_obj(name, v, f, color, smooth=False)

def tube_path(name, pts, r0, r1, color, n=12):
    """a tapered tube along a polyline (horns, loops); closed at both ends"""
    verts, faces = [], []
    import mathutils
    m = len(pts)
    for k, p in enumerate(pts):
        P = mathutils.Vector(p)
        T = (mathutils.Vector(pts[min(k + 1, m - 1)]) - mathutils.Vector(pts[max(k - 1, 0)])).normalized()
        A = T.cross(mathutils.Vector((0, 0, 1)) if abs(T.z) < 0.9 else mathutils.Vector((1, 0, 0))).normalized()
        B = T.cross(A)
        r = r0 + (r1 - r0) * k / (m - 1)
        for i in range(n):
            th = 2 * math.pi * i / n
            verts.append(tuple(P + (A * math.cos(th) + B * math.sin(th)) * max(r, 0.002)))
    for k in range(m - 1):
        faces += [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for i in range(n)]
    faces += [tuple(range(n - 1, -1, -1)), tuple(range((m - 1) * n, m * n))]
    return mesh_obj(name, verts, faces, color, smooth=True, split=70)

def ico(name, p, r, color, sub=2):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    v = [tuple(x.co + __import__("mathutils").Vector(p)) for x in bm.verts]; f = [[x.index for x in fc.verts] for fc in bm.faces]; bm.free()
    return mesh_obj(name, v, f, color, smooth=True, split=0)

def org(item): boxm(item + "__Org", 0, 0, 0, 0.02, 0.02, 0.02, "#ff00ff")

def darker(h, k=0.6):
    h = h.lstrip("#"); return "#%02x%02x%02x" % tuple(int(int(h[i:i + 2], 16) * k) for i in (0, 2, 4))

# ------------------------------------------------------------------ the tubs
TUBS = {"Creatine": "#E8343C", "ProteinPowder": "#F0882A", "Supplements": "#36C26B", "GainsSupp": "#F5BE28",
        "StaminaSupp": "#3CC8B4", "StarterBoost": "#F6C75A", "PreWorkout": "#36C2C2", "ElitePreWorkout": "#AA50FF"}
TALL = {"PreWorkout", "ElitePreWorkout"}

def tub(item, col):
    org(item)
    if item in TALL:   # a slimmer pre-workout tub with a shoulder and a narrow screw lid
        R, top = 0.36, 0.84
        lathe(item + "__Body", [(0, 0), (0.31, 0), (0.345, 0.012), (0.36, 0.05), (0.36, 0.76), (0.35, 0.79), (0.31, 0.82),
                                 (0.30, 0.84), (0, 0.84)], "#141518", n=64)
        band(item + "__Label", 0.364, 0.10, 0.74, "#ffffff")
        lathe(item + "__Lid", [(0, 0.83), (0.31, 0.83), (0.325, 0.845), (0.325, 0.995), (0.31, 1.02), (0.25, 1.03), (0, 1.03)],
              col, n=144, ridge=(36, 0.03, {2, 3}))
        lathe(item + "__LidTop", [(0, 1.018), (0.22, 1.018), (0.22, 1.04), (0, 1.04)], darker(col, 0.7), n=48)
        lathe(item + "__Bottom", [(0, -0.002), (0.33, -0.002), (0.345, 0.012), (0.345, 0.045), (0, 0.045)], "#0e0f11", n=64)
    else:              # the standard wide tub
        lathe(item + "__Body", [(0, 0), (0.37, 0), (0.405, 0.015), (0.42, 0.06), (0.42, 0.75), (0.405, 0.77), (0.39, 0.78),
                                 (0.39, 0.80), (0, 0.80)], "#141518", n=64)
        band(item + "__Label", 0.424, 0.11, 0.71, "#ffffff")
        lidcol = "#C9A253" if item == "StarterBoost" else col
        lathe(item + "__Lid", [(0, 0.775), (0.405, 0.775), (0.43, 0.79), (0.43, 0.925), (0.415, 0.948), (0.35, 0.955), (0, 0.955)],
              lidcol, n=160, ridge=(40, 0.025, {2, 3}))
        lathe(item + "__LidTop", [(0, 0.943), (0.32, 0.943), (0.32, 0.965), (0, 0.965)], darker(lidcol, 0.72), n=48)
        lathe(item + "__Bottom", [(0, -0.002), (0.39, -0.002), (0.41, 0.015), (0.41, 0.05), (0, 0.05)], "#0e0f11", n=64)
        if item == "StarterBoost":   # a raised "2X" medallion on the lid
            lathe(item + "__Badge", [(0, 0.958), (0.17, 0.958), (0.18, 0.975), (0.15, 0.99), (0, 0.99)], "#141518", n=40)

# ------------------------------------------------------------------ the shaker (Protein Shake)
def shaker():
    it = "Shake"; org(it)
    lathe(it + "__Body", [(0, 0), (0.26, 0), (0.285, 0.02), (0.295, 0.08), (0.31, 0.80), (0, 0.80)], "#3a2a5c", n=64)
    lathe(it + "__Liquid", [(0, 0.03), (0.265, 0.03), (0.285, 0.52), (0, 0.52)], "#8E5CF0", n=48)
    band(it + "__Label", 0.307, 0.56, 0.74, "#ffffff")
    lathe(it + "__Collar", [(0, 0.79), (0.315, 0.79), (0.325, 0.80), (0.325, 0.88), (0.315, 0.89), (0, 0.89)], "#141518", n=96, ridge=(24, 0.02, {2, 3}))
    lathe(it + "__Cap", [(0, 0.885), (0.31, 0.885), (0.29, 0.95), (0.22, 0.995), (0.12, 1.01), (0, 1.01)], "#1b1c1f", n=64)
    lathe(it + "__Spout", [(0, 0.98), (0.07, 0.98), (0.07, 1.06), (0.05, 1.08), (0, 1.08)], "#8E5CF0", n=24)
    # carry loop at the back (+Y)
    pts = [(0, 0.12 + 0.13 * math.cos(a), 0.94 + 0.16 * math.sin(a)) for a in [math.pi * k / 14 for k in range(15)]]
    pts = [(0, 0.05 + 0.13 + 0.13 * math.cos(math.pi - a), 0.95 + 0.15 * math.sin(math.pi - a)) for a in [math.pi * k / 14 for k in range(15)]]
    tube_path(it + "__Loop", pts, 0.028, 0.028, "#1b1c1f")

# ------------------------------------------------------------------ coconut water: a slim aluminium bottle
def coconut():
    it = "CoconutWater"; org(it)
    lathe(it + "__Body", [(0, 0), (0.24, 0), (0.265, 0.015), (0.275, 0.06), (0.275, 0.64), (0.26, 0.72), (0.19, 0.83),
                           (0.13, 0.88), (0.125, 0.93), (0, 0.93)], "#B9BEC4", n=64)
    band(it + "__Label", 0.279, 0.08, 0.60, "#ffffff")
    lathe(it + "__Cap", [(0, 0.915), (0.14, 0.915), (0.145, 0.93), (0.145, 1.06), (0.135, 1.08), (0, 1.08)], "#3F8CFF", n=96,
          ridge=(24, 0.04, {2, 3}))

# ------------------------------------------------------------------ the three rare serums
def titan():
    it = "TitanSerum"; org(it); G = "#C9A253"
    lathe(it + "__Gold", [(0, 0), (0.34, 0), (0.36, 0.03), (0.36, 0.13), (0.33, 0.16), (0.30, 0.19), (0, 0.19)], G, n=64)
    lathe(it + "__Glass", [(0, 0.17), (0.22, 0.17), (0.27, 0.22), (0.28, 0.30), (0.28, 0.80), (0.27, 0.87), (0.22, 0.92), (0, 0.92)], "#e8f0f4", n=64)
    lathe(it + "__Liquid", [(0, 0.2), (0.235, 0.2), (0.245, 0.3), (0.245, 0.78), (0, 0.78)], "#F6C75A", n=48)
    lathe(it + "__Cap", [(0, 0.88), (0.30, 0.88), (0.33, 0.91), (0.33, 0.99), (0.28, 1.03), (0.13, 1.05), (0.11, 1.11), (0.06, 1.13), (0, 1.13)], G, n=64)
    lathe(it + "__Trim", [(0, 0.94), (0.336, 0.94), (0.336, 0.96), (0, 0.96)], "#1b1c1f", n=64)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        lathe(it + "__Bar%d" % k, [(0, 0.17), (0.022, 0.17), (0.022, 0.9), (0, 0.9)], G, n=10).location = (0.315 * math.cos(a), 0.315 * math.sin(a), 0)
    # shield emblem with a raised T, on the front of the glass
    boxm(it + "__Emblem", 0, -0.29, 0.53, 0.2, 0.03, 0.24, G)
    boxm(it + "__T", 0, -0.307, 0.59, 0.14, 0.02, 0.035, "#1b1c1f")
    boxm(it + "__T2", 0, -0.307, 0.53, 0.035, 0.02, 0.12, "#1b1c1f")

def beast():
    it = "BeastFormula"; org(it); M = "#2a2c31"
    lathe(it + "__Metal", [(0, 0), (0.40, 0), (0.42, 0.03), (0.42, 0.11), (0.36, 0.14), (0, 0.14)], M, n=64)
    for k in range(10):
        a = 2 * math.pi * k / 10 + math.pi / 10
        tube_path(it + "__Spike%d" % k, [(0.40 * math.cos(a), 0.40 * math.sin(a), 0.07), (0.53 * math.cos(a), 0.53 * math.sin(a), 0.07)], 0.045, 0.0, "#5a5d63", n=8)
    prof = [(0, 0.12)] + [(0.36 * math.sin(t), 0.45 - 0.33 * math.cos(t)) for t in [math.radians(x) for x in range(15, 160, 12)]] + [(0.15, 0.80), (0.14, 0.86), (0, 0.86)]
    lathe(it + "__Glass", prof, "#f2e8e8", n=64)
    lathe(it + "__Liquid", [(0, 0.15)] + [(0.32 * math.sin(t), 0.45 - 0.29 * math.cos(t)) for t in [math.radians(x) for x in range(15, 115, 12)]] + [(0, 0.58)], "#E8443C", n=48)
    lathe(it + "__Collar", [(0, 0.76), (0.19, 0.76), (0.22, 0.79), (0.22, 0.88), (0.19, 0.91), (0.12, 0.92), (0.12, 1.0), (0.08, 1.02), (0, 1.02)], M, n=64)
    for s in (-1, 1):   # two curved horns from the collar
        pts = [(s * (0.2 + 0.16 * math.sin(t)), 0, 0.84 + 0.26 * (1 - math.cos(t)) ** 0.8) for t in [math.radians(x) for x in range(0, 100, 10)]]
        tube_path(it + "__Horn%d" % (s + 1), pts, 0.06, 0.004, "#7a1416", n=12)
    ico(it + "__Emblem", (0, -0.225, 0.835), 0.045, "#ff3b30", sub=1)

def monster():
    it = "MonsterMix"; org(it); M = "#2f3238"
    lathe(it + "__Metal", [(0, 0), (0.37, 0), (0.40, 0.03), (0.40, 0.2), (0.37, 0.22), (0, 0.22)], M, n=64)
    lathe(it + "__Glass", [(0, 0.2), (0.35, 0.2), (0.35, 0.78), (0, 0.78)], "#e8f4e8", n=64)
    lathe(it + "__Liquid", [(0, 0.22), (0.32, 0.22), (0.32, 0.70), (0, 0.70)], "#5FD35A", n=48)
    lathe(it + "__Top", [(0, 0.76), (0.37, 0.76), (0.40, 0.78), (0.40, 0.92), (0.36, 0.95), (0, 0.95)], M, n=64)
    lathe(it + "__Accent", [(0, 0.80), (0.405, 0.80), (0.405, 0.83), (0, 0.83)], "#AA50FF", n=64)
    for k in range(4):
        a = math.radians(45 + 90 * k)
        boxm(it + "__Strap%d" % k, 0.365 * math.cos(a), 0.365 * math.sin(a), 0.49, 0.06, 0.03, 0.6, "#3a3d44", rz=a + math.pi / 2)
        for z in (0.26, 0.72):
            ico(it + "__Rivet%d_%d" % (k, int(z * 100)), (0.385 * math.cos(a), 0.385 * math.sin(a), z), 0.022, "#8e959f", sub=1)
    for k, a in enumerate((90, 210, 330)):
        x, y = 0.2 * math.cos(math.radians(a)), 0.2 * math.sin(math.radians(a))
        lathe(it + "__Pipe%d" % k, [(0, 0.94), (0.055, 0.94), (0.055, 1.04), (0, 1.04)], M, n=16).location = (x, y, 0)
        lathe(it + "__Tip%d" % k, [(0, 1.035), (0.045, 1.035), (0.045, 1.08), (0.03, 1.1), (0, 1.1)], "#AA50FF", n=16).location = (x, y, 0)


def main():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
    for k, c in TUBS.items(): tub(k, c)
    shaker(); coconut(); titan(); beast(); monster()
    # apply modifiers + transforms so the glb has final geometry
    dg = bpy.context.evaluated_depsgraph_get()
    for o in OBJS:
        if o.modifiers:
            me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); o.data = me
        o.data.transform(o.matrix_world); o.matrix_world = __import__("mathutils").Matrix.Identity(4)
    per = {}
    for o in OBJS:
        it = o.name.split("__")[0]
        per[it] = per.get(it, 0) + sum(len(p.vertices) - 2 for p in o.data.polygons)
    print("TRIS", per)
    bpy.ops.object.select_all(action="DESELECT")
    for o in OBJS: o.select_set(True)
    out = os.path.join(HERE, "HeldItems_v2.glb")
    bpy.ops.export_scene.gltf(filepath=out, use_selection=True, export_format="GLB", export_yup=True)
    print("glb", os.path.getsize(out))
    # preview: a lineup render
    sc = bpy.context.scene
    names = list(TUBS) + ["Shake", "CoconutWater", "TitanSerum", "BeastFormula", "MonsterMix"]
    for o in OBJS:
        i = names.index(o.name.split("__")[0]); o.location = ((i % 7) * 1.2, 0, -(i // 7) * 1.5)
        if o.name.endswith("__Org"): o.hide_render = True
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
    cam.data.type = "ORTHO"; cam.data.ortho_scale = 9; cam.location = (3.6, -20, 0.2); cam.rotation_euler = (math.pi / 2 - 0.05, 0, 0)
    try: sc.render.engine = "BLENDER_EEVEE_NEXT"
    except TypeError: sc.render.engine = "BLENDER_EEVEE"
    sc.world = bpy.data.worlds.new("W"); sc.world.use_nodes = True
    bg = next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (0.12, 0.12, 0.13, 1)
    L = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); L.data.energy = 3; L.rotation_euler = (0.9, 0.2, -0.5); sc.collection.objects.link(L)
    sc.render.resolution_x, sc.render.resolution_y = 1400, 760
    sc.render.filepath = os.path.join(HERE, "lineup.png"); bpy.ops.render.render(write_still=True)

main()
