"""long28/bake.py: parts -> one mesh with one picture space, the four 1024 pictures, the .glb (body and moving pieces) and the light one."""
import bpy, bmesh, math, os, json, numpy as np, sys
from mathutils import Vector as V, Matrix
from mathutils.bvhtree import BVHTree
import mats
STUD = 150.


LIMIT = 11960


def hidden(P, F, PIECE, TWIN):
    """Faces nobody can ever see (inside their own piece): out of the mesh, so out of the picture too. A mirrored pair goes only together."""
    P = [V(p) for p in P]; D = []; n = 90; gone = np.zeros(len(F), bool); rim = {}
    for i in range(n): z = 1 - 2 * (i + .5) / n; a = i * 2.399963; q = math.sqrt(1 - z * z); D.append(V((q * math.cos(a), q * math.sin(a), z)))
    for ax in range(3):      # and straight down every barrel and hole
        for s in (-1, 1):
            for tilt in (0, .05, .12, .22):
                for j in range(8 if tilt else 1): q = [0, 0, 0]; q[ax] = s; q[ax - 1] = tilt * math.cos(j * .7854 + tilt); q[ax - 2] = tilt * math.sin(j * .7854 + tilt); D.append(V(q).normalized())
    for piece in set(PIECE):
        k = [i for i, p in enumerate(PIECE) if p == piece]; tree = BVHTree.FromPolygons(P, [F[i] for i in k], epsilon=0)
        for i in k:
            a, b, c = (P[j] for j in F[i]); nr = (b - a).cross(c - a); ar = nr.length / 2; nr.normalize(); m = 1 if ar < 3 else 2 if ar < 30 else 4 if ar < 300 else 7; see = False
            for u in range(m):
                for v in range(m - u):
                    for w in ((1/3, 1/3),) + (((2/3, 2/3),) if v < m - u - 1 else ()):
                        s, t = (u + w[0]) / m, (v + w[1]) / m; o = a + (b - a) * s + (c - a) * t + nr * .03
                        if any(d.dot(nr) > .04 and tree.ray_cast(o, d)[0] is None for d in D): see = True; break
                    if see: break
                if see: break
            if see: continue
            gone[i] = True; n_ = 0      # only its rim shows? how much: size times the number of ways to look at it
            for q, r, w in ((.94, .03, .03), (.03, .94, .03), (.03, .03, .94), (.48, .48, .04), (.04, .48, .48), (.48, .04, .48)):
                o = a * q + b * r + c * w + nr * .03; n_ += sum(1 for d in D if d.dot(nr) > .04 and tree.ray_cast(o, d)[0] is None)
            if n_: rim[i] = n_ * ar
    for i, t in enumerate(TWIN):
        if t >= 0: gone[i] = gone[t] = gone[i] and gone[t]
    mate = {t: i for i, t in enumerate(TWIN) if t >= 0}; mate.update({i: t for i, t in enumerate(TWIN) if t >= 0}); back = 0; most = 0
    for i in sorted(rim, key=lambda i: -(rim[i] + rim.get(mate.get(i, -1), 0))):      # back in, the most visible first, up to the limit
        if not gone[i]: continue
        if len(F) - gone.sum() + 2 > LIMIT: most = max(most, rim[i]); continue
        gone[i] = False; back += 1
        if i in mate: gone[mate[i]] = False
    print('RIM faces', len(rim), 'back', back, 'biggest left out', round(most)); return gone


