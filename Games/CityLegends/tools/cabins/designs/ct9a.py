"""Ronin CT9A (the 2005-2007 rally saloon, 6-speed manual), the Japanese car: driver on the right.
Dials from the owner's photo of a Japanese cluster (imports/refs), the rest from the study note "Cars against the real ones/01 JDM a.md" and the shape of the car's own old dash. All numbers in metres."""
from kit import *
from car import comps
ID = 'ronin_ct9a'
DASH, LOW, FACE, SEAT, LINER, PILLAR, CARPET, WEAVE, CARBON, CARD = (37, 37, 40), (32, 32, 35), (27, 27, 30), (38, 38, 41), (152, 150, 145), (142, 140, 136), (22, 23, 25), (104, 105, 109), (72, 72, 76), (44, 44, 47)
GLOW = (255, 78, 40)
# the dials' places on their plate, metres from its middle: x, y, radius
RPM, KMH, TEMP, FUEL = (-.104, -.006, .0455), (.006, -.001, .0555), (.134, .012, .0235), (.129, -.032, .0235)
HUB_T, HUB_F = (.139, .009), (.133, -.0345)

def pictures(s):
    s.put('cloth', 300, 300, cloth(base=(27, 27, 30), line=(40, 40, 44), style='plain', seed=5), 1., r=.96); s.put('suede', 220, 90, cloth(base=(56, 43, 46), style='plain', seed=8), 1., r=.96)
    def dials(p):                                                                       # 320 x 130 mm, dark faces, everything on them red-orange
        p.box(0, 0, p.w, p.h, (12, 12, 13), .5); X, Y = lambda x: p.w/2+x*1000, lambda y: p.h/2-y*1000
        x, y, r = X(KMH[0]), Y(KMH[1]), 52; dial(p, x, y, r, -125, 107, 9, 10, list(range(0, 181, 20)), col=GLOW, size=6.6, inside=.74, w=.5); p.text(x+34, y+23.5, 'km/h', 4, GLOW, 'din'); p.box(x-19, y+18, x+19, y+30.5, (24, 24, 26), .4, rad=1); p.box(x-17, y+19.5, x+17, y+29, (122, 127, 112), .25); seg7(p, x-14, y+21.6, '086421', 5, (34, 37, 32), .15)
        x, y, r = X(RPM[0]), Y(RPM[1]), 42.5; dial(p, x, y, r, -130, 130, 9, 10, list(range(10)), col=GLOW, size=7, inside=.73, w=.45); p.arc(x, y, 40.6, 81, 130, 3.6, (226, 30, 24)); p.text(x+1, y+15.5, 'X1000', 4, GLOW, 'din'); p.text(x+1, y+21, 'r/min', 4, GLOW, 'din')
        for (hx, hy), hi, lo, ic in ((HUB_T, 'H', 'C', 'temp'), (HUB_F, 'F', 'E', 'pump')):
            cx, cy = X(hx), Y(hy)
            for i, a in enumerate(np.linspace(-125, -57, 9)): q = np.radians(a); d = np.array([np.sin(q), -np.cos(q)]); o = np.array([cx, cy]); p.line([o+d*20.5, o+d*(16.5 if i % 4 == 0 else 18)], .9 if i % 4 == 0 else .5, GLOW)
            p.text(cx-15.5, cy-13.5, hi, 4.4, GLOW, 'din'); p.text(cx-15, cy+15.5, lo, 4.4, GLOW, 'din'); icon(p, ic, cx-23.5, cy-1, 5.5, GLOW)
        for x in (KMH[0]-.030, KMH[0]+.030): p.dot(X(x), Y(KMH[1]), 1.2, (44, 44, 46), .3)
    s.put('dials', 320, 130, dials, 1.9)
    btn = lambda p, x, y, w, h, t=None, ic=None, z=2.8: (p.box(x, y, x+w, y+h, (31, 32, 35), .5, rad=.9), p.text(x+w/2, y+h/2, t, z, DIMW, 'narrow') if t else None, icon(p, ic, x+w/2, y+h/2, z*1.5, DIMW) if ic else None)
    def radio(p):                                                                       # a plain two-deck radio of its time, our own drawing
        p.box(0, 0, p.w, p.h, (19, 20, 22), .42); p.frame(.6, .6, p.w-.6, p.h-.6, .5, (44, 45, 49), .4); p.line([(1, 50), (177, 50)], .9, (6, 6, 7)); p.box(34, 5, 144, 8.4, (4, 4, 5), .3, rad=1.6); p.box(19, 12, 159, 29, (9, 10, 11), .1, rad=1.2)      # sleeping glass: the game draws the living line on it
        for i in range(6): btn(p, 34+i*18.6, 34, 17, 9.5, str(i+1))
        for x, t in ((20, 'AM'), (148, 'FM')): btn(p, x, 34, 11.5, 9.5, t)
        p.box(24, 60, 154, 64.5, (4, 4, 5), .3, rad=2); [btn(p, 24+i*22.2, 72, 19, 9, ic=k) for i, k in enumerate(('left', 'right', 'up', 'down', 'recirc', 'fan')) if i < 4]; btn(p, 113, 72, 19, 9, 'CD'); btn(p, 135, 72, 19, 9, 'TAPE'); p.box(30, 87, 148, 88.2, (52, 53, 57), .5)
        for x in (10, 168): p.dot(x, 20.5, 6.8, (30, 31, 34), .4); p.ring(x, 20.5, 6.8, .5, (72, 73, 78))
        p.text(10, 31, 'VOL', 2.5, DIMW, 'narrow'); p.text(168, 31, 'TUNE', 2.5, DIMW, 'narrow')
    s.put('radio', 178, 100, radio, 2.)
    def climate(p):                                                                     # the plate round the three climate knobs
        p.box(0, 0, p.w, p.h, (22, 23, 25), .5); y = p.h/2+1
        for i, x in enumerate((34, p.w/2, p.w-34)):
            for k in range(13):
                a = np.radians(-132+k*22); d = np.array([np.sin(a), -np.cos(a)]); o = np.array([x, y]); f = k/12; p.line([o+d*22.4, o+d*24.6], 1.5 if i == 0 else .6, (int(60+170*f), int(92-50*f), int(214-180*f)) if i == 0 else DIMW)
        for a, t in ((-132, '0'), (-66, '1'), (0, '2'), (66, '3'), (132, '4')): q = np.radians(a); p.text(p.w/2+np.sin(q)*27.4, y-np.cos(q)*27.4 if a else 2.4, t, 3.2, DIMW, 'narrow')
        for a, ic in ((-110, 'face'), (-55, 'face'), (55, 'car'), (110, 'front')): q = np.radians(a); icon(p, ic, p.w-34+np.sin(q)*28, y-np.cos(q)*28, 4.6, DIMW, .4)
        icon(p, 'fan', p.w/2-31, 7, 5.5, DIMW)
    s.put('climate', 206, 60, climate, 2.)
    s.put('clock', 52, 20, lambda p: (p.box(0, 0, p.w, p.h, (9, 9, 10), .12, rad=1.2)), 1.5); s.put('hazard', 34, 19, lambda p: (p.box(0, 0, p.w, p.h, (168, 24, 22), .45, rad=1), icon(p, 'hazard', 17, 9.5, 10, (240, 236, 230), .9)), 2.2)
    s.put('acsw', 26, 14, lambda p: (p.box(0, 0, p.w, p.h, (30, 31, 34), .5, rad=1), p.text(13, 6, 'A/C', 4, DIMW, 'narrow'), p.box(9, 10.5, 17, 11.6, (90, 230, 80))), 2.); s.put('rear', 26, 14, lambda p: (p.box(0, 0, p.w, p.h, (30, 31, 34), .5, rad=1), icon(p, 'rear', 13, 6.5, 7, DIMW, .5)), 2.); s.put('recirc', 26, 14, lambda p: (p.box(0, 0, p.w, p.h, (30, 31, 34), .5, rad=1), icon(p, 'recirc', 13, 7, 9, DIMW, .5)), 2.)
    def mirror(p): p.box(0, 0, p.w, p.h, (18, 18, 20), .3, rad=3); p.box(5, 10, 35, 39, (34, 35, 38), .5, rad=2); [icon(p, k, x, y, 3.6, LIT) for k, x, y in (('up', 20, 14.5), ('down', 20, 34.5), ('left', 8.5, 24.5), ('right', 31.5, 24.5))]; p.text(8, 5, 'L', 3, DIMW, 'narrow'); p.text(32, 5, 'R', 3, DIMW, 'narrow'); p.box(13, 2.8, 27, 7.4, (36, 37, 40), .5, rad=1)
    s.put('mirror', 40, 42, mirror, 2.)
    s.put('stalk_wiper', 36, 11, lambda p: (p.box(0, 0, p.w, p.h, (24, 24, 26), .55), icon(p, 'wiper', 7, 5.5, 7, LIT, .6), p.text(22, 3.4, 'INT  LO  HI', 2.6, DIMW, 'narrow'), p.line([(14, 6.4), (31, 6.4)], .4, DIMW)), 2.2)
    s.put('stalk_light', 36, 11, lambda p: (p.box(0, 0, p.w, p.h, (24, 24, 26), .55), icon(p, 'beam', 28, 5.5, 7, LIT, .6), p.text(12, 3.6, 'OFF   ON', 2.6, DIMW, 'narrow'), p.line([(3, 6.4), (21, 6.4)], .4, DIMW)), 2.2)
    s.put('key', 50, 50, lambda p: (p.box(0, 0, 50, 50, (24, 24, 26), .5), [p.text(25+16*np.sin(np.radians(a)), 25-19*np.cos(np.radians(a)), t, 4.2, DIMW, 'narrow') for a, t in ((-100, 'LOCK'), (-48, 'ACC'), (0, 'ON'), (48, 'START'))]), 1.3)
    s.put('shift', 26, 26, lambda p: (p.box(0, 0, 26, 26, (18, 18, 20), .4), [p.line(q, .7, LIT) for q in (((5, 13), (22, 13)), ((10, 8.5), (10, 17.5)), ((16, 8.5), (16, 17.5)), ((22, 8.5), (22, 17.5)), ((5, 13), (5, 17.5)))], [p.text(x, y, t, 3.4, LIT, 'din') for x, y, t in ((10, 5.6, '1'), (10, 20.6, '2'), (16, 5.6, '3'), (16, 20.6, '4'), (22, 5.6, '5'), (22, 20.6, '6'), (5, 20.6, 'R'))]), 2.4)
    def win(p, four=True):
        p.box(0, 0, p.w, p.h, (20, 21, 23), .4, rad=2); xs = [p.w/2-8.5, p.w/2+8.5] if four else [p.w/2]
        for j in range(2 if four else 1):
            for x in xs: y = 40+j*28; p.box(x-7.4, y-11, x+7.4, y+11, (36, 37, 40), .45, rad=1.4); p.box(x-6.4, y+1, x+6.4, y+10, (62, 64, 68), .4, rad=1); icon(p, 'window', x, y-5, 5.6, DIMW, .5)
        if four: [p.box(x-6.6, 9, x+6.6, 20, (34, 35, 38), .45, rad=1) for x in xs]; icon(p, 'lock', xs[0], 14.5, 5.5, DIMW, .5); icon(p, 'window', xs[1], 14.5, 5.5, DIMW, .5)
    s.put('win4', 40, 90, win, 1.8); s.put('win1', 30, 60, lambda p: win(p, False), 1.8)
    def mesh(p):
        p.box(0, 0, p.w, p.h, (30, 31, 34), .85)
        for i, y in enumerate(np.arange(1.2, p.h, 2.5)): [p.dot(x, y, .72, (10, 10, 11)) for x in np.arange(1.2+(i % 2)*1.4, p.w, 2.8)]
    s.put('mesh', 110, 90, mesh, 1.2); return s.pack()

