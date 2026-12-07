# GYM ARC LIFT FX sets (7 Dec 2026, worker lift-fx). Exclusive lifting VFX sets, every piece a Blender mesh.
# Skill: roblox-3d-model-from-sheet. v1-v3 (7 Dec) were built procedurally from ONE overview sheet (sheet/liftfx_sets_sheet_chatgpt.png),
# NOT from per-set sheets / a build spec (owner caught it). v4 rebuilds every piece from sheet/<set>_exploded + build_spec.json.
# Style: faceted low-poly VFX (flat shading, 5-8 sided, chunky readable shapes), same family as Art/VFX/lift_vfx.py.
# Each set has 6 pieces (Roblox MeshPart names): <Set>_Ring, <Set>_Floor, <Set>_Spike, <Set>_Bit, <Set>_Aura, <Set>_Emblem.
# Every mesh is centred on its own bounds centre, about 2 units across its biggest side (LiftFX sizes them in studs).
# Headless:  "C:\Program Files\Blender Foundation\Blender 3.6\blender.exe" -b --factory-startup --python build_liftfx_sets.py
# Outputs:   mesh/LiftFXSets.glb (all pieces), gate/pieces_<set>.png renders, gate/mesh_report.json (tris, open edges)
import bpy, bmesh, math, random, json, os, sys
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else r"D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\LiftFX"
OUT = os.path.join(HERE, "mesh"); GATE = os.path.join(HERE, "gate")
os.makedirs(OUT, exist_ok=True); os.makedirs(GATE, exist_ok=True)
SPEC_PATH = os.path.join(HERE, "sheet", "build_spec.json")
SPEC = json.load(open(SPEC_PATH)) if os.path.exists(SPEC_PATH) else {}
TAU = math.pi * 2

scn = bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)

def sp(set_, piece, key, default):
    return SPEC.get(set_, {}).get(piece, {}).get(key, default)

def finish(name, bm, jitter=0.0, seed=1):
    rnd = random.Random(seed)
    if jitter:
        for v in bm.verts:
            v.co += Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))) * jitter
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    # centre on bounds, scale so the biggest side = 2
    lo = Vector((min(v.co.x for v in bm.verts), min(v.co.y for v in bm.verts), min(v.co.z for v in bm.verts)))
    hi = Vector((max(v.co.x for v in bm.verts), max(v.co.y for v in bm.verts), max(v.co.z for v in bm.verts)))
    c, size = (lo + hi) / 2, max(hi - lo)
    for v in bm.verts: v.co = (v.co - c) * (2 / size)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me); scn.collection.objects.link(ob)
    return ob

def hull(bm, pts):
    vs = [bm.verts.new(p) for p in pts]
    bmesh.ops.convex_hull(bm, input=vs)
    for v in [v for v in bm.verts if not v.link_faces]: bm.verts.remove(v)

def lathe(bm, prof, seg, wobble=None, cap_top=False, cap_bottom=False):
    rings = []
    for i in range(seg):
        a = TAU * i / seg
        rings.append([bm.verts.new((math.cos(a) * r * (wobble(a, k) if wobble else 1), math.sin(a) * r * (wobble(a, k) if wobble else 1), h))
                      for k, (r, h) in enumerate(prof)])
    for i in range(seg):
        A, B = rings[i], rings[(i + 1) % seg]
        for k in range(len(prof) - 1):
            bm.faces.new((A[k], B[k], B[k + 1], A[k + 1]))
    if cap_top: bm.faces.new([r[-1] for r in rings][::-1]) if prof[-1][0] > 1e-4 else None
    if cap_bottom: bm.faces.new([r[0] for r in rings]) if prof[0][0] > 1e-4 else None
    return rings