def whole(gun):
    """All parts in arrays, mirrored ones doubled. Corner normals: big faces count most, so flat stays flat and the small bevels carry the light."""
    P, F, MAT, PIECE, PART, TWIN, N = [], [], [], [], [], [], []
    for k, (o, mat, piece, mirror) in enumerate(gun.parts):
        me = o.data; v = [tuple(p.co) for p in me.vertices]; f = [tuple(p.vertices) for p in me.polygons]
        if mirror == 'L': v = [(-x, y, z) for x, y, z in v]; f = [t[::-1] for t in f]      # the left side is the one that is painted
        tw = [-1] * len(f)
        if mirror: n = len(v); m = len(f); v += [(-x, y, z) for x, y, z in v]; tw += list(range(m)); f += [(c + n, b + n, a + n) for a, b, c in f]
        co = np.array(v); fi = np.array(f); fn = np.cross(co[fi[:, 1]] - co[fi[:, 0]], co[fi[:, 2]] - co[fi[:, 0]]); ar = np.linalg.norm(fn, axis=1); un = fn / np.maximum(ar, 1e-12)[:, None]; key = {}; ids = []
        for p in np.round(co, 2): ids.append(key.setdefault(tuple(p + 0.), len(key)))
        around = {}
        for i, t in enumerate(f):
            for c in range(3):
                a, b, d = co[t[c]], co[t[(c + 1) % 3]], co[t[(c + 2) % 3]]; q = np.dot(b - a, d - a) / max(1e-9, np.linalg.norm(b - a) * np.linalg.norm(d - a)); around.setdefault(ids[t[c]], []).append((i, math.acos(max(-1, min(1, q)))))
        for i, t in enumerate(f):
            for c in t:
                s = np.zeros(3)
                for j, w in around[ids[c]]:
                    if un[i] @ un[j] > .72: s += un[j] * ar[j] * w
                l = np.linalg.norm(s); N.append(s / l if l > 1e-9 else un[i])
        b = len(P); g = len(F); P += v; F += [tuple(c + b for c in t) for t in f]; TWIN += [-1 if t < 0 else t + g for t in tw]; MAT += [mat] * len(f); PIECE += [piece] * len(f); PART += [k + 1] * len(f)
    gone = hidden(P, F, PIECE, TWIN); keep = np.where(~gone)[0]; no = np.full(len(F), -1); no[keep] = np.arange(len(keep)); N = [N[3 * i + c] for i in keep for c in range(3)]; TWIN = [-1 if TWIN[i] < 0 else int(no[TWIN[i]]) for i in keep]; F, MAT, PIECE, PART = ([L[i] for i in keep] for L in (F, MAT, PIECE, PART))
    used = sorted({c for t in F for c in t}); at = {c: i for i, c in enumerate(used)}; P = [P[c] for c in used]; F = [tuple(at[c] for c in t) for t in F]; print('HIDDEN faces out: %d, left %d' % (gone.sum(), len(F)))
    me = bpy.data.meshes.new(gun.name); me.from_pydata(P, [], F); names = sorted(set(MAT)); L = {n: mats.material(n) for n in names}
    for n in names: me.materials.append(L[n]['m'])
    me.polygons.foreach_set('material_index', [names.index(m) for m in MAT]); me.polygons.foreach_set('use_smooth', [True] * len(F)); me.use_auto_smooth = True; a = me.attributes.new('part', 'FLOAT', 'FACE'); a.data.foreach_set('value', [float(x) for x in PART]); me.normals_split_custom_set([tuple(n) for n in N])
    o = bpy.data.objects.new(gun.name, me); bpy.context.scene.collection.objects.link(o)
    for q, *_ in gun.parts: bpy.data.objects.remove(q)
    return dict(o=o, L=L, F=F, PIECE=PIECE, TWIN=TWIN, MAT=MAT, PART=PART)


