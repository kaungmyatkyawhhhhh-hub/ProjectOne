"""Supra (toyoka_supra_mk4): the Japanese coupe of 1993, 6 gears, black with grey-blue cloth; the dash wraps round the driver, who sits on the right.
Studied 28 Dec 2026 from photos of one right-hand-drive 1993 car (links in the vault note "inside toyoka_supra_mk4"). Metres.
The big skins (dash, doors, console, side cards, roof) are the car's own old ones, mirrored to the right-hand car and sorted by stuff; everything one looks at or touches is drawn here.
No maker's names. The seat cloth is small bundles of woven lines, never ten side by side."""
from kit import *
from car import comps
import sys
from numba import njit
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
ID = 'toyoka_supra_mk4'; PRINT = True
_B = sys.modules.get('__main__')                                                            # moving pieces the kit has no kind for yet: they borrow a material
for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items():
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])
if hasattr(_B, 'KINDS'): _B.KINDS['Leather'] = ('CL_CabinLeatherSoft', '../../../build/cabins27/toyoka_supra_mk4/soft', .3)      # dash, doors, bench: the kit's leather with a softer shine (roughness .34, was .60)
PAD, FASC, HARD, LOW, LEA, WING, SEATB, CARP, ROOF, PILL = (35, 36, 39), (36, 36, 38), (40, 41, 44), (30, 31, 34), (34, 34, 37), (62, 67, 76), (44, 46, 50), (58, 61, 66), (52, 53, 57), (38, 39, 42)
W_, KEYC, CLO = (208, 211, 212), (30, 31, 35), (46, 46, 50)
SPD = dict(zip(range(0, 200, 20), (-107, -88, -59, -29, 0, 30, 60, 90, 121, 150)))
RPM = dict(zip(range(9), (-115, -90, -60, -30, 0, 30, 60, 90, 120)))

