# GYM ARC Coach Dex shop storefront (8 Dec 2026, owner: "make coach dex look like a big shop, not just plate shop").
# Headless: blender -b --factory-startup --python build_dexshop.py -> DexShop.glb + gate/front.png, side.png, three.png
# 1 unit = 1 stud. Origin = floor, centre of the shop, at the brick wall face. Blender X = across (+X = door side, the
# viewer's right), -Y = the customer side (front), Z = up. In Studio: world x = 20.5 - X, world z = -4.2 + Y (yaw 180).
# Spec: GYM ARC/Research/2026-12-08 Coach Dex shop study.md ("What we build"). Low-poly faceted, flat colours,
# one MeshPart per colour.
import bpy, bmesh, math, os, random
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
random.seed(8)

def hexc(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c) + (1,)

COL = {
    "Wood": "8a5a2b", "WoodDark": "4a2c14", "Red": "c8242c", "White": "f2ede2", "Gold": "f0be3c",
    "Metal": "3a3d44", "Steel": "9aa1ab", "Black": "1d1e22", "Pine": "2f7d3a", "PineDark": "1f5a2a",
    "TubRed": "e0393e", "TubBlue": "2f7fe0", "TubGreen": "3fbf5a", "TubPurple": "8a4fd8", "TubOrange": "f08a24",
    "Lid": "f7f4ea", "PlateRed": "d6343a", "PlateBlue": "2c6fd1", "PlateYellow": "f2c230", "PlateGreen": "39a64e",
    "Glow": "ffd98a", "FridgeGlow": "d8f2ff", "Board": "26211d", "Bow": "d61f2b", "Card": "c99a5c", "CardTop": "b3844a", "Tape": "e9dcb4",
}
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

def cyl(c, cx, cy, z0, z1, r, n=8, axis="z", jit=0.0):
    """faceted cylinder; axis z (upright) or y (lying toward the front, for plates on pegs) or x"""
    v = []
    for zz in (z0, z1):
        for i in range(n):
            a = 2 * math.pi * (i + 0.5) / n
            rr = r * (1 + random.uniform(-jit, jit))
            p, q = rr * math.cos(a), rr * math.sin(a)
            if axis == "z": v.append((cx + p, cy + q, zz))
            elif axis == "y": v.append((cx + p, zz, cy + q))       # cy = centre height here
            else: v.append((zz, cx + p, cy + q))                    # axis x: cx = y centre, cy = z centre
    f = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))]
    A[c].add(v, f)

def ico(c, p, r, sub=1):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    A[c].add([v.co + Vector(p) for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces]); bm.free()


# ---------------------------------------------------------------- layout (studs)
STOCK = False             # generic stock off: the shelves are filled with the game's own items in Studio (stock_dexshop.luau)
W = 9.0                   # half width: X -9 (window side) .. +9 (door side)
UNIT_D = 1.7              # back wall unit depth (Y 0 .. -1.7)
TOP = 12.2                # back unit top
FR = (-5.8, -1.7)         # fridge X range (window side, still in front of the solid wall)
TUB = (-1.5, 4.7)         # tub wall X range (behind Dex)
PL = (4.9, 8.9)           # plates + dumbbells bay (door side)
CB, CF = -4.3, -6.5       # counter back / front Y
CX0, CX1 = -7.2, 4.5      # counter X range (the plates bay stays open on the door side)
CH = 3.5                  # counter height
AW_B, AW_F = 0.0, -2.9    # awning back / front Y
AW_ZB, AW_ZF = 11.3, 10.2 # awning back / front height (top surface)


