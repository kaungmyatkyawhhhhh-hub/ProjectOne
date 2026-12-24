"""shop_photos.py: the product photos of the Robux shop (24 Dec 2026): stacks of our made-up notes, our cars with money, envelopes, a
clock, the VIP bay. Cars, paint, glass and the studio's light come from car_photos.py / studio_car.py; the notes are real sheets (56 a
bundle, each a little off its place), a bundle = $10,000 in the game, so a pack shows as many bundles as it gives.
  python tools/ui_pack/shop_photos.py render <picture ...|all> [draft]   Blender, one at a time (takes build/swarm/heavy.lock) -> OUT/raw
  python tools/ui_pack/shop_photos.py finish <picture ...|all>           -> imports/ui_pack/shopphotos/<picture>.png
  python tools/ui_pack/shop_photos.py sheet                              -> build/swarm/money/shop_photos_sheet.jpg
Cash packs: one camera for all of them and one scale, so the pictures' own sizes are true to each other.
The cleaned car files come from: python tools/ui_pack/car_photos.py glb"""
import json
import math
import os
import random
import subprocess
import sys
import time

HERE = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import car_photos as C

OUT = os.environ.get('SHOPPHOTOS', os.path.dirname(C.OUT) + '/shopphotos')
RAW, ART = OUT + '/raw', OUT + '/art'
DEST = HERE + '/imports/ui_pack/shopphotos'
LOCK = HERE + '/build/swarm/heavy.lock'
pi, sin, cos = math.pi, math.sin, math.cos
ALL = 'cash_4 cash_13 cash_38 cash_80 cash_180 cash2x doublepay vip starter3 passes3 boost launch'.split()

C.SRC['probox'] = (HERE + '/imports/sync/traffic_cars/Traffic_A_probox.glb', None)
C.CARS['probox'] = dict(paint='(?!)', front='+y', dark_lamps=True)
LONG = dict(lambrini_svj=4.94, probox=4.20, bentz_s680=5.47, toyoka_ae86=4.20, nisun_350z=4.31, bnw_330i_g20=4.71, nisun_r34=4.60)  # metres