# ---------------------------------------------------------------- the picture
def pictures(s):
    def noise(p, much, sx, sy, seed=2): g = np.random.default_rng(seed); a = np.asarray(p.I[0]).astype(float); n = g.normal(0, 1, (max(2, int(p.h/sy)), max(2, int(p.w/sx)))).astype(np.float32); n = np.asarray(Image.fromarray(n).resize(p.I[0].size, Image.BICUBIC)); p.I[0] = Image.fromarray(np.clip(a*(1+much*n[..., None]), 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
    FACE = (17, 17, 19); o = lambda a: np.array([np.sin(rad(a)), -np.cos(rad(a))]); RD = (200, 34, 28)
    def tick(p, c0, R, a, L, w, col=W_): d = o(a); p.line([c0+d*R, c0+d*(R-L)], w, col)
    def speed(p):                                                                            # 104 x 104 mm: crowded below 20, then even
        c0 = np.array([52., 52.]); p.dot(52, 52, 52, FACE, .5); A_ = list(SPD.values()); V_ = list(SPD)
        for v in range(0, 181, 4): a = float(np.interp(v, V_, A_)); big = v % 20 == 0; tick(p, c0, 47.6, a, 7. if big else 4.2, 1.7 if big else 1.0)
        for v, a in SPD.items(): q = c0+o(a)*(34.6 if v < 100 else 33.2); p.text(*q, str(v), 6.8, W_, 'plain')
        p.text(52, 74.5, 'km/h', 4.2, W_)
    def revs(p):
        c0 = np.array([52., 52.]); p.dot(52, 52, 52, FACE, .5); p.arc(52, 52, 44.6, 86, 121, 5.4, RD)
        for i in range(41): a = float(np.interp(i/5, range(9), list(RPM.values()))); big = i % 5 == 0; tick(p, c0, 47.6, a, 7. if big else 4.2, 1.7 if big else 1.0, RD if i >= 35 else W_)
        for i, a in RPM.items(): p.text(*(c0+o(a)*34.8), str(i), 7.4, W_)
        p.text(52, 66.5, 'x1000r/min', 4.0, W_)
    def fuel(p):                                                                             # fuel above, water below, each with its own middle
        p.dot(52, 52, 52, FACE, .5); c0 = np.array([41.5, 46.5])
        for i in range(17): tick(p, c0, 32., -90+90*i/16, 6. if i % 8 == 0 else 3.6, 1.7 if i % 8 == 0 else .9)
        p.text(13.4, 53.4, 'E', 5.6, W_); p.text(47.6, 17.6, 'F', 5.6, W_); icon(p, 'pump', 47.4, 26.4, 8.4, W_, .6)
        c1 = np.array([72.4, 84.5]); p.arc(*c1, 40., -88, -17, .8, W_); tick(p, c1, 42, -88, 5.4, 1.8); tick(p, c1, 42.4, -17, 6., 1.8); p.arc(*c1, 39.6, -26, -19, 5., RD); p.text(33.4, 91.6, 'C', 5., W_); p.text(68.6, 45.6, 'H', 5.4, W_); icon(p, 'temp', 69.5, 55, 8., W_, .6)
    for n, f in (('speed', speed), ('revs', revs), ('fuel', fuel)): s.put(n, 104, 104, f, 2.45)
    def btn(p, x, y, w, h, t=None, size=3., ic=None): p.box(x, y, x+w, y+h, (8, 8, 9), .5, rad=.8); p.box(x+.5, y+.5, x+w-.5, y+h-.5, KEYC, .42, rad=.8); p.line([(x+1.2, y+1), (x+w-1.2, y+1)], .3, (62, 64, 70)); (p.text(x+w/2, y+h/2+.2, t, size, W_, 'narrow') if t else None); (icon(p, ic, x+w/2, y+h/2+.1, h*.62, W_, .45) if ic else None)
    def man(p, x, y, s_, up, dn, win=False):                                                 # the little seated man with the arrows of the air
        p.dot(x+.10*s_, y-.34*s_, .13*s_, W_); p.line([(x+.10*s_, y-.18*s_), (x+.06*s_, y+.16*s_), (x+.34*s_, y+.20*s_), (x+.42*s_, y+.46*s_)], .16*s_, W_)
        for on, q in ((up, ((-.62, -.14), (-.14, -.20))), (dn, ((-.50, .02), (-.02, .42)))):
            if on: a, b = (np.array([x+u*s_, y+v*s_]) for u, v in q); d = (b-a)/np.linalg.norm(b-a); e = np.array([-d[1], d[0]]); p.line([a, b], .09*s_, W_); p.poly([b+d*.12*s_, b-d*.12*s_+e*.13*s_, b-d*.12*s_-e*.13*s_], W_)
        if win: p.arc(x-.30*s_, y-.10*s_, .30*s_, -50, 50, .08*s_, W_); p.line([(x-.52*s_, y-.30*s_), (x-.42*s_, y-.04*s_), (x-.18*s_, y-.04*s_), (x-.08*s_, y-.30*s_)], .08*s_, W_)
    def keys1(p):
        p.box(0, 0, p.w, p.h, (23, 23, 26), .5, rad=1); [p.box(x-3, 2.8, x+3, 4.2, (70, 62, 46), .4, rad=.4) for x in (11, 29, 45, 65, 85)]
        btn(p, 1.5, 7, 23, 16); icon(p, 'rear', 13, 12, 6.4, W_, .45); p.text(13, 19, 'REAR', 3.8, W_, 'narrow'); btn(p, 25.5, 7, 32.5, 16); icon(p, 'recirc', 34, 15, 9, W_, .5); icon(p, 'car', 49.5, 15, 9, W_, .5); btn(p, 59, 7, 26, 16); p.text(72, 19, 'AUTO', 3.8, W_, 'narrow'); icon(p, 'fan', 79.5, 12, 5.4, W_); btn(p, 86, 7, 16.5, 16); icon(p, 'fan', 94, 12, 5.4, W_); p.text(94, 19, 'OFF', 3.8, W_, 'narrow')
    def keys2(p):
        p.box(0, 0, p.w, p.h, (23, 23, 26), .5, rad=1); [p.box(x-3, 2.8, x+3, 4.2, (70, 62, 46), .4, rad=.4) for x in np.arange(10, 104, 17)]
        for i in range(6): btn(p, 1.4+i*17, 7, 16.2, 16)
        p.text(9.5, 15.2, 'A/C', 4.8, W_, 'narrow'); [man(p, 27.5+i*17, 15, 8.6, u, d, w) for i, (u, d, w) in enumerate(((1, 0, 0), (1, 1, 0), (0, 1, 0), (0, 1, 1)))]; icon(p, 'front', 94.6, 14.8, 8.4, W_, .6)
    s.put('keys1', 104, 24, keys1, 3.1); s.put('keys2', 104, 24, keys2, 3.1)
    def temp(p):
        p.dot(25, 25, 25, (31, 31, 34), .7); [tick(p, np.array([25., 25.]), 18.4, a, 3.0, .8) for a in np.linspace(-110, 110, 13)]; [p.text(25+dx, 25+dy, t, 4.6, W_, 'narrow') for t, dx, dy in (('25', 0, -21.4), ('20', -20.6, 1), ('30', 20.6, 1), ('TEMP', 0, 19.6))]
    def fan(p):
        p.dot(25, 25, 25, (31, 31, 34), .7); [tick(p, np.array([25., 25.]), 20.4, a, 4., .9) for a in (-90, -45, 0, 45, 90)]; p.text(8.4, 33.5, 'LO', 4.6, W_, 'narrow'); p.text(41.8, 33.5, 'HI', 4.6, W_, 'narrow'); icon(p, 'fan', 25, 43.6, 6.8, W_)
    s.put('temp', 50, 50, temp, 2.5); s.put('fan', 50, 50, fan, 2.5)
    def clock(p): p.dot(24, 24, 24, (31, 31, 34), .7); p.box(8.4, 14.6, 39.6, 26.2, (11, 11, 13), .4, rad=2); p.box(10.2, 16.2, 37.8, 24.6, (96, 102, 104), .2, rad=.6); [(p.text(x, 31.6, t, 3.4, W_, 'narrow'), p.box(x-2.4, 34.4, x+2.4, 36.4, (14, 14, 16), .4, rad=.9)) for x, t in ((14.4, 'H'), (24, 'M'), (33.6, ':00'))]
    s.put('clock', 48, 48, clock, 2.6)
    def radio(p):                                                                            # 177 x 94 mm: the home car's own set, disc slot above, tape below, sleeping display
        p.box(0, 0, p.w, p.h, (27, 27, 30), .5, rad=1.5); p.box(33, 5, 144, 10.6, (4, 4, 5), .7, rad=1.6); p.text(20, 7.8, 'DISC', 3.4, W_, 'narrow'); btn(p, 150, 4, 19, 8, None, 3, 'up')
        p.box(38, 15, 139, 34.5, (10, 10, 12), .2, rad=1.2); p.box(41, 17.4, 136, 32, (13, 18, 17), .10, rad=.6)
        for x, t in ((19, 'PWR VOL'), (158, 'TUNE')): p.text(x, 16.6, t, 2.8, W_, 'narrow'); p.dot(x, 30, 11.4, (13, 13, 15), .5)
        for i in range(6): btn(p, 38+i*17, 38, 16, 8.6, str(i+1), 4.4)
        for x, w, t in ((5, 13.6, 'AM'), (19.6, 13.6, 'FM'), (143, 14, '<<'), (158, 14, '>>')): btn(p, x, 46, w, 8.4, t, 3.8)
        p.box(0, 57.6, p.w, 58.5, (6, 6, 7), .7); p.box(38, 62, 139, 78, (15, 15, 17), .3, rad=1.4); p.box(46, 66, 131, 73.6, (4, 4, 5), .7, rad=.8); p.text(20, 66, 'TAPE', 3.4, W_, 'narrow'); btn(p, 8, 71, 24, 9, None, 3, 'up'); btn(p, 145, 63, 24, 8, 'DOLBY'[:0] or 'EQ', 3.8); btn(p, 145, 73, 24, 8, 'BAL', 3.6)
        for i, t in enumerate(('<<', '>', '>>', 'PROG', 'BASS', 'TREB')): btn(p, 38+i*17, 82, 16, 8, t, 3.6)
    s.put('radio', 177, 94, radio, 2.3)
    def sw(t, two=False):
        def draw(p):
            p.box(0, 0, p.w, p.h, (22, 22, 25), .5, rad=1)
            if two: p.text(p.w/2, 3.4, t[0], 3.1, W_, 'narrow'); btn(p, 1, 6, p.w/2-1.4, p.h-7); btn(p, p.w/2+.4, 6, p.w/2-1.4, p.h-7); p.text(p.w*.26, p.h*.50, t[1], 2.7, W_, 'narrow'); p.text(p.w*.26, p.h*.74, t[2], 2.7, W_, 'narrow'); p.text(p.w*.74, p.h*.62, t[3], 2.9, W_, 'narrow')
            else: btn(p, 1, 6, p.w-2, p.h-7, t, 3.2)
        return draw
    s.put('ribs', 110, 34, lambda p: (p.box(0, 0, 110, 34, (30, 30, 33), .6), [(p.box(x, 2, x+1.5, 32, (15, 15, 17), .6), p.box(x+1.5, 2, x+2.1, 32, (52, 53, 57), .5)) for x in np.arange(1, 109, 5.5)]), 1.7)
    s.put('slip', 40, 18, sw('SLIP CONT  OFF'), 2.8); s.put('wing', 42, 18, sw(('SPOILER', 'AUTO', 'OFF', 'DOWN'), True), 2.8)
    s.put('hazard', 34, 14, lambda p: (p.box(0, 0, 34, 14, KEYC, .4, rad=3), icon(p, 'hazard', 17, 7.4, 9.5, (206, 44, 38), .9)), 2.4)
    def pod(p):                                                                              # the ledge left of the dials: two pins, the kilometre window, the window of the lamps
        p.box(0, 0, p.w, p.h, (31, 31, 34), .6); [(p.dot(x, 5.4, 2.4, (9, 9, 10), .3), p.dot(x-.5, 4.8, .8, (120, 122, 126), .3)) for x in (7, 16)]; p.text(7, 10.8, 'RESET', 2.5, W_, 'narrow'); p.text(16, 10.8, 'ODO', 2.5, W_, 'narrow'); p.text(16, 13.8, 'TRIP', 2.5, W_, 'narrow'); p.poly([(30, 1.8), (72, 1.8), (76, 13), (25, 13)], (34, 18, 12), .10)
    s.put('pod', 80, 16, pod, 2.6)
    def weave(p):                                                                            # the seat cloth: bundles of raised lines, each patch its own way; repeats every PER
        k = p.k; n = int(round(PER*1000*k)); g = np.random.default_rng(11); m = 4; X, Y = np.meshgrid((np.arange(n)+.5)/n, (np.arange(n)+.5)/n); best = np.full((n, n), 9.); who = np.zeros((n, n), int); wob = .020*np.sin(2*pi*(Y*3+.2))+.014*np.sin(2*pi*(X*2+Y*2))
        for i in range(m*m):
            cx, cy = (i % m+.5+g.uniform(-.34, .34)+(i//m % 2)*.5)/m, (i//m+.5+g.uniform(-.34, .34))/m; dx, dy = (X+wob-cx+.5) % 1-.5, (Y-cy+.5) % 1-.5; d = np.maximum(np.abs(dx), np.abs(dx)*.5+np.abs(dy)*.87); w = d < best; best = np.where(w, d, best); who[w] = i
        out = np.zeros((n, n)); q = round(PER*1000/4.4)
        for i in range(m*m):
            a, b = ((int(q*.71), int(q*.71)), (int(q*.30), int(q*.95)), (-int(q*.71), int(q*.71)), (int(q*.95), int(q*.30)), (-int(q*.40), int(q*.92)))[(i*2+i//m) % 5]; w = who == i; out[w] = np.cos(2*pi*(a*X+b*Y))[w]
        v = np.clip(.5+.62*out, 0, 1)[..., None]; T = np.array(CLO)*(.80+.34*v); big = np.tile(T, (3, 3, 1))[:p.I[0].size[1], :p.I[0].size[0]]; p.I[0] = Image.fromarray(np.clip(big, 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0]); p.I[1].paste(235, (0, 0, *p.I[1].size)); noise(p, .03, .6, .6, 9)
    s.put('weave', 174, 174, weave, 1.8)
    def stitch(bg, th):
        def draw(p): p.box(0, 0, p.w, p.h, bg, .75); [p.line([(x+.9, 2.5), (x+4.4, 2.6)], .95, th, .7) for x in np.arange(0, 100, 5.5556)]
        return draw
    s.put('dark', 100, 5, stitch(LEA, (76, 77, 82)), 3.)
    s.put('win4', 60, 56, lambda p: (p.box(0, 0, 60, 56, (29, 30, 33), .5, rad=2), btn(p, 4, 3, 14, 13, None, 3, 'lock'), btn(p, 26, 1.5, 17, 20, None, 3, 'window'), [btn(p, x, 26, 21, 26) for x in (8, 32)], [(p.text(x, 33, 'UP', 2.6, W_, 'narrow'), p.line([(x-4, 44.5), (x+4, 44.5)], .5, (120, 122, 126))) for x in (18.5, 42.5)]), 1.9)
    s.put('win1', 26, 46, lambda p: (p.box(0, 0, 26, 46, (18, 18, 20), .4, rad=2), btn(p, 4, 6, 18, 34), p.line([(8, 23), (18, 23)], .6, (130, 132, 136))), 1.9)
    s.put('stk', 46, 9, lambda p: (p.box(0, 0, 46, 9, (24, 24, 26), .5), [p.text(x, 4.6, t, 3.8, W_, 'narrow') for x, t in ((7, 'OFF'), (18, 'INT'), (28, 'LO'), (38, 'HI'))]), 2.2); s.put('mirr', 36, 36, lambda p: (p.dot(18, 18, 18, (24, 24, 27), .5), p.ring(18, 18, 16.4, .6, (46, 47, 51)), p.box(11, 9, 25, 21, (8, 8, 9), .4, rad=2), p.text(6.4, 15, 'L', 3.8, W_, 'narrow'), p.text(29.6, 15, 'R', 3.8, W_, 'narrow'), p.text(18, 27.4, 'MIRROR', 3.6, W_, 'narrow')), 2.2)
    s.put('steel', 5, 5, lambda p: p.box(0, 0, 5, 5, (150, 150, 150), .30, .85), 2.); s.put('buckle', 5, 5, lambda p: p.box(0, 0, 5, 5, (200, 40, 46), .35), 2.); s.put('ringd', 5, 5, lambda p: p.box(0, 0, 5, 5, (66, 67, 72), .26, .75), 2.); s.put('ann', 24, 24, lambda p: (p.dot(12, 12, 12, (24, 24, 26), .4), icon(p, 'cig', 12, 12, 11, W_, .8)), 2.); s.put('dim', 22, 22, lambda p: (p.dot(11, 11, 11, (24, 24, 27), .4), icon(p, 'beam', 11, 11, 10, (150, 152, 156), .6)), 2.)
    return s.pack()

# ---------------------------------------------------------------- helpers
def res(P, step):
    """A line with even steps."""
    P = np.asarray(P, float); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; n = max(2, int(round(d[-1]/step))+1); t = np.linspace(0, d[-1], n); return np.stack([np.interp(t, d, P[:, k]) for k in range(P.shape[1])], 1)
def dye(c, g, name): u = c.sheet.uv[name]; return g[0], g[1], np.broadcast_to([(u[0]+u[2])/2, (u[1]+u[3])/2], (len(g[0]), 2))
def pics(c, name, g, box):
    """Lays a picture on a shape by its local x, y; box = (x0, y0, x1, y1)."""
    u = c.sheet.uv[name]; V = g[0]; return V, g[1], np.stack([u[0]+(V[:, 0]-box[0])/(box[2]-box[0])*(u[2]-u[0]), u[1]+(V[:, 1]-box[1])/(box[3]-box[1])*(u[3]-u[1])], 1)
def ribbon(c, part, P, N, name='stitch', w=.0092, lift=.0038, step=.025):
    """A sewn seam lying on a surface: P = its line, N = which way is out. A flat strip, with corners only where the line bends."""
    P = np.asarray(P, float); N = np.broadcast_to(np.asarray(N, float), P.shape); q = res(np.c_[P, N], step); P, N = q[:, :3], unit(q[:, 3:]); T = unit(np.gradient(P, axis=0)); S = unit(np.cross(T, N)); u = c.sheet.uv[name]; keep = [0]
    while keep[-1] < len(P)-1:
        i = keep[-1]; j = i+1
        for k in range(i+2, min(i+4-i % 4, len(P)-1)+1):
            t = (np.arange(i, k+1)-i)[:, None]/(k-i); off = np.linalg.norm(P[i:k+1]-(P[i]*(1-t)+P[k]*t), axis=1).max()
            if off < .0005 and N[i]@N[k] > .985: j = k
            else: break
        keep.append(j)
    V, F, U = [], [], []
    for i, j in zip(keep, keep[1:]):
        k = len(V); t0 = i % 4/4
        for p, sd, n, t in ((P[i], S[i], N[i], t0), (P[j], S[j], N[j], t0+(j-i)/4)):
            for a, v in ((-w/2, 0), (w/2, 1)): V.append(p+sd*a+n*lift); U.append((u[0]+t*(u[2]-u[0]), u[1]+v*(u[3]-u[1])))
        F += [(k, k+2, k+3), (k, k+3, k+1)]
    V, F = np.array(V), np.array(F); nn = np.cross(V[F[0, 1]]-V[F[0, 0]], V[F[0, 2]]-V[F[0, 0]]); F = F if nn@N[0] > 0 else F[:, ::-1]; c.add(part, (V, F, np.array(U)), fr=None, crease=80)
class Lay:
    """The surface of pieces that are already there: lay(points, way) -> where a line that way meets it, and its normal."""
    def __init__(s, c, n0, n1=None): s.k = c.side; s.T = Tree(np.concatenate([l['p'] for l in c.L[n0:n1]])*[c.side, 1, 1])
    def __call__(s, P, D, step=.02):
        P = res(P, step) if step else np.asarray(P, float); D = unit(np.asarray(D, float)); t, k = s.T.hit(P-D*.25, np.broadcast_to(D, P.shape).copy(), .9); ok = k >= 0; P = P[ok]-D*.25+D*t[ok, None]; q = s.T.T[k[ok]]; n = unit(np.cross(q[:, 1]-q[:, 0], q[:, 2]-q[:, 0])); n = np.where((n@D > 0)[:, None], -n, n)
        for _ in range(2): n = unit(np.r_[n[:1], (n[:-2]+2*n[1:-1]+n[2:])/4, n[-1:]]) if len(n) > 2 else n
        return P, n
def facing(g, D):
    """Turns a skin so that it looks towards D (most of it)."""
    V, F = g[0], g[1]; n = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]).sum(0); return g if n@np.asarray(D, float) > 0 else flip(g)
def zy(P, x): P = np.asarray(P, float); return np.stack([np.full(len(P), x), P[:, 1], P[:, 0]], -1)

def ccw(o): return o if Polygon(o).exterior.is_ccw else o[::-1]
def inner(P, r, d, seg=3):
    """The outline of the corner points P moved in by d, its corners rounded less."""
    P = ccw(A(*P)); return poly(inset(P, d), np.maximum(np.broadcast_to(r, len(P))-d, .0012), seg)
# ---------------------------------------------------------------- 6. seats
PER = .116                                                                                   # the cloth repeats after this many metres
def cloth_(c, P, m, fr=None, part='Detail', u0=None):
    """The dotted cloth on the cells m of a net of points: each cell takes its own bit of the repeating picture, so the weave runs on without a stretch. P = m x n x 3 (car)."""
    u = c.sheet.uv['weave']; S = c.sheet.size_m['weave'][0]; du = np.linalg.norm(np.diff(P, axis=1), axis=2); dv = np.linalg.norm(np.diff(P, axis=0), axis=2); mid = P.shape[1]//2; U = np.c_[np.zeros(len(P)), np.cumsum(du, 1)]; U = U-U[:, mid:mid+1]; V = np.r_[np.zeros((1, P.shape[1])), np.cumsum(np.repeat(dv.mean(1)[:, None], P.shape[1], 1), 0)]
    i, j = np.where(m); q = lambda X, a, b: X[i+a, j+b]; pts = np.stack([q(P, 0, 0), q(P, 0, 1), q(P, 1, 1), q(P, 1, 0)], 1); uu, vv = (np.stack([q(X, 0, 0), q(X, 0, 1), q(X, 1, 1), q(X, 1, 0)], 1) for X in (U, V)); uu, vv = (x-np.floor(x.min(1)/PER)[:, None]*PER for x in (uu, vv)); k = max(1., uu.max()/(S-.001), vv.max()/(S-.001)); uu, vv = uu/k, vv/k
    F = np.arange(len(i)*4).reshape(-1, 4); s = np.linalg.norm(pts[:, 0]-pts[:, 2], axis=1) <= np.linalg.norm(pts[:, 1]-pts[:, 3], axis=1); F = np.where(s[:, None], np.c_[F[:, [0, 1, 2]], F[:, [0, 2, 3]]], np.c_[F[:, [0, 1, 3]], F[:, [1, 2, 3]]]).reshape(-1, 3); return pts.reshape(-1, 3), F, np.stack([u[0]+uu.ravel()/S*(u[2]-u[0]), u[1]+vv.ravel()/S*(u[3]-u[1])], 1)
def dots(c, g):
    """The dotted cloth on a flat piece, by its own x and y."""
    V, F = g[0], g[1]; u = c.sheet.uv['weave']; S = c.sheet.size_m['weave'][0]; t = V[F]; q = t[..., :2]; q = q-np.floor(q.min(1)/PER)[:, None]*PER; q = q*np.minimum(1, (S-.001)/q.max((1, 2)))[:, None, None]; return t.reshape(-1, 3), np.arange(len(F)*3).reshape(-1, 3), np.stack([u[0]+q[..., 0].ravel()/S*(u[2]-u[0]), u[1]+q[..., 1].ravel()/S*(u[3]-u[1])], 1)
def quilt(c, P, T, way, cols, crease=88, cloth=1):
    """A net of points in several stuffs: T = one number per cell, cols = {number: (part, colour)}; `cloth` = the dotted one. Normals run across the borders."""
    P = np.asarray(P, float); g = grid(P); V, F = g; m, n = P.shape[:2]; cell_i = np.minimum((F//n).min(1), m-2); cell_j = np.minimum((F % n).min(1), n-2); fl = facing(g, way) is not g; t = T[cell_i, cell_j]
    for k, (part, col) in cols.items():
        if k == cloth: continue
        w = t == k
        if w.any(): f = F[w]; c.add(part, (V, f[:, ::-1] if fl else f), col, None, crease)
    if (T == cloth).any(): q = cloth_(c, P, T == cloth); c.add('Detail', q if fl else (q[0], q[1][:, ::-1], q[2]), (255, 255, 255), None, crease)
    return P
def edge_line(P, j0, j1=None, w=.5, rows=None):
    """A line on a net between two of its columns and the way out there."""
    j1 = j0 if j1 is None else j1; r = slice(None) if rows is None else rows; Q = P[r, j0]*(1-w)+P[r, j1]*w; a = np.gradient(P, axis=0)[r, j0]; b = np.gradient(P, axis=1)[r, j0]; n = unit(np.cross(a, b)); return Q, n

# ---------------------------------------------------------------- 1. the car's own skins, mirrored and sorted by stuff
OLD = ['Body_Cabin_p1', 'Body_Cabin_p2', 'Body_Cabin_p3', 'Body_Cabin_p4', 'Body_CabinCarbon', 'Body_Grille']
@njit(cache=True)
def _fold(V, F, Q, W, A_, B_, order, cost, most, at, fo, fix):
    """One round: folds the cheapest edges a->b that do not touch each other; never turns a face over, never moves a corner that is fixed."""
    to = np.arange(len(V)); lock = np.zeros(len(V), np.bool_)
    for e in order:
        if cost[e] > most: break
        a, b = A_[e], B_[e]
        if lock[a] or lock[b] or (fix[a] and not fix[b]) or fix[a] == 2: continue
        ok = True; both = 0
        for k in range(at[a], at[a+1]):
            f = F[fo[k]]
            if f[0] == b or f[1] == b or f[2] == b: both += 1; continue
            i = 0 if f[0] == a else 1 if f[1] == a else 2; p, q = V[f[(i+1) % 3]], V[f[(i+2) % 3]]; n0 = np.cross(p-V[a], q-V[a]); n1 = np.cross(p-V[b], q-V[b]); l0, l1 = np.sqrt((n0*n0).sum()), np.sqrt((n1*n1).sum())
            if l1 < 1e-9 or (n0*n1).sum() < .90*l0*l1: ok = False; break
        if not ok or both > 2 or both < 1: continue
        to[a] = b; Q[b] += Q[a]; W[b] += W[a]
        for v in (a, b):
            for k in range(at[v], at[v+1]):
                for u in F[fo[k]]: lock[u] = True
    return to
def thin(p, err=.002, tiny=3e-4, lab=None):
    """The same surface with fewer triangles, nowhere more than about `err` metres away; open edges and the borders between two stuffs (lab) keep their line. Loose crumbs under `tiny` m2 go."""
    p = np.asarray(p, float); lab = np.zeros(len(p), int) if lab is None else np.asarray(lab); _, i = np.unique(np.round(p.reshape(-1, 3)/2e-4).astype(np.int64), axis=0, return_inverse=True); i = i.ravel(); V = np.zeros((i.max()+1, 3)); np.add.at(V, i, p.reshape(-1, 3)); V /= np.bincount(i)[:, None]; F = i.reshape(-1, 3)
    k = (F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2]); F, lab = F[k], lab[k]
    if tiny and len(F): l = comps(V[F]); ar = np.linalg.norm(np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]), axis=1)/2; k = np.bincount(l, ar)[l] > tiny; F, lab = F[k], lab[k]
    n = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]); ar = np.linalg.norm(n, axis=1); n = n/np.maximum(ar, 1e-12)[:, None]; h = np.c_[n, -(n*V[F[:, 0]]).sum(1)]; K = h[:, :, None]*h[:, None, :]*ar[:, None, None]; Q = np.zeros((len(V), 4, 4)); W = np.zeros(len(V)); [(np.add.at(Q, F[:, j], K), np.add.at(W, F[:, j], ar)) for j in range(3)]
    E = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); own = np.tile(np.arange(len(F)), 3); s = np.sort(E, 1); u, j, inv, c = np.unique(s, axis=0, return_index=True, return_inverse=True, return_counts=True); inv = inv.ravel(); lo, hi = np.full(len(u), 99999), np.full(len(u), -1); np.minimum.at(lo, inv, lab[own]); np.maximum.at(hi, inv, lab[own]); w = (c == 1) | (lo != hi); fix = np.zeros(len(V), int); fix[u[w].ravel()] = 1; deg = np.bincount(u[w].ravel(), minlength=len(V)); fix[deg > 2] = 2
    e = np.where(w[inv])[0]; d = V[E[e, 1]]-V[E[e, 0]]; m = unit(np.cross(d, n[own[e]])); g = np.c_[m, -(m*V[E[e, 0]]).sum(1)]; L = (d**2).sum(1)*3; K = g[:, :, None]*g[:, None, :]*L[:, None, None]; [np.add.at(Q, E[e, k], K) for k in (0, 1)]
    for _ in range(70):
        s = np.unique(np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1), axis=0); a, b = np.r_[s[:, 0], s[:, 1]], np.r_[s[:, 1], s[:, 0]]; v = np.c_[V[b], np.ones(len(b))]; cost = np.einsum('ni,nij,nj->n', v, Q[a]+Q[b], v)/np.maximum(W[a]+W[b], 1e-9)+1e-10*((V[a]-V[b])**2).sum(1); order = np.argsort(cost); fo = np.argsort(F.ravel(), kind='stable')//3; at = np.r_[0, np.cumsum(np.bincount(F.ravel(), minlength=len(V)))]
        to = _fold(V, F, Q, W, a, b, order, cost, err*err, at, fo, fix); F = to[F]; k = (F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])
        if k.all(): break
        F, lab = F[k], lab[k]
    return V, F, lab
