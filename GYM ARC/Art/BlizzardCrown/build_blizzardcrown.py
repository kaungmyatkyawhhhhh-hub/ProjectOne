# GYM ARC BLIZZARD CROWN (7 Dec 2026, WINTER LIFTS phase 2: the Blizzard Climb's top step, 3,000 Candy Canes).
# Skill: roblox-3d-model-from-sheet (wearable = smooth premium, not low-poly; crystals keep their 6 flat sides).
# Sheets: blizzardcrown_turnaround.jpg, blizzardcrown_exploded.jpg (Gemini). Numbers: build_spec.json ("applied_by_build_script").
# One object per exploded-sheet part, one Roblox material each: Band (gold), Snow, Spikes (ice shell), Cores (neon blue
# inside the shells), Gems (ice-blue faceted front/back gems + 4 round side gems).
# Run: "C:\Program Files\Blender Foundation\Blender 3.6\blender.exe" --background --factory-startup --python build_blizzardcrown.py -- <outdir>
# Frame: 1 unit = 1 stud. Origin = head HatAttachment (top centre of the head). Blender Z = up, +Y = face front.
import bpy, bmesh, math, os, sys, json, random
from mathutils import Vector, Matrix, noise

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.dirname(os.path.abspath(__file__))
GATE = os.path.join(OUT, "gate"); os.makedirs(GATE, exist_ok=True)
random.seed(11)
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene

RI, RO, H, B0 = 0.64, 0.75, 0.42, -0.26
T = B0 + H                       # band top
RM = (RI + RO) / 2

def make_obj(name, verts, faces, smooth=True, angle=40):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    me.validate(); me.update()
    ob = bpy.data.objects.new(name, me)
    sc.collection.objects.link(ob)
    for p in me.polygons: p.use_smooth = smooth
    if smooth:
        me.use_auto_smooth = True
        me.auto_smooth_angle = math.radians(angle)
    return ob

def lathe(profile, n):
    # profile: list of (r, z), open curve from inside-bottom around to inside-top; closed ring around Z
    vs, fs = [], []
    m = len(profile)
    for i in range(n):
        a = 2 * math.pi * i / n
        for r, z in profile:
            vs.append(Vector((r * math.sin(a), r * math.cos(a), z)))
    for i in range(n):
        for j in range(m):
            a = i * m + j; b = i * m + (j + 1) % m
            c = ((i + 1) % n) * m + (j + 1) % m; d = ((i + 1) % n) * m + j
            fs.append((a, d, c, b))
    return vs, fs

def rounded(points, rad, steps=3):
    # round each corner of a closed polyline (r, z) by `rad`
    out = []
    k = len(points)
    for i in range(k):
        p0, p1, p2 = Vector(points[i - 1]), Vector(points[i]), Vector(points[(i + 1) % k])
        a, b = (p0 - p1), (p2 - p1)
        ra = min(rad, a.length * 0.45, b.length * 0.45)
        s, e = p1 + a.normalized() * ra, p1 + b.normalized() * ra
        for t in range(steps + 1):
            u = t / steps
            q = (1 - u) ** 2 * s + 2 * (1 - u) * u * p1 + u ** 2 * e
            out.append((q.x, q.y))
    return out

# ---------------- GOLD BAND: inner wall, bottom rim, recessed face, top rim (sheet: two raised rims, a flat face between) ----------------
RB = 0.028                                  # rim bulge
band_poly = [(RI, B0), (RO + RB, B0), (RO + RB, B0 + 0.075), (RO, B0 + 0.095), (RO, T - 0.095), (RO + RB, T - 0.075), (RO + RB, T), (RI, T)]
band = make_obj("Band", *lathe(rounded(band_poly, 0.022, 2), 64), smooth=True, angle=50)

