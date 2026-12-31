"""City Legends trees v2 (24 Dec 2026, owner: "These trees look so low quality"): the leaf SPRAYS for the shared tree atlas.

"C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --factory-startup --python tools/trees/spray_render.py -- [names]

Each sprite is a real little branch end built in 3D from scanned leaves and rendered from the side in Cycles, lit by the
sky from above: bright leaf tips on top, dark leafy gaps under every tier (that is what makes a photo of a rain tree look
deep). Leaves: Poly Haven "jacaranda_tree" leaf scan (CC0, Rico Cilliers), the same twice-feathered leaf as the rain tree
and the flame tree. Broad leaves and flame flowers are small meshes made here.
Writes build/trees/v2/spray_<name>.png (straight alpha, 2 x the atlas size). tools/trees/tree_atlas.py packs them.
  rainA rainB   rain tree sprays     rainC  the hanging, shaded kind for the crown's underside
  broad         mango / mahogany type: long simple leaves, darker
  flameA        flame tree, flowers all over its top      flameB  flowers here and there
  tip           a thin, sparse spray for the crown's outline
  broadB        a sparser broad-leaf spray
"""
import math
import os
import random
import sys

import bpy
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "build", "trees", "v2")
LEAF = os.path.join(ROOT, "imports", "trees", "src", "jacaranda_leaves_cc0.png")
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
CELL = (512, 293)
TALL = 0.98
W_M = 3.5                                   # metres across one sprite
H_M = W_M * CELL[1] / CELL[0]
# scanned leaves: (u0, v0, u1, v1) of the box (v up), stem at the left end (flip = the scan points the other way)
SCANS = [((0.160, 0.530, 0.992, 0.980), False), ((0.0, 0.303, 0.430, 0.677), False), ((0.243, 0.0, 1.0, 0.412), True)]


def srgb(c):
    return tuple(((v / 255) / 12.92 if v / 255 <= 0.04045 else ((v / 255 + 0.055) / 1.055) ** 2.4) for v in c)


