# GYM ARC dip belt, faceted low-poly (10 Dec 2026), for the bodyweight stations' 3-plate picker (pull-up, dips, leg raise,
# muscle-up ...). Sheet: dipbelt_sheet.jpeg (Gemini, same style as BossGear/belt_sheet.png); numbers: build_spec.json
# (Gemini). Run headless:  blender.exe -b -P build_dipbelt.py  -> DipBelt.glb + check renders in ./check
# Axes: Blender X = Roblox X, Blender Z = Roblox Y, the FRONT (opening, chain) is Blender -Y (as BossBelt: Roblox -Z).
# Roblox (x, y, z) from the spec = Blender (x, z, y).
# Pieces (MeshPart names): DipBelt_Pad, DipBelt_Rim (dark rolled edges), DipBelt_Stitch (gold), DipBelt_Tabs (leather tab
# plates), DipBelt_XStitch (gold), DipBelt_DRing (gold), DipBelt_Chain, DipBelt_Carabiner, DipBelt_Pin (steel).
# The plates are NOT in this mesh: the game hangs PlateLook plates on the pin (axis along the pin, Blender Y).
import bpy, bmesh, math, json, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, "build_spec.json")))
pad = SPEC["waistPad"]
W, D = pad["outerWidth"], pad["outerDepth"]
OPEN = pad["frontOpening"]
BACK_H, TAB_H = pad["backHeight"], pad["tabHeight"]
T = pad["thickness"] + 0.04            # (0.06 read paper-thin at game distance: 0.10 like the boss belt)
RIM_H, RIM_OUT = pad["rim"]["height"], pad["rim"]["thickness"] * 0.5
N = 32
SE = 2.6
PAL = SPEC["palette"]
COL = {"DipBelt_Pad": PAL["pad"], "DipBelt_Rim": PAL["rim"], "DipBelt_Stitch": PAL["stitch"], "DipBelt_Tabs": PAL["pad"],
       "DipBelt_XStitch": PAL["stitch"], "DipBelt_DRing": PAL["dring"], "DipBelt_Chain": PAL["steel"],
       "DipBelt_Carabiner": PAL["steel"], "DipBelt_Pin": PAL["steel"]}
METAL = ("DRing", "Chain", "Carabiner", "Pin")

def R(x, y, z):  # Roblox -> Blender
    return Vector((x, z, y))

def hexcol(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c) + (1,)

# ---------------------------------------------------------------- scene
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
scn = bpy.context.scene
COLL = bpy.data.collections.new("DipBelt"); scn.collection.children.link(COLL)

def new_obj(name, bm):
    if name != "DipBelt_Stitch": bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    mat = bpy.data.materials.new("M_" + name); mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = hexcol(COL[name])
    metal = any(k in name for k in METAL)
    bsdf.inputs["Roughness"].default_value = 0.35 if metal else 0.8
    bsdf.inputs["Metallic"].default_value = 0.8 if metal else 0.0
    mat.diffuse_color = hexcol(COL[name])
    me.materials.append(mat)
    COLL.objects.link(ob)
    return ob

def loft(bm, loops, closed_ring=True, closed_path=False):
    vs = [[bm.verts.new(p) for p in ring] for ring in loops]
    n, m = len(loops), len(loops[0])
    for i in range(n if closed_path else n - 1):
        a, b = vs[i], vs[(i + 1) % n]
        for j in range(m if closed_ring else m - 1):
            k = (j + 1) % m
            bm.faces.new((a[j], b[j], b[k], a[k]))
    return vs

def box(bm, c, xa, ya, za, sx, sy, sz):
    if xa.cross(ya).dot(za) < 0: xa = -xa      # (a left-handed frame turned the box inside out)
    vs = []
    for dx, dy, dz in [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]:
        vs.append(bm.verts.new(c + xa * sx * dx + ya * sy * dy + za * sz * dz))
    for f in [(0,1,2,3),(4,7,6,5),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]:
        bm.faces.new([vs[i] for i in f])

def tube(bm, pts, r, sides=6, closed=False, up=Vector((0, 0, 1))):
    # a faceted tube along a polyline (parallel-transport frames)
    loops = []
    n = len(pts)
    for i, p in enumerate(pts):
        a = pts[(i - 1) % n] if (closed or i > 0) else p
        b = pts[(i + 1) % n] if (closed or i < n - 1) else p
        t = (b - a).normalized()
        side = t.cross(up)
        if side.length < 1e-4: side = t.cross(Vector((1, 0, 0)))
        side.normalize(); nrm = side.cross(t).normalized()
        loops.append([p + (side * math.cos(2 * math.pi * k / sides + math.pi / sides) + nrm * math.sin(2 * math.pi * k / sides + math.pi / sides)) * r for k in range(sides)])
    vs = loft(bm, loops, closed_ring=True, closed_path=closed)
    if not closed:
        bm.faces.new(list(reversed(vs[0]))); bm.faces.new(vs[-1])