# gem settings (gold bezels) round the front and back gems: a hexagon ring proud of the band face
def hexagon(w, h):
    return [(0, h / 2), (w / 2, h / 4), (w / 2, -h / 4), (0, -h / 2), (-w / 2, -h / 4), (-w / 2, h / 4)]

def on_band(theta_deg, u, v, out):
    # a point on the band's outer face: u = sideways (tangent), v = up, out = outward from the band axis
    th = math.radians(theta_deg)
    radial = Vector((math.sin(th), math.cos(th), 0)); tangent = Vector((math.cos(th), -math.sin(th), 0))
    zc = B0 + H / 2
    return radial * (RO + out) + tangent * u + Vector((0, 0, zc + v))

bez_v, bez_f = [], []
for theta, (w, h) in ((0, (0.22, 0.30)), (180, (0.19, 0.26))):
    base = len(bez_v)
    outer = hexagon(w + 0.07, h + 0.07); inner = hexagon(w + 0.005, h + 0.005)
    for ring, out in ((outer, -0.01), (outer, 0.035), (inner, 0.035), (inner, -0.01)):
        for (u, v) in ring: bez_v.append(on_band(theta, u, v, out))
    for r in range(4):
        for i in range(6):
            a = base + r * 6 + i; b = base + r * 6 + (i + 1) % 6
            c = base + ((r + 1) % 4) * 6 + (i + 1) % 6; d = base + ((r + 1) % 4) * 6 + i
            bez_f.append((a, b, c, d))
bezel = make_obj("Bezel", bez_v, bez_f, smooth=False)

# ---------------- SNOW RIM: a lumpy soft tube on the band top (24 lumps, sheet: piled, uneven) ----------------
NU, NV, LUMPS, TR = 96, 12, 24, 0.075
sv, sf = [], []
for i in range(NU):
    a = 2 * math.pi * i / NU
    lump = 0.5 + 0.5 * math.cos(LUMPS * a + 0.7 * math.sin(5 * a))
    tr = TR * (0.78 + 0.42 * lump ** 0.7) * (1 + 0.12 * noise.noise(Vector((math.sin(a) * 4, math.cos(a) * 4, 0.3))))
    cr = RM - 0.035                       # (sheet TOP view: the snow lies wide, mostly inward)
    cz = T + tr * 0.55
    for j in range(NV):
        b = 2 * math.pi * j / NV
        r = cr + tr * 1.8 * math.cos(b)
        z = cz + tr * math.sin(b) * (1.0 if math.sin(b) > 0 else 0.6)
        sv.append(Vector((r * math.sin(a), r * math.cos(a), z)))
for i in range(NU):
    for j in range(NV):
        a = i * NV + j; b = i * NV + (j + 1) % NV
        c = ((i + 1) % NU) * NV + (j + 1) % NV; d = ((i + 1) % NU) * NV + j
        sf.append((a, d, c, b))
snow = make_obj("Snow", sv, sf, smooth=True, angle=80)

# ---------------- ICE SPIKES: 7 six-sided crystals, tallest at the front (sheet heights), each with a neon core ----------------
TALL = 1.24   # sheet FRONT view: tallest spike = 0.68 x the band's width
# angles: the sheet's FRONT view puts the 2nd pair at ~+-40 deg and the 3rd at the edges (spec said 51 / 103 / 154)
SPIKES = [(0, 1.0, 0.22), (40, 0.73, 0.18), (-40, 0.73, 0.18), (85, 0.56, 0.16), (-85, 0.56, 0.16),
          (140, 0.44, 0.14), (-140, 0.44, 0.14)]
