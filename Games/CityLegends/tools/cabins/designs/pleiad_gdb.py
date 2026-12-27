"""Pleiad GDB (the 2006-07 rally saloon, third face, home market, 6-speed manual, blue suede), driver on the right.
Studied 27 Dec 2026 from photos of the real car (links in the vault note "inside pleiad_gdb"). All numbers in metres."""
import sys
from kit import *
from car import comps
ID = 'pleiad_gdb'
DASH, LOW, DARK, HOLE = (46, 46, 49), (40, 40, 43), (25, 25, 27), (11, 11, 12)
BLACK, SKIRT, LINER, POST = (31, 31, 34), (27, 27, 29), (122, 120, 124), (116, 114, 118)
NAVY, MAT, VINYL, STITCH, GREY = (22, 42, 84), (22, 22, 24), (36, 36, 39), (176, 26, 32), (92, 92, 97)
RED, BLUE, PERF = (255, 52, 40), (36, 72, 134), (38, 78, 146)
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
    s.put('gun', 60, 60, lambda p: noise(p, .02, 8, .02), 1., col=(72, 74, 79), r=.42, m=.35); s.put('sil', 60, 60, lambda p: noise(p, .02, 9, .02), 1., col=(142, 144, 148), r=.42, m=.45); s.put('alu', 40, 40, lambda p: noise(p, .03, 10, .0), 1., col=(176, 178, 182), r=.36, m=.6)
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
            p.box(15, 27, 27, 28.6, (70, 72, 76), .4); [p.dot(17+i*4, 33+j*3, .75, (12, 12, 13)) for i in range(3) for j in range(2)]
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
def seam(c, P, part='Hard', col=(17, 17, 18), r=.0011, up=(0, 1, 0), closed=False): c.add(part, tube(np.asarray(P, float), r, 3, up, closed=closed, caps=False), col)   # a sewn or pressed line
def pdisc(c, name, R, n=28, k=1.):
    """A round piece of a picture, k = how much of the picture's width it takes."""
    o = circle(R, n); u = c.sheet.uv[name]; V, F = disc(o); return V, F, np.stack([(u[0]+u[2])/2+V[:, 0]/R*k*(u[2]-u[0])/2, (u[1]+u[3])/2+V[:, 1]/R*k*(u[3]-u[1])/2], 1)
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
    def where(s, y): return float(np.interp(-y, -s.q[:, 1], s.s))                           # how far along the line this height is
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
COLS = [-.685, -.678, -.668, -.654, -.60, -.546, -.52, -.46, -.40, -.34, -.28, -.23, -.19, -.17, -.155, -.136, -.07, 0, .07, .136, .150, .160, .168, .172, .180, .192, .21, .24, .28, .32, .35, .38, .42, .455, .48, .497, .509, .518, .524, .532, .546, .60, .654, .668, .678, .685]
LIDX = (-.6135, -.6105, -.6085, -.6055)
OPEN = [x for x in COLS if .167 < x < .525]
def face(x):
    """(z, y) down the front: shoulder or hood lip, face, crease, glove box or knee panel."""
    ax = abs(x); zl = float(ZL(x)); yl = float(TOP(x, zl)); h = float(smooth(.150, .180, x)*smooth(.546, .512, x)); m = float(smooth(.160, .142, ax)); sw = float(smooth(.30, .165, -x)) if x < 0 else 0.
    a = A((zl, yl), (zl+.0115, yl-.0085), (-.531, .150), (-.5215+.008*sw, .128), (-.5175+.012*sw, .108), (-.521+.012*sw, .085), (-.531+.012*sw, .062), (-.545+.006*sw, .044), (-.5635, .0345), (-.5405, .0275), (-.5325, .014), (-.530, -.03), (-.545, -.085), (-.575, -.14), (-.62, -.20), (-.68, -.245), (-.77, -.275))
    if h > 0:
        yb = float(YB(x)); zb = -.492-.012*(1-h); yu = min(yl-.015, float(YU(x))); t = np.clip((yl-yu)/(yl-yb), 0, 1); zu = (zl-.008)*(1-t)+zb*t
        b = A((zl, yl), (zl+.0008, yl-.0065), (zu, yu), ((zu+zb)/2, (yu+yb)/2), (zb, yb), (zb-.0035, yb-.013), (-.521, .062), (-.545, .044), (-.5635, .0345), (-.548, .0275), (-.545, .014), (-.545, -.03), (-.553, -.085), (-.582, -.14), (-.62, -.19), (-.68, -.235), (-.77, -.275)); a = a*(1-h)+b*h
    b = A((zl, yl), (zl+.004, yl-.006), (-.5595, .172), (-.545, .150), (-.5190, .108), (-.507, .085), (-.4955, .066), (-.500, .044), (-.52, .0345), (-.52, .0275), (-.52, .014), (-.52, -.03), (-.535, -.085), (-.57, -.14), (-.62, -.20), (-.68, -.245), (-.77, -.275)); a = a*(1-m)+b*m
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
    U = Fr((0, 0, 0), (1, 0, 0), (0, 0, -1)); fx = xs[(xs > -.685) & (xs < .685)]; line = np.r_[[(x, -float(ZL(x))) for x in xs], [(x, -float(ZW(abs(x)))) for x in xs[::-1]]]
    t = np.linspace(0, 1, 9); near = np.stack([-.093+.186*t, -(-.735+.080*np.sin(pi*t)**.8)], 1); far = np.stack([np.linspace(.090, -.090, 7), np.full(7, .747)+.004*np.cos(np.linspace(-1.4, 1.4, 7))], 1); lens = np.r_[near, far]
    G.append(move(plate(line, .0003, 0, [(lens, 0, .003)], xs=fx[::1], ys=(.50, .525, .555, .59, .63, .68, .73, .79, .85), bend=lambda x, y: TOP(x, -y)), U)); g = join(*G); add('Hard', g, tone(g[0], DASH, .12, .16), crease=50)
    # the clock's hollow: the floor falls away from you to an upright dark pane
    zn = curve(near[:, 0], near[:, 1]); d = lambda x, y: -.0305*np.clip((y-zn(np.clip(x, -.0929, .0929)))/np.maximum(.747-zn(np.clip(x, -.0929, .0929)), .004), 0, 1); V2, F2 = fill(lens, (), np.linspace(-.075, .075, 7), (.68, .70, .72)); add('Hard', (np.c_[V2, TOP(V2[:, 0], -V2[:, 1])-.003+d(V2[:, 0], V2[:, 1])], F2), (20, 20, 22), U)
    w = [[(x, float(TOP(x, -y))-.003-k, -y) for k in (0, .015, .0305*(1-(abs(x)/.093)**6))] for x, y in far[::-1]]; add('Hard', grid(np.array(w)[:, ::-1]), (15, 15, 17)); f = Fr.look((0, float(TOP(0, -.747))-.0185, -.7435), (0, .16, 1)); c.screen('seg', 'gdbClock', f, .080, .0165)
    o = poly([(-.150, .642), (.150, .642), (.118, .790), (-.118, .790)], [.02, .02, .016, .016], 4); q = cuts(o, xs=(-.08, 0, .08), ys=(.68, .73)); seam(c, np.c_[q[:, 0], TOP(q[:, 0], -q[:, 1])+.0002, -q[:, 1]], closed=True)
    o = poly([(-.545, .610), (-.200, .600), (-.170, .776), (-.520, .776)], [.035, .02, .02, .05], 5); q = cuts(o, xs=np.linspace(-.5, -.2, 6), ys=(.65, .70)); seam(c, np.c_[q[:, 0], TOP(q[:, 0], -q[:, 1])+.0002, -q[:, 1]], closed=True)
    # both ends closed, the oval outlets for the side windows, the round vents
    for s in (-1, 1):
        q = np.r_[[(z, float(TOP(.685, z))) for z in np.linspace(float(ZW(.685)), float(ZL(.685)), 8)], face(s*.685)[1:]]; V2, F2 = fill(poly(np.stack([-q[:, 0], q[:, 1]], 1))); V3 = np.stack([np.full(len(V2), s*.685), V2[:, 1], -V2[:, 0]], 1); add('Hard', (V3, F2 if s > 0 else F2[:, ::-1]), DASH)
        x, z = s*.60, -.700; f = Fr.look((x, float(TOP(x, z))+.0036, z), (s*.12, 1, .10), (0, 0, -1)); o = circle(.049, 24, ry=.0165); add('Hard', plate(inset(o, -.006), .009, .003, [(o, .004, .001)]), LOW, f); add('Hard', recess(o, .0050, 0), HOLE, f.at(0, 0, -.0005)); add('Hard', bar(.092, .0022, .004, faces='FUD'), LOW, [f.at(0, y, -.0010) for y in (-.0065, .0005, .0075)])
        zf = float(np.interp(.107, face(s*.60)[6:1:-1, 1], face(s*.60)[6:1:-1, 0])); f = Fr.look((s*.60, .107, zf+.003), (-s*.10, .05, 1)); met(c, 'sil', lathe([(.0395, -.004), (.0402, .0040), (.0420, .0062), (.0470, .0052), (.0500, .0015), (.0512, -.006), (.0512, -.024)], 40), f, 40)
        add('Hard', lathe([(0, -.030), (.0397, -.030), (.0397, -.002)], 28), HOLE, f)
        for y in (-.024, -.0125, .0125, .024): wd = 2*np.sqrt(.0385**2-y*y); add('Hard', bar(wd, .0030, .014, faces='FUD'), (30, 30, 33), f.at(0, y, -.004).turn('x', -12))
        for a in (-1, 1): add('Hard', bar(.0245, .0030, .014, faces='FUD'), (30, 30, 33), f.at(a*.0255, 0, -.004).turn('x', -12)); add('Hard', bar(.0020, .066, .006, faces='FLR'), (24, 24, 26), f.at(a*.016, 0, -.017))
        add('Hard', lathe([(.0205, -.0045), (.0225, -.0030), (.0238, -.0045), (.0238, -.012)], 24), (32, 32, 35), f); add('Hard', lathe([(0, .0035), (.0080, .0030), (.0100, .0012), (.0104, -.014)], 18), (38, 38, 41), f)
    # glove box latch: an oval-square hollow with its paddle
    f = Fr.look((-.395, -.022, -.5288), (0, -.03, 1)); o = rect(.086, .040, .012, 3); add('Hard', plate(inset(o, -.0055), .010, .003, [(o, .004, .0015)]), LOW, f.at(0, 0, .0045)); add('Hard', recess(o, .0045, .002), (18, 18, 20), f.at(0, 0, .0038)); add('Hard', plate(rect(.050, .026, .006, 2), .005, .002), (42, 42, 45), f.at(.012, -.003, .0040).turn('x', 5))

