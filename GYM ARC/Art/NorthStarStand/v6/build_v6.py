# North Star stand v6 (7 Dec 2026): HIGH-DETAIL showpiece (owner: "low poly is only for things that repeat a lot",
# "ours looks old-roblox, not modern"). Concept: v6/sheet_concept.png (ChatGPT, Gym League layout, North Star palette:
# dark glass + peppermint red / white neon, gold accent). Exploded sheet: v6/sheet_vfx.png.
# 1 unit = 1 stud, Blender Z up, the stand's front faces -Y. Every object is centred on its own pivot (Roblox places
# them by code from the layout table). Smooth shading, bevels, high segment counts.
#   Base / Deck          low dark-glass slabs, rounded corners, bevelled edges
#   BaseNeon / BaseNeonLow / DeckNeon   thin neon tubes (r 0.05) round the slab edges
#   BoardBezel / BoardNeon               square art board 4.2: dark bezel + one thin neon tube (the rainbow inner edge is the SurfaceGui stroke)
#   StatsBezel / StatsNeon               2.7 x 3.9 stats screen frame
#   BuyBody / BuyNeon / BuyNeonBase      tilted BUY screen box, green neon tube round the slope, red neon strip at the base
#   SwirlCore / SwirlMid                 3-arm spiral ribbon, 72 segments, curved section, tapered (white core over red; the soft halo = swirl.png particles)
#   SwirlStar                            raised-centre bevelled 5-point star (portal centre)
#   Ring / RingStar                      smooth floor ring (128 x 12) + small bevelled 4-point star
#   Shard                                bevelled 8-sided crystal
import bpy, bmesh, math, os
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
OBJ = []

def finish(name, bm, smooth=True, angle=40):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    for p in me.polygons: p.use_smooth = smooth
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.radians(angle)
    OBJ.append(ob)
    return ob

def apply_mods(ob):
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.selected_objects: o.select_set(False)
    ob.select_set(True)
    for m in list(ob.modifiers):
        bpy.ops.object.modifier_apply(modifier=m.name)

def rrect(w, d, r, seg=12):
    """rounded rectangle outline (XY), counter-clockwise"""
    pts = []
    cs = [(w / 2 - r, d / 2 - r, 0), (-w / 2 + r, d / 2 - r, 90), (-w / 2 + r, -d / 2 + r, 180), (w / 2 - r, -d / 2 + r, 270)]
    for cx, cy, a0 in cs:
        for i in range(seg + 1):
            a = math.radians(a0 + 90 * i / seg)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts

def slab(name, w, d, h, r, bevel):
    bm = bmesh.new()
    pts = rrect(w, d, r)
    bot = [bm.verts.new((x, y, -h / 2)) for x, y in pts]
    top = [bm.verts.new((x, y, h / 2)) for x, y in pts]
    bm.faces.new(top); bm.faces.new(list(reversed(bot)))
    n = len(pts)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((bot[i], bot[j], top[j], top[i]))
    ob = finish(name, bm, angle=35)
    m = ob.modifiers.new("b", "BEVEL"); m.width = bevel; m.segments = 3; m.limit_method = "ANGLE"; m.angle_limit = math.radians(60)
    apply_mods(ob)
    return ob

def tube(name, path, r, sides=10, closed=True):
    """round tube along a polyline (list of Vector)"""
    bm = bmesh.new()
    n = len(path)
    rings = []
    for i, p in enumerate(path):
        a = path[(i - 1) % n] if (closed or i > 0) else path[i]
        b = path[(i + 1) % n] if (closed or i < n - 1) else path[i]
        t = (b - a).normalized()
        up = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((0, 1, 0))
        u = t.cross(up).normalized(); v = t.cross(u).normalized()
        rings.append([bm.verts.new(p + (u * math.cos(2 * math.pi * k / sides) + v * math.sin(2 * math.pi * k / sides)) * r) for k in range(sides)])
    for i in range(n if closed else n - 1):
        A, B = rings[i], rings[(i + 1) % n]
        for k in range(sides):
            bm.faces.new((A[k], A[(k + 1) % sides], B[(k + 1) % sides], B[k]))
    if not closed:
        bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
    return finish(name, bm, angle=80)

def rrect_path(w, d, r, z=0.0, seg=12, plane="XY"):
    out = []
    for x, y in rrect(w, d, r, seg):
        out.append(Vector((x, y, z)) if plane == "XY" else Vector((x, z, y)))
    return out

