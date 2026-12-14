# Fix a Bot - bot service parts, built FROM THE SHEET (roblox-3d-model-from-sheet).
#   sheet_botparts_v1.png    ChatGPT exploded sheet (Gemini limit used up, 14 Dec)
#   build_spec_botparts.json ChatGPT's numeric spec written from that sheet (sizes in studs)
# Owner, 14 Dec: "only the robot base looks good rn, the parts of it dont look good, for example the
# battery pack, the wheels and more".
# Each part = ONE textured MeshPart (flat colour palette texture), so it swaps onto the old part with
# ApplyMesh + TextureID and every script (fade, clone, tween) keeps working. Low-poly, flat shaded.
# Geometry is written in ROBLOX part-local coords (x right, y up, z), bbox = the old part's Size:
#   RightWheel/LeftWheel 0.47 x 1.03 x 1.03 (axle X, outer face +X right / -X left)
#   SpentBattery 0.96 x 0.60 x 1.50 (front face -X = toward the service hatch; posts on that face,
#     because the battery job clips the cables on sideways)
#   ServiceHatch 0.10 x 0.67 x 1.68 (outer face -X, hinges at the -Z end where HatchPivot is)
#   Carriage 1.90 x 0.30 x 1.43
# Changes from the sheet, on purpose (the game decides): battery posts on the front face not the lid,
# handle folded flat (the part keeps its height), hatch hinges on the end edge (it swings about a vertical
# hinge), body teal = the bot body's colour.
import bpy, bmesh, math, os, json
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)

# ---------------------------------------------------------------- palette texture
PAL = []
def C(hexcol):
    if hexcol not in PAL: PAL.append(hexcol)
    return hexcol
