"""UVs, the one 1024 texture set, the glb, the light version. Everything is baked at 2048 and halved."""
import bpy, os, math, numpy as np
from mathutils import Matrix
S = 2048


def smooth(o, deg=32):
    for p in o.data.polygons: p.use_smooth = True
    o.data.use_auto_smooth = True; o.data.auto_smooth_angle = math.radians(deg)


def clean(o):
    import bmesh
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0015); bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=.0015)
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(.6), verts=bm.verts, edges=bm.edges, delimit={'MATERIAL'}); bmesh.ops.triangulate(bm, faces=bm.faces, quad_method='BEAUTY', ngon_method='BEAUTY'); bm.to_mesh(o.data); bm.free(); smooth(o)


def tris(L): return sum(len(p.vertices) - 2 for o in L for p in o.data.polygons)


def slim(o, budget):
    n = tris([o])
    if n <= budget: return
    d = o.modifiers.new('d', 'DECIMATE'); d.ratio = budget / n; d.use_collapse_triangulate = True; me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); o.modifiers.clear(); o.data = me; clean(o)


def unseen(L, moved, rays=90):
    """Take away what no eye can ever reach. moved = {part name: (dx, dy, dz) in cm or None for 'taken out'}: the second pose (slide back, magazine out)."""
    import bmesh, random
    from mathutils import Vector as V, bvhtree
    from shape import b
    rnd = random.Random(5); D = []
    for i in range(rays): z = 1 - 2 * (i + .5) / rays; r = (1 - z * z) ** .5; D.append(V((r * math.cos(i * 2.39996), r * math.sin(i * 2.39996), z)))
    keep = {o.name: set() for o in L}
    for pose in ({}, moved):
        vs, fs, own = [], [], []; off = {o.name: b(*(pose.get(o.name) or (0, 0, 0))) for o in L}; here = [o for o in L if o.name not in pose or pose[o.name] is not None]
        for o in here:
            k = len(vs); vs += [v.co + off[o.name] for v in o.data.vertices]
            for p in o.data.polygons: fs.append([k + i for i in p.vertices]); own.append((o.name, p.index))
        t = bvhtree.BVHTree.FromPolygons(vs, fs)
        for f, (n, i) in zip(fs, own):
            if i in keep[n]: continue
            A, B, C = (vs[j] for j in f); nr = (B - A).cross(C - A)
            if nr.length < 1e-7: continue
            a = nr.length / 2; nr.normalize(); pts = [(A + B + C) / 3, A * .9 + (B + C) * .05, B * .9 + (A + C) * .05, C * .9 + (A + B) * .05]
            for _ in range(min(20, int(a * 12))): u, v = sorted((rnd.random(), rnd.random())); pts.append(A * u + B * (v - u) + C * (1 - v))
            if any(d.dot(nr) > .06 and t.ray_cast(q + nr * .004, d, 60)[0] is None for q in pts for d in D): keep[n].add(i)
    for o in L:
        bm = bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table(); g = [f for f in bm.faces if f.index not in keep[o.name]]; print('  unseen', o.name, len(g), 'of', len(bm.faces)); bmesh.ops.delete(bm, geom=g, context='FACES'); bm.to_mesh(o.data); bm.free()


def unwrap(L, small=('inner',), margin=.0035, angle=68):
    bpy.ops.object.select_all(action='DESELECT')
    for o in L:
        o.select_set(True)
        while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
        o.data.uv_layers.new(name='UVMap')
    bpy.context.view_layer.objects.active = L[0]; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(angle), island_margin=0, area_weight=.3, scale_to_bounds=False); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    for o in L:      # what nobody looks into gets few pixels
        k = [i for i, m in enumerate(o.data.materials) if m.name in small]; u = o.data.uv_layers[0].data
        for p in o.data.polygons:
            if p.material_index in k:
                for i in p.loop_indices: u[i].uv = u[i].uv * .3
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True, margin=margin, margin_method='FRACTION', shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')
    a = 0.
    for o in L:
        u = np.zeros(len(o.data.loops) * 2); o.data.uv_layers[0].data.foreach_get('uv', u); u = u.reshape(-1, 2)
        for p in o.data.polygons: q = u[list(p.loop_indices)]; a += abs(sum(q[i][0] * q[i - 1][1] - q[i - 1][0] * q[i][1] for i in range(len(q)))) / 2
    print('UV filled %.0f%%' % (a * 100))


def gpu():
    s = bpy.context.scene; s.render.engine = 'CYCLES'; p = bpy.context.preferences.addons['cycles'].preferences
    for kind in ('OPTIX', 'CUDA'):
        try:
            p.compute_device_type = kind; p.get_devices()
            for d in p.devices: d.use = d.type == kind
            s.cycles.device = 'GPU'; break
        except Exception as e: print('no', kind, e)


