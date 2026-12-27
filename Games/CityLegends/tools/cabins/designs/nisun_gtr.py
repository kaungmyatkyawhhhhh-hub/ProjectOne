"""Horizon R35 (nisun_gtr): the big Japanese coupe of 2012 in its black-and-red trim, driver on the right, 6-speed paddle box.
Studied 27 Dec 2026 from photos of right-hand-drive cars (links in the vault note "inside nisun_gtr"). All numbers in metres.
No maker's names; the picture holds no dot, checker or bar patterns."""
from kit import *
from car import comps
import sys
ID = 'nisun_gtr'
_B = sys.modules.get('__main__')                                                            # moving pieces the kit has no kind for yet: they borrow a material
for _k, _v in dict(PaddleL='Metal', PaddleR='Metal', StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items():
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])
LEA, TOP, HARD, SOFT, RED, PERF, FELT, ROOF, FLOOR = (39, 39, 42), (41, 41, 44), (36, 36, 39), (26, 26, 28), (138, 27, 38), (43, 43, 46), (26, 26, 28), (27, 27, 30), (30, 27, 33)
WHITE_, KEYC = (222, 224, 224), (31, 32, 35)

# ---------------------------------------------------------------- the picture
def pictures(s):
    def twill(p, x0, y0, x1, y1):                                                            # carbon look: soft slanted bands, never squares
        p.box(x0, y0, x1, y1, (34, 35, 38), .30)
        for i, x in enumerate(np.arange(x0-(y1-y0), x1, 2.6)):
            a, b = max(x, x0), min(x+(y1-y0), x1)
            if b > a: p.line([(a, y0+(a-x)), (b, y0+(b-x))], 1.25, (60, 61, 66) if i % 2 else (38, 39, 43))
    def button(p, x, y, w, h, t=None, size=3.1, ic=None): p.box(x-.5, y-.5, x+w+.5, y+h+.5, (9, 9, 10), .5, rad=1.4); p.box(x, y, x+w, y+h, KEYC, .5, rad=1.1); p.line([(x+1, y+.5), (x+w-1, y+.5)], .35, (62, 63, 67)); (p.text(x+w/2, y+h/2+.1, t, size, WHITE_, 'narrow') if t else None); (icon(p, ic, x+w/2, y+h/2, h*.62, WHITE_, .55) if ic else None)
    def dials(p):                                                                           # 290 x 130 mm: five rings, white numbers, everything dark behind them
        p.box(0, 0, p.w, p.h, (11, 11, 13), .6); X, Y = 145, 65; ang = lambda i: -232.5+21.5*i
        sx, sy = X-84, Y+8.5; p.dot(sx, sy, 41, (8, 8, 10), .5); p.ring(sx, sy, 39.5, .5, (70, 72, 76))
        for i in range(27): a = rad(ang(i/2)); d = np.array([np.sin(a), -np.cos(a)]); o = np.array([sx, sy]); p.line([o+d*39, o+d*(33.5 if i % 2 == 0 else 36)], 1.2 if i % 2 == 0 else .7, WHITE_)
        for i, t in enumerate((0, 20, 40, 60, 80, 100, 130, 160, 190, 220, 250, 280, 310, 340)): a = rad(ang(i)); p.text(sx+np.sin(a)*29.0, sy-np.cos(a)*29.0, str(t), 3.6 if i > 4 else 5.0, WHITE_, 'din')
        p.text(sx, sy-15.5, 'km/h', 3.2, WHITE_, 'din')
        p.dot(X, Y, 52, (8, 8, 10), .5); r0, r1 = -133, 71
        for i in range(41): a = rad(r0+(r1-r0)*i/40); d = np.array([np.sin(a), -np.cos(a)]); o = np.array([X, Y]); p.line([o+d*48.5, o+d*(41 if i % 5 == 0 else 45)], 1.6 if i % 5 == 0 else .8, (236, 44, 34) if i >= 35 else WHITE_)
        p.arc(X, Y, 49, r0+(r1-r0)*35/40, r1, 1.3, (214, 36, 30)); p.arc(X, Y, 30, r0, r1, 1.6, (52, 54, 58)); p.arc(X, Y, 28, r0, r1, 1., (24, 25, 28))
        for i in range(9): a = rad(r0+(r1-r0)*i/8); p.text(X+np.sin(a)*35.6, Y-np.cos(a)*35.6, str(i), 7.6, (236, 60, 48) if i >= 7 else WHITE_, 'din')
        p.text(X, Y-21.5, 'x1000r/min', 3.1, WHITE_, 'din'); p.dot(X, Y, 17, (24, 25, 28), .4); p.dot(X, Y, 12.5, (13, 13, 15), .4)
        q = [(X+13, Y+9), (X+44.5, Y+9), (X+42, Y+22), (X+33, Y+35), (X+20, Y+43), (X-14, Y+43), (X-3, Y+22)]; p.poly(q, (28, 44, 84), .15); p.poly([(X+7.6, Y+16), (X+43.4, Y+16), (X+40, Y+26), (X+33, Y+34), (X-8.2, Y+34), (X-3, Y+22)], (150, 186, 166), .15)
        p.text(X+42, Y+12.8, '12840', 4.6, (214, 226, 240), 'din', 'rm'); p.text(X+30, Y+20.4, 'TRIP A', 3.2, (26, 44, 60), 'narrow', 'rm'); p.text(X+35, Y+27.4, '182.4 km', 4.4, (26, 44, 60), 'din', 'rm'); p.text(X+18, Y+38.6, 'D/N', 3.2, (190, 208, 232), 'narrow')
        gx, gy = X+71, Y-20; p.dot(gx, gy, 22, (10, 11, 14), .3); p.dot(gx, gy, 16.5, (24, 74, 188), .2)   # (the gear itself is left out: the game writes it, middle (216, 45) mm, 12 mm high)
        for cx, cy, hi, lo, ic in ((X+73, Y+24.5, 'F', 'E', 'pump'), (X+108.5, Y+2.5, 'H', 'C', 'temp')):
            R = 21 if ic == 'pump' else 19.5; p.dot(cx, cy, R, (8, 8, 10), .5); ox = cx+6
            for a in (-48, -76, -103, -131): d = np.array([np.sin(rad(a)), -np.cos(rad(a))]); o = np.array([ox, cy]); p.line([o+d*24, o+d*(20.5 if a in (-48, -131) else 22)], 1.1 if a in (-48, -131) else .7, (236, 60, 48) if (ic, a) in (('pump', -131), ('temp', -48)) else WHITE_)
            p.text(cx-2.5, cy-12.5, hi, 4.4, WHITE_, 'din'); p.text(cx-2.5, cy+12.5, lo, 4.4, WHITE_, 'din'); icon(p, ic, cx+10.5, cy-9, 5.4, WHITE_)
    s.put('dials', 290, 130, dials, 2.15)
    def stack(p):                                                                           # radio above, climate below, on carbon weave
        twill(p, 0, 0, p.w, p.h); p.frame(.4, .4, p.w-.4, p.h-.4, .8, (18, 18, 20), .4)
        for i in range(6): x = 68+i*19.4; p.dot(x, 17, 4.6, (9, 9, 10)); p.dot(x, 17, 4., KEYC, .5); p.text(x, 17.1, str(i+1), 4., WHITE_, 'narrow')
        for i, t in enumerate(('TV/AUX', 'DISC', 'FM/AM')): button(p, 62+i*37, 28, 34.5, 8.6, t, 3.8)
        for i, t in enumerate(('SEEK', 'TRACK', 'PROG', 'SCAN')): button(p, 62+i*27.7, 42, 25.3, 8.6, t, 3.6)
        for x, t in ((35, 'VOL'), (194, 'TUNE')): p.dot(x, 31, 15, (24, 25, 27), .4); p.text(x, 49.5, t, 3.4, WHITE_, 'narrow')
        for x, t in ((35, 'PUSH DUAL'), (106, 'PUSH OFF'), (184, 'PUSH AUTO')):
            p.dot(x, 96, 17.5, (24, 25, 27), .4); p.text(x, 117.5, t, 3.2, WHITE_, 'narrow')
            if x != 106: p.arc(x, 96, 16.2, -140, -8, 2., (52, 116, 214)); p.arc(x, 96, 16.2, 8, 140, 2., (206, 44, 38))
            else: [p.line([(x+np.sin(rad(a))*15, 96-np.cos(rad(a))*15), (x+np.sin(rad(a))*(17+abs(a+130)*.008), 96-np.cos(rad(a))*(17+abs(a+130)*.008))], 1., WHITE_) for a in range(-130, 131, 26)]
        for j, (a, b) in enumerate((('front', 'recirc'), ('MODE', 'A/C'), ('rear', 'front'))):
            y = 68+j*20.5
            for x, k in ((57.5, a), (130, b)): button(p, x, y, 27, 9.6, k if k.isupper() else None, 4., None if k.isupper() else k); (p.box(x+2, y+3.4, x+5, y+6.4, (255, 150, 40) if (x, j) in ((130, 0), (130, 1)) else (62, 44, 24), .3, rad=.6) if x > 100 or j else None)
    s.put('stack', 232, 134, stack, 2.1)
    def cd(p): twill(p, 0, 0, p.w, p.h); p.box(16, 9, 196, 24, (14, 14, 16), .4, rad=2); p.box(22, 13, 172, 17.5, (3, 3, 4), .6, rad=1.5); button(p, 178, 12, 14, 7, None, 3, 'up'); p.box(121, 48, 163, 61, (120, 122, 126), .3, 1, rad=1); p.frame(122.2, 49.2, 161.8, 59.8, .5, (74, 76, 80), .4, 1)
    s.put('cd', 222, 122, cd, 1.)
    def row(p): p.box(0, 0, p.w, p.h, (15, 15, 17), .4); [button(p, 2+i*27.6+(3 if i > 2 else 0), 2, 25.8, 9, t, 3.7) for i, t in enumerate(('SETTING', 'AUDIO', 'INFO', 'DEST', 'ROUTE', 'MAP'))]
    s.put('row', 170, 13, row, 2.1)
    s.put('func', 32, 24, lambda p: (p.box(0, 0, p.w, p.h, (15, 15, 17), .4), button(p, 1.5, 2, 29, 9, 'FUNCTION', 3.8), button(p, 1.5, 13, 29, 9, 'BACK', 3.8)), 2.1)
    s.put('enter', 22, 22, lambda p: (p.box(0, 0, 22, 22, KEYC, .45), p.text(11, 11, 'ENTER', 4.2, WHITE_, 'narrow')), 2.)
    for n, t, ic in (('tog1', 'SAVE', 'gear'), ('tog2', 'COMF', 'damp'), ('tog3', 'OFF', 'slip')):
        def tog(p, t=t, ic=ic):
            p.box(0, 0, p.w, p.h, (15, 15, 17), .3, rad=1.5); p.box(1.5, 6, 23, 22, (4, 4, 5), .5, rad=1); p.box(25, 2, 45, 24, KEYC, .45, rad=1.2); p.text(35, 6.2, 'R', 5.2, WHITE_, 'din'); p.text(35, 20, t, 3.6, WHITE_, 'narrow'); w = .7
            if ic == 'gear': p.ring(35, 13, 3, w, WHITE_); p.line([(35, 9), (35, 17)], w, WHITE_); p.line([(31, 13), (39, 13)], w, WHITE_)
            elif ic == 'damp': p.box(33.4, 9.6, 36.6, 14, WHITE_, .4); p.line([(35, 14), (35, 17)], w, WHITE_); p.line([(32, 17), (38, 17)], w, WHITE_)
            else: icon(p, 'car', 35, 12.4, 8, WHITE_, .6); p.line([(32, 16), (34, 15), (36, 17), (38, 16)], .6, WHITE_)
        s.put(n, 47, 26, tog, 2.1)
    s.put('hazard', 25, 26, lambda p: (p.box(0, 0, p.w, p.h, (15, 15, 17), .3, rad=1.5), p.box(1.5, 1.5, 23.5, 24.5, KEYC, .45, rad=1.2), icon(p, 'hazard', 12.5, 13, 15, (222, 40, 34), 1.4)), 2.1)
    s.put('trip', 34, 66, lambda p: (p.box(0, 0, p.w, p.h, (16, 16, 18), .5, rad=2), p.box(2, 2, 32, 24, KEYC, .5, rad=1.5), [p.text(17, 7+i*6, t, 4., WHITE_, 'narrow') for i, t in enumerate(('TRIP', 'A / B', 'RESET'))], p.box(2, 27, 32, 64, KEYC, .5, rad=1.5), icon(p, 'up', 17, 33, 4, WHITE_), icon(p, 'down', 17, 58, 4, WHITE_), p.arc(17, 47, 5, -90, 90, .8, WHITE_), [p.line([(17+np.sin(rad(a))*6.5, 47-np.cos(rad(a))*6.5), (17+np.sin(rad(a))*9, 47-np.cos(rad(a))*9)], .8, WHITE_) for a in (-70, -35, 0, 35, 70)]), 2.1)
    s.put('rsw', 34, 50, lambda p: (p.box(0, 0, p.w, p.h, (16, 16, 18), .5, rad=2), p.box(2, 2, 32, 24, KEYC, .5, rad=1.5), p.frame(12.5, 8.5, 20, 16, 1., WHITE_, rad=1), p.line([(15, 18.4), (22.4, 18.4), (22.4, 11)], 1., WHITE_), p.box(2, 26, 32, 48, KEYC, .5, rad=1.5), p.dot(17, 37, 3.2, WHITE_)), 2.1)
    s.put('beamsw', 17, 25, lambda p: (p.box(0, 0, p.w, p.h, KEYC, .5, rad=1.5), icon(p, 'car', 8.5, 11, 10, WHITE_, .8), p.line([(3, 18), (14, 18)], .7, WHITE_)), 2.)
    def win(p, four=True):                                                                   # window switches on a black plate
        p.box(0, 0, p.w, p.h, (12, 12, 13), .2, rad=2); xs = (12.5, 31.5) if four else (17,)
        for j in range(2 if four else 1):
            for x in xs: y = 40+j*31 if four else 40; p.box(x-8.2, y-12, x+8.2, y+12, KEYC, .45, rad=1.5); p.box(x-7, y+1.5, x+7, y+10.5, (58, 60, 64), .4, rad=1.2); icon(p, 'window', x, y-5.4, 6, WHITE_, .6)
        button(p, 4, 9, p.w-8, 12, None, 3, 'lock')
    s.put('win4', 44, 92, win, 1.8); s.put('win1', 34, 62, lambda p: win(p, False), 1.8)
    def gate(p):                                                                            # the plate round the lever's slot
        p.box(0, 0, p.w, p.h, (33, 33, 35), .55); [p.text(x, y, t, 4.6, WHITE_, 'din') for x, y, t in ((23, 23, 'R'), (23, 47, 'N'), (23, 72, 'A'), (56, 80, 'M'), (56, 62, '+'), (40, 86, '-'))]
    s.put('gate', 74, 100, gate, 1.8)
    s.put('start', 34, 34, lambda p: (p.box(0, 0, 34, 34, (150, 20, 22), .3), p.dot(17, 17, 13.5, (182, 26, 26), .25), p.text(17, 11.6, 'ENGINE', 4., (245, 238, 236), 'narrow'), p.text(17, 17.4, 'START', 4.6, (245, 238, 236), 'narrow'), p.text(17, 23.2, 'STOP', 4., (245, 238, 236), 'narrow')), 2.1)
    def stitch(p):                                                                          # two rows of pale thread along a seam in black leather (100 mm, repeats)
        p.box(0, 0, p.w, p.h, (40, 40, 43), .62); p.box(0, 4.3, p.w, 5.1, (15, 15, 17), .7)
        for y in (2.3, 7.1): [p.line([(x+.9, y), (x+4.6, y+.12)], .95, (140, 140, 143), .7) for x in np.arange(0, 100, 5.5556)]
    s.put('stitch', 100, 9.4, stitch, 3.); s.put('stitch1', 100, 5, lambda p: (p.box(0, 0, p.w, p.h, (40, 40, 43), .62), [p.line([(x+.9, 2.5), (x+4.6, 2.6)], 1., (140, 140, 143), .7) for x in np.arange(0, 100, 5.5556)]), 3.); s.put('stitchr', 100, 5, lambda p: (p.box(0, 0, p.w, p.h, (108, 20, 30), .62), [p.line([(x+.9, 2.5), (x+4.6, 2.6)], 1., (70, 10, 18), .7) for x in np.arange(0, 100, 5.5556)]), 3.)
    s.put('speaker', 60, 60, cloth(base=(23, 23, 25), style='plain', seed=8), 1.)
    s.put('felt', 160, 90, cloth(base=(33, 32, 35), style='plain', seed=5), 1.); s.put('smoke', 5, 5, lambda p: p.box(0, 0, 5, 5, (78, 80, 85), .26, 1), 2.); s.put('steel', 5, 5, lambda p: p.box(0, 0, 5, 5, (128, 130, 135), .24, 1), 2.); s.put('ink', 5, 5, lambda p: p.box(0, 0, 5, 5, (17, 17, 19), .55), 2.); s.put('silk', 5, 5, lambda p: p.box(0, 0, 5, 5, (186, 188, 192), .3, 1), 2.); s.put('buckle', 5, 5, lambda p: p.box(0, 0, 5, 5, (206, 34, 40), .35), 2.)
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
def air(c, fr, R=.0465, col=(27, 27, 30)):
    """The round vent: bright thin ring, dark cone, a cap above and three slats bent like smiles."""
    c.add('Detail', dye(c, lathe([(R*.855, -.004), (R*.868, .0040), (R*.93, .0066), (R*.985, .0045), (R, -.003)], 28), 'silk'), fr=fr); r = R*.855
    c.add('Hard', lathe([(r*.98, -.030), (r*1.005, -.003)], 22), (17, 17, 19), fr); c.add('Hard', disc(circle(r*1.083, 8), -.030), (8, 8, 9), fr); r *= .955
    arc_ = lambda y0, x: y0+.30*r*(x/r)**2; a = np.linspace(np.pi*.86, np.pi*.14, 10); top = np.stack([np.cos(a), np.sin(a)], 1)*r; lo = np.stack([np.linspace(top[-1, 0], top[0, 0], 7)[1:-1]]*2, 1); lo[:, 1] = arc_(.20*r, lo[:, 0]); o = np.r_[top, lo]; o = o[::-1]
    c.add('Hard', plate(o, .010, .0022, bend=lambda x, y: .0022*(1-(x/r)**2)), col, fr.at(0, 0, .0005)); c.add('Hard', plate(circle(r*.20, 12, 0, .58*r, r*.11), .002, .0008), (19, 19, 21), fr.at(0, 0, .0036))
    for y0 in (-.10*r, -.40*r, -.70*r):
        w = np.sqrt(max(.05, 1-(abs(y0)/r+.10)**2))*r*.985; x = np.linspace(-w, w, 7); y = arc_(y0, x); z = .0015*(1-(x/r)**2); G = np.array([np.stack([x, y+b, z+d], 1) for b, d in ((.0068, -.020), (.0044, 0), (-.0012, -.0004), (.0010, -.016))]); c.add('Hard', facing(grid(G), (0, 0, 1)), col, fr, 50)
