# GYM ARC Coach Dex shop v5 (16 Dec 2026). Owner: "redesign coach dex shop to match our new style" + "take reference
# from powerlifters shop" (refs: GYM ARC/Progress/refs_2026-12-15_powerlifters/47.png, 40.webp, 39.webp).
# Powerlifters shop read: open counter, pale stone top, black steel frame, chain-link mesh front, orange glow strip at
# the floor, black open metal shelving, black steel canopy frame with small spot lamps. No awning, no wood.
# Same frame and stock positions as build_dexshop.py (v4 shell) so the Studio Stock still sits on the shelves:
# 1 unit = 1 stud, X across, -Y = customer side, Z up. One mesh per material. AlignRef = the old v4 "Wood" mesh bbox
# (used in Studio to place the new pieces exactly where the old ones were).
# Headless: blender -b --factory-startup --python build_dexshop_v5.py
import bpy, bmesh, math, os

HERE = os.path.dirname(os.path.abspath(__file__))

def hexc(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c) + (1,)

COL = {"Carbon": "1b1c1f", "Steel": "2c2e33", "Wire": "4a4d53", "Stone": "d4cfc7", "Ember": "ff7a1a",
       "Glow": "ffe2b8", "FridgeGlow": "d8f2ff", "Board": "17181b", "Slat": "232428", "Lamp": "121315",
       "Card": "c99a5c", "CardTop": "b3844a", "Tape": "e9dcb4"}
COL = {k: hexc(v) for k, v in COL.items()}

class Acc:
    def __init__(s): s.v, s.f = [], []
    def add(s, verts, faces):
        o = len(s.v); s.v += [tuple(v) for v in verts]; s.f += [tuple(i + o for i in fc) for fc in faces]
A = {k: Acc() for k in COL}

def box(c, x0, x1, y0, y1, z0, z1):
    x0, x1 = min(x0, x1), max(x0, x1); y0, y1 = min(y0, y1), max(y0, y1); z0, z1 = min(z0, z1), max(z0, z1)
    v = [(x, y, z) for z in (z0, z1) for y in (y0, y1) for x in (x0, x1)]
    A[c].add(v, [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)])

def cyl(c, cx, cy, z0, z1, r, n=12):
    v = [(cx + r * math.cos(2 * math.pi * i / n), cy + r * math.sin(2 * math.pi * i / n), z) for z in (z0, z1) for i in range(n)]
    A[c].add(v, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))])

def strip(c, p0, p1, y, t, d):
    """a thin wire between two (x, z) points in the plane y; t = width, d = depth (toward -y)"""
    (x0, z0), (x1, z1) = p0, p1
    L = math.hypot(x1 - x0, z1 - z0); nx, nz = -(z1 - z0) / L * t / 2, (x1 - x0) / L * t / 2
    q = [(x0 + nx, z0 + nz), (x1 + nx, z1 + nz), (x1 - nx, z1 - nz), (x0 - nx, z0 - nz)]
    v = [(a, y, b) for a, b in q] + [(a, y - d, b) for a, b in q]
    A[c].add(v, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])

def clip(x0, x1, z0, z1, px, pz, dx, dz):
    """clip the line p + s*d to the rectangle, return the two end points or None"""
    lo, hi = -1e9, 1e9
    for p, d, a, b in ((px, dx, x0, x1), (pz, dz, z0, z1)):
        if abs(d) < 1e-9:
            if p < a or p > b: return None
            continue
        s0, s1 = (a - p) / d, (b - p) / d
        lo, hi = max(lo, min(s0, s1)), min(hi, max(s0, s1))
    if hi - lo < 0.05: return None
    return (px + lo * dx, pz + lo * dz), (px + hi * dx, pz + hi * dz)

def chainlink(x0, x1, z0, z1, y, pitch=0.3):
    """diamond chain-link: two families of 55-degree wires, slightly offset in depth so they never share a face"""
    k = math.tan(math.radians(55))
    n = int(((x1 - x0) + (z1 - z0) / k) / pitch) + 2
    for fam, (dx, dz) in enumerate(((1, k), (1, -k))):
        for i in range(-n, n):
            px = x0 + i * pitch
            seg = clip(x0, x1, z0, z1, px, z0 if dz > 0 else z1, dx, dz)
            if seg: strip("Wire", seg[0], seg[1], y - fam * 0.03, 0.032, 0.025)

