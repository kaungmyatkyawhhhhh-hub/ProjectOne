# Run inside Blender (exec): BASE, STAGES must be set. Per stage from sdf/r15 (build_stages_r15.py):
#  * high-res pieces with paint + briefs (shorts colour) + hands/feet (Blocky pieces, hand turned down with the arm),
#  * game copies decimated (body 8k -> 22k tris, briefs 1k -> 2k), joined, smart UV, ONE colour + normal bake per stage
#    (1024 to GS12, 2048 after) -> sdf/r15/gsXX_{color,normal}.png,
#  * split back into the R15 parts, names = Roblox sides (build +x = 'P' = Roblox Left after the importer's own
#    180 deg turn; parts arrive with identity orientation), plus KitRef / KitRefX markers -> sdf/r15/gsXX_r15.glb
#  * collection "R15Game" keeps the game parts (hidden).
import bpy, bmesh, numpy as np, os, json
from mathutils import Matrix
D = os.path.join(BASE, 'sdf', 'r15v26')   # v22 variant: hands/feet come from the mesh
sc = bpy.data.scenes['GYMARC_Body']; vl = bpy.context.view_layer
gcol = bpy.data.collections.get('R15Game') or bpy.data.collections.new('R15Game')
if gcol.name not in sc.collection.children: sc.collection.children.link(gcol)
try: sc.render.engine = 'CYCLES'
except TypeError: pass
sc.cycles.samples = 4
bk = sc.render.bake; bk.use_selected_to_active = True; bk.margin = 6
bk.use_pass_direct = False; bk.use_pass_indirect = False; bk.use_pass_color = True
sh = next(n for n in bpy.data.materials['GA_Shorts'].node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
SHORTS = np.array(sh.inputs['Base Color'].default_value[:3], np.float32)
SKIN = np.array([.62, .19, .06], np.float32)
NAME = {'UpperTorso': 'UpperTorso', 'LowerTorso': 'LowerTorso', 'UpperLegP': 'LeftUpperLeg', 'UpperLegN': 'RightUpperLeg',
        'LowerLegP': 'LeftLowerLeg', 'LowerLegN': 'RightLowerLeg', 'UpperArmP': 'LeftUpperArm', 'UpperArmN': 'RightUpperArm',
        'LowerArmP': 'LeftLowerArm', 'LowerArmN': 'RightLowerArm', 'HandP': 'LeftHand', 'HandN': 'RightHand',
        'FootP': 'LeftFoot', 'FootN': 'RightFoot'}


def mk(name, V, Fc, col=None):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in V], [], [tuple(f) for f in Fc]); me.update(); me.shade_smooth()
    ob = bpy.data.objects.new(name, me); gcol.objects.link(ob)
    if col is not None:
        at = me.color_attributes.new('Paint', 'FLOAT_COLOR', 'POINT')
        at.data.foreach_set('color', np.hstack([col, np.ones((len(col), 1), np.float32)]).ravel())
    me.materials.append(bpy.data.materials['GA_SkinPaint'])
    return ob


def load(path):
    V, Fc = [], []
    for ln in open(path):
        if ln[0] == 'v': V.append(tuple(map(float, ln.split()[1:])))
        elif ln[0] == 'f': Fc.append(tuple(int(t) - 1 for t in ln.split()[1:]))
    return np.array(V), np.array(Fc)


def piece(src, centre, size, mirror=False, M=None):
    s = bpy.data.objects[src]; co = np.array([s.matrix_world @ v.co for v in s.data.vertices])
    lo, hi = co.min(0), co.max(0); nv = (co - (lo + hi) / 2) * (np.array(size) / (hi - lo)) + np.array(centre)
    if M is not None: nv = M(nv)
    faces = np.array([tuple(p.vertices) for p in s.data.polygons if len(p.vertices) == 3] +
                     [t for p in s.data.polygons if len(p.vertices) == 4 for t in
                      ((p.vertices[0], p.vertices[1], p.vertices[2]), (p.vertices[0], p.vertices[2], p.vertices[3]))])
    if mirror: nv[:, 0] *= -1; faces = faces[:, ::-1]
    return nv, faces


def decimate(ob, tris):
    if tris >= len(ob.data.polygons): return
    m = ob.modifiers.new('dec', 'DECIMATE'); m.ratio = tris / len(ob.data.polygons)
    bpy.ops.object.select_all(action='DESELECT'); vl.objects.active = ob; ob.select_set(True)
    bpy.ops.object.modifier_apply(modifier='dec')