def build():
    # ---- back wall unit: dark wood carcass, side panels, top cornice
    box("WoodDark", -5.9, 9.0, -0.15, 0.0, 0, TOP)                       # back panel (touches the brick)
    for x in (-5.9, -1.6, 4.8, 9.0):                                       # uprights
        box("Wood", x - 0.15, x + 0.15, -UNIT_D, -0.15, 0, TOP)
    box("Wood", -6.05, 9.15, -UNIT_D - 0.1, 0.0, TOP, TOP + 0.35)          # top cornice
    box("Gold", -6.05, 9.15, -UNIT_D - 0.12, -UNIT_D - 0.1, TOP + 0.05, TOP + 0.3)   # gold lip on the cornice
    box("Wood", -5.9, 9.0, -UNIT_D, -0.15, 0, 0.35)                        # plinth

    # ---- tub wall: 5 shelves, each a run of one colour (colour-blocked like a supplement store)
    shelf_z = [0.35, 2.55, 4.75, 6.95, 9.15]
    runs = ["TubRed", "TubBlue", "TubGreen", "TubPurple", "TubOrange"]
    for k, z in enumerate(shelf_z):
        box("Wood", TUB[0] - 0.1, TUB[1] + 0.1, -UNIT_D, -0.15, z, z + 0.2)
        box("Glow", TUB[0], TUB[1], -UNIT_D - 0.02, -UNIT_D + 0.06, z + 2.0, z + 2.1) if k < 4 else None  # warm strip under the next shelf
        c = runs[k]
        n = 5 if STOCK else 0   # (8 Dec, owner: "the items should be from our game assets": the jars are clones of Mo's in Studio)
        for i in range(n):
            cx = TUB[0] + (TUB[1] - TUB[0]) * (i + 0.5) / n
            h = 1.45 if k % 2 == 0 else 1.25
            cyl(c, cx, -0.9, z + 0.2, z + 0.2 + h, 0.5, 8, jit=0.04)
            cyl("Lid", cx, -0.9, z + 0.2 + h, z + 0.2 + h + 0.22, 0.52, 8)
            box("Lid", cx - 0.3, cx + 0.3, -1.42, -1.38, z + 0.6, z + 0.2 + h * 0.7)   # white label on the tub front
    # ---- drinks fridge (window side): steel body, glowing interior, glass-door frame, rows of bottles
    fx0, fx1 = FR
    box("Steel", fx0, fx0 + 0.2, -UNIT_D, -0.15, 0.35, 7.6)                               # cabinet sides, floor, top (hollow:
    box("Steel", fx1 - 0.2, fx1, -UNIT_D, -0.15, 0.35, 7.6)                               #  the bottles show through the doors)
    box("Steel", fx0 + 0.2, fx1 - 0.2, -UNIT_D, -0.15, 0.35, 0.6)
    box("Steel", fx0 + 0.2, fx1 - 0.2, -UNIT_D, -0.15, 7.3, 7.6)
    box("FridgeGlow", fx0 + 0.25, fx1 - 0.25, -0.3, -0.16, 0.9, 7.0)                      # lit back of the cooler, behind the bottles
    box("Metal", fx0 + 0.1, fx1 - 0.1, -UNIT_D - 0.12, -UNIT_D - 0.02, 0.6, 0.9)          # bottom frame
    box("Metal", fx0 + 0.1, fx1 - 0.1, -UNIT_D - 0.12, -UNIT_D - 0.02, 7.0, 7.3)          # top frame
    xm = (fx0 + fx1) / 2
    for x in (fx0 + 0.1, xm - 0.08, fx1 - 0.25):
        box("Metal", x, x + 0.15, -UNIT_D - 0.12, -UNIT_D - 0.02, 0.6, 7.3)               # door stiles
    box("Red", fx0, fx1, -UNIT_D - 0.05, -0.15, 7.6, 8.5)                                 # red header with the logo band
    box("White", fx0 + 0.4, fx1 - 0.4, -UNIT_D - 0.08, -UNIT_D - 0.05, 7.8, 8.3)
    bottles = ["TubRed", "TubBlue", "TubGreen", "TubOrange", "TubPurple"]
    for r, z in enumerate((1.0, 2.6, 4.2, 5.8)):
        box("Metal", fx0 + 0.25, fx1 - 0.25, -UNIT_D + 0.05, -0.2, z - 0.05, z)          # wire shelf
        for i in range(6 if STOCK else 0):
            bx = fx0 + 0.5 + i * (fx1 - fx0 - 1.0) / 5
            c = bottles[(r + i) % len(bottles)]
            cyl(c, bx, -0.9, z, z + 0.95, 0.2, 6)
            cyl("Lid", bx, -0.9, z + 0.95, z + 1.15, 0.12, 6)

    # ---- plates + dumbbells bay (door side): a pegboard of bumper plates, a plate tree, a 2-tier dumbbell rack
    px0, px1 = PL
    box("Board", px0, px1, -0.4, -0.15, 4.0, 10.0)                                        # pegboard
    pegs = [(px0 + 1.1, 8.5, "PlateRed", 1.15), (px1 - 1.1, 8.5, "PlateBlue", 1.15),
            (px0 + 1.1, 5.7, "PlateYellow", 1.0), (px1 - 1.1, 5.7, "PlateGreen", 1.0)]
    for x, z, c, r in pegs:
        cyl("Steel", x, z, -0.4, -1.75, 0.12, 6, axis="y")                                # peg
        for j in range(3 if STOCK else 0):
            y0 = -0.45 - j * 0.38
            cyl(c, x, z, y0, y0 - 0.32, r - j * 0.08, 10, axis="y", jit=0.02)
            cyl("Black", x, z, y0 - 0.32, y0 - 0.34, 0.25, 6, axis="y")                    # hub
    # dumbbell rack: two sloped tiers, hex dumbbells
    box("Metal", px0 + 0.1, px1 - 0.1, -1.6, -0.3, 0.35, 0.55)
    for x in (px0 + 0.2, px1 - 0.4):
        box("Metal", x, x + 0.2, -1.6, -0.3, 0.35, 3.4)
    for tier, (z, y) in enumerate(((1.4, -1.25), (2.7, -0.75))):
        box("Metal", px0 + 0.2, px1 - 0.2, y - 0.35, y + 0.35, z - 0.15, z)
        for i in range(3 if STOCK else 0):
            dx = px0 + 0.75 + i * 1.25
            cyl("Steel", y, z + 0.35, dx - 0.4, dx + 0.4, 0.08, 6, axis="x")              # handle
            for s in (-1, 1):
                cyl("Black", y, z + 0.35, dx + s * 0.4, dx + s * 0.62, 0.32, 6, axis="x")  # hex heads

    # ---- counter: wood body, red front, gold trim, wood top that overhangs
    box("Wood", CX0, CX1, CB, CF + 0.15, 0, CH - 0.2)
    box("Red", CX0 + 0.05, CX1 - 0.05, CF + 0.15, CF, 0.35, CH - 0.45)                    # red front panel
    box("Gold", CX0, CX1, CF + 0.15, CF - 0.06, CH - 0.45, CH - 0.25)                     # gold trim strip
    box("WoodDark", CX0, CX1, CF + 0.15, CF - 0.05, 0, 0.35)                              # kick plate
    box("Wood", CX0 - 0.2, CX1 + 0.2, CB + 0.1, CF - 0.25, CH - 0.2, CH)                  # counter top
    for x in (-5.4, -3.0, -0.6, 1.8, 4.0):                                                    # gold studs on the panel
        box("Gold", x - 0.12, x + 0.12, CF - 0.02, CF - 0.06, 1.0, 2.4)
    # counter top: register, shakers, a tub stack, a plate on a stand
    box("Black", -1.4, 0.2, -4.9, -5.9, CH, CH + 0.55)                                    # register base
    box("Black", -1.2, 0.0, -5.0, -5.2, CH + 0.55, CH + 1.4)                              # screen back
    if STOCK: box("FridgeGlow", -1.1, -0.1, -5.22, -5.26, CH + 0.65, CH + 1.3)            # screen face (now a SurfaceGui in Studio)
    for i, c in enumerate(["TubBlue", "TubRed", "TubGreen"] if STOCK else []):
        cyl(c, 2.0 + i * 0.6, -5.4, CH, CH + 0.85, 0.2, 6)
        cyl("Black", 2.0 + i * 0.6, -5.4, CH + 0.85, CH + 1.05, 0.21, 6)
    for k, c in enumerate(["TubPurple", "TubOrange", "TubRed"] if STOCK else []):
        cyl(c, -4.5, -5.4, CH + k * 0.9, CH + k * 0.9 + 0.75, 0.42, 8)
        cyl("Lid", -4.5, -5.4, CH + k * 0.9 + 0.75, CH + k * 0.9 + 0.9, 0.44, 8)
    if STOCK:
        box("Steel", 3.4, 3.6, -5.2, -5.6, CH, CH + 1.3)                                   # plate stand
        cyl("PlateRed", 3.5, CH + 1.35, -5.6, -5.85, 1.0, 10, axis="y")
        cyl("Black", 3.5, CH + 1.35, -5.85, -5.88, 0.25, 6, axis="y")

    # ---- GYM ARC stock boxes in front of the counter's window end (the logo is a decal in Studio)
    for (x0, x1, y0, y1, z0, z1) in ((-7.0, -5.6, -6.62, -7.9, 0.0, 1.15), (-6.85, -5.8, -6.75, -7.75, 1.15, 2.05), (-5.5, -4.6, -6.62, -7.5, 0.0, 0.8)):
        box("Card", x0, x1, y0, y1, z0, z1 - 0.06)
        box("CardTop", x0 + 0.02, x1 - 0.02, y0 - 0.02, y1 + 0.02, z1 - 0.06, z1)
        xm = (x0 + x1) / 2
        box("Tape", xm - 0.12, xm + 0.12, y0 + 0.01, y1 - 0.01, z1 - 0.06, z1 + 0.01)      # tape over the top
        box("Tape", xm - 0.12, xm + 0.12, y1 - 0.01, y1 - 0.02, z1 - 0.35, z1)            # down the front

    # ---- frame posts at both ends + awning (9 red/white stripes, scalloped) + warm bulbs under the edge
    for x in (-W + 0.3, W - 0.3):
        box("Wood", x - 0.3, x + 0.3, AW_F + 0.05, AW_F + 0.65, 0, AW_ZF - 0.6)
        box("Gold", x - 0.36, x + 0.36, AW_F - 0.01, AW_F + 0.71, 0, 0.3)
    n, t = 9, 0.35
    for k in range(n):
        c = "Red" if k % 2 == 0 else "White"
        x0 = -W + 2 * W * k / n; x1 = -W + 2 * W * (k + 1) / n
        v = [(x0, AW_F, AW_ZF), (x1, AW_F, AW_ZF), (x1, AW_B, AW_ZB), (x0, AW_B, AW_ZB)]
        v += [(a, b, z - t) for a, b, z in v]
        A[c].add(v, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])
        m = 6; cxs, rr = (x0 + x1) / 2, (x1 - x0) / 2
        arc = [(cxs + rr * math.cos(math.pi + math.pi * i / m), AW_F, AW_ZF - t + 0.02 - rr * 0.5 * math.sin(math.pi * i / m)) for i in range(m + 1)]
        back = [(a, b + 0.12, z) for a, b, z in arc]
        A[c].add(arc + back, [tuple(range(m, -1, -1)), tuple(range(m + 1, 2 * m + 2))]
                 + [(i, i + 1, m + 2 + i, m + 1 + i) for i in range(m)] + [(m, 0, m + 1, 2 * m + 1)])
    for i in range(10):
        bx = -W + 0.9 + i * (2 * W - 1.8) / 9
        ico("Glow", (bx, AW_F + 0.35, AW_ZF - t - 0.75), 0.2, 1)

    # ---- sign plaque above the awning, close to the wall (the words go on a SurfaceGui part in Studio); it clears
    # the hall's wall garland (world z -4.25..-5.35) by 0.1 and stands on the unit's cornice front, above the awning
    # (8 Dec, owner: "this is very placeholder": the flat plaque is gone; the sign is its own model, build_dexsign.py)

    # ---- Christmas: pine garland along the awning edge (faceted tube, dark/light runs), bows, 3 presents
    seg = 18
    for i in range(seg):
        x0 = -W + 2 * W * i / seg; x1 = -W + 2 * W * (i + 1) / seg
        sag = lambda x: -0.35 * math.sin(math.pi * ((x + W) % (2 * W / 3)) / (2 * W / 3))
        c = "Pine" if i % 2 == 0 else "PineDark"
        n6 = 6; ring = lambda x: [(x, AW_F - 0.15 + 0.28 * math.cos(2 * math.pi * j / n6), AW_ZF - 0.05 + sag(x) + 0.28 * math.sin(2 * math.pi * j / n6) * (1 + random.uniform(-0.12, 0.12))) for j in range(n6)]
        r0, r1 = ring(x0), ring(x1)
        A[c].add(r0 + r1, [(j, (j + 1) % n6, n6 + (j + 1) % n6, n6 + j) for j in range(n6)] + [tuple(range(n6 - 1, -1, -1)), tuple(range(n6, 2 * n6))])
    for x in (-W, -W / 3, W / 3, W):
        xx = max(-W + 0.4, min(W - 0.4, x))
        for s_ in (-1, 1):                                                                   # two bow loops + a knot + two tails
            ico("Bow", (xx + s_ * 0.3, AW_F - 0.45, AW_ZF + 0.1), 0.26, 1)
            A["Bow"].add([(xx, AW_F - 0.45, AW_ZF), (xx + s_ * 0.12, AW_F - 0.45, AW_ZF), (xx + s_ * 0.3, AW_F - 0.45, AW_ZF - 0.75),
                          (xx, AW_F - 0.5, AW_ZF), (xx + s_ * 0.12, AW_F - 0.5, AW_ZF), (xx + s_ * 0.3, AW_F - 0.5, AW_ZF - 0.75)],
                         [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)])
        ico("Gold", (xx, AW_F - 0.55, AW_ZF + 0.08), 0.13, 1)
    for (x, y, s, c, rib) in ((-8.3, -5.2, 1.3, "Red", "Gold"), (-7.9, -6.6, 1.0, "PlateBlue", "White"), (-8.3, -5.2, 0.8, "TubGreen", "Red")):
        z0 = 0 if c != "TubGreen" else 1.3
        box(c, x - s / 2, x + s / 2, y - s / 2, y + s / 2, z0, z0 + s)
        box(rib, x - 0.08, x + 0.08, y - s / 2 - 0.02, y + s / 2 + 0.02, z0, z0 + s + 0.02)
        box(rib, x - s / 2 - 0.02, x + s / 2 + 0.02, y - 0.08, y + 0.08, z0, z0 + s + 0.02)



