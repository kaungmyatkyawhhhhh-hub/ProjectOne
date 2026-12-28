"""The seats of the lexis_lx570: broad and flat, holed red leather in the middle between two long seams, smooth sides with light double thread, black backs with a pocket and a screen; the bench behind; the two folded seats in the boot."""
from lexis_lx570_base import *
def fine(c, P, mat, fr, most=.050):
    """quilt() with columns narrow enough for the holed leather's picture (its tile is 60 mm)."""
    new = []
    for i in range(P.shape[1]-1):
        new.append(float(i)); w = np.linalg.norm(P[..., i+1, :]-P[..., i, :], axis=-1).max()
        if (mat[:, i] == 'P').any() and w > most: new += [i+t for t in np.linspace(0, 1, int(np.ceil(w/most))+1)[1:-1]]
    new = np.array(new+[P.shape[1]-1.]); lo = np.minimum(new.astype(int), P.shape[1]-2); t = (new-lo)[None, :, None]; Q = P[:, lo]*(1-t)+P[:, lo+1]*t; n0 = len(c.L); E.quilt(c, Q, mat[:, lo[:-1]], LOOKS, fr, 62, Q[..., :2]); return Lay(c, n0, len(c.L))
def crease_(c, s, P, way, r=.0009, col=(92, 27, 20)):
    """The dark fold of a seam between two panels."""
    Q, N = s(P, way, .05)
    if len(Q) > 1: c.add('Leather', tube(Q+N*.0001, r, 3, way, caps=False), col, None, 80)