W_REF = 2 * RO
def crystal(theta_deg, height, width, scale_r=1.0, scale_h=1.0):
    th = math.radians(theta_deg)
    radial = Vector((math.sin(th), math.cos(th), 0))
    up = (Vector((0, 0, 1)) + radial * 0.05).normalized()          # leans out a little
    side = radial.cross(Vector((0, 0, 1))).normalized()
    fwd = up.cross(side).normalized()
    base = radial * (RI + 0.045) + Vector((0, 0, T - 0.05))   # rooted inside the band's top, under the snow
    rad = width / 2 * scale_r
    hh = (height + 0.05) * scale_h
    shaft = hh * 0.74
    vs = []
    for z in (0.0, shaft):
        for k in range(6):
            a = 2 * math.pi * k / 6 + math.pi / 6
            vs.append(base + up * z + side * (rad * math.cos(a)) + fwd * (rad * math.sin(a)))
    vs.append(base + up * hh)
    vs.append(base + up * 0.0)
    fs = []
    for k in range(6):
        k2 = (k + 1) % 6
        fs.append((k, k2, 6 + k2, 6 + k))
        fs.append((6 + k, 6 + k2, 12))
        fs.append((k2, k, 13))
    return vs, fs
def merged(name, parts, smooth):
    vs, fs = [], []
    for pv, pf in parts:
        o = len(vs); vs += pv; fs += [tuple(i + o for i in f) for f in pf]
    return make_obj(name, vs, fs, smooth=smooth)
spikes = merged("Spikes", [crystal(t, TALL * h, W_REF * w) for t, h, w in SPIKES], smooth=False)
cores = merged("Cores", [crystal(t, TALL * h, W_REF * w, 0.5, 0.86) for t, h, w in SPIKES], smooth=False)

# ---------------- GEMS: faceted elongated hexagons front/back (table + crown facets), 4 round side gems ----------------
gem_parts = []
for theta, (w, h, d) in ((0, (0.22, 0.30, 0.08)), (180, (0.19, 0.26, 0.07))):
    outline = hexagon(w, h); table = hexagon(w * 0.52, h * 0.55)
    vs = [on_band(theta, u, v, -0.005) for u, v in outline] + [on_band(theta, u, v, 0.04 + d * 0.3) for u, v in outline] + \
         [on_band(theta, u * 1.0, v * 1.0, 0.04 + d * 0.3) for u, v in []] + [on_band(theta, u, v, 0.04 + d) for u, v in table]
    fs = []
    for k in range(6):
        k2 = (k + 1) % 6
        fs.append((k, k2, 6 + k2, 6 + k))          # girdle
        fs.append((6 + k, 6 + k2, 12 + k2, 12 + k))  # crown facets
    fs.append(tuple(12 + k for k in range(6)))      # table
    fs.append(tuple(reversed(range(6))))            # back
    gem_parts.append((vs, fs))
for theta in (45, 135, -135, -45):
    r = 0.06
    c = on_band(theta, 0, 0, 0.0)
    th = math.radians(theta); radial = Vector((math.sin(th), math.cos(th), 0)); side = radial.cross(Vector((0, 0, 1)))
    vs, fs = [], []
    NA, NB = 16, 6
    for j in range(NB + 1):
        b = (math.pi / 2) * j / NB
        for i in range(NA):
            a = 2 * math.pi * i / NA
            vs.append(c + radial * (r * 0.9 * math.sin(b)) + side * (r * math.cos(b) * math.cos(a)) + Vector((0, 0, r * math.cos(b) * math.sin(a))))
    for j in range(NB):
        for i in range(NA):
            a = j * NA + i; b2 = j * NA + (i + 1) % NA
            fs.append((a, b2, b2 + NA, a + NA))
    gem_parts.append((vs, fs))
gems = merged("Gems", gem_parts, smooth=False)
# the round gems are smooth domes: smooth their faces only
gm = gems.data
n_hex = sum(len(p[1]) for p in gem_parts[:2])
for i, p in enumerate(gm.polygons): p.use_smooth = i >= n_hex
gm.use_auto_smooth = True; gm.auto_smooth_angle = math.radians(60)

