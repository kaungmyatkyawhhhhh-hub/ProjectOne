# after build_v5.py: whiter fur in the baked colour, then both hands exported again (L = mirror across x, like v4)
import bpy, os, numpy as np
from mathutils import Matrix
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mesh'); bpy.ops.wm.open_mainfile(filepath=OUT + '/gauntlet_v5_R.blend')
for i in bpy.data.images:  # empty parts of the colour sheets: pine green, not black (fresh eyes, 23 Dec: ragged red on black or on red reads as blood)
    if '_color' in i.name:
        p = np.empty(len(i.pixels), np.float32); i.pixels.foreach_get(p); p = p.reshape(-1, 4); e = p[:, :3].max(1) == 0; print('EMPTY', i.name, round(float(e.mean()), 3)); p[e, :3] = (.07, .36, .22); i.pixels.foreach_set(p.ravel()); i.update()
im = next(i for i in bpy.data.images if i.name.startswith('NSG_Cuff_color')); px = np.empty(len(im.pixels), np.float32); im.pixels.foreach_get(px); px = px.reshape(-1, 4); c = px[:, :3]; mx, mn = c.max(1), c.min(1)
fur = (mn > .12) & ((mx - mn) < .16 * mx + .03); print('FUR share', fur.mean(), 'mean before', c[fur].mean()); c[fur] = np.clip(c[fur], 0, 1) ** .55; print('after', c[fur].mean())
px[:, :3] = c; im.pixels.foreach_set(px.ravel()); im.update(); im.filepath_raw = OUT + '/v5_NSG_Cuff_color_final.png'; im.file_format = 'PNG'; im.save()
def edit(name, f):
    i = next(i for i in bpy.data.images if i.name.startswith(name)); p = np.empty(len(i.pixels), np.float32); i.pixels.foreach_get(p); p = p.reshape(-1, 4); p[:, :3] = np.clip(f(p[:, :3]), 0, 1); i.pixels.foreach_set(p.ravel()); i.update(); i.filepath_raw = f'{OUT}/v5_{name}_final.png'; i.file_format = 'PNG'; i.save()
# blind look, 23 Dec: "pale pink fingertips" = the red shone like metal. Painted armour: only the gold stays metal, the red is livelier
edit('NSG_Shell_metal', lambda c: np.where(c > .6, c, c * .12)); edit('NSG_Shell_rough', lambda c: np.where((c > .30) & (c < .40), c + .12, c))
edit('NSG_Shell_color', lambda c: np.where((c[:, :1] > 2.2 * c[:, 1:2]) & (c[:, :1] > 2.2 * c[:, 2:3]), c * [1.16, 1.0, 1.0], c))
def out(side): bpy.ops.export_scene.gltf(filepath=f'{OUT}/NSGauntlet{side}_v5.glb', export_format='GLB', export_apply=True, export_yup=True)
out('R')
for o in bpy.context.scene.objects: o.data.transform(Matrix.Scale(-1, 4, (1, 0, 0))); o.location.x *= -1; o.data.flip_normals()
bpy.ops.wm.save_as_mainfile(filepath=OUT + '/gauntlet_v5_L.blend'); out('L')
