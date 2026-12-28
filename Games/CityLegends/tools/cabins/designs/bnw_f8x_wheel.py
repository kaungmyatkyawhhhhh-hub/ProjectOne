"""Steering wheel (thick rim, round plain middle, silver line running down into the split lower spoke), stalks, pedals. wheel(c), pedals(c)."""
from bnw_f8x import *
TILT, R = 21, .1880
WH = Fr.look((CX, .161, -.405), (0, np.sin(rad(TILT)), np.cos(rad(TILT))))
LEA, PADC = (31, 31, 33), (43, 43, 45)
def rim(c, grip=.0168, n=64, m=10):
    a = np.linspace(0, 2*pi, n, endpoint=False); t = np.linspace(0, 2*pi, m, endpoint=False); b = np.zeros(n)
    for q, k in ((36, .14), (144, .14), (12, .10), (168, .10)): b += k*np.exp(-((a-rad(q)+pi) % (2*pi)-pi)**2/.016)
    G = grip*(1+b)[:, None]; rr = R-grip+G*np.cos(t)*.92-(b*grip*.55)[:, None]; zz = G*np.sin(t)*1.04; P = np.stack([rr*np.cos(a)[:, None], rr*np.sin(a)[:, None], zz], -1); g = grid(P, cu=True, cv=True); V = g[0]; q = np.arctan2(V[:, 1], V[:, 0]); k = sum(np.exp(-((q-rad(x))/rad(20))**2) for x in (30, 150))*np.clip(.4+V[:, 2]/grip*.7, 0, 1)
    c.add('Wheel', g, A(*LEA)*(1+.45*k[:, None]), WH, 60)
    for q in (38, 142, 250, 290):                                                             # where the leather pieces meet
        u = A(np.cos(rad(q)), np.sin(rad(q)), 0); w = grip*1.075; e = np.linspace(0, 2*pi, 14, endpoint=False); c.add('Wheel', tube(np.array([u*(R-grip-.0012+np.cos(x)*w*.95)+A(0, 0, np.sin(x)*w*1.04) for x in e]), .0009, 3, A(-u[1], u[0], 0), closed=True), (12, 12, 13), WH)
    for i in range(72):                                                                       # the thread along the inner side, in short stitches
        q = rad(-68+i*316/72); q += 0
        if abs((np.degrees(q) % 360)-270) < 21 or abs(np.sin(q)) < .24: continue
        ri = R-2*grip*.965-.0004; o = WH(A(ri*np.cos(q), ri*np.sin(q), .0035)); s = 1 if i % 2 else -1; T = (-np.sin(q)*WH.x+np.cos(q)*WH.y)*.90+WH.z*.44*s; c.add('Wheel', bar(.0062, .0013, .0008, faces='F'), (150, 150, 156), Fr(o, T, np.cross(-(np.cos(q)*WH.x+np.sin(q)*WH.y), T)))
