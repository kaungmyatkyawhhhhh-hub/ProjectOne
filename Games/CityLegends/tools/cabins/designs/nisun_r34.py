"""Horizon R34 (nisun_r34): the Japanese coupe of 1999 with grey dotted cloth, silver plates and the small screen on the dash; driver on the right, 6 gears.
Studied 27 Dec 2026 from photos of right-hand-drive cars (links in the vault note "inside nisun_r34"). All numbers in metres.
No maker's names. The seat cloth is a soft woven dot (offset, low contrast), never a code."""
from kit import *
from car import comps
import sys
from numba import njit
ID = 'nisun_r34'
_B = sys.modules.get('__main__')                                                            # moving pieces the kit has no kind for yet: they borrow a material
for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items():
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])
FONT.update(obl='framdit.ttf')
DASH, HARD, LOW, LEA, SUE, SIDE_, CLO, FLOOR, ROOF, PILL = (50, 51, 55), (46, 47, 51), (38, 39, 42), (36, 36, 39), (66, 70, 77), (68, 72, 79), (76, 80, 87), (27, 27, 30), (142, 142, 141), (34, 34, 37)
W_, KEYC, RED_ = (214, 217, 218), (34, 35, 38), (150, 40, 44)
PLW, PLH = 343., 124.                                                                        # the dial plate in mm
RPM = dict(zip(range(11), (-125, -116, -100, -86, -56, -23, 5, 36, 67, 95, 123)))

