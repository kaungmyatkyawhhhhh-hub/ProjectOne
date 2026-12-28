"""The seats of the lexis_lx570: thick, a holed middle set in between raised sides, a falling seam below the shoulders, light double thread on the ridges, soft black shells with a pocket and a screen; the bench behind; the two folded seats in the boot."""
from lexis_lx570_base import *
from lexis_lx570_pads import pad, roll, soft_shell
BW = curve([0, .06, .16, .28, .38, .46, .52, .565, .598, .618, .628], [.214, .226, .242, .248, .242, .228, .216, .206, .192, .168, .140]); BA = curve([0, .15, .30, .43, .50, .628], [.116, .110, .102, .096, .106, .098]); BB = curve([0, .2, .35, .43, .52, .60, .628], [.152, .156, .164, .168, .170, .150, .122]); BH_ = curve([0, .08, .18, .30, .38, .45, .52, .628], [.024, .046, .060, .056, .042, .022, .008, 0]); BZC = curve([0, .08, .2, .35, .5, .575, .605, .621, .628], [.060, .076, .086, .080, .080, .078, .066, .042, .010])
CW = curve([0, .08, .22, .36, .45, .530], [.214, .228, .242, .246, .240, .214]); CA = curve([0, .14, .30, .45, .53], [.104, .100, .112, .124, .122]); CB = curve([0, .2, .40, .53], [.156, .162, .170, .160]); CH = curve([0, .08, .2, .32, .42, .50, .53], [.012, .030, .038, .032, .018, .005, 0]); CZ = curve([0, .10, .20, .34, .44, .53], [.072, .068, .068, .073, .074, .074])
BV = (0, .030, .062, .095, .130, .1605, .165, .1695, .200, .235, .270, .305, .340, .375, .405, .4250, .4300, .4350, .455, .480, .508, .536, .564, .590, .610, .622, .628); CV = (0, .035, .070, .105, .1375, .142, .1465, .180, .215, .250, .290, .330, .370, .410, .445)
holed = lambda top: lambda v, q: 'P' if q < 7 and 0 < v < top else 'R'
def scaled(f, k, m=1.): return lambda v: m*float(f(v/k))
def head(c, h, w, t, y0=-.105, y1=.105, pads=.40):
    """A wide soft head rest: round edges all over, a sunken joint near both ends with thread beside it."""
    G = []; V = [y0, y0+.010, y0+.030, y1-.060, y1-.024, y1-.006, y1+.002]; D_ = [.46, .80, 1., 1.02, .88, .58, .22]; W_ = [.74, .92, .99, .99, .94, .80, .54]
    e = np.linspace(0, 2*pi, 25)[:-1]
    for v, d, k in zip(V, D_, W_):
        x = sq(np.cos(e), .50)*w/2*k; z = -sq(np.sin(e), .62)*t/2*d; q = np.exp(-((np.abs(x)-w*pads)/(.006))**2)*(z > .012); G.append(np.stack([x, np.full(len(e), v), z-.004*q+.008*(1-(x/(w/2))**2)*(z > 0)], 1))
    g = loft(np.array(G), True, True); n0 = len(c.L); P = g[0]; k = 1.03-.22*smooth(y0+.04, y0, P[:, 1])-.10*(P[:, 2] < 0); c.add('Leather', g, np.clip(tone(h(P), RED, .03, .08, 8)*k[:, None], 0, 255), h, 64); L = Lay(c, n0, len(c.L))
    for s in (-1, 1): seam(c, L, [h([s*w*pads, v, 0]) for v in np.linspace(y0+.018, y1-.020, 4)], -h.z, 'seamr', step=.04)