class Mesh:
    def __init__(self):
        self.v, self.f, self.uv, self.col = [], [], [], []

    def grid(self, m, length, width, rect, flip, nx, droop, fold, tint):
        """a leaf: a bent strip of nx x 2 quads along +X, drooping (droop rad over its length), folded along the rib"""
        base = len(self.v)
        x = z = 0.0
        pts = []
        for i in range(nx + 1):
            pts.append((x, z))
            a = -droop * (i + 0.5) / nx
            x += math.cos(a) * length / nx
            z += math.sin(a) * length / nx
        for i, (px, pz) in enumerate(pts):
            for j in (-1, 0, 1):
                self.v.append(m @ Vector((px, j * width / 2 * math.cos(fold), pz - abs(j) * width / 2 * math.sin(fold))))
        u0, v0, u1, v1 = rect
        for i in range(nx):
            for j in range(2):
                a = base + i * 3 + j
                self.f.append((a, a + 3, a + 4, a + 1))
                q = []
                for (ii, jj) in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)):
                    t = ii / nx
                    q.append((u1 - (u1 - u0) * t if flip else u0 + (u1 - u0) * t, v0 + (v1 - v0) * jj / 2))
                self.uv.append(q)
                self.col.append(tint)

    def poly(self, pts, tint):
        base = len(self.v)
        self.v += pts
        self.f.append(tuple(range(base, base + len(pts))))
        self.uv.append([(0, 0)] * len(pts))
        self.col.append(tint)

    def to_object(self, name, mat):
        me = bpy.data.meshes.new(name)
        me.from_pydata([tuple(v) for v in self.v], [], self.f)
        uv = me.uv_layers.new(name="UVMap")
        ca = me.color_attributes.new(name="Tint", type="FLOAT_COLOR", domain="CORNER")
        uv, ca = me.uv_layers["UVMap"], me.color_attributes["Tint"]
        for p in me.polygons:
            for k, li in enumerate(p.loop_indices):
                uv.data[li].uv = self.uv[p.index][k]
                ca.data[li].color = (*self.col[p.index], 1)
            p.use_smooth = True
        me.materials.append(mat)
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def material(name, image=None, trans=0.35, rough=0.55, spec=0.25, trans_tint=(1.0, 1.15, 0.45)):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bs = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bs.inputs["Roughness"].default_value = rough
    bs.inputs["Specular"].default_value = spec
    tr = nt.nodes.new("ShaderNodeBsdfTranslucent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    mix.inputs[0].default_value = trans
    vc = nt.nodes.new("ShaderNodeAttribute")
    vc.attribute_name = "Tint"
    col = vc.outputs["Color"]
    alpha = None
    if image:
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(image, check_existing=True)
        mm = nt.nodes.new("ShaderNodeMixRGB")
        mm.blend_type = "MULTIPLY"
        mm.inputs[0].default_value = 1
        nt.links.new(t.outputs["Color"], mm.inputs[1])
        nt.links.new(col, mm.inputs[2])
        col, alpha = mm.outputs[0], t.outputs["Alpha"]
    tm = nt.nodes.new("ShaderNodeMixRGB")
    tm.blend_type = "MULTIPLY"
    tm.inputs[0].default_value = 1
    tm.inputs[2].default_value = (*trans_tint, 1)
    nt.links.new(col, tm.inputs[1])
    nt.links.new(col, bs.inputs["Base Color"])
    nt.links.new(tm.outputs[0], tr.inputs["Color"])
    nt.links.new(bs.outputs[0], mix.inputs[1])
    nt.links.new(tr.outputs[0], mix.inputs[2])
    last = mix.outputs[0]
    if alpha:
        tp = nt.nodes.new("ShaderNodeBsdfTransparent")
        m2 = nt.nodes.new("ShaderNodeMixShader")
        nt.links.new(alpha, m2.inputs[0])
        nt.links.new(tp.outputs[0], m2.inputs[1])
        nt.links.new(last, m2.inputs[2])
        last = m2.outputs[0]
    nt.links.new(last, out.inputs[0])
    return m


def rot(az, elev, roll):
    return Matrix.Rotation(az, 4, "Z") @ Matrix.Rotation(-elev, 4, "Y") @ Matrix.Rotation(roll, 4, "X")


def top_of(x, tall):
    """height of the spray's upper outline at x (-1 .. 1)"""
    return tall * (0.60 - 0.62 * abs(x) ** 2.2)


def tuft_spots(r, n, wide, tall, back, gap=0.30):
    """tuft centres over a flat-topped arch (the end of a rain tree branch), at least ~0.4 m apart in the picture"""
    spots, tries = [], 0
    while len(spots) < n and tries < 4000:
        tries += 1
        x = r.uniform(-1, 1)
        z = top_of(x, tall) - (1 - r.random() ** 0.75) * tall * 0.95 * (0.42 + 0.58 * (1 - abs(x) ** 2.2))
        y = r.uniform(-back, back)
        p = Vector((x * wide, y, z))
        if all(math.hypot(p.x - q.x, (p.z - q.z) * 1.6) > gap for q in spots):
            spots.append(p)
    return spots


def spray(name, seed):
    r = random.Random(seed)
    leaves, wood, flowers = Mesh(), Mesh(), Mesh()
    broad = name.startswith("broad")
    flame = name.startswith("flame")
    hang = name == "rainC"
    if name == "tip":
        spots = tuft_spots(r, 13, 1.20, 0.62, 0.40, 0.34)
    else:
        spots = tuft_spots(r, {"broad": 44, "broadB": 27}.get(name, 30), 1.20, TALL if name != "broadB" else 0.80, 0.50, 0.24 if broad else 0.29)
    root = Vector((r.uniform(-0.15, 0.15), 0.45, -0.55))
    for s in spots:
        near = 0.5 - 0.5 * s.y / 0.55
        # twig
        mid = root.lerp(s, 0.55) + Vector((0, 0, -0.10))
        prev = None
        for k in range(2, 7):                                 # (not down to the root: all twigs from one point read as a fan)
            t = k / 6
            q = root * (1 - t) ** 2 + mid * 2 * t * (1 - t) + s * t * t
            if prev is not None:
                d = (q - prev).normalized()
                side = d.cross(Vector((0, 1, 0))).normalized() * (0.012 * (1 - t) + 0.004)
                wood.poly([prev - side, prev + side, q + side, q - side], srgb((78, 68, 50)))
            prev = q
        if broad:
            for _ in range(30):
                az, el = r.uniform(0, 2 * math.pi), r.uniform(-0.9, 0.75)
                L, Wd = r.uniform(0.15, 0.23), r.uniform(0.048, 0.066)
                g = r.uniform(0.75, 1.2)
                young = r.random() < 0.10
                c = srgb((104 * g, 128 * g, 48 * g)) if young else srgb((78 * g, 108 * g, 40 * g))
                p = s + Vector((math.cos(az) * 0.10, math.sin(az) * 0.10, r.uniform(-0.08, 0.10)))
                m = Matrix.Translation(p) @ rot(az, el, r.uniform(-0.5, 0.5))
                pts, N = [], 7
                up, dn = [], []
                for k in range(N + 1):
                    t = k / N
                    w = Wd * math.sin(math.pi * min(1, t * 0.93 + 0.04)) ** 0.8 / 2
                    z = -0.5 * L * t * t
                    up.append((t * L, w, z - w * 0.3))
                    dn.append((t * L, -w, z - w * 0.3))
                for k in range(N):
                    leaves.poly([m @ Vector(v) for v in (dn[k], dn[k + 1], up[k + 1], up[k])], c)
        else:
            n = 11
            for k in range(n):
                az = 2 * math.pi * k / n + r.uniform(-0.3, 0.3)
                el = r.uniform(-0.05, 0.50) if not hang else r.uniform(-0.65, 0.25)
                L = r.uniform(0.40, 0.56) * (1.1 if flame else 1.0)
                rect, flip = SCANS[r.choice((0, 0, 2, 2, 1))]
                wide = L * (rect[3] - rect[1]) / (rect[2] - rect[0]) * 1.05
                g = r.uniform(0.82, 1.18)
                tone = (0.94 * g, 1.10 * g, 0.62 * g) if not flame else (0.98 * g, 1.14 * g, 0.58 * g)
                if r.random() < 0.10:
                    tone = (1.30 * g, 1.34 * g, 0.62 * g)     # a yellow-green young leaf
                m = Matrix.Translation(s + Vector((0, 0, r.uniform(-0.05, 0.07)))) @ rot(az, el, r.uniform(-0.45, 0.45))
                leaves.grid(m, L, wide, rect, flip, 6, r.uniform(0.5, 1.25), r.uniform(0.05, 0.35), tone)
        if flame:
            under = top_of(s.x / 1.20, TALL) - s.z          # 0 = on the top outline
            share = (1.0 if under < 0.34 else 0.45 if under < 0.6 else 0.12) if name == "flameA" else (0.6 if under < 0.3 and abs(s.x) < 0.85 else 0.05)
            if r.random() < share:
                for _ in range(r.randint(4, 6) if name == "flameA" else r.randint(2, 4)):
                    c0 = s + Vector((r.uniform(-0.32, 0.32), r.uniform(-0.40, 0.15), r.uniform(0.06, 0.22) if name == "flameA" else r.uniform(0.0, 0.12)))
                    for _f in range(r.randint(14, 24)):
                        a, rr = r.uniform(0, 2 * math.pi), abs(r.gauss(0, 0.10))
                        fc = c0 + Vector((math.cos(a) * rr * 1.25, math.sin(a) * rr, r.uniform(-0.04, 0.07) - rr * 0.25))
                        fm = Matrix.Translation(fc) @ rot(r.uniform(0, 6.28), r.uniform(0.2, 1.4), r.uniform(0, 6.28))
                        b = r.uniform(0.78, 1.12)
                        base = r.choice(((224, 50, 18), (232, 66, 22), (240, 96, 36), (204, 34, 18), (226, 58, 20)))
                        col = srgb(tuple(min(255, v * b) for v in base))
                        for pt in range(5):
                            pa = 2 * math.pi * pt / 5 + r.uniform(-0.2, 0.2)
                            pl, pw = r.uniform(0.034, 0.050), r.uniform(0.024, 0.034)
                            ca, sa = math.cos(pa), math.sin(pa)
                            def at(u, v, h):
                                return fm @ Vector((ca * u - sa * v, sa * u + ca * v, h))
                            flowers.poly([at(0.006, 0, 0), at(pl * 0.6, -pw / 2, 0.012), at(pl, -pw * 0.3, 0.004),
                                          at(pl, pw * 0.3, 0.004), at(pl * 0.6, pw / 2, 0.012)], col)
    return leaves, wood, flowers


def scene():
    """Cycles, the sky, the sun, the camera and the four materials (leaf, broad, wood, flower)"""
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    try:
        pr = bpy.context.preferences.addons["cycles"].preferences
        pr.compute_device_type = "OPTIX"
        pr.get_devices()
        for d in pr.devices:
            d.use = d.type != "CPU"
        sc.cycles.device = "GPU"
    except Exception as e:                    # noqa: BLE001
        print("CPU render:", e)
    sc.cycles.samples = 160
    sc.cycles.use_denoising = False
    sc.cycles.transparent_max_bounces = 48
    sc.cycles.max_bounces = 6
    sc.render.film_transparent = True
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.render.resolution_x, sc.render.resolution_y = CELL[0] * 2, CELL[1] * 2
    w = bpy.data.worlds.new("W")
    w.use_nodes = True
    nt = w.node_tree
    bg = next(n for n in nt.nodes if n.type == "BACKGROUND")
    # sky from above, dim green-brown bounce from below
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    mp = nt.nodes.new("ShaderNodeMapRange")
    mp.inputs[1].default_value, mp.inputs[2].default_value = -1, 1
    nt.links.new(tc.outputs["Generated"], sep.inputs[0])
    nt.links.new(sep.outputs["Z"], mp.inputs[0])
    nt.links.new(mp.outputs[0], ramp.inputs[0])
    nt.links.new(ramp.outputs[0], bg.inputs["Color"])
    ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[0].color = 0.35, (0.10, 0.11, 0.07, 1)
    ramp.color_ramp.elements[1].position, ramp.color_ramp.elements[1].color = 0.75, (0.90, 0.95, 1.0, 1)
    bg.inputs["Strength"].default_value = 0.85
    sc.world = w
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy = 3.4
    sun.data.angle = 0.12
    sun.data.color = (1.0, 0.96, 0.86)
    sun.rotation_euler = (math.radians(32), 0, 0)              # high, a little from the viewer's side (-Y)
    sc.collection.objects.link(sun)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = W_M
    cam.location = (0, -6, 0)
    cam.rotation_euler = (math.radians(90), 0, 0)
    sc.collection.objects.link(cam)
    sc.camera = cam
    ml = material("Leaf", LEAF, trans=0.38)
    mb = material("Broad", None, trans=0.25, rough=0.42, spec=0.4)
    mw = material("Wood", None, trans=0.0, rough=0.9, spec=0.1)
    mf = material("Flower", None, trans=0.35, rough=0.6, spec=0.2, trans_tint=(1.0, 0.6, 0.4))
    return sc, ml, mb, mw, mf


def main():
    os.makedirs(OUT, exist_ok=True)
    names = [a for a in ARGS if not a.startswith("-")] or ["rainA", "rainB", "rainC", "broad", "flameA", "flameB", "tip", "broadB"]
    seeds = {"rainA": 5, "rainB": 23, "rainC": 41, "broad": 7, "flameA": 13, "flameB": 31, "tip": 17, "broadB": 52}
    sc, ml, mb, mw, mf = scene()
    for name in names:
        for o in [o for o in bpy.data.objects if o.type == "MESH"]:
            bpy.data.objects.remove(o)
        lv, wd, fl = spray(name, seeds[name])
        lv.to_object("L", mb if name.startswith("broad") else ml)
        if wd.f:
            wd.to_object("Wd", mw)
        if fl.f:
            fl.to_object("F", mf)
        sc.render.filepath = os.path.join(OUT, "spray_%s.png" % name)
        bpy.ops.render.render(write_still=True)
        print("rendered", name, len(lv.f), len(fl.f))


if __name__ == "__main__":
    main()