def join(obs, name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    vl.objects.active = obs[0]; bpy.ops.object.join(); obs[0].name = name; return obs[0]


for gs in STAGES:
    tag = f'gs{gs:02d}'; t = gs / 25; info = json.load(open(os.path.join(D, tag + '.json')))
    for o in [o for o in gcol.objects if o.name.startswith(tag + '_')]: bpy.data.objects.remove(o)
    Rm = np.array(info['arm_R']); Q = np.array(info['arm_Q']); T = np.array(info['arm_T'])
    armM = lambda P: (P - Q) @ Rm.T + Q + T
    his, games = [], []
    body = [p for p in info['parts'] if not p.endswith('_briefs')]
    nf = {}
    for p in body:
        V, Fc = load(os.path.join(D, f'{tag}_{p}.obj')); nf[p] = len(Fc)
        his.append(mk(f'{tag}_{p}_hi', V, Fc, np.load(os.path.join(D, f'{tag}_{p}.npy'))))
    tot = sum(nf.values()); budget = 8000 + 14000 * t
    for h, p in zip(list(his), body):
        g = h.copy(); g.data = h.data.copy(); g.name = f'{tag}_{p}'; gcol.objects.link(g)
        decimate(g, int(budget * nf[p] / tot) + 60); games.append((p, g))
    for p in [p for p in info['parts'] if p.endswith('_briefs')]:
        V, Fc = load(os.path.join(D, f'{tag}_{p}.obj'))
        h = mk(f'{tag}_{p}_hi', V, Fc, np.tile(SHORTS, (len(V), 1))); his.append(h)
        g = h.copy(); g.data = h.data.copy(); g.name = f'{tag}_{p}_g'; gcol.objects.link(g)
        decimate(g, int((1000 + 1000 * t) * len(Fc) / 60000) + 80)
        games.append((p.replace('_briefs', ''), g))
    P = info['pieces']
    for side, mir in ((() if 'HandP' in info['parts'] else (('P', False), ('N', True)))):
        for kind, src, M in (('Hand', 'SDF_hand_L', armM), ('Foot', 'SDF_foot_L', None)):
            V, Fc = piece(src, *P[kind.lower()], mirror=mir, M=M)
            h = mk(f'{tag}_{kind}{side}_hi', V, Fc, np.tile(SKIN, (len(V), 1))); his.append(h)
            g = h.copy(); g.data = h.data.copy(); g.name = f'{tag}_{kind}{side}'; gcol.objects.link(g); games.append((kind + side, g))
    # one UV atlas + bake for the whole stage; remember each face's part
    order = sorted(set(p for p, _ in games))
    for p, g in games:
        a = g.data.attributes.new('pidx', 'INT', 'FACE'); a.data.foreach_set('value', [order.index(p)] * len(g.data.polygons))
    G = join([g for _, g in games], f'{tag}_game'); H = join(his, f'{tag}_hi')
    bpy.ops.object.select_all(action='DESELECT'); vl.objects.active = G; G.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
    res = 1024 if gs < 13 else 2048
    mat = bpy.data.materials.new(tag + '_r15mat'); mat.use_nodes = True; nt = mat.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial'); bs = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bs.inputs['Roughness'].default_value = .55; nt.links.new(bs.outputs[0], out.inputs[0])
    nodes = {}
    for kind in ('color', 'normal'):
        nm = f'{tag}_r15_{kind}'
        if nm in bpy.data.images: bpy.data.images.remove(bpy.data.images[nm])
        im = bpy.data.images.new(nm, res, res, alpha=False)
        if kind == 'normal': im.colorspace_settings.name = 'Non-Color'
        n = nt.nodes.new('ShaderNodeTexImage'); n.image = im; nodes[kind] = n
    G.data.materials.clear(); G.data.materials.append(mat)
    ext = .04 + .03 * t; bk.cage_extrusion = ext; bk.max_ray_distance = ext * 2.5
    bpy.ops.object.select_all(action='DESELECT'); H.select_set(True); G.select_set(True); vl.objects.active = G
    for kind, typ in (('color', 'DIFFUSE'), ('normal', 'NORMAL')):
        for n in nt.nodes: n.select = False
        nodes[kind].select = True; nt.nodes.active = nodes[kind]
        bpy.ops.object.bake(type=typ)
        im = nodes[kind].image; im.filepath_raw = os.path.join(D, f'{tag}_{kind}.png'); im.file_format = 'PNG'; im.save()
    # roughness map from the colour bake: shorts .8, skin .56 with soft pore/oil variation
    ci = nodes['color'].image; px = np.empty(res * res * 4, np.float32); ci.pixels.foreach_get(px); px = px.reshape(-1, 4)
    sh_m = px[:, :3].mean(1) < .45   # dark = shorts (baked values are display-space)
    rng = np.random.default_rng(gs); nz = rng.random((res // 8, res // 8)).astype(np.float32)
    nz = np.kron(nz, np.ones((8, 8), np.float32)).ravel() * .5 + rng.random(res * res).astype(np.float32) * .5
    r = np.where(sh_m, .8, .50 + .12 * nz).astype(np.float32)
    rn = f'{tag}_r15_rough'
    if rn in bpy.data.images: bpy.data.images.remove(bpy.data.images[rn])
    ri = bpy.data.images.new(rn, res, res, alpha=False); ri.colorspace_settings.name = 'Non-Color'
    ri.pixels.foreach_set(np.stack([r, r, r, np.ones_like(r)], 1).ravel())
    ri.filepath_raw = os.path.join(D, f'{tag}_rough.png'); ri.file_format = 'PNG'; ri.save()
    rnode = nt.nodes.new('ShaderNodeTexImage'); rnode.image = ri; nt.links.new(rnode.outputs['Color'], bs.inputs['Roughness'])
    nm_node = nt.nodes.new('ShaderNodeNormalMap')
    nt.links.new(nodes['color'].outputs['Color'], bs.inputs['Base Color'])
    nt.links.new(nodes['normal'].outputs['Color'], nm_node.inputs['Color']); nt.links.new(nm_node.outputs['Normal'], bs.inputs['Normal'])
    bpy.data.objects.remove(H)
    # turn to Roblox facing, split per part
    # no turn here: Roblox's glb import turns the scene 180 deg about Y itself (front -y -> Roblox -Z)
    bm = bmesh.new(); bm.from_mesh(G.data); lay = bm.faces.layers.int.get('pidx')
    parts = []
    for i, p in enumerate(order):
        b2 = bm.copy(); l2 = b2.faces.layers.int.get('pidx')
        bmesh.ops.delete(b2, geom=[f for f in b2.faces if f[l2] != i], context='FACES')
        me = bpy.data.meshes.new(f'{tag}_{NAME[p]}'); b2.to_mesh(me); b2.free()
        me.materials.append(mat)
        ob = bpy.data.objects.new(f'{tag}_{NAME[p]}', me); gcol.objects.link(ob); parts.append(ob)
    bm.free(); bpy.data.objects.remove(G)
    # head (plain skin colour in Roblox, no texture)
    V, Fc = piece('SDF_head', *P['head']); V = V * [-1, -1, 1]
    hd = mk(f'{tag}_Head', V, Fc); hd.data.materials.clear(); hd.data.materials.append(bpy.data.materials['GA_Skin']); parts.append(hd)
    for nm, x in (('KitRef', 0), ('KitRefX', -100)):   # lands at Roblox (0,-30,0) / (+100,-30,0)
        bmk = bmesh.new(); bmesh.ops.create_cube(bmk, size=.3); me = bpy.data.meshes.new(nm); bmk.to_mesh(me); bmk.free()
        ob = bpy.data.objects.new(f'{tag}_{nm}', me); ob.location = (x, 0, -30); gcol.objects.link(ob); parts.append(ob)
    # export glb (names without the stage tag)
    _held = []
    for ob in parts:
        o2 = bpy.data.objects.get(ob.name[len(tag) + 1:].split('.')[0])
        if o2 is not None and o2 not in parts: _held.append((o2, o2.name)); o2.name = o2.name + '__held'
    for ob in parts: ob.name = ob.name[len(tag) + 1:].split('.')[0]; ob.data.name = ob.name
    bpy.ops.object.select_all(action='DESELECT')
    for ob in parts: ob.select_set(True)
    vl.objects.active = parts[0]
    import contextlib, io, logging; logging.disable(logging.INFO)
    with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
      bpy.ops.export_scene.gltf(filepath=os.path.join(D, f'{tag}_r15.glb'), export_format='GLB', use_selection=True,
                              export_materials='NONE', export_apply=True, use_active_scene=True)
    for ob in parts: ob.name = f'{tag}_' + ob.name; ob.data.name = ob.name; ob.hide_set(True)
    for o2, n2 in _held: o2.name = n2
    print(tag, {o.name[5:]: len(o.data.polygons) for o in parts}, flush=True)
