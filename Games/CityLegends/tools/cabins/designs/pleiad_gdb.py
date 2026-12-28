"""Pleiad GDB (the 2006-07 rally saloon, third face, home market, 6-speed manual, blue suede), driver on the right.
Studied 27 Dec 2026 from photos of the real car (links in the vault note "inside pleiad_gdb"). All numbers in metres."""
import sys
from kit import *
from car import comps
from scipy.interpolate import griddata
ID = 'pleiad_gdb'
DASH, LOW, DARK, HOLE = (46, 46, 49), (40, 40, 43), (25, 25, 27), (11, 11, 12)
BLACK, SKIRT, LINER, POST = (31, 31, 34), (27, 27, 29), (182, 180, 179), (178, 176, 175)
NAVY, MAT, VINYL, STITCH, GREY = (15, 32, 64), (22, 22, 24), (36, 36, 39), (176, 26, 32), (92, 92, 97)
RED, BLUE, PERF = (255, 52, 40), (32, 77, 138), (34, 84, 152)
_B = sys.modules.get('__main__')                                                            # moving pieces the kit has no kind for yet: they borrow a material
for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items():
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])

# ---------------------------------------------------------------- the one picture (no maker's marks, no codes, no long numbers)
def noise(p, a, seed=4, lo=0., grain=3):
    """A little life in an even colour: fine grain a, wide clouds lo."""
    g = np.random.default_rng(seed); W, H = p.I[0].size; q = np.asarray(p.I[0]).astype(float)
    big = lambda n: np.asarray(Image.fromarray(g.normal(0, 1, (max(2, H//n), max(2, W//n))).astype(np.float32)).resize((W, H), Image.BICUBIC))
    q = q*(1+a*big(grain)+lo*big(70))[..., None]; p.I[0] = Image.fromarray(np.clip(q, 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
def pictures(s):
    def perf(p):                                                                         # suede with rows of tiny holes
        p.box(0, 0, p.w, p.h, PERF); noise(p, .035, 5, .03, 6)
        for j, y in enumerate(np.arange(2, p.h, 6.2)):
            for x in np.arange(2+(j % 2)*3.6, p.w, 7.2): p.dot(x, y, .95, (17, 36, 74))
    s.put('perf', 450, 460, perf, .92, r=.93)
    s.put('blue', 860, 230, lambda p: (p.box(0, 0, p.w, p.h, BLUE), noise(p, .05, 6, .03, 6)), .46, r=.95)
    def rev(p):                                                                          # middle: revs, 0 at the lower left
        x = y = 48; p.box(0, 0, 96, 96, (8, 8, 9), .6); dial(p, x, y, 45, -126, 126, 9, 5, list(range(10)), RED, 8.2, None, .73, .55)
        for k in np.arange(8, 9.01, .1): a = np.radians(-126+28*k); d = np.array([np.sin(a), -np.cos(a)]); p.line([d*45+48, d*38.5+48], .8, RED)
        p.arc(x, y, 45, 98, 126, .7, RED); p.text(x, y-20, 'x1000r/min', 3.1, RED, 'din'); p.dot(x, y-12.5, 1.7, (40, 40, 43)); p.ring(x, y-12.5, 1.7, .3, (70, 70, 74))
    s.put('rev', 96, 96, rev, 2.6)
    def spd(p):
        x = y = 41; p.box(0, 0, 82, 82, (8, 8, 9), .6); dial(p, x, y, 38.5, -125, 125, 13, 4, [20*i for i in range(14)], RED, 4.7, None, .75, .5); p.text(x, y-13, 'km/h', 3.2, RED, 'din')
        p.box(33, 57, 57, 71, (30, 8, 7), .2, rad=1); seg7(p, 42, 58.8, '31.8', 4.2, RED, .16); seg7(p, 38.6, 65.2, '4827', 4.2, RED, .16)
    s.put('spd', 82, 82, spd, 2.6)
    def fue(p):
        p.box(0, 0, 82, 82, (8, 8, 9), .6); p.text(31, 15, 'DIFF', 3.4, RED, 'narrow'); p.box(37.5, 12.4, 50, 17.6, (214, 40, 32), .4, rad=.8); p.text(43.7, 15, 'AUTO', 3.2, (20, 6, 5), 'narrow')
        for i in range(6): p.frame(39.4, 22+i*6, 42.6, 25.4+i*6, .4, (52, 20, 18))
        for hx, a, b, t0, t1, ic, s_ in ((25.5, -134, -46, 'E', 'F', 'pump', -1), (56.5, 127, 53, 'C', 'H', 'temp', 1)):
            p.arc(hx, 42, 17.5, min(a, b), max(a, b), .55, RED)
            for i, q in enumerate(np.linspace(a, b, 5)): k = np.radians(q); d = np.array([np.sin(k), -np.cos(k)]); p.line([d*17.5+[hx, 42], d*(14.2 if i % 2 == 0 else 15.6)+[hx, 42]], .9 if i % 2 == 0 else .5, RED)
            for t, q in ((t0, a), (t1, b)): k = np.radians(q); p.text(hx+np.sin(k)*10.8, 42-np.cos(k)*11.6, t, 4.6, RED, 'din')
            icon(p, ic, hx+s_*11.4, 42, 4.2, RED)
        p.box(28, 62, 54, 73.5, (120, 24, 18), .25, rad=1); p.text(41, 64.7, 'OUT TEMP', 2.5, (255, 150, 126), 'narrow'); seg7(p, 37, 67.3, '24', 4.8, (255, 150, 126), .17); p.text(47.5, 69.6, 'C', 4, (255, 150, 126), 'din')
    s.put('fue', 82, 82, fue, 2.6)
    s.put('gun', 60, 60, lambda p: noise(p, .02, 8, .02), 1., col=(76, 78, 81), r=.40, m=.35); s.put('sil', 60, 60, lambda p: noise(p, .02, 9, .02), 1., col=(116, 118, 121), r=.38, m=.45); s.put('alu', 40, 40, lambda p: noise(p, .03, 10, .0), 1., col=(176, 178, 182), r=.36, m=.6)
    def radio(p):                                                                        # the factory double-height unit, CD slot above a black display
        p.box(0, 0, p.w, p.h, (68, 70, 75), .42, .3); noise(p, .012); p.frame(.8, .8, p.w-.8, p.h-.8, .5, (96, 98, 103)); D = (28, 29, 32)
        p.box(34, 9, 146, 12.6, (4, 4, 5), .3, 0, rad=1.6); p.box(43, 19, 137, 55, (9, 10, 11), .1, 0, rad=1.5); p.dot(158, 11, 3.4, D, .4, 0); p.text(158, 11, 'O', 3, DIMW, 'narrow')
        for i, t in enumerate(('AM', 'FM', 'AUX')): p.box(8, 21+i*12, 30, 30+i*12, D, .45, 0, rad=1.2); p.text(19, 25.5+i*12, t, 3.6, DIMW, 'narrow')
        for i, t in enumerate(('CD', 'SCAN', 'TEXT')): p.box(150, 21+i*12, 172, 30+i*12, D, .45, 0, rad=1.2); p.text(161, 25.5+i*12, t, 3.6, DIMW, 'narrow')
        for i, t in enumerate(('TUNE', 'CAT', 'RPT', 'RDM')): p.box(46+i*22.4, 58.5, 66+i*22.4, 66, D, .45, 0, rad=1); p.text(56+i*22.4, 62.2, t, 2.9, DIMW, 'narrow')
        for i in range(6): p.box(42+i*16.2, 78, 57+i*16.2, 90, D, .45, 0, rad=1.2); p.text(49.5+i*16.2, 84, str(i+1), 4, DIMW, 'narrow')
        p.text(20, 97, 'VOL', 2.8, DIMW, 'narrow'); p.text(160, 97, 'TUNE', 2.8, DIMW, 'narrow')
    s.put('radio', 180, 102, radio, 1.75)
    def clim(k):
        def f(p):
            p.box(0, 0, 42, 42, (34, 35, 38), .45); w = (206, 208, 210)
            if k == 0: [icon(p, i, x, y, 6.4, w, .55) for i, x, y in (('face', 10, 17), ('face', 17, 9.5), ('front', 25.5, 9.5), ('front', 32, 17))]; p.text(10, 25, 'AUTO', 3, w, 'narrow'); icon(p, 'rear', 21, 20, 6.4, w, .5)
            if k == 1: icon(p, 'recirc', 21, 15, 9, w, .6); p.text(9.5, 22, 'OFF', 3, w, 'narrow'); icon(p, 'fan', 33, 22, 5.5, w); p.arc(21, 21, 16.4, 60, 150, .9, w)
            if k == 2: p.text(21, 7, '25', 4, w, 'narrow'); p.text(7.5, 28, '18', 4, w, 'narrow'); p.text(34.5, 28, '32', 4, w, 'narrow'); p.arc(21, 21, 15.6, -92, -22, .6, w); p.arc(21, 21, 15.6, 22, 92, .6, w); p.text(21, 19, 'A/C', 4.4, w, 'narrow')
            p.box(15, 27, 27, 28.6, (70, 72, 76), .4); [p.dot(17+i*4, 33.5, .75, (12, 12, 13)) for i in range(3)]
        return f
    for k in range(3): s.put('clim%d' % k, 42, 42, clim(k), 2.3)
    s.put('hazard', 27, 70, lambda p: (p.box(0, 0, 27, 70, (92, 93, 97), .45, .3, rad=2), p.dot(13.5, 40, 9.5, (74, 75, 79)), icon(p, 'hazard', 13.5, 39.6, 10, (214, 40, 30), .95)), 1.8)
    def sw(k):
        def f(p):
            p.box(0, 0, 21, 37, (21, 21, 23), .5); p.frame(.5, .5, 20.5, 36.5, .4, (42, 42, 45))
            if k == 1: p.box(3, 4, 18, 21, (30, 30, 33), .4, rad=1); [p.text(10.5, y, t, 3, LIT, 'narrow') for y, t in ((8, 'I/C'), (12.4, 'WATER'), (16.6, 'SPRAY'))]
            if k == 2: icon(p, 'beam', 10.5, 6.5, 6.5, LIT, .5); p.box(5, 12, 16, 31, (12, 12, 13), .5, rad=1); [p.box(5.6, 13+i*3, 15.4, 14.4+i*3, (40, 40, 43)) for i in range(6)]; p.text(10.5, 21.6, '0', 4, LIT, 'narrow')
            if k == 3: icon(p, 'beam', 10.5, 10, 8, LIT, .6); p.box(5, 25, 16, 26.6, (64, 40, 14), .4)
        return f
    for k in range(4): s.put('sw%d' % k, 21, 37, sw(k), 2.2)
    def heat(p): p.box(0, 0, 26, 24, (22, 22, 24), .45); p.text(5, 6, 'HI', 3, LIT, 'narrow'); p.text(5, 19, 'LO', 3, LIT, 'narrow'); p.line([(10, 18), (10, 9), (12, 6), (15, 7), (14, 13), (20, 14), (20, 18)], .7, LIT)
    s.put('heat', 26, 24, heat, 2.)
    s.put('st_wipe', 36, 11, lambda p: (p.box(0, 0, 36, 11, (24, 24, 26), .4), icon(p, 'wiper', 7, 5.5, 7, LIT, .6), p.text(22, 3.4, 'INT  LO  HI', 2.6, DIMW, 'narrow'), p.line([(14, 6.4), (31, 6.4)], .4, DIMW), p.text(22, 8.8, 'MIST', 2.3, DIMW, 'narrow')), 2.2)
    s.put('st_light', 36, 11, lambda p: (p.box(0, 0, 36, 11, (24, 24, 26), .4), icon(p, 'beam', 28, 5.5, 7, LIT, .6), p.text(11, 3.6, 'OFF', 2.8, DIMW, 'narrow'), p.line([(3, 6.4), (21, 6.4)], .4, DIMW), icon(p, 'left', 6, 8.8, 3, LIT), icon(p, 'right', 17, 8.8, 3, LIT)), 2.2)
    def win(four):
        def f(p):                                                                        # the plate on the armrest, its front end above
            p.box(0, 0, p.w, p.h, (30, 30, 33), .42); x = p.w/2
            if four:
                p.box(x-9, 6, x+9, 13, (22, 22, 24), .45, rad=2.5); p.text(x-5, 9.5, 'L', 3.4, LIT, 'narrow'); p.text(x+5, 9.5, 'R', 3.4, LIT, 'narrow')
                p.box(x-11, 17, x+11, 37, (24, 24, 26), .45, rad=5); [icon(p, k, x+a, 27+b, 3.4, LIT) for k, a, b in (('up', 0, -6.6), ('down', 0, 6.6), ('left', -7.6, 0), ('right', 7.6, 0))]
                for a, k in ((-10, 'lock'), (10, 'window')): p.box(x+a-8, 43, x+a+8, 58, (22, 22, 24), .45, rad=2); icon(p, k, x+a, 50.5, 6.5, LIT, .5)
                for j in range(2): p.box(4, 63+j*37, p.w-4, 97+j*37, (12, 12, 13), .5, rad=2); [(p.box(x+a-9.4, 66+j*37, x+a+9.4, 94+j*37, (38, 38, 41), .42, rad=2), icon(p, 'window', x+a, 73+j*37, 6, DIMW, .5)) for a in (-10.4, 10.4)]
            else: p.box(4, 6, p.w-4, 40, (12, 12, 13), .5, rad=2); p.box(x-10, 9, x+10, 37, (38, 38, 41), .42, rad=2); icon(p, 'window', x, 17, 6.4, DIMW, .5)
        return f
    s.put('win4', 50, 140, win(True), 1.7); s.put('win1', 40, 46, win(False), 1.7)
    def mesh(p):
        p.box(0, 0, p.w, p.h, (28, 28, 31), .8)
        for y in np.arange(1, p.h, 2.6): p.box(0, y, p.w, y+1.1, (12, 12, 13), .9)
    s.put('mesh', 150, 150, mesh, .9); return s.pack()

# ---------------------------------------------------------------- small helpers
def few(P, tol=.0009):
    """The points a line needs: what lies within tol of the straight way is left out."""
    if len(P) < 3: return P
    a, b = P[0], P[-1]; d = b-a; l = float(np.linalg.norm(d)); q = np.linalg.norm(np.cross(P-a, d), axis=1)/l if l > 1e-6 else np.linalg.norm(P-a, axis=1); i = int(q.argmax()); return np.r_[few(P[:i+1], tol)[:-1], few(P[i:], tol)] if q[i] > tol and 0 < i < len(P)-1 else P[[0, -1]]
def seam(c, P, part='Hard', col=(17, 17, 18), r=.0011, up=(0, 1, 0), closed=False): P = np.asarray(P, float); P = few(np.r_[P, P[:1]])[:-1] if closed else few(P); c.add(part, tube(P, r, 3, up, closed=closed, caps=False), col)   # a sewn or pressed line
def pdisc(c, name, R, n=28, k=1.):
    """A round piece of a picture, k = how much of the picture's width it takes."""
    o = circle(R, n); u = c.sheet.uv[name]; V, F = disc(o); return V, F, np.stack([(u[0]+u[2])/2+V[:, 0]/R*k*(u[2]-u[0])/2, (u[1]+u[3])/2+V[:, 1]/R*k*(u[3]-u[1])/2], 1)
def to(g, v):
    """The piece with its faces towards v (by area)."""
    P, F = g[0], g[1]; return g if (np.cross(P[F[:, 1]]-P[F[:, 0]], P[F[:, 2]]-P[F[:, 0]]).sum(0)*np.asarray(v, float)).sum() > 0 else flip(g)
def flatuv(c, name, V):
    """Any shape in the plain middle of a small picture (gun, sil, alu)."""
    u = c.sheet.uv[name]; q = np.asarray(V, float); a = np.stack([q[:, 0], q[:, 1]-q[:, 2]], 1); lo = a.min(0); s = max(np.ptp(a, axis=0).max(), 1e-6); return np.stack([u[0]+(a[:, 0]-lo[0])/s*(u[2]-u[0]), u[1]+(a[:, 1]-lo[1])/s*(u[3]-u[1])], 1)
def met(c, name, g, fr=None, crease=42, part='Detail'): c.add(part, (g[0], g[1], flatuv(c, name, g[0])), fr=fr, crease=crease)
class Wrap:
    """A line (z, y) down the middle of the car: a flat piece (x, y = minus the way along the line, z = out) bent over it."""
    def __init__(s, P, n=80):
        from scipy.interpolate import CubicSpline
        P = A(*P); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; q = CubicSpline(t, P)(np.linspace(0, t[-1], 400)); s.s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; s.q = q; d = unit(np.gradient(q, axis=0)); s.n = np.stack([-d[:, 1], d[:, 0]], 1); s.L = s.s[-1]
    def at(s, k): return np.stack([np.interp(k, s.s, s.q[:, i]) for i in (0, 1)], -1)
    def out(s, k): return unit(np.stack([np.interp(k, s.s, s.n[:, i]) for i in (0, 1)], -1))
    def where(s, y): i = int(s.q[:, 1].argmax()); return float(np.interp(-y, -s.q[:, 1], s.s) if i < 3 else np.interp(y, s.q[:i+1, 1], s.s[:i+1]))                           # how far along the line this height is
    def __call__(s, V): V = np.asarray(V, float); k = -V[..., 1]; p = s.at(k)+s.out(k)*V[..., 2:3]; return np.stack([V[..., 0], p[..., 1], p[..., 0]], -1)
    def put(s, g): return (s(g[0]),)+tuple(g[1:])

# ---------------------------------------------------------------- 1. the dash: a height field on top, sections down the front
ZW = curve([0, .2, .4, .55, .62, .66, .685], [-.901, -.894, -.872, -.839, -.817, -.790, -.763])   # 12 mm behind the glass
TZ = curve([-.93, -.84, -.79, -.71, -.61, -.575, -.55, -.50, -.45], [.211, .217, .216, .211, .192, .181, .170, .150, .130])
CR = curve([-.82, -.74, -.68, -.60, -.54, -.455, -.42], [.205, .236, .265, .287, .303, .312, .314])   # the hood's ridge
XL, XR = curve([-.82, -.70, -.60, -.50, -.45], [.33, .22, .160, .163, .170]), curve([-.82, -.70, -.60, -.50, -.45], [.37, .45, .545, .542, .535])
ZL = curve([-.685, -.20, -.15, 0, .12, .15, .168, .20, .27, .35, .45, .52, .56, .60, .685], [-.55, -.55, -.547, -.547, -.541, -.527, -.508, -.490, -.468, -.455, -.470, -.505, -.535, -.55, -.55])
def TOP(x, z):
    x, z = np.broadcast_arrays(np.asarray(x, float), np.asarray(z, float)); out = 0
    for d in (-.018, -.009, 0, .009, .018):
        q = x+d; ax = np.abs(q); t = TZ(z)+.017*smooth(.20, .12, ax)*smooth(-.63, -.555, z)-.020*smooth(.62, .69, ax); a, b = XL(z), XR(z); u = (q-(a+b)/2)/((b-a)/2); out = out+t+np.maximum(CR(z)-t, 0)*np.clip(1-u*u, 0, 1)**.55
    return out/5
YB = curve([.150, .168, .172, .180, .192, .21, .24, .28, .32, .35, .38, .42, .455, .48, .497, .509, .518, .524, .546], [.110, .152, .136, .120, .110, .103, .100, .112, .127, .130, .127, .112, .100, .100, .107, .119, .134, .150, .110])   # lower lip of the dials' opening, with the bump over the column
YU = curve([.168, .172, .180, .192, .21, .24, .46, .48, .497, .509, .518, .524], [.160, .178, .200, .222, .250, .40, .40, .250, .222, .200, .178, .160])
COLS = [-.674, -.670, -.663, -.652, -.60, -.546, -.52, -.46, -.40, -.34, -.28, -.23, -.19, -.17, -.155, -.136, -.07, 0, .07, .136, .150, .160, .168, .172, .180, .192, .21, .24, .28, .32, .35, .38, .42, .455, .48, .497, .509, .518, .524, .532, .546, .60, .652, .663, .670, .674]
LIDX = (-.6135, -.6105, -.6085, -.6055)
OPEN = [x for x in COLS if .167 < x < .525]
def face(x):
    """(z, y) down the front: shoulder or hood lip, face, crease, glove box or knee panel."""
    ax = abs(x); zl = float(ZL(x)); yl = float(TOP(x, zl)); h = float(smooth(.150, .180, x)*smooth(.546, .512, x)); m = float(smooth(.160, .142, ax)); sw = float(smooth(.30, .165, -x)) if x < 0 else 0.
    a = A((zl, yl), (zl+.0115, yl-.0085), (-.531, .150), (-.5215+.008*sw, .128), (-.5175+.012*sw, .108), (-.521+.012*sw, .085), (-.531+.012*sw, .062), (-.545+.006*sw, .044), (-.5635, .0345), (-.5405, .0275), (-.5325, .014), (-.530, -.03), (-.545, -.085), (-.575, -.14), (-.62, -.20), (-.68, -.245), (-.77, -.275))
    if h > 0:
        yb = float(YB(x)); zb = -.492-.012*(1-h); yu = min(yl-.015, float(YU(x))); t = np.clip((yl-yu)/(yl-yb), 0, 1); zu = (zl-.008)*(1-t)+zb*t
        b = A((zl, yl), (zl+.0008, yl-.0065), (zu, yu), ((zu+zb)/2, (yu+yb)/2), (zb, yb), (zb-.0035, yb-.013), (-.521, .062), (-.545, .044), (-.5635, .0345), (-.548, .0275), (-.545, .014), (-.545, -.03), (-.553, -.085), (-.582, -.14), (-.62, -.19), (-.68, -.235), (-.77, -.275)); a = a*(1-h)+b*h
    b = A((zl, yl), (zl+.004, yl-.006), (-.5522, .1606), (-.542, .145), (-.5190, .108), (-.507, .085), (-.4955, .066), (-.500, .044), (-.52, .0345), (-.52, .0275), (-.52, .014), (-.52, -.03), (-.535, -.085), (-.57, -.14), (-.62, -.20), (-.68, -.245), (-.77, -.275)); a = a*(1-m)+b*m
    if x in LIDX[1:3]: a[9:15] -= [.004, 0]                                                 # the glove box lid's shut line
    return a
def dash(c):
    add = c.add; xs = np.array(sorted(COLS+list(LIDX))); sec = np.array([face(x) for x in xs]); P = np.stack([np.repeat(xs[:, None], sec.shape[1], 1), sec[..., 1], sec[..., 0]], -1); i = lambda x: int(np.argmin(abs(xs-x))); m, n = P.shape[:2]
    gone = np.zeros((m-1, n-1), bool); gone[i(.168):i(.524), 2:4] = True; gone[i(-.136):i(.136), 2:] = True; gone[i(.28):i(.42), 8:13] = True
    for a, b in ((-.654, -.546), (.546, .654)): gone[i(a):i(b), 2:6] = True                 # the round vents' patches
    V, F = flip(grid(P)); lo = F.min(1); cell = np.minimum.reduce([F[:, k]//n for k in range(3)])*(n-1)+np.minimum.reduce([F[:, k] % n for k in range(3)]); G = [(V, F[~gone.ravel()[cell]])]
    from scipy.interpolate import RegularGridInterpolator as RG
    for s in (-1, 1):
        q = sorted([i(s*x) for x in (.546, .60, .654)]); yy = P[q[0], 6:1:-1, 1]; f = RG((xs[q], yy), np.array([P[j, 6:1:-1, 2] for j in q]), bounds_error=False, fill_value=None); G.append(plate(rect(.108, yy[-1]-yy[0], 0, 1, s*.60, (yy[0]+yy[-1])/2), .0003, 0, [(circle(.0425, 28, s*.60, .107), 0, 0)], xs=xs[q], ys=yy, bend=lambda x, y: f(np.stack([x, y], -1))))
    # the top, drawn from above: x, y = to the front, z = up
    U = Fr((0, 0, 0), (1, 0, 0), (0, 0, -1)); fx = xs[abs(xs) < .673]; line = np.r_[[(x, -float(ZL(x))) for x in xs], [(x, -float(ZW(abs(x)))) for x in xs[::-1]]]
    t = np.linspace(0, 1, 9); near = np.stack([-.093+.186*t, -(-.735+.080*np.sin(pi*t)**.8)], 1); far = np.stack([np.linspace(.090, -.090, 7), np.full(7, .747)+.004*np.cos(np.linspace(-1.4, 1.4, 7))], 1); lens = np.r_[near, far]
    G.append(move(plate(line, .0003, 0, [(lens, 0, .003)], xs=fx[::1], ys=(.50, .525, .555, .60, .67, .85), bend=lambda x, y: TOP(x, -y)), U)); g = join(*G); add('Hard', g, tone(g[0], DASH, .12, .16), crease=50)
    # the clock's hollow: the floor falls away from you to an upright dark pane
    zn = curve(near[:, 0], near[:, 1]); d = lambda x, y: -.0305*np.clip((y-zn(np.clip(x, -.0929, .0929)))/np.maximum(.747-zn(np.clip(x, -.0929, .0929)), .004), 0, 1); V2, F2 = fill(lens, (), np.linspace(-.075, .075, 7), (.68, .70, .72)); add('Hard', (np.c_[V2, TOP(V2[:, 0], -V2[:, 1])-.003+d(V2[:, 0], V2[:, 1])], F2), (20, 20, 22), U)
    w = [[(x, float(TOP(x, -y))-.003-k, -y) for k in (0, .015, .0305*(1-(abs(x)/.093)**6))] for x, y in far[::-1]]; add('Hard', grid(np.array(w)[:, ::-1]), (15, 15, 17)); f = Fr.look((0, float(TOP(0, -.747))-.0185, -.7435), (0, .16, 1)); c.screen('seg', 'gdbClock', f, .080, .0165)
    o = poly([(-.150, .642), (.150, .642), (.118, .790), (-.118, .790)], [.02, .02, .016, .016], 4); q = cuts(o, xs=(-.08, 0, .08), ys=(.68, .73)); seam(c, np.c_[q[:, 0], TOP(q[:, 0], -q[:, 1])+.0002, -q[:, 1]], closed=True)
    o = poly([(-.545, .610), (-.200, .600), (-.170, .776), (-.520, .776)], [.035, .02, .02, .05], 5); q = cuts(o, xs=np.linspace(-.5, -.2, 6), ys=(.65, .70)); seam(c, np.c_[q[:, 0], TOP(q[:, 0], -q[:, 1])+.0002, -q[:, 1]], closed=True)
    # both ends closed, the oval outlets for the side windows, the round vents
    for s in (-1, 1):
        q = np.r_[[(z, float(TOP(.674, z))) for z in np.linspace(float(ZW(.674)), float(ZL(.674)), 8)], face(s*.674)[1:]]; V2, F2 = fill(poly(np.stack([-q[:, 0], q[:, 1]], 1))); V3 = np.stack([np.full(len(V2), s*.674), V2[:, 1], -V2[:, 0]], 1); add('Hard', (V3, F2 if s > 0 else F2[:, ::-1]), DASH)
        x, z = s*.60, -.700; f = Fr.look((x, float(TOP(x, z))+.0036, z), (s*.12, 1, .10), (0, 0, -1)); o = circle(.049, 24, ry=.0165); add('Hard', plate(inset(o, -.006), .009, .003, [(o, .004, .001)]), LOW, f); add('Hard', recess(o, .0050, 0), HOLE, f.at(0, 0, -.0005)); add('Hard', bar(.092, .0022, .004, faces='FUD'), LOW, [f.at(0, y, -.0010) for y in (-.0065, .0005, .0075)])
        zf = float(np.interp(.107, face(s*.60)[6:1:-1, 1], face(s*.60)[6:1:-1, 0])); f = Fr.look((s*.60, .107, zf+.003), (-s*.10, .05, 1)); met(c, 'sil', lathe([(.0395, -.004), (.0402, .0040), (.0420, .0062), (.0470, .0052), (.0508, .0010), (.0512, -.024)], 32), f, 40)
        add('Hard', lathe([(0, -.030), (.0397, -.030), (.0397, -.002)], 28), HOLE, f)
        for y in (-.024, -.0125, .0125, .024): wd = 2*np.sqrt(.0385**2-y*y); add('Hard', bar(wd, .0030, .014, faces='FUD'), (30, 30, 33), f.at(0, y, -.004).turn('x', -12))
        for a in (-1, 1): add('Hard', bar(.0245, .0030, .014, faces='FUD'), (30, 30, 33), f.at(a*.0255, 0, -.004).turn('x', -12)); add('Hard', bar(.0020, .066, .006, faces='FLR'), (24, 24, 26), f.at(a*.016, 0, -.017))
        add('Hard', lathe([(.0205, -.0045), (.0225, -.0030), (.0238, -.0045), (.0238, -.012)], 24), (32, 32, 35), f); add('Hard', lathe([(0, .0035), (.0080, .0030), (.0100, .0012), (.0104, -.014)], 18), (38, 38, 41), f)
    # glove box latch: an oval-square hollow with its paddle
    f = Fr.look((-.395, -.022, -.5288), (0, -.03, 1)); o = rect(.086, .040, .012, 3); add('Hard', plate(inset(o, -.0055), .010, .003, [(o, .004, .0015)]), LOW, f.at(0, 0, .0045)); add('Hard', recess(o, .0045, .002), (18, 18, 20), f.at(0, 0, .0038)); add('Hard', plate(rect(.050, .026, .006, 2), .005, .002), (42, 42, 45), f.at(.012, -.003, .0040).turn('x', 5))

# ---------------------------------------------------------------- 2. the three dials
DIAL = Fr.look((.348, .138, -.584), (0, .483, .875)); RM, RS, SX, MY, DY = .0555, .0478, .0985, .0115, -.0115   # rings: middle, sides; where they sit
def dials(c):
    add, D = c.add, DIAL; o = [(x, *face(x)[2][::-1]) for x in OPEN]+[(x, *face(x)[4][::-1]) for x in OPEN[::-1]]; a3 = A(*o)[::-1]                                              # the opening, as the dash has it
    f2 = D.inv(a3)[:, :2]; flo = f2*[.955, .90]+[0, .000]; flo[:, 1] = np.clip(flo[:, 1], -.082, .078); b3 = D(np.c_[flo, np.zeros(len(flo))]); mid = a3+(b3-a3)*.10-D.z*0; lip = a3+(D.o-a3)*.018
    g = grid(np.array([a3, lip-[0, 0, .004], a3+(b3-a3)*.35, a3+(b3-a3)*.72, b3]), cv=True); f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]); m = g[0][g[1]].mean(1); inn = ((D.o+D.z*.04-m)*f).sum(1).sum() > 0; add('Hard', g if inn else flip(g), (30, 30, 32), crease=60)
    add('Hard', disc(flo, 0) if Polygon(flo).exterior.is_ccw else disc(flo[::-1], 0), (15, 15, 17), D)
    k = [(0, MY, RM, 'rev', .0050), (SX, DY, RS, 'spd', .0015), (-SX, DY, RS, 'fue', .0015)]
    for x, y, R, n, z in k:
        met(c, 'alu', lathe([(R-.0075, z-.0005), (R-.0070, z+.0060), (R-.0045, z+.0085), (R-.0010, z+.0060), (R, -.001)], 28), D.at(x, y), 40); g = pdisc(c, n, R-.0070, 36, .99); add('Dials', g, fr=D.at(x, y, z+.0008), keep=True)
    for s, r in ((-1, (-.10, .044)), (1, (.10, .044))): add('Hard', disc(circle(.0075, 14, ry=.0036), .0008), (6, 6, 7), D.at(s*.075, .066, .0006))   # two little holes high up
    # the grey plate under the middle ring with its dark strip and the two stalks
    o = poly([(-.0560, -.0590), (.0560, -.0590), (.0500, -.0385), (-.0500, -.0385)], .003, 2); met(c, 'sil', plate(o, .0035, .0008), D.at(0, 0, .0036)); add('Detail', plate(rect(.092, .0100, .002, 2, 0, -.0520), .0012, .0003), fr=D.at(0, 0, .0052), sw='glass')
    for s in (-1, 1): add('Hard', lathe([(0, .017), (.0028, .0165), (.0034, .015), (.0034, 0)], 10), (18, 18, 20), D.at(s*.0555, -.0535, .003).turn('y', s*18))
    needles = dict(rpm=(0, MY, .0375, -126, 0), speed=(SX, DY, .0320, -125, 0), fuel=(-SX-.0155, DY-.0010, .0145, -62, 0), waterCH=(-SX+.0155, DY-.0010, .0145, 127, 0))
    for n, (x, y, L, a, _) in needles.items():
        z = .0095 if n == 'rpm' else .0060; w = .0012 if L > .02 else .0008; g = A([-w, -.006, 0], [w, -.006, 0], [w*.4, L, 0], [-w*.4, L, 0]); bl = (np.r_[g+[0, 0, .0010], g], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); r = rad(-a); R = A([np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1])
        c.add('Needle_'+n, (bl[0]@R+[x, y, z], bl[1]), fr=D, sw='needle', keep=True); k = .0088 if L > .02 else .0062; add('Hard', shift(lathe([(0, z+.0040), (k*.8, z+.0038), (k, z+.0028), (k, 0)], 18), x, y, 0), (40, 40, 43), D, keep=True)
    W, H = .300, .150; X = lambda x: (x+W/2)*1000; Y = lambda y: (H/2-y)*1000                 # the warning lamps this car has, at their real places
    c.lamps(D, W, H, gap=9., left=(X(-.0620), Y(.0420), 8), right=(X(.0620), Y(.0420), 8), high=(X(0), Y(MY+.0225), 6), oil=(X(-.0370), Y(-.0520), 7), abs=(X(-.0220), Y(-.0520), 7), hand=(X(-.0070), Y(-.0520), 7), battery=(X(.0080), Y(-.0520), 7), tc=(X(.0230), Y(-.0520), 7), engine=(X(.0380), Y(-.0520), 7), fuel=(X(-SX-.0040), Y(DY+.0110), 5))
    c.info.update(needles=needles, dial=D, scales=dict(rpm=('redline', '0:-126,9000:126'), speed=('kmh', '0:-125,260:125'), fuel=('share', '0:-134,1:-46'), waterCH=('share', '0:127,1:53')))

# ---------------------------------------------------------------- 3. vents, radio, climate, the lid, the lever's frame: one line from the dash to between the seats
LINE = Wrap([(-.4975, .0630), (-.4770, .0020), (-.4570, -.0580), (-.4365, -.1180), (-.4150, -.1650), (-.3870, -.2050), (-.3570, -.2310), (-.3250, -.2445), (-.2700, -.2530), (-.1900, -.2630)])
_y = [-.2630, -.2530, -.2445, -.2310, -.2050, -.1650, -.1180, -.0580, .0020, .0630]
WI = curve([0, .064, .128, .192, .243, .292, .332, .367, .423, .505], [.1330, .1290, .1245, .1190, .1135, .1070, .1000, .0950, .0900, .0880]); WO = lambda s: WI(s)+.0125
def stack(c):
    add = c.add; VA = Fr.look((0, .124, -.5230), (0, .536, .844)); kx, ky = .94, .89; q = lambda x, y: (x*kx, (y+.0605)*ky-.0605); o = poly([q(-.150, -.0605), q(.150, -.0605), q(.148, .0605), q(-.148, .0605)], [.004, .004, .040, .040], 5)   # 28 x 11 cm
    rv = lambda s: poly([q(s*.0215, -.0345), q(s*.1290, -.0345), q(s*.1290, .0445), q(s*.0215, .0445)][::s], [.006, .006, .030, .008] if s > 0 else [.008, .030, .006, .006], 4); hz = rect(.0275, .0800*ky, .004, 2, 0, q(0, .0050)[1])
    g = plate(o, .016, .004, [(rv(1), .006, .0025), (rv(-1), .006, .0025), (hz, .005, .0008)], seg=2); met(c, 'sil', g, VA); add('Hard', disc(rect(.285, .050, 0)), (13, 13, 14), VA.at(0, -.0640, -.0250))   # dark behind the joint
    for s in (-1, 1):
        f = VA.at(*q(s*.07525, .0050), -.0045); add('Hard', recess(rect(.1085*kx, .0800*ky, .006, 2), .032, 0), (13, 13, 15), f)
        for i in range(5): add('Hard', bar(.107*kx, .0032, .017, faces='FUD'), (33, 33, 36), f.at(0, (-.0395+.0158*(i+.5))*ky, -.0015).turn('x', -14))
        for x in np.linspace(-.054, .054, 7)[1:-1]*kx: add('Hard', bar(.0018, .079*ky, .006, faces='FLR'), (20, 20, 22), f.at(x, 0, -.020))
        met(c, 'alu', key(.030, .0062, .010, .0016), f.at(-s*.008, -.0079*ky, .0040)); add('Hard', bar(.034, .0092, .009), (20, 20, 22), f.at(-s*.008, -.0079*ky, .0022))
    picture(c, 'hazard', VA.at(0, q(0, .0050)[1], -.0010), .0262, .0788*ky, .003, .006, .0015); add('Hard', recess(inset(hz, -.0004), .008, 0), HOLE, VA.at(0, 0, -.0045)); add('Hard', [disc(A((s*.100, .0520), (s*.1440, .0520), (s*.1440, .0060))[::-s]) for s in (-1, 1)][0], DASH, VA.at(0, 0, -.0125)); add('Hard', disc(A((.100, .0520), (.1440, .0060), (.1440, .0520))), DASH, VA.at(0, 0, -.0125))
    # the dark metal face with the radio and the three round knobs; it runs on in silver down to the lever
    SB = LINE.where(-.1230); SE = LINE.where(-.2440); sy = lambda y: -LINE.where(y); ss = np.linspace(.0015, SB, 8); edge = [(float(WI(s)), -s) for s in ss]; ro = rect(.1820, .1040, .003, 2, 0, -.0660)
    P = A(*[(-x, y) for x, y in edge], *edge[::-1]); g = plate(P, .010, .0015, [(ro, .007, .0012)], ys=-ss[1:-1]); met(c, 'gun', LINE.put(g), None, 50)
    # radio
    m = LINE([0, -.0660, 0]); u, v = LINE([0, -.0150, 0]), LINE([0, -.1170, 0]); up = unit(u-v); N = Fr(m, (1, 0, 0), up); b = rect(.1746, .0966, .003, 2); add('Hard', LINE.put(shift(recess(ro, .010, 0, back=False), 0, 0, -.0060)), (14, 14, 16))
    met(c, 'sil', loft([ring3(inset(ro-[0, -.0660], .0006), -.004), ring3(inset(ro-[0, -.0660], .0010), .0060), ring3(inset(ro-[0, -.0660], .0034), .0067), ring3(b, .0063), ring3(b, -.0010)]), N, 40)
    add('Hard', disc(rect(.1860, .1080, 0)), HOLE, N.at(0, 0, -.0140)); din(c, N, 'radio', w=.1736, h=.0956, keys=[(8*.9644, (21+i*12)*.9373, 21.2, 8.5) for i in range(3)]+[(150*.9644, (21+i*12)*.9373, 21.2, 8.5) for i in range(3)]+[((42+i*16.2)*.9644, 78*.9373, 14.5, 11.2) for i in range(6)], lip=.0018)
    for s in (-1, 1): f = N.at(s*.0700, -.0290, .0018); met(c, 'alu', lathe([(0, .0150), (.0085, .0150), (.0098, .0138), (.0105, .0020), (.0118, 0), (.0118, -.001)], 24), f); add('Detail', bar(.0014, .0060, .0008, faces='F'), fr=f.at(0, .0050, .0156), sw='dark')
    c.screen('line', 'gdbLine', *on_pic(N.at(0, 0, .0018), .1750, .0972, 43, 20, 132, 51), glass=False, push=.0016)
    # climate: ribbed rims, printed caps, an orange mark at the top
    for k, (x, y) in enumerate(((-.0770, -.0790), (0, -.0815), (.0770, -.0790))):
        s = LINE.where(y); p = LINE.at(s); n = LINE.out(s); f = Fr.look((x, p[1], p[0]), (0, n[1], n[0])); R = .0262; pr = [(R*.80, .0165), (R*.86, .0178), (R*.965, .0140), (R*1.0, -.001)]; g = lathe(pr, 36); a = np.round(np.arctan2(g[0][:, 1], g[0][:, 0])/(2*pi/36)); q = (g[0][:, 2] > .002) & (g[0][:, 2] < .0150); g[0][q, :2] *= (1-.035*(a[q] % 2))[:, None]; met(c, 'sil', g, f, 35)
        add('Hard', lathe([(R*1.02, .0008), (R*1.13, .0014), (R*1.19, -.001)], 32), (34, 35, 38), f); g = pdisc(c, 'clim%d' % k, R*.80, 28, .97); add('Detail', g, fr=f.at(0, 0, .0162), keep=True); add('Detail', bar(.0022, .0058, .0010, faces='FLRU'), fr=f.at(0, R*.885, .0186), sw='orange')
    s = LINE.where(-.1060); p, n = LINE.at(s), LINE.out(s); f = Fr.look((.0330, p[1], p[0]), (0, n[1], n[0])); [add('Hard', bar(.0110*np.sqrt(1-(y/.0068)**2), .0011, .0005, faces='F'), HOLE, f.at(0, y, .0012)) for y in np.linspace(-.0056, .0056, 5)]
    # silver below, with the curved lid and its small dent
    s0, s1 = SB+.0012, SE; ss = np.linspace(s0, s1, 10); P = A(*[(-float(WI(s)), -s) for s in ss], *[(float(WI(s)), -s) for s in ss[::-1]]); a, b = s0+.0110, s0+.1010; lid = poly([(-.0800, -b), (.0800, -b), (.0880, -a), (-.0880, -a)], [.010, .010, .006, .006], 3)
    met(c, 'sil', LINE.put(plate(P, .010, .0015, [(lid, .004, .0010)], ys=-ss[1:-1])), None, 50); add('Hard', LINE.put(shift(recess(cuts(lid, ys=-ss[1:-1]), .0035, -.0010, back=False), 0, 0, -.0010)), (12, 12, 13)); bk = fill(cuts(lid, ys=-ss[1:-1]), (), (), -ss[1:-1]); add('Hard', to(LINE.put((np.c_[bk[0], np.full(len(bk[0]), -.0095)], bk[1])), (0, .6, 1)), (12, 12, 13))   # dark behind the groove
    q = inset(lid, .0014); dent = circle(.0125, 18, 0, -(a+.0150), ry=.0040); crown = lambda x, y: .0030*np.clip(1-(x/.088)**2, 0, 1); met(c, 'sil', LINE.put(plate(q, .006, .0016, [(dent, .0015, .0008)], xs=(-.05, 0, .05), ys=np.linspace(-b, -a, 7)[1:-1], bend=crown)), None, 50); met(c, 'sil', LINE.put(shift(disc(dent, 0), 0, 0, .0014)))
def console(c):
    add = c.add; add_ = lambda g, s, col, cr=55: add('Hard', g if s > 0 else flip(g), col, crease=cr); ks = np.r_[.0005, .03, .064, .10, .128, .16, .192, .22, .243, .268, .292, .313, .332, .35, .367, .395, .423, .46, LINE.L-.0005]
    far = Wrap([(-.720, .060), (-.750, -.06), (-.790, -.18), (-.800, -.30), (-.760, -.40), (-.660, -.440), (-.500, -.4465), (-.350, -.4470), (-.180, -.4470)]); fk = np.interp(ks, [0, .128, .192, .292, .367, .423, LINE.L], np.array([0, .15, .24, .46, .66, .80, 1.])*far.L)
    for s in (-1, 1):
        w0, w1 = WI(ks), WO(ks); prof = [(-.0030, -.0040, 0), (.0008, .0006, 0), (.0040, .0022, 0), (0, .0016, -.0040), (0, -.0030, 0), (.0008, -.0120, 0)]; G = []
        for j, k in enumerate(ks):
            row = [[s*((w0[j]+dx) if i < 3 else (w1[j]+(dz if i == 3 else dx))), -k, dy] for i, (dx, dy, dz) in enumerate(prof)]; r = LINE(A(*row)); e = r[-1]; fz, fy = far.at(fk[j]); b = unit(A(0, fy-e[1], fz-e[2])); p1 = e+A(s*.0180, 0, 0)+b*.0200; far_ = A(s*max(.1360, abs(p1[0])+.004, np.interp(fz, [-.80, -.66, -.50, -.35, -.18], [.215, .205, .176, .150, .136])*(s < 0)), fy, fz); G.append(np.r_[r, [e+A(s*.0125, 0, 0)+b*.0070, p1], [p1+(far_-p1)*t for t in (.45, 1.)]])   # the black shoulder: 3 cm wider than the metal
        g = to(grid(np.array(G)), (s, 0, 0)); add('Hard', g, tone(g[0], LOW, .10, .14), crease=50)
        P = spline([(-.435, -.190), (-.400, -.255), (-.335, -.300), (-.250, -.322), (-.185, -.330)], 14); from_ = np.array(G)[:, 7:].reshape(-1, 3); xs = griddata(from_[:, [2, 1]], np.abs(from_[:, 0]), P); ok = np.isfinite(xs); seam(c, np.c_[s*(xs[ok]+.0004), P[ok, 1], P[ok, 0]], 'Hard', (12, 12, 13), .0014, (1, 0, 0))
    # the lever's frame: a thick brushed plate with six screws
    n = LINE.out(LINE.where(-.2540)); F = Fr.look((0, -.2500, -.2745), (0, n[1], n[0]), (0, 0, -1)); hole = rect(.1290, .1300, .018, 4, 0, .0030); o = poly([(-.0855, -.0820), (.0855, -.0820), (.0905, .0850), (-.0905, .0850)], [.016, .016, .010, .010], 3); met(c, 'alu', plate(o, .010, .0025, [(hole, .010, .0025)], seg=2), F.at(0, 0, .0030)); add('Hard', recess(inset(hole, -.0004), .022, .003), (16, 16, 18), F.at(0, 0, -.0068))
    for x, y in ((-.0755, -.068), (.0755, -.068), (-.0785, .005), (.0785, .005), (-.0805, .072), (.0805, .072)): add('Hard', lathe([(0, .0002), (.0018, .0002), (.0020, .0011), (.0040, -.0004)], 9), (128, 129, 132), F.at(x, y, .0032))
    lever(c, F.at(0, -.0050, -.0060))
    # behind it: two heater keys, two cup hollows on the passenger's side, the hand brake on the driver's
    H = curve([-.200, -.12, -.05, .10, .185], [-.2640, -.2650, -.2620, -.2470, -.2360]); U = Fr((0, 0, 0), (1, 0, 0), (0, 0, -1)); W = curve([-.200, -.165, -.12, .20], [.1000, .0980, .0930, .0920]); zz = np.linspace(-.194, .184, 9)
    P = A(*[(-float(W(z)), -z) for z in zz], *[(float(W(z)), -z) for z in zz[::-1]]); P = P[::-1]; cups = [circle(.0365, 26, -.0420, .0760), circle(.0365, 26, -.0420, -.0060)]; sw = rect(.0680, .0330, .004, 2, -.0430, .1480); slot = rect(.0560, .1700, .020, 3, .0500, -.0560)
    b = lambda x, y: H(-y); add('Hard', move(plate(P, .196, .006, [(q, .006, .0022) for q in cups]+[(sw, .004, .0012), (slot, .004, .002)], seg=2, ys=(-.12, -.06, 0, .05, .10, .15), bend=b), U), LOW, crease=50)
    for q in cups: m = q.mean(0); f = Fr(U([m[0], m[1], float(H(-m[1]))-.0050]), (1, 0, 0), (0, 0, -1)); add('Hard', recess(circle(.0366, 26), .0560, .0030), (19, 19, 21), f); add('Hard', bar(.012, .010, .030, .002), (30, 30, 33), [f.at(.0340*np.cos(a), .0340*np.sin(a), -.018).turn('z', np.degrees(a)) for a in (.5, 3.6)])
    f = Fr(U([-.0430, .1480, float(H(-.148))-.0035]), (1, 0, 0), (0, 0, -1)); add('Hard', recess(inset(sw, -.0003)-sw.mean(0), .010, 0), HOLE, f); [picture(c, 'heat', f.at(x, 0, .0040).turn('x', 4), .0290, .0275, .003, .010, .0015) for x in (-.0158, .0158)]
    add('Hard', recess(inset(slot, -.0004), .024, .002), (15, 15, 17), Fr((0, -.2590, 0), (1, 0, 0), (0, 0, -1)))
    park(c)
    # the box with the padded lid
    q = Fr.look((0, -.1700, .3160), (0, 1, 0), (0, 0, -1)); add('Hard', plate(poly([(-.0860, -.1300), (.0860, -.1300), (.0860, .1290), (-.0860, .1290)], .010, 2), .270, .004), LOW, q); e = Fr.look((0, -.1430, .3150), (0, 1, .055), (0, 0, -1)); g = rbox(.1760, .2700, .0480, .0190, 2); add('Hard', g, tone(g[0], (33, 33, 36), .08, .08), e, 60); add('Hard', bar(.0420, .0170, .012, .003), (30, 30, 33), Fr.look((0, -.1660, .1770), (0, .2, -1)))
def lever(c, f):
    """Black boot, silver collar, black leather ball with the six gears on a silver cap."""
    c.add('Leather', boot(rect(.1250, .1260, .018, 4), (0, .004, .0135), .0950, folds=4, wave=.0065), (26, 26, 28), f, 70); seam(c, [f([x, .045-.06*t, .012+.075*t]) for t in np.linspace(0, 1, 6) for x in [.050-.036*t]], 'Leather', (13, 13, 14))
    k = f.at(0, .004, .0900); p = 'GearLever'; c.add(p, lathe([(.0060, .0400), (.0060, .0260), (.0125, .0250), (.0148, .0220), (.0148, .0170), (.0128, .0150), (.0128, .0080), (.0160, .0060), (.0160, .0010), (.0125, -.0010), (.0125, -.0080)], 24), (150, 152, 156), k, 35)
    c.add(p, lathe([(0, .0850), (.0115, .0846), (.0150, .0832), (.0198, .0785), (.0232, .0700), (.0236, .0620), (.0215, .0520), (.0175, .0440), (.0150, .0380), (.0130, .0350), (.0100, .0345)], 26), (27, 27, 29), k, 60)
    t = k.at(0, 0, .0850); c.add(p, lathe([(0, .0042), (.0120, .0040), (.0134, .0030), (.0137, -.0012)], 26), (158, 160, 164), t, 40)
    for a, b in (((-.0070, -.0050), (-.0070, .0050)), ((-.0010, -.0050), (-.0010, .0050)), ((.0050, -.0050), (.0050, .0050)), ((-.0070, 0), (.0100, 0)), ((.0100, -.0050), (.0100, 0))): a, b = A(*a), A(*b); d = b-a; L = np.linalg.norm(d); c.add(p, bar(L+.0010, .0010, .0004, faces='F'), (24, 24, 26), Fr(t([*(a+b)/2, .0048]), t.x*d[0]+t.y*d[1], -t.x*d[1]+t.y*d[0]), keep=True)
    c.info.setdefault('moves', {}).update(Lever=dict(part='GearLever', at=f([0, .004, 0]).round(4).tolist(), axis=[1, 0, 0]))
def park(c):
    a, b = A(.0520, -.2560, .0900), A(.0500, -.1800, -.1420); d = unit(b-a); L = np.linalg.norm(b-a); f = Fr.look(a, d, (0, 1, 0)); e = np.linspace(0, 2*pi, 16, endpoint=False); ring = lambda t, r, k=1.18: f(np.c_[np.cos(e)*r, np.sin(e)*r*k, np.full(16, t*L)])
    c.add('Handbrake', loft([ring(t, r) for t, r in ((.30, .0095), (.36, .0125), (.42, .0142), (.55, .0138), (.70, .0142), (.86, .0148), (.93, .0142), (.945, .0115))], cap1=True), (29, 29, 32), None, 60)
    c.add('Handbrake', loft([ring(t, r, 1) for t, r in ((.93, .0125), (.955, .0125), (.965, .0095), (.968, .0078), (.992, .0078), (1., .0060))], cap1=True), (150, 152, 156), None, 40)
    for t in np.linspace(.44, .90, 22): q = f([-.0136-.0006*np.sin(t*8), .0062, t*L]); [c.add('Handbrake', bar(.0062, .0012, .0008, faces='F'), STITCH, Fr.look(q, -f.x*.93+f.y*.36, f.y).at(0, 0, .0022).turn('z', g)) for g in (32, -32)]
    n = 18; e2 = np.linspace(0, 2*pi, n, endpoint=False); R = []
    for t, kx, ky, dy in ((-.02, .0275, .010, -.004), (.02, .0260, .0215, .004), (.08, .0245, .0185, .002), (.13, .0250, .0225, .002), (.19, .0205, .0175, 0), (.24, .0215, .0205, 0), (.30, .0165, .0165, 0), (.35, .0162, .0180, 0), (.385, .0140, .0160, 0)): R.append(f(np.c_[np.cos(e2)*kx*(1+.06*np.sin(3*e2+t*40)), dy+np.sin(e2)*ky*(1+.05*np.cos(4*e2+t*31)), np.full(n, t*L)]))
    c.add('Leather', loft(np.array(R)), (25, 25, 27), None, 70); c.info.setdefault('moves', {}).update(Handbrake=dict(part='Handbrake', at=a.round(4).tolist(), axis=[1, 0, 0], deg=20))

# ---------------------------------------------------------------- 4. wheel, column, key, pedals
def wheel(c):
    add = c.add; tilt = 22; R = .1875; wh = Fr.look((.350, .1490, -.3020), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); G = .0158
    pad = [(-.60, .02), (-.585, .20), (-.42, .325), (-.21, .395), (0, .415), (.21, .395), (.42, .325), (.585, .20), (.60, .02), (.50, -.14), (.36, -.30), (.285, -.47), (.250, -.62), (-.250, -.62), (-.285, -.47), (-.36, -.30), (-.50, -.14)]
    steering(c, wh, R=R, grip=G, pad=pad, dish=.030, col=(34, 34, 37), padcol=(35, 35, 38), stitch=0, wear=.7, spokes=((180, .27, .29), (0, .27, .29), (270, .52, .50)))
    add('Wheel', lathe([(0, .0090), (.0205, .0088), (.0222, .0078), (.0228, .0042)], 24), (9, 9, 10), wh, 40); add('Wheel', lathe([(.0236, .0062), (.0400, .0066), (.0505, .0056), (.0532, .0032), (.0538, -.0030)], 28), (33, 33, 36), wh, 50); add('Wheel', lathe([(.0545, .0010), (.0560, .0020), (.0590, -.0040)], 28), (28, 28, 31), wh, 60)
    for q in np.r_[np.arange(19, 162, 4.6), np.arange(199, 252, 4.6), np.arange(289, 342, 4.6)]:                                                                             # red crossed seams along the inner edge, open where the arms are
        a = rad(q); ri = R-2*G*.97-.0006; o = wh([ri*np.cos(a), ri*np.sin(a), .0010]); z = -(np.cos(a)*wh.x+np.sin(a)*wh.y); t = -np.sin(a)*wh.x+np.cos(a)*wh.y
        for k in (34, -34): add('Wheel', bar(.0100, .0013, .0009, faces='F'), STITCH, Fr(o, wh.z, np.cross(z, wh.z)).at(0, 0, .0010).turn('z', 90+k).turn('z', 90))
    for q in (-27, 27, 153, 207): a = rad(q); e = np.linspace(0, 2*pi, 12, endpoint=False); rr = R-G+(G*1.02)*np.cos(e); add('Wheel', tube(wh(np.stack([rr*np.cos(a), rr*np.sin(a), G*1.085*np.sin(e)], 1)), .0009, 3, wh.x*np.cos(a+pi/2)+wh.y*np.sin(a+pi/2), closed=True, caps=False), (16, 16, 17))   # leather joints
    add('Wheel', bar(.0520, .0009, .0008, faces='F'), (17, 17, 18), wh.at(0, -.0790, .0012))
    # the cover behind it, two stalks of their own, the key on the right
    o = lambda k, dy, z: ring3(rect(.128*k, .112*k, .026*k, 3)+[0, dy], z); g = loft([o(.94, -.018, -.36), o(1, -.018, -.12), o(1, -.016, -.062), o(.93, -.016, -.056)], cap1=True); add('Hard', g, tone(g[0], LOW, .1, .1), wh, 45); add('Hard', loft([o(1.010, -.018, -.0985), o(1.010, -.018, -.0965)]), (12, 12, 13), wh)
    for s, part, pic in ((1, 'StalkTurn', 'st_light'), (-1, 'StalkWipe', 'st_wipe')):
        a, b = A(s*.0560, .0200, -.0860), A(s*.1950, .0420, -.0760); d = unit(b-a); P = [a+(b-a)*t for t in (0, .20, .52, .55, .68, .70, .97, 1.)]; k = A(.0088, .0072, .0066, .0092, .0092, .0104, .0108, .0082)
        add(part, sweep(np.array([wh(p) for p in P]), circle(1, 12), wh.y, scale=np.stack([k, k*.86], 1)), (22, 22, 24), None, 40); add('Hard', lathe([(.0095, .0040), (.0125, .0030), (.0135, -.002)], 16), (17, 17, 18), Fr.look(wh(a+d*.0095), wh.x*d[0]+wh.y*d[1]+wh.z*d[2], wh.y))
        f = Fr(wh(a+(b-a)*.62+A(0, 0, .0096)), wh.x*d[0]*s+wh.y*d[1]*s, wh.y); [add(part, bar(.0010, .0120, .0006, faces='F'), (120, 121, 124), f.at(x, 0, .0006)) for x in (-.010, .010)]; c.info.setdefault('moves', {})[part] = dict(part=part, at=wh(a).round(4).tolist(), axis=wh.z.round(4).tolist())
    f = Fr.look((.4260, .0330, -.4660), (.12, .30, 1)); add('Hard', lathe([(.0330, .0120), (.0365, .0090), (.0375, .0020), (.0375, -.0900)], 26), LOW, f, 40); add('Detail', lathe([(.0245, .0118), (.0262, .0150), (.0310, .0146), (.0332, .0118)], 28), fr=f, sw='satin'); add('Hard', disc(circle(.0250, 22), .0112), (18, 18, 20), f)
    add('Detail', lathe([(0, .0165), (.0095, .0165), (.0108, .0150), (.0110, .0100)], 18), fr=f, sw='satin'); add('Detail', bar(.0026, .0210, .0240, faces='FLRUD'), fr=f.at(0, 0, .0360).turn('z', -18), sw='satin'); add('Hard', bar(.0070, .0290, .0220, .0025), (19, 19, 21), f.at(0, 0, .0560).turn('z', -18))
    # the dark hollow under the column with its lever, the switches and the small lid on the right
    Z0, Z1 = face(.35)[8], face(.35)[13]; o = A((.2795, Z1[1]), (.4205, Z1[1]), (.4205, Z0[1]), (.2795, Z0[1])); zf = lambda y: np.interp(y, [Z1[1], -.03, Z0[1]], [Z1[0], -.545, Z0[0]]); a0 = np.c_[o, zf(o[:, 1])-.001]; a1 = np.c_[A(.350, -.05)+(o-A(.350, -.05))*[.94, .86], np.full(4, -.640)]; q = join(flip(grid(np.array([a0, a1]), cv=True)), (a1, np.array([[0, 1, 2], [0, 2, 3]]))); add('Hard', q, HOLE)
    add('Hard', bar(.034, .006, .050, .002), (30, 30, 33), Fr.look((.318, -.060, -.548), (0, .3, 1)))
    f = Fr.look((.592, -.0160, -.5432), (0, -.02, 1)); o = rect(.0960, .0430, .004, 2); add('Hard', plate(inset(o, -.0050), .012, .0035, [(o, .004, .0008)]), LOW, f.at(0, 0, .0045)); add('Hard', recess(o, .007, 0), HOLE, f.at(0, 0, .0040))
    for k in range(4): x = -.0355+k*.0237; picture(c, 'sw%d' % k, f.at(x, 0, .0040), .0222, .0410, .002, .006, .0012)
    b = Fr.look((.578, -.1130, -.5590), (0, -.42, 1)); add('Hard', plate(poly([(-.0560, -.0210), (.0480, -.0210), (.0560, .0210), (-.0560, .0210)], .008, 3), .008, .0025), (43, 43, 46), b.at(0, 0, .0040)); add('Hard', plate(rect(.0600, .0120, .004, 2), .004, .0015), (20, 20, 22), b.at(0, .0100, .0060))
    c.info.update(wheel=wh.o.tolist(), tilt=tilt)
def pedals(c):
    def pad(part, x, y, z, up, w, h, studs, arm):
        f = Fr.look((x, y, z), (0, np.sin(rad(up)), np.cos(rad(up)))); o = poly([(-w*.42, -h/2), (w*.42, -h/2), (w/2, h*.18), (w*.46, h/2), (-w*.46, h/2), (-w/2, h*.18)], .011, 3); bend = lambda x, y: -(y/h)**2*.010
        c.add(part, plate(o, .005, .0015, bend=bend), (168, 170, 174), f, 50)
        for sx, sy, r in studs: c.add(part, lathe([(0, .0040), (r*.82, .0036), (r*1.08, -.0005)], 6), (17, 17, 18), f.at(sx*w, sy*h, float(bend(0, sy*h))+.0004))
        if arm: a, b = f([0, .010, -.0125]), A(*arm); c.add(part, tube([a, (a+b)/2+A(0, -.012, -.028), b], A(*[[.0050, .0100]]*3), 6, (0, 0, 1)), (30, 30, 32))
    seven = [(0, .20, .0088), (0, -.18, .0088), (-.30, .36, .0062), (.30, .36, .0062), (-.33, .02, .0062), (.33, .02, .0062), (-.24, -.38, .0062), (.24, -.38, .0062)]; long = [(0, y, .0076) for y in (-.26, 0, .26)]+[(s*.29, y, .0052) for s in (-1, 1) for y in (-.42, -.13, .13, .42)]
    pad('Pedal_Clutch', .238, -.2850, -.6550, 24, .064, .074, seven, (.238, -.105, -.735)); pad('Pedal_Brake', .335, -.2800, -.6500, 24, .066, .074, seven, (.335, -.105, -.735)); pad('Pedal_Gas', .432, -.3150, -.6850, 30, .046, .142, long, (.432, -.130, -.745)); pad('Hard', .172, -.3550, -.6900, 38, .052, .160, long, None)

# ---------------------------------------------------------------- 5. seats: one shell with the head rest in it and the wide oval hole
SY = A(-.29, -.24, -.10, -.02, .06, .09, .13, .17, .21, .25, .29, .37, .42, .47, .530, .543)
_t = lambda y, v: curve(y, v)(SY)
SZ, SW_ = _t([-.29, -.22, -.10, 0, .05, .10, .15, .20, .25, .30, .36, .42, .50, .53, .543], [.196, .206, .238, .272, .289, .306, .319, .333, .345, .340, .333, .327, .331, .340, .357]), _t([-.29, -.22, -.10, .05, .15, .21, .25, .30, .35, .42, .48, .52, .543], [.206, .236, .246, .243, .240, .241, .228, .207, .186, .153, .118, .092, .062])
SH, SB_ = _t([-.29, -.10, 0, .04, .08, .13, .17, .21, .25, .30, .35, .42, .48, .52, .543], [.118, .124, .127, .134, .160, .206, .219, .212, .190, .166, .148, .120, .093, .072, .046]), _t([-.29, -.22, -.10, 0, .05, .10, .15, .20, .25, .30, .36, .50, .543], [.030, .066, .098, .100, .092, .074, .054, .042, .030, .020, .014, .010, 0])
SR = _t([-.29, -.10, .06, .22, .33, .45, .52, .543], [.262, .322, .370, .438, .446, .430, .405, .386]); UB = .6
def smap(u, y):
    """Seat back: u -1..1 across (|u| < .6 = the blue middle), y = height -> the point on its front."""
    u, y = np.asarray(u, float), np.asarray(y, float); I = lambda T: np.interp(y, SY, T); a = np.abs(u); hb, w = I(SH), I(SW_); x = np.where(a <= UB, a/UB*hb, hb+(a-UB)/(1-UB)*(w-hb))
    k = np.interp(a, [0, .30, .45, .60, .70, .80, .90, .96, 1.], [0, 0, .10, .42, .82, 1., .86, .52, .10]); puff = .0050*np.cos(np.clip(a/UB, 0, 1)*pi/2); return np.stack([np.sign(u)*x, y, I(SZ)-I(SB_)*k-puff], -1)
def lies(u, y):
    """The point of the blue cloth as it is built (flat between its corner points): seams lie on it and never dip under."""
    U = A(-.6, -.575, -.42, -.15, .15, .42, .575, .6); u, y = np.clip(u, -.6, .6), np.asarray(y, float); i = np.clip(np.searchsorted(U, u, 'right')-1, 0, len(U)-2); j = np.clip(np.searchsorted(SY, y, 'right')-1, 0, len(SY)-2)
    a = ((u-U[i])/(U[i+1]-U[i]))[:, None]; b = ((y-SY[j])/(SY[j+1]-SY[j]))[:, None]; return (smap(U[i], SY[j])*(1-a)+smap(U[i+1], SY[j])*a)*(1-b)+(smap(U[i], SY[j+1])*(1-a)+smap(U[i+1], SY[j+1])*a)*b
def oneseat(c, s):
    def zb(x, y):   # the seat's back: border, panel and tunnel lie on this one surface, level round the hole
        w = np.interp(y, SY, SW_)*.955; a = np.minimum(.10, .8*w); return np.interp(y, SY, SR)-.004+.012*(1-np.clip((np.abs(x)-a)/(w-a), 0, 1)**2)*np.clip((.537-y)/.06, 0, 1)
    n0 = len(c.L); add = c.add; M = Fr((s*.350, 0, 0)); u_ = c.sheet.uv['perf']; S = c.sheet.size_m['perf']
    hole = poly([(-.097, .266), (.097, .266), (.088, .330), (.055, .350), (-.055, .350), (-.088, .330)], [.022, .022, .02, .05, .05, .02], 3); hu = np.stack([hole[:, 0]/np.interp(hole[:, 1], SY, SH)*UB, hole[:, 1]], 1); hu[:, 0] = np.clip(hu[:, 0], -.52, .52)
    for y0, y1, v0 in ((SY[0], .06, 0.), (.06, SY[-1], 0.)):                              # below and above the cross seam: two pieces of cloth
        o = A((-UB, y0), (UB, y0), (UB, y1), (-UB, y1)); yy = SY[(SY > y0+1e-6) & (SY < y1-1e-6)]; ux = (-.575, -.42, -.15, .15, .42, .575); V, F = fill(cuts(o, ux, yy), [hu] if y1 > .3 else (), ux, yy); P = smap(V[:, 0], V[:, 1]); add('Detail', (P, F[:, ::-1], np.stack([u_[0]+(.5+P[:, 0]/S[0])*(u_[2]-u_[0]), u_[1]+(P[:, 1]-y0)/S[1]*.98*(u_[3]-u_[1])], 1)), fr=M, crease=70)
    UU = A(.6, .68, .76, .85, .93, .98, 1.)
    for q in (-1, 1): add('Suede', to(grid(np.array([[smap(q*u, y) for u in UU] for y in SY])), (0, 0, -1)), BLACK, M, 70)
    # round the edge to the back, the back itself, the hole's tunnel
    edge = np.r_[[(-1, y) for y in SY], [(u, SY[-1]) for u in np.linspace(-1, 1, 9)[1:-1]], [(1, y) for y in SY[::-1]]]; e = smap(edge[:, 0], edge[:, 1]); zr = np.interp(e[:, 1], SY, SR); cx = lambda k: e*[k, 1, 1]
    up = np.where(np.abs(edge[:, 0]) < 1, .004, 0)+np.where(e[:, 1] > .53, .002, 0); r1, r2, r3 = cx(1.012), cx(1.012), cx(.955); r1[:, 2] += (zr-e[:, 2])*.22; r2[:, 2] += (zr-e[:, 2])*.72; r1[:, 1] += up; r2[:, 1] += up*.8; r3[:, 1] -= up; r3[:, 2] = np.interp(r3[:, 1], SY, SR)-.004; g = grid(np.array([e, r1, r2, r3])); f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]); m = g[0][g[1]].mean(1); add('Suede', g if (f*(m-A(0, .15, .33)))[:, :2].sum() > 0 else flip(g), SKIRT, M, 70)
    V, F = fill(cuts(np.stack([r3[:, 0], r3[:, 1]], 1)[::-1], ys=SY[2:-1:2]), [hole], (-.13, 0, .13), SY[2:-1:2]); add('Suede', (np.c_[V, zb(V[:, 0], V[:, 1])], F), SKIRT, M, 60)
    a = smap(hu[:, 0], hu[:, 1]); b = np.c_[hole, zb(hole[:, 0], hole[:, 1])]; ctr = a.mean(0); rim = a+(a-ctr)*[.07, .10, 0]-[0, 0, .0032]; g = grid(np.array([a+(a-ctr)*[.10, .15, 0]+[0, 0, .001], rim, a+[0, 0, .004], a*.5+b*.5, b]), cv=True); f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]); m = g[0][g[1]].mean(1); add('Suede', flip(g) if (f*(m-ctr))[:, :2].sum() > 0 else g, (15, 15, 16), M, 60)
    # seams: across under the shoulders, up to the hole, grey thread along the blue
    off = [0, 0, -.0009]; seam(c, M(lies(A(-.6, -.42, -.15, .15, .42, .6), np.full(6, .0485))+off), 'Suede', (17, 34, 66), .0013)
    for q in (-1, 1):
        t = A(.0495, .06, .09, .13, .17, .21, .25, .262); seam(c, M(lies(np.interp(t, [.06, .26], [q*.385, q*.305]), t)+off), 'Suede', (17, 34, 66), .0012); y = SY[:-1]; seam(c, M(smap(np.full(len(y), q*.602), y)+[0, 0, -.0002]), 'Suede', (15, 15, 16), .0016, (1, 0, 0)); seam(c, M(smap(np.full(len(y), q*.6), y)*.5625+smap(np.full(len(y), q*.68), y)*.4375+[0, 0, -.0005]), 'Suede', GREY, .0008, (1, 0, 0))
    # the cushion: along the line from the back to under its front edge
    Q = Wrap([(.195, -.300), (.150, -.2940), (.070, -.2820), (-.020, -.2700), (-.110, -.2610), (-.190, -.2580), (-.240, -.2640), (-.266, -.2840), (-.272, -.3120), (-.262, -.3400), (-.245, -.3620)]); K = np.r_[np.linspace(0, .36, 9), .395, .425, .445, .462, .480, .500, .520, Q.L-.001]; I = lambda k, a, b: np.interp(k, a, b)
    w = lambda k: I(k, [0, .08, .30, .42, .47, Q.L], [.200, .222, .226, .216, .205, .196]); hb = lambda k: I(k, [0, .20, .36, .46, Q.L], [.120, .127, .143, .152, .152]); bo = lambda k: I(k, [0, .05, .15, .27, .37, .44, .48, Q.L], [.022, .045, .056, .054, .036, .014, .003, 0])
    def qmap(u, k):
        u, k = np.asarray(u, float), np.asarray(k, float); a = np.abs(u); x = np.where(a <= UB, a/UB*hb(k), hb(k)+(a-UB)/(1-UB)*(w(k)-hb(k))); h = bo(k)*np.interp(a, [0, .35, .5, .6, .7, .8, .9, .96, 1.], [0, 0, .12, .40, .80, 1., .88, .55, .10])+.006*np.cos(np.clip(a/UB, 0, 1)*pi/2)*np.sin(np.clip(k/Q.L, 0, 1)*pi)-.010*np.clip((a-.9)/.1, 0, 1)**2*(k > .44); return Q(np.stack([np.sign(u)*x, -k, h], -1))
    kk = K[1:-1]; ux = (-.575, -.45, -.2, .2, .45, .575); V, F = fill(cuts(A((-UB, -K[-1]), (UB, -K[-1]), (UB, 0), (-UB, 0)), ux, -kk), (), ux, -kk); P = qmap(V[:, 0], -V[:, 1]); add('Detail', to((P, F, np.stack([u_[0]+(.5+P[:, 0]/S[0])*(u_[2]-u_[0]), u_[1]+np.clip((K[-1]+V[:, 1])/(K[-1]*1.0), 0, 1)*.98*(u_[3]-u_[1])*min(1, K[-1]/S[1])], 1)), (0, 1, 0)), fr=M, crease=70)
    for q in (-1, 1): add('Suede', to(grid(np.array([[qmap(q*u, k) for u in UU] for k in K])), (0, 1, 0)), BLACK, M, 70)
    for q in (-1, 1):
        e = np.array([qmap(q, k) for k in K]); dn = [e+[0, -d, 0]+[q*x, 0, 0] for d, x in ((0, 0), (.020, .004), (.060, .005), (.095, 0))]; dn[-1][:, 1] = np.minimum(dn[-1][:, 1], -.352); dn[-1][:, 1] = np.maximum(dn[-1][:, 1], -.372); dn[2][:, 1] = np.maximum(dn[2][:, 1], -.360); dn[1][:, 1] = np.maximum(dn[1][:, 1], -.358); add('Suede', to(grid(np.array(dn)), (q, 0, 0)), SKIRT, M, 60)
        seam(c, M(np.array([qmap(q*.602, k) for k in K])+[0, .0004, 0]), 'Suede', (15, 15, 16), .0016, (1, 0, 0)); seam(c, M(np.array([qmap(q*.635, k) for k in K])+[0, .0006, 0]), 'Suede', GREY, .0008, (1, 0, 0))
    seam(c, M(np.array([qmap(u, .245) for u in np.linspace(-.6, .6, 9)])+[0, .0006, 0]), 'Suede', (17, 34, 66), .0013)
    # rails, the bar in front, the cover with its levers on the door's side, the buckle in the middle
    for x in (-.170, .170): add('Hard', bar(.034, .500, .070, faces='FUDLR'), (22, 22, 24), Fr(M([x, -.3680, -.0300]), (1, 0, 0), (0, 0, -1)))
    add('Hard', tube(M(A((-.150, -.392, -.18), (-.150, -.396, -.262), (-.130, -.397, -.286), (.130, -.397, -.286), (.150, -.396, -.262), (.150, -.392, -.18))), .0065, 8), (20, 20, 22)); add('Hard', bar(.39, .44, .010, faces='FUDLR'), (20, 20, 22), Fr(M([0, -.357, -.020]), (1, 0, 0), (0, 0, -1)))
    f = Fr.look(M([s*.2310, 0, 0]), (s, 0, 0)); o = poly([(-.215, -.355), (.205, -.375), (.225, -.300), (.150, -.262), (.040, -.292), (-.160, -.312)], [.02, .02, .03, .03, .03, .02], 3); o = o if s < 0 else (o*[-1, 1])[::-1]; add('Hard', plate(o, .022, .005), LOW, f.at(0, 0, .0060), 50)
    add('Hard', sweep(A(*[f([-s*z, y, .0130]) for z, y in ((.030, -.318), (-.080, -.322), (-.165, -.302), (-.205, -.298))]), rect(.012, .030, .005, 2), f.x), (30, 30, 33), None, 50); add('Hard', sweep(A(*[f([-s*z, y, .0130]) for z, y in ((.180, -.290), (.120, -.272), (.060, -.276))]), rect(.012, .024, .005, 2), f.x), (30, 30, 33), None, 50)
    q = M([-s*.2350, -.2550, .1500]); g = Fr.look(q, (0, .25, -1)); add('Hard', rbox(.026, .080, .017, .004), (19, 19, 21), g); add('Detail', key(.018, .024, .003, .0008), fr=Fr.look(g([0, .0405, 0]), g.y, -g.z), sw='red'); return n0
def rear(c):
    """The bench: two blue places with round tops, black in between with the armrest, three belts."""
    add = c.add; u_ = c.sheet.uv['blue']; S = c.sheet.size_m['blue']; B = Wrap([(.905, -.262), (.945, -.200), (1.000, -.085), (1.060, .100), (1.110, .262), (1.140, .350), (1.166, .392), (1.196, .4060), (1.235, .398), (1.280, .372)]); kk = np.linspace(0, B.L, 17)[1:-1]; tp = B.where(.385)
    uv = lambda V: np.stack([u_[0]+(.04+(V[:, 1]-V[:, 1].min())/S[0])*(u_[2]-u_[0]), u_[1]+(.04+(V[:, 0]-V[:, 0].min())/S[1]*.62)*(u_[3]-u_[1])], 1)
    puff = lambda x, k: .016*np.sqrt(np.clip(1-((np.abs(x)-.300)/.190)**2, 0, 1))*np.sin(np.clip(k/(tp+.10), 0, 1)*pi)**.5+.016*np.clip((.100-np.abs(x))/.018, 0, 1)*np.clip((.235-np.abs(k-B.where(.125)))/.03, 0, 1)
    out = A((-.618, -B.L), (.618, -B.L), (.618, 0), (-.618, 0)); xs = (-.52, -.39, -.300, -.21, -.100, -.082, 0, .082, .100, .21, .300, .39, .52); m = [poly([(s*.300-.177, -tp), (s*.300+.177, -tp), (s*.300+.177, -.004), (s*.300-.177, -.004)], [.120, .120, .004, .004], 7) for s in (-1, 1)]
    V, F = fill(cuts(out, xs, -kk), m, xs, -kk); nar = lambda V: np.c_[np.clip(V[:, 0], -np.interp(-V[:, 1], [0, .20, .36], [.560, .585, .618]), np.interp(-V[:, 1], [0, .20, .36], [.560, .585, .618])), V[:, 1]]; V = nar(V); P = B(np.c_[V, puff(V[:, 0], -V[:, 1])]); f = np.cross(P[F[:, 1]]-P[F[:, 0]], P[F[:, 2]]-P[F[:, 0]]); fl = f[:, 2].sum() > 0; add('Suede', (P, F[:, ::-1] if fl else F), BLACK, None, 60)
    for o in m:
        V, F = fill(cuts(o, xs, -kk), (), xs, -kk); P = B(np.c_[V, puff(V[:, 0], -V[:, 1])]); add('Detail', (P, F[:, ::-1] if fl else F, uv(V)), crease=60); q = cuts(o, xs, -kk); seam(c, B(np.c_[q, puff(q[:, 0], -q[:, 1])+.0006]), 'Suede', (15, 15, 16), .0016, (1, 0, 0), True)
        a = np.linspace(o[:, 0].min(), o[:, 0].max(), 9); seam(c, B(np.stack([a, np.full(9, -B.where(.135)), puff(a, B.where(.135))+.0006], 1)), 'Suede', (17, 34, 66), .0013)
    q = cuts(rect(.164, .410, .020, 3, 0, -B.where(.125)), (0,), -kk); seam(c, B(np.c_[q, puff(q[:, 0], -q[:, 1])+.0006]), 'Suede', (14, 14, 15), .0022, (1, 0, 0), True)
    D = Wrap([(.930, -.2560), (.850, -.2510), (.740, -.2440), (.640, -.2410), (.575, -.2450), (.540, -.2600), (.524, -.2900), (.524, -.3300), (.532, -.4200)]); kd = np.linspace(0, D.L, 13)[1:-1]; out = A((-.612, -D.L), (.612, -D.L), (.612, 0), (-.612, 0)); m = [A((s*.300-.177, -D.L+.002), (s*.300+.177, -D.L+.002), (s*.300+.177, -.004), (s*.300-.177, -.004)) for s in (-1, 1)]
    pf = lambda x, k: .014*np.sqrt(np.clip(1-((np.abs(x)-.300)/.190)**2, 0, 1))*np.sin(np.clip(k/D.L*1.15, 0, 1)*pi)**.5; nw = lambda V: np.c_[np.clip(V[:, 0], -np.interp(-V[:, 1], [0, .10, .20], [.555, .575, .612]), np.interp(-V[:, 1], [0, .10, .20], [.555, .575, .612])), V[:, 1]]
    V, F = fill(cuts(out, xs, -kd), m, xs, -kd); V = nw(V); P = D(np.c_[V, pf(V[:, 0], -V[:, 1])]); f = np.cross(P[F[:, 1]]-P[F[:, 0]], P[F[:, 2]]-P[F[:, 0]]); fl = f[:, 1].sum() < 0; add('Suede', (P, F[:, ::-1] if fl else F), BLACK, None, 60)
    for o in m:
        V, F = fill(cuts(o, xs, -kd), (), xs, -kd); P = D(np.c_[V, pf(V[:, 0], -V[:, 1])]); add('Detail', (P, F[:, ::-1] if fl else F, uv(V)), crease=60); a = np.linspace(o[:, 0].min(), o[:, 0].max(), 9); seam(c, D(np.stack([a, np.full(9, -.225), pf(a, .225)+.0006], 1)), 'Suede', (17, 34, 66), .0013)
        for x in (o[:, 0].min(), o[:, 0].max()): seam(c, D(np.stack([np.full(12, x), -np.linspace(.004, D.L-.004, 12), pf(np.full(12, x), np.linspace(.004, D.L-.004, 12))+.0006], 1)), 'Suede', (15, 15, 16), .0016, (1, 0, 0))
    for x, k in ((-.075, 1), (.075, 1), (.120, 0)): g = Fr.look((x, -.2270, .8950), (0, .55, -1)); add('Hard', rbox(.024, .062, .016, .004), (19, 19, 21), g); add('Detail', key(.016, .020, .003, .0008), fr=Fr.look(g([0, .0315, 0]), g.y, -g.z), sw='red')

# ---------------------------------------------------------------- 6. roof, pillars, shelf, floor: laid inside the body as rays from the car's middle line find it
AX = .30                                                                                    # the line x = 0, y = .30; a = degrees up from the side
HALF = [(-.80, -9), (-.53, -12), (-.515, 2), (-.41, 8.8), (-.30, 15.4), (-.20, 20.8), (-.10, 25.2), (0, 27.8), (.10, 29.6), (.322, 30.2), (.312, 15), (.272, -6), (.268, -14), (.328, -14), (.332, 0), (.346, 15), (.362, 30.2), (.70, 30.2), (.80, 26.5), (.90, 21.5), (.98, 13.5), (1.045, 4), (1.06, -8), (1.53, -8), (1.53, 3), (1.50, 6.5), (1.28, 19.5), (1.045, 34), (1.055, 45), (1.07, 60), (1.085, 90), (-.36, 90), (-.355, 70), (-.345, 57), (-.285, 53), (-.265, 42), (-.24, 28), (-.50, 12.3), (-.76, -4.5)]
FIX = [(-.36, 90, .281), (-.345, 60, .322), (-.285, 53, .392), (-.265, 42, .470), (-.24, 28, .582), (-.50, 12.3, .630), (-.65, 3, .655), (-.76, -4.5, .672), (-.80, -9, .675), (-.515, 2.5, .677), (-.53, -12, .690), (-.41, 8.8, .655), (-.30, 15.4, .636), (-.20, 20.8, .626), (-.10, 25.2, .622), (0, 27.8, .620), (.10, 29.6, .622), (.32, 30.2, .624), (.52, 30.2, .624), (.70, 30.2, .622), (.80, 26.5, .624), (.90, 21.5, .628), (.98, 13.5, .638), (1.045, 4, .658), (1.06, -8, .672),
       (.30, 0, .660), (.31, 15, .642), (.30, -14, .690), (1.28, 19.5, .546), (1.50, 6.5, .580), (1.045, 34, .558), (1.055, 45, .456), (1.07, 60, .386), (1.085, 90, .334), (1.20, 10, .600), (1.30, 3, .612), (1.53, -8, .592), (1.30, -8, .622)]
def shell(car):
    """R(z, a): how far the lining stands from the middle line."""
    from scipy.interpolate import RBFInterpolator
    t = Tree(car.tris(lambda k: ('Body_Paint' in k or 'Body_Trim' in k) and not k.startswith('src/'))); g = [(z, a) for z in (-.15, 0, .15, .30, .50, .70, .85, .98) for a in (45, 60, 75, 90)]
    ray = lambda q: t.hit(np.stack([0*q[:, 0], 0*q[:, 0]+AX, q[:, 0]], 1), np.stack([np.cos(rad(q[:, 1])), np.sin(rad(q[:, 1])), 0*q[:, 0]], 1), 3)[0]
    r = ray(A(*g)); P = [(z, a, d-.020) for (z, a), d in zip(g, r) if np.isfinite(d)]+FIX; P = A(*P); f = RBFInterpolator(P[:, :2]*[1, 1/70], P[:, 2], smoothing=2e-5)
    # the front pillars: one evenly bent face (of the second degree) between the windscreen's edge and the door's, moved in until the body is nowhere in front of it
    t_ = np.linspace(0, 1, 40); e1 = np.stack([np.interp(t_, [0, .5, 1], [-.24, -.50, -.76]), np.interp(t_, [0, .5, 1], [28, 12.3, -4.5])], 1); e2 = np.stack([np.interp(t_, [0, .25, .5, .75, 1], [-.10, -.20, -.30, -.41, -.515]), np.interp(t_, [0, .25, .5, .75, 1], [25.2, 20.8, 15.4, 8.8, 2])], 1); q = np.concatenate([e1+(e2-e1)*k for k in np.linspace(0, 1, 9)])
    M = lambda q: (lambda z, a: np.stack([1+0*z, z, a, z*z, z*a, a*a], 1))((q[:, 0]+.45)/.3, (q[:, 1]-10)/20); h = ray(q); cf = np.linalg.lstsq(M(q), f(q*[1, 1/70]), rcond=None)[0]; over = np.where(np.isfinite(h), M(q)@cf-(h-.006), -1); cf[0] -= float(np.clip(np.percentile(over, 99), 0, .03)); print('  front pillars: body in front of the even face by up to %.1f mm, moved in %.1f mm' % (over.max()*1000, np.clip(np.percentile(over, 99), 0, .03)*1000)); front = lambda z, a: smooth(-.12, -.24, z)*smooth(38, 31, a)
    def R(z, a):
        z, a = np.broadcast_arrays(np.asarray(z, float), np.asarray(a, float)); q = np.stack([z.ravel(), np.where(a.ravel() > 90, 180-a.ravel(), a.ravel())], 1); v = f(q*[1, 1/70]); h = ray(q); w = front(q[:, 0], q[:, 1]); return (np.where(np.isfinite(h), np.minimum(v, h-.010), v)*(1-w)+(M(q)@cf)*w).reshape(z.shape)
    return R
def pillar_trims(c, L):
    """One smooth trim over each front pillar: a rounded front edge that reaches the glass's black band, an even face, a seam at the door's rubber. (The lining's own edge ran in steps along the glass.)"""
    Y = A(.30, .36, .42, .48, .53); f = lambda *v: np.polynomial.Polynomial.fit(Y, v, 2); LX, LZ, CX, CZ, EX, EZ = f(.640, .618, .594, .570, .548), f(-.693, -.605, -.515, -.422, -.340), f(.655, .634, .610, .574, .541), f(-.690, -.602, -.510, -.412, -.322), f(.672, .652, .628, .599, .571), f(-.530, -.462, -.374, -.274, -.190); out = []; T = Tree(L)
    from scipy.ndimage import maximum_filter, gaussian_filter
    for s in (-1, 1):
        G = []
        for y in np.linspace(.238, .530, 9):
            l, k, e = A(LX(y), LZ(y)), A(CX(y), CZ(y)), A(EX(y), EZ(y)); d = unit(e-k); n = A(-d[1], d[0]); n = n*np.sign(n@A(-1, .2)); o = .0055
            G.append([[s*x, y, z] for x, z in (l+[-.001, .0065], (l+k)/2+n*.0065+[0, .0025], k+d*.010+n*(o+.0012), k+(e-k)*.35+n*(o+.0025), k+(e-k)*.7+n*(o+.002), e+n*o, e+d*.004+n*(o-.004)-n*.006)])
        G = np.array(G); n = unit(np.cross(np.gradient(G, axis=0), np.gradient(G, axis=1))); n = n*np.sign((n*(A(0, .40, -.15)-G)).sum(-1, keepdims=True)); I, ni = G[:, 1:6], n[:, 1:6]      # everywhere 5 mm in front of the lining under it
        t, h = T.hit((I+ni*.04).reshape(-1, 3), -ni.reshape(-1, 3), .10); need = np.where((h >= 0) & (t < .045), .045-t, 0).reshape(I.shape[:2]); d = np.maximum(gaussian_filter(maximum_filter(need, 3, mode='nearest'), .8, mode='nearest'), need); print('  pillar trim', s, 'comes in by up to %.1f mm' % (d.max()*1000)); G[:, 1:6] += ni*np.minimum(d, .02)[..., None]; G[:, 6:] += ni[:, 4:]*np.minimum(d, .02)[:, 4:, None]
        G = np.concatenate([G, G[-1:]-n[-1:]*.012+[0, .005, .002]]); q = grid(G); t = q[0][q[1]]; w = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); t = t if (w*(A(0, .40, -.15)-t.mean(1))).sum() > 0 else t[:, ::-1]; c.raw('Hard', t, POST, 62, 'pillar'); out.append(t)
    return np.concatenate(out)
def body(c, car):
    add = c.add; R = shell(car); at = lambda q, dr=0: (lambda r, k: np.stack([r*np.cos(k), AX+r*np.sin(k), q[:, 0]], 1))(R(q[:, 0], q[:, 1])+dr, rad(q[:, 1])); full = poly(HALF); V, F = fill(full*[1, .05], (), np.arange(-.7, 1.5, .1), .05*A(-2, 6, 14, 22, 36, 45, 55, 66, 78)); V = V*[1, 20.]; P = at(V)   # (the kit fills within 9 units: angles go in as a twentieth)
    P[V[:, 1] > 89.9, 0] = 0; f = np.cross(P[F[:, 1]]-P[F[:, 0]], P[F[:, 2]]-P[F[:, 0]]); m = P[F].mean(1); F = F[:, ::-1] if (f*(A(0, AX, 0)-m))[:, :2].sum() < 0 else F; Q = P*[-1, 1, 1]; g = join((P, F), (Q, F[:, ::-1])); k = smooth(24, 40, np.r_[V[:, 1], V[:, 1]])[:, None]; col = A(*POST)*(1-k)+A(*LINER)*k; PV, PF = g; m = PV[PF].mean(1); h_ = np.degrees(np.arctan2(m[:, 1]-AX, np.abs(m[:, 0]))); fp = (m[:, 2] < -.22) & (h_ < 36); new = pillar_trims(c, PV[PF[m[:, 2] < -.05]])
    q = PV[PF].reshape(-1, 3); t, hh = Tree(new).hit(q, unit(A(0, .40, -.15)-q), .030); fp_ = fp & ~((hh >= 0) & (t < .030)).reshape(-1, 3).all(1); print('  pillar lining under the new trims left out: %d faces' % (fp.sum()-fp_.sum())); add('Suede', (PV, PF[~fp]), col, None, 60, tag='lining'); add('Hard', (PV, PF[fp_]), POST, None, 75, tag='lining')
    e = cuts(full, np.arange(-.7, 1.5, .1), (-2, 6, 14, 22, 36, 45, 55, 66, 78)); e2 = np.roll(e, -1, 0); ok = ~((e[:, 1] > 89.9) & (e2[:, 1] > 89.9)) & ~((e[:, 1] < -5.9) & (e2[:, 1] < -5.9) & (abs(e[:, 1]-e2[:, 1]) < 4)); w = np.stack([at(e), at(e2), at(e2, .016), at(e, .016)], 1)[ok]; w[:, 2:, 1] = np.minimum(w[:, 2:, 1], np.interp(w[:, 2:, 2], [-.36, -.25, 0, .4, .9, 1.09], [.590, .620, .672, .700, .684, .640]))
    q = w[:, 2:].reshape(-1, 3); o = q*[0, 0, 1]+[0, AX, 0]; L_ = np.linalg.norm(q-o, axis=1); h = Tree(car.tris(lambda k: any(x in k for x in ('Paint', 'Trim', 'Window')) and not k.startswith('src/'))).hit(o, (q-o)/L_[:, None], 3)[0]; w[:, 2:] = (o+(q-o)*np.where(np.isfinite(h), np.clip((h-.003)/L_, .97, 1), 1)[:, None]).reshape(-1, 2, 3)   # not behind the body
    mid = (e+e2)/2; q = e2-e; ln = np.hypot(q[:, 0], q[:, 1]/70)+1e-9; o2 = np.stack([q[:, 1]/70/ln*.004, -q[:, 0]/ln*.004*70], 1); area = (e[:, 0]*e2[:, 1]-e2[:, 0]*e[:, 1]).sum(); o2 = o2*np.sign(area); away = (at(mid+o2)-at(mid))[ok]; nw = np.cross(w[:, 1]-w[:, 0], w[:, 2]-w[:, 0]); bad = (nw*away).sum(1) < 0; w[bad] = w[bad][:, ::-1]
    for s in (-1, 1): t = np.concatenate([w[:, [0, 1, 2]], w[:, [0, 2, 3]]]).reshape(-1, 3)*[s, 1, 1]; n = np.arange(len(t)).reshape(-1, 3); add('Suede', (t, n if s > 0 else n[:, ::-1]), (24, 24, 26), None, 30, tag='lining')   # the lining's edge, back to the glass
    G = car.P['SeeThrough_Window']; l = comps(G); mz = [np.linalg.norm(G[l == i].reshape(-1, 3).mean(0)-A(0, .1, .1)) for i in range(4)]; [c.glass_band(G[l == min(q, key=lambda i: mz[i])], .014, side=.022, off=.006) for q in ((0, 1), (2, 3))]   # the inner sheet of each
    def ceil(x, z):
        x, z = np.broadcast_arrays(np.asarray(x, float), np.asarray(z, float)); y = np.full(x.shape, .60)
        for _ in range(12): a = np.degrees(np.arctan2(y-AX, np.abs(x)+1e-9)); y = AX+R(z, a)*np.sin(rad(a))
        return y
    U = Fr((0, 0, 0), (1, 0, 0), (0, 0, 1)); hang = lambda o, d, dep, bev, col, xs=(), ys=(), holes=(): add('Suede', move(plate(o, dep, bev, holes, 1, None, xs, ys, bend=lambda x, z: -ceil(x, z)+d), U), col, None, 60)   # flat things under the roof, d below it
    for s in (-1, 1):
        o = poly([(s*.115, -.312), (s*.500, -.245), (s*.520, -.110), (s*.115, -.150)][::s], .030, 4); hang(o, .024, .015, .006, LINER, (s*.2, s*.3, s*.4), (-.27, -.21, -.15)); q = np.stack([s*np.linspace(.150, .468, 5), np.interp(np.linspace(.150, .468, 5), [.150, .300, .468], [-.3036, -.2774, -.2482])], 1); add('Suede', tube(np.stack([q[:, 0], ceil(q[:, 0], q[:, 1])-.0195, q[:, 1]], 1), .0052, 5, (0, 0, 1)), LINER)
        for z in (.02, .62): t = A(-1, -.90, -.60, .60, .90, 1); a = 34.5; r = R(z+.085*t, np.full(6, a))-.006-.020*np.clip(1-np.abs(t)**5, 0, 1); add('Suede', sweep(np.stack([s*r*np.cos(rad(a)), AX+r*np.sin(rad(a)), z+.085*t], 1), rect(.010, .019, .004, 1), (0, 1, 0)), LINER, None, 60)
    o = poly([(-.068, -.300), (.068, -.300), (.076, -.130), (-.076, -.130)], .024, 4); hang(o, .020, .014, .005, (104, 103, 107), (0,), (-.22,)); y = float(ceil(0, -.215))-.0205; n = Fr.look((0, y, -.215), (0, -1, float(ceil(0, -.19)-ceil(0, -.24))/.05*1.), (0, 0, -1)); add('Detail', key(.040, .050, .004, .0015, r=.012), fr=[n.at(-.026, .012, .0025), n.at(.026, .012, .0025)], sw='lamp'); add('Hard', key(.030, .020, .004, .0015, r=.008), (84, 83, 87), [n.at(-.026, -.038, .0028), n.at(.026, -.038, .0028)])
    y = float(ceil(0, .35)); n = Fr.look((0, y-.010, .35), (0, -1, 0), (0, 0, -1)); add('Suede', plate(rect(.120, .070, .012, 3), .012, .004), (104, 103, 107), n); add('Detail', key(.066, .046, .003, .0012, r=.006), fr=n.at(.018, 0, .0022), sw='lamp'); add('Hard', key(.018, .026, .003, .0010), (84, 83, 87), n.at(-.040, 0, .0022))
    c.mirror(Fr.look((0, .5250, -.3180), (.30, -.05, 1)), w=.252, h=.062, d=.034, stem=(0, .572, -.364), part='Detail')
    # the shelf behind the bench, the floor with its sills, mats, the lining in front of the doors and beside the bench
    xs = np.linspace(-1, 1, 7); g = grid(np.array([[[x*(.612-.03*(z > 1.55)), y, z] for x in xs] for z, y in ((1.262, .374), (1.300, .366), (1.45, .350), (1.60, .336), (1.662, .326))])); add('Suede', flip(g) if np.cross(g[0][g[1][0, 1]]-g[0][g[1][0, 0]], g[0][g[1][0, 2]]-g[0][g[1][0, 0]])[1] < 0 else g, (50, 50, 54))
    zy = [(-.850, -.090), (-.838, -.200), (-.805, -.320), (-.752, -.402), (-.690, -.434), (-.500, -.441), (-.200, -.442), (.150, -.442), (.450, -.440), (.800, -.432), (.930, -.425)]; X = [0, .30, .52, .585, .605, .635, .690]; dy = [0, 0, 0, .004, .026, .040, .043]
    for s in (-1, 1): g = grid(np.array([[[s*x, y+(d if z > -.76 else 0), z] for x, d in zip(X, dy)] for z, y in zy])); col = np.array([[NAVY if x < .59 else LOW for x in X] for _ in zy], float).reshape(-1, 3); g = g if np.cross(g[0][g[1][60, 1]]-g[0][g[1][60, 0]], g[0][g[1][60, 2]]-g[0][g[1][60, 0]])[1] > 0 else flip(g); add('Carpet', g, col, None, 50)
    for x, z0, z1, w in ((-.352, -.668, -.235, .400), (.360, -.640, -.235, .390), (-.36, .300, .505, .380), (.36, .300, .505, .380)): f = Fr.look((x, -.4325, (z0+z1)/2), (0, 1, 0), (0, 0, -1)); o = rect(w, z1-z0, .050, 3); add('Carpet', plate(o, .008, .003), MAT, f); add('Carpet', tube(np.c_[inset(o, .004), np.full(len(o), .0004)], .0032, 4, (0, 0, 1), closed=True, caps=False), (13, 13, 14), f)
    for s in (-1, 1):
        kick = grid(np.array([[[s*x, y, z] for x, z in ((.640, -.850), (.668, -.800), (.684, -.765), (.700, -.752))] for y in (-.445, -.25, -.05, .20)])); add('Suede', to(kick, (-s, 0, 0)), SKIRT)
        post = grid(np.array([[[s*x, y, z] for x, z in ((.720, .222), (.676, .232), (.664, .262), (.664, .308), (.676, .338), (.720, .348))] for y in (-.430, -.20, .05, .262)])); add('Hard', to(post, (-s, 0, 0)), LOW, None, 50)
        G = []
        for y, zb, zd in ((-.440, .930, .860), (-.300, .930, .905), (-.150, .985, .975), (0, 1.040, 1.150), (.100, 1.075, 1.172), (.200, 1.105, 1.186), (.300, 1.140, 1.186), (.400, 1.215, 1.200)): w = np.interp(y, [-.15, .15], [.520, .570]); G.append([[s*w, y, zb+.035], [s*(w+.035), y, zb+.004], [s*(w*.4+.41), y, zb*.6+zd*.4-.010], [s*.690, y, zd+.002], [s*.722, y, zd+.022]])
        add('Suede', to(grid(np.array(G)), (0, 0, -1)), BLACK, None, 60)
        # belts: grey cover high on the pillar, the strap down to the sill, the tongue
        a = rad(13.); r = float(R(.305, 13.)); p = A(s*(r-.012)*np.cos(a), AX+(r-.012)*np.sin(a), .300); b = A(74, 77, 88); add('Hard', rbox(.026, .060, .046, .009, 1), (104, 103, 107), Fr.look(p, (-s, -.2, 0))); belt(c, [p+[-s*.004, -.022, -.006], (s*.622, .250, .272), (s*.640, .050, .262), (s*.646, -.180, .262), (s*.640, -.395, .270)], col=b*.62, part='Suede', nrm=(0, 0, 1)); add('Detail', bar(.052, .034, .003, faces='FBUDLR'), fr=Fr.look((s*.631, .060, .2570), (-s, 0, -.25)), sw='satin'); add('Hard', bar(.056, .020, .007, .002), (20, 20, 22), Fr.look((s*.6300, .0850, .2560), (-s, 0, -.25)))
        q = A(s*.545, .4150, 1.190); add('Hard', rbox(.070, .034, .060, .012, 1), (104, 103, 107), Fr(q)); belt(c, [q+[0, .004, -.034], (s*.540, .330, 1.110), (s*.535, .150, 1.035), (s*.528, -.060, .965), (s*.520, -.210, .900)], col=b*.62, part='Suede', nrm=(1, 0, 0)); add('Detail', bar(.052, .034, .003, faces='FBUDLR'), fr=Fr.look((s*.531, .020, .9830), (0, .3, -1)), sw='satin')
    return R

# ---------------------------------------------------------------- 7. doors
def field(prof, Z, ys):
    """X(z, y): how far in the card stands."""
    from scipy.interpolate import RegularGridInterpolator
    tab = np.array([np.interp(ys, A(*prof(z))[::-1, 1], A(*prof(z))[::-1, 0]) for z in Z]); I = RegularGridInterpolator((Z, ys), tab, bounds_error=False, fill_value=None); return lambda z, y: (lambda q: I(q.reshape(-1, 2)).reshape(q.shape[:-1]))(np.stack(np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)), -1))