def round_vent(c, fr, R=.034, n=5):
    """A round vent that turns in its ring: dark throat, slats, a wheel at the side."""
    c.add('Hard', lathe([(R*.90, -.004), (R*.93, .0045), (R*1.0, .0062), (R*1.10, .0045), (R*1.14, -.001)], 32), (34, 34, 37), fr); c.add('Hard', lathe([(R*.90, -.004), (R*.86, -.026)], 28), (15, 15, 17), fr); c.add('Hard', disc(circle(R*.86, 24), -.026), (7, 7, 8), fr)
    for i in range(n): y = ((i+.5)/n-.5)*R*1.62; w = 2*np.sqrt(max((R*.885)**2-y*y, 1e-6)); c.add('Hard', bar(w, .0026, .014, faces='FUD'), (24, 24, 27), fr.at(0, y, -.006).turn('x', -12))
    c.add('Hard', bar(.0028, R*1.56, .008, faces='FLR'), (24, 24, 27), fr.at(0, 0, -.0125)); c.add('Hard', key(.012, .0055, .007, .001), (40, 40, 43), fr.at(0, 0, .0008))

def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); add = c.add
    # ---- 1. the dash: a low flat top, a brow over the dials, a leaning graphite strip with the vents, the knee side below. (Measured from the car's old dash, mirrored.)
    ZW = curve([0, .3, .45, .58, .66, .72], [-1.082, -1.068, -1.042, -1.012, -.984, -.965]); TOP = curve([-1.10, -1.0, -.92, -.80, -.745, -.60], [.0790, .0835, .0812, .0735, .0640, .052])
    LIP = curve([.150, .176, .20, .225, .26, .30, .345, .385, .43, .48, .52, .56, .60, .64, .72], [.050, .056, .067, .082, .102, .116, .1240, .1260, .124, .115, .102, .087, .073, .063, .057]); wide = lambda q: np.interp(q[..., 2], [-1.0, -.95, -.89, -.84, -.77, -.735, -.72, -.6], [.655, .684, .712, .726, .725, .706, .697, .694])
    a40 = rad(40); V = Fr.look((0, .0045, -.670), (0, np.sin(a40), np.cos(a40))); onV = lambda v: (-.670-v*np.sin(a40), .0045+v*np.cos(a40)); end = lambda x: smooth(.655, .70, abs(x)); KS = np.array((0, .08, .25, .45, .65, .84, 1.))
    def left(x):
        w = ZW(abs(x))+.012; zz = w+(-.752-w)*KS; e = end(x); y = TOP(zz)-.012*e-.006*smooth(w+.09, w, zz); q = soft([(zz[-1], y[-1]), (-.728, .0565), (-.712, .0500), onV(.0475), onV(.0440)], [0, .012, .010, .006, 0], 3); return np.array(list(np.stack([zz[:-1], y[:-1]], 1))+list(q))
    def right(x):
        l = float(LIP(x)); w = ZW(abs(x))+.012; e = end(x); zz = w+(-.672-w)*KS; y = TOP(zz)+(l-TOP(zz))*smooth(-.94, -.715, zz)-.010*e; q = soft([(zz[-1], y[-1]), (-.650, l-.0015-.010*e), (-.6345, l-.0040-.010*e), (-.6300, l-.0105-.008*e), (-.6375, l-.0165-.006*e)], [0, .010, .006, .005, 0], 3); return np.array(list(np.stack([zz[:-1], y[:-1]], 1))+list(q))
    for f, xs in ((left, np.r_[-.727, -.703, -.688, -.672, -.655, np.linspace(-.62, .12, 12), .150, .178]), (right, np.r_[.178, .19, .205, .225, .25, np.linspace(.28, .50, 10), .53, .56, .60, .64, .668, .685, .703, .727])):
        s = np.array([f(x) for x in xs]); P = np.stack([np.repeat(xs[:, None], s.shape[1], 1), s[..., 1], s[..., 0]], -1); g = grid(np.swapaxes(P, 0, 1)); add('Hard', g, tone(g[0], DASH, .13, .16), crease=50); q = c.L[-1]['p']; q[..., 0] = np.clip(q[..., 0], -wide(q), wide(q))
    # the passenger's airbag lid (a fine line), the de-mist slots at the windscreen
    o = cuts(rect(.36, .15, .018, 3, -.40, -.915), xs=np.linspace(-.56, -.24, 6), ys=(-.96, -.87)); add('Hard', tube(np.stack([o[:, 0], TOP(o[:, 1])+.0002, o[:, 1]], 1), .0013, 3, closed=True), (18, 18, 20))
    for x0, x1 in ((-.50, -.08), (.08, .50)): xm = np.linspace(x0, x1, 9); [add('Hard', sweep(np.stack([xm, TOP(ZW(np.abs(xm))+.040+d)-.0012+h_, ZW(np.abs(xm))+.040+d], 1), rect(.0105 if h_ else .003, .0014), (0, 1, 0)), col) for d, h_, col in ((0, .0046, (12, 12, 13)),)]
    # ---- 2. the graphite strip with the middle vents, the clock, the hazard button and the passenger's round vent
    hv = [rect(.082, .058, .006, 2, s*.079, -.001) for s in (-1, 1)]; hc, hh = rect(.0525, .0205, .002, 1, 0, .0165), rect(.0345, .0195, .002, 1, 0, -.0150); ho = circle(.0345, 28, -.640, .0)
    out = poly([(-.692, -.0445), (.176, -.0445), (.176, .0445), (-.692, .0445)], [.030, .003, .003, .030], 4); add('Gloss', plate(out, .014, .0028, [(h, .003, .0012) for h in hv+[ho]]+[(h, .004, .0008) for h in (hc, hh)], seg=2), CARBON, V)          # the Japanese car has the carbon look here (abroad: plain graphite)
    add('Hard', bar(.856, .036, .002, faces='F'), (12, 12, 13), Fr.look((-.247, .037, -.7085), (0, 0, 1))); add('Hard', bar(.060, .110, .002, faces='F'), (12, 12, 13), Fr.look((.182, .000, -.7125), (0, 0, 1)))      # behind the slit between the dash's lip and the strip: else one looks into the engine bay
    for h in hv: q, s = (h.min(0)+h.max(0))/2, np.ptp(h, axis=0); vent(c, V.at(*q, 0), *s, 5, .026, vanes=3)
    round_vent(c, V.at(-.640, 0, .0005), .0345)
    for h, n, z in ((hc, 'clock', -.0030), (hh, 'hazard', .0025)): q, s = (h.min(0)+h.max(0))/2, np.ptp(h, axis=0)-.0012; add('Detail', plate(rect(*s, .0015, 1), .007, .001, uvbox=(-s[0]/2, -s[1]/2, s[0]/2, s[1]/2, *c.sheet.uv[n])), fr=V.at(*q, z), keep=True)
    c.screen('seg', 'ct9aClock', V.at(0, .0165, -.0030), .046, .0155, glass=False)
    # ---- 3. below the strip: knee side and glove box, swelling towards the middle stack
    a26 = rad(26); S = Fr.look((0, -.138, -.5865), (0, np.sin(a26), np.cos(a26))); sy = lambda y: (y+.138)/np.cos(a26); zs = lambda y: -.5865-(y+.138)*np.tan(a26)-.0085
    base = A((-.6480, -.0300), (-.6400, -.0330), (-.632, -.044), (-.622, -.060), (-.6145, -.085), (-.612, -.105), (-.610, -.135), (-.610, -.160), (-.614, -.185), (-.622, -.205), (-.636, -.222), (-.655, -.233), (-.72, -.248), (-.80, -.258))
    swell = lambda x: 1-smooth(.118, .235, np.abs(x)); F = lambda x, y, z: z+(zs(y)-z)*swell(x)*(y > -.245)+(np.maximum(zs(-.245), z)-z)*swell(x)*(y <= -.245)*smooth(-.262, -.245, y)
    for s, xs in ((-1, np.r_[.092, .104, .116, .124, .136, .15, .168, .19, .215, .24, .30, .38, .46, .54, .62, .66, .68, .692]), (1, np.r_[.092, .104, .116, .124, .136, .15, .168, .19, .215, .24, .30, .38, .46, .54, .62, .66, .68, .692])):
        P = np.array([[[s*x, y, F(x, y, z)-.016*smooth(.672, .70, x)] for x in xs] for z, y in base]); g = grid(P); g = g if s > 0 else flip(g); add('Hard', g, tone(g[0], LOW, .12, .15, 7), crease=45)
    g = grid(np.array([[[x, y, z] for x in (-.13, 0, .13)] for z, y in ((-.6455, -.0455), (-.6480, -.0360), (-.6475, -.0260))])); add('Hard', g if np.cross(*(g[0][g[1][0]][1:]-g[0][g[1][0]][0]))[2] > 0 else flip(g), LOW)
    for s, f in ((-1, left), (1, right)):                                                    # the closed ends of the dash, seen with a door open
        q = [tuple(v) for v in f(s*.690) if -.96 < v[0]]+[tuple(v) for v in base]+[(-.955, -.270)]; o = Polygon(q).buffer(0); o = max(getattr(o, 'geoms', [o]), key=lambda g: g.area); V_, F_ = fill(np.array(o.exterior.coords)[:-1][::1 if o.exterior.is_ccw else -1]); V_ = np.c_[np.full(len(V_), s*.6905), V_[:, 1], V_[:, 0]]; k = np.cross(*(V_[F_[0]][1:]-V_[F_[0]][0]))[0]; add('Hard', (V_, F_ if k*s > 0 else F_[:, ::-1]), LOW)
    yy, zz = base[1:, 1][::-1], base[1:, 0][::-1]; face = lambda x, y: float(F(abs(x), y, np.interp(y, yy, zz)))
    q = [(x, -.066) for x in np.linspace(-.655, -.205, 7)]+[(-.200, y) for y in (-.074, -.12, -.17, -.205)]+[(x, -.212) for x in np.linspace(-.210, -.650, 7)]+[(-.660, y) for y in (-.205, -.17, -.12, -.074)]; add('Hard', tube(np.array([[x, y, face(x, y)+.0004] for x, y in q]), .0015, 3, (0, 0, 1), closed=True), (14, 14, 16))
    f = Fr.look((-.43, -.088, face(-.43, -.088)), (0, -.08, 1)); add('Hard', plate(rect(.088, .026, .005, 2), .006, .0015, [(rect(.076, .016, .003, 2), .003, .0008)]), FACE, f.at(0, 0, .0042)); add('Hard', plate(rect(.074, .014, .003, 2), .004, .0008), (36, 36, 39), f.at(0, 0, .0012))
    for i, n in enumerate(('mirror',)): f = Fr.look((.640, -.105, face(.64, -.105)), (0, .03, 1)); picture(c, n, f.at(0, 0, .0050), .040, .042, .003, .007, .0012)
    add('Hard', key(.026, .034, .006, .0012, None, .002), (22, 22, 24), [Fr.look((x, -.105, face(x, -.105)+.0042), (0, .03, 1)) for x in (.596, .564)]); f = Fr.look((.585, -.190, face(.585, -.19)), (0, -.35, 1)); add('Hard', plate(rect(.066, .030, .006, 2), .005, .002), (26, 26, 29), f.at(0, 0, .0042))
    # ---- 4. the brow's face with the driver's round vent, the hollow with the dials
    BP = Fr.look((.385, .036, -.6465), (0, -.10, 1)); by = lambda y: (y-.036)/.995; tx = lambda x, d: by(float(LIP(x))-d)
    out = [(.697-.385, by(-.052)), (.697-.385, tx(.69, .0125)-.006)]+[(x-.385, tx(x, .0125)) for x in (.68, .64, .60, .56, .52, .48, .43, .385, .345, .30, .26, .225, .20, .183)]+[(.183-.385, by(-.052))]; out = poly(out, [.012, .006]+[0]*14+[.004], 3)
    clu = poly([(-.170, by(-.046)), (.163, by(-.046)), (.1665, tx(.5515, .0190)-.004)]+[(x-.385, tx(x, .0175)) for x in (.52, .48, .43, .385, .345, .30, .26)]+[(-.1715, tx(.2135, .0190))], [.022, .022, .022]+[.03]*7+[.02], 4); hr = circle(.0345, 28, .640-.385, by(.0045))
    add('Hard', plate(out, .016, .003, [(clu, .005, .003), (hr, .003, .001)]), FACE, BP); round_vent(c, BP.at(.640-.385, by(.0045), .0005), .0345)
    lf, rt = left(.178), right(.178); q = [tuple(v) for v in rt if v[0] > -.985]+[(BP([0, by(y), 0])[2], y) for y in (.030, .0, -.050)]+[onV(v) for v in (-.0475, -.02, .01, .0440)]+[tuple(v) for v in lf[::-1] if v[0] > -.985]; # (where the brow and the flat top cross, the step has two pieces)
    from shapely.geometry import LineString; from shapely.ops import polygonize, unary_union
    for o in polygonize(unary_union(LineString(q+q[:1]))):
        if o.area > 2e-6: V_, F_ = fill(np.array(o.exterior.coords)[:-1][::1 if o.exterior.is_ccw else -1]); V_ = np.c_[np.full(len(V_), .1782), V_[:, 1], V_[:, 0]]; add('Hard', (V_, np.r_[F_, F_[:, ::-1]]), DASH)      # the step from the passenger's side up to the brow
    D = Fr.look((.385, .018, -.722), (0, np.sin(rad(20)), np.cos(rad(20)))); a3 = BP(np.c_[clu, np.full(len(clu), -.005)]); flo = D.inv(a3)[:, :2]*[.985, .94]; b3 = D(np.c_[flo, np.zeros(len(flo))]); add('Hard', flip(grid(np.array([a3, a3+(b3-a3)*.5, b3]), cv=True)), (20, 20, 22), crease=60)
    rp = circle(RPM[2], 40, *RPM[:2]); sp = circle(KMH[2], 44, *KMH[:2]); sp[:, 1] = np.maximum(sp[:, 1], KMH[1]-.0425); two = Polygon(circle(TEMP[2], 32, *TEMP[:2])).union(Polygon(circle(FUEL[2], 32, *FUEL[:2]))).buffer(.0016).buffer(-.0016); two = np.array(two.exterior.coords)[:-1]; two = two if Polygon(two).exterior.is_ccw else two[::-1]; field = poly([(.0705, -.040), (.097, -.036), (.1065, .0), (.096, .036), (.0705, .040), (.0765, .02), (.0775, 0), (.0765, -.02)], [.006, .012, .03, .012, .006, .03, .03, .03], 3); HO = [rp, sp, two, field]
    add('Gloss', plate(inset(flo, .0006), .009, .0012, [(h, .0085, .0012) for h in HO]), WEAVE, D.at(0, 0, .0085)); u = c.sheet.uv['dials']; W, H = c.sheet.size_m['dials']
    yb = flo[:, 1].min(); add('Hard', plate(poly([(-.076, yb+.0035), (.080, yb+.0035), (.067, yb+.0135), (-.062, yb+.0135)], [.003, .003, .004, .004], 2), .0042, .001), (13, 13, 14), D.at(0, 0, .0127))      # the black strip under the dials
    for h in HO: V_, F_ = fill(inset(h, -.002)); add('Dials', (np.c_[V_, np.zeros(len(V_))], F_, np.stack([u[0]+(V_[:, 0]/W+.5)*(u[2]-u[0]), u[1]+(V_[:, 1]/H+.5)*(u[3]-u[1])], 1)), fr=D, keep=True)
    L = lambda x, y, z: (W*500+x*1000, H*500-y*1000, z); c.lamps(D, W, H, gap=12., left=L(-.046, .047, 11), right=L(.060, .047, 11), high=L(.0835, .024, 9), abs=L(.0955, .017, 8), engine=L(.0850, .007, 9), oil=L(.0975, .001, 8), battery=L(.0850, -.010, 8.5), hand=L(.0965, -.015, 8), airbag=L(.0825, -.027, 8.5), fuel=L(.0935, -.031, 7))      # the ten lamps of the old drawn cluster, in the narrow field right of the middle dial and the two arrows above it, as on the photo
    needles = dict(speed=(*KMH[:2], .046, -125, 0), rpm=(*RPM[:2], .036, -130, 0), fuel=(*HUB_F, .0175, -105, 0), waterCH=(*HUB_T, .0175, -125, 0))
    for n, (x, y, l, a, _) in needles.items():
        g = np.array([[-.0015, -.006, 0], [.0015, -.006, 0], [.0007, l, 0], [-.0007, l, 0]]); bl = (np.r_[g+[0, 0, .0050], g+[0, 0, .0038]], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); r = rad(-a); R = np.array([[np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]]); add('Needle_'+n, (bl[0]@R+[x, y, 0], bl[1]), fr=D, sw='needlered', keep=True); k = dict(speed=.0092, rpm=.0085).get(n, .0062); add('Hard', shift(lathe([(0, .0105), (k*.8, .0103), (k, .0092), (k, 0)], 18), x, y, 0), (11, 11, 12), D, keep=True)
    # ---- 5. the silver middle stack: radio, three climate knobs, a row of switches, the open pocket
    T, B0 = sy(-.0355), sy(-.2440); Hr, Hc, Hp = rect(.181, .103, .003, 2, 0, sy(-.0895)), poly([(-.1015, sy(-.1965)), (.1015, sy(-.1965)), (.1045, sy(-.1425)), (-.1045, sy(-.1425))], .006, 2), rect(.150, .024, .005, 2, 0, sy(-.2205))
    out = poly([(-.100, B0), (.100, B0), (.121, sy(-.10)), (.124, T), (-.124, T), (-.121, sy(-.10))], [.010, .010, .05, .012, .012, .05], 4); add('Detail', plate(out, .016, .004, [(Hr, .006, .0015), (Hc, .004, .0012), (Hp, .005, .0015)], seg=3), fr=S, sw='satin')
    add('Hard', plate(rect(.198, .172, .004, 1, 0, sy(-.1190)), .002, .0005), (9, 9, 10), S.at(0, 0, -.0125))          # dark behind the slits round the radio and the knobs
    din(c, S.at(0, sy(-.0895), -.006), 'radio', keys=[(34+i*18.6, 34, 17, 9.5) for i in range(6)]+[(20, 34, 11.5, 9.5), (148, 34, 11.5, 9.5)]+[(24+i*22.2, 72, 19, 9) for i in range(6)], lip=.003)
    for x in (-.079, .079): knob(c, S.at(x, sy(-.0895)+.0295, -.003), .0068, .012, n=16)
    c.screen('line', 'ct9aLine', *on_pic(S.at(0, sy(-.0895), -.003), .178, .100, 22, 14, 156, 27), glass=False)
    f = S.at(0, sy(-.1695), -.0015); s = np.ptp(Hc, axis=0); add('Detail', plate(inset(Hc-[0, sy(-.1695)], .0006), .006, .0008, uvbox=(-s[0]/2, -s[1]/2, s[0]/2, s[1]/2, *c.sheet.uv['climate'])), fr=f, keep=True)
    for x in (-.069, 0, .069): add('Hard', lathe([(.0205, .0), (.0205, .004), (.0190, .0055)], 28), (16, 16, 18), f.at(x, -.001, 0)); knob(c, f.at(x, -.001, .0045), .0182, .0165, n=26)
    add('Hard', recess(inset(Hp, -.0004), .030, .002), (12, 12, 13), S.at(0, 0, -.004))
    for i, n in enumerate(('acsw', 'rear', 'recirc')): picture(c, n, S.at(-.046+i*.046, sy(-.2205), -.0035), .036, .0185, .002, .007, .0012)
    # ---- 6. column, wheel, ignition
    tilt = 24; wh = Fr.look((.385, .012, -.452), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); R = .183; ring = np.linspace(0, 2*pi, 16, endpoint=False)+pi/16
    steering(c, wh, R=R, grip=.0165, dish=.034, col=(29, 29, 31), padcol=(33, 33, 36), wear=.9, pad=[(.415*np.cos(a), .415*np.sin(a)) for a in ring], spokes=((180, .27, .25), (0, .27, .25), (270, .36, .30))); zr = -.0075; add('Wheel', lathe([(.366*R, zr+.0035), (.378*R, zr+.0062), (.396*R, zr+.0060), (.408*R, zr+.0015)], 48), (112, 114, 120), wh)
    add('Wheel', lathe([(0, .0088), (.0020, .0086), (.0029, .0070), (.0029, .004)], 8), (150, 152, 158), [wh.at(.387*R*np.cos(a), .387*R*np.sin(a), zr) for a in np.linspace(0, 2*pi, 8, endpoint=False)+pi/8]); column(c, wh, L=.215, w=.110, h=.098, col=(35, 35, 38), left='stalk_wiper', right='stalk_light', reach=-.064)
    ignition(c, Fr.look((.4545, -.052, -.560), (.42, .12, 1)), R=.0185, pic='key')
    # ---- 7. the tunnel: soft rails from the stack down to the seats, gear lever, cups, hand brake, arm rest box
    rail = A((-.215, -.553), (-.245, -.541), (-.300, -.518), (-.345, -.492), (-.374, -.455), (-.387, -.405), (-.391, -.33), (-.391, -.20), (-.391, -.06))
    for s in (-1, 1):
        R0 = spline(rail[::-1], 22)[::-1]; T_ = unit(np.gradient(R0, axis=0)); N_ = np.stack([-T_[:, 1], T_[:, 0]], 1); N_ = np.where((N_[:, 1] < 0)[:, None], -N_, N_); d = -R0[:, 0]; xi, xo, hi = np.interp(d, [.21, .30, .37, .391], [.100, .092, .080, .074]), np.interp(d, [.21, .25, .30, .36, .391], [.150, .138, .122, .106, .100]), np.interp(d, [.21, .25, .30, .391], [-.004, .003, .009, .011]); Rg = []
        for (y, z), n, a, b2, h in zip(R0, N_, xi, xo, hi): w = b2-a; Rg.append([[s*(a+w*u_), y+n[0]*v_, z+n[1]*v_] for u_, v_ in ((0, -.02), (0, h*.2), (.10, h*.75), (.3, h), (.6, h*.95), (.85, h*.5), (1., h*.5-.018), (1.03, -.055))])
        g = grid(np.array(Rg)); sk = np.array([[[r[-1][0]+s*.006*k, r[-1][1]*(1-k)-.575*k, r[-1][2]+(-.03*k if r[-1][2] < -.45 else 0)] for k in (0, .35, .7, 1)] for r in Rg]); g3 = grid(sk); add('Hard', g if s > 0 else flip(g), LOW, crease=60); add('Hard', g3 if s > 0 else flip(g3), (28, 28, 31), crease=60)
    q = grid(np.array([[[x, y, z] for x in (-.101, -.05, 0, .05, .101)] for y, z in ((-.236, -.545), (-.262, -.541), (-.300, -.527), (-.340, -.505), (-.372, -.470), (-.386, -.450))])); add('Hard', q if q[0][q[1][0]][0][1] > -1 and np.cross(*(q[0][q[1][0]][1:]-q[0][q[1][0]][0]))[2] > 0 else flip(q), FACE, crease=60)
    B = Fr.look((0, -.387, -.372), (0, 1, .03), (0, 0, -1)); hole = rect(.106, .124, .030, 5); add('Hard', plate(rect(.158, .176, .012, 3), .010, .003, [(hole, .006, .0015)]), FACE, B); o = rect(.112, .130, .033, 5); add('Detail', loft([ring3(inset(o, -.006), -.002), ring3(inset(o, -.0045), .0052), ring3(inset(o, -.0015), .0072), ring3(inset(o, .002), .0052), ring3(inset(o, .003), -.004)]), fr=B, sw='satin')
    gear_manual(c, B.at(0, -.004, -.008), h=.205, pic='shift', base=rect(.104, .122, .029, 4), lean=(0, .014), R=.0225)
    f = Fr.look((0, -.3875, -.170), (0, 1, 0), (0, 0, -1)); cup = [circle(.0365, 26, -.031, .042), circle(.0365, 26, -.031, -.044)]; add('Hard', plate(rect(.158, .222, .010, 3), .010, .003, [(q, .003, .001) for q in cup]), FACE, f)
    for q in cup: m = q.mean(0); add('Hard', recess(q, .050, .004), (13, 13, 14), f); add('Hard', lathe([(.0375, .0042), (.0395, .0046), (.0408, .0)], 26), (44, 44, 48), f.at(*m, 0))
    handbrake(c, (.052, -.392, -.115), (.047, -.262, -.355), R=.0130); f = Fr.look((0, -.300, .125), (0, 1, 0), (0, 0, -1)); add('Leather', shift(rbox(.150, .33, .045, .016, 2), 0, 0, -.022), SEAT, f, 60); add('Hard', shift(rbox(.150, .33, .26, .012, 1, faces='LRUD'), 0, 0, -.170), LOW, f)
    # ---- 8. pedals with metal faces, foot rest, mats
    for n, x, w, h, y, z, up in (('Pedal_Clutch', .250, .060, .062, -.425, -.845, 28), ('Pedal_Brake', .372, .068, .062, -.420, -.840, 28), ('Pedal_Gas', .492, .050, .150, -.455, -.868, 32)): pedal(c, n, Fr.look((x, y, z), (0, np.sin(rad(up)), np.cos(rad(up)))), w, h, 5 if h < .1 else 8, arm=(x, -.20, -.955), col=(128, 130, 134))
    pedal(c, 'Hard', Fr.look((.168, -.470, -.868), (0, .55, 1)), .066, .19, 7, None, (30, 30, 32))
    for x, z0, z1 in ((-.40, -.80, -.30), (.40, -.80, -.30), (-.38, .20, .47), (.38, .20, .47)): add('Carpet', plate(rect(.40, z1-z0, .05, 3), .010, .004), (27, 28, 30), Fr.look((x, -.5735, (z0+z1)/2), (0, 1, 0), (0, 0, -1)))
    # ---- 9. seats: one shell with built-in head rest and two belt slots, black suede in the middle, dark leather sides
    SH = curve([0, .10, .30, .52, .62, .69, .75, .82, .95, 1.], [.84, .90, .97, 1.0, .95, .80, .63, .55, .53, .47])
    for s in (-1, 1):
        b = A(s*.392, -.405, .130); f = Fr(b+A(0, -.075, .03), (1, 0, 0), (0, np.sin(rad(12)), -np.cos(rad(12)))); cushion(c, f, .50, .50, .075, .60, SEAT, 'cloth', seams=(-.2, .2), side=.040, sidew=.24, topw=.98, crown=.010, ny=9, shell=1.1, corner=.14, fold=.004, part='Leather', tilt=lambda x, y: -.03*np.clip((y-.40)/.10, 0, 1)**2)
        k = Fr(b+A(0, -.05, -.005), (-1, 0, 0), (0, np.cos(rad(19)), np.sin(rad(19)))).at(0, 0, -.085); K = dict(seams=(-.2, .2), side=.058, sidew=.25, crown=.016, ny=15, corner=.06, fold=.005, shape=lambda v: float(SH(v))); cushion(c, k, .52, .79, .085, .56, SEAT, 'cloth', shell=.65, row=(.02, .60), part='Leather', **K)
        from scipy.interpolate import griddata
        G = pillow(.52, .79, .085, **dict(K, seams=(-.2, .2, -.56, .56)))[0].reshape(-1, 3)
        for sx in (-1, 1): o = rect(.066, .026, .0125, 4, sx*.047, .555); z = griddata(G[:, :2], G[:, 2], o); m = o.mean(0); z0 = float(griddata(G[:, :2], G[:, 2], m[None])[0]); r_ = lambda q, h: np.c_[q, z+h]; add('Leather', loft([r_(inset(o, -.007), -.002), r_(inset(o, -.0045), .0045), r_(o, .0052), r_(inset(o, .003), .0036)], cap1=False), (30, 30, 33), k, 60); q = inset(o, .003); add('Leather', (np.r_[np.c_[q, z+.0038], [[*m, z0+.0038]]], np.array([[i, (i+1) % len(q), len(q)] for i in range(len(q))])), (5, 5, 6), k)
        rails(c, b, (-.19, .19), 12, .018, (20, 20, 22))
        add('Hard', bar(.43, .43, .035, .008), (24, 24, 26), Fr(A(b[0], b[1]-.13, b[2]-.2), (1, 0, 0), (0, np.sin(rad(12)), -np.cos(rad(12))))); q = b+A(-s*.272, -.030, -.04); g = Fr(q, (0, .2, -1), (0, 1, 0)) if s < 0 else Fr(q, (0, -.2, 1), (0, 1, 0)); add('Hard', rbox(.026, .085, .016, .004), (16, 16, 18), g); add('Detail', key(.017, .02, .003, .0008), fr=Fr(q+A(0, .0445, 0), (1, 0, 0), (0, 0, -1)), sw='red')
        # (the body's paint has five stray triangles of the old belts here; the new belt runs just in front of them)
        way = [(s*.598, .385, .190), (s*.604, .20, .170), (s*.606, .115, .140), (s*.607, .052, .1035), (s*.607, -.05, .0850), (s*.608, -.125, .0660), (s*.620, -.235, .0300), (s*.640, -.40, .0100)] if s > 0 else [(s*.598, .385, .190), (s*.603, .20, .1925), (s*.609, .100, .1950), (s*.613, .052, .1610), (s*.608, -.05, .1420), (s*.600, -.120, .1240), (s*.612, -.235, .0360), (s*.640, -.40, .0000)]
        belt(c, way, nrm=(0, 0, 1), col=(26, 26, 28)); add('Hard', rbox(.02, .05, .045, .006), (56, 56, 58), Fr((s*.602, .405, .190))); add('Detail', bar(.05, .03, .003, faces='FUDLR'), fr=Fr.look((s*.606, .015, .0885 if s > 0 else .1460), (0, .2, -1)), sw='satin')
    bench(c, -.425, .905, 1.31, cush=.45, back=.655, rake=25, pitch=7, col=SEAT, arm=.20)
    for s in (-1, 1):                                                                        # the padded sides of the rear seat, up to the wheel houses
        zb = lambda y: .862+(y+.425)*.466; G = np.array([[[s*(x0 if x0 < .66 else min(x0, xm)), y, zb(y)+d] for x0, d in ((.625, .055), (.634, .006), (.650, -.012), (.672, -.012), (.690, .004), (.702, .035), (.706, .09))] for y, xm in ((-.52, .700), (-.42, .695), (-.28, .690), (-.12, .690), (.02, .700), (.10, .705), (.125, .706), (.130, .706))]); G[-1, :, 2] += .07; g = grid(G); n_ = g[0][g[1][20]]; add('Leather', g if np.cross(n_[1]-n_[0], n_[2]-n_[0])[2] < 0 else flip(g), SEAT, crease=60)
    g = grid(np.array([[[x, y, 1.150] for x in (-.527, 0, .527)] for y in (-.02, .124)])); add('Hard', g if np.cross(*(g[0][g[1][0]][1:]-g[0][g[1][0]][0]))[2] < 0 else flip(g), (14, 14, 15))          # closes the slit under the old head rests
    # ---- 10. what stays from the old shell: roof, pillars, floor, rear shelf; mirror, visors, lamp, the band along the glass
    old(c, car); visor(c, Fr((.285, .4415, -.325), (1, -.035, 0), (0, -.06, -1)), .38, .135, LINER, t=.012); visor(c, Fr((-.285, .4415, -.325), (1, .035, 0), (0, -.06, -1)), .38, .135, LINER, t=.012)
    roomlamp(c, Fr.look((0, .4595, -.285), (0, -1, -.08), (0, 0, -1))); mirror_in(c, Fr.look((0, .393, -.372), (.28, -.05, 1)), w=.235, h=.062, stem=(0, .455, -.405), part='Detail')
    g = car.P['SeeThrough_Window']; l = comps(g); [c.glass_band(g[l == i]) for i in (0, 2)]
    # ---- 11. doors
    for s in (-1, 1): door(c, car, s); reardoor(c, car, s)
    eye = [.385, .312, -.015]
    c.info = dict(cover=['Body_JambCover'], room=((-.80, -.595, -1.06), (.80, .58, 1.16), .745), merge={}, tilt=tilt, eye=eye, ref=['Body_Alu', 'Body_Base', 'Body_Exhaust', 'Body_Exhaust2', 'Body_Engine', 'SeeThrough_Lens_Clear', 'SeeThrough_Lens_Red', 'SeeThrough_Lens_Red2'], old=['Body_Cabin', 'Body_CabinCarbon', 'Body_CabinMetal', 'Body_CabinTile', 'SteeringWheel_t24', 'SteeringWheel_t24.001'], needles=needles, dial=D, scales=dict(speed=('kmh', '0:-125,180:107'), rpm=('redline', '0:-130,9000:130'), fuel=('share', '0:-125,1:-57'), waterCH=('share', '0:-125,1:-57')), wheel=wh.o.tolist(),
        views=dict(eye=dict(eye=eye, down=12, fov=60), dials=dict(eye=eye, at=[.385, .02, -.72], fov=26), console=dict(eye=[.34, .34, .12], at=[0, -.19, -.52], fov=56), dash=dict(eye=[0, .32, .15], at=[0, -.05, -.70], fov=66), wide=dict(eye=[-.42, .40, .25], at=[.18, -.10, -.62], fov=66), wheel=dict(eye=[.30, .22, .0], at=[.40, 0, -.56], fov=50), doorR=dict(eye=[.08, .20, -.15], at=[.72, -.14, -.36], fov=66), seats=dict(eye=[0, .33, -.55], at=[0, -.16, .55], fov=80), rear=dict(eye=[0, .33, .12], at=[0, -.12, 1.0], fov=72), feet=dict(eye=[.38, -.02, -.2], at=[.37, -.40, -.88], fov=70), top=dict(eye=[0, 2.3, -.05], at=[0, 0, -.05], fov=52, hide=['Paint', 'Trim', 'old', 'Cover']), outR=dict(eye=[2.6, .6, -.6], at=[0, .05, 0], fov=40), outF=dict(eye=[1.1, 1.0, -2.7], at=[0, .1, -.2], fov=40)))
    return c

