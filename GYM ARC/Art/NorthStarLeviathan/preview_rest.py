# gate pictures of the wreath compass and the Santa fists: previews with vertex colour x part colour
import bpy, os, sys
from mathutils import Matrix
kind = sys.argv[sys.argv.index('--') + 1]
for o in list(bpy.context.scene.objects):
    if o.type != 'MESH': continue
    if 'Shard' in o.name or 'Sigil' in o.name or o.name == 'NSG_Ref': bpy.data.objects.remove(o); continue
    if o.data.color_attributes.get('Col'):
        nt = o.data.materials[0].node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); v = nt.nodes.new('ShaderNodeVertexColor'); v.layer_name = 'Col'; g = nt.nodes.new('ShaderNodeGamma'); g.inputs[1].default_value = 1.6; m = nt.nodes.new('ShaderNodeVectorMath'); m.operation = 'MULTIPLY'; nt.links.new(v.outputs[0], g.inputs[0]); nt.links.new(g.outputs[0], m.inputs[0]); m.inputs[1].default_value = b.inputs['Base Color'].default_value[:3]; nt.links.new(m.outputs[0], b.inputs['Base Color'])
    if kind == 'compass':
        o.matrix_world = Matrix.Rotation(3.14159, 4, 'Z') @ o.matrix_world
        if 'RingB' in o.name: o.matrix_world = Matrix.Rotation(.45, 4, 'Z') @ Matrix.Rotation(.3, 4, 'X') @ o.matrix_world
    else: o.matrix_world = Matrix.Rotation(1.5708, 4, 'Z') @ Matrix.Rotation(3.14159, 4, 'X') @ o.matrix_world
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('NorthStarLeviathan/mesh/_prev_%s.blend' % (sys.argv[-1])))
