# blender -b -P dec54.py : dense.npz -> lo.npz, edges follow the creases (quadric collapse); the torso is reduced as one half and mirrored later
import bpy, bmesh, os, json, numpy as np
H = os.path.dirname(os.path.abspath(__file__)); D = np.load(f'{H}/dense.npz'); T = dict(UpperTorso=1860, UpperArm=1070, LowerArm=760, UpperLeg=700, LowerLeg=640); O = {}; T.update(json.loads(os.environ.get('CNT', '{}'))); ONLY = os.environ.get('ONLY', '').split(',') if os.environ.get('ONLY') else list(T); O.update(dict(np.load(f'{H}/lo.npz')) if os.environ.get('ONLY') else {})
for n, t in T.items():
    if n not in ONLY: continue
    bpy.ops.wm.read_factory_settings(use_empty=True); V, F = D[n + '_v'], D[n + '_f']; me = bpy.data.meshes.new(n); me.vertices.add(len(V)); me.vertices.foreach_set('co', V.ravel()); me.loops.add(F.size); me.loops.foreach_set('vertex_index', F.ravel()); me.polygons.add(len(F)); me.polygons.foreach_set('loop_start', np.arange(0, F.size, 3)); me.update(); me.validate(); o = bpy.data.objects.new(n, me); bpy.context.collection.objects.link(o); bpy.context.view_layer.objects.active = o
    b = bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5)
    if n == 'UpperTorso': bmesh.ops.bisect_plane(b, geom=b.verts[:] + b.edges[:] + b.faces[:], dist=1e-5, plane_co=(0, 0, 0), plane_no=(1, 0, 0), clear_inner=True)
    b.to_mesh(me); b.free(); vg = o.vertex_groups.new(name='k'); vg.add(range(len(me.vertices)), 1.0, 'REPLACE')
    if n == 'UpperTorso': vg.add([v.index for v in me.vertices if v.co.y < 4.25 and v.co.z > -.2], .42, 'REPLACE')      # small belly rolls keep more triangles
    if n in ('LowerArm', 'UpperArm'): vg.add([v.index for v in me.vertices if (v.co.y > 3.78 if n == 'LowerArm' else v.co.y < 4.16)], .75, 'REPLACE')      # the two arm pieces cross here: more triangles, so the edge is one clean curve
    m = o.modifiers.new('d', 'DECIMATE'); m.ratio = t / len(me.polygons); m.vertex_group = 'k'; m.vertex_group_factor = 1.0; bpy.ops.object.modifier_apply(modifier='d'); m = o.modifiers.new('t', 'TRIANGULATE'); bpy.ops.object.modifier_apply(modifier='t'); me = o.data
    v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', v); f = np.empty(len(me.loops), np.int32); me.loops.foreach_get('vertex_index', f); O[n + '_v'], O[n + '_f'] = v.reshape(-1, 3), f.reshape(-1, 3); print('DEC', n, len(F), len(f) // 3)
np.savez(f'{H}/lo.npz', **O)