def ring_base(bm, ri=0.58, h=0.22, seg=40, wob=0.03, crest=None):
    band = 1 - ri
    prof = [(ri, 0), (ri + band * 0.05, h * 0.5), (ri + band * 0.22, h), (ri + band * 0.5, h * 0.8), (ri + band * 0.8, h * 0.35), (1.0, 0), (ri + band * 0.5, -0.02)]
    rings = lathe(bm, prof, seg, lambda a, k: 1 + wob * math.sin(a * 7))
    for i in range(seg):  # close the profile loop (last -> first)
        A, B = rings[i], rings[(i + 1) % seg]
        bm.faces.new((A[-1], B[-1], B[0], A[0]))
    return rings

def tooth(bm, base_c, out_dir, up, w, hgt, sides=4, lean=0.35):
    """a faceted pyramid/crystal: base polygon around base_c, tip up + out"""
    side = out_dir.cross(Vector((0, 0, 1))).normalized()
    pts = []
    for i in range(sides):
        a = TAU * i / sides + 0.3
        pts.append(base_c + side * math.cos(a) * w + out_dir * math.sin(a) * w * 0.7 - Vector((0, 0, 0.02)))
    pts.append(base_c + Vector((0, 0, hgt)) + out_dir * hgt * lean)
    hull(bm, pts)

def star_patch(bm, points, r_out, r_in, thick, z=0.0, twist=0.0):
    n = points * 2
    top, bot = [], []
    for i in range(n):
        a = TAU * i / n + twist
        r = r_out if i % 2 == 0 else r_in
        top.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, z + thick)))
        bot.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)))
    ct, cb = bm.verts.new((0, 0, z + thick * 1.6)), bm.verts.new((0, 0, z))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((top[i], top[j], ct)); bm.faces.new((bot[j], bot[i], cb))
        bm.faces.new((bot[i], bot[j], top[j], top[i]))

def prism_from_outline(bm, outline, depth, bevel_z=0.0):
    """extrude a 2D outline (x, z) along y: for bolts and flat emblems; triangulated by fan from the centroid (convex-ish)"""
    cx = sum(p[0] for p in outline) / len(outline); cz = sum(p[1] for p in outline) / len(outline)
    F = [bm.verts.new((x, -depth / 2, z)) for x, z in outline]
    B = [bm.verts.new((x, depth / 2, z)) for x, z in outline]
    cf, cb = bm.verts.new((cx, -depth / 2 - bevel_z, cz)), bm.verts.new((cx, depth / 2 + bevel_z, cz))
    n = len(outline)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((F[j], F[i], cf)); bm.faces.new((B[i], B[j], cb))
        bm.faces.new((F[i], F[j], B[j], B[i]))

def shell(bm, tongues, tongue_h, seg=None, bulge=1.0, rnd=None, jag=0.0):
    """aura shell: a cup open at the bottom, lip broken into tongues (flame bulbs / icy tongues / jagged arcs)"""
    seg = seg or tongues * 4
    rows = [(0.55, 0.0), (0.95 * bulge, 0.18), (1.0 * bulge, 0.42), (0.86, 0.68), (0.62, 0.86), (0.4, 1.0)]
    rings = []
    for i in range(seg):
        a = TAU * i / seg
        f = 0.5 + 0.5 * math.cos(a * tongues)  # 1 at a tongue, 0 between
        row = []
        for k, (r, h) in enumerate(rows):
            lift = (h ** 1.6) * tongue_h * (f ** 1.4) if k >= 2 else 0
            jj = (rnd.uniform(-jag, jag) if rnd and jag else 0)
            rr = r * (1 - 0.35 * (1 - f) * (h ** 2)) + jj
            row.append(bm.verts.new((math.cos(a) * rr, math.sin(a) * rr, h + lift)))
        rings.append(row)
    for i in range(seg):
        A, B = rings[i], rings[(i + 1) % seg]
        for k in range(len(rows) - 1):
            bm.faces.new((A[k], B[k], B[k + 1], A[k + 1]))

