# mesh/head_painted.blend (940k faces) -> mesh/head_clean.blend: Head (~5k tris, own colour + normal map from the high mesh) and Head_Glow (eye lenses).
import bpy, bmesh, os, math, numpy as np
from mathutils import Matrix, Vector
HERE = os.path.dirname(os.path.abspath(__file__)); K = 2.15; CUT = -.30; ORG = Vector((0, -.22, .02)); TRIS = 5200
bpy.ops.wm.open_mainfile(filepath=HERE + '/mesh/head_painted.blend'); S = bpy.context.scene; hi = next(o for o in S.objects if o.type == 'MESH'); hi.name = 'HeadHigh'
bm = bmesh.new(); bm.from_mesh(hi.data); r = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, CUT, 0), plane_no=(0, 1, 0)); bm.faces.ensure_lookup_table(); bm.verts.ensure_lookup_table()
seed = min(bm.verts, key=lambda v: v.co.y); seen = {f for f in seed.link_faces}; st = list(seen)  # only the piece that hangs on the neck end goes; horn tips behind the cut stay
while st:
    f = st.pop()
    for e in f.edges:
        for g in e.link_faces:
            if g not in seen and g.calc_center_median().y < CUT - 1e-5: seen.add(g); st.append(g)
print('CUT', len(seen)); bmesh.ops.delete(bm, geom=list(seen), context='FACES')
bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-6); ed = [e for e in bm.edges if e.is_boundary]; bmesh.ops.holes_fill(bm, edges=ed, sides=0); print('open edges', sum(e.is_boundary for e in bm.edges))
# drop crumbs
left = set(bm.faces); isl = []
while left:
    f = left.pop(); q = [f]; c = [f]
    while q:
        for e in q.pop().edges:
            for g in e.link_faces:
                if g in left: left.discard(g); q.append(g); c.append(g)
    isl.append(c)
isl.sort(key=len); print('islands', [len(i) for i in isl][-6:]); [bmesh.ops.delete(bm, geom=c, context='FACES') for c in isl[:-1]]
bmesh.ops.translate(bm, verts=bm.verts[:], vec=-ORG); bmesh.ops.scale(bm, verts=bm.verts[:], vec=(K, K, K)); bm.to_mesh(hi.data)
# frost: snow lies on whatever faces up on the horns and the crown
pl = bm.verts.layers.float_color['paint']
for v in bm.verts:
    q = v.co / K + ORG; n_ = .05 * math.sin(q.x * 31) * math.sin(q.y * 27) + .03 * math.sin(q.y * 61 + q.x * 40)
    k = min(max((q.z - .40 + n_) / .06, 0), 1) * min(max((v.normal.z - .12 + n_ * 3) / .22, 0), 1)
    if k > 0: c_ = v[pl]; v[pl] = [c_[i] * (1 - k) + (.84, .91, .98)[i] * k for i in range(3)] + [1]
bm.to_mesh(hi.data)
# eye lenses
ly = bm.verts.layers.float['eye']; bm.verts.ensure_lookup_table()
box = lambda c: .17 < abs(c.x) < .33 and .34 < c.y < .56 and -.02 < c.z < .16
raw = lambda v: v.co / K + ORG; sel = [v for v in bm.verts if v[ly] > .5 and box(raw(v))]; gl = bmesh.new()
for sd in (-1, 1):
    P = np.array([v.co for v in sel if v.co.x * sd > 0]); Nn = sum((v.normal for v in sel if v.co.x * sd > 0), Vector()).normalized(); c = Vector(P.mean(0)); u = Vector((0, 1, 0)); u = (u - Nn * u.dot(Nn)).normalized(); w = Nn.cross(u); Q = np.array([[(Vector(p) - c).dot(a) for a in (u, w, Nn)] for p in P])
    import math; A = np.radians(np.arange(0, 180, 5)); spread = [np.ptp(Q[:, 0] * np.cos(a) + Q[:, 1] * np.sin(a)) for a in A]; a = A[int(np.argmax(spread))]; e1 = u * math.cos(a) + w * math.sin(a); e2 = Nn.cross(e1); q1, q2 = Q[:, 0] * np.cos(a) + Q[:, 1] * np.sin(a), -Q[:, 0] * np.sin(a) + Q[:, 1] * np.cos(a)
    c = c + e1 * (np.percentile(q1, 2) + np.percentile(q1, 98)) / 2 + e2 * (np.percentile(q2, 2) + np.percentile(q2, 98)) / 2; R1, R2 = np.ptp(np.percentile(q1, [2, 98])) / 2, np.ptp(np.percentile(q2, [2, 98])) / 2; top = float(np.percentile(Q[:, 2], 99)); print('EYE', sd, c, round(R1, 3), round(R2, 3), 'dome', round(top, 3))
    rows = [[gl.verts.new(c + e1 * R1 * k * math.cos(t) + e2 * R2 * k * (math.sin(t) * (1 - .25 * abs(math.cos(t)))) + Nn * h) for t in (2 * math.pi * i / 14 for i in range(14))] for k, h in ((1.0, -.05), (1.0, top * .35), (.62, top + .014))]; fs = [gl.faces.new(rows[2]), gl.faces.new(rows[0][::-1])]
    for a_, b_ in ((0, 1), (1, 2)): fs += [gl.faces.new([rows[a_][i], rows[a_][(i + 1) % 14], rows[b_][(i + 1) % 14], rows[b_][i]]) for i in range(14)]
    bmesh.ops.recalc_face_normals(gl, faces=fs)
