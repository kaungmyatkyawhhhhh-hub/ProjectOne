"""blender -b -P chfront30_shot.py -- <out.jpg> <photo cam json>     the kit in front of our City Hall, seen by the camera of photo 21
or   ... -- <out.jpg> <cam json> row                      the pieces in a line on their own (close look)"""
import sys, os, json, math
ARG = sys.argv[sys.argv.index('--') + 1:]; R = 'D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/'; KIT = R + 'imports/sync/landmarks/chfront30/'
sys.argv = sys.argv[:sys.argv.index('--') + 1] + ARG[:2]
exec(open(R + 'build/famous30/cityhall/work/render.py').read().split("sc.render.engine =")[0])
row = len(ARG) > 2 and ARG[2] == 'row'; LIB = {}


def mat(name, clear):
    m = bpy.data.materials.new(name); m.use_nodes = True; N, L = m.node_tree.nodes, m.node_tree.links; b = [q for q in N if q.type == 'BSDF_PRINCIPLED'][0]; t = N.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(KIT + 'tex/' + name + '.png')
    L.new(t.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .75; b.inputs['Specular'].default_value = .25; geo = N.new('ShaderNodeNewGeometry'); f = N.new('ShaderNodeMath'); f.operation = 'SUBTRACT'; f.inputs[0].default_value = 1; f.use_clamp = True
    x = N.new('ShaderNodeMath'); x.operation = 'MULTIPLY'; L.new(geo.outputs['Backfacing'], f.inputs[1]); L.new(t.outputs[1], x.inputs[0]); L.new(f.outputs[0], x.inputs[1]); L.new(x.outputs[0], b.inputs['Alpha']); return m   # the back of a face is not drawn, as in Roblox


MT = dict(plants=mat('plants', 1), iron=mat('iron', 1)); INFO = json.load(open(R + 'build/famous30/chfront/pieces.json'))
def put(name, u, v, y, turn=0., s=(1, 1, 1)):
    if name not in LIB:
        old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=KIT + name + '.glb'); o = [q for q in bpy.data.objects if q not in old and q.type == 'MESH'][0]; me = o.data; T = o.matrix_world.copy()
        me.calc_normals_split(); ns = [Vector((-l.normal.x, -l.normal.y, l.normal.z)) for l in me.loops]
        for w in me.vertices: q = T @ w.co; w.co = (-q.x, -q.y, q.z)
        me.normals_split_custom_set(ns); me.use_auto_smooth = True; me.materials.clear(); me.materials.append(MT[INFO[name]['picture'][:-4]]); LIB[name] = me
        for q in [q for q in bpy.data.objects if q not in old]: bpy.data.objects.remove(q)
    o = add(name, LIB[name], (u, -v, y), (0, 0, math.radians(turn))); o.scale = (s[0], s[2], s[1]); return o


import numpy as np
sys.path.insert(0, R + 'build/famous30/cityhall/work')
def on(x, y, vv):                                        # the point under a photo pixel in the plane v = vv
    c = cam['c']; d = np.array(Mx) @ np.array([(x - c[7]) / c[6], -(y - c[8]) / c[6], -1.]); return np.array(c[:3]) + d * (vv - c[2]) / d[2]
def plane(v0, v1, y, col, n='p'):
    q = bpy.data.meshes.new(n); q.from_pydata([(-400, -v1, y), (400, -v1, y), (400, -v0, y), (-400, -v0, y)], [], [(0, 1, 2, 3)]); o = add(n, q); mm = bpy.data.materials.new(n); mm.use_nodes = True; [z for z in mm.node_tree.nodes if z.type == 'BSDF_PRINCIPLED'][0].inputs['Base Color'].default_value = (*[(z / 255) ** 2.2 for z in col], 1); q.materials.append(mm)


exec(open(R + 'tools/yangon/city/chfront30_places.py').read())
sc.render.engine = 'CYCLES'; sc.cycles.samples = 48; sc.cycles.use_denoising = False; sc.cycles.max_bounces = 3; sc.cycles.transparent_max_bounces = 32; sc.cycles.device = 'CPU'; sc.render.threads_mode = 'FIXED'; sc.render.threads = 6
sc.view_settings.view_transform = 'Standard'; sc.view_settings.exposure = cam.get('exp', -.25); sc.render.image_settings.file_format = 'JPEG'; sc.render.image_settings.quality = 93; sc.render.filepath = ARG[0]; bpy.ops.render.render(write_still=True)
