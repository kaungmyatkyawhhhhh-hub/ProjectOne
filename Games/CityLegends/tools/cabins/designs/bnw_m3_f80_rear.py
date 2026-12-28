"""BNW M3 F80: the back of the car. bench (two shaped seats, a raised middle one, wings up to the doors, head rests), belts, vents behind the armrest, the shells of the front seats."""
from bnw_f8x import *
from bnw_f8x_seat import W_, H as SH
from bnw_m3_f80_look import LEA, SOF, THR
BELT, SX, CX_ = (24, 24, 26), .345, .118
KB = Fr((0, -.245, 1.005), (-1, 0, 0), (0, np.cos(rad(21)), np.sin(rad(21)))); KC = Fr((0, -.222, 1.000), (1, 0, 0), (0, np.sin(rad(7)), -np.cos(rad(7)))); TOP = .672
KEYB = curve([0, .16, .30, .40, .47, .52, .548, .565], [.060, .054, .052, .080, .110, .112, .100, .086]); KEYC_ = curve([0, .10, .18, .25, .31, .335], [.092, .092, .104, .130, .156, .160]); YK, YC = .565, .335
def lay(c, rows, h, f, perf=None, tol=48):
    """A skin from half rows (x, z), mirrored to both sides; perf(|x|, y) picks the faces with the holes. Gives the net back."""
    R = np.array(rows); x = np.concatenate([-R[:, ::-1, 0], R[:, 1:, 0]], 1); z = np.concatenate([R[:, ::-1, 1], R[:, 1:, 1]], 1); P = np.stack([x, np.repeat(np.asarray(h, float)[:, None], x.shape[1], 1), z], -1); V, F = facing(grid(P), (0, .3, 5)); m = V[F].mean(1); i = perf(np.abs(m[:, 0]), m[:, 1]) if perf else np.zeros(len(F), bool); c.add('Leather', (V, F[~i]), tone(V, LEA, .06, .2), f, tol)
    if i.any(): u, S = c.sheet.uv['perf'], c.sheet.size_m['perf']; q = V[F[i]]; uv = np.stack([u[0]+((np.abs(q[..., 0])-SX)/S[0]+.5)*(u[2]-u[0]), u[1]+((q[..., 1]-m[i][:, 1:2])/S[1]+.5)*(u[3]-u[1])], -1); c.add('Detail', (q.reshape(-1, 3), np.arange(len(q)*3).reshape(-1, 3), uv.reshape(-1, 2)), fr=f, crease=tol)
    return P
def surf(P): ys = P[:, 0, 1]; return lambda x, y: float(np.interp(y, ys, [np.interp(x, r[:, 0], r[:, 2]) for r in P]))
def headrest(c, f, w, h, d, r, thr=True):
    o = poly(A((-.43, -.5), (.43, -.5), (.5, -.12), (.485, .22), (.36, .5), (-.36, .5), (-.485, .22), (-.5, -.12))*[w, h], [r*.5, r*.5, r*.8, r, r, r, r, r*.8], 3); R = [ring3(o*k+[0, dy], z*d) for z, k, dy in ((-.60, .74, 0), (-.50, .90, 0), (-.25, .985, 0), (.10, 1., 0), (.34, .965, 0), (.46, .90, 0), (.52, .80, 0), (.555, .60, 0), (.565, .30, 0))]; c.add('Leather', loft(R, cap0=True, cap1=True), tone(loft(R, cap0=True, cap1=True)[0], LEA, .05, .1), f, 62)
    if thr: q = R[5]; thread(c, f(np.r_[q, q[:1]]*[1, 1, 1]+[0, 0, .0006]), THR, .0010, up=(0, 0, 1))
