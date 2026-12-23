import bpy, numpy as np, os
bpy.ops.wm.open_mainfile(filepath=os.path.abspath('mesh/head_raw.blend')); o = next(o for o in bpy.context.scene.objects if o.type == 'MESH'); D = np.load('mesh/head_paint.npz'); n = len(o.data.vertices); print('VERTS', n, len(D['V']))
co = np.empty(n * 3); o.data.vertices.foreach_get('co', co); co = co.reshape(-1, 3); W = np.stack([D['V'][:, 0], -D['V'][:, 2], D['V'][:, 1]], 1); print('ORDER', np.abs(co - W).max())
C = np.where(D['C'] <= .04045, D['C'] / 12.92, ((D['C'] + .055) / 1.055) ** 2.4); a = o.data.color_attributes.new('paint', 'FLOAT_COLOR', 'POINT'); q = np.ones((n, 4), np.float32); q[:, :3] = C; a.data.foreach_set('color', q.ravel())
e = o.data.attributes.new('eye', 'FLOAT', 'POINT'); e.data.foreach_set('value', D['eye'].astype(np.float32)); m = o.data.materials[0]; nt = m.node_tree; t = nt.nodes.new('ShaderNodeVertexColor'); t.layer_name = 'paint'; b = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED'); nt.links.new(t.outputs[0], b.inputs['Base Color'])
from mathutils import Matrix; o.data.transform(Matrix.Rotation(np.pi / 2, 4, 'Z')); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('mesh/head_painted.blend'))