def dome(x, y): return -.0215+.0135*np.sqrt(np.clip(1-(x*x+y*y)/.0125, .02, 1))
def middle(c):
    r0 = .0695; o = circle(1, 36); rg = [np.c_[o*r, np.full(36, z)] for r, z in ((r0, -.050), (r0, -.0185), (r0-.0012, -.0158), (r0-.004, -.0142), (.055, -.0118), (.040, -.0098), (.0272, -.0096), (.0258, -.0108), (.0245, -.0098), (.012, -.0082))]; c.add('Wheel', loft(rg, cap1=True), PADC, WH, 40)          # the round pad; a plain round lid in the middle, no mark
    for s in (-1, 1):                                                                        # small horn marks
        f = WH.at(s*.0485, .010, -.0100); c.add('Wheel', plate(poly([(-.0044, -.0010), (-.0016, -.0010), (.0024, -.0034), (.0024, .0034), (-.0016, .0010), (-.0044, .0010)]), .0008, .0002), (104, 104, 106), f, keep=True)
    # side spokes: a leather arm that opens towards the rim, the keys lie in it
    for s in (-1, 1):
        rg = []
        for x, y0, y1, th, z in ((.050, -.046, .030, .012, -.030), (.082, -.042, .025, .012, -.027), (.108, -.042, .024, .012, -.0235), (.134, -.046, .027, .0125, -.018), (.150, -.060, .040, .0125, -.012), (.163, -.082, .060, .0115, -.004)):
            e = np.linspace(0, 2*pi, 16, endpoint=False); ce, se = np.cos(e), np.sin(e); rg.append(np.c_[np.full(16, s*x), (y0+y1)/2+np.sign(ce)*np.abs(ce)**.55*(y1-y0)/2, z+np.sign(se)*np.abs(se)**.7*th])
        g = grid(np.array(rg), cv=True); v = g[0][g[1]]; w = np.cross(v[:, 1]-v[:, 0], v[:, 2]-v[:, 0]); m = v.mean(1); ok = (w[:, 2]*(m[:, 2]+.020)).sum() > 0; c.add('Wheel', g if ok else flip(g), LEA, WH, 60)
        nm = 'wkR' if s > 0 else 'wkL'; f = Fr(WH([s*.1130, -.0095, -.0072]), WH.x*np.cos(rad(6))+WH.z*s*np.sin(rad(6)), WH.y); q = [(-.0275, .0195), (-.0025, .0232), (.0282, .0238), (.0282, -.0236), (.002, -.0232), (-.018, -.0205), (-.0288, -.0035)]; q = np.array(q)*[-1 if s > 0 else 1, 1]; pic_plate(c, 'WheelPic', nm, f, poly(q, .004, 2), .009, .0014)
        X = lambda a: (a, 0) ; K = [(4, 3, 29.5, 17.5), (32.5, 2.4, 56.6, 17), (12.5, 30.4, 29.5, 43), (32.5, 30.4, 56.6, 45)]; K = [(60-b, y0, 60-a, y1) for a, y0, b, y1 in K] if s > 0 else K; keys_up(c, 'WheelPic', nm, f, K, .0030, .004, .0012, .002)
        w = [(-.0295, .0030), (-.013, .0046), (.0285, .0050), (.0285, -.0045), (-.013, -.0040), (-.0295, -.0012)]; w = np.array(w)*[-1 if s > 0 else 1, 1]; c.add('WheelPic', plate(poly(w, .001, 1), .006, .0016), fr=f.at(0, 0, .0052), sw='satin'); k = lathe([(.0056, .0062), (.0060, .0050), (.0060, -.0050), (.0056, -.0062), (0, -.0062)], 14); k = join(k, disc(circle(.0056, 14), .0062)); V = k[0][:, [2, 1, 0]]*[1, 1, -1]; c.add('WheelPic', (V, k[1]), fr=f.at(s*-.006, 0, .0036), sw='key')
    # the lower spoke, split in two by the slot
    rg = []
    for y, w, th, z in ((-.040, .066, .010, -.031), (-.058, .058, .011, -.030), (-.074, .042, .0115, -.0275), (-.095, .0335, .0115, -.023), (-.125, .0310, .012, -.0155), (-.148, .0325, .0125, -.009), (-.163, .040, .012, -.003)): e = np.linspace(0, 2*pi, 14, endpoint=False); ce, se = np.cos(e), np.sin(e); rg.append(np.c_[np.sign(ce)*np.abs(ce)**.6*w, np.full(14, y), z+np.sign(se)*np.abs(se)**.7*th])
    g = grid(np.array(rg), cv=True); v = g[0][g[1]]; w = np.cross(v[:, 1]-v[:, 0], v[:, 2]-v[:, 0]); m = v.mean(1); c.add('Wheel', g if (w[:, 0]*m[:, 0]).sum() > 0 else flip(g), LEA, WH, 60); zf = lambda y: np.interp(-y, [-.03, .0, .040, .058, .074, .095, .125, .148, .163], [-.0170, -.0162, -.0168, -.0160, -.0130, -.0084, -.0004, .0062, .0100])
    for s in (-1, 1):
        a = np.radians(np.linspace(202 if s < 0 else -22, 246 if s < 0 else -66, 7)); I = [(np.cos(q)*.0722, np.sin(q)*.0722) for q in a]; k = np.linspace(0, 1, 7); O = [(np.cos(q)*(.0752+.0035*e), np.sin(q)*(.0752+.0035*e)) for q, e in zip(a, k)]; inn = I+[(s*.0068, -.0745), (s*.0046, -.105), (s*.0020, -.1500), (0, -.1525)]; out = O+[(s*.0225, -.0830), (s*.0165, -.105), (s*.0110, -.150), (s*.0000, -.1635)]
        top = lambda p, d: np.c_[np.array(p), np.array([zf(y) for _, y in p])+d]; n = len(inn); i2 = np.array(inn); o2 = np.array(out); G = np.array([top(o2, -.004), top(o2, .0016), top(o2*.86+i2*.14, .0030), top(o2*.14+i2*.86, .0030), top(i2, .0016), top(i2, -.004)]); g = facing(grid(G), (0, -.08, .5)); c.add('WheelPic', g, fr=WH, sw='satin', crease=30)
    c.add('Wheel', plate(poly([(-.0066, -.0745), (.0066, -.0745), (.0018, -.150), (-.0018, -.150)]), .001, 0, bend=lambda x, y: np.interp(-y, [.074, .095, .125, .15], [-.0126, -.0080, .0002, .0070])), (6, 6, 7), WH)
    c.add('WheelPic', plate(rect(.0200, .0100, .0025, 2), .004, .0012), fr=WH.at(0, -.1713, .0205), sw='graphite')      # the little plate at the foot stays plain
