"""Which surface lies where in the X167 Royale's inside (studs, 0 = the car's middle, +z = back). Real one: the two-tone red and cream car with black open-pore wood
(carwale.com gallery, 2024 car). This car is made of plain one-colour parts, so the part says what it is; only the seat middles, loudspeakers and wheel keys are drawn."""
import os, numpy as np
from PIL import Image, ImageDraw, ImageFilter
ID = 'bentz_gls'; BYNAME = True; VERSION = '_v4'; BACKED = (); H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../../..')+'/'; SYNC = R+'imports/sync/cabins33/'; S680 = R+'imports/sync/cabins33/bentz_s680_cabin_%s_v2.png'
SURFACE = {'Body_Cabin2|92': 'Red', 'Body_Cabin_p1|92': 'Red', 'Body_Cabin_p2|92': 'Red', 'Body_Leather2|92': 'Red', 'Body_Leather3|92': 'Red', 'Body_Cabin4|190': 'Cream', 'Body_Cabin_p1|190': 'Cream', 'Body_Cabin_p2|190': 'Cream', 'Body_Leather|205': 'Lining', 'Body_Belt|110': 'Lining', 'Body_Belt2|110': 'Lining',
    'Body_Leather4|104': 'Pile', 'Body_Cabin5|96': 'Pile', 'Body_Trim3|255': 'Oak', 'Body_Cabin3|25': 'Hard', 'Body_Trim4|71': 'Hard', 'Body_Trim4|168': 'Speaker', 'Body_Trim4|128': 'Speaker', 'Body_Chrome4|231': 'Satin', 'Body_Chrome5|231': 'Satin', 'Body_Chrome6|75': 'Satin', 'Body_Chrome7|158': 'Satin', 'Body_Cabin8|96': 'Satin',
    'Body_Cabin6|86': 'Hard', 'Body_Cabin7|86': 'Hard', 'Body_Cabin10|231': 'Hard', 'Body_Cabin11|102': 'Hard', 'Body_Cabin12|102': 'Hard'}
PARTS = sorted({x.split('|')[0] for x in SURFACE})+['SteeringWheel_t24']; REF = ['Body_Paint_p1', 'Body_Trim2_p2', 'Body_Base', 'Body_Chrome2_p1', 'Body_Chrome3', 'SeeThrough_Window', 'Body_Chrome_p3', 'Body_Trim_p2', 'Body_Chrome_p4', 'Body_Trim9']
RED, CREAM = (80, 43, 36), (226, 218, 204)
COLOURS = dict(Wheel_Satin=(205, 205, 207), Wheel_Nappa=(222, 213, 198), Cream=CREAM, Red_Front=RED, Red_Rear=RED, Red_Dash=RED, Lining=(224, 216, 202), Pile=(186, 176, 160), Oak=(46, 43, 43), Hard=(30, 30, 32), Satin=(186, 186, 189), Chrome=(178, 179, 183), PadRear=(8, 8, 10), PadConsole=(8, 8, 10), Piano=(9, 9, 10), Nappa=CREAM, Ambient=(168, 64, 232))
NAMES = {'Wheel_Nappa': 'SteeringWheel_t24_Leather', 'Wheel_Piano': 'SteeringWheel_t24_Piano', 'Wheel_Satin': 'SteeringWheel_t24_Satin', 'Wheel_Detail': 'SteeringWheel_t24_Keys', 'Ambient': 'Body_Cabin_Ambient'}
QUILT = (0, 0, 560, 1024); MM = 560/368; KEYS, AT, ZOOM = (200, 676, 520, 806), (584, 20), 1.3; GRILLE, SEAM = (600, 220, 1000, 620), (600, 680, 1000, 716)          # pixels of the one picture: seat middle 368 x 674 mm, wheel keys, loudspeaker
# the seat middles: side-to-side from, to (right seat mirrored), y and z box, which way the surface looks
SEATS = (('front back', .70, 1.77, (-.35, 1.16), (-.45, .95), (0, .25, -1)), ('front seat', .68, 1.78, (-.75, .05), (-1.9, -.15), (0, 1, -.05)), ('rear seat', .69, 1.57, (-.75, .0), (1.55, 3.31), (0, 1, -.1)))
def patch():
    """a slit beside each sun visor lets the white roof through: a piece of roof cloth 14 mm behind it"""
    at = lambda s, x, z: (s*x*3, (-.3293*x+.4121*z+1.0395+.014)*3, z*3); T = []
    for s in (1, -1): a, b, c, d = at(-s, .59, -.348), at(-s, .475, -.348), at(-s, .475, -.308), at(-s, .59, -.308); T += [(a, b, c), (a, c, d)] if s > 0 else [(a, c, b), (a, d, c)]
    return np.array(T, float)
