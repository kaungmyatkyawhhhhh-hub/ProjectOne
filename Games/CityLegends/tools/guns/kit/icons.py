"""The gun pictures for the GUN CRATE screen: blender -b --factory-startup --python tools/guns/kit/icons.py   -> icon_kite.png, icon_monsoon.png (512, see-through)"""
import sys, os
D = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [D, os.path.join(D, '..', '..', 'crime_kit')]
import bpy, math, build_guns as K, preview
from mathutils import Vector as V
for w in ('kite', 'monsoon'):
    P = K.build(w); sc = preview.load(P, K); sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 64; sc.view_settings.view_transform = 'Standard'; sc.render.film_transparent = True
    wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; bg = next(n for n in wd.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.7, .73, .8, 1); bg.inputs[1].default_value = .7
    preview.area((3, 5, -4), (0, 0, -.8), 2.5, 300); preview.area((4, .5, 3), (0, 0, 0), 2, 150, (1, .82, .6)); preview.area((3, -3, -2), (0, 0, -1), 3, 90, (.6, .8, 1))
    pts = [p for t in P[0].T for p in t[0]]; c = [(min(p[k] for p in pts) + max(p[k] for p in pts)) / 2 for k in range(3)]; e = V((3.6, 1.0, -1.6)).normalized() * 9
    cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; B = preview.B
    co.location = B((c[0] + e.x, c[1] + e.y, c[2] + e.z)); co.rotation_euler = (B(c) - co.location).to_track_quat('-Z', 'Y').to_euler(); co.rotation_euler.rotate_axis('Z', math.radians(-10)); cam.type = 'ORTHO'; cam.ortho_scale = 2.0 if w == 'kite' else 2.62
    sc.render.resolution_x = sc.render.resolution_y = 512; sc.render.image_settings.color_mode = 'RGBA'; sc.render.filepath = os.path.join(D, 'icon_%s.png' % w); bpy.ops.render.render(write_still=True)