# ---------------------------------------------------------------- 2. the three dials
DIAL = Fr.look((.348, .156, -.584), (0, .483, .875)); RM, RS, SX, MY, SY = .0555, .0478, .0985, .0115, -.0115   # rings: middle, sides; where they sit
def dials(c):
    add, D = c.add, DIAL; o = [(x, *face(x)[2][::-1]) for x in OPEN]+[(x, *face(x)[4][::-1]) for x in OPEN[::-1]]; a3 = A(*o)[::-1]                                              # the opening, as the dash has it
    f2 = D.inv(a3)[:, :2]; flo = f2*[.955, .90]+[0, .000]; flo[:, 1] = np.clip(flo[:, 1], -.082, .078); b3 = D(np.c_[flo, np.zeros(len(flo))]); mid = a3+(b3-a3)*.10-D.z*0; lip = a3+(D.o-a3)*.018
    g = grid(np.array([a3, lip-[0, 0, .004], a3+(b3-a3)*.35, a3+(b3-a3)*.72, b3]), cv=True); f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]); m = g[0][g[1]].mean(1); inn = ((D.o+D.z*.04-m)*f).sum(1).sum() > 0; add('Hard', g if inn else flip(g), (30, 30, 32), crease=60)
    add('Hard', disc(flo, 0) if Polygon(flo).exterior.is_ccw else disc(flo[::-1], 0), (15, 15, 17), D)
    k = [(0, MY, RM, 'rev', .0050), (SX, SY, RS, 'spd', .0015), (-SX, SY, RS, 'fue', .0015)]
    for x, y, R, n, z in k:
        met(c, 'sil', lathe([(R-.0075, z-.0005), (R-.0070, z+.0060), (R-.0045, z+.0085), (R-.0010, z+.0060), (R, z-.002), (R, -.001)], 44), D.at(x, y), 40); g = pdisc(c, n, R-.0070, 36, .99); add('Dials', g, fr=D.at(x, y, z+.0008), keep=True)
    for s, r in ((-1, (-.10, .044)), (1, (.10, .044))): add('Hard', disc(circle(.0075, 14, ry=.0036), .0008), (6, 6, 7), D.at(s*.075, .066, .0006))   # two little holes high up
    # the grey plate under the middle ring with its dark strip and the two stalks
    o = poly([(-.0560, -.0590), (.0560, -.0590), (.0500, -.0385), (-.0500, -.0385)], .003, 2); met(c, 'sil', plate(o, .0035, .0008), D.at(0, 0, .0036)); add('Detail', plate(rect(.092, .0100, .002, 2, 0, -.0520), .0012, .0003), fr=D.at(0, 0, .0052), sw='glass')
    for s in (-1, 1): add('Hard', lathe([(0, .017), (.0028, .0165), (.0034, .015), (.0034, 0)], 10), (18, 18, 20), D.at(s*.0555, -.0535, .003).turn('y', s*18))
    needles = dict(rpm=(0, MY, .0375, -126, 0), speed=(SX, SY, .0320, -125, 0), fuel=(-SX-.0155, SY-.0010, .0145, -62, 0), waterCH=(-SX+.0155, SY-.0010, .0145, 127, 0))
    for n, (x, y, L, a, _) in needles.items():
        z = .0095 if n == 'rpm' else .0060; w = .0012 if L > .02 else .0008; g = A([-w, -.006, 0], [w, -.006, 0], [w*.4, L, 0], [-w*.4, L, 0]); bl = (np.r_[g+[0, 0, .0010], g], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); r = rad(-a); R = A([np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1])
        c.add('Needle_'+n, (bl[0]@R+[x, y, z], bl[1]), fr=D, sw='needle', keep=True); k = .0088 if L > .02 else .0062; add('Hard', shift(lathe([(0, z+.0040), (k*.8, z+.0038), (k, z+.0028), (k, 0)], 18), x, y, 0), (40, 40, 43), D, keep=True)
    W, H = .300, .150; X = lambda x: (x+W/2)*1000; Y = lambda y: (H/2-y)*1000                 # the warning lamps this car has, at their real places
    c.lamps(D, W, H, gap=9., left=(X(-.0620), Y(.0420), 8), right=(X(.0620), Y(.0420), 8), high=(X(0), Y(MY+.0225), 6), oil=(X(-.0370), Y(-.0520), 7), abs=(X(-.0220), Y(-.0520), 7), hand=(X(-.0070), Y(-.0520), 7), battery=(X(.0080), Y(-.0520), 7), tc=(X(.0230), Y(-.0520), 7), engine=(X(.0380), Y(-.0520), 7), fuel=(X(-SX-.0040), Y(SY+.0110), 5))
    c.info.update(needles=needles, dial=D, scales=dict(rpm=('redline', '0:-126,9000:126'), speed=('kmh', '0:-125,260:125'), fuel=('share', '0:-134,1:-46'), waterCH=('share', '0:127,1:53')))