PATCH = [('Body_Leather|205', patch())]
def picture(): return np.asarray(Image.open(S680 % 'c').convert('RGB'))
def proud(p, n, mask, deep):
    """wood that lies exactly on a metal part that stays (they flickered, mostly the metal won): those pieces come 5 mm towards the room"""
    import before, resurface as rs; from scipy.spatial import cKDTree
    T = cKDTree(np.concatenate([l['p'].reshape(-1, 3) for l in before.parts(ID) if l['name'] not in PARTS and not l['glass']])); c = rs.pieces(p, mask)
    for i in range(c.max()+1):
        k = np.where(c == i)[0]; on = (T.query(p[k].reshape(-1, 3))[0] < .004).mean()
        if on < .5: continue
        v = p[k].reshape(-1, 3); _, w = np.unique(np.round(v/.002).astype(int), axis=0, return_inverse=True); w = w.ravel(); m = np.stack([np.bincount(w, n[k].reshape(-1, 3)[:, j]) for j in range(3)], 1); m /= np.maximum(np.linalg.norm(m, axis=1, keepdims=True), 1e-9); m = m*np.sign(((np.array([0, 1.9, 1.5])-v)*m[w]).sum()); p[k] = (v+m[w]*deep).reshape(-1, 3, 3); print('  wood raised: %d triangles, %.0f%% lay on metal, at' % (len(k), on*100), v.mean(0).round(2))
