"""hang_recipe.py (28 Dec 2026): how the HNG pieces go on a lot (the same rule the lot loop needs), a test scene on the REAL front panels, and the count per 20 m.
python hang_recipe.py -> build/dress28/fronts/scene.npz (read by hang_render.py)"""
import os, sys, re, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, kit_panels as P
Z = open('build/dress28/fronts/hang_zones.lua').read(); HANG, EAVE = [dict((a, b.split()) for a, b in re.findall(r'(\w+) = "([^"]*)"', q)) for q in Z.split('KD.EAVE')]
DEEP = dict(c=.7, d=.8, e=.9, b=1.1); HAS = dict(f1='a h', f2='a d w h', f3='a d h p', f4='a p', f5='d w', f6='h w p')
def lot(arch, floors, k, v, r, shop=True, share=.5):
    """-> [(piece, x, y, z, sx, sy)] metres from the lot's left foot; r = a random number maker"""
    A = P.ARCH[arch]; bay = A['bay']; gf = A['gf']; fh = P.fh(arch); n = 2 if arch == 'township' else 1; i = (k - 2) * 2 + v; code = HANG['%s%d' % (arch, floors)][i]; out = []; clean = r.random() < .2; last = None
    col = arch == 'colonial'; sx = 1. if arch == 'walkup' else .8; tall = 1.14 if col else 1.; dz = .05 if col else 0.
    for f in range(floors - 1):
        for s in range(k * n):
            c = code[f * k * n + s]; x = (s // n) * bay + ((.1 + 2.4 * (s % n)) if n == 2 else 0); y = gf + fh * f; low = c.lower(); q = share * (.6 if n == 2 else 1) * (.6 if c == 'a' else 1)
            if c in 'wa' and not clean and r.random() < .5: out.append(('mould%d' % r.randint(1, 2), x, y + .15, .07 + (.08 if col else 0), sx, tall))
            if r.random() > q: continue
            o = ['f1', 'f2', 'f3', 'f1', 'f2', 'f4'] if c == 'w' else ['f4'] if c == 'a' else ['f5', 'f6'] if c in 'cde' else ['f6'] if c == 'b' else ['f5']
            o = [p for p in o if p != last] or o; p = r.choice(o); last = p
            z = dz if c in 'wa' else DEEP[low] + .1 if p == 'f5' else DEEP[low] - 1.1 + (.03 if c == 'b' else .1); out.append((p, x, y + (.02 if c in 'wa' else 0), z, sx, tall if c in 'wa' else 1.))
    if shop:
        for b, c in enumerate(EAVE['%s%d' % (arch, floors)][i]):
            if c != 'x': out += [('eave%d' % (1 + (r.random() < .5)), b * bay + 3 * j * sx * (bay / (3 * sx * m)), 2.7, 0, bay / (3. * m), 1.) for m in [2 if bay == 5 else 1] for j in range(m)]
    if not clean: out += [('foot', b * bay / (2 if bay == 5 else 1), .02, .0 if not col else .16, bay / (2 if bay == 5 else 1) / 3, 1.) for b in range(k * (2 if bay == 5 else 1)) if r.random() < .8]
    return out
if __name__ == '__main__':
    tot = dict(a=0, d=0, h=0, w=0, p=0); m = 0; r = random.Random(5)
    for t in range(3000):
        arch = r.choice(['walkup', 'walkup', 'colonial', 'township']); k = r.randint(2, 4); m += k * P.ARCH[arch]['bay']; fl = 5
        for q in lot(arch, fl, k, r.randint(0, 1), r):
            for h in HAS.get(q[0], '').split(): tot[h] += 1
    print('per 20 m of one side, floors 1-4 above the shops:', {n: round(tot[a] / m * 20, 1) for a, n in zip('adhwp', ('AC', 'dish', 'hood', 'washing', 'plants'))}, '(without the panels own awnings, washing and the old ac prop)')
    import hang_build as HB
    pos, uv, tid, pp, pc = [], [], [], [], []; x0 = 0.; r = random.Random(8); walls = [(.80, .9, .82), (.86, .84, .78), (.80, .76, .62), (.72, .86, .80)]; rows = [('walkup', 5, 4, 0), ('colonial', 5, 3, 0), ('township', 4, 2, 1), ('walkup', 5, 3, 1)]
    for (arch, fl, k, v), wc in zip(rows, walls):
        kit = P.Kit(); d = kit.data[kit.panel(arch, 'front', fl, k, v, True, False)]
        for cl in 'WMCG':
            me = d[cl]
            if not me.T: continue
            q = np.array(me.P)[me.T] / 3; c = np.array(me.C)[me.T] / 255.; c = c * wc if cl == 'W' else c * (.2, .22, .24) if cl == 'G' else c; q[:, 0] += x0; pp.append(q); pc.append(c)
        for n, x, y, z, sx, sy in lot(arch, fl, k, v, r, share=.7):
            g = HB.out['HNG_' + n]; q = np.array(g.p)[g.i] * (sx, sy, 1) + (x0 + x, y, z); pos.append(q); uv.append(np.array(g.t)[g.i])
        x0 += d['w'] / 3
    for j in range(int(x0 // 10) + 1):
        for n, x in (('cable', j * 10.), ('coil', j * 10. - .5)): g = HB.out['HNG_' + n]; pos.append(np.array(g.p)[g.i] + (x, 3.35 if n == 'cable' else 2.9, 1.5)); uv.append(np.array(g.t)[g.i])
    np.savez('build/dress28/fronts/scene.npz', pos=np.concatenate(pos), uv=np.concatenate(uv), pp=np.concatenate(pp), pc=np.concatenate(pc)); print('scene', round(x0, 1), 'm wide')