def bake(L, out, samples=24, ao_mix=.55):
    """-> color, normal, rough, metal as 1024 pictures in the folder `out`, named by the tool."""
    s = bpy.context.scene; gpu(); s.cycles.samples = samples; s.cycles.use_denoising = False; s.render.bake.margin = 14; s.render.bake.use_clear = False; mats = [m for m in L[0].data.materials]; res = {}
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in L]; bpy.context.view_layer.objects.active = L[0]
    used = {i for o in L for i in {p.material_index for p in o.data.polygons}}
    for what in ('C', 'R', 'N', 'A'):
        img = bpy.data.images.new(what, S, S, alpha=True, float_buffer=True); img.colorspace_settings.name = 'Non-Color'; img.generated_color = (0, 0, 0, 0)
        for m in mats:
            t = m.node_tree; n = t.nodes.get('BAKE') or t.nodes.new('ShaderNodeTexImage'); n.name = 'BAKE'; n.image = img; t.nodes.active = n; src = t.nodes['P' if what in 'NA' else what]; t.links.new(src.outputs[0], t.nodes['OUT'].inputs[0])
        bpy.ops.object.bake(type={'N': 'NORMAL', 'A': 'AO'}.get(what, 'EMIT')); a = np.zeros(S * S * 4, np.float32); img.pixels.foreach_get(a); res[what] = a.reshape(S, S, 4)[::-1]
    for m in mats: m.node_tree.links.new(m.node_tree.nodes['P'].outputs[0], m.node_tree.nodes['OUT'].inputs[0])
    np.savez_compressed(out + '_raw.npz', **{k: v.astype(np.float16) for k, v in res.items()}); half = lambda a: (a[::2, ::2] + a[1::2, ::2] + a[::2, 1::2] + a[1::2, 1::2]) / 4
    c = half(res['C'][..., :3] * (1 - ao_mix * (1 - np.clip(res['A'][..., :1], 0, 1)))); c = np.where(c <= .0031308, c * 12.92, 1.055 * np.clip(c, 1e-9, 1) ** (1 / 2.4) - .055); r = half(res['R'][..., :3]); n = half(res['N'][..., :3]) * 2 - 1; n /= np.maximum(1e-6, np.linalg.norm(n, axis=2, keepdims=True)); empty = half(res['N'])[..., 3:] < .01
    n = np.where(empty, (0, 0, 1), n); save(out + '_color.png', np.where(empty, .1, c)); save(out + '_normal.png', n * .5 + .5); save(out + '_rough.png', np.where(empty, .5, r[..., :1])); save(out + '_metal.png', np.where(empty, 0, r[..., 1:2]))


def save(path, a):
    h, w = a.shape[:2]; a = np.clip(a, 0, 1).astype(np.float32); a = np.repeat(a, 3, 2) if a.shape[2] == 1 else a; q = np.ones((h, w, 4), np.float32); q[..., :3] = a; i = bpy.data.images.new('o', w, h, alpha=False); i.colorspace_settings.name = 'sRGB'; i.pixels.foreach_set(q[::-1].ravel()); i.filepath_raw = path; i.file_format = 'PNG'; i.save(); bpy.data.images.remove(i)


def baked(out, name='baked'):
    """One ordinary material that uses the four pictures, as the game will."""
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; p = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED')
    for k, s in (('color', 'Base Color'), ('rough', 'Roughness'), ('metal', 'Metallic'), ('normal', 'Normal')):
        i = t.nodes.new('ShaderNodeTexImage'); i.image = bpy.data.images.load(f'{out}_{k}.png', check_existing=False); i.image.colorspace_settings.name = 'sRGB' if k == 'color' else 'Non-Color'
        if k == 'normal': q = t.nodes.new('ShaderNodeNormalMap'); t.links.new(i.outputs[0], q.inputs['Color']); t.links.new(q.outputs[0], p.inputs[s])
        else: t.links.new(i.outputs[0], p.inputs[s])
    return m


def dress(L, m):
    for o in L:
        o.data.materials.clear(); o.data.materials.append(m)
        for p in o.data.polygons: p.material_index = 0


def far(L, budget=2400, m=None):
    """Copies with few triangles, same pictures, for the other players' screens."""
    out = []; n = tris(L)
    for o in L:
        q = o.copy(); q.data = o.data.copy(); bpy.context.scene.collection.objects.link(q); d = q.modifiers.new('d', 'DECIMATE'); d.ratio = min(1, budget / n); d.use_collapse_triangulate = True
        me = bpy.data.meshes.new_from_object(q.evaluated_get(bpy.context.evaluated_depsgraph_get())); q.modifiers.clear(); q.data = me; q.name = o.name + '_far'; smooth(q, 45); out.append(q)
    return out


def export(L, path, scale=.1):
    """Studs in the file: 1 cm = 0.1 stud."""
    bpy.ops.object.select_all(action='DESELECT'); C = []
    for o in L:
        q = o.copy(); q.data = o.data.copy(); q.data.transform(Matrix.Scale(scale, 4)); n = o.name.replace('_far', ''); o.name = 'x_' + o.name; q.name = q.data.name = n; bpy.context.scene.collection.objects.link(q); q.select_set(True); C.append((o, q, n))
    bpy.context.view_layer.objects.active = C[0][1]; bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_yup=True, export_tangents=False, export_image_format='AUTO')
    for o, q, n in C: bpy.data.objects.remove(q); o.name = o.name[2:]