def bench(c):
    # ---- back rest
    h = np.unique(np.round(np.r_[-.05, .03, .075, .12, .17, .22, .27, .32, .365, .40, .435, .47, .505, .535, YK-.004, YK, YK+.004, .60, .632, .652, .664, TOP], 4)); rows = []; n1, n2 = SX, .590
    for y in h:
        k = float(KEYB(min(y, YK))); on = y <= YK; e = float(np.sin(pi*np.clip((y+.05)/.74, 0, 1))**.5); bi, bo = .020*e, .046*e; t = -.040*float(smooth(.605, TOP, y)**2); kt = -.0058*(abs(y-YK) < 1e-6); g = .0065*on; x1 = SX-k; x2 = SX+k; m2 = .53
        q = [(0, .024), (.060, .025), (CX_-.012, .019), (CX_, .001), (CX_+.009, .015), (.155, .016+bi), ((.155+x1)/2, .013+bi*.75), (x1-.0050, .011), (x1, .009-g), (x1+.0050, .009+kt), (SX, .003+.006*(not on)+kt), (x2-.0050, .009+kt), (x2, .009-g), (x2+.0050, .011), ((x2+m2)/2, .013+bo*.55), (m2, .013+bo), (.560, .011+bo*.72), (.581, .006+bo*.15), (n2, -.010)]; rows.append([(x, z+t) for x, z in q])
    P = lay(c, rows, h, KB); S = surf(P); back = P[-1].copy(); b2 = back.copy(); back[:, 1] += .010; back[:, 2] -= .040; b2[:, 1] += .004; b2[:, 2] = -.110; c.add('Leather', facing(grid(np.array([P[-1], back, b2])), (0, 5, 0)), LEA, KB, 60)
    for s in (-1, 1): thread(c, KB(np.array([[s*float(CX_-.0165), y, S(s*(CX_-.0165), y)+.0004] for y in h[1:-4]])), THR, .0009, up=(0, 1, 0)); thread(c, KB(np.array([[s*.5475, y, S(s*.5475, y)+.0004] for y in h[1:-3]])), THR, .0009, up=(0, 1, 0))
    for y in (.150, .500): c.add('Leather', tube(KB(np.array([[x, y, S(x, y)+.0002] for x in np.linspace(-.098, .098, 7)])), .0014, 3, (0, 1, 0), caps=False), (9, 9, 9), crease=80)      # the fold-down armrest in the middle
    c.add('Leather', plate(rect(.050, .020, .006, 2), .006, .002), (22, 22, 22), KB.at(0, .478, S(0, .478)+.0050))
    # ---- wings between back rest and door
    E = {'x': curve([-.33, -.13, -.10, 0, .05, .10, .15, .20, .26, .33, .36], [.800, .792, .792, .784, .768, .740, .731, .704, .660, .616, .606]), 'z': curve([-.33, -.13, -.10, 0, .05, .10, .15, .20, .26, .33, .36], [.796, .930, .955, 1.030, 1.074, 1.122, 1.180, 1.192, 1.232, 1.254, 1.262])}
    for s in (-1, 1):
        G = []
        for y in (-.33, -.22, -.135, -.09, -.03, .03, .08, .13, .18, .23, .29, .345):
            ly = (y+.245)/np.cos(rad(21)); a = KB([.590, ly, -.010-.040*float(smooth(.605, TOP, ly)**2)])*A(-1, 1, 1); b = A(float(E['x'](y)), y, float(E['z'](y))); v = b-a; up_ = A(-.45, 0, -.89); G.append([a, a+v*.10+up_*.010, a+v*.35+up_*.020, a+v*.68+up_*.017, a+v*.90+up_*.006, b, b+A(.028, 0, .022)])
        G = np.array(G); g = grid(G*A(s, 1, 1)); g = facing(g, (0, .1, .6)); c.add('Leather', g, tone(g[0], LEA, .06, .2), crease=55); thread(c, (G[:, 4]*.55+G[:, 3]*.45+A(-.0006, 0, -.0010))*A(s, 1, 1), THR, .0009)
    # ---- cushion
    L = .555; g = np.unique(np.round(np.r_[-.035, .02, .06, .095, .125, .160, .195, .230, .262, .297, .318, YC-.004, YC, YC+.004, .38, .43, .475, .505, .528, .543, .552, L], 4)); rows = []; DR = curve([0, .47, .505, .528, .543, .552, L], [0, 0, -.003, -.0105, -.0215, -.034, -.052])
    for y in g:
        k = float(KEYC_(min(y, YC))); on = y <= YC; cs = -.0055*(abs(y-YC) < 1e-6); gr = .0065*on; d = float(DR(y)); x1, x2 = SX-k, SX+k; b = .034*float(smooth(-.02, .12, y))*(1-.45*float(smooth(.36, .52, y))); w = 1-.030*float(smooth(.43, L, y)**2); p = .042
        q = [(0, .026), (.060, .026), (CX_-.012, .020), (CX_, .000), (CX_+.009, .012), ((CX_+.009+x1)/2, .019), (x1-.0050, .013), (x1, .010-gr), (x1+.0050, .009+cs), (SX-p, .005+cs), (SX, .003+cs), (SX+p, .005+cs), (x2-.0050, .009+cs), (x2, .010-gr), (x2+.0050, .013), ((x2+.585)/2, .016+b*.50), (.588, .012+b), (.628, .010+b*.92), (.668, .000+b*.62), (.684, -.020+b*.3), (.690, -.055), (.690, -.150)]; rows.append([(x*w, min(z+d, z) if z > -.03 else z) for x, z in q])
    patch = lambda ax, y: (np.abs(ax-SX) < .042) & (((y > .125) & (y < .160)) | ((y > .195) & (y < .230)) | ((y > .262) & (y < .297))); P = lay(c, rows, g, KC, patch); S2 = surf(P); e = P[-1]; s1, s2 = e.copy(), e.copy(); s1[:, 1] -= .002; s1[:, 2] = np.minimum(e[:, 2]-.050, -.10); s2[:, 1] -= .018; s2[:, 2] = -.250; g_ = facing(grid(np.array([e, s1, s2])), (0, 5, 0)); c.add('Leather', g_, tone(g_[0], LEA, .05, .2), KC, 60)
    e_ = P[-3]; thread(c, KC(e_[2:-2]+[0, .0004, .0006]), THR, .0010); [double(c, KC(np.array([[s*.6405, y, S2(s*.6405, y)+.0004] for y in g[1:-4]])), (1, 0, 0), .0075, THR, r=.0009) for s in (-1, 1)]
    # ---- head rests
    for s in (-1, 1): headrest(c, KB.at(s*SX, .738, .018).turn('x', 5), .278, .176, .104, .060)
    headrest(c, KB.at(0, .698, .002).turn('x', 4), .190, .082, .080, .030)
    # ---- belts and buckles, lying on the leather
    def strap(q): c.add('Suede', sweep(KB(np.array(q)), rect(.046, .0022), KB.x), BELT, None, 60)
    for s in (-1, 1):
        ys = [.655, .62, .56, .48, .40, .32, .24, .16, .09]; xs = np.interp(ys, [.09, .655], [.578, .478]); q = [(s*x, y, max(S(s*(x+d), y) for d in (-.021, -.010, 0, .010, .021))+.0055) for x, y in zip(xs, ys)]; strap([(s*.474, .690, -.075), (s*.475, .688, -.020)]+q); c.add('Hard', rbox(.060, .046, .030, .007), (22, 22, 24), KB.at(s*.474, .700, -.060)); y = .205; x = float(np.interp(y, [.09, .655], [.578, .478])); f = KB.at(s*x, y, max(S(s*(x+d), y) for d in (-.02, 0, .02))+.0125).turn('z', -s*10); c.add('Hard', rbox(.058, .026, .010, .004), (17, 17, 19), f); c.add('Detail', key(.024, .030, .003, .0008), fr=f.at(0, -.026, -.0010), sw='satin')
    ys = [.655, .60, .52, .44, .36, .28, .20, .12]; q = [(-.082, y, max(S(-.082+d, y) for d in (-.021, 0, .021))+.0055) for y in ys]; strap([(-.082, .688, -.060), (-.082, .684, -.014)]+q)
    for x in (-.165, .150, .200): f = Fr(KB([x, .070, .055]), (1, 0, 0), (0, .80, -.60)); c.add('Hard', rbox(.026, .068, .017, .004), (16, 16, 18), f); c.add('Detail', key(.018, .013, .004, .001), fr=Fr(f([0, .0342, 0]), f.x, -f.z), sw='red')
