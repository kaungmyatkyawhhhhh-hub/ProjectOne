# GYM ARC moulded bumper plates v2 (6 Dec 2026). Owner: "im pretty sure that 5-45 lb plate is not just a flat plate and it
# have some designs and details in the model". Built to the Gemini sheet + build spec (Art/Plates/sheet/) and the study
# (Research/2026-12-06 Real plates and barbells study, "Moulded detail"):
#   * a raised RIM LIP at the edge, a deep LETTERING BAND, a RAISED centre BOSS stepping up at r 0.24 (the step = the ring
#     we used to paint), one V GROOVE round the hub, a proud STEEL INSERT with a bevelled lip and a bore; square edge, small chamfer
#   * "GYM-ARC" and the weight are REAL raised letters on the outer (+X) face, traced from the print's ink
#     (trace_ink.py -> tex/ink/glyphs.json), so the print's ink sits exactly on their tops. The back face keeps the flat
#     print (letters on both faces would be ~4.5k triangles; the +X face is the one a bar and the rack show).
# One mesh per weight (each has its own letters). Built at the plate's REAL aspect (thickness/diameter), diameter 1, so
# Roblox's Size (t, d, d) scales it almost uniformly and the smooth normals stay right.
# UVs as v1 (plate_mesh.py): faces planar (+X: 0.5 + y, 0.5 + z; -X mirrored), walls to a see-through corner, so the
# existing SurfaceAppearance prints (AlphaMode Overlay) fit unchanged.
#   blender --background --python plate_mesh_v2.py -- [lb ...]
import bpy, bmesh, sys, os, math, json
from mathutils import Vector, geometry

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "mesh")
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
G = json.load(open(os.path.join(HERE, "tex", "ink", "glyphs.json")))
# diameter, thickness in studs (PlateTiers.Sizes x PlateLook.Thick 2.4; 100 LB from PlateLook)
SIZES = {5: (0.95, 0.096), 10: (1.3, 0.12), 25: (1.6, 0.132), 35: (1.85, 0.144), 45: (2.3, 0.18), 55: (2.34, 0.18),
         65: (2.38, 0.18), 75: (2.42, 0.18), 100: (2.42, 0.192)}
# (7 Dec, owner: 5-45 approved, "starting from 100, it becomes ugly") the forged plates 100-240 in the same moulded family:
# keys "f100" ... "f240", diameter from Config.PlateTiers, thickness PlateTiers.thickness x PlateLook.Thick 2.4 (heavier =
# thicker: 0.080 + 0.003 a tier). Exported as GymArcForged_<lb>.
for _k, (_lb, _d) in enumerate(((100, 2.5), (120, 2.58), (140, 2.66), (160, 2.74), (180, 2.82), (200, 2.9), (220, 2.98), (240, 3.06))):
    SIZES["f%d" % _lb] = (_d, round((0.080 + 0.003 * _k) * 2.4, 4))
# (8 Dec, owner: "every plate, the thickness should increase by 1.05x") every plate x1.05 thick, face size unchanged
# (in game: PlateLook.Thick 2.4 -> 2.52)
THICK_X = 1.05
SIZES = {k: (d, round(t * THICK_X, 4)) for k, (d, t) in SIZES.items()}
# (10 Dec, owner: "the weight 100-200lb weight plate should have same design as the weight 5-45, just with superior colorings
# and reflection, making it look premium") PREMIUM plates "p100" ... "p240": the 5-45 bumper profile (front_profile: rim lip,
# lettering band, raised boss, V groove, steel insert) and the bumper UVs, at the forged plates' size and letters (f<lb>
# glyphs = the same print layout). Exported as GymArcPremium_<lb>; tex premium_<lb>.png (plate_tex.py) is the finish.
for _lb in (100, 120, 140, 160, 180, 200, 220, 240):
    SIZES["p%d" % _lb] = SIZES["f%d" % _lb]
SEG_IN, SEG_OUT = 32, 48   # the hub and centre at 32 sides, the rim (the silhouette you see) at 48; the band bridges them
OUTER_FROM = 8             # front-profile index where the 48-sided part starts (the band's outer edge)

# ---- profile (x = along the axis, half thickness 0.5 at the lip; r = radius, rim at 0.5) -------------------------------
# Measured from the SHEET's section (iou_v2.py prints it; the sheet wins over Gemini's written spec, which called the centre
# recessed while its own section draws it raised): the rim lip is the full thickness, the lettering band is a deep field
# (0.59 T), the centre round the hub is a raised boss (0.87 T) stepping up at r ~0.24, the steel insert is proudest. The
# insert stops flush with the lip (the sheet's is 0.12 T prouder): stacked plates touch at lip + insert, nothing interpenetrates.
LIP, BAND, BOSS, GROOVE = 0.5, 0.295, 0.435, 0.40
INS = 0.5                                            # insert face, flush with the lip
LET_TOP, LET_BASE = 0.395, 0.275                     # letters 0.10 T proud of the band; their base sinks into it (no coplanar faces)
R_BORE, R_INS, R_BEVEL = 0.055, 0.125, 0.107         # bore, insert (= the print's painted chrome), bevel start
R_G0, R_G1, R_GM = 0.125, 0.141, 0.133               # the V groove round the insert, in the boss

