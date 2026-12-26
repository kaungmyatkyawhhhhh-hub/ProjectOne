# GYM ARC held items v3 (27 Dec 2026): Shake, Titan, Auto Mix, Beast, the same shapes as their approved menu pictures (sheet_products_approved.png, "YES, those are so good";
# the shapes were traced from Art/BossCorners/kit_sheet_gemini.png, panel 5).   blender -b --factory-startup -P build_items_v3.py
# Contract with ItemService.buildHeld: one Model per item id, bottom centre at the pivot, front toward -Z in Roblox (Blender -Y). Objects "<Item>__<Piece>", "<Item>__Org" marks the origin.
# No piece is called Glass or Liquid (the game makes those see-through / neon). Every piece is closed and faces outward. Soft shadows are in the corner colours, the label is its own piece with its picture.
import bpy, bmesh, math, os, random, sys
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); N = 48; random.seed(4)
def quarter(r0, z0, r1, z1, k=5): return [(r0 + (r1 - r0) * math.sin(t * math.pi / 2 / k), z0 + (z1 - z0) * (1 - math.cos(t * math.pi / 2 / k))) for t in range(k + 1)]
def shoulder(r0, z0, r1, z1, k=6): return [(r1 + (r0 - r1) * math.cos(t * math.pi / 2 / k), z0 + (z1 - z0) * math.sin(t * math.pi / 2 / k)) for t in range(k + 1)]
def cut(rows, step=.32): # (long straight walls get rings, so a shadow has corners to live in)
    out = [rows[0]]
    for a, b in zip(rows, rows[1:]):
        k = max(1, math.ceil(math.hypot(b[0] - a[0], b[1] - a[1]) / step)) if abs(b[1] - a[1]) > step else 1
        out += [(a[0] + (b[0] - a[0]) * i / k, a[1] + (b[1] - a[1]) * i / k) for i in range(1, k + 1)]
    return out
def mesh(name, vs, fs, uv=None):
    me = bpy.data.meshes.new(name); me.from_pydata(vs, [], fs)
    if uv:
        U = me.uv_layers.new(name='UV')
        for l in me.loops: U.data[l.index].uv = uv[l.vertex_index]
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o
def solid(name, rows, n=N, grip=None, at=(0, 0, 0)): # a turned piece; rows from the middle of the bottom to the middle of the top. grip = (from z, to z, depth): the lid's ribs, every second corner a little in
    rows = cut([(0, rows[0][1])] + [r for r in rows if r[0] > 1e-4] + [(0, rows[-1][1])]); vs, fs, prev = [], [], None
    for r, z in rows:
        if r <= 1e-4: ring = [len(vs)]; vs.append((at[0], at[1], at[2] + z))
        else:
            ring = []
            for i in range(n):
                a = 2 * math.pi * i / n; q = r - (grip[2] if grip and grip[0] <= z <= grip[1] and i % 3 == 0 else 0); ring.append(len(vs)); vs.append((at[0] + q * math.cos(a), at[1] + q * math.sin(a), at[2] + z))
        if prev:
            for i in range(n):
                j = (i + 1) % n
                if len(prev) == 1: fs.append((prev[0], ring[j], ring[i]))
                elif len(ring) == 1: fs.append((prev[i], prev[j], ring[0]))
                else: fs.append((prev[i], prev[j], ring[j], ring[i]))
        prev = ring
    o = mesh(name, vs, fs)
    if grip: # (the ribs keep hard edges)
        for e in o.data.edges:
            a, b = (o.data.vertices[i].co for i in e.vertices); flat = abs(math.atan2(a.y - at[1], a.x - at[0]) - math.atan2(b.y - at[1], b.x - at[0])) < 1e-3
            if flat and grip[0] - 1e-4 <= min(a.z, b.z) and max(a.z, b.z) <= grip[1] + 1e-4: e.use_edge_sharp = True
    return o