# ---------------------------------------------------------------- the picture
def pictures(s):
    def noise(p, much, sx, sy, seed=2):                                                      # streaks or grain over what is drawn already (sx, sy = size of a grain in mm)
        g = np.random.default_rng(seed); a = np.asarray(p.I[0]).astype(float); n = g.normal(0, 1, (max(2, int(p.h/sy)), max(2, int(p.w/sx)))).astype(np.float32); n = np.asarray(Image.fromarray(n).resize(p.I[0].size, Image.BICUBIC)); p.I[0] = Image.fromarray(np.clip(a*(1+much*n[..., None]), 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
    def btn(p, x, y, w, h, t=None, size=2.9, ic=None, col=KEYC): p.box(x-.5, y-.5, x+w+.5, y+h+.5, (10, 10, 11), .5, rad=1.2); p.box(x, y, x+w, y+h, col, .5, rad=.9); p.line([(x+1, y+.4), (x+w-1, y+.4)], .3, (66, 67, 71)); (p.text(x+w/2, y+h/2+.1, t, size, W_, 'narrow') if t else None); ((heat(p, ic, x+w/2, y+h/2, h*.62) if ic in ('front', 'rear', 'fan') else icon(p, ic, x+w/2, y+h/2, h*.66, W_, .5)) if ic else None)
    def heat(p, kind, x, y, h):                                                              # warm air on a windscreen (bow) or a rear window (box): one bold wave, no fine lines
        if kind == 'fan': [p.dot(x+.40*h*np.sin(rad(a)), y-.40*h*np.cos(rad(a)), .27*h, W_) for a in (0, 120, 240)]; p.dot(x, y, .16*h, W_); return
        q = [(-.62, .22), (-.46, -.36), (.46, -.36), (.62, .22)] if kind == 'front' else [(-.56, .22), (-.56, -.38), (.56, -.38), (.56, .22)]; p.line([(x+a*h, y+b*h) for a, b in q], .55, W_); p.line([(x+a*h, y+b*h) for a, b in ((-.10, .55), (.12, .28), (-.12, .02), (.06, -.16))], .8, W_)
    FACE = (25, 26, 29)
    def dials(p):                                                                            # 343 x 124 mm, only the four round faces are cut out of it
        p.box(0, 0, p.w, p.h, (13, 13, 15), .6); o = lambda a: np.array([np.sin(rad(a)), -np.cos(rad(a))])
        def tick(c0, R, a, L, w, col=W_): d = o(a); p.line([c0+d*R, c0+d*(R-L)], w, col)
        c0 = np.array([113., 57.]); p.dot(*c0, 51, FACE, .55); RD = (232, 58, 40)            # revs: crowded below 3, even above
        A_ = [RPM[i] for i in range(11)]
        for i in range(101):
            v = i/10
            if v < 3 and i % 5: continue
            if v >= 3 and i % 2: continue
            a = float(np.interp(v, range(11), A_)); big = i % 10 == 0; tick(c0, 48.6, a, 6.6 if big else 3.4, 1.15 if big else .6, RD if v >= 8 else W_)
        for i in range(11): r = 36.5 if i > 2 else 38.5; q = c0+o(RPM[i])*r; p.text(*q, str(i), 6.6 if i > 2 or i == 0 else 4.6, W_, 'obl')
        p.text(113, 41.5, 'x1000r/min', 3.9, W_, 'obl')
        for q in ((100, 57), (126, 57)): p.dot(*q, 1.6, (15, 15, 17)); p.ring(*q, 1.7, .3, (60, 61, 65))
        p.poly([(87, 84), (139, 84), (133, 95.5), (124, 102), (113, 104), (102, 102), (93, 95.5)], (17, 18, 20)); p.line([(87, 84), (139, 84), (133, 95.5), (124, 102), (113, 104), (102, 102), (93, 95.5), (87, 84)], .35, (74, 75, 79)); pc = np.array([113., 78.])   # oil pressure
        for i in range(9): tick(pc, 24.5, 180+48-12*i, 4.2 if i % 4 == 0 else 2.6, .9 if i % 4 == 0 else .5)
        for t, q in (('0', (95.5, 89)), ('4', (115.8, 92.5)), ('8', (131.5, 89))): p.text(*q, t, 4.8, W_, 'obl')
        p.text(125.6, 86.4, 'kg/cm2', 2.2, W_, 'obl'); p.line([pc+o(181)*8, pc+o(181)*23], 1.2, (232, 62, 40))
        c0 = np.array([231., 57.]); p.dot(*c0, 51, FACE, .55)                                # speed: even, 0 to 180
        for i in range(37): tick(c0, 48.6, -125+250*i/36, 6.8 if i % 4 == 0 else 3.6, 1.15 if i % 4 == 0 else .6)
        for i in range(10): q = c0+o(-125+250*i/9)*(35.6 if i not in (4, 5, 6) else 36.6); p.text(*q, str(i*20), 6.0, W_, 'obl')
        p.text(231, 41.5, 'km/h', 3.9, W_, 'obl')
        for q in ((218, 57), (244, 57)): p.dot(*q, 1.6, (15, 15, 17)); p.ring(*q, 1.7, .3, (60, 61, 65))
        q = [(203, 84.5), (259, 84.5), (262, 90), (246, 101), (216, 101), (200, 90)]; p.poly(q, (17, 18, 20)); p.line(q+q[:1], .35, (74, 75, 79)); p.box(207.5, 86.6, 252, 94.6, (142, 150, 140), .2, rad=.8); p.text(209.4, 91.6, 'ODO', 2.6, (30, 34, 32), 'bold', 'lm'); seg7(p, 224.5, 88., '41870', 5., (30, 34, 32))
        for x, hi, lo, sg, ic in ((32., 'H', 'C', 1, 'temp'), (311., 'F', 'E', -1, 'pump')):
            c1 = np.array([x, 92.5]); p.dot(*c1, 27.6, FACE, .55)
            for i, a in enumerate(np.linspace(50, 130, 5)): tick(c1, 25.6, sg*a, 6. if i % 4 == 0 else 3.6, 1.1 if i % 4 == 0 else .6)
            p.text(x+sg*9.4, 77.6, hi, 5.4, W_, 'obl'); p.text(x+sg*9.4, 108.6, lo, 5.4, W_, 'obl'); icon(p, ic, x+sg*8.6, 85.6, 5.0, W_, .5)
    s.put('dials', PLW, PLH, dials, 2.5)
    s.put('silver', 120, 50, lambda p: (p.box(0, 0, p.w, p.h, (176, 175, 173), .40, .75), noise(p, .030, .7, 9, 4), noise(p, .02, 9, 14, 5)), 1.6)
    s.put('taupe', 60, 30, lambda p: (p.box(0, 0, p.w, p.h, (128, 124, 116), .42, .7), noise(p, .028, .8, 8, 6)), 1.4)
    def mfd(p):                                                                              # the face inside the pod: sleeping screen left (the game draws on it), lamp, round key, knob
        p.box(0, 0, p.w, p.h, (30, 31, 34), .55); p.frame(2.5, 1.5, 158, 83.5, 1.4, (42, 43, 47), .5, rad=5); p.box(4, 3, 156.5, 82, (22, 23, 25), .5, rad=4); p.box(15.6, 9., 143.6, 81., (8, 9, 11), .12)
        p.text(182.5, 11, 'REV.', 3.6, W_, 'narrow'); p.dot(182.5, 18., 2.6, (12, 12, 13)); p.dot(182.5, 18., 1.9, (96, 26, 26), .2); p.dot(170, 33.5, 5.6, (12, 12, 13)); p.dot(170, 33.5, 5., KEYC, .5); p.text(170, 33.6, 'TV', 3.6, W_, 'narrow'); p.text(189, 31.5, 'PUSH', 2.8, W_, 'narrow'); p.text(189, 35.3, 'ENTER', 2.8, W_, 'narrow')
    s.put('mfd', 205, 85, mfd, 1.85)
    for n, t in (('b1', 'DISP'), ('b2', 'RETURN'), ('b3', 'MENU'), ('b4', 'MODE')): s.put(n, 24, 11, lambda p, t=t: (p.box(0, 0, 24, 11, (32, 33, 36), .5), p.text(12, 6.4, t, 4.2, W_, 'narrow')), 1.9)
    def clima(p):                                                                            # 236 x 63 mm: the grey glass is asleep (the game writes clock, fan and degrees), ten keys, the knob with blue and red
        p.box(0, 0, p.w, p.h, (37, 38, 41), .55); p.box(4.5, 4.5, 190, 26, (11, 11, 13), .15, rad=1.5); p.box(44, 7.4, 178, 23.4, (96, 100, 84), .22, rad=.8); p.box(45, 8.4, 177, 22.4, (134, 139, 114), .22)
        p.frame(13, 8, 31, 13.6, .4, W_, rad=2); p.text(22, 10.9, 'RESET', 3., W_, 'narrow'); [(p.frame(x, 17, x+8.4, 22.4, .4, W_, rad=2), p.text(x+4.2, 19.8, t, 3., W_, 'narrow')) for x, t in ((13, 'H'), (22.6, 'M'))]
        p.text(198.5, 6.6, 'PUSH', 2.8, W_, 'narrow'); p.text(198.5, 10.4, 'AMB', 2.8, W_, 'narrow')
        for x, w, a, b in ((18, 24, 'front', 'rear'), (50, 27, 'fan', 'down'), (78, 35, 'MODE', 'A/C'), (114, 29, 'AUTO', 'OFF'), (151, 28, 'car', 'recirc')):
            for y, k in ((31.5, a), (44.6, b)): btn(p, x, y, w, 11.6, k if k.isupper() else None, 4.6, None if k.isupper() else k)
        None; [p.box(x, y, x+1.6, y+3.6, (30, 31, 28) if (x, y) != (83, 49) else (222, 222, 60), .3, rad=.5) for x, y in ((83, 49), (154, 36), (154, 49), (20.5, 49))]
        p.dot(212, 34, 21.6, (24, 25, 27), .5); p.arc(212, 34, 20.2, -142, -14, 1.7, (40, 110, 206)); p.arc(212, 34, 20.2, 14, 142, 1.7, (204, 46, 40))
    s.put('clima', 236, 63, clima, 2.25)
    def radio(p):                                                                            # 180 x 104 mm: tape unit above, disc unit below
        p.box(0, 0, p.w, p.h, (32, 33, 36), .5); p.box(0, 51.4, p.w, 52.4, (6, 6, 7), .7); p.box(2.5, 3, 47, 21, (10, 10, 11), .2, rad=1); p.box(4, 4.4, 45.6, 19.6, (120, 128, 112), .22)
        p.box(54, 3, 126, 17.4, (14, 14, 16), .4, rad=1); p.box(57, 6, 118, 12, (3, 3, 4), .7, rad=.6); btn(p, 129, 5, 15.5, 8.6, None, 3, 'up'); btn(p, 153, 5, 22, 6.4)
        p.text(24, 27.6, 'PLL SYNTHESIZED TUNER', 2.5, (170, 172, 174), 'narrow'); p.line([(4, 25), (47, 25)], .3, (110, 112, 115)); btn(p, 4, 34, 13.5, 8.6, None, 3, 'down'); btn(p, 33, 34, 13.5, 8.6, None, 3, 'up'); p.box(18.2, 33, 32.4, 41, (40, 41, 44), .5, rad=.6); p.text(25.3, 37.2, 'SOUND', 2.5, W_, 'narrow')
        for i, (a, b) in enumerate((('1 <<', '4 |<'), ('2 PROG', '5 B'), ('3 >>', '6 >|'))): btn(p, 51+i*25, 24.4, 22.4, 8.6, a, 4.); btn(p, 51+i*25, 37.4, 22.4, 8.6, b, 4.)
        btn(p, 127, 24.4, 16, 8.6, 'TAPE', 3.8); btn(p, 127, 37.4, 16, 8.6, 'FM/AM', 3.6); p.text(171, 16, 'VOL', 3., W_, 'narrow'); p.text(168, 47.6, 'ON-OFF', 2.8, W_, 'narrow'); p.dot(162.6, 32, 12.6, (16, 16, 18), .5)
        for x, t in ((13.6, 'CD'), (161, 'MD')): p.dot(x, 66, 8.2, (12, 12, 13), .5); p.dot(x, 66, 7.4, KEYC, .5); p.text(x, 66.1, t, 4.4, W_, 'narrow')
        p.box(27, 56.6, 131, 75.6, (15, 15, 17), .4, rad=1); p.box(46, 62, 122, 68.6, (3, 3, 4), .7, rad=.8); p.text(84, 59.4, 'DISC SYSTEM', 2.6, (170, 172, 174), 'narrow'); btn(p, 135, 61, 11, 10.4, None, 3, 'up')
        p.box(3.4, 77.6, 87, 100.4, (7, 7, 9), .08, rad=1); btn(p, 92, 79.6, 36, 9.4); [p.text(x, 84.4, t, 3.6, W_, 'narrow') for x, t in ((97, '-'), (110, 'DISC'), (123, '+'))]; btn(p, 134, 79.6, 39, 9.4); [p.text(x, 84.4, t, 3.6, W_, 'narrow') for x, t in ((140, '|<'), (153.5, 'APS'), (167, '>|'))]
        for x, t in ((92, 'TITLE'), (111, 'RPT'), (134, '<<'), (154.5, '>>')): btn(p, x, 92.4, 17 if x < 130 else 18.5, 8., t, 3.4)
    s.put('radio', 180, 104, radio, 2.35)
    def weave(p):                                                                            # the seat cloth: soft light dots woven in, every second row moved by half; 10 mm repeat
        p.box(0, 0, p.w, p.h, CLO, .92); g = np.random.default_rng(7); M = Image.new('L', p.I[0].size, 0); d = ImageDraw.Draw(M); k = p.k
        for i in range(-1, int(p.w/5)+2):
            for j in range(-1, int(p.h/5)+2):
                if (i+j) % 2: continue
                x, y = i*5., j*5.; d.ellipse([(x-2.0)*k, (y-1.55)*k, (x+2.0)*k, (y+1.55)*k], fill=200)
        M = M.filter(ImageFilter.GaussianBlur(.42*k)); p.I[0].paste(Image.new('RGB', M.size, (132, 137, 145)), (0, 0), M); p.D[0] = ImageDraw.Draw(p.I[0]); noise(p, .045, .7, .7, 9)
    s.put('weave', 110, 110, weave, 2.78)
    def stitch(bg, th, two=False):
        def draw(p): p.box(0, 0, p.w, p.h, bg, .75); [p.line([(x+.9, y), (x+4.4, y+.12)], .95, th, .7) for y in ((2.3, 6.7) if two else (2.5,)) for x in np.arange(0, 100, 5.5556)]
        return draw
    s.put('red', 100, 5, stitch(SUE, (150, 52, 56)), 3.); s.put('redl', 100, 5, stitch(LEA, (156, 36, 42)), 3.); s.put('dark', 100, 5, stitch(LEA, (74, 75, 79)), 3.)
    s.put('hazard', 24, 30, lambda p: (p.box(0, 0, 24, 30, (32, 33, 36), .5), p.box(3, 3, 21, 9, (18, 18, 20), .3, rad=1), icon(p, 'hazard', 12, 18.5, 13, (214, 44, 36), 1.3)), 2.)
    def win(p, four):                                                                        # driver: mirror pad, lock, two windows; the other side: one window
        p.box(0, 0, p.w, p.h, (30, 31, 34), .5, rad=2)
        if four: p.box(3, 4, 37, 34, (18, 18, 20), .4, rad=2); [icon(p, i, x, y, 5.5, W_, .6) for i, x, y in (('up', 20, 9.6), ('down', 20, 28.4), ('left', 9, 19), ('right', 31, 19))]; p.dot(20, 19, 3.6, KEYC); btn(p, 4, 40, 14, 15, None, 3, 'lock'); btn(p, 22, 40, 14, 15, None, 3, 'window'); [btn(p, x, 62, 15.6, 24, None, 3) for x in (3, 21.4)]
        else: btn(p, 5, 8, 18, 26, None, 3); icon(p, 'window', 14, 39, 6, W_, .6)
    s.put('win4', 40, 90, lambda p: win(p, True), 1.8); s.put('win1', 28, 44, lambda p: win(p, False), 1.8)
    s.put('sw', 46, 24, lambda p: (p.box(0, 0, 46, 24, (26, 27, 29), .5, rad=2), btn(p, 2, 2, 20, 20), heat(p, 'rear', 12, 12, 11), btn(p, 24, 2, 20, 20), icon(p, 'beam', 34, 9, 9, W_, .7), p.text(34, 17.5, '0  1  2', 3.2, W_, 'narrow')), 1.8)
    s.put('stk', 46, 9, lambda p: (p.box(0, 0, 46, 9, (24, 24, 26), .5), icon(p, 'wiper', 5, 4.5, 6, W_, .5), [p.text(x, 4.6, t, 3.4, W_, 'narrow') for x, t in ((14, 'OFF'), (22, 'INT'), (29.5, 'LO'), (36, 'HI'), (42, 'M'))]), 2.2); s.put('stl', 46, 9, lambda p: (p.box(0, 0, 46, 9, (24, 24, 26), .5), icon(p, 'beam', 6, 4.5, 6.4, W_, .5), p.text(20, 4.6, 'AUTO', 3.4, W_, 'narrow'), p.dot(31, 4.5, 1.1, W_), p.text(40, 4.6, 'OFF', 3.4, W_, 'narrow')), 2.2)
    s.put('mesh', 40, 40, lambda p: (p.box(0, 0, 40, 40, (27, 28, 30), .8), noise(p, .16, 1.1, 1.1, 11)), 1.5); s.put('redlens', 5, 5, lambda p: p.box(0, 0, 5, 5, (176, 22, 20), .12), 2.); s.put('buckle', 5, 5, lambda p: p.box(0, 0, 5, 5, (206, 34, 40), .35), 2.); s.put('steel', 5, 5, lambda p: p.box(0, 0, 5, 5, (150, 150, 150), .30, .85), 2.); s.put('disc', 5, 5, lambda p: p.box(0, 0, 5, 5, (62, 64, 68), .28, .8), 2.)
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

# ---------------------------------------------------------------- 1. the dash
CX = .3267                                                                                   # middle of the dials and of the wheel
ZW = curve([0, .2, .4, .55, .62, .70, .74], [-.950, -.944, -.910, -.868, -.846, -.796, -.765])   # where the dash meets the windscreen
FACE = [(-.660, .2285), (-.625, .2235), (-.596, .2155), (-.572, .2030), (-.553, .1860), (-.536, .1620), (-.520, .1340), (-.505, .1050), (-.4925, .0800), (-.4860, .0640), (-.4860, .0560)]   # the bulging face, from the soft top down to the seam over the glove box
LIDS = [(-.4925, .0540), (-.4890, .0440), (-.4900, .0250), (-.4990, .0000), (-.5160, -.0300), (-.5420, -.0600), (-.5760, -.0900), (-.6180, -.1200), (-.6680, -.1480), (-.7400, -.1600)]     # glove box and what lies under it
def dash(c):
    add = c.add; F = A(*FACE); L_ = A(*LIDS); XS = np.r_[-.715, -.706, -.690, -.6885, -.628, -.6265, -.56, -.46, -.36, -.27, -.21, -.17, -.125]
    def top(x): w = float(ZW(abs(x))); return A((w-.020, .2300), (w+.004, .2330), (w+.030, .2335), (min(w+.10, -.70), .2320)) if w < -.80 else A((w-.012, .2290), (w-.006, .2300), (w, .2310), (max(w+.02, -.70), .2300))
    def prof(x):                                                                             # the outer end rounds off towards the door
        e = np.clip((abs(x)-.690)/.025, 0, 1)**2; q = np.r_[top(x), F]; q = q.copy(); q[4:, 0] -= .030*e; q[:, 1] -= .012*e*(q[:, 1] > .15)+.0130*float(smooth(-.190, -.163, x))*(x < 0); q[:4, 0] += .022*float(smooth(.655, .690, abs(x)))*np.array([1, 1, .8, .3]); return q
    vent_ = (lambda s: lambda Q: np.all((np.abs(Q[..., 0]-s*.6575) < .0316) & (Q[..., 1] < .187) & (Q[..., 1] > .079), 1))
    for s, xs in ((-1, XS), (1, np.r_[.505, .54, .58, .6265, .628, .6885, .690, .706, .715])):
        P = np.array([[(x, y, z) for z, y in prof(x)] for x in xs]); g = skin(P, [vent_(s)]); g = facing(g, (0, .5, 1)); add('Hard', g, tone(g[0], DASH, .10, .12, 4), crease=60)
        if s > 0: continue
        P = np.array([[(x*(1-.012*(z < -.55)), y, z+.028*smooth(.650, .676, -x)*smooth(.040, .005, y)) for z, y in L_] for x in (-.700, -.690, -.676, -.663, -.650, -.60, -.45, -.30, -.19, -.13)])     # (the end comes forward: the doors' black backs still carry the old panel there); g = facing(grid(P), (0, -.2, 1)); add('Hard', g, tone(g[0], HARD, .09, .12, 5), crease=60)
    P = np.array([[(x, y, z) for z, y in top(x)]+[(x, .2285-.007*(.13 < x < .25), -.660), (x, .2200-.010*(.13 < x < .25), -.615), (x, .200-.010*(.13 < x < .25), -.58)] for x in (-.13, -.05, .05, .13, .20, .30, .40, .46, .51)]); g = facing(grid(P), (0, 1, 0)); add('Hard', g, tone(g[0], DASH, .10, .12, 4), crease=60)
    line = lambda P, w=.0011, col=(17, 17, 19): add('Hard', tube(np.asarray(P), w, 4, (0, 1, 0), caps=False), col)
    fz = lambda y: float(np.interp(y, F[::-1, 1], F[::-1, 0]))
    # airbag lid: its seam runs over the top and down into the face
    q = [(-.555, .2300, -.715), (-.555, .2286, -.655), (-.553, .2080, -.5805), (-.545, .1985, -.5670), (-.40, .1960, -.5640), (-.235, .1985, -.5670), (-.222, .2080, -.5805), (-.215, .2286, -.655), (-.215, .2300, -.715), (-.225, .2322, -.745), (-.38, .2326, -.750), (-.545, .2322, -.745), (-.555, .2300, -.715)]; line(q, .0010)
    # demist slot along the glass, sun sensor
    for x0, x1 in ((-.44, -.02), (.06, .47)): q = np.array([(x, .2345, float(ZW(abs(x)))+.045) for x in np.linspace(x0, x1, 7)]); line(q, .0036, (13, 13, 15)); [line(q+[0, .0008, d], .0012, (40, 41, 45)) for d in (-.0052, .0052)]
    add('Hard', lathe([(0, .0052), (.007, .0046), (.0105, .001), (.0110, -.004)], 14), (20, 20, 22), Fr.look((-.30, .2325, -.800), (0, 1, 0), (0, 0, -1)))
    # glove box: side seams, the handle with its slot
    for x in (-.672, -.176): line([(x, y+.0002, z+.0002) for z, y in L_[:7]], .0012)
    f = Fr.look((-.405, .0170, -.4915), (0, -.28, .96)); o = poly([(-.052, -.015), (.052, -.015), (.056, .015), (-.056, .015)], .005, 3); add('Hard', plate(o, .008, .002, [(rect(.088, .012, .004, 2, 0, -.004), .008, .001)]), (40, 41, 44), f.at(0, 0, .0030)); add('Hard', recess(rect(.088, .012, .004, 2, 0, -.004), .014), (9, 9, 10), f.at(0, 0, .0010))
    for s in (-1, 1): endvent(c, s)
def endvent(c, s):
    """The upright vent at the end of the dash with its little wheel below, the three-cornered demist grille above it."""
    add = c.add; f = Fr.look((s*.6575, .1330, -.5170), (0, .505, .863)).at(0, 0, .0085); W, H = .0625, .1010                     # (stands 8 mm proud: the doors' own black backs reach up to the old face)
    o = poly([(-.0410, -.0830), (.0385, -.0830), (.0415, .0560), (.0370, .0690), (-.0370, .0690), (-.0425, .0560)], [.008, .008, .012, .012, .012, .012], 3)*[s, 1]; o = o if Polygon(o).exterior.is_ccw else o[::-1]; hole = rect(W, H, .004, 2, 0, .0060)
    add('Hard', plate(o, .016, .0035, [(hole, .014, .002), (rect(.040, .0085, .002, 1, 0, -.0655), .005, .0008)], seg=2), LOW, f.at(0, 0, .0045), 50)
    v = f.at(0, .0060, -.0005); add('Hard', recess(rect(W, H, .004, 2), .0042), (9, 9, 10), v); n = 7
    for i in range(n): add('Hard', bar(W-.001, .0034, .017, .0007), (43, 44, 47), v.at(0, -H/2+H/n*(i+.5), .0015).turn('x', -10))
    for x in (-.021, 0, .021): add('Hard', bar(.002, H, .006, faces='FLR'), (17, 17, 19), v.at(x, 0, -.0006))
    add('Hard', key(.017, .012, .010, .002), (54, 55, 59), v.at(0, -H/2+H/n*3.0, .0080)); add('Hard', disc(rect(.040, .0085, .002, 1), 0), (12, 12, 13), f.at(0, -.0655, -.0005)); add('Hard', lathe_x(.0085, .015, 12), (50, 51, 55), f.at(.004*s, -.0655, -.0015)); add('Detail', bar(.0052, .0052, .0004, faces='F'), fr=f.at(-.014*s, -.0655, .0004), sw='grey')
    g = Fr.look((s*.6480, .2205, -.6120), (0, .955, .30), (0, .30, -.955)); q = [(-.0560, -.0190), (.0480, -.0190), (.0400, .0230), (-.0360, .0270)]; r_ = [.006, .008, .010, .014]; o, hl = ccw(poly(q, r_, 3)*[s, 1]), ccw(inner(q, r_, .0070)*[s, 1])
    add('Hard', plate(o, .012, .003, [(hl, .008, .0012)], seg=2), LOW, g.at(0, 0, .0060)); add('Hard', disc(hl, -.004), (9, 9, 10), g.at(0, 0, .0010)); q = Polygon(hl).buffer(-.0003)
    for y in (-.0095, -.0005, .0085): b = q.intersection(LineString([(-.1, y), (.1, y)])).bounds; add('Hard', bar(b[2]-b[0], .0030, .007, .0006), (45, 46, 49), g.at((b[0]+b[2])/2, y+.002, .0022).turn('x', -24))

# ---------------------------------------------------------------- 2. the middle: pod with the small screen, vents, climate, radio
CREST = A((-.660, .2270), (-.605, .2200), (-.560, .2080), (-.526, .1930), (-.504, .1740), (-.487, .1500), (-.4655, .1180), (-.4430, .0820), (-.4180, .0350), (-.3950, -.0120), (-.3700, -.0620), (-.3480, -.1050), (-.3230, -.1380), (-.2850, -.1560), (-.2400, -.1600))   # the two legs that hold it all, seen from the side: (z, y)
LEGX = curve([-.16, -.10, -.05, .035, .10, .16, .20, .23], [.0960, .0965, .1010, .1120, .1210, .1255, .1290, .1330])   # inner edge of a leg at height y
def middle(c):
    add = c.add; C_ = spline(CREST, 24); t = unit(np.gradient(C_, axis=0)); n = np.stack([-t[:, 1], t[:, 0]], 1); n = np.where((n[:, :1]*1+n[:, 1:]*.6) < 0, -n, n)   # n = (z, y) out of the dash
    base = [(-.0010, -.040), (-.0004, -.013), (.0014, -.0055), (.0050, -.0014), (.0100, 0), (.0170, .0004), (.0240, -.0022), (.0295, -.0082), (.0335, -.0180), (.0385, -.0340), (.0480, -.0560), (.0560, -.100)]
    for s in (-1, 1):
        G = []
        for (z, y), (nz, ny) in zip(C_, n):
            xi = float(LEGX(y)); low = smooth(-.02, -.12, y); up = smooth(.185, .225, y); r = []
            for dx, d in base: d = d*(1-.55*up)*(1-.25*low*(dx > .03)); dx = dx*(1+.35*up*(dx > .02)); r.append((s*(xi+dx), y+ny*d, z+nz*d))
            G.append(r)
        g = facing(grid(np.array(G)), (0, .3, 1)); add('Hard', g, tone(g[0], DASH, .10, .10, 6), crease=60)
        # below: the flank of the tunnel, from the leg down to the carpet
        k = np.where(C_[:, 1] < .07)[0]; R = []
        for i in k: x = float(LEGX(C_[i, 1])); z, y = C_[i]; R.append([(s*(x+.0295), y-.0110, z-.0130), (s*(x+.0330), y-.022, z-.022), (s*(x+.0390), min(y-.10, -.12), z-.05), (s*(x+.0480), -.30, min(z-.05, -.30)), (s*(x+.0560), -.410, min(z-.05, -.30))])
        g = facing(grid(np.array(R)), (s, 0, 0)); add('Hard', g, tone(g[0], HARD, .10, .10, 8), crease=60)
        P = np.array([[(s*.150, y, z) for z in (-.80, -.62, -.46)] for y in (.05, -.12, -.28, -.4050)]); add('Carpet', facing(grid(P), (s, 0, 0)), FLOOR)
    # shelf in front of the pod, its fold, the band over the vents
    S = [(-.650, .2185), (-.600, .2140), (-.566, .2030), (-.546, .1970), (-.531, .1910), (-.5215, .1835), (-.5180, .1790), (-.5172, .1762), (-.5130, .1755), (-.5080, .1700), (-.5040, .1640)]
    P = np.array([[(x, y, z) for z, y in S] for x in (-.1330, -.05, .05, .1330)]); g = facing(grid(P), (0, 1, .5)); add('Hard', g, tone(g[0], DASH, .08, .10, 6), crease=38)
    pod(c); vents(c); clima(c); radio(c); ash(c)
def pod(c):
    add = c.add; M = Fr.look((0, .2580, -.5760), (0, .087, .996)); u = c.sheet.uv; out_ = lambda kx, ky, dy=0., r=.026: poly([(-.1255*kx, -.050), (.1255*kx, -.050), (.1240*kx, .0560*ky+dy), (-.1240*kx, .0560*ky+dy)], [.004, .004, r, r], 5)
    ins = poly([(-.1025, -.0425), (.1025, -.0425), (.1025, .0425), (-.1025, .0425)], [.004, .004, .012, .012], 5)
    a = out_(1, 1); rg = [ring3(out_(1.02, .52, .0), -.170), ring3(out_(1.02, .88, .0), -.090), ring3(out_(1.01, .99), -.030), ring3(out_(1, 1), -.006), ring3(inset(a, .0018), -.0014), ring3(inset(a, .0052), .0008), ring3(inset(a, .0090), -.0006), ring3(ins, -.0200)]
    g = loft(np.array(rg)); g = (M(g[0]), g[1]); add('Hard', g, tone(g[0], DASH, .08, .10, 3), None, 50)
    f = M.at(0, 0, -.0230); c.add('Detail', plate(ins, .003, .0004, uvbox=(-.1025, -.0425, .1025, .0425, *u['mfd'])), fr=f.at(0, 0, .0030), keep=True)
    q = f.at(-.0229, -.0025, .0030); add('Hard', plate(rect(.1510, .0800, .006, 3), .006, .0022, [(rect(.1300, .0735, .002, 2, 0, .0004), .006, .0016)], seg=2), (35, 36, 39), q.at(0, 0, .0052), 50)
    c.info['mfd'] = dict(at=q.at(0, .0004, .0005).o.tolist(), face=M.z.tolist(), w=.1280, h=.0720)     # where the game's own small-screen page goes (client/R34Mfd)
    k = f.at(.0795, -.0200, .0030); add('Detail', dye(c, lathe([(.0148, .0075), (.0165, .0088), (.0196, .0074), (.0208, .0040), (.0210, 0)], 32), 'steel'), fr=k); add('Hard', lathe([(0, .0128), (.0052, .0128), (.0078, .0112), (.0085, .0070), (.0125, .0052), (.0150, .0052)], 24), (32, 33, 36), k, 50); [add('Detail', bar(.0009, .0030, .0004, faces='F'), fr=k.turn('z', a).at(0, .0182, .0087), sw='black') for a in (0, 90, 180, 270)]
    k = f.at(.0675, .0090, .0030); add('Hard', lathe([(.0046, .0022), (.0052, .0010), (.0052, 0)], 14), KEYC, k); o = circle(.0046, 14); c.add('Detail', pics(c, 'mfd', shift(disc(o), .0675, .0090, .0022), (-.1025, -.0425, .1025, .0425)), fr=f.at(0, 0, .0030), keep=True)
    for i, nme in enumerate(('b1', 'b2', 'b3', 'b4')):                                       # four keys under the screen, tipped towards the driver
        q = M.at(-.0505+i*.0285+(.0015 if i > 1 else -.0015), -.0440, .0075).turn('x', -24); c.add('Detail', plate(rect(.0270, .0125, .0014, 1), .012, .0014, uvbox=(-.0135, -.00625, .0135, .00625, *u[nme])), fr=q, keep=True)
    add('Hard', bar(.1200, .0100, .016, .001), LOW, M.at(-.0080, -.0485, .0040).turn('x', -24))
def vents(c):
    """Two wide vents, the hazard key on the driver's side of them."""
    add = c.add; f = Fr.look((0, .1435, -.4895), (0, .595, .804)); o = poly([(-.1240, -.0320), (.1240, -.0320), (.1270, .0320), (-.1270, .0320)], .004, 2); W, H = .0905, .0430; xs = (-.0660, .0310)
    add('Hard', plate(o, .020, .0030, [(rect(W, H, .004, 2, x, -.0020), .012, .0022) for x in xs]+[(rect(.0265, .0330, .003, 2, .0975, -.0010), .006, .0012)], seg=2), DASH, f, 50)
    for x in xs:
        v = f.at(x, -.0020, -.0045); add('Hard', recess(rect(W, H, .004, 2), .034), (12, 12, 13), v); n = 5
        for i in range(n): add('Hard', bar(W-.001, .0036, .018, .0008), (45, 46, 50), v.at(0, -H/2+H/n*(i+.5), .0012).turn('x', -12))
        [add('Hard', bar(.0018, H, .005, faces='FLR'), (16, 16, 18), v.at(a, 0, -.020)) for a in np.linspace(-W/2, W/2, 8)[1:-1]]; add('Hard', key(.0230, .0080, .009, .0018), (56, 57, 61), v.at(0, 0, .0052))
    q = f.at(.0975, -.0010, -.0020); u = c.sheet.uv['hazard']; g = key(.0245, .0310, .006, .0016, u); c.add('Detail', g, fr=q.at(0, 0, .0052), keep=True)
SF = Fr.look((0, .0340, -.4275), (0, .451, .892))                                            # the leaning face that carries climate panel and radio: y along it, 0 = its middle
def clima(c):
    add = c.add; W, H = .236, .063; f = SF.at(0, .0590, .0060); u = c.sheet.uv['clima']; X, Y = lambda x: x/1000-W/2, lambda y: H/2-y/1000; o = poly([(-.1130, -.0315), (.1130, -.0315), (.1185, .0315), (-.1185, .0315)], [.006, .006, .004, .004], 2)
    c.add('Detail', plate(o, .024, .0030, uvbox=(-W/2, -H/2, W/2, H/2, *u), seg=2), fr=f, keep=True, crease=50)
    for x, w in ((18, 24), (50, 27), (78, 35), (114, 29), (151, 28)):
        for y in (31.5, 44.6): h = 11.6; q = (u[0]+x/236*(u[2]-u[0]), u[3]-(y+h)/63*(u[3]-u[1]), u[0]+(x+w)/236*(u[2]-u[0]), u[3]-y/63*(u[3]-u[1])); c.add('Detail', shift(key(w/1000, h/1000, .0045, .0012, q), X(x+w/2), Y(y+h/2), .0040), fr=f, keep=True)
    c.look('r34Lcd', font='Arimo', bg=(134, 139, 114), fg=(32, 35, 28), dim=(104, 108, 88), acc=(32, 35, 28), lcd=True); c.screen('climate', 'r34Lcd', *on_pic(f, W, H, 62, 8.6, 176, 22.2), glass=False)
    k = f.at(X(212), Y(34), 0); add('Detail', dye(c, lathe([(.0158, .0030), (.0172, .0022), (.0176, 0)], 28), 'disc'), fr=k); pr = [(0, .0190), (.0112, .0190), (.0132, .0176), (.0142, .0150), (.0150, .0040), (.0152, 0)]; g = lathe(pr, 24); V = g[0].copy(); a = np.arctan2(V[:, 1], V[:, 0]); s = (V[:, 2] > .001) & (V[:, 2] < .018); V[s, :2] *= (1-.05*(np.round(a[s]/(2*pi/24)) % 2))[:, None]; add('Detail', dye(c, (V, g[1]), 'steel'), fr=k, crease=40)
def silver(c, g, box, name='silver'): return pics(c, name, g, box)
def radio(c):
    """The brushed silver plate, two units of one height in it, the round volume knob."""
    add = c.add; W, H = .180, .104; f = SF.at(0, -.0325, 0); u = c.sheet.uv['radio']; X, Y = lambda x: x/1000-W/2, lambda y: H/2-y/1000; o = poly([(-.0985, -.0605), (.0985, -.0605), (.1115, .0600), (-.1115, .0600)], [.003, .003, .002, .002], 2)
    c.add('Detail', silver(c, plate(o, .014, .0014, [(rect(.1830, .1070, .004, 2), .008, .0012)]), (-.112, -.0605, .112, .0600)), fr=f.at(0, 0, .0010)); c.add('Detail', plate(rect(W, H, .002, 2), .010, .0014, uvbox=(-W/2, -H/2, W/2, H/2, *u)), fr=f.at(0, 0, .0030), keep=True)
    keys = [(51+i*25, y, 22.4, 8.6) for i in range(3) for y in (24.4, 37.4)]+[(127, 24.4, 16, 8.6), (127, 37.4, 16, 8.6), (4, 34, 13.5, 8.6), (33, 34, 13.5, 8.6), (129, 5, 15.5, 8.6), (153, 5, 22, 6.4), (135, 61, 11, 10.4), (92, 79.6, 36, 9.4), (134, 79.6, 39, 9.4), (92, 92.4, 17, 8), (111, 92.4, 17, 8), (134, 92.4, 18.5, 8), (154.5, 92.4, 18.5, 8)]
    for x, y, w, h in keys: q = (u[0]+x/180*(u[2]-u[0]), u[3]-(y+h)/104*(u[3]-u[1]), u[0]+(x+w)/180*(u[2]-u[0]), u[3]-y/104*(u[3]-u[1])); c.add('Detail', shift(key(w/1000, h/1000, .0040, .0011, q), X(x+w/2), Y(y+h/2), .0038), fr=f.at(0, 0, .0030), keep=True)
    c.look('r34Line', font='RobotoMono', bg=(120, 128, 112), fg=(30, 34, 28), dim=(96, 102, 88), acc=(30, 34, 28), lcd=True); c.screen('line', 'r34Line', *on_pic(f.at(0, 0, .0030), W, H, 4.4, 4.8, 45.2, 19.2), glass=False)
    k = f.at(X(162.6), Y(32), .0030); add('Detail', dye(c, lathe([(0, .0150), (.0088, .0150), (.0102, .0136), (.0108, .0020), (.0116, 0)], 24), 'steel'), fr=k, crease=40); [add('Detail', lathe([(.0072, .0042), (.0082, .0034), (.0084, 0)], 18), fr=f.at(X(x), Y(66), .0030), sw='key') for x in ()]
    for y0, h in ((9., 6.), (65.3, 6.6)): add('Hard', bar(.0600 if y0 < 20 else .0750, h/1000*.55, .0006, faces='F'), (4, 4, 5), f.at(X(87.5 if y0 < 20 else 84), Y(y0), .0068))
def ash(c):
    """Silver plate with the ringed lighter and the taupe lid of the ashtray."""
    add = c.add; f = Fr.look((0, -.0890, -.3660), (0, .426, .905)); o = poly([(-.0925, -.0595), (.0925, -.0595), (.0980, .0450), (-.0980, .0450)], .003, 2); hole = rect(.1180, .0640, .006, 3, .0240, -.0020)
    c.add('Detail', silver(c, plate(o, .016, .0014, [(hole, .010, .0016), (circle(.0170, 24, -.0665, -.0010), .008, .0020)]), (-.112, -.0605, .112, .0600)), fr=f)
    q = f.at(.0240, -.0020, -.0030); c.add('Detail', pics(c, 'taupe', plate(rect(.1168, .0628, .0055, 3), .006, .0016, bend=lambda x, y: -.0030*np.clip((y-.012)/.02, 0, 1)), (-.0584, -.0314, .0584, .0314)), fr=q); c.add('Detail', pics(c, 'taupe', plate(poly([(-.0520, -.0045), (.0520, -.0045), (.0560, .0045), (-.0560, .0045)], .002, 2), .010, .0022), (-.0584, -.0314, .0584, .0314)), fr=q.at(0, .0215, .0090).turn('x', -14))
    k = f.at(-.0665, -.0010, -.0010); add('Detail', dye(c, lathe([(.0132, -.012), (.0134, .0010), (.0148, .0026), (.0164, .0014), (.0168, -.003)], 28), 'steel'), fr=k); add('Hard', lathe([(0, -.0040), (.0080, -.0040), (.0112, -.0052), (.0128, -.0110)], 20), (22, 22, 24), k); add('Detail', disc(circle(.0050, 14), -.0002), fr=k, sw='grey')

# ---------------------------------------------------------------- 3. the dials under their brow, the panel at the driver's knees
D_ = Fr.look((CX, .1866, -.5410), (0, .33, .944)); SC = .90                                            # the dial plate; pm() = millimetres of its picture -> its own metres
pm = lambda P: (A(*P)-[PLW/2, PLH/2])*[.001, -.001]
ARCH = [(.1640, .0600, -.4560), (.1645, .1200, -.4760), (.1665, .1850, -.4880), (.1800, .2320, -.4890), (.2130, .2660, -.4850), (.2620, .2860, -.4805), (CX, .2925, -.4785), (.3950, .2860, -.4805), (.4500, .2670, -.4840), (.4880, .2360, -.4880), (.5060, .1880, -.4880), (.5090, .1250, -.4760), (.5070, .0600, -.4560)]
class Small(Fr):
    """A place whose x and y are drawn k times as big (the dial plate was measured a tenth too wide)."""
    def __init__(s, f, k): Fr.__init__(s, f.o, f.x, f.y); s.k = A(k, k, 1)
    def __call__(s, p): return Fr.__call__(s, np.asarray(p, float)*s.k)
def brow(c):
    """The big hood: one soft roll round the opening that runs out to the windscreen and down on both sides."""
    E = spline(ARCH, 39); d = unit(np.gradient(E[:, :2], axis=0)); n = np.stack([-d[:, 1], d[:, 0]], 1); n = np.where(((E[:, :2]-[CX, .10])*n).sum(1)[:, None] < 0, -n, n); up = smooth(.205, .262, E[:, 1]); rgt = np.clip((E[:, 0]-CX)/.17, 0, 1)
    ring = lambda k, dz: np.c_[E[:, :2]+n*k, E[:, 2]+dz]; inn = np.c_[CX+(E[:, 0]-CX)*.985, np.minimum(E[:, 1]-.012, .2620), np.full(len(E), -.580)]
    R = [inn, ring(-.0170, -.034), ring(-.0130, -.0125), ring(-.0080, -.0030), ring(-.0025, .0003), ring(.0035, -.0004), ring(.0095, -.0050), ring(.0140, -.0140)]
    for z, h, k, w in ((-.545, 1.02, .020, .010), (-.600, 1.03, .024, .022), (-.680, .90, .028, .045), (-.760, .62, .03, .070), (-.830, .30, .03, .085), (-.885, -.06, .03, .095)):
        y0 = .2290; top = np.c_[E[:, 0]+(E[:, 0]-CX)/.17*w*(1+.5*rgt), y0+(E[:, 1]+.0120-y0)*h, np.full(len(E), z)]; sid = np.c_[E[:, :2]+n*k, E[:, 2]-.03-k*1.5]; R.append(top*up[:, None]+sid*(1-up[:, None]))
    g = facing(grid(np.array(R)), (0, 1, .2)); add = c.add; col = tone(g[0], DASH, .10, .11, 4); dark = np.repeat(np.array([.52, .62, .80, .95, 1, 1, 1, 1]+[1]*6), len(E))[:, None]; add('Hard', g, col*dark, crease=60)
def cluster(c):
    add = c.add; D = Small(D_, SC); W, H = PLW/1000, PLH/1000
    add('Hard', facing(grid(np.array([[D((x*w, y, -.0078)) for x in (-1, 0, 1)] for y, w in ((-.085, .205), (.010, .205), (.050, .178), (.082, .125))])), D.z), (15, 15, 17)); add('Hard', facing(grid(np.array([[(x, y, z) for x in (.200, CX, .474)] for y, z in ((.2575, -.549), (.2500, -.600))])), (0, -1, 0)), (14, 14, 16))
    o = pm([(1, 123), (1, 66), (3.5, 63.5), (53, 62.5), (59, 58), (74, 18), (79, 13), (134, 1), (138, 2.5), (146, 14), (150, 15.5), (193, 15.5), (197, 14), (205, 2.5), (209, 1), (264, 13), (269, 18), (284, 58), (290, 62.5), (339.5, 63.5), (342, 66), (342, 123), (250, 119.5), (171.5, 118), (93, 119.5)])
    o = poly(o, [.003, .001, .001, .006, .004, .006, .006, .003, .002, .003, .003, .003, .003, .002, .003, .006, .006, .004, .006, .001, .001, .003, .02, .05, .02], 2); face = (((113, 57), .0500), ((231, 57), .0500), ((32, 92.5), .0268), ((311, 92.5), .0268))
    holes = [(circle(R, 44 if R > .04 else 28, *pm([q])[0]), .0042, .0010) for q, R in face]
    c.add('Detail', silver(c, plate(o, .010, .0012, holes, uvbox=None), (-.1720, -.0620, .1720, .0620)), fr=D, keep=True)
    for q, R in face: add('Dials', pics(c, 'dials', shift(disc(circle(R-.0002, 44 if R > .04 else 28)), *pm([q])[0], -.0040), (-W/2, -H/2, W/2, H/2)), fr=D, keep=True)
    # a thin dark lip round the plate, the reset pin, two fixing holes in the hood
    k = D(np.r_[pm([(262, 108.5)])[0], 0]); add('Hard', tube([k, k+D.z*.014-D.y*.004], .0023, 8, caps=True), (24, 24, 26))
    n_ = {}
    for nme, q, L, a in (('rpm', (113, 57), .0420, -125), ('speed', (231, 57), .0420, -125), ('waterCH', (32, 92.5), .0215, 129), ('fuel', (311, 92.5), .0215, -131)):
        x, y = pm([q])[0]; w = .0014 if L > .03 else .0011; z = .0006; bk = .010 if L > .03 else .0165; g = np.array([[-w*1.2, -bk, 0], [w*1.2, -bk, 0], [w*.7, L, 0], [-w*.7, L, 0]]); V = np.r_[g+[0, 0, z], g+[0, 0, z-.0010]]; F_ = np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]]); r = rad(-a); M = np.array([[np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]])
        c.add('Needle_'+nme, (V@M+[x, y, 0], F_), fr=D, sw='needlered', keep=True); k = .0062 if L > .03 else .0056; add('Hard', shift(lathe([(0, z+.0040), (k*.7, z+.0038), (k, z+.0024), (k, -.0038)], 18), x, y), (20, 20, 22), D, keep=True); n_[nme] = (x*SC, y*SC, L*SC, a, 0)
    c.lamps(D_, W*SC, H*SC, **{k: tuple(float(v)*SC for v in q) for k, q in dict(left=(158, 7, 7), right=(185, 7, 7), high=(171.5, 7, 6.5), battery=(12, 52, 6.5), oil=(24, 52, 6.5), engine=(36, 52, 6.5), airbag=(20, 40, 6.5), abs=(323, 40, 6.5), hand=(307, 52, 6.5), belt=(319, 52, 6.5), brake=(331, 52, 6.5), fuel=(322.5, 95, 5.)).items()})
    c.info.update(needles=n_, dial=D_, scales=dict(speed=('kmh', '0:-125,180:125'), rpm=('redline', ','.join('%d:%d' % (i*1000, RPM[i]) for i in range(11))), fuel=('share', '0:-131,1:-50'), waterCH=('share', '0:129,1:52')))