def frontseat(c, s):
    add = c.add; b = A(s*SX, -.105, .115); RK = 18; k = Fr(b+A(0, -.05, -.005), (-1, 0, 0), (0, np.cos(rad(RK)), np.sin(rad(RK)))).at(0, 0, -.085); bz = -.044
    L, G = pad(c, k, [(v, v, 0.) for v in BV], BW, BA, BB, BH_, BZC, lambda w, z: ((w-.001, z*.45-.010), (w-.012, bz+.014), (w-.050, bz)), (.430, .100), .165, letters=holed(.60))
    add('Leather', facing(grid(np.array([[k([x, y, zz]) for x in (-.09, .09)] for y, zz in ((.6275, .012), (.632, -.010), (.626, -.030), (.612, bz))])), (0, .6, 1)), RED2, crease=70)      # over the top to the back
    add('Leather', facing(grid(np.array([[k([u*(float(BW(y))-.049), y, bz]) for u in (-1, 0, 1)] for y in (.0, .20, .40, .50, .56, .600, .622)])), k.z*-1), RED2, crease=60)
    for sd in (-1, 1): seam(c, L, [k([sd*(float(BW(y))-.036), y-.03*smooth(.2, .4, y), 0]) for y in (.050, .13, .21, .29, .36)], -k.z, 'seamrr', step=.04)
    # behind: a black shell with a soft round border and a map pocket that stands open a little
    q = Fr(k([0, .245, bz-.0030]), -k.x, k.y); o = poly([(-.224, -.235), (.224, -.235), (.255, -.05), (.252, .060), (.165, .195), (-.165, .195), (-.252, .060), (-.255, -.05)], [.05, .05, .14, .10, .10, .10, .10, .14], 4); soft_shell(c, o, q, .0200, (40, 38, 36), z=(-.048, -.004, .55, .86))
    o = poly([(-.168, -.200), (.168, -.200), (.182, -.030), (.120, -.008), (-.120, -.008), (-.182, -.030)], [.04, .04, .03, .06, .06, .03], 4); c.add('Leather', loft([ring3(o, .012), ring3(inset(o, .002), .0290), ring3(inset(o, .010), .0345), ring3(inset(o, .040), .0400)], cap1=True), (47, 45, 42), q, 60)
    h = k.at(0, .7450, .0150).turn('x', 5); head(c, h, .292, .112)
    [add('Detail', tube([k([x, .600, .015]), h([x, -.085, 0])], .0060, 8, k.z, caps=False), sw='chrome') for x in (-.066, .066)]
    f = Fr(h([0, -.020, -.0840]), -h.x, h.y); o = rect(.2860, .1860, .008, 3); add('Detail', loft([ring3(inset(o, .008), -.024), ring3(inset(o, .001), -.018), ring3(o, -.0120), ring3(o, -.0042)], cap0=True), fr=f, sw='dark', crease=50); add('Detail', loft([ring3(o, -.0042), ring3(o, -.0014), ring3(inset(o, .0014), 0), ring3(inset(o, .0034), 0)]), fr=f, sw='satin', crease=50); add('Detail', plate(inset(o, .0034), .004, .0010), fr=f.at(0, 0, .0004), sw='gloss'); add('Detail', plate(rect(.2480, .1400, .001, 1), .003, .0004), fr=f.at(0, .0090, .0041), sw='glass'); add('Hard', rbox(.200, .110, .034, .010), LOW, f.at(0, 0, -.036))
    f = Fr(b+A(0, -.075, .03), (1, 0, 0), (0, np.sin(rad(8)), -np.cos(rad(8))))
    L, G = pad(c, f, roll(CV, .466, .058, .135), CW, CA, CB, CH, CZ, lambda w, z: ((w+.001, min(.012, z-.012)), (w-.004, min(-.034, z-.022)), (w-.022, min(-.082, z-.030))), None, .142, plan=.020, letters=lambda v, q: 'S' if q > 14 else 'P' if q < 7 and v < .50 else 'R')
    for sd in (-1, 1): seam(c, L, [f([sd*(float(CW(y))-.036), y-.012*smooth(.15, .42, y), 0]) for y in (.060, .15, .24, .33, .41, .455)], -f.z, 'seamrr', step=.04)
    # under it
    rails(c, b, (-.18, .18), 8, .150, (22, 21, 20)); add('Hard', bar(.42, .44, .050, .010), LOW, Fr(A(b[0], b[1]-.156, b[2]-.215), (1, 0, 0), (0, np.sin(rad(8)), -np.cos(rad(8)))))
    sd = s; g = Fr.look(b+A(sd*.2360, -.1150, -.2000), (sd, 0, 0)); o = poly([(-.250, -.058), (.250, -.058), (.262, .020), (.10, .030), (-.245, -.004)], [.02, .02, .02, .06, .014], 3); add('Hard', plate(o if sd > 0 else (o*[-1, 1])[::-1], .016, .0050, seg=2), (28, 27, 26), g, 50); [add('Detail', rbox(w, .013, .010, .003), fr=g.at(-sd*x, -.012, .0050), sw='dark') for w, x in ((.070, .02), (.022, -.05))]
    q = b+A(-s*.2360, -.0250, -.0300); g = Fr(q, (0, .2, -1), (0, 1, 0)) if s < 0 else Fr(q, (0, -.2, 1), (0, 1, 0)); add('Hard', rbox(.0270, .0850, .0110, .0040), (18, 17, 16), g); add('Detail', key(.0100, .0190, .0030, .0008), fr=Fr(q+A(0, .0445, 0), (1, 0, 0), (0, 0, -1)), sw='red')
