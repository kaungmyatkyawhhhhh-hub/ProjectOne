# blender -b --factory-startup -P views_v3.py -- <item>...: re-opens the exported file, checks every piece (closed, faces outward) and draws front, back, side, three-quarter
import bpy, bmesh, sys, os, math
from mathutils import Vector as V
H = os.path.dirname(os.path.abspath(__file__))
for item in sys.argv[sys.argv.index('--') + 1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'{H}/{item}.glb'); sc = bpy.context.scene; bad = []
    for o in [o for o in sc.objects if o.type == 'MESH']:
        bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); e = sum(not x.is_manifold for x in bm.edges); vol = bm.calc_volume(signed=True); bm.free()
        if e or vol <= 0: bad.append((o.name, e, round(vol, 5)))
        for m in o.data.materials: # the corner colours times the colour, as Roblox does
            nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); s = b.inputs['Base Color']; src = s.links[0].from_socket if s.links else None
            if not o.data.color_attributes or any(n.type in ('VERTEX_COLOR', 'ATTRIBUTE') for n in nt.nodes): continue
            c = nt.nodes.new('ShaderNodeVertexColor'); c.layer_name = o.data.color_attributes[0].name; x = nt.nodes.new('ShaderNodeVectorMath'); x.operation = 'MULTIPLY'; nt.links.new(c.outputs[0], x.inputs[0])
            if src: nt.links.new(src, x.inputs[1])
            else: x.inputs[1].default_value = s.default_value[:3]
            nt.links.new(x.outputs[0], s); b.inputs['Roughness'].default_value = .4
    print('CHECK', item, 'closed and outward' if not bad else bad)
    def lamp(loc, e, size):
        l = bpy.data.lights.new('l', 'AREA'); l.energy = e; l.size = size; o = bpy.data.objects.new('l', l); sc.collection.objects.link(o); o.location = loc; o.rotation_euler = (V((0, 0, .5)) - V(loc)).to_track_quat('-Z', 'Y').to_euler()
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.30, .32, .36, 1)
    cam = bpy.data.cameras.new('c'); c = bpy.data.objects.new('c', cam); sc.collection.objects.link(c); sc.camera = c; cam.lens = 85
    r = sc.render; r.engine = 'CYCLES'; sc.cycles.samples = 24; sc.cycles.use_denoising = True; r.resolution_x = r.resolution_y = 512; sc.view_settings.view_transform = 'Standard'
    p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'OPTIX'; p.get_devices(); [setattr(x, 'use', x.type != 'CPU') for x in p.devices]; sc.cycles.device = 'GPU'
    rig = []
    for n, a, z in (('front', 0, .62), ('_back', 180, .62), ('side', 90, .62), ('three_quarter', 35, 1.5)):
        for o in rig: bpy.data.objects.remove(o)
        rig = []; t = math.radians(a - 90); d = lambda deg: (math.cos(t + math.radians(deg)), math.sin(t + math.radians(deg)))
        k0 = set(sc.objects); lamp((3 * d(-45)[0], 3 * d(-45)[1], 3), 120, 1.6); lamp((3 * d(60)[0], 3 * d(60)[1], 2), 45, 2); lamp((3 * d(180)[0], 3 * d(180)[1], 3), 90, 2); rig = [o for o in sc.objects if o not in k0]
        c.location = (4 * math.cos(t), 4 * math.sin(t), z); c.rotation_euler = (V((0, 0, .53)) - c.location).to_track_quat('-Z', 'Y').to_euler(); r.filepath = f'{H}/{item}_{n.strip("_")}.png'; bpy.ops.render.render(write_still=True)