def old(c, car):
    """The old shell's roof lining, pillars, floor and rear shelf come over with new colours; its dash, tunnel, seats and bench go."""
    p = car.P['Body_Cabin']; l = comps(p); m = p.mean(1); ax = np.abs(m[:, 0]); a0 = l == 0; low = m[:, 1] < -.30; n = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); under = a0 & (m[:, 2] < -.55) & (m[:, 1] > -.42) & (m[:, 1] < -.10) & (n[:, 1] < -.3) | a0 & (m[:, 2] < -.55) & (m[:, 1] > -.42) & (m[:, 1] < .04) & (np.abs(m[:, 0]) > .66) & (np.sign(m[:, 0])*n[:, 0] > .5); done = under.copy(); c.taken = {}          # under = the old dash's underside, it would lie across the pedals, and its two ends, which touch the doors
    def take(q, to, col, crease=45): q = q & ~done; c.raw(to, p[q], col, crease, 'old'); done[:] |= q
    take(a0 & (m[:, 1] > .25), 'Suede', LINER); take((l == 41) | (l == 2), 'Suede', PILLAR); take(a0 & (m[:, 2] > 1.12) & (m[:, 1] > .10) & (m[:, 1] < .25), 'Suede', (40, 40, 43)); take(l == 28, 'Hard', (24, 24, 26))
    take(a0 & (m[:, 2] < -.42) & (m[:, 1] > .10) & (ax > .60), 'Suede', PILLAR); take(a0 & (m[:, 2] < -.80) & (m[:, 1] < -.27) & (ax < .70), 'Carpet', CARPET); take(a0 & low & ~((m[:, 2] > .40) & (ax < .60)) & ~((ax < .21) & (m[:, 2] < .42)), 'Carpet', CARPET); take(a0 & (m[:, 2] > .55) & (ax > .60) & (m[:, 1] < .25), 'Suede', (34, 34, 37)); take(a0 & (ax > .70) & (m[:, 1] < .10) & (m[:, 2] < .55), 'Carpet', CARPET)
    c.taken['Body_Cabin'] = done & ~under
    q = a0 & (m[:, 2] < -.64) & (m[:, 2] > -.86) & (m[:, 1] > .04) & (m[:, 1] < .24) & (np.sign(m[:, 0])*n[:, 0] > .4); f = p[q][:, ::-1]-n[q][:, None]*.0045; c.raw('Suede', f, PILLAR, 45)          # the pillar's foot, seen from the seats (the old one only had an outer side)
    g = grid(np.array([[[x, y, z] for x in (-.700, -.35, 0, .35, .700)] for y, z in ((-.258, -.800), (-.272, -.900), (-.285, -.965), (-.315, -.9685))])); k = np.cross(*(g[0][g[1][0]][1:]-g[0][g[1][0]][0])); add_ = g if k[1] < 0 else flip(g); c.add('Hard', add_, (20, 20, 22))          # the board under the dash, down to the toe board