# ---------------------------------------------------------------- the pad: a C ring open at the front
def ring_pt(phi):
    c, s = math.cos(phi), math.sin(phi)
    return Vector((W / 2 * math.copysign(abs(c) ** (2 / SE), c), D / 2 * math.copysign(abs(s) ** (2 / SE), s), 0))

# front centre is phi = -90 deg; the opening spans |x| < OPEN / 2 on the front
def phi_at_x(x):  # front-right half, x in (0, W/2)
    lo, hi = -math.pi / 2, 0.0
    for _ in range(50):
        mid = (lo + hi) / 2
        if ring_pt(mid).x < x: lo = mid
        else: hi = mid
    return (lo + hi) / 2
PHI0 = phi_at_x(OPEN / 2)                       # right end of the pad
PHI1 = -math.pi - (PHI0 + math.pi / 2) + -math.pi / 2 + math.pi  # placeholder (mirrored below)
# walk from the right end, round the back, to the left end
phis = [PHI0 + (2 * math.pi - 2 * (PHI0 + math.pi / 2)) * i / N for i in range(N + 1)]
RING = [ring_pt(p) for p in phis]

def heights(p):
    # tab height at the ends -> back height over the back half (ramp like the sheet's side view)
    f = (p.y + D / 2) / D
    s = min(max((f - 0.15) / 0.6, 0), 1)
    s = s * s * (3 - 2 * s)
    h = TAB_H + (BACK_H - TAB_H) * s
    return -h / 2 - 0.04 * s, h / 2 + 0.04 * s   # the back reaches a little lower and higher

def outward(i):
    a = RING[max(i - 1, 0)]; b = RING[min(i + 1, len(RING) - 1)]
    t = (b - a).normalized(); n = Vector((t.y, -t.x, 0))
    if n.dot(RING[i]) < 0: n = -n
    return n

bm = bmesh.new()
loops = []
for i, p in enumerate(RING):
    nv = outward(i); bot, top = heights(p)
    prof = [(-T, bot), (0.0, bot), (0.0, top), (-T, top)]
    loops.append([p + nv * r + Vector((0, 0, z)) for r, z in prof])
vs = loft(bm, loops, closed_ring=True)
bm.faces.new(list(reversed(vs[0]))); bm.faces.new(vs[-1])
new_obj("DipBelt_Pad", bm)

# rolled rims (dark): a small half-round bead along the top and bottom outer edges
bm = bmesh.new()
for edge in ("top", "bot"):
    lp = []
    for i, p in enumerate(RING):
        nv = outward(i); bot, top = heights(p)
        z = top if edge == "top" else bot
        sgn = -1 if edge == "top" else 1
        lp.append([p + nv * (-T * 0.5) + Vector((0, 0, z)), p + nv * RIM_OUT + Vector((0, 0, z + sgn * RIM_H * 0.15)),
                   p + nv * RIM_OUT + Vector((0, 0, z + sgn * RIM_H)), p + nv * (-T * 0.5) + Vector((0, 0, z + sgn * RIM_H))])
    v = loft(bm, lp, closed_ring=True)
    bm.faces.new(list(reversed(v[0]))); bm.faces.new(v[-1])
new_obj("DipBelt_Rim", bm)

# arc-length helpers along the pad's outer line
SEG = [(RING[i + 1] - RING[i]).length for i in range(len(RING) - 1)]
PER = sum(SEG)
def at(s):
    acc = 0.0
    for i, L in enumerate(SEG):
        if acc + L >= s or i == len(SEG) - 1:
            f = (s - acc) / L
            p = RING[i].lerp(RING[i + 1], f)
            t = (RING[i + 1] - RING[i]).normalized()
            n = Vector((t.y, -t.x, 0))
            if n.dot(p) < 0: n = -n
            return p, t, n
        acc += L

