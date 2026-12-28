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
PQ = A(.042, .060); E.REP.update(plain=.030); _tiled = E.tiled                                # the diamonds repeat every 42 x 60 mm
CARB = (46, 47, 50)
def tiled(c, look, st):
    if look != 'quilt': return _tiled(c, look, st)
    u, S = c.sheet.uv[look], A(*c.sheet.size_m[look]); st = st-np.floor(st.min(1)/PQ)[:, None]*PQ; return A(u[0], u[1])+np.clip(st/S, .002, .998)*A(u[2]-u[0], u[3]-u[1])
E.tiled = tiled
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
        for v in ((0, 10, 20, 30, 40, 60, 80, 100, 120, 140, 160, 180, 200, 220, 240, 260, 280) if s < 0 else range(9)): t = np.radians(a(v)); r = R-(9.3-1.3*(v == 180) if s < 0 else 9.0); p.text(x+np.sin(t)*r, Y-np.cos(t)*r, str(v), (2.8 if v < 40 else 3.25) if s < 0 else 5.4, WHITE_, 'din')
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
def headunit(p):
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
    s.put('dials', 313, 126, dials, 1.95); s.put('unit', 225, 78, headunit, 2.1); s.put('row9', 213.4, 18, row9, 2.1); s.put('clima', 200, 58, clima, 2.2); s.put('lock3', 78, 36, lock3, 2.6); s.put('padL', 52, 42, padpic('L'), 2.4); s.put('padR', 52, 42, padpic('R'), 2.4); s.put('lever', 80, 128, lever_, 1.9)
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
    f = Fr.look((.226, .118, -.4965), (0, .05, 1)); lay(c, 'Hard', rect(.056, .054, .004, 2), f, .0085, .008, .0020, (28, 28, 30)); add('Hard', lathe([(.0072, .0052), (.0098, .0078), (.0118, .0074), (.0124, .0050)], 16), (20, 20, 22), f.at(0, 0, .0035)); add('Hard', disc(circle(.0074, 12), .0121), (12, 12, 13), f); add('Detail', bar(.0014, .0070, .0006, faces='F'), fr=f.at(0, 0, .0160), sw='graphite')
    # orange thread along the soft edge, round the airbag's lid
    s = Lay(c, n0, n1); dn = (0, -1, -.15)
    for a, b in ((-.668, -.560), (-.175, -.112), (.112, .668)): P, N = s([(a, .2, -.5360), (b, .2, -.5360)], dn, .03); ribbon(c, 'Detail', P+N*0, N, 'seam', .0085, .0050, .025) if len(P) > 1 else None
    P, N = s([(.225, .2, -.555), (.225, .2, -.640), (.255, .2, -.668), (.520, .2, -.668), (.548, .2, -.640), (.548, .2, -.555)], dn, .02); ribbon(c, 'Detail', P, N, 'seam', .0085, .0050, .02)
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
    f = Fr.look((.398, .2055, -.4320), (0, .30, 1)); o = rect(.250, .0165, .008, 4); lay(c, 'Detail', inset(o, -.0022), f, .0044, .005, .0010, sw='satin'); lay(c, 'Gloss', o, f, .0084, .004, .0014, CARB, seg=1)

# ---------------------------------------------------------------- 2. the arched hood with its two deep tubes
D = Fr.look((CX, .2100, -.6050), (0, np.sin(rad(13)), np.cos(rad(13)))); DW, DH = .313, .126
def hood(c):
    add = c.add; m = A(0, -.005); N = 40
    F0 = rays(poly([(-.171, -.068), (.171, -.068), (.176, .040), (.160, .092), (.118, .1360), (.070, .1500), (-.070, .1500), (-.118, .1360), (-.160, .092), (-.176, .040)], [.020, .020, .05, .05, .06, .10, .10, .06, .05, .05], 5), N, m)
    B0 = rays(poly([(-.153, -.060), (.153, -.060), (.1545, .030), (.120, .0595), (-.120, .0595), (-.1545, .030)], [.02, .02, .04, .05, .05, .04], 4), N, m)
    zf = lambda o: -.5360+.018*smooth(.02, -.07, o[:, 1])                                    # the front edge leans back towards the top
    ring = lambda o, z: np.c_[CX+o[:, 0], .2100+o[:, 1], np.broadcast_to(z, len(o))]
    bk = D(np.c_[B0, np.full(N, .0010)]); fr = ring(inset(F0, .0060), zf(F0)); mid = fr*.5+bk*.5; mid[:, 1] += .004*(F0[:, 1] > 0)
    top = F0[:, 1] > .035; up = smooth(.0, .06, F0[:, 1]); wide = lambda k: np.c_[F0[:, 0]*(1+.10*k), F0[:, 1]]
    out = [ring(F0, zf(F0)-.009), ring(F0+np.c_[0*up, -.004*up], zf(F0)-.070), ring(wide(.35)+np.c_[0*up, -.022*up], -.680), ring(wide(.8)+np.c_[0*up, -.052*up], -.765), ring(wide(1.)+np.c_[0*up, -.082*up], -.812)]
    lip = [fr, ring(inset(F0, .0030), zf(F0)+.0035), ring(inset(F0, .0008), zf(F0)+.0015)]
    g = loft(np.array([bk, mid]+lip+out)); nh = len(c.L); add('Leather', facing_in(g, CX), tone(g[0], TOP, .07, .10, 8), crease=60)
    for s in (-1, 1):                                                                        # the dash turns in towards the hood on both sides, so that no gap opens between them
        X0 = HX[0] if s < 0 else HX[1]; w = lambda y: np.interp(y-.21, [-.068, .040, .092], [.171, .176, .160])-.0045; G = [[[X0+s*.0004, y, z], [X0, y-dy, z-dz], [CX+s*w(y), y-dy, z-dz]] for z, y in TOPS+FACE+[(-.512, .1440)] for dy, dz in [((.010, .004) if z < -.545 else (.004, .030))]]
        for a, b in ((0, 1), (1, 2)): g = facing(grid(np.array([[q[a], q[b]] for q in G])), (-s, 0, 0) if a == 0 else (0, .5, 1)); add('Leather', g, SOFT, crease=50)
    # two seams that run over the hood from front to back, at its shoulders
    for s in (-1, 1): P = np.array([(CX+s*.100, .3565, -.548), (CX+s*.101, .3530, -.600), (CX+s*.104, .3310, -.690), (CX+s*.108, .298, -.775)]); lay_ = Lay(c, nh, nh+1); Q, n = lay_([p*[1, 0, 1]+A(0, .25, 0) for p in P], (0, -1, 0), .03); ribbon(c, 'Detail', Q, n, 'seam', .0070, .0036, .03) if len(Q) > 1 else None
    add('Dials', plate(rect(DW, DH, .010, 2), .003, 0, uvbox=(-DW/2, -DH/2, DW/2, DH/2, *c.sheet.uv['dials'])), fr=D, keep=True)
    for s in (-1, 1):                                                                        # the wide satin rings, their black tubes going back to the face
        T = D.at(s*.0940, 0, 0); add('Detail', lathe([(.0535, .0290), (.0550, .0322), (.0580, .0334), (.0612, .0318), (.0630, .0280), (.0632, .020)], 40), fr=T, sw='chrome', crease=60); add('Hard', flip(lathe([(.0535, .0290), (.0530, .0200), (.0560, .0038)], 28)) if False else lathe([(.0560, .0036), (.0530, .0200), (.0535, .0290)], 28), (13, 13, 15), T); add('Hard', lathe([(.0632, .0200), (.0640, .002)], 28), LOW, T)
    needles = {}
    for k, s, dx, dy, L, z in (('speed', -1, .0175, -.0075, .0345, .0100), ('rpm', 1, -.0175, -.0075, .0345, .0100), ('fuel', -1, .0371, -.0261, .0118, .0060)):
        x, y = s*.0940+dx, dy
        if s > 0: x = .0940-.0175
        rest = -180; needles[k] = (x, y, L, rest, 0); w = .0011 if L > .02 else .0008; a = rad(rest); R = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1]])      # (0 degrees = straight up, clockwise)
        V = A((-w*1.5, -L*.26, z), (w*1.5, -L*.26, z), (w*.55, L, z), (-w*.55, L, z), (0, -L*.26, z+w), (0, L, z+w*.6)); g = (V, np.array([(0, 1, 4), (1, 2, 5), (1, 5, 4), (2, 3, 5), (3, 0, 4), (3, 4, 5)])); add('Needle_'+k, (g[0]@R+[x, y, 0], g[1]), fr=D, sw='needlered', keep=True)
        q = .0062 if L > .02 else .0026; add('Hard', shift(lathe([(0, z+.0040), (q*.84, z+.0038), (q, z+.0028), (q, 0)], 16), x, y, 0), (17, 17, 19), D, keep=True)
    c.info.update(dial=D, needles=needles, scales=dict(speed=('kmh', '0:-180,40:-130,280:90'), rpm=('redline', '0:-180,8000:90'), fuel=('share', '0:-180,1:0')))
    c.look('g63Clock', bg=(13, 14, 26), fg=(232, 234, 238), dim=(60, 62, 76), acc=(232, 234, 238)); c.screen('seg', 'g63Clock', *on_pic(D, DW, DH, 164, 93.5, 180, 100.5), glass=False)
    c.lamps(D, DW*1, DH*1, left=(126, 38, 6), right=(187, 38, 6), high=(70, 61, 5.5), low=(70, 80, 5.5), hand=(66, 70.5, 5.5), brake=(86, 60, 5.5), abs=(223, 62, 5.5), tc=(247, 62, 5.5), tcoff=(247, 71, 5), engine=(222, 80, 5.5), airbag=(219, 71, 5.5), belt=(233, 57, 5.5), battery=(90, 70.5, 5.5), oil=(156.5, 64, 7), fuel=(79, 87, 4.6))
def facing_in(g, x0):
    """A closed tube round x0 whose outer end must look outwards: decided at its topmost outer faces."""
    V, F = g[0], g[1]; n = np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]); m = V[F].mean(1); k = (m[:, 1] > np.percentile(m[:, 1], 85)) & (m[:, 2] < -.57); return g if n[k][:, 1].sum() > 0 else flip(g)
