# GYM ARC Coach Dex storefront SIGN (8 Dec 2026). Owner on the flat SurfaceGui plaque: "this is very placeholder".
# A real hanging sign: extruded 3D letters (gold face, orange return, dark outline layer), a shaped steel backer with a
# chamfered edge and hex bolts (banner silhouette, pointed ends), a weight-plate emblem breaking the left edge, marquee
# bulbs along the top/bottom edges, ceiling rods with clamps, and a separate services plate with raised letters.
# Headless: blender -b --factory-startup --python build_dexsign.py -> DexSign.glb + gate/sign_*.png
# Same frame as build_dexshop.py: 1 unit = 1 stud, origin = floor at the shop centre on the wall face, +X = door side
# (viewer's right), -Y = front, Z = up. Studio: world = (20.5 - X, Z, -4.2 + Y). Ceiling at Z 16.
import bpy, bmesh, math, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
FONT_TITLE = "C:/Users/kaung/AppData/Local/Roblox/Versions/version-11f155f3450f4c8e/content/fonts/LuckiestGuy-Regular.ttf"
FONT_SUB = "C:/Windows/Fonts/ariblk.ttf"

def hexc(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c) + (1,)

COL = {
    "SignSteel": "2c3036", "SignBevel": "7d848f", "Bolt": "b4bac2", "LetterFace": "ffc23a", "LetterSide": "c8641c",
    "LetterOutline": "2a1606", "Glow": "ffd98a", "Socket": "1d1e22", "PlateRed": "d6343a", "PlateRim": "8f1d22",
    "Hub": "aab1ba", "Hole": "141416", "Rod": "6c727c", "SubPlate": "23262b", "SubFace": "fbf4e4", "SubSide": "b9a684",
}
COL = {k: hexc(v) for k, v in COL.items()}

class Acc:
    def __init__(s): s.v, s.f = [], []
    def add(s, verts, faces, orient=True):
        if orient:  # v2: orient this closed primitive outward HERE (a guess on the open colour piece later flipped faces)
            bm = bmesh.new(); vv = [bm.verts.new(tuple(v)) for v in verts]
            for fc in faces:
                try: bm.faces.new([vv[i] for i in fc])
                except ValueError: pass
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            verts = [tuple(v.co) for v in bm.verts]; faces = [[v.index for v in f.verts] for f in bm.faces]; bm.free()
        o = len(s.v); s.v += [tuple(v) for v in verts]; s.f += [tuple(i + o for i in fc) for fc in faces]
A = {k: Acc() for k in COL}
A["Hidden"] = Acc()

def box(c, x0, x1, y0, y1, z0, z1):
    x0, x1 = min(x0, x1), max(x0, x1); y0, y1 = min(y0, y1), max(y0, y1); z0, z1 = min(z0, z1), max(z0, z1)
    v = [(x, y, z) for z in (z0, z1) for y in (y0, y1) for x in (x0, x1)]
    A[c].add(v, [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)])

def ycyl(c, x, z, y0, y1, r, n=8, r1=None, rot=0.5):
    """faceted cylinder along Y (a disc facing the front), optional taper r1 at y1"""
    r1 = r if r1 is None else r1
    v = [(x + rr * math.cos(2 * math.pi * (i + rot) / n), yy, z + rr * math.sin(2 * math.pi * (i + rot) / n))
         for yy, rr in ((y0, r), (y1, r1)) for i in range(n)]
    f = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))]
    A[c].add(v, f)

def ring(c, x, z, y0, y1, r0, r1, n=16):
    """flat annulus (raised rim) along Y between radii r0 < r1"""
    pts = lambda r, yy: [(x + r * math.cos(2 * math.pi * (i + 0.5) / n), yy, z + r * math.sin(2 * math.pi * (i + 0.5) / n)) for i in range(n)]
    v = pts(r1, y0) + pts(r1, y1) + pts(r0, y0) + pts(r0, y1)
    f = []
    for i in range(n):
        j = (i + 1) % n
        f += [(i, j, n + j, n + i), (2 * n + j, 2 * n + i, 3 * n + i, 3 * n + j), (n + i, n + j, 3 * n + j, 3 * n + i), (j, i, 2 * n + i, 2 * n + j)]
    A[c].add(v, f)

def zcyl(c, x, y, z0, z1, r, n=6):
    v = [(x + r * math.cos(2 * math.pi * i / n), y + r * math.sin(2 * math.pi * i / n), zz) for zz in (z0, z1) for i in range(n)]
    A[c].add(v, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))])

def ico(c, p, r, sub=0):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    A[c].add([v.co + Vector(p) for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces]); bm.free()