# a gold setting ring round each side gem (part of the bezel look)
ring_parts = []
for theta in (45, 135, -135, -45):
    th = math.radians(theta); radial = Vector((math.sin(th), math.cos(th), 0)); side = radial.cross(Vector((0, 0, 1)))
    c = on_band(theta, 0, 0, -0.005)
    vs, fs = [], []
    NA = 20
    for j, (rr, out) in enumerate(((0.085, 0.0), (0.085, 0.022), (0.062, 0.022), (0.062, 0.0))):
        for i in range(NA):
            a = 2 * math.pi * i / NA
            vs.append(c + radial * out + side * (rr * math.cos(a)) + Vector((0, 0, rr * math.sin(a))))
    for j in range(4):
        for i in range(NA):
            a = j * NA + i; b2 = j * NA + (i + 1) % NA
            c2 = ((j + 1) % 4) * NA + (i + 1) % NA; d = ((j + 1) % 4) * NA + i
            fs.append((a, b2, c2, d))
    ring_parts.append((vs, fs))
rings = merged("GemRings", ring_parts, smooth=True)

# normals outward
for ob in bpy.data.objects:
    bm = bmesh.new(); bm.from_mesh(ob.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(ob.data); bm.free()

# ---------------- colours (viewport + glb base colour; Roblox gets its materials in Studio) ----------------
COL = {"Band": "#F2B51F", "Bezel": "#E0A21A", "GemRings": "#E0A21A", "Snow": "#F4F8FF", "Spikes": "#CFF3FF", "Cores": "#4AA8E8", "Gems": "#7FD4FF"}
def hexc(h):
    h = h.lstrip("#"); return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (1,)
for ob in bpy.data.objects:
    m = bpy.data.materials.new(ob.name + "Mat"); m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = hexc(COL[ob.name])
    m.diffuse_color = hexc(COL[ob.name])
    ob.data.materials.append(m)

# ---------------- report ----------------
tris = {ob.name: sum(len(p.vertices) - 2 for p in ob.data.polygons) for ob in bpy.data.objects}
mn = Vector((1e9,) * 3); mx = Vector((-1e9,) * 3)
for ob in bpy.data.objects:
    for v in ob.data.vertices:
        mn = Vector(map(min, mn, v.co)); mx = Vector(map(max, mx, v.co))
rep = {"tris": tris, "total_tris": sum(tris.values()), "bbox_min": list(mn), "bbox_max": list(mx), "size": list(mx - mn)}
json.dump(rep, open(os.path.join(OUT, "build_report.json"), "w"), indent=1)
print("REPORT", json.dumps(rep))

# ---------------- gate renders: ortho SIDE (front to the right), TOP, FRONT on magenta ----------------
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "MATERIAL"
sc.render.film_transparent = False
sc.world = bpy.data.worlds.new("W") if not sc.world else sc.world
sc.display.shading.background_type = "VIEWPORT" if hasattr(sc.display.shading, "background_type") else sc.display.shading.background_type
try:
    sc.world.color = (1, 0, 1)
except Exception:
    pass
sc.render.resolution_x = 800; sc.render.resolution_y = 800
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.2
ctr = (mn + mx) / 2
def shot(name, pos, rot):
    cam.location = ctr + Vector(pos); cam.rotation_euler = rot
    sc.render.filepath = os.path.join(GATE, name + ".png"); bpy.ops.render.render(write_still=True)
shot("side", (5, 0, 0), (math.pi / 2, 0, math.pi / 2))      # looking -X: front (+Y) to the right
shot("front", (0, 5, 0), (math.pi / 2, 0, math.pi))          # looking -Y at the face
shot("top", (0, 0, 5), (0, 0, 0))
shot("three_quarter", (3.2, 3.6, 2.2), (math.radians(65), 0, math.radians(138)))
bpy.data.objects.remove(cam, do_unlink=True)

# ---------------- export glb (only the crown parts) ----------------
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "BlizzardCrown.glb"), export_format="GLB", use_selection=True, export_apply=True)
print("DONE")
