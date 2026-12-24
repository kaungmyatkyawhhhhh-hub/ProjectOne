"""car_photos.py: the studio photo of every car as two layers the game can tint (24 Dec 2026).
  <id>_p.png  the body paint alone, light grey: ImageColor3 = the car's colour
  <id>_d.png  everything else on top: trim, glass, wheels, lamps, the paint's reflections and shade, the ground shadow
  d over p * colour = the photo.
How: the same studio as studio_car.py (its lights, camera and paint), each car taken twice, in white and in black paint. A paint's
colour only scales the light it sends back, so photo(colour) = black + colour * (white - black): d carries `black`, p `white - black`.

  python tools/ui_pack/car_photos.py render <id ...|all> [quick]   the photos (Blender, one process a call) -> OUT/raw/<id>_{w,b,m}.png
  python tools/ui_pack/car_photos.py layers <id ...|all>           -> imports/ui_pack/carphotos/<id>_{p,d}.png + sizes.json
  python tools/ui_pack/car_photos.py direct <id> r,g,b             one photo in that colour (to compare)
  python tools/ui_pack/car_photos.py prove <id ...>                layers next to direct photos, 3 colours -> OUT/prove.png
  python tools/ui_pack/car_photos.py sheet                         contact sheets on the dark card -> OUT/sheet_<n>.png
Raw downloads (imports/importing cars) go through tools/paint_glb.py first: `glb` writes them to OUT/glb."""
import json, math, os, re, subprocess, sys

HERE = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..'))
OUT = os.environ.get('CARPHOTOS', 'C:/Users/kaung/AppData/Local/Temp/claude/s/577480529949/scratchpad/carphotos')
DEST = HERE + '/imports/ui_pack/carphotos'
BLENDER = 'C:/Program Files/Blender Foundation/Blender 3.6/blender.exe'
RAW, GLB = OUT + '/raw', OUT + '/glb'
NEW = HERE + '/imports/new_cars/'

# where each model on sale comes from. The cars_NN.fbx packs hold the OLD models of 14 of these cars (the game got new ones from the
# raw downloads, 8 Nov to 7 Dec), so those come from the raw file; the first Bugatti packs are only in git (commit 5a8870f52)
PACKS = {
    NEW + 'lambo_aventador_revuelto.fbx': 'lambrini_lp700 lambrini_lp750 lambrini_revuelto',
    NEW + 'lambo_gallardo.fbx': 'lambrini_lp560 lambrini_lp570',
    NEW + 'lambo_huracan.fbx': 'lambrini_huracan lambrini_performante lambrini_sto lambrini_sterrato',
    NEW + 'new_ferrari.fbx': 'ferrara_california ferrara_458speciale ferrara_458spider',
    NEW + 'new_murcielago_urus.fbx': 'lambrini_lp640 lambrini_lp670 lambrini_urusp',
    NEW + 'nisun_r34.fbx': 'nisun_r34',
    NEW + 'bugatti_cluster_fix.fbx': 'bugotti_chiron_pursport bugotti_chiron_supersport bugotti_veyron_sport bugotti_veyron_top',
    OUT + '/bugatti_chirons.fbx': 'bugotti_chiron',
    OUT + '/bugatti_veyrons.fbx': 'bugotti_veyron',
}
RAWS = ('astin_dbx audy_r8 audy_r8_4s audy_r8_lw bentlee_bentayga bentlee_contgt bentz_gls bentz_s680 bentz_sl65bs bentz_sls bnw_330i_g20 '
        'bnw_m3_e92 bnw_m4_f82 bnw_m5_e60 bnw_m5_f90 dearb_focus_rs ferrara_599 lambrini_countach lambrini_svj lambrini_svj63 lexis_lfa '
        'lexis_lfa_circuit mclaran_12c nisun_350z nisun_gtr pleiad_gc8 pleiad_gdb pleiad_zc6 porsha_gt3 ronin_cp9a ronin_cp9a_champ '
        'ronin_ct9a ronin_cz4a toyoka_ae86 toyoka_chaser toyoka_supra_mk4').split()
SRC = {i: (f, i) for f, ids in PACKS.items() for i in ids.split()}
SRC.update({i: (GLB + '/' + i + '.glb', None) for i in RAWS})

