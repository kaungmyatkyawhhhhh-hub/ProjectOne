# NORTH STAR GAUNTLETS (8 Dec 2026, worker north-star-pack) built from sheet/turnaround_gemini.png +
# sheet/exploded_gemini.png + sheet/build_spec.json (Gemini). Run: blender -b --python build_gauntlets.py
# HIGH detail (rare wearable, skill rule 7 Dec): smooth-shaded bevelled plates, 32-48 sided rings.
#
# Frame (per side, one .glb each): Blender Z = along the arm (Roblox Y, +Z toward the elbow), X = palm (-) / back of hand (+)
# for the RIGHT hand, Y = thumb side (+Y = Roblox -Z, the front) / little-finger side (+Y). Units: the hand pieces are built around a 1 x 1 x 1
# CAVITY (the hand's visible box) centred at (0, 0, 0); the cuff pieces around a ring of outer diameter 1, height 1, whose
# centre sits at CUFF_AT (far from the hand so nothing overlaps in the file). Shared/Gear fits each group to the body:
# hand pieces relative to NSG_Shell, cuff pieces relative to NSG_Cuff. Every object keeps identity rotation (the fit
# scales per axis). The LEFT glb is the right one mirrored in X.
import bpy, bmesh, math, json, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, 'sheet', 'build_spec.json')))
CUFF_AT = Vector((0, 0, 4.0))

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def mat(name, rgb, emit=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    bsdf.inputs['Base Color'].default_value = (*rgb, 1)
    if emit > 0:
        bsdf.inputs['Emission'].default_value = (*rgb, 1)
        bsdf.inputs['Emission Strength'].default_value = emit
    return m

def hexrgb(h):
    h = h.lstrip('#'); c = [int(h[i:i+2], 16) / 255 for i in (0, 2, 4)]
    return tuple((x / 12.92) if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)

COL = {k: hexrgb(v) for k, v in SPEC['colors'].items()}

def obj_from_bm(name, bm, material):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    ob.data.materials.append(material)
    for p in me.polygons: p.use_smooth = True
    return ob

def finish(ob, bevel=0.0, segs=3, subsurf=0):
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.selected_objects: o.select_set(False)
    ob.select_set(True)
    if bevel > 0:
        m = ob.modifiers.new('bev', 'BEVEL'); m.width = bevel; m.segments = segs; m.limit_method = 'ANGLE'
        m.harden_normals = False
    if subsurf:
        m = ob.modifiers.new('sub', 'SUBSURF'); m.levels = subsurf; m.render_levels = subsurf
    for m in list(ob.modifiers): bpy.ops.object.modifier_apply(modifier=m.name)
    me = ob.data
    for p in me.polygons: p.use_smooth = True
    me.use_auto_smooth = True; me.auto_smooth_angle = math.radians(40)
    return ob

def rounded_box(name, size, centre, material, bevel, segs=4):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2])) + Vector(centre)
    ob = obj_from_bm(name, bm, material)
    return finish(ob, bevel=bevel, segs=segs)

def ring(name, r_in, r_out, z0, z1, material, sides=48, centre=Vector(), flare=0.0):
    """a closed tube (wall) from z0 to z1; flare widens the top"""
    bm = bmesh.new()
    rows = []
    for z, r_i, r_o in ((z0, r_in, r_out), (z1, r_in + flare, r_out + flare)):
        rows.append(([bm.verts.new((r_o * math.cos(2 * math.pi * i / sides), r_o * math.sin(2 * math.pi * i / sides), z)) for i in range(sides)],
                     [bm.verts.new((r_i * math.cos(2 * math.pi * i / sides), r_i * math.sin(2 * math.pi * i / sides), z)) for i in range(sides)]))
    (o0, i0), (o1, i1) = rows
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((o0[i], o0[j], o1[j], o1[i]))      # outer
        bm.faces.new((i0[j], i0[i], i1[i], i1[j]))      # inner
        bm.faces.new((o0[j], o0[i], i0[i], i0[j]))      # bottom lip
        bm.faces.new((o1[i], o1[j], i1[j], i1[i]))      # top lip
    for v in bm.verts: v.co += centre
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj_from_bm(name, bm, material)

