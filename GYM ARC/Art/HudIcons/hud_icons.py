# GYM ARC HUD icons, v2 (30 Nov 2026, after ChatGPT and Gemini studied top games' HUD icons beside ours: 7.2 and 5.0 out
# of 10). "Illustrated 3D": bevelled smooth cartoon forms (no visible facets), saturated satin plastic, three clear values,
# big simple shapes that survive 48 px. One orthographic camera (25 degrees round, 15 degrees down), one light rig,
# transparent background. v1 (flat-faceted low-poly) is hud_icons_v1.py. Run headless:
#   blender --background --python hud_icons.py -- <out_dir> [icon ...]
# post.py then adds the navy outline and scales to 256 px.
import bpy, bmesh, math, sys
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = argv[0] if argv else "//out"
ONLY = set(argv[1:])

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

# ---------------------------------------------------------------- materials
MATS = {}
def mat(hexcol, rough=0.4):
    key = (hexcol, rough)
    if key in MATS: return MATS[key]
    h = hexcol.lstrip("#")
    rgb = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    import colorsys
    hh, ss, vv = colorsys.rgb_to_hsv(*rgb)
    rgb = list(colorsys.hsv_to_rgb(hh, min(1.0, ss * 1.14), min(1.0, vv * 1.03)))  # (v2: stronger midtone colour)
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    m = bpy.data.materials.new(hexcol)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*lin, 1)
    bsdf.inputs["Roughness"].default_value = rough
    MATS[key] = m
    return m

# ---------------------------------------------------------------- primitives (all flat shaded)
CUR = None  # the collection being built
def finish(obj, color, bevel=0.0, seg=1):
    obj.data.materials.append(mat(color))
    if bevel > 0:
        b = obj.modifiers.new("Bevel", "BEVEL")
        b.width, b.segments, b.limit_method = bevel, max(seg, 3), "ANGLE"
        b.angle_limit = math.radians(40)
    for p in obj.data.polygons: p.use_smooth = True  # (v2: no facets)
    es = obj.modifiers.new("Split", "EDGE_SPLIT")
    es.split_angle = math.radians(50)
    for c in obj.users_collection: c.objects.unlink(obj)
    CUR.objects.link(obj)
    return obj

def from_bm(bm, name):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    return obj

def box(size, loc=(0, 0, 0), color="#FFFFFF", bevel=0.06, rot=(0, 0, 0), taper=1.0, seg=1):
    """taper: the top face scaled in x/y (1 = straight)"""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts:
        v.co.x *= size[0]; v.co.y *= size[1]; v.co.z *= size[2]
        if v.co.z > 0: v.co.x *= taper; v.co.y *= taper
    obj = from_bm(bm, "box")
    obj.location, obj.rotation_euler = loc, rot
    return finish(obj, color, bevel, seg)

def cyl(r, h, loc=(0, 0, 0), color="#FFFFFF", sides=8, rot=(0, 0, 0), r2=None, bevel=0.04):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=max(sides, 28), radius1=r, radius2=r if r2 is None else r2, depth=h)
    obj = from_bm(bm, "cyl")
    obj.location, obj.rotation_euler = loc, rot
    return finish(obj, color, bevel)

def ball(r, loc=(0, 0, 0), color="#FFFFFF", sub=2, scale=(1, 1, 1)):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=max(sub, 3), radius=r)
    obj = from_bm(bm, "ball")
    obj.location, obj.scale = loc, scale
    return finish(obj, color)