def patches(p, deg=32, tol=5e-4):
    """Numbers of the smooth fields of a skin, the biggest first."""
    f, a = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]), None; a = np.linalg.norm(f, axis=1); f = f/np.maximum(a, 1e-12)[:, None]; i = np.unique(np.round(p.reshape(-1, 3)/tol).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1, 3); e = np.sort(np.stack([i, np.roll(i, -1, 1)], 2).reshape(-1, 2), 1); own = np.repeat(np.arange(len(p)), 3); o = np.lexsort((e[:, 1], e[:, 0])); s = np.where((e[o[1:]] == e[o[:-1]]).all(1))[0]; x, y = own[o[s]], own[o[s+1]]; k = (f[x]*f[y]).sum(1) > np.cos(rad(deg)); g = connected_components(coo_matrix((np.ones(k.sum()), (x[k], y[k])), (len(p),)*2), False)[1]; A_ = np.bincount(g, a); r = np.empty(len(A_), int); r[np.argsort(-A_)] = np.arange(len(A_)); return r[g]
STUFF = [None, ('Leather', PAD), ('Hard', FASC), ('Suede', ROOF), ('Hard', PILL), ('Suede', CARP), ('Suede', (27, 28, 36)), ('Leather', PAD), ('Leather', FASC), ('Suede', (27, 28, 36)), ('Hard', (24, 24, 26)), ('Hard', (12, 12, 14)), ('Leather', (24, 24, 27))]      # 0 = goes; 1 dash, console; 2 panel of the dials; 3 roof; 4 pillars; 5 carpet; 6 cloth of the side cards; 7-9 the same in a door; 10 column; 11 the bottoms of openings; 12 lower half of a door
def skins(c, car):
    """Reads the old inside, mirrors it (left-hand to right-hand), remembers where its openings are (c.spot) and adds its skins, thinned, in new colours."""
    K = [k for k in car.P if not k.startswith('src/') and k.split('__')[-1] in OLD+['Body_Base', 'Body_Grille2']]; m = A(-1, 1, 1); P = np.concatenate([car.P[k][:, ::-1]*m for k in K]); src = np.repeat(np.arange(len(K)), [len(car.P[k]) for k in K]); l = comps(P, 5e-4); ar = np.linalg.norm(np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]), axis=1)/2; A_ = np.bincount(l, ar); r = np.empty(len(A_), int); r[np.argsort(-A_)] = np.arange(len(A_)); l = r[l]
    c.piece = {}
    for i in range(1, 140):
        w = l == i
        if w.any(): q = P[w]; f = np.cross(q[:, 1]-q[:, 0], q[:, 2]-q[:, 0]); c.piece[i] = (q, unit(np.linalg.svd(q.reshape(-1, 3)-q.reshape(-1, 3).mean(0), full_matrices=False)[2][2]))
    w = l == 0; p = P[w]; key = np.array([K[s] for s in src[w]]); g = patches(p); mid = p.mean(1); x, y, z = np.abs(mid[:, 0]), mid[:, 1], mid[:, 2]; door = np.char.startswith(key, 'D'); right = np.char.startswith(key, 'DL'); car_ = np.char.endswith(key, 'Carbon'); gri = np.char.endswith(key, 'Grille'); nn = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]))
    t = np.ones(len(p), int); t[y > .255] = 4; t[((y > .50) | ((y > .42) & (z > .1) & (x < .46)))] = 3; t[(z > .55) & (y > .20) & (y <= .50)] = 4; t[np.isin(g, (1, 4, 8, 9, 10, 16, 18, 19, 20, 22, 33, 34, 40, 43, 59))] = 5; t[(z > 1.12) & (y < .2) & (x < .64)] = 5; t[car_] = 2; t[gri] = 6; t[door] = 7; t[door & car_] = 8; t[door & gri] = 9
    t[(g == 0) & (t == 1) & (z < .1) & (y > .245) & (x > .60)] = 4; t[np.isin(g, DROP) | np.char.endswith(key, 'Base') | np.char.endswith(key, 'Grille2')] = 0; t[gri & ~door] = 6
    q = p.reshape(-1, 3); e = smooth(-.560, -.600, q[:, 0])*smooth(-.452, -.430, q[:, 2])*smooth(-.262, -.29, q[:, 2])*smooth(.252, .225, q[:, 1])*np.repeat(~door, 3); p = (q+A(.40, .15, .90)*(e*.0090)[:, None]).reshape(p.shape)      # the door's black back still has the round vent of the left-hand car: the end of the dash stands 9 mm further out there
    c.skin = p; c.gskin = g; k = t > 0; tr = Tree(p[t > 0]); c.sh = tr
    for D, w in (('', ~door), ('Door_R', door & right), ('Door_L', door & ~right)):
        w = w & k; near = (z[w] < .30) & (y[w] < .30); lab = t[w]*2+near                     # what is far from the eyes may be coarser
        out = []
        V, F, lb = thin(p[w], .0014 if not D else .0015, 2e-5, t[w]); N = normals(V, F, 38)
        for i in np.unique(lb): part, col = STUFF[i]; w_ = lb == i; c.raw((D+'.' if D else '')+part, V[F[w_]], col, tag='old', n=N[w_])
        for l_ in c.L[-len(np.unique(lb)):]: q = l_['p'].reshape(-1, 3); l_['c'] = tone(q, l_['c'][0, 0], .09, .13, 4).reshape(-1, 3, 3)
        PRINT and print('  skin', D or 'body', w.sum(), '->', len(F), {int(i): int((lb == i).sum()) for i in np.unique(lb)})
    for i, col, part, err in ((8, (33, 33, 36), 'Hard', .0008), (50, PILL, 'Hard', .0010), (44, PILL, 'Hard', .001), (45, PILL, 'Hard', .001), (64, PILL, 'Hard', .001), (65, PILL, 'Hard', .001), (30, CARP, 'Suede', .001)):
        V, F, _ = thin(c.piece[i][0], err, 0); c.raw(part, V[F], col, 45, 'old')
    q = c.piece[7][0]*m; V, F, _ = thin(q[:, ::-1], .0020, 0); c.raw('Hard', V[F], (28, 28, 30), 45, 'old')      # the thing under the bonnet that shared a part with the old dash: back where it was