def torus(name, R, r, centre, material, major=48, minor=12, squash=1.0):
    bm = bmesh.new()
    grid = []
    for i in range(major):
        a = 2 * math.pi * i / major
        row = []
        for j in range(minor):
            b = 2 * math.pi * j / minor
            rr = R + r * math.cos(b)
            row.append(bm.verts.new((rr * math.cos(a), rr * math.sin(a), r * math.sin(b) * squash)))
        grid.append(row)
    for i in range(major):
        for j in range(minor):
            bm.faces.new((grid[i][j], grid[(i + 1) % major][j], grid[(i + 1) % major][(j + 1) % minor], grid[i][(j + 1) % minor]))
    for v in bm.verts: v.co += centre
    return obj_from_bm(name, bm, material)

def gem(name, radius, height, centre, axis, material, sides=8):
    """a faceted cut gem (crown + pavilion), facing `axis` (+X or +Y ...)"""
    bm = bmesh.new()
    top = bm.verts.new((0, 0, height * 0.55))
    table = [bm.verts.new((radius * 0.55 * math.cos(2 * math.pi * (i + 0.5) / sides), radius * 0.55 * math.sin(2 * math.pi * (i + 0.5) / sides), height * 0.55)) for i in range(sides)]
    girdle = [bm.verts.new((radius * math.cos(2 * math.pi * i / sides), radius * math.sin(2 * math.pi * i / sides), height * 0.2)) for i in range(sides)]
    bottom = bm.verts.new((0, 0, -height * 0.2))
    bm.faces.new(table)
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((girdle[i], girdle[j], table[i]))
        bm.faces.new((table[i], girdle[j], table[j]))
        bm.faces.new((girdle[j], girdle[i], bottom))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    rot = Vector((0, 0, 1)).rotation_difference(Vector(axis)).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(centre) @ rot, verts=bm.verts)
    ob = obj_from_bm(name, bm, material)
    for p in ob.data.polygons: p.use_smooth = False  # cut gem = crisp facets
    return ob