def column(c, W):
    add = c.add; o = lambda k, dy, z: ring3(rect(.112*k, .100*k, .030*k, 3)+[0, dy], z); add('Hard', loft([o(.96, -.014, -.200), o(1, -.014, -.0960), o(.955, -.014, -.0957), o(.955, -.014, -.0933), o(1, -.014, -.0930), o(1, -.014, -.066), o(.93, -.014, -.060)], cap1=True), SOFT, W, 45)
    a, b = A(-.050, -.036, -.080), A(-.148, -.052, -.068); d = unit(b-a); L = np.linalg.norm(b-a); f = Fr.look(W(a), W.x*d[0]+W.y*d[1]+W.z*d[2], W.y); e = np.linspace(0, 2*pi, 14, endpoint=False); sq = lambda v, k: np.sign(v)*np.abs(v)**k
    sec = lambda x, kx, ky: f(np.c_[sq(np.cos(e), .8)*kx, sq(np.sin(e), .7)*ky, np.full(14, x)]); add('StalkTurn', loft([sec(*q) for q in ((0, .0070, .0070), (.030, .0072, .0074), (.034, .0092, .0096), (L-.024, .0096, .0102), (L-.0235, .0088, .0094), (L-.0205, .0088, .0094), (L-.020, .0098, .0104), (L-.002, .0092, .0098), (L, .0070, .0076))], cap1=True), (24, 24, 26), None, 45); add('Hard', lathe([(.0095, .0050), (.0130, .0042), (.0140, -.003)], 14), LOW, f)
    c.info.setdefault('moves', {})['StalkTurn'] = dict(part='StalkTurn', at=W(a).round(4).tolist(), axis=W.z.round(4).tolist())
    f = Fr.look((-.2030, .0950, -.4870), (-.10, .12, 1)); add('Leather', lathe([(.0305, .0010), (.0340, .0040), (.0400, .0030), (.0470, -.012)], 24), BRN2, f, 60); add('Detail', lathe([(.0200, .0060), (.0218, .0100), (.0262, .0112), (.0298, .0086), (.0306, .0010)], 28), fr=f, sw='satin'); add('Hard', lathe([(0, .0040), (.0200, .0040), (.0202, .0064)], 20), LOW, f)
    add('Detail', lathe([(0, .0150), (.0095, .0150), (.0105, .0138), (.0110, .0040)], 16), fr=f, sw='chrome'); q = f.turn('z', -24); add('Detail', rbox(.0060, .0220, .0140, .002), fr=q.at(0, 0, .0210), sw='satin'); add('Hard', rbox(.0130, .0300, .0200, .004), (17, 17, 19), q.at(0, 0, .0370))
    # light switch: a round face with a chrome ring, an upright silver grip
    f = Fr.look((-.6300, .1010, -.4960), (.05, -.05, 1)); add('Detail', on(c, 'lights', disc(circle(.0218, 28), .0052), (-.022, -.022, .022, .022)), fr=f, keep=True); add('Detail', lathe([(.0216, .0050), (.0222, .0074), (.0238, .0080), (.0254, .0064), (.0258, -.002)], 30), fr=f, sw='chrome'); add('Hard', lathe([(0, .0170), (.0092, .0170), (.0108, .0156), (.0114, .0050)], 20), (30, 30, 32), f); add('Detail', rbox(.0072, .0270, .0110, .0026), fr=f.at(0, 0, .0205), sw='satin'); add('Hard', bar(.0014, .0110, .0004, faces='F'), (30, 30, 32), f.at(0, .0070, .0264))

