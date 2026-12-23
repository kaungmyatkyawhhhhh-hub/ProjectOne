# NORTH STAR GAUNTLET v2 (8 Dec 2026, owner: "gauntlet is very bad" -> rebuilt to MATCH THE ICON 1:1)
# Contract: sheet/xmas_wreath_fists_gemini.jpg (v4 look) over ../sheet/turnaround_v2_chatgpt.png (ChatGPT from icons/ns_gauntlets_icon.png) + exploded_v2 + build_spec_v4.json.
# Run: blender -b --python build_v2.py
#
# ONE assembled frame, units H = the fist's width (thumb to little finger) = 1 stud in the file.
#   Blender Z = along the arm (+Z toward the elbow). Fist: z -0.53 (knuckle end) .. +0.50 (wrist ring).
#   Blender X = back of the hand (+X, star) / palm (-X).  Blender Y = thumb side (+Y) / little finger (-Y).
#   Cuff: z +0.50 (neck) .. +1.34 (rim). The export + Studio turn are the same as v1 (Gear kind turn = 180 deg about Y).
# Pieces named NSG_* (hand group) and NSG_Cuff* (cuff group, fitted on its own to the forearm). NSG_Ref = a tiny marker
# at the origin (the fit's reference; invisible in game). Smooth-shaded, bevelled (wearable = premium, not low-poly).
# v4 (23 Dec, owner: the North Star is a Christmas aura): Santa's power fists. Red leather, fur cuffs, gold armour, fir plate, North Star, holly.
import bpy, bmesh, math, json, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, 'build_spec_v4.json')))
C = SPEC['colors']

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def lin(h):
    h = h.lstrip('#'); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple((x / 12.92) if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)

MATS = {}
def mat(name, hexcol, emit=0.0, rough=0.35):
    if name in MATS: return MATS[name]
    m = bpy.data.materials.new(name); m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    bsdf.inputs['Base Color'].default_value = (*lin(hexcol), 1)
    bsdf.inputs['Roughness'].default_value = rough
    if emit > 0:
        bsdf.inputs['Emission Color'].default_value = (*lin(hexcol), 1)
        bsdf.inputs['Emission Strength'].default_value = emit
    MATS[name] = m
    return m

def link(name, bm, material, smooth=True):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    ob.data.materials.append(material)
    for p in me.polygons: p.use_smooth = smooth
    return ob

def apply_mods(ob, bevel=0.0, segs=3, angle=40):
    for o in bpy.context.selected_objects: o.select_set(False)
    bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    if bevel > 0:
        m = ob.modifiers.new('bev', 'BEVEL'); m.width = bevel; m.segments = segs; m.limit_method = 'ANGLE'
    for m in list(ob.modifiers): bpy.ops.object.modifier_apply(modifier=m.name)
    for p in ob.data.polygons: p.use_smooth = True
    ob.data.set_sharp_from_angle(angle=math.radians(angle))
    return ob

def rbox(name, lo, hi, material, bevel, segs=3, cuts=0):
    """rounded box between corners lo/hi"""
    lo, hi = Vector(lo), Vector(hi)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    s, c = hi - lo, (hi + lo) / 2
    for v in bm.verts: v.co = Vector((v.co.x * s.x, v.co.y * s.y, v.co.z * s.z)) + c
    ob = apply_mods(link(name, bm, material), bevel=min(bevel, min(s) * 0.49), segs=segs, angle=60 if cuts else 40)
    if cuts:  # cross cuts, so warp() can bend the big faces into a rounded glove (sheet FRONT)
        bm = bmesh.new(); bm.from_mesh(ob.data)
        for ax in (1, 2):
            for i in range(1, cuts + 1): bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=lo.lerp(hi, i / (cuts + 1)), plane_no=(0, ax == 1, ax == 2))
        bm.to_mesh(ob.data); bm.free(); ob.data.set_sharp_from_angle(angle=math.radians(60))
    return ob