def front_profile(step, lip_in):
    return [
        (INS, R_BORE),           # bore edge
        (INS, R_BEVEL),          # insert face
        (0.45, R_INS),           # bevelled lip
        (BOSS, R_G0),            # insert side down to the boss
        (GROOVE, R_GM),          # V groove bottom
        (BOSS, R_G1),
        (BOSS, step - 0.004),    # raised centre boss
        (BAND, step + 0.004),    # the step down (the ring)
        (BAND, lip_in),          # lettering band (deep)
        (LIP, lip_in + 0.006),   # rim lip wall
        (LIP, 0.494),            # lip top
        (0.465, 0.5),            # chamfer -> square edge
    ]

# (8 Dec, owner: "the 100lb+ plate model designs are wrong rn" + photo Screenshots/owner_2026-12-08/plate_100lb_design_ref.webp,
# measured by Gemini: bumper_measure_8dec.md) the FORGED plates (100-240) are the photo's moulded bumper: a FLAT text face
# (r 0.257-0.455) only 0.07 T under a thin rim lip (0.04 D wide), one shallow groove at r 0.25, a flat inner face, a small
# steel insert (r 0.09) standing 0.01 D proud, bore 0.056, a rounded outer edge. Letters stand 0.03 T proud of the face.
# (Thickness stays the game's: the photo's 0.16 D would halve the plates a sleeve holds.)
F_FACE, F_LIP, F_HUB, F_GROOVE = 0.43, 0.5, 0.49, 0.37
F_LET_TOP, F_LET_BASE = 0.46, 0.40
F_R_HUB = 0.09
def forged_profile():
    return [
        (F_HUB, R_BORE),         # bore edge
        (F_HUB, 0.078),          # steel insert face
        (0.465, F_R_HUB),        # insert bevel
        (F_FACE, F_R_HUB + 0.0005),  # insert side down to the rubber
        (F_FACE, 0.243),         # flat inner face
        (F_GROOVE, 0.25),        # the groove
        (F_FACE, 0.257),
        (F_FACE, 0.455),         # flat text face
        (F_LIP, 0.462),          # rim lip wall
        (F_LIP, 0.486),          # lip top
        (0.475, 0.4965),         # rounded edge
        (0.44, 0.5),
    ]
F_OUTER_FROM = 4

def lathe(bm, prof, segs):
    rings = []
    for (x, r), n in zip(prof, segs):
        rings.append([bm.verts.new((x, r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n))) for i in range(n)])
    for j in range(len(prof)):
        A, B = rings[j], rings[(j + 1) % len(prof)]  # closed profile
        n, m = len(A), len(B)
        if n == m:
            for i in range(n):
                bm.faces.new((A[i], B[i], B[(i + 1) % n], A[(i + 1) % n]))
            continue
        # bridge two rings with different side counts on a flat annulus: walk both by angle
        i = k = 0
        while i < n or k < m:
            if k >= m or (i < n and (i + 1) / n <= (k + 1) / m):
                bm.faces.new((A[i % n], B[k % m], A[(i + 1) % n]))
                i += 1
            else:
                bm.faces.new((A[i % n], B[k % m], B[(k + 1) % m]))
                k += 1

def signed_area(loop):
    return 0.5 * sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(loop, loop[1:] + loop[:1]))

def letters(bm, glyphs, LET_TOP=LET_TOP, LET_BASE=LET_BASE):
    """raised letters on the +X face: top cap at LET_TOP (tessellated, holes kept), vertical walls down to LET_BASE"""
    n = 0
    for g in glyphs:
        loops = []
        for i, l in enumerate(g):
            l = [tuple(p) for p in l]
            if len(l) < 3:
                continue
            a = signed_area(l)
            if (i == 0 and a < 0) or (i > 0 and a > 0):
                l = l[::-1]  # outer CCW, holes CW (seen from +X: CCW in (y, z) = normal +X)
            loops.append(l)
        if not loops:
            continue
        tops, bases = [], []
        for l in loops:
            tops.append([bm.verts.new((LET_TOP, y, z)) for y, z in l])
            bases.append([bm.verts.new((LET_BASE, y, z)) for y, z in l])
        flat = [v for l in tops for v in l]
        tris = geometry.tessellate_polygon([[Vector((v.co.y, v.co.z, 0)) for v in l] for l in tops])
        for t in tris:
            f = bm.faces.new((flat[t[0]], flat[t[1]], flat[t[2]]))
            f.normal_update()
            if f.normal.x < 0:
                f.normal_flip()
        for tl, bl in zip(tops, bases):
            m = len(tl)
            for i in range(m):
                j = (i + 1) % m
                bm.faces.new((bl[i], bl[j], tl[j], tl[i]))
        n += 1
    return n