def belts(c):
    """Front belts: from the loop on the B-pillar down to the floor."""
    for s in (-1, 1):
        q = A([.5760, .452, .2470], [.6000, .375, .2500], [.6460, .300, .2520], [.6910, .220, .2520], [.7180, .150, .2500], [.7470, .080, .2490], [.7520, -.100, .2480], [.7460, -.330, .2460])-A(.006, 0, 0); belt(c, q*A(s, 1, 1), .046, BELT, 'Suede', (0, 0, 1)); f = Fr.look((s*.7360, .035, .2480), (-s, 0, 0)); c.add('Hard', rbox(.058, .028, .012, .004), (17, 17, 19), f); c.add('Detail', key(.024, .034, .003, .0008), fr=f.at(0, -.030, .0010), sw='satin')
def rearvents(c):
    f = Fr.look((0, -.2200, .3130), (0, .10, 1)); o = poly([(-.088, -.125), (.088, -.125), (.098, .070), (.086, .122), (-.086, .122), (-.098, .070)], .016, 3); hs = [(rect(.064, .080, .007, 3, x, .052), .006, .0015) for x in (-.0385, .0385)]; c.add('Hard', plate(o, .034, .005, hs, seg=2), (40, 40, 43), f, 50); c.add('Detail', tube(np.c_[inset(o, .0075), np.full(len(o), .0006)], .0014, 4, (0, 0, 1), closed=True), fr=f, sw='satin')
    for x in (-.0385, .0385): v = f.at(x, .052, -.0020); vent(c, v, .064, .080, 5, .026, -10, 2, True, r=.007); c.add('Hard', lathe_x(.008, .004, 10), (30, 30, 32), f.at(x*2.16, .052, .0010))
    p = f.at(0, -.030, .0042); pic_plate(c, 'Detail', 'rclim', p, None, .006, .0012, 1.08); [c.add('Detail', plate(rect(.0300, .0235, .002, 1), .005, .0010, uvbox=(-.0150, -.01175, .0150, .01175, *np.r_[u0, v0, u1, v1])), fr=p.at(x, 0, .0040), keep=True) for x, a in ((-.0400, 5), (.0400, 79)) for U in [c.sheet.uv['rclim']] for u0, u1 in [(U[0]+a/112*(U[2]-U[0]), U[0]+(a+28)/112*(U[2]-U[0]))] for v0, v1 in [(U[3]-29/36*(U[3]-U[1]), U[3]-7/36*(U[3]-U[1]))]]
    knob(c, p.at(0, 0, .0008), .0125, .013, col=(26, 26, 28)); c.add('Hard', plate(rect(.120, .040, .006, 2), .006, .002), (30, 30, 32), f.at(0, -.088, .0044)); c.add('Hard', plate(rect(.050, .006, .002, 1), .003, .0008), (12, 12, 13), f.at(0, -.078, .0084))
