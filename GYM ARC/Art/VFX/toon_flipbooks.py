# GYM ARC toon VFX flipbooks (29 Nov). Renders 4x4 sheets (16 frames, 256 px cells -> 1024 px) on a transparent
# background, cel-shaded in white/grey so Roblox tints them per item (ParticleEmitter Color).
#   puff : a cluster of balls that swells, then breaks up (dissolve by a noise threshold), 2 tone bands + rim
#   ring : a flat faceted ring that widens and thins out (the "pop" ring under / around a burst)
# Layer idea from the oddblockstudios Blender firing VFX: puffs + rings + sparkle + chips; no spiky star flash (owner rule).
import bpy, math, os, random
from mathutils import Vector

OUT = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Assets\vfx\toon"
os.makedirs(OUT, exist_ok=True)
CELL, FR = 256, 16
EDGE = 0.62  # Layer Weight facing above this = a dark inner rim (the outer ink line is drawn in make_sheets.py)

scn = bpy.data.scenes.get("ToonVFX") or bpy.data.scenes.new("ToonVFX")
bpy.context.window.scene = scn
for o in list(scn.collection.all_objects):
    bpy.data.objects.remove(o, do_unlink=True)
for eng in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE", "BLENDER_WORKBENCH"):
    try:
        scn.render.engine = eng
        break
    except TypeError:
        pass
scn.render.film_transparent = True
scn.render.resolution_x = scn.render.resolution_y = CELL
scn.render.image_settings.file_format = "PNG"
scn.render.image_settings.color_mode = "RGBA"
scn.view_settings.view_transform = "Standard"
if scn.world is None:
    scn.world = bpy.data.worlds.new("ToonWorld")

cam_d = bpy.data.cameras.new("TCam"); cam_d.type = "ORTHO"; cam_d.ortho_scale = 3.2
cam = bpy.data.objects.new("TCam", cam_d); scn.collection.objects.link(cam)
scn.camera = cam
sun_d = bpy.data.lights.new("TSun", "SUN"); sun_d.energy = 3
sun = bpy.data.objects.new("TSun", sun_d); scn.collection.objects.link(sun)
sun.rotation_euler = (math.radians(40), math.radians(-35), 0)

