"""blender -b -P chfront30_views.py: <piece>_front/back/side/threequarter.jpg next to each glb (for model_gate.py and for the eye); a face seen from behind is not drawn, as in Roblox"""
import bpy, json, math
from mathutils import Vector
R = 'D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/'; KIT = R + 'imports/sync/landmarks/chfront30/'; INFO = json.load(open(R + 'build/famous30/chfront/pieces.json'))
for name, i in INFO.items():
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=KIT + name + '.glb'); sc = bpy.context.scene; o = [q for q in sc.objects if q.type == 'MESH'][0]
    m = bpy.data.materials.new('m'); m.use_nodes = True; m.blend_method = 'CLIP'; m.alpha_threshold = .4; m.use_backface_culling = True; N, L = m.node_tree.nodes, m.node_tree.links; b = [q for q in N if q.type == 'BSDF_PRINCIPLED'][0]; t = N.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(KIT + 'tex/' + i['picture'])
    L.new(t.outputs[0], b.inputs['Base Color']); L.new(t.outputs[1], b.inputs['Alpha']); b.inputs['Roughness'].default_value = .8; o.data.materials.clear(); o.data.materials.append(m)
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.35, .45, .6, 1); s = bpy.data.lights.new('s', 'SUN'); s.energy = 3; so = bpy.data.objects.new('s', s); so.rotation_euler = (.8, 0, .6); sc.collection.objects.link(so)
    c = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', c); sc.collection.objects.link(co); sc.camera = co; c.type = 'ORTHO'; c.ortho_scale = max(i['size']) * 1.12; mid = Vector((0, 0, i['size'][1] / 2))
    sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x = sc.render.resolution_y = 700; sc.render.image_settings.file_format = 'JPEG'
    for v, (a, e) in dict(front=(0, 3), back=(180, 3), side=(90, 3), threequarter=(35, 25)).items():
        a, e = math.radians(a), math.radians(e); d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e))); co.location = mid + d * 60; co.rotation_euler = d.to_track_quat('Z', 'Y').to_euler(); sc.render.filepath = KIT + name + '_' + v + '.jpg'; bpy.ops.render.render(write_still=True)
