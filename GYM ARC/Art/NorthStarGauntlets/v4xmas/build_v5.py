# blender -b -P build_v5.py : the Christmas fist from the sheet picture (sheet/xmas_wreath_fists_gemini.jpg, three-quarter fist -> local image-to-3D ai3d/out/xmas_fist.glb, 950k tris).
# Paint by region, cut at the wrist, low mesh, bake colour (with contact shade) / normal / metal / roughness. Same axes and size as build_v4 (back of the hand +x, knuckles -z, cuff z .5-1.34, thumb +y on R).
import bpy, bmesh, os, math, sys, json, numpy as np
from mathutils import Matrix, Vector
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = HERE + '/mesh'; SRC = 'C:/Users/kaung/ai3d/out/xmas_fist.glb'; RES = 1024; TRI = dict(NSG_Shell=6400, NSG_Cuff=5200)
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=SRC); S = bpy.context.scene; src = next(o for o in S.objects if o.type == 'MESH')
bpy.ops.object.select_all(action='DESELECT'); src.select_set(True); bpy.context.view_layer.objects.active = src; src.parent = None; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
hexc = lambda h: np.array([((int(h[i:i + 2], 16) / 255 + .055) / 1.055) ** 2.4 for i in (0, 2, 4)])
RED, DEEP, GOLD, FIR, FUR, LEAF, BERRY, PLUG = map(hexc, ('B3121F', '7E0C18', 'F0B43A', '0F5A36', 'F4F7FB', '1B7A44', 'E0202A', '4A0710'))
def paint(P, N):
    """colour, metal, rough per vertex from the position in the picture's own space (x right, y toward the palm, z up)"""
    x, y, z = P.T; n = len(P); C = np.tile(RED, (n, 1)); M = np.full(n, .35); R = np.full(n, .34); front = (y < -.20) & (N[:, 1] < .35)
    def put(m, c, me, ro): C[m] = c; M[m] = me; R[m] = ro
    put((y > .02) & (z > -.15) & (z < .95) & (np.abs(x) < .40) & (N[:, 1] > .3), DEEP, .05, .6)                 # palm: darker glove leather
    # palm pad (23 Dec, fresh eyes: the plain dark red palm side read as a bare hand): quilted green pad, gold edge, small gold star
    palm = (y > .02) & (N[:, 1] > .25); bx = np.abs(x + .02); bz = np.abs(z - .25); q = bx + bz
    put(palm & (bx < .31) & (bz < .30) & (q < .52), GOLD, .85, .28); inn = palm & (bx < .275) & (bz < .265) & (q < .465); put(inn, FIR, .05, .55)
    seam = np.minimum(np.abs(((x + z) / .13) % 1 - .5), np.abs(((x - z) / .13) % 1 - .5)) < .07; put(inn & seam, FIR * .45, .05, .6)
    ta = np.arctan2(z - .25, x + .02); tr = np.hypot(z - .25, x + .02); ry = lambda t, L, w: np.where(np.cos(t) > 0, np.abs(np.sin(t)) * tr / w + np.cos(t) * tr / L, 9)
    put(inn & (np.min([ry(ta - k * math.pi / 2, .20, .05) for k in range(4)] + [ry(ta - math.pi / 4 - k * math.pi / 2, .12, .05) for k in range(4)], axis=0) < 1), GOLD, .9, .24)
    cx = -.01; ax = np.abs(x - cx); az = np.abs(z - .225); cham = ax + az
    plate = front & (y < -.355) & (ax < .285) & (az < .325) & (cham < .54); put(plate, GOLD, .85, .28)          # gold frame, green inlay
    put(plate & (ax < .243) & (az < .283) & (cham < .475), FIR, .1, .42)
    a = np.arctan2(z - .24, x - .0); r = np.hypot(z - .24, x - .0)                                             # the star: 4 long + 4 short points
    ray = lambda t, L, w: np.where(np.cos(t) > 0, (np.abs(np.sin(t)) * r / w + np.cos(t) * r / L), 9)
    st = np.min([ray(a - k * math.pi / 2, .385, .078) for k in range(4)] + [ray(a - math.pi / 4 - k * math.pi / 2, .27, .085) for k in range(4)], axis=0)
    put(front & (y < -.40) & (st < 1.0), GOLD, .9, .22)
    put(front & (z > .575) & (z < .80) & (y < -.265) & (np.abs(x) < .42) & (N[:, 1] < -.1) , GOLD, .85, .25)     # knuckle caps
    ru = np.hypot(x / 1.0, y / 1.0); w = .012 * np.sin(np.arctan2(y, x) * 23)
    belt = (z < -.279) & (z > -.60); put(belt, RED, .1, .45); put(belt & (z > -.315), GOLD, .85, .28); put(belt & (z < -.535 + w) & (z > -.60), GOLD, .85, .28)
    # holly: what stands out of the belt near the four sides
    for k in range(4):
        t = k * math.pi / 2; u = -x * math.sin(t) + y * math.cos(t); d = x * math.cos(t) + y * math.sin(t); zone = belt & (d > .30) & (np.abs(u) < .24) & (z < -.335) & (z > -.53)
        if zone.sum() < 50: continue
        flat_ = np.percentile(d[zone & (np.abs(np.abs(u) - .21) < .03)], 60); up = zone & (d > flat_ + .012)
        put(up, LEAF, 0, .5)
        hi_ = up & (d > np.percentile(d[up], 66)) & (np.abs(u) < .17); put(hi_, BERRY, .05, .2)
    fur = ((z < -.545) & ((z < -.60) | (ru > .515))) | ((z < -.145 + w) & (z > -.281)); put(fur, FUR, 0, .95)
    return C, M, R
