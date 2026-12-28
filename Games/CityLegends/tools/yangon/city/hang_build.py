"""hang_build.py (28 Dec 2026): the 14 pieces HNG_* (after hang_atlas2.py). Run: python tools/yangon/city/hang_build.py"""
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from hang_mesh import M, uv, sheet, save
def hood(m, x0, x1, y, deep, kind, a, z0=.1, rise=.46, struts=True):
    w = (x1 - x0) / (3. if kind in ('blue', 'bluerust', 'rust') else 1.5); prof = [(z0 + (deep - z0) * k, y + rise * h) for k, h in ((0, 1), (.42, .9), (.76, .66), (.95, .32), (1, 0))]; sheet(m, x0, x1, prof, kind, a, min(1, a + w))
    if struts:
        for x in (x0 + .06, x1 - .06): m.tube([(x, y + .1, deep - .1), (x, y - .22, z0 - .02)], .013, 's_steel')
def ac(m, x, y, z=.12, pipe=1.0, side=1):
    m.box(x, y, z, x + .8, y + .55, z + .3, 'acside', 'acfront', tb='s_box')
    for bx in (x + .1, x + .66): m.box(bx, y - .05, .02, bx + .04, y - .01, z + .32, faces='flrb')
    px = x + .8 if side > 0 else x; m.tube([(px, y + .2, z + .1), (px + .06 * side, y + .22, z + .02), (px + .07 * side, y + .4, .11), (px + .07 * side, y + pipe, .11), (px + .05 * side, y + pipe + .05, .0)], .022, 's_pipe')
def dish(m, x, y, z, kind, yaw=.4, tilt=.5, r=.35, wall=0.):
    d = np.array([np.sin(yaw) * np.cos(tilt), np.sin(tilt), np.cos(yaw) * np.cos(tilt)]); a = np.cross([0, 1, 0], d); a /= np.linalg.norm(a); b = np.cross(d, a); c = np.array([x, y, z]); n = 12
    X, Y, W, H = uv(kind); cu, cv, ru = (X + W) / 2, (Y + H) / 2, (W - X) / 2 * .97; P, Q, T = [c - d * .09], [d], [(cu, cv)]
    for k in range(n): w = 2 * np.pi * k / n; e = a * np.cos(w) + b * np.sin(w); P.append(c + e * r); Q.append(d * .9 - e * .45); T.append((cu + ru * np.cos(w), cv - ru * np.sin(w)))
    P, Q = np.array(P), np.array(Q); f = [q for k in range(n) for q in (0, 1 + k, 1 + (k + 1) % n)]; m.add(P, Q, T, f); m.add(P - d * .02, -Q, T, [f[k + j] for k in range(0, len(f), 3) for j in (0, 2, 1)])
    foc = c + d * .3 - b * .06; m.tube([c - b * r * .96, foc], .011, 's_steel'); m.tube([foc + d * .03, foc - d * .07], .032, 's_pipe', 4); m.tube([c - d * .12, (x, y - .1, max(wall, z - .3)), (x, y - .1, wall)], .02, 's_steel')
def wash(m, x0, y, z, kind, w=1.7, wall=0., wind=.06):
    h = w * 320 / 512; a = np.linspace(0, 1, 5); u0, v0, u1, v1 = uv(kind); g = lambda k: np.sin(k * 7.) * wind
    m.grid([[(x0 + w * k, y - h, z + g(k) + .04) for k in a], [(x0 + w * k, y, z) for k in a]], [[(-np.cos(k * 7.) * wind * 4, 0, 1) for k in a]] * 2, [[(u0 + (u1 - u0) * k, v1) for k in a], [(u0 + (u1 - u0) * k, v0) for k in a]], True)
    for x in (x0 - .02, x0 + w + .02): m.tube([(x, y - .02, z + .05), (x, y - .02, wall)], .014, 's_steel')
def plants(m, x0, y, z, kind, w=1.6, shelf=.24, a=0., b=1., wall=0.):
    ww = w * (b - a); m.quad((x0, y, z), (x0 + ww, y, z), (x0 + ww, y + w / 2, z + .09), (x0, y + w / 2, z + .09), uv(kind, a, b), True)
    if shelf:
        m.box(x0, y - .05, z - shelf / 2, x0 + ww, y - .005, z + shelf / 2, tb='s_wood')
        for x in (x0 + .12, x0 + ww - .12): m.tube([(x, y - .06, z + shelf * .3), (x, y - .3, wall)], .012, 's_steel')
def loose(m, x0, x1, y, h=.42, z=.11, a=0., b=1.): m.quad((x0, y, z), (x1, y, z), (x1, y + h, z), (x0, y + h, z), uv('loose', a, b))
def cage(m, x0, x1, y0, y1, d):
    m.quad((x0, y0, d), (x1, y0, d), (x1, y1, d), (x0, y1, d), uv('cage', pad=0), True); s = d / (x1 - x0)
    m.quad((x0, y0, .03), (x0, y0, d), (x0, y1, d), (x0, y1, .03), uv('cage', 0, s, pad=0), True); m.quad((x1, y0, d), (x1, y0, .03), (x1, y1, .03), (x1, y1, d), uv('cage', 1 - s, 1, pad=0), True)
    m.box(x0 - .01, y0 - .07, .03, x1 + .01, y0 - .01, d + .02, 's_steel', tb='s_dark')