# ---------------------------------------------------------------- per-set builders
def frost():
    S = "Frost"; out = []
    bm = bmesh.new(); ring_base(bm, ri=0.6, h=0.18, seg=36)
    n = sp(S, "Ring", "teeth", 14)
    for i in range(n):
        a = TAU * i / n; d = Vector((math.cos(a), math.sin(a), 0))
        tooth(bm, d * 0.78 + Vector((0, 0, 0.1)), d, 1, 0.12, 0.62 if i % 2 == 0 else 0.38, sides=4, lean=0.4)
    out.append(finish(S + "_Ring", bm, 0.006, 11))
    bm = bmesh.new(); star_patch(bm, 6, 1.0, 0.42, 0.05, twist=0.1)
    for i in range(6):  # small crystals at the star's inner corners
        a = TAU * (i + 0.5) / 6; d = Vector((math.cos(a), math.sin(a), 0))
        tooth(bm, d * 0.36, d, 1, 0.06, 0.16, sides=3, lean=0.3)
    out.append(finish(S + "_Floor", bm, 0.0, 12))
    bm = bmesh.new()  # one faceted hexagonal ice spike: wide base, long point, a side crystal
    hull(bm, [Vector((math.cos(TAU * i / 6) * 0.22, math.sin(TAU * i / 6) * 0.22, 0)) for i in range(6)] +
         [Vector((math.cos(TAU * i / 6 + 0.5) * 0.17, math.sin(TAU * i / 6 + 0.5) * 0.17, 0.95)) for i in range(6)] + [Vector((0.03, 0, 1.7))])
    hull(bm, [Vector((0.12, 0, 0.05)), Vector((0.24, 0.08, 0.05)), Vector((0.24, -0.08, 0.05)), Vector((0.2, 0, 0.0)), Vector((0.46, 0, 0.75))])
    out.append(finish(S + "_Spike", bm, 0.0, 13))
    rnd = random.Random(14); bm = bmesh.new()
    hull(bm, [Vector((rnd.uniform(-0.18, 0.18), rnd.uniform(-0.12, 0.12), rnd.uniform(-0.2, 0.2))) for _ in range(7)] + [Vector((0, 0, 0.62)), Vector((0, 0, -0.3))])
    out.append(finish(S + "_Bit", bm, 0.0, 14))
    bm = bmesh.new(); shell(bm, 6, 0.55, rnd=random.Random(15), jag=0.03)
    out.append(finish(S + "_Aura", bm, 0.0, 15))
    bm = bmesh.new()  # snowflake: 6 faceted arms with 2 side twigs each, a hex hub
    hull(bm, [Vector((math.cos(TAU * i / 6) * 0.22, 0.06 * (1 if i % 2 else -1) * 0, math.sin(TAU * i / 6) * 0.22)) + Vector((0, d, 0)) for i in range(6) for d in (-0.07, 0.07)])
    for i in range(6):
        a = TAU * i / 6; d = Vector((math.cos(a), 0, math.sin(a))); s = Vector((-math.sin(a), 0, math.cos(a)))
        hull(bm, [d * 0.15 + s * 0.06 + Vector((0, y, 0)) for y in (-0.05, 0.05)] + [d * 0.15 - s * 0.06 + Vector((0, y, 0)) for y in (-0.05, 0.05)] + [d * 1.0, d * 0.92 + Vector((0, 0.04, 0))])
        for t, L in ((0.5, 0.3), (0.72, 0.2)):
            for sg in (1, -1):
                base = d * t
                tip = base + (d * 0.55 + s * sg * 0.85).normalized() * L
                hull(bm, [base + s * 0.035 + Vector((0, y, 0)) for y in (-0.035, 0.035)] + [base - s * 0.035 + Vector((0, y, 0)) for y in (-0.035, 0.035)] + [tip])
    out.append(finish(S + "_Emblem", bm, 0.0, 16))
    return out

