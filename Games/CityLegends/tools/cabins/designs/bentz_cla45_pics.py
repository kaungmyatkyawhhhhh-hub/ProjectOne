"""The drawings of bentz_cla45.py: dials, head unit, keys, cloth. Millimetres from the upper left corner. No maker's names, no code-like patterns."""
from kit import *
WHITE_, KEYC, AMB, RED_ = (222, 224, 224), (31, 31, 34), (255, 150, 34), (222, 30, 28)
SPEED, REVS = ((0, -180), (120, -92), (320, 88)), ((0, -180), (8, 87))                       # degrees from straight up, read off the photos of the real dials
def nap(p, base, much, size, seed):
    """Soft clouds and fine grain on the whole piece that run on over its edges."""
    n = 128; f = np.sqrt(np.fft.fftfreq(n)[:, None]**2+np.fft.fftfreq(n)[None]**2); g = np.random.default_rng(seed).normal(size=(n, n)); out = 0
    for q, w, k in size: a = np.real(np.fft.ifft2(np.fft.fft2(g)*np.exp(-((f-q)/w)**2))); out = out+np.clip(a/a.std(), -2.2, 2.2)*k
    I = np.asarray(Image.fromarray(np.tile(out, (3, 3)).astype(np.float32)).resize((p.I[0].size[0]*3//1, p.I[0].size[1]*3//1), Image.BICUBIC)); h, w = p.I[0].size[::-1]; return A(*base)*(1+much*I[h:2*h, w:2*w])[..., None]
def put_(p, C): p.I[0] = Image.fromarray(np.clip(C, 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
SUEDE_SIZE = ((.05, .03, .6), (.20, .10, .6)); SUEDE_ = (47, 45, 44); RIB = 24.
def ribpic(p):
    """Three soft ribs of the seat's suede, 24 mm each, a sewn valley between them."""
    C = nap(p, SUEDE_, .10, SUEDE_SIZE, 4); h = C.shape[0]; v = ((p.h-(np.arange(h)+.5)/h*p.h) % RIB)/RIB; e = np.minimum(v, 1-v)*2; k = .60+.44*np.sqrt(np.clip(1-(1-np.clip(e/.55, 0, 1))**2, 0, 1)); k = k+.16*np.exp(-((v-.74)/.16)**2)-.40*np.exp(-(np.minimum(v, 1-v)/.035)**2); put_(p, C*k[:, None, None])
def suedepic(p): put_(p, nap(p, SUEDE_, .13, SUEDE_SIZE, 7))
def plainpic(p): put_(p, nap(p, (40, 40, 42), .11, ((.17, .05, 1.),), 5))
def hidepic(p): put_(p, nap(p, (29, 28, 28), .16, ((.10, .04, .7), (.24, .08, .5)), 11))
def brushpic(p):
    """Brushed aluminium: fine lines along the dash, a soft broad shine that wanders from the vents to the right end."""
    w, h = p.I[0].size; g = np.random.default_rng(6).normal(size=(h, w)); f = np.fft.fftfreq(w)[None]; n = np.real(np.fft.ifft(np.fft.fft(g, axis=1)*np.exp(-(f/.012)**2), axis=1)); n = n/n.std(); x, y = np.linspace(0, 1, w)[None], np.linspace(0, 1, h)[:, None]
    put_(p, (A(146, 146, 147)*(1+.045*np.clip(n, -2, 2)+.16*np.exp(-((x-.42+.18*y)/.20)**2)-.10*smooth(.6, 1, x)-.10*smooth(.55, 1, y))[..., None]))
def btn(p, x, y, w, h, t=None, size=2.7, ic=None, col=KEYC, fg=WHITE_, font='narrow'):
    p.box(x-.4, y-.4, x+w+.4, y+h+.4, (7, 7, 8), .5, rad=1.); p.box(x, y, x+w, y+h, col, .45, rad=.8); p.line([(x+.8, y+.35), (x+w-.8, y+.35)], .3, tuple(min(255, int(i*1.7)) for i in col))
    if t: p.text(x+w/2, y+h/2, t, size, fg, font)
    if ic: icon(p, ic, x+w/2, y+h/2, min(h*.6, w*.5), fg, .45)
def alu(p, x0, y0, x1, y1, rad=1.2):
    p.box(x0, y0, x1, y1, (176, 177, 180), .34, 1, rad=rad); p.soft(x0+1, y0+.6, x1-1, y0+(y1-y0)*.3, (214, 215, 218), 1.6, .8); p.soft(x0+1, y1-(y1-y0)*.22, x1-1, y1, (140, 141, 145), 1.6, .7)
def ang(v, t): return np.interp(v, [q[0] for q in t], [q[1] for q in t])
DW, DH, DX, DY, DR = 300, 122, 90, 63, 46.5                                                  # the picture; the dials' middles left and right, their height, their radius
SUBX, SUBY, SUBR = 23.5, 21., 14.5                                                           # the small dial inside each big one
def dials(p):
    p.box(0, 0, p.w, p.h, (8, 8, 9), .5)
    for s in (-1, 1):
        x, y = p.w/2+s*DX, DY; T = SPEED if s < 0 else REVS; p.dot(x, y, DR+6, (15, 15, 17), .5); p.dot(x, y, DR, (12, 12, 14), .45)
        dv = lambda v, r: A(x, y)+A(np.sin(rad(ang(v, T))), -np.cos(rad(ang(v, T))))*r
        for r, w, col in ((DR+1.1, 2.6, (150, 151, 154)),):                                  # the silver band outside the scale, broad on the outer side
            p.arc(x, y, r, *( (-165, 60) if s < 0 else (30, 172)), w, col, .3, .85)
        for v in (np.arange(0, 321, 10) if s < 0 else np.arange(0, 8.01, .5)): big = v % 20 == 0 if s < 0 else v == int(v); p.line([dv(v, DR-.6), dv(v, DR-(4.6 if big else 3.))], .9 if big else .55, WHITE_)
        if s > 0: p.arc(x, y, DR-1.6, ang(6.3, T), 87, 2.2, RED_)
        for v in (range(0, 321, 20) if s < 0 else range(9)): q = dv(v, DR-(9.4 if s < 0 else 8.8)); p.text(*q, str(v), 3.2 if s < 0 else 5.8, WHITE_, 'din')
        p.text(*((x+33, y+7.6, 'km/h', 2.5) if s < 0 else (x+33.5, y+6.6, 'x1000', 2.1)), WHITE_, 'din')
        p.dot(x, y, 23.2, (150, 152, 156), .3, .9); p.dot(x, y, 22.3, (17, 18, 20), .28)
        for i in np.arange(-22, 22, 4.4):                                                    # woven carbon, as in the real dials: short slanting strokes, broad and soft
            for j in np.arange(-22, 22, 8.8):
                a, b = i+(j/8.8 % 2)*2.2, j
                if np.hypot(a, b) < 19.5: p.poly([(x+a-2, y+b-2.1), (x+a+2.2, y+b-3.6), (x+a+2.2, y+b+2.1), (x+a-2, y+b+3.6)], (40, 41, 44), .24)
        fx, fy = x+SUBX, y+SUBY; p.dot(fx, fy, SUBR, (150, 152, 156), .3, .85); p.dot(fx, fy, SUBR-.6, (11, 11, 13), .45)
        for v, t in ((0, '0'), (.5, '1/2'), (1, '1')) if s < 0 else ((0, '40'), (.5, '80'), (1, '120')):
            q = rad(180+180*v); d = A(np.sin(q), -np.cos(q)); p.line([A(fx, fy)+d*(SUBR-1), A(fx, fy)+d*(SUBR-3.4)], .8, WHITE_); p.text(*(A(fx, fy)+d*(SUBR-6)), t, 2.7, WHITE_, 'din')
        icon(p, 'pump' if s < 0 else 'temp', fx+7.4, fy-.4, 4.6, WHITE_, .5)
        if s > 0: p.arc(fx, fy, SUBR-1.7, 2, 30, 1.6, RED_); d = A(np.sin(rad(-62)), -np.cos(rad(-62))); p.line([A(fx, fy)-d*2, A(fx, fy)+d*10.6], 1.4, (232, 60, 66)); p.dot(fx, fy, 3.2, (176, 178, 182), .3, .9)
    X = p.w/2; p.poly([(X-35, 5), (X+35, 5), (X+30, 25), (X-30, 25)], (158, 160, 164), .3, .9); p.poly([(X-33.4, 6.3), (X+33.4, 6.3), (X+29, 23.8), (X-29, 23.8)], (8, 8, 14), .12)
    for i, t in enumerate('PRND'): p.text(X-13+i*7.6, 15, t, 5, (214, 218, 226), 'din')
    p.frame(X-16.6, 10.6, X-9.4, 19.4, .6, (214, 218, 226), rad=.8)
    p.box(X-34, 30, X+34, 104, (9, 9, 11), .3, rad=2); p.box(X-28.6, 33, X+28.6, 100, (13, 13, 24), .15, rad=1.4); p.soft(X-27, 60, X+27, 82, (96, 90, 104), 6, .8); p.line([(X-27, 60), (X+27, 60)], .35, (150, 148, 160)); p.poly([(X-6, 60), (X+6, 60), (X+17, 82), (X-17, 82)], (34, 32, 46))
    p.box(X-15, 40, X+15, 58, (26, 26, 34), .15, rad=1.6); p.frame(X-15, 40, X+15, 58, .4, (120, 120, 130), rad=1.6); p.text(X, 45.4, '4.7 km', 4.2, (232, 234, 238), 'din'); p.line([(X-13, 49.6), (X+13, 49.6)], .4, RED_); p.text(X, 53.8, '6053', 4.2, (232, 234, 238), 'din'); p.text(X-26.6, 94, '26.5°C', 4, (232, 234, 238), 'din', 'lm')
def headunit(p):
    """222 x 78 mm: keys left and right, piano black in the middle."""
    p.box(0, 0, p.w, p.h, (23, 24, 26), .5)
    for j, r in enumerate((('RADIO', 'DISC'), ('NAVI', 'TEL'), (None, 'SYS'), (None, None))):
        for i, t in enumerate(r): btn(p, 2+i*24.6, 5+j*17.6, 23, 13.4, t, 3.6)
    p.arc(13.8, 69, 5, -65, 65, 1.9, (206, 38, 34)); p.arc(38, 64.4, 5, 150, 250, 1.9, (60, 186, 76)); p.poly([(10, 44), (14, 44), (17, 41), (17, 50), (14, 47), (10, 47)], WHITE_); btn(p, 53, 5, 25, 9.6); p.dot(64, 9.8, 1.6, WHITE_); btn(p, 154, 5, 23, 9.6, 'CLEAR', 3.2)
    p.box(53, 17, 177, 76, (7, 7, 8), .10, rad=1.5); p.box(81, 4, 152, 15, (4, 4, 5), .12); p.box(85, 8.6, 148, 10.2, (0, 0, 0), .5)
    for i in range(12): btn(p, 180+(i % 3)*14, 5+(i//3)*17.6, 12.6, 13.4, '123456789*0#'[i], 4.6)
def row7(p):
    """182 x 17 mm: seven dark keys under the head unit."""
    p.box(0, 0, p.w, p.h, (12, 12, 13), .5)
    for i in range(7):
        x = .6+i*26; btn(p, x, .6, 24.8, p.h-1.2); cx, y = x+12.4, p.h/2+.6
        if i == 3: icon(p, 'hazard', cx, y, 9, (214, 40, 34), 1.2)
        elif i in (0, 6): p.line([(cx-3, y-4.6), (cx-1.4, y+2.8), (cx+3.6, y+2.8)], 1.1, WHITE_); [p.line([(cx+.6+k*2, y-3.4), (cx+1.1+k*2, y-.4)], .6, WHITE_) for k in range(2)]
        elif i == 2: icon(p, 'car', cx, y-1.6, 8, WHITE_, .6); p.text(cx, y+3.8, 'OFF', 2.8, WHITE_, 'narrow')
        elif i == 4: p.text(cx, y, 'ECO', 4, WHITE_, 'narrow')
def clima(p):
    """168 x 50 mm: two turning knobs with their keys, two rows of keys on black."""
    p.box(0, 0, p.w, p.h, (15, 15, 17), .35, rad=6)
    for i, (t, ic) in enumerate(((None, 'front'), (None, 'fan'), ('MODE', None), (None, 'recirc'))): btn(p, 43+i*20.8, 4, 19.6, 11, t, 3.4, ic)
    for i, (t, ic) in enumerate(((None, 'rear'), (None, 'fan'), ('MODE', None), ('A/C', None))): btn(p, 43+i*20.8, 35, 19.6, 11, t, 3.4, ic)
    p.box(42.6, 17.4, 125.4, 32.6, (5, 5, 6), .1, rad=1); p.text(54, 25, '21.0', 5.4, (206, 210, 214), 'din'); p.text(114, 25, '21.0', 5.4, (206, 210, 214), 'din')
    for s in (-1, 1):
        x, y = 84+s*62, 26; p.dot(x, y, 22, (9, 9, 10), .4); p.poly([(x-14, 5.6), (x-9, 3), (x-9.6, 6.6)], (60, 130, 220)); p.poly([(x+14, 5.6), (x+9, 3), (x+9.6, 6.6)], (222, 60, 40))
        p.dot(x, y, 15, (27, 27, 30), .45); p.line([(x-14.6, y), (x+14.6, y)], .5, (8, 8, 9)); [p.text(x, y+d, t, 3.9, WHITE_, 'narrow') for d, t in zip((-5.4, 5.6), (('AUTO', 'ZONE') if s < 0 else ('OFF', 'MAX')))]
def gate(p):
    """62 x 74 mm: the hollow the short lever stands in: letters on the driver's side, P behind."""
    p.box(0, 0, p.w, p.h, (22, 22, 24), .4, rad=3); p.box(1.4, 6, 17, 68, (7, 7, 8), .12, rad=1.5); [p.text(9.2, y, t, 6.4, WHITE_, 'din') for t, y in (('R', 14), ('N', 28), ('D', 42))]; p.text(5.6, 56, 'C', 3.6, WHITE_, 'din'); p.text(12.8, 56, 'M', 3.6, WHITE_, 'din'); p.dot(9.2, 62, 2.4, (120, 122, 126)); alu(p, 19, 4, 60, 70, 3); p.box(20.6, 50, 58.4, 68.4, (58, 59, 62), .4, 1, rad=2); p.box(21.4, 50.8, 57.6, 67.6, (170, 171, 174), .32, 1, rad=1.6); p.text(39.5, 59.4, 'P', 9.5, (48, 49, 52), 'din')
def ctl(p):
    """62 x 86 mm: the plate of the turning knob with its two keys in front."""
    p.box(0, 0, p.w, p.h, (24, 24, 26), .35, rad=9); btn(p, 4, 5, 26, 20, 'BACK', 4.2); btn(p, 32, 5, 26, 20, 'CLR', 4.2)
def seatsw(p):
    """112 x 50 mm: seat switches on their dark plate; the raised ones are pieces of their own."""
    p.box(0, 0, p.w, p.h, (24, 24, 26), .5)
    for i, t in enumerate('M123'): btn(p, 9+i*10.6, 8, 10, 10.6, t, 4.6, font='din')
def lights(p):
    X = p.w/2; p.box(0, 0, p.w, p.h, (20, 20, 22), .5); p.text(X, 6.4, 'AUTO', 3.4, WHITE_, 'narrow'); [p.text(X+np.sin(rad(a))*17.6, X-np.cos(rad(a))*17.6, t, 3.6, WHITE_, 'din') for a, t in ((-58, 'P'), (-92, '0'))]; icon(p, 'beam', X+15, X-9.4, 6, WHITE_); icon(p, 'beam', X+17.6, X+3, 5, (90, 220, 90)); p.dot(X, X, 11, (12, 12, 13), .5)
def win4(p):
    """140 x 48 mm: four window switches, the mirror's round pad, lock keys (front = right)."""
    p.box(0, 0, p.w, p.h, (23, 23, 25), .4, rad=4); btn(p, 3, 6, 11, 36)
    for x in (18, 54): p.box(x, 5, x+33, 43, (6, 6, 7), .5, rad=2); [(p.box(x+1, y, x+16.4, y+17.4, KEYC, .45, rad=1), icon(p, 'window', x+8.7, y+8.7, 8.4, WHITE_, .8)) for y in (6, 24.6)]
    p.dot(103, 24, 13.6, (150, 151, 155), .34, 1); p.dot(103, 24, 12.4, KEYC, .4); [icon(p, i, 103+a, 24+b, 4, WHITE_) for i, a, b in (('up', 0, -7.6), ('down', 0, 7.6), ('left', -7.6, 0), ('right', 7.6, 0))]; btn(p, 121, 6, 16, 17); btn(p, 121, 25, 16, 17); [p.frame(126, y, 132, y+6, .6, WHITE_, rad=.8) for y in (11.6, 30.6)]
def win1(p): p.box(0, 0, p.w, p.h, (20, 20, 22), .4, rad=3); p.box(3, 3, p.w-3, p.h-3, (6, 6, 7), .5, rad=2); p.box(p.w/2, 4, p.w-4, p.h-4, KEYC, .45, rad=1.4); icon(p, 'window', p.w*.72, p.h/2, 7.6, WHITE_, .7)
def over(p):
    """200 x 120 mm: the roof console: grille, reading lamps, keys, the cover of the sun roof's switch."""
    p.box(0, 0, p.w, p.h, (30, 30, 32), .55, rad=16); p.box(10, 8, p.w-10, 74, (22, 22, 24), .6, rad=8); [p.box(x, 14, x+40, 66, (150, 148, 140), .3, rad=8) for x in (16, p.w-56)]; btn(p, 66, 18, 30, 19); btn(p, 104, 18, 30, 19); btn(p, 104, 40, 30, 19, 'OFF', 4); btn(p, 66, 40, 30, 19); [icon(p, 'car', x, 27.4, 11, WHITE_, .7) for x in (81, 119)]; p.box(76, 82, 124, 108, (12, 12, 13), .4, rad=4); p.box(80, 86, 120, 104, KEYC, .45, rad=3)
def seam_(base, th):
    """Two red rows of thread beside a sewn joint, 100 x 9.4 mm (18 stitches each)."""
    def d(p): p.box(0, 0, p.w, p.h, base, .62); p.box(0, 4.3, p.w, 5.1, tuple(int(i*.4) for i in base), .7); [p.line([(x+.9, y), (x+4.5, y+.12)], 1., th, .7) for y in (2.3, 7.1) for x in np.arange(0, 100, 5.5556)]
    return d
def one_(base, th):
    def d(p): p.box(0, 0, p.w, p.h, base, .62); [p.line([(x+.9, 2.4), (x+4.5, 2.5)], 1., th, .7) for x in np.arange(0, 100, 5.5556)]
    return d
def meshpic(p):
    """Loudspeaker cloth: fine, soft, no dots that could look like a code."""
    put_(p, nap(p, (25, 25, 27), .22, ((.36, .05, 1.),), 9))
def pictures(s):
    s.put('dials', DW, DH, dials, 2.05); s.put('unit', 222, 78, headunit, 1.95); s.put('row7', 182, 17, row7, 1.9); s.put('clima', 168, 50, clima, 2.2); s.put('gate', 62, 74, gate, 2.1); s.put('ctl', 62, 86, ctl, 1.5); s.put('seatsw', 112, 50, seatsw, 1.9); s.put('lights', 44, 44, lights, 2.); s.put('win4', 140, 48, win4, 1.7); s.put('win1', 34, 24, win1, 1.9); s.put('over', 200, 120, over, 1.05)
    s.put('ribs', 76, 72, ribpic, 2.5, r=.86); s.put('suede', 90, 90, suedepic, 1.7, r=.88); s.put('plain', 90, 90, plainpic, 1.7, r=.66); s.put('hide', 90, 90, hidepic, 1.7, r=.42); s.put('brush', 734, 138, brushpic, .9, r=.36, m=1); s.put('seam', 100, 9.4, seam_((33, 33, 34), (222, 48, 40)), 2.6); s.put('seam1', 100, 4.8, one_((33, 33, 34), (222, 48, 40)), 2.6); s.put('mesh', 60, 60, meshpic, 1.4, r=.8)
    import bentz_wheel29_pics as WP                                                          # the steering wheel (29 Dec)
    s.put('padL', 50, 34, WP.signs('L'), 2.8); s.put('padR', 50, 34, WP.signs('R'), 2.8)
    WP.patch(s, 'whl', 384, 248, dict(cushion=(0, 0, 168, 248, WP.cushion(83.5, 123, horn=(51, 19))), badge=(172, 0, 176, 176, WP.badge), sewing=(172, 180, 160, 36, WP.sewing((178, 42, 36), (35, 35, 36))), silver=(352, 0, 32, 64, WP.silver)))
    WP.one(s, 'holes', 128, 128, WP.holes); WP.one(s, 'back', 60, 30, WP.small('back')); WP.one(s, 'talk', 60, 30, WP.small('talk')); return s.pack()