# ---- layout (kept from v4 so the Studio stock still fits)
W = 9.0; UNIT_D = 1.7; TOP = 12.2
FR = (-5.8, -1.7); TUB = (-1.5, 4.7); PL = (4.9, 8.9)
CB, CF = -4.3, -6.5; CX0, CX1 = -7.2, 4.5; CH = 3.5
BEAM_Y = -2.9; BEAM_Z = 10.6

def build():
    # back unit: dark ribbed panel + black steel open frame
    box("Carbon", -5.9, 9.0, -0.15, 0.0, 0, TOP)
    x = -5.75
    while x < 8.9:                                                     # vertical ribs on the back panel
        box("Slat", x, x + 0.22, -0.24, -0.15, 0.4, TOP - 0.1); x += 0.5
    for x in (-5.9, -1.6, 4.8, 9.0):                                   # square-tube uprights, front + back
        for y in (-UNIT_D + 0.05, -0.3):
            box("Steel", x - 0.11, x + 0.11, y - 0.11, y + 0.11, 0, TOP)
    box("Steel", -6.05, 9.15, -UNIT_D - 0.1, -0.15, TOP, TOP + 0.4)    # top beam
    box("Ember", -6.05, 9.15, -UNIT_D - 0.13, -UNIT_D - 0.1, TOP + 0.16, TOP + 0.24)
    box("Steel", -5.9, 9.0, -UNIT_D, -0.15, 0, 0.35)                   # plinth
    # tub wall shelves: steel shelf + warm LED under each next shelf
    for k, z in enumerate((0.35, 2.55, 4.75, 6.95, 9.15)):
        box("Steel", TUB[0] - 0.1, TUB[1] + 0.1, -UNIT_D, -0.15, z, z + 0.14)
        box("Wire", TUB[0] - 0.1, TUB[1] + 0.1, -UNIT_D - 0.03, -UNIT_D, z, z + 0.14)
        if k < 4: box("Glow", TUB[0], TUB[1], -UNIT_D + 0.1, -UNIT_D + 0.18, z + 2.12, z + 2.17)
    # drinks fridge: black body, lit back, glass-door frame, black header with an ember line
    fx0, fx1 = FR
    for a, b, c, d in ((fx0, fx0 + 0.2, 0.35, 7.6), (fx1 - 0.2, fx1, 0.35, 7.6)):
        box("Carbon", a, b, -UNIT_D, -0.15, c, d)
    box("Carbon", fx0 + 0.2, fx1 - 0.2, -UNIT_D, -0.15, 0.35, 0.6)
    box("Carbon", fx0 + 0.2, fx1 - 0.2, -UNIT_D, -0.15, 7.3, 7.6)
    box("FridgeGlow", fx0 + 0.25, fx1 - 0.25, -0.3, -0.16, 0.9, 7.0)
    box("Steel", fx0 + 0.1, fx1 - 0.1, -UNIT_D - 0.12, -UNIT_D - 0.02, 0.6, 0.9)
    box("Steel", fx0 + 0.1, fx1 - 0.1, -UNIT_D - 0.12, -UNIT_D - 0.02, 7.0, 7.3)
    xm = (fx0 + fx1) / 2
    for x in (fx0 + 0.1, xm - 0.08, fx1 - 0.25):
        box("Steel", x, x + 0.15, -UNIT_D - 0.12, -UNIT_D - 0.02, 0.6, 7.3)
    box("Carbon", fx0, fx1, -UNIT_D - 0.05, -0.15, 7.6, 8.5)
    box("Ember", fx0 + 0.3, fx1 - 0.3, -UNIT_D - 0.08, -UNIT_D - 0.05, 7.72, 7.8)
    for z in (1.0, 2.6, 4.2, 5.8):
        box("Wire", fx0 + 0.25, fx1 - 0.25, -UNIT_D + 0.05, -0.2, z - 0.05, z)
    # plates bay: dark pegboard + black dumbbell rack
    px0, px1 = PL
    box("Board", px0, px1, -0.4, -0.15, 4.0, 10.0)
    box("Steel", px0 - 0.05, px1 + 0.05, -0.45, -0.38, 9.95, 10.1)
    box("Steel", px0 + 0.1, px1 - 0.1, -1.6, -0.3, 0.35, 0.55)
    for x in (px0 + 0.2, px1 - 0.4):
        box("Steel", x, x + 0.2, -1.6, -0.3, 0.35, 3.4)
    for z, y in ((1.4, -1.25), (2.7, -0.75)):
        box("Steel", px0 + 0.2, px1 - 0.2, y - 0.35, y + 0.35, z - 0.15, z)

    # counter (the Powerlifters look): stone top, black steel frame, chain-link front, orange glow at the floor
    box("Carbon", CX0 + 0.3, CX1 - 0.3, CB, CF + 0.55, 0.3, CH - 0.2)          # dark inner body behind the mesh
    box("Steel", CX0, CX1, CB, CF, CH - 0.75, CH - 0.2)                         # top rail band
    box("Steel", CX0, CX1, CB, CF + 0.1, 0.3, 0.55)                             # bottom rail
    for x0 in (CX0, CX1 - 0.28):                                                # end posts
        box("Steel", x0, x0 + 0.28, CB, CF, 0.3, CH - 0.2)
    for x in (-3.3, 0.6):                                                       # two mid posts split the mesh in 3 bays
        box("Steel", x - 0.1, x + 0.1, CF + 0.12, CF + 0.02, 0.55, CH - 0.75)
    for bx0, bx1 in ((CX0 + 0.28, -3.4), (-3.2, 0.5), (0.7, CX1 - 0.28)):
        chainlink(bx0, bx1, 0.55, CH - 0.75, CF + 0.08)
    box("Carbon", CX0 + 0.15, CX1 - 0.15, CB, CF + 0.35, 0, 0.3)               # recessed plinth
    box("Ember", CX0 + 0.15, CX1 - 0.15, CF + 0.35, CF + 0.3, 0.08, 0.2)       # the orange glow line
    box("Stone", CX0 - 0.2, CX1 + 0.2, CB + 0.1, CF - 0.25, CH - 0.2, CH)       # pale stone top
    box("Steel", CX0 - 0.2, CX1 + 0.2, CF - 0.25, CF - 0.28, CH - 0.2, CH - 0.02)

    # canopy: black steel portal frame (no awning), small spot lamps under the front beam
    for x in (-W + 0.3, W - 0.3):
        box("Steel", x - 0.2, x + 0.2, BEAM_Y + 0.1, BEAM_Y + 0.5, 0, BEAM_Z)
        box("Carbon", x - 0.26, x + 0.26, BEAM_Y + 0.04, BEAM_Y + 0.56, 0, 0.25)
        box("Steel", x - 0.15, x + 0.15, BEAM_Y + 0.5, -0.15, BEAM_Z - 0.4, BEAM_Z)   # side beam back to the wall
    box("Steel", -W + 0.1, W - 0.1, BEAM_Y + 0.1, BEAM_Y + 0.5, BEAM_Z, BEAM_Z + 0.55)   # front beam
    box("Ember", -W + 0.1, W - 0.1, BEAM_Y + 0.07, BEAM_Y + 0.1, BEAM_Z + 0.22, BEAM_Z + 0.3)
    for i in range(5):
        x = -6.4 + i * 3.2
        box("Lamp", x - 0.04, x + 0.04, BEAM_Y + 0.26, BEAM_Y + 0.34, BEAM_Z - 0.5, BEAM_Z)
        cyl("Lamp", x, BEAM_Y + 0.3, BEAM_Z - 0.95, BEAM_Z - 0.5, 0.22)
        cyl("Glow", x, BEAM_Y + 0.3, BEAM_Z - 0.97, BEAM_Z - 0.95, 0.15)

    # GYM ARC stock boxes (kept from v4)
    for (x0, x1, y0, y1, z0, z1) in ((-7.0, -5.6, -6.62, -7.9, 0.0, 1.15), (-6.85, -5.8, -6.75, -7.75, 1.15, 2.05), (-5.5, -4.6, -6.62, -7.5, 0.0, 0.8)):
        box("Card", x0, x1, y0, y1, z0, z1 - 0.06)
        box("CardTop", x0 + 0.02, x1 - 0.02, y0 - 0.02, y1 + 0.02, z1 - 0.06, z1)
        xm = (x0 + x1) / 2
        box("Tape", xm - 0.12, xm + 0.12, y0 + 0.01, y1 - 0.01, z1 - 0.06, z1 + 0.01)
        box("Tape", xm - 0.12, xm + 0.12, y1 - 0.01, y1 - 0.04, z1 - 0.35, z1)


