"""Pleiad ZC6 (the 2012 rear-drive coupe, first generation, home market, 6-speed manual, black leather and suede with red seams), driver on the right.
Studied 27 Dec 2026 from photos of the real car (links in the vault note "inside pleiad_zc6"). All numbers in metres."""
from kit import *
ID = 'pleiad_zc6'
DASH, LOW, FACE, HIDE, ALC, ROOF, PILLAR, FLOOR, HOLE = (37, 37, 40), (30, 30, 32), (33, 33, 35), (47, 48, 53), (13, 12, 14), (34, 34, 37), (38, 38, 42), (15, 15, 17), (9, 9, 10)
RED, SILVER, SCALE, GLOW, WARM = (200, 30, 40), (203, 206, 210), (240, 226, 228), (255, 58, 40), (222, 72, 62)

# ---------------------------------------------------------------- the one picture (no maker's marks, no codes, no long numbers)
def pictures(s):
    def dials(p):                                                                        # 280 x 122 mm: speed left, revs in the middle, fuel and water right
        X, Y = 140, 61; p.box(0, 0, p.w, p.h, (7, 7, 8), .6)
        for cx, cy, R in ((X-86.6, Y+15, 45), (X+100, Y+10, 42)): p.dot(cx, cy, R, (10, 10, 11)); p.ring(cx, cy, R, .8, (24, 25, 27))
        p.dot(X, Y, 54, (9, 9, 10)); tick = lambda cx, cy, a, R0, R1, w, c: p.line([(cx+np.sin(np.radians(a))*r, cy-np.cos(np.radians(a))*r) for r in (R0, R1)], w, c)
        cx, cy, f = X-86.6, Y+15, lambda k: 138+.943*k
        for k in range(0, 261, 2): big = k % 20 == 0; tick(cx, cy, f(k), 40, 35.2 if big else 37.4 if k % 10 == 0 else 38, .95 if big else .42, SCALE)
        p.arc(cx, cy, 40, f(0), f(260), .5, SCALE)
        for k in range(0, 261, 20): a = np.radians(f(k)); p.text(cx+np.sin(a)*30.6, cy-np.cos(a)*30.6, str(k), 3.3, SCALE, 'plain')
        p.text(cx+2, cy-22.5, 'km/h', 2.7, SCALE, 'din'); f = lambda r: -137.5+22.85*r
        for k in range(0, 91): big = k % 10 == 0; tick(X, Y, f(k/10), 48, 42 if big else 44.6 if k % 5 == 0 else 45.4, 1.3 if big else .5, SCALE if k < 74 else (190, 24, 26))
        p.arc(X, Y, 48, f(0), f(7.4), .55, SCALE); [p.arc(X, Y, 45.8, f(a), f(b), 3.8, (172, 20, 22)) for a, b in ((7.44, 7.94), (8.06, 8.46), (8.54, 8.95))]; p.arc(X, Y, 48, f(7.4), f(9), .8, (190, 24, 26))
        for k in range(10): a = np.radians(f(k)); p.text(X+np.sin(a)*37.2, Y-np.cos(a)*37.2, str(k), 5.8, SCALE, 'plain')
        p.text(X, Y-30, 'x1000r/min', 2.5, SCALE, 'din'); p.box(X+15.2, Y-1.8, X+44.8, Y+16.4, (24, 7, 8), .14); p.box(X-13.4, Y+26.6, X+34.2, Y+46, (24, 7, 8), .14); p.text(X-9, Y+42.6, 'ODO', 2.3, (150, 40, 36), 'narrow')
        cx, cy = X+99.4, Y+3.8; p.arc(cx, cy, 22, 0, 90, .45, SCALE); [tick(cx, cy, a, 22, 18 if i in (0, 4) else 19.6, 1.1 if i in (0, 4) else .6, (226, 34, 32) if i == 4 else SCALE) for i, a in enumerate((0, 22.5, 45, 67.5, 90))]; p.text(cx, cy-27.4, 'F', 4.4, SCALE, 'din'); p.text(cx+27, cy, 'E', 4.4, WARM, 'din'); icon(p, 'pump', cx+19.4, cy-18, 5.4, WARM)
        cx, cy = X+98.6, Y+31.4; p.arc(cx, cy, 20.6, 90, 180, .45, SCALE); [tick(cx, cy, a, 20.6, 17 if a in (90, 180) else 18.6, 1.1 if a in (90, 180) else .6, SCALE) for a in (112, 135, 158, 180)]; [tick(cx, cy, a, 20.6, 16.4, 1.1, (206, 22, 26)) for a in (89, 96)]; p.text(cx+27.4, cy, 'H', 4.4, WARM, 'din'); p.text(cx, cy+25.6, 'C', 4.4, WARM, 'din'); icon(p, 'temp', cx+18, cy+17, 5.4, WARM)
    s.put('dials', 280, 122, dials, 2.5)
    def noise(p, a, seed=4, lo=0.):                                                      # a little life in an even colour
        g = np.random.default_rng(seed); W, H = p.I[0].size; q = np.asarray(p.I[0]).astype(float); n = np.asarray(Image.fromarray(g.normal(0, 1, (max(2, H//5), max(2, W//5))).astype(np.float32)).resize((W, H), Image.BICUBIC)); m = np.asarray(Image.fromarray(g.normal(0, 1, (H//90+2, W//90+2)).astype(np.float32)).resize((W, H), Image.BICUBIC)); p.I[0] = Image.fromarray(np.clip(q*(1+a*n+lo*m)[..., None], 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
    s.put('panel', 670, 122, lambda p: noise(p, .007, 7, .007), .62, col=SILVER, r=.40, m=.35); s.put('sil', 12, 12, lambda p: noise(p, .008), 2., col=(192, 195, 198), r=.38, m=.45); s.put('ndl', 8, 8, lambda p: None, 2., col=(255, 44, 34)); s.put('steel', 12, 12, lambda p: noise(p, .02), 2., col=(168, 170, 173), r=.34, m=.6)
    def nav(p):                                                                          # double-height unit: sleeping glass, the game draws the map on it
        p.box(0, 0, p.w, p.h, (13, 13, 14), .22); p.frame(.8, .8, p.w-.8, p.h-.8, .5, (46, 47, 50), .4, rad=2); p.box(28, 9, 168, 83, (6, 6, 7), .12, rad=1.5)
        for i, t in enumerate(('HOME', 'MAP', 'AUDIO', 'BACK')): p.box(5, 11+i*18, 23, 25+i*18, (25, 25, 27), .4, rad=1.2); p.text(14, 18+i*18, t, 2.9, DIMW, 'narrow')
        for i, t in enumerate(('SEEK', 'SEEK', 'DISP', 'MENU')): p.box(173, 11+i*18, 191, 25+i*18, (25, 25, 27), .4, rad=1.2); p.text(182, 18+i*18, t, 2.9, DIMW, 'narrow')
        p.box(34, 91, 162, 94.5, (4, 4, 5), .3, rad=1.6); p.text(182, 93, 'OPEN', 2.4, (110, 111, 114), 'narrow')
    s.put('nav', 196, 102, nav, 1.9)
    def strip(p):                                                                        # clock, hazard (its own button), passenger bag
        p.box(0, 0, p.w, p.h, (15, 15, 16), .3); p.frame(.6, .6, p.w-.6, p.h-.6, .4, (36, 36, 39), .4, rad=2); p.box(46, 9, 96, 26, (12, 6, 6), .12, rad=1); [(p.text(17+i*14, 12, t, 3, DIMW, 'narrow'), p.box(13+i*14, 17, 21+i*14, 22, (30, 30, 33), .5, rad=1)) for i, t in enumerate('HM')]
        p.text(186, 13, 'PASSENGER AIRBAG', 3, (128, 129, 132), 'narrow'); p.text(176, 21, 'OFF', 3, (66, 40, 36), 'narrow'); p.text(196, 21, 'ON', 3, (66, 52, 36), 'narrow')
    s.put('strip', 236, 35, strip, 1.9)
    def leaf(p):                                                                         # the pressed pattern of the middle panel: soft slanted scales
        for j, y in enumerate(np.arange(0, p.h+4, 3.4)):
            for x in np.arange(-4+(j % 2)*3.6, p.w+4, 7.2): p.line([(x, y+1.5), (x+3.4, y-.6), (x+6.4, y+1.3)], .7, (40, 40, 43)); p.line([(x+.4, y+2.2), (x+3.4, y+.2), (x+6.2, y+2.)], .6, (14, 14, 15))
    s.put('leaf', 262, 214, leaf, 1.15, col=(25, 25, 27), r=.52)
    def well(k):
        def f(p):
            p.box(0, 0, p.w, p.h, (15, 15, 17), .3); p.box(12, 9, 46, 23, (13, 6, 6), .12, rad=2); p.arc(29, 38, 19.5, -125, 125, .5, (78, 79, 82))
            if k == 0: seg7(p, 17.5, 11, '25.0', 9.4, GLOW, .15); p.text(10, 27.5, 'TEMP', 2.8, DIMW, 'narrow')
            if k == 2: seg7(p, 17.5, 11, '22.5', 9.4, GLOW, .15); p.text(48, 27.5, 'TEMP', 2.8, DIMW, 'narrow')
            if k == 1: icon(p, 'fan', 9, 28, 5, DIMW)
        return f
    for k in range(3): s.put('well%d' % k, 58, 58, well(k), 2.1)
    def cap(k):
        def f(p):
            p.box(0, 0, 22, 22, (21, 21, 23), .45)
            if k == 0: p.box(7.4, 4, 14.6, 5.6, (40, 30, 12), .4); p.text(11, 9, 'FRONT', 2.6, LIT, 'narrow'); icon(p, 'front', 11, 14.2, 7, LIT, .55)
            if k == 1: icon(p, 'face', 11.6, 11.5, 11, LIT, .8)
            if k == 2: p.text(11, 11, 'AUTO', 4.4, LIT, 'narrow')
        return f
    for k in range(3): s.put('cap%d' % k, 22, 22, cap(k), 2.6)
    def tog(p):
        for i, t in enumerate(('REAR', 'A/C', None, 'DUAL', 'OFF')):
            x = 16+i*32; p.box(x-15.6, .4, x+15.6, 10.2, (20, 20, 22), .45, rad=1)
            if i in (1, 3): p.dot(x-11, 4, 1.1, (255, 190, 40))
            if t: p.text(x+(5 if i == 0 else 1), 5.4, t, 3.8, LIT, 'narrow')
            if i == 0: icon(p, 'rear', x-8, 5.3, 7, LIT, .5)
            if i == 2: icon(p, 'recirc', x, 5.3, 10, LIT, .55)
    s.put('tog', 160, 10.6, tog, 2.3)
    s.put('start', 36, 36, lambda p: (p.box(0, 0, 36, 36, (17, 17, 19), .35), p.text(18, 11, 'ENGINE', 3.6, (214, 70, 74), 'narrow'), p.text(18, 17.4, 'START', 4.4, (214, 70, 74), 'narrow'), p.text(18, 24, 'STOP', 4.4, (214, 70, 74), 'narrow')), 2.4)
    s.put('haz', 26, 22, lambda p: (p.box(0, 0, 26, 22, (196, 24, 28), .32), icon(p, 'hazard', 13, 12.4, 13, (240, 236, 232), .9)), 2.4)
    def tsw(p):                                                                          # silver keys behind the lever
        p.box(0, 0, p.w, p.h, (18, 18, 20), .5); D_ = (30, 31, 34)
        for x0, y0, x1, y1 in ((0, 0, 25, 24), (26, 0, 50, 11.6), (26, 12.4, 50, 24), (51, 0, 76, 24)): p.box(x0+.3, y0+.3, x1-.3, y1-.3, (164, 167, 171), .36, .5, rad=.8)
        icon(p, 'car', 12.5, 8, 9, D_, .7); p.line([(9, 13), (11, 11), (13, 13), (15, 11)], .6, D_); p.text(12.5, 18, 'OFF', 3.6, D_, 'narrow'); p.text(38, 5.8, 'SPORT', 3.4, D_, 'narrow'); p.text(38, 18.2, 'SNOW', 3.4, D_, 'narrow'); p.text(63.5, 8.6, 'VSC', 3.6, D_, 'narrow'); p.text(63.5, 15.6, 'SPORT', 3.6, D_, 'narrow')
    s.put('tsw', 76, 24, tsw, 2.3)
    def heat(p): p.box(0, 0, p.w, p.h, (22, 22, 24), .42); p.text(4.5, 6, 'HI', 2.8, LIT, 'narrow'); p.text(4.5, 29, 'LO', 2.8, LIT, 'narrow'); p.line([(8, 24), (8, 14), (10, 9), (13, 10), (12, 18), (18, 20), (18, 25), (8, 24)], .8, LIT); [p.line([(14+i*2.4, 15), (15+i*2.4, 13), (13.6+i*2.4, 11), (14.6+i*2.4, 9)], .55, LIT) for i in range(3)]; p.box(5, 17, 6, 20, (255, 160, 40))
    s.put('heat', 22, 35, heat, 2.)
    s.put('st_light', 36, 11, lambda p: (p.box(0, 0, p.w, p.h, (24, 24, 26), .55), icon(p, 'beam', 28, 5.5, 7, LIT, .6), p.text(12, 3.6, 'OFF   AUTO', 2.6, DIMW, 'narrow'), p.line([(3, 6.4), (21, 6.4)], .4, DIMW)), 2.)
    s.put('st_wipe', 36, 11, lambda p: (p.box(0, 0, p.w, p.h, (24, 24, 26), .55), icon(p, 'wiper', 7, 5.5, 7, LIT, .6), p.text(22, 3.4, 'INT  LO  HI', 2.6, DIMW, 'narrow'), p.line([(14, 6.4), (31, 6.4)], .4, DIMW), p.text(22, 8.8, 'MIST', 2.3, DIMW, 'narrow')), 2.)
    def key_(p, k):
        p.box(0, 0, p.w, p.h, (25, 25, 27), .42, rad=1)
        if k == 'auto': p.text(p.w/2, 6, 'AUTO', 4, LIT, 'narrow'); p.box(1, 10, p.w-1, 11, (12, 12, 13), .5)
        elif k == 'lock': icon(p, 'lock', p.w*.3, p.h/2, 7, LIT, .7); icon(p, 'lock', p.w*.7, p.h/2, 7, LIT, .7)
        elif k == 'win': icon(p, 'window', p.w/2, p.h/2, 9, LIT, .7); p.line([(p.w*.2, p.h*.2), (p.w*.8, p.h*.8)], .7, LIT)
        elif k == 'fold': p.line([(6, 5), (12, 5), (13, 11), (7, 11), (6, 5)], .7, LIT); p.line([(9, 11), (9, 15)], .7, LIT)
        elif k == 'boot': icon(p, 'car', p.w/2, p.h/2, 13, LIT, .9)
        elif k == 'dim': icon(p, 'beam', p.w/2, p.h/2, 9, LIT, .8)
    for k, w, h in (('auto', 20, 22), ('lock', 22, 18), ('win', 18, 18), ('fold', 18, 18), ('boot', 26, 16), ('dim', 18, 16)): s.put('k_'+k, w, h, lambda p, k=k: key_(p, k), 1.9)
    def weave(p):                                                                        # speaker cloth and the door's insert: fine crossed threads
        for i, y in enumerate(np.arange(0, p.h, 1.9)): p.line([(0, y), (p.w, y)], .8, (14, 14, 15))
        for x in np.arange(0, p.w, 1.9): p.line([(x, 0), (x, p.h)], .5, (33, 33, 36))
    s.put('grille', 100, 100, weave, 1.5, col=(25, 25, 27), r=.8)
    def fabric(p):
        for x in np.arange(-p.h, p.w, 3.2): p.line([(x, p.h), (x+p.h*.6, 0)], .6, (30, 30, 33))
        for j, y in enumerate(np.arange(3, p.h, 6)): p.line([(0, y), (p.w, y)], .5, (37, 34, 37))
        noise(p, .05)
    s.put('fabric', 180, 60, fabric, 1.1, col=(23, 23, 25), r=.85); s.pack()
    for k in ('sil', 'ndl', 'steel'): u = s.uv[k]; s.sws[k] = ((u[0]+u[2])/2, (u[1]+u[3])/2)
    return s

# ---------------------------------------------------------------- small helpers this car needs
def stitch(c, part, P, nrm, step=.0085, L=.0068, w=.0019, lift=.0012, col=RED, turn=0):
    """A sewn seam: little threads along the line P, lying on a surface with the direction nrm (one, or one per point)."""
    P = np.asarray(P, float); N = np.broadcast_to(np.asarray(nrm, float), P.shape); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; t = np.arange(step/2, s[-1], step); f = lambda Q: np.stack([np.interp(t, s, Q[:, i]) for i in range(3)], 1)
    n = unit(f(N)); d = unit(f(np.gradient(P, axis=0))); d = unit(d-n*(d*n).sum(1, keepdims=True)); q = np.cross(n, d); t_ = rad(turn); d, q = d*np.cos(t_)+q*np.sin(t_), q*np.cos(t_)-d*np.sin(t_); a, b, o = d*L/2, q*w/2, f(P)+n*lift; V = np.stack([o-a-b, o+a-b, o+a+b, o-a+b], 1).reshape(-1, 3); k = np.arange(len(t))*4; c.add(part, (V, np.concatenate([np.stack([k, k+1, k+2], 1), np.stack([k, k+2, k+3], 1)])), col, None, 1)
def face(c, name, fr, o, part='Detail', z=0., keep=True, dome=0.):
    """A flat outline with a whole drawing on it, centred."""
    V, F = fill(o); u = c.sheet.uv[name]; w, h = c.sheet.size_m[name]; Z = z+dome*(1-(V**2).sum(1)/max((V**2).sum(1).max(), 1e-9)); c.add(part, (np.c_[V, Z], F, np.stack([u[0]+np.clip(V[:, 0]/w+.5, 0, 1)*(u[2]-u[0]), u[1]+np.clip(V[:, 1]/h+.5, 0, 1)*(u[3]-u[1])], 1)), fr=fr, keep=keep)
def cut(c, name, x0, y0, x1, y1):
    """uv of a piece of a drawing, mm from its upper left."""
    u = c.sheet.uv[name]; w, h = np.array(c.sheet.size_m[name])*1000; return (u[0]+x0/w*(u[2]-u[0]), u[3]-y1/h*(u[3]-u[1]), u[0]+x1/w*(u[2]-u[0]), u[3]-y0/h*(u[3]-u[1]))
def ngon(R, n=8, a=0.): t = np.linspace(0, 2*pi, n, endpoint=False)+a; return np.stack([np.cos(t)*R, np.sin(t)*R], 1)

# ---------------------------------------------------------------- the lines of the dash (x across, y up, z back)
ZW = curve([0, .2, .343, .5, .62, .68, .70], [-.804, -.785, -.753, -.701, -.646, -.602, -.583])                  # where the windscreen starts
YT = curve([-.70, -.68, -.62, -.5, -.343, -.2, -.178, -.12, -.06, 0, .06, .12, .174, .19, .215, .26, .343, .42, .47, .52, .55, .62, .68, .70], [.143, .145, .148, .153, .159, .163, .166, .189, .203, .207, .203, .189, .169, .172, .187, .208, .221, .210, .190, .163, .154, .148, .145, .143])   # its upper edge: vent hood in the middle, dial hood on the right
ZE = curve([-.70, -.68, -.65, -.62, -.56, -.5, -.2, -.178, -.1, 0, .1, .174, .2, .26, .343, .42, .5, .56, .62, .65, .68, .70], [-.284, -.2865, -.291, -.304, -.336, -.350, -.350, -.346, -.336, -.333, -.336, -.347, -.347, -.342, -.335, -.342, -.350, -.338, -.304, -.291, -.2865, -.284])
YLOW = lambda x: np.where(np.asarray(x) < -.18, curve([-.70, -.68, -.62, -.56, -.5, -.18], [.124, .127, .131, .134, .1365, .1375])(x), YT(x)-.0175)
_zl = curve([-.70, -.68, -.65, -.62, -.56, -.5, -.343, -.2, 0, .152], [-.2895, -.292, -.2965, -.3095, -.342, -.361, -.361, -.358, -.357, -.357]); _zt = lambda x: np.where(np.asarray(x) < .156, _zl(x), ZE(x)+.0013)
_zb = curve([-.70, -.68, -.65, -.62, -.56, -.5, -.343, -.2, 0, .152, .16, .2, .26, .343, .42, .5, .56, .62, .65, .68, .70], [-.2855, -.2885, -.2910, -.2975, -.315, -.327, -.319, -.313, -.312, -.312, -.319, -.326, -.329, -.331, -.331, -.329, -.316, -.2975, -.2910, -.2885, -.2855])
def ZF(x, y):
    """The front of the dash: its lower edge stands nearer to you than its upper one."""
    x, y = np.asarray(x, float), np.asarray(y, float); hi = np.where(x < .156, .133, YT(x)-.0150); t = np.clip((hi-y)/(hi-.018), 0, 1.15); return _zt(x)+(_zb(x)-_zt(x))*t+.003*np.sin(pi*np.clip(t, 0, 1))
XV, YV = .5790, .0765                                                                        # the round vents
def gradient(x, y, e=.004): return unit(A(-(ZF(x+e, y)-ZF(x-e, y))/2/e, -(ZF(x, y+e)-ZF(x, y-e))/2/e, 1))

def dash(c, car):
    add = c.add; W0 = Fr((0, 0, 0)); K0 = np.array([0, .05, .16, .32, .5, .66, .8, .92, 1]); base = curve([-.81, -.70, -.60, -.48, -.41, -.33], [.1590, .1655, .1628, .1625, .1590, .158])
    # ---- the upper skin, from the windscreen over the edge
    def sec(x):
        w = float(ZW(abs(x)))+.004-.0030*(1-smooth(.45, .58, abs(x))); ze, yt, l = float(ZE(x)), float(YT(x)), float(YLOW(x)); z = w+(ze-.020-w)*K0; b = base(z); y = b+(yt-base(ze))*smooth(max(w+.03, -.67), ze-.012, z); q = soft([(z[-1], y[-1]), (ze-.001, yt-.001), (ze+.0002, l), (ze-.024, l-.003)], [0, .013, .004, 0], 4); r = np.r_[np.stack([z, y], 1)[:-1], q]; r[:, 1] += .0034*(1-smooth(.45, .58, abs(x)))*smooth(w+.05, w, r[:, 0]); e = smooth(.655, .688, abs(x)); r[:, 1] -= .006*e**2*(r[:, 0] > ze-.04); return r
    xs = np.unique(np.round(np.r_[-.686, -.681, -.670, -.65, np.linspace(-.62, -.2, 8), np.linspace(-.185, .185, 15), np.linspace(.2, .52, 14), .55, .585, .62, .65, .670, .681, .686], 4)); S = np.array([sec(x) for x in xs]); X = np.repeat(xs[:, None], S.shape[1], 1); X = X*(1+.038*smooth(-.478, -.52, S[..., 0])*(np.abs(X) > .6)); P = np.stack([X, S[..., 1], S[..., 0]], -1)
    g = flip(grid(P)); add('Hard', g, tone(g[0], DASH, .07, .16, 5), crease=50)
    TOP = lambda x, z: float(np.interp(z, sec(x)[:8, 0], sec(x)[:8, 1]))
    # speaker grilles in the far corners, the slot for the windscreen air
    for s in (-1, 1): o = poly([(s*.655, -.470), (s*.640, -.590), (s*.560, -.635), (s*.525, -.560), (s*.560, -.480)], .018, 3); o = o if s > 0 else o; q = cuts(o, xs=s*np.array([.55, .585, .62]), ys=(-.60, -.55, -.51)); V, F = fill(q); u = c.sheet.uv['grille']; V3 = np.array([[a, TOP(a, b)+.0042, b] for a, b in V]); f3 = (V3, F, np.stack([u[0]+(np.abs(V[:, 0])-.52)/.15*(u[2]-u[0]), u[1]+(V[:, 1]+.64)/.18*(u[3]-u[1])], 1)); add('Detail', f3 if np.cross(*(V3[F[0]][1:]-V3[F[0]][0]))[1] > 0 else flip(f3), crease=60)
    sl = np.array([[[x, TOP(x, z)+.0042, z] for z in (float(ZW(abs(x)))+.030, float(ZW(abs(x)))+.052)] for x in np.linspace(-.40, .40, 15)]); add('Hard', flip(grid(sl)) if np.cross(sl[1, 0]-sl[0, 0], sl[0, 1]-sl[0, 0])[1] < 0 else grid(sl), (17, 17, 18))
    for s in (-1, 1):                                                                        # the ends towards the doors
        r = sec(s*.686); low = lower(s*.686); o = np.r_[r, low[1:]]; V, F = fill(poly(o, 0)); q = (np.c_[np.full(len(V), s*.686), V[:, 1], V[:, 0]], F); t = q[0][F]; n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])[:, 0].sum(); add('Hard', q if n*s > 0 else flip(q), DASH)
    add('Hard', bar(.40, .150, .002, faces='F'), HOLE, Fr((0, .075, -.392)))
    # ---- the front: left panel with its vent, right panel with the dials
    xl = (-.66, -.63, -.60, -.57, -.54, -.5, -.44, -.36, -.28, -.21); o = poly([(-.6835, .006), (-.171, .006), (-.171, float(YLOW(-.18))+.002)]+[(x, float(YLOW(x))+.002) for x in (-.25, -.35, -.45, -.5, -.56, -.62, -.66, -.6835)], [.003, 0, 0]+[0]*7+[.01], 2)
    pr = plate(o, .012, .002, [(circle(.0462, 28, -XV, YV), .004, .001)], xs=xl, ys=(.04, .07, .10), bend=ZF); add('Hard', pr, tone(pr[0], FACE, .07, .12, 6), W0, 50)
    rim = poly([(.206, .0235), (.480, .0235), (.498, .062), (.492, .112), (.460, .160), (.404, .189), (.343, .1985), (.282, .189), (.226, .160), (.194, .112), (.188, .062)], [.016, .016, .02, .04, .05, .06, .06, .06, .05, .04, .02], 3)
    top = [(x, float(YT(x))-.0150) for x in (.6835, .66, .62, .58, .55, .52, .495, .47, .445, .42, .38, .343, .30, .26, .235, .215, .19, .175, .1565)]; o = poly([(.1565, .004), (.6835, .004)]+top, 0); pr = plate(o, .012, .002, [(rim, .006, .004), (circle(.0462, 28, XV, YV), .004, .001)], seg=2, xs=(.2, .25, .3, .343, .39, .44, .49, .52, .55, .58, .61, .64, .67), ys=(.04, .07, .10, .13, .16), bend=ZF); add('Hard', pr, tone(pr[0], FACE, .07, .12, 8), W0, 50)
    # ---- round vents: silver ring, dark drum with its blades
    for s in (-1, 1):
        n = gradient(s*XV, YV); f = Fr.look((s*XV, YV, float(ZF(s*XV, YV))+.0045), n); add('Detail', lathe([(.0408, -.006), (.0418, .0015), (.0440, .0042), (.0480, .0044), (.0512, .0018), (.0520, -.004), (.0516, -.024)], 34), fr=f, sw='sil', crease=50); add('Hard', lathe([(0, -.040), (.0385, -.040), (.0432, -.0040)], 34), HOLE, f)
        for y, w, h, z in ((0, .072, .0105, -.004), (.0185, .064, .0045, -.010), (-.0185, .064, .0045, -.010)): add('Hard', key(w, h, .016, .0018), (31, 31, 33), f.at(0, y, z).turn('x', -8))
        add('Hard', bar(.0060, .070, .010, faces='FLR'), (24, 24, 26), f.at(0, 0, -.016)); [add('Hard', bar(.0016, .070, .006, faces='FLR'), (18, 18, 20), f.at(x, 0, -.022)) for x in (-.022, .022)]; add('Detail', key(.016, .0045, .004, .001), fr=f.at(0, 0, -.0015), sw='satin')
    # ---- the wide silver panel, out of one piece, with the opening for the screen
    o = poly([(-.507, .0275), (-.36, .0195), (-.17, .0180), (.1525, .0180), (.1525, .1305), (-.17, .1310), (-.36, .1315), (-.432, .1235), (-.477, .1000), (-.499, .0620)], [.006, 0, 0, .005, .005, 0, .06, .04, .04, .03], 4); hole = rect(.198, .0995, .005, 2, 0, .0722); u = c.sheet.uv['panel']
    add('Detail', plate(o, .007, .0022, [(hole, .005, .0012)], seg=2, uvbox=(-.51, .012, .16, .134, *u), xs=np.linspace(-.47, .13, 13), ys=(.045, .072, .10), bend=lambda x, y: ZF(x, y)+.0052), (255, 255, 255), W0, 40)
    a = np.arctan2(.045, .115); N = Fr.look((0, .0722, float(ZF(0, .0722))+.0022), (0, np.sin(a), np.cos(a))); din(c, N, 'nav', w=.1965, h=.1045, keys=[(5, 11+i*18, 18, 14) for i in range(4)]+[(173, 11+i*18, 18, 14) for i in range(4)], lip=.0005); c.screen('screen', 'zc6', *on_pic(N.at(0, 0, .0005), .1965, .1045, 28.4, 11.4, 168, 83), glass=False)
    for s in (-1, 1): q = np.array([[(s*x, y, float(ZF(s*x, y))-.0035) for y in (-.004, .010, .024)] for x in (.1480, .165, .182)]); g = grid(q); t = g[0][g[1]]; add('Hard', g if np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])[:, 2].sum() > 0 else flip(g), LOW)
    # ---- the hood in the middle with its two vents
    yl = lambda x: float(YT(x))-.0215; L_ = [.146, .12, .09, .06, .03, 0, -.03, -.06, -.09, -.12, -.146]; lens = poly([(-.150, .1435), (.150, .1435), (.163, .1475)]+[(x, yl(x)) for x in L_]+[(-.163, .1475)], [.006, .006, .004]+[0]*11+[.004], 2)
    o = poly([(-.1705, .1345), (.1705, .1345)]+[(x, float(YT(x))-.0140) for x in (.1705, .15, .12, .09, .06, .03, 0, -.03, -.06, -.09, -.12, -.15, -.1705)], 0); zh = lambda x, y: -.3515+(ZE(x)+.0028+.3515)*np.clip((np.asarray(y)-.1345)/np.maximum(YT(x)-.0140-.1345, .01), 0, 1); add('Hard', plate(o, .010, .002, [(lens, .006, .0035)], seg=2, xs=np.linspace(-.14, .14, 9), bend=zh), DASH, W0, 50)
    l3 = inset(lens, -.0013); a3 = np.c_[l3, zh(lens[:, 0], lens[:, 1])-.0045]; b3 = np.c_[lens[:, 0]*.97, .143+(lens[:, 1]-.143)*.9, np.full(len(lens), -.386)]; add('Hard', flip(grid(np.array([a3, b3]), cv=True)), HOLE); V, F = fill(b3[:, :2]); g = (np.c_[V, np.full(len(V), -.386)], F); add('Hard', g if np.cross(*(g[0][F[0]][1:]-g[0][F[0]][0]))[2] > 0 else flip(g), HOLE)
    for s in (-1, 1):
        for i, y in enumerate((.1500, .1595, .1690, .1785)):
            xx = [x for x in np.linspace(.020, .156, 60) if yl(x) > y+.003 and (x < .150 or y > .147)]
            if len(xx) > 6: m, w = (xx[0]+xx[-1])/2, xx[-1]-xx[0]; add('Hard', bar(w, .0034, .016, faces='FUD'), (33, 33, 35), Fr((s*m, y, -.3535+.0010*i)).turn('x', 12))
        for x in (.045, .07, .095, .12): h = yl(x)-.145; add('Hard', bar(.0018, h, .006, faces='FLR'), (19, 19, 21), Fr((s*x, .1445+h/2, -.372)))
        add('Detail', key(.026, .0050, .006, .0012), fr=Fr((s*.084, .1595, -.3500)).turn('x', 12), sw='satin')
        add('Hard', bar(.0045, .038, .008, .001), DASH, Fr((s*.0075, .1645, -.3445)).turn('x', -14))
    add('Hard', plate(poly([(-.017, .1425), (.017, .1425), (.017, .186), (-.017, .186)], .002), .02, .002), (27, 27, 29), Fr((0, 0, -.3485)))
    # ---- under it: glove box left, knee panel right
    for s, xa in ((-1, (-.686, -.68, -.65, -.60, -.545, -.5415, -.5385, -.535, -.46, -.36, -.26, -.19, -.1665, -.163, -.1595, -.151, -.124, -.1236)), (1, (.1236, .124, .151, .17, .2, .26, .343, .42, .5, .56, .62, .65, .68, .686))):
        Q = np.array([[(x, y, z) for z, y in lower(x)] for x in xa])
        if s < 0: Q[(np.abs(np.array(xa)+.540) < .002) | (np.abs(np.array(xa)+.163) < .001), 2:6, 2] -= .0045
        i_ = np.abs(xa) < .1245; j_ = np.abs(xa) < .1238; Q[j_, :6, 2] -= .055; Q[i_, :6, 0] = np.sign(xa[0])*(np.interp(Q[i_, :6, 1], [-.20, -.13, -.03, .0165], [.1140, .1215, .1345, .1400])+.0086); Q[j_, :6, 0] -= np.sign(xa[0])*.0008; g = flip(grid(Q)); add('Hard', g, tone(g[0], LOW, .06, .14, 3), crease=50)
    o = rect(.086, .024, .004, 2); z, y = lower(-.275)[3]; d = unit(A(0, -(lower(-.275)[2][0]-lower(-.275)[4][0]), lower(-.275)[2][1]-lower(-.275)[4][1])); f = Fr.look((-.275, y, z+.0042), d); add('Hard', plate(o, .006, .0015, [(rect(.074, .015, .003, 2), .003, .0008)]), LOW, f); add('Hard', plate(rect(.073, .014, .003, 2), .003, .001), (36, 36, 39), f.at(0, 0, .0002).turn('x', 7))
    z, y = lower(.585)[3]; f = Fr.look((.585, y+.002, float(np.interp(y+.002, [lower(.585)[4][1], lower(.585)[2][1]], [lower(.585)[4][0], lower(.585)[2][0]]))+.0045), (-.22, -.13, 1)); add('Hard', plate(rect(.112, .034, .004, 2), .008, .002), (27, 27, 29), f)
    for n, x, w, h in (('k_boot', -.034, .026, .016), ('k_dim', .000, .018, .016)): picture(c, n, f.at(x, 0, .0032), w, h, .001, .004, .001)
    add('Hard', lathe_x(.0095, .006, 12), (22, 22, 24), f.at(.030, 0, -.001)); return sec
def lower(x):
    """The dash below the panel, front to floor: (z, y)."""
    z = float(ZF(x, .006))-.0035; k = smooth(.60, .69, abs(x)); return A((z-.012, .0110), (z-.003, .0002), (z-.0008, -.005), (z-.005, -.030), (z-.011, -.060), (z-.030, -.094), (z-.075+.02*k, -.126), (-.47, -.156), (-.526, -.192), (-.538, -.2090), (-.578, -.2190))

def cluster(c):
    """The hollow with the three dials. Its floor is a part of its own (it glows), the needles too."""
    add = c.add; rim = poly([(.206, .0235), (.480, .0235), (.498, .062), (.492, .112), (.460, .160), (.404, .189), (.343, .1985), (.282, .189), (.226, .160), (.194, .112), (.188, .062)], [.016, .016, .02, .04, .05, .06, .06, .06, .05, .04, .02], 3)
    D = Fr.look((.343, .0990, -.4760), (0, np.sin(rad(15)), np.cos(rad(15)))); r2 = inset(rim, -.0013); a3 = np.c_[r2, ZF(rim[:, 0], rim[:, 1])-.0045]; q = rim-[.343, .1125]; flo = np.stack([q[:, 0]*.915, q[:, 1]*.735+.0015], 1); b3 = D(np.c_[flo, np.zeros(len(flo))]); add('Hard', flip(grid(np.array([a3, a3+(b3-a3)*.5, b3]), cv=True)), (20, 20, 22), crease=60)
    u = c.sheet.uv['dials']; W, H = c.sheet.size_m['dials']; V, F = fill(flo); add('Dials', (np.c_[V, np.zeros(len(V))], F, np.stack([u[0]+np.clip(V[:, 0]/W+.5, 0, 1)*(u[2]-u[0]), u[1]+np.clip(V[:, 1]/H+.5, 0, 1)*(u[3]-u[1])], 1)), fr=D, keep=True)
    add('Detail', lathe([(.0547, .0012), (.0550, .0085), (.0558, .0102), (.0569, .0098), (.0576, .0065), (.0578, .0010)], 50), fr=D, sw='chrome', crease=50)
    for i in range(10): a = rad(-137.5+22.85*i); add('Hard', bar(.0024, .0022, .003, faces='FLR'), (12, 12, 13), Fr(D([np.sin(a)*.0568, np.cos(a)*.0568, .0116]), D.x*np.cos(a)-D.y*np.sin(a), D.x*np.sin(a)+D.y*np.cos(a)))
    for cx, cy, R in ((-.0866, -.015, .0450), (.100, -.010, .0420)):                          # the two side cups run behind the middle ring
        t = np.linspace(0, 2*pi, 181); on = np.hypot(cx+np.cos(t)*R, cy+np.sin(t)*R) > .0588; t0 = pi if cx < 0 else 0; w = [k for k in range(1, 180) if all(np.hypot(cx+np.cos(t0+j*pi/90)*R, cy+np.sin(t0+j*pi/90)*R) > .0590 for j in (k, -k))]; n = next((k for k in range(1, 91) if k not in w), 90)-1
        # stays inside the hollow's floor
        P_ = Polygon(inset(flo, .0012)); keep = [k for k in range(-n, n+1) if P_.contains(shapely.Point(cx+np.cos(t0+k*pi/90)*(R+.0022), cy+np.sin(t0+k*pi/90)*(R+.0022)))]
        runs = np.split(np.array(keep), np.where(np.diff(keep) > 1)[0]+1) if len(keep) else []
        for r in runs:
            if len(r) > 6: add('Hard', shift(lathe([(R-.0008, .0010), (R, .0055), (R+.0016, .0058), (R+.0020, .0010)], max(6, len(r)//4), t0+r[0]*pi/90, t0+r[-1]*pi/90), cx, cy, 0), (30, 30, 33), D)
    needles = dict(speed=(-.0866, -.015, .0345, 138, 0), rpm=(0, 0, .0425, -137.5, 0), fuel=(.0994, -.0038, .0190, 90, 0), waterCH=(.0986, -.0314, .0175, 180, 0))
    for n, (x, y, L, a, _) in needles.items():
        w = .0011 if L > .03 else .0009; g = np.array([[-w, .006, 0], [w, .006, 0], [w*.55, L, 0], [-w*.55, L, 0]]); bl = (np.r_[g+[0, 0, .0036], g+[0, 0, .0024]], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); r = rad(-a); R = np.array([[np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]]); c.add('Needle_'+n, (bl[0]@R+[x, y, 0], bl[1]), fr=D, sw='ndl', keep=True)
        k = .0086 if L > .03 else .0068; add('Hard', shift(lathe([(0, .0062), (k*.86, .0058), (k, .0044), (k, .0008)], 16), x, y, 0), (15, 15, 17), D, keep=True)
    c.lamps(D, W, H, gap=8., left=(78, 27, 7), right=(202, 27, 7), high=(212, 34, 6), engine=(75, 57, 6.5), oil=(75, 65.5, 6.5), battery=(75, 74, 6.5), airbag=(75, 82.5, 6.5), hand=(207, 57, 6.5), abs=(207, 65.5, 6.5), tc=(207, 74, 6.5), tcoff=(207, 82.5, 6.5), fuel=(267, 45, 5))      # the twelve of the old drawn cluster, where the real one has them: a column on each side of the rev counter, the arrows above
    return D, needles

# ---------------------------------------------------------------- the middle: panel, console, lever, hand brake
TH = 8.; KZ = lambda y: -.3245-(y+.09)*np.tan(rad(TH)); ky = lambda y: (y+.09)/np.cos(rad(TH))
def stack(c):
    add = c.add; K = Fr.look((0, -.09, -.3245), (0, np.sin(rad(TH)), np.cos(rad(TH)))); xw, yw = (-.0615, 0, .0615), ky(-.0555)
    o = poly([(-.1035, ky(-.200)), (.1035, ky(-.200)), (.1295, ky(.0125)), (.1140, ky(.0125)), (.1140, ky(-.0170)), (-.1140, ky(-.0170)), (-.1140, ky(.0125)), (-.1295, ky(.0125))], .003, 1); tray, but = rect(.104, .038, .005, 2, -.028, ky(-.1475)), circle(.0262, 28, .0585, ky(-.1475)); slot = rect(.2155, .0310, .004, 2, 0, ky(-.1055))
    add('Detail', plate(o, .010, .002, [(circle(.0285, 32, x, yw), .008, .0022) for x in xw]+[(slot, .006, .0015), (tray, .006, .002), (but, .006, .0015)], uvbox=(-.131, -.1085, .131, .1055, *c.sheet.uv['leaf'])), fr=K)
    add('Hard', bar(.232, .066, .001, faces='F'), HOLE, K.at(0, yw, -.0130))
    for i, x in enumerate(xw):                                                               # climate: red figures over a knob with an eight-sided silver rim
        f = K.at(x, yw, 0); face(c, 'well%d' % i, f, circle(.0288, 32), z=-.0075); k = f.at(0, -.0088, -.0075); add('Hard', lathe([(.0140, .0165), (.0150, .0150), (.0156, .0010)], 20), (22, 22, 24), k); add('Detail', loft([ring3(ngon(.0159, 8, pi/8), .0150), ring3(ngon(.0159, 8, pi/8), .0185), ring3(ngon(.0148, 8, pi/8), .0200), ring3(ngon(.0121, 8, pi/8), .0200), ring3(ngon(.0116, 8, pi/8), .0185)]), fr=k, sw='sil', crease=20); face(c, 'cap%d' % i, k, circle(.0119, 20), z=.0184, dome=.0010)
    c.look('zc6Red', font='Arimo', bg=(12, 5, 5), fg=GLOW, dim=(110, 26, 20), acc=GLOW, lcd=True); c.screen('climate', 'zc6Red', *on_pic(K.at(0, yw, -.0075), .058, .058, 13, 10, 45, 22), glass=False)
    f = K.at(0, ky(-.0050), .0040); c.add('Detail', plate(rect(.2375, .0338, .003, 2), .010, .002, uvbox=(-.118, -.0175, .118, .0175, *c.sheet.uv['strip'])), fr=f, keep=True); c.screen('seg', 'zc6Red', *on_pic(f, .236, .035, 48, 10.5, 94, 24.5), glass=False)
    face(c, 'haz', f.at(0, -.0005, .0060), poly([(-.0125, -.0088), (.0125, -.0088), (0, .0110)], .0035, 3)); add('Detail', plate(poly([(-.0130, -.0093), (.0130, -.0093), (0, .0116)], .0035, 3), .006, .0010), fr=f.at(0, -.0005, .0044), sw='red')
    s0 = K.at(0, ky(-.1055), 0); add('Hard', disc(slot-[0, ky(-.1055)], -.0060), (12, 12, 13), s0)
    for i in range(5):
        x = (i-2)*.0430; w = c.sheet.size_m['tog'][0]; o = rect(.0335, .0112); g = plate(o, .003, .0004, uvbox=(-.0156, -.0051, .0156, .0051, *cut(c, 'tog', i*32+.4, .4, i*32+31.6, 10.4))); add('Detail', g, fr=s0.at(x, .0088, -.0010), keep=True)
        t = np.array([(.0008, -.001), (-.0005, .0045), (-.0036, .0092), (-.0070, .0120), (-.0102, .0120), (-.0140, .0060), (-.0140, -.002)]); [add('Detail', flip(grid(np.array([[[q, a, b] for a, b in t[i0:i1]] for q in (-.0145, .0145)]))), fr=s0.at(x, .0022, -.002), sw=k_, crease=35) for i0, i1, k_ in ((0, 3, 'rubber'), (2, 5, 'satin'), (4, 7, 'rubber'))]      # only a narrow lip is silver
        for q in (-1, 1): V = np.r_[t, t.mean(0)[None]]; n = len(t); F = np.array([[j, j+1, n] for j in range(n-1)]); g = (np.c_[np.full(n+1, q*.0145), V], F); m = np.cross(*(g[0][F[2]][1:]-g[0][F[2]][0]))[0]; add('Detail', g if m*q > 0 else flip(g), fr=s0.at(x, .0022, -.002), sw='rubber')
    for i in range(6): add('Hard', loft([ring3(rect(.0072, .036, .003, 1), -.004), ring3(rect(.0070, .034, .003, 1), .0085), ring3(rect(.0045, .029, .002, 1), .0125)], cap1=True), (24, 24, 26), s0.at((i-2.5)*.0430, -.0005, 0), 50)
    add('Hard', recess(inset(tray, -.0013), .062, .004), (11, 11, 12), K.at(0, 0, -.0050)); add('Hard', bar(.0035, .036, .055, faces='FLR'), (24, 24, 26), K.at(-.0600, ky(-.1475), -.007)); add('Hard', key(.100, .0045, .006, .0015), (40, 40, 43), K.at(-.028, ky(-.1475)-.0205, .0038))
    b = K.at(.0585, ky(-.1475), 0); add('Hard', lathe([(.0215, .0055), (.0250, .0095), (.0288, .0070), (.0312, -.0010)], 36), (26, 26, 28), b); add('Detail', lathe([(.0172, .0050), (.0186, .0085), (.0206, .0088), (.0220, .0050)], 36), fr=b, sw='chrome'); face(c, 'start', b, circle(.0176, 28), z=.0052, dome=.0012)
    # the two silver struts, and the soft pads beside them with their red seam
    ys = (.0240, -.03, -.08, -.13, -.170, -.192); xm = curve([-.20, -.13, -.03, .0165], [.1140, .1215, .1345, .1400])
    for s in (-1, 1):
        add('Detail', sweep([(s*float(xm(y)), y, KZ(y)+.0010+.006*smooth(-.15, -.20, y)) for y in ys], poly([(-.0095, -.013), (.0095, -.013), (.0095, .0095), (.0065, .0130), (-.0065, .0130), (-.0095, .0095)], .0012, 1), (0, 0, 1)), fr=None, sw='sil', crease=30)
        G = np.array([[[s*(float(xm(max(y, -.2)))+.0112+.010*k**.5 if k >= 0 else .1060), y, KZ(max(y, -.21))-.001-.002*(k < 0)-max(k, 0)*(.20-.10*smooth(-.05, .02, y)+.40*smooth(-.08, -.15, y))] for k in (-1, 0, .012, .05, .2, .55, 1)] for y in (.014, -.02, -.06, -.10, -.15, -.20, -.26, -.34, -.42, -.488)]); g = grid(G); add('Hard', g if np.cross(*(g[0][g[1][40]][1:]-g[0][g[1][40]][0]))[0]*s > 0 else flip(g), HIDE, crease=60)
        L = np.array([[s*(float(xm(y))+.0112+.010*(.09)**.5+.0002), y, KZ(y)-.001-.018] for y in np.linspace(-.005, -.188, 14)]); L = np.r_[L, [[s*(float(xm(-.194))+.0112+.010*k**.5+.0002), -.194-.02*(k-.12), KZ(-.194)-.001-k*.2] for k in (.13, .2, .35, .55)]]; stitch(c, 'Hard', L, (s, 0, .06))
YC = curve([-.33, -.28, -.10, .02, .10, .30, .53], [-.1835, -.1835, -.1870, -.1870, -.1805, -.1745, -.1725]); HW = curve([-.33, -.28, -.2, -.1, .0, .1, .53], [.1125, .1165, .1225, .1205, .1130, .1075, .1035])
def console(c):
    add = c.add; T = Fr((0, 0, 0), (1, 0, 0), (0, 0, -1)); zz = np.array([.53, .42, .32, .22, .12, .05, -.03, -.10, -.16, -.22, -.28, -.322]); o = np.r_[np.c_[HW(zz), -zz], np.c_[-HW(zz[::-1]), -zz[::-1]]]; o = poly(o, [.02]+[0]*10+[.004, .004]+[0]*10+[.02], 3)
    cup, hs = rect(.084, .255, .036, 6, -.014, -.200), rect(.074, .046, .006, 2, -.014, -.0060); bend = lambda x, y: YC(-np.asarray(y))-.0035*(np.asarray(x)/.11)**2; pr = plate(o, .010, .0060, [(cup, .008, .003), (hs, .005, .0015)], seg=3, bend=bend, xs=(-.06, 0, .05), ys=np.linspace(-.5, .28, 14)); add('Hard', pr, tone(pr[0], DASH, .07, .1, 9), T, 50)
    for s in (-1, 1):
        G = np.array([[[s*(float(HW(z))+a), max(float(YC(z))+b, -.489), z] for a, b in ((-.0022, -.0094), (.0030, -.035), (.0060, -.09), (.0075, -.17), (.0070, -.40))] for z in zz]); g = grid(G); add('Hard', g if np.cross(G[0, 1]-G[0, 0], G[1, 0]-G[0, 0])[0]*s < 0 else flip(g), tone(g[0], LOW, .06, .12, 2), crease=60)
    add('Hard', bar(.203, .30, .002, faces='F'), LOW, Fr((0, -.336, .5325)))
    # the long tray with two cups, the seat heating
    n = len(cup); q = inset(cup, -.0013); a3 = np.c_[q, bend(cup[:, 0], cup[:, 1])-.0070]; b2 = inset(cup, .005); b3 = np.c_[b2, np.full(n, -.236)]; add('Hard', flip(grid(np.array([a3, b3]), cv=True)), (17, 17, 19), T, 50); add('Hard', disc(b2, -.2355), (15, 15, 16), T)
    for y in (-.262, -.183): add('Hard', lathe([(.0345, -.030), (.0350, .012), (.0362, .0140), (.0376, .0120), (.0380, -.030)], 22), (32, 32, 35), T.at(-.014, y, -.205))
    H = T.at(-.014, -.0060, float(YC(.006))); add('Hard', recess(rect(.0766, .0486, .006, 2), .010, .001), (12, 12, 13), H.at(0, 0, -.0042)); [picture(c, 'heat', H.at(x, 0, -.0005), .0240, .0370, .002, .010, .0015) for x in (-.0165, .0165)]
    # the silver ring round the boot, one piece with the plate of the drive keys
    B = Fr.look((0, -.1828, -.1950), (0, 1, .030), (0, 0, -1)); add('Detail', lathe([(.0655, .0010), (.0666, .0088), (.0688, .0114), (.0728, .0113), (.0790, .0098), (.0835, .0070), (.0850, .0040), (.0852, -.0020)], 52), fr=B, sw='sil', crease=50)
    e_ = np.radians(np.linspace(-27, -153, 13)); o = np.r_[poly([(-.0470, -.1470), (.0470, -.1470), (.0520, -.1060), (.0640, -.0740), (.0808, -.0460), (.0815, -.0360), (0, -.0300), (-.0815, -.0360), (-.0808, -.0460), (-.0640, -.0740), (-.0520, -.1060)], [.008, .008, .05, .03, .01, 0, 0, 0, .01, .03, .05], 4)]; k_ = [i for i, q in enumerate(o) if abs(q[0]) < 1e-6 and q[1] > -.031][0]; o = np.r_[o[:k_], np.stack([np.cos(e_)*.0825, np.sin(e_)*.0825], 1), o[k_+1:]]; add('Detail', plate(o, .010, .0020, [(rect(.0790, .0268, .003, 2, 0, -.1205), .003, .0012)], seg=1), fr=B.at(0, 0, .0052), sw='sil', crease=50)
    q = B.at(0, -.1205, .0052); add('Hard', disc(rect(.0790, .0268, .003, 2), -.0030), (13, 13, 14), q)
    for x0, y0, x1, y1 in ((0, 0, 25, 24), (26, 0, 50, 11.6), (26, 12.4, 50, 24), (51, 0, 76, 24)): w, h = (x1-x0-.6)/1000, (y1-y0-.6)/1000; add('Detail', key(w, h, .005, .0010, cut(c, 'tsw', x0+.4, y0+.4, x1-.4, y1-.4)), fr=q.at((x0+x1)/2000-.038, .012-(y0+y1)/2000, .0012), keep=True)
    add('Hard', disc(circle(.0672, 32), .0022), (14, 14, 15), B); h = .066; add('Hard', boot(circle(.0600, 26), (0, .002, .0138), h, folds=3, rings=9, n=26, wave=.0050), HIDE, B.at(0, 0, .0026), 75)
    for a0 in (-58, -122, 58, 122):
        s = np.linspace(.06, .97, 16); k = s**.62; r = .060*(1-k)+.0138*k+.0072*np.sin(pi*np.minimum(1, s*1.05))+.0008; L = np.stack([r*np.cos(rad(a0)), .002*k+r*np.sin(rad(a0)), .0026+h*s**.9+.001], 1); [stitch(c, 'Hard', B(L+A(-np.sin(rad(a0)), np.cos(rad(a0)), 0)*q), B(np.broadcast_to([np.cos(rad(a0)), np.sin(rad(a0)), .75], L.shape))-B.o, step=.0075, L=.0058, w=.0015) for q in ((-.0019, .0019) if a0 < 0 else (0,))]
    # the lever: collar, leather, silver cap with the six gears cut into it
    k = B.at(0, .002, .0026); add('GearLever', lathe([(.0165, .0850), (.0172, .0830), (.0160, .0660), (.0146, .0615), (.0060, .0600), (.0060, .030)], 18), (170, 173, 177), k); add('GearLever', lathe([(.0222, .1235), (.0238, .1160), (.0240, .1080), (.0226, .0975), (.0190, .0880), (.0166, .0850)], 26), (40, 40, 44), k); add('GearLever', lathe([(0, .1330), (.0100, .1326), (.0170, .1305), (.0212, .1268), (.0224, .1236)], 26), (182, 185, 189), k)
    top = lambda x, y: .1331-.0024*((x*x+y*y)/.017**2); ink = (26, 26, 28); mark = lambda a, b, w=.0009: add('GearLever', flip(grid(np.array([[[a[0]*(1-t)+b[0]*t+q*(b[1]-a[1])/max(np.hypot(b[0]-a[0], b[1]-a[1]), 1e-6)*w/2, a[1]*(1-t)+b[1]*t-q*(b[0]-a[0])/max(np.hypot(b[0]-a[0], b[1]-a[1]), 1e-6)*w/2, top(a[0]*(1-t)+b[0]*t, a[1]*(1-t)+b[1]*t)+.0010] for q in (-1, 1)] for t in (0, 1)]))), ink, k, keep=True)
    gx = (-.0098, -.0036, .0026, .0088); mark((gx[0], 0), (gx[3], 0)); [mark((x, .0045 if i else 0), (x, -.0045 if i else .0045)) if i else mark((x, 0), (x, .0045)) for i, x in enumerate(gx)]
    SEG = dict(zip('123456R', ('bc', 'abged', 'abgcd', 'fgbc', 'afgcd', 'afgedc', 'abefg'))); hh = .0032; Q = dict(a=((0, 1), (.55, 1)), b=((.55, 1), (.55, .5)), c=((.55, .5), (.55, 0)), d=((0, 0), (.55, 0)), e=((0, .5), (0, 0)), f=((0, 1), (0, .5)), g=((0, .5), (.55, .5)))
    for t, x, y in (('R', gx[0], .0060), ('1', gx[1], .0060), ('2', gx[1], -.0092), ('3', gx[2], .0060), ('4', gx[2], -.0092), ('5', gx[3], .0060), ('6', gx[3], -.0092)):
        for q in SEG[t]: a, b = Q[q]; mark((x+(a[0]-.27)*hh, y+a[1]*hh), (x+(b[0]-.27)*hh, y+b[1]*hh), .0005)
    # the hand brake on the driver's side: the grip moves (hinge at its foot), the sewn boot stays
    a, b = A(.0900, -.1950, .0550), A(.1170, -.0860, -.1720); d = unit(b-a); f = Fr.look(a, d, (0, 1, 0)); Le = np.linalg.norm(b-a); e = np.linspace(0, 2*pi, 18, endpoint=False); G = lambda t, r, k=1.14: ring3(np.stack([np.cos(e)*r, np.sin(e)*r*k], 1), t*Le)
    add('Pedal_Handbrake', loft([G(.36, .0100), G(.40, .0125), G(.50, .0134), G(.66, .0138), G(.80, .0136), G(.92, .0140), G(.945, .0136), G(.955, .0110)], cap1=True), HIDE, f, 60); add('Pedal_Handbrake', loft([G(.94, .0082, 1), G(.985, .0082, 1), G(1., .0066, 1)], cap1=True), (196, 198, 202), f, 50)
    for w in (-.0028, .0028): P = f(np.array([[w, 1.14*np.sqrt(max(r*r-w*w, 0)), t*Le] for t, r in ((.42, .0127), (.50, .0134), (.66, .0138), (.80, .0136), (.92, .0140))])); stitch(c, 'Pedal_Handbrake', P, f.y, step=.0078, L=.0062, lift=.0010)
    Rg = [f(np.c_[np.cos(e)*r*(1+.05*np.sin(3*e+t*30)), np.sin(e)*r*1.2*(1+.04*np.cos(4*e+t*20)), np.full(18, t*Le)]) for t, r in ((.02, .0290), (.09, .0275), (.15, .0285), (.21, .0240), (.27, .0245), (.33, .0190), (.38, .0178), (.42, .0143))]; q = Rg[0].copy(); q[:, 1] = -.196; q[:, 0] = np.clip(q[:, 0], .066, .1115); q[:, 2] += .012; add('Hard', loft(np.array([q]+Rg)), HIDE, None, 70)
    for w in (-.0032, .0032): P = np.array([f([w, 1.2*r+.0012, t*Le]) for t, r in ((.05, .0298), (.12, .0292), (.18, .0278), (.26, .0252), (.33, .0202), (.41, .0154))]); stitch(c, 'Hard', P, f.y, step=.0078, L=.0062)

# ---------------------------------------------------------------- the wheel, its column, the pedals
def wheel(c):
    add = c.add; tilt = 17; R = .1825; w = Fr.look((.343, .0790, -.2060), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); black = (38, 38, 41)
    pad = [(-0.503, -0.08), (-0.465, 0.05), (-0.395, 0.17), (-0.31, 0.275), (-0.183, 0.345), (0.0, 0.365), (0.183, 0.345), (0.31, 0.275), (0.395, 0.17), (0.465, 0.05), (0.503, -0.08), (0.461, -0.24), (0.362, -0.4), (0.211, -0.51), (0.0, -0.545), (-0.211, -0.51), (-0.362, -0.4), (-0.461, -0.24)]
    steering(c, w, R=R, grip=.0158, pad=[tuple(q) for q in spline(pad, 22, True)], dish=.026, col=black, padcol=(41, 41, 45), stitch=0, spokes=(), wear=.7, n=48)
    for g in (1, -1):                                                                        # the leather arms (the kit's own are inside out)
        rg = []; e = np.linspace(0, 2*pi, 16, endpoint=False); ce, se = np.cos(e), np.sin(e)
        for q, ww, th, z in ((.40, .32, .013, -.0200), (.60, .33, .013, -.0195), (.72, .34, .0125, -.0135), (.83, .40, .0125, -.0055), (.93, .56, .0120, -.0010)): rg.append(np.c_[np.full(16, g*q*R), -.012*(1 if q < .7 else .8)+np.sign(ce)*np.abs(ce)**.6*ww*R/2, z+np.sign(se)*np.abs(se)**.75*th])
        a = grid(np.array(rg), cv=True); add('Wheel', flip(a) if g > 0 else a, (43, 43, 46), w, 60)
    t = np.linspace(0, 2*pi, 97); ri = R-2*.0158*.96; L = np.stack([ri*np.cos(t), ri*np.sin(t), 0*t+.004], 1); n = np.stack([-np.cos(t), -np.sin(t), 0*t+.8], 1)
    for a0, a1 in ((18, 162), (198, 252), (288, 342)): m = (np.degrees(t) >= a0) & (np.degrees(t) <= a1); stitch(c, 'Wheel', w(L[m]), w(n[m])-w.o, step=.0036, L=.0054, w=.0013, lift=.0016, turn=36)
    for a0 in (57, 123, 222, 318):                                                           # where the four pieces of leather meet
        e = np.linspace(0, 2*pi, 11); u_ = A(np.cos(rad(a0)), np.sin(rad(a0)), 0); v_ = A(-u_[1], u_[0], 0); g = grid(np.array([[u_*(R-.0158+(.0158*.94+.0007)*np.cos(x))+A(0, 0, (.0158*1.06+.0007)*np.sin(x))+v_*y for x in e] for y in (-.0007, .0007)])); m = g[0][g[1]]; q = np.cross(m[:, 1]-m[:, 0], m[:, 2]-m[:, 0]); g = g if (q*(m.mean(1)-u_*(R-.0158))).sum() > 0 else flip(g); add('Wheel', g, (13, 13, 14), w)
    dome = lambda x, y: -.026+.030*np.sqrt(np.clip(1-((x/(R*.82))**2+((y+.09*R)/(R*.80))**2), .02, 1))+.0028*smooth(.41*R, .32*R, np.hypot(x, y+.010)); a = np.linspace(0, 2*pi, 40, endpoint=False); rg = np.stack([np.cos(a)*.0560, np.sin(a)*.0560-.010], 1); add('Wheel', tube(np.c_[rg, dome(rg[:, 0], rg[:, 1])+.0004], .0013, 5, (0, 0, 1), closed=True), (62, 62, 66), w)
    o = A((-.560, -.14), (-.500, -.32), (-.330, -.53), (-.215, -.68), (-.205, -.88), (.205, -.88), (.215, -.68), (.330, -.53), (.500, -.32), (.560, -.14), (.495, -.16), (.440, -.30), (.330, -.42), (.200, -.505), (0, -.535), (-.200, -.505), (-.330, -.42), (-.440, -.30), (-.495, -.16))*R; o = poly(o, [.004, .03, .03, .02, .004, .004, .02, .03, .03, .004, .004, .02, .02, .03, .03, .03, .02, .02, .004], 3); z = lambda x, y: -.0165+.012*smooth(.45*R, .88*R, np.hypot(x, y)); slot = rect(.0092, .044, .0040, 3, 0, -.735*R)
    add('Wheel', plate(o, .009, .0022, [(slot, .005, .0015)], seg=2, xs=(-.05, -.03, -.015, .015, .03, .05), ys=(-.155, -.14, -.12, -.10, -.08, -.05), bend=z), SILVER, w, 45); add('Wheel', shift(disc(slot-[0, -.735*R], 0), 0, -.735*R, float(z(0, -.735*R))-.0045), (12, 12, 13), w)
    # the column: a shroud, light switch right, wiper switch left (each a part of its own, hinge at its foot)
    O = lambda k, dy, z_: ring3(rect(.108*k, .088*k, .026*k, 4)+[0, dy], z_); add('Hard', loft([O(.92, -.014, -.21), O(1, -.014, -.10), O(1, -.014, -.063), O(.93, -.014, -.058)], cap1=True), (30, 30, 33), w, 45); add('Hard', loft([O(1.012, -.0145, -.0985), O(1.012, -.0145, -.0965)]), (11, 11, 12), w)
    for s, part, pic in ((1, 'Pedal_StalkTurn', 'st_light'), (-1, 'Pedal_StalkWipe', 'st_wipe')):
        a, b = A(s*.050, .006, -.082), A(s*.176, .020, -.070); d = unit(b-a); P = [w(a+(b-a)*k) for k in (0, .10, .50, .56, .74, .76, .97, 1.)]; add(part, sweep(np.array(P), circle(1, 12), w.y, scale=np.array([(q, q*.82) for q in (.0085, .0070, .0070, .0094, .0102, .0124, .0124, .0098)])), (33, 33, 36), None, 40)
        for k, ln in ((.80, .0085), (.85, .0085), (.90, .0085)): f = Fr(w(a+(b-a)*k)+w.z*.0118, s*(w.x*d[0]+w.y*d[1]+w.z*d[2]), w.y); add(part, bar(.0012, ln, .0004, faces='F'), (150, 151, 154), f)
        f = Fr(w(a+(b-a)*.65)+w.z*.0100, s*(w.x*d[0]+w.y*d[1]+w.z*d[2]), w.y); [add(part, bar(l_, .0010, .0004, faces='F'), (170, 171, 174), f.at(x, y, 0)) for x, y, l_ in ((-.006, .0025, .005), (.004, .0025, .004), (-.006, -.0005, .003), (.004, -.0005, .005), (-.001, -.0032, .012))]
    return w, tilt
def pedals(c):
    """Bare steel plates with rubber studs, as this trim has them (clutch, brake, gas, and the foot rest)."""
    st, ru = (150, 152, 155), (19, 19, 21)
    def one(part, fr, o, studs, arm=None):
        c.add(part, plate(o, .005, .0012), st if part != 'Detail' else (255, 255, 255), fr, 40, sw='steel' if part == 'Detail' else None)
        for x, y, r in studs: c.add('Hard' if part == 'Detail' else part, lathe([(0, .0036), (r*.80, .0036), (r, .0012)], 7), ru, fr.at(x, y, 0))
        c.add('Hard' if part == 'Detail' else part, plate(inset(o, .004), .012, .001), ru, fr.at(0, 0, -.0055))
        if arm is not None: a = fr([0, .004, -.017]); b = A(*arm); c.add(part, tube([a, (a+b)/2+[0, .01, -.022], b], np.array([[.0045, .0095]]*3), 6, (0, 0, 1)), (30, 30, 32))
    L = lambda x, y, z, up, yaw=0: Fr.look((x, y, z), (yaw, np.sin(rad(up)), np.cos(rad(up)))); two = [(-.026, .013, .0045), (-.026, -.013, .0045), (.026, .013, .0045), (.026, -.013, .0045), (-.011, 0, .0070), (.011, 0, .0070), (0, .015, .0042), (0, -.015, .0042)]
    one('Pedal_Clutch', L(.292, -.250, -.640, 24), rect(.074, .054, .008, 3), two, (.292, -.165, -.70)); one('Pedal_Brake', L(.383, -.247, -.640, 24), rect(.080, .054, .008, 3), two, (.383, -.165, -.70))
    one('Pedal_Gas', L(.470, -.290, -.672, 27), poly([(-.024, -.070), (.022, -.070), (.026, .070), (-.022, .070)], .007, 3), [(0, y, .0070) for y in (-.045, -.015, .015, .045)]+[(s*.0155, y, .0042) for s in (-1, 1) for y in (-.060, -.030, 0, .030, .060)], (.478, -.170, -.725))
    one('Detail', L(.208, -.325, -.705, 38, .06), poly([(-.020, -.120), (.032, -.120), (.036, .120), (-.036, .120)], .009, 3), [(0, y, .0085) for y in (-.09, -.05, -.01, .03, .07)]+[(s*(.020 if y > -.08 else .016), y, .0048) for s in (-1, 1) for y in (-.11, -.07, -.03, .01, .05, .10)])

# ---------------------------------------------------------------- seats
def upholstery(c, fr, V_, halfw, ins, ridge, high, crown, back, seams=(), front=None, stitchv=(.02, .97), edge=.022):
    """One cushion as a closed skin. Along it v = 0..1 (V_[:, 0] = v, V_[:, 1] = place along y); halfw, ins, ridge, high are functions of v: half the width, half the suede middle,
    where the sewn ridge of the side stands, how high it stands. back = how thick it is. Suede in the middle, leather outside, a red seam on the ridge."""
    rows, vs = [], V_[:, 0]; extra = sorted(set(np.round(np.r_[vs, *[(s-.010, s, s+.010) for s in seams]], 4))); ys = np.interp(extra, vs, V_[:, 1])
    for v, y in zip(extra, ys):
        W, I, R, H = float(halfw(v)), float(ins(v)), float(ridge(v)), float(high(v)); cr = crown*np.sin(pi*np.clip(v, .03, .97)); fz = front(v) if front else 0.; g = -.0042*sum(abs(v-s) < .002 for s in seams); m = (I+R)/2
        half = [(0, cr+g), (I*.62, cr*.70+g), (I-.004, .002+g), (I, -.0036), (I+min(.005, (R-I)*.22), .003), (m, H*.55+.003), (R-min(.010, (R-I)*.25), H*.94+.001), (R, H), (R+.008, H-.003), (W-(W-R)*.35, H-.016), (W, H-.045), (W-.004, -back*.62), (W*.86, -back)]
        right = [(x, y, z+fz*(1 if z > -back*.5 else .4)) for x, z in half]; rows.append(right+[(0, y, -back+fz*.4)]+[(-x, yy, z) for x, yy, z in right[:0:-1]])
    P = np.array(rows); n = P.shape[1]; g = grid(P, cv=True); q = g[0][g[1]]; mid = np.repeat(P.mean(1), n, 0)[g[1][:, 0]]; g = g if (np.cross(q[:, 1]-q[:, 0], q[:, 2]-q[:, 0])*(q.mean(1)-mid)).sum() > 0 else flip(g); col = g[1] % n; soft_ = np.isin(np.where(col > n//2, n-col, col), (0, 1, 2, 3)).all(1)
    c.add('Suede', (g[0], g[1][soft_]), ALC, fr, 55); c.add('Hard', (g[0], g[1][~soft_]), tone(g[0], HIDE, .06, .09, 11), fr, 55)
    for i, s in ((0, 1), (-1, -1)): q = P[i]; V = np.r_[q, q.mean(0)[None]]; j = np.arange(n); f = np.stack([j, (j+1) % n, np.full(n, n)], 1); nn = np.cross(V[f[2]][1]-V[f[2]][0], V[f[2]][2]-V[f[2]][0])[1]; c.add('Hard', (V, f if nn*s < 0 else f[:, ::-1]), HIDE, fr)
    for s in (-1, 1):
        k = [i for i, v in enumerate(extra) if stitchv[0] <= v <= stitchv[1]]; L = np.array([P[i][7 if s > 0 else n-7] for i in k]); L[:, 0] -= s*.004; L[:, 2] -= .0002; N = np.tile(A(-s*.35, 0, 1), (len(L), 1)); stitch(c, 'Hard', fr(L), fr(N)-fr.o, step=.0095, L=.0077, w=.0021, lift=.0014)
def seat_(c, x, z0, buckle):
    """The front seat: deep sides that taper into the shoulders, two cross seams in the back, one in the cushion, a head rest with an arch cut out below."""
    p, r = 17, 21; b = A(x, -.352, z0); f = Fr(b+A(0, -.012, .045), (1, 0, 0), (0, np.sin(rad(p)), -np.cos(rad(p)))); v = np.array([(0, -.050), (.05, .020), (.12, .067), (.25, .140), (.45, .250), (.65, .361), (.80, .444), (.91, .505), (.955, .531), (.985, .549), (1, .555)])
    upholstery(c, f, v, curve([0, .2, .6, .9, 1], [.225, .238, .246, .242, .226]), curve([0, .3, .6, .85, 1], [.150, .142, .154, .186, .196]), curve([0, .3, .6, .85, 1], [.196, .202, .206, .214, .212]), curve([0, .12, .3, .5, .7, .84, .93, .98, 1], [.022, .040, .056, .062, .058, .042, .024, .010, .004]), .010, .115, seams=(.34,), front=lambda q: -.014*smooth(.72, .93, q)-.058*smooth(.90, 1.005, q)**1.6-.012*smooth(.12, .0, q))
    k = Fr(b+A(0, -.055, .075), (-1, 0, 0), (0, np.cos(rad(r)), np.sin(rad(r)))); v = np.array([(0, 0), (.05, .03), (.11, .068), (.17, .106), (.26, .162), (.38, .238), (.47, .294), (.62, .39), (.80, .50), (.87, .545), (.93, .580), (.975, .605), (1, .615)])
    upholstery(c, k, v, curve([0, .15, .35, .6, .72, .82, .90, 1], [.215, .232, .246, .252, .243, .205, .158, .138]), curve([0, .3, .6, .8, 1], [.132, .146, .150, .130, .092]), curve([0, .3, .6, .72, .82, .90, 1], [.186, .202, .212, .204, .170, .132, .108]), curve([0, .15, .4, .62, .78, .90, 1], [.040, .066, .074, .056, .024, .006, .0]), .014, .100, seams=(.56, .745), front=lambda q: .018*np.exp(-((q-.30)/.16)**2)-.030*smooth(.93, 1.005, q))
    h = k.at(0, .612, -.034).turn('x', 9); o = poly([(-.118, .004), (-.043, .004), (-.034, .030), (0, .043), (.034, .030), (.043, .004), (.118, .004), (.112, .060), (.084, .186), (-.084, .186), (-.112, .060)], [.020, .016, .02, .03, .02, .016, .020, .05, .045, .045, .05], 4)
    g = plate(o, .090, .015, seg=2, back=True, xs=(-.075, 0, .075), ys=(.06, .12), bend=lambda a, q: .012-.9*np.asarray(a)**2+.10*(np.asarray(q)-.09)); c.add('Hard', g, tone(g[0], HIDE, .06, .08, 13), h.at(0, 0, .040), 60)
    for s in (-1, 1): q = np.array([(s*.0995, .020), (s*.0935, .062), (s*.0780, .120), (s*.0625, .162)]); L = np.c_[q, .012-.9*q[:, 0]**2+.10*(q[:, 1]-.09)+.0405]; stitch(c, 'Hard', h(L), h.z, step=.0092, L=.0074, w=.0020, lift=.0014)
    for q in (-.062, .062): c.add('Detail', tube([k([q, .585, -.050]), h([q, .030, -.004])], .0055, 8, k.z, caps=False), sw='satin')
    for q in (-.185, .185): c.add('Hard', bar(.034, .50, .050, faces='FUDLR'), (17, 17, 19), Fr(A(x+q, -.436, z0-.215), (1, 0, 0), (0, 0, -1)))
    c.add('Hard', rbox(.040, .085, .30, .014, 1), (24, 24, 26), Fr((x-buckle*.2335, -.435, z0-.13))); c.add('Hard', rbox(.014, .024, .13, .006), (34, 34, 37), Fr((x-buckle*.2560, -.415, z0-.10)))    # the side cover with its lever
    q = A(x+buckle*.246, -.262, z0-.060); g = Fr(q, (0, .35, -1), (-.10*buckle, 1, .35)); c.add('Hard', rbox(.024, .090, .017, .004), (17, 17, 19), g); c.add('Detail', key(.0165, .0225, .004, .0010), fr=Fr.look(q+g.y*.0480, g.y, g.x), sw='red')

# ---------------------------------------------------------------- doors
YA = curve([-.50, -.40, -.34, -.30, -.20, -.10, .0, .45, .56], [-.150, -.120, -.072, -.050, -.090, -.128, -.139, -.139, -.139]); UP = lambda z: .046*smooth(-.075, -.15, z)*smooth(-.41, -.33, z)
def door(c, car, s):
    """A door card, drawn as the driver's (right) one: soft ledge, chrome release, silver pull handle like a boomerang, arm rest with the red seam, round speaker."""
    c.m = s; D = 'Door_R' if s*c.side > 0 else 'Door_L'; add = c.add; arm = lambda z: smooth(-.475, -.36, z)*smooth(.555, .44, z)
    LY = curve([-.487, -.3, -.15, .1, .35, .5, .56], [.1445, .1495, .1585, .1665, .1765, .1845, .1875]); xu = curve([-.487, -.31, -.29, -.25, -.10, 0, .3, .5, .55], [.698, .6950, .6915, .6865, .6870, .6905, .6945, .6930, .6700])
    def prof(z):
        a, y, u, h, x0 = arm(z), float(YA(z)), float(UP(z)), float(LY(z)), float(xu(z)); f = smooth(-.40, -.487, z); xa = x0-(x0-.6500)*a; q = [(.7680, h-.0030), (.752, h+.0010), (.732, h+.0005), (.7155, h-.0050), (x0+.0100, h-.0165), (x0+.0030, h-.037), (x0+.0005, h-.060), (x0, .070)]
        q += [(x0, .040), (x0-.0005, .012), (x0-.0015, -.018), (x0-.0025, -.050 if u < .02 else max(-.050, y+u+.012))]; t = y+u
        q += [(x0-.0025, t+.006), (x0-.0050+.002*(1-a), t+.0005), (xa+.018*a, y+u*.35+.0005), (xa+.007*a, y-.0005), (xa+.0015, y-.0055), (xa, y-.014), (xa+.001, y-.030), (xa+.006*a, y-.043), (xa+.016*a, y-.053)]
        q += [(.6690+.020*(1-a)*f, min(y-.075, -.185)), (.6665+.020*f, -.225), (.6655+.021*f, -.275), (.6665+.020*f, -.318), (.6740+.015*f, -.336), (.6990, -.3445)]; return q
    Z = np.r_[-.4835, -.465, -.43, -.39, -.36, -.335, -.30, -.27, -.23, -.19, -.15, -.11, -.06, .0, .16, .32, .42, .47, .51, .546]
    P = np.array([[[x, y, z] for x, y in prof(z)] for z in Z]); end = .546+np.minimum(P[-1, :, 1]-.079, 0)*.316; P[..., 2] = np.where(P[..., 2] > .25, .25+(P[..., 2]-.25)*(end-.25)/.296, P[..., 2])
    B = []                                                                                   # the door's own black backs (both sides): the card stays 3.5 mm in front of them
    for k, q in (('DR__Body_JambCover', 1), ('DL__Body_JambCover', -1)): B.append((car.P[k]*[q, 1, 1])[:, ::q])
    t, _ = Tree(np.concatenate(B)).hit(np.c_[np.full(P[..., 0].size, .50), P[..., 1].ravel(), P[..., 2].ravel()], np.tile(A(1, 0, 0), (P[..., 0].size, 1)), 1.); lim = .50+t.reshape(P.shape[:2])-.0042; free = (P[..., 2] < -.292) & (P[..., 1] > -.01); lim[free] = 9; lim[:, :4] = 9; lim[:, -1] = 9; P[..., 0] = np.minimum(P[..., 0], np.maximum(lim, .640)); g = flip(grid(P)); add(D+'.Hard', g, tone(g[0], LOW, .06, .15, 21), None, 55)
    from scipy.interpolate import RegularGridInterpolator
    ys = np.linspace(-.34, .14, 110); tab = np.array([np.interp(ys, q[::-1, 1], q[::-1, 0]) for q in P]); I = RegularGridInterpolator((Z, ys), tab, bounds_error=False, fill_value=None); X = lambda z, y: I(np.stack(np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float)), -1)).reshape(np.broadcast(z, y).shape)
    # the insert of dark fabric with a fold above it; the red seam along the arm rest
    ins = poly([(.010, -.120), (.020, -.040), (.060, .004), (.405, .018), (.440, -.010), (.430, -.122)], [.02, .04, .04, .03, .03, .01], 3); on_card(c, D, X, ins, .0030, .005, .0015, 'fabric', nx=5, ny=3); add(D+'.Hard', tube(np.stack([X(ins[:, 0], ins[:, 1])-.0005, ins[:, 1], ins[:, 0]], 1), .0032, 5, (1, 0, 0), closed=True), (22, 22, 24))
    zs = np.linspace(-.33, .43, 60); L = np.stack([xu(zs)-(xu(zs)-.6500)*arm(zs)+.0085, YA(zs)+.0002, zs], 1); stitch(c, D+'.Hard', L, (-.45, 1, 0), step=.0090, L=.0072, w=.0020, lift=.0016)
    # speaker: cloth in a thin satin ring
    sp = Fr.look((float(min(X(-.405, -.245), X(-.35, -.245)-.001, X(-.34, -.2), X(-.34, -.3)))-.0058, -.245, -.405), (-1, 0, .0), (0, 1, 0)); u = c.sheet.uv['grille']; V, F = disc(circle(.070, 32), 0); add(D+'.Detail', (V, F, np.stack([u[0]+(V[:, 0]/.15+.5)*(u[2]-u[0]), u[1]+(V[:, 1]/.15+.5)*(u[3]-u[1])], 1)), fr=sp.at(0, 0, -.0010)); add(D+'.Detail', lathe([(.0692, -.0010), (.0705, .0028), (.0730, .0036), (.0752, .0014), (.0758, -.022)], 36), fr=sp, sw='grey')
    # the release: a cup high up at the front, its chrome lever is a part of its own
    h = Fr.look((float(X(-.185, .078))-.0006, .078, -.185), (-1, .03, 0), (0, 1, 0)); o = rect(.122, .046, .016, 3); bezel(c, D+'.Hard', h, o, .006, .0036, .0030, col=(33, 33, 36), inside=(12, 12, 13), taper=.001); t = np.linspace(-1, 1, 6); add(D+'.Pedal_Handle', sweep(h(np.stack([.006+t*.043, -.001+.004*t, .0075+.0045*np.cos(t*1.5)], 1)), rect(.0040, .0165, .0018, 2), h.y, scale=np.array([(1, q) for q in (.62, .94, 1, 1, .92, .7)])), (206, 209, 213), None, 50)
    add(D+'.Detail', key(.013, .018, .005, .0015), sw='key', fr=h.at(-.050, .001, .0030)); add(D+'.Detail', bar(.006, .004, .0004, faces='F'), sw='red', fr=h.at(-.050, .004, .0042))
    # the silver pull handle
    H = spline([(.6865, .0080, -.100), (.6700, .0070, -.135), (.6560, .0000, -.160), (.6520, -.0200, -.166), (.6500, -.0480, -.146), (.6500, -.0820, -.108), (.6530, -.1120, -.070), (.6620, -.1330, -.040)], 17); N = np.tile(A(-1, 0, 0), (17, 1)); k = np.interp(np.linspace(0, 1, 17), [0, .10, .30, .45, .8, 1], [1.75, 1.75, 1.50, 1.12, 1., .85])
    add(D+'.Detail', sweep(H, poly([(-.0110, .0005), (.0110, .0005), (.0105, .0050), (.0060, .0078), (-.0060, .0078), (-.0105, .0050)], .0015, 1), (-1, 0, .02), scale=np.stack([k, np.ones(17)], 1)), sw='sil', crease=40); add(D+'.Hard', sweep(H+A(.0012, 0, 0), poly([(-.0100, -.0140), (.0150, -.0140), (.0205, -.0045), (.0105, -.0002), (-.0112, -.0010)], .003, 1), (-1, 0, .02), scale=np.stack([k, np.ones(17)], 1)), (24, 24, 27), None, 40)
    # the switches on the sloping front end of the arm rest
    z0 = -.222; y0 = float(YA(z0)); u0 = float(UP(z0)); a, b = A(float(xu(z0))-.005, y0+u0+.0005, z0), A(.6680, y0+u0*.35+.0005, z0); dy = float(YA(z0+.03)+UP(z0+.03)*.7-YA(z0-.03)-UP(z0-.03)*.7)/.06; along = unit(A(0, -dy, -1)); n = np.cross(along, unit(b-a)); n = n if n[1] > 0 else -n; f = Fr.look((a+b)/2+n*.0065, n, along)
    if s > 0:
        add(D+'.Hard', plate(poly([(-.021, -.062), (.021, -.062), (.021, .030), (.006, .064), (-.016, .064), (-.021, .050)], [.004, .004, .03, .012, .012, .008], 4), .010, .0020), (62, 62, 66), f)
        for n_, x, y, w, h_ in (('auto', -.0098, -.044, .0175, .0195), ('auto', .0098, -.044, .0175, .0195), ('lock', -.0095, -.012, .0180, .0145), ('win', .0100, -.016, .0145, .0145), ('fold', -.0110, .012, .0135, .0135)): add(D+'.Detail', key(w, h_, .006, .0012, c.sheet.uv['k_'+n_]), fr=f.at(x, y, .0034), keep=True)
        add(D+'.Hard', lathe([(0, .0105), (.0058, .0103), (.0074, .0088), (.0080, .0010)], 18), (20, 20, 22), f.at(.0065, .036, .0004)); add(D+'.Hard', bar(.0010, .0045, .0005, faces='F'), (190, 190, 190), f.at(.0065, .0385, .0116))
    else:
        add(D+'.Hard', plate(poly([(-.021, -.040), (.021, -.040), (.021, .020), (.006, .050), (-.016, .050), (-.021, .036)], [.004, .004, .03, .012, .012, .008], 4), .010, .0020), (62, 62, 66), f); [add(D+'.Detail', key(w, h_, .006, .0012, c.sheet.uv['k_'+n_]), fr=f.at(0, y, .0034), keep=True) for n_, y, w, h_ in (('auto', -.022, .0175, .0195), ('lock', .012, .0180, .0145))]
    c.m = 1

# ---------------------------------------------------------------- roof, back, belts, and what stays of the old model
def mirror(c):
    """Six-sided inside mirror, wide at the top, a blunt point below; the old glass of the car hides inside its shell."""
    f = Fr.look((0, .4135, -.1440), (.085, -.02, 1)); o = poly([(-.118, -.020), (-.040, -.036), (.040, -.036), (.118, -.020), (.127, .030), (-.127, .030)], [.010, .02, .02, .010, .010, .010], 3); R = [ring3(inset(o, .016), -.046), ring3(inset(o, .004), -.034), ring3(o, -.010), ring3(o, .0015), ring3(inset(o, .0018), .0032), ring3(inset(o, .0042), .0032), ring3(inset(o, .0046), .0002)]
    c.add('Hard', loft(R, cap0=True), (19, 19, 21), f, 50); i = inset(o, .0046); c.add('Detail', disc(i, 0), fr=f, sw='mirror'); c.glass = dict(fr=f, o=i, m=c.side*c.m); c.add('Hard', tube([f([0, .010, -.030]), (0, .4480, -.2150), (0, .4590, -.2420)], np.array([[.012, .012], [.010, .010], [.017, .010]]), 10, (1, 0, 0), caps=False), (19, 19, 21)); c.add('Hard', rbox(.050, .010, .058, .004), (19, 19, 21), Fr((0, .4615, -.2470), (1, 0, 0), (0, .89, -.45)))
    xs = np.linspace(-.565, .565, 21); a = np.abs(xs); za, zb = curve([0, .09, .15, .21, .30, .42, .50, .54, .565], [-.250, -.247, -.232, -.217, -.208, -.194, -.181, -.170, -.156])(a), curve([0, .2, .3, .38, .5, .565], [-.182, -.176, -.169, -.157, -.146, -.140])(a); g = grid(np.array([[[x, .4772+.37*(z+.231)-.157*x*x-.0104-float(np.interp(abs(x), [0, .24, .28, .34, .40, .45, .51, .565], [0, 0, .0009, .0022, .0028, .0038, .0056, .0062])), z] for z in (p, (p+q)/2, q)] for x, p, q in zip(xs, za, zb)])); t = g[0][g[1]]; c.add('Suede', g if np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])[:, 1].sum() < 0 else flip(g), (15, 15, 17)); g = g if np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])[:, 1].sum() < 0 else flip(g); c.add('Suede', flip((g[0]+[0, .0010, 0], g[1])), (12, 12, 13))      # the black band behind the glass's upper edge
def rear(c):
    """Two small seats: straight back of suede with a leather strip in the middle, cushions hollowed out, belts and red buckles."""
    r = 23; cs, sn = np.cos(rad(r)), np.sin(rad(r)); k = lambda x: Fr((x, -.335, .918), (-1, 0, 0), (0, cs, sn)); H = .600
    for s in (-1, 1):
        W, w = .390, (.0, .16, .455, .47, .485, 1); v = np.array([0, .02, .05, .2, .35, .455, .47, .485, .65, .85, .95, .985, 1]); u = np.array([-1, -.985, -.95, -.6, -.2, .2, .6, .95, .985, 1]); g = np.zeros((len(v), len(u), 3))
        for i, a in enumerate(v): e = min(a, 1-a); z = .012*np.cos(u*pi/2)*np.sin(pi*a)+.040*np.sqrt(np.clip(np.minimum(e/.05, 1), 0, 1))*np.sqrt(np.clip((1-np.abs(u))/.05, 0, 1)); z -= .005*(abs(a-.47) < .002); g[i] = np.stack([u*W/2, np.full(len(u), a*H), z], 1)
        q = grid(np.swapaxes(g, 0, 1)); f = k(s*(.066+W/2)); q = q if np.cross(*(q[0][q[1][40]][1:]-q[0][q[1][40]][0]))[2] > 0 else flip(q); c.add('Suede', q, ALC, f, 55)
    c.add('Hard', plate(rect(.128, H, .008, 2, 0, H/2), .04, .008, seg=2), HIDE, k(0).at(0, 0, .042), 55)
    for s in (-1, 1):                                                                        # a bucket for each: the far edge rises, the middle sinks
        U = np.array([-1, -.92, -.78, -.61, -.42, -.21, 0, .21, .42, .61, .78, .92, 1]); V = np.r_[0, .04, np.linspace(.12, .88, 7), .95, 1]; G = np.array([[[s*.292+u*.205, -.196-.100*(1-t)**.8-.024*np.cos(u*pi/2)**.8*np.sin(pi*min(1, .25+t*.8))-.12*smooth(.90, 1.0, t)**2-.012*smooth(.86, 1, abs(u)), .930-t*.415-.020*smooth(.86, 1, t)] for u in U] for t in V]); q = grid(G); q = q if np.cross(*(q[0][q[1][60]][1:]-q[0][q[1][60]][0]))[1] > 0 else flip(q); m = np.abs(q[0][q[1]].mean(1)[:, 0]-s*.292) < .125; t = q[0][q[1]].mean(1)[:, 2]; m &= (t < .8802)
        c.add('Suede', (q[0], q[1][m]), ALC, None, 60); c.add('Hard', (q[0], q[1][~m]), HIDE, None, 60)
        c.add('Hard', rbox(.024, .070, .016, .004), (17, 17, 19), Fr((s*.075, -.215, .845), (1, 0, 0), (0, .8, -.6))); c.add('Detail', key(.0165, .0225, .004, .001), fr=Fr.look((s*.075, -.1845, .8221), (0, .8, -.6), (1, 0, 0)), sw='red')
    c.add('Hard', plate(rect(.150, .44, .03, 3), .10, .012, seg=2), HIDE, Fr.look((0, -.196, .735), (0, 1, .02), (0, 0, -1)), 55)
def sills(c):
    """The scuff plates under the doors: the old ones hang on the door itself, so the body gets its own."""
    for s in (-1, 1):
        zz = np.array([-.78, -.60, -.40, -.20, 0, .20, .36, .43]); dx = curve([-.8, 0, .2, .36, .43], [0, 0, -.0035, -.0060, -.0075]); G = np.array([[(s*(x+float(dx(z))), y, z) for x, y in ((.664, -.4885), (.678, -.482), (.685, -.462), (.6875, -.40), (.6880, -.3600), (.6905, -.3540), (.7000, -.3532), (.7530, -.3532), (.7580, -.3570), (.7620, -.3740), (.826, -.468))] for z in zz])
        g = grid(G); g = g if np.cross(G[1, 3]-G[0, 3], G[0, 4]-G[0, 3])[0]*s > 0 else flip(g); t = g[0][g[1]].mean(1); n = np.cross(g[0][g[1]][:, 1]-g[0][g[1]][:, 0], g[0][g[1]][:, 2]-g[0][g[1]][:, 0]); g = g if (n[np.abs(t[:, 0]) < .6885][:, 0]*s < 0).mean() > .5 else flip(g); c.add('Hard', g, tone(g[0], LOW, .06, .12, 17), None, 50)
        c.add('Detail', plate(rect(.44, .034, .006, 2), .002, .0008), fr=Fr.look((s*.7265, -.3492, -.12), (0, 1, 0), (-1, 0, 0)), sw='satin')
    for s in (-1, 1): K = np.array([[(s*x, y, z) for y in (-.3530, -.30, -.20, -.10, -.02)] for x, z in ((.6905, -.765), (.6905, -.65), (.6900, -.52), (.6905, -.4935), (.6960, -.4890))]); g = grid(K); g = g if np.cross(*(g[0][g[1][0]][1:]-g[0][g[1][0]][0]))[0]*s < 0 else flip(g); c.add('Hard', g, tone(g[0], LOW, .06, .12, 19), None, 50); c.add('Hard', flip((g[0]+[s*.003, 0, 0], g[1])), LOW)
def belts(c):
    for s in (-1, 1):
        belt(c, [(s*.6420, .320, .652), (s*.6380, .250, .605), (s*.6430, .100, .575), (s*.6480, -.060, .515), (s*.6530, -.180, .470), (s*.6560, -.300, .440)], nrm=(0, .2, -1), col=(33, 33, 36)); c.add('Hard', rbox(.020, .060, .050, .008), (27, 27, 30), Fr((s*.6440, .335, .662))); c.add('Detail', plate(rect(.052, .034, .006, 2), .003, .001), fr=Fr.look((s*.6400, .020, .5400), (-s*.35, .1, -1)), sw='rubber')
        belt(c, [(s*.500, .262, 1.150), (s*.495, .120, 1.075), (s*.490, -.060, .998), (s*.480, -.220, .930)], nrm=(1, 0, 0), col=(48, 48, 52)); c.add('Hard', rbox(.070, .022, .040, .006), (28, 28, 31), Fr((s*.500, .268, 1.160)))
def old(c, car):
    """The old model's lining, pillars, floor and back panels close the car up: they come over with new colours."""
    p = car.P['Body_Cabin']; m = p.mean(1); lo, hi = p.min(1), p.max(1); ax = np.abs(p[..., 0]); seats = (ax.max(1) < .637) & (lo[:, 2] > .18) & (hi[:, 2] < .66) & (hi[:, 1] < .38) & (lo[:, 1] > -.44); strap = (ax.min(1) > .59) & (ax.max(1) < .66) & (lo[:, 2] > .39) & (hi[:, 2] < .68) & (hi[:, 1] < .335) & (hi[:, 1] < .335) & (lo[:, 1] > -.33)
    small = (ax.max(1) < .13) & (hi[:, 2] < -.15) & (lo[:, 1] > .36); roof = (lo[:, 1] > .25) & ~small | (ax.min(1) > .60) & (lo[:, 1] > .155) & (hi[:, 2] < .1) & (hi[:, 1] > .18); floor = (hi[:, 1] < -.195) & ~seats; kick = (ax.min(1) > .688) & (hi[:, 2] < -.40) & (hi[:, 1] < .17); back = (lo[:, 2] > .44) | (ax.min(1) > .60) & (hi[:, 2] > .42) & (lo[:, 2] > .25); up = back & (lo[:, 1] > .30)
    cush = (lo[:, 1] > -.44) & (hi[:, 1] < -.285) & (ax.max(1) < .57) & (lo[:, 2] > -.24) & (hi[:, 2] < .40); floor &= ~cush & (ax.max(1) < .90) & ~((ax.max(1) < .15) & (lo[:, 1] > -.232) & (lo[:, 2] > -.62)); keep = (roof | floor | kick | back) & ~seats & ~strap & ~cush; c.taken = {'Body_Cabin': keep}; n = car.N['Body_Cabin']
    for q, part, col in ((keep & (roof | up), 'Suede', ROOF), (keep & (floor | kick) & ~roof & ~up, 'Suede', FLOOR), (keep & back & ~roof & ~up & ~floor & ~kick, 'Hard', PILLAR)): c.raw(part, p[q], col, 40, 'old')
    for D, k in (('Door_R', 'DR__Body_Cabin'), ('Door_L', 'DL__Body_Cabin')): p = car.P[k]; q = (p[..., 1].min(1) > .16) | (p[..., 1].min(1) > .135) & (p[..., 1].max(1) > .156) & (p[..., 2].max(1) < -.41) & (np.abs(p[..., 0]).min(1) > .71) | (np.abs(p[..., 0]).min(1) > .712) | (p[..., 2].min(1) > .54) | (p[..., 2].min(1) > .42) & (np.abs(p[..., 0]).max(1) > .70); c.taken[k] = q; c.raw(D+'.Hard', p[q], PILLAR, 40, 'old')

def skins(c, car):
    """The body's bare black backs that a head in one of the four seats still sees: a pillar foot or a door edge, not a hole. On the body they become black plastic themselves, on the doors (which stay the car's own) they get a thin skin 4.2 mm in front."""
    from build import cover; new = np.concatenate([np.asarray(x['p'], float) for x in c.L]); cover(c, car); left = np.asarray(c.L.pop()['p'], float); T = Tree(np.concatenate([new]+[p for k, p in car.P.items() if not k.startswith('src/') and k.split('__')[-1] not in ('Body_Cabin', 'Body_JambCover', 'Body_Chrome') and 'SteeringWheel' not in k])); W = np.array([[a/6, b/6, 1-a/6-b/6] for a in range(7) for b in range(7-a)])*.96+.04/3; say_ = []
    for k, part in (('Body_JambCover', 'Hard'), ('DR__Body_JambCover', 'Door_R.Hard'), ('DL__Body_JambCover', 'Door_L.Hard')):
        p = left if part == 'Hard' else car.P[k]; n = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); l = np.linalg.norm(n, axis=1); n = n/np.maximum(l, 1e-12)[:, None]; ok = np.where((l > 1e-6) & (np.abs(p[..., 0]).min(1) < .80) & (p[..., 1].min(1) > -.52) & (p[..., 2].min(1) > -.92) & (p[..., 2].max(1) < 1.7))[0]; seen = np.zeros(len(p))
        for e in [A(x*q, y, z) for q in (-1, 1) for x, y, z in ((.343, .37, .28), (.343, .29, .14), (.25, .42, .20), (.36, .40, .86))]:
            t = ok[((e-p[ok, 0])*n[ok]).sum(1) > .01]; d = np.einsum('kj,njc->nkc', W, p[t]).reshape(-1, 3)-e; L = np.linalg.norm(d, axis=1); h, _ = T.hit(np.repeat(e[None], len(d), 0), d/L[:, None], 9.); seen[t] = np.maximum(seen[t], (h > L-.0015).reshape(len(t), -1).sum(1))
        q = seen > (0 if part == 'Hard' else 2); say_.append(int(q.sum()))
        if part != 'Hard': q &= ~((np.abs(p[..., 0]).max(1) > .772) & (p[..., 2].min(1) < -.535) & (p[..., 1].max(1) > .160)); c.raw(part, p[q]+n[q][:, None]*.0042, PILLAR, 30); continue
        key = lambda v: [x.tobytes() for x in np.round(v.reshape(len(v), 9)*1e5).astype(np.int64)]; gone = set(key(p[q])); m = np.array([x not in gone for x in key(car.P[k])]); c.raw(part, p[q], PILLAR, 30, 'old')
        for tab in (car.P, car.N, car.UV): tab[k] = tab[k][m]
    print('  bare black backs made plastic (body, right door, left door):', say_)