def sphere(name, centre, radii, material, segs=12):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=max(8, segs // 2), radius=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * radii[0], v.co.y * radii[1], v.co.z * radii[2])) + Vector(centre)
    return link(name, bm, material)

def torus(name, R, r, z, material, major=24, minor=6, squash=1.0, scale_xy=(1, 1), centre=(0, 0)):
    bm = bmesh.new(); grid = []
    for i in range(major):
        a = 2 * math.pi * i / major; row = []
        for j in range(minor):
            b = 2 * math.pi * j / minor; rr = R + r * math.cos(b)
            row.append(bm.verts.new((centre[0] + rr * math.cos(a) * scale_xy[0], centre[1] + rr * math.sin(a) * scale_xy[1], z + r * math.sin(b) * squash)))
        grid.append(row)
    for i in range(major):
        for j in range(minor):
            bm.faces.new((grid[i][j], grid[(i + 1) % major][j], grid[(i + 1) % major][(j + 1) % minor], grid[i][(j + 1) % minor]))
    return link(name, bm, material)

def lathe(name, profile, material, sides=28, wall=0.035, uv=False, xy=(1, 1)):
    """closed-wall tube from a (z, r) profile; optional UVs (u round, v along the profile) for the stripe texture"""
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new('UVMap') if uv else None
    n = len(profile)
    outer = [[bm.verts.new((r * math.cos(2 * math.pi * i / sides) * xy[0], r * math.sin(2 * math.pi * i / sides) * xy[1], z)) for i in range(sides)] for z, r in profile]
    inner = [[bm.verts.new(((r - wall) * math.cos(2 * math.pi * i / sides) * xy[0], (r - wall) * math.sin(2 * math.pi * i / sides) * xy[1], z)) for i in range(sides)] for z, r in profile]
    def face(vs, uvs=None):
        f = bm.faces.new(vs)
        if uvl and uvs:
            for lp, t in zip(f.loops, uvs): lp[uvl].uv = t
    for k in range(n - 1):
        v0, v1 = k / (n - 1), (k + 1) / (n - 1)
        for i in range(sides):
            j = (i + 1) % sides; u0, u1 = i / sides, (i + 1) / sides
            face((outer[k][i], outer[k][j], outer[k + 1][j], outer[k + 1][i]), ((u0, v0), (u1, v0), (u1, v1), (u0, v1)))
            face((inner[k][j], inner[k][i], inner[k + 1][i], inner[k + 1][j]), ((u1, v0), (u0, v0), (u0, v1), (u1, v1)))
    for i in range(sides):
        j = (i + 1) % sides; u0, u1 = i / sides, (i + 1) / sides
        face((outer[0][j], outer[0][i], inner[0][i], inner[0][j]), ((u1, 0), (u0, 0), (u0, 0.01), (u1, 0.01)))
        face((outer[-1][i], outer[-1][j], inner[-1][j], inner[-1][i]), ((u0, 1), (u1, 1), (u1, 0.99), (u0, 0.99)))
    ob = link(name, bm, material)
    ob.data.set_sharp_from_angle(angle=math.radians(50))
    return ob

def gem(name, radius, height, centre, axis, material, sides=6):
    bm = bmesh.new()
    table = [bm.verts.new((radius * 0.55 * math.cos(2 * math.pi * (i + 0.5) / sides), radius * 0.55 * math.sin(2 * math.pi * (i + 0.5) / sides), height * 0.6)) for i in range(sides)]
    girdle = [bm.verts.new((radius * math.cos(2 * math.pi * i / sides), radius * math.sin(2 * math.pi * i / sides), height * 0.25)) for i in range(sides)]
    bottom = bm.verts.new((0, 0, -height * 0.3))
    bm.faces.new(table)
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((girdle[i], girdle[j], table[i])); bm.faces.new((table[i], girdle[j], table[j])); bm.faces.new((girdle[j], girdle[i], bottom))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    rot = Vector((0, 0, 1)).rotation_difference(Vector(axis)).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector(centre)) @ rot, verts=bm.verts)
    return link(name, bm, material, smooth=False)