# per car: paint = its paint material (regex, when it is not called paint), nopaint = not these, pix = a paint that is only a colour in a
# picture ({material: {rgb, tol, no = boxes that are not paint, add = boxes that are (of 1024)}}), hide = parts to leave out, front = '+y' ...
# where the nose points in the file, mat = material looks {regex: {input: value}}, up = lift of the ground (metres at 4.4 m length),
# uvcut = faces that read a box of a picture (material, box of 1024), cut = loose pieces wholly inside a box of the photo (material, x0, y0, x1, y1
# in the 1400 x 800 photo), topaint = the same, but the pieces become body paint, straight = the front wheels are turned in the file: put them straight, inpaint = boxes of the photo painted out (+ dx, dy: with the picture that far away)
CARS = {
    'astin_dbx': dict(inpaint=[[1086, 364, 1138, 382]]),
    'audy_r8': dict(paint=r'^phong1($|\.)', inpaint=[[706, 501, 722, 522], [315, 453, 326, 470]]),
    'audy_r8_4s': dict(cut=[('.', 1084, 414, 1142, 444)], inpaint=[[704, 506, 717, 519]]),
    'audy_r8_lw': dict(inpaint=[[639, 387, 656, 397], [712, 504, 724, 517], [321, 454, 329, 466]]),
    'bentlee_contgt': dict(paint='(?!)', pix={'mm_ext1': dict(rgb=(109, 109, 117), tol=0.05)}, inpaint=[[750, 507, 764, 523], [363, 456, 375, 472], [642, 503, 656, 512]]),
    'bentz_gls': dict(paint=r'gls_paint\.0', cut=[('.', 1118, 294, 1146, 332)], inpaint=[[776, 494, 791, 516], [366, 446, 379, 464]]),
    # (two-tone: the lower body is the paint, the gold top stays)
    'bentz_s680': dict(paint='Mphong4SG1', mat={'Mphong6SG1': {'Metallic': 0.55, 'Roughness': 0.36, 'Clearcoat': 1.0, 'Clearcoat Roughness': 0.02}},
                       cut=[('.', 1080, 366, 1110, 404)], inpaint=[[1118, 416, 1152, 425], [1086, 389, 1100, 399]]),
    'bentz_sl65bs': dict(cut=[('.', 1080, 410, 1148, 480)], inpaint=[[711, 504, 719, 523]]),
    'bentz_sls': dict(paint='BlackSeries_Base', cut=[('.', 1106, 452, 1170, 528)], inpaint=[[1108, 419, 1138, 439]]),
    'bnw_330i_g20': dict(inpaint=[[1097, 381, 1131, 403]]),
    'bnw_m3_e92': dict(inpaint=[[1084, 396, 1116, 417], [662, 401, 678, 411]]),
    'bnw_m4_f82': dict(inpaint=[[1110, 411, 1143, 433], [1183, 443, 1199, 453]]),
    'bnw_m5_e60': dict(inpaint=[[1103, 395, 1131, 414], [1181, 443, 1194, 455]]),
    'bnw_m5_f90': dict(inpaint=[[1094, 397, 1122, 413], [1181, 430, 1197, 441]]),
    'bugotti_chiron_supersport': dict(inpaint=[[724, 511, 738, 527], [350, 460, 360, 474]]),
    'bugotti_veyron_sport': dict(inpaint=[[1106, 465, 1136, 488]]),
    'bugotti_veyron_top': dict(inpaint=[[1106, 463, 1136, 486], [717, 504, 726, 515]]),
    'bugotti_chiron_pursport': dict(inpaint=[[1084, 494, 1148, 570], [700, 508, 712, 524], [324, 454, 338, 472]]),
    'bugotti_chiron': dict(paint='(?!)', pix={'ChironMI_1245063001_014': dict(rgb=(0, 85, 168))}),
    'bugotti_veyron': dict(paint='(?!)', pix={r'^body($|\.)': dict(rgb=(62, 0, 0), dark=0.5)}),
    'dearb_focus_rs': dict(paint='(?!)', pix={'ChangeB_Decals_Paint1|ChangeB_Paint1': dict(rgb=(0, 98, 209))},
                          inpaint=[[1114, 371, 1146, 387], [1208, 439, 1225, 455]]),
    'ferrara_california': dict(inpaint=[[1111, 427, 1160, 458], [1117, 472, 1158, 511, -45, 4], [615, 446, 626, 459]]),
    'ferrara_458spider': dict(paint=r'^Fphong1SG1', inpaint=[[1094, 434, 1116, 449]]),
    'ferrara_599': dict(paint='Fphong4SG1', inpaint=[[614, 440, 627, 453]]),
    # (its flat side glass turned into a white sheet under the top light)
    'lambrini_countach': dict(mat={'Glass': {'Specular': 0.0, 'Transmission': 0.0}}, inpaint=[[1099, 462, 1123, 478], [840, 475, 854, 484]]),
    'lambrini_huracan': dict(inpaint=[[1098, 462, 1128, 481]]),
    'lambrini_lp670': dict(inpaint=[[1068, 440, 1094, 471]]),
    'lambrini_revuelto': dict(inpaint=[[1114, 484, 1130, 502]]),
    'ferrara_458speciale': dict(inpaint=[[1116, 466, 1142, 484]]),
    'lambrini_urusp': dict(inpaint=[[1120, 390, 1142, 413]]),
    'lambrini_lp560': dict(paint='MMAT__Base1', inpaint=[[1088, 441, 1120, 461], [385, 483, 407, 496]]),
    'lambrini_lp570': dict(paint='SLMI_1288050001_002', inpaint=[[1086, 438, 1114, 457]]),
    'lambrini_lp640': dict(paint=r'^material($|\.)|E7_D1_E3_C2', inpaint=[[1078, 442, 1106, 467]]),
    'lambrini_lp700': dict(inpaint=[[1100, 466, 1138, 494]]),
    'lambrini_lp750': dict(inpaint=[[1106, 476, 1136, 500], [396, 472, 452, 516]]),
    'lambrini_performante': dict(inpaint=[[1093, 457, 1128, 483]]),
    'lambrini_sto': dict(inpaint=[[1095, 468, 1140, 495], [518, 404, 600, 448]]),
    'lambrini_svj': dict(inpaint=[[1096, 482, 1124, 505], [412, 503, 446, 518]]),
    'lambrini_svj63': dict(paint='MAIN_PINT', inpaint=[[1095, 486, 1122, 509]]),
    'lexis_lfa': dict(inpaint=[[1106, 438, 1147, 472]]),
    'lexis_lfa_circuit': dict(inpaint=[[1104, 440, 1145, 473]]),
    'mclaran_12c': dict(paint='Fphong5SG1'),
    'nisun_350z': dict(paint='mm_ext1'),
    'nisun_r34': dict(straight=True),
    'pleiad_gc8': dict(paint='(?!)', pix={'gc8_ext': dict(rgb=(0, 91, 176), no=[(440, 0, 650, 280), (650, 0, 822, 84), (636, 90, 678, 178), (868, 393, 937, 452), (808, 84, 1022, 122)])},
                       uvcut=[('gc8_grid', 0, 0, 1024, 354), ('gc8_grid', 690, 300, 1024, 578)]),
    # the side strip with the model's name, and a carbon hood whose weave came out as grey stripes
    'porsha_gt3': dict(topaint=[('Black_Gloss', 380, 440, 650, 540)], mat={'Carbon1': {'Normal': None, 'Base Color': (0.02, 0.02, 0.022), 'Metallic': 0.0, 'Roughness': 0.32, 'Clearcoat': 1.0, 'Clearcoat Roughness': 0.03}},
                       inpaint=[[706, 492, 718, 515], [352, 450, 359, 466], [1055, 408, 1082, 426]]),
    'ronin_cp9a': dict(inpaint=[[737, 507, 747, 525], [353, 459, 361, 475]]),
    'ronin_ct9a': dict(cut=[('.', 1100, 430, 1132, 466)]),
    'ronin_cz4a': dict(cut=[('chrome', 1120, 414, 1158, 456)], inpaint=[[647, 393, 668, 406], [1126, 421, 1154, 451]]),
    'pleiad_zc6': dict(inpaint=[[1113, 411, 1157, 437]]),
    # the two stripes and the wing's white top go with the paint, as in the game
    'ronin_cp9a_champ': dict(paint='(?!)', pix={'champ_ext': dict(rgb=(200, 36, 36), no=[(845, 990, 945, 1024), (688, 207, 805, 252)],
                                                                 add=[(100, 330, 910, 382), (100, 438, 268, 472), (100, 738, 268, 766), (100, 822, 910, 874), (305, 472, 400, 730)])},
                             uvcut=[('champ_grid|misc', 632, 688, 1024, 1024)]),
    'toyoka_ae86': dict(inpaint=[[1119, 438, 1162, 454], [750, 512, 769, 525], [362, 464, 373, 473], [411, 405, 427, 416]]),
    'toyoka_supra_mk4': dict(inpaint=[[1103, 415, 1132, 434]]),
    'toyoka_chaser': dict(paint='Meshesdoor1', mat={'uorenhc': {'Base Color': (0.75, 0.2, 0.01), 'Metallic': 0.0, 'Roughness': 0.3, 'Transmission': 0.0, 'Alpha': 0.85}},
                          cut=[('.', 1105, 429, 1123, 452)]),
}
PROVE = [(200, 30, 36), (20, 21, 24), (40, 90, 160)]
THETA = 38.0  # the camera stands this far round from the nose, on the car's right side (nose to the right of the photo, as starter.png)