def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); add = c.add
    dash(c, car); D, needles = cluster(c); stack(c); console(c); w, tilt = wheel(c); pedals(c)
    seat_(c, .372, .370, -1); seat_(c, -.372, .300, 1)
    door(c, car, 1); door(c, car, -1); rear(c); sills(c); belts(c); old(c, car); mirror(c)
    for s in (-1, 1): add('Suede', rbox(.37, .135, .012, .0055, 1), ROOF, Fr((s*.300, .4600, -.066), (1, -s*.085, 0), (0, -.075, -1)), 60)
    roomlamp(c, Fr.look((0, .4660, -.085), (0, -1, -.06), (0, 0, -1)), w=.150, l=.080)
    for x, z0, z1, wd in ((.41, -.60, .02, .40), (-.41, -.70, .02, .44)):
        f = Fr.look((x, -.4800, (z0+z1)/2), (0, 1, 0), (0, 0, -1)); add('Suede', plate(rect(wd, z1-z0, .05, 3), .008, .003), (18, 18, 20), f); [add('Suede', bar(wd-.06, .006, .0025, faces='FUD'), (11, 11, 12), f.at(0, y, .0042)) for y in np.arange(-(z1-z0)/2+.05, (z1-z0)/2-.04, .024)]
    eye = [.343, .37, .28]
    c.info = dict(cover=['Body_JambCover'], merge=dict(Leather='Hard', Carpet='Suede', Gloss='Detail'), tilt=tilt, eye=eye, ref=['Body_Chrome', 'Body_Base', 'Body_Exhaust', 'SeeThrough_Lens_Clear', 'SeeThrough_Lens_Orange', 'SeeThrough_Lens_Red'], old=['Body_Cabin', 'SteeringWheel_t17', 'SteeringWheel_t17.001'], needles=needles, dial=D,
        scales=dict(speed=('kmh', '0:138,260:383.2'), rpm=('redline', '0:-137.5,7400:31.6,9000:68.15'), fuel=('share', '0:90,1:0'), waterCH=('share', '0:180,1:90')), wheel=w.o.tolist(),
        views=dict(eye=dict(eye=eye, down=14, fov=62), r33=dict(eye=[.0, .44, .36], at=[.0, -.02, -.42], fov=66), r34=dict(eye=[-.02, .36, .12], at=[.36, .06, -.45], fov=50), r35=dict(eye=[.343, .235, .02], at=[.343, .099, -.476], fov=26), r36=dict(eye=[-.10, .06, .02], at=[.015, -.075, -.33], fov=36), r39=dict(eye=[-.20, .30, .02], at=[.05, -.12, -.22], fov=42), r38=dict(eye=[-.42, .12, .12], at=[.04, -.12, -.17], fov=42),
            r46=dict(eye=[.30, .16, .02], at=[.68, -.03, -.15], fov=42), r47=dict(eye=[1.28, .42, -.22], at=[.30, -.06, .28], fov=46, hide=['DR', 'Door_R', 'Paint', 'Window']), r48=dict(eye=[1.05, .38, .62], at=[.15, -.05, -.05], fov=50, hide=['DR', 'Door_R', 'Paint', 'Window']), r49=dict(eye=[-.25, .33, .10], at=[.05, -.04, 1.0], fov=55), r41=dict(eye=[.32, -.02, -.12], at=[.32, -.33, -.66], fov=60),
            doorL=dict(eye=[.20, .30, .10], at=[-.70, -.04, -.10], fov=58), roof=dict(eye=[.0, .12, .45], at=[0, .46, -.2], fov=80), seats=dict(eye=[0, .42, -.55], at=[0, -.08, .5], fov=78), out=dict(eye=[2.3, .75, -.55], at=[0, .12, 0], fov=40), outF=dict(eye=[1.0, 1.0, -2.5], at=[0, .15, -.2], fov=40), dash=dict(eye=[0, .42, .52], at=[0, .02, -.4], fov=46), back2=dict(eye=[-.36, .40, .86], at=[-.52, -.20, .50], fov=62), doorR=dict(eye=[.30, .34, .22], at=[.70, -.02, -.12], fov=62), left=dict(eye=[.343, .37, .28], at=[-.45, .12, -.35], fov=62)))
    skins(c, car); return c
