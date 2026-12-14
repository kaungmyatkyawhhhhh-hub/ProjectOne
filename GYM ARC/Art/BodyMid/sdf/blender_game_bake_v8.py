# Run inside Blender (exec) after blender_load_v8.py; BASE must be set. Makes V8_body_game (~22k tris, smart UV)
# + V8_briefs_game (~2k), bakes the high-res vertex paint (DIFFUSE colour) and normals to 2048 textures.
import bpy, os
D = os.path.join(BASE, 'sdf')
sc = bpy.data.scenes['GYMARC_Body']; vl = bpy.context.view_layer
for nm in ('V8_body_game', 'V8_briefs_game'):
    if nm in bpy.data.objects: bpy.data.objects.remove(bpy.data.objects[nm])


def game_copy(src, name, tris):
    ob = src.copy(); ob.data = src.data.copy(); ob.name = name; sc.collection.objects.link(ob)
    m = ob.modifiers.new('dec', 'DECIMATE'); m.ratio = tris / len(src.data.polygons)
    bpy.ops.object.select_all(action='DESELECT'); vl.objects.active = ob; ob.select_set(True)
    bpy.ops.object.modifier_apply(modifier='dec')
    return ob


body = bpy.data.objects['V8_body']; brief = bpy.data.objects['V8_briefs']
g = game_copy(body, 'V8_body_game', 22000)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
gb = game_copy(brief, 'V8_briefs_game', 2000)
imgs = {}
for kind in ('color', 'normal'):
    nm = f'v8_giant_{kind}'
    if nm in bpy.data.images: bpy.data.images.remove(bpy.data.images[nm])
    im = bpy.data.images.new(nm, 2048, 2048, alpha=False, float_buffer=False)
    if kind == 'normal': im.colorspace_settings.name = 'Non-Color'
    imgs[kind] = im
mat = bpy.data.materials.get('GA_SkinBaked_v8') or bpy.data.materials.new('GA_SkinBaked_v8')
mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear()
out = nt.nodes.new('ShaderNodeOutputMaterial'); bs = nt.nodes.new('ShaderNodeBsdfPrincipled')
bs.inputs['Roughness'].default_value = .55; nt.links.new(bs.outputs[0], out.inputs[0])
tc = nt.nodes.new('ShaderNodeTexImage'); tc.image = imgs['color']
tn = nt.nodes.new('ShaderNodeTexImage'); tn.image = imgs['normal']
nm_node = nt.nodes.new('ShaderNodeNormalMap')
g.data.materials.clear(); g.data.materials.append(mat)
try: sc.render.engine = 'CYCLES'
except TypeError: pass
sc.cycles.samples = 4
bk = sc.render.bake; bk.use_selected_to_active = True; bk.cage_extrusion = 0.06; bk.max_ray_distance = 0.15; bk.margin = 6
bpy.ops.object.select_all(action='DESELECT'); body.select_set(True); g.select_set(True); vl.objects.active = g
for kind, typ in (('color', 'DIFFUSE'), ('normal', 'NORMAL')):
    for n in nt.nodes: n.select = False
    node = tc if kind == 'color' else tn; node.select = True; nt.nodes.active = node
    if typ == 'DIFFUSE':
        bk.use_pass_direct = False; bk.use_pass_indirect = False; bk.use_pass_color = True
    bpy.ops.object.bake(type=typ)
    imgs[kind].filepath_raw = os.path.join(D, f'v8_giant_{kind}.png'); imgs[kind].file_format = 'PNG'; imgs[kind].save()
nt.links.new(tc.outputs['Color'], bs.inputs['Base Color'])
nt.links.new(tn.outputs['Color'], nm_node.inputs['Color']); nt.links.new(nm_node.outputs['Normal'], bs.inputs['Normal'])
for o in (g, gb): o.location.x = 13
print('game', len(g.data.polygons), len(gb.data.polygons))