def column(c):
    L = .20; o = lambda k, dy, z: ring3(poly([(-.058, -.040), (.058, -.040), (.066, .012), (.050, .046), (-.050, .046), (-.066, .012)], [.02, .02, .03, .02, .02, .03], 3)*k+[0, dy], z)
    c.add('Hard', loft([o(.96, -.018, -L), o(1, -.016, -.10), o(1, -.014, -.064), o(.93, -.014, -.058)], cap1=True), (32, 32, 34), WH, 45); c.add('Hard', loft([o(1.012, -.0162, -.103), o(1.012, -.0162, -.1005)]), (10, 10, 11), WH); c.add('Wheel', lathe([(.036, -.040), (.044, -.052), (.046, -.062)], 20), (20, 20, 22), WH)
    for s, part in ((-1, 'StalkTurn'), (1, 'StalkWipe')):
        a, b = A(s*.050, .020, -.086), A(s*.172, .036, -.072); rg = []
        for t, h, d in ((0, .010, .010), (.22, .0115, .010), (.34, .0165, .0105), (.62, .0185, .0105), (.90, .0170, .0095), (.98, .0135, .0070), (1., .0095, .004)): p = a+(b-a)*t; q = poly(rect(2*d, 2*h, min(d, h)*.7, 2)); rg.append(np.stack([np.full(len(q), p[0]), p[1]+q[:, 1], p[2]+q[:, 0]], 1))
        g = grid(np.array(rg), cv=True); v = g[0]; F = g[1]; e = v[F]; w = np.cross(e[:, 1]-e[:, 0], e[:, 2]-e[:, 0]); mm = e.mean(1); ax = a+(b-a)*np.clip((mm[:, :1]-a[0])/(b[0]-a[0]), 0, 1); g = g if (w*(mm-ax)).sum() > 0 else flip(g); cp = np.array(rg[-1]); k = len(cp); cap = facing((np.r_[cp, cp.mean(0)[None]], np.stack([np.arange(k), (np.arange(k)+1) % k, np.full(k, k)], 1)), (s*2, .03, -.07)); c.add(part, join(g, cap), (28, 28, 30), WH, 50)
        d = unit(b-a); f = Fr(WH(a+(b-a)*.60+A(0, 0, .0116)), WH.x*d[0]*s+WH.y*d[1]*s, WH.y); W = (196, 197, 194)
        if s < 0: [c.add(part, disc(np.array([(k*.0065, 0), (k*.0018, .0042*k), (k*.0018, -.0042*k)]), .0004), W, f) for k in (-1, 1)]; [c.add(part, bar(.0010, .006, .0006), W, f.at(x, 0, .0008)) for x in (.018, .021, .024)]; [c.add(part, bar(.0068, .0012, .0006), W, f.at(-.021, y, .0008)) for y in (-.004, 0, .004)]
        else: c.add(part, lathe_x(.0066, .008, 12), (60, 60, 64), f.at(-.016, 0, -.0014)); [c.add(part, bar(.0085, .0012, .0006), W, f.at(.008, y, .0008)) for y in (-.006, 0, .006)]; c.add(part, bar(.0012, .010, .0006), W, f.at(.020, 0, .0008))
def wheel(c): rim(c); middle(c); column(c); c.info.update(wheel=WH.o.tolist(), tilt=TILT)
def pedals(c, floor=-.462):
    AL, RB = (168, 170, 174), (20, 20, 22)
    def plate_(part, f, o, slits): c.add(part, plate(o, .010, .0025), AL, f, 40); [c.add(part, sweep(np.c_[np.array(q), np.full(len(q), .0020)], rect(.0085, .0040), (0, 0, 1)), RB, f, 50) for q in slits]
    f = Fr.look((-.222, -.300, -.735), (0, .52, .85)); plate_('Pedal_Gas', f, poly([(-.020, -.105), (.024, -.105), (.034, .085), (.030, .105), (-.012, .105), (-.022, .06)], .008, 2), [spline([(-.008, -.085), (-.004, -.03), (.010, .03), (.014, .088)], 6), spline([(.010, -.088), (.014, -.05), (.022, -.01)], 4)]); c.add('Pedal_Gas', tube([f([0, .07, -.010]), f([0, .06, -.05]), A(-.222, -.12, -.88)], .006, 6), (40, 40, 42))
    for part, x in (('Pedal_Brake', -.352), ('Pedal_Clutch', -.470)): f = Fr.look((x, -.245, -.735), (0, .42, .90)); plate_(part, f, poly([(-.030, -.024), (.030, -.024), (.034, .024), (-.034, .024)], .010, 2), [[(-.022, y-.003), (0, y+.001), (.022, y+.004)] for y in (-.011, .009)]); c.add(part, sweep([f([0, .0, -.009]), f([.0, .035, -.045]), A(x+.01, -.10, -.86)], rect(.022, .010, .003, 1), (0, 0, 1)), (32, 32, 34))
    f = Fr.look((-.600, -.350, -.815), (0, .62, .80)); c.add('Detail', plate(poly([(-.036, -.115), (.036, -.115), (.042, .105), (-.030, .115)], .012, 2), .012, .003), fr=f, sw='satin', crease=40); [c.add('Hard', sweep(np.c_[np.array(q), np.full(len(q), .0020)], rect(.0085, .0040), (0, 0, 1)), RB, f, 50) for q in (spline([(-.022, -.095), (-.018, -.03), (.0, .03), (.006, .095)], 6), spline([(.006, -.098), (.010, -.04), (.028, .02), (.030, .06)], 5))]