# ---------------------------------------------------------------- 3. vents, radio, climate, the lid, the lever's frame: one line from the dash to between the seats
LINE = Wrap([(-.4975, .0630), (-.4770, .0020), (-.4570, -.0580), (-.4365, -.1180), (-.4150, -.1650), (-.3870, -.2050), (-.3570, -.2310), (-.3250, -.2445), (-.2700, -.2530), (-.1900, -.2630)])
_y = [-.2630, -.2530, -.2445, -.2310, -.2050, -.1650, -.1180, -.0580, .0020, .0630]
WI = curve([0, .064, .128, .192, .243, .292, .332, .367, .423, .505], [.1330, .1290, .1245, .1190, .1135, .1070, .1000, .0950, .0900, .0880]); WO = lambda s: WI(s)+.0125
def stack(c):
    add = c.add; VA = Fr.look((0, .124, -.5230), (0, .536, .844)); o = poly([(-.150, -.0605), (.150, -.0605), (.148, .0605), (-.148, .0605)], [.004, .004, .042, .042], 5)
    rv = lambda s: poly([(s*.0215, -.0345), (s*.1290, -.0345), (s*.1290, .0445), (s*.0215, .0445)][::s], [.006, .006, .030, .008] if s > 0 else [.008, .030, .006, .006], 4); hz = rect(.0275, .0800, .004, 2, 0, .0050)
    g = plate(o, .016, .004, [(rv(1), .006, .0025), (rv(-1), .006, .0025), (hz, .005, .0008)], seg=2); met(c, 'sil', g, VA)
    for s in (-1, 1):
        f = VA.at(s*.07525, .0050, -.0045); add('Hard', recess(rect(.1085, .0800, .006, 2), .032, 0), (13, 13, 15), f)
        for i in range(5): add('Hard', bar(.107, .0032, .017, faces='FUD'), (33, 33, 36), f.at(0, -.0395+.0158*(i+.5), -.0015).turn('x', -14))
        for x in np.linspace(-.054, .054, 7)[1:-1]: add('Hard', bar(.0018, .079, .006, faces='FLR'), (20, 20, 22), f.at(x, 0, -.020))
        met(c, 'alu', key(.030, .0062, .010, .0016), f.at(-s*.008, -.0079, .0040)); add('Hard', bar(.034, .0092, .009), (20, 20, 22), f.at(-s*.008, -.0079, .0022))
    picture(c, 'hazard', VA.at(0, .0050, -.0010), .0262, .0788, .003, .006, .0015); add('Hard', recess(inset(hz, -.0004), .008, 0, back=False), HOLE, VA.at(0, 0, -.0045))
    # the dark metal face with the radio and the three round knobs; it runs on in silver down to the lever
    SB = LINE.where(-.1230); SE = LINE.where(-.2440); sy = lambda y: -LINE.where(y); ss = np.linspace(.0015, SB, 8); edge = [(float(WI(s)), -s) for s in ss]; ro = rect(.1820, .1040, .003, 2, 0, -.0660)
    P = A(*[(-x, y) for x, y in edge], *edge[::-1]); g = plate(P, .010, .0015, [(ro, .007, .0012)], ys=-ss[1:-1]); met(c, 'gun', LINE.put(g), None, 50)
    # radio
    m = LINE([0, -.0660, 0]); u, v = LINE([0, -.0150, 0]), LINE([0, -.1170, 0]); up = unit(u-v); N = Fr(m, (1, 0, 0), up); b = rect(.1760, .0980, .003, 2); add('Hard', LINE.put(shift(recess(ro, .010, 0, back=False), 0, 0, -.0060)), (14, 14, 16))
    met(c, 'sil', loft([ring3(inset(ro-[0, -.0660], .0006), -.004), ring3(inset(ro-[0, -.0660], .0010), .0030), ring3(inset(ro-[0, -.0660], .0034), .0036), ring3(b, .0015)]), N, 40)
    din(c, N, 'radio', w=.1750, h=.0972, keys=[(8*.972, (21+i*12)*.953, 21.4, 8.6) for i in range(3)]+[(150*.972, (21+i*12)*.953, 21.4, 8.6) for i in range(3)]+[((42+i*16.2)*.972, 78*.953, 14.6, 11.4) for i in range(6)], lip=.0018)
    for s in (-1, 1): f = N.at(s*.0700, -.0290, .0018); met(c, 'alu', lathe([(0, .0150), (.0085, .0150), (.0098, .0138), (.0105, .0020), (.0118, 0), (.0118, -.001)], 24), f); add('Detail', bar(.0014, .0060, .0008, faces='F'), fr=f.at(0, .0050, .0156), sw='dark')
    c.screen('line', 'gdbLine', *on_pic(N.at(0, 0, .0018), .1750, .0972, 43, 20, 132, 51), glass=False, push=.0016)
    # climate: ribbed rims, printed caps, an orange mark at the top
    for k, (x, y) in enumerate(((-.0770, -.0790), (0, -.0815), (.0770, -.0790))):
        s = LINE.where(y); p = LINE.at(s); n = LINE.out(s); f = Fr.look((x, p[1], p[0]), (0, n[1], n[0])); R = .0262; pr = [(R*.80, .0165), (R*.84, .0178), (R*.92, .0172), (R*.965, .0140), (R*.985, .0030), (R*1.0, 0), (R*1.0, -.002)]; g = lathe(pr, 40); a = np.round(np.arctan2(g[0][:, 1], g[0][:, 0])/(2*pi/40)); q = (g[0][:, 2] > .002) & (g[0][:, 2] < .0150); g[0][q, :2] *= (1-.035*(a[q] % 2))[:, None]; met(c, 'sil', g, f, 35)
        add('Hard', lathe([(R*1.02, .0008), (R*1.13, .0014), (R*1.19, -.001)], 32), (34, 35, 38), f); g = pdisc(c, 'clim%d' % k, R*.80, 28, .97); add('Detail', g, fr=f.at(0, 0, .0162), keep=True); add('Detail', bar(.0022, .0058, .0010, faces='FLRU'), fr=f.at(0, R*.885, .0186), sw='orange')
    s = LINE.where(-.1060); p, n = LINE.at(s), LINE.out(s); f = Fr.look((.0330, p[1], p[0]), (0, n[1], n[0])); [add('Hard', bar(.0110*np.sqrt(1-(y/.0068)**2), .0011, .0005, faces='F'), HOLE, f.at(0, y, .0012)) for y in np.linspace(-.0056, .0056, 5)]
    # silver below, with the curved lid and its small dent
    s0, s1 = SB+.0012, SE; ss = np.linspace(s0, s1, 10); P = A(*[(-float(WI(s)), -s) for s in ss], *[(float(WI(s)), -s) for s in ss[::-1]]); a, b = s0+.0110, s0+.1010; lid = poly([(-.0800, -b), (.0800, -b), (.0880, -a), (-.0880, -a)], [.010, .010, .006, .006], 3)
    met(c, 'sil', LINE.put(plate(P, .010, .0015, [(lid, .004, .0010)], ys=-ss[1:-1])), None, 50); add('Hard', LINE.put(shift(recess(cuts(lid, ys=-ss[1:-1]), .0035, -.0010, back=False), 0, 0, -.0010)), (12, 12, 13))
    q = inset(lid, .0014); dent = circle(.0125, 18, 0, -(a+.0150), ry=.0040); crown = lambda x, y: .0030*np.clip(1-(x/.088)**2, 0, 1); met(c, 'sil', LINE.put(plate(q, .006, .0016, [(dent, .0015, .0008)], xs=(-.05, 0, .05), ys=np.linspace(-b, -a, 7)[1:-1], bend=crown)), None, 50); met(c, 'sil', LINE.put(shift(disc(dent, 0), 0, 0, .0014)))
