# v2 (30 Nov 2026, owner: "this is so ugly"; ChatGPT + Gemini review): the face is 85 px taller (2.4:1, was 3.6:1), the
# snow cap is 30% thinner and sits ON the frame (not over the face), drips 60% shorter, the neon strip is gone, the gold
# frame has a darker inner chamfer, up-facing ice facets are their own lighter part. Also writes TitanSign_v2.json
# (triangles per part, Roblox axes) for the script import.
# GYM ARC Frost Titan sign, from sheet.png (FRONT x 95-908, SIDE centre x 1165, TOP, EXPLODED: ice frame, gold bevel,
# navy panel, glow strip, snow cap, crystal crown, icicles, posts, snow mound). Replaces Xmas.Yard.TitanPedestal.TitanSign.
# Headless: blender -b --factory-startup --python build_sign.py -> TitanSign_v2.glb + gate/front.png, gate/side.png
# 1 unit = 100 sheet px. Origin = bottom centre. Front = -Y. One object per colour = one MeshPart. Low-poly faceted style.
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix
HERE = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\TitanSign"
CX, GY, S = 500, 557, 1 / 100
X = lambda px: (px - CX) * S
Z = lambda py: (GY - py) * S
UP = 85
ZU = lambda py: Z(py - UP)   # everything above the face moves up with its taller top
COL = {"Ice": (0.42, 0.70, 0.90, 1), "IceLight": (0.77, 0.95, 1.0, 1), "Navy": (0.07, 0.09, 0.26, 1), "Gold": (1.0, 0.80, 0.25, 1),
       "GoldDark": (0.73, 0.49, 0.09, 1), "Snow": (0.95, 0.97, 1.0, 1)}
V = {k: [] for k in COL}; F = {k: [] for k in COL}
rng = random.Random(7)

def add(c, verts, faces):
    o = len(V[c]); V[c] += [tuple(v) for v in verts]; F[c] += [tuple(i + o for i in f) for f in faces]

def octagon(x0, x1, z0, z1, cut):
    return [(x0 + cut, z0), (x1 - cut, z0), (x1, z0 + cut), (x1, z1 - cut), (x1 - cut, z1), (x0 + cut, z1), (x0, z1 - cut), (x0, z0 + cut)]

def slab(c, pts, yf, yb):
    """convex polygon (x,z) extruded from y=yf (front) to y=yb (back)."""
    n = len(pts); fr = [Vector((x, yf, z)) for x, z in pts]; bk = [Vector((x, yb, z)) for x, z in pts]
    add(c, fr + bk, [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)])

def ring(c, outer, inner, loops):
    """closed ring solid between two octagons; loops = [(t, y)] with t 0 = outer edge .. 1 = inner edge, front to back order:
    goes outer-back -> ... -> inner-back; the back faces are closed by the last-first strip."""
    rows = []
    for t, y in loops:
        rows.append([Vector((o[0] + (i[0] - o[0]) * t, y, o[1] + (i[1] - o[1]) * t)) for o, i in zip(outer, inner)])
    n = len(outer); m = len(rows); verts = [v for r in rows for v in r]; faces = []
    for k in range(m):
        k2 = (k + 1) % m
        faces += [(k * n + j, k * n + (j + 1) % n, k2 * n + (j + 1) % n, k2 * n + j) for j in range(n)]
    add(c, verts, faces)

def crystal(c, base, d, length, r, sides=6, spin=0.0):
    """faceted crystal: ring at base, ring at 65% (slightly wider), point at the tip; base buried in its host."""
    d = Vector(d).normalized(); a = d.orthogonal().normalized(); b = d.cross(a)
    def rg(t, rr):
        return [base + d * (length * t) + (a * math.cos(spin + 2 * math.pi * i / sides) + b * math.sin(spin + 2 * math.pi * i / sides)) * rr * (1 + rng.uniform(-0.06, 0.06)) for i in range(sides)]
    verts = rg(0, r * 0.85) + rg(0.65, r) + [base + d * length]
    s = sides
    faces = [tuple(range(s - 1, -1, -1))] + [(i, (i + 1) % s, s + (i + 1) % s, s + i) for i in range(s)] + [(s + i, s + (i + 1) % s, 2 * s) for i in range(s)]
    add(c, verts, faces)