def keep_old(c, car, D, col=(24, 24, 26)):
    """The door's window frame and its outer edge stay the old ones."""
    k = D+'__Body_Cabin'; p = car.P[k]; l = comps(p); y, ax = p[..., 1], np.abs(p[..., 0]); q = (l == 0) & ((y.min(1) > .050) | (ax.min(1) > (.752 if '2' not in D else .756)))
    c.raw({'DR': 'Door_R', 'DL': 'Door_L', 'DR2': 'Door_R2', 'DL2': 'Door_L2'}[D]+('.Hard' if '2' not in D else '.Detail'), p[q], col if '2' not in D else (255, 255, 255), 40, 'old')
    if '2' in D: c.L[-1]['uv'][:] = c.sheet.sw('dark')
def table(Z, prof, y0=-.55, y1=.05):
    """x of a door card at any (z, y)."""
    from scipy.interpolate import RegularGridInterpolator
    ys = np.linspace(y0, y1, 90); t = np.array([np.interp(ys, np.array(prof(z))[::-1, 1], np.array(prof(z))[::-1, 0]) for z in Z]); I = RegularGridInterpolator((Z, ys), t, bounds_error=False, fill_value=None); return lambda z, y: I(np.stack([np.asarray(z, float), np.asarray(y, float)], -1)).reshape(np.shape(z))