def old_wood_bbox():
    """bbox of the v4 'Wood' mesh, from build_dexshop.py's own geometry"""
    src = open(os.path.join(HERE, "..", "build_dexshop.py")).read().split("\ndef make(")[0]
    g = {"__file__": os.path.join(HERE, "..", "build_dexshop.py")}
    exec(src, g); g["build"]()
    vs = g["A"]["Wood"].v
    return [min(v[i] for v in vs) for i in range(3)], [max(v[i] for v in vs) for i in range(3)]


def make(sc, name, acc):
    me = bpy.data.meshes.new("D5_" + name); me.from_pydata(acc.v, [], acc.f); me.validate()
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    o = bpy.data.objects.new(name, me); o["dex_part"] = "shop"
    m = bpy.data.materials.new("D5_" + name); m.use_nodes = True
    bs = next(nd for nd in m.node_tree.nodes if nd.type == "BSDF_PRINCIPLED")
    bs.inputs["Base Color"].default_value = COL[name]; m.diffuse_color = COL[name]
    if name in ("Ember", "Glow", "FridgeGlow"):
        bs.inputs["Emission Color"].default_value = COL[name]; bs.inputs["Emission Strength"].default_value = 4
    o.data.materials.append(m); sc.collection.objects.link(o)
    return o


