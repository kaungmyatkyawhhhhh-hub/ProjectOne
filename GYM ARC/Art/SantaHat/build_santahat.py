# GYM ARC Santa hat v2, LOW-POLY faceted (owner rule 28 Nov), fitted to the R15 head so it SITS ON the head.
# Sheets: santahat_turnaround.png, santahat_exploded.png (Gemini). Numbers: build_spec.json ("applied_by_build_script").
# v2 (coordinator round 2): clean even brim band (16 sides, vertical wall, small bevel, no jitter), crown = rounded DOME
# + a separate thinner 6-sided droop ARM that leaves the dome near the top and hangs out sideways/back, pom at the arm tip
# just outside the brim at brim-top height. Dome profile measured from the sheet's side/front views (177 px = 1 stud).
# Run: "C:\Program Files\Blender Foundation\Blender 3.6\blender.exe" --background --factory-startup --python build_santahat.py -- <outdir>
#      then: python iou_gate.py   (silhouette IoU vs the sheet, writes gate/iou.json + gate/compare_sheet_vs_render.png)
# Frame: 1 unit = 1 stud. Origin = head HatAttachment (top centre of the head, head-local (0,0.6,0)).
# Blender Z = Roblox Y (up). Face front = Blender +Y = Roblox -Z. glTF export (Y-up) maps Blender (x,y,z) -> Roblox (x, z, -y).
# Objects (one flat colour each, all pivots at the origin): HatRed, HatRedDark (dome + arm, toned by facet normal),
# HatFur, HatFurShade (brim + pom, toned by facet normal). Brim, dome, arm and pom are each CLOSED meshes -> DoubleSided not needed.
import bpy, bmesh, math, os, random, sys, json
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.dirname(os.path.abspath(__file__))
GATE = os.path.join(OUT, "gate"); os.makedirs(GATE, exist_ok=True)
random.seed(11)

TILT = math.radians(5.0)           # back tilt (front higher): 5 deg puts the back bottom at about -0.55
FRONT_BOTTOM_Z = -0.40             # brim bottom edge at the front (keeps the eyes visible)
COL = {"HatRed": "#C8202C", "HatRedDark": "#9E1822", "HatFur": "#F2EFE8", "HatFurShade": "#D9D3C8"}
def hexc(h): return tuple((int(h[i:i + 2], 16) / 255.0) ** 2.2 for i in (1, 3, 5)) + (1.0,)
JIT = 0.03                         # crown/arm radial jitter (3%), none on the brim

parts = {}   # name -> (verts, faces) in hat-local frame (before tilt)

def loft(rings, cap_start=None, cap_end=None):
    """rings: list of vertex lists (same count, ring i offset by half a step when i is odd) -> verts, tri faces."""
    n = len(rings[0]); V = [v for r in rings for v in r]; F = []
    for i in range(len(rings) - 1):
        A, B = i * n, (i + 1) * n
        for k in range(n):
            k1 = (k + 1) % n
            if i % 2 == 0: F += [(A + k, A + k1, B + k), (A + k1, B + k1, B + k)]
            else:          F += [(A + k, A + k1, B + k1), (A + k, B + k1, B + k)]
    if cap_start is not None:
        c = len(V); V.append(cap_start); F += [(k1, k, c) for k in range(n) for k1 in [(k + 1) % n]]
    if cap_end is not None:
        c = len(V); V.append(cap_end); L = (len(rings) - 1) * n; F += [(L + k, L + (k + 1) % n, c) for k in range(n)]
    return V, F

# ---------- FUR BRIM: 16-sided straight band, vertical outer wall, flat top/bottom, small bevel, aligned rings ----------
NB = 16
B0, BH = -0.48, 0.50
RI, RO, BEV = 0.64, 0.88, 0.05
prof = [(RI, B0 + BEV), (RI + BEV, B0), (RO - BEV, B0), (RO, B0 + BEV), (RO, B0 + BH - BEV), (RO - BEV, B0 + BH),
        (RI + BEV, B0 + BH), (RI, B0 + BH - BEV)]
bv, bf = [], []
for (r, z) in prof:
    for k in range(NB):
        a = 2 * math.pi * (k + 0.5) / NB
        bv.append(Vector((r * math.cos(a), r * math.sin(a), z)))
NP = len(prof)
for j in range(NP):
    A, B = j * NB, ((j + 1) % NP) * NB
    for k in range(NB):
        k1 = (k + 1) % NB
        bf += [(A + k, A + k1, B + k1), (A + k, B + k1, B + k)]