def surfaces(p, n, uv, name):
    import resurface as rs, squares, seats_gls as seats
    red = np.array([SURFACE.get(x) == 'Red' for x in name]); old = gone(p, name); p, n, uv, name, red = (x[~old] for x in (p, n, uv, name, red)); shoulders(p, n, red & np.char.startswith(name.astype(str), 'Body_Cabin')); D, flat = seats.fill(p, n, red)
    m = p.mean(1); f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); f /= np.maximum(np.linalg.norm(f, axis=1, keepdims=True), 1e-12); f *= np.sign((f*n.mean(1)).sum(1)+1e-9)[:, None]; g = np.array([SURFACE.get(x, 'Wheel') for x in name], object); uv = uv.copy(); W, Hh = 1024, 1024; ax = abs(m[:, 0]); k = np.full(len(p), '-')
    red = g == 'Red'; g[red] = np.where(np.isin(name[red], ['Body_Leather2|92', 'Body_Leather3|92']), 'Red_Dash', np.where(m[red][:, 2] < 1.25, 'Red_Front', 'Red_Rear'))
    b = name == 'Body_Cabin5|96'; c = rs.pieces(p, b); top = np.array([p[c == i][..., 1].max() for i in range(c.max()+1)]); g[b] = np.where(top[c[b]] > 1.5, 'Lining', 'Pile')                     # boot: the frame round the rear window is trim, the floor carpet
    import gls_shapes as sh
    new, under = [], np.zeros(len(p), bool)
    for what, x0, x1, (y0, y1), (z0, z1), d in SEATS:
        a = abs(p[..., 0]); d = np.array(d)/np.linalg.norm(d); i = red & (a > x0-.02).all(1) & (a < x1+.02).all(1) & (m[:, 1] > y0) & (m[:, 1] < y1) & (m[:, 2] > z0) & (m[:, 2] < z1) & ((f@d > .45) | flat[what]) & ~np.any([flat[o] for o in flat if o != what], 0)
        if 'back' in what: (ya, lo, hi), (yb, lo2, hi2) = ((-.28, .70, 1.754), (.77, .80, 1.68)) if 'front' in what else ((-.26, .70, 1.56), (1.15, .784, 1.494)); t = (p[..., 1]-ya)/(yb-ya); i &= ((a > lo+(lo2-lo)*t-.014) & (a < hi+(hi2-hi)*t+.014)).all(1)      # the seat middle gets narrower to the top
        if not i.any(): print('NO', what); continue
        q = p[i]; S = seats.SEATS[what]; tt = q[..., S['t']]; x0, x1 = seats.line(S['lo'], tt), seats.line(S['hi'], tt); up = np.array([0, -d[2], d[1]]); up = up if abs(up[1]) > .5 and up[1] > 0 or abs(up[1]) <= .5 and up[2] > 0 else -up; t = q@up; t0 = t.min(); u = np.clip((abs(q[..., 0])-x0)/(x1-x0), 0, 1); u = .03+.94*u; v = (t-t0)/3*1000*MM; print('  %s: %d triangles, %.0f x %.0f mm' % (what, i.sum(), (x1-x0).max()/3*1000, np.ptp(t)/3*1000)); assert v.max() < 1020
        uv[i] = np.stack([(6+u*548)/W, (2+v)/Hh], -1); g[i] = 'Detail'
        uvof = lambda P, lo=S, up=up, t0=t0: np.stack([(6+(.03+.94*np.clip((abs(P[..., 0])-seats.line(lo['lo'], P[..., lo['t']]))/(seats.line(lo['hi'], P[..., lo['t']])-seats.line(lo['lo'], P[..., lo['t']])), 0, 1))*548), Hh-2-(P@up-t0)/3*1000*MM], -1); a0, a1 = S['ends']; ts = np.linspace(a0+.02, a1-.02, 40)
        for side in (-1, 1): new += [('Detail',)+sh.cover(S, D[what, side][1], side, uvof, ts)]
        ua = (abs(p[..., 0])-seats.line(S['lo'], p[..., S['t']]))/(seats.line(S['hi'], p[..., S['t']])-seats.line(S['lo'], p[..., S['t']])); under |= i & (ua > .0).all(1) & (ua < 1.0).all(1) & (p[..., S['t']] > a0+.07).all(1) & (p[..., S['t']] < a1-.07).all(1)
    for side in (-1, 1):                                                                                   # loudspeakers: the three plates on each side
        for z0, z1, y0, y1, nm in ((-2.6, -2.3, .88, 1.2, '168'), (-2.4, -1.85, .47, .81, '128'), (.68, 1.24, .48, .81, '71')):
            i = (m[:, 0]*side > 2) & (m[:, 2] > z0) & (m[:, 2] < z1) & (m[:, 1] > y0) & (m[:, 1] < y1) & np.array([x == 'Body_Trim4|'+nm for x in name])
            q = p[i]; a = q[..., 2]; b = q[..., 1]; u = (a-a.min())/np.ptp(a); v = (b-b.min())/np.ptp(b); x0, y0_, x1, y1_ = GRILLE; uv[i] = np.stack([(x0+6+u*(x1-x0-12))/W, 1-(y1_-6-v*(y1_-y0_-12))/Hh], -1); g[i] = 'Detail'
    proud(p, n, g == 'Oak', .015); lo, hi = boxes(p, g == 'Oak'); g[(g == 'Oak') & (lo[:, 1] > .07) & (lo[:, 2] > -1.4) & (hi[:, 2] < -1)] = 'Hard'; lo, hi = boxes(p, g == 'Hard'); g[(g == 'Hard') & (lo[:, 2] > 2) & (hi[:, 2] < 2.75) & (lo[:, 1] > .1) & (hi[:, 1] < .35) & (hi[:, 0]-lo[:, 0] > .6)] = 'Cream'; lo, hi = boxes(p, g == 'Satin'); g[(g == 'Satin') & (lo[:, 1] < -.15) & (lo[:, 2] > .35) & (hi[:, 2] < .6) & (abs(lo[:, 0]) < .4)] = 'Hard'      # climate strip and palm rest black, the tablet's place cream leather
    w = g == 'Wheel'; A = picture(); K = rs.sort(A, uv[w]); st = (((1-uv[w][..., 1]) % 1*1024) > 890).all(1); K[st] = np.where(rs.flat(A, uv[w][st]) == 'd', 'b', rs.flat(A, uv[w][st])); K, _ = squares.spread(p[w], uv[w], K); drawn = np.isin(name[w], [x for x in set(name[w]) if x.endswith('|224')])
    s = np.full(w.sum(), 'Wheel_Nappa', object); s[np.isin(K, ['b', 'd'])] = 'Wheel_Piano'; s[K == 'g'] = 'Wheel_Satin'; s[K == 'x'] = 'Wheel_Detail'; px = np.stack([uv[w][..., 0] % 1*1024, (1-uv[w][..., 1]) % 1*1024], -1); x0, y0, x1, y1 = KEYS; ins = ((px[..., 0] > x0-2) & (px[..., 0] < x1+2) & (px[..., 1] > y0-2) & (px[..., 1] < y1+2)).all(1); s[ins] = 'Wheel_Detail'; ins &= drawn; s[~drawn] = np.where(np.char.endswith(name[w][~drawn].astype(str), '|58'), 'Wheel_Piano', 'Wheel_Satin')
    print('  wheel: drawn', (s == 'Wheel_Detail').sum(), 'on the keys', ((s == 'Wheel_Detail') & ins).sum(), 'else', px[(s == 'Wheel_Detail') & ~ins].reshape(-1, 2).min(0) if ((s == 'Wheel_Detail') & ~ins).any() else ''); s[(s == 'Wheel_Detail') & ~ins] = 'Wheel_Nappa'
    u2 = uv[w]; i = s == 'Wheel_Detail'; u2[i] = np.stack([(AT[0]+(px[i][..., 0]-x0)*ZOOM)/1024, 1-(AT[1]+(px[i][..., 1]-y0)*ZOOM)/1024], -1); uv[w] = u2; g[w] = s
    kind = np.array([{'Cream': 'Nappa', 'Red_Front': 'Nappa', 'Red_Rear': 'Nappa', 'Red_Dash': 'Nappa'}.get(x, x.replace('Wheel_', '')) for x in g], object)
    a, b, c = seats.thread(p, red, D, edges(p, g, red)); x0, y0, x1, y1 = SEAM; t = np.stack([(x0+10+c[..., 0]*5)/W, 1-(y0+2+np.clip(c[..., 1], 0, 1)*(y1-y0-4))/Hh], -1); t[c[..., 2] > 0] = (800/W, 1-760/Hh)
    k, p, n, uv, kind, g = (np.concatenate(q) for q in ((k, np.full(len(a), 'T')), (p, a), (n, b), (uv, t), (kind, np.full(len(a), 'Detail', object)), (g, np.full(len(a), 'Detail', object))))
    under = np.r_[under, np.zeros(len(p)-len(under), bool)]; lo, hi = boxes(p, g == 'Oak'); under |= (g == 'Oak') & (lo[:, 2] > 2) & (hi[:, 2] < 3.5) & (lo[:, 1] > .1); print('  under the new covers, out: %d triangles' % under.sum()); k, p, n, uv, kind, g = (x[~under] for x in (k, p, n, uv, kind, g))
    new += sh.lid()+sh.both(sh.back()+sh.heads())+sh.panel()+sh.screens()+sh.star((.02, .172, -1.20), (0, 1, .12), (0, 0, -1), .034, .014)+vents(); K = dict(Cream_Rear='Nappa', Seats_Rear='Seat', Seats_Front='Seat', Panel='Seat', Red_Rear='Nappa', Chrome='Satin', PadRear='Piano', PadConsole='Piano')
    for G, a, b, t in new:
        G = {'Cream': 'Cream_Rear'}.get(G, G); t = np.stack([t[..., 0]/W, 1-t[..., 1]/Hh], -1); k, p, n, uv, kind, g = (np.concatenate(q) for q in ((k, np.full(len(a), '-')), (p, a), (n, b), (uv, t), (kind, np.full(len(a), K.get(G, G), object)), (g, np.full(len(a), G, object))))
    return k, p, n, uv, kind, g
