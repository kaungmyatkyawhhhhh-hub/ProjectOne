"""blender -b --factory-startup --python icon.py -- <gun>: the weapon-bar picture, 512, see-through, same camera as ../ladder/run.py icon()."""
import sys, os, math
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); R = os.path.abspath(os.path.join(D, '..', '..', '..'))
import bpy, shots
from mathutils import Vector as V
name = sys.argv[-1]; OUT = os.path.join(R, 'build', 'guns28', name); sc = bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, name + '.glb')); G = [o for o in bpy.data.objects if o.type == 'MESH']; shots.gpu(sc, 160); sc.render.film_transparent = True; sc.view_settings.view_transform = 'Filmic'; sc.view_settings.look = 'High Contrast'; sc.view_settings.exposure = .75
B = lambda x, y, z: V((x, -z, y)); shots.world((.75, .82, .92), .75); c = shots.camera(B(3.6, 1.0, -1.6), (0, 0, 0)); c.rotation_euler.rotate_axis('Z', math.radians(-10)); X = c.rotation_euler.to_matrix(); I = X.inverted()
P = [I @ (o.matrix_world @ v.co) for o in G for v in o.data.vertices]; lo = [min(p[k] for p in P) for k in range(3)]; hi = [max(p[k] for p in P) for k in range(3)]; m = X @ V([(a + b) / 2 for a, b in zip(lo, hi)]); w = max(hi[0] - lo[0], hi[1] - lo[1]); c.location = m + X @ V((0, 0, 12)); c.data.type = 'ORTHO'; c.data.ortho_scale = w / .94; s = w / 2.4
for at, size, e, col in (((3, 4, -2), 1.6, 330, (1, 1, 1)), ((4, .2, 3), 1.6, 190, (1, .84, .64)), ((2, -3, -2), 2.4, 120, (.65, .82, 1)), ((-3, 4, 1), 2, 330, (.88, .94, 1)), ((4, 1.2, -.5), .5, 60, (1, 1, 1))): shots.area(m + B(*at) * s, m, size * s, e * s * s, col)
sc.render.image_settings.color_mode = 'RGBA'; shots.shoot(os.path.join(OUT, 'icon_%s.png' % name), 512, 512)