def frontseat(c, s):
    add = c.add; b = A(s*SX, -.105, .115); RK = 18; k = Fr(b+A(0, -.05, -.005), (-1, 0, 0), (0, np.cos(rad(RK)), np.sin(rad(RK)))).at(0, 0, -.085); BZ = lambda y: np.interp(y, [0, .3, .55, .625], [-.050, -.052, -.040, -.028])
    W = curve([0, .06, .16, .28, .38, .46, .52, .565, .598, .620, .628], [.214, .224, .238, .243, .238, .226, .214, .204, .190, .166, .145]); HB = curve([0, .08, .2, .3, .42, .50, .60, .628], [.016, .034, .042, .040, .026, .010, .003, 0]); ZC = curve([0, .08, .2, .35, .5, .575, .605, .621, .628], [.064, .078, .086, .080, .078, .076, .064, .040, .010]); BS = curve([0, .15, .40, .47, .56, .628], [.100, .100, .118, .134, .142, .118]); BC = curve([0, .2, .42, .55, .628], [.040, .046, .044, .034, .018])
    ys = A(0, .030, .075, .120, .165, .210, .255, .300, .345, .390, .4300, .4322, .470, .510, .545, .575, .598, .614, .623, .628); rows = []
    for y in ys: w, z = float(W(y)), float(ZC(y)); rows.append(E.halves(float(BS(y)), w-float(BC(y)), w, z, float(HB(y)), [(w-.002, z*.18-.012), (w-.018, float(BZ(y)))]))
    e0, e1 = rows[0], rows[-1]; rows = [(e0[0]*.96, 0*e0[1]+.010)]+rows+[(e1[0]*.86, 0*e1[1]-.012)]; yy = np.r_[-.003, ys, .6285]; P = E.full(rows, yy, np.minimum(BZ(yy)-.006, [r[1].min()-.003 for r in rows])); n = len(yy)-1; h2 = P.shape[1]//2; mat = np.full((n, P.shape[1]-1), 'R')
    for i in range(n):
        y = (yy[i]+yy[i+1])/2; sm = .4299 < y < .4323; row = (['k' if sm else 'P' if .0 < y < .60 else 'R']*3+['P' if .0 < y < .60 else 'R']*2+['R']*7+['R', 'S']+['S']*9)[:h2]; mat[i] = row[::-1]+row
    L = fine(c, P, mat, k)
    for sd in (-1, 1): seam(c, L, [k([sd*(float(W(y))-float(BC(y))-.002), y, 0]) for y in (.040, .14, .24, .34, .42, .50, .56)], -k.z, 'seamrr', step=.04); seam(c, L, [k([sd*(float(W(y))-.050-.036*smooth(.10, .33, y)*smooth(.46, .38, y)*0-.030), y, 0]) for y in (.10, .20, .30, .38)], -k.z, 'seamr', step=.04) if False else None
    for sd in (-1, 1): crease_(c, L, [k([sd*float(BS(y)), y, 0]) for y in (.030, .10, .17, .24, .31, .38, .43)], -k.z); crease_(c, L, [k([sd*x, y, 0]) for x, y in ((.123, .431), (.150, .441), (.180, .458), (.204, .480))], -k.z); crease_(c, L, [k([sd*float(BS(y))*.86, y, 0]) for y in (.434, .48, .53, .575, .60)], -k.z, .0008)
    crease_(c, L, [k([x, .4311, 0]) for x in np.linspace(-.122, .122, 5)], -k.z)
    # the back seen from behind: a black shell with a pocket, red above
    q = Fr(k([0, .270, -.0560]), -k.x, k.y); o = poly([(-.205, -.200), (.205, -.200), (.222, .020), (.205, .150), (.120, .182), (-.120, .182), (-.205, .150), (-.222, .020)], [.03, .03, .1, .06, .08, .08, .06, .1], 3); lay(c, 'Leather', o, q, .0080, .020, .0060, LOW, seg=2); lay(c, 'Leather', poly([(-.180, -.185), (.180, -.185), (.186, -.030), (.150, -.012), (-.150, -.012), (-.186, -.030)], [.03, .03, .02, .03, .03, .02], 3), q, .0130, .008, .0030, SOFT, seg=1)
    # head rest
    h = k.at(0, .7480, .0180).turn('x', 5); G = []
    for v, w, d, dz in ((-.100, .78, .50, 0), (-.092, .92, .80, 0), (-.060, 1., 1., 0), (-.010, 1., 1.02, .002), (.045, .97, .96, .003), (.080, .90, .84, .002), (.098, .78, .60, 0), (.105, .60, .28, -.002)): o = rect(.282*w, .104*d, .036*d, 4); G.append(np.stack([o[:, 0], np.full(len(o), v), -o[:, 1]+dz+.010*np.cos(o[:, 0]/.13*1.2)], 1))
    g = loft(np.array(G), True, True); n0 = len(c.L); add('Leather', g, tone(h(g[0]), RED, .05, .08, 8), h, 60); L = Lay(c, n0, len(c.L))
    for x in (-.110, .110): seam(c, L, [h([x, v, 0]) for v in (-.080, -.03, .03, .078)], -h.z, 'seamr', step=.04)
    [add('Detail', tube([k([x, .600, .020]), h([x, -.085, 0])], .0060, 10, k.z, caps=False), sw='chrome') for x in (-.066, .066)]
    # the screen on its back: black glass in a satin edge, on a black arm
    f = Fr(h([0, -.020, -.0800]), -h.x, h.y); o = rect(.2860, .1860, .008, 3); add('Detail', loft([ring3(inset(o, .008), -.024), ring3(inset(o, .001), -.018), ring3(o, -.0120), ring3(o, -.0042)], cap0=True), fr=f, sw='dark', crease=50); add('Detail', loft([ring3(o, -.0042), ring3(o, -.0014), ring3(inset(o, .0014), 0), ring3(inset(o, .0034), 0)]), fr=f, sw='satin', crease=50); add('Detail', plate(inset(o, .0034), .004, .0010), fr=f.at(0, 0, .0004), sw='gloss'); add('Detail', plate(rect(.2480, .1400, .001, 1), .003, .0004), fr=f.at(0, .0090, .0041), sw='glass'); add('Hard', rbox(.200, .110, .034, .010), LOW, f.at(0, 0, -.036))
    # cushion
    f = Fr(b+A(0, -.075, .03), (1, 0, 0), (0, np.sin(rad(8)), -np.cos(rad(8)))); W = curve([0, .08, .22, .36, .45, .490, .512, .522], [.214, .226, .238, .242, .238, .224, .206, .192]); HB = curve([0, .06, .16, .30, .40, .47, .505, .522], [.010, .022, .028, .026, .018, .010, .003, .001]); ZC = curve([0, .10, .20, .34, .44, .485, .508, .519, .522], [.074, .068, .069, .074, .072, .062, .042, .016, -.060]); BC = curve([0, .2, .4, .522], [.034, .042, .040, .028]); BS = curve([0, .3, .44, .522], [.104, .122, .132, .130])
    ys = A(0, .040, .085, .130, .175, .215, .255, .300, .345, .385, .425, .460, .485, .503, .514, .519, .522); rows = [E.halves(float(BS(y)), float(W(y)-BC(y)), float(W(y)), float(ZC(y)), float(HB(y)), [(float(W(y))+.002, min(.018, float(ZC(y))-.02)), (float(W(y))-.020, -.080)]) for y in ys]; P = E.full(rows, ys, None); P[-1, :, 2] = np.minimum(P[-1, :, 2], -.060); n = len(ys)-1; h2 = (P.shape[1]-1)//2; mat = np.full((n, 2*h2), 'R')
    for i in range(n): row = (['P' if ys[i] < .50 else 'R']*5+['R']*7+['S']*9)[:h2]; mat[i] = row[::-1]+row
    L = fine(c, P, mat, f)
    for sd in (-1, 1): seam(c, L, [f([sd*(float(W(y))-float(BC(y))-.002), y, 0]) for y in (.060, .16, .26, .36, .44, .488)], -f.z, 'seamrr', step=.04)
    for sd in (-1, 1): crease_(c, L, [f([sd*float(BS(y)), y, 0]) for y in (.050, .13, .21, .29, .37, .44, .485)], -f.z); crease_(c, L, [f([sd*(.052+.016*y/.4), y, 0]) for y in (.030, .12, .21, .30, .39, .46, .490)], -f.z, .0008, (104, 31, 22))
    # under it
    rails(c, b, (-.18, .18), 8, .150, (20, 20, 22)); add('Hard', bar(.42, .44, .050, .010), LOW, Fr(A(b[0], b[1]-.156, b[2]-.215), (1, 0, 0), (0, np.sin(rad(8)), -np.cos(rad(8)))))
    sd = s; g = Fr.look(b+A(sd*.2360, -.1150, -.2000), (sd, 0, 0)); o = poly([(-.250, -.058), (.250, -.058), (.262, .020), (.10, .030), (-.245, -.004)], [.02, .02, .02, .06, .014], 3); add('Hard', plate(o if sd > 0 else (o*[-1, 1])[::-1], .016, .0050, seg=2), (26, 26, 28), g, 50); [add('Detail', rbox(w, .013, .010, .003), fr=g.at(-sd*x, -.012, .0050), sw='dark') for w, x in ((.070, .02), (.022, -.05))]
    q = b+A(-s*.2360, -.0250, -.0300); g = Fr(q, (0, .2, -1), (0, 1, 0)) if s < 0 else Fr(q, (0, -.2, 1), (0, 1, 0)); add('Hard', rbox(.0270, .0850, .0110, .0040), (16, 16, 18), g); add('Detail', key(.0100, .0190, .0030, .0008), fr=Fr(q+A(0, .0445, 0), (1, 0, 0), (0, 0, -1)), sw='red')