CELL, GRID = 16, 8
def uv_of(hexcol):
    i = PAL.index(hexcol)
    return ((i % GRID + 0.5) / GRID, 1 - (i // GRID + 0.5) / GRID)

# ---------------------------------------------------------------- mesh builder (roblox coords)
class M:
    def __init__(s): s.v, s.f = [], []
    def face(s, pts, col):
        base = len(s.v); s.v += [tuple(p) for p in pts]; s.f.append((list(range(base, base + len(pts))), C(col)))
def shade(n, cols):
    """cols: colour or dict with keys main/top/bottom/front(-x)/back/side; chosen by face normal."""
    if isinstance(cols, str): return cols
    ax = max(range(3), key=lambda i: abs(n[i])); sgn = 1 if n[ax] > 0 else -1
    key = {(1, 1): "top", (1, -1): "bottom", (0, -1): "front", (0, 1): "back", (2, 1): "end", (2, -1): "end"}[(ax, sgn)]
    return cols.get(key) or cols.get("side") or cols["main"]
def poly(m, pts, cols):
    a, b, c = Vector(pts[0]), Vector(pts[1]), Vector(pts[2])
    n = (b - a).cross(c - a)
    if n.length == 0: n = Vector((0, 1, 0))
    m.face(pts, shade(n.normalized(), cols))
def box(m, c, size, cols, ch=0.0, xf=None):
    """axis box, optional chamfer on all edges (8-corner cut box made as a convex hull)."""
    hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
    pts = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                if ch > 0:
                    pts += [(sx * (hx - ch), sy * hy, sz * (hz - ch)), (sx * hx, sy * (hy - ch), sz * (hz - ch)), (sx * (hx - ch), sy * (hy - ch), sz * hz)]
                else:
                    pts.append((sx * hx, sy * hy, sz * hz))
    hull(m, [tuple(Vector(p) + Vector(c)) if xf is None else xf(p, c) for p in pts], cols)
def hull(m, pts, cols):
    bm = bmesh.new()
    vs = [bm.verts.new(p) for p in pts]
    bmesh.ops.convex_hull(bm, input=vs)
    for f in list(bm.faces):
        poly(m, [tuple(v.co) for v in f.verts], cols)
    bm.free()
def axis_pt(axis, t, r, a):
    """point at axial t, radius r, angle a around the axis ('x','y','z')."""
    u, w = r * math.cos(a), r * math.sin(a)
    return {"x": (t, u, w), "y": (u, t, w), "z": (u, w, t)}[axis]
def lathe(m, axis, prof, n, cols, centre=(0, 0, 0), off=0.0, closed=True):
    """prof = [(t, r)] around the loop (closed=True joins last->first). Quads, flat."""
    rings = [[Vector(axis_pt(axis, t, r, 2 * math.pi * i / n + off)) + Vector(centre) for i in range(n)] for t, r in prof]
    L = len(rings)
    for k in range(L if closed else L - 1):
        A, B = rings[k], rings[(k + 1) % L]
        for i in range(n):
            j = (i + 1) % n
            q = [A[i], A[j], B[j], B[i]]
            if (q[0] - q[3]).length < 1e-9 and (q[1] - q[2]).length < 1e-9: continue
            q = [tuple(p) for p in q]
            # drop degenerate (apex) verts
            uq = []
            for p in q:
                if not uq or (Vector(p) - Vector(uq[-1])).length > 1e-9: uq.append(p)
            if len(uq) > 2 and (Vector(uq[0]) - Vector(uq[-1])).length < 1e-9: uq.pop()
            if len(uq) >= 3: poly(m, uq, cols)
def disc(m, axis, t0, t1, r, n, cols, centre=(0, 0, 0), off=0.0):
    lathe(m, axis, [(t0, 0), (t0, r), (t1, r), (t1, 0)], n, cols, centre, off, closed=False)
def ring(m, axis, t0, t1, r0, r1, n, cols, centre=(0, 0, 0), off=0.0):
    lathe(m, axis, [(t0, r0), (t0, r1), (t1, r1), (t1, r0)], n, cols, centre, off, closed=True)

def build(name, m):
    bm = bmesh.new()
    uvl = bm.loops.layers.uv.new("UVMap")
    vs = [bm.verts.new((-p[0], p[2], p[1])) for p in m.v]   # roblox (x,y,z) -> blender (-x,z,y): Studio's glb import turns 180 about Y (checked on BotA 14 Dec)
    for idx, col in m.f:
        try:
            f = bm.faces.new([vs[i] for i in idx])
        except ValueError:
            continue
        u = uv_of(col)
        for l in f.loops: l[uvl].uv = u
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)   # outward per closed piece (backface gate)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    return ob

TEAL = {"main": "#28877E", "top": "#3AA197", "bottom": "#1E6E66", "end": "#237A72"}
DARK = "#1B1E22"

# ---------------------------------------------------------------- WHEEL (right wheel; left = mirror)
def wheel():
    m = M()
    tyre = {"main": "#25282C", "side": "#25282C"}
    lathe(m, "x", [(-0.22, 0.32), (-0.22, 0.425), (-0.17, 0.46), (0.17, 0.46), (0.22, 0.425), (0.22, 0.32)], 12,
          "#2B2E33", closed=True)
    # 12 chunky tread blocks, 24 deg wide, 6 deg gaps, r 0.442 -> 0.515
    for k in range(12):
        a0, a1 = math.radians(k * 30 - 13), math.radians(k * 30 + 13)
        pts = []
        for x in (-0.215, 0.215):
            for r in (0.442, 0.515):
                for a in (a0, a1):
                    pts.append(axis_pt("x", x * (0.93 if r > 0.5 else 1), r, a))
        hull(m, pts, "#34383D")
    ring(m, "x", -0.16, 0.16, 0.275, 0.33, 12, "#959FA8")            # rim barrel
    ring(m, "x", 0.145, 0.175, 0.25, 0.345, 12, {"main": "#959FA8", "back": "#C5CDD2"})  # rim front face (wide light ring, sheet)
    disc(m, "x", -0.13, -0.10, 0.285, 12, "#3A3F45")                  # backing plate (no see-through)
    for k in range(4):                                                # 4 chunky tapered spokes
        a = math.pi / 2 * k
        pts = []
        for x in (0.04, 0.16):
            for r, w in ((0.10, 0.0525), (0.30, 0.0425)):
                for s in (-1, 1):
                    ca, sa = math.cos(a), math.sin(a)
                    pts.append((x, r * ca - s * w * sa, r * sa + s * w * ca))
        hull(m, pts, {"main": "#89949E", "back": "#BFC8CF"})
    # hub: the SHEET's small hub (the spec's r 0.19 hid the spokes; the sheet wins)
    disc(m, "x", -0.155, 0.17, 0.12, 10, {"main": "#838E96", "back": "#A2ADB5"})     # hub
    disc(m, "x", 0.16, 0.205, 0.068, 8, {"main": "#8C969F", "back": "#D0D7DB"}, off=math.pi / 8)  # hub cap
    for k in range(4):                                                # 4 lug nuts round the cap
        a = math.pi / 4 + k * math.pi / 2
        c = (0, 0.094 * math.cos(a), 0.094 * math.sin(a))
        disc(m, "x", 0.16, 0.198, 0.022, 6, {"main": "#919CA5", "back": "#DCE1E4"}, centre=c)
    return m

# ---------------------------------------------------------------- BATTERY (front face -X)
def battery():
    m = M()
    case = {"main": "#3B3E43", "front": "#45494E", "top": "#555A60"}
    box(m, (0, -0.065, 0), (0.88, 0.43, 1.42), case, ch=0.025)                         # case
    box(m, (0, 0.17, 0), (0.92, 0.08, 1.46), {"main": "#41454A", "top": "#60656C"}, ch=0.02)  # lid
    for sx in (-1, 1):                                                                  # 4 lid fasteners
        for sz in (-1, 1):
            disc(m, "y", 0.208, 0.214, 0.033, 6, "#292C30", centre=(sx * 0.34, 0, sz * 0.58))
    # carry handle, folded flat on the lid (the part keeps its 0.6 height)
    H = {"main": "#303338", "top": "#41454A"}
    box(m, (-0.13, 0.232, 0), (0.11, 0.045, 0.56), H, ch=0.012)                          # grip bar
    for sz in (-1, 1):
        box(m, (0.06, 0.232, sz * 0.31), (0.36, 0.045, 0.08), H, ch=0.01)                # arms
        box(m, (0.25, 0.235, sz * 0.31), (0.09, 0.05, 0.1), "#25282C", ch=0.01)          # pivots
    # 4 orange corner bumpers (L shells wrapping the corners)
    O = {"main": "#CF641B", "front": "#FFAA42", "top": "#F58B28", "end": "#F58B28", "back": "#F58B28"}
    for sx in (-1, 1):
        for sz in (-1, 1):
            box(m, (sx * 0.405, -0.065, sz * 0.66), (0.15, 0.47, 0.18), O, ch=0.025)
            box(m, (sx * 0.39, -0.065, sz * 0.705), (0.18, 0.47, 0.09), O, ch=0.02)
    for sx in (-1, 1):                                                                  # rubber feet
        for sz in (-1, 1):
            box(m, (sx * 0.3, -0.325, sz * 0.55), (0.14, 0.05, 0.16), "#1F2125", ch=0.01)
    fx = -0.44                                                                          # front face x
    # terminal pads (the battery job's posts screw onto these): red + at +Z, black - at -Z
    disc(m, "x", fx - 0.03, fx + 0.01, 0.075, 8, {"main": "#AE2429", "front": "#E7383C"}, centre=(0, 0.08, 0.45))
    disc(m, "x", fx - 0.03, fx + 0.01, 0.075, 8, {"main": "#17191C", "front": "#25282C"}, centre=(0, 0.08, -0.45))
    box(m, (fx - 0.006, 0.08, 0.29), (0.012, 0.018, 0.075), "#F4F6F7")                  # +
    box(m, (fx - 0.006, 0.08, 0.29), (0.012, 0.07, 0.018), "#F4F6F7")
    box(m, (fx - 0.006, 0.08, -0.29), (0.012, 0.018, 0.075), "#F4F6F7")                 # -
    for y in (-0.02, -0.09, -0.16):                                                     # 3 vent slots
        box(m, (fx - 0.004, y, -0.33), (0.012, 0.035, 0.33), "#17191C", ch=0.004)
    box(m, (fx - 0.01, -0.1, 0.3), (0.024, 0.18, 0.45), {"main": "#727C83", "front": "#929BA2"}, ch=0.012)  # meter
    box(m, (fx - 0.016, -0.1, 0.3), (0.02, 0.12, 0.37), DARK)
    for k in range(4):
        box(m, (fx - 0.024, -0.1, 0.162 + k * 0.092), (0.014, 0.1, 0.08), "#80FF32")
    return m

# ---------------------------------------------------------------- SERVICE HATCH (outer face -X)
def hatch():
    m = M()
    P = {"main": "#237A72", "front": "#2F9389", "back": "#1E6E66", "top": "#3AA197"}
    box(m, (0.008, -0.0, 0), (0.072, 0.62, 1.60), P, ch=0.028)                          # panel
    fx = -0.028
    # recessed pull handle: grey frame round a dark pocket, light grip lip at the bottom
    Fr = {"main": "#8D98A1", "front": "#B1BCC4"}
    box(m, (fx - 0.008, 0.0425, 0), (0.02, 0.0325, 0.47), Fr, ch=0.006)
    box(m, (fx - 0.008, -0.0925, 0), (0.02, 0.0325, 0.47), {"main": "#A9B3BA", "front": "#D0D7DC"}, ch=0.006)
    for sz in (-1, 1):
        box(m, (fx - 0.008, -0.025, sz * 0.21), (0.02, 0.17, 0.05), Fr, ch=0.006)
    box(m, (fx - 0.002, -0.025, 0), (0.006, 0.105, 0.37), "#444D55")
    for y in (0.19, -0.25):                                                             # 4 screws
        for z in (-0.64, 0.7):
            disc(m, "x", fx - 0.016, fx + 0.005, 0.034, 8, {"main": "#8E99A2", "front": "#C6CED4"}, centre=(0, y, z))
            box(m, (fx - 0.018, y, z), (0.006, 0.01, 0.04), "#46515A")
            box(m, (fx - 0.018, y, z), (0.006, 0.04, 0.01), "#46515A")
    # 2 hinges on the -Z end (vertical knuckles, the hatch swings about HatchPivot)
    for yc in (0.18, -0.2):
        box(m, (fx - 0.006, yc, -0.735), (0.012, 0.15, 0.09), "#8E99A2", ch=0.004)      # leaf
        for k, dy in enumerate((-0.055, 0.0, 0.055)):
            disc(m, "y", yc + dy - 0.024, yc + dy + 0.024, 0.026, 8, {"main": "#8E99A2", "top": "#C6CED4"},
                 centre=(fx - 0.002, 0, -0.81))
        disc(m, "y", yc - 0.085, yc + 0.085, 0.011, 6, "#C6CED4", centre=(fx - 0.002, 0, -0.81))  # pin
    # warning sticker with a raised triangle + bar
    box(m, (fx - 0.002, -0.065, 0.54), (0.006, 0.19, 0.22), "#FFD83D")
    tri = [(fx - 0.007, -0.13, 0.475), (fx - 0.007, -0.13, 0.605), (fx - 0.007, 0.0, 0.54),
           (fx - 0.004, -0.13, 0.475), (fx - 0.004, -0.13, 0.605), (fx - 0.004, 0.0, 0.54)]
    hull(m, tri, "#242629")
    box(m, (fx - 0.009, -0.065, 0.54), (0.004, 0.07, 0.016), "#FFD83D")
    box(m, (fx - 0.009, -0.112, 0.54), (0.004, 0.014, 0.016), "#FFD83D")
    # keep the part's full extents (0.10 x 0.67 x 1.68): thin end strips behind the panel
    box(m, (0.03, 0.0, 0), (0.04, 0.67, 1.68), {"main": "#1E6E66", "front": "#1E6E66"}, ch=0.01)
    return m

# ---------------------------------------------------------------- CARGO CARRIAGE
def carriage():
    m = M()
    T = {"main": "#237A72", "top": "#3AA197", "bottom": "#1E6E66", "front": "#2F9389", "back": "#2F9389"}
    box(m, (0, -0.1175, 0), (1.9, 0.065, 1.43), T, ch=0.02)                              # floor slab
    box(m, (0, -0.083, 0), (1.74, 0.006, 1.27), "#89949D")                               # floor deck
    for k in range(5):                                                                  # deck ribs
        box(m, (-0.7 + k * 0.35, -0.074, 0), (0.05, 0.014, 1.25), "#6E7982", ch=0.004)
    for sx in (-1, 1):                                                                  # end walls
        box(m, (sx * 0.91, -0.0475, 0), (0.08, 0.075, 1.43), T, ch=0.015)
    for sz in (-1, 1):                                                                  # side rails
        box(m, (0, -0.0475, sz * 0.675), (1.9, 0.075, 0.08), T, ch=0.015)
        box(m, (0, 0.025, sz * 0.67), (1.82, 0.12, 0.09), {"main": "#237A72", "top": "#3AA197", "front": "#2F9389", "back": "#2F9389"}, ch=0.012)
    for sx in (-1, 1):                                                                  # 4 tie-down hooks
        for sz in (-1, 1):
            c = (sx * 0.68, 0, sz * 0.67)
            box(m, (c[0], 0.0975, c[2]), (0.16, 0.025, 0.06), "#6E7982", ch=0.006)       # foot
            # inverted U loop: ONE swept tube (rectangular section), 180 deg in 4 segments, end caps
            secs = []
            for k in range(5):
                a = math.pi * k / 4
                secs.append([(c[0] + r * math.cos(a), 0.085 + r * math.sin(a), c[2] + dz)
                             for r, dz in ((0.044, -0.0175), (0.07, -0.0175), (0.07, 0.0175), (0.044, 0.0175))])
            hk = {"main": "#9AA4AC", "top": "#C6CED4"}
            for k in range(4):
                A, B = secs[k], secs[k + 1]
                for i in range(4):
                    j = (i + 1) % 4
                    poly(m, [A[i], A[j], B[j], B[i]], hk)
            poly(m, list(reversed(secs[0])), hk); poly(m, secs[4], hk)
    return m

parts = {"RightWheel": wheel(), "SpentBattery": battery(), "ServiceHatch": hatch(), "Carriage": carriage()}
lw = M(); rw = parts["RightWheel"]
lw.v = [(-x, y, z) for x, y, z in rw.v]
lw.f = [(list(reversed(idx)), c) for idx, c in rw.f]
parts["LeftWheel"] = lw

# palette image
W = CELL * GRID
img = bpy.data.images.new("BotPartsPalette", W, W)
px = [0.0] * (W * W * 4)
for i, h in enumerate(PAL):
    r, g, b = [int(h.lstrip("#")[k:k + 2], 16) / 255 for k in (0, 2, 4)]
    cx, cy = (i % GRID) * CELL, (GRID - 1 - i // GRID) * CELL
    for yy in range(cy, cy + CELL):
        for xx in range(cx, cx + CELL):
            o = (yy * W + xx) * 4; px[o:o + 4] = [r, g, b, 1]
img.pixels = px
img.filepath_raw = os.path.join(HERE, "botparts_palette.png"); img.file_format = "PNG"; img.save()
mat = bpy.data.materials.new("BotParts")
mat.use_nodes = True
bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
tex = mat.node_tree.nodes.new("ShaderNodeTexImage"); tex.image = img; tex.interpolation = "Closest"
mat.node_tree.links.new(tex.outputs[0], bsdf.inputs[0])

report, D = {}, {}
for name, m in parts.items():
    ob = build(name, m)
    ob.data.materials.append(mat)
    bm = bmesh.new(); bm.from_mesh(ob.data)
    mn = [min(v.co[i] for v in bm.verts) for i in range(3)]; mx = [max(v.co[i] for v in bm.verts) for i in range(3)]
    tris = sum(len(f.verts) - 2 for f in bm.faces); bm.free()
    report[name] = {"tris": tris, "size_roblox": [round(mx[0] - mn[0], 3), round(mx[2] - mn[2], 3), round(mx[1] - mn[1], 3)]}
    me = ob.data; me.calc_loop_triangles()
    uvs = me.uv_layers[0].data
    tcol = []
    for t in me.loop_triangles:
        u = uvs[t.loops[0]].uv; i = int((1 - u[1]) * GRID) * GRID + int(u[0] * GRID); tcol.append(PAL[i])
    D[name] = {"v": [[-v.co.x, v.co.z, v.co.y] for v in me.vertices], "t": [list(t.vertices) for t in me.loop_triangles], "c": tcol}
report["_total_tris"] = sum(v["tris"] for v in report.values())
json.dump(report, open(os.path.join(HERE, "build_report_botparts.json"), "w"), indent=1)
json.dump(D, open(os.path.join(HERE, "tris_botparts.json"), "w"))
print("REPORT", json.dumps(report))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "botparts.blend"))
for i, o in enumerate(bpy.context.scene.objects):
    o.location.x += i * 3
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "botparts.glb"), export_format="GLB", export_apply=True)
print("DONE")
