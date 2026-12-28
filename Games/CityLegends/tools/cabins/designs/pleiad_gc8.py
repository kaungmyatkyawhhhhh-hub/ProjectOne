"""Pleiad GC8 (the wide two-door rally coupe of 1998, home market, 5-speed manual, blue suede), driver on the right.
Studied 27 and 28 Dec 2026 from photos of the real car (links in the vault note "inside pleiad_gc8"). All numbers in metres.
The car's old inside has the real one's shapes: its dash, door cards, pillars and floor are taken over piece by piece; dials, wheel, lever, knobs, seat cloth, bench, belts are new."""
import sys
from kit import *
from car import comps
from shapely.ops import unary_union
from scipy.interpolate import RegularGridInterpolator, griddata
from scipy.ndimage import gaussian_filter, maximum_filter
ID = 'pleiad_gc8'
DASH, LOW, FRAME, DARK, HOLE = (56, 56, 58), (42, 42, 45), (67, 68, 71), (25, 25, 27), (11, 11, 12)
BLACK, POST, MAT, THREAD, CARPET = (29, 29, 31), (41, 41, 44), (24, 24, 26), (168, 34, 40), (44, 44, 47)
INK, ORANGE_, REDN = (28, 28, 31), (255, 84, 30), (206, 40, 44)
_B = sys.modules.get('__main__')                                                             # moving pieces the kit has no kind for yet: they borrow a material
for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items():
    if hasattr(_B, 'KINDS'): _B.KINDS.setdefault(_k, _B.KINDS[_v])
# the dials, metres from the middle of their plate: x, y, radius
REV, SPD, FUE, TMP = (.0030, -.0010, .0500), (.1040, -.0080, .0437), (-.1325, -.0010, .0190), (-.0895, -.0010, .0190)
PW, PH = .340, .130                                                                          # the plate's picture

