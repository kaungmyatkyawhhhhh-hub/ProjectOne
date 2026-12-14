# Run inside Blender (exec): BASE, STAGES must be set. Per stage: load the high-res body (vertex paint), make the game
# copy (8k tris at GS0 -> 22k at GS25, briefs 1k -> 2k), smart UV, bake DIFFUSE colour + NORMAL (1024 early, 2048
# from GS13), save sdf/stages/gsXX_{color,normal}.png, keep game meshes in collection "StagesGame" (high-res removed).
import bpy, numpy as np, os, json
D = os.path.join(BASE, 'sdf', 'stages')
sc = bpy.data.scenes['GYMARC_Body']; vl = bpy.context.view_layer
gcol = bpy.data.collections.get('StagesGame') or bpy.data.collections.new('StagesGame')
if gcol.name not in sc.collection.children: sc.collection.children.link(gcol)
try: sc.render.engine = 'CYCLES'
except TypeError: pass
sc.cycles.samples = 4
bk = sc.render.bake; bk.use_selected_to_active = True; bk.margin = 6
bk.use_pass_direct = False; bk.use_pass_indirect = False; bk.use_pass_color = True


def load(path, name):
    V, Fc = [], []
    for ln in open(path):
        if ln[0] == 'v': V.append(tuple(map(float, ln.split()[1:])))
        elif ln[0] == 'f': Fc.append(tuple(int(t) - 1 for t in ln.split()[1:]))
    me = bpy.data.meshes.new(name); me.from_pydata(V, [], Fc); me.update(); me.shade_smooth()
    ob = bpy.data.objects.new(name, me); gcol.objects.link(ob); return ob


def decimate(ob, tris):
    m = ob.modifiers.new('dec', 'DECIMATE'); m.ratio = min(1, tris / len(ob.data.polygons))
    bpy.ops.object.select_all(action='DESELECT'); vl.objects.active = ob; ob.select_set(True)
    bpy.ops.object.modifier_apply(modifier='dec')


for gs in STAGES:
    tag = f'gs{gs:02d}'; t = gs / 25
    for nm in (tag + '_game', tag + '_briefs_game', tag + '_hi'):
        if nm in bpy.data.objects: bpy.data.objects.remove(bpy.data.objects[nm])
    hi = load(os.path.join(D, tag + '_body.obj'), tag + '_hi')
    c = np.load(os.path.join(D, tag + '_color.npy'))
    at = hi.data.color_attributes.new('Paint', 'FLOAT_COLOR', 'POINT')
    at.data.foreach_set('color', np.hstack([c, np.ones((len(c), 1), np.float32)]).ravel())
    hi.data.materials.append(bpy.data.materials['GA_SkinPaint'])
    g = hi.copy(); g.data = hi.data.copy(); g.name = tag + '_game'; gcol.objects.link(g)
    decimate(g, int(8000 + 14000 * t))
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
    res = 1024 if gs < 13 else 2048
    mat = bpy.data.materials.new(tag + '_mat'); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial'); bs = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bs.inputs['Roughness'].default_value = .55; nt.links.new(bs.outputs[0], out.inputs[0])
    nodes = {}
    for kind in ('color', 'normal'):
        nm = f'{tag}_{kind}'
        if nm in bpy.data.images: bpy.data.images.remove(bpy.data.images[nm])
        im = bpy.data.images.new(nm, res, res, alpha=False)
        if kind == 'normal': im.colorspace_settings.name = 'Non-Color'
        n = nt.nodes.new('ShaderNodeTexImage'); n.image = im; nodes[kind] = n
    g.data.materials.clear(); g.data.materials.append(mat)
    ext = .04 + .03 * t; bk.cage_extrusion = ext; bk.max_ray_distance = ext * 2.5
    bpy.ops.object.select_all(action='DESELECT'); hi.select_set(True); g.select_set(True); vl.objects.active = g
    for kind, typ in (('color', 'DIFFUSE'), ('normal', 'NORMAL')):
        for n in nt.nodes: n.select = False
        nodes[kind].select = True; nt.nodes.active = nodes[kind]
        bpy.ops.object.bake(type=typ)
        im = nodes[kind].image; im.filepath_raw = os.path.join(D, f'{tag}_{kind}.png'); im.file_format = 'PNG'; im.save()
    nm_node = nt.nodes.new('ShaderNodeNormalMap')
    nt.links.new(nodes['color'].outputs['Color'], bs.inputs['Base Color'])
    nt.links.new(nodes['normal'].outputs['Color'], nm_node.inputs['Color']); nt.links.new(nm_node.outputs['Normal'], bs.inputs['Normal'])
    bpy.data.objects.remove(hi)
    br = load(os.path.join(D, tag + '_briefs.obj'), tag + '_briefs_game'); decimate(br, int(1000 + 1000 * t))
    br.data.materials.append(bpy.data.materials['GA_Shorts'])
    g.hide_set(True); br.hide_set(True)
    print(tag, len(g.data.polygons), len(br.data.polygons), flush=True)