def inside(car, D, s, prof, ya, hold, top, gap=.0050):
    """The door's black backs stay in the game and keep the old card's shape: the new card stands `gap` in front of them. Not behind the armrest (ya = its height), above it never further in than `top`; behind z = hold the depth stays."""
    from scipy.ndimage import minimum_filter, gaussian_filter
    from scipy.interpolate import RegularGridInterpolator
    zz, yy = np.arange(-.78, 1.22, .012), np.arange(-.42, .304, .010); O = np.array([(s*.45, y, z) for z in zz for y in yy]); t = Tree(car.P[D+'__Body_JambCover']).hit(O, np.tile([float(s), 0, 0], (len(O), 1)), 1.)[0]
    tab = np.where(t < 1, .45+np.where(np.isfinite(t), t, 0), .90).reshape(len(zz), len(yy)); tab = minimum_filter(tab, (7, 3)); k = int(np.argmin(abs(zz-hold))); tab[k:] = np.minimum(tab[k:], tab[k]); h = yy[None]-A(*[float(ya(z)) for z in np.clip(zz, -.66, 1.12)])[:, None]; tab = np.where(h > -.004, np.maximum(tab, top+gap), tab)
    tab = np.where((h <= -.004) & (h > -.060), .69, tab); I = RegularGridInterpolator((zz, yy), gaussian_filter(np.minimum(tab, .72), (2.4, .7)), bounds_error=False, fill_value=.90)
    def new(z): q = A(*prof(z)).reshape(-1, 2); q[:, 0] = np.where(np.arange(len(q)) > 1, np.minimum(q[:, 0], I(np.c_[np.full(len(q), float(z)), q[:, 1]])-gap), q[:, 0]); return [tuple(v) for v in q]
    return new