def inferno():
    S = "Inferno"; out = []
    bm = bmesh.new(); ring_base(bm, ri=0.58, h=0.2, seg=40)
    n = sp(S, "Ring", "tongues", 10)
    for i in range(n):  # flame tongues leaning outward and twisting
        a = TAU * i / n; d = Vector((math.cos(a), math.sin(a), 0)); s = Vector((-d.y, d.x, 0))
        H = 0.95 if i % 2 == 0 else 0.65
        hull(bm, [d * 0.72 + s * 0.14, d * 0.72 - s * 0.14, d * 0.88, d * 0.62, d * 0.8 + s * 0.12 + Vector((0, 0, H * 0.45))])
        hull(bm, [d * 0.8 + s * 0.12 + Vector((0, 0, H * 0.45)) + s * 0.08, d * 0.8 + s * 0.12 + Vector((0, 0, H * 0.45)) - s * 0.1, d * 0.84 + s * 0.12 + Vector((0, 0, H * 0.4)), d * 0.74 + s * 0.12 + Vector((0, 0, H * 0.4)), d * 0.86 + s * 0.02 + Vector((0, 0, H))])
    out.append(finish(S + "_Ring", bm, 0.006, 21))
    bm = bmesh.new()  # lava crack: 8 jagged wedges radiating from a molten core
    rnd = random.Random(22)
    hull(bm, [Vector((math.cos(TAU * i / 8) * 0.3, math.sin(TAU * i / 8) * 0.3, z)) for i in range(8) for z in (0, 0.05)])
    for i in range(8):
        a = TAU * i / 8 + rnd.uniform(-0.2, 0.2); d = Vector((math.cos(a), math.sin(a), 0)); s = Vector((-d.y, d.x, 0))
        L = rnd.uniform(0.75, 1.0); kink = s * rnd.uniform(-0.12, 0.12)
        hull(bm, [d * 0.25 + s * 0.08, d * 0.25 - s * 0.08, d * 0.25 + Vector((0, 0, 0.04)), d * L * 0.55 + kink + s * 0.05, d * L * 0.55 + kink - s * 0.05])
        hull(bm, [d * L * 0.55 + kink + s * 0.05, d * L * 0.55 + kink - s * 0.05, d * L * 0.55 + kink + Vector((0, 0, 0.03)), d * L - kink * 0.5])
    out.append(finish(S + "_Floor", bm, 0.0, 22))
    bm = bmesh.new()  # one flame tongue: 5-sided lathe that S-curves to a tip
    prof = [(0.32, 0.0), (0.36, 0.2), (0.3, 0.55), (0.2, 0.95), (0.1, 1.3), (0.0, 1.65)]
    rings = []
    for k, (r, h) in enumerate(prof):
        off = Vector((math.sin(h * 2.4) * 0.18, 0, 0))
        rings.append([bm.verts.new(Vector((math.cos(TAU * i / 5 + k * 0.35) * r, math.sin(TAU * i / 5 + k * 0.35) * r, h)) + off) for i in range(5)])
    for k in range(len(prof) - 1):
        for i in range(5):
            j = (i + 1) % 5
            bm.faces.new((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]))
    bm.faces.new([v for v in rings[0]][::-1])
    out.append(finish(S + "_Spike", bm, 0.0, 23))
    rnd = random.Random(24); bm = bmesh.new()
    hull(bm, [Vector((math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b) * 0.8)) * rnd.uniform(0.7, 1.0) for a, b in [(rnd.uniform(0, 6.28), rnd.uniform(-1.4, 1.4)) for _ in range(14)]])
    out.append(finish(S + "_Bit", bm, 0.0, 24))
    bm = bmesh.new(); shell(bm, 7, 0.9, rnd=random.Random(25), jag=0.02)
    out.append(finish(S + "_Aura", bm, 0.0, 25))
    bm = bmesh.new()  # flame emblem: 3 fanned tongues, thick faceted
    for ang, L in ((-0.45, 0.75), (0.0, 1.0), (0.45, 0.75)):
        d = Vector((math.sin(ang), 0, math.cos(ang))); s = Vector((math.cos(ang), 0, -math.sin(ang)))
        hull(bm, [s * 0.18 + Vector((0, y, 0)) for y in (-0.08, 0.08)] + [-s * 0.18 + Vector((0, y, 0)) for y in (-0.08, 0.08)] +
             [d * L * 0.45 + s * 0.2, d * L * 0.45 - s * 0.14, d * L * 0.45 + Vector((0, 0.1, 0)), d * L + s * 0.08])
    out.append(finish(S + "_Emblem", bm, 0.0, 26))
    return out

