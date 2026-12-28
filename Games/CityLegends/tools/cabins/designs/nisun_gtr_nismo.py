"""Horizon R35 Zenith (nisun_gtr_nismo): the track version of 2014-16 on the body of nisun_gtr, driver on the right.
Studied 28 Dec 2026 from photos of a right-hand-drive 2015 car (links in the vault note "inside nisun_gtr_nismo"). The dash, console, doors and rear places are those of
designs/nisun_gtr.py, as in the real cars; this file holds everything that differs: dial faces, red thread, suede wheel with its red mark, suede hood over the dials,
one-piece bucket seats with red suede middles and carbon backs, dark metal, suede roof. Build with build/cabins27/nisun_gtr_nismo/run.py (the body is shared).
No maker's names; the picture holds no dot, checker or bar patterns."""
from kit import *
import nisun_gtr as G
ID = G.ID = 'nisun_gtr_nismo'
if hasattr(G._B, 'KINDS'): G._B.KINDS['Wheel'] = G._B.KINDS['Suede']                       # the rim is suede all round
THREAD, SUEDE, REDS, W_ = (186, 26, 34), (66, 65, 66), (172, 20, 34), (226, 228, 230)
G.RED = (164, 26, 36); G.ROOF = (30, 30, 32); G.FLOOR = (25, 24, 26)