def frames(c, car):
    """Black trim on the window frames and the triangles behind the outside mirrors: those of the frame's own backs that somebody sees from a seat (and their neighbours), 4 mm further in."""
    J = {D: np.asarray(car.P[D+'__Body_JambCover'], float) for D in ('DR', 'DL', 'DR2', 'DL2')}; rest = np.concatenate([np.asarray(l['p'], float) for l in c.L]+[car.tris(lambda k: ('Window' in k or 'Paint' in k) and not k.startswith('src/'))]); T = Tree(np.concatenate([rest]+list(J.values())))
    a, b = np.meshgrid(np.radians(np.arange(-55, 60, 1.4)), np.radians(np.arange(0, 360, 1.4))); d = np.stack([np.cos(a)*np.sin(b), np.sin(a), -np.cos(a)*np.cos(b)], -1).reshape(-1, 3); see = set()
    for x, y, z in ((.35, .42, .06), (.35, .46, -.06), (.24, .43, .02), (.40, .38, .10), (.36, .40, .86), (.30, .44, .80)):
        for m in (-1, 1): see.update(np.unique(T.hit(np.tile([x*m, y, z], (len(d), 1)), d, 9.)[1]).tolist())
    n0 = len(rest)
    for D, p in J.items():
        s = 1 if D[1] == 'R' else -1; f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); ok = (p[..., 1].min(1) > .19) & (-unit(f)[:, 0]*s > .15); hit = np.array([n0+i in see for i in range(len(p))]) & ok; n0 += len(p)
        _, i = np.unique((p.reshape(-1, 3)*2000).round().astype(int), axis=0, return_inverse=True); i = i.reshape(-1, 3); near = np.zeros(i.max()+1, bool); near[i[hit]] = True; q = ok & (near[i].sum(1) > 1); v = np.zeros((i.max()+1, 3)); np.add.at(v, i[q].ravel(), np.repeat(f[q], 3, 0))
        back = '2' in D; c.raw({'DR': 'Door_R.Hard', 'DL': 'Door_L.Hard', 'DR2': 'Door_R2.Detail', 'DL2': 'Door_L2.Detail'}[D], p[q]+(unit(v[i[q].ravel()])*.0042).reshape(-1, 3, 3), (255, 255, 255) if back else (20, 20, 22), 40, 'frame')
        if back: c.L[-1]['uv'][:] = c.sheet.sw('black')
