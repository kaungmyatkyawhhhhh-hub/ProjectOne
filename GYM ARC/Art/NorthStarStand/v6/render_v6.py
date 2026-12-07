# Render the v6 stand pieces in the layout (front 3/4, like sheet_concept.png) with emission + EEVEE bloom,
# and orthographic single-piece renders for the IoU gate (gate/<piece>.png, white silhouette on black).
# Layout in Blender coords (stand centre at origin, front -Y, floor z = 0). Roblox: X = x, Y = z, Z = -y (+ stand origin).
import bpy, math, os, sys
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "NorthStarStand_v6.glb"))
src = {o.name: o for o in bpy.context.scene.objects if o.type == "MESH"}
for o in src.values():
    o.location = (0, 0, 0)  # the glTF importer already turns y-up back to z-up
    bpy.context.view_layer.objects.active = o
bpy.ops.object.select_all(action="DESELECT")

def mat(name, col, emit=0.0, alpha=1.0, rough=0.4, metal=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    c = tuple(int(col[i:i + 2], 16) / 255 for i in (1, 3, 5)) + (1,)
    b.inputs["Base Color"].default_value = c
    b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal
    if emit > 0:
        b.inputs["Emission"].default_value = c; b.inputs["Emission Strength"].default_value = emit
    if alpha < 1:
        b.inputs["Alpha"].default_value = alpha; m.blend_method = "BLEND"; m.shadow_method = "NONE"
    return m
M = {
    "glass": mat("glass", "#0B0F1C", rough=0.12, metal=0.3),
    "red": mat("red", "#FF1F35", emit=3), "white": mat("white", "#FFF2F2", emit=3), "green": mat("green", "#2BFF6A", emit=3),
    "bezel": mat("bezel", "#10131D", rough=0.3), "core": mat("core", "#FFF6F0", emit=4, alpha=0.9),
    "mid": mat("mid", "#FF1F35", emit=2.5, alpha=0.6), "gold": mat("gold", "#FFD36A", emit=3), "shard": mat("shard", "#FFE6E8", emit=3, alpha=0.8),
    "skin": mat("skin", "#E8B98F"), "black": mat("black", "#15151A"), "floor": mat("floor", "#2A2A30", rough=0.6), "wall": mat("wall", "#5A2E26", rough=0.9),
}
def put(name, m, loc, rot=(0, 0, 0), s=1.0):
    o = src[name].copy(); o.data = src[name].data
    bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.rotation_mode = "XYZ"; o.rotation_euler = [math.radians(a) for a in rot]; o.scale = (s, s, s)
    o.data.materials.clear(); o.material_slots and None
    o.active_material = m
    return o
def img_plane(path, loc, rot, size):
    bpy.ops.mesh.primitive_plane_add(size=size, location=loc, rotation=[math.radians(a) for a in rot])
    p = bpy.context.object
    m = bpy.data.materials.new("img"); m.use_nodes = True
    nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(path)
    nt.links.new(t.outputs["Color"], b.inputs["Base Color"]); nt.links.new(t.outputs["Color"], b.inputs["Emission"])
    b.inputs["Emission Strength"].default_value = 1.2
    p.data.materials.append(m)
    return p

LAYOUT = []  # (piece, material, loc, rot, scale)
def L(*a): LAYOUT.append(a)
L("Base", "glass", (0, 0, 0.14)); L("BaseNeon", "red", (0, 0, 0.14)); L("BaseNeonLow", "red", (0, 0, 0.14))
L("Deck", "glass", (0, 0.9, 0.39)); L("DeckNeon", "white", (0, 0.9, 0.39))
L("Ring", "red", (0, 0.9, 0.53));
for i in range(8):
    a = 2 * math.pi * i / 8
    L("RingStar", "gold", (2.4 * math.cos(a), 0.9 + 2.4 * math.sin(a), 0.56), (90, 0, 0), 1.0)
for side in (-1, 1):
    yaw = -side * 18
    L("BoardBezel", "bezel", (side * 4.3, -1.0, 4.4), (0, 0, yaw), 0.9)
    L("BoardNeon", "red", (side * 4.3, -1.0, 4.4), (0, 0, yaw), 0.9)
    L("BoardNeonIn", "white", (side * 4.3, -1.0, 4.4), (0, 0, yaw), 0.9)
    L("SwirlMid", "mid", (side * 1.75, 2.6, 5.4), (0, side * 20, 0), 1.0)
    L("SwirlCore", "core", (side * 1.75, 2.6, 5.4), (0, side * 20, 0), 1.0)
    L("SwirlStar", "gold", (side * 1.75, 2.55, 5.4), (0, 0, 0), 0.8)
L("StatsBezel", "bezel", (2.5, -3.1, 2.5), (0, 0, -12), 0.8); L("StatsNeon", "white", (2.5, -3.1, 2.5), (0, 0, -12), 0.8)
L("BuyBody", "glass", (-2.0, -3.4, 0.28)); L("BuyNeon", "green", (-2.0, -3.4, 0.28))
L("Shard", "shard", (-3.6, 1.6, 8.0), (0, 18, 0)); L("Shard", "shard", (3.8, 1.4, 8.3), (0, -15, 0)); L("Shard", "shard", (5.6, 0.0, 6.8), (0, 25, 0))

def build_scene():
    for piece, m, loc, *rest in LAYOUT:
        rot = rest[0] if rest else (0, 0, 0); s = rest[1] if len(rest) > 1 else 1.0
        put(piece, M[m], loc, rot, s)
    # board art (full bleed inside the frame)
    for side, path in ((-1, os.path.join(HERE, "ref", "icon_137712089409151.png")), (1, os.path.join(HERE, "liftvfx_art.png"))):
        yaw = -side * 18
        p = img_plane(path, (side * 4.3, -1.0, 4.4), (90, 0, yaw), 3.25)
        p.location += Vector((math.sin(math.radians(yaw)) * 0.13, -math.cos(math.radians(yaw)) * 0.13, 0))
    # stand-in mannequin, floor, wall
    for nm, sz, loc, m in (("torso", (1.9, 1.0, 2.0), (0, 0.9, 3.55), "black"), ("head", (1.0, 1.0, 1.0), (0, 0.9, 5.1), "skin"),
                           ("legs", (1.9, 1.0, 2.0), (0, 0.9, 1.55), "black"), ("armL", (0.95, 1.0, 2.0), (-1.45, 0.9, 3.55), "skin"),
                           ("armR", (0.95, 1.0, 2.0), (1.45, 0.9, 3.55), "skin")):
        bpy.ops.mesh.primitive_cube_add(location=loc); o = bpy.context.object; o.scale = (sz[0] / 2, sz[1] / 2, sz[2] / 2); o.data.materials.append(M[m])
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, 0)); bpy.context.object.data.materials.append(M["floor"])
    bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 4.6, 0), rotation=(math.radians(90), 0, 0)); bpy.context.object.data.materials.append(M["wall"])