def zy(P, x): P = np.asarray(P, float); return np.stack([np.full(len(P), x), P[:, 1], P[:, 0]], -1)

# ---------------------------------------------------------------- 1. the dash
ZW = curve([0, .25, .37, .50, .60, .66, .70, .78], [-.900, -.887, -.860, -.820, -.772, -.728, -.690, -.60])
SIDE = lambda z: np.interp(z, [-.66, -.60, -.555, -.50, -.45, -.385], [.70, .735, .725, .676, .658, .648])   # how wide the dash may be: the doors close round it
def squeeze(c, n0):
    for l in c.L[n0:]: q = l['p']; w = SIDE(q[..., 2]); q[..., 0] = np.clip(q[..., 0], -w, w)
SEAM = [(-.4560, .2592), (-.4478, .2540), (-.4452, .2470), (-.4440, .2420), (-.4370, .2400), (-.4240, .2365), (-.4150, .2325)]
FACE_ = [(-.4090, .2280), (-.4000, .2040), (-.3895, .1760), (-.3820, .1500), (-.3780, .1240)]
UNDER = [(-.3790, .1040), (-.3860, .0860), (-.4010, .0710), (-.4200, .0600), (-.4265, .0550), (-.4265, .0500), (-.4420, .0200), (-.4720, -.0150), (-.5220, -.0600), (-.5920, -.1050), (-.64, -.12)]
LEGL = [(-.4480, .2592), (-.4360, .2540), (-.4240, .2470), (-.4140, .2420), (-.4060, .2380), (-.3940, .2300), (-.3830, .2200), (-.3700, .2090), (-.3500, .1860), (-.3270, .1580), (-.2980, .1220), (-.2730, .0880), (-.2620, .0660), (-.2520, .0420), (-.2430, .0180), (-.2320, -.0040), (-.2270, -.0120), (-.2240, -.0180), (-.2080, -.0400), (-.1930, -.0580), (-.1780, -.0740), (-.1680, -.0900), (-.1630, -.1050)]
def top7(x, drv=0.):
    w = float(ZW(abs(x)))+.008; m = w+(-.665-w)*.5 if w < -.68 else -.675; L = A((w, .2865), (m, .2985), (-.66, .3062), (-.60, .3010), (-.55, .2915), (-.50, .2775), (-.462, .2625)); L[1, 0] = max(L[1, 0], w+.002); L[2, 0] = max(-.66, w+.004); D = L.copy(); D[3:, 1] = (.3055, .3030, .2980, .2940); return L*(1-drv)+D*drv