# ---------------------------------------------------------------- the picture: what is drawn differently
def weave(p, x0, y0, x1, y1, disc_=None, t=1.9, up=16):
    """Carbon: soft slanted bands, each broken into short steps that run on in the next one (never squares). disc_ = (x, y, R): only inside this circle."""
    for i, q in enumerate(np.arange(x0-(y1-y0), x1, t)):
        for k, y in enumerate(np.arange(y0, y1, t)):
            a = np.array([q+(y-y0), y]); b = a+[t, t]
            if a[0] < x0-t or a[0] > x1 or (disc_ and max(np.hypot(*(a-disc_[:2])), np.hypot(*(b-disc_[:2]))) > disc_[2]): continue
            v = 26+up*((i+k//2) % 3 == 0)+(6*((i*5+k) % 7 == 0) if t != 5 else 0); p.line([a, b], t*.8, (v, v, v+3))
def dials(p):
    """290 x 130 mm, the same places and scales as the sister car: carbon speed dial, red rev counter, dark blue display."""
    pt = lambda x, y, a, r: (x+np.sin(rad(a))*r, y-np.cos(rad(a))*r); TICK = (196, 206, 230); p.box(0, 0, p.w, p.h, (11, 11, 13), .6); X, Y = 145, 65; ang = lambda i: -232.5+21.5*i; sx, sy = X-84, Y+8.5
    p.dot(sx, sy, 41, (13, 13, 15), .4); weave(p, sx-34, sy-34, sx+34, sy+34, (sx, sy, 33)); p.ring(sx, sy, 39.5, .5, (70, 72, 76))
    for i in range(27): p.line([pt(sx, sy, ang(i/2), 39), pt(sx, sy, ang(i/2), 33.5 if i % 2 == 0 else 36.2)], 1.2 if i % 2 == 0 else .7, TICK)
    for i, t in enumerate((0, 20, 40, 60, 80, 100, 130, 160, 190, 220, 250, 280, 310, 340)): p.text(*pt(sx, sy, ang(i), 28.4), str(t), 3.8 if i > 4 else 4.8, W_, 'din')
    p.text(sx, sy-19.5, 'km/h', 2.8, W_, 'din'); p.dot(sx, sy, 7, (12, 12, 13), .4)
    p.dot(X, Y, 52, (14, 14, 16), .4); r0, r1 = -133, 71; end, out = 84, 40.6                 # the red band runs from before 0 to just after 8
    p.poly([pt(X, Y, a, out) for a in np.linspace(-152, end, 80)]+[pt(X, Y, a, 17) for a in np.linspace(end, -152, 60)], (206, 24, 30), .45)
    p.arc(X, Y, out-.4, -152, end, .8, (120, 12, 18))
    for i in range(41): a = r0+(r1-r0)*i/40; p.line([pt(X, Y, a, 48.6), pt(X, Y, a, 41.8 if i % 5 == 0 else 44.6)], 1.5 if i % 5 == 0 else .7, (222, 30, 34) if i > 35 else TICK)
    for i in range(9): p.text(*pt(X, Y, r0+(r1-r0)*i/8, 33.4), str(i), 7.4, (244, 240, 238), 'din')
    p.text(X, Y-25.5, 'x1000r/min', 2.7, (244, 240, 238), 'din'); p.dot(X, Y, 20.5, (16, 16, 18), .35); p.ring(X, Y, 20.5, .5, (58, 58, 62)); p.dot(X, Y, 13.5, (30, 31, 34), .3)
    q = [pt(X, Y, a, 47) for a in np.linspace(97, 206, 30)]+[pt(X, Y, a, 21.5) for a in np.linspace(206, 97, 16)]; p.poly(q, (13, 19, 68), .15)
    p.text(X+42, Y+13.5, '12840', 4.4, (214, 224, 244), 'din', 'rm'); p.text(X+42, Y+19.6, 'A  182.4', 3.6, (214, 224, 244), 'din', 'rm'); p.text(X+30, Y+28.4, 'km  69.6', 4.6, (214, 224, 244), 'din', 'rm'); p.text(X+14, Y+37.4, 'TRIP', 3.4, (190, 204, 236), 'narrow')
    gx, gy = X+71, Y-20; p.dot(gx, gy, 22, (10, 11, 14), .3); p.dot(gx, gy, 16.5, (20, 32, 104), .2)   # (the gear letter: the game writes it, middle (216, 45) mm)
    for cx, cy, hi, lo, ic in ((X+73, Y+24.5, 'F', 'E', 'pump'), (X+108.5, Y+2.5, 'H', 'C', 'temp')):
        p.dot(cx, cy, 21 if ic == 'pump' else 19.5, (9, 9, 11), .4); ox = cx+6
        for a in (-48, -76, -103, -131): p.line([pt(ox, cy, a, 24), pt(ox, cy, a, 20.5 if a in (-48, -131) else 22)], 1.1 if a in (-48, -131) else .7, (226, 40, 38) if (ic, a) in (('pump', -131), ('temp', -48)) else TICK)
        p.text(cx-2.5, cy-12.5, hi, 4.2, W_, 'din'); p.text(cx-2.5, cy+12.5, lo, 4.2, W_, 'din'); icon(p, ic, cx+10.5, cy-9, 5.2, W_)
def thread(h, ys, base, th):
    def f(p):
        p.box(0, 0, p.w, p.h, base, .62)
        if len(ys) > 1: p.box(0, h/2-.4, p.w, h/2+.4, (14, 14, 16), .7)
        for y in ys: [p.line([(x+.8, y), (x+4.7, y+.12)], 1.05, th, .6) for x in np.arange(0, 100, 5.5556)]
    return f
def gate(p):
    p.box(0, 0, p.w, p.h, (118, 118, 122), .32, 1); [p.text(x, y, t, 4.6, (20, 20, 22), 'din') for x, y, t in ((23, 23, 'R'), (23, 47, 'N'), (23, 72, 'A'), (56, 80, 'M'), (56, 62, '+'), (40, 86, '-'))]
def slot(p):
    """The carbon panel below the switches: a disc slot in a black frame, a small plain metal plate."""
    p.box(0, 0, p.w, p.h, (30, 30, 33), .22); weave(p, 0, 0, p.w, p.h, None, 3.75, 40); p.box(14, 8, 200, 25, (9, 9, 10), .4, rad=2); p.box(20, 12.5, 176, 17.5, (3, 3, 4), .6, rad=1.5); p.box(181, 12, 195, 19, (34, 35, 38), .45, rad=1); icon(p, 'up', 188, 15.5, 4, W_, .5)
    p.box(120.6, 46.6, 164.4, 63.4, (20, 20, 22), .4, rad=1); p.box(121, 47, 164, 63, (150, 151, 155), .28, 1, rad=1); p.frame(123, 49, 162, 61, .4, (104, 105, 110), .4, 1)
NEW = dict(dials=dials, cd=slot, gate=gate, stitch=thread(9.4, (2.3, 7.1), (40, 40, 43), THREAD), stitch1=thread(5, (2.5,), (40, 40, 43), THREAD), stitchr=thread(5, (2.5,), (134, 20, 30), (196, 44, 50)),
    silk=lambda p: p.box(0, 0, 5, 5, (122, 121, 125), .26, 1))
class Pics(Sheet):
    """The sister's picture with some pieces drawn anew."""
    def put(s, name, w, h, draw, k=2., **q): return super().put(name, w, h, NEW.get(name, draw), 1.6 if name == 'cd' else k, **q)
    def pack(s): super().put('shell', 60, 60, lambda p: (p.box(0, 0, 60, 60, (22, 22, 24), .22), weave(p, 0, 0, 60, 60, None, 5, 30)), 2.6); return super().pack()

# ---------------------------------------------------------------- what is changed on the sister's pieces
class Swap:
    """While it is open, pieces of these colours or swatches come out in others."""
    def __init__(s, c, col={}, sw={}): s.c, s.col, s.sw = c, col, sw
    def __enter__(s):
        add = type(s.c).add
        def new(part, g, col=(255, 255, 255), fr=None, crease=42, keep=False, sw=None, tag=''): return add(s.c, part, g, s.col.get(tuple(col), col) if isinstance(col, tuple) else col, fr, crease, keep, s.sw.get(sw, sw), tag)
        s.c.add = new; return s.c
    def __exit__(s, *a): del s.c.add
def split(c, l, m, part, col=None):
    """The triangles m of the piece l become a piece of their own in another material."""
    q = {k: (v[m] if isinstance(v, np.ndarray) else v) for k, v in l.items()}; q['part'] = part
    if col is not None: q['c'] = np.broadcast_to(A(*col), q['c'].shape).copy()
    for k, v in list(l.items()):
        if isinstance(v, np.ndarray): l[k] = v[~m]
    c.L.append(q)
def cluster(c):
    n0 = len(c.L)
    with Swap(c, sw={'needle': 'needlered'}): _her['cluster'](c)
    del c.L[n0+2]                                                                            # (one seam less than on hers: the suede is one plain piece)
    a, ends = G.arch(); d = unit(np.gradient(a, axis=0)); n2 = np.stack([-d[:, 1], d[:, 0]], 1); zl = -.357-.042*(a[:, 0]/.172)**2-.20*np.maximum(0, .305-a[:, 1]); i = np.where(a[:, 1] > .285)[0]   # the second red seam, on the lip that faces the driver
    G.ribbon(c, 'Detail', np.c_[G.CX+(a-n2*.0088)[i, 0], (a-n2*.0088)[i, 1], zl[i]-.0020], unit(np.c_[-n2[i]*.45, np.ones(len(i))]), 'stitch1', .0050); l = c.L[n0]; p = l['p']; split(c, l, (p[..., 1].min(1) > .275) & (p[..., 2].min(1) > -.61), 'Suede'); q = c.L[-1]; q['c'] = tone(q['p'].reshape(-1, 3), SUEDE, .07, .16).reshape(-1, 3, 3)   # the suede hood; its feet and the far end stay leather
def crossline(c, n0):
    """The double red seam that runs over the dash behind the suede hood."""
    s = G.Lay(c, n0); P, N = s([(-.120, .30, -.664), (.100, .30, -.660), (.372, .30, -.655), (.490, .30, -.642), (.560, .30, -.600), (.595, .30, -.540)], (0, -1, 0), .02); G.ribbon(c, 'Detail', P, N)
def wheel(c):
    keep = G.steering; G.steering = lambda *a, **k: keep(*a, **{**k, 'n': 50}); n0 = len(c.L)   # 50 steps: one of them sits right at the top and is the red mark, 23 mm wide
    with Swap(c, {(38, 38, 40): SUEDE, (54, 55, 59): (88, 85, 78), (39, 39, 42): (30, 30, 33), (30, 30, 32): (74, 71, 66), (92, 93, 97): THREAD, (176, 178, 184): (98, 98, 102)}): wh = _her['wheel'](c)
    for l in c.L[n0:]:
        if l['part'].startswith('Paddle') and np.ptp(l['c'][0, 0]) > 5: l['c'] = np.broadcast_to(A(30, 30, 32), l['c'].shape).copy()
    G.steering = keep; l = c.L[n0]; q = wh.inv(l['p'].mean(1)*A(c.side, 1, 1)); a = np.degrees(np.arctan2(q[:, 1], q[:, 0])); l['c'] = tone(l['p'].reshape(-1, 3), SUEDE, .07, .12).reshape(-1, 3, 3); l['c'][np.abs(a-90) < 3.6] = A(196, 22, 28); return wh
def lever(c):
    """Dark metal spine with a soft red leather cheek on either side, a black collar, a thin shaft."""
    g = Fr.look((-.006, -.0740, -.1150), (0, 1, .0), (0, 0, -1)); b = g([0, .020, -.012]); k = Fr.look(b, unit(A(-.006, .030, -.1330)-b), (0, 0, -1)); add = lambda q, col, cr=60: c.add('GearLever', q, col, k, cr)
    add(loft([ring3(rect(w, d, w*.36, 2, 0, dy), z) for z, w, d, dy in ((.026, .026, .032, 0), (.046, .029, .042, .001), (.080, .030, .050, .003), (.106, .029, .050, .005), (.118, .025, .040, .005), (.1225, .015, .024, .005))], cap1=True), (62, 62, 66))
    for s in (-1, 1): q = loft([ring3(rect(e, d, e*.46, 2, .0105+e/2, dy), z) for z, e, d, dy in ((.036, .008, .026, 0), (.041, .0135, .036, .001), (.062, .0160, .044, .002), (.086, .0172, .050, .004), (.102, .0155, .045, .005), (.110, .0100, .032, .005))], True, True); add(q if s > 0 else mirror(q), G.RED)
    add(lathe([(.0185, .036), (.0215, .031), (.0215, .026), (.0150, .022)], 16), (22, 22, 24)); add(tube([[0, 0, -.004], [0, 0, .024]], .0060, 8, (0, 1, 0), caps=False), (92, 93, 97))
def console(c):
    n0 = len(c.L); _her['console'](c); c.L[n0:] = [l for l in c.L[n0:] if l['part'] != 'GearLever']; lever(c)
    f = Fr.look((-.006, -.0740, -.1150), (0, 1, .0), (0, 0, -1))
    for s in (-1, 1): G.ribbon(c, 'Detail', [f([s*x, y, .0004]) for x, y in ((.0450, -.095), (.0452, 0), (.0458, .085), (.0500, .150))], (0, 1, 0), 'stitch1', .0050)
def door(c, car, s):
    with Swap(c, sw={'lamp': 'red'}): _her['door'](c, car, s)                                     # the lamp low in the door has a red glass

# ---------------------------------------------------------------- the one-piece seat
def turned(g, want):
    """Every triangle looks the way want(middles) says."""
    V, F = np.asarray(g[0], float), np.asarray(g[1]).copy(); t = V[F]; n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); w = (n*want(t.mean(1))).sum(1) < 0; F[w] = F[w][:, ::-1]; return (V, F)+tuple(g[2:])
def cells(c, name, V, F, xs, ys):
    """Lays the small picture `name` once on every cell between the lines xs, ys (V = flat places)."""
    u = c.sheet.uv[name]; t = V[F]; m = t.mean(1); xs, ys = np.asarray(xs), np.asarray(ys); i, j = np.clip(np.searchsorted(xs, m[:, 0])-1, 0, len(xs)-2), np.clip(np.searchsorted(ys, m[:, 1])-1, 0, len(ys)-2)
    a, b = (t[..., 0]-xs[i][:, None])/(xs[i+1]-xs[i])[:, None], (t[..., 1]-ys[j][:, None])/(ys[j+1]-ys[j])[:, None]; return np.stack([u[0]+np.clip(a, 0, 1)*(u[2]-u[0]), u[1]+np.clip(b, 0, 1)*(u[3]-u[1])], -1).reshape(-1, 2)
SH = .800
HW = curve([0, .08, .22, .40, .54, .62, .69, .76, .84, .92, .97, 1.], [.186, .200, .212, .232, .252, .254, .238, .200, .160, .136, .120, .092])
RISE = curve([0, .10, .28, .46, .58, .68, .80, 1.], [.036, .076, .114, .108, .082, .040, .012, .006]); BASE = curve([0, .12, .28, .50, .70, .84, .95, 1.], [.062, .070, .076, .062, .052, .062, .066, .034])
def pt(u, v):
    a = np.abs(u); return np.stack([u*HW(v), v*SH, BASE(v)+RISE(v)*smooth(.50, .80, a)*(1-.45*smooth(.84, 1., a))-.070*smooth(.89, 1.03, a)**1.4-.006*np.cos(np.clip(a/.56, 0, 1)*pi/2)*np.sin(pi*np.clip(v*1.4, 0, 1))], -1)
def bk(u, v):
    a = np.abs(u); e = pt(np.sign(u)+(u == 0), v)[..., 2]; s = a**5; return np.stack([u*HW(v), v*SH, e*s+(-.052+.052*smooth(.72, 1., v)-.012*np.sin(pi*np.clip(v*1.2, 0, 1)))*(1-s)], -1)
HOLE = np.array([(.036, .522), (.156, .506), (.172, .534), (.072, .632), (.044, .630)])      # a belt opening, metres from the middle and up the back
def frontseat(c, x0, out):
    """High one-piece back with two real openings, red suede middle, leather sides, carbon behind. out = which side the door is."""
    add = c.add; rk = 17.5; k = Fr(A(x0, -.232, .372), (-1, 0, 0), (0, np.cos(rad(rk)), np.sin(rad(rk)))); n0 = len(c.L)
    U = [-.98, -.93, -.88, -.80, -.72, -.63, -.52, -.27, 0]; U = U+[-u for u in U[-2::-1]]; Vv = [.03, .09, .18, .27, .36, .45, .54, .60, .66, .72, .78, .85, .92, .97]
    holes = []
    for sg in (-1, 1): h = poly(HOLE*[sg, 1], [.012, .012, .010, .016, .012], 2); h = h if Polygon(h).exterior.is_ccw else h[::-1]; holes.append(h)
    flat = lambda q: np.stack([q[:, 0]/HW(q[:, 1]/SH), q[:, 1]/SH], 1); hu = [cuts(flat(h), U, Vv) for h in holes]; R = np.array([(-.63, 0), (.63, 0), (.63, .36), (.70, .632), (-.70, .632), (-.63, .36)])
    all_ = Polygon([(-1, 0), (1, 0), (1, 1), (-1, 1)]); rest = all_.difference(Polygon(R)); fz = lambda m: np.tile(k.z, (len(m), 1)); rest = getattr(rest, 'geoms', [rest])
    V, F = fill(cuts(R, U, Vv), [], U, Vv); add('Suede', turned((k(pt(V[:, 0], V[:, 1])), F), fz), tone(k(pt(V[:, 0], V[:, 1])), REDS, .04, .12), None, 60)
    for g in rest: V, F = fill(cuts(np.array(g.exterior.coords)[:-1], U, Vv), hu, U, Vv); q = k(pt(V[:, 0], V[:, 1])); add('Leather', turned((q, F), fz), tone(q, G.LEA, .08, .12), None, 60)
    for l in c.L[n0:]: l['tag'] = 'seat'
    n1 = len(c.L); xs, ys = np.array([-1, -.75, -.5, -.25, 0, .25, .5, .75, 1.]), np.linspace(0, 1, 12); V, F = fill(cuts(A((-1, 0), (1, 0), (1, 1), (-1, 1)), xs, ys), [cuts(flat(h), xs, ys) for h in holes], xs, ys); q = k(bk(V[:, 0], V[:, 1])); F = turned((q, F), lambda m: -fz(m))[1]
    uv = cells(c, 'shell', V, F, xs, ys); add('Detail', (q[F].reshape(-1, 3), np.arange(3*len(F)).reshape(-1, 3), uv), fr=None, crease=60, tag='seat')
    for sg, h in zip((-1, 1), holes):                                                        # the black frame of an opening, from the front lip through to the back lip
        def at(o, f, dz): t = flat(o); r = f(t[:, 0], t[:, 1]); r[:, 2] += dz; return k(r)
        rg = np.array([at(inset(h, -.0125), pt, -.002), at(inset(h, -.0090), pt, .0066), at(inset(h, -.0020), pt, .0072), at(inset(h, .0025), pt, .0010), at(inset(h, .0025), bk, -.001), at(inset(h, -.0020), bk, -.0072), at(inset(h, -.0110), bk, -.0050), at(inset(h, -.0125), bk, .002)]); mid = k(np.r_[h.mean(0), 0]); gm = loft(rg)
        t = gm[0][gm[1]]; n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); m = t.mean(1); w = (mid-m)-((mid-m)@k.z)[:, None]*k.z; i = np.abs(unit(n)@k.z) < .4; add('Hard', gm if (n[i]*w[i]).sum() > 0 else flip(gm), (44, 44, 47), None, 50)
    s = G.Lay(c, n0, n1); ln = lambda uv, st=.05: s(k(pt(np.array([q[0] for q in uv], float), np.array([q[1] for q in uv], float))+[0, 0, .02]), -k.z, st)
    for sg in (-1, 1):
        G.ribbon(c, 'Detail', *ln([(sg*.885, v) for v in np.linspace(.03, .965, 16)], .025), 'stitch1', .0055)
        P, N = ln([(sg*.33, v) for v in np.linspace(.80, .975, 5)]); add('Hard', tube(P-N*.0005, .0014, 4, (0, 1, 0)), (15, 15, 17)); P, N = ln([(sg*u, .375+.05*(u-.63)) for u in np.linspace(.64, .86, 3)]); add('Hard', tube(P-N*.0005, .0014, 4, (0, 1, 0)), (15, 15, 17))
        P, N = ln([(sg*q, v) for q, v in ((.63, .02), (.63, .36), (.70, .625))]); add('Hard', tube(P-N*.0006, .0016, 4, (0, 1, 0)), (15, 15, 17))
    P, N = ln([(u, .345) for u in np.linspace(-.61, .61, 5)]); add('Hard', tube(P-N*.0004, .0015, 4, (0, 1, 0)), (96, 12, 20)); P, N = ln([(-.02, .652), (.02, .652)]); f = Fr.look(P[0]*.5+P[-1]*.5, N[0], (0, 1, 0)); add('Leather', plate(rect(.074, .036, .010, 3), .010, .004, seg=2), (30, 30, 32), f.at(0, 0, .0075), 60)
    base(c, x0, out)