def bolt_outline(h=1.0, w=0.32):
    # a chunky lightning bolt (x, z), top to bottom
    return [(-0.05, h), (w, h), (0.08, 0.55 * h), (w * 0.9, 0.58 * h), (-0.12, -0.0), (0.0, 0.42 * h), (-w * 0.75, 0.40 * h)]

def thunder():
    S = "Thunder"; out = []
    bm = bmesh.new(); ring_base(bm, ri=0.66, h=0.12, seg=48)
    n = sp(S, "Ring", "zigs", 8)  # (owner eye: Frost-like teeth read the same) small lightning bolts standing on the crest
    for i in range(n):
        a = TAU * i / n; d = Vector((math.cos(a), math.sin(a), 0)); s = Vector((-d.y, d.x, 0))
        H = 0.62 if i % 2 == 0 else 0.44
        z0 = Vector((0, 0, 0.08))
        P = lambda u, v: d * 0.8 + s * (u * H) + Vector((0, 0, v * H)) + z0
        t = d * 0.05
        # bolt = 2 slanted slabs: top slab leans one way, lower slab the other, tip down into the ring
        hull(bm, [P(-0.05, 1.0) + t, P(-0.05, 1.0) - t, P(0.3, 1.0) + t, P(0.3, 1.0) - t, P(0.02, 0.45) + t, P(0.02, 0.45) - t, P(0.3, 0.5) + t, P(0.3, 0.5) - t])
        hull(bm, [P(-0.12, 0.58) + t, P(-0.12, 0.58) - t, P(0.22, 0.55) + t, P(0.22, 0.55) - t, P(-0.05, 0.0) + t * 0.5, P(-0.05, 0.0) - t * 0.5])
    out.append(finish(S + "_Ring", bm, 0.004, 31))
    bm = bmesh.new()  # scorch: star with zig-zag branches
    star_patch(bm, 5, 0.5, 0.2, 0.04)
    rnd = random.Random(32)
    for i in range(7):
        a = TAU * i / 7 + rnd.uniform(-0.2, 0.2); d = Vector((math.cos(a), math.sin(a), 0)); s = Vector((-d.y, d.x, 0))
        p0 = d * 0.35; p1 = d * 0.62 + s * 0.12; p2 = d * 0.78 - s * 0.08; p3 = d * 1.0 + s * 0.05
        for A, B, w in ((p0, p1, 0.05), (p1, p2, 0.04), (p2, p3, 0.03)):
            n2 = (B - A).cross(Vector((0, 0, 1))).normalized() * w
            hull(bm, [A + n2, A - n2, B + n2 * 0.8, B - n2 * 0.8, (A + B) / 2 + Vector((0, 0, 0.035))])
    out.append(finish(S + "_Floor", bm, 0.0, 32))
    bm = bmesh.new(); prism_from_outline(bm, bolt_outline(2.2, 0.55), 0.22, 0.05)  # a striking bolt (tall)
    out.append(finish(S + "_Spike", bm, 0.0, 33))
    bm = bmesh.new()  # spark: long diamond
    hull(bm, [Vector((0, 0, 0.5)), Vector((0, 0, -0.5)), Vector((0.09, 0, 0)), Vector((-0.09, 0, 0)), Vector((0, 0.09, 0.05)), Vector((0, -0.09, -0.05))])
    out.append(finish(S + "_Bit", bm, 0.0, 34))
    bm = bmesh.new(); shell(bm, 9, 0.45, rnd=random.Random(35), jag=0.06)
    out.append(finish(S + "_Aura", bm, 0.0, 35))
    bm = bmesh.new(); prism_from_outline(bm, bolt_outline(1.0, 0.36), 0.18, 0.06)
    out.append(finish(S + "_Emblem", bm, 0.0, 36))
    return out