KNEE = [(-.5620, .1250), (-.5300, .1235), (-.5050, .1160), (-.4830, .1070), (-.4730, .1045), (-.4675, .0985), (-.4665, .0880), (-.4740, .0580), (-.4850, .0260), (-.5020, -.0060), (-.5260, -.0400), (-.5590, -.0740), (-.6040, -.1060), (-.6700, -.1340), (-.7500, -.1500)]
def knees(c):
    """The shelf in front of the dials and the panel below: key barrel, switches, coin lid."""
    add = c.add; K = A(*KNEE); g = facing(grid(np.array([[(x, y, z) for z, y in K] for x in (.1560, .20, .26, .33, .39, .45, .5120)])), (0, .5, 1)); add('Hard', g, tone(g[0], HARD, .10, .11, 5), crease=55)
    lo = np.array([(-.5000, .0540), (-.4960, .0480)]+[q for q in KNEE if q[1] < .05]); lz = np.array([-.5000, -.4950, -.4850, -.4930, -.4960, -.5080, -.5330, -.5720, -.7000]); assert len(lz) == len(lo); mix = lambda x: float(smooth(.512, .552, x)); g = facing(grid(np.array([[(x, y, z*(1-mix(x))+z2*mix(x)) for (z, y), z2 in zip(lo, lz)] for x in (.5120, .522, .532, .542, .552, .60, .690, .706)])), (0, -.1, 1)); add('Hard', g, tone(g[0], HARD, .10, .11, 5), crease=55)
    zk = lambda y, x=.4: float(np.interp(y, K[::-1, 1], K[::-1, 0]))*(1-mix(x))+float(np.interp(y, lo[::-1, 1], lz[::-1]))*mix(x); at = lambda x, y: Fr.look((x, y, zk(y, x)), (0, (zk(y+.02, x)-zk(y-.02, x))*-1, .04))
    add('Hard', tube([(x, .0270, zk(.027, x)+.0002) for x in (.185, .33, .505, .690)], .0013, 4, (0, 1, 0), caps=False), (15, 15, 17)); add('Hard', tube([(.5120, y, zk(y)+.0002) for y in (.054, .02, -.02, -.06, -.09)], .0012, 4, (1, 0, 0), caps=False), (15, 15, 17))
    f = at(.4550, .0560); n0 = len(c.L); ignition(c, f.at(0, 0, .0020), R=.0165)
    f = at(.5650, .0060); add('Hard', plate(rect(.0540, .0310, .004, 2), .008, .0020), LOW, f.at(0, 0, .0050)); picture(c, 'sw', f.at(0, 0, .0090), .046, .024, .002, .004, .001); u = c.sheet.uv['sw']; w, h = u[2]-u[0], u[3]-u[1]; [c.add('Detail', shift(key(.0200, .0200, .005, .0014, (u[0]+w*a/46, u[1]+h*2/24, u[0]+w*(a+20)/46, u[1]+h*22/24)), (a+10)/1000-.023, 0, .0040), fr=f.at(0, 0, .0090), keep=True) for a in (2, 24)]
    k = f.at(.0440, 0, .0040); add('Hard', lathe([(0, .0150), (.0080, .0145), (.0100, .0125), (.0108, .0010), (.0135, 0), (.0140, -.004)], 18), (34, 35, 38), k); add('Detail', bar(.0014, .0070, .0004, faces='F'), fr=k.at(0, .0045, .0151), sw='white')
    f = at(.6200, -.0420); add('Hard', plate(poly([(-.0650, -.0190), (.0650, -.0190), (.0700, .0190), (-.0700, .0190)], .005, 3), .010, .0025), (42, 43, 47), f.at(0, 0, .0048)); add('Hard', bar(.1100, .0040, .0050, .0010), (28, 29, 31), f.at(0, .0130, .0088))