def finish(ob, tris, name):
    me = ob.data; n = len(me.vertices); P = np.empty(n * 3, np.float32); me.vertices.foreach_get('co', P); P = P.reshape(-1, 3); N = np.empty(n * 3, np.float32); me.vertex_normals.foreach_get('vector', N); N = N.reshape(-1, 3)
    C, M, R = paint(P, N); s = .92 + .16 * np.random.default_rng(3).random(n) if 0 else np.ones(n)
    for nm, a in (('pc', np.c_[C * s[:, None], np.ones(n)]), ('pm', np.c_[M, M, M, np.ones(n)]), ('pr', np.c_[R, R, R, np.ones(n)])):
        at = me.color_attributes.new(nm, 'FLOAT_COLOR', 'POINT'); at.data.foreach_set('color', a.astype(np.float32).ravel())
def cut(keep_above, z):
    o = src.copy(); o.data = src.data.copy(); S.collection.objects.link(o); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, z), plane_no=(0, 0, 1), clear_outer=not keep_above, clear_inner=keep_above)
    bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0)
    left = set(bm.faces); isl = []
    while left:
        f = left.pop(); q = [f]; c = [f]
        while q:
            for e in q.pop().edges:
                for g in e.link_faces:
                    if g in left: left.discard(g); q.append(g); c.append(g)
        isl.append(c)
    big = max(map(len, isl)); [bmesh.ops.delete(bm, geom=c, context='FACES') for c in isl if len(c) < big * .02]
    if keep_above:  # the palm hollow closed (else the avatar's own hand shows through)
        r = bmesh.ops.create_cube(bm, size=1); [setattr(v, 'co', Vector((v.co.x * .74 - .02, v.co.y * .40 + .06, v.co.z * .46 + .47))) for v in r['verts']]; bmesh.ops.bevel(bm, geom=list({e for v in r['verts'] for e in v.link_edges}), offset=.06, segments=2, affect='EDGES')
    bm.to_mesh(o.data); bm.free(); return o
def bake(hi, lo, name):
    S.render.engine = 'CYCLES'; S.cycles.samples = 12; S.cycles.device = 'CPU'; b = S.render.bake; b.use_selected_to_active = True; b.cage_extrusion = .03; b.max_ray_distance = .08; b.margin = 10; b.margin_type = 'EXTEND'  # (finish_v5 fills the empty rest of the colour sheets with green)
    hm = bpy.data.materials.new('hi'); hm.use_nodes = True; nt = hm.node_tree; nt.nodes.clear(); at = nt.nodes.new('ShaderNodeVertexColor'); em = nt.nodes.new('ShaderNodeEmission'); ou = nt.nodes.new('ShaderNodeOutputMaterial'); mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'; mx.blend_type = 'MULTIPLY'; ao = nt.nodes.new('ShaderNodeAmbientOcclusion'); ao.inputs['Distance'].default_value = .16; ao.samples = 4; rp = nt.nodes.new('ShaderNodeMapRange'); rp.inputs['To Min'].default_value = .30
    nt.links.new(ao.outputs['AO'], rp.inputs['Value']); cols = [i for i in mx.inputs if i.type == 'RGBA']; fac = next(i for i in mx.inputs if i.type == 'VALUE'); nt.links.new(at.outputs['Color'], cols[0]); nt.links.new(rp.outputs[0], cols[1]); nt.links.new(next(o for o in mx.outputs if o.type == 'RGBA'), em.inputs['Color']); nt.links.new(em.outputs[0], ou.inputs[0]); hi.data.materials.clear(); hi.data.materials.append(hm)
    lm = bpy.data.materials.new(name); lm.use_nodes = True; lo.data.materials.clear(); lo.data.materials.append(lm); ln = lm.node_tree; bs = next(n for n in ln.nodes if n.type == 'BSDF_PRINCIPLED'); T = {}
    bpy.ops.object.select_all(action='DESELECT'); hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
    for kind, attr, cs in (('color', 'pc', 'sRGB'), ('metal', 'pm', 'Non-Color'), ('rough', 'pr', 'Non-Color'), ('normal', None, 'Non-Color')):
        im = bpy.data.images.new(name + '_' + kind, RES, RES); im.colorspace_settings.name = cs; t = ln.nodes.new('ShaderNodeTexImage'); t.image = im; ln.nodes.active = t
        if attr: at.layer_name = attr; fac.default_value = 1 if kind == 'color' else 0
        bpy.ops.object.bake(type='EMIT' if attr else 'NORMAL'); im.filepath_raw = f'{OUT}/v5_{name}_{kind}.png'; im.file_format = 'PNG'; im.save(); T[kind] = t
    ln.links.new(T['color'].outputs[0], bs.inputs['Base Color']); ln.links.new(T['metal'].outputs[0], bs.inputs['Metallic']); ln.links.new(T['rough'].outputs[0], bs.inputs['Roughness']); nm = ln.nodes.new('ShaderNodeNormalMap'); ln.links.new(T['normal'].outputs[0], nm.inputs['Color']); ln.links.new(nm.outputs[0], bs.inputs['Normal'])
