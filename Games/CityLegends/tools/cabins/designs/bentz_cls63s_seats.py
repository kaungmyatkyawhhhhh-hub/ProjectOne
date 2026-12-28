"""bentz_cls63s: two front chairs and two single rear seats in red leather with perforated middles, black sides and backs."""
from bentz_cls63s_console import *
PQS = dict(perf=A(.005, .006), weave=A(.005, .005), mesh=A(.0022, .0030), redl=A(.036, .036), blkl=A(.036, .036)); _tiled = E.tiled
def tiled(c, look, st):
    """Pictures that repeat start again inside every triangle."""
    if look not in PQS: return _tiled(c, look, st)
    q = PQS[look]; u, S = c.sheet.uv[look], A(*c.sheet.size_m[look]); st = st-np.floor(st.min(1)/q)[:, None]*q; return A(u[0], u[1])+np.clip(st/S, .002, .998)*A(u[2]-u[0], u[3]-u[1])
E.tiled = tiled
DRED = tuple(int(i*.72) for i in RED); THR = (200, 122, 132)
LOOKS = dict(R=('Leather', RED), B=('Leather', BLK), S=('Leather', SOFT), Q=('Detail', 'perf'), k=('Leather', DRED), t=('Leather', THR), n=('Leather', (15, 15, 16)))
def fine(P, mat, w0=.045):
    """The net with narrower columns where the perforated picture lies."""
    j = set(np.where(np.any(mat == 'Q', 0))[0].tolist()); new = []
    for i in range(P.shape[1]-1):
        w = np.abs(P[..., i+1, 0]-P[..., i, 0]).max(); new += [i+t for t in np.linspace(0, 1, int(np.ceil(w/w0))+1)[:-1]] if i in j and w > w0 else [float(i)]
    new = np.array(new+[P.shape[1]-1.]); lo = np.minimum(new.astype(int), P.shape[1]-2); t = (new-lo)[None, :, None]; return P[:, lo]*(1-t)+P[:, lo+1]*t, mat[:, lo[:-1]]
def seams(a, b, at, step=.052):
    """Rows from a to b, none higher than step, with a pinched pair of rows at every seam."""
    out = [a]
    for s in list(at)+[b]:
        lo = out[-1]; hi = s-(.0013 if s != b else 0); n = max(1, int(np.ceil((hi-lo)/step))); out += np.linspace(lo, hi, n+1)[1:].tolist()
        if s != b: out.append(s+.0013)
    return out
def slim(r): r[0][2] = r[0][3]-.0028; r[0][4] = r[0][3]+.013; return r
def pinch(y, at): return -.0075*sum(np.exp(-(np.abs(y-s)/.0065)**1.3) for s in at)
def letters(ys, half, lo, hi, at):
    n = len(ys)-1; M = np.full((n, 2*half), 'B')
    for i in range(n):
        y = (ys[i]+ys[i+1])/2; mid = lo < y < hi; seam = any(abs(y-s) < .0010 for s in at); q = 'k' if seam else 'Q' if mid else 'R'
        r = [q]*2+['k' if mid else q]+['R']*4+['t', 'R']+['n']+['B']*30; r = r[:half]; M[i] = r[::-1]+r
    return M
def backrest(c, k, kw, H, at, lift=0., back=True, bz=-.064):
    """k: frame at the hip, y up the back, z to the front; kw = its width against the front chair's; H = its height."""
    u = lambda y: np.asarray(y, float)/H*.628
    W = curve([0, .06, .16, .28, .38, .46, .52, .565, .598, .620, .628], [.212, .224, .243, .252, .246, .232, .218, .206, .190, .166, .148]); HB = curve([0, .08, .2, .3, .42, .52, .60, .628], [.020, .044, .058, .056, .036, .016, .004, 0]); ZC = curve([0, .08, .2, .35, .5, .575, .605, .621, .628], [.062, .078, .088, .080, .078, .074, .060, .036, .008]); BS = curve([0, .2, .42, .55, .628], [.122, .126, .132, .142, .120]); BC = curve([0, .2, .42, .55, .628], [.030, .040, .036, .026, .012]); BZ = lambda y: np.interp(y, [0, .3, .55, .625], [bz, bz-.004, bz+.014, bz+.030])
    ys = np.array(seams(0, H*.905, at)+[H*.925, H*.950, H*.970, H*.985, H*.994, H]); rows = []
    for y in ys: v = u(y); w, z = float(W(v))*kw, float(ZC(v)); r = slim(E.halves(float(BS(v))*kw, w-float(BC(v)), w, z, float(HB(v)), [(w-.002, z*.18-.012), (w-.022, float(BZ(v)))])); r[1][:3] += pinch(y, at); rows.append(r)
    e0, e1 = rows[0], rows[-1]; rows = [(e0[0]*.96, 0*e0[1]+.010)]+rows+[(e1[0]*.86, 0*e1[1]-.012)]; yy = np.r_[-.003, ys, H+.0005]; P = E.full(rows, yy, np.minimum(BZ(u(yy))-.006, [r[1].min()-.003 for r in rows])); half = (P.shape[1]-1)//2; mat = letters(yy, half, .0, H*.975, at); P, mat = fine(P, mat); E.quilt(c, P, mat, LOOKS, k, 62, P[..., :2]); return W, u