def shoulders(p, n, red):
    """the front backs end in square corners: outside the quilted middle they now run round to the top"""
    m, xc, y0 = .46, 1.27, .56; i = red[:, None] & (p[..., 1] > y0) & (p[..., 1] < 1.3) & (p[..., 2] > -.5) & (p[..., 2] < 1.); dx = abs(p[..., 0])-xc; i &= abs(dx) > m; t = np.clip((p[..., 1]-y0)/.68, 0, .97); g = .12+.88*np.sqrt(1-t*t); dg = np.where(t > 0, -.88*t/np.sqrt(1-t*t)/.68, 0); out = abs(dx)-m; s = np.sign(dx)*np.sign(p[..., 0])
    nx = n[..., 0]/g; ny = n[..., 1]-n[..., 0]*s*out*dg/g; q = np.stack([nx, ny, n[..., 2]], -1); q /= np.maximum(np.linalg.norm(q, axis=-1, keepdims=True), 1e-9); n[i] = q[i]; p[..., 0] = np.where(i, np.sign(p[..., 0])*(xc+np.sign(dx)*(m+out*g)), p[..., 0]); print('  front shoulders rounded: %d corners' % i.sum())
def boxes(p, mask):
    """per triangle: the corners of its connected piece"""
    import resurface as rs
    c = rs.pieces(p, mask); lo, hi = np.full((len(p), 3), 1e9), np.full((len(p), 3), 1e9)
    for i in range(c.max()+1): k = c == i; v = p[k].reshape(-1, 3); lo[k], hi[k] = v.min(0), v.max(0)
    return lo, hi
