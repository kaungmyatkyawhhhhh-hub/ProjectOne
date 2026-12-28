"""bentz_cla45.py, second half: seats, rear bench, doors, lining, pillars, belts, roof."""
from kit import *
import ct9a as E
from ct9a import facing, rays, lay
from nisun_gtr import ribbon, Lay
from bentz_g63 import sewn                                                                   # a net of several materials that also works on the mirrored doors
import bentz_cla45_pics as pics
BLK, TOP, SOFT, LOW, HOLE = (27, 26, 26), (46, 45, 45), (37, 38, 41), (22, 22, 24), (7, 7, 8)
RED, THREAD, BELT, SUE, CARPET, ROOF, CX = (150, 30, 26), (158, 34, 29), (142, 24, 24), (39, 39, 41), (24, 24, 26), (33, 33, 35), -.365
E.REP.update(suede=.045, plain=.045, hide=.045); _tiled = E.tiled; RQ = A(.038, .024)
def tiled(c, look, st):
    if look != 'ribs': return _tiled(c, look, st)
    u, S = c.sheet.uv[look], A(*c.sheet.size_m[look]); st = st-np.floor(st.min(1)/RQ+1e-4)[:, None]*RQ; return A(u[0], u[1])+np.clip(st/S, .002, .998)*A(u[2]-u[0], u[3]-u[1])
E.tiled = tiled
LOOKS = dict(B=('Leather', BLK), S=('Leather', SOFT), R=('Detail', 'ribs'), D=('Detail', 'suede'), k=('Leather', (13, 13, 14)), o=('Leather', THREAD), P=('Detail', 'plain'), H=('Detail', 'hide'), T=('Leather', TOP), d=('Detail', ('sw', 'dark')), a=('Detail', ('sw', 'chrome')), h=('Leather', (18, 18, 20)))
def rim(o, w=.005, h=.0040): return loft([ring3(inset(o, -w), -.002), ring3(inset(o, -w*.8), h*.8), ring3(inset(o, -w*.35), h), ring3(o, h*.8), ring3(o, 0)])
def skirt(o, w, h): return loft([ring3(inset(o, -w), -.024), ring3(inset(o, -w*.8), h*.8), ring3(inset(o, -w*.35), h), ring3(o, h*.8), ring3(o, 0)])
def net(c, P, mat, fr):
    """quilt() with columns narrow enough for the pictures that repeat."""
    lim = np.where(np.any(mat == 'R', 0), .036, np.where(np.any(mat == 'D', 0), .043, 9)); new = []
    for i in range(P.shape[1]-1):
        new.append(float(i)); w = np.abs(P[..., i+1, 0]-P[..., i, 0]).max(); n = int(np.ceil(w/lim[i]))
        if n > 1: new += [i+t for t in np.linspace(0, 1, n+1)[1:-1]]
    new = np.array(new+[P.shape[1]-1.]); lo = np.minimum(new.astype(int), P.shape[1]-2); t = (new-lo)[None, :, None]; Q = P[:, lo]*(1-t)+P[:, lo+1]*t; E.quilt(c, Q, mat[:, lo[:-1]], LOOKS, fr, 62, Q[..., :2])