def star(name, r_out, r_in, depth, centre, axis, material, rot=0.0):
    """raised 5-point star, each arm ridged to a centre peak (the sheet's bevelled gold star)"""
    bm = bmesh.new(); pts = []
    for i in range(10):
        a = math.pi / 2 + rot + i * math.pi / 5; r = r_out if i % 2 == 0 else r_in
        pts.append((r * math.cos(a), r * math.sin(a)))
    base = [bm.verts.new((x, y, 0)) for x, y in pts]
    rim = [bm.verts.new((x * 0.93, y * 0.93, depth * 0.35)) for x, y in pts]
    peak = bm.verts.new((0, 0, depth))
    for i in range(10):
        j = (i + 1) % 10
        bm.faces.new((base[i], base[j], rim[j], rim[i])); bm.faces.new((rim[i], rim[j], peak))
    bm.faces.new(list(reversed(base)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    R = Vector((0, 0, 1)).rotation_difference(Vector(axis)).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector(centre)) @ R, verts=bm.verts)
    return link(name, bm, material, smooth=False)

def north(name, R, depth, centre, axis, material):
    """the North Star: 4 long + 4 short ridged rays, the same star as the compass and the serpent's tail"""
    bm = bmesh.new(); base, rim = [], []
    for i in range(16):
        a = math.pi / 2 + i * math.pi / 8; r = (R, R * .34, R * .62, R * .34)[i % 4]; base.append(bm.verts.new((r * math.cos(a), r * math.sin(a), 0))); rim.append(bm.verts.new((r * .95 * math.cos(a), r * .95 * math.sin(a), depth * .30)))
    peak = bm.verts.new((0, 0, depth))
    for i in range(16): j = (i + 1) % 16; bm.faces.new((base[i], base[j], rim[j], rim[i])); bm.faces.new((rim[i], rim[j], peak))
    bm.faces.new(list(reversed(base))); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector(centre)) @ Vector((0, 0, 1)).rotation_difference(Vector(axis)).to_matrix().to_4x4(), verts=bm.verts); return link(name, bm, material, smooth=False)

