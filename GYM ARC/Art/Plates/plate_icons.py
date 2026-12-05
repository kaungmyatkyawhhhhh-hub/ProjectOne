# GYM ARC plate icons (6 Dec 2026, owner: "plates look undetailed ... just glossy plastic", "by shiny i meant reflective
# & glossy and looks premium"). Real lit renders instead of code-drawn circles: a competition bumper plate (raised outer
# band, recessed face, chrome hub collar), deep lacquer with a clear coat that mirrors studio softboxes, Cycles.
#   blender --background --python plate_icons.py -- <out_dir>
import bpy, sys, math, os

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = argv[0] if argv else os.path.join(os.path.dirname(__file__), "out")
os.makedirs(OUT, exist_ok=True)

PLATES = {
    "lb5": ("#C9CDD3", False), "lb10": ("#2E9E4F", False), "lb25": ("#E8C21C", False),
    "lb45": ("#1F5FBF", False), "lb75": ("#19B3A6", False), "lb100": ("#26272C", False),
    "tier1": ("#A9581A", True), "tier2": ("#CDD5E0", True), "tier3": ("#E8A814", True),
    "tier4": ("#93A6D2", True), "tier5": ("#A00E26", True), "tier6": ("#BFE8FA", True),
}

def hexrgb(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c] + [1]

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 96
    sc.cycles.use_denoising = True
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = 512
    sc.view_settings.view_transform = "Filmic"
    sc.view_settings.look = "High Contrast"
    return sc

def lathe(name, prof, steps=160):
    # prof: list of (r, z) going outward along the top then down the edge; revolved around Z
    import bmesh
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings = []
    for i in range(steps):
        a = 2 * math.pi * i / steps
        rings.append([bm.verts.new((r * math.cos(a), r * math.sin(a), z)) for r, z in prof])
    for i in range(steps):
        r0, r1 = rings[i], rings[(i + 1) % steps]
        for j in range(len(prof) - 1):
            bm.faces.new((r0[j], r1[j], r1[j + 1], r0[j + 1]))
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    for p in me.polygons:
        p.use_smooth = True
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.radians(40)
    return ob

def mat(name, color, metal=0.0, rough=0.2, coat=1.0, coat_rough=0.03):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = color
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if "Clearcoat" in b.inputs:
        b.inputs["Clearcoat"].default_value = coat
        b.inputs["Clearcoat Roughness"].default_value = coat_rough
    return m

def softbox(loc, rot, size, power, color=(1, 1, 1)):
    bpy.ops.object.light_add(type="AREA", location=loc, rotation=rot)
    l = bpy.context.object
    l.data.shape = "RECTANGLE"
    l.data.size, l.data.size_y = size
    l.data.energy = power
    l.data.color = color
    return l

def panel(loc, rot, size, strength):
    # an emissive card that only shows in reflections (the clear coat mirrors it as a crisp highlight)
    bpy.ops.mesh.primitive_plane_add(size=1, location=loc, rotation=rot)
    p = bpy.context.object
    p.scale = (size[0], size[1], 1)
    m = bpy.data.materials.new("Panel")
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    e = nt.nodes.new("ShaderNodeEmission")
    e.inputs["Strength"].default_value = strength
    o = nt.nodes.new("ShaderNodeOutputMaterial")
    nt.links.new(e.outputs[0], o.inputs[0])
    p.data.materials.append(m)
    p.visible_camera = False
    p.visible_shadow = False
    return p

