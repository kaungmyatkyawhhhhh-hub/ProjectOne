"""Which surface lies where in the Royale's inside (studs, 0 = the car's middle, +z = back). Real one: maker film of 2020, same beige."""
import os, numpy as np
from PIL import Image
ID = 'bentz_s680'; BEHIND = (28, 28, 29); H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../../..')+'/'; SYNC = R+'imports/sync/cabins33/'
PICTURE = R+'imports/sync/carfix/bentz_s680_cabin.png'; BUMPS = R+'imports/sync/carfix/bentz_s680_cabin_n.png'
PARTS = ['Body_Cabin_p1', 'Body_Cabin_p2', 'Body_Leather', 'SteeringWheel_t22']; REF = ['Body_Paint', 'Body_Trim', 'Body_Trim2', 'Body_Trim3', 'Body_Trim5', 'Body_Grille', 'Body_Trim7', 'SeeThrough_Window']
COLOURS = dict(Nappa=(228, 217, 198), Holes=(231, 221, 203), Lining=(231, 223, 208), Pile=(206, 194, 173), DarkNappa=(38, 37, 38), Piano=(9, 9, 10), Hard=(28, 28, 29), Satin=(205, 205, 207), Ambient=(168, 64, 232))
NAMES = {'Wheel_Nappa': 'SteeringWheel_t22_Leather', 'Wheel_Piano': 'SteeringWheel_t22_Piano', 'Wheel_Satin': 'SteeringWheel_t22_Satin', 'Wheel_Detail': 'SteeringWheel_t22_Keys', 'Ambient': 'Body_Cabin_Ambient'}
VERSION = '_v2'; THIN = .018                                               # studs: 6 mm
PLAIN = [(5, 33, 133, 187), (4, 289, 153, 374), (141, 383, 420, 488), (8, 476, 137, 585), (510, 692, 672, 783), (673, 692, 908, 770), (928, 602, 1007, 722)]   # the two roof pieces, all loudspeakers: plain satin
KEEP = [(243, 805, 507, 916)]                                            # the dials' frame: black inside up to the edge
def swatches(uv): y = 1-uv[..., 1] % 1; x = uv[..., 0] % 1; return ((y > .897) & (y < .928) & (x < .232)).all(1) | (y < .031).all(1)
def plain(uv): u = uv.mean(1) % 1; x, y = u[:, 0]*1024, (1-u[:, 1])*1024; return np.any([(x > a) & (x < c) & (y > b) & (y < d) for a, b, c, d in PLAIN], 0)
def shell(p, name): return (name == 'Body_Cabin_p1') | (name == 'Body_Cabin_p2')
def wood(uv): u = uv.mean(1) % 1; return (u[:, 0] > .47) & (1-u[:, 1] > .032) & (1-u[:, 1] < .308)
def picture():
    """the car's picture as it is seen: where it is clear, the part's own dark grey shows through"""
    a = np.asarray(Image.open(PICTURE).convert('RGBA')).astype(float); k = a[..., 3:]/255; c = np.round(a[..., :3]*k+np.array(BEHIND)*(1-k))
    for x0, y0, x1, y1 in PLAIN: q = c[y0:y1, x0:x1]; q[q.mean(2) > 60] = 184
    return c.astype('uint8')