def star(name, R, r, k, depth, bevel, seg=3):
    """classic bevelled star (X/Z plane, faces -Y): raised centre ridge front and back, bevelled rim"""
    bm = bmesh.new()
    pts = [((R if i % 2 == 0 else r) * math.cos(math.pi / 2 + math.pi * i / k), (R if i % 2 == 0 else r) * math.sin(math.pi / 2 + math.pi * i / k)) for i in range(2 * k)]
    n = len(pts)
    f = [bm.verts.new((x, -depth * 0.25, z)) for x, z in pts]
    b = [bm.verts.new((x, depth * 0.25, z)) for x, z in pts]
    cf = bm.verts.new((0, -depth, 0)); cb = bm.verts.new((0, depth, 0))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((f[j], f[i], cf)); bm.faces.new((b[i], b[j], cb))
        bm.faces.new((f[i], f[j], b[j], b[i]))
    ob = finish(name, bm, smooth=True, angle=20)
    m = ob.modifiers.new("b", "BEVEL"); m.width = bevel; m.segments = seg; m.limit_method = "ANGLE"; m.angle_limit = math.radians(25)
    apply_mods(ob)
    return ob

# ---------------- platform (dark glass)
slab("Base", 10.6, 9.0, 0.28, 0.7, 0.05)
slab("Deck", 7.0, 5.2, 0.22, 0.55, 0.04)
tube("BaseNeon", rrect_path(10.6 - 0.02, 9.0 - 0.02, 0.69, 0.13, 10), 0.05, 8)
tube("BaseNeonLow", rrect_path(10.75, 9.15, 0.76, -0.09, 10), 0.04, 6)
tube("DeckNeon", rrect_path(7.0 - 0.02, 5.2 - 0.02, 0.54, 0.10, 10), 0.045, 8)

# ---------------- boards (X/Z plane, front = -Y)
def bezel(name, w, h, d, r, bevel):
    ob = slab(name, w, h, d, r, bevel)
    ob.rotation_euler = (math.radians(90), 0, 0)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.select_all(action="DESELECT"); ob.select_set(True)
    bpy.ops.object.transform_apply(rotation=True)
    return ob
bezel("BoardBezel", 4.2, 4.2, 0.22, 0.28, 0.05)
tube("BoardNeon", rrect_path(4.2 - 0.16, 4.2 - 0.16, 0.22, -0.12, 14, "XZ"), 0.07, 12)
bezel("StatsBezel", 2.7, 3.9, 0.2, 0.22, 0.04)
tube("StatsNeon", rrect_path(2.7 - 0.14, 3.9 - 0.14, 0.18, -0.11, 14, "XZ"), 0.05, 10)

# ---------------- BUY screen box: profile in Y/Z (front low, back high), extruded along X
def buy_body(name, w, d, hf, hb, bevel):
    bm = bmesh.new()
    prof = [(-d / 2, 0), (d / 2, 0), (d / 2, hb), (-d / 2, hf)]
    L = [bm.verts.new((-w / 2, y, z)) for y, z in prof]
    R = [bm.verts.new((w / 2, y, z)) for y, z in prof]
    bm.faces.new(L); bm.faces.new(list(reversed(R)))
    for i in range(4):
        j = (i + 1) % 4
        bm.faces.new((L[j], L[i], R[i], R[j]))
    ob = finish(name, bm, angle=35)
    m = ob.modifiers.new("b", "BEVEL"); m.width = bevel; m.segments = 4; m.limit_method = "ANGLE"
    apply_mods(ob)
    return ob
buy_body("BuyBody", 2.8, 1.7, 0.55, 1.05, 0.07)
# neon tube round the slope face (slope from (y=-0.85, z=0.55) to (y=0.85, z=1.05))
sl = Vector((0, 1.7, 0.5)).normalized(); nrm = Vector((0, -0.5, 1.7)).normalized()
mid = Vector((0, 0, 0.80)) + nrm * 0.03
path = []
for x, s in rrect(2.8 - 0.22, math.hypot(1.7, 0.5) - 0.22, 0.12, 10):
    path.append(mid + Vector((x, 0, 0)) + sl * s)
tube("BuyNeon", path, 0.045, 10)
tube("BuyNeonBase", [Vector((x, y, 0.16)) for x, y in rrect(2.8 + 0.02, 1.7 + 0.02, 0.08, 6)], 0.035, 8)

