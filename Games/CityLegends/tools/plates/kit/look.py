"""pictures of the plate for the gate: blender -b --factory-startup --python tools/plates/kit/look.py"""
import bpy, math, os
from mathutils import Vector as V
D = os.path.dirname(os.path.abspath(__file__))
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
bpy.ops.import_scene.gltf(filepath=D + '/out/PlateKit.glb')
mat = bpy.data.materials.new('m'); mat.use_nodes = True; nt = mat.node_tree
b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); a = nt.nodes.new('ShaderNodeVertexColor')
g = nt.nodes.new('ShaderNodeGamma'); g.inputs[1].default_value = 2.2
for o in bpy.data.objects:
    if o.type == 'MESH':
        a.layer_name = o.data.color_attributes[0].name; o.data.materials.clear(); o.data.materials.append(mat)
nt.links.new(a.outputs[0], g.inputs[0]); nt.links.new(g.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .28
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND').inputs[0].default_value = (.45, .47, .5, 1)
for loc, e in (((.5, -.9, .9), 14), ((-.8, -.6, .5), 6)):
    l = bpy.data.lights.new('l', 'AREA'); l.energy = e; l.size = .25; o = bpy.data.objects.new('l', l); sc.collection.objects.link(o); o.location = loc
    o.rotation_euler = (V((0, 0, -.1)) - V(loc)).to_track_quat('-Z', 'Y').to_euler()
c = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', c); sc.collection.objects.link(co); sc.camera = co; c.clip_start = .01
for n, eye, at, fov, size in (('front', (0, -.95, -.1), (0, 0, -.1), 26, (1100, 1040)), ('side', (.7, -.12, 0), (.1, .02, 0), 20, (900, 500)), ('threequarter', (.42, -.40, .12), (.02, 0, -.01), 34, (1200, 700)), ('back', (-.4, .6, .2), (0, 0, -.1), 36, (900, 700))):
    co.location = eye; co.rotation_euler = (V(at) - V(eye)).to_track_quat('-Z', 'Y').to_euler(); c.angle = math.radians(fov); sc.render.resolution_x, sc.render.resolution_y = size
    sc.render.filepath = f'{D}/out/PlateKit_{n}.png'; bpy.ops.render.render(write_still=True)