parts["brim"] = (bv, bf)
T = B0 + BH                                         # brim top (hat-local)

# ---------- CROWN DOME: 8-sided rings on the vertical axis, profile from the sheet ----------
NC = 8
dome_prof = [(-0.40, 0.80), (0.00, 0.78), (0.23, 0.72), (0.46, 0.61), (0.67, 0.48), (0.84, 0.33), (0.96, 0.17)]
DOME_TOP = 1.05
rings = []
for i, (h, r) in enumerate(dome_prof):
    off = 0.5 * (i % 2); ring = []
    for k in range(NC):
        a = 2 * math.pi * (k + off) / NC
        jr = r * (1 + (random.uniform(-JIT, JIT) if i >= 2 else 0.0))
        ring.append(Vector((jr * math.cos(a), jr * math.sin(a), T + h)))
    rings.append(ring)
parts["dome"] = loft(rings, cap_start=Vector((0, 0, T + dome_prof[0][0])), cap_end=Vector((0, 0, T + DOME_TOP)))

# ---------- DROOP ARM: 6-sided tapering tube, leaves the dome near the top, hangs out sideways/back ----------
NA = 6
d = Vector((-0.71, -0.71, 0)).normalized()             # 45 deg: the sheet side view shows it hanging back, the front view to the side          # -X = viewer's right in the front view; -Y = back (left in the side view)
POM_R = 0.18
ARM_REACH = 1.36                                     # pom centre distance from the axis (pom inner edge ~1.06 > brim 0.88)
ctrl = [d * 0.05 + Vector((0, 0, T + 0.70)), d * 0.45 + Vector((0, 0, T + 0.78)), d * 0.82 + Vector((0, 0, T + 0.56)),
        d * 1.10 + Vector((0, 0, T + 0.30)), d * ARM_REACH + Vector((0, 0, T + 0.12))]
arm_r = [0.30, 0.26, 0.20, 0.15, 0.10]
def catmull(P, t):
    n = len(P) - 1; s = min(n - 1e-6, t * n); i = int(s); u = s - i
    p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, n)]
    return 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (-p0 + 3 * p1 - 3 * p2 + p3) * u ** 3)
def lerp_list(L_, t):
    n = len(L_) - 1; s = min(n - 1e-6, t * n); i = int(s); u = s - i; return L_[i] * (1 - u) + L_[i + 1] * u
NS = 8
pts = [catmull(ctrl, i / (NS - 1)) for i in range(NS)]
arings = []; nrm = Vector((0, 0, 1))
for i in range(NS):
    tan = (pts[min(i + 1, NS - 1)] - pts[max(i - 1, 0)]).normalized()
    nrm = (nrm - tan * nrm.dot(tan)).normalized(); bi = tan.cross(nrm)
    r = lerp_list(arm_r, i / (NS - 1)); off = 0.5 * (i % 2); ring = []
    for k in range(NA):
        a = 2 * math.pi * (k + off) / NA
        jr = r * (1 + random.uniform(-JIT, JIT))
        ring.append(pts[i] + (nrm * math.cos(a) + bi * math.sin(a)) * jr)
    arings.append(ring)
t0 = (pts[1] - pts[0]).normalized(); t1 = (pts[-1] - pts[-2]).normalized()
parts["arm"] = loft(arings, cap_start=pts[0] - t0 * 0.08, cap_end=pts[-1] + t1 * 0.05)

# ---------- POM-POM: icosphere subdiv 2 (80 tris), jittered, at the arm tip ----------
POM_C = d * ARM_REACH + Vector((0, 0, T + 0.04))
bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=POM_R)
pv = [v.co.copy() * (1 + random.uniform(-0.07, 0.07)) + POM_C for v in bm.verts]
pf = [tuple(v.index for v in f.verts) for f in bm.faces]; bm.free()
parts["pom"] = (pv, pf)

# ---------- tilt back about X (front up), then drop so the brim's FRONT bottom edge = FRONT_BOTTOM_Z ----------
R = Matrix.Rotation(TILT, 4, "X")                  # +X rotation lifts +Y (front)
for k in parts: parts[k] = ([R @ v for v in parts[k][0]], parts[k][1])
bvs = parts["brim"][0]; ymax = max(v.y for v in bvs)
front_bot = min(v.z for v in bvs if v.y > ymax - 0.25)
dz = FRONT_BOTTOM_Z - front_bot
for k in parts: parts[k] = ([v + Vector((0, 0, dz)) for v in parts[k][0]], parts[k][1])
bvs = parts["brim"][0]; ymin = min(v.y for v in bvs)
back_bot = min(v.z for v in bvs if v.y < ymin + 0.25)