def armrest(c, D, X, ya, z0, z1, xi, Z, name='blue', dip=(9, 9)):
    """The blue pad: rises out of the card at the front, ends round at the back."""
    u = c.sheet.uv[name]; S = c.sheet.size_m[name]; sec = A((0, .0040), (.42, .0042), (.775, .0020), (.795, .0016), (.93, -.0060), (1., -.0200), (1., -.0420), (.93, -.0590), (.74, -.0690), (0, -.0740)); G, U = [], []
    for z in Z:
        k = float(np.sin(np.clip((z-z0)/.105, 0, 1)*pi/2)**.8*np.sin(np.clip((z1-z)/.030, 0, 1)*pi/2)**.7); y = float(ya(z)); q = sec*[1, .55+.45*k]; x0 = float(X(z, y-.01))+.003; q[1:3, 1] -= .060*(dip[0] < z < dip[1]); G.append([[x0-(x0-xi)*k*a, y+b, z] for a, b in q]); U.append([[u[0]+(z-z0+.01)/S[0]*(u[2]-u[0]), u[1]+(.10+.13*i/9)/S[1]*(u[3]-u[1])] for i in range(10)])
    g = grid(np.array(G), uv=np.array(U)); f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]])[:, 0].sum(); c.add(D+'.Detail', g if f < 0 else flip(g), crease=60)
