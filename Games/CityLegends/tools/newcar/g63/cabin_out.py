"""blender -b build/new4/bentz_g63/body.blend -P cabin_out.py : only the first model's inside pieces, for whoever builds the inside later"""
import bpy, os
ROOT = os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/../../..')
for o in list(bpy.data.objects):
    if not o.name.startswith('Body_Cabin'): bpy.data.objects.remove(o)
    else: o.location.x += .010
bpy.ops.outliner.orphans_purge(do_recursive=True); print('CABIN', [(o.name, len(o.data.polygons)) for o in bpy.data.objects if o.type == 'MESH'][:20])
bpy.ops.wm.save_as_mainfile(filepath=ROOT+'/imports/new_cars/bentz_g63_cabin.blend', compress=True)