# ---------------------------------------------------------------- 4. wheel, column, stalks
def wheel(c):
    add = c.add; tilt = 17; wh = Fr.look((CX, .1233, -.3733), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); R, grip, dish = .1885, .0162, .030; z0 = -dish; LE, PA = (37, 37, 40), (41, 41, 44)
    half = [(0, .365), (.13, .355), (.25, .315), (.36, .250), (.46, .190), (.540, .168), (.530, -.150), (.42, -.172), (.325, -.235), (.255, -.340), (.220, -.470), (.210, -.590)]; pad = half+[(-x, y) for x, y in half[:0:-1]]; pad = pad[::-1]
    steering(c, wh, R=R, grip=grip, dish=dish, col=LE, padcol=PA, pad=pad, spokes=((180, .315, .30), (0, .315, .30), (270, .41, .37)), n=54, m=12, stitch=0, wear=.30, padpart='Pad')
    dome = lambda V: z0+.030*np.sqrt(np.clip(1-((V[:, 0]/(R*.86))**2+((V[:, 1]+.1*R)/(R*.95))**2), .02, 1))+.0028*smooth(.40*R, .30*R, np.hypot(V[:, 0], V[:, 1])); up = lambda x, y: float(dome(A((x, y)))[0])
    # the middle: a dark collar, a bright ring, a plain dark disc (nothing written on it)
    f = wh.at(0, .0010, up(0, 0)+.0018); add('Pad', lathe([(.0405, -.0060), (.0425, .0014), (.0455, .0016), (.0480, -.0004), (.0490, -.0070)], 36), PA, f, 50); add('Pad', lathe([(.0325, -.0005), (.0405, -.0030)], 32), (26, 26, 28), f)
    add('Wheel', lathe([(.0240, .0032), (.0250, .0046), (.0290, .0052), (.0320, .0038), (.0330, -.0010)], 36), (188, 190, 194), f, 50); add('Wheel', lathe([(0, .0044), (.0150, .0042), (.0225, .0034), (.0240, .0026)], 30), (20, 20, 22), f, 60)
    for s in (-1, 1):                                                                        # two small horn marks pressed into the leather
        x, y = s*.385*R, -.006; e = .002; q = Fr.look(wh(A(x, y, up(x, y)+.0010)), wh.x*-(up(x+e, y)-up(x-e, y))/2/e+wh.y*-(up(x, y+e)-up(x, y-e))/2/e+wh.z, wh.y); add('Pad', plate(poly([(-.0055, -.0014), (-.0022, -.0014), (.0026, -.0046), (.0026, .0046), (-.0022, .0014), (-.0055, .0014)]), .0014, .0002), (92, 93, 96), q, keep=True); add('Pad', tube(np.stack([.0026+.0036*np.cos(t_ := np.linspace(-.7, .7, 5)), .0036*np.sin(t_), 0*t_], 1), .0004, 3, (0, 0, 1)), (92, 93, 96), q, keep=True)
    for s in (-1, 1):                                                                        # soft folds of the leather below the ring and towards the arms
        for P in ([(s*.10*R, -.30*R), (s*.175*R, -.36*R), (s*.215*R, -.46*R)], [(s*.30*R, .16*R), (s*.40*R, .125*R), (s*.50*R, .115*R)], [(s*.33*R, -.10*R), (s*.42*R, -.095*R), (s*.51*R, -.075*R)]): q = spline(A(*P), 6); add('Pad', tube(np.c_[q, dome(q)+.0002], np.array([[.0006, .0005], [.0013, .0009], [.0017, .0011], [.0017, .0011], [.0013, .0009], [.0006, .0005]]), 5, (0, 0, 1), caps=False), (50, 50, 54), wh, 80)
    q = np.array([(x, y) for x, y in ((-.200*R, -.505*R), (0, -.515*R), (.200*R, -.505*R))]); add('Pad', tube(np.c_[q, dome(q)+.0003], .0011, 4, (0, 0, 1), caps=False), (20, 20, 22), wh)
    for i in range(96):                                                                      # red cross-stitching round the inside
        t = 2*pi*(i+.5)/96; a = np.degrees(t) % 360
        if min(abs(a-q) for q in (0, 180, 360)) < 9 or abs(a-270) < 13: continue
        rr = np.cos(t)*wh.x+np.sin(t)*wh.y; nn = -rr*.80+wh.z*.60; tt = -np.sin(t)*wh.x+np.cos(t)*wh.y; G = grip*(1+.13*sum(np.exp(-((t-rad(x)+pi) % (2*pi)-pi)**2/.022) for x in (28, 152))); q = Fr.look(wh.o+rr*(R-grip-.80*.94*G)+wh.z*(.60*1.06*G)+nn*.0027, nn, np.cross(nn, tt*.90+np.cross(nn, tt)*(.44 if i % 2 else -.44))); add('Wheel', bar(.0064, .0012, .0008, faces='F'), RED_, q)
    for t in (38, 142, 247, 293):                                                            # seams across the rim
        e = np.linspace(0, 2*pi, 12, endpoint=False); b = 1+.13*sum(np.exp(-(rad(t-q)**2)/.022) for q in (28, 152)); u = A(np.cos(rad(t)), np.sin(rad(t)), 0); q = np.array([u*(R-grip+grip*b*1.03*np.cos(x)*.94)+A(0, 0, grip*b*1.03*np.sin(x)*1.06) for x in e]); add('Wheel', tube(q, .0013, 3, (-u[1], u[0], 0), closed=True), (14, 14, 16), wh)
    # column cover: two halves with a seam, open collar behind the wheel
    o = lambda k, z, dy=-.010: ring3(poly([(-.054*k, -.052*k), (.054*k, -.052*k), (.060*k, .010*k), (.044*k, .048*k), (-.044*k, .048*k), (-.060*k, .010*k)], [.020*k, .020*k, .02*k, .022*k, .022*k, .02*k], 3)+[0, dy], z); add('Hard', loft([o(1.36, -.235, -.022), o(1.20, -.165, -.016), o(1.04, -.105), o(.97, -.066), o(.90, -.058)], cap1=True), HARD, wh, 45)
    for s in (-1, 1): add('Hard', tube([wh((s*.0615, .0020, z)) for z in (-.066, -.105, -.165)], .0011, 4, (0, 1, 0), caps=False), (14, 14, 16))
    for s, part, pic in ((1, 'StalkTurn', 'stl'), (-1, 'StalkWipe', 'stk')):                   # lamps on the right, wipers on the left, as at home in Japan
        p = [A(s*.046, .016, -.094), A(s*.098, .0290, -.0874), A(s*.112, .0325, -.0858), A(s*.163, .0450, -.0801), A(s*.178, .0487, -.0784), A(s*.1815, .0496, -.0779)]; r = np.array([(.0066, .0054), (.0066, .0054), (.0112, .0096), (.0120, .0104), (.0112, .0098), (.0070, .0060)]); add(part, sweep(np.array([wh(q) for q in p]), circle(1, 14), wh.y, scale=r), (28, 28, 30), None, 38)
        add(part, sweep(np.array([wh(p[2]*(1-t)+p[3]*t) for t in (.60, .64, .70, .74)]), circle(1, 14), wh.y, scale=np.array([(.0118, .0104), (.0127, .0112), (.0127, .0112), (.0120, .0106)])), (16, 16, 18), None, 38); d = unit(p[3]-p[2]); [add(part, bar(w, .0012, .0004, faces='F'), (188, 190, 190), Fr(wh(p[2]*(1-t)+p[3]*t+A(0, y, z)), wh.x*d[0]*s+wh.y*d[1]*s, wh.y)) for t, y, z, w in ((.30, .0030, .0112, .008), (.30, -.0010, .0116, .006), (.88, .0010, .0118, .006), (.88, -.0030, .0114, .004))]
    c.info.update(wheel=wh.o.tolist(), tilt=tilt); c.info.setdefault('moves', {}).update(StalkTurn=dict(at=wh([.046, .016, -.094]).tolist(), axis=wh.z.tolist()), StalkWipe=dict(at=wh([-.046, .016, -.094]).tolist(), axis=wh.z.tolist()))
    return wh