def torus(R, r, loc=(0, 0, 0), color="#FFFFFF", rot=(0, 0, 0), arc=360, major=28, minor=10):
    """an arc of a torus round local Z, starting at +X"""
    bm = bmesh.new()
    n = max(2, int(major * arc / 360))
    rings = []
    for i in range(n + 1):
        a = math.radians(arc) * i / n
        ring = []
        for j in range(minor):
            b = 2 * math.pi * j / minor
            x = (R + r * math.cos(b)) * math.cos(a)
            y = (R + r * math.cos(b)) * math.sin(a)
            ring.append(bm.verts.new((x, y, r * math.sin(b))))
        rings.append(ring)
    closed = arc >= 360
    for i in range(n):
        a, b = rings[i], rings[(i + 1) % (n + 1) if not closed else (i + 1) % n if i + 1 < n else 0]
        if closed and i == n - 1: b = rings[0]
        for j in range(minor):
            bm.faces.new((a[j], a[(j + 1) % minor], b[(j + 1) % minor], b[j]))
    if not closed:
        bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[n])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = from_bm(bm, "torus")
    obj.location, obj.rotation_euler = loc, rot
    return finish(obj, color)

def prism(points, depth, loc=(0, 0, 0), color="#FFFFFF", rot=(0, 0, 0), bevel=0.03):
    """a 2D outline (x, z) extruded along y by depth, centred"""
    bm = bmesh.new()
    front = [bm.verts.new((x, -depth / 2, z)) for x, z in points]
    back = [bm.verts.new((x, depth / 2, z)) for x, z in points]
    n = len(points)
    bm.faces.new(front); bm.faces.new(list(reversed(back)))
    for i in range(n):
        bm.faces.new((front[i], back[i], back[(i + 1) % n], front[(i + 1) % n]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    obj = from_bm(bm, "prism")
    obj.location, obj.rotation_euler = loc, rot
    return finish(obj, color, bevel)

def star(R, r, depth, loc, color, rot=(0, 0, 0)):
    pts = []
    for i in range(10):
        a = math.pi / 2 + i * math.pi / 5
        rad = R if i % 2 == 0 else r
        pts.append((rad * math.cos(a), rad * math.sin(a)))
    return prism(pts, depth, loc, color, rot, bevel=0.02)

# ---------------------------------------------------------------- palette (the overhaul bible)
NAVY, RED, BLUE, YELLOW, GREEN, WHITE = "#142239", "#F04444", "#3885F6", "#FFCA42", "#36C875", "#F5F7FC"
RED_D, BLUE_D, BLUE_L, YELLOW_D, GREEN_D = "#C22F38", "#2460C9", "#6FA9FF", "#E2A21E", "#229A57"
ORANGE, ORANGE_D, TEAL, TEAL_D, PINK, PURPLE, PURPLE_D = "#FF8A3D", "#D9661F", "#22C7B8", "#15968C", "#FF5FA2", "#9B6BDF", "#7446BD"
SKIN, SKIN_D, GOLD, GOLD_D, GREY = "#F2B98C", "#D99666", "#FFC233", "#E09A12", "#C9D2E3"
R90 = math.pi / 2

# ---------------------------------------------------------------- the icons
def shop():
    box((1.5, 0.8, 1.45), (0, 0, 0.72), RED, 0.09, taper=1.1)
    box((1.68, 0.9, 0.22), (0, 0, 1.42), RED_D, 0.05)
    for y in (-0.3, 0.3):
        torus(0.36, 0.11, (0, y, 1.5), WHITE, (R90, 0, 0), arc=180)
    star(0.38, 0.17, 0.12, (0, -0.44, 0.74), YELLOW)

def stats():
    box((2.2, 0.9, 0.18), (0, 0, 0.09), NAVY, 0.04)
    for x, h, c in ((-0.7, 0.7, "#DCEBFF"), (0, 1.15, "#B5D4FF"), (0.7, 1.6, "#8FBEFF")):  # (v2: icy bars that stand off a blue tile)
        box((0.6, 0.62, h), (x, 0, 0.18 + h / 2), c, 0.07)
    # the gold arrow rising over the bars (shaft + head on one line, 34 degrees up)
    th = math.radians(34)
    d = Vector((math.cos(th), 0, math.sin(th)))
    mid = Vector((-0.35, -0.42, 1.7))
    L = 1.35
    box((L, 0.3, 0.36), mid, YELLOW, 0.05, rot=(0, -th, 0))
    tip = mid + d * (L / 2 + 0.2)
    prism([(0, 0.54), (-0.6, -0.34), (0.6, -0.34)], 0.3, tip, YELLOW, rot=(0, R90 - th, 0), bevel=0.03)

def muscles():
    # the classic flexed arm: shoulder at the right, upper arm to the left, forearm up, fist on top
    cyl(0.44, 1.2, (0.25, 0, 0.5), SKIN, 8, rot=(0, R90, 0), r2=0.38)       # upper arm
    ball(0.56, (0.2, 0, 0.98), SKIN, 2, (1.12, 0.8, 0.82))                  # the bicep
    ball(0.5, (0.95, 0, 0.55), SKIN_D, 2, (0.75, 0.95, 1.05))               # the shoulder
    cyl(0.36, 1.0, (-0.5, 0, 1.0), SKIN, 8, r2=0.3)                         # forearm
    cyl(0.42, 0.5, (-0.5, 0, 0.5), SKIN, 8, r2=0.36)                        # elbow block
    cyl(0.34, 0.24, (-0.5, 0, 1.52), ORANGE, 8)                             # wristband
    box((0.66, 0.6, 0.52), (-0.5, 0, 1.95), SKIN, 0.13, seg=2)              # fist
    box((0.2, 0.62, 0.24), (-0.14, 0, 1.86), SKIN_D, 0.06)                  # thumb

def inventory():
    box((1.4, 0.8, 1.55), (0, 0, 0.82), YELLOW, 0.2, seg=2, taper=0.9)
    box((1.0, 0.3, 0.7), (0, -0.42, 0.55), YELLOW_D, 0.1, seg=2)          # front pocket
    box((1.1, 0.12, 0.1), (0, -0.56, 0.78), NAVY, 0.02)                    # pocket zip
    box((1.46, 0.84, 0.14), (0, 0, 1.12), NAVY, 0.03)                      # the band
    torus(0.24, 0.07, (0, 0, 1.6), NAVY, (R90, 0, 0), arc=180)            # top handle
    for x in (-0.78, 0.78):
        box((0.16, 0.5, 1.0), (x, 0.12, 0.75), YELLOW_D, 0.05)            # side straps

def genetics():
    n, H, R = 6, 2.1, 0.56  # (v2: six big rungs, not nine thin ones)
    for i in range(n):
        t = i / (n - 1)
        a = t * math.pi * 1.6 + 0.4
        z = 0.12 + t * H
        p1 = Vector((R * math.cos(a), R * math.sin(a), z))
        p2 = Vector((-R * math.cos(a), -R * math.sin(a), z))
        ball(0.27, p1, "#3FF0DC", 1)
        ball(0.27, p2, PINK, 1)
        rung = cyl(0.1, 2 * R, ((p1 + p2) / 2), WHITE, 6, bevel=0)
        d = (p1 - p2).normalized()
        rung.rotation_euler = d.to_track_quat("Z", "Y").to_euler()

def poses():
    # (v2, ChatGPT: a trophy says "achievements", not "poses") a gold figure hitting a double-biceps pose
    box((1.0, 0.62, 1.0), (0, 0, 1.0), GOLD, 0.16, seg=3, taper=1.35)       # torso: wide shoulders, narrow waist
    box((0.74, 0.58, 0.34), (0, 0, 0.36), PINK, 0.08, seg=3)                # shorts
    for sx in (-1, 1):
        box((0.3, 0.5, 0.36), (sx * 0.2, 0, 0.1), GOLD_D, 0.08, seg=3)      # legs
        box((0.62, 0.42, 0.4), (sx * 0.9, 0, 1.36), GOLD, 0.14, seg=3)      # upper arm, straight out
        ball(0.3, (sx * 1.0, 0, 1.62), GOLD, 3, (1.0, 0.8, 0.8))            # the bicep
        box((0.4, 0.42, 0.62), (sx * 1.22, 0, 1.78), GOLD, 0.13, seg=3)     # forearm, up
        box((0.46, 0.46, 0.36), (sx * 1.22, 0, 2.2), GOLD_D, 0.12, seg=3)   # fist
    box((0.62, 0.6, 0.6), (0, 0, 1.92), GOLD, 0.16, seg=3)                  # head
    star(0.2, 0.09, 0.1, (0, -0.36, 1.12), PINK)                            # chest star

def crew():
    # (v2: blue figures on a blue tile merged) round heads; the two behind are light blue, the one in front is white
    def bust(x, y, s, head, body):
        cyl(0.5 * s, 0.55 * s, (x, y, 0.28 * s), body, 8, r2=0.34 * s)     # shoulders
        ball(0.36 * s, (x, y, 0.93 * s), head, 3)                          # head
    bust(-0.68, 0.35, 1.0, "#A9CEFF", "#6FA9FF")
    bust(0.68, 0.35, 1.0, "#A9CEFF", "#6FA9FF")
    bust(0, -0.25, 1.36, "#FFFFFF", "#DCE6F5")

def trainers():
    # (v2, ChatGPT: "an orange mechanical component") a coach's whistle seen from its side: a long mouthpiece, a small
    # round chamber, a clear dark air opening, a ring on top
    parts = [
        cyl(0.52, 0.7, (0.45, 0, 0.7), ORANGE, 10, rot=(R90, 0, 0)),            # the chamber
        cyl(0.2, 0.74, (0.45, 0, 0.7), ORANGE_D, 10, rot=(R90, 0, 0)),          # the side cap
        box((1.75, 0.6, 0.46), (-0.5, 0, 0.99), ORANGE, 0.1, seg=3),            # the long mouthpiece
        box((0.3, 0.64, 0.5), (-1.3, 0, 0.99), WHITE, 0.08, seg=3),             # the tip
        box((0.5, 0.62, 0.14), (-0.05, 0, 1.24), NAVY, 0.02),                   # the air opening
        cyl(0.11, 0.2, (0.45, 0, 1.28), GREY, 8),                               # the loop post
        torus(0.22, 0.1, (0.45, 0, 1.55), GREY, (R90, 0, 0)),                   # the ring
    ]
    tilt = Matrix.Rotation(math.radians(-20), 4, "Y")
    bpy.context.view_layer.update()
    for o in parts: o.matrix_world = tilt @ o.matrix_world

def pumpshop():
    cyl(0.5, 1.4, (0, 0, 0.72), BLUE, 8, r2=0.6)                            # bottle
    cyl(0.56, 0.2, (0, 0, 0.6), WHITE, 8, r2=0.58)                          # label band
    cyl(0.64, 0.3, (0, 0, 1.56), RED, 8)                                    # lid
    cyl(0.24, 0.26, (0.18, 0, 1.82), RED_D, 8)                              # spout cap
    torus(0.2, 0.05, (-0.46, 0, 1.76), RED_D, (R90, 0, 0), arc=180)         # carry loop

def wardrobe():
    top = [(-0.72, 0.0), (0.72, 0.0), (0.76, 0.85), (0.5, 1.08), (0.52, 1.62), (0.3, 1.62), (0.24, 1.28), (0, 1.08),
           (-0.24, 1.28), (-0.3, 1.62), (-0.52, 1.62), (-0.5, 1.08), (-0.76, 0.85)]
    prism(top, 0.36, (0, 0, 0.1), PURPLE, bevel=0.04)
    box((1.46, 0.4, 0.2), (0, 0, 0.22), PURPLE_D, 0.04)                      # hem
    star(0.26, 0.11, 0.1, (0, -0.2, 0.75), YELLOW)                           # the chest star
    # the hanger: a bar through the straps and a hook
    box((1.3, 0.1, 0.09), (0, 0, 1.66), GREY, 0.02)
    cyl(0.07, 0.3, (0, 0, 1.84), GREY, 6, bevel=0)
    torus(0.17, 0.07, (0, 0, 2.12), GREY, (R90, 0, 0), arc=250)

def menu():
    # (v2, ChatGPT: a blue locker on a blue tile was "an indistinct rectangle") MENU = four chunky squares, three white
    # and one gold: the symbol players already know, and it stands off any tile colour
    for x, z, c in ((-0.56, 1.62, WHITE), (0.56, 1.62, WHITE), (-0.56, 0.5, WHITE), (0.56, 0.5, GOLD)):
        box((0.96, 0.55, 0.96), (x, 0, z), c, 0.2, seg=4)

def quests():
    box((1.4, 0.16, 1.9), (0, 0, 0.95), GREEN, 0.08)                         # board
    box((1.12, 0.06, 1.5), (0, -0.1, 0.86), WHITE, 0.03)                     # paper
    box((0.6, 0.2, 0.26), (0, -0.08, 1.82), GOLD, 0.05)                      # clip
    for i, z in enumerate((1.3, 0.92, 0.54)):
        box((0.5, 0.04, 0.1), (0.2, -0.14, z), GREY, 0.01)                   # lines
        box((0.2, 0.05, 0.2), (-0.32, -0.14, z), GREEN if i < 2 else GREY, 0.03)  # tick boxes
    # the big gold tick over the corner
    box((0.2, 0.14, 0.5), (0.34, -0.26, 0.42), GOLD, 0.03, rot=(0, math.radians(-40), 0))
    box((0.2, 0.14, 0.95), (0.72, -0.26, 0.64), GOLD, 0.03, rot=(0, math.radians(32), 0))

def coin():
    cyl(0.95, 0.3, (0, 0, 1.0), GOLD, 12, rot=(R90, 0, 0))                  # the disc, facing the camera
    cyl(0.74, 0.34, (0, 0, 1.0), GOLD_D, 12, rot=(R90, 0, 0))               # the sunk face
    star(0.5, 0.22, 0.12, (0, -0.2, 1.0), YELLOW)

def gift():
    box((1.5, 1.5, 1.1), (0, 0, 0.55), RED, 0.08)
    box((1.64, 1.64, 0.36), (0, 0, 1.28), RED_D, 0.07)                       # lid
    box((0.3, 1.68, 1.5), (0, 0, 0.74), YELLOW, 0.03)                        # ribbon
    box((1.68, 0.3, 1.5), (0, 0, 0.74), YELLOW, 0.03)
    for sx in (-1, 1):                                                       # the bow
        b = torus(0.26, 0.11, (sx * 0.3, 0, 1.68), YELLOW, (R90, 0, 0), major=8)
        b.rotation_euler = (R90, 0, sx * 0.5)
    ball(0.16, (0, 0, 1.56), GOLD_D, 1)

def calendar():
    box((1.6, 0.3, 1.5), (0, 0, 0.78), WHITE, 0.1, seg=2)
    box((1.64, 0.34, 0.46), (0, 0, 1.36), RED, 0.1, seg=2)                   # the header
    for x in (-0.45, 0.45):
        cyl(0.08, 0.34, (x, -0.12, 1.62), GREY, 8)                           # rings
    for r in range(2):
        for c in range(3):
            col = GREEN if (r == 0 and c == 1) else GREY
            box((0.32, 0.06, 0.3), (-0.45 + c * 0.45, -0.17, 0.82 - r * 0.42), col, 0.05)

def gear():
    cyl(0.62, 0.34, (0, 0, 1.0), GREY, 12, rot=(R90, 0, 0))
    for i in range(8):
        a = i * math.pi / 4
        t = box((0.3, 0.34, 0.36), (0.72 * math.cos(a), 0, 1.0 + 0.72 * math.sin(a)), GREY, 0.04)
        t.rotation_euler = (0, -a + R90, 0)
    cyl(0.26, 0.4, (0, 0, 1.0), NAVY, 10, rot=(R90, 0, 0))

def trophy():
    box((1.0, 0.8, 0.22), (0, 0, 0.11), NAVY, 0.05)
    cyl(0.3, 0.2, (0, 0, 0.32), GOLD_D, 8, r2=0.16)
    cyl(0.12, 0.4, (0, 0, 0.6), GOLD, 8)
    cyl(0.3, 1.0, (0, 0, 1.3), GOLD, 8, r2=0.66)
    cyl(0.68, 0.12, (0, 0, 1.84), GOLD_D, 8)
    for sx in (-1, 1):
        t = torus(0.3, 0.07, (sx * 0.62, 0, 1.38), GOLD_D, (R90, 0, 0), arc=180)
        t.rotation_euler = (R90, 0, -R90 * sx)
    star(0.3, 0.13, 0.12, (0, -0.5, 1.36), WHITE)

def bell():
    cyl(0.78, 0.2, (0, 0, 0.5), GOLD_D, 10)                                  # the lip
    cyl(0.7, 0.9, (0, 0, 1.0), GOLD, 10, r2=0.42)                            # the body
    ball(0.42, (0, 0, 1.45), GOLD, 2, (1, 1, 0.8))
    ball(0.14, (0, 0, 1.86), GOLD_D, 1)
    ball(0.2, (0, 0, 0.36), RED, 1)                                          # the clapper

def bossstar():
    star(0.95, 0.42, 0.34, (0, 0, 1.0), YELLOW)
    star(0.6, 0.27, 0.42, (0, 0, 1.0), GOLD_D)

def dumbbell():
    cyl(0.13, 1.5, (0, 0, 1.0), GREY, 8, rot=(0, R90, 0))                    # the bar
    for sx in (-1, 1):
        cyl(0.62, 0.3, (sx * 0.62, 0, 1.0), RED, 8, rot=(0, R90, 0))         # big plates
        cyl(0.46, 0.24, (sx * 0.9, 0, 1.0), BLUE, 8, rot=(0, R90, 0))        # small plates
        cyl(0.18, 0.16, (sx * 1.08, 0, 1.0), NAVY, 8, rot=(0, R90, 0))       # collars

def spark4(R, r, depth, loc, color):
    pts = []
    for i in range(8):
        a = math.pi / 2 + i * math.pi / 4
        rad = R if i % 2 == 0 else r
        pts.append((rad * math.cos(a), rad * math.sin(a)))
    return prism(pts, depth, loc, color, bevel=0.03)

def sparkles():
    spark4(0.9, 0.26, 0.3, (-0.2, 0, 0.95), YELLOW)
    spark4(0.5, 0.15, 0.24, (0.72, 0, 1.75), WHITE)
    spark4(0.36, 0.11, 0.2, (0.8, 0, 0.4), GOLD_D)

def zap():
    bolt = [(0.25, 1.0), (-0.55, -0.1), (-0.08, -0.1), (-0.3, -1.0), (0.55, 0.22), (0.08, 0.22), (0.5, 1.0)]
    prism(bolt, 0.34, (0, 0, 1.05), YELLOW, bevel=0.04)

def arrowup():
    arrow = [(0, 1.0), (-0.85, 0.1), (-0.36, 0.1), (-0.36, -0.9), (0.36, -0.9), (0.36, 0.1), (0.85, 0.1)]
    prism(arrow, 0.4, (0, 0, 1.0), GREEN, bevel=0.06)

def flame():
    outer = [(0.05, 1.15), (0.28, 0.62), (0.62, 0.25), (0.72, -0.25), (0.5, -0.72), (0, -0.92), (-0.5, -0.72), (-0.72, -0.25),
             (-0.56, 0.2), (-0.3, 0.42), (-0.22, 0.82)]
    prism(outer, 0.5, (0, 0, 1.0), ORANGE, bevel=0.08)
    prism([(x * 0.55, z * 0.55 - 0.32) for x, z in outer], 0.3, (0, -0.2, 1.0), YELLOW, bevel=0.05)

def heart():
    pts = []
    for i in range(24):
        t = 2 * math.pi * i / 24
        x = 16 * math.sin(t) ** 3
        z = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((x * 0.058, z * 0.058))
    prism(pts, 0.5, (0, 0, 1.05), RED, bevel=0.1)
    # the pulse line across it
    for (x, z, w, a) in ((-0.55, 1.05, 0.4, 0), (-0.22, 1.2, 0.42, 55), (0.05, 1.05, 0.6, -62), (0.3, 1.0, 0.3, 50), (0.56, 1.08, 0.36, 0)):
        box((w, 0.1, 0.1), (x, -0.3, z), WHITE, 0.02, rot=(0, math.radians(-a), 0))

def medal():
    prism([(-0.5, 1.0), (-0.12, 1.0), (0.2, 0.1), (-0.18, 0.1)], 0.16, (-0.1, 0.05, 1.25), BLUE, bevel=0.02)
    prism([(0.5, 1.0), (0.12, 1.0), (-0.2, 0.1), (0.18, 0.1)], 0.16, (0.1, 0, 1.25), RED, bevel=0.02)
    cyl(0.7, 0.26, (0, 0, 0.75), GOLD, 10, rot=(R90, 0, 0))
    cyl(0.52, 0.3, (0, 0, 0.75), GOLD_D, 10, rot=(R90, 0, 0))
    star(0.34, 0.15, 0.1, (0, -0.18, 0.75), YELLOW)

def timer():
    cyl(0.86, 0.34, (0, 0, 0.95), NAVY, 12, rot=(R90, 0, 0))                # the case
    cyl(0.7, 0.38, (0, 0, 0.95), WHITE, 12, rot=(R90, 0, 0))                # the face
    cyl(0.16, 0.3, (0, 0, 1.9), RED, 8)                                      # the button
    box((0.3, 0.2, 0.14), (0, 0, 1.76), NAVY, 0.03)
    box((0.1, 0.08, 0.52), (0, -0.22, 1.18), NAVY, 0.02)                     # hands
    box((0.36, 0.08, 0.1), (0.16, -0.22, 0.95), RED, 0.02)
    ball(0.09, (0, -0.22, 0.95), NAVY, 1)

def snowflake():
    """(7 Dec, WINTER LIFTS Blizzard) six ice arms with V branches, a white hex heart; front layer lighter for depth"""
    ICE, ICE_D, ICE_L = "#8FD8FF", "#3E9BE0", "#E8F8FF"
    def arm(a, w, length, depth, col, y=0.0):
        pts = [(-w / 2, 0.0), (w / 2, 0.0), (w * 0.35, length), (0.0, length + w * 0.9), (-w * 0.35, length)]
        p = prism(pts, depth, (0, y, 1.0), col, bevel=0.035)
        p.rotation_euler = (0, a, 0)
        return p
    for i in range(6):
        a = i * math.pi / 3
        arm(a, 0.44, 0.9, 0.26, ICE_D)                                       # the back arm (dark edge)
        arm(a, 0.28, 0.84, 0.34, ICE, -0.02)                                # the arm
        for side in (-1, 1):                                                 # the V branch
            b = arm(a, 0.22, 0.26, 0.3, ICE, -0.02)
            ca, sa = math.cos(a), math.sin(a)
            r = 0.46
            b.location = (r * sa, -0.02, 1.0 + r * ca)
            b.rotation_euler = (0, a + side * 0.85, 0)
        arm(a, 0.1, 0.56, 0.4, ICE_L, -0.04)                                 # the shine line
    hexa = [(0.36 * math.cos(math.pi / 6 + i * math.pi / 3), 0.36 * math.sin(math.pi / 6 + i * math.pi / 3)) for i in range(6)]
    prism(hexa, 0.46, (0, -0.03, 1.0), "#FFFFFF", bevel=0.05)
    hexb = [(0.16 * math.cos(i * math.pi / 3), 0.16 * math.sin(i * math.pi / 3)) for i in range(6)]
    prism(hexb, 0.5, (0, -0.05, 1.0), ICE, bevel=0.03)

ICONS = { "shop": shop, "stats": stats, "muscles": muscles, "inventory": inventory, "genetics": genetics, "poses": poses,
          "crew": crew, "trainers": trainers, "pumpshop": pumpshop, "wardrobe": wardrobe, "menu": menu, "quests": quests,
          "coin": coin, "gift": gift, "calendar": calendar, "gear": gear, "trophy": trophy, "bell": bell, "bossstar": bossstar,
          "dumbbell": dumbbell, "sparkles": sparkles, "zap": zap, "arrowup": arrowup, "flame": flame, "heart": heart, "medal": medal, "timer": timer, "snowflake": snowflake }

# ---------------------------------------------------------------- the rig: one camera, one light set
def look_at(obj, target):
    d = Vector(target) - obj.location
    obj.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()

cam_data = bpy.data.cameras.new("Cam")
cam_data.type = "ORTHO"
cam = bpy.data.objects.new("Cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam

def add_light(kind, loc, energy, color=(1, 1, 1), size=3):
    d = bpy.data.lights.new(kind, kind)
    d.energy, d.color = energy, color
    if kind == "AREA": d.size = size
    o = bpy.data.objects.new(kind, d)
    o.location = loc
    scene.collection.objects.link(o)
    look_at(o, (0, 0, 1))
    return o
add_light("SUN", (-4, -5, 7), 4.2, (1.0, 0.97, 0.92))        # key: top-left, warm
add_light("AREA", (5, -3, 2), 180, (0.75, 0.85, 1.0), 6)    # fill: right, cool
add_light("AREA", (1, 5, 4), 160, (1, 1, 1), 5)             # rim: behind

world = bpy.data.worlds.new("W")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.6, 0.7, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.42
scene.world = world

try:
    scene.render.engine = "BLENDER_EEVEE"
except TypeError:
    scene.render.engine = "BLENDER_EEVEE_NEXT"
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 640
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
try: scene.view_settings.view_transform = "Standard"
except TypeError: pass
try: scene.view_settings.look = "None"
except TypeError: pass

DIR = Vector((0.42, -0.9, 0.3)).normalized()  # the eye: 25 degrees round to the right, a little above
for name, build in ICONS.items():
    if ONLY and name not in ONLY: continue
    CUR = bpy.data.collections.new(name)
    scene.collection.children.link(CUR)
    build()
    bpy.context.view_layer.update()
    # frame it: the bounding sphere of every corner
    pts = [o.matrix_world @ Vector(c) for o in CUR.objects for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    mid = (lo + hi) / 2
    cam.location = mid + DIR * 12
    look_at(cam, mid)
    bpy.context.view_layer.update()
    inv = cam.matrix_world.inverted()
    xs = [(inv @ p).x for p in pts]; ys = [(inv @ p).y for p in pts]
    cam_data.ortho_scale = max(max(xs) - min(xs), max(ys) - min(ys)) * 1.12
    # centre on the projected box
    cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    cam.location += cam.matrix_world.to_3x3() @ Vector((cx, cy, 0))
    scene.render.filepath = f"{OUT}/{name}_raw.png"
    bpy.ops.render.render(write_still=True)
    for o in list(CUR.objects): bpy.data.objects.remove(o, do_unlink=True)
    scene.collection.children.unlink(CUR)
print("DONE")
