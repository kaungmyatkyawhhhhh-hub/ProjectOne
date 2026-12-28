"""Bentz G63 (the square off-roader of 2013-2015, driver on the LEFT, 7-speed automatic): the inside, black above, saddle brown below, carbon in the middle.
Studied 28 Dec 2026 from press and magazine photos (links in the vault note "inside bentz_g63"). Metres, pictures in millimetres.
Drawn as the car really is, driver at X < 0, nothing mirrored: build it with --side left. No maker's names; the picture holds no dot, checker or bar patterns."""
import sys
from kit import *
from car import comps
_B = sys.modules.get('__main__')                                                             # moving pieces the kit has no kind for: they borrow a material
if hasattr(_B, 'KINDS'): [_B.KINDS.setdefault(_k, _B.KINDS[_v]) for _k, _v in dict(StalkTurn='Hard', Handbrake='Leather', PaddleL='Metal', PaddleR='Metal').items()]
import ct9a as E
from ct9a import facing, rays, lay, thin, line
from nisun_gtr import ribbon, res, Lay
ID = 'bentz_g63'
BLK, TOP, SOFT, LOW, HOLE = (43, 43, 45), (47, 47, 49), (36, 36, 38), (27, 27, 29), (8, 8, 9)
BRN, BRN2 = (158, 86, 46), (146, 78, 41)                                                    # saddle brown leather
ROOF, CARPET, WHITE_, KEYC, AMB = (34, 34, 37), (25, 25, 27), (222, 224, 224), (33, 34, 37), (255, 150, 34)
PQ = A(.042, .060); E.REP.update(quilt=PQ, plain=.030)                                      # the diamonds repeat every 42 x 60 mm
LOOKS = dict(B=('Leather', BLK), S=('Leather', SOFT), Q=('Detail', 'quilt'), T=('Leather', BRN), k=('Leather', (14, 14, 15)), o=('Detail', ('sw', 'orange')), P=('Detail', 'plain'), d=('Detail', ('sw', 'dark')))
CX, SP, SR = -.370, 14.5, .0385                                                              # the driver's middle