# ---------------------------------------------------------------- 5. between the seats and at the feet
LEV = A(-.004, -.1500, -.2250)                                                               # the lever's foot
def console(c):
    add = c.add; Z = [-.345, -.300, -.240, -.150, -.050, .080, .200, .330, .345]; xo = lambda z: float(np.interp(z, [-.34, -.300, -.26, -.10, .10, .34], [.1120, .1130, .1205, .1180, .1130, .1080])); yt = lambda z: float(np.interp(z, [-.345, -.29, -.20, .0, .34], [-.1470, -.1530, -.1560, -.1580, -.1580]))
    prof = lambda z: [(xo(z)+.030, -.410), (xo(z)+.022, -.300), (xo(z)+.012, -.215), (xo(z)+.004, yt(z)-.024), (xo(z), yt(z)-.0110), (xo(z)-.0045, yt(z)-.0040), (xo(z)-.0110, yt(z)-.0008), (xo(z)-.020, yt(z))]; L = [prof(z) for z in Z]
    P = np.array([[(-x, y, z) for x, y in q]+[(0, q[-1][1], z)]+[(x, y, z) for x, y in q[::-1]] for q, z in zip(L, Z)]); P[-1, :, 1] = np.where(P[-1, :, 1] > -.40, P[-1, :, 1]-.006, P[-1, :, 1])
    hole = lambda Q: np.all((np.abs(Q[..., 0]) < .115) & (Q[..., 1] > -.166) & (Q[..., 2] < -.140) & (Q[..., 2] > -.310), 1); g = facing(skin(P, [hole]), (0, 1, 0)); add('Hard', g, tone(g[0], HARD, .10, .10, 7), crease=55)
    # silver frame round the sewn boot; its right side makes room for the hand brake
    G = Fr.look((LEV[0], -.1505, LEV[2]), (0, 1, .045), (0, 0, -1)); o = poly([(-.0980, -.1150), (.0420, -.1150), (.0470, -.0600), (.0860, .0180), (.1020, .0900), (.1010, .1130), (-.0950, .1130), (-.1010, .0600)], [.012, .010, .03, .05, .02, .004, .004, .06], 4); h = poly([(-.0520, -.0780), (.0360, -.0780), (.0600, .0780), (-.0640, .0780)], [.024, .020, .024, .024], 5)
    c.add('Detail', silver(c, plate(o, .010, .0020, [(h, .0060, .0030)], seg=2), (-.112, -.116, .112, .114)), fr=G.at(0, 0, .0026)); add('Hard', plate(rect(.2165, .1700, .003, 2, .00425), .012, .001, [(inset(h, .0035), .006, .0010)]), (30, 31, 34), G.at(0, 0, -.0022))
    # boot: leather with a sewn seam in front and soft folds
    B = G.at(0, 0, -.0064); g = boot(inset(h, .0015), (0, .004, .0150), .0660, folds=4, rings=10, n=30, wave=.0062, seed=5); add('Leather', g, LEA, B, 80); ribbon(c, 'Detail', *Seam(c, B([(0, -.066, .012), (.0010, -.044, .036), (0, -.014, .070)]), (0, -.55, -1)), 'dark', .0050)
    # the lever: silver face with the gear picture, black leather cheeks
    b = LEV+A(0, .058, -.004); tip = LEV+A(.0010, .1360, .0100); ax = unit(tip-b); k = Fr.look(b, ax, (0, 0, -1)); add('GearLever', lathe([(.0160, .0150), (.0190, .0120), (.0190, .0040), (.0200, -.0060), (.0205, -.0120)], 20), (30, 30, 32), k); add('GearLever', tube([k([0, 0, -.030]), k([0, 0, .020])], .0070, 10, k.y, caps=False), (110, 111, 114))
    rg = [(.0130, .0125, .0125, 0), (.0200, .0150, .0150, 0), (.0290, .0162, .0164, .001), (.0380, .0192, .0200, .003), (.0480, .0218, .0234, .004), (.0580, .0226, .0248, .005), (.0670, .0212, .0236, .005), (.0735, .0178, .0202, .0045), (.0775, .0124, .0144, .004)]; n = 28; R = np.array([k(np.c_[circle(a, n, 0, dy, ry=e), np.full(n, z)]) for z, a, e, dy in rg]); g = loft(R, cap1=True)
    q_ = g[1]; a_ = q_ % n; j_ = np.where(a_.max(1)-a_.min(1) > n/2, n-1, a_.min(1)); r_ = q_.min(1)//n; an = (j_+.5)/n*360; chk = ((np.minimum(an, 360-an) < 52) | (np.abs(an-180) < 52)) & (r_ >= 1) & (r_ <= 6) & (q_.max(1) < n*len(rg)); add('GearLever', (g[0], g[1][chk]), (30, 30, 33), None, 60)
    f = Fr.look(k([0, -.0110, .0742]), k.z*.90-k.y*.42, k.y); add('GearLever', (g[0], g[1][~chk]), (166, 167, 170), None, 60); gears(c, f)      # (it all moves with the lever, so no picture on it)
    # flat tray lid behind the frame
    f = Fr.look((-.0520, -.1565, -.0360), (0, 1, 0), (0, 0, -1)); add('Hard', plate(poly([(-.0480, -.0700), (.0560, -.0700), (.0560, .0560), (-.0480, .0560)], .006, 3), .006, .0020), (43, 44, 48), f.at(0, 0, .0042)); add('Hard', plate(rect(.0300, .0120, .003, 2), .003, .0010), (30, 31, 34), f.at(.0040, .0440, .0080))
    handle(c); arm(c)
def Seam(c, P, D):
    """A line on the last shape that was added, seen from D (which points at it)."""
    return Lay(c, len(c.L)-1)(P, -A(*D)*A(1, 1, 1), .012)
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
    c.add('GearLever', facing((np.array(V), np.array(F)), f.z), (34, 34, 36), None, keep=True)
def handle(c):
    """The leather hand brake on the driver's side of the lever, red thread along the grip, a big soft boot."""
    add = c.add; a, b = A(.0610, -.1500, .0560), A(.0580, -.0550, -.1500); n0 = len(c.L); handbrake(c, a, b, R=.0158, col=(38, 38, 41)); d = unit(b-a); L = np.linalg.norm(b-a); s = unit(np.cross(d, (0, 1, 0))); u = unit(np.cross(s, d))
    for i in range(20): t = .47+.44*i/20; r = .0158*1.045; w = u*np.cos(.35)-s*np.sin(.35); q = Fr.look(a+(b-a)*t+w*r*1.09, w, d).turn('z', 38 if i % 2 else -38); add('Leather', bar(.0011, .0085, .0007, faces='F'), RED_, q)
    [l.update(part='Handbrake') for l in c.L[n0:]]
    f = Fr.look((.0600, -.1570, .0000), (0, 1, 0), (0, 0, -1)); g = boot(rect(.0820, .1840, .024, 4), (-.0010, .0200, .0270), .0560, folds=5, rings=9, n=24, wave=.0072, seed=9); add('Leather', g, LEA, f, 80); add('Hard', plate(rect(.0880, .1900, .026, 4), .004, .0015, [(rect(.0790, .1810, .022, 4), .003, .0008)]), (30, 31, 34), f.at(0, 0, .0036))
    c.info.setdefault('moves', {}).update(Handbrake=dict(at=a.tolist(), axis=[1, 0, 0], deg=20), Lever=dict(at=b.tolist(), axis=[1, 0, 0]))
    c.info['moves']['Lever'] = dict(at=LEV.tolist(), axis=[1, 0, 0])
def arm(c):
    """The leather arm rest, sewn in red round its lid."""
    add = c.add; f = Fr.look((-.0060, -.0780, .2020), (0, 1, .03), (0, 0, -1)); o = poly([(-.1030, -.1330), (.1030, -.1330), (.1040, .1000), (.0880, .1330), (-.0880, .1330), (-.1040, .1000)], [.02, .02, .04, .03, .03, .04], 4)
    g = loft([ring3(inset(o, a), z) for a, z in ((.0060, -.0300), (.0010, -.0260), (0, -.0160), (.0010, -.0070), (.0045, -.0005), (.0110, .0036))]+[ring3(inset(o, .0110)*k, z) for k, z in ((.86, .0062), (.55, .0082))], cap1=True); add('Leather', g, tone(g[0], LEA, .10, .09, 7), f, 70)
    q = inset(o, .0060); q = np.r_[q, q[:1]]; e = unit(np.c_[(o-inset(o, .01)), np.full(len(o), .012)]); e = np.r_[e, e[:1]]; ribbon(c, 'Detail', f(np.c_[q, np.full(len(q), .0012)]), e[:, :1]*f.x+e[:, 1:2]*f.y+e[:, 2:]*f.z, 'redl', .0050, .0036)
    add('Hard', loft([ring3(inset(o, -.0010), -.0880), ring3(inset(o, .0020), -.0400), ring3(inset(o, .0040), -.0310)]), (42, 43, 47), f, 50); add('Hard', key(.050, .012, .008, .002), (34, 35, 38), Fr.look(f([0, .1330, -.0370]), f.y, f.z).at(0, 0, .0050))
def pedals(c):
    """Three black rubber pads with cut grooves (the bright ones came with the later cars) and the rest for the left foot."""
    P = lambda x, y, z, up, yaw=0: Fr.look((x, y, z), (yaw, np.sin(rad(up)), np.cos(rad(up)))); RU = (30, 31, 33)
    pedal(c, 'Pedal_Gas', P(.5550, -.2780, -.6950, 32), .0560, .1500, 7, (.5550, -.10, -.735), RU); pedal(c, 'Pedal_Brake', P(.4250, -.2560, -.6780, 28), .0760, .0600, 3, (.4250, -.08, -.720), RU, False); pedal(c, 'Pedal_Clutch', P(.3180, -.2560, -.6780, 28), .0660, .0600, 3, (.3180, -.08, -.720), RU, False)
    f = P(.2280, -.2900, -.7000, 34); c.add('Hard', plate(rect(.0640, .1700, .010, 3), .014, .003), RU, f, 50); c.add('Hard', bar(.0540, .0080, .004, .0010), (24, 24, 26), [f.at(0, y, .0040) for y in np.linspace(-.066, .066, 7)])

# ---------------------------------------------------------------- 6. seats
PER = .010
def cloth_(c, P, m, fr=None, part='Detail', u0=None):
    """The dotted cloth on the cells m of a net of points: each cell takes its own bit of the repeating picture, so the weave runs on without a stretch. P = m x n x 3 (car)."""
    u = c.sheet.uv['weave']; S = c.sheet.size_m['weave'][0]; du = np.linalg.norm(np.diff(P, axis=1), axis=2); dv = np.linalg.norm(np.diff(P, axis=0), axis=2); mid = P.shape[1]//2; U = np.c_[np.zeros(len(P)), np.cumsum(du, 1)]; U = U-U[:, mid:mid+1]; V = np.r_[np.zeros((1, P.shape[1])), np.cumsum(np.repeat(dv.mean(1)[:, None], P.shape[1], 1), 0)]
    i, j = np.where(m); q = lambda X, a, b: X[i+a, j+b]; pts = np.stack([q(P, 0, 0), q(P, 0, 1), q(P, 1, 1), q(P, 1, 0)], 1); uu, vv = (np.stack([q(X, 0, 0), q(X, 0, 1), q(X, 1, 1), q(X, 1, 0)], 1) for X in (U, V)); uu, vv = (x-np.floor(x.min(1)/PER)[:, None]*PER for x in (uu, vv)); k = max(1., uu.max()/(S-.001), vv.max()/(S-.001)); uu, vv = uu/k, vv/k
    F = np.arange(len(i)*4).reshape(-1, 4); s = np.linalg.norm(pts[:, 0]-pts[:, 2], axis=1) <= np.linalg.norm(pts[:, 1]-pts[:, 3], axis=1); F = np.where(s[:, None], np.c_[F[:, [0, 1, 2]], F[:, [0, 2, 3]]], np.c_[F[:, [0, 1, 3]], F[:, [1, 2, 3]]]).reshape(-1, 3); return pts.reshape(-1, 3), F, np.stack([u[0]+uu.ravel()/S*(u[2]-u[0]), u[1]+vv.ravel()/S*(u[3]-u[1])], 1)
def dots(c, g):
    """The dotted cloth on a flat piece, by its own x and y."""
    V, F = g[0], g[1]; u = c.sheet.uv['weave']; S = c.sheet.size_m['weave'][0]; t = V[F]; q = t[..., :2]; q = q-np.floor(q.min(1)/PER)[:, None]*PER; q = q*np.minimum(1, (S-.001)/q.max((1, 2)))[:, None, None]; return t.reshape(-1, 3), np.arange(len(F)*3).reshape(-1, 3), np.stack([u[0]+q[..., 0].ravel()/S*(u[2]-u[0]), u[1]+q[..., 1].ravel()/S*(u[3]-u[1])], 1)
def quilt(c, P, T, way, cols, crease=62, cloth=1):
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

def section(wi, hw, cd, b, r, back, gr=1., puff=0., rear=-.050):
    """One slice across a seat, middle to the outside: (x, depth). wi = half the plain middle, hw = half the width, b = how far the thick side stands up, r = how round it is, gr = is there a sewn groove at the middle's edge."""
    xc = hw-r; L = xc-wi
    return [(0, cd+puff), (.74*wi, cd+puff*.76), (wi-.0060, cd+.0012), (wi, cd-.0050*gr), (wi+.0065, cd+.0040*gr), (wi+L*.34, cd+b*.30+.0050*gr), (wi+L*.68, cd+b*.78+.003*gr), (xc, cd+b),
            (xc+r*.50, cd+b-r*.14), (xc+r*.84, cd+b-r*.50), (hw, cd+b-r*1.25), (hw-.006, back), (hw-.030, rear)]