def dump_bm(bm, pick):
    """faces of a bmesh into accumulators; pick(normal) -> colour"""
    bm.normal_update()
    for f in bm.faces:
        A[pick(f.normal)].add([v.co.copy() for v in f.verts], [tuple(range(len(f.verts)))], orient=False)

def panel(poly, yb, yf, chamfer, yc, face, bevel):
    """a shaped panel: polygon (x,z) from yb (back) to yf (front edge), a chamfer ring up to the inset front face at yc.
    v2: built explicitly CLOSED (the old extrude kept a duplicate face and the steel front came out back-facing)."""
    from mathutils.geometry import tessellate_polygon
    bm = bmesh.new()
    P = [Vector((x, 0, z)) for x, z in poly]
    cx = sum(p.x for p in P) / len(P); cz = sum(p.z for p in P) / len(P)
    # inset polygon: move each corner inward along the bisector so both edges move by `chamfer`
    n = len(P); IN = []
    for i in range(n):
        a, b, c = P[i - 1], P[i], P[(i + 1) % n]
        def nrm(u, v):
            d = (v - u).normalized(); m = Vector((-d.z, 0, d.x))
            return m if m.dot(Vector((cx, 0, cz)) - u) > 0 else -m
        n1, n2 = nrm(a, b), nrm(b, c); bis = (n1 + n2).normalized()
        IN.append(b + bis * (chamfer / max(0.2, bis.dot(n1))))
    back = [bm.verts.new((p.x, yb, p.z)) for p in P]
    edge = [bm.verts.new((p.x, yf, p.z)) for p in P]
    inner = [bm.verts.new((p.x, yc, p.z)) for p in IN]
    tri = tessellate_polygon([[(p.x, p.z, 0) for p in P]])
    for t in tri:
        bm.faces.new([back[i] for i in t]); bm.faces.new([inner[i] for i in t])
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([back[i], back[j], edge[j], edge[i]])
        bm.faces.new([edge[i], edge[j], inner[j], inner[i]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)   # closed solid: reliable
    bad = sum(1 for e in bm.edges if not e.is_manifold)
    print("PANEL", face, "non-manifold", bad)
    def pick(nn):
        if nn.y < -0.97: return face
        if nn.y < -0.2: return bevel
        return face
    dump_bm(bm, pick); bm.free()

GLYPHS = None
def glyph_solid(key, yfront, depth, face, side):
    """v2 letters (owner: letters looked shattered in game): clean shapely glyph polygons from letters/glyphs.json
    (union of the font fill, constrained-Delaunay caps, true-offset outline), extruded into WATERTIGHT solids."""
    global GLYPHS
    import json
    if GLYPHS is None: GLYPHS = json.load(open(os.path.join(HERE, "letters", "glyphs.json")))
    bm = bmesh.new(); vmap = {}
    def V(x, z, y):
        k = (round(x, 5), round(z, 5), round(y, 5))
        if k not in vmap: vmap[k] = bm.verts.new((x, y, z))
        return vmap[k]
    yb = yfront + depth
    for p in GLYPHS[key]:
        for t in p["tris"]:
            for yy, order in ((yfront, t), (yb, t[::-1])):
                try: bm.faces.new([V(a, b, yy) for a, b in order])
                except ValueError: pass
        for r in [p["ext"]] + p["holes"]:
            for i in range(len(r)):
                a, b = r[i], r[(i + 1) % len(r)]
                try: bm.faces.new([V(a[0], a[1], yfront), V(a[0], a[1], yb), V(b[0], b[1], yb), V(b[0], b[1], yfront)])
                except ValueError: pass
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bad = sum(1 for e in bm.edges if not e.is_manifold)
    print("GLYPH", key, "faces", len(bm.faces), "non-manifold edges", bad)
    dump_bm(bm, lambda n: face if n.y < -0.9 else ("Hidden" if n.y > 0.9 else side)); bm.free()

def text_mesh(body, font, height, maxw, cx, cz, yfront, depth, offset=0.0, bevel=0.0, size=None):
    """extruded text facing -Y, front at yfront, back at yfront + depth; returns the bmesh (world coords)"""
    cu = bpy.data.curves.new("T", "FONT"); cu.body = body; cu.font = bpy.data.fonts.load(font, check_existing=True)
    cu.align_x = "CENTER"; cu.align_y = "CENTER"; cu.resolution_u = 2
    ob = bpy.data.objects.new("T", cu); bpy.context.scene.collection.objects.link(ob)
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]
    w, h = max(xs) - min(xs), max(ys) - min(ys)
    s = size or min(height / h, maxw / w)
    bpy.data.meshes.remove(me)
    cu.offset = offset; cu.size = s; cu.extrude = depth / 2; cu.bevel_depth = bevel; cu.bevel_resolution = 0
    dg = bpy.context.evaluated_depsgraph_get(); dg.update()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]
    mx, my = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    bm = bmesh.new(); bm.from_mesh(me)
    for v in bm.verts:           # local x -> X, local y -> Z, local z (+ = front) -> -Y
        x, y, z = v.co
        v.co = Vector((cx + (x - mx), yfront + depth / 2 - z, cz + (y - my)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bpy.data.meshes.remove(me); bpy.data.objects.remove(ob); bpy.data.curves.remove(cu)
    return bm, w * s, h * s, s


# ------------------------------------------------------------------ layout
YB, YF, YC = -1.95, -2.18, -2.30           # backer back / front edge / chamfered front face
ZB, ZT, ZM = 11.75, 14.75, 13.25           # backer bottom / top / middle
XL, XR, TIP = -7.4, 7.4, 0.8               # straight edges end, pointed ends stick out by TIP
EM_X, EM_R = -7.35, 1.8                    # weight-plate emblem (breaks the left edge)
TX0, TX1 = EM_X + EM_R + 0.35, XR + 0.1    # the letters' span
SUB = dict(x0=-4.3, x1=5.9, z0=10.62, z1=11.42)

def build():
    # backer: a banner with pointed ends, chamfered front edge (lighter steel)
    poly = [(XL, ZB), (XR, ZB), (XR + TIP, ZM), (XR, ZT), (XL, ZT), (XL - TIP, ZM)]
    panel(poly, YB, YF, 0.2, YC, "SignSteel", "SignBevel")
    # hex bolts on the chamfer band near the right tip and along the edges
    for (x, z) in ((XR - 0.05, ZB + 0.45), (XR - 0.05, ZT - 0.45), (XR + 0.42, ZM), (-4.6, ZB + 0.12), (-4.6, ZT - 0.12)):
        ycyl("Bolt", x, z, YC + 0.02, YC - 0.1, 0.11, 6, 0.08)
    # weight-plate emblem: red plate, dark raised rims, steel hub, dark hole, 4 hub bolts
    ex, ez = EM_X, ZM
    ycyl("PlateRed", ex, ez, YF + 0.05, -2.52, EM_R, 16)
    ring("PlateRim", ex, ez, -2.5, -2.66, EM_R - 0.32, EM_R + 0.02, 16)
    ring("PlateRim", ex, ez, -2.5, -2.6, 0.82, 1.0, 16)
    ycyl("Hub", ex, ez, -2.5, -2.76, 0.56, 10, 0.5)
    ycyl("Hole", ex, ez, -2.7, -2.78, 0.22, 10)
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        ycyl("Bolt", ex + 0.72 * math.cos(a) * 0 + 1.25 * math.cos(a), ez + 1.25 * math.sin(a), -2.5, -2.6, 0.09, 6)
    # the letters: gold face + orange return, a dark outline layer just behind them
    cx = (TX0 + TX1) / 2
    glyph_solid("title", -2.72, 0.42, "LetterFace", "LetterSide")
    glyph_solid("title_outline", -2.5, 0.22, "LetterOutline", "LetterOutline")
    # marquee bulbs + sockets along the straight top and bottom edges (skip the rod clamps)
    n = 0
    for zrow in (ZT - 0.2, ZB + 0.2):
        x = TX0 + 0.05
        while x <= XR - 0.25:
            if zrow < ZM or all(abs(x - rx) > 0.45 for rx in RODS):
                ycyl("Socket", x, zrow, YC + 0.02, YC - 0.07, 0.12, 6)
                ico("Glow", (x, YC - 0.16, zrow), 0.13, 1)
                n += 1
            x += 0.6
    print("BULBS", n)
    # hanging hardware: a clamp over the backer's top edge, a rod, a ceiling plate
    for rx in RODS:
        box("Rod", rx - 0.2, rx + 0.2, YB + 0.06, YC - 0.06, ZT - 0.25, ZT + 0.15)
        zcyl("Rod", rx, (YB + YC) / 2, ZT + 0.15, 15.9, 0.07, 6)
        box("Rod", rx - 0.3, rx + 0.3, (YB + YC) / 2 - 0.3, (YB + YC) / 2 + 0.3, 15.9, 15.99)
        ycyl("Bolt", rx, ZT - 0.05, YC - 0.06, YC - 0.14, 0.07, 6)
    # services plate: hung under the backer by two short links, raised cream letters
    s = SUB
    c = 0.18
    sp = [(s["x0"] + c, s["z0"]), (s["x1"] - c, s["z0"]), (s["x1"], s["z0"] + c), (s["x1"], s["z1"] - c),
          (s["x1"] - c, s["z1"]), (s["x0"] + c, s["z1"]), (s["x0"], s["z1"] - c), (s["x0"], s["z0"] + c)]
    panel(sp, -2.0, -2.18, 0.1, -2.26, "SubPlate", "SignBevel")
    for x in (s["x0"] + 1.4, s["x1"] - 1.4):
        zcyl("Rod", x, -2.1, s["z1"] - 0.05, ZB + 0.05, 0.05, 6)
    for x in (s["x0"] + 0.32, s["x1"] - 0.32):
        ycyl("Bolt", x, (s["z0"] + s["z1"]) / 2, -2.24, -2.33, 0.08, 6)
    glyph_solid("sub", -2.36, 0.12, "SubFace", "SubSide")

RODS = (-3.9, 5.2)


def make(sc, name, acc):
    me = bpy.data.meshes.new("SG_" + name); me.from_pydata(acc.v, [], acc.f); me.validate()
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    o = bpy.data.objects.new("SG_" + name, me); o["dex_part"] = "sign"
    m = bpy.data.materials.new("SG_" + name); m.use_nodes = True
    next(nd for nd in m.node_tree.nodes if nd.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = COL[name]
    m.diffuse_color = COL[name]
    o.data.materials.append(m); sc.collection.objects.link(o)
    return o


def main():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
    sc = bpy.context.scene
    build()
    objs = [make(sc, k, a) for k, a in A.items() if a.v and k != "Hidden"]
    tot = sum(len(p.vertices) - 2 for o in objs for p in o.data.polygons)
    print("PARTS", len(objs), "TRIS", tot)
    from mathutils.bvhtree import BVHTree
    allv, allf = [], []
    for o in objs:
        off = len(allv); allv += [v.co.copy() for v in o.data.vertices]; allf += [[i + off for i in p.vertices] for p in o.data.polygons]
    bvh = BVHTree.FromPolygons(allv, allf)
    hits = back = 0
    for ix in range(-180, 181):
        for iz in range(100, 161):
            loc, nrm, idx, d = bvh.ray_cast(Vector((ix * 0.05, -20, iz * 0.1)), Vector((0, 1, 0)))
            if loc is None: continue
            hits += 1
            if nrm.y > 0.3 and abs(nrm.x) < 0.8 and abs(nrm.z) < 0.8: back += 1  # side grazes of thin rods excluded
    print("FRONT RAY GATE hits", hits, "back-facing", back)
    os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
    cam = bpy.data.objects.new("GateCam", bpy.data.cameras.new("GateCam")); sc.collection.objects.link(cam); sc.camera = cam
    sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "MATERIAL"
    sc.render.resolution_percentage = 100
    sc.world = bpy.data.worlds.new("W"); sc.world.color = (0.55, 0.32, 0.25)
    views = (("sign_front", "ORTHO", 19, (0, -40, 13.0), (math.pi / 2, 0, 0), "MATERIAL"),
             ("sign_three", "PERSP", 0, (-8, -14, 8.5), None, "MATERIAL"),
             ("sign_side", "ORTHO", 8, (30, -2.2, 13.0), (math.pi / 2, 0, math.pi / 2), "MATERIAL"),
             ("sign_grey", "PERSP", 0, (-8, -14, 8.5), None, "SINGLE"))
    for name, kind, scale, loc, rot, ct in views:
        sc.render.resolution_x, sc.render.resolution_y = 1200, 700
        sc.display.shading.color_type = ct
        cam.data.type = kind
        if kind == "ORTHO": cam.data.ortho_scale = scale
        else: cam.data.lens = 28
        cam.location = loc
        if rot is None: cam.rotation_euler = (Vector((0.5, -2.2, 12.8)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        else: cam.rotation_euler = rot
        sc.render.filepath = os.path.join(HERE, "gate", name + ".png"); bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam, do_unlink=True)
    for o in sc.objects: o.select_set(o.get("dex_part") == "sign")
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "DexSign.glb"), use_selection=True, export_format="GLB", export_yup=True)
    vs = [o.matrix_world @ v.co for o in sc.objects if o.get("dex_part") == "sign" for v in o.data.vertices]
    print("BBOX min", [round(min(v[i] for v in vs), 3) for i in range(3)], "max", [round(max(v[i] for v in vs), 3) for i in range(3)])

main()