KB = Fr(A(0, -.150, 1.030), (-1, 0, 0), (0, np.cos(rad(17)), np.sin(rad(17)))).at(0, 0, -.080); KC = Fr(A(0, -.165, 1.045), (1, 0, 0), (0, np.sin(rad(6)), -np.cos(rad(6)))); BH = .510; JX, SM = .128, .490      # the joints between the three places; half the bench's holed middle's outer seam
def rearbench(c):
    add = c.add; hx = A(0, .060, .1200, .1255, .1280, .1305, .1360, .200, .250, .262, .2640, .266, .320, .375, .430, .4880, .4900, .4920, .530, .575, .610, .628, .636); ys = A(0, .030, .075, .120, .165, .210, .255, .300, .345, .3880, .3902, .430, .460, .485, .500, .510); wd = lambda y: np.interp(y, [0, .06, .14, .24, .51], [.560, .580, .610, .632, .634]); g1 = lambda x, m, w, d: -d*np.exp(-((x-m)/w)**2)
    def z(x, y): t = np.clip((x-.377)/.25, -1, 1); return .080+.008*np.sqrt(np.clip(1-t**4, 0, 1))*(x > JX)+.004*(1-(x/JX)**2)*(x < JX)+.024*smooth(.485, .565, x)*smooth(.645, .60, x)*smooth(0, .1, y)*smooth(.50, .40, y)+g1(x, JX, .0032, .010)+g1(x, .264, .0024, .004)*(y < .388)+g1(x, .490, .0024, .004)
    R = np.array([[np.minimum(hx*1., wd(y)), np.full(len(hx), y), z(hx, y)*(1 if y < .47 else 1-.14*((y-.47)/.04)**2)] for y in ys]).transpose(0, 2, 1); last = R[-1].copy(); r2, r3 = last.copy(), last.copy(); r2[:, 1] += .008; r2[:, 2] -= .034; r3[:, 1] += .004; r3[:, 2] = .004; R = np.concatenate([R, r2[None], r3[None]]); P = np.concatenate([R[:, ::-1], R[:, 1:]*[-1, 1, 1]], 1); m = len(hx)-1; mat = np.full((len(R)-1, 2*m), 'R')
    for i in range(len(R)-1):
        for j in range(m):
            x = (hx[j]+hx[j+1])/2; q = i < len(ys)-1; y = (ys[i]+ys[i+1])/2 if q else 1; l = 'k' if abs(x-JX) < .003 or q and .3879 < y < .3903 and .13 < x < .49 else 'P' if .137 < x < .488 and y < .47 else 'R'; mat[i, m-1-j] = l; mat[i, m+j] = l
    L = fine(c, P, mat, KB)
    for sd in (-1, 1): seam(c, L, [KB([sd*x, y, 0]) for x, y in ((.572, .09), (.578, .20), (.574, .32), (.548, .40), (.505, .440))], -KB.z, 'seamrr', step=.045)
    zc = lambda x, y: .078+.006*np.sqrt(np.clip(1-np.clip((x-.377)/.25, -1, 1)**4, 0, 1))*(x > JX)+g1(x, JX, .0032, .010)+g1(x, .264, .0024, .004)+g1(x, .490, .0024, .004)+.014*smooth(.50, .60, x)*smooth(.66, .63, x)*(1-y/.6); yc = A(0, .045, .090, .135, .180, .225, .270, .315, .360, .400, .435, .458, .470, .4745, .4760); dz = np.interp(yc, [0, .40, .435, .458, .470, .4745, .4760], [0, 0, -.004, -.018, -.045, -.112, -.200]); hx2 = np.r_[hx[:-3], .600, .630, .645]; wc = lambda y: np.interp(y, [0, .10, .22, .474], [.575, .590, .640, .645])
    R = np.array([[np.minimum(hx2, wc(y)), np.full(len(hx2), y), zc(hx2, y)+d] for y, d in zip(yc, dz)]).transpose(0, 2, 1); P = np.concatenate([R[:, ::-1]*[-1, 1, 1], R[:, 1:]], 1)[:, ::-1]; mat = np.full((len(yc)-1, 2*m), 'R')
    for i in range(len(yc)-1):
        for j in range(m): x = (hx2[j]+hx2[j+1])/2; l = 'S' if i > len(yc)-3 else 'R' if i > len(yc)-5 else 'k' if abs(x-JX) < .003 else 'P' if .137 < x < .488 and yc[i] < .43 else 'R'; mat[i, m-1-j] = l; mat[i, m+j] = l
    L = fine(c, P, mat, KC)
    for sd in (-1, 1): seam(c, L, [KC([sd*x, y, 0]) for x, y in ((.555, .10), (.572, .20), (.572, .34), (.556, .415))], -KC.z, 'seamrr', step=.045); seam(c, L, [KC([sd*x, .418, 0]) for x in (.170, .30, .43, .53)], -KC.z, 'seamr', step=.045); add('Hard', plate(poly([(-.200, -.150), (.160, -.150), (.200, -.010), (-.200, .020)] if sd > 0 else [(-.160, -.150), (.200, -.150), (.200, .020), (-.200, -.010)], .015, 2), .012, .003), LOW, Fr.look((sd*.634, -.180, .800), (sd, 0, 0))) if False else None
    for sd in (-1, 1):                                                                       # the outer flanks, seen when a rear door is open
        for F_, yy_, hw, top_ in ((KC, yc, wc, lambda y: float(zc(np.array([wc(y)]), y)[0]+np.interp(y, yc, dz))), (KB, ys, wd, lambda y: float(z(np.array([wd(y)]), y)[0]*(1 if y < .47 else 1-.14*((y-.47)/.04)**2)))): G = np.array([[F_([sd*(1 if F_ is KC else 1)*(float(hw(y))-i), y, t]) for i, t in ((-.0006, top_(y)-.0045), (.001, min(.030, top_(y)-.008)), (.012, -.080 if F_ is KC else min(-.010, top_(y)-.010)))] for y in yy_[::2] if y < .46]); add('Leather', facing(grid(G), (F_.x*sd)), RED2, crease=60)
    add('Hard', facing(grid(np.array([[[x, y, zz] for x in (-.56, -.2, .2, .56)] for y, zz in ((-.200, .615), (-.330, .640), (-.4700, .700))])), (0, 0, -1)), LOW)
    for x, w in ((-.375, .265), (0, .215), (.375, .265)):
        h = KB.at(-x, BH+.094, .030); G = []
        for v, a, d in ((-.086, .80, .55), (-.076, .94, .85), (-.030, 1, 1), (.030, 1, 1), (.060, .94, .86), (.079, .80, .55), (.085, .62, .28)): o = rect(w*a, .092*d, .034*d, 3); o = np.concatenate([np.array([p_, (p_+q_)/2]) if abs(q_-p_).max() > .05 else p_[None] for p_, q_ in zip(o, np.roll(o, -1, 0))]); G.append(np.stack([o[:, 0], np.full(len(o), v), -o[:, 1]], 1))
        n0 = len(c.L); add('Leather', loft(np.array(G), True, True), RED, h, 60); L = Lay(c, n0, len(c.L)); [seam(c, L, [h([sd*w*.36, v, 0]) for v in (-.068, 0, .062)], -h.z, 'seamr', step=.05) for sd in (-1, 1)]; [add('Detail', tube([KB([-x+a, BH-.02, .034]), h([a, -.076, -.002])], .0050, 8, KB.z, caps=False), sw='chrome') for a in (-.050, .050)]
    # carpet backs towards the boot, red edges round them
    q = Fr(KB([0, 0, -.004]), -KB.x, KB.y)
    for x0, x1 in ((-.632, -.132), (-.124, .124), (.132, .632)):
        cl = lambda x, y: float(np.clip(x, -wd(y)+.004, wd(y)-.004)); o = [(cl(x, y), y) for x, y in ((x0, .030), (x1, .030), (x1, .24), (x1, .500), (x0, .500), (x0, .24))]; add('Leather', plate(poly(o, .012, 2), .010, .0040), RED2, q); i = [(cl(x0, .1)+.050, .075), (cl(x1, .1)-.050, .075), (cl(x1, .4)-.050, .440), (cl(x0, .4)+.050, .440)] if abs(x0) > .13 or abs(x1) > .13 else [(x0+.004, .055), (x1-.004, .055), (x1-.004, .490), (x0+.004, .490)]; lay(c, 'Carpet', poly(i, .015, 2), q, .0044, .004, .0014, (30, 30, 33), seg=1)
    for x, tw in ((-.190, 10), (.118, -8), (.200, 12)): g = Fr.look(KC([x, .040, .0880]), KC.y*.75+KC.z*.75, KC.z).turn('z', tw); add('Hard', shift(rbox(.0280, .0180, .0560, .0045), 0, 0, -.0200), (17, 17, 19), g); add('Detail', key(.0190, .0110, .0030, .0010), fr=g.at(0, 0, .0105), sw='red')