def both(S): S = A(*S); return np.r_[S[:0:-1]*[-1, 1], S]
def frontseat(c, x0, out):
    """One high-backed bucket: thick rolled wings in dotted cloth, a plain soft middle with five cross seams, red thread along the wings. out = which side the door is."""
    add = c.add; rk = 12.; k = Fr(A(x0, -.3050, .3020), (-1, 0, 0), (0, np.cos(rad(rk)), np.sin(rad(rk))))
    hw = curve([0, .06, .13, .20, .27, .33, .39, .45, .505, .555, .600, .640, .680, .730, .770, .795, .805], [.206, .228, .238, .236, .222, .200, .184, .184, .204, .224, .220, .184, .146, .122, .106, .082, .060]); wm = curve([0, .10, .30, .45, .500, .522, .534, .56, .70, .805], [.146, .150, .136, .124, .116, .104, .092, .100, .066, .030]); bol = curve([0, .06, .15, .26, .36, .46, .54, .60, .66, .72, .805], [.020, .066, .096, .092, .072, .060, .052, .036, .016, .004, 0])
    cd = curve([0, .10, .25, .45, .60, .70, .760, .790, .805], [.068, .070, .074, .070, .062, .066, .062, .046, .020]); rr = curve([0, .3, .5, .62, .70, .805], [.046, .046, .040, .036, .036, .030]); bk = curve([0, .15, .35, .60, .74, .805], [-.030, -.028, -.022, -.014, -.008, .002]); seams = (.115, .195, .275, .355, .435); top_ = .528
    hs = np.unique(np.round(np.r_[0, .045, [q for s in seams for q in (s-.011, s, s+.011)], .482, .519, top_, top_+.008, .562, .592, .620, .648, .680, .716, .750, .774, .793, .805], 4))
    def row(h):
        g = 1. if h <= top_ else 0.; d = min([abs(h-s) for s in seams]+[abs(h-top_)]); pf = .0075*(1-np.exp(-(d/.013)**2))*g-(.0045 if d < 1e-4 else 0)-(.003 if abs(h-top_) < .0072 else 0)*(1-g); hw_ = float(hw(h)); r = min(float(rr(h)), hw_*.45); w = min(float(wm(h)), hw_-r-.012)
        return both(section(w, hw_, float(cd(h)), float(bol(h)), r, float(bk(h)), g, pf, float(bk(h))-.018))
    R = np.array([row(h) for h in hs]); fold = np.zeros(R.shape[:2]); n = R.shape[1]; md = n//2; j = np.abs(np.arange(n)-md)
    for h0, a_ in ((.345, .0042), (.392, .0050), (.440, .0040), (.085, .0040)): fold += a_*np.exp(-((hs[:, None]-h0)/.012)**2)*np.sin(np.clip((j-3.5)/6.5, 0, 1)*pi)   # the cloth gathers a little where the wing bends
    R[..., 1] -= fold; P = k(np.stack([R[..., 0], np.repeat(hs[:, None], n, 1), R[..., 1]], -1)); T = np.ones((len(hs)-1, n-1), int); jj = np.minimum(np.abs(np.arange(n-1)-md), np.abs(np.arange(1, n)-md)); hm = (hs[:-1]+hs[1:])/2
    T[(hm[:, None] < top_) & (jj[None] < 3)] = 0; T[:, jj >= 9] = 2; T[:, jj >= 11] = 3
    quilt(c, P, T, A(0, 0, -1), {0: ('Suede', SUE), 1: ('', None), 2: ('Suede', SIDE_), 3: ('Suede', (44, 46, 51))})
    ok = np.where((hs > .02) & (hs < .775))[0]; surf = lambda x, h: k(A(x, h, float(np.interp(abs(x), *row(h)[md:md+11].T))))
    for s in (-1, 1): Q, N = edge_line(P, md+s*9, rows=ok); N = N*np.sign((N*(k.z+k.x*s*.8)).sum(1))[:, None]; ribbon(c, 'Detail', Q, N, 'red', .0052, .0036, .030)
    for s in (-1, 1):                                                                        # the two openings for a belt, each in its bright frame
        o = poly([(-.0300, -.0130), (.0270, -.0165), (.0310, .0085), (.0240, .0165), (-.0270, .0150)], [.009, .008, .008, .008, .009], 4)*[s*1.24, 1.22]; o = o if Polygon(o).exterior.is_ccw else o[::-1]
        on = lambda q, h: np.array([surf(x+s*.0750, y+.5905)+k.z*h for x, y in q]); g = loft([on(inset(o, -.0090), -.002), on(inset(o, -.0070), .0055), on(inset(o, -.0030), .0078), on(o, .0050)]); add('Detail', dye(c, g, 'steel'), (255, 255, 255), None, 60)
        e = on(inset(o, .0002), .0044); add('Detail', facing((np.r_[e, e.mean(0)[None]], np.array([(a, (a+1) % len(o), len(o)) for a in range(len(o))])), k.z), sw='black')
    vb = np.array([0, .10, .22, .34, .44, .53, .60, .68, .775, .805]); G = np.array([[[u*(float(hw(h))-.0300), h, float(bk(h))-.018-(.026 if abs(u) < .9 else 0)*(1-smooth(.70, .805, h))] for u in (-1, -.55, 0, .55, 1)] for h in vb]); add('Suede', facing(grid(k(G)), (0, 0, 1)), (44, 46, 51), None, 60); add('Suede', facing(grid(np.array([k(np.c_[R[-1][:, 0]*q, np.full(n, .805+.004*(1-q)), R[-1][:, 1]*q+.002*(1-q)]) for q in (1, .5, .02)])), (0, 1, 0)), (56, 59, 65), None, 60)
    seatbase(c, x0, out)
def seatbase(c, x0, out):
    """The cushion: a soft plain patch at the back, dotted cloth in front and up both thick sides, red thread on their crests; below it black plastic with the round recliner knob."""
    add = c.add; pc = 6.5; f = Fr(A(x0, -.3300, .2850), (1, 0, 0), (0, np.sin(rad(pc)), -np.cos(rad(pc)))); vs = np.r_[0, .050, .100, .150, .190, .2025, .213, .245, .290, .335, .375, .410, .440, .461, .476, .485, .4885]; pe = .2025
    hw = curve([0, .06, .14, .24, .32, .39, .425, .461, .483, .4885], [.196, .218, .237, .246, .246, .240, .233, .220, .204, .194]); bol = curve([0, .04, .10, .20, .30, .38, .44, .4885], [.030, .056, .072, .070, .056, .034, .016, 0]); cd = curve([0, .10, .25, .36, .42, .455, .474, .483, .488, .4885], [.040, .046, .051, .057, .054, .043, .026, .008, -.018, -.055]); wm = curve([0, .10, .2025, .21, .4885], [.140, .150, .164, .160, .110])
    def row(i, v):
        g = 1. if v <= pe else 0.; hw_ = float(hw(v)); r = min(.050, hw_*.42); w = min(float(wm(v)), hw_-r-.014); c0 = float(cd(v)); lo = min(-.062, c0-.03)
        return both(section(w, hw_, c0-(.0050 if v == pe else 0), float(bol(v)), r if i < len(vs)-3 else .020, lo, g, .0050*np.sin(pi*np.clip(v/pe, 0, 1))**.5 if v < pe else 0, lo-.022))
    R = np.array([row(i, v) for i, v in enumerate(vs)]); n = R.shape[1]; md = n//2; j = np.abs(np.arange(n)-md); fold = np.zeros(R.shape[:2])
    for h0, a_ in ((.150, .0040), (.235, .0045), (.340, .0030)): fold += a_*np.exp(-((vs[:, None]-h0)/.014)**2)*np.sin(np.clip((j-3.5)/6.5, 0, 1)*pi)
    R[..., 1] -= fold; P = f(np.stack([R[..., 0], np.repeat(vs[:, None], n, 1), R[..., 1]], -1)); T = np.ones((len(vs)-1, n-1), int); jj = np.minimum(np.abs(np.arange(n-1)-md), np.abs(np.arange(1, n)-md)); hm = (vs[:-1]+vs[1:])/2; T[(hm[:, None] < pe) & (jj[None] < 3)] = 0; T[:, jj >= 9] = 2; T[:, jj >= 11] = 3
    quilt(c, P, T, A(0, 1, 0), {0: ('Suede', SUE), 1: ('', None), 2: ('Suede', SIDE_), 3: ('Suede', (40, 42, 46))}); ok = np.arange(1, len(vs)-5)
    for s in (-1, 1): Q, N = edge_line(P, md+s*9, rows=ok); N = N*np.sign((N*(f.z+f.x*s*.8)).sum(1))[:, None]; ribbon(c, 'Detail', Q, N, 'red', .0052, .0036, .030)
    # plastic round the hinge: a swept cover with a pocket and the round knob outside, a small one inside
    for s in (out, -out):
        X = x0+s*(.2620 if s == out else .2560); o = poly([(.355, -.395), (.360, -.150), (.325, -.105), (.280, -.105), (.232, -.170), (.165, -.232), (.060, -.262), (-.040, -.282), (-.095, -.330), (-.085, -.385)], [.03, .05, .04, .05, .06, .08, .06, .05, .04, .03], 4) if s == out else poly([(.345, -.395), (.345, -.190), (.300, -.165), (.250, -.200), (.165, -.268), (-.060, -.310), (-.080, -.385)], .04, 3)
        q = o*[-s, 1]; q = q if Polygon(q).exterior.is_ccw else q[::-1]; h = Fr((X, 0, 0), (0, 0, -s), (0, 1, 0)); hl = poly([(.235, -.205), (.292, -.205), (.292, -.252), (.198, -.262), (.196, -.244)], .008, 3)*[-s, 1]; hl = hl if Polygon(hl).exterior.is_ccw else hl[::-1]
        add('Hard', plate(q, .040, .0100, [(hl, .012, .0030)] if s == out else (), seg=2 if s == out else 1), (40, 41, 45), h, 60)
        if s == out: add('Hard', disc(hl, -.0110), (22, 22, 24), h); add('Hard', plate(poly([(-.018, -.010), (.018, -.010), (.014, .010), (-.014, .010)], .004, 2), .008, .0025), (52, 53, 57), h.at(-s*.250, -.2380, .0010)); e = h.at(-s*.1000, -.3300, .0010); add('Hard', lathe([(0, .0200), (.0210, .0195), (.0320, .0155), (.0350, .0070), (.0355, 0)], 24), (44, 45, 49), e, 50); add('Hard', lathe([(.0365, .0010), (.0440, .0050), (.0480, 0)], 24), (40, 41, 45), e, 50)
    for s in (-1, 1): add('Hard', bar(.034, .52, .040, faces='FLRUD'), (22, 22, 24), Fr(A(x0+s*.17, -.352, .090), (1, 0, 0), (0, 0, -1)))
    add('Hard', facing(grid(np.array([[[x0+x, y, z] for x in (-.215, .215)] for y, z in ((-.318, -.1700), (-.372, -.1500), (-.385, -.08))])), (0, 0, -1)), (24, 24, 26))
    q = A(x0-out*.2700, -.2050, .1750); f3 = Fr(q, (0, .22, -1), (0, 1, 0)) if out < 0 else Fr(q, (0, -.22, 1), (0, 1, 0)); add('Hard', rbox(.028, .110, .019, .005), (20, 20, 22), f3); add('Detail', dye(c, rbox(.0215, .018, .0130, .003), 'buckle'), fr=f3.at(0, .0620, 0))

# ---------------------------------------------------------------- 7. the rear seat, side cards, shelf edge
def rear(c):
    """Two moulded places with a raised middle: dotted sides, plain middles with cross seams, a darker head part."""
    add = c.add
    # across: outer edge .620, place's middle at .335, the raised middle's edge at .110
    X = np.r_[0, .0540, .0600, .0660, .095, .130, .194, .2000, .2060, .265, .330, .395, .454, .4600, .4660, .500, .550, .595, .620]; X = np.r_[-X[:0:-1], X]; ax = np.abs(X); md = len(X)//2
    side = lambda a: np.interp(a, [0, .055, .075, .105, .150, .196, .205, .455, .470, .520, .575, .605, .620], [.052, .052, .050, .038, .014, .002, 0, 0, .003, .018, .034, .024, -.004]); gro = np.isin(np.round(ax, 4), (.06, .20, .46))
    H = np.unique(np.r_[0, .045, [q for s in (.10, .175, .25, .325) for q in (s-.011, s, s+.011)], .391, .400, .409, .45, .50, .535, .557, .572]); rk = 21.; base = A(0, -.1720, .8360); up_ = A(0, np.cos(rad(rk)), np.sin(rad(rk))); fw = A(0, np.sin(rad(rk)), -np.cos(rad(rk)))
    P = np.zeros((len(H), len(X), 3))
    for i, h in enumerate(H):
        d = min([abs(h-s) for s in (.10, .175, .25, .325, .40)]); inm = (ax > .20) & (ax < .46); pf = (.0060*(1-np.exp(-(d/.013)**2))-(.0045 if d < 1e-4 else 0))*np.sqrt(np.clip(1-((ax-.33)/.135)**2, 0, 1))*inm; hd = .020*smooth(.40, .44, h)*np.sqrt(np.clip(1-((ax-.33)/.128)**4, 0, 1))*inm
        e = np.sqrt(np.clip(1-((h-.500)/.072), 0, 1)) if h > .50 else 1.; e = min(1., e*1.05); z = (side(ax)*np.interp(h, [0, .15, .40, .572], [1., 1, .8, .55])+pf+hd-.0045*gro+.0345+.009*smooth(.17, .10, ax)*smooth(.24, .08, h))*(.15+.85*e); lo = .012*smooth(.05, .0, h); P[i] = base+up_*h+fw*(z-lo)[:, None]; P[i, :, 0] = X
    T = np.ones((len(H)-1, len(X)-1), int); a = (np.abs(X[:-1])+np.abs(X[1:]))/2; hm = (H[:-1]+H[1:])/2; T[:, a < .060] = 0; T[(hm[:, None] < .40) & (a[None] > .20) & (a[None] < .46)] = 0; T[(hm[:, None] >= .40) & (a[None] > .20) & (a[None] < .46)] = 2
    quilt(c, P, T, A(0, .3, -1), {0: ('Suede', SUE), 1: ('', None), 2: ('Suede', (45, 47, 52))})
    top = P[-1]; g = grid(np.array([top, top+A(0, .004, .020), top+A(0, .004, .10), top*[1, 0, 0]+A(0, .3420, 1.1600)])); add('Suede', facing(g, (0, 1, 0)), (45, 47, 52), None, 60)
    # the cushion
    Xc = X*1.; Zs = np.array([.885, .800, .730, .660, .600, .550, .512, .486, .470, .464, .468]); Yc = np.array([-.1800, -.1780, -.1700, -.1600, -.1520, -.1490, -.1530, -.1660, -.1900, -.2400, -.3500]); P = np.zeros((len(Zs), len(Xc), 3))
    for i, (z, y) in enumerate(zip(Zs, Yc)): b = np.interp(ax, [0, .055, .085, .130, .20, .46, .52, .58, .612, .62], [.030, .030, .026, .012, 0, 0, .008, .020, .012, -.010])*np.interp(z, [.464, .49, .60, .80, .885], [.2, .8, 1, .9, -.3]); mid_ = (ax < .085); P[i] = np.stack([Xc, y+b-.0040*gro*(z > .50)-(.004*np.cos((z-.55)*60)*((ax > .2) & (ax < .46)) if .55 < z < .85 else 0), np.full(len(Xc), z)+.012*smooth(.40, .62, ax)*(z < .5)-.010*smooth(.10, .0, ax)*(z < .56)], 1)
    T = np.ones((len(Zs)-1, len(Xc)-1), int); zm = (Zs[:-1]+Zs[1:])/2; T[(zm[:, None] > .60) & (a[None] > .20) & (a[None] < .46)] = 0; T[:, a < .060] = 0; T[zm < .478] = 2; quilt(c, P, T, A(0, 1, -.3), {0: ('Suede', SUE), 1: ('', None), 2: ('Suede', (40, 42, 47))})
    for s in (-1, 1):                                                                        # belts over the shoulders, tongue, buckle
        q = [base*[0, 1, 1]+A(s*x, 0, 0)+up_*h+fw*d for x, h, d in ((.480, .585, .020), (.484, .560, .050), (.492, .45, .068), (.505, .30, .074), (.516, .12, .074), (.522, .02, .070))]; belt(c, q, nrm=(1, 0, 0), col=(33, 34, 37)); add('Hard', rbox(.080, .020, .050, .006), (30, 30, 33), Fr((s*.480, .3790, 1.0600))); f = Fr.look(q[3]+fw*.004, fw, up_); add('Detail', plate(rect(.052, .030, .004, 2), .003, .0008), fr=f, sw='satin'); add('Hard', bar(.050, .018, .010, .002), (24, 24, 26), f.at(0, .020, .006))
        f = Fr.look((s*.1750, -.1420, .8000), (0, .8, -.6), (0, .6, .8)); add('Hard', rbox(.024, .046, .018, .004), (20, 20, 22), f); add('Detail', dye(c, rbox(.0190, .012, .0130, .003), 'buckle'), fr=f.at(0, .0270, 0))
    add('Carpet', facing(grid(np.array([[[x, y, z] for x in (-.66, 0, .66)] for y, z in ((-.345, .474), (-.410, .470))])), (0, 0, -1)), FLOOR)
def rearside(c, s):
    """The card beside the rear seat: soft ledge, dotted cloth in an oval field, the hollow to pull at."""
    c.m = s; Z = np.array([.506, .518, .56, .62, .70, .78, .86, .925]); pr = [(.7540, .2415), (.7360, .2405), (.7215, .2360), (.7100, .2250), (.7010, .1950), (.6940, .1500), (.6900, .1000), (.6860, .0500), (.6760, .0250), (.6620, .0120), (.6560, -.0050), (.6600, -.0300), (.6720, -.0700), (.6840, -.1300), (.6900, -.2100), (.6950, -.3400)]
    P = np.array([[(x+.012*(z < .510)-.020*smooth(.86, 1.02, z)*(y > .05), y+.026*smooth(.60, 1.02, z)*(y > .15), z) for x, y in pr] for z in Z]); P = np.concatenate([np.maximum(P[:1]*[0, 1, 1]+[.7640, 0, .0010], P[:1]), P, P[-1:]*[0, 1, 1]+[.590, 0, .012]]); g = facing(grid(P), (-1, 0, 0)); c.add('Hard', g, tone(g[0], (42, 43, 47), .10, .12, 6), crease=60)
    X_ = lambda y: np.interp(y, [q[1] for q in pr[::-1]], [q[0] for q in pr[::-1]]); o = poly([(.545, .060), (.560, .150), (.80, .178), (.905, .178), (.900, .085), (.800, .050)], [.03, .03, .03, .03, .04, .03], 4); f = Fr((0, 0, 0), (0, 0, 1), (0, 1, 0)); g = plate(o, .006, .0022, xs=(.63, .71, .79, .87), ys=(.10, .15), bend=lambda z, y: -X_(y)+.0045+.020*smooth(.86, 1.02, z)); c.add('Detail', dots(c, g), (255, 255, 255), f, 60); c.m = 1

