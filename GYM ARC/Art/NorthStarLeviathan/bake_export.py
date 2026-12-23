# Bakes colour x soft shade, normals and roughness of the assembled Leviathan into one atlas and exports mesh/PolarisLeviathan.glb.
# blender -b mesh/leviathan_src.blend --python bake_export.py [-- SIZE]
import bpy, os, sys, json, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); S = bpy.context.scene; N = int(sys.argv[sys.argv.index('--') + 1]) if '--' in sys.argv else 2048
solid = [o for o in S.objects if o.type == 'MESH' and not o.name.endswith('_Glow')]; glow = [o for o in S.objects if o.type == 'MESH' and o.name.endswith('_Glow')]
for o in glow: o.hide_render = True
bpy.ops.object.select_all(action='DESELECT')
for o in solid:
    for a in [o.data.uv_layers.get('atlas') or o.data.uv_layers.new(name='atlas')]: o.data.uv_layers.active = a; a.active_render = True
    o.select_set(True)
bpy.context.view_layer.objects.active = solid[0]
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.0015, area_weight=.2)
bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(margin=.0015, rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
S.render.engine = 'CYCLES'; S.cycles.samples = 48; S.render.bake.margin = 6; S.world = S.world or bpy.data.worlds.new('w')
def bake(kind, colour, **kw):
    im = bpy.data.images.new(kind, N, N, alpha=False, float_buffer=False); im.colorspace_settings.name = 'sRGB' if colour else 'Non-Color'; nodes = []
    for o in solid:
        for m in o.data.materials:
            nt = m.node_tree; t = nt.nodes.get('BAKE') or nt.nodes.new('ShaderNodeTexImage'); t.name = 'BAKE'; t.image = im; nt.nodes.active = t; t.select = True
    bpy.ops.object.bake(type=kind, use_clear=True, **kw); a = np.empty(N * N * 4, np.float32); im.pixels.foreach_get(a); return a.reshape(N, N, 4)[..., :3]
def bake_alone():  # every piece by itself: a tucked ball end must not come out black, it shows when the body bends
    im = bpy.data.images.new('AOX', N, N, alpha=False); im.colorspace_settings.name = 'Non-Color'
    for o in solid:
        for m in o.data.materials: t = m.node_tree.nodes['BAKE']; t.image = im; m.node_tree.nodes.active = t
    for k, o in enumerate(solid):
        for q in solid: q.hide_render = q is not o; q.select_set(q is o)
        bpy.context.view_layer.objects.active = o; bpy.ops.object.bake(type='AO', use_clear=k == 0)
    for q in solid: q.hide_render = False; q.select_set(True)
    a = np.empty(N * N * 4, np.float32); im.pixels.foreach_get(a); return a.reshape(N, N, 4)[..., :3]
col = bake('DIFFUSE', True, pass_filter={'COLOR'}); S.world.light_settings.distance = .55; ao = bake_alone()[..., :1]; nor = bake('NORMAL', False); rough = bake('ROUGHNESS', False)
ao = np.clip(ao * 1.12, 0, 1); tint = np.array([.42, .36, .46]); col = col * (ao + (1 - ao) * tint)  # shadow tinted, never black
def save(a, name, n):
    im = bpy.data.images.new(name, N, N, alpha=False); im.colorspace_settings.name = 'Non-Color'; q = np.ones((N, N, 4), np.float32); q[..., :3] = a; im.pixels.foreach_set(q.ravel()); im.scale(n, n); im.filepath_raw = f'{HERE}/mesh/{name}.png'; im.file_format = 'PNG'; im.save(); return im
out = min(N, 1024); ci = save(col, 'leviathan_color', out); ni = save(nor, 'leviathan_normal', out); mr = np.zeros_like(rough); mr[..., 1] = rough[..., 0]; ri = save(mr, 'leviathan_rough', out); ci.colorspace_settings.name = 'sRGB'
m = bpy.data.materials.new('Leviathan'); m.use_nodes = True; nt = m.node_tree; bs = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
def tex(im): t = nt.nodes.new('ShaderNodeTexImage'); t.image = im; return t.outputs[0]
nt.links.new(tex(ci), bs.inputs['Base Color']); nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(tex(ni), nm.inputs['Color']); nt.links.new(nm.outputs[0], bs.inputs['Normal'])
sp = nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(tex(ri), sp.inputs[0]); nt.links.new(sp.outputs[1], bs.inputs['Roughness'])
for o in solid:
    p = o.data.uv_layers.get('paint')
    if p: o.data.uv_layers.remove(p)
    o.data.materials.clear(); o.data.materials.append(m)
    for f in o.data.polygons: f.material_index = 0
g = bpy.data.materials.new('GemGlow'); g.use_nodes = True; b2 = next(n for n in g.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b2.inputs['Base Color'].default_value = (.27, .66, 1, 1); b2.inputs['Emission Color'].default_value = (.27, .66, 1, 1); b2.inputs['Emission Strength'].default_value = 1
HUES = dict(Head=(.27, .66, 1), Tail=(1, .80, .36)); BULB = [(1, .10, .08), (1, .66, .16), (.42, .80, 1)]  # ice eyes, warm star, red / gold / ice lights
for o in glow:
    k = o.name.replace('_Glow', ''); h = (*(HUES.get(k) or BULB[int(k[3:]) % 3]), 1); g = g.copy(); g.name = 'GemGlow_' + k; b2 = next(n for n in g.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b2.inputs['Base Color'].default_value = h; b2.inputs['Emission Color'].default_value = h
    o.hide_render = False; o.data.materials.clear(); o.data.materials.append(g)
    for f in o.data.polygons: f.material_index = 0
bpy.ops.object.select_all(action='DESELECT')
for o in solid + glow: o.select_set(True); o.data.name = o.name
bpy.ops.export_scene.gltf(filepath=HERE + '/mesh/PolarisLeviathan.glb', use_selection=True, export_apply=True, export_yup=True, export_image_format='AUTO')
bpy.ops.wm.save_as_mainfile(filepath=HERE + '/mesh/leviathan_baked.blend'); print('EXPORTED', sum(len(p.vertices) - 2 for o in solid + glow for p in o.data.polygons))