def folded(c):
    """The two seats of the third row, folded up against the sides of the boot: a black board towards the middle, red leather behind it."""
    for s in (-1, 1):
        f = Fr.look((s*.4300, .010, 1.660), (-s, .06, 0)); o = poly([(-.215, -.290), (.215, -.290), (.225, .240), (.180, .290), (-.180, .290), (-.225, .240)], [.03, .03, .05, .04, .04, .05], 2); c.add('Leather', plate(o, .045, .010, seg=2, back=True), LOW, f, 55)
        for i in range(2): lay(c, 'Leather', rect(.150, .130, .015, 2, (i*2-1)*.088, .165), f, .0044, .008, .0022, SOFT, seg=1)
        lay(c, 'Leather', rect(.330, .230, .020, 2, 0, -.060), f, .0044, .008, .0026, SOFT, seg=1); g = rbox(.400, .560, .075, .028, 1); c.add('Leather', g, tone(f(g[0]), RED, .05, .09, 4), f.at(0, 0, -.084), 60)
        c.add('Hard', loft([ring3(rect(.300, .090, .02, 2), 0), ring3(rect(.200, .060, .02, 2), .070)], cap1=True), LOW, Fr.look((s*.500, -.4700, 1.660), (0, 1, 0), (-s, 0, 0)), 50); c.add('Hard', tube([f([-.15, -.24, -.12]), f([-.15, .33, -.10])], .012, 6, (1, 0, 0)), LOW) if False else None