# ---------------- swirl ribbons (X/Z plane): 3 arms, log spiral r 0.35 -> 2.6, 160 segments, curved section
def swirl(name, wscale, thick, z_off, across=4, seg=64):
    """front = curved section of `across` verts; back = one flat strip (keeps real thickness, half the tris)"""
    bm = bmesh.new()
    arms = 4
    for a in range(arms):
        rows = []
        for i in range(seg + 1):
            t = i / seg
            th = a * 2 * math.pi / arms + t * 3.4
            rr = 0.35 + 2.25 * t ** 0.85
            c = Vector((rr * math.cos(th), 0, rr * math.sin(th)))
            outw = Vector((math.cos(th), 0, math.sin(th)))
            w = wscale * (0.06 + 0.55 * math.sin(math.pi * min(1, t * 1.15)) ** 0.9 * (1 - t) ** 0.35)
            row = []
            for k in range(across):
                s = (k / (across - 1)) * 2 - 1
                bow = (1 - s * s) * thick
                row.append(bm.verts.new(c + outw * (s * w) + Vector((0, -bow + z_off, 0))))
            back = (bm.verts.new(row[0].co + Vector((0, thick * 0.6, 0))), bm.verts.new(row[-1].co + Vector((0, thick * 0.6, 0))))
            rows.append((row, back))
        for i in range(seg):
            f0, b0 = rows[i]; f1, b1 = rows[i + 1]
            for k in range(across - 1):
                bm.faces.new((f0[k], f0[k + 1], f1[k + 1], f1[k]))
            bm.faces.new((b0[0], b1[0], b1[1], b0[1]))
            bm.faces.new((f0[0], f1[0], b1[0], b0[0]))
            bm.faces.new((f0[-1], b0[1], b1[1], f1[-1]))
        f, b = rows[0]; bm.faces.new(f + [b[1], b[0]])
        f, b = rows[-1]; bm.faces.new(list(reversed(f)) + [b[0], b[1]])
    return finish(name, bm, angle=60)
swirl("SwirlCore", 0.45, 0.03, -0.05, across=2)
swirl("SwirlMid", 1.25, 0.05, 0.0, across=3)
star("SwirlStar", 0.62, 0.28, 5, 0.2, 0.025, seg=2)

# ---------------- floor ring + stars, shard
bm = bmesh.new()
bmesh.ops.create_circle(bm, cap_ends=False, radius=2.4, segments=128)
ring = finish("Ring", bm)
bpy.ops.object.select_all(action="DESELECT")
ring.select_set(True); bpy.context.view_layer.objects.active = ring
bpy.data.objects.remove(ring); OBJ.remove(ring)
path = [Vector((2.4 * math.cos(2 * math.pi * i / 128), 2.4 * math.sin(2 * math.pi * i / 128), 0)) for i in range(128)]
tube("Ring", path, 0.1, 8)
star("RingStar", 0.32, 0.1, 4, 0.08, 0.012, seg=1)

def shard(name, h, rad, sides=8):
    bm = bmesh.new()
    top = bm.verts.new((0, 0, h * 0.36)); bot = bm.verts.new((0, 0, -h * 0.64))
    mid = [bm.verts.new((rad * math.cos(2 * math.pi * i / sides) * (1.0 if i % 2 == 0 else 0.86), rad * math.sin(2 * math.pi * i / sides), 0.05 * (i % 2))) for i in range(sides)]
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((mid[i], mid[j], top)); bm.faces.new((mid[j], mid[i], bot))
    ob = finish(name, bm, smooth=True, angle=30)
    m = ob.modifiers.new("b", "BEVEL"); m.width = 0.03; m.segments = 3
    apply_mods(ob)
    return ob
shard("Shard", 1.6, 0.26)

# ---------------- export + stats
tris = {}
for ob in OBJ:
    ob.data.calc_loop_triangles()
    tris[ob.name] = len(ob.data.loop_triangles)
print("TRIS", sum(tris.values()), tris)
bpy.ops.object.select_all(action="DESELECT")
for ob in OBJ: ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "NorthStarStand_v6.glb"), use_selection=True, export_format="GLB", export_yup=True, export_materials="NONE")
import json
json.dump(tris, open(os.path.join(HERE, "tris.json"), "w"), indent=1)
