# GYM ARC THE RUNWAY stage (16 Dec 2026): the 103 decorative Parts of Town.Runway rebuilt as Blender meshes.
# Design: sheet_turnaround.png (Gemini, 16 Dec: walnut decks, charcoal metal, brass trim, one red LED line, black screen,
# barbell sculpture). Layout = the live parts (runway_parts.txt, Runway-pivot-local Roblox coords), so every kept marker
# (Wait1-8, RunwayStart/End, Exit, Entrance, Screen, Podiums, JudgesTable spots, lights, Seat planks) still lines up.
# Written to Blender as (-X, Z, Y) (glb import lands it back in Roblox axes). One object per material group.
import bpy, bmesh, json, math, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
GROUPS = ("Walnut", "DarkWood", "Charcoal", "Brass", "Steel", "Rubber", "RedRubber", "Neon")
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
BM = {g: bmesh.new() for g in GROUPS}

def rot(rx, ry, rz):  # Roblox CFrame.fromOrientation = Ry * Rx * Rz
    rx, ry, rz = map(math.radians, (rx, ry, rz))
    Rx = Matrix(((1, 0, 0), (0, math.cos(rx), -math.sin(rx)), (0, math.sin(rx), math.cos(rx))))
    Ry = Matrix(((math.cos(ry), 0, math.sin(ry)), (0, 1, 0), (-math.sin(ry), 0, math.cos(ry))))
    Rz = Matrix(((math.cos(rz), -math.sin(rz), 0), (math.sin(rz), math.cos(rz), 0), (0, 0, 1)))
    return Ry @ Rx @ Rz

def emit(g, verts_local, faces_fn, pos, R):
    pass

def box(g, pos, size, R=Matrix.Identity(3), off=(0, 0, 0)):
    bm = BM[g]
    r = bmesh.ops.create_cube(bm, size=1.0)
    for v in r["verts"]:
        l = Vector((off[0] + v.co.x * size[0], off[1] + v.co.y * size[1], off[2] + v.co.z * size[2]))
        v.co = Vector(pos) + R @ l

def cyl(g, pos, length, radius, seg=24, R=Matrix.Identity(3), off=(0, 0, 0)):
    # Roblox cylinder: axis along local X
    bm = BM[g]
    r = bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=radius, radius2=radius, depth=length)
    for v in r["verts"]:
        x, y, z = v.co  # cone axis is z -> local X
        l = Vector((off[0] + z, off[1] + x, off[2] + y))
        v.co = Vector(pos) + R @ l

def bowl(g, pos):
    bm = BM[g]; pts = []
    for k in range(8):
        a = k * math.pi / 4
        pts.append((pos[0] + 0.62 * math.cos(a), pos[1] + 0.5, pos[2] + 0.62 * math.sin(a)))
        pts.append((pos[0] + 0.34 * math.cos(a), pos[1] - 0.5, pos[2] + 0.34 * math.sin(a)))
    vs = [bm.verts.new(p) for p in pts]
    bmesh.ops.convex_hull(bm, input=vs)

def deck(pos, size, R, lip=True):
    sx, sy, sz = size
    box("Walnut", pos, size, R)
    box("Charcoal", pos, (sx + 0.06, 0.55, sz + 0.06), R, (0, -sy / 2 + 0.275, 0))          # dark kick band
    if lip:                                                                                 # brass top edge lip
        for a, b2, ox, oz in ((sx + 0.08, 0.12, 0, sz / 2), (sx + 0.08, 0.12, 0, -sz / 2)):
            box("Brass", pos, (a, 0.1, b2), R, (ox, sy / 2 - 0.04, oz))
        for ox in (sx / 2, -sx / 2):
            box("Brass", pos, (0.12, 0.1, sz + 0.08), R, (ox, sy / 2 - 0.04, 0))