def bush(m, x0, y, w, z=.13): m.quad((x0, y, z), (x0 + w, y, z), (x0 + w, y + w * .66, z + .22), (x0, y + w * .66, z + .22), uv('bush'), True)
def cluster(k):
    m = M()
    if k == 1: cage(m, .6, 2.4, .74, 2.39, .66); hood(m, .5, 2.5, 2.33, .84, 'blue', .02, struts=False); ac(m, 1.7, .1, pipe=.5); loose(m, .0, 1.9, .02, .4, b=.62)
    if k == 2: hood(m, .55, 2.45, 2.32, .85, 'bluerust', .3); wash(m, .62, 2.12, .6, 'wash1', 1.7); ac(m, .12, .1, pipe=1.5, side=-1); dish(m, 2.56, .5, .42, 'dishgrey', -.35, .55)
    if k == 3: hood(m, .55, 2.45, 2.32, .75, 'green', 0., rise=.4); dish(m, .36, 1.72, .42, 'dishblue', .45, .5); ac(m, 1.95, .1, pipe=1.1); bush(m, 2.28, 1.25, .72); loose(m, .0, 3., .0, .42)
    if k == 4: plants(m, 1.0, .62, .36, 'plantA', 1.55); ac(m, .1, .1, pipe=1.9, side=-1); loose(m, 1.0, 3., .0, .36, b=.66)
    if k == 5: wash(m, .75, 2.42, .34, 'wash2', 1.75); dish(m, .4, 2.5, .36, 'dishgrey', .4, .5)
    if k == 6: hood(m, .06, 2.94, 2.68, 1.4, 'rust', .02, z0=.26, rise=.42); wash(m, .3, 2.42, 1.24, 'wash2', 1.6, 1.12); plants(m, 1.75, .78, 1.27, 'plantB', 1.25, .2, .2, 1., wall=1.12)
    return m
def eave(k):
    m = M(); y = .38; prof = [(.19 + 1.01 * a, y * h) for a, h in ((0, 1.), (.35, .92), (.68, .72), (.88, .42), (1, 0))]; sheet(m, 0, 3., prof, ('blue', 'bluerust')[k - 1], 0, 1)
    for x in (.45, 1.95): m.tube([(x, .12, 1.1), (x, .28, .2)], .018, 's_steel'); m.tube([(x, .1, 1.05), (x, -.12, .04)], .014, 's_steel')
    if k == 2: sheet(m, 1.15, 1.95, [(z + .02, q + .03) for z, q in prof[:4]], 'rust', .3, .3 + .8 / 3)
    m.quad((0, .04, 1.1), (3., .04, 1.1), (3., .11, 1.1), (0, .11, 1.1), uv('s_wood')); return m
def cable():
    m = M(); n = 10; t = np.linspace(0, 1, n + 1); x = t * 10; c = .27 + .34 * (1 - 4 * t * (1 - t)); u0, v0, u1, v1 = uv('cable', pad=0)
    for s in (-1, 1):
        d = np.array([0, np.cos(.55), s * np.sin(.55)]) * .27; nn = (0, -s * np.sin(.55), np.cos(.55)); m.grid([[(X, C - d[1], -d[2]) for X, C in zip(x, c)], [(X, C + d[1], d[2]) for X, C in zip(x, c)]], [[nn] * (n + 1)] * 2, [[(u0 + (u1 - u0) * k, v) for k in t] for v in (v1, v0)], True)
    for r, a, b, w in ((.017, .05, .06, 1), (.013, -.08, .09, 2), (.02, -.03, -.07, 1), (.012, .13, -.02, 2)): m.tube([(X, C + a + .05 * np.sin(2 * np.pi * w * k + a * 40), b + .05 * np.sin(2 * np.pi * w * k + 1)) for X, C, k in zip(x, c, t)], r)
    m.p = [(p[0], p[1], p[2] + .25) for p in m.p]; return m
def coil():
    m = M()
    for x, y, z, w, e in ((.12, .72, .3, .62, .05), (.4, .5, .36, .5, -.06)): m.quad((x, y, z), (x + w, y, z + e), (x + w, y + w, z + e), (x, y + w, z), uv('coil'), True)
    m.box(.5, .0, .05, .98, .62, .27, 's_box'); m.box(.47, .62, .03, 1.01, .65, .31, 's_steel')
    for x, q in ((.6, 1.35), (.72, 1.5), (.86, 1.2)): m.tube([(x, .0, .2), (x - .03, -.1, .24), (x - .3, .1, .33), (x - .35, .8, .3), (x - .1, q, .22)], .013)
    m.p = [(p[0], p[1] + .11, p[2]) for p in m.p]; return m
def flat(name, h):
    m = M(); m.quad((0, 0, .02), (3., 0, .02), (3., h, .02), (0, h, .02), uv(name, pad=1)); return m
out = {'HNG_f%d' % k: cluster(k) for k in range(1, 7)}; out.update(HNG_eave1=eave(1), HNG_eave2=eave(2), HNG_cable=cable(), HNG_coil=coil(), HNG_mould1=flat('mould1', 3.), HNG_mould2=flat('mould2', 3.), HNG_foot=flat('foot', .6))
info = save(out, 'imports/sync/dress28/fronts.glb'); json.dump(info, open('build/dress28/fronts/fronts_sizes.json', 'w'), indent=1)
for k, v in info.items(): print(k, v['tris'], 'size', v['size_studs'], 'centre', v['centre_from_pivot_studs'])