KB = Fr(A(0, -.150, 1.030), (-1, 0, 0), (0, np.cos(rad(17)), np.sin(rad(17)))).at(0, 0, -.080); KC = Fr(A(0, -.165, 1.045), (1, 0, 0), (0, np.sin(rad(6)), -np.cos(rad(6)))); BH = .510; XO = .380      # frames of back and cushion; the middle of an outer place
wd = lambda y: np.interp(y, [0, .06, .14, .24, .51], [.560, .580, .610, .632, .634]); wc = lambda y: np.interp(y, [0, .10, .22, .474], [.575, .590, .640, .645])
def rearbench(c):
    add = c.add; r = .82; kb = .912
    for sd in (-1, 1):
        # the outer place: same language as in front, its bolster lower towards the middle
        F = KB.at(sd*XO, 0, 0); cl = lambda x, y: x if x*sd < 0 else sd*min(abs(x), wd(y)-XO+(abs(x)-.247)*.2 if abs(x) > .19 else 9); fl = (lambda q: lambda *a, **k: q(*a, **k))(pad)
        L, G = fl(c, F, [(v*r, v*r, 0.) for v in BV], scaled(BW, r), scaled(BA, r), scaled(BB, r), scaled(BH_, r, .70), scaled(BZC, r), lambda w, z: ((w-.001, z*.5), (w-.006, .020), (w-.040, .012)), (.430*r, .082), .165*r, H=r, clip=cl, letters=holed(.60*r)); seam(c, L, [F([sd*(min(float(BW(y/r)), wd(y)-XO)-.036), y-.02, 0]) for y in (.09, .16, .23, .30)], -F.z, 'seamrr', step=.045)
        F = KC.at(sd*XO, 0, 0); cl = lambda x, y: x if x*sd < 0 else sd*min(abs(x), wc(y)-XO+(abs(x)-.247)*.2 if abs(x) > .19 else 9)
        L, G = pad(c, F, roll([v*kb for v in CV], .424, .052, .205), scaled(CW, kb), scaled(CA, kb), scaled(CB, kb), scaled(CH, kb, .62), lambda v: float(CZ(v/kb))+.006, lambda w, z: ((w, min(.010, z-.012)), (w-.004, min(-.034, z-.022)), (w-.012, min(-.082, z-.030))), None, .142*kb, clip=cl, plan=.010, letters=lambda v, q: 'S' if q > 14 else 'P' if q < 7 and v < .45 else 'R')
        seam(c, L, [F([sd*(min(float(CW(y/kb)), wc(y)-XO)-.036), y-.006, 0]) for y in (.10, .18, .26, .34, .405)], -F.z, 'seamrr', step=.045)
    # the middle place, lower and narrower: its back is the folded arm rest with a joint above it
    N_ = lambda q: (lambda v: q); mid = lambda w, z: ((w+.0008, z-.006), (w-.0010, min(.020, z-.012)), (w-.004, min(.012, z-.020))); t = [0, .035, .075, .12, .17, .22, .27, .315, .3450, .3500, .3550, .385, .42, .445, .460, .468]
    pad(c, KB, [(v, v, 0.) for v in t], curve([0, .40, .445, .468], [.122, .124, .120, .100]), N_(.060), N_(.084), N_(.0), curve([0, .08, .2, .35, .43, .455, .468], [.054, .064, .069, .068, .066, .050, .014]), mid, (.350, 0.), None, H=r, deep=(.0, .0060), letters=lambda v, q: 'R')
    pad(c, KC, roll([v*kb for v in CV if not .13 < v < .15], .424, .046, .205), N_(.124), N_(.060), N_(.086), N_(.0), N_(.064), lambda w, z: ((w+.0004, z-.012), (w-.001, min(-.034, z-.022)), (w-.003, min(-.082, z-.030))), None, None, deep=(.0, .0), letters=lambda v, q: 'S' if q > 14 else 'R')
    add('Hard', facing(grid(np.array([[[x, y, zz] for x in (-.56, -.2, .2, .56)] for y, zz in ((-.200, .615), (-.330, .640), (-.4700, .700))])), (0, 0, -1)), LOW)
    for x, w in ((-.375, .265), (0, .205), (.375, .265)): dy = -.040*(x == 0); h = KB.at(-x, BH+.092+dy, .030); head(c, h, w, .092, -.086, .084, .39); [add('Detail', tube([KB([-x+a, BH-.03+dy, .034]), h([a, -.076, -.002])], .0050, 6, KB.z, caps=False), sw='chrome') for a in (-.050, .050)]
    # carpet backs towards the boot, red edges round them
    q = Fr(KB([0, 0, -.004]), -KB.x, KB.y)
    for x0, x1 in ((-.632, -.132), (-.124, .124), (.132, .632)):
        T_ = .500 if abs(x0) > .13 or abs(x1) > .13 else .452; cl = lambda x, y: float(np.clip(x, -wd(y)+.004, wd(y)-.004)); o = [(cl(x, y), y) for x, y in ((x0, .030), (x1, .030), (x1, .24), (x1, T_), (x0, T_), (x0, .24))]; add('Leather', plate(poly(o, .012, 2), .018, .0040), RED2, q); i = [(cl(x0, .1)+.050, .075), (cl(x1, .1)-.050, .075), (cl(x1, .4)-.050, .440), (cl(x0, .4)+.050, .440)] if T_ > .48 else [(x0+.004, .055), (x1-.004, .055), (x1-.004, .442), (x0+.004, .442)]; lay(c, 'Carpet', poly(i, .015, 2), q, .0044, .004, .0014, (32, 31, 30), seg=1)
    for x, tw in ((-.146, 10), (.128, -8), (.150, 12)): g = Fr.look(KC([x, .040, .0880]), KC.y*.75+KC.z*.75, KC.z).turn('z', tw); add('Hard', shift(rbox(.0250, .0180, .0560, .0045), 0, 0, -.0200), (18, 17, 16), g); add('Detail', key(.0180, .0110, .0030, .0010), fr=g.at(0, 0, .0105), sw='red')
