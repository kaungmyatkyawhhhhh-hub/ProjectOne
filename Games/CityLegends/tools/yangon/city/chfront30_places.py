# run inside chfront30_shot.py: where everything stands on photo 21 (pixel x of the foot -> studs), or the pieces in a row
VF = 58.; Y0 = float(on(1180, 1277, VF)[1]); print('ground', Y0, 'fence v', VF)
U = lambda x, v: float(on(x, 1240, v)[0])
if not row:
    plane(6, VF + 13, Y0, (118, 94, 80), 'pavement'); plane(VF + 13, 300, Y0 - .5, (70, 66, 64), 'road')
    for x, n, s, t in ((187, 'palm_tall', .97, 20), (350, 'palm_young', 1, 200), (770, 'palm_young', .93, 60), (1075, 'palm_young', 1.12, 130), (1224, 'palm_young', 1.1, 300), (1410, 'palm_young', 1.12, 10), (1747, 'palm_tall', 1, 140), (1905, 'palm_tall', .9, 250), (-20, 'palm_young', 1, 90)):
        put(n, U(x, VF - 5), VF - 5, Y0, t, (s, s, s))
    for i, (a, b, n) in enumerate(((-30, 112, 'a'), (116, 268, 'a'), (276, 476, 'c'), (484, 634, 'a'), (622, 790, 'c'), (795, 930, 'b'), (934, 1068, 'b'), (1082, 1240, 'a'), (1254, 1400, 'a'), (1420, 1562, 'b'), (1566, 1702, 'b'), (1756, 1925, 'c'))):
        v = VF - 13; w = U(b, v) - U(a, v); s = w / INFO['clip_' + n]['size'][0] * 1.06; put('clip_' + n, U((a + b) / 2, v), v, Y0, (0, 180)[i % 2], (s, 1, 1))
    def run(n, a, b): put(n, (U(a, VF) + U(b, VF)) / 2, VF, Y0, 0, ((U(b, VF) - U(a, VF)) / INFO[n]['size'][0], 1, 1))
    for n, a, b in (('fence_half', -60, 172), ('fence_half', 293, 530), ('gate', 533, 738), ('fence', 740, 1180), ('fence', 1180, 1620), ('gate', 1768, 1960)): run(n, a, b)
    for x in (192, 275, 1638, 1722): put('pier', U(x, VF), VF, Y0)
else:                                                    # a plain line-up under the same sun
    for o in list(sc.objects):
        if o.type == 'MESH': o.hide_render = True
    plane(-200, 200, 0, (120, 104, 92), 'floor')
    x = -46
    for n, w in (('palm_tall', 17), ('palm_young', 15), ('clip_a', 10.5), ('clip_b', 10), ('clip_c', 12)): put(n, x + w / 2, 0, 0); x += w
    put('gate', -36, 14, 0); put('pier', -28, 14, 0); put('fence', -14.6, 14, 0); put('pier', -1.2, 14, 0); put('fence_half', 6.4, 14, 0)
    co.matrix_world = Matrix.Translation(Vector((-13, -78, 7))) @ Matrix.Rotation(math.radians(92), 4, 'X'); q.lens = 38; q.shift_x = q.shift_y = 0; sc.render.resolution_x, sc.render.resolution_y = 1920, 900