def cushion_(c, f, kw, L, at, w_end=.92):
    """f: frame at the hip, y towards the knees, z up."""
    u = lambda y: np.asarray(y, float)/L*.522
    W = curve([0, .08, .22, .36, .45, .490, .512, .522], [.212, .226, .240, .246, .246, .238, .222, .206]); HB = curve([0, .06, .16, .30, .40, .47, .505, .522], [.012, .026, .036, .034, .024, .010, .002, .0]); ZC = curve([0, .10, .20, .34, .44, .485, .508, .519, .522], [.074, .068, .068, .074, .076, .064, .042, .014, -.050]); BC = curve([0, .2, .4, .522], [.026, .034, .032, .022]); BS = curve([0, .3, .44, .522], [.124, .134, .142, .140])
    ys = np.array(seams(0, L*.84, at)+[L*.885, L*.93, L*.965, L*.982, L*.982+.0024, L*.995, L]); rows = []
    for y in ys: v = u(y); w, z = float(W(v))*kw, float(ZC(v)); r = slim(E.halves(float(BS(v))*kw, w-float(BC(v)), w, z, float(HB(v)), [(w+.002, min(.018, z-.02)), (w-.020, -.078)])); r[1][:3] += pinch(y, at); rows.append(r)
    P = E.full(rows, ys, None); P[-1, :, 2] = np.minimum(P[-1, :, 2], -.050); half = (P.shape[1]-1)//2; mat = letters(ys, half, -.01, L*.87, at); mat[-2:] = 'B'; mat[-3] = np.where(np.isin(mat[-3], ['R', 'k', 'Q']), 't', mat[-3]); P, mat = fine(P, mat); E.quilt(c, P, mat, LOOKS, f, 62, P[..., :2])
def headrest(c, h, W, H, T, posts, pad=True):
    """A red cushion with a black hard back, on chrome posts; h: middle, z to the front."""
    g = []
    for v, w, d, dz in ((-.50, .70, .40, 0), (-.47, .84, .74, 0), (-.40, .95, .95, 0), (-.20, 1., 1.05, .002), (.10, 1., 1.02, .004), (.32, .95, .92, .003), (.43, .85, .72, .001), (.485, .68, .42, -.002), (.50, .46, .16, -.004)): o = rect(W*w, T*d, T*.40*d, 4); g.append(np.stack([o[:, 0], np.full(len(o), v*H), -o[:, 1]+dz-.016*(np.abs(o[:, 0])/(W/2))**2.4], 1))
    n0 = len(c.L); g = loft(np.array(g), True, True); c.add('Leather', g, tone(h(g[0]), RED, .04, .08, 8), h, 60); K = Lay(c, n0)
    for s in (-1, 1):
        o = h(np.array([(s*W*.405, v*H, T*1.2) for v in np.linspace(-.40, .40, 9)])); q, n = K(o, -h.z, 0)
        if len(q) > 2: ribbon(c, 'Detail', q, n, 'seamr', .0080, .0037, .030)
    if pad: B = Fr(h([0, -.006, -T*.5-.010]), -h.x, h.y); c.add('Leather', plate(poly([(-W*.40, -H*.42), (W*.40, -H*.42), (W*.41, H*.30), (W*.33, H*.40), (-W*.33, H*.40), (-W*.41, H*.30)], [.02, .02, .03, .03, .03, .03], 3), .034, .0090, seg=2), (24, 24, 26), B, 60)
    for x, a in posts: c.add('Detail', tube([a, h([x, -H*.42, 0])], .0062, 10, h.z, caps=False), sw='chrome')
