# NORTH STAR GAUNTLET v2 (8 Dec 2026, owner: "gauntlet is very bad" -> rebuilt to MATCH THE ICON 1:1)
# Contract: ../sheet/turnaround_v2_chatgpt.png (ChatGPT from icons/ns_gauntlets_icon.png) + exploded_v2 + build_spec_v2.json.
# Run: blender -b --python build_v2.py
#
# ONE assembled frame, units H = the fist's width (thumb to little finger) = 1 stud in the file.
#   Blender Z = along the arm (+Z toward the elbow). Fist: z -0.53 (knuckle end) .. +0.50 (wrist ring).
#   Blender X = back of the hand (+X, star) / palm (-X).  Blender Y = thumb side (+Y) / little finger (-Y).
#   Cuff: z +0.50 (neck) .. +1.34 (rim). The export + Studio turn are the same as v1 (Gear kind turn = 180 deg about Y).
# Pieces named NSG_* (hand group) and NSG_Cuff* (cuff group, fitted on its own to the forearm). NSG_Ref = a tiny marker
# at the origin (the fit's reference; invisible in game). Smooth-shaded, bevelled (wearable = premium, not low-poly).
import bpy, bmesh, math, json, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, 'build_spec_v2.json')))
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
        bsdf.inputs['Emission'].default_value = (*lin(hexcol), 1)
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
    ob.data.use_auto_smooth = True; ob.data.auto_smooth_angle = math.radians(angle)
    return ob

def rbox(name, lo, hi, material, bevel, segs=3):
    """rounded box between corners lo/hi"""
    lo, hi = Vector(lo), Vector(hi)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    s, c = hi - lo, (hi + lo) / 2
    for v in bm.verts: v.co = Vector((v.co.x * s.x, v.co.y * s.y, v.co.z * s.z)) + c
    return apply_mods(link(name, bm, material), bevel=min(bevel, min(s) * 0.49), segs=segs)

def sphere(name, centre, radii, material, segs=20):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=max(8, segs // 2), radius=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * radii[0], v.co.y * radii[1], v.co.z * radii[2])) + Vector(centre)
    return link(name, bm, material)

def torus(name, R, r, z, material, major=56, minor=10, squash=1.0, scale_xy=(1, 1), centre=(0, 0)):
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

def lathe(name, profile, material, sides=56, wall=0.035, uv=False, xy=(1, 1)):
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
    ob.data.use_auto_smooth = True; ob.data.auto_smooth_angle = math.radians(50)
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
    n = 6
    for (ou, ov, a0) in ((half_u - corner, half_v - corner, 0), (-half_u + corner, half_v - corner, 90), (-half_u + corner, -half_v + corner, 180), (half_u - corner, -half_v + corner, 270)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n); u, v = ou + corner * math.cos(a), ov + corner * math.sin(a)
            c = Vector(centre)
            pts.append(tuple(c + (Vector((0, u, v)) if axis == 'x' else Vector((u, 0, v)) if axis == 'y' else Vector((u, v, 0)))))
    return tube(name, pts, r, material, sides=8)

def join(name, obs):
    for o in bpy.context.selected_objects: o.select_set(False)
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); obs[0].name = name
    return obs[0]