def base(c, x0, out):
    """The cushion: red suede that broadens towards the knees, a black tongue in it from the front edge, high leather sides; below it the plastic, rails, buckle."""
    add = c.add; pc = 8.5; f = Fr(A(x0, -.268, .372), (1, 0, 0), (0, np.sin(rad(pc)), -np.cos(rad(pc)))); L = .505; cw = curve([0, .15, .45, .75, .92, 1.], [.205, .226, .240, .240, .226, .190]); cb = curve([0, .2, .45, .7, .88, 1.], [.040, .070, .070, .048, .018, .004]); cd = curve([0, .1, .5, .82, .93, .98, 1.], [.060, .070, .074, .078, .066, .040, -.010]); n1 = len(c.L)
    def cp(u, v): a = np.abs(u); return np.stack([u*cw(v), v*L, cd(v)+cb(v)*smooth(.52, .78, a)*(1-.5*smooth(.86, 1., a))-.070*smooth(.90, 1.03, a)**1.4], -1)
    U = [-.97, -.92, -.86, -.78, -.70, -.62, -.54, -.27, 0]; U = U+[-u for u in U[-2::-1]]; Vv = [.05, .15, .30, .46, .62, .76, .86, .92, .96, .985]
    e = [(.55, 0), (.55, .40), (.60, .62), (.68, .80), (.80, .92), (.86, 1.)]; R = np.array(e+[(-x, y) for x, y in e[::-1]]); q = spline(A((-.50, 1.), (-.46, .84), (-.33, .62), (-.17, .47), (0, .43), (.17, .47), (.33, .62), (.46, .84), (.50, 1.)), 21); T = np.clip(q, [-1, 0], [1, 1.])[::-1]
    red, all_ = Polygon(R), Polygon([(-1, 0), (1, 0), (1, 1), (-1, 1)]); tg = Polygon(T).buffer(0); red = red.difference(tg); up = lambda m: np.tile(f.z, (len(m), 1))
    for A_, part, col in ((red, 'Suede', REDS), (tg, 'Leather', G.LEA), (all_.difference(red).difference(tg), 'Leather', G.LEA)):
        for g in getattr(A_, 'geoms', [A_]):
            if g.geom_type != 'Polygon' or g.area < 1e-4: continue
            V, F = fill(cuts(np.array(g.exterior.coords)[:-1], U, Vv), [], U, Vv); q = f(cp(V[:, 0], V[:, 1])); add(part, turned((q, F), up), tone(q, col, .05, .12), None, 60)
    s = G.Lay(c, n1, len(c.L)); ln = lambda uv, st=.05: s(f(cp(np.array([q[0] for q in uv], float), np.array([q[1] for q in uv], float))+[0, 0, .02]), -f.z, st)
    for sg in (-1, 1):
        G.ribbon(c, 'Detail', *ln([(sg*.865, v) for v in np.linspace(.04, .90, 10)], .025), 'stitch1', .0055); P, N = ln([(sg*x, y) for x, y in ((.55, .03), (.55, .40), (.60, .62), (.68, .80), (.80, .92))]); add('Hard', tube(P-N*.0006, .0016, 4, (0, 1, 0)), (15, 15, 17))
    P, N = ln(T[2:-2][::2], .03); add('Hard', tube(P-N*.0006, .0018, 4, (0, 1, 0)), (13, 13, 14)); P, N = ln([(u, .20) for u in np.linspace(-.53, .53, 5)]); add('Hard', tube(P-N*.0004, .0015, 4, (0, 1, 0)), (96, 12, 20))
    # the plastic round its foot, rails, buckle; the round joint of back and cushion on the door's side
    for sg in (-1, 1): q = np.array([[[x0+sg*(.236-.012*abs(i-1)), y+dy, z] for i, dy in enumerate((0, -.02, -.075))] for y, z in ((-.205, .40), (-.222, .30), (-.236, .18), (-.232, .06), (-.205, -.05), (-.190, -.11))]); add('Hard', G.facing(grid(q), (sg, 0, 0)), (32, 32, 34), None, 60); add('Hard', bar(.030, .52, .05, faces='FLRUD'), (24, 24, 26), Fr(A(x0+sg*.17, -.300, .13), (1, 0, 0), (0, 0, -1)))
    add('Hard', G.facing(grid(np.array([[[x0+x, y, z] for x in (-.215, .215)] for y, z in ((-.205, -.128), (-.285, -.118), (-.30, -.05))])), (0, 0, -1)), (26, 26, 28)); q = A(x0-out*.236, -.150, .330); f3 = Fr(q, (0, .25, -1), (0, 1, 0)) if out < 0 else Fr(q, (0, -.25, 1), (0, 1, 0)); add('Hard', rbox(.028, .085, .019, .005), (20, 20, 22), f3); add('Detail', G.dye(c, rbox(.0215, .020, .0130, .003), 'buckle'), fr=f3.at(0, .040, 0))
    j = Fr.look((x0+out*.232, -.180, .395), (out, 0, 0)); add('Hard', lathe([(0, .012), (.026, .012), (.031, .008), (.032, -.010)], 18), (30, 30, 32), j, 50)