DROP = (5, 15, 21, 32, 38, 39, 48)
def on(c, x, y, way=(.0, .10, 1.), z0=.0):
    """Where the skin is at (x, y) seen from the seats, and which way it looks."""
    d = -unit(A(*way)); o = A(x, y, z0); t, h = c.sh.hit(np.array([[x, y, z0]]), d[None], 2.); q = c.sh.T[h[0]]; n = unit(np.cross(q[1]-q[0], q[2]-q[0])); n = n if n@d < 0 else -n; return Fr.look(o+d*t[0], n)

# ---------------------------------------------------------------- 2. the panel that wraps round the driver
def at(mid, n, dz=0.): return Fr.look(mid, n).at(0, 0, dz)
def plane(c, i): q, n = c.piece[i]; n = n if n[2] > 0 else -n; v = q.reshape(-1, 3); m = (v.min(0)+v.max(0))/2; f = Fr.look(m, n); w = f.inv(v); return f, np.ptp(w[:, 0]), w[:, 2].max()
def rose(c, f, R):
    """The round vent: a thin dark lip, a black funnel, two rings and three flat spokes that meet in a cap."""
    add = c.add; add('Hard', lathe([(R-.0045, -.0125), (R-.0032, .0010), (R-.0010, .0042), (R+.0018, .0044), (R+.0036, .0010), (R+.0040, -.0030)], 36), (27, 27, 30), f, 50); add('Hard', disc(circle(R-.0040, 30), -.0125), (8, 8, 9), f)
    for r in (.50, .74): add('Hard', lathe([(R*r-.0010, -.0100), (R*r-.0008, -.0028), (R*r+.0008, -.0028), (R*r+.0010, -.0100)], 28), (24, 24, 27), f, 50)
    for a in (30, 150, 270): add('Detail', dye(c, plate(poly([(.0040, -.0026), (R-.0050, -.0033), (R-.0050, .0033), (.0040, .0026)], .0006, 1), .0060, .0009), 'ringd'), fr=f.turn('z', a).at(0, 0, .0004))
    add('Detail', dye(c, lathe([(0, .0036), (.0036, .0033), (.0054, .0018), (.0060, -.0030)], 18), 'ringd'), fr=f, crease=50)
def round_pic(c, name, f, R, d=.004, n=30): o = circle(R, n); c.add('Detail', plate(o, d, .0010, uvbox=(-R, -R, R, R, *c.sheet.uv[name])), fr=f, keep=True)
def keys_(c, name, f, W, H, wmm, hmm, L, h=.0040, z=.0038):
    """A picture with its buttons standing forward: L = [(x, y, w, h) in mm of the picture]."""
    u = c.sheet.uv[name]; c.add('Detail', plate(rect(W, H, .0015, 1), .006, .0008, uvbox=(-W/2, -H/2, W/2, H/2, *u)), fr=f, keep=True); kx, ky = W/wmm, H/hmm
    for x, y, a, b in L: q = (u[0]+x/wmm*(u[2]-u[0]), u[3]-(y+b)/hmm*(u[3]-u[1]), u[0]+(x+a)/wmm*(u[2]-u[0]), u[3]-y/hmm*(u[3]-u[1])); c.add('Detail', shift(key(a*kx, b*ky, h, .0011, q), (x+a/2)*kx-W/2, H/2-(y+b/2)*ky, z), fr=f, keep=True)
SN = (.365, .165, .915)                                                                      # which way the middle panel looks
def stack(c):
    add = c.add; rose(c, at((.0090, .1200, -.3620), (.39, .15, .91), .0190), .0345); rose(c, at((.6320, .1180, -.3950), (-.29, .21, .93), .0195), .0325)
    f = at((.0830, .1340, -.3750), (.30, .14, .94), .0088); round_pic(c, 'clock', f, .0240); c.look('supraClock', font='RobotoMono', bg=(96, 102, 104), fg=(24, 28, 30), dim=(82, 88, 90), acc=(24, 28, 30), lcd=True); c.screen('seg', 'supraClock', *on_pic(f, .048, .048, 10.6, 16.6, 37.4, 24.2), glass=False)
    for nme, m_, a in (('temp', (-.0280, .0630, -.3200), 90), ('fan', (-.0480, .0090, -.3020), 20)):
        f = at(m_, (.37, .16, .91), .0070); round_pic(c, nme, f, .0245); pr = [(0, .0170), (.0092, .0168), (.0112, .0150), (.0118, .0120), (.0122, .0016), (.0140, .0006), (.0142, -.0010)]; add('Hard', lathe(pr, 26), (25, 25, 28), f, 40); add('Detail', bar(.0013, .0072, .0004, faces='F'), fr=f.turn('z', a).at(0, .0060, .0176), sw='white')
    keys_(c, 'keys1', at((.0510, .0490, -.3500), (.36, .17, .92), .0062), .1010, .0245, 104, 24, [(1.5, 7, 23, 16), (25.5, 7, 32.5, 16), (59, 7, 26, 16), (86, 7, 16.5, 16)]); keys_(c, 'keys2', at((.0350, -.0010, -.3340), (.36, .17, .92), .0062), .1010, .0245, 104, 24, [(1.4+i*17, 7, 16.2, 16) for i in range(6)])
    f = at((.1130, -.0100, -.3710), (.25, .16, .95), .0110); add('Hard', lathe([(.0145, -.010), (.0150, .0012), (.0172, .0036), (.0196, .0030), (.0208, -.0010), (.0210, -.0050)], 28), (26, 26, 29), f, 50); add('Detail', dye(c, lathe([(.0098, .0052), (.0110, .0060), (.0126, .0040), (.0130, -.008)], 24), 'steel'), fr=f, crease=50); round_pic(c, 'ann', f.at(0, 0, .0054), .0098, .002, 20)
    f = at((-.0040, -.0700, -.3030), SN, .0042); W, H = .1770, .0935; ks = [(150, 4, 19, 8)]+[(38+i*17, 38, 16, 8.6) for i in range(6)]+[(5, 46, 13.6, 8.4), (19.6, 46, 13.6, 8.4), (143, 46, 14, 8.4), (158, 46, 14, 8.4), (8, 71, 24, 9), (145, 63, 24, 8), (145, 73, 24, 8)]+[(38+i*17, 82, 16, 8) for i in range(6)]; keys_(c, 'radio', f, W, H, 177, 94, ks)
    c.look('supraLine', font='RobotoMono', bg=(13, 18, 17), fg=(96, 214, 170), dim=(22, 40, 34), acc=(96, 214, 170), lcd=False); c.screen('line', 'supraLine', *on_pic(f, W, H, 43, 19, 134, 31), glass=False)
    for x in (19, 158): k = f.at((x-88.5)/1000, (47-30)/1000*.995, .0); add('Hard', lathe([(0, .0140), (.0074, .0138), (.0090, .0122), (.0098, .0010), (.0108, 0)], 24), (30, 30, 33), k, 40); add('Detail', bar(.0011, .0050, .0004, faces='F'), fr=k.at(0, .0050, .0144), sw='white')
    n = (.30, .67, .68); q = at((-.0520, -.1290, -.2600), n, .0052); add('Hard', plate(rect(.0400, .0190, .002, 2), .006, .0010, [(rect(.0340, .0135, .0015, 1), .008, .0008)]), (28, 28, 31), q); add('Hard', disc(rect(.0340, .0135), -.0060), (8, 8, 9), q)
    keys_(c, 'slip', at((-.0060, -.1310, -.2810), n, .0056), .0410, .0190, 40, 18, [(1, 6, 38, 11)], .003, .0036); keys_(c, 'wing', at((.0430, -.1310, -.3000), n, .0056), .0420, .0190, 42, 18, [(1, 6, 19.6, 11), (21.4, 6, 19.6, 11)], .003, .0036)
    f = at((.0920, .1860, -.3450), (.36, -.01, .93), .0062); keys_(c, 'hazard', f.at(-.0350, .0005, .0010), .0330, .0145, 34, 14, [], .003); add('Detail', plate(rect(.0640, .0125, .0025, 2), .005, .0008), fr=f.at(.0190, .0005, 0), sw='gloss')
    f = at((.1150, .2070, -.3580), (.35, -.03, .935), .0062); picture(c, 'pod', f, .0760, .0150, .001, .005, .0008)
    for i in range(3): f = on(c, .1330, .0460-.0062*i, SN); add('Hard', bar(.0200, .0026, .0006, faces='F'), (6, 6, 7), f.at(0, 0, .0040))
def pside(c):
    """The two standing vents of the passenger: six slats, the little wheel below, the slot for the side window above; the hollow to open the flat lid."""
    for x, y, z in ((-.1650, .1120, -.4300), (-.5700, .1160, -.4360)):
        f = Fr.look((x, y, z), (0, .58, .82)); q = f.inv(c.sh.T.reshape(-1, 3)); print('  passenger vent', x, down_(c, f, 0, 0), down_(c, f, .035, 0), down_(c, f, 0, .05), down_(c, f, 0, -.05))
        for i in range(6): c.add('Hard', rbox(.0450, .0030, .0130, .0012, 1), (30, 30, 33), f.at(0, .0320-.0116*i, -.0065).turn('x', 28))
        c.add('Hard', bar(.0060, .0095, .0060, .001), (46, 47, 50), f.at(0, -.0030, .0020)); g = Fr.look(f([0, -.0560, .10])-f.z*(.10-down_(c, f, 0, -.0560)), f.z, f.y); c.add('Hard', bar(.0240, .0070, .0030, .001), (17, 17, 19), g.at(0, 0, .0028)); c.add('Hard', bar(.0085, .0100, .0060, .002), (56, 57, 60), g.at(0, 0, .0050)); c.add('Hard', disc(rect(.0500, .0790), -.0170), (9, 9, 10), f)
    f = on(c, -.3680, .1450); bezel(c, 'Hard', f.at(0, 0, .0030), rect(.0780, .0260, .005, 3), .0040, .0022, .0060, (33, 33, 36), (12, 12, 14), .002); c.add('Hard', rbox(.0400, .0170, .0100, .003, 2), (70, 71, 75), f.at(0, .0005, .0060)); c.add('Hard', bar(.0560, .0080, .0050, .001), (40, 40, 43), f.at(0, -.0045, .0035))      # the lid's latch
    f = on(c, -.5700, .3000, (0, 1., .001), -.5300); c.add('Hard', lathe([(0, .0020), (.0250, .0020), (.0275, .0030), (.0290, .0005)], 26), (26, 26, 29), f.at(0, 0, .0010), 50)