def seatback(c, x=.381, y=-.318-.016+.006, rake=15.5):
    """The front seats seen from behind: a smooth spine that widens into the head part, grained sides with a long hollow."""
    c.L = [l for l in c.L if not ('f8x_seat.py' in l['src'] and l['part'] in ('Hard', 'Suede') and l['p'][..., 1].max() > 0)]; D = curve([-.05, .10, .30, .50, .62, .70, .80, SH], [.070, .080, .074, .064, .058, .054, .046, .034]); XR = curve([-.05, .10, .30, .45, .55, .62, .66, SH], [.100, .090, .080, .084, .102, .118, .122, .090]); hs = np.r_[-.045, 0, .06, .100, .118, .17, .24, .31, .352, .370, .43, .49, .55, .60, .632, .655, .72, .79, .835, .855, SH-.003]
    for s, z in ((-1, .135), (1, .060)):
        k = Fr(A(s*x, y+.012, z+.030), (-1, 0, 0), (0, np.cos(rad(rake)), np.sin(rad(rake)))); R = []
        for h in hs:
            w = float(W_(max(h, 0)))*.995; xr = min(float(XR(h)), w*.80); a, b = xr+.010, w*.90; m = (a+b)/2; hw = min(.020, (b-a)*.30); dent = .017*float(smooth(.095, .125, h)*smooth(.375, .345, h)); t = 1-.35*float(smooth(.80, SH, h)); base_ = lambda u: .040+float(D(h))*(1-min(abs(u)/w, 1)**3.2)**.55
            q = [(0, .012), (xr*.6, .0115), (xr-.004, .009), (xr, -.002), (xr+.005, .001), (m-hw-.006, .001), (m-hw+.003, -dent), (m+hw-.003, -dent), (m+hw+.006, .001), (w*.945, 0), (w*.985, 0), (w, 0)]; R.append([(u, -(base_(u)*t+e)) for u, e in q])
        R = np.array(R); xx = np.concatenate([-R[:, ::-1, 0], R[:, 1:, 0]], 1); zz = np.concatenate([R[:, ::-1, 1], R[:, 1:, 1]], 1); P = np.stack([xx, np.repeat(hs[:, None], xx.shape[1], 1), zz], -1)
        for i, j, part, col in ((8, 15, 'Hard', (37, 37, 40)), (0, 9, 'Leather', (32, 31, 31)), (14, 23, 'Leather', (32, 31, 31))): g = facing(grid(P[:, i:j]), (0, .4, -3)); c.add(part, g, tone(g[0], col, .05, .2), k, 46)
        top = P[-1].copy(); top[:, 2] = np.linspace(0, 0, len(top))-.030; top[:, 0] *= .97; c.add('Leather', facing(grid(np.array([P[-1], top])), (0, 5, 0)), LEA, k, 60)
