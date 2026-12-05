# GYM ARC plate pictures v2 (6 Dec 2026) for the PLATE SHOP and the plate rack: renders of the SAME plate as in the game
# (plate_mesh.py + plate_tex.py: flat faces, square edge, GYM-ARC print, steel insert), built to the study
# GYM ARC/Research/2026-12-06 Real plates and barbells study. Lighter plates are smaller (real iron-plate sizes, squeezed so a
# 5 LB plate still reads in a tile). Studio softboxes + reflection cards = real gloss. 512 px, transparent.
#   blender --background --python plate_icons_v2.py -- <plates_dir>
import bpy, sys, os, math

argv = sys.argv[sys.argv.index("--") + 1:]
D = argv[0]
OUT = os.path.join(D, "icons")
os.makedirs(OUT, exist_ok=True)
# key: (mesh, print, colour, diameter in studs (PlateLook.Diameter), thickness, metal body)
PLATES = {
    "lb5": ("bumper", "#C9CDD3", 0.95, 0.096), "lb10": ("bumper", "#2E9E4F", 1.3, 0.12),
    "lb25": ("bumper", "#E8C21C", 1.6, 0.132), "lb45": ("bumper", "#1F5FBF", 2.3, 0.18),
    "lb75": ("bumper", "#19B3A6", 2.42, 0.18), "lb100": ("bumper", "#26272C", 2.42, 0.192),
    "tier1": ("grip", "#A9581A", 2.5, 0.18), "tier2": ("grip", "#CDD5E0", 2.58, 0.18), "tier3": ("grip", "#E8A814", 2.66, 0.18),
    "tier4": ("grip", "#93A6D2", 2.74, 0.18), "tier5": ("grip", "#A00E26", 2.82, 0.18), "tier6": ("grip", "#BFE8FA", 2.9, 0.18),
}
DMIN, DMAX = 0.95, 2.9

def lin(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c] + [1]

def render(key):
    kind, colhex, dia, thick = PLATES[key]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 96
    sc.cycles.use_denoising = True
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = 512
    sc.view_settings.view_transform = "Filmic"
    sc.view_settings.look = "High Contrast"
    fbx = "GymArcPlateGrip.fbx" if kind == "grip" else "GymArcPlate.fbx"
    bpy.ops.import_scene.fbx(filepath=os.path.join(D, "mesh", fbx))
    ob = bpy.context.selected_objects[0]
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    s = 0.55 + 0.45 * (dia - DMIN) / (DMAX - DMIN)  # tile size: squeezed real sizes
    ob.dimensions = (max(0.07, thick / dia) * s * 1.6, s, s)  # a little thicker than real so the edge reads
    bpy.context.view_layer.update()
    ob.location = (0, 0, 0)
    m = bpy.data.materials.new("P")
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    def tex(name, non_color):
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(os.path.join(D, "tex", name))
        if non_color:
            t.image.colorspace_settings.name = "Non-Color"
        return t
    c = tex(kind + "_color.png", False)
    mix = nt.nodes.new("ShaderNodeMixRGB")
    mix.inputs[1].default_value = lin(colhex)
    nt.links.new(c.outputs["Alpha"], mix.inputs[0])
    nt.links.new(c.outputs["Color"], mix.inputs[2])
    nt.links.new(mix.outputs[0], b.inputs["Base Color"])
    nt.links.new(tex(kind + "_rough.png", True).outputs[0], b.inputs["Roughness"])
    nt.links.new(tex(kind + "_metal.png", True).outputs[0], b.inputs["Metallic"])
    if "Clearcoat" in b.inputs:
        b.inputs["Clearcoat"].default_value = 0.6 if kind == "bumper" else 0.3
        b.inputs["Clearcoat Roughness"].default_value = 0.03
    ob.data.materials.clear()
    ob.data.materials.append(m)
    # camera looks at the +X (outer) face, turned ~20 degrees so the edge shows
    bpy.ops.object.camera_add()
    cam = bpy.context.object
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = 1.12
    a = math.radians(22)
    cam.location = (6 * math.cos(a), -6 * math.sin(a), 1.2)
    tgt = bpy.data.objects.new("T", None)
    sc.collection.objects.link(tgt)
    tr = cam.constraints.new("TRACK_TO")
    tr.target = tgt
    tr.track_axis = "TRACK_NEGATIVE_Z"
    tr.up_axis = "UP_Y"
    sc.camera = cam
    def area(loc, size, power, color=(1, 1, 1)):
        bpy.ops.object.light_add(type="AREA", location=loc)
        l = bpy.context.object
        l.data.shape = "RECTANGLE"
        l.data.size, l.data.size_y = size
        l.data.energy = power
        l.data.color = color
        t2 = l.constraints.new("TRACK_TO")
        t2.target = tgt
        t2.track_axis = "TRACK_NEGATIVE_Z"
        t2.up_axis = "UP_Y"
    area((4, 3, 4), (3, 3), 500, (1, 0.97, 0.92))      # warm key, top left of the viewer
    area((3, -4, 0.5), (1.2, 4), 260, (0.8, 0.88, 1))  # cool rim, right
    area((6, 0, -2), (4, 1.5), 60)                     # soft fill from below
    def card(loc, size, strength):
        bpy.ops.mesh.primitive_plane_add(size=1, location=loc)
        p = bpy.context.object
        p.scale = (size[0], size[1], 1)
        t3 = p.constraints.new("TRACK_TO")
        t3.target = tgt
        t3.track_axis = "TRACK_Z"
        t3.up_axis = "UP_Y"
        mm = bpy.data.materials.new("Card")
        mm.use_nodes = True
        n2 = mm.node_tree
        for n in list(n2.nodes):
            n2.nodes.remove(n)
        e = n2.nodes.new("ShaderNodeEmission")
        e.inputs["Strength"].default_value = strength
        o = n2.nodes.new("ShaderNodeOutputMaterial")
        n2.links.new(e.outputs[0], o.inputs[0])
        p.data.materials.append(mm)
        p.visible_camera = False
        p.visible_shadow = False
    card((5, 2.5, 3.0), (0.35, 4.0), 12)   # a long softbox strip mirrored as a crisp highlight band
    card((5, -2.5, -1.0), (0.18, 3.0), 6)
    w = bpy.data.worlds.new("W")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = (0.02, 0.022, 0.03, 1)
    sc.render.filepath = os.path.join(OUT, key + ".png")
    bpy.ops.render.render(write_still=True)

for k in (argv[1:] or list(PLATES)):
    render(k)
print("DONE", OUT)