def plank(c, D, f, L0, L1, w, slope, holes=(), part=None, sw=None, col=(30, 30, 33), z=0.):
    """The dark plate on top of the pad: pointed in front (y up = forwards)."""
    o = poly([(-w/2, -L1), (w/2, -L1), (w/2, L0*.35), (w*.30, L0*.86), (0, L0), (-w*.36, L0*.80), (-w/2, L0*.30)], [.006, .006, .06, .03, .02, .03, .06], 2); c.add(part or D+'.Hard', plate(o, .010, .003, holes, ys=np.linspace(-L1, L0, 6)[1:-1], bend=slope), col, f, 50, sw=sw)
def pull(c, D, f, slope, y, w, L, col=(18, 18, 20)): o = rect(w, L, .012, 4, 0, y); c.add(D+'.Hard', move(recess(inset(o, -.0004), .030, .004), Fr(f([0, 0, float(slope(0, y))-.003]), f.x, f.y)), col, None, 50); return o
def handle(c, D, f, s=1, front=-1):
    """Dark bowl with a raised frame, the chrome lever with its red mark, a ribbed tail towards the front."""
    o = poly(A((-.062, -.029), (.056, -.030), (.062, .028), (-.050, .028))*s, [.016, .012, .014, .020], 3); H = D+('.Hard' if '2' not in D else '.Detail'); k = dict() if '2' not in D else dict(sw='key'); d = dict(col=(13, 13, 14)) if '2' not in D else dict(sw='black')
    c.add(H, loft([ring3(inset(o, -.0100), -.003), ring3(inset(o, -.0080), .0052), ring3(inset(o, -.0025), .0060), ring3(o, -.001)]), **(k or dict(col=(38, 38, 41))), fr=f, crease=50); c.add(H, recess(o, .018, .005), fr=f, **d)
    t = np.linspace(-1, 1, 6); c.add(D+'.Detail', sweep(f(np.stack([-.002+t*.040, -.007-.004*t*t, .0045*np.cos(t*1.35)-.0045], 1)*s), rect(.0065, .0165, .003, 1), f.y), sw='chrome', crease=60); c.add(D+'.Detail', key(.014, .022, .010, .002), fr=f.at(.040*s, .011*s, -.0045), sw='key'); c.add(D+'.Detail', bar(.0022, .0140, .0005, faces='F'), fr=f.at(.040*s-.0090, .012*s, -.0050), sw='red')
