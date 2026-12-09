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
# (6 Dec v3) + the weight: each picture uses that weight's own print (tex/<kind>_<weight>.png: camo, GYM-ARC, the weight)
PLATES = {
    "lb5": ("bumper", "#C9CDD3", 0.95, 0.096, 5), "lb10": ("bumper", "#2E9E4F", 1.3, 0.12, 10),
    "lb25": ("bumper", "#E8C21C", 1.6, 0.132, 25), "lb45": ("bumper", "#1F5FBF", 2.3, 0.18, 45),
    "lb75": ("bumper", "#19B3A6", 2.42, 0.18, 75), "lb100": ("bumper", "#26272C", 2.42, 0.192, 100),
    # (7 Dec, owner: 5-45 approved, 100+ "ugly") the forged plates are the moulded family now (plate_mesh_v2.py "f<lb>",
    # tex/forged_<lb>.png): solid rich colours, metal-flake finish, thicker each tier
    # (10 Dec, owner: same design as 5-45, premium colours + reflection) kind "premium": GymArcPremium_<lb> + tex/premium_<lb>.png
    "tier1": ("premium", "#C2501A", 2.5, 0.192, 100), "tier2": ("premium", "#C9D0DA", 2.58, 0.1992, 120), "tier3": ("premium", "#E8A80F", 2.66, 0.2064, 140),
    "tier4": ("premium", "#1F55D6", 2.74, 0.2136, 160), "tier5": ("premium", "#C8102E", 2.82, 0.2208, 180), "tier6": ("premium", "#0FA3E0", 2.9, 0.228, 200),
    "tier7": ("premium", "#6A2FE0", 2.98, 0.2352, 220), "tier8": ("premium", "#5A7A22", 3.06, 0.2424, 240),
}
DMIN, DMAX = 0.95, 3.06

def lin(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c] + [1]

def render(key):
    kind, colhex, dia, thick, weight = PLATES[key]
    thick *= 1.05  # (8 Dec) the x1.05 plates
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 96
    sc.cycles.use_denoising = True
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = 1024  # (7 Dec, owner "blurry": render 2x, shrink to 512 below)
    sc.view_settings.view_transform = "Filmic"
    sc.view_settings.look = "High Contrast"
    # (6 Dec v4) the bumpers are the moulded per-weight meshes (plate_mesh_v2.py: raised letters, lip, boss), built at real aspect
    fbx = "GymArcPlateGrip.fbx" if kind == "grip" else (f"GymArcForged_{weight}.fbx" if kind == "forged" else (f"GymArcPremium_{weight}.fbx" if kind == "premium" else f"GymArcPlate_{weight}.fbx"))
    bpy.ops.import_scene.fbx(filepath=os.path.join(D, "mesh", fbx))
    ob = bpy.context.selected_objects[0]
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    s = 0.66 + 0.34 * (dia - DMIN) / (DMAX - DMIN)  # (v3: small plates bigger, so their print reads in a tile)  # tile size: squeezed real sizes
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
    c = tex(f"{kind}_{weight}.png", False)
    mix = nt.nodes.new("ShaderNodeMixRGB")
    mix.inputs[1].default_value = lin(colhex)
    nt.links.new(c.outputs["Alpha"], mix.inputs[0])
    nt.links.new(c.outputs["Color"], mix.inputs[2])
    nt.links.new(mix.outputs[0], b.inputs["Base Color"])
    rmax = nt.nodes.new("ShaderNodeMath")
    rmax.operation = "MAXIMUM"
    rmax.inputs[1].default_value = 0.12 if kind == "premium" else 0.2  # (10 Dec) premium shows a crisper reflection; (v3) a softer sheen for the small UI picture
    nt.links.new(tex(kind + "_rough.png", True).outputs[0], rmax.inputs[0])
    nt.links.new(rmax.outputs[0], b.inputs["Roughness"])
    nt.links.new(tex(kind + "_metal.png", True).outputs[0], b.inputs["Metallic"])
    if "Clearcoat" in b.inputs:
        b.inputs["Clearcoat"].default_value = 0.6 if kind in ("bumper", "premium") else 0.0  # (8 Dec) forged = matte rubber; (10 Dec) premium = polished
        b.inputs["Clearcoat Roughness"].default_value = 0.03
    ob.data.materials.clear()
    ob.data.materials.append(m)
    # camera looks at the +X (outer) face, turned ~20 degrees so the edge shows
    bpy.ops.object.camera_add()
    cam = bpy.context.object
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = 1.12
    a = math.radians(16)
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
    # (v3) no hard reflection cards: on the mirror-gloss v3 paint they showed as a sharp bright wedge across the plate.
    # A soft grey studio world gives an even sheen instead (and the roughness floor below softens it)
    w = bpy.data.worlds.new("W")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = (0.16, 0.17, 0.2, 1)
    bg.inputs["Strength"].default_value = 1.0
    sc.render.filepath = os.path.join(OUT, key + ".png")
    bpy.ops.render.render(write_still=True)

for k in (argv[1:] or list(PLATES)):
    render(k)
# (7 Dec) 2x supersample: 1024 render -> 512 Lanczos (crisp flecks / letters in a 104 px tile)
import subprocess
SHRINK = """import sys
from PIL import Image
for f in sys.argv[1:]:
    im = Image.open(f)
    if im.size[0] > 512: im.resize((512, 512), Image.LANCZOS).save(f)
"""
subprocess.run(["python", "-c", SHRINK, *[os.path.join(OUT, k + ".png") for k in (argv[1:] or list(PLATES))]])
print("DONE", OUT)