def build():
    S = SPEC['fist']; K = SPEC['cuff']
    white = mat('Enamel', C['enamel']); gold = mat('Gold', C['gold'], rough=0.25); ruby = mat('Ruby', C['ruby'], emit=0.6)
    green = mat('Emerald', C['emerald'], emit=0.4); glow = mat('Glow', C['glow'], emit=2.0)
    stripes = mat('Peppermint', C['enamel'])
    nt = stripes.node_tree; tex = nt.nodes.new('ShaderNodeTexImage')
    tex.image = bpy.data.images.load(os.path.join(HERE, 'cone_stripes.png'))
    nt.links.new(tex.outputs['Color'], next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED').inputs['Base Color'])

    T, Wd = S['thick'], S['width']            # palm..back thickness (X), width (Y)
    xb, xp = T / 2, -T / 2                     # back face x, palm face x
    yw = Wd / 2
    # --- the back-of-hand shell (white enamel), from the finger line up to the wrist
    rbox('NSG_Shell', (xp + 0.10, -yw, S['knuckle_z']), (xb, yw, 0.50), white, bevel=0.16, segs=4)
    # palm plate (the palm half above the curled fingers) + its gold strap
    rbox('NSG_Palm', (xp, -yw + 0.02, S['palm_z0']), (xp + 0.16, yw - 0.02, 0.48), white, bevel=0.10, segs=3)
    rbox('NSG_PalmStrap', (xp - 0.025, -yw + 0.06, 0.16), (xp + 0.05, yw - 0.06, 0.24), gold, bevel=0.03, segs=2)
    # back armour: a raised centre plate (the star sits on it) + two side panels, split by glowing gold seams
    pz0, pz1, py = S['plate_z0'], S['plate_z1'], S['plate_halfw']
    rbox('NSG_BackPlate', (xb - 0.02, -py, pz0), (xb + 0.035, py, pz1), white, bevel=0.05, segs=3)
    for sgn, nm in ((1, 'NSG_PanelT'), (-1, 'NSG_PanelP')):
        y0, y1 = sorted((sgn * (py + 0.03), sgn * (yw - 0.03)))
        rbox(nm, (xb - 0.04, y0, pz0 + 0.04), (xb + 0.015, y1, pz1 - 0.04), white, bevel=0.035, segs=3)
    sx = xb + 0.04
    seam = [(sx, y, z) for (y, z) in ((-py - 0.012, pz0 - 0.012), (py + 0.012, pz0 - 0.012), (py + 0.012, pz1 + 0.012), (-py - 0.012, pz1 + 0.012))]
    seams = []
    sc = Vector((xb + 0.035, 0, (pz0 + pz1) / 2))
    ro, ri = S['star_r'], S['star_r'] * 0.45
    for i in range(5):  # glow lines from each star tip out to the plate's edge (sheet)
        a = math.pi / 2 + i * 2 * math.pi / 5
        d = Vector((0, math.cos(a), math.sin(a)))
        lim = min((yw - 0.06) / max(1e-6, abs(d.y)), ((pz1 - pz0) / 2 + 0.04) / max(1e-6, abs(d.z)))
        if lim > ro + 0.02:
            seams.append(tube('NSG_Spoke%d' % i, [tuple(sc + Vector((0.008 - 0.03 * max(0.0, (k / 6) * (lim - ro) / max(lim, 1e-6)) , 0, 0)) + d * (ro * 0.95 + (lim - ro * 0.95) * k / 6)) for k in range(7)], 0.016, glow, closed=False))
    outline = []
    for i in range(10):
        a = math.pi / 2 + i * math.pi / 5; r = (ro if i % 2 == 0 else ri) * 1.12
        outline.append((sc.x + 0.006, sc.y + r * math.cos(a), sc.z + r * math.sin(a)))
    seams.append(tube('NSG_SeamStar', outline, 0.017, glow))
    join('NSG_Seams', seams)
    # star + ruby. The star's local "up" (its top point) points up the arm (+Z), like the sheet's OUTER SIDE.
    st = star('NSG_Star', ro, ri, S['star_depth'], sc, (1, 0, 0), gold)
    # (rotation_difference maps star-local +Y to world +Y; turn it so the top point faces +Z: a -90 deg roll about X)
    st.data.transform(Matrix.Translation(sc) @ Matrix.Rotation(math.radians(-90), 4, 'X') @ Matrix.Translation(-sc))
    gem('NSG_Ruby', S['ruby_r'], S['ruby_h'], sc + Vector((S['star_depth'] * 0.9, 0, 0)), (1, 0, 0), ruby, sides=6)
    # --- four curled fingers, 2 segments each, gold ring at each joint; gold knuckle studs on the knuckle line
    fw, gap = S['finger_w'], S['finger_gap']
    kz, fz = S['knuckle_z'], S['fist_end_z']
    for i in range(4):
        y = (1.5 - i) * (fw + gap)   # i=0 index finger (thumb side, +Y)
        y0, y1 = y - fw / 2, y + fw / 2
        # proximal segment: along the fist's front from the knuckle (back side) toward the palm side
        rbox('NSG_FingerA%d' % (i + 1), (S['seg_split_x'], y0, fz), (xb - 0.01, y1, kz + 0.06), white, bevel=0.075, segs=3)
        # middle segment: down the palm side, the tip tucked under the palm plate
        rbox('NSG_FingerB%d' % (i + 1), (xp - 0.01, y0 + 0.005, fz + 0.01), (S['seg_split_x'] - 0.015, y1 - 0.005, S['palm_z0'] + 0.03), white, bevel=0.075, segs=3)
        # gold joint ring between the segments + a ring near the fingertip
        rbox('NSG_FingerRing%d' % (i + 1), (S['seg_split_x'] - 0.03, y0 - 0.008, fz - 0.012), (S['seg_split_x'] + 0.012, y1 + 0.008, kz + 0.02), gold, bevel=0.02, segs=2)
        rbox('NSG_TipRing%d' % (i + 1), (xp - 0.022, y0 - 0.004, S['palm_z0'] - 0.07), (S['seg_split_x'] - 0.03, y1 + 0.004, S['palm_z0'] - 0.035), gold, bevel=0.015, segs=2)
        # knuckle stud: a big gold dome on the knuckle edge (back + front corner), sticking out past the fist outline
        sphere('NSG_Knuckle%d' % (i + 1), (xb - S['stud_r'] * 0.45, y, fz + S['stud_r'] * 0.25), (S['stud_r'] * 0.95, S['stud_r'], S['stud_r']), gold, segs=20)
    # thumb: 2 segments on the +Y side, the tip crossing the middle segments on the palm side; gold ring at the joint
    ty = yw - 0.01
    rbox('NSG_ThumbA', (xp + 0.0, ty - 0.24, fz + 0.20), (xp + 0.30, ty, 0.26), white, bevel=0.09, segs=3)
    rbox('NSG_ThumbB', (xp - 0.16, -0.06, fz - 0.03), (xp + 0.17, ty - 0.02, fz + 0.24), white, bevel=0.09, segs=3)  # (sheet FRONT) curls under the fingers, tip toward the little finger
    loop_ring('NSG_ThumbRing', (xp + 0.15, ty - 0.12, fz + 0.22), 'z', 0.155, 0.125, 0.08, 0.022, gold)
    # wrist ring where the fist meets the cuff
    torus('NSG_WristRing', K['neck_r'] + 0.02, 0.045, 0.50, gold, squash=1.2, scale_xy=(T / Wd * 1.05, 1.0))

    # --- cuff (its own fit group): neck ring, white body with 2 emeralds, band, peppermint cone, thick rim
    z0 = 0.50
    torus('NSG_CuffNeck', K['neck_r'], 0.035, z0 + 0.02, gold)
    zb1 = z0 + K['body_len']
    L = K['body_len']
    prof = [(z0 + 0.02, K['body_r0']), (z0 + 0.12 * L, 0.40), (z0 + 0.30 * L, 0.448), (z0 + 0.45 * L, K['body_rmid']), (z0 + 0.62 * L, 0.455), (z0 + 0.82 * L, 0.425), (zb1, K['band_r'] - 0.01)]
    lathe('NSG_CuffBody', prof, white, wall=0.03)
    torus('NSG_CuffBand', K['band_r'], 0.038, zb1, gold, squash=1.3)
    zc1 = zb1 + K['cone_len']
    cone = [(zb1, K['band_r'] - 0.005)] + [(zb1 + K['cone_len'] * t, K['band_r'] - 0.005 + (K['rim_r'] - K['band_r']) * t ** 1.15) for t in (0.25, 0.5, 0.75, 1.0)]
    lathe('NSG_Cuff', cone, stripes, wall=0.03, uv=True)
    torus('NSG_CuffRim', K['rim_r'] + 0.01, 0.05, zc1, gold, squash=1.1)
    zg = (z0 + zb1) / 2
    # 4 emeralds round the white body (sheet: +-Y; icon: one faces the viewer on the back side too), each in a gold mount
    r = K['body_rmid']
    for nm, d in (('A', (0, 1, 0)), ('B', (0, -1, 0)), ('C', (1, 0, 0)), ('D', (-1, 0, 0))):
        dv = Vector(d)
        gem('NSG_CuffMount' + nm, K['gem_r'] * 1.4, 0.05, tuple(dv * (r - 0.012) + Vector((0, 0, zg))), d, gold, sides=4)
        gem('NSG_CuffGem' + nm, K['gem_r'], K['gem_h'], tuple(dv * (r + 0.004) + Vector((0, 0, zg))), d, green, sides=6)
    # reference marker at the origin (the fit's frame; set invisible in game)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=0.02); link('NSG_Ref', bm, white)

def warp():
    """(sheet OUTER SIDE) the fist narrows toward the wrist: width 1.0 at z<=0.10 -> 0.74 at z=0.50; the cuff's section is
    a rounded square (sheet TOP): radius scaled by a superellipse (n = SQ) round the arm axis."""
    SQ = SPEC['cuff']['squircle_n']
    for ob in bpy.context.scene.objects:
        if ob.type != 'MESH' or ob.name == 'NSG_Ref': continue
        is_cuff = ob.name.startswith('NSG_Cuff') or ob.name == 'NSG_WristRing'
        if ob.name.startswith(('NSG_Star', 'NSG_Ruby')): continue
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
                v.co = Vector((co.x * (1.0 - (1.0 - k) * 0.5), co.y * k, co.z))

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

if __name__ == '__main__':
    out = os.path.join(HERE, 'mesh'); os.makedirs(out, exist_ok=True)
    reset(); build(); warp(); apply_all()
    t = stats(); print('TRIS', sum(t.values()), len(t))
    json.dump(t, open(os.path.join(out, 'tris.json'), 'w'), indent=1)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, 'gauntlet_v2_R.blend'))
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, 'NSGauntletR_v2.glb'), export_format='GLB', export_apply=True, export_yup=True)
    mirror_left(); apply_all()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, 'gauntlet_v2_L.blend'))
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, 'NSGauntletL_v2.glb'), export_format='GLB', export_apply=True, export_yup=True)