def door(c, car, s):
    n0 = len(c.L); c.m = s; D = 'Door_R' if s*c.side > 0 else 'Door_L'; dy = lambda z: np.interp(z, [-.76, -.5, -.2, 0, .29], [-.022, -.008, .006, .014, .036]); ya = curve([-.66, -.50, -.35, -.20, 0, .21], [.012, .005, -.003, -.011, -.026, -.040])
    z0 = curve([-.39, -.34, -.24, -.14, .16, .24, .29], [-.690, -.728, -.750, -.754, -.752, -.735, -.700]); z1 = curve([-.39, -.34, -.27, -.18, -.05, .12, .20, .29], [-.010, .080, .150, .186, .200, .206, .236, .284])
    def prof(z):
        d = float(dy(z)); k = float(smooth(-.488, -.470, z)*smooth(-.165, -.190, z)); return [(.744, .226+d), (.727, .2275+d), (.707, .220+d), (.6945, .200+d), (.6875, .172+d*.8), (.685, .10), (.684, .03), (.683, -.045), (.680, -.075), (.674, -.098), (.670+.033*k, -.112), (.662+.040*k, -.182), (.656+.002*k, -.190), (.651, -.230), (.645, -.280), (.643, -.320), (.649, -.348), (.668, -.368), (.716, -.384)]
    prof = inside(car, 'DR' if s*c.side > 0 else 'DL', s*c.side, prof, ya, .07, .664)
    T = np.r_[0, .015, .05, .13, .21, .275, .295, .42, .53, .595, .628, .74, .85, .94, .985, 1.]; Zs = np.linspace(-.75, .28, len(T)); rows = len(prof(0)); G = np.zeros((len(T), rows, 3))
    for i in range(rows):
        y = prof(-.3)[i][1]; za, zb = float(z0(y)), float(z1(y))
        for j, t in enumerate(T): z = za+(zb-za)*t; q = prof(z)[i]; e = max(0, 1-t/.03, (t-.975)/.025); G[j, i] = [q[0]+(.730-q[0])*min(e, 1)**2*(q[0] < .73)+(-.50 < z < -.32)*{.10: .028, .03: .018}.get(q[1], 0), q[1], z]   # (room behind the handle's bowl)
    g = grid(G); f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]])[:, 0].sum(); g = g if f < 0 else flip(g); c.add(D+'.Hard', g, tone(g[0], DASH, .10, .15), None, 55); X = field(prof, np.linspace(-.76, .29, 60), np.linspace(-.36, .22, 90))
    ins = poly([(-.618, .032), (-.590, .098), (-.525, .142), (-.400, .158), (.200, .188), (.196, -.030), (-.300, .000), (-.560, .012)][::-1], [.02, .0, .0, .0, .0, .02, .012, .02][::-1], 4); h = Fr.look((float(X(-.398, .090))-.0060, .090, -.398), (-1, 0, 0)); hb = rect(.154, .074, .016, 2, -.3995, .090)
    on_card(c, D, X, ins, .0050, .009, .002, 'blue', nx=8, ny=3, holes=[(hb, .001, 0)]); q = np.r_[ins, ins[:1]]; seam(c, np.stack([X(ins[:, 0], ins[:, 1])-.0060, ins[:, 1], ins[:, 0]], 1), D+'.Hard', (13, 13, 14), .0030, (1, 0, 0), True)
    handle(c, D, h.at(0, 0, .0010), 1.18); tail = poly([(-.474, .056), (-.472, .127), (-.525, .119), (-.573, .092), (-.597, .064), (-.592, .056)], [.004, .004, .03, .03, .008, .008], 3); on_card(c, D, X, tail, .0092, .007, .0012, 'mesh', nx=2, ny=2)
    armrest(c, D, X, ya, -.642, .206, .589, np.r_[-.641, -.632, -.617, -.595, -.57, -.54, -.48, -.40, -.322, -.302, -.196, -.184, -.10, 0, .10, .16, .185, .198, .2055], dip=(-.31, -.19))
    zm = -.360; f = Fr.look((.629, float(ya(zm))+.0068, zm), (0, 1, 0), (0, 0, -1)); slope = lambda x, y: ya(zm-y)-ya(zm); o = pull(c, D, f, slope, -.112, .038, .100); plank(c, D, f, .258, .178, .054, slope, [(o, .004, .002)])
    n, w, L, y0 = ('win4', .050, .140, .118) if s > 0 else ('win1', .040, .046, .105); u = c.sheet.uv[n]; k = np.degrees(np.arctan2(float(slope(0, y0+.05)-slope(0, y0-.05)), .1)); b = Fr(f([0, y0, float(slope(0, y0))+.0008]), f.x, f.y).turn('x', k); W, H = w*1000, L*1000; c.add(D+'.Detail', plate(rect(w*.94, L, .004, 2), .002, .0006, uvbox=(-w/2, -L/2, w/2, L/2, *u)), fr=b, keep=True)
    for x, y, a, h2 in ([(25+q, 80+j*37, 18.8, 28) for q in (-10.4, 10.4) for j in range(2)]+[(25, 27, 22, 20), (15, 50.5, 16, 15), (35, 50.5, 16, 15)] if s > 0 else [(20, 23, 20, 28)]):
        q = (u[0]+(x-a/2)/W*(u[2]-u[0]), u[3]-(y+h2/2)/H*(u[3]-u[1]), u[0]+(x+a/2)/W*(u[2]-u[0]), u[3]-(y-h2/2)/H*(u[3]-u[1])); g = key(a/1000, h2/1000, .006, .0016, q); V = g[0].copy(); V[:, 2] += np.where(V[:, 2] > -.004, V[:, 1]/h2*1000*.0040*(h2 > 25), 0); c.add(D+'.Detail', shift((V, g[1], g[2]), (x-W/2)/1000, (H/2-y)/1000, .0040), fr=b, keep=True)
    edge(c, D+'.Hard', [-.385, -.34, -.27, -.18, -.05, .12, .215], z1, .736, .290)
    # speaker low in front, the pocket's lip, the lamp at the back
    sp = Fr.look((float(X(-.595+.055*np.cos(np.arange(8)*pi/4), -.225+.055*np.sin(np.arange(8)*pi/4)).min())-.0065, -.225, -.595), (-1, 0, .04)); c.add(D+'.Hard', lathe([(.0640, .0005), (.0660, .0060), (.0720, .0085), (.0800, .0055), (.0860, -.020)], 28), (36, 36, 39), sp, 50); c.add(D+'.Detail', pdisc(c, 'mesh', .0645, 28, .98), fr=sp.at(0, 0, .0010))
    lip = poly([(-.505, -.262), (-.170, -.262), (-.156, -.205), (-.170, -.180), (-.505, -.172)], [.02, .03, .02, .015, .01], 3); on_card(c, D, lambda z, y: X(z, y)-.002-.010*np.clip((y+.262)/.09, 0, 1)-.004*np.sin(pi*np.clip((z+.505)/.35, 0, 1)), lip, .0040, .026, .004, None, 'Hard', LOW, 6, 2)
    D2 = 'DR' if s*c.side > 0 else 'DL'; keep_old(c, car, D2, .728); c.m = 1