def build(lb):
    d, t = SIZES[lb]
    gkey = "f" + str(lb)[1:] if str(lb).startswith("p") else str(lb)
    ext = G["extent"][gkey]
    step = min(0.245, ext[0] - 0.014)       # the sheet's ring (0.244), always inside the weight numbers' inner edge
    lip_in = max(0.44, ext[1] + 0.012)      # outside the brand's outer edge
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bm = bmesh.new()
    forged = str(lb).startswith("f")
    fp = forged_profile() if forged else front_profile(step, lip_in)
    back = [(-x, r) for x, r in reversed(fp)]
    prof = fp + back
    nf = len(fp)
    of = F_OUTER_FROM if forged else OUTER_FROM
    segs = [SEG_OUT if (of <= i < len(prof) - of) else SEG_IN for i in range(len(prof))]
    lathe(bm, prof, segs)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-7)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    nglyph = letters(bm, G["glyphs"][gkey], *((F_LET_TOP, F_LET_BASE) if forged else (LET_TOP, LET_BASE)))
    # real aspect: x (thickness) scaled to t / d of the diameter
    for v in bm.verts:
        v.co.x *= t / d
    name = f"GymArcForged_{str(lb)[1:]}" if str(lb).startswith("f") else (f"GymArcPremium_{str(lb)[1:]}" if str(lb).startswith("p") else f"GymArcPlate_{lb}")
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    # UVs by face normal (same mapping as v1, so the prints fit)
    uv = me.uv_layers.new(name="UV").data
    # (8 Dec, owner: "on plates like these, there is the texture on the sides too ... in our game there is no texture on the
    # side") the RIM wears the plate's own pattern: it samples the print's plain pattern ring on the centre boss (r 0.243 ->
    # 0.17, between the steel insert and the step, no letters), going round it TWICE (angle x 2: the boss circle is about
    # half the rim's, so the pattern keeps its size; integer turns = no seam round the plate). Across the rim, front to
    # back, the sample walks inward at the face's scale (squeezed a little on the thickest plates to stay in the ring).
    # Tried and dropped: sampling the face's outer lip ring (r 0.447-0.494; too thin for the rim): folded mid-rim it read
    # as mirrored butterflies, slanted it streaked. The lip's inner wall samples the face where it stands.
    # (forged: the photo's flat inner face, r 0.235 -> 0.105, is the pattern ring)
    h = LIP * t / d
    r0, r1 = (0.235, 0.105) if forged else (0.243, 0.17)
    k = min(1.0, (r0 - r1) / (2 * h))
    for p in me.polygons:
        nx = p.normal.x
        c = p.center
        rc = math.hypot(c.y, c.z)
        if forged:
            steel = rc < F_R_HUB + 0.0015
        else:
            steel = abs(nx) <= 0.6 and (rc < R_BORE + 0.002 or (rc < R_INS + 0.0005 and abs(c.x) * d / t > BOSS - 0.0005))
        for li in p.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            if steel:
                uv[li].uv = (0.57, 0.5) if forged else (0.59, 0.5)  # bore wall, insert side and bevel: a texel on the print's chrome ring = steel
            elif rc > 0.47 and abs(nx) <= 0.6:
                sd = min(2 * h, max(0.0, h - co.x))          # 0 at the front lip, 2h at the back
                r_uv = r0 - k * sd
                a = 2 * math.atan2(co.z, co.y)
                uv[li].uv = (0.5 + r_uv * math.cos(a), 0.5 + r_uv * math.sin(a))
            elif rc > 0.438 and abs(nx) <= 0.6:
                uv[li].uv = ((0.5 + co.y) if c.x >= 0 else (0.5 - co.y), 0.5 + co.z)
            elif nx > 0.6:
                uv[li].uv = (0.5 + co.y, 0.5 + co.z)
            elif nx < -0.6:
                uv[li].uv = (0.5 - co.y, 0.5 + co.z)
            else:
                uv[li].uv = (0.985, 0.985)
        p.use_smooth = True
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.radians(35)
    tris = sum(len(p.vertices) - 2 for p in me.polygons)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    os.makedirs(OUT, exist_ok=True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, name + ".fbx"), use_selection=True, apply_unit_scale=True,
                             mesh_smooth_type="FACE", axis_forward="-Z", axis_up="Y", bake_space_transform=True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format="GLB", use_selection=True,
                              export_yup=True, export_normals=True, export_texcoords=True, export_materials="NONE")
    print("BUILT", lb, "tris", tris, "glyphs", nglyph, "step %.3f lip %.3f" % (step, lip_in))
    return tris

for lb in ([a if a[0] in "fp" else int(a) for a in argv] or list(SIZES)):
    build(lb)
print("DONE", OUT)