def console(c):
    add = c.add; add_ = lambda g, s, col, cr=55: add('Hard', g if s > 0 else flip(g), col, crease=cr); ks = np.r_[.0005, .03, .064, .10, .128, .16, .192, .22, .243, .268, .292, .313, .332, .35, .367, .395, .423, .46, LINE.L-.0005]
    far = Wrap([(-.720, .060), (-.750, -.06), (-.790, -.18), (-.800, -.30), (-.760, -.40), (-.660, -.440), (-.500, -.4465), (-.350, -.4470), (-.180, -.4470)]); fk = np.interp(ks, [0, .128, .192, .292, .367, .423, LINE.L], np.array([0, .15, .24, .46, .66, .80, 1.])*far.L)
    for s in (-1, 1):
        w0, w1 = WI(ks), WO(ks); prof = [(-.0030, -.0040, 0), (.0008, .0006, 0), (.0040, .0022, 0), (0, .0016, -.0040), (0, -.0030, 0), (.0008, -.0120, 0)]; G = []
        for j, k in enumerate(ks):
            row = [[s*((w0[j]+dx) if i < 3 else (w1[j]+(dz if i == 3 else dx))), -k, dy] for i, (dx, dy, dz) in enumerate(prof)]; r = LINE(A(*row)); e = r[-1]; fz, fy = far.at(fk[j]); G.append(np.r_[r, [e+(A(s*.1360, fy, fz)-e)*t+A(s*.0045*np.sin(pi*t), 0, 0) for t in (.12, .4, .7, 1.)]])
        g = grid(np.array(G)); g = g if s < 0 else flip(g); add('Hard', g, tone(g[0], LOW, .10, .14), crease=50)
        P = spline([(-.435, -.190), (-.400, -.255), (-.335, -.300), (-.250, -.322), (-.185, -.330)], 14); xs = [np.interp(y, [-.44, -.33, -.19], [.1375, .1240, .1375]) for z, y in P]
    # the lever's frame: a thick brushed plate with six screws
    n = LINE.out(LINE.where(-.2540)); F = Fr.look((0, -.2500, -.2745), (0, n[1], n[0]), (0, 0, -1)); hole = rect(.1290, .1300, .018, 4, 0, .0030); o = poly([(-.0855, -.0820), (.0855, -.0820), (.0905, .0850), (-.0905, .0850)], [.016, .016, .010, .010], 3); met(c, 'alu', plate(o, .010, .0025, [(hole, .010, .0025)], seg=2), F.at(0, 0, .0030)); add('Hard', recess(inset(hole, -.0004), .022, .003), (16, 16, 18), F.at(0, 0, -.0068))
    for x, y in ((-.0755, -.068), (.0755, -.068), (-.0785, .005), (.0785, .005), (-.0805, .072), (.0805, .072)): add('Hard', lathe([(0, .0002), (.0016, .0002), (.0019, .0010), (.0034, .0010), (.0040, -.0004)], 12), (128, 129, 132), F.at(x, y, .0032))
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
    t = k.at(0, 0, .0850); c.add(p, lathe([(0, .0014), (.0120, .0012), (.0134, .0002), (.0136, -.0012)], 26), (158, 160, 164), t, 40)
    for a, b in (((-.0070, -.0050), (-.0070, .0050)), ((-.0010, -.0050), (-.0010, .0050)), ((.0050, -.0050), (.0050, .0050)), ((-.0070, 0), (.0100, 0)), ((.0100, -.0050), (.0100, 0))): a, b = A(*a), A(*b); d = b-a; L = np.linalg.norm(d); c.add(p, bar(L+.0010, .0010, .0004, faces='F'), (24, 24, 26), Fr(t([*(a+b)/2, .0020]), t.x*d[0]+t.y*d[1], -t.x*d[1]+t.y*d[0]), keep=True)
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
    add = c.add; tilt = 22; R = .1875; wh = Fr.look((.350, .1170, -.3020), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); G = .0158
    pad = [(-.60, .02), (-.585, .20), (-.42, .325), (-.21, .395), (0, .415), (.21, .395), (.42, .325), (.585, .20), (.60, .02), (.50, -.14), (.36, -.30), (.285, -.47), (.250, -.62), (-.250, -.62), (-.285, -.47), (-.36, -.30), (-.50, -.14)]
    steering(c, wh, R=R, grip=G, pad=pad, dish=.030, col=(34, 34, 37), padcol=(35, 35, 38), stitch=0, wear=.7, spokes=((180, .27, .29), (0, .27, .29), (270, .52, .50)))
    add('Wheel', lathe([(0, .0072), (.0205, .0070), (.0222, .0062), (.0228, .0042)], 28), (9, 9, 10), wh, 40); add('Wheel', lathe([(.0236, .0046), (.0400, .0050), (.0505, .0038), (.0530, .0022), (.0538, -.0030)], 36), (33, 33, 36), wh, 50); add('Wheel', lathe([(.0545, -.0002), (.0560, .0012), (.0580, .0004), (.0590, -.0040)], 36), (28, 28, 31), wh, 60)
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
        c.add(part, plate(o, .005, .0015, bend=bend), (168, 170, 174), f, 50); c.add(part, shift(flip(disc(o)), 0, 0, -.0052), (40, 40, 42), f)
        for sx, sy, r in studs: c.add(part, lathe([(0, .0040), (r*.75, .0038), (r, .0022), (r*1.08, -.0005)], 14), (17, 17, 18), f.at(sx*w, sy*h, float(bend(0, sy*h))+.0004))
        if arm: a, b = f([0, 0, -.004]), A(*arm); c.add(part, tube([a, (a+b)/2+A(0, -.012, -.028), b], A(*[[.0050, .0100]]*3), 6, (0, 0, 1)), (30, 30, 32))
    seven = [(0, .20, .0088), (0, -.18, .0088), (-.30, .36, .0062), (.30, .36, .0062), (-.33, .02, .0062), (.33, .02, .0062), (-.24, -.38, .0062), (.24, -.38, .0062)]; long = [(0, y, .0076) for y in (-.26, 0, .26)]+[(s*.29, y, .0052) for s in (-1, 1) for y in (-.42, -.13, .13, .42)]
    pad('Pedal_Clutch', .238, -.2850, -.6550, 24, .064, .074, seven, (.238, -.105, -.735)); pad('Pedal_Brake', .335, -.2800, -.6500, 24, .066, .074, seven, (.335, -.105, -.735)); pad('Pedal_Gas', .432, -.3150, -.6850, 30, .046, .142, long, (.432, -.130, -.745)); pad('Hard', .172, -.3550, -.6900, 38, .052, .160, long, None)