# ---------------------------------------------------------------- 3. the middle: carbon frame, two vents, the three keys, head unit, nine silver keys; the screen on top; the climate panel
SO = poly([(-.1545, .1330), (.1545, .1330), (.1560, .055), (.1180, -.1330), (-.1180, -.1330), (-.1560, .055)], [.044, .044, .12, .040, .040, .12], 6)
SC = Fr.look((0, .2560, -.4900), (0, .10, 1))
def middle(c):
    add = c.add; i0 = inset(SO, .0215)
    add('Gloss', plate(SO, .030, .0110, [(inset(SO, .0195), .006, .0030)], seg=3), CARB, S.at(0, 0, .0110), 60)
    add('Detail', loft([ring3(inset(SO, .0190), .0076), ring3(inset(SO, .0203), .0104), ring3(inset(SO, .0222), .0104), ring3(inset(SO, .0236), .0060)]), fr=S, sw='chrome', crease=60)
    vx, vy, vw, vh = .0885, .0620, .0760, .0640; P = S.at(0, 0, .0040)
    add('Hard', plate(inset(SO, .0230), .006, 0, [(rect(vw, vh, .004, 2, s*vx, vy), .010, .0012) for s in (-1, 1)]), (27, 28, 30), P)
    for s in (-1, 1):
        f = P.at(s*vx, vy, 0); vent(c, f, vw, vh, 5, .030, r=.004, wheel=(s*.012, -.0435)); add('Hard', plate(rect(.092, .0120, .002, 1), .003, .0008), (31, 32, 34), P.at(s*.0860, .0185, .0038))
        q = P.at(s*.0905, .0185, .0010); add('Hard', lathe_x(.0085, .030, 14), (22, 22, 24), q); add('Detail', bar(.0016, .0056, .001, faces='F'), fr=q.at(.009, 0, .0092), sw='white')
        for k, n in ((-1, 'zero'), (1, 'open')): add('Detail', quad(.0090, .0060, c.sheet.uv[n]), fr=P.at(s*.0860+k*.0330, .0185, .0078), keep=True)
    picture_keys(c, 'lock3', P.at(0, .0690, .0042), .0780, .0360, [(.6+i*26, .6, 24.8, 34.8) for i in range(3)], .0068)
    for y in (.0950, .0425): add('Hard', plate(rect(.0740, .0036, .0017, 2), .002, .0006), (7, 7, 8), P.at(0, y, .0037))
    for x in (-.026, 0, .026): add('Detail', bar(.0110, .0018, .0004, faces='F'), fr=P.at(x, .0425, .0074), sw='amber')
    U = P.at(0, -.0305, .0042); keys = [(2+i*25.4, 5+j*17.6, 23.6, 13.4) for j in range(4) for i in range(2)]+[(183+(i % 3)*14, 5+(i//3)*17.6, 12.6, 13.4) for i in range(12)]+[(54, 5, 26, 9.6), (157, 5, 23, 9.6)]; add('Detail', plate(rect(.225, .078, .002, 1), .004, .0008, uvbox=(-.1125, -.039, .1125, .039, *c.sheet.uv['unit'])), fr=U, keep=True); picture_keys(c, 'unit', U.at(0, 0, .0002), .225, .078, keys, .0036, False)
    K = U.at(.0045, -.0095, .0004); lay(c, 'Detail', poly([(-.0480, -.0125), (.0480, -.0125), (.0500, 0), (.0480, .0125), (-.0480, .0125), (-.0500, 0)], .003, 2), K, .0040, .004, .0010, sw='satin'); [lay(c, 'Hard', rect(.0270, .0190, .002, 1, s*.0330, 0), K, .0080, .004, .0010, (20, 20, 22)) for s in (-1, 1)]
    for s in (-1, 1): [add('Detail', (np.array([(0, .0036, 0), (0, -.0036, 0), (s*.0046, 0, 0)]), np.array([(0, 1, 2)] if s > 0 else [(0, 2, 1)])), fr=K.at(s*.0300+s*i*.0042, 0, .0118), sw='white') for i in range(2)]
    add('Detail', lathe([(.0135, .0150), (.0168, .0148), (.0186, .0128), (.0190, .0040)], 28), fr=K, sw='satin'); add('Hard', lathe([(0, .0142), (.0120, .0142), (.0136, .0150)], 24), (24, 24, 26), K); c.look('g63On', bg=(20, 20, 22), fg=WHITE_, dim=(90, 90, 92), acc=WHITE_)
    R9 = P.at(0, -.0875, .0040); picture_keys(c, 'row9', R9, .2060, .0174, [(.8+i*23.7, .8, 22.6, 16.4) for i in range(9)], .0060, scale=(213.4, 18))
    # the screen that stands free on top
    f = SC; o = rect(.2030, .1300, .010, 4); add('Detail', loft([ring3(inset(o, .010), -.026), ring3(inset(o, .002), -.020), ring3(o, -.014), ring3(o, -.0020), ring3(inset(o, .0016), 0), ring3(inset(o, .0034), 0)], cap0=True), fr=f, sw='satin', crease=50); add('Detail', plate(inset(o, .0034), .004, .0012), fr=f.at(0, 0, .0010), sw='gloss')
    c.look('g63Nav', font='Arimo', bg=(18, 20, 26), fg=(238, 238, 240), dim=(168, 170, 178), acc=(232, 150, 56), item=(232, 232, 236), sel=(70, 84, 112), home='wide', park='plan', top='topS', strip='bottom', listAl='l', radio='FM'); c.screen('screen', 'g63Nav', f.at(0, .0060, .0046), .1600, .0960); add('Hard', rbox(.090, .040, .040, .006), LOW, f.at(0, -.054, -.030))
def picture_keys(c, name, f, w, h, keys, lift, back=True, scale=None):
    """A picture as a plate with its keys cut out of it and standing forward."""
    u0, v0, u1, v1 = c.sheet.uv[name]; mw, mh = scale or (w*1000, h*1000); kx, ky = w/mw, h/mh
    if back: c.add('Hard', plate(rect(w+.002, h+.002, .002, 1), .004, .0008), (10, 10, 11), f.at(0, 0, 0))
    for x, y, a, b in keys: q = (u0+x/mw*(u1-u0), v1-(y+b)/mh*(v1-v0), u0+(x+a)/mw*(u1-u0), v1-y/mh*(v1-v0)); c.add('Detail', shift(key(a*kx, b*ky, .0040, .0009, q), (x+a/2)*kx-w/2, h/2-(y+b/2)*ky, lift), fr=f, keep=True)

# ---------------------------------------------------------------- 4. from the climate panel over the carbon plate to the arm rest
AP = [(-.458, -.030), (-.437, -.066), (-.385, -.158), (-.372, -.1770), (-.350, -.1862), (-.315, -.1865), (-.240, -.1865), (-.120, -.1865)]; AW = [.110, .1105, .1060, .1035, .1000, .0970, .0950, .0940]
CK = Fr.look((0, -.1110, -.4108), (0, .492, .871)); CL = Fr.look((0, -.1865, -.2450), (0, 1, 0), (0, 0, -1))
def console(c):
    add = c.add; G = []
    for (z, y), w in zip(AP, AW): n = 1 if y > -.17 else 0; G.append([[-w, y-.0085, z], [-w, y-.006, z], [-w+.004, y-.001, z], [-w+.012, y, z], [0, y, z], [w-.012, y, z], [w-.004, y-.001, z], [w, y-.006, z], [w, y-.0085, z]])
    add('Gloss', facing(grid(np.array(G)), (0, 1, .3)), CARB, crease=50)
    o = rect(.200, .058, .010, 4); add('Detail', plate(o, .006, .0016, uvbox=(-.100, -.029, .100, .029, *c.sheet.uv['clima'])), fr=CK.at(0, 0, .0048), keep=True)
    picture_keys(c, 'clima', CK.at(0, 0, .0048), .200, .058, [(53+i*24, y, 22, 13) for i in range(4) for y in (6, 39)], .0036, False)
    for s in (-1, 1): q = CK.at(s*.074, 0, .0050); add('Detail', lathe([(.0252, .0036), (.0258, .0066), (.0270, .0072), (.0284, .0058), (.0290, -.004)], 32), fr=q, sw='chrome'); add('Detail', on(c, 'clima', shift(lathe([(0, .0120), (.0130, .0120), (.0143, .0108), (.0148, .0004)], 24), s*.074, 0, .0050), (-.100, -.029, .100, .029)), fr=CK, keep=True)
    # the ash lid, the silver plate with the lever
    f = Fr.look((0, -.1865, -.3300), (0, 1, 0), (0, 0, -1)); lay(c, 'Gloss', rect(.128, .034, .006, 3), f, .0046, .005, .0020, CARB); add('Detail', plate(rect(.0830, .1310, .008, 3), .006, .0016), fr=CL.at(0, 0, .0044), sw='chrome'); add('Detail', plate(rect(.080, .128, .007, 3), .004, .0012, uvbox=(-.040, -.064, .040, .064, *c.sheet.uv['lever'])), fr=CL.at(0, 0, .0084), keep=True)
    picture_keys(c, 'lever', CL.at(0, 0, .0084), .080, .128, [(3+i*18.8, 94, 17.4, 31) for i in range(4)]+[(26, 63, 48, 24)], .0040, False)
    L = CL.at(.010, .031, .0060); p = 'GearLever'; sil, lea = (176, 177, 180), (34, 34, 36); T = L.at(0, -.004, .039).turn('x', -14); e = lambda w, l, z, dy=0, r=.013: ring3(rect(w*1.18, l*1.10, r*1.15, 4)+[0, dy], z)
    add(p, loft([ring3(circle(.0190, 20), 0), ring3(circle(.0150, 20), .008), ring3(circle(.0140, 20), .030), ring3(circle(.0165, 20)+[0, -.002], .040)]), sil, L, 60)
    add(p, loft([e(.026, .036, -.006), e(.044, .068, -.002), e(.0500, .0760, .0040), e(.0510, .0775, .0090), e(.0500, .0760, .0130)], cap0=True), sil, T, 50); add(p, loft([e(.0485, .0745, .0128), e(.0485, .0745, .0240, .001), e(.0450, .0710, .0330, .002), e(.0370, .0620, .0385, .002, .012), e(.0200, .0420, .0408, .002, .009)], cap1=True), lea, T, 60)
    c.info.setdefault('moves', {})['Lever'] = dict(part=p, at=L([0, 0, 0]).round(4).tolist(), axis=[1, 0, 0])
    # black box behind it: knob, keys and tray in front, then the long stitched arm rest
    top = [(-.142, -.186), (-.138, -.158), (-.128, -.150), (.000, -.112), (.030, -.108)]; W = .0930
    add('Leather', facing(grid(np.array([[[x, y, z] for x in (-W, -W+.004, 0, W-.004, W)] for z, y in top]) - np.array([[[0, .003 if abs(k-2) == 2 else 0, 0] for k in range(5)]]*5)), (0, 1, 0)), SOFT, crease=40)
    f = Fr.look((0, -.1330, -.0710), (0, 1, -.297), (0, 0, -1)); add('Detail', plate(rect(.1640, .0980, .010, 3), .006, .0020), fr=f.at(0, 0, .0038), sw='satin'); add('Hard', plate(rect(.1580, .0920, .008, 3), .004, .0012), (18, 18, 20), f.at(0, 0, .0076)); add('Detail', plate(rect(.110, .056, .006, 3), .004, .0010, uvbox=(-.055, -.028, .055, .028, *c.sheet.uv['ctl'])), fr=f.at(0, .014, .0112), keep=True); picture_keys(c, 'ctl', f.at(0, .014, .0112), .110, .056, [(x, y, 17, 12) for x in (5, 88) for y in (6, 38)], .0036, False)
    pr = [(.0165, .0205), (.0205, .0200), (.0225, .0180), (.0235, .0060), (.0250, .0040), (.0255, 0)]; g = lathe(pr, 36); a = np.arctan2(g[0][:, 1], g[0][:, 0]); r = np.hypot(g[0][:, 0], g[0][:, 1]); k = (r > .0215) & (r < .0238); g[0][k, :2] *= (1-.035*(np.round(a[k]/(2*pi/36)) % 2))[:, None]; q = f.at(0, .014, .0110); add('Detail', g, fr=q, sw='satin', crease=30); add('Hard', lathe([(0, .0192), (.0140, .0192), (.0166, .0204)], 22), (28, 28, 30), q)
    o = rect(.1320, .0220, .004, 2); add('Hard', plate(inset(o, -.002), .003, .0008, [(o, .010, .0008)]), (24, 24, 26), f.at(0, -.0300, .0112))
    y0 = -.030; A_ = Fr.look((0, y0, .1450), (0, 1, 0), (0, 0, -1)); g = rbox(.1800, .3300, .0560, .022, 3); g[0][:, 2] += .010*np.cos(np.clip(g[0][:, 0]/.090, -1, 1)*pi/2)*(g[0][:, 2] > 0); add('Leather', g, tone(A_(g[0]), BLK, .07, .1, 6), A_, 60)
    for s in (-1, 1): P = [(s*.0905, y0-.004, z) for z in (.290, .12, -.004)]; ribbon(c, 'Detail', P, (s, 0, 0), 'seam', .0075, .0036, .04)
    P = [(x, y0-.004, -.0204) for x in (-.066, 0, .066)]; ribbon(c, 'Detail', P, (0, 0, -1), 'seam', .0075, .0036, .04)
    for s in (-1, 1):                                                                        # the black sides, brown below and along the carbon
        zs = (-.142, -.136, .02, .18, .330); yt = (-.186, -.158, -.112, -.062, -.062); G = np.array([[[s*W, a, z], [s*W, min(a-.004, -.205), z]] for a, z in zip(yt, zs)]); add('Leather', facing(grid(G), (s, 0, 0)), SOFT)
        zs = (-.500, -.475, -.452, -.437, -.410, -.385, -.360, -.335, -.250, -.142, .02, .330); yt = np.interp(zs, [-.500, -.452, -.437, -.385, -.360, -.335, -.250, -.142, .330], [-.040, -.040, -.0720, -.1640, -.1888, -.1928, -.1928, -.1928, -.1990]); xt = np.interp(zs, [-.5, -.475, -.45, -.437, -.41, -.385, -.360, -.335, -.25, -.142, .33], [.150, .146, .128, .1068, .1045, .1022, .0975, .0943, .0913, .0898, .0890])      # its upper edge hides under the carbon's
        G = np.array([[[s*x, a, z], [s*(x+.001), a-(a+.47)*.25, z], [s*(x+.003), a-(a+.47)*.6, z], [s*(x+.004), -.47, z]] for x, a, z in zip(xt, yt, zs)]); g = facing(grid(G), (s, 0, 0)); col = np.where((g[0][:, 1] < -.36)[:, None], A(*CARPET), tone(g[0], BRN2, .07, .12, 7)); add('Leather', g, col, crease=50)
        lay(c, 'Detail', rect(.120, .0080, .003, 2), Fr.look((s*W, -.166, -.068), (s, 0, 0)).turn('z', s*-16.5), .0040, .004, .0012, sw='satin')
    add('Leather', facing(grid(np.array([[[x, y, z] for x in (-W, 0, W)] for y, z in ((-.066, .10), (-.0615, .24), (-.0610, .331))])), (0, 1, 0)), LOW)                      # the box is closed under the arm rest
    # the back of it: two vents and a pocket for the people behind
    f = Fr.look((0, -.150, .3300), (0, 0, 1)); add('Leather', plate(rect(.186, .180, .010, 2, 0, 0), .010, .003, [(rect(.066, .040, .004, 2, k*.0365, .044), .008, .001) for k in (-1, 1)]), SOFT, f); [vent(c, f.at(k*.0365, .044, 0), .066, .040, 4, .022, r=.004, vanes=2) for k in (-1, 1)]; lay(c, 'Hard', rect(.150, .070, .010, 3, 0, -.036), f, .0044, .006, .0020, (24, 24, 26)); add('Leather', bar(.186, .24, .004, faces='F'), LOW, f.at(0, -.205, -.0030))
def brake(c):
    """The hand brake lies on the driver's side, its boot towards the back."""
    a, b = A(-.1115, -.205, .000), A(-.1115, -.128, -.268); d = unit(b-a); L = np.linalg.norm(b-a); f = Fr.look(a, d, (0, 1, 0)); e = np.linspace(0, 2*pi, 14, endpoint=False); ring = lambda t, r, k=1.25: f(np.c_[np.cos(e)*r, np.sin(e)*r*k, np.full(14, t*L)])
    c.add('Handbrake', loft([ring(t, r) for t, r in ((.30, .0085), (.40, .0105), (.52, .0110), (.70, .0106), (.88, .0112), (.950, .0106), (.965, .0085))], cap1=True), BLK, None, 60); c.add('Handbrake', loft([ring(t, r, 1) for t, r in ((.960, .0060), (.990, .0060), (1., .0048))], cap1=True), (150, 151, 154), None, 40)
    c.add('Leather', loft(np.array([f(np.c_[np.cos(e)*k*(1+.05*np.sin(3*e+t*40)), np.sin(e)*k*1.3*(1+.05*np.cos(4*e+t*31)), np.full(14, t*L)]) for t, k in ((-.02, .0125), (.06, .0140), (.13, .0128), (.19, .0140), (.25, .0118), (.31, .0124), (.36, .0100), (.40, .0098))])), LOW, None, 70); c.info.setdefault('moves', {})['Handbrake'] = dict(part='Handbrake', at=a.round(4).tolist(), axis=[1, 0, 0], deg=20)
def feet(c):
    """Steel pads with round rubber studs in rows, the foot rest, mats with a brown edge, floor and toe board."""
    def pad(part, x, y, z, up, w, h, nx, ny, arm):
        f = Fr.look((x, y, z), (0, np.sin(rad(up)), np.cos(rad(up)))); bend = lambda u, v: -(v/h)**2*.010; c.add(part, plate(poly([(-w/2, -h/2), (w/2, -h/2), (w*.48, h/2), (-w*.48, h/2)], .010, 3), .006, .0018, ys=(-h/4, 0, h/4), bend=bend), (176, 178, 182), f, 50)
        for j in range(ny):
            for i in range(nx+j % 2): u, v = (i-(nx-1+j % 2)/2)/(nx+.45)*w, ((j+.5)/ny-.5)*h*.92; c.add(part, lathe([(0, .0040), (.0045, .0038), (.0058, -.001)], 7), (20, 20, 22), f.at(u, v, bend(0, v)))
        if arm: b = f([0, 0, -.008]); q = A(*arm); c.add(part, tube([b, (b+q)/2+A(0, 0, -.020), q], np.array([[.005, .010]]*3), 6, (0, 0, 1)), (32, 32, 34))
    pad('Pedal_Brake', -.405, -.345, -.715, 24, .104, .062, 5, 3, (-.405, -.12, -.850)); pad('Pedal_Gas', -.255, -.355, -.745, 26, .042, .140, 2, 8, (-.255, -.15, -.850))
    f = Fr.look((-.585, -.392, -.765), (0, .62, .78)); lay(c, 'Hard', rect(.085, .180, .010, 3), f, .0060, .010, .0030, (24, 24, 26)); [c.add('Hard', bar(.066, .008, .004, faces='FUD'), (17, 17, 18), f.at(0, y, .0100)) for y in np.linspace(-.07, .07, 6)]
    FL = [(-.905, -.060), (-.880, -.140), (-.872, -.260), (-.850, -.340), (-.790, -.405), (-.700, -.462), (-.660, -.470), (-.20, -.470), (.30, -.470), (.540, -.470), (.552, -.462), (.560, -.200)]
    for s in (-1, 1):
        g = facing(grid(np.array([[[s*x, y, z] for x in (0, .098, .30, .50, .690, .716)] for z, y in FL])), (0, 1, .2)); c.add('Carpet', g, tone(g[0], CARPET, .25, .08, 9))
        c.add('Hard', facing(grid(np.array([[[s*x, y, z] for x, y in ((.700, -.462), (.716, -.452), (.764, -.452), (.770, -.480))] for z in (-.80, -.3, .10, .20, .55)])), (0, 1, 0)), LOW)
        c.add('Carpet', facing(grid(np.array([[[s*(.704 if y < -.247 else .731), y, z] for z in (-.900, -.840, -.790 if y < -.36 else -.760)] for y in (-.470, -.360, -.250, -.244, .06)])), (-s, 0, .2)), CARPET)
        for z0, z1 in ((-.640, -.220), (.230, .500)):
            f = Fr.look((s*.395, -.470, (z0+z1)/2), (0, 1, 0), (0, 0, -1)); o = rect(.500, z1-z0, .05, 3); g = plate(o, .010, .004); c.add('Carpet', g, tone(g[0], (20, 20, 22), .3, .07, 5), f.at(0, 0, .0090)); q = f(np.c_[inset(o, .006), np.full(len(o), .0098)]); c.add('Leather', tube(q, .0032, 4, (0, 1, 0), closed=True), BRN2)

# ---------------------------------------------------------------- 5. the wheel: flat below, smooth above and below, holed leather at the sides, silver keys at 9 and 3, two silver legs
TILT = 24; WH = Fr.look((CX, .1650, -.3950), (0, np.sin(rad(TILT)), np.cos(rad(TILT)))); RW, GW, RY = .1925, .0168, -.0130       # the rim's middle lies RY below the airbag's
px = lambda *P: np.array([((x-565)*.000538, (400-y)*.000538) for x, y in P])
def wheel(c):
    add = lambda g, col, fr=WH, cr=46, **k: c.add('Wheel', g, col, fr, cr, **k); R = RW-GW; edges = (46, 134, 222, 318)
    a = np.unique(np.round(np.r_[np.linspace(0, 360, 61), [e+d for e in edges for d in (-.6, .6)]], 2)); q = rad(a); s_ = np.sin(q); r = np.where(s_ < 0, 1/((1/R)**14+(np.maximum(-s_, 1e-6)/.1605)**14)**(1/14), R); t = np.linspace(-pi, pi, 13); Q, U = np.meshgrid(q, t, indexing='ij'); side = np.exp(-((((a+90) % 180)-90)/34)**2); k = (GW*(.94+.09*side))[:, None]
    rr = r[:, None]+k*np.cos(U)*.93; P = np.stack([rr*np.cos(Q), rr*np.sin(Q)+RY, k*np.sin(U)*1.05], -1); P[-1] = P[0]; P[:, -1] = P[:, 0]; mid = (a[1:]+a[:-1])/2
    row = np.where(np.any([np.abs(mid-e) < .7 for e in edges], 0), 's', np.where((mid < 46) | (mid > 318) | ((mid > 134) & (mid < 222)), 'p', 'l')); E.quilt(c, P, np.repeat(row[:, None], 12, 1), dict(p=('Wheel', (50, 50, 52)), l=('Wheel', (38, 38, 40)), s=('Wheel', (10, 10, 11))), WH, 62)
    for i in range(0, 72):                                                                   # the sewing inside the rim
        b = rad(5*i+2.5); sb = np.sin(b); rb = 1/((1/R)**14+(max(-sb, 1e-6)/.1605)**14)**(1/14) if sb < 0 else R; o = WH([(rb-GW*.945)*np.cos(b), (rb-GW*.945)*np.sin(b)+RY, .0005]); z = -(np.cos(b)*WH.x+np.sin(b)*WH.y); add(bar(.0070, .0013, .0008, faces='F'), (70, 70, 74), Fr(o, WH.z, np.cross(z, WH.z)).at(0, 0, .0012).turn('z', 55 if i % 2 else 125))
    # the airbag lid
    o = px((470, 303), (662, 303), (722, 338), (737, 418), (722, 484), (690, 541), (600, 556), (532, 556), (440, 541), (408, 484), (393, 418), (408, 338)); o[:, 0] -= o[:, 0].mean(); o = poly(o, [.012, .012, .02, .03, .03, .02, .03, .03, .02, .03, .03, .02], 3); dome = lambda x, y: -.0040-.0150*(x/.095)**2-.0110*((y+.015)/.075)**2
    add(plate(o, .030, .0075, seg=3, xs=(-.06, -.03, 0, .03, .06), ys=(-.05, -.02, .02), bend=dome), (45, 45, 47), cr=60)
    # silver: the two key panels and the legs
    leg = px((398, 436), (432, 506), (303, 600), (309, 616), (338, 645), (354, 643), (478, 566), (565, 562)); leg = np.r_[leg, (leg[:-1]*[-1, 1])[::-1]]; leg = poly(leg, [.004, .012, .006, .004, .004, .006, .02, .0, .02, .006, .004, .004, .006, .012, .004], 3); lb = lambda x, y: -.0270+.0205*smooth(.085, .165, np.hypot(x, y))
    m = 'Wheel'; sil = (178, 179, 182); add(plate(leg, .012, .0036, seg=2, xs=(-.12, -.09, -.05, .05, .09, .12), ys=(-.11, -.085), bend=lb), sil, cr=50)
    for s in (-1, 1): o = px((447, 528), (459, 541), (361, 603), (349, 591)); o = o*[-s, 1]; o = o if s < 0 else o[::-1]; add(plate(poly(o, .003, 2), .004, .0012, bend=lambda x, y: lb(x, y)+.0054), (26, 26, 28))
    for s, n in ((-1, 'padL'), (1, 'padR')):
        o = px((284, 436), (311, 350), (408, 330), (398, 432)); o = o*[-s, 1]; b2 = lambda x, y: -.0225+.0150*smooth(.080, .160, np.abs(x)); o = poly(o if s < 0 else o[::-1], .005, 3); add(plate(o, .014, .0030, seg=2, xs=(-.13, -.11, .11, .13), bend=b2), sil, cr=50)
        h = px((299, 424), (318, 362), (404, 346), (396, 422))*[-s, 1]; h = h if s < 0 else h[::-1]; h = poly(h, .003, 2); u0, v0, u1, v1 = c.sheet.uv[n]; lo_, hi = h.min(0), h.max(0); c.add('Wheel', plate(h, .004, .0010, bend=lambda x, y: b2(x, y)+.0040), (22, 22, 24), WH)
        keys(c, s, h, b2)
    add(lathe([(.034, -.040), (.044, -.060), (.046, -.078)], 18), (22, 22, 24)); add(plate(poly(px((420, 350), (710, 350), (735, 470), (640, 560), (490, 560), (395, 470)), .02, 2), .030, .004), (24, 24, 26), WH.at(0, 0, -.0360))
    for s in (-1, 1):                                                                        # the two shift tabs, brushed metal, they turn with the wheel's column behind the rim
        o = A((-.152, .012), (-.100, .012), (-.106, .046), (-.128, .0485), (-.147, .034))*[-s, 1]; o = poly(o, [.004, .004, .010, .010, .012], 3); n = 'PaddleL' if s < 0 else 'PaddleR'; c.add(n, plate(o, .004, .0014, back=True, bend=lambda x, y: -.0360+.06*(np.abs(x)-.10)**1), (196, 197, 200), WH); c.info.setdefault('moves', {})[n] = dict(part=n, at=WH([s*.095, .028, -.038]).round(4).tolist(), axis=WH.y.round(4).tolist())
    c.info.update(wheel=WH.o.tolist(), tilt=TILT)
def keys(c, s, h, b2):
    """The keys of the wheel are part of the wheel: small caps with signs of thin bars, so that they turn with it."""
    ctr = A(s*.1155, .0045); W_, H_ = .0440, .0290; add = lambda o, z, col, d=.0040: c.add('Wheel', plate(o, d, .0008, bend=lambda x, y: b2(x, y)+z), col, WH, 40); K = (38, 39, 42); L = lambda *q: np.array(q)*[W_/2, H_/2]+ctr
    for q in ([(-.92, 1), (-.45, .36), (.45, .36), (.92, 1)], [(-.92, -1), (.92, -1), (.45, -.36), (-.45, -.36)], [(-1, .90), (-1, -.90), (-.52, -.30), (-.52, .30)], [(1, -.90), (1, .90), (.52, .30), (.52, -.30)], [(-.42, -.26), (.42, -.26), (.42, .26), (-.42, .26)]): add(L(*q), .0078, K)
    add(rect(.0230, .0078, .0015, 1, s*.1085, .0245), .0078, K); W2 = (206, 207, 206); tri = lambda x, y, a: (A((0, .0024), (-.0022, -.0014), (.0022, -.0014))@A((np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a))))+ctr+[x, y]
    def flat(o): o = np.asarray(o, float); g = disc(o, 0); g[0][:, 2] = b2(o[:, 0].mean(), 0)+.0090 if False else b2(g[0][:, 0], g[0][:, 1])+.0115; c.add('Wheel', g, W2, WH)
    bar_ = lambda x, y, w, hh: flat(rect(w, hh, 0, 1, ctr[0]+x, ctr[1]+y))
    if s < 0: [flat(tri(x, y, a)) for x, y, a in ((0, .0099, 0), (0, -.0099, pi), (-.0165, 0, pi/2), (.0165, 0, -pi/2))]; bar_(-.0022, 0, .0009, .0044); bar_(-.0005, 0, .0009, .0044); bar_(-.00135, .0018, .0018, .0008); bar_(-.00135, -.0018, .0018, .0008); bar_(.0016, 0, .0009, .0044); bar_(.0029, .0012, .0022, .0009); bar_(.0029, -.0012, .0022, .0009)
    else: bar_(0, .0099, .0044, .0010); bar_(0, .0099, .0010, .0044); bar_(0, -.0099, .0044, .0010); bar_(-.0012, 0, .0018, .0022); flat(A((-.0006, -.0010), (.0018, -.0028), (.0018, .0028), (-.0006, .0010))+ctr); [flat(np.r_[circle(.0034, 30)[0:13], circle(.0019, 30)[0:13][::-1]]@A((np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a)))+ctr+[x, -.0010]) for x, a in ((-.0165, .20), (.0165, .75))]

# ---------------------------------------------------------------- 6. front seats: black leather sides, quilted brown middle with a yoke on top, head rest on two posts
def frontseat(c, s):
    add = c.add; b = A(s*.370, -.105, .115); RK = 17; k = Fr(b+A(0, -.05, -.005), (-1, 0, 0), (0, np.cos(rad(RK)), np.sin(rad(RK)))).at(0, 0, -.085); BZ = lambda y: np.interp(y, [0, .3, .55, .625], [-.062, -.066, -.050, -.034])
    W = curve([0, .06, .16, .28, .38, .46, .52, .565, .598, .620, .628], [.212, .224, .243, .250, .243, .226, .205, .186, .166, .138, .118]); HB = curve([0, .08, .2, .3, .42, .52, .60, .628], [.026, .052, .066, .064, .046, .026, .010, 0]); ZC = curve([0, .08, .2, .35, .5, .575, .605, .621, .628], [.062, .078, .088, .080, .078, .074, .060, .036, .008]); BS = curve([0, .2, .42, .55, .628], [.128, .134, .126, .112, .092]); BC = curve([0, .2, .42, .55, .628], [.040, .050, .046, .034, .016])
    ys = A(0, .030, .075, .1200, .1225, .165, .205, .250, .295, .340, .380, .4180, .4205, .455, .490, .525, .555, .580, .600, .614, .623, .628); rows = []
    for y in ys: w, z = float(W(y)), float(ZC(y)); rows.append(E.halves(float(BS(y)), w-float(BC(y)), w, z, float(HB(y)), [(w-.002, z*.18-.012), (w-.022, float(BZ(y)))]))
    e0, e1 = rows[0], rows[-1]; rows = [(e0[0]*.96, 0*e0[1]+.010)]+rows+[(e1[0]*.86, 0*e1[1]-.012)]; yy = np.r_[-.003, ys, .6285]; P = E.full(rows, yy, np.minimum(BZ(yy)-.006, [r[1].min()-.003 for r in rows])); n = len(yy)-1; half = P.shape[1]//2; mat = np.full((n, P.shape[1]-1), 'B')
    for i in range(n):
        y = (yy[i]+yy[i+1])/2; seam = yy[i+1]-yy[i] < .003 and .05 < y < .5; row = ['k' if seam else 'Q' if .0 < y < .612 else 'B']*3+['B']*4+['o' if .015 < y < .60 else 'B', 'k' if .015 < y < .60 else 'B', 'o' if .015 < y < .60 else 'B']+['S']*4; row = (row+['S']*9)[:P.shape[1]//2]; mat[i] = row[::-1]+row
    # the two brown pictures: the net is finer where the quilting lies
    qnet(c, P, mat, k); t = P[-1]; print('  top', t[::4].round(3).tolist()); m_ = len(t); V = np.concatenate([t, [t.mean(0)]]); add('Leather', facing((V, np.array([(i, (i+1) % m_, m_) for i in range(m_)])), (0, 1, 0)), BLK, k)      # closed on top, under the head rest
    q = Fr(k([0, .270, -.0700]), -k.x, k.y); lay(c, 'Leather', poly([(-.165, -.190), (.165, -.190), (.185, .080), (.140, .215), (-.140, .215), (-.185, .080)], [.03, .03, .06, .05, .05, .06], 3), q, .0050, .012, .0040, LOW, seg=1); lay(c, 'Leather', poly([(-.165, -.185), (.165, -.185), (.172, -.020), (0, -.045), (-.172, -.020)], [.03, .03, .012, .2, .012], 3), q, .0095, .006, .0022, SOFT, seg=1)
    # head rest
    h = k.at(0, .7240, .0180).turn('x', 5); g = []
    for v, w, d, dz in ((-.092, .76, .50, 0), (-.084, .90, .80, 0), (-.055, 1., 1., 0), (-.010, 1., 1.02, .002), (.040, .97, .96, .003), (.072, .90, .84, .002), (.090, .78, .60, 0), (.097, .60, .28, -.002)): o = rect(.268*w, .108*d, .042*d, 4); g.append(np.stack([o[:, 0], np.full(len(o), v), -o[:, 1]+dz+.010*np.cos(o[:, 0]/.13*1.2)], 1))
    g = loft(np.array(g), True, True); add('Leather', g, tone(h(g[0]), BLK, .06, .08, 8), h, 60)
    for x in (-.104, .104): P2 = np.array([(x, v, .0555*z+.008) for v, z in ((-.076, .86), (-.045, 1.), (0, 1.02), (.045, .95), (.074, .80))]); ribbon(c, 'Detail', h(P2), h.z, 'seam', .0075, .0012, .04)
    [add('Detail', tube([k([x, .600, .020]), h([x, -.080, 0])], .0060, 10, k.z, caps=False), sw='chrome') for x in (-.066, .066)]; [add('Hard', lathe([(.0062, .006), (.0110, .005), (.0120, -.004)], 12), LOW, Fr.look(k([x, .6290, .0200]), k.y, k.z)) for x in (-.066, .066)]
    # cushion
    f = Fr(b+A(0, -.075, .03), (1, 0, 0), (0, np.sin(rad(9)), -np.cos(rad(9)))); W = curve([0, .08, .22, .36, .45, .490, .512, .522], [.212, .226, .240, .244, .240, .224, .204, .190]); HB = curve([0, .06, .16, .30, .40, .47, .505, .522], [.016, .034, .046, .044, .034, .018, .006, .001]); ZC = curve([0, .10, .20, .34, .44, .485, .508, .519, .522], [.074, .068, .068, .072, .072, .062, .042, .016, -.060]); BC = curve([0, .2, .4, .522], [.036, .046, .044, .030]); BS = curve([0, .3, .44, .522], [.130, .140, .146, .144])
    ys = A(0, .040, .085, .1300, .1325, .175, .215, .255, .300, .345, .385, .425, .460, .485, .503, .514, .519, .522); rows = [E.halves(float(BS(y)), float(W(y)-BC(y)), float(W(y)), float(ZC(y)), float(HB(y)), [(float(W(y))+.002, min(.018, float(ZC(y))-.02)), (float(W(y))-.020, -.080)]) for y in ys]; P = E.full(rows, ys, None); P[-1, :, 2] = np.minimum(P[-1, :, 2], -.060); n = len(ys)-1; m = P.shape[1]-1; mat = np.full((n, m), 'B')
    for i in range(n): row = ['k' if ys[i+1]-ys[i] < .003 and ys[i] < .3 else 'Q']*3+['B']*4+['o', 'k', 'o']+['S']*9; row = row[:m//2]; mat[i] = row[::-1]+row
    qnet(c, P, mat, f)
    # under it: rails, plinth, covers; the switches at the inner side, the buckle
    rails(c, b, (-.18, .18), 9, .150, (20, 20, 22)); add('Hard', bar(.42, .44, .050, .010), LOW, Fr(A(b[0], b[1]-.156, b[2]-.215), (1, 0, 0), (0, np.sin(rad(9)), -np.cos(rad(9)))))
    for sd in (-1, 1): g = Fr.look(b+A(sd*.2360, -.1150, -.2100), (sd, 0, 0)); o = poly([(-.250, -.058), (.250, -.058), (.262, .020), (.10, .030), (-.245, -.004)], [.02, .02, .02, .06, .014], 3); add('Hard', plate(o if sd > 0 else (o*[-1, 1])[::-1], .016, .0050, seg=2), (24, 24, 26), g, 50)
    q = Fr.look(b+A(-s*.2230, .018, -.330), (-s*.75, .66, 0), (0, 0, -1)); lay(c, 'Hard', poly([(-.011, -.075), (.011, -.075), (.013, .060), (0, .078), (-.013, .060)], [.010, .010, .010, .012, .010], 3), q, .0100, .010, .0030, (58, 58, 61)); [add('Detail', rbox(.0110, .0150, .0080, .002), fr=q.at(0, v, .0125), sw='satin') for v in (-.052, -.022, .008, .036)]
    q = b+A(-s*.2380, -.0250, -.0300); g = Fr(q, (0, .2, -1), (0, 1, 0)) if s < 0 else Fr(q, (0, -.2, 1), (0, 1, 0)); add('Hard', rbox(.0270, .0850, .0150, .0045), (16, 16, 18), g); add('Detail', key(.0130, .0190, .0030, .0008), fr=Fr(q+A(0, .0445, 0), (1, 0, 0), (0, 0, -1)), sw='red')
def qnet(c, P, mat, fr):
    """quilt() for the brown quilting: columns inside it get narrow enough for the picture."""
    j = np.where(np.any(mat == 'Q', 0))[0]; X = np.arange(P.shape[1]).tolist(); new = []
    for i in range(P.shape[1]-1):
        new.append(float(i)); w = np.abs(P[..., i+1, 0]-P[..., i, 0]).max()
        if i in j and w > .045: new += [i+t for t in np.linspace(0, 1, int(np.ceil(w/.045))+1)[1:-1]]
    new = np.array(new+[P.shape[1]-1.]); lo = np.minimum(new.astype(int), P.shape[1]-2); t = (new-lo)[None, :, None]; Q = P[:, lo]*(1-t)+P[:, lo+1]*t; E.quilt(c, Q, mat[:, lo[:-1]], LOOKS, fr, 62, Q[..., :2])

# ---------------------------------------------------------------- 7. the rear bench: three places, the backs split 2/3 to 1/3, hard black backs towards the boot, three head rests
KB = Fr(A(0, -.150, 1.005), (-1, 0, 0), (0, np.cos(rad(15)), np.sin(rad(15)))).at(0, 0, -.080); KC = Fr(A(0, -.165, 1.020), (1, 0, 0), (0, np.sin(rad(6)), -np.cos(rad(6)))); BH = .500
def rearbench(c):
    add = c.add; hx = A(0, .060, .120, .1235, .1300, .1365, .190, .240, .285, .330, .375, .420, .455, .4590, .4640, .4690, .520, .575, .615, .632, .640); ys = A(0, .030, .075, .120, .165, .210, .255, .300, .3390, .3415, .385, .425, .455, .478, .492, .500)
    wd = lambda y: np.interp(y, [0, .10, .16, .24, .5], [.420, .420, .520, .628, .632])
    def z(x, y): t = np.clip((x-.2950)/.165, -1, 1); return .080+.016*np.sqrt(np.clip(1-t**4, 0, 1))*smooth(0, .06, y)*(x > .13)+.006*(1-(x/.13)**2)*(x < .13)+.030*smooth(.47, .57, x)*smooth(.64, .60, x)*smooth(0, .1, y)-.007*np.exp(-((x-.130)/.003)**2)-.006*np.exp(-((x-.464)/.003)**2)
    R = np.array([[np.minimum(hx*1., wd(y)), np.full(len(hx), y), z(hx, y)*(1 if y < .47 else 1-.10*((y-.47)/.03)**2)] for y in ys]).transpose(0, 2, 1); last = R[-1].copy(); r2, r3 = last.copy(), last.copy(); r2[:, 1] += .008; r2[:, 2] -= .034; r3[:, 1] += .004; r3[:, 2] = .004; R = np.concatenate([R, r2[None], r3[None]])
    P = np.concatenate([R[:, ::-1], R[:, 1:]*[-1, 1, 1]], 1); m = len(hx)-1; mat = np.full((len(R)-1, 2*m), 'B')
    for i in range(len(R)-1):
        for j in range(m):
            x = (hx[j]+hx[j+1])/2; q = i < len(ys)-1; y = ys[i] if q else 1; seam = q and ys[i+1]-ys[i] < .003; l = 'k' if .1234 < x < .1366 or .4589 < x < .4691 else ('k' if seam else 'Q') if .137 < x < .459 and y < .47 else 'B'
            mat[i, m-1-j] = l; mat[i, m+j] = l
    qnet(c, P, mat, KB)
    zc = lambda x, y: .078+.010*np.sqrt(np.clip(1-np.clip((x-.297)/.165, -1, 1)**4, 0, 1))*(x > .13)-.007*np.exp(-((x-.130)/.003)**2)-.006*np.exp(-((x-.464)/.003)**2)+.018*smooth(.48, .60, x)*smooth(.66, .63, x)*(1-y/.6); yc = A(0, .045, .090, .135, .1800, .1825, .225, .270, .315, .360, .400, .435, .458, .470, .474); dz = np.interp(yc, [0, .40, .435, .458, .470, .474], [0, 0, -.004, -.018, -.045, -.180]); hx2 = np.r_[hx[:-3], .600, .660, .690]
    R = np.array([[hx2, np.full(len(hx2), y), zc(hx2, y)+d] for y, d in zip(yc, dz)]).transpose(0, 2, 1); P = np.concatenate([R[:, ::-1]*[-1, 1, 1], R[:, 1:]], 1)[:, ::-1]; mat = np.full((len(yc)-1, 2*m), 'B')
    for i in range(len(yc)-1):
        for j in range(m): x = (hx2[j]+hx2[j+1])/2; seam = yc[i+1]-yc[i] < .003; l = 'S' if i > len(yc)-3 else 'k' if .1234 < x < .1366 or .4589 < x < .4691 else ('k' if seam else 'Q') if .137 < x < .459 else 'B'; mat[i, m-1-j] = l; mat[i, m+j] = l
    qnet(c, P, mat, KC)
    for x, w in ((-.300, .245), (0, .225), (.300, .245)):
        h = KB.at(-x, BH+.092, .036); g = []
        for v, a, d in ((-.080, .80, .55), (-.070, .94, .85), (-.030, 1, 1), (.030, 1, 1), (.056, .94, .86), (.074, .80, .55), (.079, .62, .28)): o = rect(w*a, .090*d, .034*d, 3); g.append(np.stack([o[:, 0], np.full(len(o), v), -o[:, 1]], 1))
        add('Leather', loft(np.array(g), True, True), BLK, h, 60); lay(c, 'Leather', poly([(-w*.36, -.052), (w*.36, -.052), (w*.38, .040), (-w*.38, .040)], .018, 3), Fr(h([0, 0, -.045]), -h.x, h.y), .0048, .008, .0030, SOFT, seg=1); [add('Detail', tube([KB([-x+a, BH-.02, .034]), h([a, -.070, -.002])], .0050, 8, KB.z, caps=False), sw='chrome') for a in (-.050, .050)]
    # the hard backs towards the boot, six screws each, the gap between them
    q = Fr(KB([0, 0, -.004]), -KB.x, KB.y)
    add('Hard', bar(.030, .400, .003, faces='F'), (12, 12, 13), q.at(.2090, .270, -.0120) if False else q.at(.2090, .285, .0004))
    for x0, x1 in ((-.632, .2060), (.2120, .632)):
        lo_ = lambda x: np.sign(x)*min(abs(x), .425); o = [(lo_(x0) if x0 < 0 else x0, .055), (lo_(x1) if x1 > .5 else x1, .055)]; o += [(x1, .240), (x1, .490)] if x1 > .5 else [(x1, .490)]; o += [(x0, .490), (x0, .240)] if x0 < 0 else [(x0, .490)]; o = poly(o, [.012]*len(o), 2); g = plate(o, .010, .0036); add('Hard', g, SOFT, q)
        for x in np.linspace(x0+.05, x1-.05, 3 if x0 < 0 else 2): add('Hard', lathe([(0, .0040), (.0050, .0040), (.0062, 0)], 8), (12, 12, 13), q.at(x, .452, 0)); add('Hard', lathe([(0, .0040), (.0050, .0040), (.0062, 0)], 8), (12, 12, 13), q.at(np.clip(x, -.38, .38), .092, 0))
    for x, tw in ((-.150, 10), (.105, -8), (.150, 12)): g = Fr.look(KC([x, .050, .0900]), KC.y*.75+KC.z*.75, KC.z).turn('z', tw); add('Hard', shift(rbox(.0280, .0180, .0600, .0045), 0, 0, -.0200), (17, 17, 19), g); add('Detail', key(.0190, .0110, .0030, .0010), fr=g.at(0, 0, .0125), sw='red')

# ---------------------------------------------------------------- 8. doors: drawn as right ones (X > 0), c.m = -1 puts them on the left
def rim(o, w=.005, h=.0040): return loft([ring3(inset(o, -w), -.002), ring3(inset(o, -w*.8), h*.8), ring3(inset(o, -w*.35), h), ring3(o, h*.8), ring3(o, 0)])
def lever(c, D, f, w=.092, h=.056):
    """The deep hollow with its chrome lever, two keys for the lock beside it. f.x points to the back of the car."""
    o = rect(w, h, .012, 4); c.add(D+'.Detail', rim(o), fr=f, sw='dark', crease=50); c.add(D+'.Detail', recess(o, .022, .004), fr=f, sw='black'); t = np.linspace(-1, 1, 8); P = np.stack([.006+t*.030, -.004+.003*t, .001-.0090*(t < 0)*t*t+.004*(1-t*t)], 1); hh = np.interp(t, [-1, -.4, .5, 1], [.0300, .0220, .0150, .0120]); U = A((-.5, -.0020), (-.5, .0014), (-.3, .0036), (0, .0046), (.3, .0036), (.5, .0014), (.5, -.0020))
    c.add(D+'.Detail', facing(grid(np.array([np.stack([np.full(7, q[0]), q[1]+U[:, 0]*k, q[2]+U[:, 1]], 1) for q, k in zip(P, hh)])), (0, 0, 1)), fr=f, sw='chrome', crease=60)
def sewn(c, P, mat, L, st):
    """quilt() for a door: on the mirrored side the corners of each face turn round, the net of the picture has to follow."""
    n0 = len(c.L); E.quilt(c, P, mat, L, None, 50, st)
    for l in c.L[n0:]:
        if 'st' in l and c.m < 0: q = l['st'][:, ::-1] if abs(l['p'][..., 1]-l['st'][:, ::-1, 1]).max() < abs(l['p'][..., 1]-l['st'][..., 1]).max() else l['st'][:, [0, 2, 1]]; assert abs(l['p'][..., 1]-q[..., 1]).max() < .001; l['st'] = q
def door(c, car, s):
    c.m = s; drv = s < 0; D = 'Door_L' if drv else 'Door_R'; add = c.add; B = D+'.Leather'
    ZZ = np.unique(np.round(np.r_[-.858, -.852, -.80, -.70, -.60, -.545, -.525, -.505, -.490, -.420, -.355, -.340, -.325, -.313, -.309, -.270, -.225, -.180, -.135, -.090, -.045, 0, .030, .0340, .0365, .048, .066, .080, .088], 4)); arch = lambda z: .055-.030*np.clip((z+.135)/.20, -1, 1)**2-.030*smooth(-.24, -.34, z)
    yy = A(.2540, .2610, .2600, .2500, .2360, .2325, .2000, .1640, .1605, .1480, .1380, .1100, .0880, .0780, 9, 9, .010, -.035, -.080, -.125, -.170, -.2150, -.2185, -.240, -.250, -.256, -.330, -.400, -.440, -.470, -.480)
    def X(z, y):
        """How far the trim stands into the car at (z, y)."""
        thin_ = smooth(-.505, -.545, z); base = .7000; x = np.full(np.shape(y), base); arm = np.interp(y, [.070, .082, .092, .150, .1610, .1660], [0, .75, 1, .96, .70, 0]); x = x-.030*arm*smooth(.050, .030, z); x = x-.012*np.interp(y, [.2335, .2400, .2560], [0, 1, 1])
        block = smooth(-.505, -.488, z)*smooth(-.309, -.330, z); xb = np.interp(y, [-.03, .010, .06, .245, .262], [.700, .672, .664, .660, .664]); x = x+(np.minimum(x, xb)-x)*block; low = smooth(-.218, -.226, y)*smooth(-.505, -.47, z)*smooth(.050, .020, z); x = x-(.022-.020*smooth(-.252, -.235, y)+.004)*low*(y < -.2185); x = x+(.7120-x)*thin_
        return np.where(y < -.455, np.maximum(x, .700+.035*(-.455-y)/.025), x)
    net = []; top = A(.752, .745, .728, .708)
    for z in ZZ:
        y = yy.copy(); a = float(arch(z)); y[14], y[15] = a+.0035, a; y[16:21] = np.minimum(y[16:21], a-.004-.001*np.arange(5)); x = X(z, y); x[0], x[1] = .752, .738; x[2] = min(.722, x[3]+.012); f = smooth(-.858, -.850, z)*smooth(.088, .078, z); x = x+(np.maximum(x, .7400)-x)*(1-f); net.append(np.stack([x, y, np.full(len(y), z)], 1))
    P = np.array(net)[:, ::-1]; n, m = len(ZZ)-1, len(yy)-1; mat = np.full((n, m), 'B')
    for i in range(n):
        z = (ZZ[i]+ZZ[i+1])/2
        for j in range(m):
            r = m-1-j; mat[i, j] = 'Q' if -.309 < z < .034 and 5 <= r < 7 else 'k' if (-.309 < z < .0365 and r in (4, 7) or -.340 < z < .0365 and r in (14, 21)) and ZZ[i+1]-ZZ[i] > .003 else 'Q' if -.340 < z < .034 and 15 <= r < 21 else 'S' if z < -.505 or r > 23 else 'B'
    st = np.stack([P[..., 2], P[..., 1]], -1); L = {k: (D+'.'+a, b) for k, (a, b) in LOOKS.items()}; sewn(c, P, mat, L, st); T = Lay(c, len(c.L)-4); T.k = 1; far = lambda z, y: float(X(z, np.array([y]))[0])
    # the bow of the handle: from the ledge down to the arm rest
    b = np.array([(.655, .246, -.372), (.640, .2440, -.345), (.632, .2300, -.318), (.630, .200, -.302), (.632, .150, -.290), (.638, .100, -.280), (.652, .066, -.272)]); b = spline(b, 14); w = np.interp(np.linspace(0, 1, 14), [0, .2, .8, 1], [.021, .0175, .0165, .0200]); e = np.linspace(0, 2*pi, 14, endpoint=False); sq = lambda v, k: np.sign(v)*np.abs(v)**k
    add(B, sweep(b, np.stack([sq(np.cos(e), .7), sq(np.sin(e), .8)], 1), (1, 0, 0), scale=np.stack([w, w*.80], 1)), TOP, crease=60)
    # block: seat switches, lever, keys for the lock; window switches on the ledge
    f = Fr.look((far(-.415, .180), .180, -.415), (-1, 0, .0), (0, 1, 0)); lay(c, D+'.Detail', rect(.066, .066, .008, 3), f, .0042, .006, .0014, sw='dark'); picture(c, 'seatsw', f.at(0, 0, .0080), .058, .058, .006, .004, .0008, part=D+'.Detail')
    f = Fr.look((far(-.415, .085), .085, -.415), (-1, 0, .0), (0, 1, 0)); lever(c, D, f if f.x[2] > 0 else f); g = f.at(0, -.0440, 0); lay(c, D+'.Detail', rect(.052, .0150, .003, 2), g, .0040, .005, .0010, sw='dark'); [add(D+'.Detail', key(.0225, .0115, .0036, .0010), fr=g.at(k*.0125, 0, .0076), sw='key') for k in (-1, 1)]
    f = Fr.look((.684, .2608, -.418), (0, 1, 0), (0, 0, -1)); o = (.056, .088) if drv else (.030, .034); lay(c, D+'.Detail', rect(o[0]+.008, o[1]+.008, .007, 3), f, .0040, .006, .0016, sw='satin'); lay(c, D+'.Detail', rect(*o, .005, 3), f, .0078, .005, .0010, pic='win4' if drv else 'win1')
    f0 = f.at(0, 0, .0114); q = [(x*.028/31, y) for x, y in ((-10.8, .0252), (10.8, .0252), (-10.8, -.0040), (10.8, -.0040))] if drv else [(0, 0)]
    for x, y in q: u = c.sheet.uv['win4' if drv else 'win1']; W_, H_ = o; bx = (x-.0072, y-.0090, x+.0072, y+.0090); uv = (u[0]+(bx[0]/W_+.5)*(u[2]-u[0]), u[1]+(bx[1]/H_+.5)*(u[3]-u[1]), u[0]+(bx[2]/W_+.5)*(u[2]-u[0]), u[1]+(bx[3]/H_+.5)*(u[3]-u[1])); k = key(.0144, .0180, .0040, .0010, uv); add(D+'.Detail', shift(k, x, y, 0), fr=f0, keep=True)
    # orange thread under the ledge and along the arm rest; loudspeaker low in front; the pocket's lip
    for y, z0, z1 in ((.2520, -.300, .060), (.1530, -.262, .024)): Q, N = T([(0, y, z0), (0, y, z1)], (1, 0, 0), .04); ribbon(c, D+'.Detail', Q, N, 'seam', .0075, .0036, .04) if len(Q) > 1 else None
    f = Fr.look((.7000+.012*0, -.345, -.440), (-1, 0, 0), (0, 1, 0)); f = f.at(0, 0, .0300); add(D+'.Detail', lathe([(.0660, .0020), (.0690, .0052), (.0735, .0044), (.0760, -.030)], 34), fr=f, sw='dark'); add(D+'.Detail', lathe([(.0715, .0058), (.0730, .0074), (.0748, .0050)], 34), fr=f, sw='satin'); speaker(c, D, f.at(0, 0, .0020), circle(.0665, 28))
    c.m = 1
def zend(y): return np.minimum(.968, .984+.6*np.asarray(y, float))
def reardoor(c, car, s):
    c.m = s; D = 'Door_L2' if s < 0 else 'Door_R2'; add = c.add; V = np.unique(np.round(np.r_[0, .012, .06, .11, .165, .215, .222, .28, .335, .39, .45, .505, .56, .615, .67, .72, .77, .82, .868, .8725, .90, .95, .985, 1.], 4)); yy = A(.2540, .2610, .2600, .2500, .2360, .2325, .1980, .1640, .1605, .1480, .1380, .1100, .0880, .0780, .0400, .0365, .000, -.045, -.090, -.135, -.1800, -.2000, -.2035, -.235, -.245, -.251, -.330, -.400, -.440, -.470, -.480); net = []
    def X(v, y): arm = np.interp(y, [.070, .082, .092, .150, .1610, .1660], [0, .75, 1, .96, .70, 0]); x = .7020-.030*arm*smooth(.93, .88, v)*smooth(.03, .08, v)-.010*np.interp(y, [.2335, .2400, .2560], [0, 1, 1]); x = x-.018*(y < -.2035)*smooth(.12, .20, v)*smooth(.90, .82, v); return np.where(y < -.455, np.maximum(x, .702+.035*(-.455-y)/.025), x)
    for v in V: y = yy; z = .190+(zend(y)-.190)*v; x = X(v, y); x[0], x[1] = .752, .738; x[2] = x[3]+.012; f = smooth(0, .012, v)*smooth(1, .985, v); x = x+(np.maximum(x, .7420)-x)*(1-f); net.append(np.stack([x, y, z], 1))
    P = np.array(net)[:, ::-1]; n, m = len(V)-1, len(yy)-1; mat = np.full((n, m), 'P')
    for i in range(n):
        v = (V[i]+V[i+1])/2
        for j in range(m): r = m-1-j; mat[i, j] = 'Q' if .222 < v < .868 and (5 <= r < 7 or 15 <= r < 21) else 'd' if .222 < v < .868 and r in (4, 7, 14, 21) else 'P'
    st = np.stack([P[..., 2], P[..., 1]], -1); L = {k: (D+'.'+a, b) for k, (a, b) in LOOKS.items()}; sewn(c, P, mat, L, st); far = lambda z, y: float(X((z-.190)/(float(zend(y))-.190), np.array([y]))[0])
    b = spline(np.array([(.690, .150, .290), (.652, .148, .312), (.644, .1420, .345), (.643, .1400, .40), (.644, .1420, .455), (.652, .148, .488), (.690, .150, .510)]), 13); e = np.linspace(0, 2*pi, 10, endpoint=False); add(D+'.Detail', sweep(b, np.stack([np.cos(e)*.0125, np.sin(e)*.0095], 1), (0, 1, 0)), sw='dark', crease=60)
    lever(c, D, Fr.look((.7020, .0560, .262), (-1, 0, 0), (0, 1, 0)), .066, .046) if False else None
    f = Fr.look((far(.255, .200), .200, .2570), (-1, 0, 0), (0, 1, 0)); lay(c, D+'.Detail', rect(.076, .056, .008, 3), f, .0040, .005, .0014, sw='dark'); lever(c, D, f.at(0, 0, .0042), .062, .042)
    f = Fr.look((.6900, .2606, .300), (0, 1, 0), (0, 0, -1)); lay(c, D+'.Detail', rect(.036, .040, .006, 3), f, .0040, .006, .0016, sw='satin'); lay(c, D+'.Detail', rect(.030, .034, .005, 3), f, .0078, .005, .0010, pic='win1')
    f = Fr.look((.7000, -.345, .300), (-1, 0, 0), (0, 1, 0)).at(0, 0, .0250); add(D+'.Detail', lathe([(.0510, .0020), (.0540, .0052), (.0575, .0044), (.0595, -.026)], 28), fr=f, sw='dark'); speaker(c, D, f.at(0, 0, .0020), circle(.0515, 24)); c.m = 1

# ---------------------------------------------------------------- 9. the shell: lining, pillars, sides, boot, tailgate, belts, visors, mirror
def shell(c, car):
    add = c.add; xs = (0, .20, .40, .56, .66, .690, .702, .706); dy = (0, -.001, -.004, -.009, -.018, -.034, -.056, -.082); zs = (-.560, -.50, -.40, -.25, 0, .30, .70, 1.10, 1.50, 1.80, 1.90, 1.945); y0 = (.822, .858, .886, .900, .906, .908, .908, .906, .903, .894, .874, .835)
    G = np.array([[[x, y+d*(.6 if z < -.45 else 1), z] for x, d in zip([-v for v in xs[:0:-1]]+list(xs), list(dy[:0:-1])+list(dy))] for z, y in zip(zs, y0)]); g = facing(grid(G), (0, -1, 0)); add('Suede', g, tone(g[0], ROOF, .10, .2, 3), crease=60)
    for s in (-1, 1):
        strip = lambda rows, col=SOFT, part='Suede', out=(-s, 0, 0): add(part, facing(grid(np.array([[[s*x, y, z] for x, z in r] for y, r in rows])), out), col, crease=50)
        # front pillar beside the windscreen, middle pillar with its belt, rear pillar
        a = np.array([(.262, -.846), (.36, -.797), (.50, -.720), (.64, -.643), (.76, -.578), (.835, -.545)]); w = [.762, .757, .742, .726, .712, .704]; strip([(y, ((x-.052, z+.004), (x-.050, z+.026), (x-.030, z+.044), (x-.004, z+.054), (x+.004, z+.068))) for (y, z), x in zip(a, w)], ROOF, out=(-s, 0, .6))
        strip([(y, ((x+.030, .088), (x+.004, .092), (x-.004, .102), (x-.004, .172), (x+.004, .182), (x+.030, .186))) for y, x in ((-.470, .716), (-.10, .716), (.20, .716), (.30, .714), (.55, .700), (.78, .686), (.880, .680))], SOFT, 'Leather')
        strip([(y, ((x+.020, z+.002), (x+.004, z+.002), (x-.004, z+.010), (x-.004, z+.075), (x+.020, z+.088), (x+.068, z+.092))) for y, x, z in ((-.120, .742, .978), (.200, .742, .978), (.30, .738, .978), (.55, .714, .978), (.78, .690, .978), (.880, .682, .978))], SOFT, 'Leather')
        # the side behind the rear door: panel, wheel box in carpet, upright at the back
        strip([(y, ((x, .992), (x, 1.20), (x, 1.50), (x, 1.80), (x-.004, 1.950))) for y, x in ((-.110, .806), (.05, .806), (.200, .806), (.246, .786), (.2520, .790))], SOFT, 'Leather'); lay(c, 'Leather', poly([(-.400, -.110), (.400, -.110), (.400, .100), (-.400, .100)], .02, 3), Fr.look((s*.8060, .070, 1.440), (-s, 0, 0)), .0044, .008, .0030, LOW, seg=1)
        wb = [(.424, -.425), (.424, -.170), (.440, -.110), (.480, -.070), (.600, -.063), (.810, -.063)]; zz = (.996, 1.02, 1.10, 1.50, 1.700, 1.780, 1.850, 1.950); dr = (.0, 0, 0, 0, .0, .055, .14, .24); g = facing(grid(np.array([[[s*(x+(d*.55 if x < .6 else 0)), max(-.425, y-(d if y > -.4 else 0)), z] for x, y in wb] for z, d in zip(zz, dr)])), (-s*.5, 1, 0)); add('Carpet', g, tone(g[0], CARPET, .25, .08, 9), crease=50)
        add('Carpet', facing(grid(np.array([[[s*x, y, z] for x in (.424, .60, .716, .800)] for y, z in ((-.430, .994), (-.0635, .996))])), (0, 0, -1)), CARPET)
        strip([(y, ((.742, float(zend(y))-.030), (.738, float(zend(y))+.012), (.738, 1.000))) for y in (-.475, -.36, -.24, -.12, -.05)], CARPET, 'Carpet')      # between the door's slanted edge and the wheel box
        strip([(y, ((.760, 1.905), (.722, 1.912), (.700, 1.930), (.692, 1.962))) for y in (-.10, .10, .250)], SOFT, 'Leather', (-s, 0, -.6)); strip([(y, ((x+.040, 1.878), (x+.004, 1.884), (x-.030, z), (x-.040, z+.030))) for y, x, z in ((.250, .752, 1.930), (.55, .728, 1.905), (.78, .702, 1.880), (.860, .690, 1.868))], SOFT, 'Leather', (-s, 0, -.6))
        [add('Detail', loft([np.c_[circle(.0140, 12), np.zeros(12)], np.c_[circle(.0140, 12), np.full(12, .004)], np.c_[circle(.0100, 12), np.full(12, .004)], np.c_[circle(.0100, 12), np.zeros(12)]]), fr=Fr.look((s*.4232, -.360, z), (-s, 0, 0)), sw='satin') for z in (1.16, 1.86)]
        # belts: loop on the pillar, webbing down beside the seat, buckle tongue
        f = Fr.look((s*.6905, .640, .137), (-s, -.061, 0)); lay(c, 'Hard', rect(.050, .150, .010, 3), f, .0060, .008, .0030, LOW); add('Hard', rbox(.064, .026, .020, .006), (18, 18, 20), f.at(0, .010, .018))
        P = [(s*.664, .650, .137), (s*.664, .52, .142), (s*.668, .34, .146), (s*.676, .10, .148), (s*.684, -.12, .148), (s*.688, -.34, .148)]; belt(c, P, .046, (40, 40, 43), nrm=(-s, 0, 0)); add('Hard', rbox(.056, .022, .024, .004), (18, 18, 20), Fr.look((s*.6700, .20, .147), (-s, 0, 0))); add('Detail', plate(rect(.024, .040, .004, 2), .003, .0008), fr=Fr.look((s*.6640, .166, .147), (-s, 0, 0)), sw='satin')
        f = Fr.look((s*.690, .640, 1.018), (-s, .12, -.3)); add('Hard', rbox(.060, .026, .020, .006), (18, 18, 20), f.at(0, 0, .010)); belt(c, [(s*.672, .640, 1.008), (s*.674, .46, .990), (s*.676, .28, .965), (s*.674, .05, .945), (s*.672, -.12, .940)], .046, (40, 40, 43), nrm=(-s, 0, -.5))
        # handles over the doors, visors
        for z in (-.235, .560): e_ = np.array([(s*.684, .828, z-.105), (s*.668, .826, z-.090), (s*.660, .824, z-.065), (s*.660, .824, z+.065), (s*.668, .826, z+.090), (s*.684, .828, z+.105)]); add('Leather', sweep(spline(e_, 11), circle(1, 8)*[.0085, .0115], (0, 1, 0)), SOFT, None, 60)
        visor(c, Fr((s*.345, .8610, -.4340), (1, 0, 0), (0, -.36, -.93)), .440, .165, SOFT, t=.018)
    f = Fr.look((0, .8780, -.4200), (0, -1, .30), (0, 0, -1)); add('Hard', plate(rect(.176, .110, .014, 3), .020, .005), SOFT, f.at(0, 0, .008)); picture(c, 'over', f.at(0, 0, .0120), .150, .070, .008, .004, .001)
    mirror_in(c, Fr.look((0, .748, -.480), (-.34, -.10, 1)), w=.250, h=.066, stem=(0, .820, -.505), part='Detail'); add('Hard', rbox(.110, .060, .040, .012), LOW, Fr.look((0, .822, -.520), (0, -.4, 1)))
    roomlamp(c, Fr.look((0, .9035, 1.250), (0, -1, 0), (0, 0, -1)))
    add('Carpet', facing(grid(np.array([[[x, y, z] for x, y in ((-.150, -.468), (-.110, -.380), (-.090, -.366), (.090, -.366), (.110, -.380), (.150, -.468))] for z in (.300, .559)])), (0, 1, 0)), CARPET); add('Carpet', facing(grid(np.array([[[x, y, .5595] for x in (-.110, 0, .110)] for y in (-.480, -.198)])), (0, 0, -1)), CARPET)      # the tunnel between the feet behind
    # boot: floor, the step under the bench, the tailgate's trim with its pull, a steel sill
    add('Carpet', facing(grid(np.array([[[x, y, z] for x in (-.722, -.426, -.2, 0, .2, .426, .722)] for y, z in ((-.200, .545), (-.215, .60), (-.425, 1.06), (-.425, 1.40), (-.425, 1.950))])), (0, 1, 0)), CARPET); g = plate(rect(.80, .74, .03, 3), .012, .005); add('Carpet', g, (46, 47, 49), Fr.look((0, -.4250, 1.545), (0, 1, 0), (0, 0, -1)).at(0, 0, .010)); add('Detail', bar(.86, .034, .004, .001), fr=Fr.look((0, -.4210, 1.938), (0, 1, 0), (0, 0, -1)), sw='satin')
    T = Fr.look((0, 0, 1.9560), (0, 0, -1)); add('Leather', plate(poly([(-.700, -.440), (.700, -.440), (.700, .256), (-.700, .256)], .01, 2), .010, .004), SOFT, T); lay(c, 'Leather', rect(1.02, .34, .03, 3, 0, -.02), T, .0050, .008, .0036, BLK, seg=1); q = T.at(.360, .170, .010); lay(c, 'Hard', rect(.150, .040, .010, 3), q, .0040, .008, .0030, LOW); add('Hard', recess(rect(.128, .022, .008, 3), .012, .002), HOLE, q.at(0, 0, .0080)) if False else None
    g = car.P['SeeThrough_Window']; l = comps(g)
    for i in range(l.max()+1):
        v = g[l == i].reshape(-1, 3); m = v.mean(0)
        if np.ptp(v[:, 0]) > .8: c.glass_band(g[l == i], width=.014 if m[2] < 0 else .010, step=.16)
def views():
    H = ['Paint', 'Trim', 'JambCover', 'Cover', 'band']; W = ['Wheel', 'Pad', 'Stalk']
    return dict(eye=dict(eye=[CX, .60, .05], at=[CX+.10, .15, -.60], fov=74), pov=dict(eye=[-.372, .368, .160], at=[-.215, .110, -.55], fov=60), dash=dict(eye=[0, .56, .32], at=[0, .08, -.60], fov=70), dials=dict(eye=[CX, .40, -.18], at=[CX, .215, -.60], fov=44), stack=dict(eye=[-.05, .40, .02], at=[.0, .03, -.46], fov=50), console=dict(eye=[-.17, .20, -.02], at=[0, -.17, -.22], fov=52), wheel=dict(eye=[CX, .36, .05], at=[CX, .16, -.44], fov=52),
        side=dict(eye=[.60, .50, .16], at=[-.10, .0, -.42], fov=72, hide=['Door_R.', 'DR__']), seatL=dict(eye=[-1.55, .62, -.55], at=[-.20, .02, .10], fov=46, hide=['Door_L.', 'DL__']), seatR=dict(eye=[1.55, .62, -.55], at=[.20, .02, .10], fov=46, hide=['Door_R.', 'DR__']), between=dict(eye=[.05, .58, .85], at=[0, .20, -.60], fov=74), rear=dict(eye=[0, .62, .02], at=[0, .02, 1.10], fov=76), rearL=dict(eye=[-1.60, .55, .35], at=[-.1, -.02, .95], fov=48, hide=['Door_L2.', 'DL2__']), boot=dict(eye=[0, .42, 2.60], at=[0, -.06, 1.2], fov=52, hide=['src', 'Paint_p4', 'Trim', 'Window']),
        doorL=dict(eye=[.20, .32, -.10], at=[-.70, .02, -.22], fov=60), doorR=dict(eye=[-.20, .32, -.10], at=[.70, .02, -.22], fov=60), doorR2=dict(eye=[-.25, .34, .55], at=[.70, -.02, .55], fov=62), feet=dict(eye=[CX, .02, -.20], at=[CX+.03, -.36, -.76], fov=64, hide=W), c_pov=dict(eye=[-.372, .365, .150], at=[-.225, .130, -.55], fov=58), c_dash=dict(eye=[-.10, .50, .30], at=[.07, .04, -.50], fov=54), c_dials=dict(eye=[CX, .345, -.21], at=[CX, .205, -.60], fov=40), c_cons=dict(eye=[-.115, .080, -.050], at=[.005, -.150, -.240], fov=46), c_seat=dict(eye=[1.38, .62, -.62], at=[.10, .06, .10], fov=50, hide=['Door_R.', 'DR__']), c_back=dict(eye=[.09, .50, .40], at=[-.26, .20, -.55], fov=62), c_door=dict(eye=[.06, .42, -.38], at=[.70, .02, -.24], fov=70), c_rear=dict(eye=[.0, .62, 1.02], at=[0, .30, -.50], fov=58), c_boot=dict(eye=[0, .38, 2.75], at=[0, .06, 1.2], fov=40, hide=['src', 'Paint_p4', 'Trim', 'Window', 'band']),
        top=dict(eye=[.60, .66, .80], at=[.36, .42, .30], fov=40), roof=dict(eye=[0, .30, .55], at=[0, .84, -.50], fov=70), outF=dict(eye=[-1.4, 1.1, -2.6], at=[0, .2, 0], fov=38), outL=dict(eye=[-2.7, .75, .1], at=[0, .15, .1], fov=40), outR=dict(eye=[2.2, .8, 2.6], at=[0, .3, .6], fov=38))
def build(car, side=1):
    for q in (car.P, car.N, car.UV):                                                         # the outside's own door rubbers count as trim: no second rubber skin right on top of them
        if 'Body_Seal' in q: q['Body_TrimSeal'] = q.pop('Body_Seal')
    c = Cabin(ID, 1, pictures(Sheet())); dash(c); grab(c); hood(c); column(c, WH); middle(c); console(c); brake(c); feet(c); wheel(c)
    for s in (-1, 1): frontseat(c, s)
    rearbench(c); shell(c, car)
    for s in (-1, 1): door(c, car, s); reardoor(c, car, s)
    thin(c); mg = dict(Hard='Leather', Carpet='Suede'); mg.update({'Door_%s.%s' % (d, a): 'Door_%s.%s' % (d, 'Leather' if '2' not in d else 'Detail') for d in ('L', 'R') for a in ('Hard',)})
    c.info.update(eye=[CX, .600, .050], old=[], old_wheel=None, merge=mg, ref=['Body_Grille', 'Body_LampDark', 'Body_Paint_p1', 'Body_Paint_p2', 'Body_Paint_p4', 'Body_Rubber', 'Body_Steel', 'Body_Trim', 'Body_TrimGloss', 'SeeThrough_Lens'], views=views()); return c