# ---------------------------------------------------------------- all of it: the sister's build with the pieces above in place of hers
def pod(c): _her['pod'](c); crossline(c, 0)
_her = {k: getattr(G, k) for k in ('cluster', 'wheel', 'console', 'door', 'frontseat', 'pod', 'build')}
G.Sheet = Pics
for _k in ('cluster', 'wheel', 'console', 'door', 'frontseat', 'pod'): setattr(G, _k, globals()[_k])
def build(car, side=1):
    c = _her['build'](car, side); c.info['merge'] = dict(Carpet='Suede')                    # roof, visors, carpets and suede share one soft material (22 parts at most)
    c.info['views'].update(back38=dict(eye=[-.30, .42, 1.15], at=[-.34, .22, .60], fov=52), seat49=dict(eye=[1.02, .44, -.52], at=[.17, .10, .36], fov=52, hide=['DR', 'Door_R', 'Paint', 'Base']), hood48=dict(eye=[.60, .60, -.10], at=[.33, .28, -.46], fov=46), pov47=dict(eye=[-.05, .52, .42], at=[.16, .06, -.34], fov=70), wheel40=dict(eye=[.16, .40, .16], at=[.30, .17, -.34], fov=52), pillarT=dict(eye=[.370, .478, .235], at=[.62, .56, -.18], fov=34), pillarB=dict(eye=[.370, .478, .235], at=[.72, .33, -.52], fov=34), lever53=dict(eye=[.16, .26, .18], at=[.0, -.03, -.22], fov=44))
    return c