def cone(c, top, tip_z, r, sides=6):
    """hanging icicle: ring at top, ring at 35% (fattest), tip below."""
    verts = []
    for t, rr in ((0, r * 0.9), (0.35, r)):
        z = top.z + (tip_z - top.z) * t
        verts += [Vector((top.x + rr * math.cos(2 * math.pi * i / sides + 0.3), top.y + rr * math.sin(2 * math.pi * i / sides + 0.3), z)) for i in range(sides)]
    verts.append(Vector((top.x, top.y, tip_z)))
    s = sides
    add(c, verts, [tuple(range(s))] + [(i, s + i, s + (i + 1) % s, (i + 1) % s) for i in range(s)] + [(s + (i + 1) % s, s + i, 2 * s) for i in range(s)])

def strip(c, cols, sections):
    """loft along x: cols = [(x, profile)] where profile = [(y, z)] around the section (same count, closed); ends capped."""
    n = len(sections(cols[0])); rows = [[Vector((x, y, z)) for y, z in sections((x, p))] for x, p in cols]
    verts = [v for r in rows for v in r]; m = len(rows)
    faces = [tuple(range(n - 1, -1, -1)), tuple(range((m - 1) * n, m * n))]
    for k in range(m - 1):
        faces += [(k * n + j, (k + 1) * n + j, (k + 1) * n + (j + 1) % n, k * n + (j + 1) % n) for j in range(n)]
    add(c, verts, faces)

# --- ice frame: an octagon ring with a faceted front ridge (FRONT: outer x 130-870, z top 165 / bottom 410; opening = gold)
outer = octagon(X(130), X(870), Z(410), ZU(165), 0.42)
inner = octagon(X(186), X(814), Z(366), ZU(178), 0.34)
ring("Ice", outer, inner, [(0, 0.47), (0, -0.36), (0.45, -0.50), (1, -0.36), (1, 0.30)])
# side crystal clusters (FRONT x 95-210, y 215-400), mirrored
for sx in (-1, 1):
    for bz, dx, dz, ln, r in ((Z(255 - UP * 0.9), 1, 0.30, 1.0, 0.34), (Z(310 - UP * 0.45), 1, -0.05, 0.85, 0.30), (Z(365), 0.85, -0.45, 0.7, 0.26)):
        crystal("Ice", Vector((sx * 3.25, 0.02, bz)), (sx * dx, 0, dz), ln, r, spin=0.4)
# --- gold bevel ring + navy panel (recessed) + glow strip along the panel bottom
gin = octagon(X(198), X(802), Z(355), ZU(188), 0.27)
ring("Gold", inner, gin, [(0, 0.25), (0, -0.36), (0.55, -0.36), (0.55, 0.25)])
ring("GoldDark", inner, gin, [(0.55, 0.25), (0.55, -0.36), (1, -0.27), (1, 0.25)])
slab("Navy", gin, -0.24, 0.24)
# --- crystal crown (FRONT: centre x 465-545 y 11-128; sides x 400-460 / 548-610 up to y 50)
crystal("Ice", Vector((0, 0, ZU(150))), (0, 0, 1), Z(11) - Z(150), 0.42, spin=0.5)
for sx in (-1, 1):
    crystal("Ice", Vector((sx * 0.62, 0, ZU(140))), (sx * 0.42, 0, 1), 0.98, 0.31, spin=0.5)
# --- icicles (FRONT tips x 323/407/503/598/681)
for px, tip in ((323, 458), (407, 457), (503, 485), (598, 457), (681, 453)):
    cone("Ice", Vector((X(px), -0.05, Z(395))), Z(tip), 0.33 if px == 503 else 0.25)
# --- snow cap: lumpy top (measured profile), drips down the front, overhangs front and back
top = [(122, 160), (160, 117), (200, 106), (240, 99), (280, 94), (320, 98), (360, 102), (400, 107), (440, 127), (480, 120),
       (520, 123), (560, 127), (600, 115), (640, 104), (680, 100), (720, 96), (760, 95), (800, 108), (840, 121), (868, 160)]
def cap_sec(col):
    x, zt = col; zb = ZU(178) if -3.6 < x < 3.6 else zt - 0.25
    j = rng.uniform(-0.04, 0.04)
    return [(0.66, zb), (0.58, zt - 0.08 + j), (0.23, zt + j), (-0.22, zt - 0.02), (-0.50, zt - 0.16), (-0.56, zb + 0.12), (-0.48, zb)]
strip("Snow", [(X(px), ZU(178 - (196 - py) * 0.7)) for px, py in top], cap_sec)
for px, ln in ((307, 0.42), (452, 0.26), (705, 0.40), (180, 0.3), (830, 0.28)):          # soft drips on the cap's front edge
    cone("Snow", Vector((X(px), -0.44, ZU(178) + 0.1)), ZU(178) - ln * 0.4, 0.17, sides=6)