def main():
    lo, hi = old_wood_bbox()
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
    sc = bpy.context.scene
    build()
    objs = [make(sc, k, a) for k, a in A.items() if a.v]
    # AlignRef: a box with the old Wood mesh's bbox (deleted in Studio after placing)
    A["AlignRef"] = Acc(); COL["AlignRef"] = hexc("ff00ff")
    box("AlignRef", lo[0], hi[0], lo[1], hi[1], lo[2], hi[2]); objs.append(make(sc, "AlignRef", A["AlignRef"]))
    tot = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs)
    print("PARTS", len(objs), "TRIS", tot, "OLDWOOD", lo, hi)
    os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
    sc.objects["AlignRef"].hide_render = True
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
    try: sc.render.engine = "BLENDER_EEVEE_NEXT"
    except TypeError: sc.render.engine = "BLENDER_EEVEE"
    sc.world = bpy.data.worlds.new("W"); sc.world.use_nodes = True
    bg = next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (0.05, 0.045, 0.04, 1); bg.inputs[1].default_value = 1.0
    for loc, en in (((-6, -14, 14), 900), ((8, -10, 9), 500), ((0, -3, 9.5), 250)):
        L = bpy.data.objects.new("L", bpy.data.lights.new("L", "POINT")); L.data.energy = en; L.location = loc; sc.collection.objects.link(L)
    sc.render.resolution_x, sc.render.resolution_y = 1200, 800
    for name, kind, loc, rot in (("front", "ORTHO", (0, -40, 6.5), (math.pi / 2, 0, 0)),
                                 ("three", "PERSP", (-12, -22, 6.0), (math.radians(86), 0, math.radians(-30))),
                                 ("counter", "PERSP", (-3.5, -11.5, 3.6), (math.radians(84), 0, math.radians(-18)))):
        cam.data.type = kind
        if kind == "ORTHO": cam.data.ortho_scale = 21
        else: cam.data.lens = 26
        cam.location = loc; cam.rotation_euler = rot
        sc.render.filepath = os.path.join(HERE, "gate", name + ".png"); bpy.ops.render.render(write_still=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in sc.objects: o.select_set(o.get("dex_part") == "shop")
    out = os.path.join(HERE, "DexShop_v5.glb")
    bpy.ops.export_scene.gltf(filepath=out, use_selection=True, export_format="GLB", export_yup=True)
    print("glb", os.path.getsize(out))

main()