def make(sc, name, acc):
    me = bpy.data.meshes.new("DS_" + name); me.from_pydata(acc.v, [], acc.f); me.validate()
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    o = bpy.data.objects.new(name, me); o["dex_part"] = "shop"
    m = bpy.data.materials.new("DS_" + name); m.use_nodes = True
    next(nd for nd in m.node_tree.nodes if nd.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = COL[name]
    m.diffuse_color = COL[name]
    o.data.materials.append(m); sc.collection.objects.link(o)
    return o


def main():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
    sc = bpy.context.scene
    build()
    objs = [make(sc, k, a) for k, a in A.items() if a.v]
    tot = 0
    for o in objs:
        tot += sum(len(p.vertices) - 2 for p in o.data.polygons)
    print("PARTS", len(objs), "TRIS", tot)
    os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
    # hide the markers for the renders
    cam = bpy.data.objects.new("GateCam", bpy.data.cameras.new("GateCam")); sc.collection.objects.link(cam); sc.camera = cam
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); sc.collection.objects.link(sun)
    sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "MATERIAL"
    sc.render.film_transparent = False; sc.render.resolution_percentage = 100
    sc.world = bpy.data.worlds.new("W"); sc.world.color = (0.55, 0.32, 0.25)
    views = (("front", "ORTHO", 22, (0, -40, 7.5), (math.pi / 2, 0, 0)),
             ("side", "ORTHO", 22, (40, -3, 7.5), (math.pi / 2, 0, math.pi / 2)),
             ("three", "PERSP", 0, (-14, -26, 7.0), (math.radians(84), 0, math.radians(-28))))
    for name, kind, scale, loc, rot in views:
        sc.render.resolution_x, sc.render.resolution_y = 1100, 800
        cam.data.type = kind
        if kind == "ORTHO": cam.data.ortho_scale = scale
        else: cam.data.lens = 24
        cam.location = loc; cam.rotation_euler = rot
        sc.render.filepath = os.path.join(HERE, "gate", name + ".png"); bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam, do_unlink=True); bpy.data.objects.remove(sun, do_unlink=True)
    for o in sc.objects: o.select_set(o.get("dex_part") == "shop")
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "DexShop.glb"), use_selection=True, export_format="GLB", export_yup=True)
    print("glb", os.path.getsize(os.path.join(HERE, "DexShop.glb")))

main()

# bbox for placing in Studio (Blender coords)
_vs = [o.matrix_world @ v.co for o in bpy.context.scene.objects if o.get("dex_part") == "shop" for v in o.data.vertices]
print("BBOX min", [round(min(v[i] for v in _vs), 3) for i in range(3)], "max", [round(max(v[i] for v in _vs), 3) for i in range(3)])