# ---------- scene ----------
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
def mat(name, rgba):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name); m.use_nodes = True
    next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = rgba
    m.diffuse_color = rgba; return m
def mk(name, V, F, rgba, tag="santahat"):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in V], [], [tuple(f) for f in F]); me.validate()
    for p in me.polygons: p.use_smooth = False
    me.materials.append(mat("M_" + name, rgba))
    o = bpy.data.objects.new(name, me); o["kind"] = tag; sc.collection.objects.link(o); return o

# closed-part checks + normals (per part), then split faces into tone objects by facet normal
L = Vector((0.45, 0.35, 0.82)).normalized()        # fixed light: up, a bit front and +X
report = {"parts": {}}
tone = {"HatRed": ([], []), "HatRedDark": ([], []), "HatFur": ([], []), "HatFurShade": ([], [])}
for pname, (V, F) in parts.items():
    bm = bmesh.new()
    for v in V: bm.verts.new(v)
    bm.verts.ensure_lookup_table()
    for f in F: bm.faces.new([bm.verts[i] for i in f])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    vol = bm.calc_volume(signed=True)
    if vol < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces); bm.normal_update(); vol = -vol
    open_e = sum(1 for e in bm.edges if not e.is_manifold)
    report["parts"][pname] = {"tris": len(bm.faces), "open_edges": open_e, "volume": round(vol, 4)}
    parts[pname] = ([v.co.copy() for v in bm.verts], [tuple(v.index for v in f.verts) for f in bm.faces])
    light, dark = ("HatRed", "HatRedDark") if pname in ("dome", "arm") else ("HatFur", "HatFurShade")
    for f in bm.faces:
        tgt = light if f.normal.dot(L) > (-0.15 if light == "HatRed" else -0.05) else dark
        Vt, Ft = tone[tgt]; base = len(Vt)
        Vt.extend(v.co.copy() for v in f.verts); Ft.append(tuple(range(base, base + len(f.verts))))
    bm.free()
hat = []
for name, (V, F) in tone.items():
    o = mk(name, V, F, hexc(COL[name]))
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bm.to_mesh(o.data); bm.free()
    hat.append(o)
tot = sum(len(o.data.polygons) for o in hat)
report.update(total_tris=tot, tilt_deg=round(math.degrees(TILT), 2), brim_front_bottom_z=round(FRONT_BOTTOM_Z, 3),
              brim_back_bottom_z=round(back_bot, 3),
              objects={o.name: {"color": COL[o.name], "tris": len(o.data.polygons)} for o in hat})
fit = {}
for o in hat:
    vs = [v.co for v in o.data.vertices]
    mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    c = (mn + mx) / 2; s = mx - mn
    fit[o.name] = {"offset_from_HatAttachment_roblox": [round(c.x, 4), round(c.z, 4), round(-c.y, 4)],
                   "size_roblox": [round(s.x, 4), round(s.z, 4), round(s.y, 4)]}
allv = [v.co for o in hat for v in o.data.vertices]
report["hat_bbox_blender"] = {"min": [round(min(v[i] for v in allv), 3) for i in range(3)], "max": [round(max(v[i] for v in allv), 3) for i in range(3)]}
pc = R @ POM_C + Vector((0, 0, dz)); report["pom_centre_blender"] = [round(c, 3) for c in pc]
report["fit"] = fit

# ---------- head proxy: 1.2 rounded cube, top at origin, two eye dots on the front at head-local Y +0.10 (z = -0.5) ----------
bpy.ops.mesh.primitive_cube_add(size=1.2, location=(0, 0, -0.6)); head = bpy.context.object; head.name = "HeadProxy"; head["kind"] = "proxy"
bv_ = head.modifiers.new("bev", "BEVEL"); bv_.width = 0.22; bv_.segments = 4
bpy.ops.object.modifier_apply(modifier="bev")
head.data.materials.append(mat("M_Head", hexc("#F5CD30")))
for sx in (-0.2, 0.2):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.07, segments=12, ring_count=8, location=(sx, 0.59, -0.5))
    e = bpy.context.object; e.scale = (0.8, 0.4, 1.3); e["kind"] = "proxy"; e.data.materials.append(mat("M_Eye", (0.02, 0.02, 0.02, 1)))

