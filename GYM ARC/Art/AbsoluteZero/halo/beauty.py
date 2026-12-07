# 3/4 beauty render with the real materials + EEVEE bloom on navy, for the SHEET | RENDER compare (gate/beauty_34.png)
import bpy, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.use_bloom = True; sc.eevee.bloom_intensity = 0.06
sc.render.resolution_x = sc.render.resolution_y = 900
sc.world = bpy.data.worlds.new('W'); sc.world.use_nodes = True
sc.world.node_tree.nodes['Background'].inputs[0].default_value = (0.004, 0.012, 0.035, 1)
for o in sc.objects:
    if o.name.startswith('AZH_Chip'):
        i = int(o.name[-1]); a = math.radians(30 + i * 100); o.location = (1.9 * math.cos(a), -0.2, 1.9 * math.sin(a)); o.rotation_euler = (0.3 * i, 0.5, a)
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = 4.6
cam.location = (-6, -8, 2.5); 
import mathutils
d = mathutils.Vector((0, 0, 0)) - cam.location; cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
l = bpy.data.objects.new('L', bpy.data.lights.new('L', 'SUN')); sc.collection.objects.link(l); l.data.energy = 3; l.rotation_euler = (0.8, 0.2, -0.6)
sc.render.filepath = os.path.join(HERE, 'gate', 'beauty_34.png'); bpy.ops.render.render(write_still=True)
cam.location = (0, -10, 0); cam.rotation_euler = (math.radians(90), 0, 0)
sc.render.filepath = os.path.join(HERE, 'gate', 'beauty_front.png'); bpy.ops.render.render(write_still=True)