PLATE = {"RedPlate": "RedRubber", "BlackPlate": "Rubber", "GreyPlate": "Rubber"}
n = 0
for line in open(os.path.join(HERE, "runway_parts.txt")):
    if not line.strip(): continue
    name, shape, p, s, r, col = line.strip().split("|")
    pos = tuple(map(float, p.split(","))); size = tuple(map(float, s.split(","))); R = rot(*map(float, r.split(",")))
    n += 1
    if name in ("RunwayFloor", "RunwayTip", "StagePlatform"): deck(pos, size, R)
    elif name == "Riser": deck(pos, size, R, lip=False)
    elif name == "Tier":
        box("Walnut", pos, size, R); box("Charcoal", pos, (size[0] + 0.04, 0.45, size[2] + 0.04), R, (0, -size[1] / 2 + 0.225, 0))
    elif name in ("SeatEdge", "CenterLine", "ArchStrip", "ColumnStrip", "DeskTrim", "DeskFrontTrim", "NamePlate"): box("Brass", pos, size, R)
    elif name == "BackRail":
        L = size[2]
        box("Brass", pos, (0.16, 0.16, L), R, (0, 0.62, 0)); box("Brass", pos, (0.1, 0.1, L), R, (0, 0.0, 0))
        k = max(2, int(L / 2.2) + 1)
        for i in range(k):
            box("Charcoal", pos, (0.12, 1.4, 0.12), R, (0, 0, -L / 2 + 0.1 + i * (L - 0.2) / (k - 1)))
    elif name == "EndRail": box("Brass", pos, (size[0], 0.16, 0.16), R)
    elif name == "Backdrop":
        box("Charcoal", pos, size, R)
        fz = -size[2] / 2 - 0.04
        for oy, h in ((size[1] / 2 - 0.6, 0.18), (-size[1] / 2 + 4.5, 0.18)):
            box("Brass", pos, (size[0] - 1.4, h, 0.1), R, (0, oy, fz))
    elif name in ("ArchSide", "ArchTop"):
        box("DarkWood", pos, size, R)
        if name == "ArchSide":
            box("Brass", pos, (size[0] + 0.2, 0.35, size[2] + 0.2), R, (0, size[1] / 2 - 2.5, 0))
            box("Charcoal", pos, (size[0] + 0.3, 1.2, size[2] + 0.3), R, (0, -size[1] / 2 + 0.6, 0))
    elif name == "DeskTop": box("Walnut", pos, size, R)
    elif name == "DeskSide": box("DarkWood", pos, size, R)
    elif name == "LightPole":
        cyl("Charcoal", pos, size[1], 0.22, 16, R @ rot(0, 0, 90))
        box("Charcoal", pos, (0.9, 0.5, 0.9), R, (0, -size[1] / 2 + 0.25, 0))
        cyl("Brass", pos, 0.25, 0.27, 16, R @ rot(0, 0, 90), (size[1] / 2 - 1.0, 0, 0))
        cyl("Brass", pos, 0.2, 0.27, 16, R @ rot(0, 0, 90), (-size[1] / 2 + 0.7, 0, 0))
    elif name == "TorchPole":
        cyl("Charcoal", pos, size[1], 0.2, 12, R @ rot(0, 0, 90))
        cyl("Brass", pos, 0.2, 0.25, 12, R @ rot(0, 0, 90), (-size[1] / 2 + 0.6, 0, 0))
    elif name == "TorchBowl": bowl("Brass", pos)
    elif name in ("Glow", "EdgeLight", "EntranceFrame"): box("Neon", pos, size, R)
    elif name == "EndMark": cyl("Neon", pos, size[0], size[1] / 2, 40, R)
    elif name == "BarbellBar": cyl("Steel", pos, size[0], size[1] / 2, 24, R)
    elif name in ("Collar", "PlateRim"): cyl("Steel", pos, size[0], size[1] / 2, 24, R)
    elif name in PLATE:
        g = PLATE[name]; t = size[0]; rr = size[1] / 2
        cyl(g, pos, t * 0.78, rr * 0.985, 40, R)            # plate face (slightly recessed)
        cyl(g, pos, t, rr, 40, R, (0, 0, 0)) if False else None
        for sgn in (-1, 1):                                  # moulded outer lip on both faces
            cyl(g, pos, t * 0.11, rr, 40, R, (sgn * (t / 2 - t * 0.055), 0, 0))
        cyl(g, pos, t * 1.0, rr * 0.5, 32, R)               # raised hub
    else:
        print("UNHANDLED", name)

centres = {}
for g in GROUPS:
    bm = BM[g]
    if not bm.verts: continue
    bm.faces.index_update()
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.faces.index_update()
    # per-island signed volume: flip any island that came out inside out (thin discs confuse recalc_face_normals)
    seen = set()
    for f0 in bm.faces:
        if f0.index in seen: continue
        isl, stack = [], [f0]; seen.add(f0.index)
        while stack:
            f = stack.pop(); isl.append(f)
            for e in f.edges:
                for f2 in e.link_faces:
                    if f2.index not in seen: seen.add(f2.index); stack.append(f2)
        vol = sum(f.verts[0].co.dot(f.verts[1].co.cross(f.verts[2].co)) for f in isl) / 6
        if vol < 0: bmesh.ops.reverse_faces(bm, faces=isl)
    lo = Vector((min(v.co[i] for v in bm.verts) for i in range(3))); hi = Vector((max(v.co[i] for v in bm.verts) for i in range(3)))
    c = (lo + hi) / 2
    uvl = bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        nrm = f.normal; ax = max(range(3), key=lambda i: abs(nrm[i])); a, b2 = [(1, 2), (0, 2), (0, 1)][ax]
        for l in f.loops: l[uvl].uv = (l.vert.co[a] / 4.0, l.vert.co[b2] / 4.0)
    for v in bm.verts:
        X, Y, Z = v.co; v.co = Vector((-X, Z, Y))
    name = "RW_" + g
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    centres[g] = {"centre": [round(x, 4) for x in c], "tris": len(me.polygons)}
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "Runway.glb"), export_format="GLB", export_yup=True, export_materials="NONE")
json.dump(centres, open(os.path.join(HERE, "runway_centres.json"), "w"), indent=1)
print("REPORT parts", n, "tris", sum(c["tris"] for c in centres.values()), {g: c["tris"] for g, c in centres.items()})