def unwrap(W, small=()):
    o = W['o']; me = o.data; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; me.uv_layers.new(name='UVMap'); T = W['TWIN']
    me.polygons.foreach_set('select', [t < 0 for t in T]); me.vertices.foreach_set('select', [False] * len(me.vertices)); me.edges.foreach_set('select', [False] * len(me.edges)); bpy.ops.object.mode_set(mode='EDIT'); bpy.context.tool_settings.mesh_select_mode = (False, False, True)
    bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=.002, area_weight=.3, scale_to_bounds=False); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(margin=.0035, rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
    uv = np.zeros(len(me.loops) * 2); me.uv_layers[0].data.foreach_get('uv', uv); uv = uv.reshape(-1, 3, 2); T = np.array(T); own = T < 0; d1 = uv[own, 1] - uv[own, 0]; d2 = uv[own, 2] - uv[own, 0]
    print('UV: %.0f%% of the picture used, %.2f..%.2f' % (50 * np.abs(d1[:, 0] * d2[:, 1] - d1[:, 1] * d2[:, 0]).sum(), uv[own].min(), uv[own].max()))
    tw = ~own; uv[tw] = uv[T[tw]][:, ::-1] + (2, 0); me.uv_layers[0].data.foreach_set('uv', uv.ravel()); W['uv'] = uv; W['tw'] = tw


def pictures(W, out, name, size=1024, over=2, samples=48):
    sc = bpy.context.scene; sc.render.engine = 'CYCLES'; pr = bpy.context.preferences.addons['cycles'].preferences
    for kind in ('OPTIX', 'CUDA'):
        try: pr.compute_device_type = kind; pr.get_devices(); [setattr(d, 'use', d.type == kind) for d in pr.devices]; sc.cycles.device = 'GPU'; break
        except Exception as e: print(e)
    sc.cycles.samples = samples; sc.cycles.use_denoising = False; sc.render.bake.margin = 14; sc.render.bake.margin_type = 'EXTEND'; n = size * over; R = {}
    for what in ('color', 'rough', 'metal', 'normal'):
        im = bpy.data.images.new(what, n, n, float_buffer=True); im.colorspace_settings.name = 'Non-Color'
        for d in W['L'].values():
            t = d['m'].node_tree; d['img'].image = im; t.nodes.active = d['img']; d['img'].select = True
            if what == 'normal': t.links.new(d['bsdf'].outputs[0], d['out'].inputs[0])
            else: t.links.new(d[what].o, d['emit'].inputs[0]); t.links.new(d['emit'].outputs[0], d['out'].inputs[0])
        bpy.ops.object.bake(type='NORMAL' if what == 'normal' else 'EMIT'); a = np.zeros(n * n * 4, np.float32); im.pixels.foreach_get(a); a = a.reshape(n, n, 4)[..., :3].reshape(size, over, size, over, 3).mean((1, 3))[::-1]
        if what == 'normal': v = a * 2 - 1; v /= np.maximum(np.linalg.norm(v, axis=2, keepdims=True), 1e-6); v[a.max(2) < .02] = (0, 0, 1); a = v * .5 + .5
        if what == 'color': a = np.clip(a, 0, 1); a = np.where(a <= .0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - .055)
        R[what] = (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8); print(what, R[what].mean((0, 1)))
    def save(px, f):
        h, w = px.shape[:2]; px = px if px.ndim == 3 else np.repeat(px[..., None], 3, 2); im = bpy.data.images.new(f, w, h); im.colorspace_settings.name = 'Non-Color'; q = np.ones((h, w, 4), np.float32); q[..., :3] = px[::-1] / 255.; im.pixels.foreach_set(q.ravel()); im.filepath_raw = os.path.join(out, f); im.file_format = 'PNG'; im.save()
    save(R['color'], name + '_color.png'); save(R['normal'], name + '_normal.png'); save(R['rough'], name + '_roughness.png'); save(R['metal'], name + '_metalness.png')
    orm = R['rough'].copy(); orm[..., 0] = 255; orm[..., 2] = R['metal'][..., 0]; save(orm, '_orm.png')


def look(out, name):
    """The one material of the finished gun: only the four pictures."""
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED')
    def tex(f, srgb): n = t.nodes.new('ShaderNodeTexImage'); n.image = bpy.data.images.load(os.path.join(out, f), check_existing=False); n.image.colorspace_settings.name = 'sRGB' if srgb else 'Non-Color'; return n.outputs[0]
    t.links.new(tex(name + '_color.png', True), b.inputs['Base Color']); s = t.nodes.new('ShaderNodeSeparateColor'); t.links.new(tex('_orm.png', False), s.inputs[0]); t.links.new(s.outputs[1], b.inputs['Roughness']); t.links.new(s.outputs[2], b.inputs['Metallic'])
    n = t.nodes.new('ShaderNodeNormalMap'); t.links.new(tex(name + '_normal.png', False), n.inputs['Color']); t.links.new(n.outputs[0], b.inputs['Normal']); return m


def export(W, out, name, body, far=2500):
    """body and moving pieces in studs, all with the same material."""
    o = W['o']; me = o.data; uv = W['uv'].copy(); uv[W['tw']] -= (2, 0); me.uv_layers[0].data.foreach_set('uv', uv.ravel()); me.materials.clear(); me.materials.append(look(out, name)); me.polygons.foreach_set('material_index', [0] * len(me.polygons)); me.attributes.remove(me.attributes['part'])
    nr = np.zeros(len(me.loops) * 3, np.float32); me.calc_normals_split(); me.loops.foreach_get('normal', nr); nr = nr.reshape(-1, 3); co = np.zeros(len(me.vertices) * 3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3) / STUD; F = np.array(W['F']); PI = np.array(W['PIECE']); objs = []; info = {}
    for p in [body] + sorted(set(W['PIECE']) - {body}):
        k = np.where(PI == p)[0]; f = F[k]; ids, inv = np.unique(f, return_inverse=True); m = bpy.data.meshes.new(p); m.from_pydata(co[ids].tolist(), [], inv.reshape(-1, 3).tolist()); m.materials.append(me.materials[0]); m.uv_layers.new(name='UVMap').data.foreach_set('uv', uv[k].ravel()); m.polygons.foreach_set('use_smooth', [True] * len(k)); m.use_auto_smooth = True; m.normals_split_custom_set(nr.reshape(-1, 3, 3)[k].reshape(-1, 3).tolist())
        q = bpy.data.objects.new(p, m); bpy.context.scene.collection.objects.link(q); objs.append(q); lo, hi = co[ids].min(0), co[ids].max(0); r = lambda v: [round(float(v[0]), 3), round(float(v[2]), 3), round(float(-v[1]), 3)]; info[p] = dict(tris=len(k), mid=r((lo + hi) / 2), size=[abs(x) for x in r(hi - lo)])
    save(objs, os.path.join(out, name + '.glb')); light(W, co, uv, out, name, body, far); bpy.data.objects.remove(o); return objs, info


def light(W, co, uv, out, name, body, most):
    """For players far away: one mesh on the same pictures, small things left out, then thinned."""
    F, PA = np.array(W['F']), np.array(W['PART']); keep = [p for p in set(W['PART']) if (lambda c: np.linalg.norm(c.max(0) - c.min(0)))(co[np.unique(F[PA == p])]) > .13]; k = np.where(np.isin(PA, keep))[0]; ids, inv = np.unique(F[k], return_inverse=True)
    m = bpy.data.meshes.new(body + 'Far'); m.from_pydata(co[ids].tolist(), [], inv.reshape(-1, 3).tolist()); m.materials.append(W['o'].data.materials[0]); m.uv_layers.new(name='UVMap').data.foreach_set('uv', uv[k].ravel()); q = bpy.data.objects.new(m.name, m); bpy.context.scene.collection.objects.link(q)
    bm = bmesh.new(); bm.from_mesh(m); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0004); bm.to_mesh(m); bm.free(); r = most / len(m.polygons)
    for _ in range(4):
        d = q.modifiers.new('d', 'DECIMATE'); d.ratio = r; n = len(q.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.polygons)
        if n <= most: break
        q.modifiers.clear(); r *= most / n * .985
    e = bpy.data.meshes.new_from_object(q.evaluated_get(bpy.context.evaluated_depsgraph_get())); q.modifiers.clear(); q.data = e; e.name = m.name + '_'; e.polygons.foreach_set('use_smooth', [True] * len(e.polygons)); e.use_auto_smooth = True; e.auto_smooth_angle = math.radians(48); e.calc_normals_split(); print('FAR', len(e.polygons)); save([q], os.path.join(out, name + '_far.glb')); bpy.data.objects.remove(q)


def save(objs, path):
    bpy.ops.object.select_all(action='DESELECT'); [q.select_set(True) for q in objs]; bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_format='GLB', export_yup=True, export_apply=False, export_normals=True, export_texcoords=True, export_materials='EXPORT', export_animations=False)