def star(name, r_out, r_in, depth, centre, axis, material, bevel):
    """a raised 5-point star with a ridged top (each arm peaks along its centre line, like the sheet's bevelled star)"""
    bm = bmesh.new()
    pts = []
    for i in range(10):
        a = math.pi / 2 + i * math.pi / 5
        r = r_out if i % 2 == 0 else r_in
        pts.append((r * math.cos(a), r * math.sin(a)))
    base = [bm.verts.new((x, y, 0)) for x, y in pts]
    rim = [bm.verts.new((x * 0.92, y * 0.92, depth * 0.45)) for x, y in pts]
    peak = bm.verts.new((0, 0, depth))
    for i in range(10):
        j = (i + 1) % 10
        bm.faces.new((base[i], base[j], rim[j], rim[i]))
        bm.faces.new((rim[i], rim[j], peak))
    bm.faces.new(list(reversed(base)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    rot = Vector((0, 0, 1)).rotation_difference(Vector(axis)).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(centre) @ rot, verts=bm.verts)
    ob = obj_from_bm(name, bm, material)
    finish(ob, bevel=bevel, segs=2)
    for p in ob.data.polygons: p.use_smooth = False  # the ridges stay crisp (polished facets read as gold)
    return ob

def capsule(name, a, b, radius, material, segs=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=max(8, segs // 2), radius=1)
    ob = bpy.context.active_object; ob.name = name
    d = Vector(b) - Vector(a); L = d.length
    for v in ob.data.vertices:
        co = v.co.copy()
        z = co.z * radius + (L / 2 if co.z > 0 else -L / 2)
        v.co = Vector((co.x * radius, co.y * radius, z))
    rot = Vector((0, 0, 1)).rotation_difference(d.normalized()).to_matrix().to_4x4()
    ob.data.transform(Matrix.Translation((Vector(a) + Vector(b)) / 2) @ rot)
    ob.data.materials.append(material)
    for p in ob.data.polygons: p.use_smooth = True
    return ob

def tube_path(name, pts, radius, material, closed=True, sides=8):
    """a thin round tube along a polyline (the glow seams)"""
    bm = bmesh.new(); rings = []
    n = len(pts)
    for k, p in enumerate(pts):
        p = Vector(p)
        prev = Vector(pts[(k - 1) % n]) if (closed or k > 0) else p
        nxt = Vector(pts[(k + 1) % n]) if (closed or k < n - 1) else p
        t = (nxt - prev).normalized()
        u = t.orthogonal().normalized(); w = t.cross(u)
        rings.append([bm.verts.new(p + radius * (math.cos(2 * math.pi * s / sides) * u + math.sin(2 * math.pi * s / sides) * w)) for s in range(sides)])
    segs = n if closed else n - 1
    for k in range(segs):
        a, b = rings[k], rings[(k + 1) % n]
        for s in range(sides):
            bm.faces.new((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]))
    if not closed:
        bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj_from_bm(name, bm, material)

def rrect(cx, cy, w, h, r, n=6):
    """rounded rectangle points in a plane (u, v)"""
    pts = []
    for (ox, oy, a0) in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n)
            pts.append((cx + ox + r * math.cos(a), cy + oy + r * math.sin(a)))
    return pts

def build_right():
    S = SPEC['hand']; C = SPEC['cuff']
    white = mat('Enamel', COL['enamel']); gold = mat('Gold', COL['gold']); red = mat('Peppermint', COL['red'])
    ruby = mat('Ruby', COL['ruby']); green = mat('Evergreen', COL['evergreen']); glow = mat('Glow', COL['glow'], emit=1.5)
    T = S['shell_thickness']
    # --- hand shell: the white enamel fist around the cavity (open at the wrist end, hidden by the cuff band)
    sx, sy, sz = 1 + 2 * T, 1 + 2 * T, 1 + T
    rounded_box('NSG_Shell', (sx, sy, sz), (0, 0, -T / 2), white, bevel=S['shell_bevel'], segs=6)
    # back-of-hand plate: a raised panel on +X (the sheet's outer side plate), the star sits on it
    pw, ph = S['plate_w'], S['plate_h']
    rounded_box('NSG_BackPlate', (S['plate_t'], pw * sy, ph * sz), (sx / 2 + S['plate_t'] / 2 - 0.01, 0, -T / 2 + S['plate_dz']), white, bevel=0.05, segs=4)
    px = sx / 2 + S['plate_t'] - 0.01
    # glow seam round the plate (thin tube 0.012 off the plate edge, never coplanar)
    seam = [(px + 0.005, v, u) for v, u in rrect(0, -T / 2 + S['plate_dz'], pw * sy + 0.04, ph * sz + 0.04, 0.08)]
    # (exploded sheet: GLOW SEAMS = the plate's curved edge + a star outline just outside the gold star)
    sc = Vector((px + 0.004, 0, -T / 2 + S['plate_dz']))
    ro, ri = S['star_r'] * sy * 1.16, S['star_r'] * sy * S['star_inner'] * 1.2
    star_line = []
    for i in range(10):
        a = math.pi / 2 + i * math.pi / 5; r = ro if i % 2 == 0 else ri
        star_line.append((sc.x, sc.y + r * math.cos(a), sc.z + r * math.sin(a)))
    seam_ob = tube_path('NSG_Seams', seam, S['seam_r'], glow)
    star_ob = tube_path('NSG_SeamStar', star_line, S['seam_r'], glow)
    # (sheet) gold light lines from each star tip out to the plate's edge
    spokes = []
    for i in range(5):
        a = math.pi / 2 + i * 2 * math.pi / 5
        d = Vector((0, math.cos(a), math.sin(a)))
        p0 = sc + d * ro
        lim = min((pw * sy / 2) / max(1e-6, abs(d.y)), (ph * sz / 2) / max(1e-6, abs(d.z)))
        p1 = sc + d * lim
        spokes.append(tube_path('NSG_Spoke%d' % i, [tuple(p0), tuple(p1)], S['seam_r'] * 0.8, glow, closed=False))
    for o in bpy.context.selected_objects: o.select_set(False)
    seam_ob.select_set(True); star_ob.select_set(True)
    for o in spokes: o.select_set(True)
    bpy.context.view_layer.objects.active = seam_ob
    bpy.ops.object.join()
    # star + ruby on the plate
    star('NSG_Star', S['star_r'] * sy, S['star_r'] * sy * S['star_inner'], S['star_depth'], Vector((px - 0.005, 0, -T / 2 + S['plate_dz'])), (1, 0, 0), gold, 0.01)
    gem('NSG_Ruby', S['ruby_r'] * sy, S['ruby_h'], Vector((px + S['star_depth'] * 0.85, 0, -T / 2 + S['plate_dz'])), (1, 0, 0), ruby, sides=6)
    # knuckle guards: 4 gold domes on the knuckle face (-Z, the fist's front when the arm hangs), back half
    kz = -0.5 - T
    for i in range(4):
        y = (-1.5 + i) * (sy * 0.8 / 4)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=1)
        k = bpy.context.active_object; k.name = 'NSG_Knuckle%d' % (i + 1)
        r = S['knuckle_r'] * sy
        k.data.transform(Matrix.Diagonal((r * 1.15, r, r * 0.8, 1)))
        k.data.transform(Matrix.Translation((S['knuckle_x'] * sx / 2, y, kz)))
        k.data.materials.append(gold)
        for p in k.data.polygons: p.use_smooth = True
    # finger plates: 4 curled white plates on the palm half of the knuckle face + palm side, with gold joint bands
    for i in range(4):
        y = (-1.5 + i) * (sy * 0.8 / 4)
        capsule('NSG_Finger%d' % (i + 1), (-0.05, y, kz - 0.02), (-sx / 2 + 0.06, y, kz + 0.28), S['finger_r'] * sy, white, segs=20)  # (gate: fingers stay inside the fist's outline)
        torus('NSG_FingerBand%d' % (i + 1), S['finger_r'] * sy * 0.95, 0.018, Vector((-sx / 2 + 0.02, y, kz + 0.2)), gold, major=20, minor=6)
    # thumb: a capsule over the thumb side (+Y = Roblox -Z, the front), resting across the curled fingers
    yt = sy / 2 + S['thumb_r'] * 0.6 * sy - S['thumb_r'] * sy  # (sheet) the thumb shows only as a low bump on top
    capsule('NSG_Thumb', (0.0, yt, 0.2), (-sx / 2 + 0.05, yt, -0.2), S['thumb_r'] * sy, white, segs=20)
    # palm band: a gold strap across the palm (-X) at mid-height
    rounded_box('NSG_PalmBand', (0.05, sy * 0.96, S['palm_band_h']), (-sx / 2 - 0.02, 0, 0.05), gold, bevel=0.02, segs=3)
    # band where the shell meets the cuff (gold), at the wrist end of the hand
    # (3/4 gate: a solid slab read as a shelf) a round gold tube hugging the shell's wrist edge
    wb = [(u, v, 0.5 - T / 2 + 0.03) for u, v in rrect(0, 0, sx - 0.02, sy - 0.02, S['shell_bevel'], n=8)]
    tube_path('NSG_WristBand', wb, 0.045, gold, sides=12)

    # --- cuff (around the forearm, centre CUFF_AT): ONE smooth flared tube; the peppermint stripes are a crisp texture on
    # its UVs (u = round the cuff, v = along it; tex/cuff_stripes.png from make_cuff_texture.py), not stair-stepped facets.
    # (first try: stripes split by face, 12 rows -> jagged steps in the gate render)
    sides, rows = 64, 12
    r0, r1 = 0.5, 0.5 + C['flare']
    t = C['wall']
    def cuff_r(zf):  # (sheet) the plain white part stays round and straight; the striped part flares to the rim
        pb = C['plain_bottom']
        return r0 if zf <= pb else r0 + (r1 - r0) * ((zf - pb) / (1 - pb)) ** 1.3
    bm = bmesh.new(); uv = bm.loops.layers.uv.new('UVMap')
    grid = {}
    def V(i, k, inner=False):
        key = (i, k, inner)
        if key not in grid:
            zf = k / rows; a = 2 * math.pi * (i % sides) / sides
            r = cuff_r(zf) - (t if inner else 0)
            grid[key] = bm.verts.new((r * math.cos(a) + CUFF_AT.x, r * math.sin(a) + CUFF_AT.y, CUFF_AT.z - 0.5 + zf))
        return grid[key]
    def quad(vs, uvs):
        f = bm.faces.new(vs)
        for loop, (u, v) in zip(f.loops, uvs): loop[uv].uv = (u, v)
    for k in range(rows):
        for i in range(sides):
            u0, u1, v0, v1 = i / sides, (i + 1) / sides, k / rows, (k + 1) / rows
            quad((V(i, k), V(i + 1, k), V(i + 1, k + 1), V(i, k + 1)), ((u0, v0), (u1, v0), (u1, v1), (u0, v1)))
    W = 0.995  # inner wall + lips sample the white corner of the texture
    for i in range(sides):
        quad((V(i + 1, 0, True), V(i, 0, True), V(i, rows, True), V(i + 1, rows, True)), ((W, 0.02),) * 4)
        quad((V(i + 1, 0), V(i, 0), V(i, 0, True), V(i + 1, 0, True)), ((W, 0.02),) * 4)
        quad((V(i, rows), V(i + 1, rows), V(i + 1, rows, True), V(i, rows, True)), ((W, 0.02),) * 4)
    bmesh.ops.remove_doubles(bm, verts=[v for v in bm.verts], dist=1e-7)
    stripes = mat('CuffStripes', COL['enamel'])
    img = bpy.data.images.load(os.path.join(HERE, 'tex', 'cuff_stripes.png'))
    nt = stripes.node_tree; tex = nt.nodes.new('ShaderNodeTexImage'); tex.image = img
    nt.links.new(tex.outputs['Color'], next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED').inputs['Base Color'])
    ob_w = obj_from_bm('NSG_Cuff', bm, stripes)
    ob_w.data.use_auto_smooth = True; ob_w.data.auto_smooth_angle = math.radians(35)
    torus('NSG_CuffRim', r1 + 0.005, C['rim_r'], CUFF_AT + Vector((0, 0, 0.5)), gold, major=48, minor=8)
    torus('NSG_CuffBand', r0 + 0.005, C['band_r'], CUFF_AT + Vector((0, 0, -0.5 + C['band_z'])), gold, major=48, minor=8, squash=1.6)
    torus('NSG_CuffBand2', cuff_r(C['plain_bottom']) + 0.005, C['rim_r'] * 0.8, CUFF_AT + Vector((0, 0, -0.5 + C['plain_bottom'])), gold, major=48, minor=6)
    for sgn, nm in ((1, 'NSG_CuffGemA'), (-1, 'NSG_CuffGemB')):
        zf = C['plain_bottom'] * 0.55
        gem(nm, C['gem_r'], C['gem_h'], CUFF_AT + Vector((0, sgn * (cuff_r(zf) - 0.005), -0.5 + zf)), (0, sgn, 0), green, sides=6)
    # cuff glow seam: a thin warm ring just above the hand-end band
    torus('NSG_CuffSeam', r0 + 0.012, 0.012, CUFF_AT + Vector((0, 0, -0.5 + C['band_z'] + 0.07)), glow, major=40, minor=4)

def apply_all():
    for ob in bpy.context.scene.objects:
        if ob.type != 'MESH': continue
        bpy.context.view_layer.objects.active = ob
        for o in bpy.context.selected_objects: o.select_set(False)
        ob.select_set(True)
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY', center='BOUNDS')

def mirror_left():
    for ob in bpy.context.scene.objects:
        if ob.type != 'MESH': continue
        ob.data.transform(Matrix.Scale(-1, 4, (1, 0, 0)))
        ob.location.x = -ob.location.x
        ob.data.flip_normals()

def stats():
    tris = {}
    for ob in bpy.context.scene.objects:
        if ob.type == 'MESH':
            tris[ob.name] = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    return tris

def export(path):
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=False, export_apply=True, export_yup=True)

if __name__ == '__main__':
    out = os.path.join(HERE, 'mesh'); os.makedirs(out, exist_ok=True)
    reset(); build_right(); apply_all()
    t = stats(); print('TRIS', sum(t.values()), json.dumps(t))
    json.dump(t, open(os.path.join(out, 'tris.json'), 'w'), indent=1)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, 'gauntlet_R.blend'))
    export(os.path.join(out, 'NSGauntletR.glb'))
    mirror_left(); apply_all()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, 'gauntlet_L.blend'))
    export(os.path.join(out, 'NSGauntletL.glb'))