def star3d(bm, points, r_out, r_in, depth, center=Vector((0, 0, 0)), axis="y", rot=0.0):
    n = points * 2
    ring = []
    for i in range(n):
        a = TAU * i / n + rot
        r = r_out if i % 2 == 0 else r_in
        p = Vector((math.cos(a) * r, 0, math.sin(a) * r)) if axis == "y" else Vector((math.cos(a) * r, math.sin(a) * r, 0))
        ring.append(bm.verts.new(center + p))
    off = Vector((0, depth, 0)) if axis == "y" else Vector((0, 0, depth))
    f, b = bm.verts.new(center - off), bm.verts.new(center + off)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((ring[i], ring[j], f)); bm.faces.new((ring[j], ring[i], b))

def galaxy():
    S = "Galaxy"; out = []
    bm = bmesh.new(); ring_base(bm, ri=0.62, h=0.16, seg=40, wob=0.05)
    n = sp(S, "Ring", "stars", 8)
    for i in range(n):  # 4-point stars riding the crest
        a = TAU * i / n; d = Vector((math.cos(a), math.sin(a), 0))
        star3d(bm, 4, 0.2 if i % 2 == 0 else 0.13, 0.06, 0.05, center=d * 0.8 + Vector((0, 0, 0.32 if i % 2 == 0 else 0.24)), axis="z", rot=a)
    out.append(finish(S + "_Ring", bm, 0.0, 41))
    bm = bmesh.new()  # rift: a 2-armed spiral swirl patch + dark core disc
    hull(bm, [Vector((math.cos(TAU * i / 8) * 0.28, math.sin(TAU * i / 8) * 0.28, z)) for i in range(8) for z in (0, 0.04)])
    for arm in range(3):
        for k in range(10):
            t0, t1 = k / 10, (k + 1) / 10
            def at(t): a = arm * TAU / 3 + t * 3.4; r = 0.25 + t * 0.75; return Vector((math.cos(a) * r, math.sin(a) * r, 0))
            A, B = at(t0), at(t1); w = 0.11 * (1 - t0) + 0.02
            nn = (B - A).cross(Vector((0, 0, 1))).normalized()
            hull(bm, [A + nn * w, A - nn * w, B + nn * w * 0.85, B - nn * w * 0.85, (A + B) / 2 + Vector((0, 0, 0.04))])
    out.append(finish(S + "_Floor", bm, 0.0, 42))
    bm = bmesh.new()  # crystal star pillar: 4-point star cross-section, tapering to a tip
    sec = lambda r, z, rot: [Vector((math.cos(TAU * i / 8 + rot) * (r if i % 2 == 0 else r * 0.4), math.sin(TAU * i / 8 + rot) * (r if i % 2 == 0 else r * 0.4), z)) for i in range(8)]
    rings = [[bm.verts.new(p) for p in sec(r, z, z * 0.6)] for r, z in ((0.3, 0), (0.26, 0.7), (0.14, 1.3))]
    tip = bm.verts.new((0, 0, 1.75))
    for k in range(2):
        for i in range(8):
            j = (i + 1) % 8
            bm.faces.new((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]))
    for i in range(8): bm.faces.new((rings[2][i], rings[2][(i + 1) % 8], tip))
    bm.faces.new(rings[0][::-1])
    out.append(finish(S + "_Spike", bm, 0.0, 43))
    bm = bmesh.new(); star3d(bm, 4, 0.5, 0.14, 0.12)
    out.append(finish(S + "_Bit", bm, 0.0, 44))
    bm = bmesh.new(); shell(bm, 5, 0.5, rnd=random.Random(45), jag=0.0, bulge=1.05)
    out.append(finish(S + "_Aura", bm, 0.0, 45))
    bm = bmesh.new(); star3d(bm, 5, 1.0, 0.42, 0.24, rot=math.pi / 2)
    out.append(finish(S + "_Emblem", bm, 0.0, 46))
    return out