def down_(c, f, x, y): t, h = c.sh.hit(f([x, y, .10])[None], -f.z[None], .4); return round(.10-float(t[0]), 4)
def dials(c):
    """Three round faces in thin black rings, sunk in the brown-black panel; the needles all look the same way."""
    add = c.add; Q = [plane(c, i) for i in (58, 61, 59)]; z = unit(sum(q[0].z for q in Q)); D = Fr.look(Q[1][0].o, z); n_ = {}; print('  dials', [(q[0].o.round(3).tolist(), q[0].z.round(3).tolist(), round(q[1], 3)) for q in Q]); c.D = D
    for (f, w, top), nme in zip(Q, ('speed', 'revs', 'fuel')):
        R = w/2; k = Fr(f.o+z*(top+.0010), D.x, D.y); r = R-.0052; add('Dials', plate(circle(r, 48), .0005, 0, uvbox=(-r, -r, r, r, *c.sheet.uv[nme])), fr=k, keep=True); c.info.setdefault('kd', {})[nme] = k
        add('Hard', lathe([(r+.0004, .0030), (r+.0010, .0068), (r+.0030, .0088), (r+.0046, .0076), (r+.0056, .0030), (r+.0060, -.012)], 48), (25, 25, 28), k, 50); add('Detail', dye(c, lathe([(r+.0021, .0121), (r+.0029, .0124), (r+.0037, .0119)], 48), 'ringd'), fr=k, crease=60)
        mm = r/.052; L_ = dict(speed=[('speed', 52, 52, 41., -107)], revs=[('rpm', 52, 52, 41., -115)], fuel=[('fuel', 41.5, 46.5, 29., -90), ('waterCH', 72.4, 84.5, 38., -96)])[nme]
        for nd, x, y, L, a in L_:
            x, y, L = (x-52)/1000*mm, (52-y)/1000*mm, L/1000*mm; wd = .0013 if L > .03 else .0010; h = .0030 if nd != 'waterCH' else .0062; bk = .0120 if nd != 'waterCH' else .002; g = np.array([[-wd, -bk, 0], [wd, -bk, 0], [wd*.75, L, 0], [-wd*.75, L, 0]]); V = np.r_[g+[0, 0, h], g+[0, 0, h-.0010]]; F_ = np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]]); t = rad(-a); M = np.array([[np.cos(t), np.sin(t), 0], [-np.sin(t), np.cos(t), 0], [0, 0, 1]])
            c.add('Needle_'+nd, (V@M+[x, y, 0], F_), fr=k, sw='needle', keep=True); kr = .0075 if nd in ('speed', 'rpm') else .0062; add('Hard', shift(lathe([(0, h-.0006), (kr, h-.0010), (kr, 0)] if nd != 'waterCH' else [(0, h+.0010), (.0028, h+.0004), (.0030, 0)], 16), x, y), (13, 13, 15), k, keep=True); q = D.inv(k([x, y, 0])); n_[nd] = (float(q[0]), float(q[1]), float(L), a, 0)
    W, H = .200, .104; f = c.info['kd']['revs']; c.lamps(Fr(f.o, D.x, D.y), W, H, left=(34.5, 25, 9), right=(165.5, 25, 9), high=(100, 82, 6), battery=(82, 76, 6), oil=(91, 80, 6), engine=(109, 80, 6), hand=(118, 76, 6), brake=(91, 88, 6), abs=(109, 88, 6), fuel=(100, 90, 6)); c.info.pop('kd')
    c.info.update(needles=n_, dial=D, scales=dict(speed=('kmh', ','.join('%d:%d' % q for q in SPD.items())), rpm=('redline', ','.join('%d:%d' % (i*1000, a) for i, a in RPM.items())), fuel=('share', '0:-90,1:0'), waterCH=('share', '0:-88,1:-24')))
def drivers(c):
    """Key barrel in its two rings, dimmer, mirror switch, right of the column."""
    add = c.add; q = c.piece[87][0].reshape(-1, 3); m = (q.min(0)+q.max(0))/2; f = on(c, m[0], m[1]); pr = [(.0190, .0040), (.0210, .0085), (.0240, .0095), (.0290, .0080), (.0325, .0040), (.0345, -.002)]; add('Hard', lathe(pr, 32), (31, 31, 34), f, 50); add('Hard', lathe([(.0085, .0100), (.0165, .0095), (.0185, .0070), (.0192, .0020)], 28), (22, 22, 24), f, 50); add('Detail', dye(c, lathe([(0, .0075), (.0078, .0078), (.0088, .0108), (.0098, .0104)], 20), 'steel'), fr=f, crease=50); add('Detail', bar(.0016, .0074, .0004, faces='F'), fr=f.at(0, 0, .0116), sw='black')
    f = on(c, .5640, .1060); add('Hard', lathe([(.0126, -.002), (.0126, .0036), (.0118, .0110), (.0104, .0130)], 22), (28, 28, 31), f, 40); round_pic(c, 'dim', f.at(0, 0, .0132), .0105, .002, 22)
    f = on(c, .6290, .0420); add('Hard', lathe([(.0170, .0050), (.0186, .0052), (.0200, .0036), (.0206, -.002)], 28), (27, 27, 30), f, 50); round_pic(c, 'mirr', f.at(0, 0, .0048), .0172, .003); add('Hard', rbox(.0085, .0070, .0060, .0015), (34, 34, 37), f.at(0, .0030, .0080))

# ---------------------------------------------------------------- 3. wheel and column
CX = .3430
def wheel(c):
    """Three broad leather arms and a big round middle with a pressed edge; nothing is written on it."""
    add = c.add; tilt = 17; wh = Fr.look((CX, .1500, -.1400), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); R, grip, dish = .1875, .0160, .030; z0 = -dish; LE, PA = (36, 36, 39), (39, 39, 42)
    half = [(0, .350), (.14, .330), (.27, .245), (.40, .150), (.53, .108), (.655, .100), (.655, -.098), (.52, -.112), (.40, -.180), (.30, -.290), (.205, -.420), (.150, -.560), (.140, -.690)]; pad = (half+[(-x, y) for x, y in half[:0:-1]])[::-1]
    steering(c, wh, R=R, grip=grip, dish=dish, col=LE, padcol=PA, pad=pad, spokes=((180, .22, .24), (0, .22, .24), (270, .27, .27)), n=54, m=12, stitch=0, wear=.25, padpart='Pad')
    dome = lambda V: z0+.030*np.sqrt(np.clip(1-((V[:, 0]/(R*.86))**2+((V[:, 1]+.1*R)/(R*.95))**2), .02, 1))+.0028*smooth(.40*R, .30*R, np.hypot(V[:, 0], V[:, 1])); top = float(dome(A((0, 0)))[0])
    rr = .0560; add('Pad', lathe([(0, .0085), (rr*.45, .0082), (rr*.80, .0072), (rr*.93, .0058), (rr*.985, .0034), (rr, -.0010), (rr+.0006, -.0220)], 44), PA, wh.at(0, .0010, top+.0035), 40)
    for i in range(96):                                                                      # black thread criss-cross round the inside, only between the arms
        t = 2*pi*(i+.5)/96; a = np.degrees(t) % 360
        if min(abs(a-q) for q in (0, 180, 360)) < 13 or abs(a-270) < 13: continue
        u = np.cos(t)*wh.x+np.sin(t)*wh.y; nn = -u*.80+wh.z*.60; tt = -np.sin(t)*wh.x+np.cos(t)*wh.y; G = grip*(1+.13*sum(np.exp(-((t-rad(x)+pi) % (2*pi)-pi)**2/.022) for x in (28, 152))); q = Fr.look(wh.o+u*(R-grip-.80*.94*G)+wh.z*(.60*1.06*G)+nn*.0027, nn, np.cross(nn, tt*.90+np.cross(nn, tt)*(.44 if i % 2 else -.44))); add('Wheel', bar(.0060, .0012, .0008, faces='F'), (74, 75, 80), q)
    for t in (28, 152, 208, 332, 257, 283):                                                  # where the pieces of leather meet
        e = np.linspace(0, 2*pi, 12, endpoint=False); b = 1+.13*sum(np.exp(-(rad(t-q)**2)/.022) for q in (28, 152)); u = A(np.cos(rad(t)), np.sin(rad(t)), 0); q = np.array([u*(R-grip+grip*b*1.03*np.cos(x)*.94)+A(0, 0, grip*b*1.03*np.sin(x)*1.06) for x in e]); add('Wheel', tube(q, .0013, 3, (-u[1], u[0], 0), closed=True), (13, 13, 15), wh)
    o = lambda k, z, dy=-.012: ring3(poly([(-.050*k, -.050*k), (.050*k, -.050*k), (.056*k, .006*k), (.040*k, .040*k), (-.040*k, .040*k), (-.056*k, .006*k)], [.020*k, .020*k, .02*k, .022*k, .022*k, .02*k], 3)+[0, dy], z); add('Hard', loft([o(.70, -.180, -.020), o(.82, -.140, -.016), o(1.00, -.105, -.012), o(.97, -.066), o(.90, -.058)], cap1=True), HARD, wh, 45)
    for s in (-1, 1): add('Hard', tube([wh((s*.0570, -.0080, z)) for z in (-.066, -.085, -.104)], .0011, 4, (0, 1, 0), caps=False), (14, 14, 16))
    for s, part in ((1, 'StalkTurn'), (-1, 'StalkWipe')):                                    # lamps on the right, wipers on the left, as at home in Japan
        p = [A(s*.042, .012, -.094), A(s*.092, .0220, -.0874), A(s*.104, .0245, -.0858), A(s*.150, .0360, -.0801), A(s*.166, .0400, -.0784), A(s*.1695, .0410, -.0779)]; r = np.array([(.0066, .0054), (.0070, .0058), (.0112, .0100), (.0120, .0108), (.0112, .0098), (.0070, .0060)]); add(part, sweep(np.array([wh(q) for q in p]), circle(1, 14), wh.y, scale=r), (28, 28, 30), None, 38)
        for t0 in (.30, .72): add(part, sweep(np.array([wh(p[2]*(1-t)+p[3]*t) for t in (t0-.05, t0-.02, t0+.06, t0+.09)]), circle(1, 14), wh.y, scale=np.array([(.0100, .0088), (.0147, .0134), (.0147, .0134), (.0100, .0088)])), (16, 16, 18), None, 38)
        d = unit(p[3]-p[2]); [add(part, bar(w, .0013, .0004, faces='F'), (190, 192, 192), Fr(wh(p[2]*(1-t)+p[3]*t+A(0, y, z)), wh.x*d[0]*s+wh.y*d[1]*s, wh.y)) for t, y, z, w in ((.10, .0030, .0112, .006), (.10, -.0010, .0117, .005), (.54, .0030, .0120, .006), (.54, -.0010, .0123, .009), (1.05, .0030, .0112, .006), (1.05, -.0010, .0117, .006))]
    c.info.update(wheel=wh.o.tolist(), tilt=tilt); c.info.setdefault('moves', {}).update(StalkTurn=dict(at=wh([.042, .012, -.094]).tolist(), axis=wh.z.tolist()), StalkWipe=dict(at=wh([-.042, .012, -.094]).tolist(), axis=wh.z.tolist()))

# ---------------------------------------------------------------- 4. between the seats and at the feet
def down(c, x, z, y0=.10): t, h = c.sh.hit(A((x, y0, z)), A((0., -1., 0.)), 1.); return y0-float(t[0])
LEV = A(-.0300, -.1720, -.1300)
def console(c):
    add = c.add; G = Fr.look((LEV[0], -.1590, LEV[2]), (0, 1, .10), (0, 0, -1)); print('  console top', [round(down(c, x, z), 3) for x, z in ((-.03, -.22), (.045, -.13), (-.1, -.13), (-.014, .045), (.0, .30), (.065, .0))])
    add('Hard', lathe([(.0600, -.0160), (.0615, .0020), (.0640, .0052), (.0680, .0058), (.0715, .0034), (.0735, -.0040)], 44), (30, 30, 33), G, 50)
    g = boot(circle(.0598, 30), (0, 0, .0165), .0500, folds=4, rings=10, n=30, wave=.0060, seed=4); g[0][:, 2] -= .0110; add('Leather', g, (27, 27, 30), G, 80)
    b = G([0, .001, .0350]); tip = b+A(.0010, .0930, .0060); ax = unit(tip-b); k = Fr.look(b, ax, (0, 0, -1)); add('GearLever', lathe([(.0165, .0220), (.0180, .0200), (.0182, .0060), (.0174, .0010), (.0150, -.004)], 22), (118, 119, 122), k, 50); add('GearLever', tube([k([0, 0, -.030]), k([0, 0, .030])], .0070, 8, k.y, caps=False), (100, 101, 104))
    rg = [(.0200, .0150, .0150), (.0225, .0172, .0172), (.0330, .0176, .0178), (.0440, .0184, .0188), (.0560, .0212, .0216), (.0680, .0238, .0242), (.0790, .0242, .0246), (.0880, .0222, .0226), (.0935, .0188, .0190), (.0965, .0135, .0137), (.0978, .0070, .0070)]; n = 28; R = np.array([k(np.c_[circle(a, n, 0, 0, ry=e), np.full(n, z)]) for z, a, e in rg]); g = loft(R, cap1=True); add('GearLever', g, (35, 35, 38), None, 70); gears(c, k.at(0, 0, .0978))
    for i in range(30): t = 2*pi*i/30; u = k.x*np.cos(t)+k.y*np.sin(t); q = Fr.look(k([0, 0, .0885])+u*.0234, u*.72+k.z*.69, k.z).turn('z', 20 if i % 2 else -20); add('GearLever', bar(.0011, .0062, .0006, faces='F'), (17, 17, 19), q)
    f = Fr.look((-.0140, down(c, -.014, .045)+.0010, .0450), (0, 1, .02), (0, 0, -1)); add('Hard', plate(rect(.0840, .1080, .007, 3), .006, .0020), (39, 40, 43), f.at(0, 0, .0036)); add('Hard', plate(rect(.0340, .0100, .004, 2), .003, .0012), (30, 31, 34), f.at(0, .0400, .0070))
    a, b = A(.0660, -.1950, .1300), A(.0620, -.0950, -.1950); n0 = len(c.L); d = unit(b-a); s = unit(np.cross(d, (0, 1, 0))); q = lambda t: a+(b-a)*t; sw_ = lambda T_, W, col, part: add(part, sweep([q(t) for t in T_], poly([(-1, -1.05), (1, -1.05), (.86, 1.05), (-.86, 1.05)], .55, 3), (0, 1, 0), scale=np.array(W)), col, None, 50)      # the long hand brake: plastic sleeve, leather grip, button
    sw_((-.06, .10, .40, .52, .535), [(.0190, .0210), (.0182, .0200), (.0166, .0180), (.0160, .0172), (.0140, .0150)], (36, 36, 39), 'Hard'); sw_((.530, .545, .70, .88, .945, .955), [(.0130, .0140), (.0148, .0160), (.0150, .0164), (.0152, .0166), (.0146, .0158), (.0110, .0120)], (34, 34, 37), 'Leather'); add('Hard', sweep([q(t) for t in (.950, .990, 1.)], circle(1, 12), (0, 1, 0), scale=np.array([(.0072,)*2, (.0072,)*2, (.0052,)*2])), (20, 20, 22))
    [l.update(part='Handbrake') for l in c.L[n0:]]; c.info.setdefault('moves', {}).update(Handbrake=dict(at=a.tolist(), axis=[1, 0, 0], deg=16), Lever=dict(at=LEV.tolist(), axis=[1, 0, 0]))