def spec(i):
    return CARS.get(i, {})


# ---------------------------------------------------------------- Blender
def in_blender(jobs, quick, colour):
    import bpy
    import numpy as np
    from mathutils import Vector, Matrix
    PAINT = r'paint|coloured_p'
    GLASS = set()

    def shot(cid, src, root):
        k = spec(cid)
        sc = bpy.context.scene

        def under(o):
            while o:
                if o.name.split('.')[0] == root:
                    return True
                o = o.parent
            return False
        cars = [o for o in bpy.data.objects if o.type == 'MESH' and not o.name.startswith('STU') and (not root or under(o))]
        for o in bpy.data.objects:
            if o.type == 'MESH':
                o.hide_render = o not in cars
        hide = re.compile(k.get('hide', '(?!)') + r'|badge|lampfx|mark_|logo|decalbrand', re.I)
        keep = re.compile(k.get('keep', '(?!)'), re.I)
        ms = []
        for o in cars:
            mats = [s.material.name for s in o.material_slots if s.material]
            named = hide.search(o.name) and not (mats and all(re.search(r'rim|paint|plastic|chassis|mirror|window|lamp|light|_grid', m, re.I) for m in mats))  # (a wheel can be called RimBadge)
            if not keep.search(o.name) and (named or (mats and all(hide.search(m) and not keep.search(m) for m in mats))):
                o.hide_render = True
                print('HID', cid, o.name, mats)
            else:
                ms.append(o)

        def box(obs):
            p = [o.matrix_world @ Vector(c) for o in obs for c in o.bound_box]
            return Vector([min(q[i] for q in p) for i in range(3)]), Vector([max(q[i] for q in p) for i in range(3)])
        lo, hi = box(ms)
        # nose to -Y, 4.4 m long, standing on z = 0 round the origin
        f = k.get('front')
        if not f:
            red = [o for o in ms for s in o.material_slots[:1] if s.material and re.search(r'red_?glass|glass_?red|lens_red|taillamp|glassnormal_red|lightglass_red|glass_red', s.material.name, re.I)]
            f = '-y'
            if red and not root:
                a, b = box(red)
                f = '-y' if (a.y + b.y) > (lo.y + hi.y) else '+y'
                print('FRONT', cid, f, [o.name for o in red][:3])
            else:
                print('FRONT', cid, f, 'assumed')
        turn = {'-y': 0, '+y': math.pi, '+x': -math.pi / 2, '-x': math.pi / 2}[f]
        F = 4.4 / max(hi.x - lo.x, hi.y - lo.y)
        c = (lo + hi) / 2
        M = Matrix.Rotation(turn, 4, 'Z') @ Matrix.Scale(F, 4) @ Matrix.Translation(-Vector((c.x, c.y, lo.z)))
        old = {}
        tops = {o for o in cars}
        for o in list(tops):
            while o.parent:
                o = o.parent
            old[o] = o.matrix_world.copy()
        for o, m in old.items():
            o.matrix_world = M @ m
        bpy.context.view_layer.update()
        if k.get('straight'):
            for w in ('FL', 'FR'):
                parts = [o for o in cars if o.name.startswith(w + '_')]
                a, b = box([o for o in parts if 'Tyre' in o.name]); at = Matrix.Translation((a + b) / 2)
                P = np.vstack([world(o) for o in parts if 'Tyre' in o.name]) - np.array((a + b) / 2)
                deg = min(np.arange(-25, 25.5, 0.5), key=lambda q: np.ptp(P[:, 0] * math.cos(math.radians(q)) - P[:, 1] * math.sin(math.radians(q))))
                print('STRAIGHT', cid, w, deg)
                for o in parts:
                    o.matrix_world = at @ Matrix.Rotation(math.radians(deg), 4, 'Z') @ at.inverted() @ o.matrix_world
            bpy.context.view_layer.update()
        lo, hi = box(ms)
        print('BOX', cid, [round(v, 2) for v in hi - lo], len(ms))
        paints = looks(cid, k, ms)
        studio(k, lo, hi)
        bpy.context.view_layer.update()
        cut(cid, k, ms)
        if not k.get('dark_lamps'):
            lamp_covers(cid, k, ms, GLASS, lo, hi)
        if os.environ.get('PICK'):  # what stands at a point of the photo (PICK=x,y): every face behind it, no render
            x, y = map(float, os.environ['PICK'].split(','))
            m = sc.camera.matrix_world; at = m.translation.copy(); d = (m.to_3x3() @ Vector(((x - 700) / 1400 * 36 / 50, (400 - y) / 1400 * 36 / 50, -1))).normalized()
            dg = bpy.context.evaluated_depsgraph_get()
            for _ in range(12):
                hit, p, nor, fi, o, _m = sc.ray_cast(dg, at, d)
                if not hit:
                    break
                print('PICK', cid, o.name, o.material_slots[o.data.polygons[fi].material_index].name if o.material_slots else '', [round(v, 3) for v in p], [round(v, 2) for v in nor])
                at = p + d * 1e-4
            return
        r = sc.render
        what = [('w', (1, 1, 1)), ('b', (0, 0, 0))] if not colour else [('c' + '_'.join(map(str, colour)), [((v / 255 + 0.055) / 1.055) ** 2.4 if v > 10 else v / 3294.6 for v in colour])]
        for tag, rgb in what:
            for b in paints:
                b.default_value = (*rgb, 1)
            r.filepath = RAW + '/%s_%s.png' % (cid, tag)
            node = sc.node_tree.nodes['MASK']
            node.mute = tag != 'w'
            node.file_slots[0].path = cid + '_m#'
            bpy.ops.render.render(write_still=True)
        for o, m in old.items():
            o.matrix_world = m
        bpy.context.view_layer.update()
        if not colour:
            p = RAW + '/%s_m1.png' % cid
            if os.path.exists(p):
                os.replace(p, RAW + '/%s_m.png' % cid)
        print('SHOT', cid, flush=True)

    def painted_pixels(t, b, pix):
        """a body whose paint is only a colour in its picture (paint, lamps, grilles in one atlas): the pixels of that colour (any shade of
        it) become the paint, the rest keep the picture. Gives back the paint's colour socket"""
        import numpy as np
        i = b.inputs
        src = i['Base Color'].links[0].from_node
        while src.type != 'TEX_IMAGE':
            src = next(l.from_node for s in src.inputs for l in s.links)
        im = src.image; w, h = im.size
        a = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(a)
        a = a.reshape(h, w, 4)[::-1, :, :3].copy()  # top row first, sRGB values 0..1
        ref = np.array(pix['rgb'], np.float32) / 255
        v = a.max(2); near = np.abs(a / np.maximum(v, 1e-3)[..., None] - ref / ref.max()).max(2)
        m = np.clip((pix.get('tol', 0.2) - near) / 0.04, 0, 1) * np.clip((v / ref.max() - pix.get('dark', 0.3)) / 0.08, 0, 1)
        for x0, y0, x1, y1 in pix.get('add', []):
            m[y0 * h // 1024:y1 * h // 1024, x0 * w // 1024:x1 * w // 1024] = 1
        for x0, y0, x1, y1 in pix.get('no', []):
            m[y0 * h // 1024:y1 * h // 1024, x0 * w // 1024:x1 * w // 1024] = 0
        lin = np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
        shade = np.clip(v / ref.max(), 0, 1) ** 1.5
        for x0, y0, x1, y1 in pix.get('add', []):
            shade[y0 * h // 1024:y1 * h // 1024, x0 * w // 1024:x1 * w // 1024] = 1

        def image(rgb):
            q = bpy.data.images.new('pix', w, h, float_buffer=True); q.colorspace_settings.name = 'Non-Color'
            q.pixels.foreach_set(np.dstack([rgb, np.ones((h, w))]).astype(np.float32)[::-1].ravel()); q.update(); q.pack()
            n = t.nodes.new('ShaderNodeTexImage'); n.image = q
            for l in src.inputs['Vector'].links:
                t.links.new(l.from_socket, n.inputs['Vector'])
            return n
        rest, mask = image(lin * (1 - m)[..., None]), image(np.dstack([m * shade, m, np.zeros_like(m)]))
        sep = t.nodes.new('ShaderNodeSeparateRGB'); t.links.new(mask.outputs[0], sep.inputs[0])
        mul = t.nodes.new('ShaderNodeMixRGB'); mul.blend_type = 'MIX'; mul.inputs[1].default_value = (0, 0, 0, 1); t.links.new(sep.outputs[0], mul.inputs[0])
        add = t.nodes.new('ShaderNodeMixRGB'); add.blend_type = 'ADD'; add.inputs[0].default_value = 1
        t.links.new(rest.outputs[0], add.inputs[1]); t.links.new(mul.outputs[0], add.inputs[2]); t.links.new(add.outputs[0], i['Base Color'])
        met = t.nodes.new('ShaderNodeMath'); met.operation = 'MULTIPLY'; met.inputs[1].default_value = 0.55
        t.links.new(sep.outputs[1], met.inputs[0]); t.links.new(met.outputs[0], i['Metallic']); t.links.new(sep.outputs[1], i['Clearcoat'])
        for key, val in (('Roughness', 0.36), ('Clearcoat Roughness', 0.02), ('Alpha', 1.0), ('Specular', 0.5)):
            for l in list(i[key].links):
                t.links.remove(l)
            i[key].default_value = val
        o = t.nodes.new('ShaderNodeOutputAOV'); o.name = 'paint'; t.links.new(sep.outputs[1], o.inputs['Value'])
        return mul.inputs[2]

    def pieces(me, P):
        """the loose piece of every corner (corners at one place are one: a .glb splits them at its seams)"""
        import numpy as np
        key = np.unique(np.round(P, 4), axis=0, return_inverse=True)[1].reshape(-1)
        par = np.arange(key.max() + 1)

        def top(x):
            while par[x] != x:
                par[x] = par[par[x]]; x = par[x]
            return x
        for e in me.edges:
            a, b = top(key[e.vertices[0]]), top(key[e.vertices[1]])
            if a != b:
                par[a] = b
        return np.array([top(x) for x in key])

    def world(o):
        me = o.data; n = len(me.vertices); co = np.empty(n * 3); me.vertices.foreach_get('co', co)
        return (np.c_[co.reshape(-1, 3), np.ones(n)] @ np.array(o.matrix_world).T)[:, :3]

    def lamp_covers(cid, k, ms, glass, lo, hi):
        """many cars wear the window glass over the headlamps too (a white sheet or a black hole in the photo): those pieces become clear"""
        clear = None
        for o in ms:
            slots = [i for i, s in enumerate(o.material_slots) if s.material and s.material.name in glass]
            if not slots or not len(o.data.vertices):
                continue
            P = world(o); me = o.data; root = pieces(me, P); far = set()
            for r in set(root):
                q = P[root == r]
                if q[:, 1].max() < lo.y + 0.32 * (hi.y - lo.y) and q[:, 2].max() < lo.z + 0.68 * (hi.z - lo.z):
                    far.add(r)
            if not far:
                continue
            if me.users > 1:
                me = o.data = me.copy()
            if not clear:
                clear = o.material_slots[slots[0]].material.copy(); clear.name = 'lampcover'
                b = next(x for x in clear.node_tree.nodes if x.type == 'BSDF_PRINCIPLED')
                b.inputs['Base Color'].default_value = (0.05, 0.05, 0.05, 1); b.inputs['Alpha'].default_value = 0.1
            me.materials.append(clear); j = len(me.materials) - 1; n = 0
            o.material_slots[j].material = clear
            for f in me.polygons:
                if f.material_index in slots and root[f.vertices[0]] in far:
                    f.material_index = j; n += 1
            print('LAMP', cid, o.name, n, 'faces clear')

    def cut(cid, k, ms):
        """marks that are their own faces: by the part of the picture they read (uvcut) or by where they stand in the photo (cut)"""
        import bmesh
        import numpy as np
        V = np.array(bpy.context.scene.camera.matrix_world.inverted())
        paint = next((s.material for o in ms for s in o.material_slots if s.material and any(n.type == 'OUTPUT_AOV' for n in s.material.node_tree.nodes)), None)
        for q in k.get('uvcut', []) + k.get('cut', []) + k.get('topaint', []):
            uvs = q in k.get('uvcut', [])
            x0, y0, x1, y1 = q[1:]
            for o in ms:
                slots = {i for i, s in enumerate(o.material_slots) if s.material and re.search(q[0], s.material.name, re.I)}
                if not slots:
                    continue
                me = o.data
                if uvs:
                    if not me.uv_layers.active:
                        continue
                    u = me.uv_layers.active.data
                    kill = []
                    for f in me.polygons:
                        a = sum((u[l].uv for l in f.loop_indices), Vector((0, 0))) / f.loop_total
                        if f.material_index in slots and x0 <= a.x % 1 * 1024 <= x1 and y0 <= (1 - a.y % 1) * 1024 <= y1:
                            kill.append(f.index)
                else:
                    P = world(o)
                    if not len(P):
                        continue
                    c = np.c_[P, np.ones(len(P))] @ V.T
                    px = 700 + c[:, 0] / -c[:, 2] * 50 / 36 * 1400; py = 400 - c[:, 1] / -c[:, 2] * 50 / 36 * 1400
                    inside = (px >= x0) & (px <= x1) & (py >= y0) & (py <= y1)
                    if not inside.any():
                        continue
                    root = pieces(me, P)
                    out = set(root[~inside])
                    kill = [f.index for f in me.polygons if f.material_index in slots and root[f.vertices[0]] not in out]
                if kill:
                    if me.users > 1:
                        me = o.data = me.copy()
                    if q in k.get('topaint', []):
                        me.materials.append(paint); o.material_slots[len(me.materials) - 1].material = paint
                        for i in kill:
                            me.polygons[i].material_index = len(me.materials) - 1
                        print('TOPAINT', cid, o.name, len(kill), 'faces')
                        continue
                    b = bmesh.new(); b.from_mesh(me); b.faces.ensure_lookup_table()
                    bmesh.ops.delete(b, geom=[b.faces[i] for i in kill], context='FACES'); b.to_mesh(me); b.free()
                    print('CUT', cid, o.name, len(kill), 'faces')

    def looks(cid, k, ms):
        """the paint, the glass and the lamps' lenses the way the studio wants them; gives back the paint's shaders"""
        out = []
        isp = re.compile(k.get('paint', PAINT), re.I)
        notp = re.compile(k.get('nopaint', r'interior|_fill$|trim|decals'), re.I)
        done = set()
        for m in [s.material for o in ms for s in o.material_slots if s.material]:
            if m.name in done or not m.node_tree:
                continue
            done.add(m.name)
            n, t = m.name, m.node_tree
            for b in [b for b in t.nodes if b.type == 'BSDF_PRINCIPLED']:
                i = b.inputs

                def put(key, v):
                    for l in list(i[key].links):
                        t.links.remove(l)
                    i[key].default_value = v
                own = [v for q, v in k.get('mat', {}).items() if re.search(q, n, re.I)]
                pix = next((v for q, v in k.get('pix', {}).items() if re.search(q, n, re.I)), None)
                if pix:
                    out.append(painted_pixels(t, b, pix))
                    print('MAT', cid, n, 'PIX')
                    continue
                kind = ''
                if isp.search(n) and not notp.search(n):
                    kind = 'PAINT'
                    put('Base Color', (1, 1, 1, 1)); put('Metallic', 0.55); put('Roughness', 0.36); put('Clearcoat', 1.0); put('Clearcoat Roughness', 0.02); put('Alpha', 1.0)
                    put('Emission', (0, 0, 0, 1)); put('Specular', 0.5)
                    out.append(i['Base Color'])
                    if not any(q.type == 'OUTPUT_AOV' for q in t.nodes):
                        a = t.nodes.new('ShaderNodeOutputAOV'); a.name = 'paint'; a.inputs['Value'].default_value = 1
                elif re.search(r'glass_?surr|surround|glassedge|glass_edge', n, re.I):
                    kind = 'EDGE'
                    put('Base Color', (0.006, 0.006, 0.007, 1)); put('Roughness', 0.12); put('Alpha', 1.0)
                elif re.search(r'red|orange|amber|tail', n, re.I) and re.search(r'glass|lens|lamp', n, re.I):
                    kind = 'LENS'
                    put('Alpha', 0.62 if re.search('red|tail', n, re.I) else 0.5); put('Roughness', 0.05); put('Specular', 0.7)
                elif (re.search(r'light|lamp|lens|clear', n, re.I) and re.search(r'glass|lens', n, re.I)):
                    kind = 'CLEAR'
                    put('Base Color', (0.05, 0.05, 0.05, 1)); put('Alpha', 0.1); put('Roughness', 0.02); put('Metallic', 0.0); put('Specular', 0.6)
                elif re.search(r'glass|window|windiws|whindow|seethrough|windshield', n, re.I):
                    kind = 'GLASS'
                    GLASS.add(n)
                    put('Base Color', (0.012, 0.014, 0.016, 1)); put('Roughness', 0.02); put('Alpha', 0.72); put('Metallic', 0.0); put('Specular', 0.9)
                src = i['Base Color'].links[0].from_node if i['Base Color'].links else None
                if src and src.type == 'TEX_IMAGE' and src.image and src.image.size[0] <= 8:
                    q = src.image.pixels[:3]
                    if min(q[0], q[2]) > 0.4 and q[1] < 0.25 * min(q[0], q[2]):
                        kind = 'MAGENTA -> white'  # a colour the model lost (the white of the performante's flag stripe)
                        put('Base Color', (0.75, 0.75, 0.75, 1))
                for v in own:
                    kind += ' OWN'
                    for key, val in v.items():
                        if val is None:  # only take its picture off
                            for l in list(i[key].links):
                                t.links.remove(l)
                            continue
                        put(key, tuple(val) + (1,) if isinstance(val, (tuple, list)) else val)
                print('MAT', cid, n, kind)
        return out

    def studio(k, lo, hi):
        """studio_car.py's lights, camera and floor (made once a car: they follow its size)"""
        sc = bpy.context.scene
        for o in [o for o in bpy.data.objects if o.name.startswith('STU')]:
            bpy.data.objects.remove(o)
        c = (lo + hi) / 2
        a = math.radians(180 + THETA)
        d = Vector((math.sin(a), math.cos(a), 0)); s = Vector((d.y, -d.x, 0)); Z = Vector((0, 0, 1))
        ground = lo.z + k.get('up', 0)
        me = bpy.data.meshes.new('STUfloor'); me.from_pydata([(-30, -30, ground), (30, -30, ground), (30, 30, ground), (-30, 30, ground)], [], [(0, 1, 2, 3)])
        floor = bpy.data.objects.new('STUfloor', me); sc.collection.objects.link(floor); floor.is_shadow_catcher = True

        def lamp(v, wide, tall, watts, col=(1, 1, 1)):
            l = bpy.data.lights.new('STU', 'AREA'); l.shape = 'RECTANGLE'; l.size, l.size_y, l.energy, l.color = wide, tall, watts, col
            o = bpy.data.objects.new('STU', l); sc.collection.objects.link(o)
            o.location = c + v
            o.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler()
            return o
        lamp(Z * 3.4 - d * 0.7, 1.5, 7.5, 520).rotation_euler = (0, 0, 0)
        lamp(s * 5.5 + d * 2.2 + Z * 1.5, 0.55, 5, 150)
        lamp(-s * 5.5 + d * 2.6 + Z * 1.2, 0.45, 4.5, 80)
        lamp(-d * 5 + s * 3.4 + Z * 2.4, 1.2, 4, 420, (1, 0.86, 0.68))
        lamp(-d * 5 - s * 3.4 + Z * 2.4, 1.2, 4, 420, (0.72, 0.86, 1))
        lamp(d * 7 + Z * 0.5, 5, 0.5, 40)
        cd = bpy.data.cameras.new('STU'); cd.lens = 50
        cam = bpy.data.objects.new('STU', cd); sc.collection.objects.link(cam); sc.camera = cam
        cam.location = Vector((c.x, c.y, ground)) + d * 7.6 + Z * 0.95
        cam.rotation_euler = (Vector((c.x, c.y, ground + 0.62)) - cam.location).to_track_quat('-Z', 'Y').to_euler()

    def setup():
        sc = bpy.context.scene
        w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
        bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.42, 0.46, 0.52, 1); bg.inputs[1].default_value = 0.06
        r = sc.render
        r.engine = 'CYCLES'; r.film_transparent = True; r.use_persistent_data = True
        r.resolution_x, r.resolution_y = (700, 400) if quick else (1400, 800)
        r.image_settings.file_format = 'PNG'; r.image_settings.color_mode = 'RGBA'
        p = bpy.context.preferences.addons['cycles'].preferences
        for kind in ('OPTIX', 'CUDA'):
            try:
                p.compute_device_type = kind; p.get_devices()
                for dev in p.devices:
                    dev.use = dev.type == kind
                sc.cycles.device = 'GPU'
                break
            except Exception as e:
                print(e)
        cy = sc.cycles
        cy.samples = 24 if quick else 128; cy.use_denoising = True; cy.max_bounces = 8; cy.transparent_max_bounces = 24
        sc.view_settings.view_transform = 'Filmic'; sc.view_settings.look = 'High Contrast'
        a = sc.view_layers[0].aovs.add(); a.name = 'paint'; a.type = 'VALUE'
        sc.use_nodes = True
        t = sc.node_tree
        rl = next(n for n in t.nodes if n.type == 'R_LAYERS')
        o = t.nodes.new('CompositorNodeOutputFile'); o.name = 'MASK'; o.base_path = RAW
        o.format.file_format = 'PNG'; o.format.color_mode = 'BW'; o.format.color_depth = '8'
        o.format.color_management = 'OVERRIDE'; o.format.view_settings.view_transform = 'Raw'
        t.links.new(rl.outputs['paint'], o.inputs[0])

    for f in dict.fromkeys(j[1] for j in jobs):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        (bpy.ops.import_scene.fbx if f.lower().endswith('.fbx') else bpy.ops.import_scene.gltf)(filepath=f)
        bpy.context.view_layer.update()
        setup()
        for cid, src, root in jobs:
            if src == f:
                try:
                    shot(cid, src, root)
                except Exception:
                    import traceback
                    traceback.print_exc()
                    print('FAILED', cid, flush=True)


# ---------------------------------------------------------------- the layers
def fill(a, box):
    """a box of the photo painted out: a smooth skin from its edge inwards (no seam, no star shape), or with two more numbers a copy
    of the picture that far away (a grille)"""
    import cv2
    import numpy as np
    from scipy.sparse import lil_matrix
    from scipy.sparse.linalg import splu
    x0, y0, x1, y1 = box[:4]
    if len(box) == 6:
        q = a[y0 + box[5]:y1 + box[5], x0 + box[4]:x1 + box[4]].copy()
        e = np.zeros((y1 - y0 + 2, x1 - x0 + 2), np.float32); e[1:-1, 1:-1] = 1
        e = np.clip(cv2.distanceTransform((e > 0).astype(np.uint8), cv2.DIST_L2, 3)[1:-1, 1:-1] / 3, 0, 1)
        e = e[..., None] if a.ndim == 3 else e
        a[y0:y1, x0:x1] = a[y0:y1, x0:x1] * (1 - e) + q * e
        return
    h, w = y1 - y0, x1 - x0
    n = h * w
    K = lil_matrix((n, n)); at = lambda y, x: y * w + x
    v = a.reshape(*a.shape[:2], -1); r = np.zeros((n, v.shape[2]))
    for y in range(h):
        for x in range(w):
            j = at(y, x); K[j, j] = 4
            for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0)):
                if 0 <= y + dy < h and 0 <= x + dx < w:
                    K[j, at(y + dy, x + dx)] = -1
                else:
                    r[j] += v[y0 + y + dy, x0 + x + dx]
    v[y0:y1, x0:x1] = splu(K.tocsc()).solve(r).reshape(h, w, -1)