# gold stitch dashes inset from the rims (not under the tab plates)
st = pad["stitch"]
TAB_W = SPEC["tabPlates"]["width"]
bm = bmesh.new()
steps = int(PER / (st["dash"] + st["gap"]))
for k in range(steps):
    s = (k + 0.5) * PER / steps
    if s < TAB_W + 0.12 or s > PER - TAB_W - 0.12: continue
    p, t, n = at(s); bot, top = heights(p)
    for z in (top - st["insetY"], bot + st["insetY"]):
        c = p + n * 0.012 + Vector((0, 0, z)); hx, hz = t * st["dash"] / 2, Vector((0, 0, 0.011))
        q = [bm.verts.new(c - hx - hz), bm.verts.new(c + hx - hz), bm.verts.new(c + hx + hz), bm.verts.new(c - hx + hz)]
        f = bm.faces.new(q)
        if f.normal.dot(n) < 0: f.normal_flip()
new_obj("DipBelt_Stitch", bm)

# tab plates (a thicker leather patch at each end) + the gold X-stitch patch on each
tp = SPEC["tabPlates"]; xp = tp["xPatch"]
bm = bmesh.new(); bmx = bmesh.new()
for s in (TAB_W / 2 + 0.03, PER - TAB_W / 2 - 0.03):
    p, t, n = at(s); up = Vector((0, 0, 1))
    c = p + n * (tp["thickness"] + 0.015)
    box(bm, c, t, n, up, TAB_W / 2, tp["thickness"] + 0.01, tp["height"] / 2)
    f = c + n * (tp["thickness"] + 0.012)
    w, h, l = xp["width"] / 2, xp["height"] / 2, xp["line"]
    # border
    box(bmx, f + up * h, t, n, up, w, 0.006, l); box(bmx, f - up * h, t, n, up, w, 0.006, l)
    box(bmx, f + t * w, t, n, up, l, 0.006, h); box(bmx, f - t * w, t, n, up, l, 0.006, h)
    # the X
    ang = math.atan2(h, w); L = math.hypot(w, h)
    for sg in (1, -1):
        dirv = (t * math.cos(ang) + up * math.sin(ang) * sg).normalized()
        oth = n.cross(dirv).normalized()
        box(bmx, f, dirv, n, oth, L, 0.006, l)
new_obj("DipBelt_Tabs", bm)
new_obj("DipBelt_XStitch", bmx)

# D-rings: the straight bar sits on the end of the pad (vertical), the curve bulges forward-inward
dr = SPEC["dRing"]
bm = bmesh.new()
ANCH = []
for s, sgn in ((0.0, 1), (PER, -1)):
    p, t, n = at(min(max(s, 0.001), PER - 0.001))
    endp = p + n * 0.02 - t * 0.02 * sgn               # just past the pad's end
    up = Vector((0, 0, 1))
    fwd = -t * sgn                                       # away from the pad, toward the opening
    hh, ww = dr["height"] / 2, dr["width"]
    pts = []
    for k in range(9):                                   # the curve
        a = -math.pi / 2 + math.pi * k / 8
        pts.append(endp + fwd * ww * math.cos(a) + up * hh * math.sin(a))
    pts.append(endp + up * hh * 0.33); pts.append(endp - up * hh * 0.33)   # the straight bar back down
    tube(bm, pts, dr["bar"] / 2, sides=6, closed=True, up=n)
    ANCH.append(endp + fwd * ww * 0.85 - up * hh * 0.35)
new_obj("DipBelt_DRing", bm)

# chain: links from each D-ring's lower curve to the lowest point, alternating 90 deg, a U like the sheet
ch = SPEC["chain"]
low = R(*ch["lowest"])
bm = bmesh.new()
def link(bm, c, along, flat_n, L, Wd, wire):
    side = along.cross(flat_n).normalized()
    pts = []
    for k in range(8):
        a = 2 * math.pi * k / 8
        pts.append(c + along * (L / 2 - wire / 2) * math.cos(a) + side * (Wd / 2 - wire / 2) * math.sin(a))
    tube(bm, pts, wire / 2, sides=4, closed=True, up=flat_n)
def u_path(a, b, sag, n):
    # a quadratic sag from a down to b (b is the lowest point)
    out = []
    for i in range(n + 1):
        f = i / n
        p = a.lerp(b, f)
        p.z -= sag * 4 * f * (1 - f) * 0.35
        out.append(p)
    return out
LL, LW, WIRE = ch["linkLength"], ch["linkWidth"] * 1.15, ch["wire"] * 1.25   # (the sheet's links read chunkier)
links = []
for a in ANCH:
    # each side ends at the bottom link's top, a little to its side (the two sides never cross)
    end = low + Vector((math.copysign(LW * 0.25, a.x), 0, LL * 0.42))
    path = u_path(a, end, 0.2, ch["linksPerSide"])
    for i in range(ch["linksPerSide"]):
        c = (path[i] + path[i + 1]) / 2
        along = (path[i + 1] - path[i]).normalized()
        flat = Vector((0, 1, 0)) if i % 2 == 0 else along.cross(Vector((0, 1, 0))).normalized()
        links.append((c, along, flat))