# ---------------------------------------------------------------- 0. fewer triangles for what comes over from the old model
@njit(cache=True)
def _fold(V, F, Q, W, A_, B_, order, cost, most, at, fo):
    """One round: folds the cheapest edges a->b that do not touch each other; never turns a face over. Returns where each corner goes."""
    to = np.arange(len(V)); lock = np.zeros(len(V), np.bool_)
    for e in order:
        if cost[e] > most: break
        a, b = A_[e], B_[e]
        if lock[a] or lock[b]: continue
        ok = True; both = 0
        for k in range(at[a], at[a+1]):
            f = F[fo[k]]
            if f[0] == b or f[1] == b or f[2] == b: both += 1; continue
            i = 0 if f[0] == a else 1 if f[1] == a else 2; p, q = V[f[(i+1) % 3]], V[f[(i+2) % 3]]; n0 = np.cross(p-V[a], q-V[a]); n1 = np.cross(p-V[b], q-V[b]); l0, l1 = np.sqrt((n0*n0).sum()), np.sqrt((n1*n1).sum())
            if l1 < 1e-9 or (n0*n1).sum() < .80*l0*l1: ok = False; break
        if not ok or both > 2: continue
        to[a] = b; Q[b] += Q[a]; W[b] += W[a]
        for v in (a, b):
            for k in range(at[v], at[v+1]):
                for u in F[fo[k]]: lock[u] = True
    return to
def thin(p, err=.002, tiny=3e-4):
    """The same surface with fewer triangles, nowhere more than about `err` metres away; corners stay on old corners. Loose crumbs under `tiny` m2 go."""
    p = np.asarray(p, float); u, i = np.unique(np.round(p.reshape(-1, 3)/2e-4).astype(np.int64), axis=0, return_inverse=True); i = i.ravel(); V = np.zeros((len(u), 3)); np.add.at(V, i, p.reshape(-1, 3)); V /= np.bincount(i)[:, None]; F = i.reshape(-1, 3)
    F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
    if tiny and len(F): l = comps(V[F]); ar = np.linalg.norm(np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]), axis=1)/2; F = F[np.bincount(l, ar)[l] > tiny]
    if len(F) < 8: return V[F]
    n = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]); ar = np.linalg.norm(n, axis=1); n = n/np.maximum(ar, 1e-12)[:, None]; h = np.c_[n, -(n*V[F[:, 0]]).sum(1)]; K = h[:, :, None]*h[:, None, :]*ar[:, None, None]; Q = np.zeros((len(V), 4, 4)); W = np.zeros(len(V)); [(np.add.at(Q, F[:, j], K), np.add.at(W, F[:, j], ar)) for j in range(3)]
    E = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); own = np.tile(np.arange(len(F)), 3); s = np.sort(E, 1); _, j, c = np.unique(s, axis=0, return_index=True, return_counts=True); j = j[c == 1]; d = V[E[j, 1]]-V[E[j, 0]]; m = unit(np.cross(d, n[own[j]])); g = np.c_[m, -(m*V[E[j, 0]]).sum(1)]; L = (d**2).sum(1)*3; K = g[:, :, None]*g[:, None, :]*L[:, None, None]; [(np.add.at(Q, E[j, k], K), np.add.at(W, E[j, k], L*.0)) for k in (0, 1)]   # open edges keep their line
    for _ in range(60):
        s = np.unique(np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1), axis=0); a, b = np.r_[s[:, 0], s[:, 1]], np.r_[s[:, 1], s[:, 0]]; v = np.c_[V[b], np.ones(len(b))]; cost = np.einsum('ni,nij,nj->n', v, Q[a]+Q[b], v)/np.maximum(W[a]+W[b], 1e-9)+1e-10*((V[a]-V[b])**2).sum(1); order = np.argsort(cost); fo = np.argsort(F.ravel(), kind='stable')//3; at = np.r_[0, np.cumsum(np.bincount(F.ravel(), minlength=len(V)))]
        to = _fold(V, F, Q, W, a, b, order, cost, err*err, at, fo); F = to[F]; F2 = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
        if len(F2) == len(F): break
        F = F2
    return V[F]

def backs(c, car, names):
    """The body's own black backs, cut by build.py's rule and then thinned: they came with six times the triangles they need."""
    import types; got = []; cut = getattr(_B, 'cover', None) or __import__('build').cover; cut(types.SimpleNamespace(info=c.info, taken=c.taken, raw=lambda part, p, col, tag='', n=None: got.append(p)), car)
    kept = np.concatenate([car.P[k][m] for k, m in c.taken.items()]); T = Tree(kept); nk = unit(np.cross(kept[:, 1]-kept[:, 0], kept[:, 2]-kept[:, 0]))
    for k, p in zip(names, got):
        if len(p):                                                                           # a back that lies right behind a piece that stays, and looks the same way, shows through it in patches
            n = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); hid = np.ones(len(p), bool)
            for w in ((.34, .33, .33), (.9, .05, .05), (.05, .9, .05), (.05, .05, .9)): o = np.einsum('j,njc->nc', np.array(w), p); t, h = T.hit(o-n*.0010, n, .0060); hid &= (h >= 0) & ((nk[h]*n).sum(1) > .5)
            p = p[~hid]
        p = thin(p, .0028, 6e-4); q = p.mean(1); p = p[~((np.abs(p[..., 0]).max(1) < .69) & (q[:, 1] < .15) & (np.abs(q[:, 2]) < .80))];                 # (what still stands in the room between the carpets goes)
        car.P[k] = p; car.N[k] = normals(p.reshape(-1, 3), np.arange(len(p)*3).reshape(-1, 3), 45).reshape(-1, 3, 3); car.UV[k] = np.zeros(p.shape[:2]+(2,))
# ---------------------------------------------------------------- 8. what stays from the old model, roof, floor
def old(c, car):
    """Roof lining, pillars, sills and the bits seen round the open doors come over from the old model (they close the car up), in new colours."""
    c.taken = {}
    for k in ('Body_Headliner', 'Body_CabinTrim', 'Body_CabinDoor_p1', 'Body_CabinDoor_p2'):
        p = car.P[k]; m = p.mean(1); x, y, z = np.abs(m[:, 0]), m[:, 1], m[:, 2]; ax = np.abs(p[..., 0]).min(1)
        if k == 'Body_Headliner': keep = ~((x > .47) & (y < .5355) & (z < -.178) & (z > -.40)); c.raw('Suede', thin(p[keep], .0020), ROOF, 50, 'old')
        else:
            pil = (x > .45) & (y > .212) & ~((z > .37) & (z < .56) & (y < .572)) & ~((x < .625) & (y < .42) & (z > -.55) & (z < .50)); sil = (x > .70) & (y <= .212) & ((z < .455) | (ax > .775)) & ~((z > -.80) & (z < .45) & (y > -.30) & (ax < .74)); keep = pil | sil | (z < -.985) | (y > .5); c.raw('Hard', thin(p[keep & (pil | (y > .5))], .0015), PILL, 45, 'old'); c.raw('Hard', thin(p[keep & ~(pil | (y > .5))], .0020), (26, 26, 28), 45, 'old')
        c.taken[k] = keep
def under(c, far=.012):
    """Old pieces that lie right behind the shape added last, all of the triangle, go: nobody sees them and they would flicker."""
    T = Tree(c.L[-1]['p']); w = np.array([[.34, .33, .33], [.96, .02, .02], [.02, .96, .02], [.02, .02, .96]])
    for l in c.L[:-1]:
        if l['tag'] != 'old' or not len(l['p']): continue
        p = l['p']; n = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); hid = np.ones(len(p), bool)
        for q in w: hid &= T.hit(np.einsum('j,njc->nc', q, p), n, far)[1] >= 0
        l.update({q: l[q][~hid] for q in ('p', 'n', 'uv', 'c')})
def roof(c, car):
    add = c.add; Yp = [.236, .28, .32, .36, .40, .44, .48, .52, .56, .588]; Xp = [.662, .6475, .6335, .6185, .6005, .5805, .5585, .5345, .5075, .4800]; Zp = [.5180, .5030, .4950, .4850, .4760, .4650, .4540, .4410, .4230, .4080]
    for s in (-1, 1):                                                                       # the pillar behind the door: one smooth black panel with round edges
        G = np.array([[(s*(x+a), y, z+d) for d, a in ((-.052, .064), (-.043, .030), (-.034, .0085), (-.022, .0010), (0, 0), (.022, .0010), (.034, .0085), (.042, .030), (.050, .064))] for x, y, z in zip(Xp, Yp, Zp)]); add('Hard', facing(grid(G), (-s, 0, 0)), PILL, crease=70)
    F_ = [(.225, .701, -.798, .675, -.741, .677, -.668, .716, -.660), (.26, .683, -.742, .657, -.687, .658, -.622, .700, -.614), (.32, .648, -.645, .628, -.593, .628, -.535, .672, -.527), (.38, .620, -.549, .592, -.500, .592, -.447, .636, -.435), (.44, .584, -.451, .562, -.408, .562, -.353, .606, -.342), (.48, .557, -.383, .535, -.340, .539, -.285, .580, -.275), (.52, .529, -.317, .507, -.270, .512, -.206, .550, -.195), (.541, .5125, -.277, .4910, -.226, .5005, -.181, .539, -.168)]
    for s in (-1, 1):                                                                       # the windscreen pillar: smooth, round edges, its top end tucked under the roof lining
        G = np.array([[(s*x, y, z) for x, z in ((f+.003, g-.003), (f-.0040, g+.0040), ((f+i)/2-.0085, (g+j)/2+.0015), (i-.0075, j-.0100), (i-.0088, j+.0040), (r-.0088, k-.0140), (r-.0055, k-.0005), (r+.0080, k+.0050), (o, l+.0050))] for y, f, g, i, j, r, k, o, l in F_]); e = G[-1].copy(); e[:, 0] += s*.012; e[:, 1] -= .006; add('Hard', facing(grid(np.r_[G, e[None]]), (-s, 0, 1)), PILL, crease=70); under(c)
    for s in (-1, 1):
        add('Suede', rbox(.400, .150, .013, .0060, 1), ROOF, Fr((s*.300, .5678, -.1960), (1, -s*.06, 0), (0, -.24, -1)), 60); add('Hard', bar(.050, .009, .006, .002), (100, 100, 99), Fr.look((s*.300, .5740, -.1230), (0, -1, .1), (0, 0, -1)))
    f = Fr.look((0, .5870, -.1550), (0, -1, -.17), (0, 0, -1)); add('Hard', plate(rect(.115, .090, .014, 3), .020, .005, seg=2), (112, 112, 111), f.at(0, 0, .0060), 50); add('Detail', plate(rect(.036, .046, .006, 2), .004, .0014), fr=[f.at(a*.030, .010, .0090) for a in (-1, 1)], sw='lamp'); add('Hard', key(.016, .009, .004, .001), (52, 52, 55), [f.at(x, -.030, .0085) for x in (-.020, .020)])
    G = car.P['SeeThrough_Window']; l = comps(G); [c.glass_band(w, .036, side=.016, off=.008, step=.07) for w in (G[l == i] for i in np.unique(l)) if np.ptp(w[..., 0]) > 1 and w[..., 2].mean() < 0]; b = c.L[-1]; k = ~((b['p'][..., 1].max(1) > .53) & (np.abs(b['p'][..., 0]).max(1) < .52)); [b.update({q: b[q][k]}) for q in ('p', 'n', 'uv', 'c') if len(b[q]) == len(k)]      # windscreen: black edge, not along the roof (the lining closes it there)
    c.mirror(Fr.look((0, .4980, -.3480), (.36, -.03, 1)), w=.236, h=.062, d=.034, stem=(0, .5740, -.3230), part='Detail')
    for s in (-1, 1):                                                                       # belts from the pillar to the sill
        belt(c, [(s*.6100, .358, .4640), (s*.630, .250, .4550), (s*.652, .040, .440), (s*.662, -.200, .420), (s*.668, -.370, .400)], nrm=(.15*s, 0, 1), col=(33, 34, 37)); add('Hard', rbox(.022, .062, .046, .006), (30, 30, 32), Fr((s*.6120, .372, .4720))); add('Detail', bar(.052, .034, .003, faces='FUDLR'), fr=Fr.look((s*.6530, .040, .4340), (-s*.35, 0, -1)), sw='satin')
def floor(c):
    add = c.add; Zf = [(-.690, .060), (-.725, -.100), (-.738, -.290), (-.700, -.372), (-.620, -.4040), (-.20, -.4050), (.20, -.4055), (.490, -.4060)]; [add('Carpet', facing(grid(np.array([[[s*x, y, z] for x in (.1175, .40, .745)] for z, y in Zf])), (0, 1, .4)), FLOOR, crease=60) for s in (-1, 1)]
    [add('Carpet', facing(grid(np.array([[[s*x, y, z] for x, y in ((.7450, -.4052), (.7710, -.4040), (.7750, -.3890), (.7870, -.3935))] for z in (-.625, -.20, .20, .490)])), (0, 1, 0)), (24, 24, 27), crease=50) for s in (-1, 1)]                      # over the edge of the sill, under the shut door
    add('Carpet', facing(grid(np.array([[[x, y, z] for x, y in ((-.1160, -.4200), (-.1130, -.350), (-.074, -.2640), (-.050, -.2580), (.050, -.2580), (.074, -.2640), (.1130, -.350), (.1160, -.4200))] for z in (.325, .478)])), (0, 1, 0)), FLOOR, crease=60)
    for s in (1, -1): o = poly([(.190, .620), (.200, .650), (.600, .650), (.655, .560), (.655, .060), (.190, .060)], .03, 3)*[s, 1]; o = o if Polygon(o).exterior.is_ccw else o[::-1]; add('Carpet', plate(o, .006, .003), (21, 21, 24), Fr.look((0, -.3990, 0), (0, 1, 0), (0, 0, -1)))
    for s in (-1, 1): add('Carpet', facing(grid(np.array([[[s*x, y, z] for z in (-.76, -.66, -.575)] for x, y in ((.7400, -.4040), (.7380, -.25), (.7250, -.08), (.7180, .04))])), (-s, 0, 0)), (25, 25, 28), crease=60)