# ---------------------------------------------------------------- 7. front seats: slim, head rest grown on, ribbed suede in the middle, red double seam along the sides
def frontseat(c, s):
    add = c.add; b = A(s*.365, -.225, .150); RK = 21; k = Fr(b+A(0, -.05, -.005), (-1, 0, 0), (0, np.cos(rad(RK)), np.sin(rad(RK)))).at(0, 0, -.080); BZ = lambda y: np.interp(y, [0, .3, .52, .62, .80, .83], [-.050, -.052, -.034, -.022, -.030, -.020])
    W = curve([0, .06, .16, .28, .40, .47, .53, .59, .64, .70, .76, .80, .822, .832], [.205, .220, .242, .252, .243, .220, .186, .156, .143, .139, .133, .119, .098, .078]); HB = curve([0, .08, .2, .3, .42, .52, .62, .72, .832], [.026, .056, .072, .070, .050, .028, .016, .014, 0]); ZC = curve([0, .08, .2, .35, .48, .58, .64, .70, .77, .805, .823, .832], [.058, .072, .080, .070, .062, .056, .066, .076, .074, .060, .036, .006]); BS = curve([0, .2, .42, .50, .58, .70, .832], [.124, .128, .120, .104, .078, .076, .05]); BC = curve([0, .2, .42, .55, .70, .832], [.034, .042, .038, .026, .022, .014])
    ys = A(0, .030, .072, .096, .144, .192, .240, .288, .336, .384, .432, .4745, .4770, .520, .558, .596, .625, .655, .690, .725, .760, .788, .806, .818, .826, .832); rows = []
    for y in ys: w, z = float(W(y)), float(ZC(y)); rows.append(E.halves(float(BS(y)), w-float(BC(y)), w, z, float(HB(y)), [(w-.002, z*.18-.010), (w-.018, float(BZ(y)))]))
    e0, e1 = rows[0], rows[-1]; rows = [(e0[0]*.96, 0*e0[1]+.010)]+rows+[(e1[0]*.86, 0*e1[1]-.010)]; yy = np.r_[-.003, ys, .8325]; P = E.full(rows, yy, np.minimum(BZ(yy)-.005, [r[1].min()-.003 for r in rows])); n = len(yy)-1; mat = np.full((n, P.shape[1]-1), 'B')
    for i in range(n):
        y = (yy[i]+yy[i+1])/2; seam = yy[i+1]-yy[i] < .003 and .4 < y < .5; mid = 'k' if seam else 'R' if 0 < y < .4745 else 'B'; hole = [' ', ' ', 'k'] if .558 < y < .596 else [mid, mid, 'k' if y < .4745 else mid]; edge = .03 < y < .80
        row = hole+[('k' if y < .4745 else 'B')]+['B']*3+(['B', 'k', 'B'] if edge else ['B']*3)+['S']*9; row = row[:P.shape[1]//2]; mat[i] = row[::-1]+row
    net(c, P, mat, k); edge = lambda K, W, BC, ZC, HB, Y: [ribbon(c, 'Detail', K(np.array([(sd*(float(W(y)-BC(y))-.0008), y, float(ZC(y)+HB(y)*.985)) for y in Y])), K.z, 'seam', .0090, .0038, .025) for sd in (-1, 1)]; edge(k, W, BC, ZC, HB, np.linspace(.04, .795, 32))
    # the slot under the head rest goes right through, framed: leather in front, satin at the back
    hw = float(BS(.577))-.009; o = rect(2*hw, .038, .012, 4); zf = float(ZC(.577)); f = k.at(0, .577, zf-.0045); add('Leather', loft([ring3(inset(o, -.0060), .0010), ring3(inset(o, -.0030), .0050), ring3(inset(o, .0010), .0030), ring3(inset(o, .0030), -.030), ring3(inset(o, .0030), -.066)]), (20, 20, 22), f, 60)
    q = Fr(k([0, .577, float(BZ(.577))-.0110]), -k.x, k.y); add('Detail', rim(o*[1.12, 1.25], .0090, .0070), fr=q, sw='satin', crease=60); add('Hard', plate(inset(o*[1.12, 1.25], -.0015), .003, .0005), (9, 9, 10), q.at(0, 0, .0010))
    # the hard back with its net pocket
    q = Fr(k([0, .270, -.0590]), -k.x, k.y); lay(c, 'Hard', poly([(-.170, -.225), (.170, -.225), (.200, -.020), (.186, .130), (.125, .245), (-.125, .245), (-.186, .130), (-.200, -.020)], [.03, .03, .08, .08, .06, .06, .08, .08], 3), q, .0050, .012, .0040, SOFT, seg=2); lay(c, 'Leather', poly([(-.150, -.200), (.150, -.200), (.160, .010), (0, -.006), (-.160, .010)], [.03, .03, .012, .2, .012], 3), q, .0095, .006, .0022, LOW, seg=1); add('Hard', tube(q([(x, .012-.016*(1-(x/.16)**2), .0110) for x in np.linspace(-.156, .156, 9)]), .0045, 6, q.z), BLK)
    # cushion: ribs behind, a plain suede field in front, broad stitched sides
    f = Fr(b+A(0, -.070, .03), (1, 0, 0), (0, np.sin(rad(9)), -np.cos(rad(9)))); W = curve([0, .08, .22, .36, .45, .490, .512, .522], [.205, .222, .240, .246, .240, .224, .204, .186]); HB = curve([0, .06, .16, .30, .40, .47, .505, .522], [.016, .034, .048, .048, .036, .018, .006, .001]); ZC = curve([0, .10, .20, .34, .44, .485, .508, .519, .522], [.070, .062, .060, .064, .066, .058, .040, .016, -.060]); BC = curve([0, .2, .4, .522], [.034, .042, .042, .030]); BS = curve([0, .3, .44, .522], [.126, .134, .142, .142])
    ys = A(0, .024, .072, .120, .168, .216, .2590, .2612, .300, .340, .380, .420, .455, .483, .503, .514, .519, .522); rows = [E.halves(float(BS(y)), float(W(y)-BC(y)), float(W(y)), float(ZC(y)), float(HB(y)), [(float(W(y))+.002, min(.016, float(ZC(y))-.02)), (float(W(y))-.016, -.070)]) for y in ys]; P = E.full(rows, ys, None); P[-1, :, 2] = np.minimum(P[-1, :, 2], -.060); n = len(ys)-1; m = P.shape[1]-1; mat = np.full((n, m), 'B')
    for i in range(n): sm = ys[i+1]-ys[i] < .003 and ys[i] < .3; q = 'k' if sm else 'R' if ys[i] < .259 else 'D' if ys[i] < .50 else 'B'; row = [q]*2+['k', 'k' if q != 'D' else 'B']+['B']*3+['B', 'k', 'B']+['S']*9; row = row[:m//2]; mat[i] = row[::-1]+row
    net(c, P, mat, f); edge(f, W, BC, ZC, HB, np.linspace(.03, .490, 20))
    # rails, plinth, side covers with the round lumbar switch, buckle
    rails(c, b, (-.18, .18), 9, .125, (20, 20, 22)); add('Hard', bar(.42, .44, .050, .010), LOW, Fr(A(b[0], b[1]-.146, b[2]-.215), (1, 0, 0), (0, np.sin(rad(9)), -np.cos(rad(9)))))
    for sd in (-1, 1):
        g = Fr.look(b+A(sd*.2330, -.1080, -.2050), (sd, 0, 0)); o = poly([(-.250, -.064), (.250, -.064), (.275, .020), (.225, .060), (.10, .022), (-.245, .002)], [.02, .02, .03, .03, .08, .014], 3); o = o if sd > 0 else (o*[-1, 1])[::-1]; add('Hard', plate(o, .018, .0055, seg=2), (27, 27, 29), g, 50)
        if sd == s: q = g.at(sd*(.135 if sd > 0 else .135), -.018, .0010); add('Hard', lathe([(0, .0120), (.0110, .0120), (.0135, .0100), (.0140, .0030), (.0200, .0026), (.0215, 0)], 20), LOW, q); lay(c, 'Hard', rect(.110, .024, .010, 3, -sd*.13, .010), q, .0036, .005, .0020, LOW)
    q = b+A(-s*.2360, .0050, -.0100); g = Fr(q, (0, .2, -1), (0, 1, 0)) if s < 0 else Fr(q, (0, -.2, 1), (0, 1, 0)); add('Hard', rbox(.0270, .0850, .0150, .0045), (16, 16, 18), g); add('Detail', key(.0130, .0190, .0030, .0008), fr=Fr(q+A(0, .0445, 0), (1, 0, 0), (0, 0, -1)), sw='red')

# ---------------------------------------------------------------- 8. the rear bench: two bucket places with the head rests grown on, leather middle
KB = Fr(A(0, -.215, .930), (-1, 0, 0), (0, np.cos(rad(27)), np.sin(rad(27)))).at(0, 0, -.080); KC = Fr(A(0, -.235, .965), (1, 0, 0), (0, np.sin(rad(9)), -np.cos(rad(9))))
def rearbench(c):
    add = c.add; hx = A(0, .055, .1050, .1090, .1130, .160, .205, .255, .305, .355, .4050, .4090, .4130, .455, .500, .535, .555, .565)
    wd = lambda y: np.interp(y, [0, .12, .22, .5, .56], [.540, .540, .565, .560, .540]); mid = lambda x: np.clip((x-.257)/.150, -1, 1)
    ys = A(0, .024, .072, .120, .168, .216, .264, .312, .360, .408, .4340, .4362, .470, .500, .520, .532, .540)
    def z(x, y): b = .058*np.exp(-((x-.485)/.046)**2)*smooth(0, .1, y)*smooth(.54, .36, y); return .078+.012*np.sqrt(np.clip(1-mid(x)**4, 0, 1))*smooth(0, .06, y)*(x > .109)+.010*(1-(x/.109)**2)*(x < .109)+b-.007*np.exp(-((x-.109)/.003)**2)-.006*np.exp(-((x-.409)/.003)**2)
    R = np.array([[np.minimum(hx, wd(y)-np.r_[np.arange(len(hx))[::-1]]*1e-5), np.full(len(hx), y), z(hx, y)*(1 if y < .50 else 1-.32*((y-.50)/.04)**2)] for y in ys]).transpose(0, 2, 1); last = R[-1].copy(); r2 = last.copy(); r2[:, 1] += .006; r2[:, 2] = .010; R = np.concatenate([R, r2[None]])
    P = np.concatenate([R[:, ::-1], R[:, 1:]*[-1, 1, 1]], 1); m = len(hx)-1; mat = np.full((len(R)-1, 2*m), 'B')
    for i in range(len(R)-1):
        for j in range(m):
            x = (hx[j]+hx[j+1])/2; q = i < len(ys)-1; y = ys[i] if q else 1; seam = q and ys[i+1]-ys[i] < .003; l = 'k' if .1051 < x < .1129 or .4051 < x < .4129 else ('k' if seam else 'R') if .113 < x < .405 and y < .434 else 'B'
            mat[i, m-1-j] = l; mat[i, m+j] = l
    net(c, P, mat, KB); side_ = lambda K, E_, dz, s: add('Leather', facing(grid(K(np.stack([E_*[s, 1, 1], E_*[s, 1, 0]+[s*.004, 0, dz]]))), (s if K is KC else -s, 0, 0)), SOFT, crease=50); E_ = R[:-1, -1]; [side_(KB, E_, -.050, s) for s in (-1, 1)]
    zc = lambda x, y: .076+.008*np.sqrt(np.clip(1-mid(x)**4, 0, 1))*(x > .109)-.007*np.exp(-((x-.109)/.003)**2)-.006*np.exp(-((x-.409)/.003)**2)+.036*np.exp(-((x-.490)/.045)**2)*(1-y/.7); yc = A(0, .024, .072, .120, .168, .216, .2590, .2612, .300, .340, .380, .420, .452, .470, .480, .484); dz = np.interp(yc, [0, .42, .452, .470, .480, .484], [0, 0, -.006, -.020, -.046, -.180])
    R = np.array([[hx+np.interp(y, [0, .15, .484], [0, .03, .055])*smooth(.41, .565, hx), np.full(len(hx), y), zc(hx, y)+d] for y, d in zip(yc, dz)]).transpose(0, 2, 1); P = np.concatenate([R[:, ::-1]*[-1, 1, 1], R[:, 1:]], 1)[:, ::-1]; mat = np.full((len(yc)-1, 2*m), 'B')
    for i in range(len(yc)-1):
        for j in range(m): x = (hx[j]+hx[j+1])/2; sm = yc[i+1]-yc[i] < .003; l = 'S' if i > len(yc)-3 else 'k' if .1051 < x < .1129 or .4051 < x < .4129 else ('k' if sm else 'R' if yc[i] < .259 else 'D') if .113 < x < .405 and i < len(yc)-4 else 'B'; mat[i, m-1-j] = l; mat[i, m+j] = l
    net(c, P, mat, KC); [side_(KC, R[:-1, -1], -.140, s) for s in (-1, 1)]
    for s in (-1, 1):                                                                        # red thread along both sides of every place
        for x in (.1230, .3950):
            for K, y0, y1, ztop in ((KB, .03, .425, z), (KC, .03, .445, zc)): Y = np.linspace(y0, y1, 9); pts = K(np.array([(s*x*(1 if K is KC else -1), y, float(ztop(np.array([x]), y)[0])) for y in Y])); ribbon(c, 'Detail', pts, K.z, 'seam1', .0050, .0037, .03) if x > .2 else None
    for x, w, h0, hh in ((-.262, .300, .5900, .190), (0, .196, .5800, .110), (.262, .300, .5900, .190)):
        h = KB.at(-x, h0, .054); g = []
        for v, a, d in ((-1., 1.0, .62), (-.93, 1.04, .86), (-.75, 1.06, .98), (-.2, 1.03, 1.06), (.35, .97, 1.04), (.70, .88, .90), (.90, .76, .62), (1., .58, .28)): o = rect(w*a, .098*d, .040*d, 4); g.append(np.stack([o[:, 0], np.full(len(o), v*hh*.62), -o[:, 1]+.006*np.cos(o[:, 0]/w*3)], 1))
        g = loft(np.array(g), True, True); add('Leather', g, tone(h(g[0]), BLK, .06, .08, 8), h, 60)
    for s in (-1, 1):                                                                        # the red thread runs on up the head rest; the dark belt guides on its outer shoulder
        for x in (.150, .374): pts = KB(np.array([(s*x*-1, y, zt) for y, zt in ((.512, .1090), (.560, .1165), (.610, .1165), (.655, .1070))])); ribbon(c, 'Detail', pts, KB.z, 'seam1', .0050, .0030, .03)
        q = KB.at(-s*.470, .420, .1080); add('Hard', plate(rect(.060, .030, .010, 3), .012, .004, [(rect(.044, .010, .004, 2), .006, .001)]), LOW, q)
    add('Carpet', facing(grid(np.array([[[x, y, z] for x in (-.690, -.3, 0, .3, .690)] for y, z in ((-.205, .520), (-.300, .520), (-.420, .560), (-.500, .580))])), (0, 0, -1)), CARPET)
    for s in (-1, 1): add('Hard', facing(grid(np.array([[[s*x, y, z] for x, y in ((.560, -.330), (.572, -.334), (.578, -.345), (.580, -.420), (.580, -.500))] for z in (.519, .70, .985)])), (s, .6, 0)), LOW, crease=50)
    for x, tw in ((-.150, 10), (.090, -8), (.150, 12)): g = Fr.look(KC([x, .045, .0850]), KC.y*.75+KC.z*.75, KC.z).turn('z', tw); add('Hard', shift(rbox(.0280, .0180, .0600, .0045), 0, 0, -.0200), (17, 17, 19), g); add('Detail', key(.0190, .0110, .0030, .0010), fr=g.at(0, 0, .0142), sw='red')

# ---------------------------------------------------------------- 9. doors: drawn as right ones (X > 0), c.m = -1 puts them on the left
ZF = lambda y: np.interp(y, [-.45, 0, .20, .28], [.132, .142, .180, .202])                   # rear edge of the front card, front and rear edge of the rear card
ZR0 = lambda y: np.interp(y, [-.45, 0, .20, .28], [.186, .194, .234, .256]); ZR1 = lambda y: np.interp(y, [-.47, -.30, -.20, -.10, 0, .20, .27], [.850, .868, .890, .965, 1.035, 1.165, 1.185])
def panel(D, rear):
    """The numbers of one door card: height of the arm rest, of the suede field, how far in each place stands."""
    if not rear: arm = lambda z: -.098+.090*smooth(-.250, -.560, z); z0, z1 = -.525, .118
    else: arm = lambda z: -.098+.140*smooth(.640, .280, z); z0, z1 = .300, .960
    def top(z): e = np.clip((z-(z1-.035))/.035, 0, 1); w = .22 if rear else .42; f = np.clip((z0+w-z)/w, 0, 1); h = (.205 if not rear else .078-arm(z))*np.sqrt(np.clip(1-f**(2.2 if rear else 1.5), 0, 1)); return arm(z)+.020+h*(1-.14*(1-np.sqrt(1-e*e*.99)))
    return arm, top, z0, z1
def card(c, s, rear):
    drv = s < 0; D = 'Door_'+('L' if drv else 'R')+('2' if rear else ''); arm, top, z0, z1 = panel(D, rear); UZ = (lambda z, y: z) if not rear else None
    if not rear: Z = np.r_[-.868, -.860, -.78, -.68, -.60, -.560, z0-.002, z0+.002, -.500, -.470, -.430, -.385, -.340, -.295, -.250, -.205, -.160, -.115, -.070, -.025, .020, .060, .088, .108, z1-.002, z1+.002, .134, .142]
    else: Z = np.r_[.194, .200, .235, .265, z0-.002, z0+.002, .325, .355, .395, .435, .480, .525, .570, .615, .660, .705, .750, .795, .840, .880, .915, .942, z1-.002, z1+.002, .990, 1.022, 1.035]
    e0, e1 = Z[0], Z[-1]; X0 = .7150
    def xs(z, y, a, t):
        """How far the trim stands into the car at (z, y); a, t = arm rest's top and field's top there."""
        inside_ = smooth(z0-.05, z0+.03, z)*smooth(z1+.030, z1-.004, z); arm_ = np.interp(y-a, [-.150, -.0500, -.0460, -.0330, -.0290, -.006, .0, .007, .016], [-.004, -.004, .0470, .0530, .0500, .056, .054, .042, 0])*inside_; x = X0-np.maximum(arm_, -.004); fld = (y > a+.017) & (y < t+.001) & (z > z0) & (z < z1); x = x+.0055*fld
        x = x-.010*np.interp(y, [.190, .236, .262], [0, .7, 1]); x = x-.014*smooth(-.225, -.285, y)*smooth(e0+.01, e0+.10, z)*smooth(e1, e1-.06, z)
        if not rear: x = x+(.7240-x)*smooth(-.560, -.640, z)
        return np.where(y < -.440, np.maximum(x, X0-.010+.035*(-.440-y)/.025), x)
    rows = [('t', .2660), ('t', .2720), ('t', .2700), ('t', .2560), ('t', .2360), ('t', .2000), ('f', 1.06), ('f', 1.), ('f', .985), ('f', .78), ('f', .58), ('f', .38), ('f', .18), ('f', .02), ('a', .0160), ('a', .0060), ('a', -.0010), ('a', -.0080), ('a', -.0290), ('a', -.0330), ('a', -.0400), ('a', -.0460), ('b', .80), ('b', .55), ('b', .28), ('t', -.2850), ('t', -.340), ('t', -.400), ('t', -.440), ('t', -.4660)]; NT = []
    for z in Z:
        a, t = float(arm(z)), float(top(z)); y = []
        for k, v in rows: y.append(v if k == 't' else a+.018+(t-a-.018)*v if k == 'f' and v <= 1 else t+.006 if k == 'f' else a+v if k == 'a' else -.285+(a-.046+.285)*v)
        y = np.array(y); y[5] = max(y[5], t+.012); zz = np.full(len(y), z); u = (z-e0)/(e1-e0); zz = zz+(ZF(y)-e1)*smooth(.80, 1, u) if not rear else zz+(ZR0(y)-e0)*smooth(.16, 0, u)+(ZR1(y)-e1)*smooth(.70, 1, u)
        x = xs(z, y, a, t); x[0], x[1] = .768, .752; x[2] = x[3]+.013; f = smooth(e0, e0+.008, z)*smooth(e1, e1-.008, z) if True else 1; x = x+(np.maximum(x, .7560)-x)*(1-f); NT.append(np.stack([x, y, zz], 1))
    P = np.array(NT)[:, ::-1]; n, m = len(Z)-1, len(rows)-1; mat = np.full((n, m), 'B'); up = 'T' if not rear else 'P'; lea = 'B' if not rear else 'H'
    for i in range(n):
        z = (Z[i]+Z[i+1])/2; thin_ = Z[i+1]-Z[i] < .005; fz = z0 < z < z1; az = z0-.045 < z < z1+.035
        for j in range(m):
            r = m-1-j; mat[i, j] = ('h' if not rear else 'd') if fz and (r == 7 or 7 < r < 14 and thin_) or (abs(z-z0) < .003 or abs(z-z1) < .003) and 7 <= r < 14 else 'D' if fz and 8 <= r < 14 else lea if az and 14 <= r < 19 else 'a' if az and 19 <= r < 21 else ('h' if not rear else 'd') if z0 < z < z0+.27 and r in (22, 23) else up
    st = np.stack([P[..., 2], P[..., 1]], -1); LK = {k: (D+'.'+a, b) for k, (a, b) in LOOKS.items()}; n0 = len(c.L); sewn(c, P, mat, LK, st); T = Lay(c, n0); T.k = 1
    if c.m < 0: T.T = Tree(np.concatenate([l['p'] for l in c.L[n0:]])*[-1, 1, 1]) if np.concatenate([l['p'] for l in c.L[n0:]])[..., 0].mean() < 0 else T.T
    return D, T, arm, top, z0, z1
def pocket(c, D, T, arm, rear):
    """Under the arm rest: holed loudspeaker in front, a smooth ramp falling to the back, the dark pocket behind it with its lip."""
    U = lambda z: float(arm(z))-.054; Fz = .5 if rear else 0; P, N = T([(.2, -.120, .45 if rear else -.42), (.2, -.120, .451 if rear else -.419)], (1, 0, 0), 0); f = Fr.look(P[0], (-1, 0, 0), (0, 1, 0)); k = 1 if f.x[2] > 0 else -1; z0 = .45 if rear else -.42
    def out(Q, r, lift=0): o = np.array([((z-z0)*k, y+.120) for z, y in Q]); o = o if Polygon(o).exterior.is_ccw else o[::-1]; return poly(o, r, 3)
    if rear: spk = [(.262, -.030), (.256, -.150), (.330, -.212), (.478, -.200), (.318, -.030)]; ramp = [(.326, U(.33)), (.372, U(.372)), (.585, -.188), (.540, -.212), (.486, -.206)]; hole = [(.374, U(.374)-.003), (.45, U(.45)-.003), (.55, U(.55)-.002), (.74, U(.74)-.002), (.715, -.182), (.590, -.196)]; lip = [(.545, -.216), (.592, -.186), (.700, -.178), (.758, -.152), (.752, -.178), (.700, -.205)]
    else: spk = [(-.712, -.075), (-.722, -.165), (-.640, -.212), (-.440, -.203), (-.606, -.075)]; ramp = [(-.596, -.072), (-.540, U(-.54)-.006), (-.330, -.188), (-.375, -.212), (-.430, -.207)]; hole = [(-.538, U(-.538)-.010), (-.42, U(-.42)-.003), (-.30, U(-.30)-.002), (-.05, U(-.05)-.002), (-.075, -.182), (-.325, -.196)]; lip = [(-.370, -.216), (-.322, -.186), (-.090, -.178), (-.030, -.156), (-.036, -.180), (-.090, -.205)]
    o = out(spk, .016); c.add(D+'.Detail', skirt(o, .0060, .0050), fr=f.at(0, 0, .0090), sw='dark', crease=50); speaker(c, D, f.at(0, 0, .0124), o)
    c.add(D+'.Detail', plate(out(hole, .010), .004, .0004), fr=f.at(0, 0, .0052), sw='black')
    for q, h, r in ((ramp, .0240, .012), (lip, .0220, .006)):
        g = plate(out(q, r), h+.004, .0080, seg=3); V = g[0]; u = c.sheet.uv['plain']; w = V[:, :2]-V[:, :2].min(0); w = w/max(w.max(), 1e-6); c.add(D+'.Detail', (V, g[1], np.stack([u[0]+w[:, 0]*(u[2]-u[0]), u[1]+w[:, 1]*(u[3]-u[1])], 1)), fr=f.at(0, 0, h), crease=60)
def seams(c, D, T, L):
    for y, name, w in L: P, N = T([(.2, a, b) for a, b in zip(y[1], y[0])], (1, 0, 0), .02); ribbon(c, D+'.Detail', P, N, name, w, .0037, .03) if len(P) > 1 else None
def handle(c, D, T, z, y, L, H, front):
    """The spindle panel: satin frame, dark hollow, the silver lever that swings out of it. front = its broad end towards the front of the car."""
    P, N = T([(.2, y, z), (.2, y, z+.001)], (1, 0, 0), 0); f = Fr.look(P[0]+A(-.0085, 0, 0), (-1, .02, 0), (0, 1, 0)); k = 1 if f.x[2] > 0 else -1                                                        # local x runs to the back of the car (k = 1)
    o = A((-.50, -.36), (-.46, -.50), (.10, -.42), (.36, -.12), (.50, .26), (.46, .40), (.30, .47), (-.10, .50), (-.44, .42), (-.50, .30))*[L*k, H]; o = o if k > 0 else o[::-1]; o = poly(o, [.008, .010, .06, .05, .010, .010, .05, .2, .014, .02], 4)
    add = lambda kind, g, **q: c.add(D+'.'+kind, g, fr=f, **q); add('Detail', loft([ring3(inset(o, -.0052), -.018), ring3(inset(o, -.0046), .0030), ring3(inset(o, -.0030), .0052), ring3(inset(o, -.0008), .0050), ring3(o, .0030)]), sw='satin', crease=60)
    add('Detail', plate(o, .002, 0), sw='dark') if False else add('Detail', shift(disc(o, 0), 0, 0, .0036), sw='black')
    t = np.linspace(-1, 1, 10); w = L*(.235 if front else .36); x = L*(.225 if front else .02)+t*w; yc = H*(.06+.10*t); hh = np.interp(t, [-1, -.5, .2, .8, 1], [.0110, .0150, .0230, .0300, .0240])*H/.090; zz = .0060+.0165*np.clip(1-((t+.15)/1.05)**2, 0, 1)**.6; U = A((-.5, -.0050), (-.46, .0002), (-.25, .0040), (0, .0052), (.25, .0040), (.46, .0002), (.5, -.0050))
    g = facing(grid(np.array([np.stack([np.full(7, a*k), b+U[:, 0]*h, q+U[:, 1]], 1) for a, b, q, h in zip(x, yc, zz, hh)])), (0, 0, 1)); add('Detail', g, sw='satin', crease=60); return f, k
def door(c, car, s):
    c.m = s; D, T, arm, top, z0, z1 = card(c, s, False); add = c.add; lin = lambda a, b, n=14: np.linspace(a, b, n)
    z = lin(-.50, .112, 22); t = np.array([float(top(q)) for q in z]); a = np.array([float(arm(q)) for q in z]); seams(c, D, T, [((z, t+.0140), 'seam1', .0052), ((lin(-.56, .150), np.full(14, .2440)), 'seam1', .0052), ((lin(-.545, .125, 20), np.array([float(arm(q)) for q in lin(-.545, .125, 20)])-.0125), 'seam', .0080)])
    f, k = handle(c, D, T, -.4000, .1360, .330, .098, True)
    picture(c, 'seatsw', f.at(-k*.098, -.002, .0078), .0860, .0384, .006, .003, .0008, part=D+'.Detail') if s < 0 or True else None
    q = f.at(-k*.086, -.0080, .0066); add(D+'.Detail', plate(poly([(-.026, -.0042), (.022, -.0042), (.024, .0042), (-.026, .0042)], .003, 2), .006, .0016), fr=q.at(0, -.004, .0060), sw='key'); add(D+'.Detail', plate(rect(.0085, .0270, .004, 3), .006, .0016), fr=q.at(-k*.026, .011, .0060).turn('z', k*14), sw='key'); add(D+'.Detail', plate(rect(.0080, .0120, .003, 3), .006, .0014), fr=q.at(-k*.030, .030, .0060).turn('z', k*14), sw='key')
    # window switches on the front end of the arm rest; loudspeaker, pocket, red lamp
    zz = -.445 if s < 0 else -.465; y = float(arm(zz)); P, N = T([(.682, y+.05, zz-.045), (.682, y+.05, zz+.045)], (0, -1, 0), 0); d = unit(P[1]-P[0]); up = unit(A(-.25, 1, 0)-d*(A(-.25, 1, 0)@d)); f = Fr.look((P[0]+P[1])/2+A(-.0060, 0, 0), up, -d); o = (.0400, .1160) if s < 0 else (.0300, .0420)
    lay(c, D+'.Detail', rect(o[0]+.006, o[1]+.006, .007, 3), f, .0060, .012, .0020, sw='dark'); u = c.sheet.uv['win4' if s < 0 else 'win1']; W, H = o; g = plate(rect(W, H, .005, 3), .004, .0010); V = g[0]; k2 = 1; uv = np.stack([u[0]+(V[:, 1]/H+.5)*(u[2]-u[0]), u[3]-(V[:, 0]/W+.5)*(u[3]-u[1])], 1); add(D+'.Detail', (V, g[1], uv), fr=f.at(0, 0, .0098))
    if s < 0:
        for zc in (-.0265, .0040):
            for xc in (-.0088, .0088): add(D+'.Detail', plate(rect(.0140, .0135, .002, 2), .005, .0014), fr=f.at(xc, zc-.0040, .0140), sw='key')
    pocket(c, D, T, arm, False)
    P, N = T([(.2, -.385, -.080), (.2, -.385, -.079)], (1, 0, 0), 0); f = Fr.look(P[0], N[0], (0, 1, 0)); lay(c, D+'.Detail', rect(.070, .030, .005, 2), f, .0042, .006, .0012, sw='dark'); lay(c, D+'.Detail', rect(.062, .022, .003, 2), f, .0084, .005, .0014, sw='red')
    # the triangle in the mirror's corner with its small grille
    tri = [np.array(p) for p in ((.7440, .2760, -.735), (.7480, .2760, -.590), (.7060, .3700, -.590))]; m = sum(tri)/3; nn = np.cross(tri[1]-tri[0], tri[2]-tri[0]); nn = nn if nn[0] < 0 else -nn; f = Fr.look(m, nn, (0, 1, 0)); o = f.inv(np.array(tri))[:, :2]; o = o if Polygon(o).exterior.is_ccw else o[::-1]
    lay(c, D+'.Leather', poly(inset(o, -.012), .012, 3), f, .0060, .016, .0040, SOFT); o2 = poly(inset(o, .010), .010, 3); add(D+'.Detail', rim(o2, .0030, .0024), fr=f.at(0, 0, .0070), sw='satin', crease=50); speaker(c, D, f.at(0, 0, .0092), o2); c.m = 1
def reardoor(c, car, s):
    c.m = s; D, T, arm, top, z0, z1 = card(c, s, True); add = c.add; z = np.linspace(.325, .950, 20); t = np.array([float(top(q)) for q in z]); w = np.linspace(.285, .965, 20); seams(c, D, T, [((z, t+.0140), 'seam1', .0052), ((w, np.array([float(arm(q)) for q in w])-.0125), 'seam', .0080)])
    f, k = handle(c, D, T, .3650, .1530, .185, .080, False); P, N = T([(.2, .135, .790), (.2, .135, .791)], (1, 0, 0), 0)
    P, N = T([(.682, .06, .330), (.682, .06, .372)], (0, -1, 0), 0); d = unit(P[1]-P[0]); up = unit(A(-.25, 1, 0)-d*(A(-.25, 1, 0)@d)); f = Fr.look((P[0]+P[1])/2+A(-.0060, 0, 0), up, -d); lay(c, D+'.Detail', rect(.034, .044, .006, 3), f, .0060, .012, .0020, sw='dark'); u = c.sheet.uv['win1']; g = plate(rect(.028, .038, .005, 3), .004, .0010); V = g[0]; add(D+'.Detail', (V, g[1], np.stack([u[0]+(V[:, 1]/.038+.5)*(u[2]-u[0]), u[3]-(V[:, 0]/.028+.5)*(u[3]-u[1])], 1)), fr=f.at(0, 0, .0098))
    pocket(c, D, T, arm, True)
    P, N = T([(.2, -.385, .740), (.2, -.385, .741)], (1, 0, 0), 0); f = Fr.look(P[0], N[0], (0, 1, 0)); lay(c, D+'.Detail', rect(.056, .028, .005, 2), f, .0042, .006, .0012, sw='dark'); lay(c, D+'.Detail', rect(.048, .020, .003, 2), f, .0084, .005, .0014, sw='red'); c.m = 1

# ---------------------------------------------------------------- 10. the shell: lining, pillars, belts, shelf, visors, mirror
RZ = A(-.340, -.30, -.20, 0, .20, .30, .50, .80, 1.0, 1.10, 1.185); RY = A(.632, .647, .670, .699, .712, .714, .709, .680, .643, .618, .592)
def shell(c, car):
    add = c.add; xs = (0, .20, .40, .485, .540, .575, .592); dy = (0, -.005, -.018, -.031, -.050, -.074, -.100); G = np.array([[[x, y-.0200+d, z] for x, d in zip([-v for v in xs[:0:-1]]+list(xs), list(dy[:0:-1])+list(dy))] for z, y in zip(RZ, RY)])
    g = facing(grid(G), (0, -1, 0)); add('Suede', g, tone(g[0], ROOF, .10, .2, 3), crease=60); roof = Lay(c, len(c.L)-1)
    o = rect(.840, .590, .05, 4); f = Fr.look((0, .6860, .285), (0, -1, 0), (0, 0, -1)); g = plate(o, .010, .004, xs=(-.2, 0, .2), ys=(-.2, 0, .2), bend=lambda x, y: .018*(x/.40)**2+.012*(y/.28)**2); add('Suede', g, (24, 24, 26), f.at(0, 0, .0045))      # the drawn blind of the glass roof
    for s in (-1, 1):
        strip = lambda rows, col=SOFT, part='Suede', out=(-s, 0, 0): add(part, facing(grid(np.array([[[s*x, y, z] for x, z in r] for y, r in rows])), out), col, crease=50)
        strip([(y, r) for y, r in ((.262, ((.690, -.955), (.704, -.930), (.725, -.890), (.745, -.830))), (.300, ((.672, -.890), (.690, -.862), (.712, -.822), (.732, -.770))), (.400, ((.632, -.700), (.648, -.676), (.668, -.638), (.686, -.585))), (.500, ((.596, -.530), (.612, -.508), (.630, -.470), (.645, -.425))), (.560, ((.560, -.398), (.577, -.376), (.594, -.346), (.606, -.310))), (.592, ((.552, -.345), (.566, -.325), (.578, -.300), (.586, -.265))))], ROOF, out=(-s, 0, .6))
        strip([(y, ((x+.030, z0), (x+.002, z0+.006), (x-.006, z0+.020), (x-.006, z1-.020), (x+.002, z1-.006), (x+.030, z1))) for y, x, z0, z1 in ((-.470, .742, .120, .205), (-.10, .742, .125, .212), (.10, .738, .140, .232), (.262, .722, .180, .285), (.300, .708, .205, .318), (.42, .662, .222, .336), (.52, .620, .228, .342), (.578, .588, .230, .345))], ROOF)
        # behind the rear door: the broad pillar with the shoulder belt, side of the shelf, cover beside the bench
        strip([(y, ((xa+.012, za-.004), (xa, za+.012), (xm, (za+zb)/2), (xb, zb))) for y, xa, za, xm, xb, zb in ((.262, .720, 1.190, .660, .562, 1.620), (.360, .690, 1.110, .640, .556, 1.535), (.440, .654, 1.000, .612, .528, 1.380), (.520, .600, .875, .564, .470, 1.228), (.570, .564, .790, .548, .490, 1.120))], ROOF, out=(-s, 0, -.1))
        rw = np.array([(-.500, .845), (-.30, .862), (-.20, .885), (-.10, .960), (0, 1.030), (.20, 1.160), (.268, 1.182)]); strip([(y, ((float(np.interp(y, [-.5, 0, .20, .268], [.826, .845, .815, .778])), z+(.040 if y < -.25 else .062)), (.735, z-.012), (.715, z+.012), (.660, z+.045), (.540, z+.050))) for y, z in rw], SOFT, 'Hard', (-s, 0, -.6))
        # belts: red, from the pillar down to the seat
        f = Fr.look((s*.6480, .4350, .280), (-s, -.35, 0)); lay(c, 'Hard', rect(.044, .110, .010, 3), f, .0100, .012, .0030, LOW); add('Hard', rbox(.060, .024, .018, .006), (18, 18, 20), f.at(0, .012, .019))
        P = [(s*.6260, .4450, .280), (s*.6350, .36, .284), (s*.6600, .22, .270), (s*.6700, .05, .240), (s*.6800, -.15, .215), (s*.6850, -.36, .200)]; belt(c, P, .046, BELT, nrm=(-s, 0, 0)); add('Hard', rbox(.054, .020, .022, .004), (18, 18, 20), Fr.look((s*.6660, .125, .255), (-s, 0, 0))); add('Detail', plate(rect(.024, .038, .004, 2), .003, .0008), fr=Fr.look((s*.6580, .092, .250), (-s, 0, 0)), sw='satin')
        f = Fr.look((s*.500, .3080, 1.255), (-s*.2, 1, -.35), (0, 0, -1)); add('Hard', rbox(.074, .034, .018, .006), (18, 18, 20), f.at(0, 0, .006)); belt(c, [(s*.500, .3150, 1.240), (s*.492, .296, 1.155), (s*.488, .182, 1.040), (s*.490, .020, .950), (s*.492, -.110, .884), (s*.492, -.160, .880)], .046, BELT, nrm=(0, .45, -.9))
        for z, x in ((-.060, .592), (.640, .590)): yy = float(np.interp(z, RZ, RY))-.098; e_ = np.array([(s*(x-.006), yy, z-.100), (s*(x-.022), yy-.004, z-.086), (s*(x-.032), yy-.007, z-.060), (s*(x-.032), yy-.007, z+.060), (s*(x-.022), yy-.004, z+.086), (s*(x-.006), yy, z+.100)]); add('Hard', sweep(spline(e_, 11), circle(1, 8)*[.0080, .0110], (0, 1, 0)), LOW, None, 60)
        P, N = roof([(s*.300, .5, -.250), (s*.300, .5, -.249)], (0, 1, 0), 0); visor(c, Fr(P[0]+A(0, -.0200, 0), (1, 0, 0), (0, -.30, -.95)), .360, .150, ROOF, t=.016)
    P, N = roof([(0, .5, -.235), (0, .5, -.234)], (0, 1, 0), 0); f = Fr.look(P[0], (0, -1, .22), (0, 0, -1)); add('Hard', plate(rect(.200, .150, .024, 4), .022, .006), SOFT, f.at(0, 0, .010)); picture(c, 'over', f.at(0, 0, .0140), .176, .1056, .012, .004, .001)
    mirror_in(c, Fr.look((0, .5150, -.4150), (-.36, -.14, 1)), w=.240, h=.064, stem=(0, .556, -.426), part='Detail'); add('Hard', rbox(.090, .046, .040, .012), LOW, Fr.look((0, .5600, -.4280), (0, -.55, 1)))
    P, N = roof([(0, .5, .720), (0, .5, .721)], (0, 1, 0), 0); f = Fr.look(P[0], (0, -1, -.1), (0, 0, -1)); add('Hard', plate(rect(.130, .070, .014, 3), .012, .004), SOFT, f.at(0, 0, .009)); lay(c, 'Detail', rect(.080, .040, .008, 3), f, .0130, .004, .0010, sw='lamp')
    # parcel shelf with two grilles; under it the back of the bench closes the car
    g = facing(grid(np.array([[[x*w, y, z-.17*x*x*smooth(1.35, 1.72, z)] for x in (-1, -.75, -.5, 0, .5, .75, 1)] for y, z, w in ((.235, 1.120, .540), (.268, 1.150, .590), (.284, 1.200, .650), (.292, 1.400, .615), (.300, 1.560, .580), (.314, 1.700, .555), (.338, 1.722, .548))])), (0, 1, -.1)); add('Suede', g, tone(g[0], (30, 30, 32), .12, .15, 4), crease=50); q = Lay(c, len(c.L)-1)
    for s in (-1, 1): P, N = q([(s*.330, .5, 1.480), (s*.330, .5, 1.481)], (0, -1, 0), 0); f = Fr.look(P[0], N[0], (0, 0, -1)); lay(c, 'Hard', rect(.230, .130, .035, 4), f, .0044, .008, .0030, LOW); lay(c, 'Detail', rect(.205, .105, .028, 4), f, .0084, .004, .0010, pic='mesh')
    for g in [car.P[k] for k in ('SeeThrough_Window_Front', 'SeeThrough_Window_Rear')]: c.glass_band(g, width=.012, step=.09, off=.006)
def line_black(c, car, side=1):
    """What the four seats see of the body's own black backs (roof edge, window frames) gets our trim 4.5 mm in front of it, same shape: grey cloth on the roof rails, dull black on the frames."""
    from scipy.spatial import cKDTree
    ks = [k for k in car.P if ('JambCover' in k or k.startswith('Body_Paint')) and not k.startswith('src/')]; cowl = lambda m: (m[:, 2] < -.6) & (m[:, 1] < .36) & (np.abs(m[:, 0]) < .74); own = np.concatenate([l['p'] for l in c.L]); body = [car.P[k] for k in ks]; ed = np.cumsum([len(own)]+[len(b) for b in body]); al = np.concatenate([own]+body); oth = car.tris(lambda k: ('Paint' in k or 'Window' in k) and not k.startswith('src/')); T = Tree(np.concatenate([al, oth])); e0 = c.eye_()
    I = np.arange(len(own), len(al)); q = al[I]; n = unit(np.cross(q[:, 1]-q[:, 0], q[:, 2]-q[:, 0])); see = np.zeros(len(I), bool); m = q.mean(1); ok = (m[:, 1] > .24) & (m[:, 2] > -1.0) & (m[:, 2] < 1.20) & ((np.abs(m[:, 0]) > .50) | (m[:, 2] < -.6) & (m[:, 1] < .36)) & ((m[:, 2] < -.6) & (m[:, 1] < .36) | (np.abs(m[:, 0]) > .60) | (m[:, 2] < 1.0) & (m[:, 2] > -.35))
    pt = np.concatenate([np.full(len(b), 'Paint' in k) for k, b in zip(ks, body)]); ok = np.where(pt, cowl(m) & (m[:, 2] > -1.2) & (m[:, 1] > .2), ok | cowl(m) & (m[:, 2] > -1.2) & (m[:, 1] > .24))
    for e in (e0, e0*A(-1, 1, 1), e0+A(.35, .06, .30), A(.36, .40, .86), A(-.36, .40, .86)):
        for w in ((1/3, 1/3, 1/3), (.8, .1, .1), (.1, .8, .1), (.1, .1, .8), (.48, .48, .04), (.04, .48, .48), (.48, .04, .48)):
            p = np.einsum('j,njc->nc', w, q); d = p-e; L = np.linalg.norm(d, axis=1); d = d/L[:, None]; j = np.where(ok & ~see & ((n*d).sum(1) < -.02))[0]
            if len(j): t, h = T.hit(np.repeat(e[None], len(j), 0), d[j], 9); see[j[t > L[j]-.003]] = True
    tot = 0
    for i, k in enumerate(ks):
        j = np.where(see & (I >= ed[i]) & (I < ed[i+1]))[0]
        if not len(j): continue
        p = q[j]; V = p.reshape(-1, 3); fn = np.repeat(n[j]*np.linalg.norm(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]), axis=1)[:, None], 3, 0); tr = cKDTree(V); vn = unit(np.array([fn[x].sum(0) for x in tr.query_ball_point(V, 2e-4)])); vn = np.where(((vn*np.repeat(n[j], 3, 0)).sum(1) > .3)[:, None], vn, np.repeat(n[j], 3, 0)); P = (V+vn*.0045).reshape(-1, 3, 3); D = k.split('__')[0] if '__' in k else ''; tot += len(P)
        part = {'': 'Suede', 'DR': 'Door_R.Leather', 'DL': 'Door_L.Leather', 'DR2': 'Door_R2.Detail', 'DL2': 'Door_L2.Detail'}[D]; c.raw(part, P, np.array(ROOF) if not D else LOW, 50, 'lining'); cw = cowl(P.mean(1)) if not D else np.zeros(len(P), bool); c.L[-1]['c'][cw] = (12, 12, 13)
        if D.endswith('2'): c.L[-1]['uv'][:] = c.sheet.sw('dark'); c.L[-1]['c'][:] = 255
    print('  trim over the black backs: %d triangles' % tot)