def toon_mat(name):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    # cel bands from N.L (no lights needed; Shader-to-RGB rendered black here): world normal . a fixed light direction
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    dot = nt.nodes.new("ShaderNodeVectorMath"); dot.operation = "DOT_PRODUCT"
    dot.inputs[1].default_value = Vector((-0.45, -0.55, 0.7)).normalized()
    rim = nt.nodes.new("ShaderNodeMath"); rim.operation = "MULTIPLY_ADD"; rim.inputs[1].default_value = 0.5; rim.inputs[2].default_value = 0.5
    ramp = nt.nodes.new("ShaderNodeValToRGB"); ramp.color_ramp.interpolation = "CONSTANT"
    e = ramp.color_ramp.elements
    # (review r2, ChatGPT + Gemini: "soft cloudy gradient", "add an ink outline") two hard bands, no mid tone
    e[0].position = 0.0; e[0].color = (0.66, 0.66, 0.70, 1)   # shadow band (tints to the item's mid colour)
    e[1].position = 0.5; e[1].color = (1, 1, 1, 1)            # lit band
    # ink edge: where the surface turns away from the camera (Layer Weight facing), a dark band that tints to a deep
    # shade of the item colour in Roblox
    lw = nt.nodes.new("ShaderNodeLayerWeight"); lw.inputs["Blend"].default_value = 0.5
    edge = nt.nodes.new("ShaderNodeMath"); edge.operation = "GREATER_THAN"; edge.inputs[1].default_value = EDGE
    ink = nt.nodes.new("ShaderNodeMix"); ink.data_type = "RGBA"; ink.inputs["B"].default_value = (0.12, 0.11, 0.14, 1)
    # dissolve: noise vs threshold drives alpha (keyed per frame through the Value node)
    tex = nt.nodes.new("ShaderNodeTexNoise"); tex.inputs["Scale"].default_value = 3.2
    thr = nt.nodes.new("ShaderNodeValue"); thr.name = "Dissolve"; thr.outputs[0].default_value = 0.0
    cmp = nt.nodes.new("ShaderNodeMath"); cmp.operation = "GREATER_THAN"
    emi = nt.nodes.new("ShaderNodeEmission")
    tr = nt.nodes.new("ShaderNodeBsdfTransparent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    L = nt.links
    L.new(geo.outputs["Normal"], dot.inputs[0]); L.new(dot.outputs["Value"], rim.inputs[0]); L.new(rim.outputs[0], ramp.inputs[0])
    L.new(lw.outputs["Facing"], edge.inputs[0]); L.new(edge.outputs[0], ink.inputs["Factor"])
    L.new(ramp.outputs[0], ink.inputs["A"]); L.new(ink.outputs["Result"], emi.inputs[0])
    L.new(tex.outputs[0], cmp.inputs[0]); L.new(thr.outputs[0], cmp.inputs[1])
    L.new(cmp.outputs[0], mix.inputs[0]); L.new(emi.outputs[0], mix.inputs[1]); L.new(tr.outputs[0], mix.inputs[2])
    L.new(mix.outputs[0], out.inputs["Surface"])
    # mix fac 1 -> shader 2 (transparent): noise > threshold = dissolved away
    try:
        m.blend_method = "CLIP"
    except Exception:
        pass
    return m

def clear():
    for o in list(scn.collection.all_objects):
        if o.type == "MESH":
            bpy.data.objects.remove(o, do_unlink=True)

def render_sheet(name, setup):
    # frames only; make_sheets.py (system Python + PIL) packs them into the 4x4 sheet
    tmp = os.path.join(OUT, "_frames"); os.makedirs(tmp, exist_ok=True)
    for f in range(FR):
        setup(f / (FR - 1))
        scn.render.filepath = os.path.join(tmp, f"{name}_{f:02d}.png")
        bpy.ops.render.render(write_still=True, scene=scn.name)

# ---------- PUFF ----------
clear()
cam.location = (0, -10, 0); cam.rotation_euler = (math.radians(90), 0, 0)
mat = toon_mat("ToonPuff")
random.seed(4)
balls = []
for i in range(7):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1)
    b = bpy.context.active_object
    b.data.materials.append(mat)
    ang = i / 7 * math.tau + random.uniform(-0.3, 0.3)
    d = 0 if i == 0 else random.uniform(0.30, 0.65)
    b["dir"] = (math.cos(ang) * d, 0, math.sin(ang) * d * 0.8)
    b["r"] = 0.42 if i == 0 else random.uniform(0.22, 0.40)  # (review r3: "too even, stamped": lobes vary more)
    balls.append(b)
thr = mat.node_tree.nodes["Dissolve"]

def puff(t):
    grow = 1 - (1 - min(t / 0.35, 1)) ** 3          # fast swell, eased
    spread = 0.55 + 0.6 * t
    for b in balls:
        r = b["r"] * (0.35 + 0.75 * grow) * (1 + 0.25 * t)
        b.scale = (r, r, r)
        dx, dy, dz = b["dir"]
        b.location = (dx * spread * 1.4, 0, dz * spread * 1.4 + 0.25 * t)
    # dissolve starts at 45% and eats the puff by the end (noise > threshold disappears)
    thr.outputs[0].default_value = 1.0 if t < 0.45 else 1.0 - (t - 0.45) / 0.55 * 0.75

render_sheet("puff", puff)

# ---------- RING ----------
clear()
cam.location = (0, 0, 10); cam.rotation_euler = (0, 0, 0)  # top-down: in Roblox it lies flat (Orientation VelocityPerpendicular)
mat = toon_mat("ToonRing")
thr = mat.node_tree.nodes["Dissolve"]; thr.outputs[0].default_value = 1.0
bpy.ops.mesh.primitive_torus_add(major_segments=20, minor_segments=4, major_radius=1, minor_radius=0.10)
ring = bpy.context.active_object
ring.data.materials.append(mat)

def ring_f(t):
    e = 1 - (1 - t) ** 2.4
    R = 0.25 + 0.85 * e
    thick = max(0.02, 1.0 - t) * 1.0
    ring.scale = (R, R, R * thick)
    ring.data.polygons.foreach_set("use_smooth", [False] * len(ring.data.polygons))
    # minor radius thins: squash the tube with the object scale on Z + overall thinning through dissolve late on
    thr.outputs[0].default_value = 1.0 if t < 0.6 else 1.0 - (t - 0.6) / 0.4 * 0.8

render_sheet("ring", ring_f)
print("done", sorted(os.listdir(OUT)))