def low(hi, tris, name):
    lo = hi.copy(); lo.data = hi.data.copy(); lo.name = name; S.collection.objects.link(lo); bpy.ops.object.select_all(action='DESELECT'); lo.select_set(True); bpy.context.view_layer.objects.active = lo
    for t in (40000, tris): d = lo.modifiers.new('d', 'DECIMATE'); d.ratio = min(1, t / sum(len(p.vertices) - 2 for p in lo.data.polygons)); bpy.ops.object.modifier_apply(modifier='d')
    bm = bmesh.new(); bm.from_mesh(lo.data); bmesh.ops.dissolve_degenerate(bm, dist=1e-4, edges=bm.edges[:]); bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); print(name, 'tris', len(bm.faces), 'open', sum(e.is_boundary for e in bm.edges)); bm.to_mesh(lo.data); bm.free()
    for a in list(lo.data.color_attributes): lo.data.color_attributes.remove(a)
    for f in lo.data.polygons: f.use_smooth = True
    lo.data.set_sharp_from_angle(angle=math.radians(55)); lo.data.uv_layers.new(name='UVMap') if not lo.data.uv_layers else None; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.003); bpy.ops.object.mode_set(mode='OBJECT'); return lo
parts = []
for name, above, z in (('NSG_Shell', True, -.20), ('NSG_Cuff', False, -.13)):
    hi = cut(above, z); finish(hi, 0, name); lo = low(hi, TRI[name], name); bake(hi, lo, name); bpy.data.objects.remove(hi); parts.append(lo); print('BAKED', name)
bpy.data.objects.remove(src)
# to the game's space (same as v4)
for o, (sx, sy, sz) in zip(parts, ((1.0, .92, .855), (.95, .95, 1.05))):
    hand = o.name == 'NSG_Shell'; M_ = Matrix(((0, -sx, 0, 0), (-sy, 0, 0, -.055 if hand else 0), (0, 0, -sz, .5 - .2 * sz), (0, 0, 0, 1))); o.data.transform(M_)
def add(name, bm, col, emit=0):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); o = bpy.data.objects.new(name, me); S.collection.objects.link(o); m = bpy.data.materials.new(name); m.use_nodes = True; b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Emission Color'].default_value = (*col, 1); b.inputs['Emission Strength'].default_value = emit; me.materials.append(m); return o
top = max((v.co.x for v in parts[0].data.vertices if abs(v.co.y + .055) < .06 and abs(v.co.z - (.5 - .44 * .855)) < .06)); gz = .5 - .44 * .855
bm = bmesh.new(); rows = [[bm.verts.new((top + h, -.055 + r * math.cos(k * math.pi / 5), gz + r * math.sin(k * math.pi / 5))) for k in range(10)] for r, h in ((.074, -.05), (.074, -.012), (.045, .008))]; bm.faces.new(rows[0]); bm.faces.new(rows[2])
for a, b in ((0, 1), (1, 2)): [bm.faces.new([rows[a][k], rows[a][(k + 1) % 10], rows[b][(k + 1) % 10], rows[b][k]]) for k in range(10)]
bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); add('NSG_Ruby', bm, hexc('8FD6FF'), .6)
bm = bmesh.new(); bmesh.ops.create_cube(bm, size=.02); add('NSG_Ref', bm, (1, 1, 1))
def export(side):
    for o in S.objects:
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY', center='BOUNDS')
    bpy.ops.wm.save_as_mainfile(filepath=f'{OUT}/gauntlet_v5_{side}.blend'); bpy.ops.export_scene.gltf(filepath=f'{OUT}/NSGauntlet{side}_v5.glb', export_format='GLB', export_apply=True, export_yup=True)
export('R'); print('TOTAL', {o.name: (len(o.data.polygons), tuple(round(d, 2) for d in o.dimensions)) for o in S.objects})
for o in S.objects: o.data.transform(Matrix.Scale(-1, 4, (1, 0, 0))); o.location.x *= -1; o.data.flip_normals()  # like v4: the back of the left hand is -x
export('L')