def door(c, car, s):
    """A front door, drawn as the driver's (right) one; s = -1: the other side with one window switch."""
    c.m = s; D = 'Door_R' if s*c.side > 0 else 'Door_L'; ip = lambda *q: (lambda z: float(np.interp(z, q[0], q[1])))          # (all of it 3 to 6 mm in front of the old card's black back, which stays in the door)
    up = ip([-.80, -.70, -.56, -.40, -.20, 0, .10], [.712, .703, .6995, .703, .709, .711, .714]); lo = ip([-.76, -.70, -.64, -.56, -.48, -.12, -.02, .08], [.701, .690, .671, .667, .688, .687, .700, .708]); ai = ip([-.58, -.50, -.26, -.20, -.08, .04, .08], [.655, .635, .631, .631, .642, .645, .655]); yl = ip([-.60, -.50, -.38, -.26, -.14, -.02, .10], [.0545, .0550, .0600, .0655, .0700, .0760, .0810])
    def prof(z):
        u, w, a, k, h = up(z), lo(z), smooth(-.64, -.55, z)*smooth(.125, .085, z), ai(z), yl(z); f = smooth(-.862, -.800, z)*smooth(.128, .108, z); m = lambda x: u+(x-u)*a; o = min(u, w+.006)
        q = [(.757, h-.0065), (.746, h), (.731, h-.001), (.718, h-.0085), (u+.003, h-.020), (u, .014), (u, -.0195), (u, -.0705), (u, -.120), (u, -.152), (m(u-.010), -.171), (m(.678), -.1815), (m(k+.013), -.1860), (m(k+.003), -.1940), (m(k), -.2100), (m(k), -.2450), (m(k+.004), -.2680), (m(k+.011), -.2830), (o+(min(k+.017, o)-o)*a, -.2950), (w, -.305), (w, -.350), (w, -.430), (w+.004, -.485), (w+.013, -.515), (.733, -.533), (.750, -.541)]; return [(x+(.754-x)*(1-f), y) for x, y in q]
    Z = np.r_[-.862, -.855, -.845, -.83, -.81, -.79, -.76, -.72, -.68, -.6265, -.600, -.575, -.545, -.5135, -.47, -.42, -.36, -.28, -.20, -.12, -.05, 0, .04, .07, .095, .11, .12, .128]; card(c, D, Z, prof, CARD, holes=[inside(z=(-.627, -.513), y=(-.0710, -.0190))]); X = table(Z, prof)
    ins = poly([(-.690, -.098), (-.700, .012), (-.660, .026), (.060, .030), (.078, .012), (.070, -.110), (.030, -.142), (-.500, -.142), (-.620, -.128)], [.02, .02, .02, .02, .02, .03, .04, .04, .04], 3); on_card(c, D, X, ins, .0052, .008, .002, 'suede', holes=[(rect(.122, .060, .014, 3, -.570, -.045), .002, .0005)], nx=9, ny=3); door_handle(c, D, Fr.look((float(X(-.57, -.045))-.0052, -.045, -.570), (-1, 0, 0)), .108, .050, flipx=-1)
    # the silver switch plate on the arm rest, the hollow to pull the door shut, the pocket, the speaker
    f = Fr.look((.6620, -.1822, -.330), (-.18, 1, 0), (0, 0, -1)); n, w, l = ('win4', .040, .090) if s > 0 else ('win1', .030, .060); add = c.add; add(D+'.Detail', plate(poly([(-.0235, -.105), (.0235, -.105), (.0235, .098), (.008, .132), (-.0235, .132)], [.006, .006, .02, .012, .008], 3), .007, .002), fr=f.at(0, 0, .0042), sw='satin'); u_ = c.sheet.uv[n]; W, H = c.sheet.size_m[n]; add(D+'.Detail', plate(rect(w, l, .003, 2), .003, .0008, uvbox=(-w/2, -l/2, w/2, l/2, *u_)), fr=f.at(0, .010, .0080), keep=True)
    for x, y in ([(-8.5, 40), (8.5, 40), (-8.5, 68), (8.5, 68)] if s > 0 else [(0, 40)]):
        x0, y0 = W*500+x-7.4, y-11; b = (u_[0]+x0/(W*1000)*(u_[2]-u_[0]), u_[3]-(y0+22)/(H*1000)*(u_[3]-u_[1]), u_[0]+(x0+14.8)/(W*1000)*(u_[2]-u_[0]), u_[3]-y0/(H*1000)*(u_[3]-u_[1])); add(D+'.Detail', shift(key(.0142, .0215, .005, .0012, b), x/1000, H/2-y/1000+.010, .0118), fr=f, keep=True)
    bezel(c, D+'.Hard', Fr.look((.6640, -.1828, -.110), (-.18, 1, 0), (0, 0, -1)).at(0, 0, -.0005), rect(.036, .130, .014, 4), .006, .0042, .040, taper=.004)
    p = poly([(-.455, -.475), (-.455, -.330), (-.05, -.318), (.045, -.330), (.045, -.475)], [.02, .03, .03, .03, .02], 3); on_card(c, D, X, p, .0056, .008, .002, None, 'Hard', (32, 32, 35), nx=12, ny=4); t = np.linspace(-.440, .030, 9); add(D+'.Hard', tube(np.stack([X(t, 0*t-.327)-.007, 0*t-.327, t], 1), .0058, 6, (1, 0, 0)), (52, 52, 56)); e = np.linspace(0, 2*pi, 26, endpoint=False); on_card(c, D, X, np.stack([-.600+.074*np.cos(e), -.395+.074*np.sin(e)], 1), .0060, .009, .003, 'mesh', nx=3, ny=3); tweeter(c, D, Fr.look((.7165, .066, -.735), (-1, .1, .35)), .017)
    keep_old(c, car, 'DR' if s*c.side > 0 else 'DL'); c.m = 1