def gone(p, name):
    """the old flat rear backs and all four headrests: new ones in gls_shapes"""
    out = np.zeros(len(p), bool)
    for x in ('Body_Cabin2|92', 'Body_Cabin_p1|92', 'Body_Cabin_p2|92'): lo, hi = boxes(p, name == x); m = name == x; out |= m & (((lo[:, 2] > 3.25) & (hi[:, 1] > 1.1)) | ((lo[:, 1] > 1.05) & (hi[:, 1] > 1.6)))
    print('  old backs and headrests out: %d triangles' % out.sum()); return out
def vents():
    """parts that are also outside chrome can't change: a skin 4 mm in front of them instead. Dash frames satin, tablet place cream, phone tray black"""
    import before; out = []
    def skin(part, G, test, lift=.0135):
        l = [l for l in before.parts(ID) if l['name'] == part][0]; p, n = l['p'].reshape(-1, 3, 3), l['n'].reshape(-1, 3, 3); lo, hi = boxes(p, np.ones(len(p), bool)); i = test(lo, hi); print('  %s skin on %s: %d triangles' % (G, part, i.sum())); out.append((G, p[i]+n[i]*lift, n[i].copy(), np.zeros((i.sum(), 3, 2))))
    skin('Body_Chrome_p3', 'Satin', lambda lo, hi: (lo[:, 2] > -2.75) & (hi[:, 2] < -1.9) & (lo[:, 1] > .1) & (hi[:, 1] < .8) & (abs(lo[:, 0]) < 2.1) & (abs(hi[:, 0]) < 2.1))
    mid = lambda lo, hi: (lo[:, 0] > -.4) & (hi[:, 0] < .4) & (lo[:, 1] > -.1) & (hi[:, 1] < .36)
    skin('Body_Chrome2_p1', 'Cream', lambda lo, hi: mid(lo, hi) & (lo[:, 2] > 2.05) & (hi[:, 2] < 2.75)); skin('Body_Chrome2_p1', 'Hard', lambda lo, hi: mid(lo, hi) & (lo[:, 2] > 1.4) & (hi[:, 2] < 2.07), .013); return out