# ---------------------------------------------------------------- the picture
def quiltpic(p):
    """Diamonds in saddle leather: every one a small cushion, sewn along its edges in lighter thread."""
    h, w = p.I[0].size[::-1]; x, y = np.meshgrid((np.arange(w)+.5)/w*p.w, p.h-(np.arange(h)+.5)/h*p.h); u, v = x/42+y/60, x/42-y/60; a, b = np.abs(u-np.round(u)), np.abs(v-np.round(v)); d = np.minimum(a, b)*42*60/np.hypot(42, 60)
    puff = np.clip(d/7.5, 0, 1); lit_ = .80+.24*np.sqrt(1-(1-puff)**2); side = .10*(np.where(a < b, np.sign(u-np.round(u)), -np.sign(v-np.round(v))))*np.exp(-d/2.6)
    g = np.random.default_rng(5).normal(size=(h//4+1, w//4+1)); n = np.asarray(Image.fromarray(g.astype(np.float32)).resize((w, h), Image.BICUBIC)); C = A(176, 97, 52)*(lit_-side)[..., None]*(1+.035*n[..., None])
    along = np.where(a < b, x*1.2-y, x*1.2+y); s = (d < .55)*(np.sin(along*2*pi/6.0) > -.55); C = np.where((d < .8)[..., None], C*.72, C); C = np.where((s > 0)[..., None], A(214, 128, 70), C); p.I[0] = Image.fromarray(np.clip(C, 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
def plainpic(p):
    n = 96; q = np.sqrt(np.fft.fftfreq(n)[:, None]**2+np.fft.fftfreq(n)[None]**2); w = np.real(np.fft.ifft2(np.fft.fft2(np.random.default_rng(4).normal(size=(n, n)))*np.exp(-((q-.17)/.05)**2))); w = np.tile(np.clip(w/w.std(), -1.6, 1.6), (3, 3))
    p.I[0] = Image.fromarray(np.clip(A(42, 42, 44)*(1+.12*np.asarray(Image.fromarray(w.astype(np.float32)).resize(p.I[0].size, Image.BICUBIC))[..., None]), 0, 255).astype(np.uint8))
def btn(p, x, y, w, h, t=None, size=2.7, ic=None, col=KEYC, fg=WHITE_, font='narrow'):
    p.box(x-.4, y-.4, x+w+.4, y+h+.4, (9, 9, 10), .5, rad=1.); p.box(x, y, x+w, y+h, col, .45, rad=.8); p.line([(x+.8, y+.35), (x+w-.8, y+.35)], .3, tuple(min(255, int(i*1.7)) for i in col))
    if t: p.text(x+w/2, y+h/2, t, size, fg, font)
    if ic: icon(p, ic, x+w/2, y+h/2, min(h*.6, w*.5), fg, .45)
def alu(p, x0, y0, x1, y1, rad=1.2):
    """Brushed silver, a little lighter above."""
    p.box(x0, y0, x1, y1, (176, 177, 180), .34, 1, rad=rad); p.soft(x0+1, y0+.6, x1-1, y0+(y1-y0)*.3, (214, 215, 218), 1.6, .8); p.soft(x0+1, y1-(y1-y0)*.22, x1-1, y1, (140, 141, 145), 1.6, .7)
def dials(p):
    """313 x 126 mm: two faces low and towards the middle of their tubes, the display between them."""
    p.box(0, 0, p.w, p.h, (7, 7, 8), .5); Y = 63+7.5
    for s in (-1, 1):
        x = p.w/2+s*76.5; R = 38.5; p.dot(x, Y, R+1.6, (128, 130, 134), .3, .8); p.dot(x, Y, R+.6, (15, 15, 17), .45)
        a = (lambda v: 180+v*1.25 if v <= 40 else 230+(v-40)*220/240) if s < 0 else (lambda v: 180+v*33.75)
        for v in (np.arange(0, 281, 10) if s < 0 else np.arange(0, 8.01, .5)):
            t = np.radians(a(v)); d = np.array([np.sin(t), -np.cos(t)]); big = (v % 20 == 0) if s < 0 else v == int(v); p.line([A(x, Y)+d*(R-.8), A(x, Y)+d*(R-(4.6 if big else 3.2))], .75 if big else .5, WHITE_)
        for v in ((0, 10, 20, 30, 40, 60, 80, 100, 120, 140, 160, 180, 200, 220, 240, 260, 280) if s < 0 else range(9)): t = np.radians(a(v)); r = R-(9.3 if s < 0 else 9.0); p.text(x+np.sin(t)*r, Y-np.cos(t)*r, str(v), (3.0 if v < 40 else 3.7) if s < 0 else 5.4, WHITE_, 'din')
        if s > 0: p.arc(x, Y, R-1.4, a(6.3), a(8), 1.5, (222, 30, 28)); p.text(x+27, Y+7.2, 'x1000', 2.0, WHITE_, 'din'); p.text(x+27, Y+9.8, '1/min', 2.0, WHITE_, 'din')
        else: p.text(x+30, Y+5.6, 'km/h', 2.4, WHITE_, 'din')
        p.dot(x, Y, 22, (182, 184, 188), .3, .9); p.dot(x, Y, 21.1, (21, 22, 24), .3)
        for i in np.arange(-21, 21, 3.4): w = np.sqrt(max(0, 20.5**2-i*i)); p.line([(x-w, Y+i), (x+w, Y+i)], 1.1, (29, 30, 33))       # a slanting sheen for the weave
        fx, fy = x+19.6, Y+18.6; p.dot(fx, fy, SP, (120, 122, 126), .3, .8); p.dot(fx, fy, SP-.6, (13, 13, 15), .45)
        for v, t in ((0, '0'), (.5, '1/2'), (1, '1')) if s < 0 else ((0, '40'), (.5, '80'), (1, '120')):
            q = np.radians(180+180*v); d = np.array([np.sin(q), -np.cos(q)]); p.line([A(fx, fy)+d*(SP-1), A(fx, fy)+d*(SP-3.4)], .8, WHITE_); p.text(*(A(fx, fy)+d*(SP-6)), t, 2.7, WHITE_, 'din')
        icon(p, 'pump' if s < 0 else 'temp', fx+7, fy, 4.6, WHITE_ if s < 0 else (236, 60, 48)); 
        if s > 0: p.arc(fx, fy, SP-1.6, 2, 26, 1.2, (222, 30, 28)); d = A(np.sin(rad(-67)), -np.cos(rad(-67))); p.line([A(fx, fy)-d*2, A(fx, fy)+d*11], 1.1, (236, 44, 28)); p.dot(fx, fy, 2.6, (20, 20, 22))
    X = p.w/2; p.box(X-26, 24, X+26, 106, (10, 10, 12), .3, rad=1.5); p.poly([(X-34, 14), (X+34, 14), (X+29, 33), (X-29, 33)], (150, 152, 156), .3, .9); p.poly([(X-32.6, 15.1), (X+32.6, 15.1), (X+28.1, 31.9), (X-28.1, 31.9)], (8, 9, 18), .12)
    for i, t in enumerate('PRND'): p.text(X-12+i*6.4, 23.6, t, 4.6, (206, 212, 222), 'din')
    p.text(X+18.5, 23.6, 'C', 4.6, (90, 226, 90), 'din'); p.box(X-25, 44, X+25, 104, (13, 14, 26), .15, rad=1); p.soft(X-24, 72, X+24, 90, (86, 84, 96), 5, .8); p.line([(X-24, 74), (X+24, 74)], .35, (150, 150, 160)); p.text(X-23, 83, 'HIGH RANGE', 3.0, (232, 234, 238), 'narrow', 'lm'); p.text(X-23, 97, '15.0°C', 3.6, (232, 234, 238), 'din', 'lm')
def unit(p):
    """225 x 78 mm: the head unit under the vents."""
    p.box(0, 0, p.w, p.h, (25, 26, 28), .5)
    for j, r in enumerate((('RADIO', 'DISC'), ('NAVI', 'TEL'), (None, 'SYS'), (None, None))):
        for i, t in enumerate(r): btn(p, 2+i*25.4, 5+j*17.6, 23.6, 13.4, t, 3.6, None)
    p.arc(13.8, 68, 5, -65, 65, 1.9, (206, 38, 34)); p.arc(39.2, 63.4, 5, 150, 250, 1.9, (60, 186, 76)); p.poly([(10, 44), (14, 44), (17, 41), (17, 50), (14, 47), (10, 47)], WHITE_); btn(p, 54, 5, 26, 9.6); p.dot(66, 9.8, 1.6, WHITE_); btn(p, 157, 5, 23, 9.6, 'CLEAR', 3.2)
    p.box(54, 17, 180, 76, (7, 7, 8), .10, rad=1.5); p.box(82, 4, 155, 15, (4, 4, 5), .12); p.box(86, 8.6, 151, 10.2, (0, 0, 0), .5)
    for i in range(12): x, y = 183+(i % 3)*14, 5+(i//3)*17.6; btn(p, x, y, 12.6, 13.4, '123456789*0#'[i], 4.6)
def row9(p):
    p.box(0, 0, p.w, p.h, (14, 14, 16), .5)
    for i in range(9):
        x = .8+i*23.7; alu(p, x, .8, x+22.6, p.h-.8, 1); cx, y = x+11.3, p.h/2+.8; g = (44, 45, 48)
        if i == 4: icon(p, 'hazard', cx, y, 9.5, (206, 30, 28), 1.5)
        elif i in (0, 1, 7, 8): p.line([(cx-3, y-4), (cx-1.4, y+2.6), (cx+3.4, y+2.6)], 1., g); [p.line([(cx+.4+k*2, y-3.4), (cx+.9+k*2, y-.4)], .6, g) for k in range(2)]
        elif i == 2: icon(p, 'rear', cx, y, 9, g, .7)
        elif i == 3: icon(p, 'car', cx, y, 10, g, .7)
        elif i == 5: p.ring(cx, y, 3.6, .7, g); p.text(cx, y, 'A', 4, g, 'din'); p.dot(cx, 2.8, .8, AMB)
        else: icon(p, 'car', cx, y-1, 8, g, .6); p.text(cx, y+4, 'OFF', 2.6, g, 'narrow')
def clima(p):
    """200 x 58 mm: two dials, two rows of keys on black."""
    p.box(0, 0, p.w, p.h, (17, 17, 19), .4, rad=4)
    for i, (t, ic) in enumerate((('MAX', 'front'), ('ZONE', None), ('A/C', None), ('REAR', None))): x = 53+i*24; btn(p, x, 6, 22, 13, None if ic else t, 3.6, ic); p.box(x+8, 7.4, x+14, 8.4, (250, 60, 40) if i in (0, 2) else (60, 30, 26))
    for i, (t, ic) in enumerate((('OFF', None), (None, 'fan'), (None, 'fan'), (None, 'face'))): btn(p, 53+i*24, 39, 22, 13, t, 3.6, ic)
    p.box(53, 22, 147, 36, (5, 5, 6), .1, rad=1)
    for s in (-1, 1): 
        x, y = 100+s*74, 29; p.dot(x, y, 26, (9, 9, 10), .4); 
        for i, t in enumerate(('16', '18', '20', '22', '24', '26', '28')): a = rad(-126+42*i); p.text(x+np.sin(a)*19.6, y-np.cos(a)*19.6, t, 3.6, WHITE_, 'din'); p.dot(x+np.sin(a+.36)*20.6, y-np.cos(a+.36)*20.6, .5, WHITE_) if i < 6 else None
        p.dot(x+np.sin(rad(-152))*20, y-np.cos(rad(-152))*20, 1.7, (52, 120, 226)); p.dot(x+np.sin(rad(152))*20, y-np.cos(rad(152))*20, 1.7, (222, 44, 38)); p.box(x-3, 3.6, x+3, 5.4, (250, 60, 40)); p.dot(x, y, 14.6, (30, 31, 33), .4); p.ring(x, y, 14.6, .5, (70, 72, 76)); (p.text(x, y+1, 'AUTO', 4.4, WHITE_, 'narrow') if s < 0 else icon(p, 'recirc', x, y+1, 12, WHITE_, .8))
def lock3(p):
    """78 x 36 mm: the three keys for the locks, each with the little drawing of the axles."""
    p.box(0, 0, p.w, p.h, (13, 13, 15), .5); g = (62, 63, 66)
    for i, n in enumerate('312'):
        x = .6+i*26; alu(p, x, .6, x+24.8, p.h-.6, 2); cx = x+12.4; p.line([(cx, 9), (cx, 21)], .9, g); [p.line([(cx-4.4, y), (cx+4.4, y)], .9, g) for y in (9, 21)]; [p.line([(cx+k*4.4, y-2.2), (cx+k*4.4, y+2.2)], 1.3, g) for k in (-1, 1) for y in (9, 21)]; p.ring(cx, dict(zip('312', (9, 15, 21)))[n], 1.7, .8, g); p.text(cx, 28.4, n, 4.6, g, 'din')
def padpic(kind):
    def d(p):                                                                                # 52 x 42 mm: the keys on the wheel, round a middle one
        p.box(0, 0, p.w, p.h, (150, 151, 155), .34, 1); p.box(4, 13, 48, 40, (12, 12, 13), .4, rad=1.5); p.box(12, 3.4, 40, 10.6, (12, 12, 13), .4, rad=1.2); p.box(12.8, 4.2, 39.2, 9.8, KEYC, .45, rad=1); X, Y = 26, 26.5; k = (37, 38, 41)
        for q in ([(5, 14), (47, 14), (33, 21.4), (19, 21.4)], [(5, 39), (47, 39), (33, 31.6), (19, 31.6)], [(4.8, 15), (4.8, 38), (18, 31), (18, 22)], [(47.2, 15), (47.2, 38), (34, 31), (34, 22)]): p.poly(q, k, .45)
        p.box(19.4, 22.4, 32.6, 30.6, k, .45, rad=.8)
        if kind == 'L': p.text(X, Y, 'OK', 4.4, WHITE_, 'narrow'); [icon(p, i, X+dx, Y+dy, 5, WHITE_) for i, dx, dy in (('up', 0, -8.8), ('down', 0, 8.8), ('left', -14.6, 0), ('right', 14.6, 0))]; p.line([(24, 7), (30, 7), (30, 5.4)], .8, WHITE_)
        else: p.text(X, Y-8.8, '+', 6.6, WHITE_, 'din'); p.text(X, Y+8.8, '-', 6.6, WHITE_, 'din'); p.poly([(22, 25), (24.4, 25), (27.4, 22.6), (27.4, 30.4), (24.4, 28), (22, 28)], WHITE_); p.arc(X-15.4, Y+1.6, 3.4, -80, 80, 1.6, WHITE_); p.arc(X+17, Y+1.4, 4, -150, -40, 1.6, WHITE_); p.line([(24, 5.4), (24, 8.6)], .9, WHITE_); p.line([(28, 5.4), (28, 8.6)], .9, WHITE_)
    return d
def lever_(p):
    """80 x 128 mm: the silver plate round the lever: letters on the driver's side, P behind, four keys at the back."""
    alu(p, 0, 0, p.w, p.h, 5); g = (52, 53, 56); p.box(5, 8, 21, 88, (8, 8, 9), .12, rad=1.5); [p.text(13, y, t, 6.4, WHITE_, 'din') for t, y in (('R', 18), ('N', 35), ('D', 52))]; p.text(13, 71, 'S', 3.6, WHITE_, 'din'); p.text(9.6, 78, 'C', 3.6, WHITE_, 'din'); p.text(16.4, 78, 'M', 3.6, WHITE_, 'din'); p.ring(13, 74.4, 1.2, .5, WHITE_)
    p.box(25, 8, 75, 58, (96, 97, 101), .32, 1, rad=6); p.soft(29, 14, 71, 52, (34, 34, 36), 4, .9); p.box(25, 62, 75, 88, (58, 59, 62), .4, 1, rad=2); p.box(26, 63, 74, 87, (166, 167, 170), .34, 1, rad=1.6); p.text(50, 75, 'P', 12, (196, 34, 34), 'din')
    for i in range(4): x = 3+i*18.8; p.box(x-.8, 93, x+18.4, 126, (18, 18, 20), .5, rad=1); alu(p, x, 94, x+17.4, 125, 1); (p.box(x+5, 97, x+12, 98.4, g) if i in (1, 3) else None)
    icon(p, 'front', 30.5, 111, 10, g, .9); p.text(68, 107, 'LOW', 3.7, g, 'narrow'); p.text(68, 113, 'RANGE', 3.7, g, 'narrow')
def ctl(p):
    p.box(0, 0, p.w, p.h, (15, 15, 17), .25, rad=4); btn(p, 5, 6, 17, 12, 'C', 4.4); btn(p, 88, 6, 17, 12, None, 3, 'left'); btn(p, 88, 38, 17, 12, None, 3, 'recirc'); btn(p, 5, 38, 17, 12, '*', 5)
def seatsw(p):
    """56 x 56 mm: the seat drawn with its own switches."""
    p.box(0, 0, p.w, p.h, (18, 18, 20), .35, rad=6); k, m = (58, 59, 62), (112, 113, 117); p.frame(.6, .6, 55.4, 55.4, .9, (150, 151, 155), .34, 1, 5.4)
    for q in ([(33, 9), (43, 9), (44, 30), (34, 31)], [(12, 33), (43, 34), (41, 41), (13, 40)]): p.poly([(x+.8, y+1) for x, y in q], (6, 6, 7)); p.poly(q, m, .4, .6)
    p.box(34, 3.6, 43, 7.4, m, .4, .6, rad=1.4); [p.box(6+i*11, 46, 14.6+i*11, 51.6, k, .4, rad=1) for i in range(4)]; [p.text(10.3+i*11, 48.9, t, 3.4, WHITE_, 'din') for i, t in enumerate('M123')]; [p.box(7, 10+i*6, 24, 13+i*6, k, .4, rad=1) for i in range(3)]
def lights(p):
    p.box(0, 0, p.w, p.h, (20, 20, 22), .5); X = p.w/2; p.text(X, 6.4, 'AUTO', 3.4, WHITE_, 'narrow'); [p.text(X+np.sin(rad(a))*17.6, X-np.cos(rad(a))*17.6, t, 3.6, WHITE_, 'din') for a, t in ((-58, 'P'), (-92, '0'))]; icon(p, 'beam', X+15, X-9.4, 6, WHITE_); icon(p, 'beam', X+17.6, X+3, 5, (90, 220, 90)); p.dot(X, X, 11, (12, 12, 13), .5)
def win(n):
    def d(p):
        p.box(0, 0, p.w, p.h, (17, 17, 19), .3, rad=4)
        for x, y in ([(19, 20), (43, 20), (19, 50), (43, 50)] if n == 4 else [(p.w/2, p.h/2)]): p.box(x-10, y-12.6, x+10, y+12.6, (6, 6, 7), .5, rad=2); p.box(x-9, y-11.6, x+9, y+11.6, KEYC, .4, rad=1.6); p.box(x-8, y+3.6, x+8, y+10.6, (126, 127, 131), .35, .8, rad=1.2); icon(p, 'window', x, y-4, 7, WHITE_, .7)
        if n == 4: p.dot(31, 80, 9.6, (150, 151, 155), .34, 1); p.dot(31, 80, 8.4, KEYC, .4); [icon(p, i, 31+a, 80+b, 3, WHITE_) for i, a, b in (('up', 0, -5.6), ('down', 0, 5.6), ('left', -5.6, 0), ('right', 5.6, 0))]
    return d
def stitch(base, th):
    def d(p): p.box(0, 0, p.w, p.h, base, .62); p.box(0, 4.3, p.w, 5.1, tuple(int(i*.4) for i in base), .7); [p.line([(x+.9, y), (x+4.6, y+.12)], .95, th, .7) for y in (2.3, 7.1) for x in np.arange(0, 100, 5.5556)]
    return d
def pictures(s):
    s.put('dials', 313, 126, dials, 1.95); s.put('unit', 225, 78, unit, 2.1); s.put('row9', 213.4, 18, row9, 2.1); s.put('clima', 200, 58, clima, 2.2); s.put('lock3', 78, 36, lock3, 2.6); s.put('padL', 52, 42, padpic('L'), 2.4); s.put('padR', 52, 42, padpic('R'), 2.4); s.put('lever', 80, 128, lever_, 1.9)
    s.put('ctl', 110, 56, ctl, 1.6); s.put('seatsw', 56, 56, seatsw, 2.1); s.put('lights', 44, 44, lights, 2.3); s.put('win4', 62, 92, win(4), 1.6); s.put('win1', 30, 34, win(1), 1.8)
    s.put('quilt', 126, 120, quiltpic, 2.3, r=.58); s.put('plain', 90, 90, plainpic, 1.7, r=.58); s.put('seam', 100, 9.4, stitch(BLK, (196, 104, 48)), 2.6); s.put('seamb', 100, 9.4, stitch((150, 81, 43), (214, 128, 70)), 2.6)
    s.put('mesh', 60, 60, cloth(base=(24, 24, 26), style='plain', seed=8), 1.); s.put('zero', 12, 8, lambda p: (p.box(0, 0, 12, 8, (25, 26, 28), .5), p.text(6, 4, '0', 5.6, WHITE_, 'din')), 2.); s.put('open', 12, 8, lambda p: (p.box(0, 0, 12, 8, (25, 26, 28), .5), p.frame(2.6, 1.8, 9.4, 6.2, .9, WHITE_)), 2.)
    s.put('over', 150, 70, lambda p: (p.box(0, 0, p.w, p.h, (24, 24, 26), .4, rad=8), p.box(60, 8, 90, 62, (168, 169, 172), .34, 1, rad=4), p.box(63, 11, 87, 59, (20, 20, 22), .4, rad=3), btn(p, 66, 15, 18, 13, None, 3, 'up'), btn(p, 66, 32, 18, 13, None, 3, 'down'), [p.box(x, 14, x+34, 56, (206, 202, 190), .3, rad=6) for x in (14, 102)]), 1.3)
    return s.pack()

# ---------------------------------------------------------------- 1. the dash: a soft flat top, black above, saddle brown below
def on(c, name, g, box):
    """Lays a picture on a shape by its local x, y; box = (x0, y0, x1, y1)."""
    u = c.sheet.uv[name]; V = g[0]; return V, g[1], np.stack([u[0]+(V[:, 0]-box[0])/(box[2]-box[0])*(u[2]-u[0]), u[1]+(V[:, 1]-box[1])/(box[3]-box[1])*(u[3]-u[1])], 1)
def sect(P, x): P = np.asarray(P, float); return np.stack([np.full(len(P), x), P[:, 1], P[:, 0]], -1)
TOPS = [(-.857, .248), (-.835, .262), (-.79, .276), (-.70, .284), (-.60, .286), (-.545, .283), (-.522, .276), (-.509, .264), (-.504, .247)]
FACE = [(-.5035, .225), (-.503, .200), (-.5025, .172), (-.504, .160), (-.510, .1545)]
LOWS = [(-.512, .1535), (-.505, .1515), (-.5015, .145), (-.499, .115), (-.494, .060), (-.487, .005), (-.480, -.030), (-.484, -.052), (-.500, -.064), (-.560, -.072), (-.680, -.080), (-.780, -.090)]
HX = (-.545, -.195)                                                                          # where the hood stands: no soft top there
def endz(x): return -.034*smooth(.660, .704, abs(x))**1.6                                    # the ends turn away towards the doors
S = Fr.look((0, .0660, -.4700), (0, np.sin(rad(17)), np.cos(rad(17))))                       # the big carbon frame in the middle
VENTS = [(-.636, .2050), (.632, .2050)]; VW, VH = .096, .066
def dash(c):
    add = c.add; n0 = len(c.L)
    xs = np.unique(np.round(np.r_[-.706, -.700, -.690, -.675, -.655, [v[0]+d for v in VENTS for d in (-VW/2, VW/2)], HX, -.150, -.05, .05, .150, .30, .45, .56, .655, .675, .690, .700, .706], 4))
    R = np.array(TOPS+FACE); ys = R[:, 1]
    R = np.r_[R[:9], [(-.5038, .238)], [(-.503, .172)], R[12:]]                             # rows at the vents' upper and lower edge
    P = np.array([sect(np.c_[R[:, 0]+endz(x)*smooth(-.80, -.60, R[:, 0]), R[:, 1]-.012*smooth(.68, .706, abs(x))*(R[:, 1] > .25)], x) for x in xs]); P = np.swapaxes(P, 0, 1); holes = [inside(x=HX)]+[inside(x=(v[0]-VW/2, v[0]+VW/2), y=(.1719, .2381), z=(-.53, -.49)) for v in VENTS]
    g = facing(skin(P, holes), (0, .5, 1)); add('Leather', g, tone(g[0], TOP, .08, .14), crease=46); n1 = len(c.L)
    for x, y in VENTS:
        f = Fr.look((x, y, -.5030+endz(x)*.5), (0, .02, 1)); vent(c, f, VW, VH, 5, .030, wheel=(0, -.0415)); add('Hard', loft([ring3(rect(VW, VH, .005, 2), .0002), ring3(rect(VW+.002, VH+.002, .006, 2), .0030), ring3(rect(VW+.008, VH+.008, .008, 2), .0030), ring3(rect(VW+.011, VH+.011, .009, 2), -.002)]), LOW, f, 50)
        for s, n in ((-1, 'zero'), (1, 'open')): add('Detail', quad(.0100, .0066, c.sheet.uv[n]), fr=f.at(s*.034, -.0415, .0040), keep=True)
        add('Hard', plate(rect(.094, .0135, .003, 2), .004, .001, [(rect(.028, .0085, .002, 1), .006, .0006)]), (25, 26, 28), f.at(0, -.0415, .0036))
        g = plate(rect(.104, .080, .012, 2), .006, .0025); add('Hard', plate(poly([(-.045, -.055), (.045, -.055), (.045, .055), (-.045, .055)], .008, 2), .004, .0015), (26, 26, 28), Fr.look((x, .2905, -.622), (0, 1, .02), (0, 0, -1)))      # the loudspeaker's grille on the pod
    # the lower half in saddle leather; behind the wheel a black pocket under the column
    XL = np.unique(np.round(np.r_[-.700, -.690, -.670, -.60, -.50, -.455, -.37, -.285, -.24, -.19, -.150, .150, .165, .28, .42, .555, .60, .670, .690, .700], 4)); L = np.array(LOWS)
    def low(x):
        q = L.copy(); q[:, 0] += endz(x)*.8; k = smooth(.24, .150, abs(x)); q[1:8, 0] += .030*k*np.linspace(.15, 1, 7); q[8:, 0] += .030*k; d = smooth(-.18, -.26, x)*smooth(-.62, -.56, x); q[5:9, 0] -= .016*d; return q
    P = np.swapaxes(np.array([sect(low(x), x) for x in XL]), 0, 1); g = facing(skin(P, [inside(x=(-.150, .150))]), (0, 0, 1)); y = g[0][:, 1]; col = np.where((y < -.055)[:, None], A(20, 20, 22), tone(g[0], BRN, .07, .12, 4)); add('Leather', g, col, crease=46); lo = Lay(c, len(c.L)-1)
    f = Fr.look((CX, .010, -.4835), (0, -.13, 1)); o = poly([(-.070, -.030), (.070, -.030), (.088, .022), (-.088, .022)], .020, 3); lay(c, 'Leather', o, f, .0044, .008, .0030, BRN2, holes=[(inset(o, .010), .004, .002)]); add('Hard', recess(inset(o, .0102), .030, .008), LOW, f.at(0, 0, .003))
    # glove box: a dark joint all round, the lock's black square at its inner upper corner
    J = [(.190, .1470), (.560, .1470), (.552, -.0240), (.255, -.0240), (.205, .0350), (.190, .1470)]; P, N = lo([(x, y, 0) for x, y in J], (0, 0, -1), .045); add('Hard', tube(P+N*.0002, .0016, 4, (0, 0, 1), caps=False), (16, 12, 9))
    f = Fr.look((.226, .118, -.4965), (0, .05, 1)); lay(c, 'Hard', rect(.056, .054, .004, 2), f, .0050, .008, .0020, (28, 28, 30)); add('Hard', lathe([(.0072, .0052), (.0098, .0078), (.0118, .0074), (.0124, .0050)], 16), (20, 20, 22), f); add('Hard', disc(circle(.0074, 12), .0086), (12, 12, 13), f); add('Detail', bar(.0014, .0070, .0006, faces='F'), fr=f.at(0, 0, .0125), sw='graphite')
    # orange thread along the soft edge, round the airbag's lid
    s = Lay(c, n0, n1); dn = (0, -1, -.15)
    for a, b in ((-.700, -.560), (-.175, -.112), (.112, .700)): P, N = s([(a, 0, -.5360), (b, 0, -.5360)], dn, .03); ribbon(c, 'Detail', P+N*0, N, 'seam', .0085, .0036, .025) if len(P) > 1 else None
    P, N = s([(.225, 0, -.555), (.225, 0, -.640), (.255, 0, -.668), (.520, 0, -.668), (.548, 0, -.640), (.548, 0, -.555)], dn, .02); ribbon(c, 'Detail', P, N, 'seam', .0085, .0036, .02)
    for x in (-.585, .582): P, N = s([(x, .10, -.80), (x, .10, -.545)], (0, -1, 0), .05); ribbon(c, 'Detail', P, N, 'seam', .0075, .0036, .025)
    # the black board above the feet
    add('Hard', facing(grid(np.array([[[x, y, z] for x in (-.70, -.35, 0, .35, .70)] for y, z in ((-.090, -.778), (-.110, -.870))])), (0, -1, 0)), LOW)
    # the round-ended dash sides seen when a door is open: a round vent and a flat cover
    for sd in (-1, 1):
        g = facing(grid(np.array([[[sd*.7065, y, z] for z in np.linspace(z0, z1, 3)] for y, z0, z1 in ((.250, -.84, -.560), (.215, -.86, -.5365), (.155, -.87, -.5365), (.05, -.87, -.523), (-.045, -.87, -.512), (-.088, -.84, -.560))])), (sd, 0, 0)); add('Hard', g, SOFT)
        f = Fr.look((sd*.7065, .085, -.600), (sd, 0, 0)); add('Hard', lathe([(0, .0006), (.012, .0006), (.0125, .0036), (.0230, .0040), (.0250, -.001)], 18), (22, 22, 24), f)
def grab(c):
    """The big handle across the passenger's side: two feet growing out of the dash, a carbon strip in the bar."""
    x = np.array([.186, .194, .212, .236, .262, .30, .38, .47, .53, .556, .580, .598, .606]); z = np.array([-.510, -.494, -.476, -.462, -.452, -.448, -.447, -.448, -.452, -.462, -.476, -.494, -.510]); h = np.interp(x, [.186, .25, .30, .53, .606], [.030, .0235, .0205, .0205, .030]); y = np.interp(x, [.186, .30, .50, .606], [.2140, .2020, .2010, .2110]); G = []; e = np.linspace(0, 2*pi, 14, endpoint=False)
    for a, zz, hh, yy in zip(x, z, h, y): t = .0150+.010*smooth(.30, .19, a)+.010*smooth(.50, .60, a); q = lambda v, k: np.sign(v)*np.abs(v)**k; G.append(np.stack([np.full(14, a), yy+q(np.sin(e), .6)*hh, zz+q(np.cos(e), .7)*t], 1))
    g = grid(np.array(G), cv=True); n = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]); m = g[0][g[1]].mean(1)-A(.39, .203, -.447); g = g if (n*m*[0, 1, 1]).sum() > 0 else flip(g); c.add('Leather', g, TOP, crease=60)
    f = Fr.look((.398, .2055, -.4320), (0, .30, 1)); o = rect(.250, .0165, .008, 4); lay(c, 'Detail', inset(o, -.0022), f, .0010, .005, .0010, sw='satin'); lay(c, 'Gloss', o, f, .0050, .004, .0014, (255, 255, 255), seg=1)