GEARS = {'1': [[(-.7, .5), (0, 1), (0, -1)]], '2': [[(-1, .5), (-.5, 1), (.5, 1), (1, .5), (.8, 0), (-1, -1), (1, -1)]], '3': [[(-1, 1), (1, 1), (0, .2), (.7, .1), (1, -.4), (.5, -1), (-.5, -1), (-1, -.7)]], '4': [[(.45, -1), (.45, 1), (-1, -.45), (1, -.45)]],
         '5': [[(1, 1), (-.7, 1), (-.85, .1), (.4, .2), (1, -.3), (.5, -1), (-.5, -1), (-1, -.7)]], '6': [[(.6, 1), (-.5, .5), (-1, -.3), (-.5, -1), (.5, -1), (1, -.4), (.5, .1), (-.8, .05)]], 'R': [[(-1, -1), (-1, 1), (.5, 1), (1, .5), (.5, 0), (-1, 0)], [(.1, 0), (1, -1)]]}
def gears(c, f):
    """The gear picture on the knob as thin dark lines that lie on the shape added last and move with it. Units of .67 mm."""
    L = [np.array(q, float)*(1.75, 3.5)+(x, y) for t, x, y in (('1', -10.4, 14.4), ('3', -3.6, 14.4), ('5', 3.2, 14.4), ('2', -10.4, -7.6), ('4', -3.6, -7.6), ('6', 3.2, -7.6), ('R', 10.4, -7.6)) for q in GEARS[t]]
    L += [np.array(q, float) for q in ([(-10.4, 8.6), (-10.4, -1.6)], [(-3.6, 8.6), (-3.6, -1.6)], [(3.2, 8.6), (3.2, -1.6)], [(-10.4, 3.5), (-3.6, 3.5), (3.2, 3.5), (10.4, 3.5), (10.4, -1.6)])]; T = Tree(c.L[-1]['p']*[c.side, 1, 1]); V, F = [], []
    for q in L:
        d = unit(np.diff(q, axis=0)); e = np.stack([-d[:, 1], d[:, 0]], 1); m = np.r_[e[:1], e[:-1]+e[1:], e[-1:]]; m = unit(m); m = m/np.maximum((m*np.r_[e[:1], e]).sum(1), .55)[:, None]*.52
        p = f(np.c_[np.stack([q-m, q+m], 1).reshape(-1, 2)*.00067, np.full(2*len(q), .02)]); t, h = T.hit(p, np.tile(-f.z, (len(p), 1)), .06); t = np.where(h >= 0, t, np.median(t[h >= 0])); n = len(V); V += list(p-f.z*(t-.0013)[:, None])
        for i in range(len(q)-1): a = n+2*i; F += [(a, a+2, a+3), (a, a+3, a+1)]
    c.add('GearLever', facing((np.array(V), np.array(F)), f.z), (88, 89, 93), None, keep=True)
def pedals(c):
    P = lambda x, y, z, up, yaw=0: Fr.look((x, y, z), (yaw, np.sin(rad(up)), np.cos(rad(up)))); RU = (30, 31, 33)
    pedal(c, 'Pedal_Gas', P(.5650, -.2950, -.6850, 32), .0520, .1500, 7, (.5650, -.12, -.735), RU); pedal(c, 'Pedal_Brake', P(.4380, -.3100, -.6550, 30), .0720, .0600, 3, (.4380, -.12, -.715), RU, False); pedal(c, 'Pedal_Clutch', P(.3220, -.3100, -.6550, 30), .0660, .0600, 3, (.3220, -.12, -.715), RU, False)
    f = P(.2200, -.2900, -.7000, 34); c.add('Hard', plate(rect(.0640, .1700, .010, 3), .014, .003), RU, f, 50); c.add('Hard', bar(.0540, .0080, .004, .0010), (24, 24, 26), [f.at(0, y, .0040) for y in np.linspace(-.066, .066, 7)])

# ---------------------------------------------------------------- 5. seats
CAP, SEATB = (47, 50, 56), (43, 45, 49)
def section(wi, hw, cd, b, r, back, gr=1., puff=0., rear=-.050):
    """One slice across a seat, middle to the outside: (x, depth). wi = half the plain middle, hw = half the width, b = how far the thick side stands up, r = how round it is, gr = is there a sewn groove at the middle's edge."""
    xc = hw-r; L = xc-wi
    return [(0, cd+puff), (.74*wi, cd+puff*.76), (wi-.0060, cd+.0012), (wi, cd-.0090*gr), (wi+.0065, cd+.0030*gr), (wi+L*.34, cd+b*.30+.0050*gr), (wi+L*.68, cd+b*.78+.003*gr), (xc, cd+b),
            (xc+r*.50, cd+b-r*.14), (xc+r*.84, cd+b-r*.50), (hw, cd+b-r*1.25), (hw-.006, back), (hw-.030, rear)]
def both(S): S = A(*S); return np.r_[S[:0:-1]*[-1, 1], S]
def thread(P, j, rows, D): md = P.shape[1]//2; Q, N = edge_line(P, j, j+(1 if j > md else -1), rows=rows); return Q+N*np.sign((N*D).sum(1))[:, None]*.0046
def frontseat(c, x0, out):
    """The high seat: plain grey-blue wings, the lined cloth in the middle with three low cross seams, and the plain shoulder-shaped head cap that sits over the back like a helmet. out = which side the door is."""
    n0_ = len(c.L); add = c.add; rk = 19.; k = Fr(A(x0, -.2650, .3150), (-1, 0, 0), (0, np.cos(rad(rk)), np.sin(rad(rk))))
    hw = curve([0, .06, .13, .20, .27, .33, .40, .47, .530, .575, .5820, .600, .650, .700, .740, .770, .790, .800], [.206, .226, .236, .238, .232, .221, .205, .189, .173, .158, .188, .192, .194, .186, .170, .146, .116, .088]); wm = curve([0, .10, .25, .40, .50, .56, .575, .59, .70, .80], [.146, .152, .149, .132, .108, .087, .070, .080, .064, .020]); bol = curve([0, .06, .15, .26, .36, .46, .54, .575, .585, .64, .72, .80], [.020, .058, .080, .076, .060, .044, .030, .020, .034, .026, .010, 0])
    cd = curve([0, .10, .25, .45, .574, .586, .64, .72, .760, .788, .800], [.066, .068, .072, .066, .054, .070, .074, .070, .060, .040, .016]); rr = curve([0, .3, .5, .575, .585, .70, .80], [.034, .034, .030, .028, .036, .034, .018]); bk = curve([0, .15, .35, .60, .74, .80], [-.030, -.028, -.022, -.018, -.010, .000]); seams = (.205, .280, .360); top_ = .576
    hs = np.unique(np.round(np.r_[0, .045, .090, .140, [q for s in seams for q in (s-.011, s, s+.011)], .410, .460, .510, .555, top_, .5800, .5845, .592, .612, .645, .680, .715, .745, .768, .784, .795, .800], 4))
    def row(h):
        g = 1. if h <= top_ else 0.; d = min([abs(h-s) for s in seams]); pf = .0060*(1-np.exp(-(d/.016)**2))*g-(.0090 if d < 1e-4 else 0)-(.016 if h == .58 else 0); hw_ = float(hw(h)); r = min(float(rr(h)), hw_*.45); w = min(float(wm(h)), hw_-r-.012)
        return both(section(w, hw_, float(cd(h)), float(bol(h)), r, float(bk(h)), g, pf, float(bk(h))-.018))
    R = np.array([row(h) for h in hs]); fold = np.zeros(R.shape[:2]); n = R.shape[1]; md = n//2; j = np.abs(np.arange(n)-md)
    for h0, a_ in (): fold += a_*np.exp(-((hs[:, None]-h0)/.012)**2)*np.sin(np.clip((j-3.5)/6.5, 0, 1)*pi)   # the cloth gathers a little where the wing bends
    R[..., 1] -= fold; P = k(np.stack([R[..., 0], np.repeat(hs[:, None], n, 1), R[..., 1]], -1)); T = np.ones((len(hs)-1, n-1), int); jj = np.minimum(np.abs(np.arange(n-1)-md), np.abs(np.arange(1, n)-md)); hm = (hs[:-1]+hs[1:])/2
    T[:] = 0; T[(hm[:, None] < top_) & (jj[None] < 3)] = 1; T[(hm > top_) & (hm < .5822)] = 4; T[hm > .5822] = 2; T[:, jj >= 11] = 3
    quilt(c, P, T, A(0, 0, -1), {0: ('Suede', WING), 1: ('', None), 2: ('Suede', CAP), 3: ('Suede', SEATB), 4: ('Suede', (20, 20, 23))})
    ok = np.where((hs > .02) & (hs < .570))[0]; cap = np.where((hs > .59) & (hs < .786))[0]
    for s in (-1, 1): c.add('Suede', tube(thread(P, md+s*8, ok, k.z+k.x*s*.5), .0011, 3, (0, 1, 0), caps=False), (50, 51, 58)); c.add('Suede', tube(thread(P, md+s*4, cap, k.z), .0014, 3, (0, 1, 0), caps=False), (28, 29, 33))
    vb = np.array([0, .10, .22, .34, .44, .53, .60, .68, .770, .800]); G = np.array([[[u*(float(hw(h))-.0300), h, float(bk(h))-.018-(.026 if abs(u) < .9 else 0)*(1-smooth(.70, .800, h))] for u in (-1, -.55, 0, .55, 1)] for h in vb]); add('Suede', facing(grid(k(G)), (0, 0, 1)), SEATB, None, 60); add('Suede', facing(grid(np.array([k(np.c_[R[-1][:, 0]*q, np.full(n, .800+.004*(1-q)), R[-1][:, 1]*q+.002*(1-q)]) for q in (1, .5, .02)])), (0, 1, 0)), CAP, None, 60)
    seatbase(c, x0, out)
    [l.update(tag='band') for l in c.L[n0_:] if l['part'] == 'Suede']                       # (build.py would paint cloth seen through a door gap black)