def edges(p, g, red):
    """lines on the red leather 13 mm above the wood, on the dash and the doors: (points, normals) in studs"""
    import geo
    T = geo.Tree(p/3); f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); f /= np.maximum(np.linalg.norm(f, axis=1, keepdims=True), 1e-12); Y = np.arange(.36, .12, -.002); L = []
    def at(o, r, up=6):
        oo = np.repeat([o], len(Y), 0).astype(float); oo[:, 1] = Y; r = np.array(r, float); t, h = T.hit(oo, np.repeat([r], len(Y), 0), 9); ok = np.isfinite(t) & (h >= 0); q = np.where(ok, g[h], ''); i = np.where((q[:-1] != 'Oak') & (q[1:] == 'Oak'))[0]
        if not len(i) or i[0] < up+1 or q[i[0]-up] != 'Red_Dash': return None
        i = i[0]-up; m = f[h[i]]; return (oo[i]+r*t[i])*3, m*-np.sign(m@r)
    def run(E):
        R = []
        for e in E+[None]:
            if e is not None and (not R or np.linalg.norm(e[0]-R[-1][0]) < .14): R.append(e); continue
            if len(R) > 5: L.append((np.array([a for a, _ in R]), np.array([b for _, b in R])))
            R = [e] if e is not None else []
    for s in (-1, 1):
        for z0, z1 in ((-.84, -.30), (.18, .80)): run([at([s*.45, 0, z], [s, 0, 0]) for z in np.arange(z0, z1, .02)])
    run([None if .165 < x < .275 else at([x, 0, -.5], [0, 0, -1], 17) for x in np.arange(-.72, .74, .02)]); return L