def layers(i):
    import cv2
    import numpy as np
    from PIL import Image
    k = spec(i)

    def load(t):
        a = np.array(Image.open(RAW + '/%s_%s.png' % (i, t)).convert('RGBA')).astype(np.float32) / 255
        return a
    W, B = load('w'), load('b')
    M = np.array(Image.open(RAW + '/%s_m.png' % i).convert('L')).astype(np.float32) / 255
    for b in k.get('inpaint', []):  # a mark in the photo (x0, y0, x1, y1): painted out in both photos and in the mask
        for a in (W, B, M):
            fill(a, b)
    A = np.minimum(W[..., 3], B[..., 3])
    H, L = A.shape
    # the car's edge and the shadow round it (as finish_car.py)
    lum = np.maximum(W[..., :3].max(2), B[..., :3].max(2))
    car = ((A > 0.78) & (lum > 0.055)).astype(np.uint8)
    car = cv2.morphologyEx(car, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(car)
    big = 1 + int(np.argmax(st[1:, 4]))
    for j in range(1, n):
        if j != big and st[j, 4] < 60:
            car[lab == j] = 0
    ys, xs = np.nonzero(car)
    tyre = np.nonzero(((A > 0.9) & (lum > 0.008)).sum(1) > 12)[0].max()  # the lowest row that is still car: under it only shadow, which fades away
    x0, x1, y0, y1 = max(0, xs.min() - 3), min(L, xs.max() + 4), max(0, ys.min() - 3), min(H, tyre + 28)
    shadow = (lum <= 0.024) & (A < 0.98)
    X = (np.arange(L) - x0) / (x1 - x0)
    side = np.clip(np.minimum(X, 1 - X) / 0.12, 0, 1)
    Y = np.clip((y1 - 1 - np.arange(H)) / 25.0, 0, 1)
    Y = Y * Y * (3 - 2 * Y)
    fade = (np.where(shadow, side[None, :], 1.0) * Y[:, None]).astype(np.float32)
    A = A * fade
    # premultiplied: everything after this is a straight sum, so it holds for any colour
    w, b = W[..., :3] * A[..., None], B[..., :3] * A[..., None]
    ms = np.clip(cv2.dilate(M, np.ones((3, 3), np.uint8)) * 4, 0, 1)
    dif = np.clip(w - b, 0, None)
    G = dif.mean(2) * ms
    b = b + dif * (1 - ms)[..., None] * 0.5
    crop = lambda a: a[y0:y1, x0:x1]
    A, b, G, ms = crop(A), crop(b), crop(G), crop(ms)
    s = min(512 / A.shape[1], 256 / A.shape[0], 1)
    size = (round(A.shape[1] * s), round(A.shape[0] * s))
    fit = lambda a: np.dstack([np.array(Image.fromarray(np.ascontiguousarray(a[..., c]), 'F').resize(size, Image.LANCZOS)) for c in range(a.shape[2])])
    A, b, G, ms = fit(A[..., None])[..., 0], fit(b), fit(G[..., None])[..., 0], fit(ms[..., None])[..., 0]
    A = np.clip(A, 0, 1)
    # a little more punch and crispness, the same on both layers
    soft = lambda a: cv2.GaussianBlur(a, (0, 0), 0.8)
    solid = cv2.erode((A > 0.97).astype(np.float32), np.ones((3, 3), np.uint8))
    b = b + 0.45 * (b - soft(b)) * solid[..., None]
    G = G + 0.45 * (G - soft(G)) * solid
    g = b.mean(2, keepdims=True); b = g + (b - g) * 1.10
    b = np.clip(b, 0, A[..., None]); G = np.clip(G, 0, A - b.max(2))
    G[G < 0.006] = 0
    # split: b = d.a * d ; G = (1 - d.a) * p.a * p ; the two alphas together give A
    room = np.maximum(A - b.max(2), 1e-4)
    p0 = np.clip(G / room, 0, 1)
    full = cv2.erode((ms > 0.97).astype(np.uint8), np.ones((3, 3), np.uint8)) * (G > 0.02)  # wholly paint: its own shade; the rest carries on from it
    p = cv2.inpaint(((0.5 + 0.5 * p0) * 255).round().astype(np.uint8), 1 - full.astype(np.uint8), 3, cv2.INPAINT_TELEA).astype(np.float32) / 255
    p = np.maximum(p, np.maximum(p0, 0.5))
    da = np.clip(A - G / p, 0, 1)
    pa = np.where(G > 0, (A - da) / np.maximum(1 - da, 1e-4), 0)
    d = np.where(da[..., None] > 1e-3, b / np.maximum(da, 1e-3)[..., None], 0)
    # the paint runs 2 px on under the solid parts, so the join never shows the card when the game scales the pictures
    on = (pa > 0.5).astype(np.uint8)
    near = cv2.dilate(on, np.ones((5, 5), np.uint8)) > 0
    pa = np.where((G <= 0) & near & (da > 0.985), 1.0, pa)
    os.makedirs(DEST, exist_ok=True)
    json.dump([int(v) for v in (x0, y0, x1, y1)], open(RAW + '/%s.box' % i, 'w'))
    im = lambda rgb, a: Image.fromarray((np.clip(np.dstack([rgb, a]), 0, 1) * 255).round().astype(np.uint8), 'RGBA')
    im(np.repeat(p[..., None], 3, 2), pa).save(DEST + '/%s_p.png' % i, optimize=True)
    im(d, da).save(DEST + '/%s_d.png' % i, optimize=True)
    return size


def put_together(i, rgb, bg=(44, 47, 53)):
    """what the game shows: d over p * colour over the card"""
    import numpy as np
    from PIL import Image
    p = np.array(Image.open(DEST + '/%s_p.png' % i)).astype(np.float32) / 255
    d = np.array(Image.open(DEST + '/%s_d.png' % i)).astype(np.float32) / 255
    o = np.ones((*p.shape[:2], 3), np.float32) * np.array(bg) / 255
    o = o * (1 - p[..., 3:]) + p[..., :3] * np.array(rgb) / 255 * p[..., 3:]
    o = o * (1 - d[..., 3:]) + d[..., :3] * d[..., 3:]
    return Image.fromarray((o * 255).round().astype(np.uint8))


def prove(ids, cols):
    """each car in each colour: the direct photo, the two layers, the difference (x 4)"""
    import numpy as np
    from PIL import Image, ImageFilter
    rows = []
    for i in ids:
        x0, y0, x1, y1 = json.load(open(RAW + '/%s.box' % i))
        for c in cols:
            f = RAW + '/%s_c%d_%d_%d.png' % (i, *c)
            if not os.path.exists(f):
                continue
            a = np.array(Image.open(f).convert('RGBA')).astype(np.float32)[y0:y1, x0:x1] / 255
            L = put_together(i, c)
            a = Image.fromarray(((a[..., :3] * a[..., 3:] + (1 - a[..., 3:]) * np.array((44, 47, 53)) / 255) * 255).round().astype(np.uint8)).resize(L.size, Image.LANCZOS)
            a = a.filter(ImageFilter.UnsharpMask(0.8, 45, 0))
            D = np.abs(np.array(a).astype(int) - np.array(L).astype(int))
            row = Image.new('RGB', (L.width * 3 + 20, L.height + 10), (44, 47, 53))
            row.paste(a, (0, 5)); row.paste(L, (L.width + 10, 5)); row.paste(Image.fromarray(np.clip(D * 4, 0, 255).astype(np.uint8)), (L.width * 2 + 20, 5))
            rows.append(row)
            M = np.array(Image.open(DEST + '/%s_p.png' % i))[..., 3] > 128
            print(i, c, 'mean difference on the paint %.1f of 255, everywhere %.1f' % (D[M].mean(), D.mean()))
    S = Image.new('RGB', (max(r.width for r in rows), sum(r.height for r in rows)), (44, 47, 53))
    y = 0
    for r in rows:
        S.paste(r, (0, y)); y += r.height
    S.save(OUT + '/prove.png')


def colours():
    t = open(HERE + '/src/shared/Cars.lua', encoding='utf-8').read()
    c = {m[0]: tuple(int(v) for v in m[1].split(',')) for m in re.findall(r'\{ Id = "(\w+)".*?[ ,]Color = Color3\.fromRGB\(([^)]+)\)', t)}
    for a, b in (('bugotti_veyron_sport', 'bugotti_veyron'), ('bugotti_veyron_top', 'bugotti_veyron')):
        c[a] = c[b]
    return c


def main():
    cmd, a = sys.argv[1], sys.argv[2:]
    quick = 'quick' in a
    ids = [i for i in a if i in SRC] or (list(SRC) if 'all' in a else [])
    os.makedirs(RAW, exist_ok=True)
    if cmd == 'glb':
        os.makedirs(GLB, exist_ok=True)
        for i in RAWS:
            j = HERE + '/tools/logo_paint/%s.json' % i
            if os.path.exists(j):
                subprocess.run([sys.executable, HERE + '/tools/paint_glb.py', HERE + '/' + json.load(open(j, encoding='utf-8'))['src'], GLB + '/%s.glb' % i, j])
    elif cmd in ('render', 'direct'):
        ids = [i for i in SRC if i in ids]  # (the cars of one pack come together: it is loaded once)
        subprocess.run([BLENDER, '-b', '--factory-startup', '--python', os.path.abspath(__file__), '--', json.dumps({'ids': ids, 'quick': quick, 'colour': [int(v) for v in a[1].split(',')] if cmd == 'direct' else None})])
    elif cmd == 'layers':
        f = DEST + '/sizes.json'
        z = json.load(open(f)) if os.path.exists(f) else {}
        for i in ids:
            z[i] = list(layers(i))
            print(i, z[i])
        z = {i: z[i] for i in sorted(z)}
        json.dump(z, open(f, 'w'), indent=1)
    elif cmd == 'prove':
        prove(ids, PROVE)
    elif cmd == 'sheet':
        from PIL import Image, ImageDraw
        c, done = colours(), [i for i in SRC if os.path.exists(DEST + '/%s_d.png' % i)]
        ids = ids or sorted(done)
        w, h = 540, 300
        for n in range(0, len(ids), 12):
            S = Image.new('RGB', (w * 3, h * 4), (44, 47, 53))
            for j, i in enumerate(ids[n:n + 12]):
                im = put_together(i, c[i])
                x, y = j % 3 * w, j // 3 * h
                S.paste(im, (x + (w - im.width) // 2, y + 24 + (h - 24 - im.height) // 2))
                ImageDraw.Draw(S).text((x + 8, y + 6), i, fill=(170, 175, 185))
            S.save(OUT + '/sheet_%d.png' % (n // 12 + 1))
            print(OUT + '/sheet_%d.png' % (n // 12 + 1))


if __name__ == '__main__':
    try:
        import bpy  # noqa: F401
        J = json.loads(sys.argv[sys.argv.index('--') + 1])
        in_blender([(i, *SRC[i]) for i in J['ids']], J['quick'], J['colour'])
    except ImportError:
        main()