def dash(c):
    add = c.add; n0 = len(c.L)
    # passenger side: from the glass over the soft top, the sewn edge, the bulge with its two vents, down under it
    R = np.array(SEAM+FACE_+UNDER); G = np.array(LEGL); VX = (-.578, -.268); ph = .053
    def left(x):
        g = smooth(-.214, -.140, x); q = R*(1-g)+G*g; e = smooth(-.634, -.656, x); q[:, 0] -= .030*e**2*smooth(-.50, -.43, q[:, 0]); return np.r_[top7(x, smooth(-.21, -.12, x)), q]
    xs = np.unique(np.r_[-.76, -.735, -.71, -.69, -.672, -.660, -.656, -.651, -.644, -.638, [v+d for v in VX for d in (-ph, 0, ph)], (-.42,), np.linspace(-.200, -.14, 7), -.130, -.121]); sec = np.array([left(x) for x in xs]); P = np.array([zy(q, x) for q, x in zip(sec, xs)]); k0 = 7+len(SEAM); holes = [inside(x=(v-ph, v+ph), y=(.1235, .2285), z=(-.42, -.36)) for v in VX]
    g = skin(np.swapaxes(P, 0, 1), holes); parts = [facing(g, (0, .3, 1))]
    F = np.array(FACE_); zf = lambda y: np.interp(y, F[::-1, 1], F[::-1, 0])
    for v in VX:                                                                             # the squares round the two vents, with a round opening that follows the bulge
        o = np.array([(v-ph, .124), (v+ph, .124), (v+ph, .228), (v-ph, .228)]); o = cuts(o, xs=(v,), ys=F[1:-1, 1]); V2, F2 = fill(o, [circle(.0422, 36, v, .176, .0422*.965)], xs=(v,), ys=F[1:-1, 1]); parts.append((np.c_[V2, zf(V2[:, 1])], F2))
    g = join(*[(q[0], q[1]) for q in parts]); q = g[0]; q[:, 0] = np.where(q[:, 0] < -.617, -.617+(q[:, 0]+.617)*(1-.88*smooth(.206, .178, q[:, 1])), q[:, 0]); add('Leather', g, tone(g[0], TOP, .10, .14), crease=50); squeeze(c, n0); n1 = len(c.L)
    for v in VX: q = Fr.look((v, .176, -.3868), (0, .285, .96)); air(c, q, .0470); add('Hard', lathe([(.0468, -.0024), (.0460, -.0190)], 24), (17, 17, 19), q)   # the collar shuts the slit between ring and leather
    add('Hard', lathe([(.0455, -.0185), (.0600, -.0185)], 16), (14, 14, 15), q)              # and a dark ring behind the middle one
    # driver's side: the top behind the brow, then the knee pad
    m0 = len(c.L); xr = np.unique(np.r_[-.122, -.05, .05, .13, .2, .3, .4, .5, .56, .60, .64, .66, .68, .70, .72, .74, .76]); P = np.array([zy(np.r_[top7(x, 1.)[:6], [(-.488, .290), (-.484, .21)]], x) for x in xr]); add('Leather', facing(grid(np.swapaxes(P, 0, 1)), (0, 1, .2)), TOP, crease=50)
    K = np.array([(-.50, .2120), (-.425, .2115), (-.400, .2100), (-.393, .2040), (-.3905, .1950), (-.3895, .1780), (-.3895, .1665), (-.3940, .1645), (-.3940, .1615), (-.3870, .1590), (-.3845, .1400), (-.3835, .1100), (-.3860, .0800), (-.3930, .0550), (-.4080, .0300), (-.4330, .0020), (-.4650, -.0280), (-.5250, -.0620), (-.6000, -.0950), (-.64, -.115)])
    L2 = np.array([(-.45, .2250), (-.40, .2160), (-.3740, .2050), (-.3580, .1960), (-.3500, .1860), (-.3370, .1705), (-.3290, .1600), (-.3250, .1550), (-.3210, .1500), (-.3150, .1425), (-.2980, .1220), (-.2770, .0950), (-.2620, .0660), (-.2495, .0360), (-.2380, .0080), (-.2230, -.0200), (-.2050, -.0430), (-.1880, -.0640), (-.1720, -.0840), (-.1630, -.1050)])
    def right(x):
        k_ = K.copy(); low = 1-smooth(.538, .558, x); k_[:9, 1] = k_[:9, 1]*(1-low)+(.150-(.212-k_[:9, 1])*.06)*low; k_[:4, 0] = k_[:4, 0]*(1-low)+np.array([-.45, -.43, -.41, -.396])*low; g = 1-smooth(.140, .222, x); q = k_*(1-g)+L2*g; e = smooth(.628, .652, x); q[:, 0] -= .028*e**2*smooth(-.50, -.42, q[:, 0]); return q
    xk = np.r_[.121, .130, np.linspace(.140, .222, 7), .30, .42, .536, .541, .560, .60, .628, .636, .643, .648, .653, .66]; P = np.array([zy(right(x), x) for x in xk], float); P[..., 0] = np.where(P[..., 0] > .6, .6+(P[..., 0]-.6)*(1-.45*smooth(.206, .178, P[..., 1])), P[..., 0]); g = facing(grid(np.swapaxes(P, 0, 1)), (0, 0, 1)); add('Leather', g, tone(g[0], LEA, .10, .14, 5), crease=50); squeeze(c, m0)
    # the sewn edge of the passenger panel: along its top, round the right vent and down to the console
    s = Lay(c, n0, n1); fwd = (0, 0, -1); P, N = s([(-.640, .2325, 0), (-.40, .2325, 0), (-.285, .2325, 0), (-.235, .2290, 0), (-.203, .2160, 0), (-.180, .1920, 0), (-.165, .1580, 0), (-.155, .1150, 0), (-.150, .0600, 0), (-.147, .0000, 0), (-.144, -.0550, 0)], (0, -.1, -1), .012); ribbon(c, 'Detail', P, N); S_ = unit(np.cross(unit(np.gradient(P, axis=0)), N)); S_ = S_ if S_[2] @ A(0, 1, 0) > 0 else -S_; add('Hard', tube((P+S_*.0085)[::2]-N[::2]*.0002, .0019, 4, (0, 0, 1), caps=False), (12, 12, 13))
    P, N = s([(-.182, .160, 0), (-.196, .130, 0), (-.214, .100, 0), (-.232, .080, 0)], fwd, .01); add('Hard', tube(P-N*.0004, .0013, 4, (0, 0, 1)), (15, 15, 17))
    P, N = s([(-.560, .035, 0), (-.30, .035, 0)], fwd, .05); add('Hard', plate(rect(.082, .022, .008, 3), .006, .002, [(rect(.066, .010, .004, 2), .003, .0008)]), SOFT, Fr.look(P[len(P)//2]+N[0]*.004, N[0])); add('Hard', disc(rect(.066, .010, .004, 2), 0), (10, 10, 11), Fr.look(P[len(P)//2]+N[0]*.0015, N[0]))
    s = Lay(c, m0); P, N = s([(.135, .185, 0), (.141, .13, 0), (.144, .06, 0), (.146, 0, 0), (.146, -.055, 0)], fwd, .014); ribbon(c, 'Detail', P, N)
    # speaker grille on top in the middle, sensors
    f = Fr.look((.02, .3045, -.735), (0, 1, .02), (0, 0, -1)); o = poly([(-.115, -.045), (.115, -.045), (.095, .055), (-.095, .055)], .014, 3); add('Hard', plate(o, .006, .002), (24, 24, 26), f.at(0, 0, .0035)); add('Hard', plate(inset(o, .006), .002, .0006), (18, 18, 20), f.at(0, 0, .0052))
    # the strip under the outer vent: round knob and rocker; a small slot grille at the outer end below
    f = Fr.look((.566, .1835, -.3890), (0, .08, 1)); knob(c, f, .0105, .013, col=(34, 34, 37)); add('Hard', lathe([(.0118, .0022), (.0142, .0022), (.0150, 0)], 24), (18, 18, 20), f); picture(c, 'beamsw', Fr.look((.618, .1835, -.3860), (0, .08, 1)), .017, .025, .0015, .006, .0012); add('Hard', plate(rect(.021, .029, .003, 2), .003, .001), (14, 14, 16), Fr.look((.618, .1835, -.3882), (0, .08, 1)))
    # the coin and toll box low on the right
    f = Fr.look((.545, .012, -.4205), (0, -.66, .75)); add('Hard', plate(rect(.150, .046, .005, 2), .006, .002), (36, 36, 39), f.at(0, 0, .004)); add('Hard', plate(rect(.112, .030, .003, 2), .003, .001), (20, 20, 22), f.at(0, 0, .0062)); add('Hard', bar(.09, .004, .002, faces='F'), (6, 6, 7), f.at(0, .004, .0076)); c.add('Detail', bar(.012, .0025, .001, faces='F'), fr=f.at(.02, -.006, .0076), sw='amber')

def cowl(c):
    """The dark trough between dash and bonnet, below the wipers: without it one looks from outside straight through the car."""
    c.add('Hard', facing(grid(np.array([[[x, y, float(ZW(abs(x)))+.008+z] for x in np.linspace(-.69, .69, 14)] for z, y in ((.002, .2850), (-.004, .2260), (-.150, .2210), (-.205, .1900))])), (0, 1, -.3)), (18, 18, 20), crease=40)
def hood(c):
    """The soft hood with the screen and the inner vent."""
    add = c.add; H = Fr.look((-.013, .260, -.391), (.05, .425, .90)); cx, cy, R = .147, .016, .0470
    o = poly([(-.109, -.080), (.204, -.080), (.213, -.035), (.209, .032), (.186, .062), (.146, .0735), (.08, .0725), (-.055, .068), (-.094, .060), (-.109, .030)], [.010, .014, .05, .04, .04, .04, .05, .05, .028, .05], 4); b = .008
    c.add('Leather', plate(o, .012, b, [(rect(.1815, .1155, .006, 2, 0, .0035), .006, .0015), (circle(.0452, 40, cx, cy), .008, .0015)], seg=3), LEA, H, 60)
    V = H(np.c_[o, np.full(len(o), -.0119)]); up = smooth(-.02, .05, o[:, 1]); rings = [V, V+np.stack([0*up, 0*up, -.06+0*up], 1), V+np.stack([0*up, -.003*up, -.13+0*up], 1), V+np.stack([-.01*np.sign(o[:, 0]-.05), -.010*up, -.20+0*up], 1), V+np.stack([-.02*np.sign(o[:, 0]-.05), -.034*up, -.27+0*up], 1)]; g = loft(np.array(rings)[::-1]); c.add('Leather', g, TOP, None, 60)
    P = H(np.c_[o, np.full(len(o), -.0105)])+[0, 0, -.018]; N = np.c_[unit(np.roll(o, -1, 0)-np.roll(o, 1, 0)), 0*o[:, 0]]; N = N[:, :1]*(-H.y)+N[:, 1:2]*H.x; i0 = np.where((o[:, 1] > -.045))[0]; k = np.concatenate([i0]); k = k[np.argsort(-np.arctan2(o[k, 1]+.03, o[k, 0]-.05))]; ribbon(c, 'Detail', P[k]+N[k]*.0004, N[k])
    f = H.at(0, .0035, -.0006); add('Detail', dye(c, plate(rect(.1805, .1145, .0055, 3), .006, .0018, [(rect(.1588, .0943, .002, 2), .007, .0008)], seg=2), 'silk'), fr=f.at(0, 0, .0025))
    c.screen('screen', 'gtr', f.at(0, 0, -.0036), .1565, .0920); air(c, H.at(cx, cy, -.0008), R)
    f = H.at(-.012, -.0672, .0022); add('Hard', plate(rect(.176, .019, .003, 2), .006, .0015), (16, 16, 18), f.at(0, 0, -.0006)); picture(c, 'row', f.at(0, 0, .0016), .168, .013, .001, .003, .0008)
    f = H.at(.143, -.0580, .0022); add('Hard', plate(rect(.108, .032, .004, 2), .006, .0015), (16, 16, 18), f.at(0, 0, -.0006)); picture(c, 'func', f.at(-.031, 0, .0016), .032, .024, .001, .003, .0008); q = f.at(.016, 0, .001); add('Hard', lathe([(.0122, .0108), (.0132, .0095), (.0136, 0)], 24), (30, 30, 33), q); add('Detail', lathe([(.0136, .0032), (.0152, .0024), (.0156, 0)], 24), fr=q, sw='satin'); c.add('Detail', pics(c, 'enter', disc(circle(.0122, 24), .0108), (-.0135, -.0135, .0135, .0135)), fr=q, keep=True)

def stack(c):
    """Radio and climate on carbon weave, the bright rails down both sides, the round bar with its three switches, the slot below."""
    add = c.add; t = np.arctan2(.625, .78); S = Fr.look((0, .137, -.312), (0, np.sin(t), np.cos(t))); W, H = .232, .134; u = c.sheet.uv['stack']; X, Y = lambda x: x/1000-W/2, lambda y: H/2-y/1000
    c.add('Detail', plate(rect(W, H, .003, 2), .010, .0016, uvbox=(-W/2, -H/2, W/2, H/2, *u)), fr=S, keep=True)
    keys = [(62+i*37, 28, 34.5, 8.6) for i in range(3)]+[(62+i*27.7, 42, 25.3, 8.6) for i in range(4)]+[(x, 68+j*20.5, 27, 9.6) for j in range(3) for x in (57.5, 130)]
    for x, y, w, h in keys: q = (u[0]+x/232*(u[2]-u[0]), u[3]-(y+h)/134*(u[3]-u[1]), u[0]+(x+w)/232*(u[2]-u[0]), u[3]-y/134*(u[3]-u[1])); c.add('Detail', shift(key(w/1000, h/1000, .0035, .0010, q), X(x+w/2), Y(y+h/2), .0030), fr=S, keep=True)
    for i in range(6): x = 68+i*19.4; o = circle(.0040, 12); q = pics(c, 'stack', (np.c_[o, 0*o[:, 0]]+[X(x), Y(17), 0], None), (-W/2, -H/2, W/2, H/2))[2]; g = plate(o, .003, .0008); c.add('Detail', pics(c, 'stack', shift(g, X(x), Y(17), .0024), (-W/2, -H/2, W/2, H/2)), fr=S, keep=True)
    for x, y, R in ((35, 31, .0125), (194, 31, .0125), (35, 96, .0135), (106, 96, .0142), (184, 96, .0135)):
        f = S.at(X(x), Y(y), .0004); add('Detail', dye(c, lathe([(R*1.12, .0022), (R*1.20, 0)], 22), 'smoke'), fr=f); knob(c, f, R, .017, col=(33, 33, 36), n=16); add('Detail', dye(c, lathe([(R*.62, .0186), (R*.76, .0182)], 18), 'smoke'), fr=f)
    rail = spline([(.202, -.366), (.140, -.317), (.088, -.274), (.040, -.2455), (-.020, -.2130), (-.078, -.1690)], 15)
    for s in (-1, 1):                                                                       # rails: dark polished metal; behind them the inner walls down to the slot plate
        xx = np.interp(-rail[:, 0], [-.20, -.08, .08], [.1235, .1225, .1160]); p = np.c_[s*xx, rail[:, 0], rail[:, 1]]; o = poly([(-.0068, -.006), (.0068, -.006), (.0068, .0010), (.0040, .0058), (-.0040, .0058), (-.0068, .0010)], 0, 1); T = unit(np.gradient(rail, axis=0)); n = np.c_[0*xx, -T[:, 1], T[:, 0]]; n = np.where((n[:, 2] < 0)[:, None], -n, n); g = sweep(p+n*.002, o, n); add('Detail', g, (255, 255, 255), None, 40, sw='gloss'); add('Detail', dye(c, tube(p+n*.0072+[s*.0046, 0, 0], .0017, 4, (1, 0, 0), caps=False), 'silk'))
        lo = rail[:, 0] < .10; q = p[lo]; g = grid(np.array([q-n[lo]*.003, np.c_[s*(xx[lo]-.0035), q[:, 1], np.minimum(q[:, 2]-.004, -.294-.20*(q[:, 1]-.04))]])); add('Hard', facing(g, (-s, 0, 0)), (22, 22, 24), crease=50)
    B = Fr.look((0, .0585, -.2700), (0, .34, .94)); a = np.linspace(rad(-150), rad(160), 15); R = .0215; prof = np.stack([np.sin(a), np.cos(a)], 1)*[R*1.02, R]; g = grid(np.array([[[x, q[0], q[1]] for q in prof] for x in (-.1155, -.114, 0, .114, .1155)])*1.); g[0][:, 1:] *= np.where(np.abs(g[0][:, :1]) > .115, .93, 1); add('Detail', dye(c, facing(g, (0, 0, 1)), 'smoke'), (255, 255, 255), B, 50)
    for i, (x, n) in enumerate(((-.086, 'tog1'), (-.029, 'tog2'), (.028, 'tog3'))):
        f = B.at(x, 0, R+.0010); picture(c, n, f, .047, .026, .002, .008, .0014); q = f.at(-.0113, -.0005, .0025); add('Detail', rbox(.0185, .0062, .017, .0022, 1), fr=q.at(0, 0, -.001), sw='satin'); add('Hard', bar(.021, .0145, .003, faces='F'), (6, 6, 7), f.at(-.0113, 0, .0012)); u2 = c.sheet.uv[n]; w = u2[2]-u2[0]; h = u2[3]-u2[1]; g = key(.0200, .0220, .005, .0014, (u2[0]+w*25/47, u2[1]+h*2/26, u2[0]+w*45/47, u2[1]+h*24/26)); V = g[0].copy(); V[:, 2] += np.where(V[:, 2] > -.004, V[:, 1]/.011*.0018, 0); c.add('Detail', shift((V, g[1], g[2]), .0115, 0, .0044), fr=f, keep=True)
    f = B.at(.0835, 0, R+.0010); picture(c, 'hazard', f, .025, .026, .002, .008, .0014); u2 = c.sheet.uv['hazard']; w, h = u2[2]-u2[0], u2[3]-u2[1]; c.add('Detail', shift(key(.0215, .0225, .005, .0014, (u2[0]+w*.07, u2[1]+h*.07, u2[0]+w*.93, u2[1]+h*.93)), 0, 0, .0042), fr=f, keep=True)
    f = Fr.look((0, -.022, -.2835), (0, .20, .98)); picture(c, 'cd', f, .222, .122, .001, .004, .0008); add('Hard', bar(.150, .0035, .0008, faces='F'), (3, 3, 4), f.at(-.014, .0458, .0016))

# ---------------------------------------------------------------- 2. the dials under their brow, the outer vent
CX = .372
def arch():
    """The brow's edge seen from the seat: (x from its middle, y), left foot over the top to the right foot."""
    r = [(.172, .2000), (.172, .2850), (.166, .3080), (.148, .3225), (.115, .3345), (.075, .3440), (.035, .3500), (0, .3515)]; q = np.array([(-x, y) for x, y in r]+[(x, y) for x, y in r[-2::-1]]); return spline(q[1:-1], 29), q
def cluster(c):
    add = c.add; a, ends = arch(); a = np.r_[ends[:1], [(-.172, .24)], a, [(.172, .24)], ends[-1:]]; d = unit(np.gradient(a, axis=0)); n2 = np.stack([-d[:, 1], d[:, 0]], 1); zl = -.357-.042*(a[:, 0]/.172)**2-.20*np.maximum(0, .305-a[:, 1])   # n2 points up and out
    ring = lambda k, z, dy=0.: np.c_[CX+(a+n2*k)[:, 0], (a+n2*k)[:, 1]+dy, z]; up = smooth(.27, .32, a[:, 1]); far_ = lambda z, y: np.c_[CX+a[:, 0], a[:, 1]*(1-up)+np.minimum(a[:, 1], y)*up, np.full(len(a), z)]
    R = [ring(-.0165, np.full(len(a), -.412)), ring(-.0135, zl-.014), ring(-.0105, zl-.004), ring(-.0065, zl), ring(-.0020, zl-.0005), ring(0, zl-.0045), ring(.0002, zl-.030), far_(-.47, .3440), far_(-.53, .3340), far_(-.60, .3200), far_(-.665, .3045)]
    g = grid(np.array(R)); add('Leather', facing((g[0], g[1]), (0, 1, .3)), LEA, crease=60); k = np.where(a[:, 1] > .262)[0]; N = np.c_[n2[k], .12+0*k]; ribbon(c, 'Detail', ring(.0004, zl-.0145)[k], unit(N)); ribbon(c, 'Detail', far_(-.50, .3392)[k][6:-6]+[0, .0006, 0], unit(N)[6:-6], 'stitch1', .005)
    # the shield in front: switches left and right, the opening for the dials, its foot runs into the column
    F = Fr.look((CX, .211, -.3915), (0, .17, .985)); ya = lambda x: float(np.interp(x, a[2:-2, 0], a[2:-2, 1])); top = [(x, (ya(x)-.0155-.210)/.985) for x in (.150, .115, .075, .035, 0, -.035, -.075, -.115, -.150)]
    o = poly([(-.1715, -.050), (-.160, -.095), (-.110, -.150), (.110, -.150), (.160, -.095), (.1715, -.050), (.1690, .070)]+top+[(-.1690, .070)], [.03, .04, .05, .05, .04, .03, .01]+[0]*9+[.01], 3); hole = poly([(-.133, -.046), (-.075, -.0385), (0, -.0355), (.075, -.0385), (.133, -.046), (.1355, .045), (.112, .080), (.06, .0975), (0, .1025), (-.06, .0975), (-.112, .080), (-.1355, .045)], [.016, 0, 0, 0, .016, .03, .02, .03, .03, .03, .02, .03], 3)
    add('Hard', plate(o, .030, .006, [(hole, .004, .003)], seg=2), HARD, F, 50)
    D = Fr.look((CX, .2345, -.4640), (0, np.sin(rad(19)), np.cos(rad(19)))); a3 = F(np.c_[hole, np.full(len(hole), -.004)]); flo = np.clip(D.inv(a3)[:, :2]*[.985, .93], [-.1440, -.0640], [.1440, .0640]); b3 = D(np.c_[flo, 0*flo[:, 0]]); add('Hard', facing(grid(np.array([a3, a3+(b3-a3)*.5, b3]), cv=True), (0, 0, 1)), (19, 19, 21), crease=60)
    g = pics(c, 'dials', disc(flo), (-.145, -.065, .145, .065)); add('Dials', g, fr=D, keep=True)
    c.lamps(D, .290, .130, left=(97, 21, 7), right=(189, 21, 7), high=(86, 25, 6), low=(76, 28, 6), hand=(100, 105, 6), tcoff=(91, 110, 6), tc=(243, 31, 6), abs=(251, 36, 6), engine=(244, 41, 6), oil=(187, 107, 6), battery=(196, 112, 6), airbag=(205, 116, 6), fuel=(229, 101, 5))   # the thirteen of the old drawn cluster, in the free black between the rings
    # five bright rings; the big one stands in front of its neighbours
    def ring_(x, y, R, w, z=0., gap=None, h=.0085, n=32, sw='satin'):
        p = [(R-w, z), (R-w+.0006, z+h*.8), (R-w*.40, z+h), (R+.0012, z)]; g = lathe(p, n) if gap is None else lathe(p, n, rad(gap[0]+gap[1]), rad(gap[0]-gap[1]+360)); add('Detail', shift(g, x, y), fr=D, sw=sw, keep=True)
    ring_(0, 0, .0540, .0056, .0008, n=36, h=.0105); ring_(-.084, -.0085, .0432, .0036, 0, (6, 31)); ring_(.071, .0205, .0226, .0044, .0004, (196, 23), n=24); ring_(.073, -.0250, .0220, .0036, 0, n=24); ring_(.1085, -.0025, .0212, .0022, 0, n=22)
    needles = dict(speed=(-.084, -.0085, .0345, -232.5, 0), rpm=(0, 0, .0440, -133, 0), fuel=(.079, -.0245, .0215, -72, 0), waterCH=(.1145, -.0025, .0205, -92, 0))
    for n, (x, y, L, ang, _) in needles.items():
        w = .0013 if L > .03 else .0010; z = .0056 if n == 'rpm' else .0032; g = np.array([[-w, -L*.22, 0], [w, -L*.22, 0], [w*.45, L, 0], [-w*.45, L, 0]]); bl = (np.r_[g+[0, 0, z], g+[0, 0, z-.0012]], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); r = rad(-ang); M = np.array([[np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]])
        c.add('Needle_'+n, (bl[0]@M+[x, y, 0], bl[1]), fr=D, sw='needle', keep=True); k = .0052 if n == 'rpm' else .0048 if n == 'speed' else .0034; add('Hard', shift(lathe([(0, z+.0026), (k*.8, z+.0022), (k, z+.0012), (k, 0)], 14), x, y, 0), (13, 13, 15), D, keep=True)
    f = F.at(-.1525, .030, .0004); picture(c, 'trip', f.at(0, 0, .0018), .0310, .0610, .002, .004, .0010); f = F.at(.1525, .036, .0004); picture(c, 'rsw', f.at(0, 0, .0018), .0310, .0460, .002, .004, .0010)
    c.info.update(needles=needles, dial=D, scales=dict(speed=('kmh', ','.join('%d:%.1f' % (v, -232.5+21.5*i) for i, v in enumerate((0, 20, 40, 60, 80, 100, 130, 160, 190, 220, 250, 280, 310, 340)))), rpm=('redline', '0:-133,8000:71'), fuel=('share', '0:-131,1:-48'), waterCH=('share', '0:-131,1:-48')))
def pod(c):
    """The outer vent in its own soft round housing beside the brow."""
    f = Fr.look((.5985, .2620, -.4000), (-.05, .28, .96)); o = poly([(-.0515, -.0560), (.0520, -.0560), (.0535, .015), (.042, .049), (.002, .0590), (-.040, .053), (-.0530, .020)], [.014, .014, .04, .03, .05, .03, .04], 4); n0 = len(c.L)
    c.add('Leather', plate(o, .014, .006, [(circle(.0452, 40, 0, .001), .008, .0015)], seg=3), LEA, f, 60); V = f(np.c_[o, np.full(len(o), -.0139)]); up = smooth(-.02, .04, o[:, 1]); rings = [V+np.stack([0*up, -dy*up, dz+0*up], 1) for dy, dz in ((0, 0), (0, -.05), (.004, -.11), (.012, -.17), (.034, -.23))]; c.add('Leather', loft(np.array(rings)[::-1]), TOP, None, 60)
    q = np.where(o[:, 1] > -.03)[0]; q = q[np.argsort(-np.arctan2(o[q, 1]+.03, o[q, 0]))]; n2 = unit(np.roll(o, -1, 0)-np.roll(o, 1, 0)); N = n2[:, :1]*(-f.y)+n2[:, 1:]*f.x; ribbon(c, 'Detail', (V+[0, 0, -.020])[q]+N[q]*.0004, N[q]); squeeze(c, n0); air(c, f.at(0, .001, -.0008), .0470)

# ---------------------------------------------------------------- 3. wheel, column, stalks, paddles
def wheel(c):
    add = c.add; tilt = 18; wh = Fr.look((.370, .203, -.2200), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); R, grip, dish = .186, .0168, .028; z0 = -dish
    pad = [(-.425, .03), (-.415, .19), (-.335, .325), (-.19, .405), (0, .43), (.19, .405), (.335, .325), (.415, .19), (.425, .03), (.375, -.13), (.27, -.30), (.175, -.405), (-.175, -.405), (-.27, -.30), (-.375, -.13)]; PADC = (39, 39, 42)
    steering(c, wh, R=R, grip=grip, dish=dish, col=(38, 38, 40), padcol=PADC, pad=pad, spokes=((270, .33, .40),), n=48, m=10, stitch=0, wear=.35)
    for s in (-1, 1):                                                                        # the leather arms left and right: they dip under the button panel (at least 3.6 mm of air) and come up behind its edge, as in the photo; kit.steering lets them rise through it at a flat angle, which flickers
        e = np.linspace(0, 2*pi, 16, endpoint=False); ce, se = np.cos(e), np.sin(e); add('Wheel', flip(grid(np.array([np.c_[np.full(16, s*x), s*np.sign(ce)*np.abs(ce)**.6*w*R/2, (hi+lo)/2+np.sign(se)*np.abs(se)**.75*(hi-lo)/2] for x, w, hi, lo in ((.0837, .26, -.0128, -.0345), (.1172, .26, -.0126, -.0355), (.1385, .39, -.0118, -.0262), (.1544, .464, .0069, -.0181), (.1730, .68, .0109, -.0131))]), cv=True)), (38, 38, 40), wh, 60)
    dome = lambda V: z0+.030*np.sqrt(np.clip(1-((V[:, 0]/(R*.86))**2+((V[:, 1]+.1*R)/(R*.95))**2), .02, 1))+.0028*smooth(.40*R, .30*R, np.hypot(V[:, 0], V[:, 1]))
    q = circle(.0415, 40, 0, .004); add('Wheel', tube(np.c_[q, dome(q)+.0001], .0010, 4, (0, 0, 1), closed=True), (20, 20, 22), wh)
    for i in range(84):                                                                      # the sewn seam round the inside, a cross stitch each
        t = 2*pi*(i+.5)/84; ri = R-2*grip+.0011; f = Fr(wh([ri*np.cos(t), ri*np.sin(t), .0006]), (-np.sin(t)*wh.x+np.cos(t)*wh.y)*.90+wh.z*(.44 if i % 2 else -.44), wh.z); add('Wheel', bar(.0062, .0012, .0008, faces='F'), (92, 93, 97), f)
    for t in (52, 128, 238, 302):                                                             # four seams across the rim between smooth and punched leather
        e = np.linspace(0, 2*pi, 12, endpoint=False); u = A(np.cos(rad(t)), np.sin(rad(t)), 0); q = np.array([u*(R-grip+grip*1.075*np.cos(x)*.94)+A(0, 0, grip*1.075*np.sin(x)*1.06) for x in e]); add('Wheel', tube(q, .0014, 3, (-u[1], u[0], 0), closed=True), (16, 16, 18), wh)
    h = [(0, .0520), (.060, .0520), (.104, .0500), (.133, .0470), (.1375, .0150), (.1310, -.0300), (.1080, -.0600), (.0720, -.0840), (.0470, -.0980), (.0420, -.1300), (0, -.1300)]; o = poly(h[1:-1]+[(-x, y) for x, y in h[-2:0:-1]], [.02, .02, .006, .03, .03, .03, .03, .012, .004]*1+[.004, .012, .03, .03, .03, .03, .006, .02, .02], 2)
    add('Wheel', plate(o, .014, .004, xs=(-.07, 0, .07), bend=lambda x, y: -.0045-.020*np.clip((np.abs(x)-.10)/.04, -1, 1)**2*(np.abs(x) > .10)*.12-.0065*((np.abs(x) < .075) & (y > .03))), (30, 30, 32), wh, 50)
    B, L_ = (24, 24, 26), (150, 152, 154); zt = -.0045; e = [(.1385, .0120), (.1320, -.0310), (.1085, -.0612), (.0725, -.0850), (.0478, -.0985), (.0425, -.1290), (.0290, -.1290), (.0310, -.0920), (.0610, -.0735), (.0950, -.0510), (.1190, -.0250), (.1255, .0120)]
    for s in (-1, 1): o = poly(np.array(e)*[s, 1], [.004, .03, .03, .03, .012, .004, .004, .014, .03, .03, .03, .004], 2); o = o if Polygon(o).exterior.is_ccw else o[::-1]; add('Wheel', plate(o, .010, .0025), (54, 55, 59), wh.at(0, 0, zt+.0062), 50)
    for s in (-1, 1):
        k = lambda x, y, w, h, r=0: add('Wheel', key(w, h, .0055, .0013, r=.0025), B, wh.at(s*x, y, zt+.0040).turn('z', s*r)); k(.1100, .0400, .0300, .0100, -4)
        f = wh.at(s*.1130, .0130, zt); add('Wheel', lathe([(0, .0030), (.0150, .0030), (.0172, .0018), (.0180, -.001)], 24), B, f); add('Wheel', key(.0270, .0088, .0060, .0016), (30, 30, 33), f.at(0, 0, .0078)); [add('Wheel', bar(.0060, .0011, .0004, faces='F'), L_, f.at(0, y, .0036)) for y in (.0098, -.0098)]; add('Wheel', bar(.0011, .0060, .0004, faces='F'), L_, f.at(0, .0098, .0038))
        k(.0985, -.0230, .0120, .0190, 28); k(.0790, -.0480, .0120, .0240, 40) if s > 0 else (k(.0865, -.0420, .0115, .0130, 40), k(.0735, -.0545, .0115, .0130, 48)); [add('Wheel', bar(.0052, .0010, .0004, faces='F'), L_, wh.at(s*x, y, zt+.0044).turn('z', s*r)) for x, y, r in ((.0985, -.0230, 28), (.0790, -.0480, 40))]; add('Wheel', bar(.0160, .0011, .0004, faces='F'), L_, wh.at(s*.1100, .0400, zt+.0044).turn('z', -s*4))
    # column cover: two halves with a seam, narrow at the wheel
    o = lambda k, z, dy=-.012: ring3(rect(.112*k, .100*k, .026*k, 3)+[0, dy], z); add('Hard', loft([o(1.28, -.205, -.020), o(1.12, -.15, -.016), o(1, -.095), o(.96, -.062), o(.88, -.056)], cap1=True), HARD, wh, 45); add('Hard', loft([o(1.012, -.0975), o(1.012, -.0955)]), (12, 12, 13), wh)
    for s, part in ((1, 'StalkTurn'), (-1, 'StalkWipe')):                                     # lamps on the right, wipers on the left, as at home in Japan
        p = [A(s*.044, .020, -.094), A(s*.106, .0355, -.0874), A(s*.122, .0392, -.0858), A(s*.176, .0520, -.0801), A(s*.193, .0560, -.0784), A(s*.1975, .0571, -.0779)]; r = np.array([(.0072, .0058), (.0072, .0058), (.0112, .0100), (.0125, .0112), (.0118, .0105), (.0075, .0068)]); add(part, sweep(np.array([wh(q) for q in p]), circle(1, 12), wh.y, scale=r), (29, 29, 31), None, 38)
        add(part, sweep(np.array([wh(p[2]*(1-t)+p[3]*t) for t in (.36, .40, .46, .50)]), circle(1, 12), wh.y, scale=np.array([(.0119, .0106), (.0126, .0113), (.0126, .0113), (.0121, .0108)])), (15, 15, 17), None, 38); d = unit(p[3]-p[2]); [add(part, bar(w, .0012, .0004, faces='F'), (196, 198, 198), Fr(wh(p[2]*(1-t)+p[3]*t+A(0, y, z)), wh.x*d[0]*s+wh.y*d[1]*s, wh.y)) for t, y, z, w in ((.74, .0035, .0122, .008), (.74, -.0005, .0128, .006), (.74, -.0045, .0122, .008), (.16, .0010, .0119, .006))]
    for s, part in ((1, 'PaddleR'), (-1, 'PaddleL')):                                         # long bright paddles on the column, with their three-cornered opening
        o = np.array([(.058, .030), (.062, -.006), (.112, -.052), (.128, -.050), (.1395, .000), (.1440, .060), (.1400, .108), (.1310, .1130), (.1190, .080), (.092, .044)]); hl = np.array([(.0790, .0190), (.1130, -.0220), (.1220, .0100), (.1240, .0580), (.1080, .0400)])
        o, hl = o*[s, 1], hl*[s, 1]; g = plate(poly(o, [.006, .008, .012, .01, .03, .03, .006, .006, .03, .03], 3), .0055, .0018, [(poly(hl, .006, 3), .0055, .0012)], back=True, bend=lambda x, y: -.012*smooth(.075, .12, np.abs(x))+.010*smooth(.06, .11, y)); add(part, g, (176, 178, 184), wh.at(0, 0, -.0420), 45); add(part, key(.024, .036, .02, .003), (30, 30, 32), wh.at(s*.0600, .012, -.0480))
    c.info.update(wheel=wh.o.tolist(), tilt=tilt, moves=dict(PaddleL=dict(at=wh([-.060, .012, -.050]).tolist(), axis=wh.y.tolist(), deg=7), PaddleR=dict(at=wh([.060, .012, -.050]).tolist(), axis=wh.y.tolist(), deg=-7), StalkTurn=dict(at=wh([.044, .020, -.094]).tolist(), axis=wh.z.tolist()), StalkWipe=dict(at=wh([-.044, .020, -.094]).tolist(), axis=wh.z.tolist())))
    return wh

# ---------------------------------------------------------------- 4. between the seats
def console(c):
    add = c.add; from_ = lambda z: float(np.interp(z, [-.30, .10, .50], [.132, .128, .122]))
    prof = lambda z: [(from_(z)+.012, -.350), (from_(z)+.004, -.200), (from_(z), -.105), (from_(z)-.0008, -.0890), (from_(z)-.0060, -.0790), (from_(z)-.0140, -.0755), (from_(z)-.0230, -.0755), (from_(z)-.0250, -.0785)]
    Z = [-.60, -.40, -.30, -.17, .0, .15, .30, .48]
    for s in (-1, 1): P = np.array([[[s*x, y, z] for x, y in prof(z)] for z in Z]); add('Leather', facing(grid(P), (s, .3, 0)), HARD, crease=50)
    zg = np.linspace(-.285, .185, 3); X = np.array([-.106, -.098, -.086, -.074, -.062, -.050, 0, .050, .062, .074, .086, .098, .106]); Y = np.array([-.0775, -.0790, -.0850, -.0880, -.0850, -.0790, -.0780, -.0790, -.0850, -.0880, -.0850, -.0790, -.0775]); add('Detail', facing(grid(np.array([[[x, y, z] for x, y in zip(X, Y)] for z in zg])), (0, 1, 0)), sw='gloss', crease=60)   # gloss black with a gutter either side
    G = Fr.look((-.006, -.0740, -.1150), (0, 1, .0), (0, 0, -1)); o = poly([(-.050, -.135), (.050, -.135), (.052, .10), (.058, .165), (-.058, .165), (-.052, .10)], [.048, .048, .03, .004, .004, .03], 5); slot = LineString([(.000, .034), (.000, .006), (.013, .006), (.013, -.018), (-.003, -.018), (-.003, -.034), (.013, -.034), (.013, -.042)]); ol = lambda d: np.array(slot.buffer(d, cap_style=3, join_style=2).exterior.coords)[:-1][::-1]
    zz = ol(.0068); zz = zz if Polygon(zz).exterior.is_ccw else zz[::-1]; w, h = .074, .100
    add('Hard', plate(o, .008, .003, [(rect(w-.001, h-.001, .004, 2), .003, .0008)], seg=2), (35, 35, 37), G, 50); c.add('Detail', plate(rect(w, h, .004, 2), .003, .0008, [(zz, .014, .0010)], uvbox=(-w/2, -h/2, w/2, h/2, *c.sheet.uv['gate'])), fr=G.at(0, 0, .0010), keep=True); add('Hard', disc(zz, -.013), (6, 6, 7), G)
    z2 = ol(.0088); z2 = z2 if Polygon(z2).exterior.is_ccw else z2[::-1]; add('Detail', plate(z2, .0022, .0006, [(inset(z2, .0015), .001, .0004)]), fr=G.at(0, 0, .0026), sw='satin')
    # the lever: black and glossy on top, red leather at both cheeks
    b = G([0, .020, -.012]); tip = A(-.006, .030, -.1330); ax = unit(tip-b); L = np.linalg.norm(tip-b); k = Fr.look(b, ax, (0, 0, -1)); rg = [(-.002, .0085, .0100, 0), (.018, .0088, .0104, 0), (.030, .0125, .0150, 0), (.034, .0170, .0200, 0), (.046, .0185, .0220, 0), (.066, .0215, .0265, .001), (.084, .0255, .0320, .003), (.098, .0270, .0345, .005), (.110, .0252, .0325, .005), (.118, .0195, .0255, .005), (.1215, .0110, .0145, .005)]; n = 18
    g = loft(np.array([k(np.c_[circle(a, n, 0, dy, ry=e), np.full(n, z)]) for z, a, e, dy in rg]), cap1=True); ix = np.asarray(g[1]); j_ = np.where((ix % n == 0).any(1) & (ix % n == n-1).any(1), n-1, (ix % n).min(1)); r_ = np.minimum((ix//n).min(1), len(rg)-2); m = k.inv((g[0][r_*n+j_]+g[0][r_*n+(j_+1) % n]+g[0][(r_+1)*n+j_]+g[0][(r_+1)*n+(j_+1) % n])/4); red = (np.abs(m[:, 0]) > .0125) & (m[:, 2] > .036) & (m[:, 2] < .100) & (m[:, 1] < .020); add('GearLever', (g[0], g[1][~red]), (24, 24, 26), None, 60); add('GearLever', (g[0], g[1][red]), RED, None, 60); add('GearLever', tube([k([0, 0, -.004]), k([0, 0, .020])], .0060, 10, k.y, caps=False), (120, 122, 126)); add('GearLever', key(.016, .024, .004, .0015, r=.004), (16, 16, 18), k.at(0, .006, .1262))
    q = G.at(0, -.098, .0004); add('Detail', dye(c, lathe([(.0175, .0045), (.0205, .0045), (.0225, .0010), (.0225, 0)], 32), 'smoke'), fr=q); c.add('Detail', pics(c, 'start', join(disc(circle(.0168, 28), .0036), flip(lathe([(.0176, .0012), (.0168, .0036)], 28))), (-.0177, -.0177, .0177, .0177)), fr=q, keep=True)
    # ribbed lid over the cup holders, passenger side
    f = Fr.look((-.047, -.0738, .108), (0, 1, 0), (0, 0, -1)); add('Hard', plate(rect(.112, .142, .006, 2), .006, .002, [(rect(.100, .130, .004, 2), .004, .001)]), (22, 22, 24), f.at(0, 0, .0020)); add('Hard', bar(.0990, .0036, .003, faces='FUD'), (31, 31, 34), [f.at(0, y, .0024) for y in np.linspace(-.0610, .0610, 20)]); add('Hard', disc(rect(.100, .130, .004, 2), -.0018), (13, 13, 14), f)
    # hand brake: boot sewn into the console on the driver's side
    n0 = len(c.L); handbrake(c, (.071, -.066, .172), (.070, .004, -.080), R=.0165, col=(33, 33, 36)); q = c.L[n0+1]; q['c'] = np.broadcast_to(A(150, 152, 156)*(1 if q['c'].max() > 1.01 else 1/255), q['c'].shape).copy(); [l.update(part='Handbrake') for l in c.L[n0:]]; f = Fr.look((.0715, -.0752, .110), (0, 1, 0), (0, 0, -1)); g = boot(rect(.056, .160, .018, 3), (0, .040, .0245), .052, folds=4, rings=6, n=22, wave=.0040, seed=4); add('Leather', g, (31, 31, 34), f, 75); add('Hard', plate(rect(.062, .168, .020, 3), .004, .0015, [(rect(.052, .156, .017, 3), .003, .0008)]), (26, 26, 28), f.at(0, 0, .0010))
    P = [f([.0275, y, .0036]) for y in np.linspace(-.05, .05, 5)]; ribbon(c, 'Detail', P, (0, 1, 0), 'stitch1', .005)
    c.info.setdefault('moves', {}).update(Handbrake=dict(at=[.071, -.066, .172], axis=[1, 0, 0], deg=20), Lever=dict(at=b.tolist(), axis=[1, 0, 0]))
    # armrest: a soft tongue, sewn round its edge
    f = Fr.look((0, -.030, .330), (0, 1, .02), (0, 0, -1)); o = poly([(-.098, -.150), (.098, -.150), (.104, .02), (.078, .125), (.030, .150), (-.030, .150), (-.078, .125), (-.104, .02)], [.02, .02, .06, .05, .04, .04, .05, .06], 4); n0 = len(c.L); g = loft([ring3(inset(o, a), z) for a, z in ((.010, -.052), (.002, -.044), (0, -.030), (.0015, -.012), (.006, -.002), (.013, .0040), (.022, .0076), (.031, .0092))], cap1=True); add('Leather', g, tone(g[0], LEA, .10, .10, 7), f, 60); q = inset(o, .0030); q = np.r_[q, q[:1]]; N = unit(np.c_[(o-o.mean(0))*4, np.full(len(o), .10)]); N = np.r_[N, N[:1]]; ribbon(c, 'Detail', f(np.c_[q, np.full(len(q), -.0068)]), N[:, :1]*f.x+N[:, 1:2]*f.y+N[:, 2:]*f.z, 'stitch1', .0055)
    add('Leather', facing(grid(np.array([[[x, y, z] for x in (-.088, .088)] for y, z in ((-.080, .205), (-.150, .205))])), (0, 0, -1)), SOFT); add('Hard', shift(rbox(.180, .235, .06, .012, 1, faces='LRUD'), 0, 0, -.078), SOFT, f)
def pedals(c):
    """Drilled aluminium: the gas long and upright, the brake wide, the rest for the left foot."""
    def alu(part, fr, w, h, cols, rows, arm=None, col=(172, 174, 178)):
        q = [rect((w*.80)/cols*.46, h*.82/rows-.006, .0022, 1, (i-(cols-1)/2)*w*.84/cols, (j-(rows-1)/2)*h*.84/rows) for i in range(cols) for j in range(rows)]; g = plate(rect(w, h, .009, 3), .006, .0014, [(o, .0045, .0005) for o in q]); c.add(part, g if part != 'Detail' else dye(c, g, 'silk'), col if part != 'Detail' else (255, 255, 255), fr, 50); p2 = 'Hard' if part == 'Detail' else part; c.add(p2, disc(rect(w*.92, h*.94, .006, 2), -.0044), (17, 17, 19), fr); c.add(p2, bar(w*.9, h*.92, .012, faces='LRUD'), (22, 22, 24), fr.at(0, 0, -.005))
        if arm: a = fr([0, h*.1, -.014]); b = A(*arm); c.add(part, tube([a, (a+b)/2+A(0, -.01, -.035), b], np.array([[.006, .011]]*3), 6, (0, 0, 1)), (34, 34, 36))
    P = lambda x, y, z, up, yaw=0: Fr.look((x, y, z), (yaw, np.sin(rad(up)), np.cos(rad(up)))); alu('Pedal_Gas', P(.478, -.218, -.560, 33), .056, .165, 4, 1, (.478, -.09, -.66)); alu('Pedal_Brake', P(.362, -.190, -.545, 30), .092, .060, 5, 1, (.362, -.04, -.66)); alu('Detail', P(.205, -.235, -.600, 38), .062, .190, 4, 1)

# ---------------------------------------------------------------- 5. seats
def frontseat(c, x0, out):
    """One-piece sports seat: high back with two openings, red punched leather down both wings. out = which side the door is."""
    add = c.add; n0 = len(c.L); rk = 17.5; b = A(x0, -.232, .372); k = Fr(b, (-1, 0, 0), (0, np.cos(rad(rk)), np.sin(rad(rk)))); H = .800
    hw = curve([0, .08, .22, .42, .56, .66, .75, .84, .93, .98, 1.], [.196, .206, .218, .238, .242, .230, .192, .154, .126, .104, .072]); wing = curve([0, .10, .30, .52, .66, .76, .88, 1.], [.020, .044, .070, .072, .050, .026, .012, .006]); D = curve([0, .12, .28, .50, .72, .88, .97, 1.], [.066, .074, .080, .066, .056, .070, .064, .030]); U = np.array([0, .25, .47, .50, .53, .63, .735, .745, .83, .915, .925, .97, 1.]); U = np.r_[-U[::-1], U[1:]]; Vv = np.array([0, .02, .07, .15, .25, .36, .47, .56, .63, .70, .76, .82, .88, .94, .972, .990, 1.])
    def pt(u, v):
        a = np.abs(u); return np.stack([u*hw(v), v*H, D(v)+wing(v)*smooth(.44, .76, a)*(1-.55*smooth(.80, 1., a))-.075*smooth(.88, 1.03, a)**1.4-.0045*np.exp(-((a-.50)/.018)**2)*(v < .70)+.006*np.cos(np.clip(a/.5, 0, 1)*pi/2)*np.sin(pi*np.clip(v*1.3, 0, 1))], -1)
    UU, VV = np.meshgrid(U, Vv); P = k(pt(UU, VV)); g = facing(grid(P), (0, 0, -1)); n = len(U); mid = np.array([np.abs(U[g[1] % n]).mean(1), Vv[g[1]//n].mean(1)]).T
    red = (mid[:, 0] > .745) & (mid[:, 0] < .915) & (mid[:, 1] > .03) & (mid[:, 1] < .985); cen = (mid[:, 0] < .50) & (mid[:, 1] < .70)
    for m, col in ((red, RED), (cen, PERF), (~red & ~cen, LEA)): add('Leather', (g[0], g[1][m]), col, None, 60)
    c.L[-1]['tag'] = c.L[-2]['tag'] = c.L[-3]['tag'] = 'seat'; m1 = len(c.L); s = Lay(c, n0, m1); fw = -k.z; line = lambda uv: s(k(pt(np.array([q[0] for q in uv], float), np.array([q[1] for q in uv], float))+[0, 0, .02]), fw, .02)
    vs = np.linspace(.04, .97, 14)
    for sg in (-1, 1): [ribbon(c, 'Detail', *line([(sg*u, v) for v in vs]), 'stitch1', .0052) for u in (.728, .932)]; ribbon(c, 'Detail', *line([(sg*.545, v) for v in np.linspace(.03, .69, 9)]), 'stitch1', .0052)
    ribbon(c, 'Detail', *line([(u, .705-.02*(u/.54)**2) for u in np.linspace(-.54, .54, 9)]), 'stitch1', .0052); PP, NN = line([(u, .365) for u in np.linspace(-.48, .48, 5)]); add('Hard', tube(PP-NN*.0003, .0015, 4, (0, 1, 0)), (16, 16, 18))
    for v in (.560, .600, .640):                                                             # three soft rolls across the shoulders
        q = np.array([[pt(np.array(u), np.array(v+dv))+[0, 0, h] for dv, h in ((-.0165, -.002), (-.010, .0050), (0, .0072), (.010, .0050), (.0165, -.002))] for u in np.linspace(-.465, .465, 5)]); add('Leather', facing(grid(k(q)), (0, 0, -1)), PERF, None, 60)
    for sg in (-1, 1):                                                                      # the two belt openings: a raised lip, black inside
        o = poly([(-.036, -.020), (.012, -.029), (.039, -.008), (.030, .024), (-.026, .027)], [.014, .016, .016, .016, .014], 3)*[-sg, 1]; o = o if Polygon(o).exterior.is_ccw else o[::-1]
        def on(q, h): x, y = q[:, 0]+sg*.074, q[:, 1]+.772*H; v = y/H; r = pt(x/hw(v), v); r[:, 2] += h; return k(r)
        add('Leather', loft([on(inset(o, -.0125), -.0010), on(inset(o, -.0080), .0056), on(inset(o, -.0025), .0078), on(inset(o, .0020), .0044)]), (58, 58, 62), None, 60); n_ = len(o); e = on(inset(o, .0010), .0040); add('Detail', facing((np.r_[e, on(np.zeros((1, 2)), .0040)], np.array([(a_, (a_+1) % n_, n_) for a_ in range(n_)])), k.z), sw='black')
    vb = np.array([0, .10, .3, .5, .7, .82, .92, .98, 1.]); G = np.array([[[u*hw(v)*(1.0 if abs(u) == 1 else .97), v*H, d] for u, d in ((-1, D(v)-.071), (-.92, -.030+.03*smooth(.8, 1, v)), (-.5, -.046+.05*smooth(.8, 1, v)), (.5, -.046+.05*smooth(.8, 1, v)), (.92, -.030+.03*smooth(.8, 1, v)), (1, D(v)-.071))] for v in vb]); add('Leather', facing(grid(k(G)), (0, 0, 1)), SOFT, None, 60)
    # cushion: a tongue seam in the middle, red at the outer edges, broad towards the knees
    n1 = len(c.L); pc = 8.5; f = Fr(A(x0, -.268, .372), (1, 0, 0), (0, np.sin(rad(pc)), -np.cos(rad(pc)))); L = .505; cw = curve([0, .15, .45, .75, .92, 1.], [.205, .226, .240, .240, .226, .190]); cb = curve([0, .2, .45, .7, .9, 1.], [.030, .046, .046, .030, .016, .006]); cd = curve([0, .1, .5, .82, .93, .98, 1.], [.060, .070, .074, .078, .066, .040, -.010]); ri = lambda v: .80-.20*smooth(.35, 1, v)
    S = np.array([-1.0, -.96, -.90, -.80, -.785, -.62, -.44, -.25, 0]); S = np.r_[S, -S[-2::-1]]; V3 = np.array([0, .04, .14, .30, .46, .62, .76, .86, .92, .96, .985, 1.])
    def cu(s_, v): a = np.abs(s_); r = ri(v); return np.sign(s_)*np.where(a <= .785, a/.785*r, np.where(a <= .90, r+(a-.785)/.115*(.93-r), .93+(a-.90)/.10*.07))
    def cp(u, v): a = np.abs(u); return np.stack([u*cw(v), v*L, cd(v)+cb(v)*smooth(.42, .74, a)*(1-.5*smooth(.84, 1., a))-.070*smooth(.90, 1.03, a)**1.4], -1)
    SS, VV = np.meshgrid(S, V3); g = facing(grid(f(cp(cu(SS, VV), VV))), (0, 1, 0)); n = len(S); m = np.array([np.abs(S[g[1] % n]).mean(1), V3[g[1]//n].mean(1)]).T; red = (m[:, 0] > .785) & (m[:, 0] < .95) & (m[:, 1] > .06) & (m[:, 1] < .985); add('Leather', (g[0], g[1][red]), RED, None, 60); add('Leather', (g[0], g[1][~red]), LEA, None, 60); s2 = Lay(c, n1); ln = lambda uv: s2(f(cp(np.array([q[0] for q in uv], float), np.array([q[1] for q in uv], float))+[0, 0, .02]), -f.z, .02)
    [ribbon(c, 'Detail', *ln([(sg*(float(ri(v))-.022), v) for v in np.linspace(.08, .95, 9)]), 'stitch1', .0052) for sg in (-1, 1)]; t = np.linspace(-pi/2, pi/2, 15); tg = [(np.sin(q)*.46*(1-.18*np.cos(q)), .20+.60*np.cos(q)**.62) for q in t]; PP, NN = ln(tg); add('Hard', tube(PP-NN*.0002, .0024, 4, (0, 1, 0)), (12, 12, 13)); PP, NN = ln([(u*1.18, .20+(v-.20)*1.10) for u, v in tg[4:-4]]); add('Hard', tube(PP-NN*.0004, .0018, 4, (0, 1, 0)), (14, 14, 16))
    o_ = [(-.455, .06)]+list(tg)+[(.455, .06)]                                               # the middle stands up as its own soft pad, as on the real one
    def rg_(k_, h): o2 = np.array(o_)*k_+[0, .42*(1-k_)]; return f(cp(o2[:, 0], o2[:, 1])+[0, 0, h])
    g = loft(np.array([rg_(.985, -.0010), rg_(.965, .0046), rg_(.915, .0082), rg_(.80, .0100)])); m_ = rg_(.80, .0100); g = join(facing((g[0], g[1]), f.z), facing((np.r_[m_, m_.mean(0)[None]+f.z*.0022], np.array([(i, (i+1) % len(m_), len(m_)) for i in range(len(m_))])), f.z)); add('Leather', (g[0], g[1]), PERF, None, 60)
    # the plastic round its foot, rails, buckle
    for sg in (-1, 1): q = np.array([[[x0+sg*(.236-.012*abs(i-1)), y+dy, z] for i, dy in enumerate((0, -.02, -.075))] for y, z in ((-.205, .40), (-.222, .30), (-.236, .18), (-.232, .06), (-.205, -.05), (-.190, -.11))]); add('Hard', facing(grid(q), (sg, 0, 0)), (32, 32, 34), None, 60); add('Hard', bar(.030, .52, .05, faces='FLRUD'), (24, 24, 26), Fr(A(x0+sg*.17, -.300, .13), (1, 0, 0), (0, 0, -1)))
    add('Hard', facing(grid(np.array([[[x0+x, y, z] for x in (-.215, .215)] for y, z in ((-.205, -.128), (-.285, -.118), (-.30, -.05))])), (0, 0, -1)), (26, 26, 28)); q = A(x0-out*.236, -.150, .330); f3 = Fr(q, (0, .25, -1), (0, 1, 0)) if out < 0 else Fr(q, (0, -.25, 1), (0, 1, 0)); add('Hard', rbox(.028, .085, .019, .005), (20, 20, 22), f3); add('Detail', dye(c, rbox(.0215, .020, .0130, .003), 'buckle'), fr=f3.at(0, .040, 0))
def rear(c):
    """Two moulded places, the box between them, the panel with the two round speakers."""
    add = c.add
    for s in (-1, 1):
        x = s*.312; rk, pc = 29, 9; k = Fr(A(x, -.150, .965), (-1, 0, 0), (0, np.cos(rad(rk)), np.sin(rad(rk)))).at(0, 0, -.060); f = Fr(A(x, -.205, .985), (1, 0, 0), (0, np.sin(rad(pc)), -np.cos(rad(pc))))
        n0 = len(c.L); cushion(c, k, .405, .600, .070, 0, LEA, None, seams=(-.56, .56), part='Leather', nx=6, ny=5, side=.030, sidew=.26, crown=.010, corner=.42, topw=.94, waist=.03, fold=.004, shell=.5, groove_=.005); n1 = len(c.L); s1 = Lay(c, n0, n1)
        for y in (.20, .315, .43): P, N = s1(k(np.array([(a, y, .12) for a in np.linspace(-.105, .105, 3)])), -k.z, .05); add('Hard', tube(P-N*.0004, .0014, 4, (0, 1, 0)), (17, 17, 19))
        cushion(c, f, .420, .435, .070, 0, LEA, None, seams=(-.60, .60), part='Leather', nx=6, ny=4, side=.020, sidew=.24, crown=.008, corner=.20, fold=.003, shell=1.4, groove_=.005); add('Carpet', facing(grid(np.array([[[a, y, z] for a in (s*.10, s*.62)] for y, z in ((-.205, .572), (-.345, .590))])), (0, 0, -1)), FLOOR)
        add('Leather', facing(grid(np.array([[[a, y, z] for a in np.linspace(s*.085, s*.60, 5)] for y, z in ((.352, 1.235), (.372, 1.262), (.374, 1.34), (.374, 1.42))])), (0, 1, -.2)), SOFT, crease=60)
    T = np.array([(.485, -.140), (.487, -.045), (.496, -.022), (.515, -.014), (.700, -.012), (.703, -.017), (.708, -.017), (.711, -.012), (.900, .004), (.955, .020), (.985, .052), (1.000, .085), (1.150, .350), (1.180, .372), (1.260, .378)]); X = lambda y: [(-.101, max(y-.30, -.345)), (-.1010, y-.016), (-.0975, y-.0045), (-.090, y), (0, y+.0015), (.090, y), (.0975, y-.0045), (.1010, y-.016), (.101, max(y-.30, -.345))]
    P = np.array([[[x, y2, z] for x, y2 in X(y)] for z, y in T]); add('Leather', facing(grid(P), (0, 1, -.4)), HARD, crease=50); add('Detail', lathe([(.036, .0006), (.040, .0030), (.0435, .0022), (.0445, 0)], 18), fr=Fr.look((0, -.0005, .830), (0, 1, -.08), (0, 0, -1)), sw='satin'); add('Hard', disc(circle(.0362, 22), .0010), (9, 9, 10), Fr.look((0, -.0005, .830), (0, 1, -.08), (0, 0, -1)))
    f = Fr.look((0, .2190, 1.0760), (0, .15/.3037, -.265/.3037), (0, 1, 0)); add('Hard', plate(rect(.128, .245, .012, 3), .006, .002), (30, 30, 32), f.at(0, 0, .0035))
    for y in (-.057, .057): q = f.at(0, y, .0040); add('Hard', lathe([(.0475, .0015), (.0500, .0030), (.0525, 0)], 20), (44, 44, 47), q); o = circle(.0478, 20); c.add('Detail', pics(c, 'speaker', plate(o, .003, .0008), (-.055, -.055, .055, .055)), fr=q.at(0, 0, .0020), keep=True)
    add('Hard', facing(grid(np.array([[[x, y, z] for x in (-.53, 0, .53)] for y, z in ((-.338, .66), (-.338, 1.050), (-.228, 1.105), (.366, 1.418))])), (0, .5, -1)), (14, 14, 15), crease=30)   # dark wall under and behind the two places: no slit looks into the body
    for s in (-1, 1): belt(c, [(s*.250, .392, 1.250), (s*.262, .368, 1.180), (s*.300, .165, 1.060), (s*.345, -.030, .950), (s*.365, -.105, .900)], nrm=(1, 0, .1), col=(70, 66, 62), part='Hard'); add('Hard', rbox(.075, .022, .05, .006), (30, 30, 32), Fr((s*.250, .392, 1.265)))

# ---------------------------------------------------------------- 6. what stays from the old model, roof, floor
def shown(car, p, l, m):
    """Which loose pieces of p (numbers l, only where m) can be seen from any of 168 directions outside."""
    t = Tree(np.concatenate([car.P[k] for k in car.P if not k.startswith('src/') and 'Window' not in k])); e = np.where(m)[0]; q = np.einsum('kj,njc->nkc', A((.34, .33, .33), (.8, .1, .1), (.1, .8, .1), (.1, .1, .8)), p[e]).reshape(-1, 3); see = np.zeros(len(q), bool)
    for h in np.radians([-6, 3, 12, 25, 45, 70, 88]):
        for z in np.radians(np.arange(0, 360, 15)): d = A(np.sin(z)*np.cos(h), np.sin(h), np.cos(z)*np.cos(h)); see |= t.hit(q+d*5, np.tile(-d, (len(q), 1)), 9.)[0] > 5-.002
    return np.unique(l[e][see.reshape(-1, 4).any(1)])
def old(c, car):
    """Roof lining, pillars, rear sides, shelf, sills and the outer door edges come over from the old model (they close the car up) with a new colour."""
    c.taken = {}; p = car.P['Body_Cabin']; l = comps(p); m = p.mean(1); x, y, z = np.abs(m[:, 0]), m[:, 1], m[:, 2]; big = l == np.bincount(l).argmax(); lo = np.array([p[l == i].reshape(-1, 3).min(0) for i in range(l.max()+1)])[l]; hi = np.array([p[l == i].reshape(-1, 3).max(0) for i in range(l.max()+1)])[l]
    ax = np.abs(p[..., 0]); top = p[..., 1].max(1); roof = big & ((y > .345) | ((x > .64) & (y > .262) & (z > -.72) & (z < -.32) & ((top > .33) | ((top > .29) & (ax.max(1) > .672)) | (ax.min(1) > .70)))); side = big & ~roof & (z > .46) & (x > .50) & (y > -.33); shelf = big & ~roof & ~side & (z > 1.24); sill = big & ~roof & ~side & (x > .69) & (z <= .50) & (y < .02); front = big & ~roof & (x > .66) & (z < -.50) & (y < .345) & ~sill; engine = ~big & (hi[:, 2] < -.90) & np.isin(l, shown(car, p, l, ~big & (hi[:, 2] < -.90)))   # what stands under the bonnet: only what one can see from outside through the grilles
    keep = roof | side | shelf | sill | front | engine; c.taken['Body_Cabin'] = keep
    for q, part, col in ((roof & (x < .50), 'Carpet', ROOF), (roof & (x >= .50), 'Hard', ROOF), (side, 'Leather', HARD), (shelf, 'Carpet', FELT), (sill | front, 'Hard', (28, 28, 30)), (engine, 'Hard', (22, 22, 24))): c.raw(part, p[q], col, 45, 'old')
def roof(c):
    add = c.add
    for s in (-1, 1): add('Carpet', rbox(.385, .150, .012, .0055, 1), (36, 36, 39), Fr((s*.335, .5905, -.045), (1, -s*.05, 0), (0, -.17, -1)), 60); add('Hard', bar(.050, .009, .006, .002), (24, 24, 26), Fr.look((s*.335, .5870, .028), (0, -1, .1), (0, 0, -1)))
    for l in c.L: l['part'] = 'Carpet' if l['part'] == 'Suede' else l['part']
    f = Fr.look((0, .5870, -.060), (0, -1, -.16), (0, 0, -1)); o = poly([(-.082, -.075), (.082, -.075), (.062, .075), (-.062, .075)], .02, 4); add('Hard', plate(o, .022, .006, seg=2), (30, 30, 32), f.at(0, 0, .004), 50); add('Detail', plate(rect(.050, .034, .008, 3), .004, .0014), fr=[f.at(s*.038, .034, .0062) for s in (-1, 1)], sw='lamp'); add('Hard', plate(rect(.118, .060, .010, 3), .004, .0014), (36, 36, 39), f.at(0, -.032, .0062)); add('Hard', key(.014, .010, .004, .001), (52, 52, 55), [f.at(x, .006, .0062) for x in (-.018, .018)])
    c.mirror(Fr.look((0, .5400, -.2840), (.30, -.09, 1)), w=.238, h=.063, d=.034, stem=(0, .5930, -.297), part='Detail')
    for s in (-1, 1):                                                                       # belts from the pillar to the sill, grey-brown as in the real car
        belt(c, [(s*.605, .400, .628), (s*.618, .300, .610), (s*.640, .080, .560), (s*.652, -.120, .500), (s*.658, -.290, .440)], nrm=(.15*s, 0, 1), col=(70, 65, 60)); add('Hard', rbox(.024, .060, .05, .006), (30, 30, 32), Fr((s*.612, .415, .632))); add('Detail', bar(.052, .034, .003, faces='FUDLR'), fr=Fr.look((s*.634, .055, .549), (-s*.35, 0, -1)), sw='satin'); add('Detail', dye(c, rbox(.050, .014, .010, .003), 'buckle'), fr=Fr.look((s*.634, .078, .552), (-s*.35, 0, -1)))
def floor(c):
    add = c.add; Zf = [(-.660, .120), (-.700, -.150), (-.728, -.280), (-.700, -.340), (-.62, -.3455), (-.20, -.3465), (.30, -.3485), (.620, -.3495)]; add('Carpet', facing(grid(np.array([[[x, y, z] for x in (-.725, -.40, -.13, .13, .40, .725)] for z, y in Zf])), (0, 1, .4)), FLOOR, crease=60)
    for s, x0, x1 in ((1, .165, .640), (-1, .165, .640)): o = poly([(x0, .56), (x0+.02, .60), (x1-.10, .60), (x1, .50), (x1, .06), (x0, .06)], .03, 3); o = o*[s, 1]; o = o if Polygon(o).exterior.is_ccw else o[::-1]; f = Fr.look((0, -.3405, 0), (0, 1, 0), (0, 0, -1)); add('Carpet', plate(o, .006, .003), (35, 32, 38), f)
    for s in (-1, 1): add('Carpet', facing(grid(np.array([[[s*x, y, z] for z in (-.72, -.60, -.555)] for x, y in ((.7150, -.345), (.7130, -.20), (.7030, .0), (.6865, .10))])), (-s, 0, 0)), (27, 25, 30), crease=60)

# ---------------------------------------------------------------- 7. doors
def door(c, car, s):
    """A front door drawn as the right one; s = 1 the driver's (four switches), s = -1 the other side (one switch)."""
    from scipy.interpolate import RegularGridInterpolator
    c.m = s; D = 'Door_R' if s*c.side > 0 else 'Door_L'; side_ = q = 'DR' if s*c.side > 0 else 'DL'; sg = 1 if q == 'DR' else -1; T = Tree(np.concatenate([car.P[k] for k in car.P if k.startswith(q+'__') and any(w in k for w in ('JambCover', 'Cabin', 'Body_Trim'))])); zz, yy = np.linspace(-.68, .66, 135), np.linspace(-.46, .40, 87); O = np.array([[sg*.45, y, z] for z in zz for y in yy]); t, _ = T.hit(O, np.tile([sg, 0., 0.], (len(O), 1)), 1.); tab = np.where(t < 1, .45+t, .905).reshape(len(zz), len(yy)); old_ = RegularGridInterpolator((zz, yy), tab, bounds_error=False, fill_value=.90)
    def oldx(z, y): return np.min([old_(np.stack([z+a, y+b], -1)) for a, b in ((0, 0), (.012, 0), (-.012, 0), (.026, 0), (-.026, 0), (0, .010), (0, -.010))], 0)   # the nearest of the old card's points round about
    xs_ = curve([-.31, -.29, -.27, -.22, -.15, -.09, -.066, -.045, -.02, .01, .04, .08, .12, .16, .20, .235, .256, .268, .277, .284, .290], [.745, .726, .716, .708, .701, .694, .689, .672, .661, .656, .655, .655, .656, .659, .666, .680, .692, .702, .713, .724, .738]); led = lambda z: np.interp(z, [-.60, -.30, .0, .30, .50], [-.004, 0, .004, .018, .026]); arm = lambda z: smooth(-.235, -.13, z)*smooth(.415, .345, z)
    bump = curve([-.074, -.066, -.052, -.044, -.020, -.010, -.003, .004, .012], [0, .22, .92, 1., 1., .95, .72, .22, 0])
    def X(z, y): z, y = np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)); d = y-led(z)*smooth(.17, .25, y); x = xs_(d)-.031*arm(z)*bump(d)-.006*smooth(.30, -.30, z)*np.exp(-((d-.09)/.09)**2); return np.minimum(x, np.reshape(oldx(z, y), z.shape)-.0035)-(.0065*np.exp(-((z+.386)/.030)**2-((y-.213)/.030)**2) if side_ == 'DL' else 0.)   # there the car's own back would look through
    zf = curve([-.31, -.22, -.10, 0, .10, .20, .26, .30], [-.470, -.500, -.520, -.530, -.520, -.505, -.500, -.500]); zr = curve([-.31, -.25, -.20, -.10, 0, .10, .20, .30], [.262, .292, .322, .366, .404, .440, .474, .512])
    Y = np.array([.290, .283, .274, .264, .250, .230, .200, .160, .115, .070, .030, .012, .003, -.004, -.012, -.040, -.052, -.062, -.070, -.11, -.18, -.245, -.275, -.295, -.308]); tt = np.r_[0, .012, .035, .08, [.125, .150, .1614, .175, .205] if side_ == 'DL' else [.135, .196], np.linspace(.257, .93, 12), .965, .988, 1.]; P = np.zeros((len(tt), len(Y), 3))
    for j, y in enumerate(Y):
        a, b = float(zf(y))-.055, float(zr(y))+.050; z = a+(b-a)*tt; yj = y+led(z)*smooth(.17, .25, y); P[:, j] = np.stack([X(z, yj), yj, z], 1); P[[0, -1], j, 0] += .008
    g = facing(grid(P), (-1, 0, 0)); n0 = len(c.L); c.add(D+'.Leather', g, tone(g[0], LEA, .10, .14, 9), crease=55); det = D+'.Detail'; out = np.array([-1., 0, 0])
    nrm = lambda z, y: unit(np.stack([-np.ones(np.shape(z)), (X(z, y+.006)-X(z, y-.006))/.012, (X(z+.006, y)-X(z-.006, y))/.012], -1))
    def line(P2, step=.02): q = res(P2, step); return np.c_[X(q[:, 0], q[:, 1]), q[:, 1], q[:, 0]], nrm(q[:, 0], q[:, 1])
    def on(o, lift, depth, bevel, part, col=(255, 255, 255), sw=None, holes=(), nx=6, ny=3, pic=None, box=None):
        o = np.asarray(o, float); o = o if Polygon(o).exterior.is_ccw else o[::-1]; lo, hi = o.min(0), o.max(0); g = plate(o, depth, bevel, holes, xs=np.linspace(lo[0], hi[0], nx+1)[1:-1], ys=np.linspace(lo[1], hi[1], ny+1)[1:-1], bend=lambda z, y: -X(z, y)+lift); g = pics(c, pic, g, box or (*lo, *hi)) if pic else dye(c, g, sw) if sw in ('smoke', 'ink', 'silk', 'steel') else g; c.add(D+'.'+part, g, col, Fr((0, 0, 0), (0, 0, 1), (0, 1, 0)), 50, sw=None if (pic or sw in ('smoke', 'ink', 'silk', 'steel')) else sw)
    # seams: along the ledge, down the back and round the arm rest
    ribbon(c, det, *line([(z, .2520+led(z)) for z in np.linspace(-.47, .455, 20)], .025)); ribbon(c, det, *line([(.440, .225), (.400, .120), (.366, .030)], .025), 'stitch1', .0052); ribbon(c, det, *line([(z, -.0050) for z in np.linspace(-.105, .335, 9)], .025), 'stitch1', .0052)
    P, N = line([(-.485, -.058), (-.30, -.072), (0, -.088), (.20, -.102), (.352, -.112)], .05); c.add(D+'.Leather', tube(P+N*.0006, .0016, 4, (0, 1, 0)), (15, 15, 17))
    on(poly([(-.478, -.075), (-.30, -.088), (0, -.104), (.318, -.126), (.274, -.232), (.20, -.256), (-.380, -.258), (-.450, -.240), (-.486, -.180)], [.02, 0, 0, .02, .04, .03, .05, .05, .03], 4), .0040, .006, .0015, 'Detail', pic='felt', nx=8, ny=3)
    # the black frame round the switches and the red leather grip across it
    F = poly([(-.232, .2020), (-.426, .1755), (-.410, .1380), (-.188, -.0120), (-.120, .0150), (-.148, .0880)], [.030, .012, .016, .022, .020, .05], 5); I = poly([(-.236, .1800), (-.392, .1595), (-.380, .1420), (-.196, .0140), (-.156, .0300), (-.176, .0920)], [.024, .010, .012, .018, .014, .04], 5)
    on(F, .0095, .013, .0035, 'Detail', sw='gloss', holes=[(I, .0110, .002)], nx=5, ny=3); on(inset(I, -.001), .0012, .001, 0, 'Detail', sw='ink', nx=3, ny=3); e = inset(I, -.0022); e = np.r_[e, e[:1]]; q = np.c_[X(e[:, 0], e[:, 1])-.0114, e[:, 1], e[:, 0]]; c.add(det, tube(q, .0013, 3, (1, 0, 0), caps=False), sw='satin')
    a, b = (-.262, .172), (-.150, .022); t = np.linspace(0, 1, 9); ce = np.stack([a[0]+(b[0]-a[0])*t, a[1]+(b[1]-a[1])*t], 1); h = np.interp(t, [0, .10, .24, .5, .76, .90, 1], [.0140, .0205, .0285, .0310, .0290, .0215, .0140]); P = np.c_[X(ce[:, 0], ce[:, 1])-h, ce[:, 1], ce[:, 0]]; w = np.r_[.62, .93, np.full(5, 1.), .93, .62]; [c.add(D+'.Leather', sweep(np.array([P[i], (P[i]+P[j])/2, P[j]]), rect(.0420, .0170, .0070, 2), out, scale=np.array([(w[i], 1.), ((w[i]+w[j])/2, 1.), (w[j], 1.)])), (20, 20, 22), None, 60) for i, j in ((0, 1), (7, 8))]; c.add(D+'.Leather', sweep(P[1:-1], rect(.0420, .0170, .0070, 2), out, scale=np.array([(k, 1.) for k in w[1:-1]])), RED, None, 60); ribbon(c, det, P[1:-1]+out*.0090, out, 'stitchr', .0050)
    n, w, L = ('win4', .044, .092) if s > 0 else ('win1', .034, .062); z0, y0 = -.3270, .1060; f = Fr.look((float(X(z0, y0))-.0060, y0, z0), nrm(A(z0), A(y0))[0], (0, .93, .37)).at(0, 0, -.0018); u = c.sheet.uv[n]; c.add(det, plate(rect(w, L, .004, 2), .007, .0012, uvbox=(-w/2, -L/2, w/2, L/2, *u)), fr=f, keep=True)
    for x, y in ([(12.5, 40), (31.5, 40), (12.5, 71), (31.5, 71)] if s > 0 else [(17, 40)]): W_, H_ = w*1000, L*1000; b4 = (u[0]+(x-8.2)/W_*(u[2]-u[0]), u[3]-(y+12)/H_*(u[3]-u[1]), u[0]+(x+8.2)/W_*(u[2]-u[0]), u[3]-(y-12)/H_*(u[3]-u[1])); g = key(.0162, .0236, .005, .0016, b4); V = g[0].copy(); V[:, 2] += np.where(V[:, 2] > -.004, V[:, 1]/.012*-.0016, 0); c.add(det, shift((V, g[1], g[2]), x/1000-w/2, L/2-y/1000, .0044), fr=f, keep=True)
    z0, y0 = -.225, .150; f = Fr.look((float(X(z0, y0))-.0045, y0, z0), out, (0, 1, 0)); c.add(det, rbox(.020, .058, .008, .0035, 1), fr=f.turn('z', -34 if s > 0 else -34), sw='satin')   # the lever that opens the door
    # the small slot vent in front, de-mist grille on the ledge, speaker, net pocket, step lamp
    on(rect(.030, .064, .010, 3, -.487, .140), .0040, .006, .002, 'Detail', sw='dark', holes=[(rect(.018, .050, .007, 3, -.487, .140), .004, .001)], nx=1, ny=2); on(rect(.0185, .0505, .007, 3, -.487, .140), .0012, .001, 0, 'Detail', sw='black', nx=1, ny=2)
    f = Fr.look((float(X(-.335, .2745))-.0016, .2745, -.335), nrm(A(-.335), A(.2745))[0]); c.add(D+'.Leather', plate(rect(.170, .0125, .004, 2), .004, .0012), (22, 22, 24), f.at(0, 0, .0026)); c.add(D+'.Leather', bar(.0030, .0085, .0006, faces='F'), (6, 6, 7), [f.at(x, 0, .0064) for x in np.linspace(-.075, .075, 14)])
    zc, yc, r = -.395, -.170, .0660; f = Fr.look((float(X(zc, yc))-.0088, yc, zc), out); c.add(D+'.Leather', lathe([(r, .0040), (r+.0040, .0078), (r+.0100, .0060), (r+.0130, -.007)], 28), (34, 34, 36), f, 50); c.add(det, dye(c, lathe([(r-.0010, .0050), (r+.0030, .0088)], 28), 'smoke'), fr=f); o = circle(r, 24); c.add(det, pics(c, 'speaker', (np.c_[(d_ := disc(o))[0][:, :2], .0030+.0030*(1-(np.hypot(*d_[0][:, :2].T)/r)**2)], d_[1]), (-r, -r, r, r)), fr=f)
    k = poly([(-.302, -.236), (-.302, -.165), (-.285, -.150), (-.040, -.138), (-.030, -.232)], [.01, .02, .02, .03, .03], 4); on(k, .0082, .006, .0015, 'Detail', sw='black', nx=6, ny=2); P, N = line([(-.292, -.152), (-.20, -.1450), (-.040, -.1385)], .04); c.add(D+'.Leather', tube(P+N*.0100, .0055, 6, (0, 1, 0)), (36, 36, 39)); on(poly([(-.300, -.234), (-.300, -.190), (-.034, -.186), (-.032, -.231)], [.01, .01, .01, .02], 2), .0125, .005, .002, 'Detail', pic='speaker', nx=6, ny=1)
    f = Fr.look((float(X(.170, -.1900))-.0082, -.1900, .170), out); c.add(det, plate(rect(.074, .044, .010, 3), .006, .002), fr=f, sw='dark'); c.add(det, plate(rect(.062, .032, .007, 3), .003, .001), fr=f.at(0, 0, .0038), sw='lamp')
    # the outer edge of the old door card, seen when the door stands open
    p = car.P[side_+'__Body_Cabin']; ax = np.abs(p[..., 0]).min(1); top_ = p[..., 1].mean(1) > .262; m = ax > .752; c.raw(D+'.Leather', p[m & ~top_], (30, 30, 32), 40, 'old'); c.raw(D+'.Leather', p[top_], LEA, 40, 'old'); c.m = 1

# ---------------------------------------------------------------- all of it
def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); dash(c); cowl(c); hood(c); stack(c); cluster(c); pod(c); wheel(c); console(c); pedals(c); frontseat(c, .372, 1); frontseat(c, -.372, -1); rear(c); old(c, car); roof(c); floor(c); door(c, car, 1); door(c, car, -1)
    eye = [.370, .478, .235]
    c.info.update(cover=['Body_JambCover'], merge=dict(Suede='Carpet'), eye=eye, ref=['Body_Lamp', 'SeeThrough_Lens_Clear', 'Body_Grille', 'Body_Carbon', 'Body_Plate', 'SeeThrough_Lens_Red', 'Body_Base'], old=['Body_Cabin', 'Body_ScreenLit', 'SteeringWheel_t18', 'SteeringWheel_t18.001'],
        views=dict(eye=dict(eye=eye, down=15, fov=62), pov=dict(eye=[.370, .50, .30], down=14, fov=78), console=dict(eye=[.33, .46, .30], at=[.0, -.02, -.24], fov=58), dash=dict(eye=[0, .44, .40], at=[0, .10, -.42], fov=72), stack=dict(eye=[-.10, .33, .16], at=[.02, .12, -.33], fov=50), wheel=dict(eye=[.22, .36, .22], at=[.39, .20, -.30], fov=52), dials=dict(eye=[.372, .36, -.08], at=[.372, .235, -.46], fov=52),
            doorR=dict(eye=[.05, .36, .10], at=[.72, .02, -.14], fov=72), doorL=dict(eye=[-.05, .36, .10], at=[-.72, .02, -.14], fov=72), seats=dict(eye=[0, .44, -.25], at=[0, .0, .75], fov=80), rear=dict(eye=[-.10, .50, .42], at=[.06, .0, 1.12], fov=78), feet=dict(eye=[.36, .12, .05], at=[.36, -.22, -.62], fov=66), roof=dict(eye=[.10, .10, .45], at=[0, .58, -.10], fov=80), top=dict(eye=[0, 2.4, .10], at=[0, 0, .10], fov=50, hide=['Paint', 'Trim', 'Carpet']),
            real7=dict(eye=[-.46, .53, .40], at=[.10, .04, -.32], fov=72), doorL36=dict(eye=[.95, .13, -.04], at=[-.7, .02, -.04], fov=42, only=['Door_L', 'DL__Body_Trim', 'DL__Body_Mirror']), seat39=dict(eye=[-1.30, .46, -.42], at=[.02, .12, .36], fov=52, hide=['DL', 'Door_L', 'Paint', 'Base']), real8=dict(eye=[.18, .36, .22], at=[.37, .17, -.30], fov=48), real9=dict(eye=[.62, .56, .32], at=[.10, .02, -.30], fov=66, hide=['DR', 'Paint', 'Trim']), real10=dict(eye=[.26, .36, .20], at=[-.02, .13, -.32], fov=48), outR=dict(eye=[2.6, .7, -.4], at=[0, .15, .1], fov=40), outF=dict(eye=[1.0, 1.15, -2.6], at=[0, .2, -.1], fov=40)))
    return c