# ---------------------------------------------------------------- 9. doors
def door(c, car, s):
    """A door drawn as the right one; s = 1 the driver's (mirror pad, lock, two windows), s = -1 the other side (one window)."""
    from scipy.interpolate import RegularGridInterpolator
    c.m = s; D = 'Door_R' if s*c.side > 0 else 'Door_L'; q = 'DR' if s*c.side > 0 else 'DL'; sg = 1 if q == 'DR' else -1; T = Tree(np.concatenate([car.P[k] for k in car.P if k.startswith(q+'__') and any(w in k for w in ('JambCover', 'Cabin'))])); zz, yy = np.linspace(-.86, .64, 151), np.linspace(-.46, .40, 87); O = np.array([[sg*.45, y, z] for z in zz for y in yy]); t, _ = T.hit(O, np.tile([sg, 0., 0.], (len(O), 1)), 1.); tab = np.where((t < 1) & (t > .242), .45+t, .905).reshape(len(zz), len(yy)); old_ = RegularGridInterpolator((zz, yy), tab, bounds_error=False, fill_value=.90)
    def oldx(z, y): return np.min([old_(np.stack([z+a, y+b], -1)) for a, b in ((0, 0), (.012, 0), (-.012, 0), (.024, 0), (-.024, 0), (0, .010), (0, -.010))], 0)
    xs_ = curve([-.380, -.366, -.348, -.30, -.20, -.12, -.06, 0, .06, .12, .170, .2090, .2200, .2265, .2300], [.7400, .7220, .7135, .7110, .7090, .7075, .7070, .7080, .7095, .7115, .7145, .7195, .7265, .7355, .7450]); ya = lambda z: np.interp(z, [-.62, -.35, .43], [-.050, -.046, -.098]); rise = lambda z: .0500*smooth(-.655, -.520, z)*smooth(.475, .395, z)
    bump = curve([-.116, -.100, -.080, -.055, -.022, -.010, -.002, .004, .013], [0, .13, .52, .91, 1., .95, .74, .27, 0])
    def X(z, y): z, y = np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)); x = xs_(y)-rise(z)*bump(y-ya(z))-.0060*np.exp(-((y-.19)/.030)**2); return np.where(y < -.370, x, np.minimum(x, np.maximum(np.reshape(oldx(z, y), z.shape)-.0040, .690)))
    zf = curve([-.38, -.35, -.30, -.10, .10, .213], [-.690, -.735, -.762, -.772, -.768, -.735]); zr = curve([-.38, -.36, -.33, -.28, -.20, -.05, .10, .213], [.290, .345, .395, .430, .460, .485, .497, .500])
    HZ, HY = (-.5335, -.3865), (.0735, .1425); PZ, PY = (-.5250, -.1950), (-.2660, -.1660)      # the two hollows: handle, pocket
    Y = np.array([.2300, .2275, .2220, .2130, .198, .172, HY[1], .108, HY[0], .040, 0, -.020, -.034, -.042, -.048, -.055, -.065, -.080, -.100, -.120, -.140, -.155, PY[1], -.205, PY[0], -.300, -.335, -.352, -.366, -.380]); mid = [-.700, -.650, -.600, -.560, HZ[0], -.490, -.435, HZ[1], -.330, -.260, PZ[1], -.120, -.03, .06, .15, .24, .32, .385, .425]
    P = np.zeros((len(mid)+6, len(Y), 3))
    for j, y in enumerate(Y): a, b = float(zf(min(y, .213))), float(zr(min(y, .213))); z = np.r_[a, a+.006, a+.022, np.clip(mid, a+.026, b-.034), b-.026, b-.008, b]; x = X(z, np.full(len(z), y)); x[[0, -1]] += .012; x[[1, -2]] += .003; P[:, j] = np.stack([x, np.full(len(z), y), z], 1)
    hol = lambda Z, Y_: (lambda Q: np.all((Q[..., 2] > Z[0]-1e-4) & (Q[..., 2] < Z[1]+1e-4) & (Q[..., 1] > Y_[0]-1e-4) & (Q[..., 1] < Y_[1]+1e-4), 1)); g = facing(skin(P, [hol(HZ, HY), hol(PZ, PY)]), (-1, 0, 0)); c.add(D+'.Hard', g, tone(g[0], DASH, .10, .13, 9), crease=58); det = D+'.Detail'; out = np.array([-1., 0, 0])
    nrm = lambda z, y: unit(np.stack([-np.ones(np.shape(z)), (X(z, y+.006)-X(z, y-.006))/.012, (X(z+.006, y)-X(z-.006, y))/.012], -1))
    def line(P2, step=.03): q = res(P2, step); return np.c_[X(q[:, 0], q[:, 1]), q[:, 1], q[:, 0]], nrm(q[:, 0], q[:, 1])
    def on(o, lift, depth, bevel, part, col=(255, 255, 255), sw=None, holes=(), nx=6, ny=3, pic=None, dot=False):
        o = np.asarray(o, float); o = o if Polygon(o).exterior.is_ccw else o[::-1]; lo, hi = o.min(0), o.max(0); g = plate(o, depth, bevel, holes, xs=np.linspace(lo[0], hi[0], nx+1)[1:-1], ys=np.linspace(lo[1], hi[1], ny+1)[1:-1], bend=lambda z, y: -X(z, y)+lift); g = dots(c, g) if dot else pics(c, pic, g, (*lo, *hi)) if pic else dye(c, g, sw) if sw in ('steel', 'disc', 'redlens') else g; c.add(D+'.'+part, g, col, Fr((0, 0, 0), (0, 0, 1), (0, 1, 0)), 50, sw=None if (pic or dot or sw in ('steel', 'disc', 'redlens')) else sw)
    # dotted cloth in its long field, narrow in front
    on(poly([(-.592, -.016), (-.560, .020), (-.36, .050), (-.10, .066), (.20, .074), (.425, .070), (.440, .010), (.412, -.072), (.10, -.060), (-.30, -.034), (-.52, -.030)], [.010, .02, .1, .2, .1, .03, .05, .03, .1, .1, .02], 4), .0040, .006, .0024, 'Detail', nx=13, ny=1, dot=True)
    # seams: the edge that sweeps from the window down to the back, the fold over the pocket
    for q_ in ([(-.700, .012), (-.60, .005)], [(.452, .195), (.462, .06), (.448, -.10), (.428, -.20)]): P_, N_ = line(q_, .05); c.add(D+'.Hard', tube(P_+N_*.0003, .0012, 4, (0, 1, 0), caps=False), (16, 16, 18))
    # the handle in its rounded hollow
    x0 = float(X(-.46, .108)); f = Fr.look((x0-.0008, .1080, -.4600), out, (0, 1, 0)); bezel(c, D+'.Hard', f, rect(.1440, .0660, .018, 4), .0100, .0052, .0200, (44, 45, 49), (24, 24, 26), .006); P_ = np.array([f(q_) for q_ in ((-.044, .004, -.010), (-.020, .005, -.0035), (.010, .005, .0005), (.040, .004, .0010), (.052, .003, -.0030))]); c.add(D+'.Hard', sweep(P_, rect(.0075, .0200, .0030, 2), (0, 1, 0)), (54, 55, 59), None, 50); c.add(D+'.Hard', key(.0140, .0300, .012, .003), (48, 49, 53), f.at(.0540, .0010, .0010)); c.add(D+'.Hard', key(.0140, .0180, .010, .002), (50, 51, 55), f.at(-.0560, -.0020, -.0060)); c.add(det, bar(.0070, .0040, .0004, faces='F'), fr=f.at(-.0560, .0030, -.0054), sw='red')
    # switches on the sloping front of the arm rest, the slot to pull at
    n, w, L = ('win4', .0440, .0990) if s > 0 else ('win1', .0330, .0520); z0 = -.4300; y0 = float(ya(z0)); xx = float(X(z0, y0-.012)); f = Fr.look((xx+.0175, y0+.0030, z0), (-.36, .93, -.02), (0, .02, -1)); u = c.sheet.uv[n]; c.add(D+'.Hard', plate(rect(w+.010, L+.014, .006, 3), .016, .003), (34, 35, 38), f.at(0, 0, .0010), 50); f = f.at(0, 0, .0048); c.add(det, plate(rect(w, L, .004, 2), .005, .0010, uvbox=(-w/2, -L/2, w/2, L/2, *u)), fr=f, keep=True); W_, H_ = (40, 90) if s > 0 else (28, 44)
    for x, y, a, b in ([(4, 40, 14, 15), (22, 40, 14, 15), (3, 62, 15.6, 24), (21.4, 62, 15.6, 24)] if s > 0 else [(5, 8, 18, 26)]): b4 = (u[0]+x/W_*(u[2]-u[0]), u[3]-(y+b)/H_*(u[3]-u[1]), u[0]+(x+a)/W_*(u[2]-u[0]), u[3]-y/H_*(u[3]-u[1])); kx, ky = w/W_, L/H_; g = key(a*kx, b*ky, .005, .0014, b4); V = g[0].copy(); V[:, 2] += np.where(V[:, 2] > -.004, -V[:, 1]/(b*ky)*.0030, 0); c.add(det, shift((V, g[1], g[2]), (x+a/2)*kx-w/2, L/2-(y+b/2)*ky, .0046), fr=f, keep=True)
    if s > 0: c.add(det, pics(c, n, shift(lathe([(0, .0052), (.0070, .0046), (.0092, .0010)], 16), 0, L/2-19*L/90, 0), (-w/2, -L/2, w/2, L/2)), fr=f, keep=True)
    zs = np.array([-.250, -.10]); o = np.array([(z, ya(z)+d) for z, d in ((-.262, -.034), (-.105, -.034), (-.098, -.014), (-.255, -.014))]); on(poly(o, .007, 3), .0080, .009, .0024, 'Hard', (42, 43, 47), holes=[(inset(poly(o, .007, 3), .0050), .006, .001)], nx=2, ny=1); on(inset(poly(o, .007, 3), .0046), .0038, .001, 0, 'Hard', (9, 9, 10), nx=2, ny=1)
    # pocket with its raised lip, speaker mesh, the red lamp at the back
    x0 = float(X(-.36, -.216)); f = Fr.look((x0-.0008, -.2160, -.3600), out, (0, 1, 0)); o = poly([(-.1610, -.0470), (.1610, -.0470), (.1610, .0470), (-.1610, .0470)], .014, 4); bezel(c, D+'.Hard', f, o, .0120, .0060, .0180, (46, 47, 51), (17, 17, 19), .006); q_ = [f((a, -.0080+.002*np.sin(a*20), .0070)) for a in np.linspace(-.154, .156, 5)]; c.add(D+'.Hard', facing(grid(np.array([q_, [f((a, -.0490, .0085)) for a in np.linspace(-.151, .156, 5)]])), out), (47, 48, 52)); c.add(D+'.Hard', tube(np.array(q_), .0048, 7, (0, 1, 0)), (50, 51, 55))
    o = poly([(-.722, -.150), (-.590, -.150), (-.545, -.180), (-.545, -.320), (-.660, -.320), (-.722, -.255)], [.02, .02, .03, .02, .05, .04], 4); on(o, .0044, .006, .0024, 'Detail', pic='mesh', nx=2, ny=2)
    f = Fr.look((float(X(.225, -.3080))-.0045, -.3080, .2250), out); c.add(D+'.Hard', plate(rect(.072, .044, .008, 3), .006, .002), (24, 24, 26), f.at(0, 0, .0010)); c.add(det, dye(c, plate(rect(.060, .033, .006, 3), .004, .0014), 'redlens'), fr=f.at(0, 0, .0050))
    p = car.P[q+'__Body_CabinDoor_p1']; m = (p[..., 1].mean(1) > .198) & (p[..., 2].mean(1) < -.42); p = p[m]; l = comps(p)      # the three-cornered panel behind the mirror stays from the old door (what else was old is closed by the door's own black back)
    for i in np.unique(l):
        w = p[l == i]
        if w[..., 1].max() > .255 and w[..., 2].min() > -.70: c.raw(D+'.Hard', thin(w, .0012), (30, 30, 33), 45, 'old')
    c.m = 1

# ---------------------------------------------------------------- all of it
def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); dash(c); middle(c); brow(c); cluster(c); knees(c); wheel(c); console(c); pedals(c); frontseat(c, .385, 1); frontseat(c, -.385, -1); rear(c); rearside(c, 1); rearside(c, -1); old(c, car); roof(c, car); floor(c); door(c, car, 1); door(c, car, -1)
    eye = [CX, .465, .120]; no = ['DR__', 'DL__']
    c.info.update(cover=['Body_JambCover', 'Body_JambCover2', 'Body_JambCover3', 'Body_JambCover4', 'Body_JambCover5'], merge=dict(Carpet='Suede'), eye=eye, old_wheel=(.3267, .1233, -.3733), ref=['SeeThrough_Window', 'Body_Carbon_p1', 'Body_Carbon_p2', 'Body_Trim', 'Body_Rubber', 'Body_Grille_p2', 'Body_Base'],
        old=['Body_CabinCloth', 'Body_CabinDoor_p1', 'Body_CabinDoor_p2', 'Body_CabinMetal', 'Body_CabinTrim', 'Body_Cabin_p1', 'Body_Cabin_p2', 'Body_Carpet', 'Body_Headliner', 'Body_Leather', 'SteeringWheel_t10', 'SteeringWheel_t10.001'],
        views=dict(eye=dict(eye=eye, down=15, fov=62), pov=dict(eye=[CX, .470, .160], down=9, fov=76), console=dict(eye=[.30, .42, .16], at=[.0, -.10, -.26], fov=58), dash=dict(eye=[-.05, .46, .22], at=[.02, .06, -.50], fov=78), stack=dict(eye=[.06, .24, .05], at=[0, .04, -.43], fov=52), wheel=dict(eye=[.20, .33, .06], at=[.34, .13, -.42], fov=54), dials=dict(eye=[CX, .33, -.16], at=[CX, .195, -.55], fov=52),
            doorR=dict(eye=[-.10, .20, -.12], at=[.72, -.06, -.12], fov=76), doorL=dict(eye=[.10, .20, -.12], at=[-.72, -.06, -.12], fov=76), seats=dict(eye=[0, .44, -.36], at=[0, .0, .60], fov=84), rear=dict(eye=[-.16, .46, .30], at=[.06, .02, 1.00], fov=80), feet=dict(eye=[.36, .02, -.15], at=[.38, -.30, -.70], fov=70), roof=dict(eye=[.10, .10, .35], at=[0, .56, -.22], fov=80), top=dict(eye=[0, 2.4, .05], at=[0, 0, .05], fov=50, hide=['Paint', 'Trim', 'Suede.old', 'Headliner']),
            r12=dict(eye=[-.60, .50, .13], at=[.03, .00, -.46], fov=62, hide=['Paint']), r10=dict(eye=[.40, .52, .16], at=[.14, -.01, -.42], fov=74, hide=['Paint']), r11=dict(eye=[CX+.01, .325, -.235], at=[CX, .205, -.55], fov=56, hide=['SteeringWheel', 'Pad', 'Wheel']), r13=dict(eye=[.03, .315, -.33], at=[.01, .225, -.575], fov=60), r14=dict(eye=[.02, .19, -.13], at=[.005, .025, -.43], fov=52), r15=dict(eye=[-.24, .22, -.02], at=[.02, -.10, -.26], fov=56),
            r16=dict(eye=[1.22, .34, -.36], at=[.20, .00, .12], fov=58, hide=['DR', 'Door_R']), r17=dict(eye=[-1.18, .34, -.36], at=[-.20, .02, .12], fov=58, hide=['DL', 'Door_L']), r18=dict(eye=[-.03, .47, .38], at=[.05, .02, .95], fov=84), r20=dict(eye=[-.85, .06, -.14], at=[.72, -.03, -.14], fov=33, only=['Door_R', 'DR__Body_Trim']), outR=dict(eye=[2.6, .7, -.4], at=[0, .15, .1], fov=40), outF=dict(eye=[1.0, 1.15, -2.6], at=[0, .2, -.1], fov=40)))
    backs(c, car, c.info['cover'])
    for k in list(car.P):                                                                    # the car's own rubbers and grilles stay in the game: under a name with 'Trim' the checks and the test pictures know they are there
        b = k.split('__')[-1]
        if b in ('Body_Rubber', 'Body_Grille_p2', 'Body_Base', 'Body_Carbon_p1', 'Body_Carbon_p2'):
            for q in (car.P, car.N, car.UV): q[k.replace('Body_', 'Body_Trim')] = q.pop(k)
    return c
