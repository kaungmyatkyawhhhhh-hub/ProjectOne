"""job_photos.py: the product photos of the JOBS cards, two bars of the main menu and the wheel's crate (24 Dec 2026), taken in the same
studio as the Robux shop's photos: everything (cars, paint, glass, marks cut out, lamps, camera, cut-out, finish) is shop_photos.py's;
only the seven pictures and their props are here.
  python tools/ui_pack/job_photos.py render <picture ...|all> [draft]   Blender, one at a time (takes build/swarm/heavy.lock) -> OUT/raw
  python tools/ui_pack/job_photos.py finish <picture ...|all>           -> imports/ui_pack/jobphotos/<picture>.png
  python tools/ui_pack/job_photos.py sheet                              -> imports/ui_pack/jobphotos/sheet.jpg
Pictures: job_delivery job_taxi job_police job_tea menu_house menu_garage wheel_crate
The cleaned car files come from: python tools/ui_pack/car_photos.py glb"""
import ast
import json
import math
import os
import sys

os.environ.setdefault('SHOPPHOTOS', 'C:/Users/kaung/AppData/Local/Temp/claude/s/577480529949/scratchpad/jobphotos')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shop_photos as SP

HERE, C = SP.HERE, SP.C
DEST = HERE + '/imports/ui_pack/jobphotos'
JOBS = 'job_delivery job_taxi job_police job_tea menu_house menu_garage wheel_crate'.split()
CARD_BG = (18, 24, 38)

C.SRC['hiace'] = (HERE + '/imports/sync/traffic_cars/Traffic_C_hiace.glb', None)
C.CARS['hiace'] = dict(paint='(?!)', front='+y', dark_lamps=True)
# (the big lamps stood as hard white sheets in its flat windscreen)
C.CARS['toyoka_chaser']['mat']['whindow'] = {'Specular': 0.22, 'Roughness': 0.20}
C.CARS['toyoka_chaser']['mat']['rim1|uchromar'] = {'Roughness': 0.24}
for _c, _g in (('lambrini_svj', 'A_GLASS'), ('nisun_r34', 'r34_glass'), ('bnw_330i_g20', 'MI_Glass')):
    C.CARS[_c].setdefault('mat', {})[_g] = {'Specular': 0.35, 'Roughness': 0.16}
SP.LONG.update(hiace=4.84, toyoka_chaser=4.75, nisun_gtr=4.67)


# ---------------------------------------------------------------- the printed things
def art(out):
    """number plates, the parcels' label (lines and bars only, no words)"""
    import numpy as np
    from PIL import Image, ImageDraw
    import shop_art
    os.makedirs(out, exist_ok=True)
    shop_art.all_of(out)
    shop_art.plate(out + '/plate_job_taxi.png', 'TAXI', None, True)
    shop_art.plate(out + '/plate_job_police.png', 'POLICE')
    rng = np.random.default_rng(3)
    im = Image.new('RGB', (900, 600), (238, 236, 228)); d = ImageDraw.Draw(im); ink = (34, 34, 38)
    d.rectangle((24, 24, 875, 575), outline=ink, width=9); d.line((24, 330, 875, 330), fill=ink, width=7)
    for y, w in ((90, 470), (150, 560), (210, 400), (270, 300)):
        d.rounded_rectangle((70, y, 70 + w, y + 24), 8, fill=ink)
    d.ellipse((700, 90, 820, 210), outline=ink, width=12); d.polygon([(760, 112), (792, 158), (728, 158)], fill=ink); d.rectangle((750, 156, 770, 188), fill=ink)
    x = 70
    while x < 820:
        w = int(rng.choice((5, 5, 9, 14)))
        d.rectangle((x, 368, x + w, 540), fill=ink); x += w + int(rng.choice((6, 8, 13)))
    im.save(out + '/label.png')


# ---------------------------------------------------------------- Blender
def in_blender(names, draft):
    """shop_photos' Blender half runs here as it is (its functions become ours); our pictures take the place of its own"""
    g = globals()
    g.update({k: v for k, v in vars(SP).items() if not k.startswith('__')}, names=names, draft=draft)
    half = next(n for n in ast.parse(open(SP.__file__, encoding='utf-8').read()).body if isinstance(n, ast.FunctionDef) and n.name == 'in_blender')
    exec(compile(ast.Module(half.body[:-1], []), SP.__file__, 'exec'), g)
    g['pics'] = {n: globals()[n] for n in JOBS}
    exec(compile(ast.Module(half.body[-1:], []), SP.__file__, 'exec'), g)  # its render loop