def edge(c, part, ys, z1, x, zb=None, **k):
    """The black back edge of a door behind its card: no light between the card and the pillar."""
    c.add(part, to(grid(np.array([[[x, y, float(z1(y))-.018], [x, y, zb or float(z1(y))+.092]] for y in ys])), (-1, 0, 0)), **(k or dict(col=(16, 16, 17))))
def keep_old(c, car, D, x0):
    """What the old doors have outside the new card (their edge, seen when the door is open) stays, in black."""
    for k in [k for k in car.P if k.startswith(D+'__Body_Cabin')]:
        p = car.P[k]; ax = np.abs(p[..., 0]); q = (ax.min(1) > x0) & (p[..., 1].max(1) < .24); f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); q |= (p[..., 1].min(1) > .195) & (p[..., 1].max(1) > .235) & (f[:, 0]*np.sign(p[:, 0, 0]) < 0) & ((p[..., 2].max(1) < -.38) | ('2' in D))   # with the triangle behind the outside mirror
        if q.any(): c.raw({'DR': 'Door_R', 'DL': 'Door_L', 'DR2': 'Door_R2', 'DL2': 'Door_L2'}[D]+('.Hard' if '2' not in D else '.Detail'), p[q], (30, 30, 33) if '2' not in D else (255, 255, 255), 40, 'old'); c.L[-1]['uv'][:] = c.sheet.sw('key')