for c, along, flat in links:
    link(bm, c, along, flat, LL, LW, WIRE)
link(bm, low, Vector((0, 0, 1)), Vector((1, 0, 0)), LL, LW, WIRE)   # the bottom link
new_obj("DipBelt_Chain", bm)

# carabiner under the bottom link (a D-shaped oval with a gate bar)
cb = SPEC["carabiner"]
cpos = R(*cb["pos"])
bm = bmesh.new()
pts = []
for k in range(12):
    a = 2 * math.pi * k / 12
    rx = cb["width"] / 2 * (1.15 if math.cos(a) > 0 else 0.85)
    pts.append(cpos + Vector((rx * math.cos(a), 0, cb["length"] / 2 * math.sin(a))))
tube(bm, pts, cb["wire"] / 2, sides=5, closed=True, up=Vector((0, 1, 0)))
new_obj("DipBelt_Carabiner", bm)

# the plate pin: a short stem from the carabiner down to the plate centre, then the shaft through the plates
# (horizontal, front-back, so up to 3 plates hang face-forward on it, like a real dip belt's loading pin)
pp = SPEC["platePin"]
pc = R(*SPEC["plateCentre"])
bm = bmesh.new()
top = cpos - Vector((0, 0, cb["length"] / 2 - 0.02))
tube(bm, [top, pc + Vector((0, 0, pp["diameter"]))], pp["diameter"] / 2, sides=6)
SHAFT = 0.62                                      # (0.42 from the spec holds one plate; 3 plates need ~0.6)
BACK, FRONT = pc.y + 0.12, pc.y + 0.12 - SHAFT     # Blender -Y = front
tube(bm, [Vector((pc.x, BACK, pc.z)), Vector((pc.x, FRONT, pc.z))], pp["diameter"] / 2, sides=6, up=Vector((0, 0, 1)))
# end stops (the collars that keep the plates on)
for y0, y1 in ((BACK, BACK + 0.03), (FRONT, FRONT - 0.03)):
    tube(bm, [Vector((pc.x, y0, pc.z)), Vector((pc.x, y1, pc.z))], pp["eye"] / 2, sides=6, up=Vector((0, 0, 1)))
new_obj("DipBelt_Pin", bm)

# ---------------------------------------------------------------- report, export, check renders
tris = 0
for ob in COLL.objects:
    tris += sum(len(p.vertices) - 2 for p in ob.data.polygons)
print("DIPBELT objects", len(COLL.objects), "tris", tris)
# where the plates hang (Roblox, belt-local): written for the game code
info = {"plateCentreRoblox": SPEC["plateCentre"], "pinAxis": "Roblox Z (front-back), plates stack toward -Z (front)",
        "pinBackZ": BACK, "pinFrontZ": FRONT, "shaft": SHAFT, "tris": tris}
json.dump(info, open(os.path.join(HERE, "dipbelt_info.json"), "w"), indent=1)

bpy.ops.object.select_all(action="DESELECT")
for ob in COLL.objects: ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "DipBelt.glb"), use_selection=True, export_format="GLB", export_apply=True)

# ortho check renders (Workbench, flat, material colour) on magenta, matching the sheet's panels
os.makedirs(os.path.join(HERE, "check"), exist_ok=True)
scn.render.engine = "BLENDER_WORKBENCH"
scn.display.shading.light = "STUDIO"
scn.display.shading.color_type = "MATERIAL"
scn.display.shading.show_cavity = True
scn.world = scn.world or bpy.data.worlds.new("W")
scn.render.film_transparent = False
scn.world.color = (1, 0, 1)
scn.display.shading.background_type = "WORLD"
scn.render.resolution_x, scn.render.resolution_y = 900, 700
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam)
cam.data.type = "ORTHO"; cam.data.ortho_scale = 3.2; scn.camera = cam
centre = Vector((0, -0.2, -0.45))
views = {"front": (Vector((0, -10, 0)), (math.radians(90), 0, 0)),
         "side": (Vector((10, 0, 0)), (math.radians(90), 0, math.radians(90))),
         "top": (Vector((0, 0, 10)), (0, 0, 0)),
         "three": (Vector((7, -7, 4)), None)}
for name, (off, rot) in views.items():
    cam.location = centre + off
    if rot: cam.rotation_euler = rot
    else:
        d = (centre - cam.location).normalized()
        cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    scn.render.filepath = os.path.join(HERE, "check", name + ".png")
    bpy.ops.render.render(write_still=True)
print("DIPBELT done")