def pictures(A, p, uv, group):
    from scipy import ndimage
    import gls_paint as gp, gls_shapes as sh
    S = 2; cc, nn_, rr, _ = gp.cushion(np.array(RED, float), 560, 1024, MM)
    C = np.zeros((1024, 1024, 3))+28; N = np.zeros((1024, 1024, 3))+(128, 128, 255); r_ = np.full((1024, 1024), .5); M = np.zeros((1024, 1024)); gp.put(C, N, r_, 0, 0, cc, nn_, rr, S)
    x0, y0, x1, y1 = KEYS; t = (int((x1-x0)*ZOOM), int((y1-y0)*ZOOM)); q = np.s_[AT[1]:AT[1]+t[1], AT[0]:AT[0]+t[0]]; key = Image.open(S680 % 'c').convert('RGB').crop(KEYS).resize(t, Image.LANCZOS); C[q] = np.asarray(key); lit = np.asarray(key).mean(2) > 90; r_[q] = np.where(lit, .4, .13)
    x0, y0, x1, y1 = GRILLE; s = (x1-x0)*S; yy, xx = np.mgrid[0:s, 0:s]+.5; u, v = xx/s-.5, yy/s-.5; rad = np.hypot(u, v); ang = np.arctan2(v, u); ring = np.floor(rad/.021); cnt = np.maximum(6, np.round(ring*6)); da = (ang/(2*np.pi)*cnt+.37*ring) % 1-.5; inner = np.hypot(da*2*np.pi*rad/cnt, (rad/.021) % 1*.021-.0105) < .0058
    dash = (abs((ang/(2*np.pi)*84) % 1-.5)*2*np.pi*rad/84 < .0045) & (((rad-.2)/.046+.5*(np.floor(ang/(2*np.pi)*84) % 2)) % 1 < .62); ho = np.where(rad < .19, inner, dash & (rad > .21)) & (np.maximum(abs(u), abs(v)) < .46); g = np.where(ho, 22., 186.)*np.where(abs(rad-.2) < .006, 1.12, 1); g = g.reshape(s//S, S, s//S, S).mean((1, 3)); q = np.s_[y0:y1, x0:x1]; C[q] = g[..., None]; M[q] = g > 110; r_[q] = np.where(g > 110, .34, .8)
    x0, y0, x1, y1 = SEAM; yy, xx = np.mgrid[0:y1-y0, 0:x1-x0]+.5; st = np.hypot(np.maximum(abs((xx-10) % 35-17.5)-9, 0), yy-(y1-y0)/2) < 4.2; C[y0-4:y1+4, x0:x1] = np.array(RED)*.97; q = np.s_[y0:y1, x0:x1]; C[q][st] = np.array(CREAM)*.95; r_[y0-4:y1+4, x0:x1] = .56; C[740:780, 760:840] = np.array(CREAM)*.95; r_[740:780, 760:840] = .5      # cream thread, 5.2 mm stitches every 7
    L = []
    for a_, t_ in ((C, 'c'), (r_*255, 'r'), (M*255, 'm'), (N, 'n')): f = SYNC+'bentz_gls_cabin_%s%s.png' % (t_, VERSION); Image.fromarray(np.clip(a_, 0, 255).round().astype('uint8')).convert('RGB').save(f); L.append(f)
    return L+gp.sheet(RED, sh, 'bentz_gls_seat_%s'+VERSION+'.png')
def ambient(p, n, k, kind):
    """one 6 mm light line where the red leather ends on the wood: dash and all four doors, laid on what a straight look from the seats hits there (metres)"""
    import geo, resurface as rs
    tree = geo.Tree(p); fn = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-12); T, N = [], []; Y = np.arange(.36, .12, -.002)
    def edge(o, r):
        oo = np.repeat([o], len(Y), 0).astype(float); oo[:, 1] = Y; t, h = tree.hit(oo, np.repeat([r], len(Y), 0).astype(float), 9); q = np.where(np.isfinite(t) & (h >= 0), kind[h], ''); i = np.where((q[:-1] != 'Oak') & (q[1:] == 'Oak'))[0]
        if not len(i): return None
        i = i[0]+1; f = fn[h[i]]; return oo[i]+np.array(r)*t[i], f*-np.sign(f@np.array(r))
    def lay(E):
        run = []
        for e in E+[None]:
            if e is not None and (not run or np.linalg.norm(e[0]-run[-1][0]) < .04): run.append(e); continue
            if len(run) > 6:
                sm = lambda a: np.stack([np.convolve(np.pad(a[:, j], 3, 'edge'), np.ones(7)/7, 'valid') for j in range(3)], 1); P, V = sm(np.array([x[0] for x in run])), sm(np.array([x[1] for x in run])); a, b = rs.ribbon(P, V, .006, .0055); T.append(a); N.append(b); print('  light line %.2f m' % np.linalg.norm(np.diff(P, axis=0), axis=1).sum(), P[0].round(2), P[-1].round(2))
            run = [e] if e is not None else []
    for s in (-1, 1):
        for z0, z1 in ((-.84, -.36), (.18, .75)): lay([edge([s*.45, 0, z], [s, 0, 0]) for z in np.arange(z0, z1, .02)])
    lay([None if .165 < x < .275 else edge([x, 0, -.5], [0, 0, -1]) for x in np.arange(-.72, .74, .02)])                                 # (a gap where the bounce key stands)
    return {'Ambient': (np.concatenate(T), np.concatenate(N))} if T else {}