# ---------------------------------------------------------------- the one picture (no maker's marks, no codes)
def noise(p, a, seed=4, lo=0., grain=3, streak=False):
    """A little life in an even colour: fine grain a, wide clouds lo; streak = brushed sideways."""
    g = np.random.default_rng(seed); W, H = p.I[0].size; q = np.asarray(p.I[0]).astype(float)
    big = lambda n, m=None: np.asarray(Image.fromarray(g.normal(0, 1, (max(2, H//n), max(2, W//(m or n)))).astype(np.float32)).resize((W, H), Image.BICUBIC))
    q = q*(1+a*big(grain, 160 if streak else None)+lo*big(70))[..., None]; p.I[0] = Image.fromarray(np.clip(q, 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
def ticks(p, x, y, R, a0, a1, n, minor, long, short, w, col):
    for i in range(n*minor+1): a = np.radians(a0+(a1-a0)*i/n/minor); d = A(np.sin(a), -np.cos(a)); big = i % minor == 0; p.line([d*R+[x, y], d*(R-(long if big else short))+[x, y]], w*(1.5 if big else .8), col if not callable(col) else col(i/minor))
def pictures(s):
    s.put('blue', 480, 460, lambda p: (p.box(0, 0, p.w, p.h, (28, 82, 150)), noise(p, .045, 6, .028, 5)), .75, r=.95)
    s.put('knit', 200, 200, lambda p: (p.box(0, 0, p.w, p.h, (30, 30, 32)), noise(p, .10, 7, .03, 2)), .6, r=.95)
    def plate_(p):                                                                       # brushed dark metal, windows, tray, the ladder of the middle differential
        k = 1000; X = lambda x: (x+PW/2)*k; Y = lambda y: (PH/2-y)*k; p.box(0, 0, p.w, p.h, (122, 122, 129), .42, .35); noise(p, .03, 11, .03, 3, True)
        for x, y, R in (REV, SPD, FUE, TMP): p.dot(X(x), Y(y), R*k+1.6, (17, 17, 19), .5, 0)
        for x, y in ((-.0590, .0420), (-.0405, .0450), (.0480, .0450), (.0665, .0420)): p.dot(X(x), Y(y), 7.4, (38, 38, 42), .5, 0); p.dot(X(x), Y(y), 6.6, (14, 14, 16), .3, 0)
        p.box(X(-.151), Y(-.029), X(-.054), Y(-.051), (30, 30, 33), .5, 0, rad=3); p.box(X(-.149), Y(-.030), X(-.056), Y(-.050), (13, 13, 15), .35, 0, rad=2.4)
        p.box(X(-.107), Y(.0385), X(-.072), Y(.0265), (104, 106, 112), .35, .4, rad=3); p.box(X(-.1045), Y(.0372), X(-.0745), Y(.0278), (10, 14, 12), .2, 0, rad=1)
        for x, t in ((-.1290, 'H'), (-.1175, 'M')): p.text(X(x)-4.2, Y(.0325), t, 4.4, (214, 214, 216), 'din'); p.dot(X(x)+.8, Y(.0325), 2., (20, 20, 22), .4, 0)
        p.box(X(-.0635), Y(.0270), X(-.0550), Y(-.0255), (20, 20, 22), .5, 0, rad=1.6); p.frame(X(-.0635), Y(.0270), X(-.0550), Y(-.0255), .4, (128, 129, 134), rad=1.6); p.text(X(-.05925), Y(.0235), 'LOCK', 2.2, (214, 214, 216), 'narrow')
        for i in range(5): y = Y(.0150-.0082*i); p.frame(X(-.0620), y-2.4, X(-.0565), y+2.4, .45, (150, 151, 156), rad=.7); i < 4 and icon(p, 'down', X(-.05925), y, 2.8, (190, 191, 196))
    s.put('plate', PW*1000, PH*1000, plate_, 1.72)
    W = (206, 207, 206)
    def rev(p):
        x = y = 50; p.box(0, 0, 100, 100, W, .6); a = lambda v: -137+29.44*v
        ticks(p, x, y, 48.6, a(0), a(9), 9, 10, 6.6, 3.8, .8, lambda v: REDN if v > 7.99 else INK)
        for i in range(10): q = np.radians(a(i)); p.text(x+np.sin(q)*36.4, y-np.cos(q)*36.4, str(i), 8.2, REDN if i > 7 else INK, 'slant')
        for v in np.arange(7.55, 8.95, .13): q = np.radians(a(v)); d = A(np.sin(q), -np.cos(q)); p.line([d*31+50, d*27.6+50], 1., REDN)
        p.box(35.5, 30.6, 64.5, 36.2, INK, rad=1.2); p.text(50, 33.4, 'x1000r/min', 3.9, W, 'din'); p.poly([(50+31*np.sin(t)*k, 50-31*np.cos(t)*k) for t, k in [(rad(v), 1.62) for v in np.linspace(142, 218, 20)]]+[(38, 72.5), (62, 72.5)], (17, 17, 19))
    s.put('rev', 100, 100, rev, 2.7)
    def spd(p):
        x = y = 43.5; p.box(0, 0, 87, 87, W, .6); a = lambda v: -134+258*v/180; ticks(p, x, y, 42.2, a(0), a(180), 9, 4, 5.6, 3.4, .75, INK)
        for v in range(0, 181, 20): q = np.radians(a(v)); r = 32.2 if v < 100 else 31; p.text(x+np.sin(q)*r, y-np.cos(q)*r, str(v), 6.5, INK, 'slant')
        p.box(35.8, 25.4, 51.2, 30.4, INK, rad=1); p.text(43.5, 27.9, 'km/h', 3.7, W, 'din'); p.box(27, 56.6, 60, 68.4, (128, 130, 126), .3, rad=1.6); p.box(28, 57.6, 59, 67.4, (150, 158, 142), .2, rad=1); seg7(p, 32.5, 61.4, '48216', 5.0, (40, 46, 40), .15); p.text(53.5, 59.6, 'ODO', 1.9, (60, 66, 60), 'narrow')
    s.put('spd', 87.4, 87.4, spd, 2.7)
    def small(lo, hi, ic):
        def f(p):
            p.box(0, 0, 38, 38, W, .6); px, py = 28, 25.5; p.arc(px, py, 19, -91, 4, .7, INK)
            for i in range(5): q = np.radians(-91+95*i/4); d = A(np.sin(q), -np.cos(q)); p.line([d*19+[px, py], d*(14.6 if i % 2 == 0 else 16.4)+[px, py]], .9 if i % 2 == 0 else .6, INK)
            p.text(14, 28.6, lo, 6.2, INK, 'slant'); p.text(30.5, 9.4, hi, 6.2, INK, 'slant'); icon(p, ic, 18.4, 16.6, 7, INK, .7)
        return f
    s.put('fue', 38, 38, small('E', 'F', 'pump'), 3.); s.put('tmp', 38, 38, small('C', 'H', 'temp'), 3.)
    def carbon(p):
        p.box(0, 0, p.w, p.h, (22, 22, 24), .25)
        for x in np.arange(-p.h, p.w, 5.): p.line([(x, 0), (x+p.h, p.h)], 2.2, (34, 34, 37))                                # soft slanting weave: squares would look like a code
        noise(p, .08, 8, .05)
    s.put('carbon', 60, 60, carbon, 1.7, r=.25)
    def clim(k):
        def f(p):
            c = 31; p.box(0, 0, 62, 62, (50, 51, 54), .5); w = (206, 208, 210); p.dot(c, c, 29.5, (34, 34, 37), .5)
            if k == 0: [icon(p, i, c+24*np.sin(rad(q)), c-24*np.cos(rad(q)), 7., w, .6) for i, q in (('face', -75), ('face', -38), ('front', 0), ('front', 38), ('rear', 75))]
            if k == 1: p.arc(c, c, 24, -110, -4, 2.6, (38, 92, 190)); p.arc(c, c, 24, 4, 110, 2.6, (190, 40, 36))
            if k == 2: icon(p, 'fan', c-23, c+4, 7, w); p.text(c-15, c-19, 'OFF', 4.4, w, 'narrow'); p.text(c+3, c-24.5, 'AUTO', 4.4, w, 'narrow'); p.text(c+20, c-14, 'LO', 4.4, w, 'narrow'); p.text(c+23, c+8, 'HI', 4.4, w, 'narrow')
        return f
    for k in range(3): s.put('clim%d' % k, 62, 62, clim(k), 1.6)
    def sw(k):
        def f(p):
            p.box(0, 0, 27, 40, (20, 20, 22), .5); p.frame(.5, .5, 26.5, 39.5, .5, (44, 44, 47)); p.box(3, 4, 24, 36, (30, 30, 33), .42, rad=1.5)
            if k == 1: [p.text(13.5, y, t, 4., LIT, 'narrow') for y, t in ((10, 'WATER'), (15.4, 'SPRAY'))]
            if k == 2: [p.text(13.5, y, t, 4., LIT, 'narrow') for y, t in ((9, 'I/C'), (14.2, 'WATER'), (19.4, 'SPRAY'))]
        return f
    for k in range(3): s.put('sw%d' % k, 27, 40, sw(k), 1.9)
    s.put('defog', 36, 11, lambda p: (p.box(0, 0, 36, 11, (24, 24, 26), .45), icon(p, 'rear', 18, 5.5, 8.4, LIT, .6)), 2.); s.put('hazard', 36, 11, lambda p: (p.box(0, 0, 36, 11, (170, 24, 26), .35), icon(p, 'hazard', 18, 5.6, 8.6, (236, 222, 216), .8)), 2.)
    def mir(p): p.box(0, 0, 40, 40, (26, 26, 28), .45); p.frame(1, 1, 39, 39, .5, (58, 58, 62), rad=2); p.dot(20, 22, 8, (15, 15, 17)); p.text(9, 7, 'L', 4.6, LIT, 'narrow'); p.text(31, 7, 'R', 4.6, LIT, 'narrow'); [icon(p, k, 20+a, 22+b, 4, LIT) for k, a, b in (('up', 0, -12), ('down', 0, 13), ('left', -13, 0), ('right', 13, 0))]
    s.put('mirror_', 40, 40, mir, 1.8)
    s.put('win', 26, 44, lambda p: (p.box(0, 0, 26, 44, (22, 22, 24), .45), p.box(3, 4, 23, 40, (36, 36, 39), .42, rad=2), icon(p, 'window', 13, 14, 8, DIMW, .6)), 1.8)
    def mesh(p):
        p.box(0, 0, p.w, p.h, (27, 27, 29), .85)
        noise(p, .16, 12, .02, 2)
    s.put('mesh', 170, 170, mesh, 1.)
    s.put('plaque', 100, 16, lambda p: (p.box(0, 0, 100, 16, (34, 58, 140), .3, .3), p.frame(1, 1, 99, 15, .8, (150, 156, 180)), p.box(8, 6, 40, 10, (86, 112, 190)), p.box(46, 6, 64, 10, (170, 50, 110)), p.box(70, 6, 92, 10, (86, 112, 190))), 1.4)
    return s.pack()
from sheet import FONT; FONT['slant'] = 'arialbi.ttf'                                        # the real numbers lean

# ---------------------------------------------------------------- the old inside, piece by piece
class Old:
    """The pieces of the old inside: '24' = piece 24 of Body_Cabin, T = its trim, C = seat cloth, F = carpet, R = the rear, Ld/Lt/Lc/Lg, Rd.. = the doors. Those from the source file are laid onto the game's size first."""
    def __init__(s, car):
        src = lambda n: next(k for k in car.P if k.startswith('src/') and n in k); a, b = car.P['DL__Body_Cabin'].reshape(-1, 3), car.P[src('INT_DOOR_LEFT_mm_int_int1')].reshape(-1, 3); k = float(np.median(np.ptp(a, 0)/np.ptp(b, 0))); d = a.min(0)-k*b.min(0)
        s.p, s.n, s.box = {}, {}, {}
        def put(t, key, src_=False):
            p, n = car.P[key]*(k if src_ else 1)+(d if src_ else 0), car.N[key]; l = comps(p)
            for i in np.unique(l): q = l == i; s.p[t+str(i)], s.n[t+str(i)] = p[q], n[q]
        for t, q in (('', 'Body_Cabin'), ('T', 'Body_CabinTrim'), ('C', 'Body_CabinCloth')): put(t, q)
        for D in 'RL':
            for t, q in (('d', 'Body_Cabin'), ('c', 'Body_CabinCloth'), ('g', 'Body_CabinGrille'), ('t', 'Body_CabinTrim')): put(D+t, 'D%s__%s' % (D, q))
        put('F', src('INT_INTERIOR_mm_mat04'), True); put('R', src('INTERIOR_mm_cab'), True)
        s.box = {i: (q.reshape(-1, 3).min(0), q.reshape(-1, 3).max(0)) for i, q in s.p.items()}; s.used = set()
    def pick(s, *ids): return np.concatenate([s.p[i] for i in ids])
    def within(s, lo, hi, pre=''): return [i for i, (a, b) in s.box.items() if i.rstrip('0123456789') == pre and (a > A(*lo)).all() and (b < A(*hi)).all() and i not in s.used]
    def take(s, c, part, col, *ids, sw=None, much=0., where=None, crease=None):
        for i in ids:
            s.used.add(i); p, n = s.p[i], s.n[i]
            if where is not None: q = where(p.mean(1), n.mean(1)); p, n = p[q], n[q]
            if not len(p): continue
            c.raw(part, p, col, crease or 42, 'old', None if crease else unit(n))
            if much: c.L[-1]['c'] = tone(p.reshape(-1, 3), col, much, .14).reshape(-1, 3, 3)
            if sw: c.L[-1]['uv'][:] = c.sheet.sw(sw); c.L[-1]['c'][:] = 255
AXES = dict(z=(0, 1, 2), y=(0, 2, 1), x=(2, 1, 0))
def field(T, ax, u, v, near, to, blur=1., step=.01, hide=()):
    """How deep the surface T lies, looked at along an axis from `near` towards `to` (+1 or -1): f(u, v); gaps are filled from beside."""
    a, b, d = AXES[ax]; U, V = np.arange(u[0], u[1]+step/2, step), np.arange(v[0], v[1]+step/2, step); g, h = np.meshgrid(U, V, indexing='ij'); O = np.zeros(g.shape+(3,)); O[..., a], O[..., b], O[..., d] = g, h, near; D = np.zeros_like(O); D[..., d] = to
    t, _ = Tree(T).hit(O.reshape(-1, 3), D.reshape(-1, 3), 9); z = np.where(np.isfinite(t), near+to*np.where(np.isfinite(t), t, 0), np.nan).reshape(g.shape)
    for q in hide: z[(g > q[0]) & (g < q[1]) & (h > q[2]) & (h < q[3])] = np.nan
    ok = np.isfinite(z); P = np.stack([g[ok], h[ok]], 1); q = np.stack([g[~ok], h[~ok]], 1)
    if len(q): f = griddata(P, z[ok], q); z[~ok] = np.where(np.isnan(f), griddata(P, z[ok], q, 'nearest'), f)
    if blur: z = gaussian_filter(z, blur, mode='nearest')
    I = RegularGridInterpolator((U, V), z, bounds_error=False, fill_value=None)
    def f(x, y): q = np.stack(np.broadcast_arrays(np.asarray(x, float), np.asarray(y, float)), -1); return I(q.reshape(-1, 2)).reshape(q.shape[:-1])
    return f
VIEW = dict(seat=(Fr((0, 0, 0), (-1, 0, 0), (0, 1, 0)), lambda f: lambda x, y: -f(-x, y)), top=(Fr((0, 0, 0), (1, 0, 0), (0, 0, -1)), lambda f: lambda x, y: f(x, -y)), right=(Fr((0, 0, 0), (0, 0, 1), (0, 1, 0)), lambda f: lambda x, y: -f(x, y)), left=(Fr((0, 0, 0), (0, 0, -1), (0, 1, 0)), lambda f: lambda x, y: f(-x, y)))
def lay(c, part, how, f, o, lift=.004, depth=.008, bevel=.002, pic=None, holes=(), nx=6, ny=6, col=(255, 255, 255), seg=1, puff=0., crease=60, **k):
    """A soft-edged piece laid on a field. o = outline in the car's own two coordinates of that field; puff = how much its middle swells."""
    fr, g = VIEW[how]; g = g(f); sg = A(*dict(seat=(-1, 1), top=(1, -1), right=(1, 1), left=(-1, 1))[how]); o = np.asarray(o, float)*sg; o = o if Polygon(o).exterior.is_ccw else o[::-1]; lo, hi = o.min(0), o.max(0); uv = None
    holes = [((lambda q: q if Polygon(q).exterior.is_ccw else q[::-1])(np.asarray(h[0])*sg),)+tuple(h[1:]) for h in holes]
    if pic: u = c.sheet.uv[pic]; S = A(*c.sheet.size_m[pic]); m = max(1, *((hi-lo)/S)); uv = (*lo, *(lo+S*m), *u)
    B = shapely.boundary(Polygon(o)); e = .003; g0 = g; slope = lambda x, y: np.clip(np.sqrt(1+((g0(x+e, y)-g0(x-e, y))/2/e)**2+((g0(x, y+e)-g0(x, y-e))/2/e)**2), 1, 2.6); d = lambda x, y: puff*(1-np.exp(-shapely.distance(shapely.points(x, y), B)/.022)) if puff else 0
    c.add(part, plate(o, depth, bevel, holes, seg, uv, np.linspace(lo[0], hi[0], nx+1)[1:-1], np.linspace(lo[1], hi[1], ny+1)[1:-1], bend=lambda x, y: g(x, y)+lift*slope(x, y)+d(x, y)), col, fr, crease, **k); return o*sg
def outline(T, ax, grow=.004, tidy=.002, holes=False):
    """The outline of a skin as seen along an axis, a little larger."""
    a, b, _ = AXES[ax]; g = unary_union([Polygon(t[:, [a, b]]).buffer(1e-4) for t in T]).buffer(grow+.004).buffer(-.004).simplify(tidy); g = max(getattr(g, 'geoms', [g]), key=lambda q: q.area); q = lambda e: np.array(Polygon(np.array(e.coords)).exterior.coords)[:-1]; ccw = lambda o: o if Polygon(o).exterior.is_ccw else o[::-1]; o = ccw(q(g.exterior)); return (o, [ccw(q(e)) for e in g.interiors if Polygon(e).area > 2e-4]) if holes else o
def few(P, tol=.0009):
    if len(P) < 3: return P
    a, b = P[0], P[-1]; d = b-a; l = float(np.linalg.norm(d)); q = np.linalg.norm(np.cross(P-a, d), axis=1)/l if l > 1e-6 else np.linalg.norm(P-a, axis=1); i = int(q.argmax()); return np.r_[few(P[:i+1], tol)[:-1], few(P[i:], tol)] if q[i] > tol and 0 < i < len(P)-1 else P[[0, -1]]
def seam(c, P, part='Hard', col=(17, 17, 18), r=.0011, up=(0, 1, 0), closed=False): P = np.asarray(P, float); P = few(np.r_[P, P[:1]])[:-1] if closed else few(P); c.add(part, tube(P, r, 3, up, closed=closed, caps=False), col)
def sewn(c, part, P, up, col=THREAD, step=.0095, w=.0011):
    """Single stitches along a line on cloth."""
    P = np.asarray(P, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; at = lambda t: np.stack([np.interp(t, s, P[:, i]) for i in range(3)], -1)
    for t in np.arange(step/2, s[-1], step): a, b = at(t-.0032), at(t+.0032); c.add(part, bar(.0064, w, .0008, faces='F'), col, Fr((a+b)/2, b-a, np.cross(up, b-a)))
def pdisc(c, name, R, n=32): u = c.sheet.uv[name]; V, F = disc(circle(R, n)); return V, F, np.stack([(u[0]+u[2])/2+V[:, 0]/R*(u[2]-u[0])/2*.985, (u[1]+u[3])/2+V[:, 1]/R*(u[3]-u[1])/2*.985], 1)
def to(g, v): P, F = g[0], g[1]; return g if (np.cross(P[F[:, 1]]-P[F[:, 0]], P[F[:, 2]]-P[F[:, 0]]).sum(0)*np.asarray(v, float)).sum() > 0 else flip(g)

# ---------------------------------------------------------------- 1. dash
def slats(c, f, w, h, n):
    """Thin level slats before upright ones, a little tab."""
    c.add('Hard', disc(rect(w, h, .004, 2), -.024), (9, 9, 10), f); c.add('Hard', recess(rect(w, h, .004, 2), .024, 0, back=False), (14, 14, 15), f)
    for i in range(n): c.add('Hard', bar(w-.001, .0030, .012, faces='FUD'), (37, 37, 40), f.at(0, h*((i+.5)/n-.5), .0015).turn('x', -10))
    for x in np.linspace(-w/2, w/2, 6)[1:-1]: c.add('Hard', bar(.0016, h, .005, faces='FLR'), (19, 19, 21), f.at(x, 0, -.0125))
    c.add('Hard', key(.020, .0085, .006, .0014), (30, 30, 33), f.at(0, h*.5/n, .0050))
def dash(c, O):
    O.take(c, 'Hard', DASH, 'T0', much=.10, where=lambda m, n: m[:, 2] < -.55); O.take(c, 'Suede', POST, 'T0', 'T6', 'T7', where=lambda m, n: m[:, 2] >= -.55); O.take(c, 'Suede', POST, 'T6', 'T7', where=lambda m, n: m[:, 2] < -.55)
    O.take(c, 'Hard', (33, 33, 36), '113'); O.take(c, 'Hard', DARK, '61', '2', '167'); O.take(c, 'Hard', FRAME, '24', much=.05, where=lambda m, n: ~((m[:, 2] < -.628) & (m[:, 1] > .086) & (m[:, 1] < .141) & (np.abs(m[:, 0]-.0035) < .113))); O.take(c, 'Hard', LOW, '0', '163', where=lambda m, n: ~((m[:, 2] < -.646) & (m[:, 1] > .092) & (m[:, 1] < .143) & (np.abs(m[:, 0]) > .600) & (np.abs(m[:, 0]) < .668))); O.take(c, 'Hard', LOW, '17', '18', '29', '87', '100')
    O.used |= {'90', '102', '158', '161', '171', '178'}
    for s in (-1, 1): O.used |= set(O.within((-.14, .075, -.70), (.14, .155, -.605)))|set(O.within((s*.632-.065, .07, -.70), (s*.632+.065, .16, -.606)))
    for x in (-.0585, .0655): slats(c, Fr.look((x, .1130, -.6230), (0, .06, 1)), .108, .061, 6)
    for s in (-1, 1): slats(c, Fr.look((s*.6350, .1165, -.6420), (-s*.16, .06, 1)), .078, .058, 6)
    for x, w in ((.0025, .276), (-.632, .136), (.632, .136)): c.add('Hard', disc(rect(w, .080, .004, 2)), (9, 9, 10), Fr((x, .1140, -.6560)))              # dark wall behind the vents: without it the sky shows through the dash
    for n, x, w in (('defog', .055, .033), ('hazard', .100, .033)): picture(c, n, Fr((x, .0600, -.5950)), w, .0110, .0015, .004, .001)
    f = Fr((.6085, .0070, -.5985)); add = c.add; add('Hard', plate(rect(.120, .0460, .004, 2), .006, .0015), (20, 20, 22), f)
    for i, k in enumerate((0, 1, 0, 2)): picture(c, 'sw%d' % k, f.at(-.0435+i*.029, 0, .0045), .0265, .0390, .002, .006, .0012)
    O.take(c, 'Hard', LOW, '159')

# ---------------------------------------------------------------- 2. the dials
DIAL = Fr.look((.3585, .1385, -.6890), (0, .306, .952))
def dials(c, O):
    add, D = c.add, DIAL; p = O.pick('122').reshape(-1, 3); q = D.inv(p)[:, :2]; o = np.array(Polygon(np.array(shapely.MultiPoint(q).convex_hull.exterior.coords)).simplify(.0008).exterior.coords)[:-1]; o = o if Polygon(o).exterior.is_ccw else o[::-1]; o = np.clip(o, [-PW/2+.001, -PH/2+.001], [PW/2-.001, PH/2-.001]); O.used |= {'122', '124'}|set(O.within((.19, .07, -.73), (.53, .20, -.67)))
    add('Detail', plate(o, .004, 0, uvbox=(-PW/2, -PH/2, PW/2, PH/2, *c.sheet.uv['plate'])), fr=D, keep=True)
    for (x, y, R), n in ((REV, 'rev'), (SPD, 'spd'), (FUE, 'fue'), (TMP, 'tmp')): add('Dials', pdisc(c, n, R-.0008, 44 if R > .03 else 28), fr=D.at(x, y, .0040), keep=True); add('Hard', lathe([(R-.0012, .0046), (R-.0004, .0058), (R+.0012, .0050), (R+.0018, 0)], 44 if R > .03 else 28), (15, 15, 17), D.at(x, y))
    nd = dict(rpm=(*REV[:2], .0370, -137), speed=(*SPD[:2], .0320, -134), fuel=(FUE[0]+.0090, FUE[1]-.0065, .0170, -91), waterCH=(TMP[0]+.0090, TMP[1]-.0065, .0170, -91)); needles = {}
    for n, (x, y, L, a) in nd.items():
        big = L > .02; z, w, k = (.0098, .0013, .0076) if big else (.0092, .0009, .0066); g = A([-w, -.004, 0], [w, -.004, 0], [w*.45, L, 0], [-w*.45, L, 0]); r = rad(-a); R = A([np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]); V = np.r_[g+[0, 0, .0010], g]; F = np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])
        add('Needle_'+n, (V@R+[x, y, z], F), fr=D, sw='needle', keep=True); add('Hard', shift(lathe([(0, z+.0052), (k*.84, z+.0050), (k, z+.0036), (k, .0042)], 22), x, y, 0), (30, 30, 32), D, keep=True); needles[n] = (x, y, L, a, 0)
    a, b = D([.0530, -.0400, .001]), D([.0640, -.0500, .024]); add('Hard', tube([a, b], .0022, 8), (14, 14, 15)); add('Hard', lathe([(0, .0010), (.0032, .0006), (.0034, -.004)], 10), (20, 20, 22), Fr.look(b, b-a))
    X, Y = lambda x: (x+PW/2)*1000, lambda y: (PH/2-y)*1000
    c.look('gc8Clock', bg=(8, 12, 10), fg=(92, 220, 120), dim=(20, 34, 26), acc=(92, 220, 120)); c.screen('seg', 'gc8Clock', *on_pic(D, PW, PH, X(-.1035), Y(.0368), X(-.0755), Y(.0282)), glass=False)
    c.lamps(D, PW, PH, gap=7.6, left=(X(-.0405), Y(.0450), 8), right=(X(.0480), Y(.0450), 8), high=(X(.0665), Y(.0420), 8), **{k: (X(REV[0]+x), Y(REV[1]+y), 7.2) for k, x, y in (('engine', 0, -.0322), ('hand', .0122, -.0322), ('oil', -.0122, -.0424), ('belt', 0, -.0424), ('battery', .0122, -.0424))})
    c.info.update(needles=needles, dial=D, scales=dict(rpm=('redline', '0:-137,9000:128'), speed=('kmh', '0:-134,180:124'), fuel=('share', '0:-91,1:4'), waterCH=('share', '0:-91,1:4')))

# ---------------------------------------------------------------- 3. stack, console, lever, brake
def stack(c, O):
    add = c.add; O.take(c, 'Hard', FRAME, '26', '30', '46', much=.06); O.take(c, 'Hard', LOW, 'T3', much=.08); O.take(c, 'Hard', (47, 48, 51), '33', '64'); O.take(c, 'Hard', (9, 9, 10), '34', crease=30)
    knobs = ['42', '71', '92']; O.used |= set(O.within((-.09, -.025, -.60), (.098, .040, -.56)))-set(knobs)
    for k, i in enumerate(knobs):
        a, b = O.box[i]; x = (a[0]+b[0])/2; f = Fr.look((x, .0068, -.5795), (0, .25, .97)); add('Detail', pdisc(c, 'clim%d' % k, .0290, 32), fr=f, keep=True); add('Hard', lathe([(.0284, .0004), (.0292, .0014), (.0304, .0008), (.0306, -.0040)], 32), (27, 27, 30), f)
        add('Hard', lathe([(0, .0060), (.0150, .0060), (.0170, .0045), (.0176, -.001)], 28), (26, 26, 29), f); add('Hard', plate(poly([(-.0052, -.0165), (.0052, -.0165), (.0040, .0175), (-.0040, .0175)], .003, 2), .0135, .0022), (31, 31, 34), f.at(0, 0, .0190).turn('z', (28, 0, 40)[k])); add('Detail', bar(.0016, .0080, .0004, faces='F'), fr=f.at(0, 0, .0194).turn('z', (28, 0, 40)[k]).at(0, .0110, 0), sw='white'); O.used.add(i)
    f = Fr.look((-.066, -.1785, -.5710), (0, .22, .97)); O.used |= {'36', '38'}; add('Hard', plate(circle(.0165, 24), .012, .002), (26, 26, 28), f.at(0, 0, .0020)); add('Detail', lathe([(0, .0215), (.0080, .0213), (.0096, .0200), (.0100, .0120), (.0074, .0105), (.0074, .0010)], 22), fr=f, sw='satin')
    O.used.add('53'); f = Fr.look((.0035, -.2235, -.5440), (0, .75, .66)); picture(c, 'plaque', f, .094, .0150, .001, .002, .0006)
    # boot, lever with its red crossed seam
    O.used |= {'70', 'y0', 'x0', 'x1', 'x2', 'x3'}; f = Fr.look((.004, -.2600, -.3790), (0, 1, -.05), (0, 0, -1)); add('Hard', plate(rect(.150, .190, .018, 3), .003, .001), (15, 15, 17), f.at(0, 0, -.0300)); add('Leather', boot(rect(.1180, .1420, .024, 4), (0, -.0480, .0150), .1050, folds=4, wave=.0075, rings=11, n=36), (25, 25, 27), f.at(0, 0, .0020), 70)
    k = Fr(f([0, -.0480, .1040]), f.x, f.y); p = 'GearLever'; add(p, lathe([(0, .0950), (.0110, .0946), (.0165, .0925), (.0210, .0870), (.0228, .0780), (.0220, .0660), (.0190, .0520), (.0160, .0380), (.0145, .0240), (.0142, .0040), (.0150, .0010), (.0150, -.0080)], 26), (28, 28, 30), k, 60); add(p, lathe([(.0150, .0075), (.0180, .0060), (.0180, .0020), (.0150, .0005)], 24), (20, 20, 22), k, 50)
    prof = curve([.004, .024, .038, .052, .066, .078, .087], [.0142, .0145, .0160, .0190, .0220, .0228, .0210])
    for q in np.linspace(.012, .084, 13):
        o = k([0, -float(prof(q))-.0006, q]); n = -k.y
        for a in (38, -38): add(p, bar(.0105, .0014, .0008, faces='F'), (188, 34, 40), Fr.look(o, n, k.z).turn('z', a))
    t = k.at(0, 0, .0972)
    for x0, y0, x1, y1 in ((-.008, -.0055, -.008, .0055), (0, -.0055, 0, .0055), (.008, -.0055, .008, .0055), (-.008, 0, .008, 0)): L = np.hypot(x1-x0, y1-y0); add(p, bar(L+.001 if y0 == y1 else .0011, .0011 if y0 == y1 else L+.001, .0004, faces='F'), (150, 150, 152), t.at((x0+x1)/2, (y0+y1)/2, 0), keep=True)
    c.info.setdefault('moves', {}).update(Lever=dict(part=p, at=f([0, -.030, 0]).round(4).tolist(), axis=[1, 0, 0]))
    # the hand brake on the driver's side
    O.used |= {'79', '86', 'x4'}; a, b = A(.0480, -.2330, -.0050), A(.0410, -.1290, -.2720); d = unit(b-a); L = np.linalg.norm(b-a); g = Fr.look(a, d, (0, 1, 0)); e = np.linspace(0, 2*pi, 18, endpoint=False); ring = lambda t, r, q=1.16: g(np.c_[np.cos(e)*r, np.sin(e)*r*q, np.full(18, t*L)])
    add('Handbrake', loft([ring(t, r) for t, r in ((.19, .0125), (.24, .0130), (.34, .0128), (.42, .0136), (.55, .0142), (.72, .0142), (.88, .0148), (.94, .0140), (.955, .0110))], cap1=True), (28, 28, 30), None, 60); add('Handbrake', loft([ring(t, r, 1) for t, r in ((.95, .0076), (.985, .0076), (1., .0056))], cap1=True), (18, 18, 20), None, 40)
    for t in np.linspace(.30, .92, 34): add('Handbrake', bar(.0046, .0011, .0007, faces='F'), (126, 126, 124), Fr.look(g([0, .0142*1.16+.0010, t*L]), g.y, g.z).turn('z', 24))
    c.info['moves'].update(Handbrake=dict(part='Handbrake', at=a.round(4).tolist(), axis=[1, 0, 0], deg=20)); add('Leather', loft(np.array([ring(t, r, 1.05) for t, r in ((-.06, .0230), (.03, .0225), (.09, .0190), (.14, .0195), (.20, .0165))])), (22, 22, 24), None, 70)
    H = field(O.pick('46'), 'y', (-.060, .06), (-.27, .06), .1, -1, .6, .006); O.used |= set(O.within((-.06, -.27, -.28), (.02, -.17, .07)))
    def on(x, z): s = float(H(x, z+.012)-H(x, z-.012))/.024; return Fr.look((x, float(H(x, z)), z), (0, 1, -s), (0, 0, -1))
    f = on(-.0250, -.141); picture(c, 'mirror_', f.at(0, 0, .0050), .040, .042, .003, .007, .0012); add('Hard', lathe([(0, .0120), (.0050, .0118), (.0062, .0105), (.0060, .0045)], 18), (22, 22, 24), f.at(0, -.0014, 0)); f = on(-.0250, -.078); add('Hard', plate(rect(.050, .046, .003, 2), .006, .001), (30, 30, 32), f.at(0, 0, .0040)); [picture(c, 'sw0', f.at(x, 0, .0082), .0205, .0390, .002, .005, .001) for x in (-.0112, .0112)]

# ---------------------------------------------------------------- 4. wheel, column, pedals
def wheel(c, O):
    add = c.add; tilt = 22; R, G = .1900, .0165; wh = Fr.look((.3533, .1140, -.3975), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); ink = (31, 31, 33)
    half = [(0, .285), (.16, .275), (.30, .240), (.45, .180), (.60, .140), (.60, -.075), (.42, -.082), (.31, -.110), (.215, -.190), (.150, -.310), (.115, -.440), (.112, -.640)]; pad = half[::-1]+[(-x, y) for x, y in half[1:]]
    steering(c, wh, R=R, grip=G, pad=pad, dish=.022, col=ink, padcol=(33, 33, 35), stitch=0, wear=.55, thumb=False, n=60, spokes=((180, .215, .200), (0, .215, .200), (270, .225, .215)))
    zc = -.022+.030+.0050; add('Wheel', lathe([(.0285, zc-.0012), (.0290, zc+.0024), (.0306, zc+.0034), (.0322, zc+.0020), (.0330, zc-.0050)], 36), (24, 24, 26), wh, 40)
    add('Detail', lathe([(.0258, zc+.0018), (.0263, zc+.0030), (.0276, zc+.0032), (.0284, zc+.0018)], 36), fr=wh, sw='satin', tag='wheel'); c.L[-1]['part'] = 'Dials' if False else 'Detail'
    add('Detail', pdisc(c, 'carbon', .0260, 30), fr=wh.at(0, 0, zc+.0018))
    for q in np.r_[np.arange(14, 167, 2.35), np.arange(194, 259, 2.35), np.arange(282, 347, 2.35)]:                  # red crossed seam: one close, even row on the inner edge, turned a little to the driver
        a, w = rad(q), rad(26); rd, tg = wh.x*np.cos(a)+wh.y*np.sin(a), wh.y*np.cos(a)-wh.x*np.sin(a); N = unit(-rd*np.cos(w)+wh.z*np.sin(w)); o = wh([0, 0, 0])+rd*(R-G-G*np.cos(w))+wh.z*G*1.075*np.sin(w)+N*.0016
        for k in (38, -38): add('Wheel', bar(.0086, .0013, .0008, faces='F'), (190, 36, 38), Fr(o, tg, np.cross(N, tg)).turn('z', k), keep=True)
    for q in (-52, 232): a = rad(q); e = np.linspace(0, 2*pi, 14, endpoint=False); rr = R-G+(G*1.0)*np.cos(e); add('Wheel', tube(wh(np.stack([rr*np.cos(a), rr*np.sin(a), G*1.075*np.sin(e)], 1)), .0009, 3, wh.x*np.cos(a+pi/2)+wh.y*np.sin(a+pi/2), closed=True, caps=False), (15, 15, 16))
    dome = lambda x, y: -.022+.030*np.sqrt(np.clip(1-((x/(R*.86))**2+((y+.1*R)/(R*.95))**2), .02, 1))                # the pad's own seams, grey thread
    for s in (-1, 1):
        P = spline([(s*x*R, y*R) for x, y in ((.56, -.052), (.42, -.058), (.30, -.090), (.195, -.180), (.130, -.310), (.094, -.44), (.090, -.60))], 26); P = np.c_[P, dome(P[:, 0], P[:, 1])+.0008]
        for a, b in zip(P[:-1], P[1:]): m, d = (a+b)/2, b-a; add('Wheel', bar(np.linalg.norm(d)*.62, .0010, .0007, faces='F'), (112, 110, 104), Fr(wh(m), wh.x*d[0]+wh.y*d[1]+wh.z*d[2], wh.y*d[0]-wh.x*d[1]))
    O.take(c, 'Hard', LOW, '134', '133', '143', much=.05); O.take(c, 'Hard', DARK, '135')
    for part, box_, pic, x in (('StalkWipe', ((.12, .06, -.54), (.30, .125, -.44)), 'st_wipe', 1), ('StalkTurn', ((.42, .06, -.54), (.60, .125, -.44)), 'st_light', -1)):
        ids = O.within(*box_); O.take(c, part, (24, 24, 26), *ids); p = O.pick(*ids).reshape(-1, 3); i = np.argsort(p[:, 0]*x)[-8:]; q = p[i].mean(0); c.info.setdefault('moves', {})[part] = dict(part=part, at=q.round(4).tolist(), axis=wh.z.round(4).tolist())
        xm = p[:, 0].min()+.052 if x > 0 else p[:, 0].max()-.052; w = p[np.abs(p[:, 0]-xm) < .018]; o = A(xm, w[:, 1].mean(), w[:, 2].max()+.0012); f = Fr(o, unit(A(1, x*-.17, 0))).at(0, 0, .0010)                     # the marks belong to the stalk: it moves
        for u_, v_, w_, h_, k in (((-.011, 0, .0050, .0008, 40), (-.011, 0, .0050, .0008, -40), (.004, .0022, .0140, .0007, 0), (-.001, -.0012, .0007, .0030, 0), (.004, -.0012, .0007, .0030, 0), (.009, -.0012, .0007, .0030, 0)) if x > 0 else ((.010, .0020, .0045, .0007, 0), (.010, 0, .0045, .0007, 0), (.010, -.0020, .0045, .0007, 0), (.0062, 0, .0008, .0050, 0), (-.006, .0016, .0100, .0007, 0), (-.006, -.0016, .0060, .0007, 0))): add(part, bar(w_, h_, .0004, faces='F'), (196, 197, 198), f.at(u_, v_).turn('z', k), keep=True)
    f = Fr.look((.4400, .0190, -.5440), (.25, .25, 1)); O.used.add('148'); add('Hard', lathe([(.0205, .0085), (.0235, .0070), (.0245, .0010), (.0245, -.040)], 24), LOW, f, 40); add('Hard', disc(circle(.0206, 20), .0080), (17, 17, 19), f); add('Detail', lathe([(0, .0125), (.0085, .0125), (.0100, .0112), (.0102, .0070)], 18), fr=f, sw='satin'); add('Detail', bar(.0024, .0180, .0220, faces='FLRUD'), fr=f.at(0, 0, .0330).turn('z', -18), sw='satin'); add('Hard', bar(.0070, .0270, .0220, .0025), (19, 19, 21), f.at(0, 0, .0520).turn('z', -18))
    c.info.update(wheel=wh.o.tolist(), tilt=tilt)
def pedals(c, O):
    O.used |= set(O.within((.22, -.45, -1.02), (.63, -.05, -.70)))
    for part, n, w, h, top in (('Pedal_Clutch', '141', .062, .066, (.335, -.10, -.88)), ('Pedal_Brake', '150', .062, .066, (.470, -.10, -.88))):
        a, b = O.box[n]; m = (a+b)/2; pedal(c, part, Fr.look(m+[0, 0, .012], (0, .62, .78)), w, h, 5, top, (30, 30, 32))
    a, b = O.box['160']; pedal(c, 'Pedal_Gas', Fr.look((a+b)/2+[0, 0, .012], (0, .62, .78)), .046, .125, 8, (.588, -.12, -.88), (30, 30, 32)); a, b = O.box['125']; pedal(c, 'Hard', Fr.look((a+b)/2+[0, .008, .012], (0, .66, .75)), .058, .150, 9, None, (27, 27, 29))

# ---------------------------------------------------------------- 5. seats
def skin(c, O, i, lift=.0046, wall=.007):
    """The old cloth itself, lifted along its own round normals: one blue piece from the back of the cushion over its front edge, no joint."""
    p, n = O.p[i], unit(O.n[i]); u, S = c.sheet.uv['blue'], c.sheet.size_m['blue']; k = np.round(p.reshape(-1, 3), 4); _, w = np.unique(k, axis=0, return_inverse=True); w = w.ravel(); N = np.zeros((w.max()+1, 3)); np.add.at(N, w, n.reshape(-1, 3)); n = unit(N)[w].reshape(p.shape); q = p+n*lift; T = w.reshape(-1, 3)
    a = np.stack([q[..., 0], q[..., 2]+q[..., 1]], -1); lo = a.reshape(-1, 2).min(0); m = max(1, *(np.ptp(a.reshape(-1, 2), axis=0)/S/.94)); a = (a-lo)/(A(*S)*m)+.03; uv = np.stack([u[0]+a[..., 0]*(u[2]-u[0]), u[1]+a[..., 1]*(u[3]-u[1])], -1)
    E = {}; [E.setdefault((x[j], x[(j+1) % 3]), (f, j)) for f, x in enumerate(T) for j in range(3)]; rim = [(f, j, (j+1) % 3) for (x, y), (f, j) in E.items() if (y, x) not in E]; P, M, V = [q], [n], [uv]
    for f, i0, i1 in rim: a0, a1, b0, b1 = q[f, i0], q[f, i1], q[f, i0]-n[f, i0]*wall, q[f, i1]-n[f, i1]*wall; g = np.array([[a1, a0, b0], [a1, b0, b1]]); P.append(g); z = unit(np.cross(g[0, 1]-g[0, 0], g[0, 2]-g[0, 0])); M.append(np.broadcast_to(z, g.shape)); V.append(np.array([[uv[f, i1], uv[f, i0], uv[f, i0]], [uv[f, i1], uv[f, i0], uv[f, i1]]]))
    c.raw('Detail', np.concatenate(P), (255, 255, 255), tag='skin', n=np.concatenate(M)); c.L[-1]['uv'] = np.concatenate(V)
def shell(c, O, *i):
    """The back of a front seat (the old seats had none: from the bench one looked through them): the seat's own outline and opening, closed from behind, a little round."""
    T = O.pick(*i); V = T.reshape(-1, 3); o, hs = outline(T, 'z', -.004, .003, holes=True); B = np.concatenate([shapely.get_coordinates(shapely.segmentize(Polygon(q).exterior, .025)) for q in [o]+hs]); d = np.linalg.norm(V[None, :, :2]-B[:, None], axis=2); z = np.array([V[q < .026, 2].max() if (q < .026).any() else V[q.argmin(), 2] for q in d])
    x0, x1, y0, y1 = o[:, 0].min(), o[:, 0].max(), o[:, 1].min(), o[:, 1].max(); X, Y = np.arange(x0-.02, x1+.03, .012), np.arange(y0-.02, y1+.03, .012); g, h = np.meshgrid(X, Y, indexing='ij'); Q = np.stack([g, h], -1).reshape(-1, 2); f = griddata(B, z, Q); f = np.where(np.isnan(f), griddata(B, z, Q, 'nearest'), f).reshape(g.shape); f = gaussian_filter(f, 2.2, mode='nearest')
    t, _ = Tree(T).hit(np.c_[Q, np.full(len(Q), .7)], np.tile([0, 0, -1.], (len(Q), 1)), 9); s = np.where(np.isfinite(t), .7-np.where(np.isfinite(t), t, 0), -9).reshape(g.shape); L = shapely.MultiLineString([np.r_[q, q[:1]] for q in [o]+hs]); e = shapely.distance(shapely.points(Q), L).reshape(g.shape); f = gaussian_filter(np.maximum(f+.026*(1-np.exp(-e/.05)), s+.009), 1., mode='nearest'); rim = gaussian_filter(np.maximum(f, maximum_filter(s, 3)+.008), .6, mode='nearest'); s = gaussian_filter(maximum_filter(np.where(s > -1, s, f-.03), 5), 1.5, mode='nearest')          # the rim stays tight on the seat, only the middle is smoothed
    for _ in range(12): f = np.maximum(gaussian_filter(f, 2., mode='nearest'), s+.008)
    w = np.exp(-(e/.035)**2); f = w*rim+(1-w)*gaussian_filter(f, 1., mode='nearest'); I = RegularGridInterpolator((X, Y), f, bounds_error=False, fill_value=None)
    c.add('Suede', plate(o, .045, .007, [(q, .045, .005) for q in hs], 2, None, np.linspace(x0, x1, 11)[1:-1], np.linspace(y0, y1, 17)[1:-1], bend=lambda x, y: I(np.stack(np.broadcast_arrays(x, y), -1).reshape(-1, 2)).reshape(np.shape(x))), BLACK, Fr((0, 0, 0), (1, 0, 0), (0, 1, 0)), 60)
def seats(c, O):
    for s, back, cu, cb, cc in ((1, 'T4', 'T5', 'C3', 'C2'), (-1, 'T1', 'T2', 'C1', 'C0')):
        X = s*.3475; O.take(c, 'Suede', BLACK, back, cu, much=.06); O.used |= {cb, cc}; x0 = sorted((X-.27, X+.27)); B = field(O.pick(back, cb), 'z', x0, (-.29, .49), -.12, 1, .8, .009); C = field(O.pick(cu, cc), 'y', x0, (-.32, .20), .20, -1, .8, .009)
        o = outline(O.pick(cb), 'z'); lay(c, 'Detail', 'seat', B, o, .0042, .010, .003, 'blue', nx=6, ny=12, puff=.0025); m = o.mean(0); r = m+(o-m)*[1.075, 1.02]; r = r[r[:, 1] > -.23]; r = r[np.argsort(np.arctan2(r[:, 0]-m[0], r[:, 1]+.4))]; sew = lambda P: sewn(c, 'Suede', np.c_[P, B(P[:, 0], P[:, 1])-.0014], (0, 0, -1)); sew(r)
        up = poly([(X-.104, .122), (X+.104, .122), (X+.098, .200), (X+.090, .250), (X-.090, .250), (X-.098, .200)], [.004, .004, .02, .012, .012, .02], 3); lay(c, 'Detail', 'seat', B, up, .0042, .008, .003, 'blue', nx=6, ny=5, puff=.0015); a = np.linspace(X-.104, X+.104, 14); sew(np.c_[a, np.full(14, .114)])
        skin(c, O, cc); o = outline(O.pick(cc), 'y'); m = o.mean(0); shell(c, O, back, cb)
        for q in (-1, 1): e = o[(np.sign(o[:, 0]-m[0]) == q) & (o[:, 1] > -.27) & (o[:, 1] < .12)]; e = e[np.argsort(e[:, 1])]+[q*.009, 0]; sewn(c, 'Suede', np.c_[e[:, 0], C(e[:, 0], e[:, 1])+.0014, e[:, 1]], (0, 1, 0)) if len(e) > 1 else None
        # black side cover with its levers on the door's side, rails, buckle
        f = Fr.look((X+s*.2660, 0, 0), (s, 0, 0)); o = poly([(-.215, -.385), (.215, -.385), (.240, -.300), (.235, -.215), (.185, -.195), (.120, -.262), (-.020, -.300), (-.200, -.322)], [.02, .02, .03, .035, .035, .05, .06, .02], 3); o = o if s < 0 else (o*[-1, 1])[::-1]; c.add('Hard', plate(o, .030, .006, seg=2), LOW, f.at(0, 0, .0080), 50); k = lambda z, y, d=.0: f([-s*z, y, .0080+d])
        c.add('Hard', sweep(A(k(.185, -.268, .010), k(.140, -.290, .012), (k(.080, -.306, .012)), k(.050, -.306, .010)), rect(.012, .022, .005, 2), f.x), (28, 28, 30), None, 50); c.add('Hard', lathe([(0, .0040), (.0200, .0036), (.0240, 0), (.0245, -.006)], 22), (33, 33, 36), Fr.look(k(.200, -.245), f.z))
        if s > 0:
            for z in (-.150, -.060): c.add('Hard', lathe([(0, .0200), (.0180, .0195), (.0205, .0170), (.0215, 0)], 18), (28, 28, 30), Fr.look(k(z, -.350), f.z), 35)
        for x in (-.17, .17): c.add('Hard', bar(.034, .500, .075, faces='FUDLR'), (22, 22, 24), Fr((X+x, -.3850, -.0300), (1, 0, 0), (0, 0, -1)))
        c.add('Hard', bar(.44, .40, .010, faces='FUDLR'), (20, 20, 22), Fr((X, -.3480, -.030), (1, 0, 0), (0, 0, -1))); c.add('Hard', tube(A(*[(X+x, y, z) for x, y, z in ((-.150, -.392, -.20), (-.150, -.398, -.285), (-.130, -.399, -.305), (.130, -.399, -.305), (.150, -.398, -.285), (.150, -.392, -.20))]), .0065, 8), (20, 20, 22))
        q = A(X-s*.2620, -.2250, .1500); g = Fr.look(q, (0, .35, -1)); c.add('Hard', rbox(.024, .085, .017, .004), (19, 19, 21), g); c.add('Detail', key(.017, .024, .003, .0008), fr=Fr.look(g([0, .0430, 0]), g.y, -g.z), sw='red')
class Wrap:
    """A line (z, y): a flat piece (x, y = minus the way along the line, z = out) bent over it."""
    def __init__(s, P):
        from scipy.interpolate import CubicSpline
        P = A(*P); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; q = CubicSpline(t, P)(np.linspace(0, t[-1], 400)); s.s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; s.q = q; d = unit(np.gradient(q, axis=0)); s.n = np.stack([-d[:, 1], d[:, 0]], 1); s.L = s.s[-1]
    def __call__(s, V): V = np.asarray(V, float); k = -V[..., 1]; p, n = [np.stack([np.interp(k, s.s, q[:, i]) for i in (0, 1)], -1) for q in (s.q, s.n)]; p = p+unit(n)*V[..., 2:3]; return np.stack([V[..., 0], p[..., 1], p[..., 0]], -1)
def bench_(c, O):
    """Two blue places, black between, raised head humps, over the crude old bench."""
    u_, S = c.sheet.uv['blue'], c.sheet.size_m['blue']; B = Wrap([(.885, -.262), (.925, -.200), (.975, -.080), (1.025, .040), (1.072, .150), (1.098, .215), (1.128, .258), (1.170, .292), (1.215, .300), (1.262, .286)]); D = Wrap([(.930, -.2560), (.850, -.2480), (.740, -.2360), (.620, -.2200), (.540, -.2130), (.490, -.2230), (.462, -.2550), (.452, -.3000), (.462, -.3600), (.480, -.4400)])
    xs = (-.49, -.40, -.335, -.27, -.18, -.09, 0, .09, .18, .27, .335, .40, .49); part = lambda W, V, puff: W(np.c_[V, puff(V[:, 0], -V[:, 1])])
    for W, wid, tp, puff in ((B, ((0, .20, .36), (.722, .706, .655)), .405, lambda x, k: .014*np.sqrt(np.clip(1-((np.abs(x)-.335)/.21)**2, 0, 1))*np.sin(np.clip(k/.46, 0, 1)*pi)**.5), (D, ((0, .15, .30, .60), (.660, .672, .676, .676)), .430, lambda x, k: .012*np.sqrt(np.clip(1-((np.abs(x)-.335)/.22)**2, 0, 1))*np.sin(np.clip(k/.60, 0, 1)*pi)**.5)):
        kk = np.linspace(0, W.L, 17)[1:-1]; out = A((-.68, -W.L), (.68, -W.L), (.68, 0), (-.68, 0))
        if W is B: m = [poly([(s*.335-.182, -.004), (s*.335-.158, -tp+.03), (s*.335-.130, -tp), (s*.335+.130, -tp), (s*.335+.158, -tp+.03), (s*.335+.182, -.004)][::-1], [.004, .10, .03, .03, .10, .004], 4) for s in (-1, 1)]
        else: m = [poly([(s*.335-.182, -.004), (s*.335-.190, -.25), (s*.335-.200, -.40), (s*.335-.120, -tp), (s*.335+.120, -tp), (s*.335+.200, -.40), (s*.335+.190, -.25), (s*.335+.182, -.004)][::-1], [.004, .1, .05, .06, .06, .05, .1, .004], 4) for s in (-1, 1)]
        m = [q if Polygon(q).exterior.is_ccw else q[::-1] for q in m]; nar = lambda V: np.c_[np.clip(V[:, 0], -np.interp(-V[:, 1], *wid), np.interp(-V[:, 1], *wid)), V[:, 1]]; look = (0, .5, -1)
        V, F = fill(cuts(out, xs, -kk), [cuts(q, xs, -kk) for q in m], xs, -kk); c.add('Suede', to((part(W, nar(V), puff), F), look), BLACK, None, 60)
        for q in m:
            q = cuts(q, xs, -kk); V, F = fill(q, (), xs, -kk); a = (V-V.min(0))/[S[0], S[1]]; c.add('Detail', to((part(W, V, puff), F, np.stack([u_[0]+(.03+a[:, 0])*(u_[2]-u_[0]), u_[1]+(.03+a[:, 1])*(u_[3]-u_[1])], 1)), look), crease=60); seam(c, part(W, q, puff)+[0, .0004, -.0004], 'Suede', (17, 17, 18), .0015, (1, 0, 0), True)
            if W is B: a = np.linspace(-.118, .118, 9)+q[:, 0].mean(); seam(c, part(W, np.c_[a, np.full(9, -tp+.055)], puff)+[0, .0003, -.0005], 'Suede', (15, 40, 84), .0011)
    for s in (-1, 1):                                                                        # head humps grow out of the top
        O.used |= {'R1', 'R2'}; R = []
        for y, w, z0, z1 in ((.225, .345, 1.090, 1.290), (.270, .340, 1.112, 1.288), (.310, .330, 1.135, 1.282), (.345, .312, 1.152, 1.272), (.362, .290, 1.166, 1.256), (.367, .240, 1.182, 1.240)): o = rect(w, z1-z0, min(.032, (z1-z0)*.45), 3); R.append(np.stack([o[:, 0]+s*.335, np.full(len(o), y), -o[:, 1]+(z0+z1)/2], 1))
        c.add('Suede', loft(np.array(R), cap1=True), BLACK, None, 60)
    for x, k in ((-.055, 1), (.055, 1), (.105, 0)): g = Fr.look((x*1.3, -.1780, .8400), (0, .75, -1)); c.add('Hard', rbox(.024, .062, .016, .004), (19, 19, 21), g); c.add('Detail', key(.016, .020, .003, .0008), fr=Fr.look(g([0, .0315, 0]), g.y, -g.z), sw='red')

# ---------------------------------------------------------------- 6. roof, pillars, floor, belts
def body(c, car, O):
    add = c.add; O.take(c, 'Suede', POST, 'R0', much=.05, where=lambda m, n: ~((np.abs(n[:, 0]) < .9*np.linalg.norm(n, axis=1)) & (m[:, 2] > .44) & (m[:, 2] < 1.215) & (m[:, 1] < .30) & ~((m[:, 1] > .19) & (np.abs(m[:, 0]) > .59)))); O.take(c, 'Carpet', CARPET, 'F0', much=.10); O.take(c, 'Suede', (47, 47, 50), '15', '99'); O.take(c, 'Hard', LOW, '22', '112')
    O.used |= set(O.within((-.09, .59, -.18), (.09, .66, -.05))); f = Fr.look((0, .6090, -.1160), (0, -1, .36), (0, 0, -1)); add('Hard', plate(rect(.150, .098, .014, 3), .016, .004), (50, 50, 53), f); add('Detail', key(.052, .040, .005, .0015, r=.006), fr=[f.at(x, .020, .0045) for x in (-.034, .034)], sw='lamp'); add('Hard', key(.022, .015, .005, .0012), (30, 30, 32), [f.at(x, -.026, .0045) for x in (-.034, .034)]); O.take(c, 'Hard', LOW, '69'); O.used |= {'25', '28', '73', '74'}
    c.mirror(Fr.look((0, .5010, -.2900), (.30, -.05, 1)), w=.240, h=.066, d=.034, stem=(0, .585, -.232), part='Detail')
    G = car.P['SeeThrough_Window']; l = comps(G); [c.glass_band(G[l == i], .013, side=.018, off=.0062) for i in np.unique(l) if abs(G[l == i].reshape(-1, 3).mean(0)[0]) < .1]
    for s in (-1, 1):
        W = field(O.pick('R0'), 'x', (.50, 1.06), (-.16, .20), s*.2, s, .8); lay(c, 'Detail', 'right' if s > 0 else 'left', W, poly([(.590, .150), (.600, .030), (.660, -.045), (.860, -.050), (.915, .010), (.905, .110), (.860, .158)], [.02, .05, .05, .05, .05, .05, .03], 4), .0032, .010, .003, 'blue', nx=6, ny=4, puff=.004)
        # front belt: ring high on the pillar, down behind the seat's shoulder to the sill
        T = Tree(O.pick('T0', 'T6', 'T7', 'R0', 'F0')); wall = lambda y, z: s*(.2+float(T.hit(A([s*.2, y, z]), A([s, 0, 0]), 9)[0][0])); y = A(.375, .25, .10, -.05, -.20, -.33); z = np.linspace(.482, .472, 6); x = np.array([wall(a, b) for a, b in zip(y, z)]); x = np.where(np.isfinite(x) & (np.abs(x) < .74), np.abs(x), .685); x = s*(np.minimum.accumulate(x[::-1])[::-1]-.016)
        way = np.stack([x, y, z], 1); n = A(-s, 0, -.35); belt(c, way, nrm=n, col=(58, 56, 54)); f = Fr.look(way[0]+[0, .012, 0], n); add('Hard', rbox(.060, .056, .020, .007, 1), (30, 30, 32), f); t = A(np.interp(.055, y[::-1], x[::-1]), .055, np.interp(.055, y[::-1], z[::-1]))
        g = Fr.look(t+unit(n)*.0085, n); add('Hard', rbox(.056, .022, .012, .0035), (18, 18, 20), g); add('Detail', plate(rect(.024, .040, .004, 2, 0, -.030), .0030, .0008), fr=g.at(0, 0, .0010), sw='satin')
        # rear belt: guide on the rear pillar, over the bench's shoulder
        way = A((s*.560, .392, 1.150), (s*.553, .300, 1.105), (s*.545, .180, 1.035), (s*.538, .040, .980), (s*.530, -.100, .930), (s*.525, -.235, .880)); belt(c, way, nrm=(0, .3, -1), col=(74, 74, 77)); add('Hard', rbox(.070, .040, .060, .012, 1), (34, 34, 36), Fr(way[0]+[0, .006, .032])); g = Fr.look((s*.5375, .030, .9680), (0, .35, -1)); add('Hard', rbox(.054, .022, .010, .003), (18, 18, 20), g); add('Detail', plate(rect(.024, .036, .004, 2, 0, -.028), .003, .0008), fr=g, sw='satin')
    bd = lambda part, a, look, col=(24, 24, 26): add(part, to(grid(A(*a)), look), col)              # dark boards behind the slits: footwell ends, door front edges, beside the bench, window sills
    for s in (-1, 1):
        D = 'Door_%s.Hard' % ('R' if s > 0 else 'L'); bd('Carpet', [[(s*x, y, z) for x in (.49, .57, .66)] for y, z in ((-.38, -.941), (-.19, -.905), (-.04, -.875))], (0, 0, 1), (30, 30, 32))
        bd('Hard', [[(s*x, y, -.8060) for x in (.69, .73, .770)] for y in (-.50, -.35, -.20)], (0, 0, 1)); bd('Suede', [[(s*.6915, y, z) for z in (.85, .95, 1.05)] for y in (-.33, -.22, -.11)], (-s, 0, 0), POST)
        bd('Hard', [[(s*(x-.0055), y+q, z) for x, y, z in ((.7205, .226, .575), (.715, .231, .76), (.710, .235, .90), (.7045, .240, 1.045))] for q in (-.012, .004)], (-s, 0, 0)); bd(D, [[(s*x, y, z) for x, z in ((.722, -.752), (.742, -.743))] for y in (.125, .172)], (-s*.5, .2, .85))
    bd('Hard', [[(x, y, .2550) for x in (-.076, .0015, .079)] for y in (-.44, -.29, -.136)], (0, 0, 1), LOW)                # the console's end, seen from the bench
    H = field(O.pick('F0'), 'y', (-.62, .62), (-.80, .46), -.10, -1, .6, .012, hide=[(-.17, .17, -.9, .5)])
    for x, z0, z1, w in ((-.385, -.700, -.270, .380), (.385, -.700, -.270, .380)): lay(c, 'Carpet', 'top', H, rect(w, z1-z0, .050, 3, x, (z0+z1)/2), .0085, .008, .003, col=MAT, nx=6, ny=8)
    for s in (-1, 1): S = Tree(O.pick('F0')); xx, zz = (.652, .664, .676, .688), np.linspace(-.42, .30, 6); add('Detail', to(grid(np.array([[[s*x, .1-float(S.hit(A([s*x, .1, z]), A([0, -1, 0]), 9)[0][0])+.0064, z] for x in xx] for z in zz])), (0, 1, 0)), sw='satin')

# ---------------------------------------------------------------- 7. doors
def door(c, car, O, s):
    D, d = ('Door_R', 'R') if s > 0 else ('Door_L', 'L'); how = 'right' if s > 0 else 'left'; H, V = D+'.Hard', D+'.Detail'; O.take(c, H, LOW, d+'t0', d+'d0', much=.08); g = [i for i in O.box if i.startswith(d+'d') and i != d+'d0']
    big = [i for i in g if O.box[i][0][1] > -.01]; O.take(c, H, (31, 31, 34), *big); O.take(c, H, (26, 26, 28), *[i for i in g if i not in big])
    X = field(O.pick(d+'t0', d+'c0'), 'x', (-.56, .32), (-.07, .15), s*.4, s, .7, .008); o, hs = outline(O.pick(d+'c0'), 'x', .006, .0012, holes=True); lay(c, V, how, X, o, .0032, .009, .003, 'blue', nx=9, ny=4, puff=.003, holes=[(inset(h, -.008), .004, .001) for h in hs])
    for i in (d+'g0', d+'g1'):
        o = outline(O.pick(i), 'x', .0005); lo, hi = o.min(0), o.max(0); Y = field(O.pick(i), 'x', (lo[0]-.01, hi[0]+.01), (lo[1]-.01, hi[1]+.01), s*.4, s, .5, .006); lay(c, V, how, Y, o, .0008, .004, .001, 'mesh', nx=4, ny=4); O.used.add(i)
    sw = [i for i in g if O.box[i][1][1] < -.04 and O.box[i][0][1] > -.07]; b = O.box[max(sw, key=lambda i: np.ptp(A(*O.box[i]), 0)[2])]
    f = Fr.look((s*(abs(b[0][0]+b[1][0])/2), b[1][1]+.0008, -.449), (0, 1, 0), (0, 0, -1)); picture(c, 'win', f.at(0, 0, .0030), .024, .044, .003, .006, .0014, V)

def foot(c, car):
    """Left door, lower rear corner: two hidden triangles of door metal would get a rubber skin (build.py, seal) whose corner stands 3 mm out of the body. Covered by a slightly smaller piece they get none."""
    p = car.P['DL__Body_Paint_p1']; n = unit(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])); m = (np.abs(p-A(-.7702, -.4445, .3962)).max(2) < .001).any(1) & (n@unit(A(-.82, .53, -.15)) > .97); q = p[m]; assert len(q) == 2, 'the door metal has changed'; mid = q.mean(1, keepdims=True); c.raw('Door_L.Hard', mid+(q-mid)*.90+n[m][:, None]*.0050, (17, 17, 19), tag='foot')

def build(car, side=1):
    c = Cabin(ID, side, pictures(Sheet())); c.taken = {}; O = Old(car); dash(c, O); dials(c, O); stack(c, O); wheel(c, O); pedals(c, O); seats(c, O); body(c, car, O); bench_(c, O); [door(c, car, O, s) for s in (1, -1)]; foot(c, car)
    from pathlib import Path; sys.path.append(str(Path(__file__).parent)); from ct9a import thin                      # fewer triangles where the shape does not need them
    tags = [l['tag'] for l in c.L]; [l.update(tag='') for l in c.L]; thin(c, .0005); [l.update(tag=q) for l, q in zip(c.L, tags)]
    eye = [.3533, .420, .060]; hide = ['Paint', 'Trim', 'lining']; no = lambda s: ['Door_%s.' % s, 'D%s__' % s, 'Paint', 'Trim', 'JambCover', 'Cover']
    c.info.update(cover=['Body_JambCover'], room=((-.80, -.46, -1.04), (.80, .75, 1.45), .70), merge=dict(Leather='Hard', Carpet='Suede'), eye=eye, ref=['Body_Base', 'Body_Grille', 'Body_Lamp', 'Body_Lamp2', 'SeeThrough_Lens_Clear'],
        old=['Body_Cabin', 'Body_CabinCloth', 'Body_CabinRear', 'Body_CabinStitch', 'Body_CabinTrim', 'Body_CabinGrille', 'Body_Carpet', 'Body_Leather', 'SteeringWheel_t24', 'SteeringWheel_t24.001', 'SteeringWheel_t24.002', 'SteeringWheel_t24.003', 'SteeringWheel_t24.004'],
        views=dict(eye=dict(eye=eye, down=12, fov=62), left=dict(eye=[.62, .44, .12], at=[-.10, -.02, -.52], fov=60), console=dict(eye=[.30, .46, .16], at=[0, -.10, -.36], fov=55), dash=dict(eye=[0, .44, .28], at=[0, .04, -.60], fov=66), dials=dict(eye=[.3585, .30, -.30], at=[.3585, .135, -.69], fov=46),
            doorR=dict(eye=[.02, .32, -.12], at=[.70, .0, -.20], fov=66), doorL=dict(eye=[.05, .32, -.12], at=[-.70, .0, -.20], fov=66), seats=dict(eye=[0, .44, -.52], at=[0, 0, .5], fov=78), rear=dict(eye=[-.10, .46, .20], at=[.10, .02, 1.0], fov=72), roof=dict(eye=[0, .10, .20], at=[0, .62, -.12], fov=95), feet=dict(eye=[.34, .02, .02], at=[.36, -.27, -.85], fov=62), stack=dict(eye=[.12, .30, -.05], at=[.01, -.06, -.58], fov=48), lever=dict(eye=[.26, .22, .06], at=[0, -.20, -.28], fov=46),
            seatR=dict(eye=[1.35, .50, -.70], at=[.25, 0, .10], fov=46, hide=no('R')), seatL=dict(eye=[-1.35, .50, -.70], at=[-.25, 0, .10], fov=46, hide=no('L')), wheel=dict(eye=[.42, .30, .02], at=[.3533, .10, -.42], fov=52), top=dict(eye=[0, 2.4, .1], at=[0, 0, .1], fov=52, hide=hide), r2=dict(eye=[.95, .42, .14], at=[.10, 0, -.42], fov=62, hide=no('R')), brake=dict(eye=[.45, .30, -.30], at=[0, -.17, .05], fov=48),
            b_R=dict(eye=[.335, .36, .84], at=[.10, .05, -.5], fov=78), b_L=dict(eye=[-.335, .36, .84], at=[-.10, .05, -.5], fov=78), ps=dict(eye=[-.3533, .42, .06], at=[.05, -.12, -.6], fov=75), ps2=dict(eye=[-.3533, .42, .06], at=[-.62, -.25, -.6], fov=75), dr2=dict(eye=[.3533, .42, .06], at=[.62, -.25, -.6], fov=75), m_eye=dict(eye=[.315, .335, .16], at=[.330, .045, -.55], fov=52), belt=dict(eye=[-.1, .40, -.30], at=[.62, .10, .45], fov=56), outR=dict(eye=[2.6, .75, -.5], at=[0, .15, 0], fov=40), outF=dict(eye=[1.1, 1.1, -2.7], at=[0, .2, -.2], fov=40), outB=dict(eye=[1.3, 1.1, 3.0], at=[0, .2, .5], fov=40))); return c