def folded(c):
    """The two seats of the third row, folded up against the sides of the boot: a black board towards the middle, red leather behind it."""
    for s in (-1, 1):
        f = Fr.look((s*.4300, .010, 1.660), (-s, .06, 0)); o = poly([(-.215, -.290), (.215, -.290), (.225, .240), (.180, .290), (-.180, .290), (-.225, .240)], [.03, .03, .05, .04, .04, .05], 2); c.add('Leather', plate(o, .045, .010, seg=1, back=True), LOW, f, 55)
        for i in range(2): lay(c, 'Leather', rect(.150, .130, .015, 2, (i*2-1)*.088, .165), f, .0044, .008, .0022, SOFT, seg=1)
        lay(c, 'Leather', rect(.330, .230, .020, 2, 0, -.060), f, .0044, .008, .0026, SOFT, seg=1); g = rbox(.400, .560, .075, .028); c.add('Leather', g, tone(f(g[0]), RED, .05, .09, 4), f.at(0, 0, -.084), 60)
        c.add('Hard', loft([ring3(rect(.300, .090, .02, 2), 0), ring3(rect(.200, .060, .02, 2), .070)], cap1=True), LOW, Fr.look((s*.500, -.4700, 1.660), (0, 1, 0), (-s, 0, 0)), 50); c.add('Hard', tube([f([-.15, -.24, -.12]), f([-.15, .33, -.10])], .012, 6, (1, 0, 0)), LOW) if False else None