def furring(name, R, z, r, h, material, seed=0, major=60, minor=14):
    """fat fur cuff: a torus broken into overlapping locks"""
    bm = bmesh.new(); g = []
    for i in range(major):
        a = 2 * math.pi * i / major; row = []
        for j in range(minor):
            b = 2 * math.pi * j / minor; k = .92 + .30 * abs(math.sin(a * 9 + b * 1.3 + seed)) ** 1.6 + .12 * math.sin(a * 23 - b * 3 + seed) * math.cos(b * 2) + .06 * math.sin(a * 5 + b * 4)
            row.append(bm.verts.new(((R + r * k * math.cos(b)) * math.cos(a), (R + r * k * math.cos(b)) * math.sin(a), z + h * k * math.sin(b))))
        g.append(row)
    for i in range(major):
        for j in range(minor): bm.faces.new((g[i][j], g[(i + 1) % major][j], g[(i + 1) % major][(j + 1) % minor], g[i][(j + 1) % minor]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return link(name, bm, material)

def holly(name, centre, d, material, berry):
    """two spiked holly leaves + three berries on a cuff face"""
    n = Vector(d); up = Vector((0, 0, 1)); w = n.cross(up); obs = []
    for sd in (-1, 1):
        u = (w * sd + up * .28).normalized(); s = n.cross(u) * sd; L, H = .20, .062; prof = [(0, .3), (.18, 1), (.32, .55), (.5, 1.1), (.66, .5), (.82, .75), (1, 0)]; bm = bmesh.new(); c = Vector(centre)
        T = [bm.verts.new(c + u * L * t + s * H * k + n * .012) for t, k in prof]; B = [bm.verts.new(c + u * L * t - s * H * k + n * .012) for t, k in prof[:-1]]; M_ = [bm.verts.new(c + u * L * t + n * .040) for t, _ in prof[:-1]]; D_ = [bm.verts.new(c + u * L * t - n * .02) for t, _ in prof[:-1]]
        T_, B_ = T, B + [T[-1]]; M2, D2_ = M_ + [T[-1]], D_ + [T[-1]]
        def q(*vs):
            vs = list(dict.fromkeys(vs))
            if len(vs) > 2: bm.faces.new(vs)
        for i in range(6): q(T_[i], T_[i + 1], M2[i + 1], M2[i]); q(M2[i], M2[i + 1], B_[i + 1], B_[i]); q(T_[i + 1], T_[i], D2_[i], D2_[i + 1]); q(D2_[i + 1], D2_[i], B_[i], B_[i + 1])
        q(T_[0], M2[0], B_[0], D2_[0]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obs.append(link(name + 'L%d' % (sd > 0), bm, material, smooth=False))
    join(name, obs); bs = [sphere(name + 'b%d' % i, Vector(centre) + n * .035 + w * x + up * z, (.036,) * 3, berry, segs=10) for i, (x, z) in enumerate(((-.034, -.02), (.034, -.02), (0, .036)))]; join(name.replace('Mount', 'Gem'), bs)

def tube(name, pts, radius, material, closed=True, sides=8):
    bm = bmesh.new(); rings = []; n = len(pts)
    for k, p in enumerate(pts):
        p = Vector(p)
        prev = Vector(pts[(k - 1) % n]) if (closed or k > 0) else p
        nxt = Vector(pts[(k + 1) % n]) if (closed or k < n - 1) else p
        t = (nxt - prev).normalized(); u = t.orthogonal().normalized(); w = t.cross(u)
        rings.append([bm.verts.new(p + radius * (math.cos(2 * math.pi * s / sides) * u + math.sin(2 * math.pi * s / sides) * w)) for s in range(sides)])
    for k in range(n if closed else n - 1):
        a, b = rings[k], rings[(k + 1) % n]
        for s in range(sides): bm.faces.new((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]))
    if not closed:
        bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return link(name, bm, material)

def loop_ring(name, centre, axis, half_u, half_v, corner, r, material):
    """a gold band hugging a bevelled segment: a round tube along a rounded rectangle (half sizes half_u x half_v) in the
    plane normal to `axis` ('x', 'y' or 'z'), centred at `centre`"""
    pts = []
    n = 3
    for (ou, ov, a0) in ((half_u - corner, half_v - corner, 0), (-half_u + corner, half_v - corner, 90), (-half_u + corner, -half_v + corner, 180), (half_u - corner, -half_v + corner, 270)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n); u, v = ou + corner * math.cos(a), ov + corner * math.sin(a)
            c = Vector(centre)
            pts.append(tuple(c + (Vector((0, u, v)) if axis == 'x' else Vector((u, 0, v)) if axis == 'y' else Vector((u, v, 0)))))
    return tube(name, pts, r, material, sides=6)

def join(name, obs):
    for o in bpy.context.selected_objects: o.select_set(False)
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); obs[0].name = name
    return obs[0]

def build():
    S = SPEC['fist']; K = SPEC['cuff']
    white = mat('Enamel', C['enamel']); gold = mat('Gold', C['gold'], rough=0.25); ruby = mat('Ruby', C['ruby'], emit=0.6)
    green = mat('Emerald', C['emerald'], emit=0.4); glow = mat('Glow', C['glow'], emit=2.0)
    leather = white = mat('Leather', C['red'], rough=0.55); fur = mat('Fur', C['fur'], rough=0.95); fir = mat('Fir', C['fir'], rough=0.4)

    T, Wd = S['thick'], S['width']            # palm..back thickness (X), width (Y)
    xb, xp = T / 2, -T / 2                     # back face x, palm face x
    yw = Wd / 2
    # --- the back-of-hand shell (white enamel), from the finger line up to the wrist
    rbox('NSG_Shell', (xp + 0.10, -yw, S['knuckle_z']), (xb, yw, 0.50), white, bevel=0.17, segs=3, cuts=4)
    # palm plate (the palm half above the curled fingers) + its gold strap
    rbox('NSG_Palm', (xp, -yw + 0.02, S['palm_z0']), (xp + 0.16, yw - 0.02, 0.48), white, bevel=0.10, segs=2, cuts=3)
    rbox('NSG_PalmStrap', (xp - 0.025, -yw + 0.06, 0.16), (xp + 0.05, yw - 0.06, 0.24), gold, bevel=0.03, segs=1)
    # back armour: a raised centre plate (the star sits on it) + two side panels, split by glowing gold seams
    pz0, pz1, py = S['plate_z0'], S['plate_z1'], S['plate_halfw']
    rbox('NSG_BackPlate', (xb - 0.02, -py, pz0), (xb + 0.035, py, pz1), gold, bevel=0.05, segs=2)
    rbox('NSG_BackInlay', (xb, -py + .035, pz0 + .035), (xb + 0.05, py - .035, pz1 - .035), fir, bevel=0.035, segs=2)
    for sgn, nm in ((1, 'NSG_PanelT'), (-1, 'NSG_PanelP')):
        y0, y1 = sorted((sgn * (py + 0.03), sgn * (yw - 0.03)))
        rbox(nm, (xb - 0.04, y0, pz0 + 0.04), (xb + 0.022, y1, pz1 - 0.04), white, bevel=0.03, segs=2, cuts=3)
        sphere(nm + 'Rv', (xb + 0.012, (y0 + y1) / 2 - sgn * .02, pz0 + .16), (.022, .026, .026), gold, segs=8)  # rivet on the side armour
    sc = Vector((xb + 0.045, 0, (pz0 + pz1) / 2))
    ro, ri = S['star_r'], S['star_r'] * 0.45
    # (founder 8 Dec) no glow-seam strands on the mesh: they read as stray wire. The star's glow = GauntletFX light + flare.
    # star + ruby. The star's local "up" (its top point) points up the arm (+Z), like the sheet's OUTER SIDE.
    st = north('NSG_Star', ro * .80, S['star_depth'] * 1.1, sc, (1, 0, 0), gold)
    # (rotation_difference maps star-local +Y to world +Y; turn it so the top point faces +Z: a -90 deg roll about X)
    st.data.transform(Matrix.Translation(sc) @ Matrix.Rotation(math.radians(-90), 4, 'X') @ Matrix.Translation(-sc))
    if 1: gem('NSG_Ruby', S['ruby_r'], S['ruby_h'], sc + Vector((S['star_depth'] * 0.72, 0, 0)), (1, 0, 0), glow, sides=8)
    # --- four curled fingers, 2 segments each, gold ring at each joint; gold knuckle studs on the knuckle line
    fw, gap = S['finger_w'], S['finger_gap']
    kz, fz = S['knuckle_z'], S['fist_end_z']
    for i in range(4):
        y = (1.5 - i) * (fw + gap)   # i=0 index finger (thumb side, +Y)
        y0, y1 = y - fw / 2, y + fw / 2
        # proximal segment: along the fist's front from the knuckle (back side) toward the palm side
        rbox('NSG_FingerA%d' % (i + 1), (S['seg_split_x'], y0, fz), (xb - 0.01, y1, kz + 0.06), white, bevel=0.095, segs=3)
        # middle segment: down the palm side, the tip tucked under the palm plate
        rbox('NSG_FingerB%d' % (i + 1), (xp - 0.01, y0 + 0.005, fz + 0.01), (S['seg_split_x'] - 0.015, y1 - 0.005, S['palm_z0'] + 0.03), white, bevel=0.09, segs=3)
        # gold joint ring between the segments + a ring near the fingertip
        rbox('NSG_FingerRing%d' % (i + 1), (S['seg_split_x'] - 0.03, y0 - 0.008, fz - 0.012), (S['seg_split_x'] + 0.012, y1 + 0.008, kz + 0.02), gold, bevel=0.02, segs=1)
        rbox('NSG_TipRing%d' % (i + 1), (xp - 0.022, y0 - 0.004, S['palm_z0'] - 0.07), (S['seg_split_x'] - 0.03, y1 + 0.004, S['palm_z0'] - 0.035), gold, bevel=0.015, segs=1)
        # knuckle stud: a big gold dome on the knuckle edge (back + front corner), sticking out past the fist outline
        kr = S['stud_r']; rbox('NSG_Knuckle%d' % (i + 1), (xb - .24, y - fw * .36, fz - .022), (xb + .022, y + fw * .36, kz - .03), gold, bevel=0.022, segs=2)  # flat square gold plates sunk into the red, .02 proud
    # thumb: 2 segments on the +Y side, the tip crossing the middle segments on the palm side; gold ring at the joint
    ty = yw - 0.01
    rbox('NSG_ThumbA', (xp + 0.0, ty - 0.24, fz + 0.20), (xp + 0.30, ty, 0.26), white, bevel=0.09, segs=2)
    rbox('NSG_ThumbB', (xp - 0.16, -0.06, fz - 0.03), (xp + 0.17, ty - 0.02, fz + 0.24), white, bevel=0.09, segs=2)  # (sheet FRONT) curls under the fingers, tip toward the little finger
    loop_ring('NSG_ThumbRing', (xp + 0.15, ty - 0.1225, fz + 0.22), 'z', 0.142, 0.113, 0.085, 0.017, gold)  # flush on ThumbA (founder: a ring proud of the thumb read as a loose strand)
    # wrist ring where the fist meets the cuff
    torus('NSG_WristRing', K['neck_r'] + 0.02, 0.045, 0.50, gold, squash=1.2, scale_xy=(T / Wd * 1.05, 1.0))

    # --- cuff (its own fit group): neck ring, white body with 2 emeralds, band, peppermint cone, thick rim
    z0 = 0.50
    torus('NSG_CuffNeck', K['neck_r'], 0.035, z0 + 0.02, gold)
    zb1 = z0 + K['body_len']
    L = K['body_len']
    prof = [(z0 + 0.02, K['body_r0']), (z0 + 0.16 * L, 0.405), (z0 + 0.24 * L, 0.435), (z0 + 0.30 * L, 0.447), (z0 + 0.80 * L, 0.452), (zb1, K['band_r'] + 0.01)]  # sheet: a straight belt with gold edges
    lathe('NSG_CuffBody', prof, leather, wall=0.03)
    torus('NSG_CuffBand', K['band_r'], 0.038, zb1 - .02, gold, squash=1.3)
    torus('NSG_CuffBand2', .437, 0.022, z0 + .25 * L, gold, squash=1.2)
    furring('NSG_Cuff', K['rim_r'] - .01, zb1 + .175, .125, .185, fur)            # the fat Santa cuff
    furring('NSG_CuffRim', K['neck_r'] + .035, z0 + .015, .055, .06, fur, 2, 36, 8)  # a thin fur roll at the wrist
    zg = (z0 + zb1) / 2 + .01; r = K['body_rmid']
    for nm, d in (('A', (0, 1, 0)), ('B', (0, -1, 0)), ('C', (1, 0, 0)), ('D', (-1, 0, 0))): holly('NSG_CuffMount' + nm, tuple(Vector(d) * (r - .022) + Vector((0, 0, zg))), d, fir, ruby)
    # reference marker at the origin (the fit's frame; set invisible in game)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=0.02); link('NSG_Ref', bm, white)

def warp():
    """(sheet OUTER SIDE) the fist narrows toward the wrist: width 1.0 at z<=0.10 -> 0.74 at z=0.50; the cuff's section is
    a rounded square (sheet TOP): radius scaled by a superellipse (n = SQ) round the arm axis."""
    SQ = SPEC['cuff']['squircle_n']
    for ob in bpy.context.scene.objects:
        if ob.type != 'MESH' or ob.name == 'NSG_Ref': continue
        is_cuff = ob.name.startswith('NSG_Cuff') or ob.name == 'NSG_WristRing'
        if ob.name.startswith(('NSG_Star', 'NSG_Ruby', 'NSG_Back')): continue
        for v in ob.data.vertices:
            co = v.co
            if is_cuff:
                if ob.name.startswith(('NSG_CuffGem', 'NSG_CuffMount')): continue
                a = math.atan2(co.y, co.x)
                f = 1.0 / (abs(math.cos(a)) ** SQ + abs(math.sin(a)) ** SQ) ** (1.0 / SQ)
                v.co = Vector((co.x * f, co.y * f, co.z))
            else:
                t = min(1.0, max(0.0, (co.z - 0.10) / 0.40))
                k = 1.0 - (1.0 - SPEC['fist']['wrist_w']) * t ** 1.3
                tf = min(1.0, max(0.0, (-0.18 - co.z) / 0.34))   # (sheet) the knuckle end rounds off too
                k *= 1.0 - (1.0 - SPEC['fist']['front_w']) * tf ** 1.6
                e = min(1.0, abs(co.y) / .5); front = min(1.0, max(0.0, (0.05 - co.z) / 0.40))
                side = max(0.0, (abs(co.y) - .30) / .20)                         # the back folds down past the green plate
                x = co.x * (1.0 - (1.0 - k) * 0.5) * (1.0 - .16 * min(1.2, side) ** 1.6)
                v.co = Vector((x, co.y * k * (1.0 + .05 * math.sin(math.pi * min(1, max(0, (co.z + .5) / .8)))), co.z - front * (.07 - .13 * e * e)))  # knuckles in an arc, widest at the middle

def apply_all():
    for ob in bpy.context.scene.objects:
        if ob.type != 'MESH': continue
        for o in bpy.context.selected_objects: o.select_set(False)
        bpy.context.view_layer.objects.active = ob; ob.select_set(True)
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY', center='BOUNDS')

def mirror_left():
    for ob in bpy.context.scene.objects:
        if ob.type != 'MESH': continue
        ob.data.transform(Matrix.Scale(-1, 4, (1, 0, 0))); ob.location.x = -ob.location.x; ob.data.flip_normals()

def stats():
    return {ob.name: sum(len(p.vertices) - 2 for p in ob.data.polygons) for ob in bpy.context.scene.objects if ob.type == 'MESH'}

def shade():
    """soft contact shadow in the corner colours (a multiplier for the part's Color): 64 short rays a corner, only up to .3 of a fist"""
    from mathutils.bvhtree import BVHTree
    obs = [o for o in bpy.context.scene.objects if o.type == 'MESH' and o.name != 'NSG_Ref']; V, F = [], []
    for o in obs: k = len(V); V += [o.matrix_world @ v.co for v in o.data.vertices]; F += [[i + k for i in p.vertices] for p in o.data.polygons]
    tree = BVHTree.FromPolygons(V, F); dirs = []; N, REACH = 64, .30
    for i in range(N): z = math.sqrt(1 - (i + .5) / N); r = math.sqrt(1 - z * z); q = i * 2.39996; dirs.append((r * math.cos(q), r * math.sin(q), z))
    for o in obs:
        me = o.data; col = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER'); memo = {}; glow = o.name in ('NSG_Ruby',); soft = (.50, .52, .62) if o.name in ('NSG_Cuff', 'NSG_CuffRim') else (.34, .22, .24)
        for p in me.polygons:
            for li, vi in zip(p.loop_indices, p.vertices):
                if glow: col.data[li].color = (1, 1, 1, 1); continue
                nr = me.corner_normals[li].vector.normalized(); key = (vi, round(nr.x, 1), round(nr.y, 1), round(nr.z, 1))
                if key not in memo:
                    a = nr.orthogonal().normalized(); b = nr.cross(a); c = o.matrix_world @ me.vertices[vi].co.lerp(p.center, .08) + nr * .008; h = 0
                    for d in dirs:
                        q = tree.ray_cast(c, a * d[0] + b * d[1] + nr * d[2], REACH)
                        if q[0] is not None: h += (1 - q[3] / REACH) ** .6
                    memo[key] = min(h / N * 1.25, .85)
                sh = memo[key]; col.data[li].color = (*[1 - sh + sh * soft[i] for i in range(3)], 1)
        me.color_attributes.active_color = col; me.color_attributes.render_color_index = 0

if __name__ == '__main__':
    out = os.path.join(HERE, 'mesh'); os.makedirs(out, exist_ok=True)
    reset(); build(); warp(); apply_all(); shade()
    t = stats(); print('TRIS', sum(t.values()), len(t))
    json.dump(t, open(os.path.join(out, 'tris.json'), 'w'), indent=1)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, 'gauntlet_v4_R.blend'))
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, 'NSGauntletR_v4.glb'), export_format='GLB', export_apply=True, export_yup=True, export_vertex_color='ACTIVE', export_active_vertex_color_when_no_material=True)
    mirror_left(); apply_all()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, 'gauntlet_v4_L.blend'))
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, 'NSGauntletL_v4.glb'), export_format='GLB', export_apply=True, export_yup=True, export_vertex_color='ACTIVE', export_active_vertex_color_when_no_material=True)