def build(key, hexcol, grip):
    sc = reset()
    col = hexrgb(hexcol)
    # profile (r, z): a steel insert (chrome disc, bored hole, machined step) -> the rubber face -> raised outer band
    def dense(pts, n=6):
        out = [pts[0]]
        for (r0, z0), (r1, z1) in zip(pts, pts[1:]):
            for k in range(1, n + 1):
                t = k / n
                out.append((r0 + (r1 - r0) * t, z0 + (z1 - z0) * t))
        return out
    collar = lathe("Collar", [(0.09, 0.0), (0.095, 0.11), (0.11, 0.13), (0.16, 0.13), (0.17, 0.12), (0.18, 0.12),
                              (0.19, 0.115), (0.29, 0.115), (0.30, 0.105), (0.305, 0.07)])
    face = lathe("Face", dense([(0.305, 0.07), (0.33, 0.055), (0.70, 0.055), (0.74, 0.07)]))
    band = lathe("Band", [(0.74, 0.07), (0.765, 0.1), (0.79, 0.112), (0.94, 0.112), (0.97, 0.1), (0.992, 0.065),
                          (1.0, 0.0), (0.992, -0.065), (0.97, -0.1), (0.9, -0.112)])
    hole = lathe("Hole", [(0.09, 0.0), (0.09, -0.12)])
    # 6 hex bolt heads round the insert
    bolts = []
    for i in range(6):
        a = math.radians(i * 60 + 30)
        bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.028, depth=0.03,
                                            location=(0.24 * math.cos(a), 0.24 * math.sin(a), 0.13))
        b = bpy.context.object
        bev = b.modifiers.new("Bev", "BEVEL")
        bev.width = 0.006
        bev.segments = 2
        bolts.append(b)
    lacquer = mat("Lacquer", col, 0.0, 0.16, 1.0, 0.02)
    face_m = mat("FaceSatin", [c * 0.5 for c in col[:3]] + [1], 0.0, 0.32, 0.35, 0.08)
    chrome = mat("Chrome", hexrgb("#E8ECF2"), 1.0, 0.07, 0.0)
    dark = mat("Bore", hexrgb("#121317"), 0.6, 0.4, 0.0)
    if key == "lb100":  # the black plate: a smoky metallic lacquer so it still reads premium
        lacquer = mat("Lacquer", hexrgb("#17181D"), 0.3, 0.15, 1.0, 0.02)
        face_m = mat("FaceSatin", hexrgb("#0F1013"), 0.15, 0.3, 0.8, 0.05)
    if key.startswith("tier"):  # forged plates: metal, more shine the higher the tier
        lacquer = mat("Lacquer", col, 0.85, 0.12, 1.0, 0.02)
        face_m = mat("FaceSatin", [c * 0.85 for c in col[:3]] + [1], 0.75, 0.26, 0.6, 0.06)
    band.data.materials.append(lacquer)
    face.data.materials.append(face_m)
    collar.data.materials.append(chrome)
    hole.data.materials.append(dark)
    for b in bolts:
        b.data.materials.append(chrome)
    # (owner, 6 Dec) the brand round the outer band like real competition plates: "M STUDIOS" top and bottom, raised ink
    light = key in ("lb5", "tier2", "tier4", "tier6")
    ink = mat("Ink", hexrgb("#1B2233") if light else hexrgb("#F4F6FA"), 0.0, 0.35, 0.5, 0.1)
    font = None
    for fp in ("C:/Windows/Fonts/ariblk.ttf", "C:/Windows/Fonts/arialbd.ttf"):
        if os.path.exists(fp):
            font = bpy.data.fonts.load(fp)
            break
    def arc(text, top):
        R, size, gap = 0.866, 0.112, 0.0
        widths = []
        for ch in text:
            widths.append(0.045 if ch == " " else size * (0.86 if ch in "MW" else 0.66))
        total = sum(widths) + 0.004 * (len(text) - 1)
        span = total / R
        a = math.pi / 2 + span / 2 if top else -math.pi / 2 - span / 2
        for ch, w in zip(text, widths):
            step = (w + 0.004) / R
            mid = a - (w / 2) / R if top else a + (w / 2) / R
            if ch != " ":
                cu = bpy.data.curves.new("L", "FONT")
                cu.body = ch
                if font: cu.font = font
                cu.size = size
                cu.extrude = 0.006
                cu.align_x = "CENTER"
                cu.align_y = "CENTER"
                ob = bpy.data.objects.new("L", cu)
                bpy.context.scene.collection.objects.link(ob)
                ob.location = (R * math.cos(mid), R * math.sin(mid), 0.112 + 0.004)
                ob.rotation_euler = (0, 0, mid - math.pi / 2 if top else mid + math.pi / 2)
                ob.data.materials.append(ink)
            a = a - step if top else a + step
    arc("M STUDIOS", True)
    arc("M STUDIOS", False)
    if grip:
        # 3 handle slots: stadium-shaped cut-outs through the face (boolean), round the hub
        import bmesh
        cutters = []
        for i in range(3):
            a = math.radians(90 + i * 120)
            bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=0.07, depth=0.6,
                                                location=(0.52 * math.cos(a), 0.47 * math.sin(a), 0))
            c = bpy.context.object
            c.scale = (2.6, 1.0, 1.0)
            c.rotation_euler = (0, 0, a + math.pi / 2)
            cutters.append(c)
        # solidify the face so the boolean has volume, then cut
        sol = face.modifiers.new("Solid", "SOLIDIFY")
        sol.thickness = 0.09
        sol.offset = -1
        for c in cutters:
            bo = face.modifiers.new("Cut", "BOOLEAN")
            bo.object = c
            bo.operation = "DIFFERENCE"
            c.hide_render = True
            c.hide_viewport = True
        # slot walls: a dark ring inside each slot reads as depth
    # camera: nearly front-on, a slight tilt so the rim's thickness and the collar's height show
    bpy.ops.object.camera_add(location=(0.0, -2.3, 5.7))
    cam = bpy.context.object
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = 2.12
    tgt = bpy.data.objects.new("T", None)
    sc.collection.objects.link(tgt)
    tr = cam.constraints.new("TRACK_TO")
    tr.target = tgt
    tr.track_axis = "TRACK_NEGATIVE_Z"
    tr.up_axis = "UP_Y"
    sc.camera = cam
    # lights: big warm key top-left, cool rim right, soft fill; reflection cards for the clear coat
    softbox((-3, 3, 4), (math.radians(-35), math.radians(-30), 0), (3, 3), 650, (1, 0.97, 0.92))
    softbox((4, -1, 2), (math.radians(20), math.radians(60), 0), (1.5, 4), 350, (0.8, 0.88, 1))
    softbox((0, -4, 3), (math.radians(55), 0, 0), (4, 2), 60)
    panel((-1.0, 1.2, 4.2), (math.radians(-18), math.radians(-12), math.radians(38)), (4.0, 0.42), 14)
    panel((1.6, -1.4, 4.0), (math.radians(22), math.radians(20), math.radians(38)), (3.0, 0.16), 8)
    panel((0, 3.5, 2.5), (math.radians(-60), 0, 0), (6, 0.5), 6)
    w = bpy.data.worlds.new("W")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = (0.015, 0.017, 0.024, 1)
    bg.inputs["Strength"].default_value = 1.0
    sc.render.filepath = os.path.join(OUT, key + ".png")
    bpy.ops.render.render(write_still=True)

only = argv[1:] if len(argv) > 1 else list(PLATES)
for k in only:
    h, g = PLATES[k]
    build(k, h, g)
print("DONE", OUT)