# head-through-crown gate: head proxy points above the brim TOP plane that are outside every hat part = head showing
part_bvh = [BVHTree.FromPolygons([tuple(v) for v in V], [tuple(f) for f in F]) for (V, F) in parts.values()]
def inside(p):
    for t in part_bvh:
        n, o_, dirv = 0, p.copy(), Vector((0.0123, 0.0071, 1.0)).normalized()
        while True:
            hit = t.ray_cast(o_, dirv)
            if hit[0] is None: break
            n += 1; o_ = hit[0] + dirv * 1e-5
        if n % 2 == 1: return True
    return False
bmh = bmesh.new(); bmh.from_mesh(head.data)
bmesh.ops.subdivide_edges(bmh, edges=bmh.edges, cuts=3, use_grid_fill=True)
nz = R @ Vector((0, 0, 1)); pz = (R @ Vector((0, 0, T))) + Vector((0, 0, dz))
poke = []
for v in bmh.verts:
    p = v.co + Vector((0, 0, -0.6))
    if (p - pz).dot(nz) > 0.0 and not inside(p): poke.append(tuple(round(c, 3) for c in p))
bmh.free()
report["head_points_above_brim_top_uncovered"] = len(poke); report["poke_samples"] = poke[:12]
print(json.dumps(report, indent=1))
json.dump(report, open(os.path.join(OUT, "build_report.json"), "w"), indent=1)

# ---------- renders ----------
sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "MATERIAL"
sc.render.film_transparent = True; sc.render.resolution_percentage = 100
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
def look(loc, target, ortho=None):
    cam.location = Vector(loc); cam.rotation_euler = (Vector(target) - cam.location).to_track_quat("-Z", "Y").to_euler()
    if ortho: cam.data.type = "ORTHO"; cam.data.ortho_scale = ortho
    else: cam.data.type = "PERSP"; cam.data.lens = 50
def shot(name, w=600, h=600):
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.render.filepath = os.path.join(GATE, name); bpy.ops.render.render(write_still=True)
def show(proxy):
    for o in sc.objects:
        if o.get("kind") == "proxy": o.hide_render = not proxy
# untilted sheet-matching silhouettes (the sheet draws the hat level): 800 px over 4 studs = 200 px/stud
show(False)
for o in hat: o.rotation_euler = (-TILT, 0, 0)
Z0 = dz + T - 0.0
look((10, 0, 0.3), (0, 0, 0.3), 4.0); shot("sil_side.png", 800, 800)        # camera on +X: front (+Y) right, back left
look((0, 10, 0.3), (0, 0, 0.3), 4.0); shot("sil_front.png", 800, 800)       # camera on +Y: -X (droop side) on the right
cam.data.type = "ORTHO"; cam.data.ortho_scale = 4.0; cam.location = (0, 0, 10); cam.rotation_euler = (0, 0, math.atan2(d.y, d.x))
shot("sil_top.png", 800, 800)   # looking down, turned so the droop points RIGHT as in the sheet's top view (its orientation is not stated)
for o in hat: o.rotation_euler = (0, 0, 0)
show(True)
H = Vector((0, 0, -0.10))
look((0, 7, -0.10), H, 3.3); shot("head_front.png")
look((7, 0, -0.10), H, 3.3); shot("head_side.png")
look((4.2, 4.6, 1.6), H); cam.data.lens = 55; shot("head_34.png")
look((-3.5, -4.6, 3.0), H); cam.data.lens = 55; shot("head_back34.png")
look((1.5, 2.0, 6.0), H); cam.data.lens = 55; shot("head_top.png")
look((0.3, 6.0, -0.9), H); cam.data.lens = 55; shot("head_low_front.png")   # player camera a bit below eye line
bpy.data.objects.remove(cam, do_unlink=True)

# ---------- export: hat objects only (identity transforms), from a temp scene ----------
tmp = bpy.data.scenes.new("SantaHatExport")
for o in hat: tmp.collection.objects.link(o)
bpy.context.window.scene = tmp
for o in tmp.objects: o.select_set(True)
glb = os.path.join(OUT, "SantaHat.glb")
bpy.ops.export_scene.gltf(filepath=glb, use_selection=True, use_active_scene=True, export_format="GLB", export_yup=True, export_apply=True)
print("glb", glb, os.path.getsize(glb))