def gold():
    S = "Gold"; out = []
    bm = bmesh.new(); ring_base(bm, ri=0.56, h=0.26, seg=32)
    n = sp(S, "Ring", "points", 8)  # crown points with a ball tip
    for i in range(n):
        a = TAU * i / n; d = Vector((math.cos(a), math.sin(a), 0)); s = Vector((-d.y, d.x, 0))
        hull(bm, [d * 0.72 + s * 0.11, d * 0.72 - s * 0.11, d * 0.84 + s * 0.08, d * 0.84 - s * 0.08, d * 0.78 + Vector((0, 0, 0.55))])
        hull(bm, [d * 0.78 + Vector((0, 0, 0.62)) + Vector((math.cos(TAU * k / 6) * 0.06, math.sin(TAU * k / 6) * 0.06, z)) for k in range(6) for z in (-0.06, 0.06)])
    out.append(finish(S + "_Ring", bm, 0.0, 51))
    bm = bmesh.new()  # crater of broken gold slabs: 2 rings of tilted bevelled tiles
    rnd = random.Random(52)
    for ring_r, cnt, tilt in ((0.42, 7, 0.25), (0.8, 11, 0.4)):
        for i in range(cnt):
            a = TAU * i / cnt + rnd.uniform(-0.1, 0.1); d = Vector((math.cos(a), math.sin(a), 0)); s = Vector((-d.y, d.x, 0))
            w, L = TAU * ring_r / cnt * 0.42, 0.16 + ring_r * 0.08
            c = d * ring_r
            pts = []
            for dx in (-L, L):
                for dy in (-w, w):
                    for z in (0, 0.06):
                        pts.append(c + d * dx + s * dy + Vector((0, 0, z + (dx + L) * tilt * 0.5)))
            hull(bm, pts)
    out.append(finish(S + "_Floor", bm, 0.0, 52))
    bm = bmesh.new()  # a bevelled gold slab pillar
    # obelisk: bevelled square shaft tapering up, a raised mid band, a pyramid cap
    sq = lambda r, z, b=0.06: [Vector((x * (r - b * (abs(y) > 0)), y * (r - b * (abs(x) > 0)), z)) for x, y in ((1, 0.8), (0.8, 1), (-0.8, 1), (-1, 0.8), (-1, -0.8), (-0.8, -1), (0.8, -1), (1, -0.8))]
    hull(bm, sq(0.34, 0) + sq(0.27, 1.15))
    hull(bm, sq(0.37, 0.5) + sq(0.37, 0.62))
    hull(bm, sq(0.3, 1.15) + sq(0.3, 1.24) + [Vector((0, 0, 1.75))])
    out.append(finish(S + "_Spike", bm, 0.0, 53))
    bm = bmesh.new()  # coin: 10-sided disc with a raised rim
    prof = [(0.0, 0.08), (0.62, 0.08), (0.78, 0.12), (1.0, 0.1), (1.0, -0.1), (0.78, -0.12), (0.62, -0.08), (0.0, -0.08)]
    lathe(bm, prof, 10)
    out.append(finish(S + "_Bit", bm, 0.0, 54))
    bm = bmesh.new(); shell(bm, 8, 0.75, rnd=random.Random(55), jag=0.015)
    out.append(finish(S + "_Aura", bm, 0.0, 55))
    bm = bmesh.new()  # crown: 8-sided band + 5 points with gem balls
    prof = [(0.82, 0.0), (0.88, 0.05), (0.88, 0.4), (0.82, 0.45), (0.74, 0.45), (0.74, 0.0)]
    rings = lathe(bm, prof, 10)
    for i in range(10):
        A, B = rings[i], rings[(i + 1) % 10]
        bm.faces.new((A[-1], B[-1], B[0], A[0]))
    for i in range(5):
        a = TAU * i / 5; d = Vector((math.cos(a), math.sin(a), 0))
        hull(bm, [d * 0.84 + Vector((-d.y, d.x, 0)) * 0.22 + Vector((0, 0, 0.4)), d * 0.84 - Vector((-d.y, d.x, 0)) * 0.22 + Vector((0, 0, 0.4)), d * 0.76 + Vector((0, 0, 0.4)), d * 0.88 + Vector((0, 0, 0.42)), d * 0.86 + Vector((0, 0, 1.0))])
        hull(bm, [d * 0.86 + Vector((0, 0, 1.08)) + Vector((math.cos(TAU * k / 6) * 0.08, math.sin(TAU * k / 6) * 0.08, z)) for k in range(6) for z in (-0.08, 0.08)])
    out.append(finish(S + "_Emblem", bm, 0.0, 56))
    return out