def wrap(name, r0, z0, r1, z1, t=.02): # the printed label: a thin closed ring, u .5 = the front, the seam at the back; its inner side takes one dark dot of the picture
    vs, uv, fs, R = [], [], [], N + 1
    for r, z, v in ((r0, z0, 0), ((r0 + r1) / 2, (z0 + z1) / 2, .5), (r1, z1, 1), (r1 - t, z1, None), (r0 - t, z0, None)):
        for i in range(R): a = math.pi / 2 + 2 * math.pi * i / N; vs.append((r * math.cos(a), r * math.sin(a), z)); uv.append((i / N, .4 if v is None else v))
    for k in range(5):
        a, b = k * R, (k + 1) % 5 * R; fs += [(a + i, a + i + 1, b + i + 1, b + i) for i in range(N)]
    return mesh(name, vs, fs, uv)
def rbox(name, size, loc, tilt, bev):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts: v.co = V((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
    bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bev, segments=3, profile=.5, affect='EDGES'); c, s = math.cos(tilt), math.sin(tilt)
    for v in bm.verts: v.co = V((v.co.x * c + v.co.z * s + loc[0], v.co.y + loc[1], -v.co.x * s + v.co.z * c + loc[2]))
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o
BLACK, LID, WHITE = (.022, .024, .03), (.035, .037, .045), (1, 1, 1); PURPLE, PALE, DEEP, GOLD, GREEN, RED = (.27, .10, .86), (.72, .66, .90), (.10, .03, .40), (.95, .60, .10), (.06, .52, .07), (.62, .012, .02)
def shake():
    yield solid('Body', quarter(0, 0, .70, .10) + [(.93, 2.98)], n=36), PALE
    yield wrap('Label', .785, .62, .905, 2.35), WHITE
    yield solid('Lid', [(.95, 2.92)] + shoulder(1.0, 2.95, .985, 3.02, 2) + [(1.0, 3.04), (1.0, 3.34)] + shoulder(1.0, 3.36, .90, 3.46, 3) + shoulder(.90, 3.46, .42, 3.86), n=42, grip=(3.03, 3.35, .035)), PURPLE
    yield solid('Spout', [(.27, 3.70), (.25, 4.10)] + shoulder(.25, 4.10, .19, 4.17, 3), n=20, at=(-.30, 0, 0)), DEEP
    yield rbox('LidFlip', (1.15, .44, .17), (.08, 0, 4.16), math.radians(-9), .06), PURPLE
    yield rbox('LidHinge', (.20, .50, .46), (.60, 0, 3.95), math.radians(-9), .06), PURPLE
def titan():
    yield solid('Body', quarter(0, 0, 1.0, .22) + [(1.0, 1.72)] + shoulder(1.0, 1.72, .70, 2.12) + [(.70, 2.3)]), BLACK
    yield wrap('Label', 1.012, .30, 1.012, 1.62), WHITE
    yield solid('Lid', [(.72, 2.15), (.77, 2.17), (.785, 2.20), (.785, 2.50)] + shoulder(.785, 2.52, .70, 2.60, 3) + [(.57, 2.60), (.55, 2.565)], grip=(2.19, 2.51, .035)), GOLD
def automix():
    yield solid('Body', quarter(0, 0, .80, .13) + [(.80, 1.75)] + shoulder(.80, 1.75, .36, 2.30) + [(.36, 2.5)]), BLACK
    yield wrap('Label', .812, .20, .812, 1.72), WHITE
    yield solid('LidRing', [(.40, 2.30), (.465, 2.32), (.465, 2.38), (.40, 2.40)]), GREEN
    yield solid('Lid', [(.42, 2.39), (.445, 2.41), (.45, 2.44), (.45, 2.75)] + shoulder(.45, 2.78, .38, 2.85, 3), n=36, grip=(2.43, 2.76, .025)), LID
def beast():
    yield solid('Body', quarter(0, 0, 1.04, .12) + [(1.04, 1.62)] + shoulder(1.04, 1.62, .96, 1.70, 3) + [(.96, 1.9)]), BLACK
    yield wrap('Label', 1.052, .17, 1.052, 1.58), WHITE
    yield solid('LidRing', [(1.0, 1.665), (1.09, 1.68), (1.09, 1.735), (1.0, 1.75)]), RED
    yield solid('Lid', [(1.03, 1.73), (1.07, 1.75), (1.08, 1.77), (1.08, 2.10)] + shoulder(1.08, 2.14, .98, 2.24, 3) + [(.81, 2.24), (.79, 2.195)], grip=(1.76, 2.12, .038)), LID
ITEMS = dict(Shake=(shake, .26), TitanSerum=(titan, .42), MonsterMix=(automix, .385), BeastFormula=(beast, .42))
def dirs(k=72):
    out = []
    for i in range(k): z = math.sqrt((i + .5) / k); a = i * 2.399963; r = math.sqrt(1 - z * z); out.append(V((r * math.cos(a), r * math.sin(a), z)))
    return out
DIRS = dirs()
def shade(parts, reach=.55): # soft shadows into the corner colours: 72 short rays over the open side, at most 42 % darker, and a little less light from below
    vs, fs = [], []
    for o in parts: b = len(vs); vs += [v.co.copy() for v in o.data.vertices]; fs += [[b + i for i in p.vertices] for p in o.data.polygons]
    tree = BVHTree.FromPolygons(vs, fs)
    for o in parts:
        me = o.data; col = me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER'); me.color_attributes.active_color = col; me.color_attributes.render_color_index = 0; val = []
        for v in me.vertices:
            n = v.normal; q = n.to_track_quat('Z', 'Y'); hit = 0
            for d in DIRS:
                h = tree.ray_cast(v.co + n * .012, q @ d, reach)
                if h[0] is not None: hit += 1 - h[3] / reach
            val.append(max(.58, 1 - 1.15 * hit / len(DIRS)) * (.86 + .14 * n.z))
        for l in me.loops: c = val[l.vertex_index]; col.data[l.index].color_srgb = (c, c, c, 1)
def build(item):
    make, k = ITEMS[item]; parts = []
    for o, color in make():
        me = o.data
        for v in me.vertices: v.co *= k
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces, quad_method='SHORT_EDGE'); bm.to_mesh(me); bm.free()
        for p in me.polygons: p.use_smooth = True
        m = bpy.data.materials.new(f'{item}_{o.name}'); m.use_nodes = True; b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (*color, 1); b.inputs['Roughness'].default_value = .35
        if o.name.startswith('Label'): t = m.node_tree.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(os.path.join(HERE, 'labels', item + '_v3.png')); m.node_tree.links.new(t.outputs[0], b.inputs['Base Color'])
        me.materials.append(m); o.name = me.name = f'{item}__{o.name.split(".")[0]}'; parts.append(o)
    bpy.context.view_layer.update(); shade(parts, .55 * k)
    for o in parts:
        bpy.context.view_layer.objects.active = o; o.select_set(True); bpy.ops.object.shade_smooth_by_angle(angle=math.radians(42)); o.select_set(False)
    for o in parts: # (the exporter only takes corner colours that the material uses: colour x shadow)
        m = o.data.materials[0]; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); s = b.inputs['Base Color']; x = nt.nodes.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.blend_type = 'MULTIPLY'; x.inputs['Factor'].default_value = 1
        c = nt.nodes.new('ShaderNodeVertexColor'); c.layer_name = 'Col'; A, B_ = [i for i in x.inputs if i.type == 'RGBA'][:2]; out = next(i for i in x.outputs if i.type == 'RGBA')
        if s.links: nt.links.new(s.links[0].from_socket, A)
        else: A.default_value = s.default_value
        nt.links.new(c.outputs[0], B_); nt.links.new(out, s)
    org = mesh(item + '__Org', [(-.01, -.01, 0), (.01, -.01, 0), (0, .012, 0), (0, 0, .012)], [(0, 2, 1), (0, 1, 3), (1, 2, 3), (2, 0, 3)]); org.data.materials.append(parts[0].data.materials[0]); parts.append(org); return parts
if __name__ == '__main__':
    for item in ITEMS:
        bpy.ops.wm.read_factory_settings(use_empty=True); parts = build(item)
        for o in parts: o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, item + '.glb'), export_format='GLB', use_selection=True, export_vertex_color='MATERIAL', export_yup=True)
        print('ITEM', item, sum(len(o.data.polygons) for o in parts), 'tris', [round(x, 2) for x in (max(v.co.z for o in parts for v in o.data.vertices), 2 * max(v.co.x for o in parts for v in o.data.vertices))])