def seatbase(c, x0, out):
    """The cushion: lined cloth in the middle with three cross seams at the back, plain wings; below it the black plastic cover."""
    add = c.add; pc = 6.5; f = Fr(A(x0, -.2150, .3000), (1, 0, 0), (0, np.sin(rad(pc)), -np.cos(rad(pc)))); SE = (.075, .145, .215); vs = np.r_[0, .040, .064, .075, .086, .110, .134, .145, .156, .180, .204, .215, .226, .255, .290, .335, .375, .410, .440, .461, .476, .485, .4885]
    hw = curve([0, .06, .14, .24, .32, .39, .425, .461, .483, .4885], [.192, .212, .228, .236, .236, .231, .225, .214, .200, .190]); bol = curve([0, .04, .10, .20, .30, .38, .44, .4885], [.030, .056, .072, .070, .056, .034, .016, 0]); cd = curve([0, .10, .25, .36, .42, .455, .474, .483, .488, .4885], [.040, .046, .051, .057, .054, .043, .026, .008, -.018, -.055]); wm = curve([0, .10, .2025, .21, .4885], [.146, .156, .168, .166, .114])
    def row(i, v):
        g = 1.; d = min(abs(v-s) for s in SE); hw_ = float(hw(v)); r = min(.040, hw_*.42); w = min(float(wm(v)), hw_-r-.014); c0 = float(cd(v)); lo = min(-.062, c0-.03)
        return both(section(w, hw_, c0, float(bol(v)), r if i < len(vs)-3 else .020, lo, g, (.0060*(1-np.exp(-(d/.016)**2)))-(.0100 if d < 1e-4 else 0), lo-.022))
    R = np.array([row(i, v) for i, v in enumerate(vs)]); n = R.shape[1]; md = n//2; j = np.abs(np.arange(n)-md); fold = np.zeros(R.shape[:2])
    for h0, a_ in (): fold += a_*np.exp(-((vs[:, None]-h0)/.014)**2)*np.sin(np.clip((j-3.5)/6.5, 0, 1)*pi)
    R[..., 1] -= fold; P = f(np.stack([R[..., 0], np.repeat(vs[:, None], n, 1), R[..., 1]], -1)); T = np.ones((len(vs)-1, n-1), int); jj = np.minimum(np.abs(np.arange(n-1)-md), np.abs(np.arange(1, n)-md)); hm = (vs[:-1]+vs[1:])/2; T[:] = 0; T[:, jj < 3] = 1; T[:, jj >= 11] = 3
    quilt(c, P, T, A(0, 1, 0), {0: ('Suede', WING), 1: ('', None), 3: ('Suede', SEATB)}); ok = np.arange(1, len(vs)-5)
    for s in (-1, 1): c.add('Suede', tube(thread(P, md+s*8, ok, f.z+f.x*s*.5), .0011, 3, (0, 1, 0), caps=False), (50, 51, 58))
    # plastic round the hinge: a swept cover with a pocket and the round knob outside, a small one inside
    for s in (out, -out):
        X = x0+s*(.2620 if s == out else .2560); o = poly([(.355, -.395), (.360, -.150), (.325, -.105), (.280, -.105), (.232, -.170), (.165, -.232), (.060, -.262), (-.040, -.282), (-.095, -.330), (-.085, -.385)], [.03, .05, .04, .05, .06, .08, .06, .05, .04, .03], 4) if s == out else poly([(.345, -.395), (.345, -.190), (.300, -.165), (.250, -.200), (.165, -.268), (-.060, -.310), (-.080, -.385)], .04, 3)
        o = np.c_[o[:, 0]+.012, np.where(o[:, 1] > -.36, o[:, 1]+.075, o[:, 1])]; q = o*[-s, 1]; q = q if Polygon(q).exterior.is_ccw else q[::-1]; h = Fr((X, 0, 0), (0, 0, -s), (0, 1, 0)); hl = poly([(.235, -.205), (.292, -.205), (.292, -.252), (.198, -.262), (.196, -.244)], .008, 3)*[-s, 1]+[-s*.012, .075]; hl = hl if Polygon(hl).exterior.is_ccw else hl[::-1]
        add('Hard', plate(q, .040, .0100, [(hl, .012, .0030)] if s == out else (), seg=2 if s == out else 1), (40, 41, 45), h, 60)
        if s == out: add('Hard', disc(hl, -.0110), (22, 22, 24), h); add('Hard', plate(poly([(-.018, -.010), (.018, -.010), (.014, .010), (-.014, .010)], .004, 2), .008, .0025), (52, 53, 57), h.at(-s*.262, -.1630, .0010)); e = h.at(-s*.1100, -.2900, .0010); add('Hard', lathe([(0, .0200), (.0210, .0195), (.0320, .0155), (.0350, .0070), (.0355, 0)], 24), (44, 45, 49), e, 50); add('Hard', lathe([(.0365, .0010), (.0440, .0050), (.0480, 0)], 24), (40, 41, 45), e, 50)
    for s in (-1, 1): add('Hard', bar(.034, .52, .040, faces='FLRUD'), (22, 22, 24), Fr(A(x0+s*.17, -.352, .090), (1, 0, 0), (0, 0, -1)))
    add('Hard', facing(grid(np.array([[[x0+x, y, z] for x in (-.215, .215)] for y, z in ((-.255, -.1500), (-.372, -.1350), (-.385, -.08))])), (0, 0, -1)), (24, 24, 26))
    q = A(x0-out*.2700, -.1350, .1850); f3 = Fr(q, (0, .22, -1), (0, 1, 0)) if out < 0 else Fr(q, (0, -.22, 1), (0, 1, 0)); add('Hard', rbox(.028, .110, .019, .005), (20, 20, 22), f3); add('Detail', dye(c, rbox(.0215, .018, .0130, .003), 'buckle'), fr=f3.at(0, .0620, 0))

# ---------------------------------------------------------------- 6. the rear bench
def rear(c):
    """Black leather: a high back in two storeys with a middle panel, two hollows and a raised middle to sit on."""
    add = c.add; hw = .520; X = np.r_[0, .050, .0740, .0800, .0860, .130, .200, .280, .350, .405, .4240, .4300, .4360, .470, .500, hw]; X = np.r_[-X[:0:-1], X]; ax = np.abs(X); gro = np.isin(np.round(ax, 4), (.08, .43)); lea = (34, 34, 37)
    H = np.array([0, .040, .090, .130, .160, .1740, .1800, .1860, .200, .230, .280, .330, .370, .395, .410, .4160]); rk = 22.; base = A(0, -.1000, .8900); up_ = A(0, np.cos(rad(rk)), np.sin(rad(rk))); fw = A(0, np.sin(rad(rk)), -np.cos(rad(rk))); P = np.zeros((len(H), len(X), 3)); Q_ = lambda h: np.interp(h, [0, .06, .130, .160, .174, .180, .186, .20, .24, .34, .395, .41, .416], [.050, .060, .064, .058, .040, .024, .030, .042, .050, .046, .034, .018, .000])
    for i, h in enumerate(H): low = h < .18; e = np.interp(ax, [0, .43, .47, .50, hw], [0, 0, .010 if low else -.004, -.004 if low else -.022, -.045 if low else -.060]); d = Q_(h)+e*min(1, Q_(h)/.03)-.0050*gro-(.006*np.exp(-((ax-.25)/.12)**2) if low else -.004*np.exp(-((ax-.25)/.12)**2)); P[i] = base+up_*h+fw*d[:, None]; P[i, :, 0] = X*(1-.05*smooth(.25, .42, h))
    g = facing(grid(P), (0, .3, -1)); add('Leather', g, tone(g[0], lea, .10, .10, 5), None, 62); t = P[-1]; add('Leather', facing(grid(np.array([t, t+A(0, .002, .030), t+A(0, -.040, .045), t+A(0, -.30, .050)])), (0, 1, .4)), (30, 30, 33), None, 50)
    for s in (-1, 1): e = P[:, 0 if s < 0 else -1]; add('Leather', facing(grid(np.array([e, e+A(0, -.03, .10)])), (s, 0, 0)), (28, 28, 31), None, 50)
    Z = np.array([.930, .870, .800, .730, .670, .630, .600, .582, .562, .560]); Y = np.array([-.110, -.112, -.112, -.106, -.098, -.094, -.098, -.110, -.140, -.230]); xc = np.r_[0, .040, .0660, .0720, .0780, .110, .150, .200, .260, .320, .370, .4140, .4200, .4260, .455, .490, .515]; xc = np.r_[-xc[:0:-1], xc]; a = np.abs(xc); gr = np.isin(np.round(a, 4), (.072, .42)); P = np.zeros((len(Z), len(xc), 3))
    for i, (z, y) in enumerate(zip(Z, Y)): k = np.interp(z, [.572, .60, .66, .93], [.2, .8, 1., 1.]); P[i] = np.stack([xc, y+k*(np.interp(a, [0, .066, .11, .17, .26, .35, .42, .455, .49, .515], [.050, .046, .026, -.004, -.018, -.008, .014, .020, .014, -.012]))-.0045*gr*(z > .58), np.full(len(xc), z)+.020*smooth(.40, .515, a)*(z < .7)-.012*np.exp(-(a/.08)**2)*(z < .62)], 1)
    g = facing(grid(P), (0, 1, -.3)); add('Leather', g, tone(g[0], lea, .10, .10, 8), None, 62)
    for s in (-1, 1): e = P[:, 0 if s < 0 else -1]; add('Leather', facing(grid(np.array([e, e*[1, 0, 1]+A(0, -.24, 0)])), (s, 0, 0)), (28, 28, 31), None, 50)
    for s in (-1, 1):
        q = [base*[0, 1, 1]+A(s*x, 0, 0)+up_*h+fw*d for x, h, d in ((.420, .435, .000), (.418, .412, .034), (.405, .34, .058), (.375, .20, .066), (.320, .10, .076), (.250, .045, .088), (.130, .030, .125))]; belt(c, q, nrm=(1, 0, 0), col=(52, 53, 57)); belt(c, [(s*.500, -.080, .800), (s*.44, -.086, .795), (s*.34, -.108, .790), (s*.24, -.098, .785), (s*.140, -.058, .780)], nrm=(0, 0, 1), col=(52, 53, 57))
        f = Fr.look((s*.0950, -.0420, .7750), (s*.2, 1, -.1), (s*1, 0, -.2)); add('Hard', rbox(.030, .070, .022, .005), (20, 20, 22), f.at(0, 0, .0080)); add('Detail', dye(c, rbox(.022, .016, .0140, .003), 'buckle'), fr=f.at(0, .0350 if s > 0 else -.0350, .0110))

    for s in (-1, 1): add('Leather', facing(grid(np.array([[[s*x, y, z] for x, y in ((.480, -.150), (.520, -.128), (.600, -.124), (.735, -.120))] for z in (.575, .70, .84, .99)])), (0, 1, 0)), (30, 30, 33), None, 50)      # it runs on to the side cards
    add('Carpet', facing(grid(np.array([[[x, y, z] for x in (-.735, -.40, 0, .40, .735)] for y, z in ((-.226, .5800), (-.236, .5480), (-.402, .5420), (-.4120, .5280), (-.4140, .40), (-.4140, .30))])), (0, 1, -1)), CARP, None, 50)

# ---------------------------------------------------------------- 7. roof, belts, the backs
def backs(c, car, names):
    """The body's own black backs, cut by build.py's rule and then thinned: they came with six times the triangles they need."""
    import types; got = []; cut = getattr(_B, 'cover', None) or __import__('build').cover; cut(types.SimpleNamespace(info=c.info, taken=c.taken, raw=lambda part, p, col, tag='', n=None: got.append(p)), car)
    kept = np.concatenate([l['p'] for l in c.L if l['tag'] == 'old' and '.' not in l['part']]); T = Tree(kept); nk = unit(np.cross(kept[:, 1]-kept[:, 0], kept[:, 2]-kept[:, 0]))
    NEW = Tree(np.concatenate([l['p'] for l in c.L]))
    for k, p in zip(names, got):
        pil = lambda q: (np.abs(q.mean(1)[:, 0]) > .47) & (q.mean(1)[:, 1] > .255) & (q.mean(1)[:, 2] > -.72) & (q.mean(1)[:, 2] < .10); q = car.P[k][pil(car.P[k])]; p = p[~pil(p)]
        if len(q): V_, F_, _ = thin(q, .0040, 1e-3); c.raw('Hard', V_[F_], (12, 12, 14), tag='band')      # the outside of the windscreen pillars stays closed: their paint has thin cracks there
        if len(p):                                                                           # a back that lies right behind a piece that stays, and looks the same way, shows through it in patches
            n = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); hid = np.ones(len(p), bool)
            for w in ((.34, .33, .33), (.9, .05, .05), (.05, .9, .05), (.05, .05, .9)): o = np.einsum('j,njc->nc', np.array(w), p); t, h = T.hit(o-n*.0010, n, .0060); hid &= (h >= 0) & ((nk[h]*n).sum(1) > .5)
            p = p[~hid]
        V_, F_, _ = thin(p, .0080, 3e-3); p = V_[F_]; q = p.mean(1); p = p[~((np.abs(p[..., 0]).max(1) < .69) & (q[:, 1] < .15) & (np.abs(q[:, 2]) < .80))];                 # (what still stands in the room between the carpets goes)
        s = p.mean(1); room = (np.abs(s[:, 0]) < .72) & (np.abs(s[:, 2]+.05) < .75) & (s[:, 1] < .30); vis = np.zeros(len(p), bool)
        for e in A((.343, .455, .31), (-.343, .455, .31), (0, .46, -.10), (0, .1, .1), (.3, .4, .86), (-.3, .4, .86)): d = s-e; L_ = np.linalg.norm(d, axis=1); t, h = NEW.hit(np.repeat(e[None], len(s), 0), d/L_[:, None], 9); vis |= (h < 0) | (t > L_-.001)
        p = p[~(vis & room)]; car.P[k] = p; car.N[k] = normals(p.reshape(-1, 3), np.arange(len(p)*3).reshape(-1, 3), 45).reshape(-1, 3, 3); car.UV[k] = np.zeros(p.shape[:2]+(2,))
