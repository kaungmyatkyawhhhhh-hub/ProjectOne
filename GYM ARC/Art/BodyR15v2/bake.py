# blender -b --python bake.py -- partsdir : tangent normal maps per part (lo/mid/hi = stages 0.6/1.0/1.4) from <Part>_hi_<g>.obj onto <Part>_g<g>.obj
import bpy, sys, os
D = sys.argv[sys.argv.index('--') + 1]
parts = sorted({f[:-9] for f in os.listdir(D) if f.endswith('_topo.obj')})
def imp(p):
    bpy.ops.wm.obj_import(filepath=os.path.join(D, p), forward_axis='Y', up_axis='Z'); o = bpy.context.selected_objects[0]
    for f in o.data.polygons: f.use_smooth = True
    return o
for part in parts:
    for G, tag in (('0.6', 'lo'), ('1.0', 'mid'), ('1.4', 'hi')):
        bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = 4
        hi = imp(f'{part}_hi_{G}.obj')
        bpy.ops.object.select_all(action='DESELECT'); hi.select_set(True); bpy.context.view_layer.objects.active = hi
        bpy.ops.mesh.separate(type='LOOSE'); bits = sorted(bpy.context.selected_objects, key=lambda o: len(o.data.vertices))
        for o in bits[:-1]: bpy.data.objects.remove(o)     # inner bubbles -> black specks in the bake
        hi = bits[-1]; lo = imp(f'{part}_g{G}.obj')
        img = bpy.data.images.new('n', 512, 512); img.colorspace_settings.name = 'Non-Color'
        mat = bpy.data.materials.new('m'); mat.use_nodes = True; t = mat.node_tree.nodes.new('ShaderNodeTexImage'); t.image = img
        mat.node_tree.nodes.active = t; lo.data.materials.append(mat)
        bpy.ops.object.select_all(action='DESELECT'); hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
        bpy.ops.object.bake(type='NORMAL', use_selected_to_active=True, cage_extrusion=.04, max_ray_distance=.08, margin=4)
        img.filepath_raw = os.path.join(D, f'{part}_n_{tag}.png'); img.file_format = 'PNG'; img.save(); print('BAKED', part, tag)