def reardoor(c, car, s):
    """The back doors: everything in one part with the picture."""
    c.m = s; D = 'Door_R2' if s*c.side > 0 else 'Door_L2'; add = c.add; ip = lambda *q: (lambda z: float(np.interp(z, q[0], q[1]))); zend = curve([-.55, -.47, -.36, -.30, -.20, -.10, 0, .115], [.85, .875, .885, .922, .945, 1.0, 1.03, 1.04])
    u0, u1, yl = ip([.20, .32, .98], [.720, .717, .6845]), ip([.20, .32, .98], [.720, .716, .6715]), ip([.20, .32, .44, .62, .98], [.062, .082, .099, .105, .113]); ai = ip([.33, .38, .44, .50, .56, .62, .68, .74, .80, .86, .90], [.716, .668, .649, .632, .613, .612, .616, .619, .643, .676, .674])
    w1, w2, w3 = ip([.32, .38, .44, .50, .56, .62, .68, .74, .80, .86], [.716, .690, .663, .637, .613, .6125, .616, .626, .664, .674]), ip([.32, .38, .50, .56, .62, .68, .74, .80, .86], [.720, .708, .695, .679, .654, .637, .644, .674, .673]), ip([.32, .44, .56, .62, .74, .86], [.722, .706, .694, .687, .676, .671])
    def pt(i, v):                                                                            # point i of the section, v 0..1 from the front edge to the slanting rear edge
        y = (0, 0, 0, 0, 0, .012, -.060, -.150, -.170, -.1800, -.1850, -.1930, -.2100, -.2550, -.2800, -.2950, -.3300, -.3650, -.4300, -.4800, -.5130, -.5330, -.5410)[i]; z = .200+(float(zend(y))-.200)*v; h = yl(z); f = smooth(0, .04, v)*smooth(1., .95, v)
        if i < 5: y = h-(.0065, 0, .001, .0085, .022)[i]; z = .200+(float(zend(y))-.200)*v; x = u0(z)+(.040, .030, .016, .006, .002)[i]
        elif i < 7: x = u0(z)
        elif i < 9: x = u1(z)
        elif i < 15: x = min(u1(z), ai(z)+(.040, .010, .003, 0, 0, 0)[i-9])
        else: x = w1(z) if i == 15 else w2(z) if i == 16 else w3(z)+(0, 0, .004, .014, .040, .060)[i-17]
        return [x+(max(.752, x)-x)*(1-f), y, z]
    g = flip(grid(np.array([[pt(i, v) for i in range(23)] for v in np.r_[0, .02, .05, .10, .15, .19, .24, .30, .37, .44, .52, .60, .68, .76, .83, .89, .94, .98, 1.]]))); add(D+'.Detail', g, sw='vinyl', crease=55); X = lambda z, y: np.where(np.asarray(y) > -.06, np.interp(z, [.20, .32, .98], [.720, .717, .6845]), np.interp(z, [.20, .32, .98], [.720, .717, .6845])+(np.interp(z, [.20, .32, .98], [.720, .716, .6715])-np.interp(z, [.20, .32, .98], [.720, .717, .6845]))*np.clip((-.06-np.asarray(y))/.09, 0, 1))
    ins = poly([(.262, -.120), (.262, .012), (.285, .024), (.880, .024), (.880, .0), (.800, -.125), (.770, -.140), (.300, -.140)], [.03, .02, .02, .02, .02, .03, .02, .03], 3); on_card(c, D, X, ins, .0040, .007, .002, 'suede', holes=[(rect(.112, .058, .014, 3, .345, -.045), .002, .0005)], nx=5, ny=2); f = Fr.look((float(X(.345, -.045))-.0055, -.045, .345), (-1, 0, 0)); o = rect(.100, .046, .013, 3); add(D+'.Detail', plate(inset(o, -.005), .008, .002, [(o, .004, .001)]), fr=f, sw='dark'); add(D+'.Detail', recess(o, .012, .002), fr=f.at(0, 0, -.003), sw='black'); n = np.linspace(-1, 1, 5); add(D+'.Detail', sweep(f(np.stack([-.012+n*.032, np.full(5, -.004), .004*np.cos(n*1.4)-.002], 1)), rect(.006, .015), f.y), sw='chrome')
    n, w, l = 'win1', .026, .052; add(D+'.Detail', plate(rect(w, l, .003, 2), .005, .0010, uvbox=(-w/2, -l/2, w/2, l/2, *c.sheet.uv[n])), fr=Fr.look((.6480, -.1812, .560), (-.18, 1, 0), (0, 0, -1)).at(0, 0, .0045), keep=True); keep_old(c, car, 'DR2' if s*c.side > 0 else 'DL2'); c.m = 1