# ---------------------------------------------------------------- 5. seats: one shell with the head rest in it and the wide oval hole
SY = A(-.29, -.24, -.17, -.10, -.03, .03, .06, .09, .13, .17, .21, .25, .29, .33, .37, .42, .47, .505, .530, .543)
_t = lambda y, v: curve(y, v)(SY)
SZ, SW_ = _t([-.29, -.22, -.10, 0, .05, .10, .15, .20, .25, .30, .36, .42, .50, .53, .543], [.196, .206, .238, .272, .289, .306, .319, .333, .345, .340, .333, .327, .331, .340, .357]), _t([-.29, -.22, -.10, .05, .15, .21, .25, .30, .35, .42, .48, .52, .543], [.206, .236, .246, .243, .240, .241, .228, .207, .186, .153, .118, .092, .062])
SH, SB_ = _t([-.29, -.10, 0, .04, .08, .13, .17, .21, .25, .30, .35, .42, .48, .52, .543], [.118, .124, .127, .134, .160, .206, .219, .212, .190, .166, .148, .120, .093, .072, .046]), _t([-.29, -.22, -.10, 0, .05, .10, .15, .20, .25, .30, .36, .50, .543], [.030, .066, .098, .100, .092, .074, .054, .042, .030, .020, .014, .010, 0])
SR = _t([-.29, -.10, .06, .22, .33, .45, .52, .543], [.262, .322, .370, .438, .446, .430, .405, .386]); UB = .6
def smap(u, y):
    """Seat back: u -1..1 across (|u| < .6 = the blue middle), y = height -> the point on its front."""
    u, y = np.asarray(u, float), np.asarray(y, float); I = lambda T: np.interp(y, SY, T); a = np.abs(u); hb, w = I(SH), I(SW_); x = np.where(a <= UB, a/UB*hb, hb+(a-UB)/(1-UB)*(w-hb))
    k = np.interp(a, [0, .30, .45, .60, .70, .80, .90, .96, 1.], [0, 0, .10, .42, .82, 1., .86, .52, .10]); puff = .0050*np.cos(np.clip(a/UB, 0, 1)*pi/2); return np.stack([np.sign(u)*x, y, I(SZ)-I(SB_)*k-puff], -1)