# ---------------------------------------------------------------- Blender
def in_blender(names, draft):
    import ast
    import bpy
    import numpy as np
    from mathutils import Matrix, Vector as V
    import part_photos as P
    from part_photos import T, R, S, put, mesh, lathe, cyl, box, sweep, plate, rrect

    # car_photos' own tools (paint, glass, lamps, marks cut out), taken from its Blender half
    G = dict(vars(C), bpy=bpy, np=np, Vector=V, Matrix=Matrix, PAINT=r'paint|coloured_p', GLASS=set(), quick=False)
    half = next(n for n in ast.parse(open(C.__file__, encoding='utf-8').read()).body if isinstance(n, ast.FunctionDef) and n.name == 'in_blender')
    exec(compile(ast.Module([n for n in half.body if isinstance(n, ast.FunctionDef)], []), C.__file__, 'exec'), G)

    def lin(rgb):
        return tuple((v / 255 / 12.92) if v <= 10 else ((v / 255 + 0.055) / 1.055) ** 2.4 for v in rgb)

    # ------------------------------------------------------------ materials
    def mat(name, build):
        if name not in P.MATS:
            m = bpy.data.materials.new(name); m.use_nodes = True; P.MATS[name] = m
            nt = m.node_tree
            b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')

            def node(kind, **kw):
                n = nt.nodes.new(kind)
                for k, v in kw.items():
                    setattr(n, k, v)
                return n
            build(node, nt.links.new, b)
        return name

    def printed(name, png, rough=0.62, tint=None, bump=0.0, spec=0.35):
        def f(node, link, b):
            t = node('ShaderNodeTexImage', image=bpy.data.images.load(png), extension='EXTEND', interpolation='Cubic')
            link(node('ShaderNodeUVMap', uv_map='UVMap').outputs[0], t.inputs[0])
            out = t.outputs[0]
            if tint:  # each sheet its own shade
                h, s = node('ShaderNodeUVMap', uv_map='heat'), node('ShaderNodeSeparateXYZ')
                link(h.outputs[0], s.inputs[0])
                r = node('ShaderNodeMapRange'); link(s.outputs[0], r.inputs['Value'])
                r.inputs['To Min'].default_value, r.inputs['To Max'].default_value = tint
                m = node('ShaderNodeMixRGB', blend_type='MULTIPLY'); m.inputs[0].default_value = 1
                link(out, m.inputs[1]); link(r.outputs[0], m.inputs[2]); out = m.outputs[0]
            link(out, b.inputs['Base Color'])
            b.inputs['Roughness'].default_value, b.inputs['Specular'].default_value = rough, spec
            if bump:
                n = node('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 9; n.inputs['Detail'].default_value = 5
                link(node('ShaderNodeTexCoord').outputs['Object'], n.inputs['Vector'])
                q = node('ShaderNodeBump'); q.inputs['Strength'].default_value = bump; q.inputs['Distance'].default_value = 0.02
                link(n.outputs['Fac'], q.inputs['Height']); link(q.outputs[0], b.inputs['Normal'])
        return mat(name, f)

    def plain(name, col, rough, metal=0.0, coat=0.0, spec=0.5, sheen=0.0):
        def f(node, link, b):
            for k, v in (('Base Color', (*col, 1)), ('Roughness', rough), ('Metallic', metal), ('Clearcoat', coat), ('Specular', spec), ('Sheen', sheen)):
                b.inputs[k].default_value = v
        return mat(name, f)

    def paper_edge(g=1.0):
        """the cut edge of a stack of notes: pale, every sheet its own shade, darker toward the gaps"""
        def f(node, link, b):
            h, s = node('ShaderNodeUVMap', uv_map='heat'), node('ShaderNodeSeparateXYZ')
            link(h.outputs[0], s.inputs[0])
            r = node('ShaderNodeValToRGB'); e = r.color_ramp.elements
            e[0].position, e[1].position = 0, 1
            c = lambda *v: (*[q * g for q in v], 1)
            e[0].color, e[1].color = c(0.10, 0.18, 0.11), c(0.58, 0.67, 0.50)
            e.new(0.45).color = c(0.32, 0.44, 0.30)
            link(s.outputs[0], r.inputs[0]); link(r.outputs[0], b.inputs['Base Color'])
            b.inputs['Roughness'].default_value, b.inputs['Specular'].default_value = 0.85, 0.2
        return mat('edge', f)

    # ------------------------------------------------------------ a bundle of notes: 1.5 long (x), 0.72 deep (y), 0.17 high (z = 0 its foot)
    BL, BW, BT = 1.5, 0.72, 0.17
    KINDS, GAIN = [], [1.0]

    def sheets(rng, n, thick, jitter, press, xs, zof, foot=0.0):
        """n sheets as closed strips; gives verts, faces, uv (a corner each), shade, material (0 print, 1 edge)"""
        vs, fs, uv, sh, mi = [], [], [], [], []
        t = thick / n * 0.88
        k = len(xs)
        for i in range(n):
            u = (i + 0.5) / n
            dx, dy = np.clip(rng.normal(0, jitter[0]), -2.4 * jitter[0], 2.4 * jitter[0]), np.clip(rng.normal(0, jitter[1]), -2 * jitter[1], 2 * jitter[1])
            if rng.random() < 0.06:
                dx += rng.choice((-1, 1)) * rng.uniform(1.5, 3.2) * jitter[0]
            a = np.radians(rng.normal(0, 0.16))
            shade = float(np.clip(rng.beta(3.4, 2.0), 0, 1))
            base = len(vs)
            for x in xs:
                z = foot + zof(x, u)
                for y in (-0.5, 0.5):
                    X, Y = x * BL, y * BW
                    vs += [(X * cos(a) - Y * sin(a) + dx, X * sin(a) + Y * cos(a) + dy, z - t / 2), (X * cos(a) - Y * sin(a) + dx, X * sin(a) + Y * cos(a) + dy, z + t / 2)]
            at = lambda j, s, h: base + j * 4 + s * 2 + h
            q = [x + 0.5 for x in xs]
            for j in range(k - 1):
                fs += [(at(j, 0, 1), at(j + 1, 0, 1), at(j + 1, 1, 1), at(j, 1, 1)), (at(j, 1, 0), at(j + 1, 1, 0), at(j + 1, 0, 0), at(j, 0, 0)),
                       (at(j, 0, 0), at(j + 1, 0, 0), at(j + 1, 0, 1), at(j, 0, 1)), (at(j + 1, 1, 0), at(j, 1, 0), at(j, 1, 1), at(j + 1, 1, 1))]
                uv += [(q[j], 0), (q[j + 1], 0), (q[j + 1], 1), (q[j], 1), (q[j], 1), (q[j + 1], 1), (q[j + 1], 0), (q[j], 0)] + [(0, 0)] * 8
                mi += [0, 0, 1, 1]; sh += [shade] * 16
            fs += [(at(0, 1, 0), at(0, 0, 0), at(0, 0, 1), at(0, 1, 1)), (at(k - 1, 0, 0), at(k - 1, 1, 0), at(k - 1, 1, 1), at(k - 1, 0, 1))]
            uv += [(0, 0)] * 8; mi += [1, 1]; sh += [shade] * 8
        return vs, fs, uv, sh, mi

    def object_of(name, vs, fs, uv, sh, mi, mats, smooth=None):
        me = bpy.data.meshes.new(name)
        me.from_pydata(vs, [], fs)
        a, b = me.uv_layers.new(name='UVMap'), me.uv_layers.new(name='heat')
        a.data.foreach_set('uv', np.array(uv, np.float32).ravel())
        b.data.foreach_set('uv', np.c_[np.array(sh, np.float32), np.zeros(len(sh), np.float32)].ravel())
        for m in mats:
            me.materials.append(P.M(m))
        me.polygons.foreach_set('material_index', mi)
        if smooth:
            me.polygons.foreach_set('use_smooth', [True] * len(me.polygons)); me.use_auto_smooth = True; me.auto_smooth_angle = math.radians(smooth)
        me.update()
        o = bpy.data.objects.new(name, me); sc.collection.objects.link(o)
        return o

    def notes_look():
        g = GAIN[0]
        printed('note', ART + '/note.png', 0.60, (0.86 * g, 1.04 * g), 0.10)
        printed('band', ART + '/band.png', 0.55, (g, g), 0.06)
        paper_edge(g)

    def kinds():
        """six bundles, all a little different; every bundle in a picture is a copy of one of them"""
        notes_look()
        for s in range(6):
            rng = np.random.default_rng(40 + s)
            xs = sorted({0.0, *(q for v in (0.03, 0.06, 0.09, 0.105, 0.12, 0.15, 0.19, 0.24, 0.30, 0.36, 0.42, 0.46, 0.485, 0.5) for q in (-v, v))})
            c1, c2, w1, w2, ph = rng.uniform(0.006, 0.020), rng.uniform(0.006, 0.020), rng.uniform(-0.006, 0.006), rng.uniform(-0.005, 0.005), rng.uniform(0, 6)

            def zof(x, u, c1=c1, c2=c2, w1=w1, w2=w2, ph=ph):
                a = min(1, max(0, (abs(x) - 0.095) / 0.16)); a = a * a * (3 - 2 * a)
                z = BT * (0.5 + (u - 0.5) * (0.80 + 0.19 * a))  # pressed by the band, looser at the ends
                lift = (c1 if x < 0 else c2) * max(0, abs(x) * 2 - 0.45) ** 2 * u ** 3  # the top sheets curl up a hair
                wave = (w1 * sin(9 * x + ph) + w2 * sin(17 * x + 2 * ph)) * a * u * (1 - u) * 2
                return z + lift + wave
            body = object_of('bundle%d' % s, *sheets(rng, 56, BT, (0.0075, 0.0050), 0, xs, zof), ['note', 'edge'])
            # the paper band: a thin sleeve round the pressed middle
            z0, z1, e, r = BT * 0.10 - 0.005, BT * 0.90 + 0.006, 0.013, 0.012
            hw = 0.150
            sec = [(p[0], p[1]) for p in rrect(BW + 2 * e, z1 - z0, r, 0, (z0 + z1) / 2, 4)]
            nx = 7
            vs, fs, uv, mi = [], [], [], []
            m = len(sec)
            for j in range(nx):
                x = (j / (nx - 1) * 2 - 1) * hw
                q = 0.0022 * (abs(j / (nx - 1) * 2 - 1)) ** 3
                for y, z in sec:
                    vs.append((x + 0.0025 * sin(9 * y + s), y * (1 + q), (z - BT / 2) * (1 + 4 * q) + BT / 2))
            for j in range(nx - 1):
                for i in range(m):
                    k = (i + 1) % m
                    f = (j * m + i, (j + 1) * m + i, (j + 1) * m + k, j * m + k)
                    ys = [vs[v][1] for v in f]; top = min(vs[v][2] for v in f) > BT * 0.8
                    fs.append(f[::-1]); mi.append(0)
                    c = [((vs[v][0] + hw) / (2 * hw), vs[v][1] / (BW + 2 * e) + 0.5 if top else 0.06) for v in f]
                    uv += c[::-1]
            strap = object_of('strap%d' % s, vs, fs, uv, [1] * len(uv), mi, ['band'], 40)
            for o in (body, strap):
                o.hide_render = True
            KINDS.append((body, strap))
    rnd = random.Random(7)
    COUNT = [0]

    def bundle(m, kind=None):
        """a bundle with its foot's middle at m's origin"""
        COUNT[0] += 1
        out = []
        for o in KINDS[rnd.randrange(6) if kind is None else kind]:
            c = o.copy(); sc.collection.objects.link(c); c.hide_render = False
            c.matrix_world = m @ (R('Z', 180) if rnd.random() < 0.5 else Matrix()); out.append(c)
        return out
    PITCH = BT * 1.035  # one layer

    def lay(x, y, layer, deg=0, off=0.010, turn=0.7, z=None):
        return bundle(T(x + rnd.uniform(-off, off), y + rnd.uniform(-off, off), (layer * PITCH) if z is None else z) @ R('Z', deg + rnd.uniform(-turn, turn)))

    def bricks(nx, ny, layers, x0=0, y0=0, off=0.010):
        """layers of nx x ny squares; a square = two bundles side by side, the next layer turned a quarter: laid like bricks"""
        q = 1.53
        for h in range(layers):
            for i in range(nx):
                for j in range(ny):
                    cx, cy = x0 + (i - (nx - 1) / 2) * q, y0 + (j - (ny - 1) / 2) * q
                    flat = (i + j + h) % 2 == 0
                    for s in (-0.383, 0.383):
                        lay(cx + (0 if flat else s), cy + (s if flat else 0), h, 0 if flat else 90, off)

    def leaning(x, y, deg, tilt, kind=None, z=0.0):
        """standing on its long edge and leaning back by `tilt` from flat (0 flat, 90 upright); (x, y) = the middle of that edge, its face looks to -y turned by deg"""
        return bundle(T(x, y, z) @ R('Z', deg) @ R('X', tilt) @ T(0, BW / 2 + 0.013, 0), kind)

    def pile(nx, layers, x, y, k, deg=0, extra=0):
        """a small pile for the car pictures: bundles side by side, k times as big as in the cash pictures"""
        M = T(x, y, 0) @ R('Z', deg) @ S(k)
        for h in range(layers):
            for i in range(nx):
                bundle(M @ T(rnd.uniform(-0.012, 0.012), (i - (nx - 1) / 2) * 0.765 + rnd.uniform(-0.008, 0.008), h * PITCH) @ R('Z', rnd.uniform(-0.9, 0.9)))
        for e in range(extra):
            bundle(M @ T(0.05, 0.1, layers * PITCH) @ R('Z', 14))
        return M

    # ------------------------------------------------------------ cars
    CARS, SPOTS = {}, []
    STRIP = {  # maker marks that are loose pieces: taken off the car (boxes in metres at 4.4 m length, nose to -y)
        'bentz_s680': [((-0.142, -2.5, 0.37), (0.142, -2.0, 0.618)), ((-0.16, -2.5, 0.619), (0.16, -2.1, 0.634))],  # the cover plate in the grille, the name over it
        'toyoka_ae86': [((-0.12, -2.19, 0.53), (0.12, -2.15, 0.58))],  # the name in the grille
        'lambrini_svj': [((a, 0.45, 0.16), (b, 0.72, 0.22)) for a, b in ((0.85, 0.90), (-0.90, -0.85))] + [((a, 0.77, 0.51), (b, 0.95, 0.57)) for a, b in ((0.89, 0.93), (-0.93, -0.89))],  # sill plate, flag
    }

    def seen(o, d, skip=(), n=30):
        """the first face that is in the photo, from o along d"""
        dg = bpy.context.evaluated_depsgraph_get(); o, d = V(o), V(d).normalized()
        for _ in range(n):
            hit, p, _n, _f, ob, _m = sc.ray_cast(dg, o, d)
            if not hit:
                return None
            if not ob.hide_render and ob not in skip and not ob.name.startswith('STU'):
                return p
            o = p + d * 1e-4

    def marks_of(cid):
        cam = sc.camera.matrix_world.copy(); out = []
        for b in C.CARS[cid].get('inpaint', []):
            q = []
            for x in np.linspace(b[0], b[2], 4):
                for y in np.linspace(b[1], b[3], 4):
                    p = seen(cam.translation, cam.to_3x3() @ V(((x - 700) / 1400 * 36 / 50, (400 - y) / 1400 * 36 / 50, -1)))
                    if p:
                        q.append(p)
            if q:
                near = min((p - cam.translation).length for p in q)
                out.append([p for p in q if (p - cam.translation).length < near + 0.25])
        return out

    def marks_in_photo(name):
        """where those marks are in this photo (raw pixels at full size), written next to it for the finishing"""
        from bpy_extras.object_utils import world_to_camera_view as see
        w, h = sc.render.resolution_x, sc.render.resolution_y
        cam = sc.camera; at = cam.matrix_world.translation; out = []
        for M, q, other in SPOTS:
            if other:  # nose to the left: the same mark on the car's other side
                q = [V((-p.x, p.y, p.z)) for p in q]
            q = [M @ p for p in q]
            mid = sum(q, V()) / len(q); hit = seen(at, mid - at)
            if not hit or (hit - at).length < (mid - at).length - 0.12:
                continue
            u = [see(sc, cam, p) for p in q]
            x, y = [p.x * w for p in u], [(1 - p.y) * h for p in u]
            out.append([round(min(x)) - 3, round(min(y)) - 3, round(max(x)) + 3, round(max(y)) + 3])
        json.dump(out, open(RAW + '/%s_marks.json' % name, 'w')); json.dump([w, h], open(RAW + '/%s_size.json' % name, 'w'))
        print('NOTE marks', name, out)

    def strip(mine, b):
        """loose pieces wholly inside a box of the car taken away"""
        import bmesh
        lo, hi = np.array(b[0]), np.array(b[1])
        for o in mine:
            if not len(o.data.vertices):
                continue
            Q = G['world'](o); ok = ((Q >= lo) & (Q <= hi)).all(1)
            if not ok.any():
                continue
            root = G['pieces'](o.data, Q); bad = set(root[~ok])
            kill = [f.index for f in o.data.polygons if root[f.vertices[0]] not in bad]
            if kill:
                o.data = o.data.copy(); q = bmesh.new(); q.from_mesh(o.data); q.faces.ensure_lookup_table()
                bmesh.ops.delete(q, geom=[q.faces[i] for i in kill], context='FACES'); q.to_mesh(o.data); q.free()
                print('NOTE strip', o.name, len(kill))

    def grille_bars(mine):
        """the S680's upright bars where the cover plate was: copies of the last whole bar at the plate's side"""
        lo, hi = np.array((-0.165, -2.3, 0.37)), np.array((-0.140, -2.1, 0.63))
        for o in mine:
            if 'Chrome' not in o.name or 'phong7SG1' not in o.name:
                continue
            Q = G['world'](o); root = np.asarray(G['pieces'](o.data, Q)); ok = ((Q >= lo) & (Q <= hi)).all(1)
            whole = [q for q in set(root[ok]) if ok[root == q].all() and np.ptp(Q[root == q][:, 2]) > 0.15]
            if not whole:
                continue
            ids = np.nonzero(root == whole[0])[0]; at = {j: i for i, j in enumerate(ids)}; bar = Q[ids]
            faces = [f for f in o.data.polygons if f.vertices[0] in at]
            c, half, mid = bar[:, 0].mean(), 0.1435, -0.0085
            for i in range(1, 10):
                d = -half + 2 * half * i / 10; bow = 1 - (d / half) ** 2
                q = bar.copy()
                q[:, 0] = mid + d + (bar[:, 0] - c) * 0.85
                q[:, 1] -= 0.007 * bow
                q[:, 2] -= 0.015 * bow * (1 - (bar[:, 2] - 0.392) / 0.22)
                m = bpy.data.meshes.new('bar'); m.from_pydata(q.tolist(), [], [[at[v] for v in f.vertices] for f in faces]); m.update()
                m.materials.append(o.material_slots[faces[0].material_index].material)
                for f in m.polygons:
                    f.use_smooth = True
                m.use_auto_smooth = True; m.auto_smooth_angle = 0.7
                b = bpy.data.objects.new('bar', m); sc.collection.objects.link(b); b['own'] = 1
            back = mesh([(-0.137, -2.160, 0.38), (0.120, -2.160, 0.38), (0.120, -2.134, 0.615), (-0.137, -2.134, 0.615)], [(0, 1, 2, 3)], plain('behind', (0.004, 0.004, 0.005), 0.7), weld=False)
            back['own'] = 1
            print('NOTE bars', len(faces))
            return

    def black_top():
        """the S680's cream half in black too, a touch lighter than the lower half"""
        for m in {s.material for o in CARS['bentz_s680'][1] for s in o.material_slots if s.material}:
            if 'Mphong6SG1' in m.name:
                b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
                for l in list(b.inputs['Base Color'].links):
                    m.node_tree.links.remove(l)
                b.inputs['Base Color'].default_value = (0.022, 0.023, 0.027, 1)
                print('NOTE black', m.name)

    def car(cid, x=0, y=0, turn=-40, colour=None, real=False, tops=None, plate_png=None, plate_at=None):
        """a car of ours, debadged, on z = 0; turn: 0 = nose to the camera, -40 = three-quarter with the nose to the left"""
        src, root = C.SRC[cid]
        before = {o: o.hide_render for o in bpy.data.objects}
        (bpy.ops.import_scene.fbx if src.lower().endswith('.fbx') else bpy.ops.import_scene.gltf)(filepath=src)
        new = [o for o in bpy.data.objects if o not in before]
        if root:
            keep = set()
            for o in new:
                q = o
                while q:
                    if q.name.split('.')[0] == root:
                        keep.add(o)
                    q = q.parent
            for o in [o for o in new if o not in keep]:
                if not any(c in keep for c in o.children_recursive):
                    bpy.data.objects.remove(o)
            new = [o for o in bpy.data.objects if o not in before]
        top = bpy.data.objects.new('CAR' + cid, None); sc.collection.objects.link(top)
        for o in new:
            if o.parent is None or o.parent not in new:
                w = o.matrix_world.copy(); o.parent = top; o.matrix_world = w
        bpy.context.view_layer.update()
        C.CARS.setdefault(cid, {}).setdefault('front', '-y')
        os.environ['PICK'] = '0,0'
        G['shot'](cid, src, top.name)
        gone = lambda q: any(all(lo[i] - 0.03 <= sorted(p[i] for p in q)[len(q) // 2] <= hi[i] + 0.03 for i in range(3)) for lo, hi in STRIP.get(cid, []))
        spots = [q for q in marks_of(cid) if not gone(q)]
        for b in STRIP.get(cid, []):
            strip([o for o in new if o.type == 'MESH' and not o.hide_render], b)
        if cid == 'bentz_s680':
            grille_bars([o for o in new if o.type == 'MESH' and not o.hide_render]); bpy.context.view_layer.update()
        for o in [o for o in bpy.data.objects if o.name.startswith('STU')]:
            bpy.data.objects.remove(o)
        for o, h in before.items():
            o.hide_render = h
        mine = [o for o in new if o.type == 'MESH' and not o.hide_render]
        for m in {s.material for o in mine for s in o.material_slots if s.material}:
            t = m.node_tree
            if colour and t and any(n.type == 'OUTPUT_AOV' for n in t.nodes):
                for b in [b for b in t.nodes if b.type == 'BSDF_PRINCIPLED']:
                    b.inputs['Base Color'].default_value = (*(colour if max(colour) <= 1 else lin(colour)), 1)
        k = LONG[cid] / 4.4 if real else 1.0
        bpy.context.view_layer.update()
        if plate_png:
            number_plate(mine, plate_png, *plate_at)
        M = T(x, y, 0) @ R('Z', turn) @ S(k)
        for o in ([top] + [o for o in bpy.data.objects if o.get('own') == 1]):
            o.matrix_world = M @ o.matrix_world
            if 'own' in o:
                del o['own']; mine.append(o)
        CARS[cid] = (M, mine)
        SPOTS.extend((M, q, turn < 0) for q in spots)
        bpy.context.view_layer.update()
        return M, mine

    def number_plate(mine, png, up, w=0.36, h=0.172, lean=0.0, out=0.0):
        """on the car's nose (-y), its middle `up` metres over the ground, just in front of what is there"""
        front = 9.0
        for dz in np.linspace(-h / 2, h / 2, 15):
            for dx in np.linspace(-w / 2, w / 2, 37):
                p = seen((dx, -6, up + dz), (0, 1, 0))
                front = min(front, p.y if p else 9.0)
        printed('plate' + os.path.basename(png), png, 0.55, spec=0.12)
        m = T(0, front - 0.010 - out, up) @ R('X', 90 - lean)
        b = plate([rrect(w, h, 0.012)], 0.008, None, 0.002)
        b.data.materials.append(P.M(plain('platerim', (0.02, 0.02, 0.022), 0.35)))
        o = mesh([(-w / 2 + .004, -h / 2 + .004, 0), (w / 2 - .004, -h / 2 + .004, 0), (w / 2 - .004, h / 2 - .004, 0), (-w / 2 + .004, h / 2 - .004, 0)], [(0, 1, 2, 3)], 'plate' + os.path.basename(png), [(0, 0), (1, 0), (1, 1), (0, 1)], weld=False)
        for q, z in ((b, 0), (o, 0.0046)):
            q.matrix_world = m @ T(0, 0, z) @ q.matrix_world; q['own'] = 1

    # ------------------------------------------------------------ props
    def envelope(m, k=1.0, seed=0):
        """a brown pay envelope standing on its short edge, 1.0 wide x 1.75 high, notes out of its open top; faces -y"""
        printed('kraft', ART + '/envelope.png', 0.72, None, 0.25)
        plain('kraft_in', (0.30, 0.17, 0.08), 0.8)
        notes_look()
        rng = np.random.default_rng(seed)
        W, H, B = 1.0, 1.75, 0.20
        nx, nz = 24, 40
        out = []

        def skin(side):
            vs, fs, uv = [], [], []
            top = lambda x: H - (0.10 * math.exp(-(x / 0.16) ** 4) if side < 0 else -0.02)  # the thumb cut in front
            for j in range(nz + 1):
                for i in range(nx + 1):
                    a, b = i / nx * 2 - 1, j / nz
                    x = a * W / 2; z = b * top(x)
                    puff = (1 - abs(a) ** 6) * (1 - (1 - b) ** 5) * (0.80 + 0.20 * b)
                    y = side * (B / 2 * puff + 0.004) + 0.006 * sin(5 * a + 3 * b + seed) * puff
                    vs.append((x, y, z)); uv.append((0.5 + a / 2, z / H))
            for j in range(nz):
                for i in range(nx):
                    q = j * (nx + 1) + i; f = (q, q + 1, q + nx + 2, q + nx + 1)
                    fs.append(f if side < 0 else f[::-1])
            o = mesh(vs, fs, 'kraft', uv, smooth=60, weld=False)
            mod = o.modifiers.new('t', 'SOLIDIFY'); mod.thickness = 0.008; mod.offset = 0
            return o
        out += [skin(-1), skin(1)]
        # the notes: long side up, fanned a little
        n = 9
        for i in range(n):
            u = i / (n - 1)
            xs = np.linspace(-0.5, 0.5, 13)
            v, f, uv, sh, mi = sheets(rng, 1, 0.003, (0, 0), 0, xs, lambda x, _u: 0)
            o = object_of('n', v, f, uv, sh, mi, ['note', 'edge'])
            lean = (u - 0.5) * 7 + rng.normal(0, 0.8)
            up = 1.22 + 0.10 * (1 - abs(u - 0.45) * 1.6) + rng.uniform(-0.03, 0.03)
            o.matrix_world = T((u - 0.5) * 0.08, -0.030 + u * 0.060, up) @ R('Y', lean) @ R('X', rng.normal(0, 0.5)) @ R('X', 90) @ R('Z', 90)
            out.append(o)
        for o in out:
            o.matrix_world = m @ S(k) @ o.matrix_world
        return out

    def against(out, d):
        """slides a thing along d until it touches what is in the way"""
        bpy.context.view_layer.update()
        d = V(d).normalized(); gap = 9.0
        for o in out:
            for c in (o.data.vertices if len(o.data.vertices) < 4000 else o.data.vertices[::7]):
                w = o.matrix_world @ c.co
                p = seen(w, d, out)
                if p:
                    gap = min(gap, (p - w).length)
        put(out, T(*(d * (gap - 0.004)))); print('NOTE slid', round(gap, 3))

    def gold():
        return plain('gold', (0.86, 0.56, 0.20), 0.16, 1.0, 0.3)

    def post(x, y, h=0.98):
        g = gold()
        k = h / 0.98
        o = [lathe([(0, 0), (0.165, 0), (0.17, 0.008), (0.165, 0.018), (0.13, 0.030), (0.06, 0.050), (0.030, 0.075), (0.024, 0.10), (0.0235, 0.86), (0.036, 0.868), (0.036, 0.885), (0.026, 0.893), (0.026, 0.905), (0.040, 0.915)]
                   + [(0.047 * sin(a), 0.950 - 0.047 * cos(a)) for a in np.linspace(0.75, pi, 18)], g, 72, smooth=40)]
        return put(o, T(x, y, 0) @ S(k))

    def rope(a, b, sag=0.24, r=0.021):
        a, b = V(a), V(b)
        L = [a.lerp(b, t) - V((0, 0, sag * (1 - (2 * t - 1) ** 2))) for t in np.linspace(0, 1, 60)]
        def velvet(node, link, bs):
            bs.inputs['Base Color'].default_value = (0.13, 0.001, 0.004, 1); bs.inputs['Roughness'].default_value = 0.85
            bs.inputs['Specular'].default_value = 0.12
        sweep(L[3:-3], r, mat('velvet', velvet), seg=28)
        g = gold()
        for p in (L[:5], L[-5:]):
            sweep(p, r * 1.18, g, seg=28)

    def clock(m, k=1.0, at=(10, 9)):
        """a rally clock: steel bezel, crown on top, white dial, no name; radius 1, it looks to -y, its middle at the origin"""
        printed('dial', ART + '/dial.png', 0.45)
        st = plain('bezel', (0.74, 0.75, 0.78), 0.14, 1.0); bk = plain('ink', (0.010, 0.010, 0.012), 0.35); rd = plain('hand2', (0.75, 0.05, 0.008), 0.3, 0, 0.4)
        dk = plain('case', (0.03, 0.032, 0.036), 0.30, 0.6, 0.6)
        o = [lathe([(0, -0.34), (0.90, -0.34), (0.97, -0.30), (1.0, -0.22), (1.0, 0.02), (0.985, 0.05)], dk, 160),
             lathe([(1.0, -0.02), (1.075, 0.0), (1.09, 0.03), (1.085, 0.075), (1.05, 0.115), (0.985, 0.125), (0.945, 0.10), (0.925, 0.045), (0.92, 0.0)], st, 200, smooth=50)]
        n = 160
        vs = [(0, 0, 0.012)] + [(0.93 * cos(a), 0.93 * sin(a), 0.012) for a in np.linspace(0, 2 * pi, n, endpoint=False)]
        uv = [(0.5 + x / 2, 0.5 + y / 2) for x, y, _ in vs]
        o.append(mesh(vs, [(0, i + 1, (i + 1) % n + 1) for i in range(n)], 'dial', uv, weld=False))

        def hand(L, w, deg, z, m_, tail=0.14):
            h = plate([[(-w, -tail), (w, -tail), (w * 0.8, L * 0.9), (0, L), (-w * 0.8, L * 0.9)]], 0.018, m_, 0.004, z)
            return put(h, R('Z', -deg))
        hh, mm = at
        o += [hand(0.46, 0.040, (hh % 12 + mm / 60) * 30, 0.035, bk), hand(0.72, 0.028, mm * 6, 0.056, bk), hand(0.78, 0.010, 200, 0.076, rd, 0.22), cyl(0.055, 0.03, bk, z=0.07, ch=0.006), cyl(0.030, 0.02, rd, z=0.098, ch=0.004)]
        # the crown and its neck on top, a pusher beside it
        for deg, r, L in ((0, 0.17, 0.20), (-38, 0.085, 0.13)):
            q = [cyl(r * 0.62, 0.14, st, z=0), put(cyl(r, L, st, ch=0.02, seg=60), T(0, 0, 0.12))]
            if deg == 0:
                q += [put(box(0.018, 0.022, L * 0.86, st, 0.005), R('Z', a) @ T(r + 0.002, 0, 0.12 + L / 2)) for a in range(0, 360, 12)]
            o += put(q, R('Z', -deg) @ T(0, 0.99, -0.12) @ R('X', -90))

        def glass(node, link, b):
            b.inputs['Base Color'].default_value = (1, 1, 1, 1); b.inputs['Roughness'].default_value = 0.0; b.inputs['Alpha'].default_value = 0.06; b.inputs['Specular'].default_value = 1.0
        o.append(lathe([(0, 0.125)] + [(0.95 * sin(a), 0.125 - 0.04 * (1 - cos(a))) for a in np.linspace(0.1, pi / 2, 14)], mat('crystal', glass), 120, smooth=60))
        o = put(o, R('X', 90))
        # a dashboard foot: the rim sits in it
        foot = put(plate([[(-0.62, -1.30), (0.62, -1.30), (0.56, -1.14), (0.46, -0.99), (0.30, -0.93), (-0.30, -0.93), (-0.46, -0.99), (-0.56, -1.14)]], 0.46, plain('foot', (0.02, 0.021, 0.024), 0.5), 0.03), T(0, 0.10, 0) @ R('X', 90))
        return put(o + [foot], m @ S(k))

    def pallet(w, d, h):
        """a low skid of raw boards; gives its height"""
        W = HERE + '/build/materials/wood_raw/roblox/wood_raw_'

        def f(node, link, b):
            co = node('ShaderNodeTexCoord'); mp = node('ShaderNodeMapping'); link(co.outputs['Object'], mp.inputs[0]); mp.inputs['Scale'].default_value = (0.42, 0.42, 0.42)
            ob = node('ShaderNodeObjectInfo'); link(ob.outputs['Random'], mp.inputs['Location'])
            for file, to in (('color.jpg', 'Base Color'), ('roughness.png', 'Roughness')):
                t = node('ShaderNodeTexImage', image=bpy.data.images.load(W + file), projection='BOX', projection_blend=0.2)
                if to != 'Base Color':
                    t.image.colorspace_settings.name = 'Non-Color'
                link(mp.outputs[0], t.inputs[0])
                if to == 'Base Color':
                    hs = node('ShaderNodeHueSaturation'); hs.inputs['Value'].default_value = 1.45; hs.inputs['Saturation'].default_value = 0.62
                    link(t.outputs[0], hs.inputs['Color']); link(hs.outputs[0], b.inputs[to])
                    q = node('ShaderNodeBump'); q.inputs['Strength'].default_value = 0.4; q.inputs['Distance'].default_value = 0.02
                    link(t.outputs[0], q.inputs['Height']); link(q.outputs[0], b.inputs['Normal'])
                else:
                    link(t.outputs[0], b.inputs[to])
        wd = mat('wood', f)
        t, n = 0.075, 7
        for y in (-d / 2 + 0.16, 0, d / 2 - 0.16):
            put(box(w, 0.26, h - t - 0.002, wd, 0.012), T(0, y, (h - t) / 2))
        bw = w / n
        for i in range(n):
            put(box(bw - 0.075, d, t, wd, 0.010), T(-w / 2 + bw * (i + 0.5), rnd.uniform(-0.012, 0.012), h - t / 2) @ R('Z', rnd.uniform(-0.2, 0.2)))
        return h

    # ------------------------------------------------------------ light and camera
    def lamp(at, to, wide, tall, watts, col=(1, 1, 1), spin=None):
        l = bpy.data.lights.new('L', 'AREA'); l.shape, l.size, l.size_y, l.energy, l.color = 'RECTANGLE', wide, tall, watts, col
        o = bpy.data.objects.new('L', l); sc.collection.objects.link(o)
        o.location = at
        o.rotation_euler = (V(to) - V(at)).to_track_quat('-Z', 'Y').to_euler() if spin is None else (0, 0, math.radians(spin))
        return o

    def room(v, col=(0.42, 0.46, 0.52)):
        w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
        bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (*col, 1); bg.inputs[1].default_value = v

    def camera(at, to, lens, size, shift=(0, 0)):
        cd = bpy.data.cameras.new('c'); cd.lens = lens; cd.shift_x, cd.shift_y = shift
        cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam); sc.camera = cam
        cam.location = at; cam.rotation_euler = (V(to) - V(at)).to_track_quat('-Z', 'Y').to_euler()
        sc.render.resolution_x, sc.render.resolution_y = size

    def car_studio(cars, wide=1.0, top=520, rims=420, fill=1.0, r=0.06, warm=1.0):
        """studio_car.py's light: a long box over every car along its own length, a strip at each side of the camera, two rims behind"""
        for x, y, turn in cars:
            lamp((x, y + 0.7, 3.4 + 0.62), (x, y, 0), 1.5, 7.5, top, spin=turn)
        k = wide
        lamp((-5.5 * k, -2.2, 2.1), (0, 0, 0.6), 0.55 * k, 5, 150 * k * fill)
        lamp((5.5 * k, -2.6, 1.8), (0, 0, 0.6), 0.45 * k, 4.5, 80 * k * fill)
        lamp((-3.4 * k, 5 * k, 3.0), (0, 0, 0.6), 1.2 * k, 4, rims * k * k * warm, (1, 0.86, 0.68) if warm > 0.4 else (1, 0.96, 0.92))
        lamp((3.4 * k, 5 * k, 3.0), (0, 0, 0.6), 1.2 * k, 4, rims * k * k, (0.72, 0.86, 1))
        lamp((0, -7, 1.1), (0, 0, 0.6), 5, 0.5, 40 * fill)
        room(r)

    LAYERS = []

    def layers(cars, at, warm=(1, 1, 1)):
        """a group: every car is lit and photographed alone (its own studio round it, as in the single photos; the others stay as the black
        shapes in front of it and as reflections), then the photos are laid together"""
        for (cid,), (x, y, t), w in zip(cars, at, warm):
            before = set(sc.objects)
            car_studio([(0, 0, t)], warm=w)
            mine = [o for o in sc.objects if o not in before]
            for o in mine:
                o.location += V((x, y, 0))
            LAYERS.append((cid, mine))

    def cash_light(c=(0, 0, 0.6), k=1.0):
        c = V(c)
        L = lambda v, w, t, e, col=(1, 1, 1): lamp(c + V(v) * k, c, w * k, t * k, e * k * k, col)
        L((-5.0, -3.4, 7.0), 4.5, 4.5, 900)  # the key: soft, from the top left
        L((-1.0, 2.0, 8.5), 6, 3, 420)
        L((7.0, -3.5, 2.6), 1.2, 6, 210)
        L((-6.5, 6.5, 3.6), 2, 6, 620, (1, 0.84, 0.64))
        L((7.0, 6.0, 3.6), 2, 6, 620, (0.68, 0.84, 1))
        L((0, -9, 0.4), 7, 0.8, 90)
        room(0.10)

    def cash_camera():
        az, el, d = math.radians(33), math.radians(24), 21.0
        to = V((0, 0, 1.15))
        camera(to + V((sin(az) * cos(el), -cos(az) * cos(el), sin(el))) * d, to, 85, (2200, 1760))

    # ------------------------------------------------------------ the pictures
    def cash_4():
        lay(-0.16, 0.42, 0, 6); lay(0.10, -0.42, 0, -5)
        lay(0.02, 0.0, 1, 27)
        leaning(-0.72, -1.02, -12, 33)
        cash_light(); cash_camera()

    def cash_13():
        bricks(2, 1, 3)
        lay(0.12, 0.05, 3, 21)
        cash_light(); cash_camera()

    def cash_38():
        bricks(2, 2, 4)
        for x in (-0.765, 0.765):
            for s in (-0.383, 0.383):
                lay(x - 0.0, 0.765 + s, 4, 0)
        lay(-0.60, -0.62, 4, -17)
        leaning(1.05, -2.02, 13, 38)
        cash_light(); cash_camera()

    def cash_80():
        bricks(2, 2, 9)
        for x in (-0.765, 0.765):
            for s in (-0.383, 0.383):
                lay(x, 0.765 + s, 9, 0)
        for s in (-0.383, 0.383):
            lay(-0.765 + s, -0.765, 9, 90)
        lay(0.72, -0.70, 9, 24)
        leaning(-0.95, -2.04, -9, 40)
        cash_light(); cash_camera()

    def cash_180():
        h = pallet(4.86, 3.32, 0.42)
        old = set(bpy.data.objects)
        bricks(3, 2, 14)
        for x in (-1.53, 0):
            for s in (-0.383, 0.383):
                lay(x, 0.765 + s, 14, 0)
        for s in (-0.383, 0.383):
            lay(1.53 + s, 0.765, 14, 90)
        for s in (-0.383, 0.383):
            lay(-1.53 + s, -0.765, 14, 90)
        lay(-0.02, -0.66, 14, 19); lay(1.40, -0.58, 14, -22); lay(0.10, 0.62, 15, -13); lay(-1.35, 0.70, 15, 17)
        for o in [o for o in bpy.data.objects if o not in old]:
            o.matrix_world = T(0, 0, h + 0.003) @ o.matrix_world
        cash_light(); cash_camera()

    def boost():
        lay(-1.02, -0.58, 0, 14); lay(0.52, -0.62, 0, 30); lay(-0.98, -0.52, 1, 40); lay(1.22, 0.42, 0, 16)
        clock(T(-0.36, 0.58, 1.28 * 0.80) @ R('Z', 27), 0.80)
        cash_light(); cash_camera()

    ORANGE = (0.75, 0.13, 0.005)

    # The passes (25 Dec): what a pass gives, never a car: a judge said children read a car on the card as a car they get.
    UX, VX = (cos(math.radians(33)), sin(math.radians(33))), (sin(math.radians(33)), -cos(math.radians(33)))  # right and near, as cash_camera sees them

    def spot(right, near=0.0):
        return UX[0] * right + VX[0] * near, UX[1] * right + VX[1] * near

    def cash2x():
        """the same stack twice"""
        for s in (-1.18, 1.18):
            x, y = spot(s)
            rnd.seed(11)
            bricks(1, 1, 8, x, y)
            lay(x + 0.02, y - 0.05, 8, 18)
        cash_light(k=1.15); cash_camera()

    def doublepay():
        """two pay envelopes, full"""
        for r, n, turn, s in ((-0.82, -0.10, 24, 3), (0.72, 0.28, 40, 8)):
            x, y = spot(r, n)
            envelope(T(x, y, 0) @ R('Z', turn), 1.32, s)
        cash_light(k=1.1); cash_camera()

    def sign(png, w, m):
        """a number plate standing at m on a low black foot, its face to -y"""
        h = w * 0.478
        printed('sign' + os.path.basename(png), png, 0.38, (1.0, 0.66, 0.20), spec=0.35)  # (gold letters)
        rim, foot = plain('platerim', (0.02, 0.02, 0.022), 0.35), plain('platefoot', (0.015, 0.016, 0.018), 0.30, 0.2, 0.5)
        up = m @ T(0, 0, 0.10) @ R('X', -9)
        put([plate([rrect(w, h, 0.07)], 0.05, rim, 0.012)], up @ T(0, 0, h / 2) @ R('X', 90))
        put([mesh([(-w / 2 + .03, -h / 2 + .03, 0), (w / 2 - .03, -h / 2 + .03, 0), (w / 2 - .03, h / 2 - .03, 0), (-w / 2 + .03, h / 2 - .03, 0)], [(0, 1, 2, 3)], 'sign' + os.path.basename(png), [(0, 0), (1, 0), (1, 1), (0, 1)], weld=False)], up @ T(0, 0, h / 2) @ R('X', 90) @ T(0, 0, 0.054))
        put([box(w * 0.62, 0.46, 0.13, foot, 0.03, (0, 0.02, 0.065))], m)

    def vip():
        """the VIP plate behind a gold rope"""
        x, y = spot(0, -0.35)
        sign(ART + '/plate_vip.png', 2.75, T(x, y, 0.0) @ R('Z', 28))
        ends = [spot(-2.05, 0.35), spot(2.05, 0.35)]
        for p in ends:
            post(*p, 1.62)
        far = spot(-1.75, -1.75), spot(1.75, -1.75)
        for p in far:
            post(*p, 1.62)
        for a, b in ((ends[0], far[0]), (ends[1], far[1]), (far[0], far[1])):
            rope((*a, 1.42), (*b, 1.42), 0.40, 0.050)
        cash_light(k=1.15); cash_camera()

    def passes3():
        """the three together"""
        x, y = spot(-2.15, -0.55)
        bricks(1, 1, 9, x, y); lay(x, y - 0.05, 9, 18)
        for r, n, turn, s in ((-0.30, -0.75, 24, 3), (1.05, -0.62, 40, 8)):
            x, y = spot(r, n)
            envelope(T(x, y, 0) @ R('Z', turn), 1.25, s)
        x, y = spot(1.05, 0.95)
        sign(ART + '/plate_vip.png', 2.30, T(x, y, 0) @ R('Z', 28))
        x, y = spot(-1.30, 0.85)
        lay(x, y, 0, 44); lay(x + 0.02, y, 1, 28)
        cash_light(k=1.3); cash_camera()

    def starter3():
        car('toyoka_ae86', 0, 0, 38, real=True, colour=(235, 236, 238))
        car('nisun_350z', -2.45, 3.7, 38, real=True, colour=(235, 120, 30))
        car('bnw_330i_g20', 2.45, 3.9, -38, real=True, colour=(40, 100, 200))
        layers([('toyoka_ae86',), ('nisun_350z',), ('bnw_330i_g20',)], [(0, 0, 38), (-2.45, 3.7, 38), (2.45, 3.9, -38)])
        camera((0, -9.5, 2.0), (0, 1.0, 0.75), 50, (2100, 1170))

    def launch():
        car('nisun_r34', 0, 0, -40, (58, 30, 92), plate_png=ART + '/plate_launch.png', plate_at=(0.315, 0.42, 0.20))
        lamps_on(-0.66, 0.66)
        for m in {s.material for o in CARS['nisun_r34'][1] for s in o.material_slots if s.material}:
            if any(n.type == 'OUTPUT_AOV' for n in m.node_tree.nodes):
                flip(m)
        car_studio([(0, 0, -40)], warm=0.35)  # (the bare carbon bonnet goes white under the full warm lamp)
        camera((0, -7.6, 0.95), (0, 0, 0.62), 50, (2000, 1125))

    def lamps_on(*xs, up=0.62, y=-1.98):
        for x in xs:
            l = bpy.data.lights.new('h', 'POINT'); l.energy, l.shadow_soft_size, l.color = 25, 0.05, (0.86, 0.93, 1)
            o = bpy.data.objects.new('h', l); sc.collection.objects.link(o); o.location = CARS['nisun_r34'][0] @ V((x, y, up))

    def flip(m):
        """metallic paint: deep purple from the front, blue-violet where it turns away"""
        t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED')
        lw = t.nodes.new('ShaderNodeLayerWeight'); lw.inputs[0].default_value = 0.35
        mx = t.nodes.new('ShaderNodeMixRGB'); mx.inputs[1].default_value = (*lin((66, 24, 86)), 1); mx.inputs[2].default_value = (*lin((66, 42, 140)), 1)
        t.links.new(lw.outputs['Facing'], mx.inputs[0]); t.links.new(mx.outputs[0], b.inputs['Base Color'])
        b.inputs['Metallic'].default_value = 0.75; b.inputs['Roughness'].default_value = 0.30

    # ------------------------------------------------------------ run
    pics = {k: v for k, v in locals().items() if k in ALL}
    for name in names:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        sc = bpy.context.scene
        P.sc = sc
        for d in (P.MATS, CARS):
            d.clear()
        KINDS.clear(); G['GLASS'].clear(); SPOTS.clear(); LAYERS.clear(); COUNT[0] = 0; rnd.seed(7)
        GAIN[0] = 0.60 if name in ('starter3', 'launch') else 1.0
        kinds()
        pics[name]()
        for o in [q for k in KINDS for q in k]:
            bpy.data.objects.remove(o)
        bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, 0)); fl = bpy.context.object; fl.is_shadow_catcher = True; fl.name = 'FLOOR'
        r = sc.render
        size = r.resolution_x, r.resolution_y
        P.setup(64, 40 if draft else 320)
        r.resolution_x, r.resolution_y = size
        if draft:
            r.resolution_percentage = 50
        sc.cycles.transparent_max_bounces = 24
        sc.view_layers[0].use_pass_object_index = True
        sc.use_nodes = True
        t = sc.node_tree
        rl = next(n for n in t.nodes if n.type == 'R_LAYERS')
        f = t.nodes.new('CompositorNodeOutputFile'); f.base_path = RAW
        f.format.file_format = 'PNG'; f.format.color_mode = 'BW'; f.format.color_depth = '8'
        f.format.color_management = 'OVERRIDE'; f.format.view_settings.view_transform = 'Raw'
        k = t.nodes.new('CompositorNodeMath'); k.operation = 'MULTIPLY'; k.inputs[1].default_value = 0.25
        t.links.new(rl.outputs['IndexOB'], k.inputs[0]); t.links.new(k.outputs[0], f.inputs[0])
        marks_in_photo(name)
        print('BUNDLES', name, COUNT[0], 'triangles', sum(len(o.data.loop_triangles) or len(o.data.polygons) * 2 for o in sc.objects if o.type == 'MESH' and not o.hide_render), flush=True)
        first = LAYERS[0][0] if LAYERS else None
        for old in [q for q in os.listdir(RAW) if q.startswith((name + '.', name + '_L', name + '_i'))]:
            os.remove(RAW + '/' + old)
        for j, (cid, lights) in enumerate(LAYERS or [(None, [])]):
            others = {o: c for c, (_, q) in CARS.items() for o in q}
            for o in sc.objects:
                if o.type == 'LIGHT' and LAYERS:
                    o.hide_render = o not in lights
                if o.type in ('MESH', 'FONT') and o is not fl:
                    mine = not LAYERS or others.get(o, first) == cid  # (what is no car goes with the front one)
                    o.pass_index = 1 if mine else 2
                    o.is_holdout = not mine
            tag = '_L%d' % j if LAYERS else ''
            r.filepath = RAW + '/%s%s.png' % (name, tag)
            f.file_slots[0].path = name + (tag or '_') + 'i#'
            bpy.ops.render.render(write_still=True)
        print('SHOT', name, flush=True)


# ---------------------------------------------------------------- plain Python
def render(names, draft):
    import shop_art
    os.makedirs(RAW, exist_ok=True)
    if not os.path.exists(ART + '/envelope.png') or os.path.getmtime(ART + '/envelope.png') < os.path.getmtime(shop_art.__file__):
        shop_art.all_of(ART)
    for n in names:  # one at a time, the lock given back between them
        while True:
            try:
                os.mkdir(LOCK); break
            except FileExistsError:
                time.sleep(3)
        try:
            q = subprocess.run([C.BLENDER, '-b', '--factory-startup', '--python-exit-code', '3', '--python', os.path.abspath(__file__), '--', json.dumps([[n], draft])], capture_output=True, text=True, encoding='utf-8', errors='replace')
        finally:
            os.rmdir(LOCK)
        open(OUT + '/%s.log' % n, 'w', encoding='utf-8').write(q.stdout + q.stderr)
        print(n, 'ok' if q.returncode == 0 and 'SHOT ' + n in q.stdout else 'FAILED\n' + (q.stdout + q.stderr)[-1800:], *[l for l in q.stdout.splitlines() if l.startswith(('BUNDLES', 'NOTE'))], flush=True)


MARKS = {'launch': [[1044, 668, 1058, 686]]}  # maker marks left in a photo: boxes of the raw picture (x0, y0, x1, y1 and maybe dx, dy = copy from there), painted out
CARD = dict(cash_4=110, cash_13=110, cash_38=110, cash_80=110, cash_180=180, cash2x=190, doublepay=150, vip=190, starter3=190, passes3=266, boost=110, launch=266)


def cut_out(n):
    """the raw photo cut to its subject: marks painted out, the shadow fading away before the edge; premultiplied floats"""
    import cv2
    import numpy as np
    from PIL import Image
    load = lambda f: np.array(Image.open(RAW + '/' + f).convert('RGBA')).astype(np.float32) / 255
    index = lambda f: np.round(np.array(Image.open(RAW + '/' + f).convert('L')) / 63.75).astype(int)
    if os.path.exists(RAW + '/%s.png' % n):
        a, m = load(n + '.png'), index(n + '_i1.png') == 1
    else:  # a group: each car's own photo, holes where the others stand
        L = [(load('%s_L%d.png' % (n, j)), index('%s_L%di1.png' % (n, j))) for j in range(9) if os.path.exists(RAW + '/%s_L%d.png' % (n, j))]
        body = np.any([i > 0 for _, i in L], 0)
        near = cv2.dilate(body.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
        al = np.stack([q[..., 3] for q, _ in L]); pre = np.stack([q[..., :3] * q[..., 3:] for q, _ in L])
        total = np.where(near, np.minimum(al.sum(0), 1), al.max(0))
        a = np.dstack([np.clip(pre.sum(0) / np.maximum(total, 1e-3)[..., None], 0, 1), total]); m = body
    rgb, al = a[..., :3].copy(), a[..., 3].copy()
    f = RAW + '/%s_marks.json' % n
    full = json.load(open(RAW + '/%s_size.json' % n))
    s = a.shape[1] / full[0]
    for b in (json.load(open(f)) if os.path.exists(f) else []) + MARKS.get(n, []):
        b = [round(v * s) for v in b]
        if min(b) >= 0 and b[2] - b[0] > 2 and b[3] - b[1] > 2:
            C.fill(rgb, b)
    ys, xs = np.nonzero(m & (al > 0.3))
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    big = max(x1 - x0, y1 - y0)
    pad, low = round(big * 0.006) + 1, round(big * 0.020)
    near = cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    far = cv2.distanceTransform((~near).astype(np.uint8), cv2.DIST_L2, 5) / (0.055 * big)
    H, W = al.shape
    X = np.minimum(np.arange(W) - (x0 - pad), (x1 + pad) - 1 - np.arange(W))[None, :] / (0.030 * big)
    Y = ((y1 + low) - 1 - np.arange(H))[:, None] / (0.018 * big)
    f = np.clip(1 - far, 0, 1) ** 1.3 * np.clip(X, 0, 1) * np.clip(Y, 0, 1)
    al = np.where(near, al, al * f)
    pre = np.dstack([rgb * al[..., None], al])
    return pre[max(0, y0 - pad):y1 + low, max(0, x0 - pad):x1 + pad], near, (x0, y0, x1, y1)


def finish(names):
    import cv2
    import numpy as np
    from PIL import Image, ImageEnhance, ImageFilter
    os.makedirs(DEST, exist_ok=True)
    for n in names:
        p, _, box = cut_out(n)
        ref = cut_out('cash_180')[0] if n.startswith('cash_') else p  # the packs keep one scale
        k = min(1000 / max(ref.shape[:2]), 1)
        size = (round(p.shape[1] * k), round(p.shape[0] * k))
        p = np.dstack([np.array(Image.fromarray(np.ascontiguousarray(p[..., c], np.float32), 'F').resize(size, Image.LANCZOS)) for c in range(4)])
        al = np.clip(p[..., 3], 0, 1); al[al < 0.008] = 0
        rgb = np.clip(p[..., :3] / np.maximum(al, 0.008)[..., None], 0, 1)
        # no dark or white rim: the clear pixels round the edge carry the colour next to them
        solid = (al > 0.5).astype(np.uint8)
        _, lab = cv2.distanceTransformWithLabels(1 - solid, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
        ys, xs = np.nonzero(solid); q = np.zeros(lab.max() + 1, int); q[lab[ys, xs]] = np.arange(len(ys))
        near = rgb[ys, xs][q[lab]]
        rgb = np.where((al == 0)[..., None], near, rgb)
        contrast, colour = LOOK.get(n.split('_')[0], (1.05, 1.10))
        rgb = np.clip(0.42 + (rgb - 0.42) * contrast, 0, 1)
        c = ImageEnhance.Color(Image.fromarray((rgb * 255).round().astype(np.uint8))).enhance(colour).filter(ImageFilter.UnsharpMask(1.0, 60, 2))
        im = Image.merge('RGBA', (*c.split(), Image.fromarray((al * 255).round().astype(np.uint8))))
        im.save(DEST + '/%s.png' % n, optimize=True)
        print(n, im.size, 'raw box', box)


LOOK = {'cash': (1.10, 1.25), 'boost': (1.08, 1.20), 'cash2x': (1.10, 1.25), 'doublepay': (1.10, 1.20), 'vip': (1.10, 1.15), 'passes3': (1.10, 1.20)}  # (contrast, colour)


def sheet():
    """all of them on the dark card: at the size on a phone (drawn 2 x, as a phone shows it), and whole"""
    from PIL import Image, ImageDraw
    navy, back = (27, 34, 52), (14, 17, 24)
    ims = {n: Image.open(DEST + '/%s.png' % n) for n in ALL if os.path.exists(DEST + '/%s.png' % n)}
    S = Image.new('RGB', (2100, 7000), back); d = ImageDraw.Draw(S)
    x, y, h = 16, 16, 0

    def show(n, w, tall):
        nonlocal x, y, h
        im = ims[n]
        s = min(w / im.width, tall / im.height, 1 if tall == 9999 and w == 9999 else 9)
        im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
        cw, ch = im.width + 24, im.height + 38
        if x + cw > 2084:
            x, y, h = 16, y + h + 14, 0
        d.rounded_rectangle((x, y, x + cw, y + ch), 8, fill=navy, outline=(52, 62, 86))
        S.paste(im, (x + 12, y + 10), im)
        d.text((x + 10, y + ch - 20), '%s  %d px' % (n, im.width), fill=(170, 178, 195))
        x += cw + 14; h = max(h, ch)
    for f in (1, 2):
        for n in ims:
            show(n, CARD[n] * f, 9999)
        x, y, h = 16, y + h + 26, 0
    for n in ims:
        show(n, 9999, 9999)
    S.crop((0, 0, 2100, y + h + 16)).save(HERE + '/build/swarm/money/shop_photos_sheet.jpg', quality=92)


if __name__ == '__main__':
    try:
        import bpy  # noqa: F401
    except ImportError:
        a = sys.argv[2:]
        names = [n for n in a if n in ALL] or (ALL if 'all' in a else [])
        if sys.argv[1] == 'render':
            render(names, 'draft' in a)
        elif sys.argv[1] == 'finish':
            finish(names)
        elif sys.argv[1] == 'sheet':
            sheet()
    else:
        in_blender(*json.loads(sys.argv[sys.argv.index('--') + 1]))