def reardoor(c, car, s):
    n0 = len(c.L); c.m = s; D = 'Door_R2' if s*c.side > 0 else 'Door_L2'; ya = curve([.36, .50, .70, .95, 1.12], [.067, .061, .051, .035, .023]); dy = lambda z: np.interp(z, [.27, .4, .7, 1.0, 1.19], [.005, .012, .027, .042, .050]); z0 = lambda y: .272+.022*smooth(.10, .26, y); z1 = curve([-.40, -.30, -.20, -.10, -.04, .02, .10, .27, .30], [.876, .900, .942, 1.022, 1.092, 1.146, 1.167, 1.180, 1.180])
    def prof(z): d = float(dy(z)); k = float(smooth(.30, .36, z)*smooth(.66, .58, z)); return [(.741, .249+d), (.729, .2505+d), (.713, .243+d), (.7010, .222+d), (.6980, .185+d*.6), (.6985, .08), (.6975, .02), (.6950, -.060), (.690, -.090), (.680+.014*k, -.140), (.668+.022*k, -.200), (.660, -.260), (.656, -.310), (.658, -.350), (.680, -.385), (.740, -.405)]
    prof = inside(car, 'DR2' if s*c.side > 0 else 'DL2', s*c.side, prof, ya, .92, .690)
    T = np.r_[0, .02, .07, .15, .28, .42, .56, .70, .82, .92, .98, 1.]; rows = len(prof(.5)); G = np.zeros((len(T), rows, 3))
    for i in range(rows):
        y = prof(.6)[i][1]; za, zb = float(z0(y)), float(z1(y))
        for j, t in enumerate(T): z = za+(zb-za)*t; q = prof(z)[i]; e = max(0, 1-t/.03, (t-.96)/.04); G[j, i] = [q[0]+(.738-q[0])*min(e, 1)**2*(q[0] < .738)+(.385 < z < .66)*(.6 if z < .45 else 1)*{.08: .026, .02: .014}.get(q[1], 0), q[1], z]
    g = grid(G); f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]])[:, 0].sum(); c.add(D+'.Detail', g if f < 0 else flip(g), sw='vinyl', crease=55); X = field(prof, np.linspace(.26, 1.19, 50), np.linspace(-.38, .24, 80))
    ins = poly([(.372, .020), (.380, .118), (.425, .158), (.560, .172), (1.075, .200), (1.120, .120), (1.060, .000), (.700, .008)], [.02, .03, .04, 0, .02, .06, .02, 0], 4); hb = rect(.130, .064, .014, 2, .492, .104); on_card(c, D, X, ins, .0050, .009, .002, 'blue', nx=6, ny=3, holes=[(hb, .001, 0)]); seam(c, np.stack([X(ins[:, 0], ins[:, 1])-.0060, ins[:, 1], ins[:, 0]], 1), D+'.Detail', r=.0030, up=(1, 0, 0), closed=True); c.L[-1]['uv'][:] = c.sheet.sw('dark'); c.L[-1]['c'][:] = 255
    edge(c, D+'.Detail', [-.39, -.30, -.20, -.10, -.04, .02, .10, .26], z1, .7425, sw='black'); h = Fr.look((float(X(.492, .104))-.0068, .104, .492), (-1, 0, 0)); handle(c, D, h)
    armrest(c, D, X, ya, .350, 1.105, .620, np.r_[.351, .360, .375, .400, .43, .47, .55, .65, .75, .85, .95, 1.03, 1.075, 1.095, 1.1045])
    zm = .560; f = Fr.look((.650, float(ya(zm))+.0068, zm), (0, 1, 0), (0, 0, -1)); slope = lambda x, y: ya(zm-y)-ya(zm); plank(c, D, f, .150, .140, .044, slope, part=D+'.Detail', sw='key'); o = rect(.030, .090, .010, 3, 0, -.078); c.add(D+'.Detail', move(disc(o), Fr(f([0, 0, float(slope(0, -.078))+.0010]), f.x, f.y).turn('x', 0)), sw='black')
    u = c.sheet.uv['win1']; b = Fr(f([0, .040, float(slope(0, .040))+.0010]), f.x, f.y).turn('x', 3); c.add(D+'.Detail', plate(rect(.034, .044, .004, 2), .002, .0006, uvbox=(-.020, -.023, .020, .023, *u)), fr=b, keep=True)
    sp = Fr.look((float(X(.420+.048*np.cos(np.arange(8)*pi/4), -.255+.048*np.sin(np.arange(8)*pi/4)).min())-.0065, -.255, .420), (-1, 0, .02)); c.add(D+'.Detail', lathe([(.0560, .0005), (.0580, .0055), (.0630, .0075), (.0695, .0045), (.0745, -.018)], 26), sw='vinyl', fr=sp, crease=50); c.add(D+'.Detail', pdisc(c, 'mesh', .0565, 26, .86), fr=sp.at(0, 0, .0010)); D2 = 'DR2' if s*c.side > 0 else 'DL2'; keep_old(c, car, D2, .745); c.m = 1

# ---------------------------------------------------------------- all together
def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); c.taken = {}; dash(c); dials(c); stack(c); console(c); wheel(c); pedals(c); [oneseat(c, s) for s in (1, -1)]; rear(c); body(c, car); [door(c, car, s) for s in (1, -1)]; [reardoor(c, car, s) for s in (1, -1)]; frames(c, car)
    eye = [.350, .420, .060]; hide = ['Paint', 'Trim', 'lining']
    c.info.update(cover=['Body_JambCover'], room=((-.80, -.41, -1.02), (.80, .75, 1.45), .70), merge=dict(Leather='Hard', Carpet='Suede'), eye=eye, ref=['Body_Chrome', 'Body_Base', 'Body_Engine', 'Body_Exhaust', 'Body_Grille', 'Body_Lamp', 'SeeThrough_Lens_Clear', 'SeeThrough_Lens_Red', 'SeeThrough_Lens_Orange'],
        old=['Body_CabinCloth', 'Body_CabinDash', 'Body_CabinDetail', 'Body_CabinLeather', 'Body_CabinMetal', 'Body_CabinPillar', 'Body_CabinRoof', 'Body_CabinSuede', 'Body_CabinTrim', 'Body_Carpet', 'SteeringWheel_t22', 'SteeringWheel_t22.001'],
        views=dict(eye=dict(eye=eye, down=12, fov=62), pilA=dict(eye=[.35, .42, .06], at=[.62, .40, -.5], fov=55), pilB=dict(eye=[.35, .42, .06], at=[-.62, .40, -.5], fov=45), game=dict(eye=[.350, .482, .098], down=12, fov=70), console=dict(eye=[.30, .46, .16], at=[.0, -.08, -.42], fov=55), doorR=dict(eye=[.02, .32, -.12], at=[.70, .02, -.24], fov=66), doorL=dict(eye=[.05, .32, -.12], at=[-.70, .02, -.24], fov=66), dash=dict(eye=[0, .44, .28], at=[0, .06, -.60], fov=66), seats=dict(eye=[0, .44, -.52], at=[0, .0, .5], fov=78), rear=dict(eye=[0, .46, .20], at=[0, .0, 1.1], fov=72), roof=dict(eye=[0, .10, .20], at=[0, .62, -.12], fov=95), reardoor=dict(eye=[-.10, .36, .55], at=[.70, .02, .72], fov=70), feet=dict(eye=[.34, .02, .02], at=[.33, -.27, -.75], fov=62), dials=dict(eye=[.35, .33, -.22], at=[.348, .15, -.58], fov=42), top=dict(eye=[0, 2.4, .1], at=[0, 0, .1], fov=52, hide=hide),
            r2=dict(eye=[.86, .38, .17], at=[.27, .045, -.40], fov=64, hide=['Door_R.', 'DR__']), r3=dict(eye=[0, .42, .40], at=[0, .075, -.55], fov=70), r4=dict(eye=[.10, .34, .20], at=[.50, .10, -.36], fov=72), r5=dict(eye=[.22, .33, .12], at=[-.02, -.17, -.38], fov=60),
            sA=dict(eye=[.60, .40, -.50], at=[-.02, .13, .32], fov=64), sB=dict(eye=[-.26, .38, .42], at=[.12, .10, 1.10], fov=74), dR=dict(eye=[-.25, .30, -.20], at=[.70, -.02, -.24], fov=62, only=['Door_R.', 'DR__']), glove=dict(eye=[.45, .34, .20], at=[-.30, .0, -.52], fov=60),
            outR=dict(eye=[2.6, .75, -.5], at=[0, .15, 0], fov=40), outF=dict(eye=[1.1, 1.1, -2.7], at=[0, .2, -.2], fov=40), outB=dict(eye=[1.3, 1.1, 3.0], at=[0, .2, .5], fov=40))); return c