def frontseat(c, s):
    add = c.add; b = A(s*.370, -.235, .165); k = Fr(b+A(0, -.05, -.005), (-1, 0, 0), (0, np.cos(rad(21)), np.sin(rad(21)))).at(0, 0, -.085); backrest(c, k, 1.0, .640, (.150, .290, .430))
    # the hard black back: its big panel, the pocket with its lip, side joints
    q = Fr(k([0, .270, -.0720]), -k.x, k.y); lay(c, 'Leather', poly([(-.175, -.235), (.175, -.235), (.190, .080), (.150, .235), (-.150, .235), (-.190, .080)], [.03, .03, .06, .05, .05, .06], 3), q, .0050, .012, .0040, (32, 32, 34), seg=1); lay(c, 'Leather', poly([(-.168, -.225), (.168, -.225), (.182, .020), (.120, .012), (0, -.002), (-.120, .012), (-.182, .020)], [.03, .03, .012, .1, .2, .1, .012], 3), q, .0095, .006, .0022, BLK, seg=1)
    h = k.at(0, .756, .022).turn('x', 6); headrest(c, h, .275, .190, .100, [(x, k([x, .615, .016])) for x in (-.070, .070)]); [add('Hard', lathe([(.0066, .007), (.0130, .006), (.0145, -.006)], 14), LOW, Fr.look(k([x, .6400, .0160]), k.y, k.z)) for x in (-.070, .070)]
    f = Fr(b+A(0, -.075, .03), (1, 0, 0), (0, np.sin(rad(10)), -np.cos(rad(10)))); cushion_(c, f, 1.03, .530, (.110, .215, .320))
    rails(c, b, (-.18, .18), 10, .120, (20, 20, 22)); add('Hard', bar(.42, .44, .050, .010), LOW, Fr(A(b[0], b[1]-.156, b[2]-.215), (1, 0, 0), (0, np.sin(rad(10)), -np.cos(rad(10)))))
    for sd in (-1, 1):                                                                       # soft-edged covers over the runners
        g = Fr.look(b+A(sd*.2440, -.120, -.190), (sd, 0, 0)); o = poly([(-.255, -.085), (.250, -.085), (.285, .000), (.265, .030), (.120, .034), (-.060, .000), (-.265, -.020)], [.02, .02, .02, .02, .06, .10, .02], 3); add('Hard', plate(o if sd > 0 else (o*[-1, 1])[::-1], .018, .0060, seg=2), (30, 30, 32), g, 50)
        g2 = g.at(-sd*.02, 0, 0); o = poly([(-.180, -.066), (.180, -.066), (.215, .000), (.110, .010), (-.040, -.022), (-.190, -.040)], [.02, .02, .02, .05, .08, .02], 3); add('Hard', plate(o if sd > 0 else (o*[-1, 1])[::-1], .008, .0030, seg=1), (24, 24, 26), g2.at(0, 0, .0046), 50)
    q = b+A(-s*.2420, .0050, -.0200); g = Fr(q, (0, .2, -1), (0, 1, 0)) if s < 0 else Fr(q, (0, -.2, 1), (0, 1, 0)); add('Hard', rbox(.0270, .0750, .0130, .0045), (16, 16, 18), g); add('Detail', key(.0110, .0190, .0030, .0008), fr=Fr(q+A(0, .0395, 0), (1, 0, 0), (0, 0, -1)), sw='red')
RB = A(.366, -.205, 1.035)
def rearseats(c):
    add = c.add
    for s in (-1, 1):
        b = RB*[s, 1, 1]; k = Fr(b+A(0, -.05, -.005), (-1, 0, 0), (0, np.cos(rad(25)), np.sin(rad(25)))).at(0, 0, -.085); backrest(c, k, 1.06, .610, (.140, .255, .370)); f = Fr(b+A(0, -.075, .03), (1, 0, 0), (0, np.sin(rad(10)), -np.cos(rad(10)))); cushion_(c, f, 1.06, .500, (.120, .215, .310))
        h = k.at(0, .700, .020).turn('x', 4); headrest(c, h, .262, .165, .092, [(x, k([x, .590, .010])) for x in (-.055, .055)], pad=False)
        # buckles standing in the gap, red press key
        for x, tw in ((-s*.150, 8*s), (s*.150, -8*s)): g = Fr.look(k([-x, .060, .0950]), k.y*.55+k.z*.85, k.x).turn('z', tw); add('Hard', shift(rbox(.0300, .0190, .0600, .0045), 0, 0, -.0180), (17, 17, 19), g); add('Detail', key(.0190, .0110, .0030, .0010), fr=g.at(0, 0, .0145), sw='red')
    # the black strip between the two backs, softly padded, and its foot behind the console
    k = Fr(A(0, -.205-.05, 1.030), (-1, 0, 0), (0, np.cos(rad(25)), np.sin(rad(25)))).at(0, 0, -.085); X = A(-.130, -.122, -.104, 0, .104, .122, .130); Z = A(.020, .058, .070, .076, .070, .058, .020); ys = A(-.02, .10, .20, .30, .42, .52, .565, .592, .600); d = A(0, 0, 0, 0, 0, -.002, -.012, -.040, -.090); G = np.array([[[x, y, max(z+e, -.02)] for x, z in zip(X[::-1], Z[::-1])] for y, e in zip(ys, d)]); g = facing(grid(G), (0, 0, 1)); add('Leather', g, tone(k(g[0]), BLK, .06, .1, 5), k, 55)
    [lay(c, 'Leather', rect(.180, .215, .02, 3, 0, y), k.at(0, 0, .0712), .0046, .008, .0030, (38, 39, 42), seg=1) for y in (.140, .385)]