def door(p, pieces): c = pieces(np.ones(len(p), bool)); big = np.bincount(c).argmax(); return c != big                                     # (the doors are pieces of their own)
def surfaces(p, n, uv, name, k, pieces):
    m = p.mean(1); f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); f /= np.maximum(np.linalg.norm(f, axis=1, keepdims=True), 1e-12); x, y, z = m.T; ax = abs(x-.03); s = np.full(len(p), 'Nappa', object); u = uv.mean(1) % 1; k = np.where((u[:, 0] > .47) & (1-u[:, 1] > .032) & (1-u[:, 1] < .308), 'x', k); s[k == 'x'] = 'Detail'; s[k == 'g'] = 'Satin'; s[k == 'd'] = 'DarkNappa'; b = k == 'b'; s[b] = 'Hard'
    s[b & (ax < .6) & (y < .75) & (z < 2.8)] = 'Piano'; s[b & (ax < 2.0) & (y < 1.25) & (y > .2) & (z < -2.1)] = 'Piano'; s[b & (z > .6) & (z < .9) & (ax < 1.8)] = 'Piano'; s[b & (y > .95) & (y < 1.2) & (z > 4.3)] = 'DarkNappa'; l = k == 'l'
    s[b & (abs(z-.56) < .1) & (y > .27) & (y < .5) & (abs(ax-1.2) < .16)] = 'Nappa'                                                   # foot of the rear screens
    s[l & (y > 1.72)] = 'Lining'; s[l & (ax > 1.72) & (y > -1.2) & ((z > -2.2) | (y > .72)) & np.isin(name, ['Body_Cabin_p1', 'Body_Cabin_p2']) & ~door(p, pieces)] = 'Lining'                                                       # roof and pillars
    s[l & (y < -.88) & (ax < 2.1) & (abs(f[:, 1]) > .55) & (z > -3.6)] = 'Pile'                                                      # floor
    s[l & (y < -.05) & (z < -2.85)] = 'Pile'                                                                                       # the foot end under the dash
    s[name == 'Body_Leather'] = 'Holes'; w = (name == 'SteeringWheel_t22') | (name == 'plain'); s[name == 'plain'] = 'Piano'; b = b & (name != 'plain'); s[w & b] = 'Piano'; s[w & (k == 'd')] = 'Piano'; g = s.copy(); g[w] = ['Wheel_'+q for q in s[w]]; return s, g
def pictures(A, p, uv, group):
    """shine, metal and softer stitching for the drawn things: leather dull, black keys lacquered, silver satin, wood open-pore"""
    c = A.astype(float); y = c.mean(2); sat = np.ptp(c, 2); r = np.full(y.shape, .57); m = np.zeros(y.shape); dark = y < 60; grey = (sat < 12) & (y >= 60); r[dark] = .13; r[grey] = .34; m[grey] = 1; g = np.random.default_rng(5)
    for x0, y0, x1, y1 in ((515, 782, 765, 918), (4, 188, 148, 286), (283, 588, 372, 677), (772, 772, 820, 912)): q = np.zeros(y.shape, bool); q[y0:y1, x0:x1] = True; r[q & dark] = .78                # vents of the dash speaker, belt guides
    for x0, y0, x1, y1 in ((143, 384, 420, 488), (8, 476, 137, 585), (510, 692, 672, 783), (673, 692, 908, 770), (928, 602, 1007, 722)): q = np.s_[y0:y1, x0:x1]; r[q] = .5; m[q] = .35; c[q] = c[q]*1.05       # speaker mesh
    light = (c[..., 0]-c[..., 2] > 22) & (y > 110); light[32:316, 480:] = False; c[light] = c[light]*np.array([216, 205, 187])/np.array([217, 201, 173])                      # the film's leather is cooler than ours was
    for i in range(480, 1024): c[32:316, i] = c[32:316, i] if (i-480) % 30 == 0 or (i-480) % 7.5 >= 1 else c[32:316, i]*0.58+np.array([126, 108, 88])*0.42                # the light threads lie 15 mm apart, ours were 60
    q = np.zeros(y.shape, bool); q[48:157, 246:464] = True; q &= dark; W = np.zeros_like(c); W[48:157, 246:464] = c[60:169, 500:718]; c[q] = W[q]; r[q] = .6                # the seat's back shell is the same wood
    w = np.s_[32:316, 480:1024]; r[w] = .6; m[w] = 0                                     # (no lines in the shine: the upload check takes them for a bar code)
    q = np.s_[950:986, :]; r[q] = .6; c = c.copy()
    for a, b in ((920, 950), (984, 1024)): t = np.s_[a:b, 235:] if a == 920 else np.s_[a:b, :]; d = np.clip((150-y[t])/110, 0, 1)[..., None]; c[t] = c[t]*(1-d)+np.array([172, 157, 131])*d; r[t] = .6; m[t] = 0                                 # thread in the leather's own tone
    c[700:748, 284:322] = 28; r[700:748, 284:322] = .13; m[700:748, 284:322] = 0                                                        # one tiny key sign that looks like a printed code to a machine
    for x0, y0, x1, y1 in ((630, 545, 800, 596), (554, 600, 874, 652), (824, 768, 866, 914), (870, 768, 914, 914)): q = np.s_[y0:y1, x0:x1]; m[q] = .7      # vents: one even picture, thin stripes read as a bar code
    c[772:912, 786:804] = np.where(c[772:912, 786:804].mean(2, keepdims=True) < 110, 120, c[772:912, 786:804])
    import squares; from scipy import ndimage
    N = np.asarray(Image.open(BUMPS).convert('RGB')).astype(float).copy()
    for x0, y0, x1, y1 in PLAIN: q = np.s_[y0:y1, x0:x1]; on = A[q].astype(int).mean(2) > 60; r[q][on] = .36; m[q][on] = 1; N[q][ndimage.binary_erosion(on, iterations=4)] = (128, 128, 255)      # the old prints lived in the bumps
    mean = lambda f: np.asarray(Image.open(SYNC+'lux_%s_c.png' % f).convert('RGB')).reshape(-1, 3).mean(0)/255; paint = {g: (np.array(COLOURS[g])*mean(f), s) for g, f, s in (('Lining', 'lining', .9), ('Nappa', 'nappa', .57), ('Holes', 'nappa', .57), ('DarkNappa', 'nappa', .6))}; paint['Pile'] = (np.array(COLOURS['Pile'])*mean('pile'), .95)
    W = wood(uv); T = squares.table(p, uv, np.isin(group, ['Detail', 'Wheel_Detail']), W, group); log = squares.clean(c, r, m, N, p, uv, T, W, paint, abs(A.astype(int)-28).max(2) < 9, KEEP); print('rims filled:', len(log), {g: sum(1 for x in log if x[0] == g) for g in {x[0] for x in log}})
    r[536:556, 824:848] = .13; N[780:920, 513:767] = (128, 128, 255)                                            # a sign and an unused grille that look like codes to a machine
    L = []
    for a, t in ((c, 'c'), (r*255, 'r'), (m*255, 'm'), (N, 'n')): f = SYNC+'bentz_s680_cabin_%s%s.png' % (t, VERSION); Image.fromarray(np.clip(a, 0, 255).round().astype('uint8')).convert('RGB').save(f); L.append(f)
    return L