me = bpy.data.meshes.new('Head_Glow'); gl.to_mesh(me); g = bpy.data.objects.new('Head_Glow', me); S.collection.objects.link(g); gm = bpy.data.materials.new('gem2'); gm.use_nodes = True; next(n for n in gm.node_tree.nodes if n.type == 'BSDF_PRINCIPLED').inputs['Base Color'].default_value = (.27, .66, 1, 1); me.materials.append(gm); bm.free()
# low mesh
lo = hi.copy(); lo.data = hi.data.copy(); lo.name = 'Head'; S.collection.objects.link(lo); bpy.ops.object.select_all(action='DESELECT'); bpy.context.view_layer.objects.active = lo; lo.select_set(True)
for ratio in (60000, TRIS):
    d = lo.modifiers.new('d', 'DECIMATE'); d.ratio = ratio / sum(len(p.vertices) - 2 for p in lo.data.polygons); d.use_symmetry = True; d.symmetry_axis = 'X'; bpy.ops.object.modifier_apply(modifier='d')
bm = bmesh.new(); bm.from_mesh(lo.data); bmesh.ops.dissolve_degenerate(bm, dist=1e-4, edges=bm.edges[:]); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); print('LOW', len(bm.faces), 'open', sum(e.is_boundary for e in bm.edges), 'odd', sum(not e.is_manifold for e in bm.edges)); bm.to_mesh(lo.data); bm.free()
for a in list(lo.data.color_attributes): lo.data.color_attributes.remove(a)
for f in lo.data.polygons: f.use_smooth = True
lo.data.set_sharp_from_angle(angle=math.radians(62)); lo.data.uv_layers.new(name='paint'); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.002); bpy.ops.object.mode_set(mode='OBJECT')
lm = bpy.data.materials.new('headskin'); lm.use_nodes = True; lo.data.materials.clear(); lo.data.materials.append(lm); nt = lm.node_tree; bs = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); bs.inputs['Roughness'].default_value = .45
S.render.engine = 'CYCLES'; S.cycles.samples = 8; S.render.bake.use_selected_to_active = True; S.render.bake.cage_extrusion = .05; S.render.bake.max_ray_distance = .12; S.render.bake.margin = 8; hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo; g.hide_render = True; T = {}
for kind, cs, kw in (('DIFFUSE', 'sRGB', dict(pass_filter={'COLOR'})), ('NORMAL', 'Non-Color', {})):
    im = bpy.data.images.new('head_' + kind, 2048, 2048); im.colorspace_settings.name = cs; t = nt.nodes.new('ShaderNodeTexImage'); t.image = im; nt.nodes.active = t; bpy.ops.object.bake(type=kind, **kw); 
    if kind == 'DIFFUSE':  # same fir green as the body, so the face reads from far away
        px = np.empty(2048 * 2048 * 4, np.float32); im.pixels.foreach_get(px); px = px.reshape(-1, 4); r_, b_ = px[:, 0], px[:, 2]; k_ = np.clip((b_ - r_ - .04) / .12, 0, 1)[:, None] * (px[:, 2:3] < .75)
        px[:, :3] = np.clip(px[:, :3] * (1 - k_) + k_ * px[:, 2:3] * np.array([.30, 1.15, .68]), 0, 1); im.pixels.foreach_set(px.ravel()); im.update()
    im.filepath_raw = f'{HERE}/mesh/head_{kind}.png'; im.file_format = 'PNG'; im.save(); T[kind] = t
uv = nt.nodes.new('ShaderNodeUVMap'); uv.uv_map = 'paint'; [nt.links.new(uv.outputs[0], t.inputs[0]) for t in T.values()]; nt.links.new(T['DIFFUSE'].outputs[0], bs.inputs['Base Color']); nm = nt.nodes.new('ShaderNodeNormalMap'); nm.uv_map = 'paint'; nt.links.new(T['NORMAL'].outputs[0], nm.inputs['Color']); nt.links.new(nm.outputs[0], bs.inputs['Normal'])
g.hide_render = False; bpy.data.objects.remove(hi); [bpy.data.meshes.remove(m) for m in list(bpy.data.meshes) if not m.users]; bpy.ops.wm.save_as_mainfile(filepath=HERE + '/mesh/head_clean.blend')