SETS = [("Frost", frost), ("Inferno", inferno), ("Thunder", thunder), ("Galaxy", galaxy), ("Gold", gold)]
COL = {"Frost": (0.74, 0.9, 1.0), "Inferno": (1.0, 0.42, 0.1), "Thunder": (0.5, 0.9, 1.0), "Galaxy": (0.55, 0.36, 0.96), "Gold": (1.0, 0.79, 0.3)}
report, objs = {}, []
for s, fn in SETS:
    for ob in fn():
        objs.append(ob)
        me = ob.data
        bm = bmesh.new(); bm.from_mesh(me)
        open_edges = sum(1 for e in bm.edges if not e.is_manifold)
        report[ob.name] = {"tris": len(me.polygons), "open_edges": open_edges}
        bm.free()
report["_total_tris"] = sum(v["tris"] for k, v in report.items() if not k.startswith("_"))
json.dump(report, open(os.path.join(GATE, "mesh_report.json"), "w"), indent=1)
print("TRIS", report["_total_tris"])

# export one glb with every piece (no materials needed: LiftFX tints in Roblox)
for ob in objs: ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "LiftFXSets.glb"), use_selection=True, export_format="GLB", export_apply=True)

# contact renders: one row per set, the 6 pieces side by side, flat emission in the set colour (Workbench flat + outline)
if "--render" in sys.argv:
    scn.render.engine = "BLENDER_WORKBENCH"
    scn.display.shading.light = "STUDIO"; scn.display.shading.color_type = "OBJECT"
    scn.display.shading.show_object_outline = True
    scn.render.resolution_x, scn.render.resolution_y = 1800, 420
    scn.world = scn.world or bpy.data.worlds.new("W")
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam); scn.camera = cam
    cam.data.type = "ORTHO"; cam.data.ortho_scale = 18.5
    cam.location = (7.5, -14, 6.2); cam.rotation_euler = (math.radians(68), 0, 0)
    for s, _ in SETS:
        for ob in objs: ob.hide_render = not ob.name.startswith(s + "_")
        for i, piece in enumerate(["Ring", "Floor", "Spike", "Bit", "Aura", "Emblem"]):
            ob = bpy.data.objects[s + "_" + piece]
            ob.location = (i * 3.0, 0, 0); ob.color = (*COL[s], 1)
        scn.render.filepath = os.path.join(GATE, f"pieces_{s}.png")
        bpy.ops.render.render(write_still=True)