# --- posts with gold bands (FRONT x 223-289 / 711-777, band y 441-466), sunk into the mound
for sx in (-1, 1):
    cx = sx * X(744); w, d, ch = 0.33, 0.28, 0.08
    sec = [(cx - w + ch, -d), (cx + w - ch, -d), (cx + w, -d + ch), (cx + w, d - ch), (cx + w - ch, d), (cx - w + ch, d), (cx - w, d - ch), (cx - w, -d + ch)]
    for c, z0, z1, g in (("Navy", 0.25, Z(405), 0), ("Gold", Z(466), Z(441), 0.05)):
        pts = [(x + math.copysign(g, x - cx), y + math.copysign(g, y), ) for x, y in sec]
        bot = [Vector((x, y, z0)) for x, y in pts]; tp = [Vector((x, y, z1)) for x, y in pts]
        add(c, bot + tp, [tuple(range(7, -1, -1)), tuple(range(8, 16))] + [(i, (i + 1) % 8, 8 + (i + 1) % 8, 8 + i) for i in range(8)])
# --- snow mound (FRONT x 148-855, top y ~488-520; SIDE depth x 1080-1255)
mound = [(148, 552), (190, 520), (260, 500), (330, 506), (400, 497), (470, 508), (540, 496), (610, 503), (680, 490), (750, 495), (810, 512), (855, 552)]
def mound_sec(col):
    x, zt = col; j = rng.uniform(-0.03, 0.03)
    return [(0.88, 0.0), (0.62, zt * 0.7 + j), (0.25, zt), (-0.25, zt - j), (-0.62, zt * 0.7), (-0.88, 0.0)]
strip("Snow", [(X(px), Z(py)) for px, py in mound], mound_sec)

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene; tot = 0; DUMP = {}
for c in COL:
    me = bpy.data.meshes.new("TS_" + c); me.from_pydata(V[c], [], F[c]); me.validate()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if c == "Ice":   # the up-facing facets become IceLight
        for f in [f for f in bm.faces if f.normal.z > 0.42]:
            vs = [v.co.copy() for v in f.verts]; o0 = len(V["IceLight"]); V["IceLight"] += [tuple(v) for v in vs]; F["IceLight"].append((o0, o0 + 1, o0 + 2))
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.normal.z > 0.42], context="FACES")
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    o = bpy.data.objects.new(c, me); o["xmas_part"] = "sign"
    mt = bpy.data.materials.new("TS_" + c); mt.use_nodes = True
    next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = COL[c]; mt.diffuse_color = COL[c]
    me.materials.append(mt); sc.collection.objects.link(o); tot += len(me.polygons)
    DUMP[c] = [[round(q, 4) for vi in p.vertices for q in (me.vertices[vi].co.x, me.vertices[vi].co.z, -me.vertices[vi].co.y)] for p in me.polygons]
    print(c, len(me.polygons), "tris", [round(v, 3) for v in o.dimensions])
print("TOTAL", tot)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 1536 * S
sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "MATERIAL"
sc.render.film_transparent = True; sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = 1536, 1024, 100
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
cam.location = ((768 - CX) * S, -30, Z(512)); cam.rotation_euler = (math.pi / 2, 0, 0)
sc.render.filepath = os.path.join(HERE, "gate", "front_v2.png"); bpy.ops.render.render(write_still=True)
SX = 1165
cam.location = (30, (768 - SX) * S, Z(512)); cam.rotation_euler = (math.pi / 2, 0, math.pi / 2)
sc.render.filepath = os.path.join(HERE, "gate", "side_v2.png"); bpy.ops.render.render(write_still=True)
# a 3/4 look render (solid, studio light) for the eye check
cam.data.type = "PERSP"; cam.data.lens = 50
cam.location = (-6.5, -11, 4.2); cam.rotation_euler = (math.radians(78), 0, math.radians(-30))
sc.display.shading.light = "STUDIO"; sc.render.resolution_x, sc.render.resolution_y = 1200, 800
sc.render.filepath = os.path.join(HERE, "gate", "look_v2.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
for o in sc.objects: o.select_set(o.get("xmas_part") == "sign")
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "TitanSign_v2.glb"), use_selection=True, export_format="GLB", export_yup=True)
print("glb", os.path.getsize(os.path.join(HERE, "TitanSign_v2.glb")))
import json
json.dump({"colors": {k: [round(x, 3) for x in v[:3]] for k, v in COL.items()}, "tris": DUMP}, open(os.path.join(HERE, "TitanSign_v2.json"), "w"))
print("json", os.path.getsize(os.path.join(HERE, "TitanSign_v2.json")))