def under(c, far=.012):
    """Old pieces that lie right behind the shape added last, all of the triangle, go: nobody sees them and they would flicker."""
    T = Tree(c.L[-1]['p']); w = np.array([[.34, .33, .33], [.96, .02, .02], [.02, .96, .02], [.02, .02, .96]])
    for l in c.L[:-1]:
        if l['tag'] != 'old' or not len(l['p']): continue
        p = l['p']; n = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); hid = np.ones(len(p), bool)
        for q in w: hid &= T.hit(np.einsum('j,njc->nc', q, p), n, far)[1] >= 0
        l.update({q: l[q][~hid] for q in ('p', 'n', 'uv', 'c')})
def up(c, x, z): t, h = c.sh.hit(A((x, .30, z)), A((0., 1., 0.)), 1.); return .30+float(t[0])
def sills(c):
    """The ribbed plate one steps over."""
    u = c.sheet.uv['ribs']; Z = np.arange(-.300, .361, .110)
    for x0, x1 in ((.7480, .7820), (.7960, .8200)):
        y = np.array([[max(down(c, x, z, .0) for z in (a-.01, a, a+.01)) for x in (x0, x1)] for a in Z]); y = np.where(np.isfinite(y) & (y < -.26), y, np.median(y, 0))+.0044
        for i in range(len(Z)-1): V = np.array([[x0, y[i, 0], Z[i]], [x1, y[i, 1], Z[i]], [x1, y[i+1, 1], Z[i+1]], [x0, y[i+1, 0], Z[i+1]]]); U = np.array([[u[0], u[1]], [u[0], u[3]], [u[2], u[3]], [u[2], u[1]]]); [c.add('Detail', facing((V*[s, 1, 1], np.array([[0, 1, 2], [0, 2, 3]]), U), (0, 1, 0)), keep=True) for s in (-1, 1)]
def roof(c, car):
    """Visors, the lamp, the mirror on the glass, the black edge of the windscreen, the front belts."""
    add = c.add
    for s in (-1, 1): a, b = A(s*.300, up(c, s*.300, .090), .090), A(s*.300, up(c, s*.300, -.015), -.015); e = A(s*.200, up(c, s*.200, .03), .03)-A(s*.400, up(c, s*.400, .03), .03); y_ = unit(b-a); x_ = unit(e*s); n_ = np.cross(x_, y_); add('Suede', rbox(.350, .132, .012, .0055, 1), ROOF, Fr((a+b)/2+n_*np.sign(-n_[1])*.0110, x_, y_), 60)
    f = Fr.look((0, up(c, 0, .015)-.0050, .0150), (0, -1, -.1), (0, 0, -1)); add('Hard', plate(rect(.150, .070, .012, 3), .016, .004, seg=2), (60, 61, 64), f.at(0, 0, .0060), 50); add('Detail', plate(rect(.044, .050, .006, 2), .004, .0014), fr=[f.at(a*.040, 0, .0090) for a in (-1, 1)], sw='lamp'); add('Hard', key(.016, .009, .004, .001), (30, 30, 33), f.at(0, 0, .0085))
    G = car.P['SeeThrough_Window']; l = comps(G); print('  glass', [(G[l == i].reshape(-1, 3).min(0).round(2).tolist(), G[l == i].reshape(-1, 3).max(0).round(2).tolist(), int((l == i).sum())) for i in np.unique(l)])
    [c.glass_band(w, .030, side=.016, off=.0100, step=.07) for w in (G[l == i] for i in np.unique(l)) if np.ptp(w[..., 0]) > .9 and -1.3 < w[..., 2].mean() < 0 and w[..., 1].mean() > .1]
    p = car.P['Body_Trim_p1']; l = comps(p, 5e-4); q = [p[l == i].reshape(-1, 3) for i in np.unique(l)]; q = [v for v in q if abs(v.mean(0)-A(-.009, .448, -.15)).max() < .03 and np.ptp(v[:, 0]) > .15][0]      # the old mirror stays in the car: the new one goes round it
    f = Fr.look((0, .4480, -.1500), (.05, -.03, 1)); v = f.inv(q); print('  old mirror in the new one', v.min(0).round(3), v.max(0).round(3)); lo, hi = v.min(0), v.max(0); c.mirror(f.at(*((lo+hi)/2)[:2], hi[2]+.0030), w=max(.232, hi[0]-lo[0]+.022), h=max(.060, min(.070, hi[1]-lo[1]+.014)), d=.050, stem=(0, .4950, -.2050), part='Detail')
    for s in (-1, 1): belt(c, [(s*.585, .350, .600), (s*.612, .240, .560), (s*.640, .040, .520), (s*.655, -.200, .480), (s*.660, -.330, .470)], nrm=(.15*s, 0, 1), col=(52, 53, 57)); add('Hard', rbox(.022, .062, .046, .006), (30, 30, 32), Fr((s*.590, .362, .610)))

# ---------------------------------------------------------------- 8. doors: the card is the old skin; switches, handle, seams, screws on top
def door(c, s):
    """s = 1 the driver's (four windows, lock), s = -1 the other side (one window). c.m mirrors it."""
    c.m = s; D = 'Door_R' if s*c.side > 0 else 'Door_L'; det = D+'.Detail'; T = Tree(np.concatenate([l['p'] for l in c.L if l['part'].startswith(D)])*[s*c.side, 1, 1]); out = A(-1., 0, 0)
    def X(z, y, n=False): O = np.array([[.45, float(y), float(z)]]); t, h = T.hit(O, -out[None], .5); q = T.T[h[0]]; m = unit(np.cross(q[1]-q[0], q[2]-q[0])); m = m if m[0] < 0 else -m; return (A(.45+float(t[0]), y, z), m) if n else .45+float(t[0])
    n = (-.64, .63, .45); f = Fr.look((.6740, -.0560, -.2450), n, (0, .58, -.81)); nm, w, L, W_, H_ = ('win4', .0600, .0560, 60, 56) if s > 0 else ('win1', .0260, .0460, 26, 46); p, m = X(-.245, -.056, True); f = Fr.look(p+m*.0052, m, (0, .58, -.81)); u = c.sheet.uv[nm]; print('  switch panel', s, p.round(3), m.round(2))
    c.add(det, plate(rect(w, L, .003, 2), .005, .0010, uvbox=(-w/2, -L/2, w/2, L/2, *u)), fr=f, keep=True)
    for x, y, a, b in ([(4, 3, 14, 13), (26, 1.5, 17, 20), (8, 26, 21, 26), (32, 26, 21, 26)] if s > 0 else [(4, 6, 18, 34)]): q = (u[0]+x/W_*(u[2]-u[0]), u[3]-(y+b)/H_*(u[3]-u[1]), u[0]+(x+a)/W_*(u[2]-u[0]), u[3]-y/H_*(u[3]-u[1])); kx, ky = w/W_, L/H_; g = key(a*kx, b*ky, .005, .0014, q); V = g[0].copy(); V[:, 2] += np.where(V[:, 2] > -.004, -V[:, 1]/(b*ky)*.0026, 0); c.add(det, shift((V, g[1], g[2]), (x+a/2)*kx-w/2, L/2-(y+b/2)*ky, .0044), fr=f, keep=True)
    p, m = X(-.080, -.120, True); print('  handle', p.round(3), m.round(2)); f = Fr.look((p[0]-.0078, -.1200, -.0800), out, (0, 1, 0)); bezel(c, D+'.Hard', f, rect(.0980, .0560, .012, 4), .0090, .0040, .0140, (36, 36, 39), (15, 15, 17), .004)
    P_ = np.array([f(q_) for q_ in ((-.040, -.008, -.0075), (-.024, -.008, -.0010), (.006, -.008, .0015), (.034, -.008, .0005), (.0400, -.008, -.0040))]); c.add(D+'.Hard', sweep(P_, rect(.0080, .0240, .0030, 2), (0, 1, 0)), (44, 45, 48), None, 50); c.add(D+'.Hard', key(.0180, .0150, .010, .002), (38, 38, 41), f.at(-.0240*1, .0150, -.0030)); c.add(det, bar(.0080, .0070, .0004, faces='F'), fr=f.at(-.0240, .0150, -.0024), sw='red')
    for z in (-.42, -.24, -.02, .22, .42): p, m = X(z, -.285, True); c.add(D+'.Hard', lathe([(0, .0016), (.0030, .0018), (.0050, .0024), (.0062, .0004)], 12), (22, 22, 24), Fr.look(p+m*.0024, m))
    c.m = 1

# ---------------------------------------------------------------- all of it
def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); skins(c, car); sills(c); stack(c); pside(c); dials(c); drivers(c); wheel(c); console(c); pedals(c); frontseat(c, .385, 1); frontseat(c, -.385, -1); rear(c); door(c, 1); door(c, -1); c.taken = {k: np.zeros(len(car.P[k]), bool) for k in OLD if k in car.P}; roof(c, car)
    eye = [CX, .455, .310]
    c.info.update(cover=['Body_JambCover']+['Body_JambCover%d' % i for i in range(2, 7)], merge={'Carpet': 'Suede', **{'Door_%s.%s' % (a, b): 'Door_%s.Leather' % a for a in 'RL' for b in ('Hard', 'Suede', 'Carpet')}}, eye=eye, old_wheel=(-CX, .1500, -.1400), ref=['SeeThrough_Window', 'Body_Base', 'Body_Grille2', 'Body_Trim_p1', 'Body_Trim_p2'], old=OLD+['SteeringWheel_t17'],
        views=dict(eye=dict(eye=eye, down=15, fov=62), pov=dict(eye=[CX, .460, .350], down=10, fov=76), console=dict(eye=[.26, .40, .36], at=[.0, -.12, -.10], fov=52), dash=dict(eye=[-.05, .46, .42], at=[.02, .06, -.30], fov=78), stack=dict(eye=[.14, .24, .15], at=[.02, .02, -.33], fov=52), wheel=dict(eye=[.20, .36, .25], at=[.34, .13, -.22], fov=54), dials=dict(eye=[CX, .33, .02], at=[CX, .165, -.40], fov=52), passenger=dict(eye=[-.30, .42, .30], at=[-.36, .06, -.42], fov=66),
            doorR=dict(eye=[-.10, .22, .02], at=[.72, -.04, .02], fov=76), doorL=dict(eye=[.10, .22, .02], at=[-.72, -.04, .02], fov=76), seats=dict(eye=[0, .46, -.22], at=[0, .0, .60], fov=84), rear=dict(eye=[-.16, .44, .42], at=[.06, .02, 1.00], fov=80), feet=dict(eye=[.36, -.04, -.32], at=[.41, -.32, -.72], fov=80), roof=dict(eye=[.10, .05, .55], at=[0, .54, -.05], fov=80), top=dict(eye=[0, 2.4, .25], at=[0, 0, .25], fov=50, hide=['Paint', 'Trim', 'Suede.old', 'Headliner']),
            inR=dict(eye=[1.22, .52, -.20], at=[.20, .02, .22], fov=58, hide=['DR', 'Door_R']), inL=dict(eye=[-1.18, .52, -.20], at=[-.20, .02, .22], fov=58, hide=['DL', 'Door_L']), outR=dict(eye=[2.6, .7, -.4], at=[0, .15, .1], fov=40), outF=dict(eye=[1.0, 1.15, -2.6], at=[0, .2, -.1], fov=40)))
    backs(c, car, c.info['cover'])
    for k in list(car.P):
        b = k.split('__')[-1]
        if b in ('Body_Base', 'Body_Grille2'):
            for q in (car.P, car.N, car.UV): q[k.replace('Body_', 'Body_Trim')] = q.pop(k)
    return c