def surface(name, folder=None, scale=1.0, tint=(1, 1, 1), rough=(0.4, 0.6), coat=0.0, bump=0.3, sat=1.0, val=1.0, metal=0.0, spec=0.5, wear=None, dist=0.02, rot=(0, 0, 0)):
    """one of our photo materials (build/materials) laid on from the sides in the thing's own metres; tint times the picture. No folder: a plain
    colour with a little unevenness"""
    def f(node, link, b):
        co, mp = node('ShaderNodeTexCoord'), node('ShaderNodeMapping')
        link(co.outputs['Object'], mp.inputs[0]); mp.inputs['Scale'].default_value = (scale,) * 3; mp.inputs['Rotation'].default_value = [math.radians(v) for v in rot]
        link(node('ShaderNodeObjectInfo').outputs['Random'], mp.inputs['Location'])
        n = node('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 2.2; n.inputs['Detail'].default_value = 6; link(co.outputs['Object'], n.inputs['Vector'])
        r = node('ShaderNodeMapRange'); r.inputs['From Min'].default_value, r.inputs['From Max'].default_value = 0.3, 0.7
        r.inputs['To Min'].default_value, r.inputs['To Max'].default_value = rough; link(n.outputs['Fac'], r.inputs['Value']); link(r.outputs[0], b.inputs['Roughness'])
        out = None
        if folder:
            t = node('ShaderNodeTexImage', image=bpy.data.images.load(HERE + '/build/materials/%s/roblox/%s_color.jpg' % (folder, folder)), projection='BOX', projection_blend=0.15)
            link(mp.outputs[0], t.inputs[0])
            h = node('ShaderNodeHueSaturation'); h.inputs['Saturation'].default_value, h.inputs['Value'].default_value = sat, val; link(t.outputs[0], h.inputs['Color'])
            m = node('ShaderNodeMixRGB', blend_type='MULTIPLY'); m.inputs[0].default_value = 1; m.inputs[2].default_value = (*tint, 1); link(h.outputs[0], m.inputs[1]); out = m.outputs[0]
            q = node('ShaderNodeBump'); q.inputs['Strength'].default_value = bump; q.inputs['Distance'].default_value = dist
            link(t.outputs[0], q.inputs['Height']); link(q.outputs[0], b.inputs['Normal'])
        else:
            m = node('ShaderNodeMixRGB'); m.inputs[1].default_value = (*[v * 0.90 for v in tint], 1); m.inputs[2].default_value = (*[min(1, v * 1.06) for v in tint], 1); link(n.outputs['Fac'], m.inputs[0]); out = m.outputs[0]
        if wear:  # bare edges and dirt where the thing is rubbed: (colour, how much)
            ge = node('ShaderNodeNewGeometry'); ra = node('ShaderNodeMapRange'); link(ge.outputs['Pointiness'], ra.inputs['Value'])
            ra.inputs['From Min'].default_value, ra.inputs['From Max'].default_value = 0.52, 0.60
            mu = node('ShaderNodeMath', operation='MULTIPLY'); link(ra.outputs[0], mu.inputs[0]); link(n.outputs['Fac'], mu.inputs[1])
            k = node('ShaderNodeMath', operation='MULTIPLY', use_clamp=True); link(mu.outputs[0], k.inputs[0]); k.inputs[1].default_value = wear[1]
            m = node('ShaderNodeMixRGB'); link(k.outputs[0], m.inputs[0]); link(out, m.inputs[1]); m.inputs[2].default_value = (*wear[0], 1); out = m.outputs[0]
        link(out, b.inputs['Base Color'])
        for k, v in (('Metallic', metal), ('Clearcoat', coat), ('Clearcoat Roughness', 0.06), ('Specular', spec)):
            b.inputs[k].default_value = v
    return mat(name, f)


def lit(name, col, strength, base=None):
    """a thing that shines by itself"""
    def f(node, link, b):
        b.inputs['Base Color'].default_value = (*(base or col), 1); b.inputs['Emission'].default_value = (*col, 1); b.inputs['Emission Strength'].default_value = strength
        b.inputs['Roughness'].default_value = 0.35; b.inputs['Clearcoat'].default_value = 0.5
    return mat(name, f)


def lens(name, col, alpha=0.45):
    """coloured clear plastic"""
    def f(node, link, b):
        for k, v in (('Base Color', (*col, 1)), ('Roughness', 0.04), ('Alpha', alpha), ('Specular', 0.8), ('Clearcoat', 1.0)):
            b.inputs[k].default_value = v
    return mat(name, f)


def bulb(at, watts, col, size=0.05):
    l = bpy.data.lights.new('b', 'POINT'); l.energy, l.shadow_soft_size, l.color = watts, size, col
    o = bpy.data.objects.new('b', l); sc.collection.objects.link(o); o.location = at
    o.visible_glossy = o.visible_transmission = False  # (it would show as a disc in the windscreen)
    return o


def livery(cid, rules):
    """a second and third colour in the car's paint; a rule = (rgb, {'x': (from, to) of the distance to the middle line, 'y': (..), 'z': (..)}) in
    metres of the car at 4.4 m, nose to -y"""
    M, mine = CARS[cid]
    e = bpy.data.objects.new('livery', None); sc.collection.objects.link(e); e.matrix_world = M
    for m in {s.material for o in mine for s in o.material_slots if s.material}:
        t = m.node_tree
        if not any(n.type == 'OUTPUT_AOV' for n in t.nodes):
            continue
        b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED')
        co = t.nodes.new('ShaderNodeTexCoord'); co.object = e
        s = t.nodes.new('ShaderNodeSeparateXYZ'); t.links.new(co.outputs['Object'], s.inputs[0])
        ax = t.nodes.new('ShaderNodeMath'); ax.operation = 'ABSOLUTE'; t.links.new(s.outputs[0], ax.inputs[0])
        axis = {'x': ax.outputs[0], 'y': s.outputs[1], 'z': s.outputs[2]}
        out = t.nodes.new('ShaderNodeRGB'); out.outputs[0].default_value = b.inputs['Base Color'].default_value; out = out.outputs[0]
        for rgb, where in rules:
            on = None
            for k, (lo, hi) in where.items():
                c = t.nodes.new('ShaderNodeMath'); c.operation = 'COMPARE'; t.links.new(axis[k], c.inputs[0]); c.inputs[1].default_value = (lo + hi) / 2; c.inputs[2].default_value = (hi - lo) / 2
                if on:
                    q = t.nodes.new('ShaderNodeMath'); q.operation = 'MULTIPLY'; t.links.new(on, q.inputs[0]); t.links.new(c.outputs[0], q.inputs[1]); on = q.outputs[0]
                else:
                    on = c.outputs[0]
            x = t.nodes.new('ShaderNodeMixRGB'); t.links.new(on, x.inputs[0]); t.links.new(out, x.inputs[1]); x.inputs[2].default_value = (*lin(rgb), 1); out = x.outputs[0]
        t.links.new(out, b.inputs['Base Color'])


def roof(M, x0, x1, y0, y1):
    """the lowest point of the car's roof under a rectangle (car metres), so what stands on it never floats"""
    inv = M.inverted()
    return min((inv @ seen(M @ V((x, y, 3)), (0, 0, -1))).z for x in (x0, (x0 + x1) / 2, x1) for y in (y0, y1))


def words(text, size, m, ink, deep=0.002, font='C:/Windows/Fonts/arialbd.ttf'):
    t = bpy.data.curves.new('t', 'FONT'); t.body = text; t.align_x = t.align_y = 'CENTER'; t.size = size; t.extrude = deep
    t.font = bpy.data.fonts.load(font); t.materials.append(P.M(ink))
    x = bpy.data.objects.new('t', t); sc.collection.objects.link(x); x.matrix_world = m
    return x


# ---------------------------------------------------------------- props
def carton(m, w, d, h, seed=0, label=None, tape=(0.50, 0.30, 0.12), shade=1.0):
    """a taped cardboard box, its foot's middle at m's origin; two flaps meet on top, the tape runs over the gap and down both ends;
    label: 'front' (-y) or 'side' (+x)"""
    r = random.Random(seed)
    kraft = surface('kraft%d' % seed, None, 1, tuple(v * shade for v in (0.40, 0.235, 0.115)), (0.70, 0.88), spec=0.25)
    if not kraft + '_done' in P.MATS:  # the paper's fine ribs and fibres
        t = P.MATS[kraft].node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED')
        co = t.nodes.new('ShaderNodeTexCoord'); n = t.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 5; n.inputs['Detail'].default_value = 9
        wv = t.nodes.new('ShaderNodeTexWave'); wv.bands_direction = 'DIAGONAL'; wv.inputs['Scale'].default_value = 26; wv.inputs['Distortion'].default_value = 0.4
        t.links.new(co.outputs['Object'], n.inputs['Vector']); t.links.new(co.outputs['Object'], wv.inputs[0])
        ad = t.nodes.new('ShaderNodeMath'); ad.operation = 'MULTIPLY_ADD'; ad.inputs[1].default_value = 0.10; t.links.new(wv.outputs['Fac'], ad.inputs[0]); t.links.new(n.outputs['Fac'], ad.inputs[2])
        q = t.nodes.new('ShaderNodeBump'); q.inputs['Strength'].default_value = 0.22; q.inputs['Distance'].default_value = 0.012
        t.links.new(ad.outputs[0], q.inputs['Height']); t.links.new(q.outputs[0], b.inputs['Normal'])
        P.MATS[kraft + '_done'] = P.MATS[kraft]
    dark = plain('cartongap', (0.03, 0.018, 0.010), 0.9)

    def tapef(node, link, b):
        for k, v in (('Base Color', (*tape, 1)), ('Roughness', 0.22), ('Specular', 0.6), ('Clearcoat', 0.6)):
            b.inputs[k].default_value = v
    tp = mat('tape%.2f' % tape[0], tapef)
    f = 0.006  # the flaps' thickness
    out = [box(w, d, h - f, kraft, 0.006, (0, 0, (h - f) / 2), 2)]
    gap = 0.007
    for s in (-1, 1):
        q = box(w - 0.004, d / 2 - gap / 2 - 0.002, f, kraft, 0.002, (0, s * (d / 4 + gap / 4), h - f / 2 + 0.0004), 2)
        out.append(put(q, T(0, s * d / 2, h - f) @ R('X', s * r.uniform(0.0, 0.5)) @ T(0, -s * d / 2, -(h - f))))
    out.append(box(w * 0.98, gap * 1.4, 0.003, dark, 0, (0, 0, h - f + 0.0006)))
    # the tape: one bent strip, a hair over the paper
    tw, drop, e = 0.052, min(0.10, h * 0.32), 0.0022
    line = [(-w / 2 - e, h - drop), (-w / 2 - e, h - 0.004), (-w / 2 + 0.004, h + e + 0.001), (w / 2 - 0.004, h + e + 0.001), (w / 2 + e, h - 0.004), (w / 2 + e, h - drop)]
    vs = [(x, s * tw / 2, z) for x, z in line for s in (-1, 1)]
    o = mesh(vs, [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(len(line) - 1)], tp, smooth=20, weld=False)
    mo = o.modifiers.new('t', 'SOLIDIFY'); mo.thickness = 0.0010; mo.offset = 0
    out.append(o)
    if label:
        printed('label', ART + '/label.png', 0.5, spec=0.3)
        lw = min(0.24, (w if label == 'front' else d) * 0.52); lh = lw / 1.5
        q = box(lw, lh, 0.0012, plain('labeledge', (0.8, 0.79, 0.74), 0.6), 0)
        p = mesh([(-lw / 2, -lh / 2, 0.0010), (lw / 2, -lh / 2, 0.0010), (lw / 2, lh / 2, 0.0010), (-lw / 2, lh / 2, 0.0010)], [(0, 1, 2, 3)], 'label', [(0, 0), (1, 0), (1, 1), (0, 1)], weld=False)
        a, b = (w, d) if label == 'front' else (d, w)
        put([q, p], (R('Z', 0 if label == 'front' else 90)) @ T(a * r.uniform(-0.12, 0.12), -b / 2 - 0.0010, h * r.uniform(0.44, 0.52)) @ R('X', 90) @ R('Z', r.uniform(-2.5, 2.5)))
        out += [q, p]
    return put(out, m)


def taxi_lamp(M, y=0.12, w=0.60, d=0.20, h=0.200):
    """the lit roof lamp: a black foot with two magnets, a milky plastic hood, TAXI on both long faces"""
    z = roof(M, -w / 2, w / 2, y - d / 2, y + d / 2)
    bk = plain('lampfoot', (0.012, 0.012, 0.014), 0.4)
    inside = lit('taxiglow', (1.0, 0.70, 0.28), 0.95, (0.62, 0.50, 0.28))
    out = [box(w * 0.92, d * 0.92, 0.050, bk, 0.012, (0, 0, 0.020))]
    # the hood: a rounded box that gets narrower toward its top
    rings = []
    for t in np.linspace(0, 1, 15):
        q = max(0, (t - 0.80) / 0.20); inn = 0.028 * (1 - math.sqrt(max(0, 1 - q * q)))
        lx, ly = w * (1 - 0.07 * t) - 2 * inn, d * (1 - 0.42 * t) - 2 * inn
        rings.append([(x, yy, 0.046 + h * t) for x, yy in P.rrect(lx, ly, min(0.030, ly * 0.45), n=6)])
    out.append(P.loft(rings, inside, smooth=50))
    lean = math.degrees(math.atan(d * 0.21 / h))
    for s in (0, 180):
        out.append(words('TAXI', 0.215, R('Z', s) @ T(0, -(d / 2 - d * 0.21 * 0.48) - 0.001, 0.046 + h * 0.46) @ R('X', 90 - lean) , plain('taxiink', (0.006, 0.006, 0.007), 0.4)))
    put(out, M @ T(0, y, z))
    bulb(M @ V((0, y - 0.35, z + 0.30)), 2.2, (1, 0.78, 0.40), 0.10)
    CARS[next(c for c in CARS if CARS[c][0] == M)][1].extend(out)


def light_bar(M, y=0.12, w=1.12, d=0.25):
    """a police roof bar: two feet, a black tray, a red and a blue clear cover with lit lamps inside, a clear middle"""
    z = roof(M, -w * 0.42, w * 0.42, y - d / 2, y + d / 2)
    bk = plain('bartray', (0.012, 0.012, 0.014), 0.32, 0.0, 0.4); al = plain('baralu', (0.55, 0.56, 0.58), 0.25, 1.0)
    out = []
    for s in (-1, 1):
        out.append(box(0.045, d * 0.72, 0.075, bk, 0.010, (s * w * 0.40, 0, 0.030)))
    f = 0.058
    out.append(P.plate([P.rrect(w, d, d * 0.42, n=12)], 0.030, bk, 0.007, f + 0.015))
    out.append(P.plate([P.rrect(w * 0.985, d * 0.955, d * 0.40, n=12)], 0.008, al, 0.002, f + 0.033))
    for s, col, on in ((-1, (0.75, 0.004, 0.006), (1.0, 0.03, 0.02)), (1, (0.006, 0.05, 0.85), (0.04, 0.16, 1.0))):
        nm = 'r' if s < 0 else 'b'
        ln, gl = lens('barlens' + nm, col, 0.42), lit('barled' + nm, on, 13.0)
        half = (w * 0.985) / 2 - 0.115
        L = [(x + s * 0, yy) for x, yy in P.rrect(w * 0.985, d * 0.94, d * 0.40, n=12)]
        keep = [(max(s * x, 0.115) * s, yy) for x, yy in L]
        ded = [p for i, p in enumerate(keep) if p != keep[i - 1]]
        out.append(P.plate([ded], 0.078, ln, 0.016, f + 0.037 + 0.039))
        for i in range(4):
            x = s * (0.115 + half * (i + 0.5) / 4)
            for q in (-1, 1):
                if i < 3 or abs(q) < 2:
                    out.append(box(half / 4 * 0.74, 0.022, 0.036, gl, 0.004, (x * (0.985 if i == 3 else 1), q * d * (0.30 if i < 3 else 0.17), f + 0.037 + 0.032)))
        bulb(M @ V((s * 0.36, y - 0.30, z + 0.26)), 7, on, 0.08); bulb(M @ V((s * 0.42, y + 0.05, z + 0.42)), 4, on, 0.10)
    clear = lens('barclear', (0.62, 0.66, 0.70), 0.35)
    out.append(P.plate([P.rrect(0.222, d * 0.90, 0.012)], 0.070, clear, 0.010, f + 0.037 + 0.035))
    out.append(box(0.15, d * 0.5, 0.040, al, 0.008, (0, 0, f + 0.037 + 0.021)))
    put(out, M @ T(0, y, z))
    CARS[next(c for c in CARS if CARS[c][0] == M)][1].extend(out)


# ---------------------------------------------------------------- the tea shop table
def wood(name, dark, pale, coat=0.5, rough=(0.25, 0.42), along='x', fine=1.0):
    """planed boards: grain along the board's own long side, a few darker streaks, varnish worn dull in places"""
    def f(node, link, b):
        co, ob, mp = node('ShaderNodeTexCoord'), node('ShaderNodeObjectInfo'), node('ShaderNodeMapping')
        link(co.outputs['Object'], mp.inputs[0]); link(ob.outputs['Random'], mp.inputs['Location'])
        mp.inputs['Scale'].default_value = (0.35 * fine, 5.5 * fine, 5.5 * fine) if along == 'x' else (5.5 * fine, 5.5 * fine, 0.35 * fine)
        n = node('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 1.6; n.inputs['Detail'].default_value = 8; n.inputs['Distortion'].default_value = 0.6; link(mp.outputs[0], n.inputs['Vector'])
        n2 = node('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value = 9; n2.inputs['Detail'].default_value = 4; link(mp.outputs[0], n2.inputs['Vector'])
        r = node('ShaderNodeValToRGB'); e = r.color_ramp.elements; e[0].position, e[1].position = 0.30, 0.70
        e[0].color, e[1].color = (*dark, 1), (*pale, 1); e.new(0.5).color = (*[(a + 2 * q) / 3 for a, q in zip(dark, pale)], 1); link(n.outputs['Fac'], r.inputs[0])
        m = node('ShaderNodeMixRGB', blend_type='MULTIPLY'); m.inputs[0].default_value = 0.45; link(r.outputs[0], m.inputs[1]); link(n2.outputs['Color'], m.inputs[2])
        tone = node('ShaderNodeMapRange'); link(ob.outputs['Random'], tone.inputs['Value']); tone.inputs['To Min'].default_value, tone.inputs['To Max'].default_value = 0.80, 1.15  # every board its own shade
        h = node('ShaderNodeHueSaturation'); link(tone.outputs[0], h.inputs['Value']); link(m.outputs[0], h.inputs['Color']); link(h.outputs[0], b.inputs['Base Color'])
        w = node('ShaderNodeTexNoise'); w.inputs['Scale'].default_value = 1.1; w.inputs['Detail'].default_value = 5; link(co.outputs['Object'], w.inputs['Vector'])
        rr = node('ShaderNodeMapRange'); link(w.outputs['Fac'], rr.inputs['Value']); rr.inputs['From Min'].default_value, rr.inputs['From Max'].default_value = 0.35, 0.65
        rr.inputs['To Min'].default_value, rr.inputs['To Max'].default_value = rough; link(rr.outputs[0], b.inputs['Roughness'])
        q = node('ShaderNodeBump'); q.inputs['Strength'].default_value = 0.18; q.inputs['Distance'].default_value = 0.02; link(n2.outputs['Fac'], q.inputs['Height']); link(q.outputs[0], b.inputs['Normal'])
        b.inputs['Clearcoat'].default_value = coat; b.inputs['Clearcoat Roughness'].default_value = 0.12
    return mat(name, f)


def china(name, ring, bands, radial=False):
    """white glazed china with painted rings: bands of height (cup) or of radius (saucer, plate) in the thing's own units"""
    def f(node, link, b):
        s = node('ShaderNodeSeparateXYZ'); link(node('ShaderNodeTexCoord').outputs['Object'], s.inputs[0])
        v = s.outputs[2]
        if radial:
            c = node('ShaderNodeCombineXYZ'); link(s.outputs[0], c.inputs[0]); link(s.outputs[1], c.inputs[1])
            n = node('ShaderNodeVectorMath', operation='LENGTH'); link(c.outputs[0], n.inputs[0]); v = n.outputs['Value']
        out = None
        for lo, hi in bands:
            q = node('ShaderNodeMath', operation='COMPARE'); link(v, q.inputs[0]); q.inputs[1].default_value, q.inputs[2].default_value = (lo + hi) / 2, (hi - lo) / 2
            if out:
                a = node('ShaderNodeMath', operation='ADD', use_clamp=True); link(out, a.inputs[0]); link(q.outputs[0], a.inputs[1]); out = a.outputs[0]
            else:
                out = q.outputs[0]
        m = node('ShaderNodeMixRGB'); link(out, m.inputs[0]); m.inputs[1].default_value = (0.78, 0.77, 0.73, 1); m.inputs[2].default_value = (*ring, 1); link(m.outputs[0], b.inputs['Base Color'])
        b.inputs['Roughness'].default_value = 0.12; b.inputs['Clearcoat'].default_value = 1.0
    return mat(name, f)


def smooth_prof(pts, step):
    """a lathe profile through these points, round"""
    return [(max(0, p.x), p.z) for p in P.dense(P.spline([(r, 0, z) for r, z in pts], 10), step)]


def dents(o, spots):
    """pushes a sheet-metal thing in at (point, how wide, how deep)"""
    me = o.data; me.calc_normals_split() if hasattr(me, 'calc_normals_split') else None
    n = len(me.vertices); co, no = np.empty(n * 3), np.empty(n * 3); me.vertices.foreach_get('co', co); me.vertices.foreach_get('normal', no)
    co, no = co.reshape(-1, 3), no.reshape(-1, 3); q = co.copy()
    for at, r, deep in spots:
        q -= no * (deep * np.exp(-(np.linalg.norm(co - np.array(at), axis=1) / r) ** 2))[:, None]
    me.vertices.foreach_set('co', q.ravel()); me.update()


def kettle(m):
    """a well used aluminium kettle, 2 across: spun body, lid with a black knob, spout to +x, wire handle with a wooden grip"""
    def f(node, link, b):
        co = node('ShaderNodeTexCoord'); s = node('ShaderNodeSeparateXYZ'); link(co.outputs['Object'], s.inputs[0])
        n = node('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 3.2; n.inputs['Detail'].default_value = 8; link(co.outputs['Object'], n.inputs['Vector'])
        a = node('ShaderNodeMath', operation='MULTIPLY_ADD'); link(n.outputs['Fac'], a.inputs[0]); a.inputs[1].default_value = 0.9; link(s.outputs[2], a.inputs[2])
        r = node('ShaderNodeValToRGB'); e = r.color_ramp.elements; e[0].position, e[1].position = 0.30, 0.95  # soot at the foot, clean above
        e[0].color, e[1].color = (0.13, 0.115, 0.10, 1), (0.66, 0.66, 0.665, 1); e.new(0.58).color = (0.50, 0.49, 0.475, 1); link(a.outputs[0], r.inputs[0]); link(r.outputs[0], b.inputs['Base Color'])
        q = node('ShaderNodeMapRange'); link(n.outputs['Fac'], q.inputs['Value']); q.inputs['From Min'].default_value, q.inputs['From Max'].default_value = 0.35, 0.65; q.inputs['To Min'].default_value, q.inputs['To Max'].default_value = 0.24, 0.44
        link(q.outputs[0], b.inputs['Roughness']); b.inputs['Metallic'].default_value = 1
        w = node('ShaderNodeTexWave', wave_type='BANDS', bands_direction='Z'); w.inputs['Scale'].default_value = 7; w.inputs['Distortion'].default_value = 0.15; link(co.outputs['Object'], w.inputs[0])
        u = node('ShaderNodeBump'); u.inputs['Strength'].default_value = 0.035; u.inputs['Distance'].default_value = 0.02; link(w.outputs['Fac'], u.inputs['Height'])
        g = node('ShaderNodeTexNoise'); g.inputs['Scale'].default_value = 2.6; link(co.outputs['Object'], g.inputs['Vector'])
        u2 = node('ShaderNodeBump'); u2.inputs['Strength'].default_value = 0.35; u2.inputs['Distance'].default_value = 0.10; link(g.outputs['Fac'], u2.inputs['Height']); link(u.outputs[0], u2.inputs['Normal']); link(u2.outputs[0], b.inputs['Normal'])
    al = mat('kettle', f)
    bk = plain('knob', (0.012, 0.012, 0.013), 0.3)
    out = []
    body = lathe([(0, 0.02), (0.80, 0.02), (0.86, 0.0)] + smooth_prof([(0.90, 0.02), (0.965, 0.12), (1.0, 0.34), (0.985, 0.58), (0.90, 0.84), (0.74, 1.05), (0.60, 1.14)], 0.035) + [(0.575, 1.16), (0.575, 1.185), (0.55, 1.185)], al, 180, smooth=50)
    dents(body, [((0.10, 0.98, 0.50), 0.25, 0.10), ((-0.60, 0.78, 0.34), 0.17, 0.06), ((0.45, 0.72, 0.84), 0.19, 0.07), ((-0.42, 0.78, 0.80), 0.16, 0.05), ((0.72, 0.62, 0.36), 0.15, 0.05), ((-0.92, 0.10, 0.70), 0.2, 0.06)])
    out.append(body)
    out.append(lathe([(0.60, 1.180), (0.605, 1.198), (0.585, 1.212), (0.54, 1.216)] + smooth_prof([(0.50, 1.235), (0.36, 1.31), (0.18, 1.355), (0.05, 1.365)], 0.03) + [(0, 1.366)], al, 120, smooth=50))
    out.append(lathe([(0, 1.36), (0.055, 1.365), (0.045, 1.42), (0.10, 1.455), (0.125, 1.505), (0.105, 1.555), (0.05, 1.578), (0, 1.58)], bk, 48, smooth=60))
    path = P.spline([(0.80, 0, 0.36), (1.12, 0, 0.50), (1.34, 0, 0.82), (1.50, 0, 1.12), (1.72, 0, 1.27)], 10)
    out.append(sweep(path, lambda t: 0.225 - 0.125 * t ** 0.75, al, wall=0.018, seg=48))
    out.append(put(P.lathe([(0.226, 0), (0.262, 0.012), (0.262, 0.030), (0.226, 0.055)], al, 48, closed=True), T(0.965, 0, 0.415) @ R('Y', 58)))  # the seam where the spout is put on
    arc = [(-0.70, 0, 1.06), (-0.80, 0, 1.45), (-0.66, 0, 1.95), (-0.32, 0, 2.17), (0, 0, 2.22), (0.32, 0, 2.17), (0.66, 0, 1.95), (0.80, 0, 1.45), (0.70, 0, 1.06)]
    L = P.spline(arc, 12)
    out.append(sweep(L, 0.036, al, seg=20))
    k = len(L); out.append(sweep(L[int(k * 0.36):int(k * 0.64) + 1], lambda t: 0.085 - 0.02 * abs(2 * t - 1) ** 6, wood('grip', (0.05, 0.018, 0.008), (0.17, 0.07, 0.03), 0.3), seg=28))
    for s in (-1, 1):
        out.append(put(box(0.05, 0.16, 0.22, al, 0.012), T(s * 0.725, 0, 1.075) @ R('Y', s * 38)))
        out.append(put(cyl(0.050, 0.10, al, ch=0.012, seg=32), T(s * 0.715, 0.05, 1.10) @ R('X', 90)))
    return put(out, m)


def tea_cup(m, spoon=False, handle=-30, ring=(0.02, 0.16, 0.09)):
    """a small cup of milk tea on its saucer"""
    cu, sa = china('cup%.2f' % ring[1], ring, [(0.555, 0.583), (0.525, 0.533)]), china('saucer%.2f' % ring[1], ring, [(0.655, 0.690), (0.615, 0.625)], True)
    out = [lathe([(0, 0.012), (0.30, 0.012), (0.31, 0.0), (0.345, 0.0), (0.36, 0.018), (0.56, 0.060), (0.73, 0.118), (0.745, 0.130), (0.735, 0.140), (0.56, 0.088), (0.36, 0.044), (0.30, 0.036), (0, 0.036)], sa, 128, smooth=45)]
    z = 0.037
    c = [(0, 0.030), (0.200, 0.030), (0.215, 0.0), (0.250, 0.0), (0.265, 0.035)] + smooth_prof([(0.32, 0.075), (0.405, 0.20), (0.435, 0.38), (0.455, 0.60)], 0.03) + [(0.452, 0.612), (0.440, 0.612), (0.432, 0.600)] + smooth_prof([(0.415, 0.40), (0.385, 0.215), (0.30, 0.10), (0.10, 0.060)], 0.03) + [(0, 0.058)]
    out.append(put(lathe(c, cu, 128, smooth=50), T(0, 0, z)))

    def tea(node, link, b):
        co, s, fl = node('ShaderNodeTexCoord'), node('ShaderNodeVectorMath', operation='LENGTH'), node('ShaderNodeVectorMath', operation='MULTIPLY'); link(co.outputs['Object'], fl.inputs[0]); fl.inputs[1].default_value = (1, 1, 0); link(fl.outputs[0], s.inputs[0])
        n = node('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 7; n.inputs['Detail'].default_value = 5; link(co.outputs['Object'], n.inputs['Vector'])
        a = node('ShaderNodeMath', operation='MULTIPLY_ADD'); link(n.outputs['Fac'], a.inputs[0]); a.inputs[1].default_value = 0.16; link(s.outputs['Value'], a.inputs[2])
        r = node('ShaderNodeValToRGB'); e = r.color_ramp.elements; e[0].position, e[1].position = 0.40, 0.50; e[0].color, e[1].color = (0.46, 0.155, 0.045, 1), (0.66, 0.30, 0.11, 1); link(a.outputs[0], r.inputs[0])  # a paler ring of froth at the china
        link(r.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = 0.10; b.inputs['Specular'].default_value = 0.4
    out.append(lathe([(0, z + 0.515)] + [(0.4235 * t, z + 0.515) for t in (0.3, 0.6, 0.9)] + [(0.4245, z + 0.519)], mat('tea', tea), 96, smooth=60))
    h = sweep(P.spline([(0.425, 0, 0.50), (0.56, 0, 0.535), (0.665, 0, 0.42), (0.62, 0, 0.25), (0.415, 0, 0.17)], 12), 0.040, cu, shape=[(x * 0.75, y * 1.25) for x, y in P.circle(1, 24)])
    out.append(put(h, T(0, 0, z) @ R('Z', handle)))
    if spoon:
        st = P.M('polish')
        b = put(lathe([(1.0 * sin(a), -0.32 * cos(a)) for a in np.linspace(0.0, pi / 2, 14)] + [(0.93 * sin(a), 0.02 - 0.27 * cos(a)) for a in np.linspace(pi / 2, 0.0, 14)], 'polish', 48, smooth=60), S(0.17, 0.115, 0.13))
        q = [b, sweep(P.spline([(0.15, 0, 0.0), (0.26, 0, 0.022), (0.55, 0, 0.055), (0.86, 0, 0.115)], 10), 1.0, 'polish', shape=[(x * 0.010, y * 0.034) for x, y in P.circle(1, 20)])]
        put(q, T(-0.30, -0.47, 0.118) @ R('Z', 10) @ R('Y', -4))
        out += q
    return put(out, m)


def dough_stick(m, L=2.0, seed=0, bend=0.05):
    """e kya kway: two strips of dough grown together in the oil, puffed, blistered; lies on z = 0 along x"""
    rng = np.random.default_rng(seed)
    ph, fr = rng.uniform(0, 6.28, 12), rng.uniform(2, 9, 12)
    nx, na = 150, 72
    vs, uv = [], []
    from mathutils import noise as N
    for i in range(nx):
        t = i / (nx - 1); x = (t - 0.5) * L
        end = max(0.02, 1 - abs(2 * t - 1) ** 7) ** 0.5
        puff = 1 + 0.10 * sin(fr[0] * t * 2 + ph[0]) + 0.07 * sin(fr[1] * t * 3 + ph[1])
        for j in range(na):
            a = 2 * pi * j / na
            # the outline: a figure of eight lying down, one half a little higher
            w = 0.150 + 0.100 * abs(cos(a)) ** 0.8 + 0.012 * cos(a)
            crease = math.exp(-((abs(cos(a))) / 0.16) ** 2)
            r = w * puff - 0.062 * crease
            y, z = r * 1.05 * cos(a), r * 0.92 * sin(a)
            p = V((x * 3.2, y * 3.2 + seed * 9, z * 3.2))
            lump = 0.034 * N.noise(p) + 0.016 * N.noise(p * 2.7) + 0.007 * N.noise(p * 7)
            y, z = (y + lump * cos(a)) * end, (z + lump * sin(a)) * end
            vs.append(V((x + 0.02 * sin(7 * a + x), y + bend * sin(pi * t + ph[2]) + 0.02 * sin(3 * t + ph[3]), z + 0.03 * sin(pi * t))))
            uv.append(min(1, max(0, 0.62 + 6 * lump - 0.75 * crease * (sin(a) > 0) - 0.30 * (sin(a) < -0.3))))
    low = sorted(v.z for v in vs)[len(vs) // 60]
    vs = [V((v.x, v.y, max(v.z - low, 0.0))) for v in vs]
    fs = [(i * na + j, i * na + (j + 1) % na, (i + 1) * na + (j + 1) % na, (i + 1) * na + j) for i in range(nx - 1) for j in range(na)] + [tuple(range(na)), tuple(range((nx - 1) * na, nx * na))]

    def f(node, link, b):
        h, s = node('ShaderNodeUVMap', uv_map='heat'), node('ShaderNodeSeparateXYZ'); link(h.outputs[0], s.inputs[0])
        co = node('ShaderNodeTexCoord'); n = node('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 5; n.inputs['Detail'].default_value = 9; link(co.outputs['Object'], n.inputs['Vector'])
        a = node('ShaderNodeMath', operation='MULTIPLY_ADD'); link(n.outputs['Fac'], a.inputs[0]); a.inputs[1].default_value = -0.7; ad = node('ShaderNodeMath', operation='ADD'); link(s.outputs[0], ad.inputs[0]); ad.inputs[1].default_value = 0.35; link(ad.outputs[0], a.inputs[2])
        r = node('ShaderNodeValToRGB'); e = r.color_ramp.elements; e[0].position, e[1].position = 0.10, 0.90  # pale where it stayed under, dark on the blisters
        e[0].color, e[1].color = (0.74, 0.40, 0.12, 1), (0.13, 0.032, 0.006, 1); e.new(0.32).color = (0.54, 0.215, 0.040, 1); e.new(0.58).color = (0.33, 0.100, 0.016, 1); link(a.outputs[0], r.inputs[0]); link(r.outputs[0], b.inputs['Base Color'])
        v = node('ShaderNodeTexVoronoi'); v.inputs['Scale'].default_value = 16; link(co.outputs['Object'], v.inputs['Vector'])
        q = node('ShaderNodeBump'); q.inputs['Strength'].default_value = 0.35; q.inputs['Distance'].default_value = 0.02; link(v.outputs['Distance'], q.inputs['Height'])
        q2 = node('ShaderNodeBump'); q2.inputs['Strength'].default_value = 0.4; q2.inputs['Distance'].default_value = 0.03; link(n.outputs['Fac'], q2.inputs['Height']); link(q.outputs[0], q2.inputs['Normal']); link(q2.outputs[0], b.inputs['Normal'])
        b.inputs['Roughness'].default_value = 0.42; b.inputs['Specular'].default_value = 0.45; b.inputs['Subsurface'].default_value = 0.03; b.inputs['Subsurface Radius'].default_value = (0.10, 0.04, 0.02); b.inputs['Subsurface Color'].default_value = (0.75, 0.38, 0.10, 1)
    return put(mesh(vs, fs, mat('dough', f), None, uv, 60, False), m)


def stool(m, col='red_pl', h=2.35):
    """the low square plastic stool of every Yangon tea shop: legs flare out, an arch between them, a grip slot in the seat"""
    def shell(d, top, z0):
        rings = []
        for z, w in ((z0, 1.46), (h * 0.35, 1.335), (h * 0.7, 1.215), (h - 0.18, 1.125), (h - 0.09, 1.105), (h - 0.03, 1.06), (h, 0.985)):
            if d and z > top:
                continue
            q = w - d
            rings.append([(x, y, min(z, top)) for x, y in P.rrect(2 * q, 2 * q, max(0.06, 0.26 - d), n=8)])
        if d:
            q = 1.10 - d; rings.append([(x, y, top) for x, y in P.rrect(2 * q, 2 * q, max(0.06, 0.26 - d), n=8)])
        return P.loft(rings, col, smooth=50)
    o = shell(0, h, 0.0)
    cutters = [shell(0.075, h - 0.085, -0.05)]
    for a in (0, 90):
        cutters.append(put(P.plate([P.rrect(1.72, 3.0, 0.34, 0, 0, 10)], 4.0, col, 0), R('Z', a) @ T(0, 0, 0.02) @ R('X', 90)))
    cutters.append(P.plate([P.rrect(0.62, 0.22, 0.10, 0, 0, 10)], 1.0, col, 0, h))
    out = [P.cut(o, cutters)]
    # the pressed rim round the seat and the foot pads
    rim_ = P.sweep([(x, y, h - 0.155) for x, y in P.rrect(2.27, 2.27, 0.27, n=10)], 0.028, col, seg=14, closed=True)
    out.append(rim_)
    return put(out, m)


def job_tea():
    """1 = 10 cm; the group is turned so that -y looks into the camera"""
    before = set(bpy.data.objects)
    G0 = R('Z', 33) @ S(0.62)
    Tm = G0 @ T(-0.55, 0.15, 0) @ R('Z', 27)
    top = wood('table', (0.085, 0.030, 0.012), (0.36, 0.150, 0.055), 0.55)
    leg = wood('tableleg', (0.070, 0.024, 0.010), (0.27, 0.105, 0.038), 0.45)
    W, D, H, t = 5.2, 3.8, 2.10, 0.24
    n = 4; bw = (D - 0.03 * (n - 1)) / n
    for i in range(n):  # the top: four boards
        put(box(W + rnd.uniform(-0.02, 0.02), bw, t, top, 0.035), Tm @ T(rnd.uniform(-0.015, 0.015), -D / 2 + bw / 2 + i * (bw + 0.03), H - t / 2))
    a, b = W / 2 - 0.42, D / 2 - 0.38
    for sx in (-1, 1):
        for sy in (-1, 1):
            put(box(H - t, 0.36, 0.36, leg, 0.03), Tm @ T(sx * a, sy * b, (H - t) / 2) @ R('Y', 90))
        put(box(2 * b - 0.36, 0.13, 0.46, leg, 0.02), Tm @ T(sx * a, 0, H - t - 0.23) @ R('Z', 90))
        put(box(2 * b - 0.36, 0.13, 0.24, leg, 0.02), Tm @ T(sx * a, 0, 0.62) @ R('Z', 90))
    for sy in (-1, 1):
        put(box(2 * a - 0.36, 0.13, 0.46, leg, 0.02), Tm @ T(0, sy * b, H - t - 0.23))
    on = Tm @ T(0, 0, H + 0.001)
    kettle(on @ T(-1.35, 0.72, 0) @ R('Z', -152) @ S(1.06))
    tea_cup(on @ T(-0.62, -1.05, 0), True, 150 - 27)
    tea_cup(on @ T(0.62, 1.12, 0), False, 20)
    pl = china('plate', (0.02, 0.07, 0.30), [(1.17, 1.215)], True)
    at = on @ T(1.28, -0.48, 0)
    put(lathe([(0, 0.02), (0.68, 0.02), (0.70, 0.0), (0.76, 0.0), (0.79, 0.03), (0.95, 0.075), (1.24, 0.150), (1.262, 0.164), (1.25, 0.178), (0.94, 0.110), (0.80, 0.070), (0.72, 0.052), (0, 0.052)], pl, 160, smooth=45), at)
    q = at @ R('Z', -38)
    dough_stick(q @ T(-0.02, -0.52, 0.066) @ R('X', 3), 1.90, 1)
    dough_stick(q @ T(0.05, 0.06, 0.056) @ R('Z', 2), 2.05, 2, -0.04)
    dough_stick(q @ T(-0.05, 0.62, 0.066) @ R('Z', -4) @ R('X', -3), 1.85, 3)
    dough_stick(q @ T(0.0, 0.04, 0.485) @ R('Z', 34), 1.95, 4, 0.06)
    stool(G0 @ T(4.05, -0.45, 0) @ R('Z', 12), h=1.95)
    cash_light((0, 0, 0.8)); eye(33, 21, (0.5, 0.35, 0.95))


def eye(az, el, to, lens=85, d=21.0, size=(2200, 1760)):
    """cash_camera, free"""
    a, e, to = math.radians(az), math.radians(el), V(to)
    camera(to + V((sin(a) * cos(e), -cos(a) * cos(e), sin(e))) * d, to, lens, size)


# ---------------------------------------------------------------- the villa (metres; front to -y, the garage at the right)
def wall(F, L, z0, z1, m, holes=(), t=0.25):
    """a wall of its own thickness from F's origin along its x, outside to its -y; holes = (from, to, foot, top)"""
    o = box(L, t, z1 - z0, m, 0, (L / 2, t / 2, (z0 + z1) / 2))
    if holes:
        P.cut(o, [box(b - a, t * 3, d - c, m, 0, ((a + b) / 2, t / 2, (c + d) / 2)) for a, b, c, d in holes])
    return put(o, F)


def window(F, a, b, c, d, bars=(), cross=(), curtain=True, deep=0.10):
    """an aluminium frame set into its opening, bars, one pane, curtains hanging inside"""
    fr, g = plain('frame', (0.022, 0.023, 0.026), 0.35, 0.6), 'pane'
    w = 0.07
    o = [box(b - a, 0.11, w, fr, 0.008, ((a + b) / 2, deep, z)) for z in (c + w / 2, d - w / 2)]
    o += [box(w, 0.11, d - c - 2 * w, fr, 0.008, (x, deep, (c + d) / 2)) for x in (a + w / 2, b - w / 2)]
    o += [box(0.055, 0.09, d - c - 2 * w, fr, 0.006, (a + (b - a) * q, deep, (c + d) / 2)) for q in bars]
    o += [box(b - a - 2 * w, 0.085, 0.05, fr, 0.006, ((a + b) / 2, deep, c + (d - c) * q)) for q in cross]

    def pane(node, link, bs):
        for k, v in (('Base Color', (0.02, 0.025, 0.03, 1)), ('Roughness', 0.0), ('Alpha', 0.10), ('Specular', 0.7)):
            bs.inputs[k].default_value = v
    o.append(box(b - a - 2 * w + 0.02, 0.012, d - c - 2 * w + 0.02, mat(g, pane), 0, ((a + b) / 2, deep + 0.004, (c + d) / 2)))
    o.append(box(b - a + 0.10, 0.16, 0.05, plain('sill', (0.35, 0.35, 0.35), 0.6), 0.008, ((a + b) / 2, -0.03, c - 0.026)))
    if curtain:
        def cloth(node, link, bs):
            for k, v in (('Base Color', (0.72, 0.60, 0.44, 1)), ('Roughness', 0.9), ('Subsurface', 0.0), ('Transmission', 0.0), ('Specular', 0.1)):
                bs.inputs[k].default_value = v
        cw = min(0.55, (b - a) * 0.20)
        for x0 in (a + 0.02, b - cw - 0.02):
            v = [(x0 + cw * i / 60, 0.42 + 0.045 * sin(i / 60 * cw * 46), z) for i in range(61) for z in (c - 0.04, d + 0.05)]
            q = mesh(v, [(2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1) for i in range(60)], mat('curtain', cloth), smooth=60, weld=False)
            q.modifiers.new('t', 'SOLIDIFY').thickness = 0.012; o.append(q)
    return put(o, F)


def leaves(blobs, n, size, name, dark, pale, seed=0):
    """a cloud of small leaves round (centre, radii) blobs, thicker near the skin, every leaf its own green"""
    rng = np.random.default_rng(seed); vs, fs, h = [], [], []
    per = [max(1, int(n * (r[0] * r[1] + r[1] * r[2] + r[0] * r[2]) / sum(q[0] * q[1] + q[1] * q[2] + q[0] * q[2] for _, q in blobs))) for _, r in blobs]
    for (c, r), k in zip(blobs, per):
        d = rng.normal(size=(k, 3)); d /= np.linalg.norm(d, axis=1)[:, None]
        q = np.array(c) + d * np.array(r) * (rng.random(k) ** 0.22)[:, None]
        for p, u in zip(q, d):
            a = rng.normal(size=3) + 0.9 * u; a /= np.linalg.norm(a)
            b = np.cross(a, rng.normal(size=3)); b /= np.linalg.norm(b); e = np.cross(a, b); z = size * rng.uniform(0.7, 1.3); i = len(vs)
            vs += [p - b * z, p + e * z * 0.42 + a * z * 0.12, p + b * z, p - e * z * 0.42 + a * z * 0.12]; fs.append((i, i + 1, i + 2, i + 3)); h += [rng.random()] * 4
    return greens(vs, fs, h, name, dark, pale)


def greens(vs, fs, h, name, dark, pale):
    def f(node, link, b):
        u, s, r = node('ShaderNodeUVMap', uv_map='heat'), node('ShaderNodeSeparateXYZ'), node('ShaderNodeValToRGB'); link(u.outputs[0], s.inputs[0]); link(s.outputs[0], r.inputs[0])
        r.color_ramp.elements[0].color, r.color_ramp.elements[1].color = (*dark, 1), (*pale, 1); link(r.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = 0.5; b.inputs['Specular'].default_value = 0.35
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(map(float, v)) for v in vs], [], fs)
    l = me.uv_layers.new(name='heat'); idx = np.array([i for q in fs for i in q]); a = np.zeros((len(idx), 2), np.float32); a[:, 0] = np.array(h)[idx]; l.data.foreach_set('uv', a.ravel())
    return P.add(name, me, mat(name, f), 0)


def grass(area, keep_off, n, seed=1):
    """short mown blades on the lawn"""
    rng = np.random.default_rng(seed); x0, x1, y0, y1 = area
    q = np.c_[rng.uniform(x0, x1, n), rng.uniform(y0, y1, n)]
    ok = np.ones(n, bool)
    for a, b, c, d in keep_off:
        ok &= ~((q[:, 0] > a - 0.02) & (q[:, 0] < b + 0.02) & (q[:, 1] > c - 0.02) & (q[:, 1] < d + 0.02))
    q = q[ok]; n = len(q); a = rng.uniform(0, 6.283, n); h = rng.uniform(0.07, 0.15, n); w = 0.016
    d = np.c_[np.cos(a), np.sin(a)] * w; lean = rng.normal(0, 0.035, (n, 2))
    vs = np.empty((n * 3, 3)); vs[0::3] = np.c_[q - d, np.zeros(n)]; vs[1::3] = np.c_[q + d, np.zeros(n)]; vs[2::3] = np.c_[q + lean, h]
    return greens(vs, [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(n)], np.repeat(rng.random(n), 3), 'blades', (0.020, 0.060, 0.010), (0.085, 0.19, 0.035))


def menu_house():
    before = set(bpy.data.objects)
    white = surface('render', 'render_painted', 0.22, (0.82, 0.82, 0.80), (0.6, 0.8), spec=0.3, bump=0.03)
    dark = surface('fascia', None, 1, (0.030, 0.032, 0.036), (0.35, 0.5))
    stone = surface('plinth', None, 1, (0.10, 0.10, 0.105), (0.6, 0.8))
    slat = wood('slat', (0.10, 0.038, 0.014), (0.34, 0.150, 0.060), 0.2, along='z', fine=0.9)
    door = wood('doorwood', (0.055, 0.020, 0.009), (0.20, 0.080, 0.032), 0.4, along='z')
    room_ = plain('room', (0.62, 0.50, 0.37), 0.8); floor_ = wood('floor', (0.075, 0.040, 0.022), (0.22, 0.125, 0.070), 0.3)
    steel = plain('steelh', (0.6, 0.6, 0.62), 0.2, 1.0)
    t = 0.25
    # the model's own ground: a dark board with a lawn, a drive, a path
    X0, X1, Y0, Y1 = -8.4, 8.2, -7.2, 5.4
    P.plate([P.rrect(X1 - X0, Y1 - Y0, 0.35, (X0 + X1) / 2, (Y0 + Y1) / 2)], 0.50, dark, 0.05, -0.30)
    box(X1 - X0 - 0.5, Y1 - Y0 - 0.5, 0.05, surface('lawn', 'grass_lawn', 0.5, (0.55, 0.62, 0.5), (0.8, 0.95), spec=0.1), 0.01, ((X0 + X1) / 2, (Y0 + Y1) / 2, -0.026))
    pav = surface('drive', 'pavers_forecourt', 0.30, (0.62, 0.61, 0.60), (0.6, 0.8), spec=0.3, bump=0.9)
    box(3.9, 4.0, 0.07, pav, 0.015, (4.45, -4.93, 0.030)); slab_ = surface('pathslab', None, 1, (0.34, 0.34, 0.335), (0.6, 0.8))
    path = [(-1.35, 0.65, -6.90 + 0.62 * i, -6.40 + 0.62 * i) for i in range(4)]
    for a, b, c, d in path:
        box(b - a, d - c, 0.08, slab_, 0.02, ((a + b) / 2, (c + d) / 2, 0.035))
    # the ground floor
    FZ, C1, F2, C2 = 0.45, 3.30, 3.60, 6.40
    box(8.16, 7.46, FZ, stone, 0.01, (-1.9, 0.25, FZ / 2))  # (the walls stand 2 cm out over the plinth)
    main = T(-6, -3.5, 0)
    big, sld = (0.55, 4.25, FZ + 0.12, 3.0), (6.22, 6.80, FZ + 0.02, 2.95)
    dr = (4.95, 6.12, FZ, 2.95)
    wall(main, 8.2, FZ, C1, white, [big, dr, sld])
    wall(T(2.2, -3.5 + t, 0) @ R('Z', 90), 7.5 - 2 * t, FZ, C1, white)
    wall(T(-6, 4 - t, 0) @ R('Z', -90), 7.5 - 2 * t, FZ, C1, white)
    wall(T(2.2, 4, 0) @ R('Z', 180), 8.2, FZ, C1, white)
    window(main, *big, bars=(1 / 3, 2 / 3))
    window(main, *sld, curtain=False)
    # the front door in its frame
    fr = plain('frame', (0.022, 0.023, 0.026), 0.35, 0.6)
    for x in (dr[0] + 0.04, dr[1] - 0.04):
        put(box(0.08, 0.14, dr[3] - dr[2], fr, 0.008), main @ T(x, 0.12, (dr[2] + dr[3]) / 2))
    put(box(dr[1] - dr[0] - 0.16, 0.14, 0.08, fr, 0.008), main @ T((dr[0] + dr[1]) / 2, 0.12, dr[3] - 0.04))
    dw, dh = dr[1] - dr[0] - 0.17, dr[3] - dr[2] - 0.10
    put(box(dw, 0.06, dh, door, 0.008), main @ T((dr[0] + dr[1]) / 2, 0.13, dr[2] + 0.01 + dh / 2))
    for i in range(4):
        put(box(dw - 0.10, 0.012, 0.02, plain('groove', (0.008, 0.006, 0.005), 0.7), 0), main @ T((dr[0] + dr[1]) / 2, 0.0985, dr[2] + dh * (i + 1) / 5))
    put(cyl(0.018, 1.3, steel, seg=24), main @ T(dr[1] - 0.24, 0.035, dr[2] + 0.55))
    for z in (0.75, 1.65):
        put(cyl(0.010, 0.07, steel, seg=16), main @ T(dr[1] - 0.24, 0.035, dr[2] + z) @ R('X', -90))
    # wooden slats beside the door
    for i in range(6):
        put(box(0.145, 0.05, C1 - FZ - 0.02, slat, 0.008), main @ T(7.06 + 0.165 * i + 0.07, -0.026, (FZ + C1) / 2))
    # three steps
    for h, a, b in ((0.45, -4.10, -3.5), (0.30, -4.50, -4.10), (0.15, -4.90, -4.50)):
        box(2.5, b - a, h, slab_, 0.015, (-0.36, (a + b) / 2, h / 2))
    # the garage
    gar = T(2.2, -2.9, 0); gd = (0.60, 4.00, 0.03, 2.55)
    wall(gar @ T(0.0, 0, 0), 4.5, 0.0, C1, white, [gd])
    side = T(6.7, -2.9 + t, 0) @ R('Z', 90); sw = (2.6, 5.4, 1.75, 2.60)
    wall(side, 6.9 - 2 * t, 0.0, C1, white, [sw]); window(side, *sw, bars=(0.5,), curtain=False)
    wall(T(6.7, 4, 0) @ R('Z', 180), 4.5, 0.0, C1, white)
    pan = surface('gdoor', None, 1, (0.075, 0.078, 0.085), (0.32, 0.46), 0.2)
    n, gh = 5, gd[3] - gd[2]
    for i in range(n):
        put(box(gd[1] - gd[0] - 0.04, 0.05, gh / n - 0.022, pan, 0.012), gar @ T((gd[0] + gd[1]) / 2, 0.13, gd[2] + gh * (i + 0.5) / n))
    put(box(gd[1] - gd[0], 0.02, gh, plain('behind', (0.01, 0.01, 0.01), 0.8), 0), gar @ T((gd[0] + gd[1]) / 2, 0.175, gd[2] + gh / 2))
    # the slab over the ground floor: the balcony, and the roof over door and drive
    SX0, SX1, SY0, SY1 = -6.5, 7.1, -4.7, 4.3
    box(SX1 - SX0, SY1 - SY0, F2 - C1, white, 0.015, ((SX0 + SX1) / 2, (SY0 + SY1) / 2, (C1 + F2) / 2))
    box(SX1 - SX0 - 0.16, SY1 - SY0 - 0.16, 0.05, surface('deck', None, 1, (0.20, 0.195, 0.19), (0.6, 0.8)), 0.01, ((SX0 + SX1) / 2, (SY0 + SY1) / 2, F2 + 0.025))
    put(cyl(0.085, C1, dark, seg=40), T(-6.05, -4.30, 0)); cyl(0.16, 0.06, dark, seg=40, ch=0.01).location = (-6.05, -4.30, 0.0)
    # the upper floor
    U = T(-5.2, -2.7, 0); fz = F2 + 0.05
    w1, w2, w3 = (0.45, 4.05, fz + 0.06, 6.0), (5.05, 7.75, fz + 0.75, 6.0), (1.1, 4.2, fz + 0.75, 6.0)
    wall(U, 8.6, fz, C2, white, [w1, w2]); window(U, *w1, bars=(1 / 3, 2 / 3)); window(U, *w2, bars=(0.5,))
    us = T(3.4, -2.7 + t, 0) @ R('Z', 90); wall(us, 6.7 - 2 * t, fz, C2, white, [w3]); window(us, *w3, bars=(0.5,))
    wall(T(-5.2, 4 - t, 0) @ R('Z', -90), 6.7 - 2 * t, fz, C2, white); wall(T(3.4, 4, 0) @ R('Z', 180), 8.6, fz, C2, white)
    box(10.2, 8.1, 0.30, white, 0.015, (-0.9, 0.25, C2 + 0.15)); box(10.26, 8.16, 0.07, dark, 0.012, (-0.9, 0.25, C2 + 0.335))
    box(9.6, 7.5, 0.05, surface('gravel', 'gravel', 0.4, (0.40, 0.43, 0.50), (0.85, 0.95), sat=0.25, spec=0.1), 0, (-0.9, 0.25, C2 + 0.395))
    box(1.3, 1.0, 0.55, surface('acbox', None, 1, (0.42, 0.42, 0.42), (0.4, 0.6)), 0.03, (0.9, 1.9, C2 + 0.42 + 0.275))
    sol, sfr = surface('solar', None, 1, (0.006, 0.014, 0.045), (0.32, 0.42), 0.0, spec=0.25), plain('solarframe', (0.45, 0.46, 0.48), 0.3, 1.0)
    for i in range(5):  # sun panels on low racks
        F = T(-4.75 + 1.12 * i, -1.2, C2 + 0.60) @ R('X', 12)
        put(box(1.05, 1.75, 0.04, sfr, 0.006), F); put(box(0.99, 1.69, 0.012, sol, 0), F @ T(0, 0, 0.0205))
        for q in (1 / 3, 2 / 3):
            put(box(0.99, 0.010, 0.004, sfr, 0), F @ T(0, 1.69 * (q - 0.5), 0.0275))
        for x in (-0.4, 0.4):
            put(box(0.05, 0.05, 0.36, sfr, 0.004), T(-4.75 + 1.12 * i + x, -0.42, C2 + 0.58)); put(box(0.05, 0.05, 0.05, sfr, 0.004), T(-4.75 + 1.12 * i + x, -1.95, C2 + 0.43))
    # the balcony's glass: clamps on the slab, panes, a steel rail on top
    gl = lens('railglass', (0.30, 0.42, 0.44), 0.13)
    runs = [((SX0 + 0.10, SY0 + 0.10), (SX1 - 0.10, SY0 + 0.10), 9), ((SX1 - 0.10, SY0 + 0.10), (SX1 - 0.10, SY1 - 0.10), 6)]
    for (ax, ay), (bx, by), k in runs:
        L = math.hypot(bx - ax, by - ay); F = T(ax, ay, F2 + 0.05) @ R('Z', math.degrees(math.atan2(by - ay, bx - ax)))
        for i in range(k):
            a, b = L * i / k + 0.045, L * (i + 1) / k - 0.045
            put(box(b - a, 0.022, 0.92, gl, 0.004), F @ T((a + b) / 2, 0, 0.51))
        for i in range(k + 1):
            put(box(0.045, 0.055, 1.00, fr, 0.008), F @ T(min(max(L * i / k, 0.0), L), 0, 0.50))
        put(box(L + 0.05, 0.060, 0.045, steel, 0.012), F @ T(L / 2, 0, 1.022))
    # inside: floors, walls, a few things to see through the glass
    lampm = lit('shade', (1.0, 0.70, 0.36), 6.0, (0.9, 0.8, 0.6))
    box(7.66, 6.96, 0.03, floor_, 0, (-1.9, 0.25, FZ + 0.016)); box(0.12, 6.9, C1 - FZ - 0.04, room_, 0, (-1.55, 0.25, (FZ + C1) / 2 + 0.01)); box(4.0, 0.12, C1 - FZ - 0.04, room_, 0, (-3.65, 1.2, (FZ + C1) / 2 + 0.01)); box(3.2, 0.12, C1 - FZ - 0.04, room_, 0, (0.15, 0.6, (FZ + C1) / 2 + 0.01))
    box(8.06, 6.16, 0.03, floor_, 0, (-0.9, 0.65, fz + 0.016)); box(8.0, 0.12, C2 - fz - 0.04, room_, 0, (-0.9, 1.4, (fz + C2) / 2 + 0.01)); box(0.12, 3.6, C2 - fz - 0.04, room_, 0, (-0.75, -0.55, (fz + C2) / 2 + 0.01))
    sofa = surface('sofa', None, 1, (0.20, 0.17, 0.14), (0.8, 0.95), spec=0.1)
    box(2.4, 0.9, 0.42, sofa, 0.06, (-3.7, 0.35, FZ + 0.27)); box(2.4, 0.26, 0.55, sofa, 0.08, (-3.7, 0.72, FZ + 0.72))
    box(1.5, 0.05, 0.9, plain('picture', (0.10, 0.16, 0.19), 0.5), 0.01, (-3.7, 1.10, FZ + 1.75))
    for x, y, z, r in ((-5.0, 0.55, FZ + 1.35, 0.20), (-2.2, -1.6, C1 - 0.75, 0.16), (-3.9, -1.5, C2 - 0.65, 0.18), (1.2, -1.3, C2 - 0.65, 0.18)):
        cyl(r, r * 1.3, lampm, r2=r * 0.75, seg=40).location = (x, y, z)
        if z > 2.5 or z > FZ + 2:
            top_ = C1 if z < C1 else C2
            cyl(0.012, top_ - z - r * 1.3, fr, seg=10).location = (x, y, z + r * 1.3)
        else:
            cyl(0.018, z - FZ - 0.03, fr, seg=12).location = (x, y, FZ + 0.03)
    box(1.7, 1.2, 0.5, sofa, 0.06, (1.6, 0.2, fz + 0.28)); box(1.7, 0.10, 1.0, door, 0.02, (1.6, 1.28, fz + 0.55))
    # the garden
    hed = ((0.012, 0.040, 0.008), (0.060, 0.150, 0.026))
    core = plain('hedgecore', (0.008, 0.022, 0.005), 0.9)
    for a, b, c, d, h in ((-8.0, -7.35, -6.7, 5.0, 0.95), (7.35, 7.85, -2.6, 5.0, 0.95), (-7.0, -2.3, -6.85, -6.35, 0.50)):
        box(b - a - 0.10, d - c - 0.10, h - 0.05, core, 0.05, ((a + b) / 2, (c + d) / 2, (h - 0.05) / 2))
        rng = np.random.default_rng(int(h * 100)); k = int(((b - a) * (d - c) + 2 * h * (b - a + d - c)) * 520); vs, fs, hh = [], [], []
        for _ in range(k):
            q = rng.random(3) * (b - a, d - c, h) + (a, c, 0); f = rng.choice(5, p=[0.36, 0.16, 0.16, 0.16, 0.16])
            q = [q, q, q, q, q][0]; q[2] = h if f == 0 else q[2]; q[0] = a if f == 1 else b if f == 2 else q[0]; q[1] = c if f == 3 else d if f == 4 else q[1]
            u = rng.normal(size=3); u /= np.linalg.norm(u); v = np.cross(u, rng.normal(size=3)); v /= np.linalg.norm(v); z = 0.055 * rng.uniform(0.7, 1.4); i = len(vs); e = np.cross(u, v)
            vs += [q - v * z, q + e * z * 0.45, q + v * z, q - e * z * 0.45]; fs.append((i, i + 1, i + 2, i + 3)); hh += [rng.random()] * 4
        greens(vs, fs, hh, 'hedge', *hed)
    bark = surface('bark', None, 1, (0.09, 0.065, 0.045), (0.8, 0.95), spec=0.1)
    for (x, y), h, sd in (((-7.0, -4.7), 3.6, 1), ((7.1, 4.3), 5.2, 2)):
        rng = random.Random(sd); blobs = []
        sweep(P.spline([(x, y, -0.05), (x + 0.05, y, h * 0.3), (x - 0.04, y + 0.03, h * 0.62)], 10), lambda q: 0.085 - 0.03 * q, bark, seg=16)
        for i in range(7):
            a = i * 0.9 + sd; r = h * rng.uniform(0.14, 0.25); z = h * rng.uniform(0.68, 0.95)
            tip = (x + r * cos(a), y + r * sin(a), z)
            sweep(P.spline([(x - 0.02, y + 0.02, h * rng.uniform(0.42, 0.58)), (x + r * 0.4 * cos(a), y + r * 0.4 * sin(a), h * 0.68), tip], 8), lambda q: 0.040 - 0.026 * q, bark, seg=10)
            blobs.append((tip, (h * 0.15, h * 0.15, h * 0.105)))
        leaves(blobs, 5200, 0.105, 'treeleaf', (0.016, 0.050, 0.010), (0.085, 0.185, 0.035), sd)
    bush = [(-5.6, -5.55, 0.42), (-4.7, -4.9, 0.33), (-2.6, -4.55, 0.36), (1.55, -4.35, 0.34), (2.15, -5.35, 0.26), (7.2, -3.6, 0.38)]
    for i, (x, y, r) in enumerate(bush):
        P.lathe([(0, 0), (r * 0.8, 0)] + [(r * 0.86 * sin(a), r * 0.75 - r * 0.86 * cos(a)) for a in np.linspace(1.0, pi, 14)], core, 32).location = (x, y, 0)
        leaves([((x, y, r * 0.75), (r, r, r))], int(9000 * r * r), 0.050, 'bushleaf', *hed, 20 + i)
    lampg = lit('gardenlamp', (1.0, 0.74, 0.42), 14.0, (0.9, 0.8, 0.6)); W = []
    for x, y in ((-1.62, -6.2), (0.92, -6.2), (2.32, -6.6), (6.62, -6.6), (6.62, -4.3)):
        cyl(0.045, 0.42, fr, seg=20).location = (x, y, 0); cyl(0.044, 0.08, lampg, z=0.42, seg=20).location = (x, y, 0); cyl(0.060, 0.03, fr, z=0.50, seg=20).location = (x, y, 0)
        W.append((x, y, 0.62, 2.0))
    off = [(-6, 2.2, -3.5, 4), (2.2, 6.7, -2.9, 4), (2.5, 6.4, -7, -2.9), (-1.61, 0.89, -4.9, -3.5)] + path
    grass((X0 + 0.3, X1 - 0.3, Y0 + 0.3, Y1 - 0.3), off, 90000)
    # down lights in the slab over the door and the drive
    for x, y in ((-0.45, -4.15), (3.3, -3.8), (5.6, -3.8), (-4.8, -4.15), (-2.9, -4.15)):
        put(cyl(0.075, 0.012, lampg, seg=24), T(x, y, C1 - 0.013)); W.append((x, y, C1 - 0.30, 5.0))
    W += [(-3.7, -1.2, 2.5, 55), (0.1, -1.5, 2.6, 26), (-3.0, -0.8, C2 - 0.5, 60), (1.5, -0.8, C2 - 0.5, 48), (4.6, 1.4, 2.5, 16)]
    bpy.context.view_layer.update()  # (what was set by .location moves along)
    k = 0.345; A = S(k) @ T(0.1, 0.9, 0.55)
    put([o for o in bpy.data.objects if o not in before], A)
    for x, y, z, w in W:
        bulb(A @ V((x, y, z)), w * 1.0, (1.0, 0.66, 0.34), 0.05)
    old = set(bpy.data.objects); cash_light((0, 0, 1.0))
    for o in [o for o in bpy.data.objects if o not in old and o.type == 'LIGHT']:  # the same lamps at dusk: turned down, cooler
        o.data.energy *= 0.50; c = o.data.color; o.data.color = (c[0] * 0.80, c[1] * 0.91, c[2] * 1.0)
    eye(33, 11.5, (0.15, 0.1, 1.15))


# ---------------------------------------------------------------- the pictures
CAM = ((0, -7.6, 0.95), (0, 0, 0.62), 50, (2000, 1125))  # the shop's single car


def job_delivery():
    car('hiace', -0.25, 0, -40)
    k = 1.12  # (the parcels a little big, so they still read on a phone)
    M = T(1.42, -1.62, 0) @ R('Z', 28) @ S(k)
    carton(M @ T(-0.36, 0.02, 0) @ R('Z', 2), 0.62, 0.48, 0.46, 1, 'front')
    carton(M @ T(0.33, 0.05, 0) @ R('Z', -4), 0.56, 0.50, 0.38, 2, None, (0.62, 0.46, 0.27), 1.12)
    carton(M @ T(-0.33, 0.03, 0.4605) @ R('Z', -7), 0.50, 0.40, 0.34, 3, 'front', (0.62, 0.46, 0.27), 0.88)
    carton(M @ T(0.31, 0.06, 0.3805) @ R('Z', 6), 0.44, 0.38, 0.30, 4, 'front', shade=1.05)
    carton(M @ T(0.02, -0.52, 0) @ R('Z', 17), 0.42, 0.32, 0.25, 5, 'front', (0.62, 0.46, 0.27), 1.05)
    carton(M @ T(-0.31, 0.05, 0.8010) @ R('Z', 12), 0.34, 0.27, 0.17, 6, None, shade=1.10)
    car_studio([(-0.25, 0, -40)], top=430)
    camera(CAM[0], CAM[1], 50 * 2000 / 2300, (2300, 1125))  # (the shop's camera with a wider picture)


def job_taxi():
    car('toyoka_chaser', 0, 0, 40, (236, 186, 34), plate_png=ART + '/plate_job_taxi.png', plate_at=(0.40, 0.40, 0.19))
    livery('toyoka_chaser', [((12, 12, 14), {'z': (-1, 0.285)})])
    taxi_lamp(CARS['toyoka_chaser'][0])
    car_studio([(0, 0, 40)], top=330, rims=130, warm=0.8)
    camera(*CAM)


def job_police():
    car('toyoka_chaser', 0, 0, -40, (244, 246, 250), plate_png=ART + '/plate_job_police.png', plate_at=(0.40, 0.42, 0.20))
    blue = (22, 68, 132)  # (28, 56, 138 under the lamps)
    livery('toyoka_chaser', [(blue, {'x': (0.60, 2), 'z': (0.50, 0.66)}), (blue, {'x': (-1, 0.24), 'y': (-3, -0.4), 'z': (0.62, 2)})])
    light_bar(CARS['toyoka_chaser'][0])
    car_studio([(0, 0, -40)], top=330, rims=130)
    camera(*CAM)


def menu_garage():
    at = [(0.15, 0, -38), (-2.05, 2.75, -38), (2.55, 2.75, -38)]
    car('lambrini_svj', *at[0], (148, 153, 160), real=True)
    car('nisun_r34', *at[1], (42, 68, 98), real=True)
    car('bnw_330i_g20', *at[2], (104, 22, 30), real=True)
    layers([('lambrini_svj',), ('nisun_r34',), ('bnw_330i_g20',)], at, warm=(0.35, 0.35, 0.5))
    camera((0, -9.5, 2.0), (0, 1.0, 0.75), 50, (2200, 1170))


def letters_off(o):
    """the container's painted number is little flat loose pieces near the top of a door: taken off"""
    import bmesh
    Q = G['world'](o); root = np.asarray(G['pieces'](o.data, Q)); bad = set()
    for r in set(root):
        q = Q[root == r]; size = np.ptp(q, axis=0)
        if size[0] < 0.45 and size[1] < 0.01 and size[2] < 0.55 and q[:, 2].min() > 5.0:
            bad.add(r)
    b = bmesh.new(); b.from_mesh(o.data); b.faces.ensure_lookup_table()
    bmesh.ops.delete(b, geom=[b.faces[f.index] for f in o.data.polygons if root[f.vertices[0]] in bad], context='FACES'); b.to_mesh(o.data); b.free()
    print('NOTE letters off', o.name, len(bad))


def weathered(name):
    """a container that has crossed the sea: soft pressed edges, dust and a little rust near its foot, runs of dirt down the sheets"""
    t = P.MATS[name].node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); link = t.links.new

    def node(kind, **kw):
        n = t.nodes.new(kind)
        for k, v in kw.items():
            setattr(n, k, v)
        return n
    co, s = node('ShaderNodeTexCoord'), node('ShaderNodeSeparateXYZ'); link(co.outputs['Object'], s.inputs[0])
    mp = node('ShaderNodeMapping'); link(co.outputs['Object'], mp.inputs[0]); mp.inputs['Scale'].default_value = (2.2, 2.2, 0.16)
    n = node('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 1.0; n.inputs['Detail'].default_value = 7; link(mp.outputs[0], n.inputs['Vector'])
    f = node('ShaderNodeTexNoise'); f.inputs['Scale'].default_value = 2.6; f.inputs['Detail'].default_value = 12; f.inputs['Roughness'].default_value = 0.62; link(co.outputs['Object'], f.inputs['Vector'])

    def mask(src, a, z, k):
        r = node('ShaderNodeMapRange'); link(src, r.inputs['Value']); r.inputs['From Min'].default_value, r.inputs['From Max'].default_value = a, z; r.inputs['To Max'].default_value = k
        return r.outputs[0]

    def times(p, q):
        m = node('ShaderNodeMath', operation='MULTIPLY'); link(p, m.inputs[0]); link(q, m.inputs[1])
        return m.outputs[0]

    def over(on, col):
        m = node('ShaderNodeMixRGB'); link(on, m.inputs[0]); link(b.inputs['Base Color'].links[0].from_socket, m.inputs[1]); m.inputs[2].default_value = (*col, 1); link(m.outputs[0], b.inputs['Base Color'])
    ge = node('ShaderNodeNewGeometry'); up = node('ShaderNodeSeparateXYZ'); link(ge.outputs['Normal'], up.inputs[0])
    over(times(mask(up.outputs[2], 0.6, 0.2, 1.0), mask(n.outputs['Fac'], 0.50, 0.72, 0.35)), (0.10, 0.10, 0.10))
    low = mask(s.outputs[2], 2.6, 0.0, 1.0)
    over(times(low, mask(f.outputs['Fac'], 0.40, 0.70, 0.55)), (0.16, 0.13, 0.10))
    over(times(mask(s.outputs[2], 1.3, 0.0, 1.0), mask(f.outputs['Fac'], 0.555, 0.58, 0.95)), (0.15, 0.045, 0.014))
    bv = node('ShaderNodeBevel', samples=6); bv.inputs['Radius'].default_value = 0.05
    q = next((l.to_node for l in t.links if l.to_node.type == 'BUMP'), None)
    link(bv.outputs[0], q.inputs['Normal'] if q else b.inputs['Normal'])


def wheel_crate():
    import bmesh
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=HERE + '/imports/market/crate_container.glb')
    new = [o for o in bpy.data.objects if o not in before]
    bpy.context.view_layer.update()
    paint = surface('steelpaint', 'steel_painted', 0.11, (0.012, 0.042, 0.120), (0.32, 0.50), 0.25, 0.06)
    galv = surface('galv', None, 1, (0.42, 0.43, 0.45), (0.28, 0.45), metal=0.9)
    weathered(paint); weathered(galv)
    for o in new:
        if o.type != 'MESH':
            continue
        if o.name.split('.')[0] in ('Ground', 'Trim'):  # (its floor; its warning stripes)
            o.hide_render = True
            continue
        if o.name.startswith(('Door', 'Steel')):
            letters_off(o)
        b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-4); b.to_mesh(o.data); b.free()
        if o.data.has_custom_normals:
            with bpy.context.temp_override(object=o, active_object=o, selected_objects=[o]):
                bpy.ops.mesh.customdata_custom_splitnormals_clear()
        o.data.polygons.foreach_set('use_smooth', [True] * len(o.data.polygons)); o.data.use_auto_smooth = True; o.data.auto_smooth_angle = math.radians(22)
        o.data.materials.clear(); o.data.materials.append(P.M(galv if o.name.startswith('Steel') else paint))
    k = 0.255
    for o in [o for o in new if o.parent is None]:
        o.matrix_world = R('Z', -14) @ S(k) @ o.matrix_world
    cash_light((0, 0, 0.9)); eye(33, 18, (0, 0, 0.95))


# ---------------------------------------------------------------- plain Python
def finish(names):
    """shop_photos' finish; round every photo 2 % of clear margin, sides a multiple of 4, the longer one 1000"""
    import numpy as np
    whole = SP.cut_out

    def padded(n):
        a, near, b = whole(n)
        h, w = a.shape[:2]
        L = max(h, w) / 0.96
        W, H = [max(4, math.ceil((v / L + 0.04) * 250 - 1e-6)) * 4 if v != max(h, w) else 1000 for v in (w, h)]
        q = np.zeros((round(H * L / 1000), round(W * L / 1000), 4), a.dtype)
        y, x = (q.shape[0] - h) // 2, (q.shape[1] - w) // 2
        q[y:y + h, x:x + w] = a
        return q, near, b
    SP.cut_out, SP.DEST = padded, DEST
    try:
        SP.finish(names)
    finally:
        SP.cut_out = whole


def sheet():
    """all seven on the dark card beside two of the shop's photos: large, then as a phone shows them (150 x 80, drawn 2 x and 1 x)"""
    from PIL import Image, ImageDraw
    shop = HERE + '/imports/ui_pack/shopphotos/'
    ims = [('shop: doublepay', Image.open(shop + 'doublepay.png')), ('shop: boost', Image.open(shop + 'boost.png'))]
    ims += [(n, Image.open(DEST + '/%s.png' % n)) for n in JOBS if os.path.exists(DEST + '/%s.png' % n)]
    S = Image.new('RGB', (2130, 3000), (6, 8, 14)); d = ImageDraw.Draw(S)
    y = 15
    for w, h, cols, name in ((690, 440, 3, True), (300, 160, 6, False), (150, 80, 9, False)):
        for i, (n, im) in enumerate(ims):
            x0, y0 = 15 + i % cols * (w + 15), y + i // cols * (h + 15)
            d.rectangle((x0, y0, x0 + w, y0 + h), fill=CARD_BG)
            s = min((w - (24 if name else 0)) / im.width, (h - (40 if name else 0)) / im.height)
            q = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
            S.paste(q, (x0 + (w - q.width) // 2, y0 + (h - q.height) // 2 - (8 if name else 0)), q)
            if name:
                d.text((x0 + 10, y0 + h - 18), '%s  %d x %d' % (n, *im.size), fill=(170, 178, 195))
        y += -(-len(ims) // cols) * (h + 15) + 20
    S.crop((0, 0, 2130, y)).save(DEST + '/sheet.jpg', quality=93)


def render(names, draft):
    """shop_photos' render with our own Blender file"""
    if not os.path.exists(SP.ART + '/label.png') or os.path.getmtime(SP.ART + '/label.png') < os.path.getmtime(os.path.abspath(__file__)):
        art(SP.ART)
    SP.__file__ = os.path.abspath(__file__)
    SP.render(names, draft)


if __name__ == '__main__':
    try:
        import bpy  # noqa: F401
    except ImportError:
        a = sys.argv[2:]
        names = [n for n in a if n in JOBS] or (JOBS if 'all' in a else [])
        if sys.argv[1] == 'render':
            render(names, 'draft' in a)
        elif sys.argv[1] == 'finish':
            finish(names)
        elif sys.argv[1] == 'sheet':
            sheet()
    else:
        in_blender(*json.loads(sys.argv[sys.argv.index('--') + 1]))