def ambient(p, n, k, kind):
    """one 4 mm light line under the dark leather top, along the dash and all four doors: laid on what a straight look from the seats hits there (metres)"""
    import geo, resurface as rs
    tree = geo.Tree(p); fn = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-12); m = p.mean(1); d = k == 'd'; T, N = [], []
    def edge(o, r, lines):
        """on every line (from high to low) the first place under the dark leather: (point, outward)"""
        out = []
        for q in lines:
            oo = np.repeat([o(q, 0)], len(Y), 0); oo[:, 1] = Y; t, h = tree.hit(oo, np.repeat([r], len(Y), 0), 9); kk = np.where(np.isfinite(t) & (h >= 0), kind[h], ''); i = np.where((kk[:-1] == 'DarkNappa') & (kk[1:] != 'DarkNappa') & (kk[1:] != ''))[0]
            if not len(i): out.append(None); continue
            i = i[0]; a = oo[i]+r*t[i]; b = oo[i+1]+r*t[i+1]; out.append((a if a@r < b@r else b, fn[h[i]]*-np.sign(fn[h[i]]@r)))
        return out
    def lay(E):
        run = []
        for e in E+[None]:
            if e is not None and (not run or np.linalg.norm(e[0]-run[-1][0]) < .045): run.append(e); continue
            if len(run) > 4:
                P = np.array([x[0] for x in run]); V = np.array([x[1] for x in run]); pad = lambda a: np.stack([np.convolve(np.pad(a[:, j], 2, 'edge'), np.ones(5)/5, 'valid') for j in range(3)], 1); P, V = pad(P), pad(V); a, b = rs.ribbon(P, V, .006, .0045); T.append(a); N.append(b); print('  light line %.2f m' % np.linalg.norm(np.diff(P, axis=0), axis=1).sum(), P[0].round(2), P[-1].round(2))
            run = [e] if e is not None else []
    Y = np.arange(.34, .08, -.003)
    for s in (-1, 1):
        for z0, z1 in ((-.90, -.07), (.16, 1.02)): lay(edge(lambda q, _: [s*.35, 0, q], np.array([s*1., 0, 0]), np.arange(z0, z1, .02)))
    Y = np.arange(.25, .08, -.003)
    lay([e if e is not None and e[0][2] < -.872 else None for e in edge(lambda q, _: [q, 0, -.45], np.array([0, 0, -1.]), np.arange(-.70, .74, .02))])
    return {'Ambient': (np.concatenate(T), np.concatenate(N))} if T else {}