def views():
    I = ['Door_', 'DL_', 'DR_']; W = ['Wheel', 'Pad', 'Stalk']
    return dict(dash=dict(eye=[-.02, .50, .42], at=[-.02, .00, -.55], fov=56), eye=dict(eye=[CX+.015, .395, .060], at=[CX+.100, .165, -.50], fov=46), wide=dict(eye=[CX, .440, .080], at=[CX+.10, .13, -.60], fov=74), dials=dict(eye=[CX, .300, -.330], at=[CX, .170, -.62], fov=52), stack=dict(eye=[-.02, .30, .06], at=[.0, .05, -.50], fov=48), wheel=dict(eye=[CX, .330, -.02], at=[CX, .150, -.42], fov=44), console=dict(eye=[-.02, .27, -.06], at=[0, -.18, -.165], fov=56), pass_=dict(eye=[.02, .36, .12], at=[.42, .08, -.60], fov=60),
        sideR=dict(eye=[1.05, .52, .25], at=[-.10, -.02, -.40], fov=62, hide=['Door_R.', 'DR__']), seatL=dict(eye=[-1.65, .42, -.45], at=[-.25, -.04, .12], fov=48, hide=['Door_L.', 'DL__']), seatR=dict(eye=[1.45, .55, -.65], at=[.30, -.02, .10], fov=50, hide=['Door_R.', 'DR__']), between=dict(eye=[.0, .50, .75], at=[0, .06, -.60], fov=76), rear=dict(eye=[0, .50, .0], at=[0, -.02, 1.0], fov=78), backR=dict(eye=[-.30, .34, .60], at=[.72, -.10, .50], fov=64), rearL=dict(eye=[-.86, .50, .52], at=[.06, -.10, .92], fov=66, hide=['Door_L2.', 'DL2__']),
        doorL=dict(eye=[.12, .26, -.16], at=[-.72, -.05, -.20], fov=66), doorR=dict(eye=[-.12, .26, -.16], at=[.72, -.05, -.20], fov=66), doorR2=dict(eye=[-.25, .20, .62], at=[.72, -.10, .56], fov=50, hide=['Leather', 'Suede', 'Hard', 'Carpet', 'src']), feet=dict(eye=[CX, .02, -.20], at=[CX+.03, -.36, -.76], fov=64, hide=W), roof=dict(eye=[0, .20, .50], at=[0, .64, -.30], fov=74), outL=dict(eye=[-2.7, .75, .1], at=[0, .12, .1], fov=40), outR=dict(eye=[2.2, .9, 2.6], at=[0, .2, .5], fov=38), outF=dict(eye=[-1.4, 1.1, -2.6], at=[0, .1, 0], fov=38))