def oneseat(c, s):
    n0 = len(c.L); add = c.add; M = Fr((s*.350, 0, 0)); u_ = c.sheet.uv['perf']; S = c.sheet.size_m['perf']
    hole = poly([(-.079, .264), (.079, .264), (.070, .318), (.040, .331), (-.040, .331), (-.070, .318)], [.018, .018, .02, .04, .04, .02], 4); hu = np.stack([hole[:, 0]/np.interp(hole[:, 1], SY, SH)*UB, hole[:, 1]], 1); hu[:, 0] = np.clip(hu[:, 0], -.52, .52)
    for y0, y1, v0 in ((SY[0], .06, 0.), (.06, SY[-1], 0.)):                              # below and above the cross seam: two pieces of cloth
        o = A((-UB, y0), (UB, y0), (UB, y1), (-UB, y1)); yy = SY[(SY > y0+1e-6) & (SY < y1-1e-6)]; V, F = fill(cuts(o, ys=yy), [hu] if y1 > .3 else (), np.linspace(-.48, .48, 9), yy); P = smap(V[:, 0], V[:, 1]); add('Detail', (P, F[:, ::-1], np.stack([u_[0]+(.5+P[:, 0]/S[0])*(u_[2]-u_[0]), u_[1]+(P[:, 1]-y0)/S[1]*.98*(u_[3]-u_[1])], 1)), fr=M, crease=70)
    UU = A(.6, .66, .72, .78, .84, .90, .95, .98, 1.)
    for q in (-1, 1): g = grid(np.array([[smap(q*u, y) for u in UU] for y in SY])); add('Suede', g if q < 0 else flip(g), BLACK, M, 70)
    # round the edge to the back, the back itself, the hole's tunnel
    edge = np.r_[[(-1, y) for y in SY], [(u, SY[-1]) for u in np.linspace(-1, 1, 9)[1:-1]], [(1, y) for y in SY[::-1]]]; e = smap(edge[:, 0], edge[:, 1]); zr = np.interp(e[:, 1], SY, SR); cx = lambda k: e*[k, 1, 1]
    up = np.where(np.abs(edge[:, 0]) < 1, .004, 0)+np.where(e[:, 1] > .53, .002, 0); r1, r2, r3 = cx(1.012), cx(1.012), cx(.955); r1[:, 2] += (zr-e[:, 2])*.22; r2[:, 2] += (zr-e[:, 2])*.72; r1[:, 1] += up; r2[:, 1] += up*.8; r3[:, 2] = zr-.004; r3[:, 1] -= up; g = grid(np.array([e, r1, r2, r3])); f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]); m = g[0][g[1]].mean(1); add('Suede', g if (f*(m-A(0, .15, .33)))[:, :2].sum() > 0 else flip(g), SKIRT, M, 70)
    V, F = fill(cuts(np.stack([r3[:, 0], r3[:, 1]], 1)[::-1], ys=SY[2:-1:2]), [hole], (-.1, 0, .1), SY[2:-1:2]); add('Suede', (np.c_[V, np.interp(V[:, 1], SY, SR)-.004+.012*(1-np.clip(np.abs(V[:, 0])/.2, 0, 1)**2)], F), SKIRT, M, 60)
    a = smap(hu[:, 0], hu[:, 1]); b = np.c_[hole, np.interp(hole[:, 1], SY, SR)+.006]; ctr = a.mean(0); rim = a+(a-ctr)*[.07, .10, 0]-[0, 0, .0032]; g = grid(np.array([a+(a-ctr)*[.10, .15, 0]+[0, 0, .001], rim, a+[0, 0, .004], a*.5+b*.5, b]), cv=True); f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]); m = g[0][g[1]].mean(1); add('Suede', flip(g) if (f*(m-ctr))[:, :2].sum() > 0 else g, (15, 15, 16), M, 60)
    # seams: across under the shoulders, up to the hole, grey thread along the blue
    off = [0, 0, -.0006]; seam(c, M(smap(np.linspace(-.6, .6, 13), np.full(13, .06))+off), 'Suede', (17, 34, 66), .0013)
    for q in (-1, 1):
        t = np.linspace(.062, .262, 7); seam(c, M(smap(np.interp(t, [.06, .26], [q*.46, q*.255]), t)+off), 'Suede', (17, 34, 66), .0012); y = np.linspace(SY[0], SY[-2], 22); seam(c, M(smap(np.full(22, q*.602), y)+[0, 0, -.0002]), 'Suede', (15, 15, 16), .0016, (1, 0, 0)); seam(c, M(smap(np.full(22, q*.635), y)+[0, 0, -.0003]), 'Suede', GREY, .0008, (1, 0, 0))
    # the cushion: along the line from the back to under its front edge
    Q = Wrap([(.195, -.300), (.150, -.2940), (.070, -.2820), (-.020, -.2700), (-.110, -.2610), (-.190, -.2580), (-.240, -.2640), (-.266, -.2840), (-.272, -.3120), (-.262, -.3400), (-.245, -.3620)]); K = np.r_[np.linspace(0, .36, 9), .395, .425, .445, .462, .480, .500, .520, Q.L-.001]; I = lambda k, a, b: np.interp(k, a, b)
    w = lambda k: I(k, [0, .08, .30, .42, .47, Q.L], [.200, .222, .226, .216, .205, .196]); hb = lambda k: I(k, [0, .20, .36, .46, Q.L], [.120, .127, .143, .152, .152]); bo = lambda k: I(k, [0, .05, .15, .27, .37, .44, .48, Q.L], [.022, .045, .056, .054, .036, .014, .003, 0])
    def qmap(u, k):
        u, k = np.asarray(u, float), np.asarray(k, float); a = np.abs(u); x = np.where(a <= UB, a/UB*hb(k), hb(k)+(a-UB)/(1-UB)*(w(k)-hb(k))); h = bo(k)*np.interp(a, [0, .35, .5, .6, .7, .8, .9, .96, 1.], [0, 0, .12, .40, .80, 1., .88, .55, .10])+.006*np.cos(np.clip(a/UB, 0, 1)*pi/2)*np.sin(np.clip(k/Q.L, 0, 1)*pi)-.010*np.clip((a-.9)/.1, 0, 1)**2*(k > .44); return Q(np.stack([np.sign(u)*x, -k, h], -1))
    kk = K[1:-1]; V, F = fill(cuts(A((-UB, -K[-1]), (UB, -K[-1]), (UB, 0), (-UB, 0)), ys=-kk), (), np.linspace(-.48, .48, 7), -kk); P = qmap(V[:, 0], -V[:, 1]); add('Detail', (P, F[:, ::-1] if np.cross(P[F[0, 1]]-P[F[0, 0]], P[F[0, 2]]-P[F[0, 0]])[1] < 0 else F, np.stack([u_[0]+(.5+P[:, 0]/S[0])*(u_[2]-u_[0]), u_[1]+np.clip((K[-1]+V[:, 1])/(K[-1]*1.0), 0, 1)*.98*(u_[3]-u_[1])*min(1, K[-1]/S[1])], 1)), fr=M, crease=70)
    for q in (-1, 1): g = grid(np.array([[qmap(q*u, k) for u in UU] for k in K])); add('Suede', g if q > 0 else flip(g), BLACK, M, 70)
    for q in (-1, 1):
        e = np.array([qmap(q, k) for k in K]); dn = [e+[0, -d, 0]+[q*x, 0, 0] for d, x in ((0, 0), (.020, .004), (.060, .005), (.095, 0))]; dn[-1][:, 1] = np.minimum(dn[-1][:, 1], -.352); dn[-1][:, 1] = np.maximum(dn[-1][:, 1], -.372); dn[2][:, 1] = np.maximum(dn[2][:, 1], -.360); dn[1][:, 1] = np.maximum(dn[1][:, 1], -.358); g = grid(np.array(dn)); add('Suede', g if q > 0 else flip(g), SKIRT, M, 60)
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
    add = c.add; u_ = c.sheet.uv['blue']; S = c.sheet.size_m['blue']; B = Wrap([(.905, -.262), (.945, -.200), (1.000, -.085), (1.060, .100), (1.110, .262), (1.140, .350), (1.166, .392), (1.196, .4060), (1.235, .398), (1.280, .372)]); kk = np.linspace(0, B.L, 17)[1:-1]; tp = B.where(.352)
    uv = lambda V: np.stack([u_[0]+(.04+(V[:, 1]-V[:, 1].min())/S[0])*(u_[2]-u_[0]), u_[1]+(.04+(V[:, 0]-V[:, 0].min())/S[1]*.62)*(u_[3]-u_[1])], 1)
    puff = lambda x, k: .016*np.sqrt(np.clip(1-((np.abs(x)-.322)/.215)**2, 0, 1))*np.sin(np.clip(k/(tp+.10), 0, 1)*pi)**.5+.004*(np.abs(x) < .096)
    out = A((-.618, -B.L), (.618, -B.L), (.618, 0), (-.618, 0)); xs = (-.52, -.41, -.322, -.235, -.12, -.095, 0, .095, .12, .235, .322, .41, .52); m = [poly([(s*.322-.177, -tp), (s*.322+.177, -tp), (s*.322+.177, -.004), (s*.322-.177, -.004)], [.075, .075, .004, .004], 6) for s in (-1, 1)]
    V, F = fill(cuts(out, xs, -kk), m, xs, -kk); nar = lambda V: np.c_[np.clip(V[:, 0], -np.interp(-V[:, 1], [0, .20, .36], [.560, .585, .618]), np.interp(-V[:, 1], [0, .20, .36], [.560, .585, .618])), V[:, 1]]; V = nar(V); P = B(np.c_[V, puff(V[:, 0], -V[:, 1])]); f = np.cross(P[F[:, 1]]-P[F[:, 0]], P[F[:, 2]]-P[F[:, 0]]); fl = f[:, 2].sum() > 0; add('Suede', (P, F[:, ::-1] if fl else F), BLACK, None, 60)
    for o in m:
        V, F = fill(cuts(o, xs, -kk), (), xs, -kk); P = B(np.c_[V, puff(V[:, 0], -V[:, 1])]); add('Detail', (P, F[:, ::-1] if fl else F, uv(V)), None, crease=60); q = cuts(o, xs, -kk); seam(c, B(np.c_[q, puff(q[:, 0], -q[:, 1])+.0006]), 'Suede', (15, 15, 16), .0016, (1, 0, 0), True)
        a = np.linspace(o[:, 0].min(), o[:, 0].max(), 9); seam(c, B(np.stack([a, np.full(9, -B.where(.135)), puff(a, B.where(.135))+.0006], 1)), 'Suede', (17, 34, 66), .0013)
    q = cuts(rect(.176, .430, .018, 3, 0, -B.where(.075)), (0,), -kk); seam(c, B(np.c_[q, np.full(len(q), .0046)]), 'Suede', (14, 14, 15), .0022, (1, 0, 0), True)
    D = Wrap([(.930, -.2560), (.850, -.2510), (.740, -.2440), (.640, -.2410), (.575, -.2450), (.540, -.2600), (.524, -.2900), (.524, -.3300), (.532, -.4200)]); kd = np.linspace(0, D.L, 13)[1:-1]; out = A((-.612, -D.L), (.612, -D.L), (.612, 0), (-.612, 0)); m = [A((s*.322-.177, -D.L+.002), (s*.322+.177, -D.L+.002), (s*.322+.177, -.004), (s*.322-.177, -.004)) for s in (-1, 1)]
    pf = lambda x, k: .014*np.sqrt(np.clip(1-((np.abs(x)-.322)/.215)**2, 0, 1))*np.sin(np.clip(k/D.L*1.15, 0, 1)*pi)**.5; nw = lambda V: np.c_[np.clip(V[:, 0], -np.interp(-V[:, 1], [0, .10, .20], [.555, .575, .612]), np.interp(-V[:, 1], [0, .10, .20], [.555, .575, .612])), V[:, 1]]
    V, F = fill(cuts(out, xs, -kd), m, xs, -kd); V = nw(V); P = D(np.c_[V, pf(V[:, 0], -V[:, 1])]); f = np.cross(P[F[:, 1]]-P[F[:, 0]], P[F[:, 2]]-P[F[:, 0]]); fl = f[:, 1].sum() < 0; add('Suede', (P, F[:, ::-1] if fl else F), BLACK, None, 60)
    for o in m:
        V, F = fill(cuts(o, xs, -kd), (), xs, -kd); P = D(np.c_[V, pf(V[:, 0], -V[:, 1])]); add('Detail', (P, F[:, ::-1] if fl else F, uv(V)), None, crease=60); a = np.linspace(o[:, 0].min(), o[:, 0].max(), 9); seam(c, D(np.stack([a, np.full(9, -.225), pf(a, .225)+.0006], 1)), 'Suede', (17, 34, 66), .0013)
        for x in (o[:, 0].min(), o[:, 0].max()): seam(c, D(np.stack([np.full(12, x), -np.linspace(.004, D.L-.004, 12), pf(np.full(12, x), np.linspace(.004, D.L-.004, 12))+.0006], 1)), 'Suede', (15, 15, 16), .0016, (1, 0, 0))
    for x, k in ((-.075, 1), (.075, 1), (.120, 0)): g = Fr.look((x, -.2270, .8950), (0, .55, -1)); add('Hard', rbox(.024, .062, .016, .004), (19, 19, 21), g); add('Detail', key(.016, .020, .003, .0008), fr=Fr.look(g([0, .0315, 0]), g.y, -g.z), sw='red')
