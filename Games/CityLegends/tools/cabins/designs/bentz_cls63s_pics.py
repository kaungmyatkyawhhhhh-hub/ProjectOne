"""Pictures of the inside of bentz_cls63s (all drawn here, millimetres). No maker's names, no signs, no code-like patterns."""
from kit import *
from bentz_cls63s_mats import twill, hide, redraw
W_, KEYC, G_ = (222, 224, 224), (33, 34, 37), (52, 53, 56)
RED = (170, 26, 40)
import bentz_wheel29_pics as WP
def grain(p, col, much=.05, seed=4, scale=2.2, r=None):
    """Leather: a fine soft grain on one colour."""
    h, w = p.I[0].size[::-1]; g = np.random.default_rng(seed); a = np.asarray(Image.fromarray(g.normal(size=(int(p.h*scale), int(p.w*scale))).astype(np.float32)).resize((w, h), Image.BICUBIC)); b = np.asarray(Image.fromarray(g.normal(size=(5, 5)).astype(np.float32)).resize((w, h), Image.BICUBIC))
    p.I[0] = Image.fromarray(np.clip(A(*col)*(1+much*a+much*.35*b)[..., None], 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
def perf(p):
    """Red leather with fine rows of small holes, soft and uneven."""
    grain(p, RED, .045, 5); g = np.random.default_rng(2)
    for j, y in enumerate(np.arange(1.5, p.h, 3.)):
        for x in np.arange(1.5+(j % 2)*2.5, p.w, 5.): q = g.uniform(.45, .62); p.dot(x, y, .72, tuple(int(i*q) for i in RED))
def weave(p): return twill(p)
def weave_old(p):
    """Carbon under clear lacquer: slanted bands, lighter and darker, never squares."""
    p.box(0, 0, p.w, p.h, (38, 39, 43), .16)
    for k, x in enumerate(np.arange(-p.h, p.w, 2.5)): p.line([(x, p.h), (x+p.h, 0)], 1.15, (112, 114, 120) if k % 2 else (70, 71, 76))
def stitch(base, th):
    def d(p):
        grain(p, base, .04); p.box(0, 4.2, p.w, 5.2, tuple(int(i*.42) for i in base), .75)
        for y in (2.1, 7.3): p.box(0, y-.75, p.w, y+.95, tuple(int(i*.74) for i in base)); [p.line([(x+.9, y+.1), (x+4.5, y-.15)], .95, th, .7) for x in np.arange(0, 100, 5.5556)]
    return d
def btn(p, x, y, w, h, t=None, size=2.7, ic=None, col=KEYC, fg=W_, font='narrow'):
    p.box(x-.4, y-.4, x+w+.4, y+h+.4, (8, 8, 9), .5, rad=.8); p.box(x, y, x+w, y+h, col, .45, rad=.7); p.line([(x+.8, y+.35), (x+w-.8, y+.35)], .3, tuple(min(255, int(i*1.7)) for i in col))
    if t: p.text(x+w/2, y+h/2, t, size, fg, font)
    if ic: icon(p, ic, x+w/2, y+h/2, min(h*.62, w*.5), fg, .45)
def alu(p, x0, y0, x1, y1, rad=1.2):
    p.box(x0, y0, x1, y1, (182, 183, 186), .32, 1, rad=rad); p.soft(x0+1, y0+.6, x1-1, y0+(y1-y0)*.3, (216, 217, 220), 1.6, .8); p.soft(x0+1, y1-(y1-y0)*.22, x1-1, y1, (146, 147, 151), 1.6, .7)
# ---------------------------------------------------------------- dials: 336 x 136 mm; rings at (54,81) (168,66) (282,81); the faces of the outer two sit towards the middle
DP = dict(speed=(168, 66), rpm=(268.5, 78.5), fuel=(59, 81), temp=(74, 78))
def dials(p):
    p.box(0, 0, p.w, p.h, (11, 11, 13), .6); dv = lambda a: A(np.sin(rad(a)), -np.cos(rad(a)))
    def tick(o, a, r0, r1, w, c): p.line([A(*o)+dv(a)*r0, A(*o)+dv(a)*r1], w, c)
    X, Y = DP['speed']; p.dot(X, Y, 60, (7, 7, 8), .4)
    p.dot(X, Y, 52, (150, 152, 156), .34, .8); p.dot(X, Y, 46.6, (8, 8, 10), .4); p.soft(X-44, Y+30, X+44, Y+54, (96, 98, 102), 5, .5); p.dot(X, Y, 46.4, (8, 8, 10), .4); st = 247/14
    for i in range(29): a = -123.5+st*i/2; tick((X, Y), a, 47.2 if i % 2 == 0 else 48.6, 51.4, 1.5 if i % 2 == 0 else .9, (24, 24, 26))
    for i, v in enumerate(list(range(0, 201, 20))+[230, 260, 290, 320]): a = -123.5+st*i; p.text(*(A(X, Y)+dv(a)*40.4), str(v), 3.9 if v < 200 else 3.6, W_, 'din')
    p.text(*(A(X, Y)+dv(-137)*41), 'km/h', 2.5, W_, 'din')
    p.dot(X, Y, 33.6, (42, 43, 47), .15); p.dot(X, Y, 33, (12, 12, 14), .12); p.poly([(X-31, Y+7), (X+31, Y+7), (X+29, Y+14), (X-29, Y+14)], (66, 66, 64), .15); p.soft(X-28, Y+3, X+28, Y+12, (150, 148, 138), 3.6, .55); p.poly([(X-7, Y+3), (X+7, Y+3), (X+24, Y+13), (X-24, Y+13)], (44, 44, 46), .15)
    p.box(X-16, Y-19, X+16, Y+1, (170, 170, 164), .2, rad=2.4); p.box(X-15, Y-18, X+15, Y, (24, 25, 27), .15, rad=2)
    for i, t in enumerate('PRND'): p.text(X-13+i*7, Y+17.4, t, 4.4, W_, 'din')
    p.text(X+15.5, Y+17.4, 'S', 4.6, (222, 48, 40), 'din')
    # revs, right
    X, Y = DP['rpm']; p.dot(282, 81, 49, (7, 7, 8), .4); p.dot(X, Y, 37, (150, 152, 156), .34, .8); p.dot(X, Y, 34, (9, 9, 11), .4); an = lambda v: -133+33.4*v; p.arc(X, Y, 33.4, an(6.5), an(8), 3., (206, 26, 28))
    for i in range(17): tick((X, Y), an(i/2), 29.6 if i % 2 == 0 else 31.4, 33.6, 1.2 if i % 2 == 0 else .8, W_)
    for i in range(9): p.text(*(A(X, Y)+dv(an(i))*24.6), str(i), 5.2, W_, 'din')
    p.ring(X, Y, 19.6, .5, (120, 122, 126)); p.text(X+24, Y+11.4, 'x1000', 1.9, W_, 'din'); p.text(X+24, Y+13.8, '1/min', 1.9, W_, 'din')
    # fuel and water, left
    X, Y = 67.5, 79.5; p.dot(54, 81, 49, (7, 7, 8), .4); p.dot(X, Y, 37, (150, 152, 156), .34, .8); p.dot(X, Y, 34, (9, 9, 11), .4)
    for a, t in ((-128, '0'), (-90, '1/2'), (-52, '1'), (128, '40'), (90, '80'), (52, '120')): tick((X, Y), a, 30.4, 33.8, 1.2, W_); p.text(*(A(X, Y)+dv(a)*(25.2 if len(t) < 3 else 24.4)), t, 4.4, W_, 'din')
    for a in (-109, -71, 109, 71): tick((X, Y), a, 31.8, 33.8, .8, W_)
    p.arc(X, Y, 32.4, 46, 54, 2.2, (206, 26, 28)); p.ring(X, Y, 18.5, .4, (60, 61, 65)); icon(p, 'pump', X-5.5, Y+13, 5, W_); icon(p, 'temp', X+8, Y+13, 5.4, W_)
# ---------------------------------------------------------------- middle
LK = [(2+i*22.6, 4+j*18.6, 21.4, 12.2) for j in range(4) for i in range(2)]; RK = [(172+i*16.2, 4+(j*18.6), 15.2, 11.4) for j in range(4) for i in range(3)]; SK = [(5+i*23.7, 85, 22.7, 18) for i in range(9)]
def unitpic(p):
    """222 x 110 mm: keys left and right, the slot, silver keys below."""
    p.box(0, 0, p.w, p.h, (30, 31, 33), .55)
    for q, (t, ic) in zip(LK, (('RADIO', 0), ('DISC', 0), ('NAVI', 0), ('TEL', 0), (None, 'mute'), ('SYS', 0), (None, 'r'), (None, 'g'))):
        x, y, w, h = q; btn(p, x, y, w, h, t, 3.7); p.box(x, y+h+.6, x+w, y+h+3.4, (12, 9, 11), .1); cx, cy = x+w/2, y+h/2
        if ic == 'mute': p.poly([(cx-4, cy-1.4), (cx-1.6, cy-1.4), (cx+1.6, cy-3.6), (cx+1.6, cy+3.6), (cx-1.6, cy+1.4), (cx-4, cy+1.4)], W_); p.line([(cx-4, cy-3.6), (cx+4, cy+3.6)], .6, KEYC)
        if ic == 'r': p.arc(cx, cy+2.6, 4.4, -70, 70, 1.8, (196, 44, 40))
        if ic == 'g': p.arc(cx+2, cy+2, 4.6, -140, -30, 1.8, (150, 190, 156))
    for i, q in enumerate(RK): x, y, w, h = q; btn(p, x, y, w, h, '123456789*0#'[i], 4.8); p.box(x, y+h+.5, x+w, y+h+4.2, (12, 9, 11), .1); p.text(x+w/2, y+h+2.4, ('o', 'ABC', 'DEF', 'GHI', 'JKL', 'MNO', 'PQRS', 'TUV', 'WXYZ', '+', '', '')[i], 2.2, (176, 176, 178), 'narrow')
    p.box(50, 3, 169, 76, (9, 8, 10), .10, rad=1); btn(p, 50, 4, 23, 11, None); p.ring(60, 9.5, 1.8, .7, W_); btn(p, 146, 4, 23, 11, 'CLEAR', 3.6); p.box(51, 18.6, 168, 23, (3, 3, 4), .7); p.box(74, 65, 100, 67.4, (2, 2, 3), .6); p.line([(0, 80), (p.w, 80)], .6, (12, 12, 13))
    for i, (x, y, w, h) in enumerate(SK):
        p.box(x-.6, y-.6, x+w+.6, y+h+.6, (8, 8, 9), .5); alu(p, x, y, x+w, y+h, 1); cx, cy = x+w/2, y+h*.58; g = (92, 93, 97)
        if i in (0, 1, 7, 8): p.line([(cx+2.6, cy-4.6), (cx+.8, cy+1.6), (cx-4, cy+2.6)], 1.2, g); [p.line([(cx-3+k*1.9, cy-3.6), (cx-3.5+k*1.9, cy)], .6, g) for k in range(3)]; [p.box(x+5+k*4.6, y+1.5, x+8+k*4.6, y+2.4, (40, 40, 42)) for k in range(3)]
        elif i == 3: icon(p, 'rear', cx, cy, 9, g, .7)
        elif i == 4: p.poly([(cx-8.6, cy+6), (cx+8.6, cy+6), (cx, cy-8.4)], (30, 26, 28), .4); p.line([(cx-5, cy+3.8), (cx+5, cy+3.8), (cx, cy-4.6), (cx-5, cy+3.8)], .9, (226, 214, 212)); p.line([(cx-2.2, cy+2), (cx+2.2, cy+2), (cx, cy-1.4), (cx-2.2, cy+2)], .7, (226, 214, 212))
        elif i == 5: p.text(cx, cy, 'ECO', 4.4, g, 'narrow')
        elif i == 6: p.text(cx, cy-3.4, 'OFF', 2.8, g, 'narrow'); p.text(cx, cy+2, 'P', 4.6, g, 'narrow')
        if i in (5, 6): p.box(cx-2.4, y+1.5, cx+2.4, y+2.4, (40, 40, 42))
CK_ = [(56+i*21, y, 19.6, 14) for y in (7, 41) for i in range(4)]
def clima(p):
    """196 x 62 mm: two dials with a lit scale, two rows of keys on black."""
    p.box(0, 0, p.w, p.h, (12, 10, 12), .12, rad=4); p.line([(48, 4), (148, 4)], .7, (150, 151, 154), .3, 1)
    for q, (t, ic) in zip(CK_, ((None, 'front'), ('MAX', 0), ('A/C', 0), (None, 'rear'), ('OFF', 0), (None, 'fan'), (None, 'fan'), (None, 'face'))): btn(p, *q, t, 4, ic or None); p.box(q[0]+7.6, q[1]+1.2, q[0]+12, q[1]+2, (74, 72, 72))
    for s in (-1, 1):
        x, y = 98+s*70, 31; p.dot(x, y, 28.5, (10, 10, 11), .4); p.dot(x, y, 24.5, (10, 9, 10), .2)
        for i, t in enumerate(('16', '18', '20', '22', '24', '26', '28')): a = rad(-126+42*i); p.text(x+np.sin(a)*19.2, y-np.cos(a)*19.2, t, 3.9, W_, 'din'); (p.dot(x+np.sin(a+.36)*19.8, y-np.cos(a+.36)*19.8, .55, W_) if i < 6 else None)
        p.line([(x-9, y-21.5), (x-5, y-23)], 1.3, (246, 66, 44)); p.dot(x-10, y+17, 1.5, (60, 126, 226)); p.dot(x+10, y+17, 1.5, (222, 50, 44)); p.text(x, y+20, '°C', 3.4, W_, 'din')
        p.dot(x, y, 13.4, (36, 37, 40), .45); p.box(x-3, y-9.8, x+3, y-8.6, (246, 66, 44) if s < 0 else (90, 88, 88)); (p.text(x, y+1.5, 'AUTO', 4.6, W_, 'narrow') if s < 0 else icon(p, 'recirc', x, y+1.5, 12, W_, .8))
def clockpic(p):
    """44 x 44 mm: the square clock, its hands come from the game."""
    p.box(0, 0, 44, 44, (10, 10, 11), .12, rad=4); p.box(3, 3, 41, 41, (190, 192, 196), .2, 1, rad=5); p.box(4.6, 4.6, 39.4, 39.4, (30, 31, 34), .3, rad=4.4); p.box(12, 12, 32, 32, (206, 208, 211), .34, .3, rad=.6)
    for h_ in range(12):
        a = rad(h_*30); d = A(np.sin(a), -np.cos(a)); d = d/max(abs(d)); o = A(22, 22)
        if h_ % 2: p.line([o+d*11.2, o+d*16.4], 1.5, (226, 228, 230)); p.line([o+d*11.2, o+d*16.4], .5, (60, 61, 64))
        elif h_ != 0 or True: p.text(*(o+d*13.4), str(h_ or 12), 5.6, (232, 234, 236), 'bold')
# ---------------------------------------------------------------- console, wheel, doors
def shiftpic(p):
    """112 x 150 mm: letters beside the lever, black lacquer."""
    p.box(0, 0, p.w, p.h, (10, 10, 12), .10, rad=3); p.frame(16, 4, 96, 146, .6, (70, 71, 75), .2, .8, 5); p.box(20, 14, 34, 28, (22, 8, 9), .2, rad=1.5); p.frame(20, 14, 34, 28, .5, (96, 97, 100), .2, .8, 1.5); p.text(27, 21, 'P', 7, (246, 40, 36), 'din')
    for t, y in (('R', 36), ('N', 50), ('D', 64)): p.text(28, y, t, 5.4, W_, 'din')
    [p.line([(28, y-1.6), (28, y+1.6)], .7, W_ if y < 50 else (222, 40, 36)) for y in (43, 57)]
def face(kind):
    def d(p):
        c = p.w/2; p.dot(c, c, c, (13, 13, 15), .4); p.dot(c, c, c-1.4, (34, 35, 38), .5)
        if kind == 'mode': [p.text(c+np.sin(rad(a))*8.6, c-np.cos(rad(a))*8.6, t, 4., (236, 50, 44) if t == 'S' else W_, 'din') for a, t in ((-70, 'C'), (-22, 'S'), (24, 'S+'), (70, 'M'), (180, 'RS'))]
        elif kind == 'esp': icon(p, 'car', c, c-3, 11, W_, .8); p.text(c+2, c+5, 'OFF', 4., W_, 'narrow')
        elif kind == 'damp': p.line([(c-1.5, c-7), (c+1, c+1)], 3.2, W_); p.ring(c+2.2, c+4.4, 2.2, 1., W_); [p.line([(c-6+x, c+8), (c-3+x, c+8)], .8, (120, 121, 124)) for x in (0, 9)]
        elif kind == 'user': p.text(c, c, 'SET', 5.4, W_, 'narrow')
        elif kind == 'start': p.dot(c, c, c, (196, 197, 200), .3, 1); p.soft(c-8, c-12, c+8, c-2, (230, 231, 233), 4, .7); p.text(c, c-5.5, 'ENGINE', 3.2, G_, 'narrow'); p.text(c, c+2.6, 'START', 3.2, G_, 'narrow'); p.text(c, c+7, 'STOP', 3.2, G_, 'narrow')
        elif kind == 'light': p.dot(c, c, c, (11, 11, 13), .14); p.text(c, 7, 'AUTO', 4.2, W_, 'narrow'); icon(p, 'beam', c+13, 11, 7, W_); p.text(c-14, 11.4, 'o', 5, W_, 'din'); p.text(c-19.6, c-2, 'P', 5, W_, 'din'); icon(p, 'left', c-19.6, c-7.4, 2.4, W_); icon(p, 'right', c-19.6, c+3.6, 2.4, W_)
    return d
def padpic(kind):
    def d(p):                                                                                # 50 x 34 mm: four keys round a middle one
        p.box(0, 0, p.w, p.h, (10, 10, 11), .4, rad=2); X, Y = 25, 17; k = (37, 38, 41)
        for q in ([(2, 1), (48, 1), (34, 9.6), (16, 9.6)], [(2, 33), (48, 33), (34, 24.4), (16, 24.4)], [(1, 2), (1, 32), (15, 24), (15, 10)], [(49, 2), (49, 32), (35, 24), (35, 10)], [(16.4, 11), (33.6, 11), (33.6, 23), (16.4, 23)]): p.poly(q, k, .45)
        if kind == 'L': p.text(X, Y, 'OK', 5, W_, 'narrow'); [icon(p, i, X+a, Y+b, 4.6, W_) for i, a, b in (('up', 0, -11.6), ('down', 0, 11.6), ('left', -17, 0), ('right', 17, 0))]
        else: p.text(X, Y-12, '+', 7, W_, 'din'); p.text(X, Y+11.4, '-', 7, W_, 'din'); p.poly([(21, 15.4), (23.4, 15.4), (26.6, 12.6), (26.6, 21.4), (23.4, 18.6), (21, 18.6)], W_); p.line([(20.6, 12.6), (29, 21.6)], .6, W_); p.arc(X-17, Y+2, 3.4, -80, 80, 1.5, W_); p.arc(X+18, Y+1.4, 3.8, -150, -40, 1.5, W_)
    return d
def winpic(n):
    def d(p):
        p.box(0, 0, p.w, p.h, (24, 24, 26), .35, rad=4); W = lambda x, y: (p.box(x-10.4, y-13.6, x+10.4, y+13.6, (6, 6, 7), .5, rad=1.4), p.box(x-9.8, y-13, x+9.8, y+13, KEYC, .4, rad=1.2), p.soft(x-8, y+4, x+8, y+11, (74, 75, 79), 2, .8), icon(p, 'window', x, y-3, 7.6, W_, .7))
        if n == 4: [W(x, y) for x in (19, 41) for y in (62, 92)]; p.dot(30, 32, 12.4, (120, 121, 125), .34, 1); p.dot(30, 32, 11.4, (12, 12, 13), .2); [icon(p, i, 30+a, 32+b, 3, W_) for i, a, b in (('up', 0, -7), ('down', 0, 7), ('left', -7, 0), ('right', 7, 0))]; btn(p, 6, 4, 14, 11, None, 3, 'window'); btn(p, 40, 4, 14, 11, None, 3, 'window'); btn(p, 5, 110, 24, 10, None, 3, 'lock')
        else: W(p.w/2, p.h/2)
    return d
def doorkeys(p, left=True):
    """78 x 44 mm of the driver's door panel: seat drawn as switches, memory keys, lock keys (left door: lock keys first, by the handle; right door: the other way round, the words stay readable)."""
    weave(p); k, m = (32, 33, 36), (46, 47, 50); X = (lambda q: q) if left else (lambda q: [(78-x, y) for x, y in q][::-1])
    for i, t in enumerate('M123'): x = (30.2 if left else 6.4)+i*10.6; btn(p, x, 6, 9.6, 8, None); p.text(x+4.8, 10, t, 4.4, W_, 'din')
    p.poly(X([(21, 9), (28.6, 9), (32, 24), (60, 28), (62, 32), (52, 39), (28, 36), (22, 30)]), (16, 16, 18), .4); p.poly(X([(22.6, 10.6), (27.8, 10.6), (27.8, 14.6), (22.6, 14.6)]), m, .4); p.poly(X([(23.2, 17), (28.4, 16.4), (30.4, 25.4), (24.8, 25.6)]), m, .4); p.poly(X([(25, 28), (44, 28.6), (58, 30), (51, 36.6), (28, 34)]), m, .4)
    for y in (5, 22): btn(p, 4 if left else 60, y, 14, 15.6, None, 3, 'lock')
def overhead(p):
    """128 x 176 mm: two milky lamps, the dark middle with its keys."""
    p.box(0, 0, p.w, p.h, (22, 22, 24), .5, rad=10); [p.box(x, 8, x+30, 168, (208, 208, 202), .4, rad=9) for x in (5, 93)]; [p.line([(x+6*k, 14), (x+6*k, 162)], .5, (186, 186, 180)) for x in (5, 93) for k in range(1, 5)]
    for j, y in enumerate((70, 88, 106)): [btn(p, x, y, 16, 15, None, 3, ic) for x, ic in ((42, ('beam', 'lock', 'car')[j]), (70, ('beam', 'car', 'window')[j]))]
    p.box(52, 126, 76, 148, (8, 8, 9), .4, rad=2)
def sitkeys(p):
    p.box(0, 0, p.w, p.h, (24, 25, 27), .5, rad=5)
    for i in range(5): btn(p, 3, 5+i*17, 14, 14.6, None, 3, ('up', 'face', 'down', 'fan', 'up')[i])
def grille(p):
    p.box(0, 0, p.w, p.h, (20, 20, 22), .6); g = np.random.default_rng(3)
    for j, y in enumerate(np.arange(.8, p.h, 1.5)): [p.line([(x, y), (x+1.1, y)], .7, tuple([int(g.uniform(7, 12))]*3)) for x in np.arange((j % 2)*1.1, p.w, 2.2)]
def pictures(s):
    P = s.put; P('dials', 336, 136, dials, 2.08); P('unit', 222, 110, unitpic, 2.1); P('clima', 196, 62, clima, 2.1); P('clock', 44, 44, clockpic, 3.2); P('shift', 112, 150, shiftpic, 1.25)
    for k, w, z in (('mode', 30, 3), ('esp', 25, 2.6), ('damp', 25, 2.6), ('user', 25, 2.6), ('start', 34, 2.6), ('light', 52, 2.5)): P(k, w, w, face(k), z)
    P('padL', 50, 34, WP.signs('L'), 2.4); P('padR', 50, 34, WP.signs('R'), 2.4); P('win4', 60, 124, winpic(4), 1.5); P('win1', 32, 40, winpic(1), 1.7); P('dkeys', 78, 44, doorkeys, 2.3); P('dkeysR', 78, 44, lambda p: doorkeys(p, False), 2.3); P('over', 128, 176, overhead, .9); P('sitk', 20, 92, sitkeys, 1.6)
    P('perf', 60, 60, perf, 3.4, r=.5); P('redl', 120, 120, hide(RED, 7), 1.55); P('blkl', 120, 120, hide((41, 42, 45), 9, .18, .46), 1.55); P('weave', 72, 72, twill, 2.6667); P('mesh', 60, 60, grille, 2.2)
    P('seamr', 100, 9.4, stitch(RED, (226, 196, 198)), 2.6, r=.5); P('seamb', 100, 9.4, stitch((41, 42, 45), (20, 20, 22)), 2.6, r=.5); P('seamw', 100, 9.4, stitch((38, 39, 42), (196, 186, 190)), 2.6, r=.5)
    WP.patch(s, 'whl', 304, 272, dict(cushion=(0, 0, 174, 272, WP.cushion(88, 135, horn=(55, 21))), badge=(176, 0, 128, 128, WP.badge), sewing=(176, 130, 128, 28, WP.sewing((22, 22, 23), (80, 80, 83), 'side')), suede=(176, 160, 80, 80, WP.suede), silver=(260, 160, 32, 48, WP.silver), back=(176, 242, 56, 28, WP.small('back')), talk=(236, 242, 56, 28, WP.small('talk'))))
    return s.pack()
if __name__ == '__main__': S = pictures(Sheet()); S.save(sys.argv[1]); print('used', S.used)