sc = bpy.context.scene
try: sc.render.engine = "BLENDER_EEVEE"
except TypeError as e: print(e)
sc.eevee.use_bloom = True; sc.eevee.bloom_intensity = 0.035; sc.eevee.bloom_radius = 4; sc.eevee.bloom_threshold = 1.2
sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y = 1536, 1024
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.03, 0.03, 0.04, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.6
bpy.ops.object.light_add(type="AREA", location=(0, -8, 12)); bpy.context.object.data.energy = 1500; bpy.context.object.data.size = 10
build_scene()
for o in src.values(): o.hide_render = True
cam = bpy.data.cameras.new("c"); co = bpy.data.objects.new("c", cam); sc.collection.objects.link(co); sc.camera = co
cam.lens = 30
co.location = (3.0, -17.5, 6.2)
d = Vector((0, 0, 4.4)) - co.location
co.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
import sys as _s
if "--dbg" in _s.argv:
    for o in bpy.context.scene.objects:
        if o.name.startswith(("Swirl",)): o.hide_render = True
    co.location = (-4.3, -9, 4.4); d = Vector((-4.3, 0, 4.4)) - co.location; co.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    sc.render.resolution_x, sc.render.resolution_y = 600, 600
    sc.render.filepath = os.path.join(HERE, "dbg.png"); bpy.ops.render.render(write_still=True); raise SystemExit
sc.render.filepath = os.path.join(HERE, "look_v6.png")
bpy.ops.render.render(write_still=True)
print("rendered look_v6.png")
