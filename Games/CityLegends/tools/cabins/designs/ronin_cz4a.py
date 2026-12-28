"""Ronin CZ4A Final (the last rally saloon of 2015, 5-speed manual), the Japanese car: driver on the right, three pedals, no paddles.
Studied 27 and 28 Dec 2026 from photos of right-hand-drive cars (links in the vault note "inside ronin_cz4a"). All numbers in metres.
Shapes: the car's old inside was measured (mirrored to right-hand drive), every new skin is drawn over smooth curves through those measures. No maker's names."""
from kit import *
from car import comps
import sys
from scipy.interpolate import RegularGridInterpolator, griddata
from scipy.ndimage import gaussian_filter
ID = 'ronin_cz4a'
for _m in ('__main__', 'build'):                                                             # moving pieces the kit has no kind for: they borrow a material
    _B = sys.modules.get(_m)
    if _B is not None and hasattr(_B, 'KINDS'):
        for _k, _v in dict(StalkTurn='Hard', StalkWipe='Hard', Handbrake='Leather').items(): _B.KINDS.setdefault(_k, _B.KINDS[_v])
TOP, FACE, LOW, POD, VENT, SEAT, SUEDE, ROOF, CARPET, TUN = (71, 72, 75), (52, 53, 56), (28, 28, 30), (37, 38, 41), (22, 22, 24), (29, 29, 31), (54, 55, 59), (29, 29, 31), (24, 24, 26), (35, 36, 39)
RED, SILVER, WHITE_ = (168, 26, 30), (172, 174, 179), (228, 230, 230)
# the dials on their plate, metres from its middle (.3515, .1085): x, y, radius of the drawn face
RPM, KMH, MID = (-.0890, .0, .0535), (.0890, .0, .0535), (.0, -.0030, .0560, .0760)
PIV = (-.0300, -.0120)                                                                       # the fuel pointer turns about this point: it runs up and down beside its bar

# ---------------------------------------------------------------- measuring the old inside
def islands(p, uv):
    """Loose pieces, joined in place and in the picture."""
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    k = np.concatenate([np.round(p.reshape(-1, 3)/2e-4), np.round(uv.reshape(-1, 2)*4096)], 1).astype(np.int64); _, i = np.unique(k, axis=0, return_inverse=True); i = i.reshape(-1, 3); n = i.max()+1; e = np.concatenate([i[:, :2], i[:, 1:]]); return connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), False)[1][i[:, 0]]
class Old:
    """The old left-hand-drive inside, mirrored: pick(1002, 1061) = its pieces (part number x 1000 + piece)."""
    def __init__(s, car):
        T, I = [], []
        for k, n in [('Body_Cabin_p%d' % i, i*1000) for i in (1, 2, 3, 4)]+[('Body_CabinTile', 7000), ('Body_CabinCarbonTrim', 5000)]: p = car.P[k].copy(); I.append(islands(p, car.UV[k])+n); p[..., 0] *= -1; T.append(p[:, ::-1])
        s.T, s.I = np.concatenate(T), np.concatenate(I)
    def pick(s, *ids): return s.T[np.isin(s.I, ids)]
def at_(I):
    """An interpolator as a plain function of two numbers or lists."""
    def f(x, y): q = np.stack(np.broadcast_arrays(np.asarray(x, float), np.asarray(y, float)), -1); return I(q.reshape(-1, 2)).reshape(q.shape[:-1])
    return f
AXES = dict(z=(0, 1, 2), y=(0, 2, 1), x=(2, 1, 0))                                           # which two coordinates are the picture, which one is the depth
def field(T, ax, u, v, near, to, blur=1., step=.01, hide=(), least=None):
    """How deep the surface T lies, looked at along an axis from `near` towards `to` (+1 or -1): f(u, v). Holes are filled from their surroundings, hide = [(u0, u1, v0, v1)...] is left out and filled too."""
    a, b, d = AXES[ax]; U, V = np.arange(u[0], u[1]+step/2, step), np.arange(v[0], v[1]+step/2, step); g, h = np.meshgrid(U, V, indexing='ij'); O = np.zeros(g.shape+(3,)); O[..., a], O[..., b], O[..., d] = g, h, near; D = np.zeros_like(O); D[..., d] = to
    t, _ = Tree(T).hit(O.reshape(-1, 3), D.reshape(-1, 3), 9); z = np.where(np.isfinite(t), near+to*t, np.nan).reshape(g.shape)
    if least is not None: z = np.where(z*to > least*to, np.nan, z)
    for q in hide: z[(g > q[0]) & (g < q[1]) & (h > q[2]) & (h < q[3])] = np.nan
    ok = np.isfinite(z); P = np.stack([g[ok], h[ok]], 1); q = np.stack([g[~ok], h[~ok]], 1)
    if len(q): f = griddata(P, z[ok], q); z[~ok] = np.where(np.isnan(f), griddata(P, z[ok], q, 'nearest'), f)
    if blur: z = gaussian_filter(z, blur, mode='nearest')
    I = RegularGridInterpolator((U, V), z, bounds_error=False, fill_value=None); return at_(I)
FRONT = Fr((0, 0, 0), (1, 0, 0), (0, 1, 0))                                                  # looked at from the seats: x right, y up, out = back
def up_fr(): return Fr((0, 0, 0), (1, 0, 0), (0, 0, -1))                                     # looked at from above: x right, y = towards the front (-z), out = up
def plane(f, x, y, d=.012):
    """The frame that lies on a front field f(x, y) -> z at one point."""
    zx, zy = (float(f(x+d, y)-f(x-d, y))/2/d, float(f(x, y+d)-f(x, y-d))/2/d); return Fr.look((x, y, float(f(x, y))), (-zx, -zy, 1))
def lay(c, part, f, o, lift=.0, depth=.006, bevel=.002, holes=(), nx=6, ny=4, seg=1, fr=None, **k):
    """A flat outline laid over a field: a panel with a soft edge that follows the surface."""
    o = np.asarray(o, float); lo, hi = o.min(0), o.max(0); sg = -1 if fr is not None else 1; g = plate(o, depth, bevel, holes, seg=seg, xs=np.linspace(lo[0], hi[0], nx+1)[1:-1], ys=np.linspace(lo[1], hi[1], ny+1)[1:-1], bend=lambda x, y: f(x, sg*y)+lift, uvbox=k.pop('uvbox', None)); c.add(part, g, k.pop('col', (255, 255, 255)), fr or FRONT, k.pop('crease', 40), **k)
def ribbon(c, part, P, N, w=.0062, pic='stitch', lift=.0009, **k):
    """A sewn seam: a narrow band with the drawn red stitches along a line P, N = which way the surface looks."""
    P, N = np.asarray(P, float), unit(np.broadcast_to(np.asarray(N, float), np.shape(P))); T = unit(np.gradient(P, axis=0)); S = unit(np.cross(N, T)); A_, B_ = P+S*w/2+N*lift, P-S*w/2+N*lift; u = c.sheet.uv[pic]; L = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]/c.sheet.size_m[pic][0]; V, F, U = [], [], []
    for i in range(len(P)-1):
        a = L[i] % 1; b = min(1., a+L[i+1]-L[i]); a = max(0, b-(L[i+1]-L[i])); n = len(V); V += [A_[i], B_[i], B_[i+1], A_[i+1]]; U += [(u[0]+(u[2]-u[0])*a, u[3]), (u[0]+(u[2]-u[0])*a, u[1]), (u[0]+(u[2]-u[0])*b, u[1]), (u[0]+(u[2]-u[0])*b, u[3])]; F += [(n, n+1, n+2), (n, n+2, n+3)]
    V = np.array(V); F = np.array(F); f = np.cross(V[F[0, 1]]-V[F[0, 0]], V[F[0, 2]]-V[F[0, 0]])@N[0]; c.add(part, (V, F if f > 0 else F[:, ::-1], np.array(U)), fr=None, crease=80, **k)

def to_(g, d):
    """The skin turned so that it looks towards d on the whole; d = a number: a bowl or tube that looks inwards (1) or outwards (-1)."""
    if np.isscalar(d): T = g[0][g[1]]; f = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); return g if ((g[0].mean(0)-T.mean(1))*f).sum()*d > 0 else flip(g)
    f = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]]).sum(0); return g if f@A(*d) > 0 else flip(g)
# ---------------------------------------------------------------- the picture
def grain(p, much=.06, big=.05, seed=5, sx=1.0, sy=1.0):
    """Fine and broad unevenness over what is drawn so far."""
    g = np.random.default_rng(seed); a = np.asarray(p.I[0]).astype(float); q = p.I[0].size; n = lambda w, h: np.asarray(Image.fromarray(g.normal(0, 1, (max(2, int(h)), max(2, int(w)))).astype(np.float32)).resize(q, Image.BICUBIC)); p.I[0] = Image.fromarray(np.clip(a*(1+much*n(p.w/sx, p.h/sy)+big*n(p.w/22+2, p.h/22+2))[..., None], 0, 255).astype(np.uint8)); p.D[0] = ImageDraw.Draw(p.I[0])
def ribbed(p):
    """The seats' dark grey cloth: soft ribs across the seat, each a little uneven."""
    g = np.random.default_rng(4); p.box(0, 0, p.w, p.h, (72, 73, 77), .93); y = 0
    while y < p.h:
        h = 8.6; p.box(0, y, p.w, y+h*.40, (77, 78, 82)); x = np.linspace(0, p.w, 40); w = y+h*.80+np.interp(x, x[::5], g.normal(0, .16, 8)); p.line(np.stack([x, w], 1), 1.7, (54, 55, 58)); p.line(np.stack([x, w+1.5], 1), .8, (86, 87, 91)); y += h
    grain(p, .11, .05, 6, .9, .7)
from sheet import FONT; FONT['slant'] = 'ariali.ttf'                                       # (in this run only: the real numbers lean)
def dials(p):                                                                               # 300 x 124 mm; numbers and marks stand where they do on the photo
    p.box(0, 0, p.w, p.h, (9, 9, 10), .55); X, Y = lambda x: p.w/2+x*1000, lambda y: p.h/2-y*1000; an = lambda a, r, x, y: (x+np.sin(rad(a))*r, y-np.cos(rad(a))*r)
    for q, top, big, small, names, red in ((RPM, 9, 9, 5, [str(i) for i in range(10)], 7), (KMH, 15, 15, 2, [str(i*20) for i in range(16)], None)):
        x, y, R = X(q[0]), Y(q[1]), q[2]*1000; p.dot(x, y, R, (13, 13, 15), .5); p.dot(x, y, R*.56, (30, 31, 34), .6); p.dot(x, y, R*.535, (19, 19, 21), .6)
        for i in range(48): a = i*7.5; p.line([an(a, R*.50, x, y), an(a+16, R*.30, x, y)], .42, (36, 37, 41)); p.line([an(a, R*.50, x, y), an(a-16, R*.30, x, y)], .42, (36, 37, 41))      # the woven ring round the hub
        p.dot(x, y, R*.27, (12, 12, 13), .5); p.arc(x, y, R*.965, -180, 90, .55, WHITE_)
        for i in range(big*small+1): v = i/small; a = -180+270*v/top; hot = red is not None and v >= red-1e-6; b = i % small == 0; p.line([an(a, R*.965, x, y), an(a, R*(.875 if b else .915), x, y)], .85 if b else .5, (226, 40, 36) if hot else WHITE_)
        for i, t in enumerate(names):
            if not t: continue
            a = -180+270*i/(len(names)-1); s = (6.3 if red else 4.8)*(.9 if len(t) > 2 else 1); u, v = an(a, R*(.755 if red else .735), x, y); p.text(u, v, t, s*.94, WHITE_, 'slant')
        if red:
            p.arc(x, y, R*.94, 30, 90, 1.5, (206, 32, 32))
            for k in np.linspace(.34, .56, 8): p.arc(x, y, R*k, 34, 86, .75, (190, 30, 32))
            p.text(*an(131, R*.70, x, y), 'x1000', 3.0, WHITE_, 'din'); p.text(*an(140, R*.70, x+3, y+1.6), 'r/min', 3.0, WHITE_, 'din')
        else: p.text(*an(131, R*.72, x, y), 'km/h', 3.4, WHITE_, 'din')
    x, y, w, h = X(MID[0]), Y(MID[1]), MID[2]*1000, MID[3]*1000; x0, y0 = x-w/2, y-h/2; p.box(x0-.8, y0-.8, x0+w+.8, y0+h+.8, (40, 41, 45), .4, rad=1); p.box(x0, y0, x0+w, y0+h, (5, 6, 9), .14)      # the colour display between them, asleep: its top line is a living one
    p.line([(x0+3, y0+18), (x0+w-3, y0+18)], .35, (70, 86, 110)); p.text(x0+4, y0+25, 'TRIP A', 3.3, (190, 204, 222), 'narrow', 'lm'); p.text(x0+w-4, y0+25, '86.4 km', 3.6, (226, 232, 240), 'din', 'rm')
    for sx in (-1, 1):                                                                       # heat on the left (its bar stands at the usual half), fuel on the right (a pointer runs beside the bar)
        bx = x+sx*24.4; p.box(bx-1.6, y0+33, bx+1.6, y0+61, (20, 30, 44), .2); [p.line([(bx-sx*2.6, y0+33+i*7), (bx-sx*(5.2 if i in (0, 4) else 4), y0+33+i*7)], .5, (200, 210, 222)) for i in range(5)]
        for t, yy in (('H' if sx < 0 else 'F', 34.6), ('C' if sx < 0 else 'E', 59.6)): p.text(bx-sx*8.6, y0+yy, t, 3.8, (226, 232, 240), 'din')
        icon(p, 'temp' if sx < 0 else 'pump', bx-sx*10.4, y0+47, 6.4, (170, 184, 204))
    p.box(x-24.4-1.6, y0+47, x-24.4+1.6, y0+61, (52, 132, 214), .2); p.line([(x0+3, y0+65.5), (x0+w-3, y0+65.5)], .35, (70, 86, 110)); p.text(x0+4, y0+71, 'ODO', 3.0, (190, 204, 222), 'narrow', 'lm'); p.text(x0+w-4, y0+71, '8642 km', 3.8, (226, 232, 240), 'din', 'rm')
def radio(p):                                                                               # two-deck screen radio: narrow key strip on the left with its knob, dark sleeping glass
    p.box(0, 0, p.w, p.h, (15, 15, 17), .30); p.frame(.5, .5, p.w-.5, p.h-.5, .5, (52, 53, 57), .3); p.box(26, 6, 174, 92, (7, 8, 10), .10, rad=1); p.frame(26, 6, 174, 92, .5, (38, 39, 43), .3, rad=1); p.dot(13, 42, 8.4, (34, 35, 39), .35); p.ring(13, 42, 8.4, .6, (120, 122, 128)); p.ring(13, 42, 5.4, .4, (60, 61, 66)); p.text(13, 30, 'VOL', 2.7, DIMW, 'narrow')
    icon(p, 'up', 13, 10, 4.4, LIT); p.text(13, 17, 'EJECT', 2.3, DIMW, 'narrow')
    for y, t in ((58, 'SRC'), (67, 'MENU'), (76, 'MAP'), (85, 'MUTE')): p.box(4, y-3.6, 22, y+3.6, (26, 27, 30), .4, rad=1); p.text(13, y, t, 2.9, LIT, 'narrow')
def knobs(p):                                                                               # three faces, 56 mm each: temperature, fan, where the air goes
    p.box(0, 0, p.w, p.h, (11, 11, 13), .22)
    for i in range(3):
        x, y = 28+i*56, 28; p.dot(x, y, 27, (15, 15, 17), .35); p.ring(x, y, 26.6, 1.1, (205, 207, 210), .3); P_ = lambda a, r: (x+np.sin(rad(a))*r, y-np.cos(rad(a))*r)
        if i == 0:
            for k in range(21): a = -130+13*k; p.line([P_(a, 25), P_(a, 22.6 if k % 5 else 21.4)], .8, (70+7*k, 120-3*k, 220-8*k))
            for a, t in ((-122, 'LO'), (-66, '20'), (0, '25'), (66, '30'), (122, 'HI')): p.text(*P_(a, 17.2), t, 4.4, LIT, 'narrow')
            icon(p, 'recirc', x, y+16.5, 8, LIT)
        if i == 1:
            for k in range(8): a = -118+34*k; p.line([P_(a, 25), P_(a, 25-1.2-.42*k)], 1.2, LIT)
            p.text(*P_(-122, 16.6), 'OFF', 4.2, LIT, 'narrow'); p.text(*P_(118, 16.4), 'AUTO', 4.0, LIT, 'narrow'); icon(p, 'fan', *P_(0, 16.8), 7.5, LIT); c0 = (x, y+17)
            for a in (0, 60, 120): v = np.array([np.cos(rad(a)), np.sin(rad(a))])*3.6; p.line([np.array(c0)-v, np.array(c0)+v], .6, LIT)
        if i == 2:
            [icon(p, ic, *P_(a, 18), 7.2, LIT, .6) for a, ic in ((-104, 'face'), (-52, 'face'), (0, 'face'), (52, 'front'), (104, 'front'))]; icon(p, 'rear', x, y+17.4, 8, LIT)
KEYG = (74, 76, 81)
def strip3(p):                                                                              # three grey keys under the screen: lamp field, hazard, lamp field
    p.box(0, 0, p.w, p.h, (12, 12, 14), .3); [p.box(a, 1.2, b, p.h-1.2, KEYG, .55, rad=1.4) for a, b in ((1.2, 58), (60, 116), (118, p.w-1.2))]; icon(p, 'hazard', 88, p.h/2, 11, (206, 36, 32), .9)
    p.box(16, 8.4, 46, 15.6, (24, 25, 28), .25, rad=1); icon(p, 'belt' if False else 'front', 24, 12, 5, (112, 114, 120), .45); icon(p, 'rear', 38, 12, 5, (112, 114, 120), .45); p.box(130, 8.4, 164, 15.6, (24, 25, 28), .25, rad=1); p.text(147, 12, 'PASS AIRBAG', 2.7, (112, 114, 120), 'narrow')
def small(kind):
    """A single key with its sign, 16 x 30 mm."""
    def d(p):
        p.box(0, 0, p.w, p.h, (41, 42, 46), .5, rad=2.6); p.frame(.4, .4, p.w-.4, p.h-.4, .5, (84, 86, 92), .4, rad=2.4); p.box(3, p.h-4.4, p.w-3, p.h-3.2, (24, 24, 26), .5)
        if kind == 'esc': icon(p, 'car', p.w/2, 11, 9, LIT, .6); [p.line([(p.w/2+k*2.4-1, 15.4), (p.w/2+k*2.4+.6, 17.4), (p.w/2+k*2.4-.6, 19.2), (p.w/2+k*2.4+1, 21)], .55, LIT) for k in (-1, 1)]
        if kind == 'axle': x, y = p.w/2, 13; p.line([(x, y-5.5), (x, y+5.5)], .8, LIT); [p.line([(x-3.6, y+k*5.5), (x+3.6, y+k*5.5)], .8, LIT) for k in (-1, 1)]; [p.box(x+i*3.6-.9, y+k*5.5-2.1, x+i*3.6+.9, y+k*5.5+2.1, LIT) for i in (-1, 1) for k in (-1, 1)]; p.box(5, 23.6, 11, 24.8, (240, 150, 40))
        if kind == 'level': icon(p, 'beam', p.w/2, 13, 8, LIT, .55)
    return d
def mirror_(p): p.box(0, 0, p.w, p.h, (20, 20, 22), .4, rad=3); p.ring(20, 24, 13, .5, (62, 63, 68)); p.dot(20, 24, 8.4, (36, 37, 40), .5); [icon(p, k, x, y, 3.6, LIT) for k, x, y in (('up', 20, 13.6), ('down', 20, 34.4), ('left', 9.6, 24), ('right', 30.4, 24))]; p.text(8, 5, 'L', 3.2, LIT, 'narrow'); p.text(32, 5, 'R', 3.2, LIT, 'narrow'); p.box(14, 2.8, 26, 7.4, (38, 39, 42), .5, rad=1)
def win(four):
    def d(p):
        p.box(0, 0, p.w, p.h, (18, 19, 21), .4, rad=2); xs = [p.w/2-9, p.w/2+9] if four else [p.w/2]
        for j in range(2 if four else 1):
            for x in xs: y = 38+j*28 if four else 26; p.box(x-7.6, y-11.5, x+7.6, y+11.5, (35, 36, 39), .45, rad=1.6); p.box(x-6.4, y+1.5, x+6.4, y+10, (52, 54, 58), .4, rad=1); icon(p, 'window', x, y-5, 5.8, LIT, .5)
        if four: [p.box(x-7, 8, x+7, 20, (33, 34, 37), .45, rad=1) for x in xs]; icon(p, 'lock', xs[0], 14, 5.8, LIT, .5); icon(p, 'window', xs[1], 13, 5, LIT, .5); p.line([(xs[1]-4, 18), (xs[1]+4, 9)], .7, LIT)
    return d
def stitch_(p):                                                                             # two rows of red thread on dark leather
    g = np.random.default_rng(2); p.box(0, 0, p.w, p.h, (30, 30, 33), .62); p.line([(0, p.h/2), (p.w, p.h/2)], .7, (12, 12, 13))
    for y in (p.h*.22, p.h*.78):
        for x in np.arange(1.6, p.w, 5.0): p.line([(x, y+.12), (x+3.1, y-.12)], .62, np.array((176, 30, 34))*g.uniform(.86, 1.08))
def woven(p):                                                                               # the frames round the seat's belt openings: soft slanted weave
    p.box(0, 0, p.w, p.h, (40, 41, 45), .42)
    for i, x in enumerate(np.arange(-p.h, p.w, 2.6)): p.line([(x, 0), (x+p.h, p.h)], 1.2, (57, 58, 63) if i % 2 else (28, 29, 32))
    grain(p, .06, .05, 9)
def mesh(p):                                                                                # speaker cloth: fine woven grey
    p.box(0, 0, p.w, p.h, (30, 31, 34), .85); [p.line([(0, y), (p.w, y+.1)], .5, (43, 44, 48)) for y in np.arange(.6, p.h, 1.9)]; grain(p, .16, .06, 12, .8, .8)
def rubberw(p):                                                                             # a door's leather insert colour with grain
    p.box(0, 0, p.w, p.h, (34, 34, 37), .60); grain(p, .09, .06, 15, .7, .7)
def vinyl_(p): p.box(0, 0, p.w, p.h, (39, 40, 43), .66); grain(p, .07, .05, 21, .6, .6)
def pictures(s):
    s.put('dials', 300, 124, dials, 2.72); s.put('radio', 178, 100, radio, 1.62); s.put('knobs', 168, 56, knobs, 2.6); s.put('strip3', 176, 24, strip3, 2.1); s.put('cloth', 300, 300, ribbed, 1.02, r=.93); s.put('woven', 90, 90, woven, 1.3, r=.42); s.put('mesh', 90, 90, mesh, 1.3); s.put('hide', 110, 110, rubberw, 1.3); s.put('vinyl2', 110, 110, vinyl_, 1.3)
    for k in ('blank', 'esc', 'axle', 'level'): s.put('k_'+k, 16, 30, small(k), 2.0)
    s.put('mirror', 40, 42, mirror_, 2.0); s.put('win4', 40, 84, win(True), 1.8); s.put('win1', 24, 48, win(False), 1.8); s.put('stitch', 60, 6.4, stitch_, 3.)
    s.put('stalk_wiper', 36, 11, lambda p: (p.box(0, 0, p.w, p.h, (24, 24, 26), .55), icon(p, 'wiper', 7, 5.5, 7, LIT, .6), p.text(23, 3.6, 'INT  LO  HI', 2.7, LIT, 'narrow'), p.line([(14, 6.8), (32, 6.8)], .45, DIMW)), 2.2); s.put('stalk_light', 36, 11, lambda p: (p.box(0, 0, p.w, p.h, (24, 24, 26), .55), icon(p, 'beam', 28, 5.5, 7, LIT, .6), p.text(12, 3.8, 'OFF  AUTO', 2.7, LIT, 'narrow'), p.line([(3, 6.8), (21, 6.8)], .45, DIMW)), 2.2)
    return s.pack()

# ---------------------------------------------------------------- the dash
ZW = curve([0, .2, .35, .43, .55, .62, .70], [-1.112, -1.102, -1.082, -1.057, -1.018, -.982, -.925])       # where the windscreen meets it
Y_T = curve([-.67, -.56, -.40, -.20, 0, .10, .20, .232, .45, .56, .67], [.0745, .0700, .0630, .0560, .0575, .0575, .0535, .0530, .0610, .0690, .0745])                        # upper and lower edge of the gloss strip
Y_B = curve([-.67, -.59, -.40, -.20, -.10, 0, .10, .15, .20, .24, .40, .45, .54, .67], [.0265, .0165, -.0045, -.0270, -.0225, -.0190, -.0290, -.0325, -.0280, -.0220, .0060, .0120, .0070, .0265])
XS = np.r_[-.692, -.680, -.6640, -.635, -.600, -.5560, -.53, -.47, -.41, -.35, -.29, -.245, -.2110, -.15, -.09, -.02, .05, .11, .1700, .1950, .23, .27, .31, .35, .39, .43, .47, .5080, .53, .5560, .600, .635, .6640, .680, .692]
def level_vent(c, part, f, w, h, n, depth=.045, r=.006, tab=True):
    """A vent in a leaning panel: the slats lie level, as in the real car."""
    o = rect(w, h, r, 3); c.add(part, recess(o, depth, .001), (13, 13, 14), f); z = unit(f.z*A(1, 0, 1)); g = Fr(f.o, f.x, np.cross(z, f.x)); lean = f.z@z
    for i in range(n): y = h/2-(i+.5)*h/n; p = f([0, y, -.003]); c.add(part, bar(w-.0015, .0034, .020, faces='FUD'), (30, 31, 33), Fr(p, f.x, g.y)); c.add(part, bar(w-.0015, .0022, .0002, faces='F'), (13, 13, 14), Fr(p-z*.021, f.x, g.y))
    for x in np.linspace(-w/2, w/2, 5)[1:-1]: c.add(part, bar(.0018, h, .008, faces='FLR'), (17, 17, 19), f.at(x, 0, -.026))
    if tab: c.add('Detail' if '.' not in part else part.split('.')[0]+'.Detail', key(.022, .0050, .006, .0014), fr=Fr(f([0, h/2-(n//2+.5)*h/n, -.003])+z*.0040, f.x, g.y), sw='satin')
def window(f, w, h, r=.006, more=0.): return f(np.c_[rect(w+2*more, h+2*more, r+more, 2), np.zeros(12)])[:, :2]      # a leaning rectangle as the front view sees it
def dash(c, O):
    add = c.add; up = O.pick(1002, 1061, 1062, 1004, 1013); X, Th = np.arange(-.71, .7101, .01), np.radians(np.arange(4, 161, 2.)); g, h = np.meshgrid(X, Th, indexing='ij'); o = np.stack([g, 0*g, 0*g-.80], -1); d = np.stack([0*g, np.sin(h), np.cos(h)], -1); t, _ = Tree(up).hit(o.reshape(-1, 3), d.reshape(-1, 3), 9); t = np.where(np.isfinite(t), t, np.nan).reshape(g.shape); y = t*np.sin(h)
    front = h < rad(80); t[front & (g > -.216) & (g < .176) & (y < .163)] = np.nan; t[(h < rad(100)) & (g > .182) & (g < .522)] = np.nan; t[front & (np.abs(g) > .552) & (np.abs(g) < .670) & (y > .082) & (y < .153)] = np.nan; t[(h > rad(97)) & (h < rad(118)) & (np.abs(g) > .56) & (np.abs(g) < .675)] = np.nan; t[(h > rad(130)) & (y < .163)] = np.nan
    # the hollows are filled from beside and above: the skin runs on as if there were no openings
    ok = np.isfinite(t); q = griddata((g[ok], h[ok]*.35), t[ok], (g[~ok], h[~ok]*.35)); t[~ok] = np.where(np.isnan(q), griddata((g[ok], h[ok]*.35), t[ok], (g[~ok], h[~ok]*.35), 'nearest'), q); t = gaussian_filter(t, (1.6, 1.1), mode='nearest'); Rr = RegularGridInterpolator((X, Th), t, bounds_error=False, fill_value=None)
    th = np.radians(np.linspace(4, 160, 400))
    def section(x): r = Rr(np.stack([np.full(400, x), th], -1)); return -.80+r*np.cos(th), r*np.sin(th)                    # (z, y) from the strip up and over to the glass
    S = {round(float(x), 4): section(float(x)) for x in np.r_[XS, X]}
    def at_y(x, yy): z, y_ = S[round(float(x), 4)]; k = np.argmax(y_ > .160) if (y_ > .160).any() else 200; return float(np.interp(yy, y_[:k+1], z[:k+1]))
    Yg = np.arange(.045, .1601, .005); Zu = np.array([[at_y(x, v) for v in Yg] for x in X]); I = RegularGridInterpolator((X, Yg), Zu, bounds_error=False, fill_value=None); ZUP = at_(I)
    lo, hi = curve([-.67, -.54, -.215, .175, .54, .67], [.0850, .0850, .0640, .0640, .0850, .0850]), curve([-.67, -.54, -.215, .175, .54, .67], [.1520, .1520, .1585, .1585, .1520, .1520]); P = []
    for x in XS:
        z, y_ = S[round(float(x), 4)]; a, b = float(lo(x)), float(hi(x)); yt = float(Y_T(x)); row = [(at_y(x, yt+.001)-.014, yt-.002), (at_y(x, yt+.001), yt+.0010)]+[(at_y(x, v), v) for v in (a, a+(b-a)*.33, a+(b-a)*.67, b)]; z0, z1 = row[-1][0], float(ZW(abs(x)))+.004
        for f in (.045, .10, .19, .31, .45, .60, .76, .90, 1.): zz = z0+(z1-z0)*f; k = np.argsort(z); row.append((zz, float(np.interp(zz, z[k], y_[k]))))
        e = .010*smooth(.672, .692, abs(x)); P.append([[x, v-e, u-e*.6] for u, v in row])
    P = np.array(P); vent_ = [inside(x=q, y=(.0845, .1525)) for q in ((-.6641, -.5559), (.5559, .6641))]; mid = inside(x=(-.2111, .1701), y=(.0635, .1590)); hood_ = lambda Q: np.all((Q[..., 0] > .1949) & (Q[..., 0] < .5081) & (Q[..., 2] > -.715), 1)
    g_ = to_(skin(np.swapaxes(P, 0, 1), vent_+[mid, hood_]), (0, 1, .6)); k_ = smooth(.052, .070, g_[0][:, 1])*(1-smooth(.150, .172, g_[0][:, 1])); add('Hard', g_, tone(g_[0], TOP, .10, .22)*(1+.30*k_[:, None]), crease=50)
    for s in (-1, 1):                                                                        # the ends, seen with a door open
        q = P[0 if s < 0 else -1][1:, [2, 1]]; q = np.r_[q, [[-.93, -.20], [-.66, -.20], [-.575, -.05]]]; V, F = fill(q if Polygon(q).exterior.is_ccw else q[::-1]); V = np.c_[np.full(len(V), s*.6925), V[:, 1], V[:, 0]]; k = np.cross(*(V[F[0]][1:]-V[F[0]][0]))[0]; add('Hard', (V, F if k*s > 0 else F[:, ::-1]), LOW)
    e_ = curve([-.27, -.24, -.10, 0, .06, .12, .165], [-.738, -.742, -.712, -.702, -.712, -.742, -.776])
    for s in (-1, 1): add('Hard', to_(grid(np.array([[[s*x, y, float(e_(y))-k] for x, k in ((.6900, -.022), (.7060, -.004), (.7300, .001), (.7620, .001), (.7900, .009))] for y in (-.27, -.20, -.13, -.06, 0, .06, .11, .165)])), (0, 0, 1)), (17, 17, 19), crease=60)
    TOPF = field(O.pick(1002), 'y', (-.69, .69), (-1.10, -.66), .40, -1, 1.2); c.up, c.top = ZUP, TOPF
    # the end panels with their wide vents
    for s in (-1, 1):
        f = plane(ZUP, s*.6120, .1190, .03).at(0, 0, .0022); w, h_ = .0960, .0830; op = window(f, w, h_); out = [(s*x, v) for x, v in ((.6790, .0800), (.6830, .1555), (.5640, .1590), (.5450, .0755))]; lay(c, 'Hard', ZUP, poly(out if s < 0 else out[::-1], .008, 3), .0022, .006, .0018, [(op, .004, .0012)], 3, 2, col=FACE); level_vent(c, 'Hard', f.at(0, 0, -.001), w+.001, h_+.001, 6)
        t3 = poly([(s*x, -z) for x, z in ((.590, -.700), (.662, -.705), (.655, -.775), (.606, -.782))][::1 if s < 0 else -1], .008, 2); lay(c, 'Hard', TOPF, t3, .0022, .006, .0015, nx=2, ny=2, fr=up_fr(), col=(22, 22, 24))
        for k in range(4): z = -.7125-k*.0185; x0, x1 = s*(.5935+k*.0030), s*(.6585-k*.0012); add('Hard', bar(abs(x1-x0), .0030, .003, .0008), (44, 45, 48), Fr.look(((x0+x1)/2, float(TOPF((x0+x1)/2, z))+.0062, z), (0, .7, .7)))
    # the middle panel: two tall vents and the opening of the screen
    f1, f2 = plane(ZUP, -.1735, .1115, .02).at(0, 0, .0026), plane(ZUP, .1320, .1115, .02).at(0, 0, .0026); N = Fr.look((-.0215, .1080, -.5610), (0, .5750, .8180)); c.nav = N; so = window(N, .178, .1035, .004); so = so*[1, 1]; e = float(ZUP(0, .06))
    add('Hard', to_(grid(np.array([[[x, y, z] for y, z in ((-.0250, -.5850), (.1720, -.6520))] for x in (-.2080, .1700)])), (0, 0, 1)), (13, 13, 14))      # dark wall behind the middle: no light through its seams
    out = poly([(-.2130, .0600), (.1720, .0600), (.1690, .1590), (-.2170, .1590)], [.006, .006, .010, .010], 3); lay(c, 'Hard', ZUP, out, .0026, .006, .0020, [(window(f1, .0600, .1180), .004, .0012), (window(f2, .0600, .1180), .004, .0012), (so, .002, .0015)], 6, 3, col=(45, 46, 49)); level_vent(c, 'Hard', f1.at(0, 0, -.001), .061, .119, 8); level_vent(c, 'Hard', f2.at(0, 0, -.001), .061, .119, 8)
    a3 = np.c_[so, ZUP(so[:, 0], so[:, 1])+.0010]; b3 = N(np.c_[rect(.1795, .1010, .003, 2), np.full(12, -.004)]); add('Hard', to_(loft([a3, a3+(b3-a3)*.5, b3]), 1), (20, 20, 22), crease=40)
    din(c, N, 'radio', keys=[(4, y0-3.6, 18, 7.2) for y0 in (58, 67, 76, 85)], lip=.0005); knob(c, N.at(-.089+.013, .050-.042, .0010), .0082, .0125, n=20); c.screen('screen', 'cz4a', *on_pic(N.at(0, 0, .0005), .178, .100, 27, 7, 173, 91), glass=False)
    x = np.linspace(-.50, .50, 13); zz = ZW(np.abs(x))+.100; add('Hard', sweep(np.stack([x, TOPF(x, zz)+.0016, zz], 1), rect(.0130, .0014), (0, 1, 0)), (10, 10, 11))      # the slot that blows on the windscreen
def low(c, O):
    """The gloss strip across the car, the glove box and knee side below it, the round-ended pod with three knobs."""
    add = c.add; ST = field(O.pick(1025, 1008), 'z', (-.68, .68), (-.04, .08), -.30, -1, .8, .005, hide=[(.215, .47, -.04, .08), (-.115, .080, .010, .038)]); LO = field(O.pick(1060, 1066, 1005, 1059, 1026), 'z', (-.70, .70), (-.24, .03), -.30, -1, 1.2, .01, hide=[(-.385, -.265, -.13, -.05), (-.16, .13, -.24, .03), (.42, .70, -.075, .03)]); c.low = LO
    xs = np.r_[-.6915, -.672, -.664, -.645, np.linspace(-.61, .61, 21), .645, .664, .672, .6915]; P = []
    for x in xs:
        a, b = float(Y_T(x)), float(Y_B(x)); e = smooth(.660, .672, abs(x))*.016+smooth(.672, .6915, abs(x))*.012; v = a+(b-a)*np.array([0, .035, .13, .36, .62, .85, .965, 1.]); z = ST(np.full(8, np.clip(x, -.672, .672)), np.clip(v, b+.004, a-.004)); z = z+.0012-np.array([.013, .0022, 0, 0, 0, 0, .0022, .016])-e; P.append(np.stack([np.full(8, x), v, z], 1))
    add('Detail', to_(grid(np.array(P)), (0, 0, 1)), sw='gloss', crease=70); mid = (-.0190, .0240)            # (one skin, polished black)
    o = rect(.182, .0290, .0100, 2, *mid); lay(c, 'Hard', ST, o, .0042, .007, .0020, [(rect(.1765, .0240, .008, 2, *mid), .003, .0006)], 4, 1, col=(20, 20, 22)); u = c.sheet.uv['strip3']; k = rect(.1757, .0232, .0075, 2, *mid); lo, hi = k.min(0), k.max(0)
    lay(c, 'Detail', ST, k, .0050, .005, .0012, (), 4, 1, uvbox=(*lo, *hi, *u))
    # below: one skin from the strip down and under, cut out where the middle stack stands
    ys = np.array([0, -.03, -.055, -.085, -.120, -.160, -.200, -.232])
    for s, xx in ((-1, np.r_[.105, .15, .20, .26, .33, .40, .47, .53, .585, .63, .665, .690]), (1, np.r_[.085, .12, .16, .20, .24, .29, .35, .41, .47, .53, .58, .63, .665, .690])):
        P = []
        for x in xx:
            t = float(Y_B(s*x))+.006; v = t+(ys/-.232)*(-.232-t); z = LO(np.full(8, s*x), v); e = .020*smooth(.655, .690, x); z = z-e; z[0] -= .010; P.append(np.r_[np.stack([np.full(8, s*x), v, z], 1), [[s*x, -.2440, z[-1]-.018], [s*x, -.2530, -.80], [s*x, -.2620, -.880], [s*x, -.2765, -.962]]])
        P = np.array(P); g = to_(grid(P), (0, -.3, 1)); add('Hard', g, tone(g[0], LOW, .12, .18, 7), crease=45)
        q = P[-1][:, [2, 1]]; q = np.r_[q, [[-.90, .02]]]; V, F = fill(q if Polygon(q).exterior.is_ccw else q[::-1]); V = np.c_[np.full(len(V), s*.6902), V[:, 1], V[:, 0]]; k_ = np.cross(*(V[F[0]][1:]-V[F[0]][0]))[0]; add('Hard', (V, F if k_*s > 0 else F[:, ::-1]), LOW)
    L_ = lambda x, y, d=.0004: np.stack([x, y, LO(x, y)+d], -1); n = 9; x0, x1 = -.592, -.196                                   # the glove box lid: a fine gap all round, a wide latch
    q = np.r_[L_(np.linspace(x0, x1, 12), Y_B(np.linspace(x0, x1, 12))-.0100), L_(np.full(6, x1), np.linspace(-.045, -.222, 6)), L_(np.linspace(x1, x0, 9), np.full(9, -.226)), L_(np.full(5, x0), np.linspace(-.205, -.02, 5))]; add('Hard', tube(q, .0016, 3, (0, 0, 1), closed=True), (12, 12, 13))
    f = plane(LO, -.320, -.0800, .02).at(0, 0, .0010); o = rect(.0980, .0470, .010, 4); bezel(c, 'Hard', f, o, .0045, .0030, .016, (36, 36, 39), (17, 17, 19)); add('Hard', plate(rect(.0940, .0250, .008, 3, 0, .0095), .010, .0030, seg=2), (40, 40, 43), f.at(0, 0, .0018).turn('x', -8)); add('Detail', lathe([(0, .0012), (.0052, .0012), (.0062, 0), (.0062, -.004)], 14), fr=f.at(.036, .0095, .0030), sw='dark')
    # driver's side: a smooth panel with the three switches, the smart-key knob beside the column, a coin box
    pts = poly([(.462, -.0120), (.500, .0005), (.655, .0140), (.655, -.0480), (.600, -.0560), (.470, -.0560)], [.02, .03, .010, .012, .02, .02], 4); lay(c, 'Hard', LO, pts, .0026, .008, .0024, [(rect(.0190, .0340, .006, 3, x, -.0250), .003, .0010) for x in (.553, .583, .613)], 7, 3, col=(37, 37, 40))
    for x, n_ in ((.553, 'k_blank'), (.583, 'k_esc'), (.613, 'k_level')): picture(c, n_, plane(LO, x, -.0250, .015).at(0, 0, .0036), .0178, .0328, .0055, .008, .0016)
    lay(c, 'Hard', LO, poly([(.500, -.205), (.640, -.205), (.648, -.110), (.500, -.110)], .012, 3), .0018, .005, .0018, nx=4, ny=3, col=(35, 35, 38)); f = plane(LO, .572, -.122, .02).at(0, 0, .0020); add('Hard', plate(rect(.050, .012, .005, 3), .005, .0018), (24, 24, 26), f)
def pod(c, O):
    add = c.add; PF = field(O.pick(1029, 1034, 4092, 1037), 'z', (-.165, .150), (-.245, -.010), -.30, -1, 1., .005, hide=[(-.120, .105, -.128, -.034)]); LO = c.low; c.pf = PF
    yy = np.array([-.0130, -.0180, -.0280, -.0450, -.0800, -.1200, -.1420, -.1700, -.2000, -.2240, -.2400]); L_ = curve([-.245, -.20, -.15, -.10, -.06, -.04, -.0275, -.0180, -.013], [.1500, .1500, .1475, .1450, .1430, .1390, .1310, .1170, .1080]); P = []
    for y in yy:
        w = float(L_(y)); cx = -.0095; u = np.array([-1.06, -1.02, -1., -.955, -.85, -.62, -.25, .25, .62, .85, .955, 1., 1.02, 1.06]); x = cx+np.clip(u, -1.02, 1.02)*w; v = np.full(len(u), y); z = PF(np.clip(x, cx-w*.95, cx+w*.95), v)-.0170*smooth(.86, 1.0, np.abs(u))**1.0; z[[0, -1]] -= .075; z[[1, -2]] -= .018; P.append(np.stack([x, v, z], 1))
    P = np.array(P); top = P[0].copy(); top[:, 2] -= .030; g = to_(grid(np.r_[top[None], P]), (0, 0, 1)); add('Hard', g, tone(g[0], POD, .08, .15, 9), crease=55)
    # the pod: polished black, round ends, a raised rim
    B = Fr.look((-.0095, -.0800, float(PF(-.0095, -.0800))+.0075), (0, .3000, .9540)); c.pod = B; o = rect(.2230, .0850, .0424, 7); i_ = rect(.2060, .0680, .0339, 7)
    add('Detail', loft([ring3(inset(o, -.0030), -.0160), ring3(inset(o, -.0010), -.0020), ring3(o, .0020), ring3(inset(o, .0040), .0042), ring3(i_, .0020), ring3(i_, -.0030)]), fr=B, sw='gloss', crease=50); add('Detail', disc(inset(i_, -.0006), -.0022), fr=B, sw='gloss'); u = c.sheet.uv['knobs']
    for k, x in enumerate((-.0680, .0, .0680)):                                              # ring, printed face, grip
        f = B.at(x, 0, -.0020); add('Detail', lathe([(.0272, .0060), (.0284, .0072), (.0304, .0070), (.0318, .0)], 24), fr=f, sw='satin'); q = circle(.0274, 28); add('Detail', (*disc(q, .0062), np.stack([u[0]+(np.r_[q[:, 0]]*1000+28+56*k)/168*(u[2]-u[0]), u[1]+(q[:, 1]*1000+28)/56*(u[3]-u[1])], 1)) if len(disc(q)[0]) == 28 else disc(q, .0062), fr=f, keep=True)
        add('Hard', lathe([(0, .0205), (.0120, .0203), (.0136, .0175), (.0142, .0062)], 20), (27, 27, 29), f, 40); add('Hard', plate(rect(.0072, .0268, .0034, 3), .012, .0016), (31, 31, 34), f.at(0, 0, .0238)); add('Detail', bar(.0016, .0085, .0006, faces='F'), fr=f.at(0, .0080, .0243), sw='red')
    # the lidded pocket under it: polished lid, a thin chrome bar at its lower edge
    o = poly([(-.0840, -.2140), (.0760, -.2140), (.0790, -.1370), (-.0870, -.1370)], .008, 3); lay(c, 'Detail', PF, o, .0036, .010, .0022, (), 5, 5, sw='gloss'); x = np.linspace(-.0830, .0750, 9); add('Detail', tube(np.stack([x, 0*x-.2170, PF(x, 0*x-.2170)+.0040], 1), .0026, 6), sw='chrome')
def cluster(c, O):
    """The double-humped hood, two deep tubes with silver rings, the display between them."""
    add = c.add; ZUP = c.up; D = Fr.look((.3515, .1085, -.6925), (0, .2545, .9670)); c.D = D; W, H = c.sheet.size_m['dials']; u = c.sheet.uv['dials']
    I_ = A((.222, .0660), (.290, .0630), (.3515, .0625), (.413, .0630), (.481, .0660), (.5005, .0860), (.5060, .1200), (.5030, .1620), (.4880, .2000), (.4650, .2270), (.4375, .2385), (.4080, .2365), (.3790, .2280), (.3515, .2245), (.3240, .2280), (.2950, .2365), (.2655, .2385), (.2380, .2270), (.2150, .2000), (.2000, .1620), (.1970, .1200), (.2025, .0860)); i = spline(I_, 48, True); n = len(i)
    lz = lambda y: np.interp(y, [.060, .150, .200, .2385], [-.6020, -.5860, -.5760, -.5700]); out = lambda d: inset(i, -d); dip = curve([-.87, -.82, -.77, -.71, -.65, -.60, -.56], [.0900, .0500, .0230, .0100, .0045, .0010, 0]); up = smooth(.055, .110, i[:, 1]); R = [ring3(i, lz(i[:, 1]))]
    for d, back in ((.0022, -.0024), (.0062, -.0030), (.0096, .0010), (.0110, .0060)): R.append(ring3(out(d), lz(i[:, 1])-back))
    o = out(.0112); z0 = lz(i[:, 1])-.012
    for j, z in enumerate((-.63, -.69, -.75, -.81, -.87)): q = o.copy(); w_ = smooth(.075, .135, i[:, 1]); zz = np.minimum(z0-.002, z*w_+(z0+(-.655-z0)*(j+1)/5)*(1-w_)); q[:, 1] -= dip(zz)*np.clip((o[:, 1]-.10)/.12, 0, 1); R.append(np.c_[q, zz])
    g = flip(loft(R)); add('Hard', g, tone(g[0], TOP, .08, .15, 5), crease=50); a3 = np.c_[i, lz(i[:, 1])]                                                                                                 # (out over the lip and back into the dash)
    m = D.inv(a3)[:, :2]; mask = np.c_[m[:, 0]*.985, m[:, 1]*.90-.0068]
    b3 = D(np.c_[mask, np.full(n, .0080)]); add('Hard', to_(loft([a3, a3+(b3-a3)*.10, a3+(b3-a3)*.55, b3]), 1), (19, 19, 21), crease=60)
    win = rect(.0585, .0790, .003, 2, *MID[:2]); add('Hard', plate(mask, .004, 0, [(circle(.0584, 32, *q[:2]), .004, 0) for q in (RPM, KMH)]+[(win, .004, .0008)]), (14, 14, 15), D.at(0, 0, .0080))
    pc = lambda q, z=0.: (np.c_[q, np.full(len(q), z)], np.stack([u[0]+(q[:, 0]/W+.5)*(u[2]-u[0]), u[1]+(q[:, 1]/H+.5)*(u[3]-u[1])], 1))
    for q in (RPM, KMH):
        o = circle(.0537, 32, *q[:2]); V, F = fill(o); a, b = pc(V, .0); add('Dials', (a, F, b), fr=D, keep=True); T_ = [(.0537, 0), (.0547, .0070), (.0560, .0180), (.0571, .0400)]; add('Hard', shift(to_(lathe(T_, 32), (0, 0, 1)), *q[:2]), (24, 24, 26), D, 30)
        for z, r in ((.0220, .0556), (.0330, .0561)): add('Hard', shift(lathe([(r-.0012, z), (r-.0012, z-.0012)], 32), *q[:2]), (40, 40, 43), D, 30)
        add('Detail', shift(lathe([(.0570, .0400), (.0580, .0468), (.0597, .0474), (.0609, .0410), (.0600, .0080)], 32), *q[:2]), fr=D, sw='chrome', crease=50)
    V, F = fill(win); a, b = pc(V, .0044); add('Dials', (a, F, b), fr=D, keep=True); L = lambda x, y, z: (W*500+x*1000, H*500-y*1000, z)
    c.lamps(D, W, H, gap=12., left=L(-.0480, .0555, 9), right=L(.0480, .0555, 9), battery=L(-.0270, .0520, 7.5), oil=L(-.0135, .0520, 7.5), engine=L(0, .0520, 8), airbag=L(.0135, .0520, 7.5), hand=L(.0270, .0520, 7.5), high=L(0, .0415, 7), abs=L(-.0150, .0415, 7), fuel=L(.0150, .0415, 7)); c.look('cz4aMid', font='Arimo', bg=(5, 6, 9), fg=(226, 232, 240), dim=(120, 136, 158), acc=(92, 160, 232), lcd=True); c.screen('climate', 'cz4aMid', D.at(MID[0], MID[1]+.0290, .0044), .0500, .0130, glass=False)
    c.needles = dict(speed=(*KMH[:2], .0450, -180, 0), rpm=(*RPM[:2], .0450, -180, 0), fuel=(*PIV, .0568, 104.9, 0))
    for nm, (x, y, l, a, _) in c.needles.items():
        z = .0050; w0, w1, y0 = (.0016, .0010, .0100) if nm != 'fuel' else (.0011, .0011, .0516); g = np.array([[-w0, y0, 0], [w0, y0, 0], [w1, l, 0], [-w1, l, 0]]); bl = (np.r_[g+[0, 0, z+.0012], g+[0, 0, z]], np.array([[0, 1, 2], [0, 2, 3], [0, 4, 5], [0, 5, 1], [1, 5, 6], [1, 6, 2], [2, 6, 7], [2, 7, 3], [3, 7, 4], [3, 4, 0]])); r = rad(-a); M = np.array([[np.cos(r), np.sin(r), 0], [-np.sin(r), np.cos(r), 0], [0, 0, 1]]); add('Needle_'+nm, (bl[0]@M+[x, y, 0], bl[1]), fr=D, sw='white', keep=True)
        if nm != 'fuel': add('Hard', shift(lathe([(0, .0105), (.0098, .0103), (.0112, .0090), (.0112, 0)], 24), x, y, 0), (13, 13, 14), D, keep=True)
    x = np.linspace(.1900, .5120, 13); yb = np.interp(x, [.19, .2025, .222, .290, .3515, .413, .481, .5005, .512], [.0720, .0720, .0585, .0545, .0540, .0545, .0585, .0720, .0720]); zf = ZUP(x, 0*x+.0560); yf = Y_T(x)+.0014; g = to_(grid(np.array([np.stack([x, yf+(yb-yf)*k, zf+(-.6080-zf)*k], 1) for k in (0, .10, .5, 1.)])), (0, 1, 0)); add('Hard', g, tone(g[0], (40, 41, 44), .08, .15, 6), crease=50)      # the shelf between the gloss strip and the hood's lower lip
    for xe, sd in ((.1938, 1), (.5092, -1)): yy = np.array([.0545, .070, .090, .110, .130, .150, .165, .185]); add('Hard', to_(grid(np.array([[[xe, y, float(ZUP(xe, min(y, .158)))+.0006] for y in yy], [[xe, y, -.6900] for y in yy]])), (sd, 0, 0)), (32, 32, 35))      # its cheeks: from the dash's cut edge to the hood
    f = plane(ZUP, .5330, .1050, .02).at(0, 0, .0010); add('Hard', lathe([(0, .0052), (.0060, .0050), (.0072, .0036), (.0076, 0), (.0100, .0008), (.0112, -.002)], 18), (33, 33, 36), f)

# ---------------------------------------------------------------- wheel, column, tunnel, pedals
def threads(c, part, P, N, step=.0062, L=.0040, w=.0011, lift=.0008, col=RED, tilt=0.):
    """Real little stitches along a line, for parts that move (they carry no picture). N = which way the surface looks."""
    P, N = np.asarray(P, float), np.broadcast_to(np.asarray(N, float), np.shape(P)); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; k = max(1, int(s[-1]/step)); at = (np.arange(k)+.5)/k*s[-1]; p = np.stack([np.interp(at, s, P[:, i]) for i in range(3)], 1); n = np.stack([np.interp(at, s, N[:, i]) for i in range(3)], 1); T = np.stack([np.interp(at, s, np.gradient(P[:, i], s)) for i in range(3)], 1); c.add(part, bar(L, w, .0006, faces='F'), col, [Fr.look(a+unit(b)*lift, b, np.cross(b, t)).turn('z', tilt) for a, b, t in zip(p, n, T)])
def wheel(c):
    add = c.add; tilt = 20; W_ = Fr.look((.35, .1025, -.3675), (0, np.sin(rad(tilt)), np.cos(rad(tilt)))); c.wh = W_; R, G = .1815, .0163; BLK, PAD = (30, 30, 33), (40, 41, 44); P2 = lambda r, a: (r*np.cos(rad(a)), r*np.sin(rad(a)))
    n, m = 50, 9; a = np.linspace(0, 2*pi, n, endpoint=False); t = np.linspace(0, 2*pi, m, endpoint=False); b = sum(.17*np.exp(-((a-rad(q)+pi) % (2*pi)-pi)**2/.018) for q in (33, 147)); g_ = G*(1+b)[:, None]; rr = R-G+g_*np.cos(t)*.95; q = grid(np.stack([rr*np.cos(a)[:, None], rr*np.sin(a)[:, None], g_*np.sin(t)*1.06], -1), cu=True, cv=True)
    V = q[0]; h = np.arctan2(V[:, 1], V[:, 0]); k = sum(np.exp(-((h-rad(x))/rad(16))**2) for x in (30, 150))*np.clip(.4+V[:, 2]/G*.7, 0, 1); add('Wheel', q, A(*BLK)*(1-k[:, None])+A(*BLK)*1.55*k[:, None], W_, 60, tag='rim')                      # (polished by hands at ten and two)
    w3_ = lambda v: W_.x*v[0]+W_.y*v[1]+W_.z*v[2]; k_ = 156                                   # one fine, close red seam along the inner side of the rim, half turned to the driver; none where the arms run into it
    for i, a_ in enumerate((np.arange(k_)+.5)/k_*2*pi):
        if abs(np.sin(a_)) < .235 or np.sin(a_) < -.965 or min(abs((a_-rad(x)+pi) % (2*pi)-pi) for x in (52, 128, 214, 326)) < .012: continue
        u, t_ = A(np.cos(a_), np.sin(a_), 0), A(-np.sin(a_), np.cos(a_), 0); n_ = unit(-u*.80+A(0, 0, .60)); x_ = unit(t_+np.cross(n_, t_)*(.16 if i % 2 else -.16)); add('Wheel', bar(.0050, .00115, .0006, faces='F'), RED, Fr(W_((R-G)*u+n_*[G*.95, G*.95, G*1.06]+n_*.0008), w3_(x_), w3_(np.cross(n_, x_))))
    for x in (52, 128, 214, 326): c_ = A(*P2(R-G, x), 0); u = A(*P2(1, x), 0); e = np.linspace(0, 2*pi, 11); add('Wheel', tube(np.array([c_+u*np.cos(y)*(G+.0002)+A(0, 0, 1)*np.sin(y)*(G*1.06+.0002) for y in e]), .0009, 3, A(-u[1], u[0], 0), caps=False), (14, 14, 15), W_)
    zc = lambda r: np.interp(r, [.30*R, .50*R, .74*R, .92*R], [-.0130, -.0150, -.0095, -.0030]); bend = lambda x, y: zc(np.hypot(x, y))
    # the round middle: an outer collar, a fine gap, the airbag lid with its soft dome
    add('Wheel', lathe([(.0656, -.0085), (.0662, -.0020), (.0682, -.0010), (.0750, -.0022), (.0822, -.0060), (.0845, -.0105), (.0845, -.0200), (.0760, -.0360), (.0500, -.0460)], 26), (33, 33, 36), W_, 40)
    add('Wheel', lathe([(0, .0034), (.0170, .0032), (.0186, .0044), (.0204, .0040), (.0214, .0032), (.0420, .0025), (.0600, -.0004), (.0634, -.0036), (.0637, -.0074), (.0662, -.0088)], 26), PAD, W_, 40)
    for s in (-1, 1):                                                                        # two horn signs pressed in at the lower edge of the lid
        f = W_.at(s*.0330, -.0330, .0022); [add('Wheel', g, A(*PAD)*1.9, f, keep=True) for g in (plate(poly([(-.0048, -.0013), (-.0020, -.0013), (.0022, -.0040), (.0022, .0040), (-.0020, .0013), (-.0048, .0013)]), .0012, .0002),)]
    for s in (-1, 1):                                                                        # bright arms left and right with their black key fields
        o = poly([(s*x*R, y*R) for x, y in ((.400, .235), (.640, .215), (.925, .190), (.945, .0), (.925, -.215), (.700, -.235), (.470, -.345), (.380, -.210))][::1 if s < 0 else -1], [.004, .02, .010, .05, .010, .03, .02, .01][::1 if s < 0 else -1], 3); kf = poly([(s*x*R, y*R) for x, y in ((.475, .135), (.845, .120), (.855, -.122), (.660, -.145), (.475, -.135))][::1 if s < 0 else -1], .0075, 3)
        add('Wheel', plate(o, .0130, .0040, [(kf, .005, .0010)], seg=2, xs=(s*.62*R, s*.76*R, s*.88*R), bend=bend), SILVER, W_.at(0, 0, .0010), 40); add('Wheel', plate(inset(kf, .0007), .006, .0018, xs=(s*.72*R,), bend=bend), (29, 29, 31), W_.at(0, 0, .0006))
        z = lambda x: float(zc(abs(x)))+.0022; key_ = lambda x, y, w, h_: add('Wheel', plate(rect(w, h_, .0022, 2), .004, .0011), (44, 45, 48), W_.at(x, y, z(x)+.0024)); L_ = (212, 214, 216); sg = lambda x, y, g: add('Wheel', g, L_, W_.at(x, y, z(x)+.0036), keep=True)
        if s < 0:                                                                            # sound keys: louder, softer, next, last
            for x, y in ((-.1160, .0095), (-.1160, -.0110), (-.1370, .0095), (-.1370, -.0110)): key_(x, y, .0180, .0170)
            for x, y in ((-.1370, .0095), (-.1370, -.0110)): sg(x, y, bar(.0062, .0011, .0004, faces='F'))
            sg(-.1370, .0095, bar(.0011, .0062, .0004, faces='F')); [sg(-.1160, y, plate(poly([(-.0030, -k*.0020), (.0030, -k*.0020), (0, k*.0030)][::k]), .0004, 0)) for y, k in ((.0095, 1), (-.0110, -1))]
        else:                                                                                # cruise keys: one tall, two stacked, one flat below
            for x, y, w, h_ in ((.1090, .0045, .0165, .0290), (.1330, .0120, .0220, .0140), (.1330, -.0040, .0220, .0140), (.1250, -.0180, .0300, .0085)): key_(x, y, w, h_)
            sg(.1090, .0045, plate(circle(.0034, 10), .0004, 0, [(circle(.0025, 10), .0004, 0)])); sg(.1090, .0095, bar(.0010, .0036, .0004, faces='F')); [sg(.1330, y, plate(poly([(-.0030, -k*.0020), (.0030, -k*.0020), (0, k*.0030)][::k]), .0004, 0)) for y, k in ((.0120, 1), (-.0040, -1))]; sg(.1250, -.0180, bar(.0100, .0010, .0004, faces='F'))
    sl = rect(.0165, .0440, .0030, 2, 0, -.690*R); o = poly([(-.215*R, -.905*R), (.215*R, -.905*R), (.222*R, -.66*R), (.340*R, -.410*R), (-.340*R, -.410*R), (-.222*R, -.66*R)], [.006, .006, .04, .006, .006, .04], 3)
    add('Wheel', plate(o, .0130, .0045, [(sl, .010, .0014)], seg=2, ys=(-.56*R, -.70*R, -.82*R), bend=bend), SILVER, W_.at(0, 0, .0012), 40); add('Wheel', disc(inset(sl, -.001), -.0130), (12, 12, 13), W_); add('Wheel', bar(.0150, .0014, .0010, faces='F'), (46, 47, 51), [W_.at(0, -.690*R+x, -.0118) for x in np.linspace(-.018, .018, 9)])
    # column: two shells with a seam, the stalks move by themselves
    co = poly([(-.0560, -.0500), (.0560, -.0500), (.0600, .0050), (.0480, .0500), (-.0480, .0500), (-.0600, .0050)], [.022, .022, .04, .024, .024, .04], 3); o = lambda k, dy, z: ring3(co*k+[0, dy], z); CO = (30, 30, 33)
    add('Hard', loft([o(1.02, -.0220, -.255), o(1.02, -.0160, -.180), o(1., -.0100, -.100), o(1., -.0080, -.068), o(.94, -.0080, -.0605)], cap1=True), CO, W_, 45); add('Hard', loft([o(1.012, -.0100, -.1030), o(1.012, -.0100, -.1012)]), (11, 11, 12), W_); [add('Hard', bar(.0008, .0016, .145, faces='LR'), (11, 11, 12), W_.at(s*.0606, -.004, -.068)) for s in (-1, 1)]
    for s, part, pic in ((1, 'StalkTurn', 'stalk_light'), (-1, 'StalkWipe', 'stalk_wiper')):
        a_, b_ = A(s*.050, .0140, -.0860), A(s*.1880, .0270, -.0790); d = unit(b_-a_); q = [W_(a_+(b_-a_)*x) for x in (0, .10, .46, .50, .74, .77, .97, 1.)]; k = [.0082, .0068, .0076, .0098, .0100, .0086, .0090, .0066]; add(part, sweep(np.array(q), circle(1, 9), W_.y, scale=np.array([(x, x*.86) for x in k])), (27, 27, 29), None, 40); x = [W_(a_+(b_-a_)*y) for y in (.755, .758)]; add(part, sweep(np.array(x), circle(1, 9), W_.y, scale=np.array([(.0104, .0091)]*2)), (12, 12, 13), None, 40)
        f = W_.at(0, 0, 0); mid = a_+(b_-a_)*.62; ic = Fr(W_(mid+A(0, .001, .0105)), W_.x*d[0]*s+W_.y*d[1]*s, W_.y); [add(part, bar(w, .0012, .0004, faces='F'), (196, 198, 200), ic.at(x, y, 0)) for x, y, w in ((-.007, .0022, .008), (-.007, -.0022, .008), (.006, .0022, .006), (.006, -.0022, .010))]
    f = Fr.look(W_([.0600, -.0320, -.130]), W_.x*.75+W_.z*.66, W_.y); add('Hard', lathe([(0, .0100), (.0130, .0096), (.0142, .0080), (.0150, .0010), (.0172, .0010), (.0180, -.0040)], 22), (33, 33, 36), f, 40); add('Hard', plate(rect(.0065, .0250, .003, 2), .008, .0014), (44, 45, 48), f.at(0, 0, .0160))        # smart-key turning knob
    c.info['moves'] = dict(StalkTurn=dict(at=W_([.044, .014, -.086]).round(4).tolist(), axis=W_.z.round(4).tolist()), StalkWipe=dict(at=W_([-.044, .014, -.086]).round(4).tolist(), axis=W_.z.round(4).tolist()))
def gate_(c, f):
    """The shift pattern on the knob, 1 3 5 over 2 4 R, from small bars: it belongs to the lever and moves with it."""
    put = lambda x, y, w, h: c.add('GearLever', bar(w, h, .0003, faces='F'), (205, 206, 208), f.at(x, y, .0012), keep=True, tag='lever'); V, F = disc(circle(.0118, 22), .0008); c.add('GearLever', (V, F), (17, 17, 19), f, tag='lever'); L_, G_ = .00055, .0046
    for x, h, y in ((-G_, .0070, 0), (0, .0070, 0), (G_, .0070, 0)): put(x, y, L_, h)
    put(0, 0, 2*G_+L_, L_); S_ = dict(a=(0, 1, 1), g=(0, 0, 1), d=(0, -1, 1), f=(-1, .5, 0), b=(1, .5, 0), e=(-1, -.5, 0), c=(1, -.5, 0)); hw, hh = .00095, .00150
    for sg, x, y in (('bc', -G_, 1), ('abgcd', 0, 1), ('afgcd', G_, 1), ('abged', -G_, -1), ('fgbc', 0, -1), ('afebg', G_, -1)):
        for k in sg: u, v, flat = S_[k]; put(x+(u*hw if sg != 'bc' else 0), y*.0060+v*hh, (2*hw+L_) if flat else L_, L_ if flat else hh+L_)
        if y < 0 and x > 0: c.add('GearLever', bar(L_, .0019, .0003, faces='F'), (205, 206, 208), f.at(x+.0004, y*.0060-.00078, .0012).turn('z', 38), keep=True, tag='lever')      # the leg of the R
def tunnel(c):
    add = c.add; YT = curve([-.505, -.42, -.36, -.30, -.264, -.244, -.226, -.10, 0, .062, .10], [-.2215, -.2245, -.2270, -.2295, -.2310, -.2390, -.2570, -.2530, -.2475, -.2450, -.2440]); X0 = -.0030; UP = lambda x, y, z: Fr.look((x, y, z), (0, 1, 0), (0, 0, -1)); zs = np.r_[-.505, -.42, -.34, -.264, -.250, -.238, -.226, -.14, -.04, .062, .10]; P = []
    HB, LID, SW = (-.0480, -.0800, .0160, .1190), (.0290, -.0720, .0450, .0880), (.0100, -.2030, .0480, .0250)       # hand brake slot, flat lid, three keys: middle x, z, half sizes
    for z in zs:
        y = float(YT(z)); w = np.interp(z, [-.50, -.42, -.30, -.22, .10], [.0960, .0930, .0870, .0840, .0850]); q = [(w+.026, -.4250), (w+.0230, -.3500), (w+.0130, -.2800), (w+.0110, -.2760), (w+.0050, y-.0160), (w+.0010, y-.0050), (w-.0060, y-.0004), (w-.0140, y)]
        P.append([[X0-a, b, z] for a, b in q]+[[X0+x, y, z] for x in (-.0641, -.0290, 0, .0190, .0500)]+[[X0+a, b, z] for a, b in q[::-1]])
    P = np.array(P); slot = inside(x=(X0-.0642, X0-.0289), z=(-.2261, .0621)); g = to_(skin(P, []), (0, 1, 0)); add('Hard', g, tone(g[0], TUN, .10, .16, 11), crease=48)
    # polished gate plate, chrome ring, leather boot, leather ball with red thread
    TF = lambda x, y: YT(np.asarray(y, float)); o = rect(.1520, .1860, .010, 3, X0, .3540); hole = rect(.1180, .1220, .022, 5, X0, .3310); lay(c, 'Detail', TF, o, .0040, .010, .0024, [(hole, .006, .0012)], 2, 5, fr=up_fr(), sw='gloss')
    B = Fr.look((X0, float(YT(-.331))+.0040, -.331), (0, 1, .035), (0, 0, -1)); o = rect(.1230, .1270, .0245, 5); add('Detail', loft([ring3(inset(o, -.0016), -.0010), ring3(inset(o, -.0010), .0032), ring3(inset(o, .0003), .0040), ring3(inset(o, .0014), .0032), ring3(inset(o, .0020), -.0060)]), fr=B, sw='chrome'); add('Hard', disc(rect(.112, .116, .02, 4), -.0110), (10, 10, 11), B)
    n0 = len(c.L); bs = rect(.1100, .1140, .021, 4); lean = (0, .0060); add('Leather', boot(bs, (*lean, .0135), .0820, folds=5, rings=8, n=22, wave=.0060, seed=3), (27, 27, 30), B.at(0, 0, -.0060), 75); f = B.at(*lean, 0); add('GearLever', tube([f([0, 0, .055]), f([0, 0, .096])], .0066, 10, f.y, caps=False), (150, 152, 156)); add('GearLever', lathe([(.0150, .0760), (.0158, .0720), (.0150, .0660)], 18), (24, 24, 26), f)
    pr = [(0, .1470), (.0110, .1468), (.0172, .1452), (.0212, .1385), (.0224, .1300), (.0216, .1210), (.0186, .1110), (.0150, .1010), (.0128, .0930), (.0118, .0900)]; add('GearLever', lathe(pr, 20), (30, 30, 33), f, 60); add('GearLever', lathe([(.0122, .0935), (.0135, .0925), (.0135, .0880), (.0122, .0870)], 20), SILVER, f)
    for a in (rad(45), rad(135), rad(225), rad(315)): ln = [(r+.0002, z) for r, z in pr[2:9]]; add('GearLever', tube(f([[r*np.cos(a), r*np.sin(a), z] for r, z in ln]), .0007, 3, f.z, caps=False), (12, 12, 13)); [threads(c, 'GearLever', f([[r*np.cos(a+k/r*.0026), r*np.sin(a+k/r*.0026), z] for r, z in ln]), f.x*np.cos(a)+f.y*np.sin(a), .0050, .0032, .0009, .0006) for k in (-1, 1)]
    gate_(c, f.at(0, 0, .1500)); add('GearLever', lathe([(.0116, .1516), (.0130, .1512), (.0146, .1470)], 22), (30, 30, 33), f)
    add('Detail', key(.0460, .0110, .0040, .0010), fr=UP(.0350, float(YT(-.4270))+.0068, -.4270), sw='satin')                                                                                                             # the small brushed plate, left without letters
    # three keys in their hollow, the flat lid with its chrome half moon, the hand brake
    x, z, w, h = SW; f = UP(x, float(YT(z))+.0030, z); o = rect(2*w, 2*h, .007, 3); add('Hard', plate(inset(o, -.0040), .006, .0020, [(o, .006, .0010)]), (30, 30, 33), f); add('Hard', disc(o, -.0052), (13, 13, 14), f)
    for i, k in enumerate(('blank', 'axle', 'blank')): picture(c, 'k_'+k, f.at(-.0310+i*.0310, 0, -.0004), .0270, .0440, .004, .006, .0020)
    x, z, w, h = LID; f = UP(x, float(YT(z))+.0036, z).turn('x', -2.4); o = rect(2*w, 2*h, .009, 3); add('Hard', plate(inset(o, -.0014), .006, .0004, [(o, .006, .0004)]), (12, 12, 13), f.at(0, 0, -.0030)); q = np.c_[.0215*np.cos(np.linspace(-pi/2, pi/2, 12))*.62, .0215*np.sin(np.linspace(-pi/2, pi/2, 12))]; m = np.c_[.0445-q[:, 0], q[:, 1]][::-1]*[1, 1]
    add('Hard', plate(inset(o, .0006), .008, .0026, seg=2), (31, 31, 34), f); t = np.linspace(-1.35, 1.35, 12); add('Detail', tube(f(np.stack([.0440-.0150*np.cos(t), .0200*np.sin(t), 0*t+.0004], 1)), .0014, 6, f.z), sw='chrome')
    x, z, w, h = HB; f = UP(x, float(YT(z))+.0030, z).turn('x', -2.4); o = rect(2*w, 2*h, .012, 4); add('Hard', plate(inset(o, -.0036), .006, .0018, [(o, .006, .0010)]), (30, 30, 33), f); add('Hard', disc(inset(o, -.0004), -.0040), (12, 12, 13), f)
    a, b = A(-.0480, -.2440, .0350), A(-.0480, -.1590, -.2120); d = unit(b-a); Ln = np.linalg.norm(b-a); f = Fr.look(a, d, (0, 1, 0)); e = np.linspace(0, 2*pi, 16, endpoint=False); sq = lambda v: np.sign(v)*np.abs(v)**.82; ring = lambda t, r, k=1.22: f(np.c_[sq(np.cos(e))*r, sq(np.sin(e))*r*k, np.full(16, t*Ln)])
    add('Leather', loft([ring(t, r, k) for t, r, k in ((-.10, .0150, 1.6), (.06, .0150, 1.9), (.18, .0148, 1.7), (.30, .0142, 1.45), (.38, .0128, 1.25))]), (25, 25, 27), None, 70); add('Handbrake', loft([ring(t, r) for t, r in ((.30, .0100), (.40, .0122), (.47, .0136), (.60, .0138), (.80, .0140), (.90, .0142), (.935, .0132))], cap1=True), (31, 31, 34), None, 60)
    add('Handbrake', loft([ring(t, r) for t, r in ((.930, .0118), (.950, .0120), (.962, .0098), (.966, .0074), (.992, .0074), (1., .0056))], cap1=True), SILVER, None, 40); s_ = np.linspace(.45, .905, 12); [threads(c, 'Handbrake', f([[k*.0024, .0137*1.22+.0002, t*Ln] for t in s_]), f.y, .0056, .0040, .0010, .0007) for k in (-1, 1)]; c.info['moves'].update(Handbrake=dict(part='Handbrake', at=a.round(4).tolist(), axis=[1, 0, 0], deg=20), Lever=dict(part='GearLever', at=B([0, .006, .01]).round(4).tolist(), axis=[1, 0, 0]))
    # the arm rest: a padded lid with red thread along both edges, its box below
    f = UP(X0, -.1300, .1960); W, H = .1760, .2680; g, X, Y = pillow(W, H, .030, side=0, crown=.007, nx=8, ny=7, edge=.02, round_=.20, corner=.10); g[..., 1] -= H/2; add('Leather', flip(grid(g)) if False else grid(np.swapaxes(g, 0, 1)), SEAT, f.at(0, 0, -.0230), 60); q = np.concatenate([g[0], g[1:, -1], g[-1, ::-1][1:], g[1:-1, 0][::-1]]); r2 = q.copy(); r2[:, 2] = -.030; add('Leather', loft([r2, q]), SEAT, f.at(0, 0, -.0230), 60)
    for sx in (-1, 1): i = np.argmin(np.abs(X-sx*.80)); L = f.at(0, 0, -.0230)(g[2:-3, i]); ribbon(c, 'Detail', L, f.z*.95+f.x*sx*.3, .0066)
    x_ = [(.0850, -.4250), (.0830, -.3300), (.0800, -.2300), (.0790, -.1840), (.0760, -.1700)]; Q = []
    for z in (.0660, .0720, .20, .3180, .3260): k = 1 if .07 < z < .32 else .93; Q.append([[X0-a*k, b, z] for a, b in x_]+[[X0+a*k, b, z] for a, b in x_[::-1]])
    add('Hard', to_(grid(np.array(Q)), (0, 1, 0)), LOW, crease=50)
    for zz, s in ((.0660, -1), (.3260, 1)): o = np.array([[a*.93*k, b] for k, r in ((-1, x_), (1, x_[::-1])) for a, b in r]); V, F = fill(o if Polygon(o).exterior.is_ccw else o[::-1]); add('Hard', (np.c_[X0+V[:, 0], V[:, 1], np.full(len(V), zz)], F if s > 0 else F[:, ::-1]), LOW)
def feet(c):
    """Metal pedals: holes above, slanted rubber bars below; a tall gas pedal; a ribbed foot rest; mats with red piping."""
    add = c.add; MET = (160, 162, 166)
    def ped(part, x, y, z, up, w, h, arm, tall=False):
        f = Fr.look((x, y, z), (0, np.sin(rad(up)), np.cos(rad(up)))); o = poly([(-w*.44, -h/2), (w*.44, -h/2), (w/2, h*.25), (w*.46, h/2), (-w*.46, h/2), (-w/2, h*.25)], .009, 2); bend = lambda x, y: -(y/h)**2*.010; ho = [(circle(.0032, 6, i*w*.24, h*.33+(abs(i) == 1)*-.002), .003, .0005) for i in (-1, 0, 1)]; add(part, plate(o, .0060, .0016, ho, bend=bend, ys=(-h*.25, 0)), MET, f, 40); add(part, plate(inset(o, -.0030), .010, .0020), (22, 22, 24), f.at(0, 0, -.0068), 40)
        for k in np.linspace(-.36, .14, 5 if tall else 3): q = A((-w*.36, k*h-.0055), (w*.34, k*h+.0040), (w*.34, k*h+.0100), (-w*.36, k*h+.0005)); add(part, shift(plate(q, .0060, .0010), 0, 0, .0040-(k**2)*.010), (20, 20, 22), f)
        a = f([0, h*.1, -.014]); b = A(*arm); add(part, tube([a, (a+b)/2+A(0, -.01, -.02), b], np.array([[.0050, .0095]]*3), 6, (0, 0, 1)), (30, 30, 32))
    ped('Pedal_Clutch', .2830, -.3450, -.7650, 28, .0600, .0640, (.2830, -.17, -.935)); ped('Pedal_Brake', .3850, -.3420, -.7650, 28, .0680, .0620, (.3850, -.17, -.935)); ped('Pedal_Gas', .4900, -.3720, -.7950, 30, .0480, .1200, (.4900, -.19, -.945), True)
    pedal(c, 'Hard', Fr.look((.1850, -.4150, -.8550), (-.06, .60, 1)), .0600, .2000, 9, None, (30, 30, 32))
    for x, w, z0, z1 in ((-.395, .450, -.800, -.300), (.395, .450, -.770, -.300), (-.400, .480, .270, .520), (.400, .480, .270, .520)):
        o = rect(w, z1-z0, .05, 3 if z0 < 0 else 2); f = Fr.look((x, -.5270 if z0 > 0 else -.5240, (z0+z1)/2), (0, 1, 0), (0, 0, -1)); f = f if z0 > 0 else f.turn('x', 1.5); g = plate(o, .010, .003); add('Suede', g, tone(g[0], (29, 29, 32), .22, .06, 5), f); p = inset(o, .0050); add('Hard', tube(f(np.c_[p, np.full(len(p), .0006)]), .0030, 3, f.z, closed=True), (150, 24, 28)); add('Hard', plate(rect(.17, .13, .012, 3, 0, -.05), .003, .001), (24, 24, 26), f.at(0, 0, .0038)) if z0 < 0 and x > 0 else None

# ---------------------------------------------------------------- seats
def pad_(c, part, f, o, lift=.0, puff=.006, rim=.0030, depth=.012, nx=4, ny=6, fr=None, pic=None, holes=(), col=SEAT, soft_=.016, turn=False):
    """One sewn panel of a seat: it follows the measured shape, swells between its seams and dips into a groove at them."""
    o = np.asarray(o, float); P = Polygon(o, [h[0] for h in holes]); B = P.boundary; sg = -1 if fr is not None else 1; bend = lambda x, y: f(x, sg*y)+lift+puff*(1-np.exp(-shapely.distance(shapely.points(np.asarray(x), np.asarray(y)), B)/soft_)); lo, hi = o.min(0), o.max(0); uv = None
    if pic: u = c.sheet.uv[pic]; S = A(*c.sheet.size_m[pic]); k = max(1, *((hi-lo)/S)); uv = (*lo, *(lo+S*k), *u)
    g = plate(o, depth, rim, holes, uvbox=uv, xs=np.linspace(lo[0], hi[0], nx+1)[1:-1], ys=np.linspace(lo[1], hi[1], ny+1)[1:-1], bend=bend); c.add(part, g, (255, 255, 255) if pic else tone(g[0], col, .07, .12, 13), fr or FRONT, 60)
def both(o): return [np.asarray(o, float), (np.asarray(o, float)*[-1, 1])[::-1]]
def wings(Y, X_, n_in=5):
    """A side wing as a skin: Y = stations along it, X_(y) -> points of the section there (first the seam at the cloth, crest at n_in). Rows slant towards the crest, as the sewn seams do."""
    P = []
    for j, y in enumerate(Y):
        w = np.exp(-((y+.030)/.075)**2)*.110; n = len(X_(y)); P.append([[*X_(yy)[i][:1], yy, X_(yy)[i][1]] for i, yy in ((i, y+w*(min(i, n_in+2)/(n_in+2)-.5)) for i in range(n))])
    return np.array(P)
def seat_(c, O=None):
    """One shell seat with built-in head rest, two open loops at the neck, deep sides; x is measured from the seat's own middle."""
    add = c.add; xc = .3555; f0 = Fr((xc, 0, 0), (1, 0, 0), (0, 1, 0)); fu = Fr((xc, 0, 0), (1, 0, 0), (0, 0, -1)); T = _Turned(c, Fr((xc, 0, 0), (-1, 0, 0), (0, 1, 0)))
    zc, zb = curve([-.35, -.15, -.02, .08, .14, .20, .30, .40, .45], [.0830, .1550, .2050, .2420, .2680, .2960, .3250, .3490, .3620]), curve([-.35, -.27, -.10, .05, .17, .25, .45], [.2020, .2320, .3000, .3580, .3940, .4000, .3990]); FS = lambda x, y: zc(y)+np.asarray(x)**2*(1.15*smooth(.17, .25, y)-.35*smooth(.15, .05, y)); BS = lambda x, y: zb(y)-.8*np.asarray(x)**2
    H, W_ = curve([-.345, -.325, -.28, -.22, -.15, -.08, 0, .08, .125, .150, .166, .177], [.0200, .0480, .0840, .1040, .1080, .0940, .0660, .0470, .0420, .0360, .0220, .0040]), curve([-.345, -.27, -.20, -.13, -.06, 0, .05, .10, .140, .166, .177], [.2160, .2500, .2680, .2700, .2540, .2380, .2400, .2560, .2720, .2680, .2480]); xi = curve([-.35, -.06, .06, .125, .18], [.1520, .1490, .1455, .1440, .1450])
    def sec(y):
        h, w, a, z = float(H(y)), float(W_(y)), float(xi(y)), float(FS(.15, y)); k = a+.60*(w-a); b = float(zb(y)); s = lambda u: a+u*(k-a); r = lambda u: k+u*(w-k); return [(a, z+.0045), (a+.0050, z-.0060-.02*h), (s(.36), z-.0070-.46*h), (s(.66), z-.0070-.80*h), (s(.88), z-.0065-.96*h), (s(1.06), z-.0060-h), (r(.40), z-.0050-.92*h), (r(.74), z-.0020-.66*h), (r(.96), z-.24*h), (w, z+.0400), (w-.0020, b-.0620), (w-.0120, b-.0330), (w-.0400, b-.8*(w-.04)**2)]
    raw_ = sec
    def sec(y): q = np.array(raw_(min(y, .148))); k = float(np.sqrt(max(0., 1-(max(y-.146, 0)/.0385)**2))); m = A(q[0, 0]+.045, q[-1, 1]-.045); return [tuple(v) for v in m+(q-m)*[.35+.65*k, k]]
    Y = np.array([-.342, -.318, -.275, -.220, -.160, -.100, -.0400, .0200, .0750, .1180, .1480, .1640, .1750, .1820, .1845]); P = wings(Y, sec)
    for s in (-1, 1):
        for (a, b), part, col in (((0, 8), 'Leather', SEAT), ((7, 14), 'Suede', SUEDE)):       # above the slanting seam the front of the shoulder is suede
            Q = P[a:b+1] if part == 'Leather' else P[a:b+1, :7]; add(part, *(lambda g: (g, tone(g[0], col, .08, .14, 13)))(to_(grid(Q*[s, 1, 1]), (0, 0, -1) if part != 'Leather' else (s*.6, 0, -1))), f0, 60)
        add('Leather', *(lambda g: (g, tone(g[0], SEAT, .08, .14, 13)))(to_(grid(P[8:, 6:]*[s, 1, 1]), (s, 0, 0))), f0, 60)
    # (the leather part ends where the suede begins: the row between them is shared)
    wb = lambda y: min(float(W_(min(y, .148)))-.0400, np.interp(y, [.148, .170, .200], [.240, .205, .160])); bk = np.array([[[x*wb(y)+np.sign(e)*.0110, y, float(zb(y))-.8*(x*wb(y))**2-.0030*(y > .15)-.0170*abs(e)] for x, e in ((-1, -1), (-1, 0), (-.5, 0), (0, 0), (.5, 0), (1, 0), (1, 1))] for y in np.r_[Y[:11][::2], .172, .198]]); g = to_(grid(bk), (0, 0, 1)); add('Leather', g, tone(g[0], (31, 31, 34), .08, .16, 15), f0, 60)
    lay_ = lambda part, q, **k: pad_(T, part, lambda x, y: -FS(-np.asarray(x), y), q, fr=None, **k); arc = [(x, .1310-.0250*(x/.1440)**2) for x in np.linspace(.1440, -.1440, 7)]
    lay_('Detail', np.r_[[(-.1480, -.0535), (.1480, -.0535)], arc], puff=.0070, nx=4, ny=4, pic='cloth'); lay_('Detail', A((-.1510, -.3300), (.1510, -.3300), (.1480, -.0580), (-.1480, -.0580)), puff=.0070, nx=4, ny=5, pic='cloth'); lay_('Leather', np.r_[[(x, .1335-.0250*(x/.1440)**2) for x in np.linspace(-.1440, .1440, 7)], [(.1450, .1700), (.1300, .1860), (-.1300, .1860), (-.1450, .1700)]], puff=.0070, nx=4, ny=2)
    # head and neck: pad, two frames with an opening for a belt, sides, back
    head = A((.1960, .1620), (.1850, .1950), (.1720, .2300), (.1540, .2650), (.1385, .3060), (.1250, .3500), (.1130, .3900), (.0980, .4150), (.0760, .4320), (.0400, .4385)); o = np.r_[head, [(0, .4400)], (head*[-1, 1])[::-1]]; o = o if Polygon(o).exterior.is_ccw else o[::-1]
    loop, frame = poly([(.0600, .2220), (.1420, .2140), (.1235, .2715), (.0650, .2660)], .008, 2), poly([(.0340, .1900), (.1780, .1830), (.1375, .3040), (.0460, .2900)], [.012, .012, .014, .016], 2)
    lay_('Leather', np.r_[[(-.0300, .1885), (.0300, .1885), (.0420, .2930), (.1370, .3075)], head[5:]*[.980, .998], [(0, .4385)], (head[5:]*[-.980, .998])[::-1], [(-.1370, .3075), (-.0420, .2930)]], puff=.0080, nx=4, ny=6); [lay_('Detail', q, puff=.0020, nx=2, ny=2, pic='woven', holes=[(l, .012, .0030)]) for q, l in zip(both(frame), both(loop))]
    R = inset; w3 = lambda q, z: np.c_[q, z]; zf, z2 = FS(*o.T), BS(*o.T); g = to_(loft([w3(R(o, .0060), zf-.0020), w3(R(o, .0005), zf+.0080), w3(o, zf*.5+z2*.5), w3(R(o, .0050), z2-.0120), w3(R(o, .0185), z2-.0006), w3(R(o, .0260), z2-.0040)]), -1); add('Leather', g, tone(g[0], SEAT, .08, .14, 17), f0, 60); loops = [np.asarray(l) for l in both(loop)]; q = R(o, .0200); g = to_(plate(q, .001, 0, [(l, 0, 0) for l in loops], xs=(-.10, 0, .10), ys=(.20, .28, .34, .40), bend=lambda x, y: BS(x, y)), (0, 0, 1)); add('Leather', g, (31, 31, 34), f0, 60)
    for l in loops: add('Leather', to_(loft([w3(l, FS(*l.T)+.0090), w3(l, BS(*l.T)+.0004)]), 1), (25, 25, 27), f0, 60)
    # cushion: ribbed cloth that runs over the front edge, deep sides
    yc = curve([-.40, -.385, -.36, -.30, -.20, -.10, 0, .10], [-.2240, -.2150, -.2090, -.2260, -.2640, -.3030, -.3410, -.3780]); CT = lambda x, z: yc(z)+.35*np.asarray(x)**2; hc, wo, xa = curve([-.392, -.375, -.34, -.28, -.20, -.10, 0, .07], [.0030, .0140, .0360, .0620, .0800, .0790, .0700, .0600]), curve([-.392, -.375, -.335, -.27, -.16, -.06, .07], [.2050, .2230, .2410, .2490, .2530, .2510, .2380]), curve([-.392, -.35, -.20, 0, .07], [.1950, .1930, .1720, .1560, .1510])
    q = [(-float(xa(z))+.002, -z) for z in np.linspace(.072, -.380, 7)]; pad_(c, 'Detail', CT, np.r_[A(*q)*[-1, 1], A(*q)[::-1]], .0, .0070, nx=4, ny=7, fr=fu, pic='cloth')
    def sc(z): h, w, a, y = float(hc(z)), float(wo(z)), float(xa(z)), float(CT(.16, z)); k = a+.56*(w-a); s = lambda u: a+u*(k-a); r = lambda u: k+u*(w-k); lo = -.385+.02*smooth(-.33, -.39, z); return [(a, y-.0045), (a+.0050, y+.0060+.02*h), (s(.36), y+.0070+.48*h), (s(.68), y+.0070+.83*h), (s(1.), y+.0060+h), (r(.42), y+.0050+.94*h), (r(.78), y+.0020+.66*h), (r(.97), y+.18*h), (w, y-.0450), (w-.0040, max(lo, y-.10)), (w-.0180, lo)]
    zs = np.array([.070, .010, -.080, -.170, -.250, -.315, -.360, -.384, -.392]); C_ = np.array([[[x, y, z] for x, y in sc(z)] for z in zs])
    for s in (-1, 1): g = to_(grid(C_*[s, 1, 1]), (s*.5, 1, 0)); add('Leather', g, tone(g[0], SEAT, .08, .14, 19), f0, 60)
    x = np.linspace(-.198, .198, 7); y0 = CT(x, 0*x-.382); g = to_(grid(np.array([np.stack([x, y0+.0050, 0*x-.3810], 1), np.stack([x, y0-.0070, 0*x-.3935], 1), np.stack([x, y0-.0450, 0*x-.3990], 1), np.stack([x, y0-.1100, 0*x-.3880], 1), np.stack([x, 0*x-.3850, 0*x-.3600], 1)])), (0, 0, -1)); add('Leather', g, tone(g[0], SEAT, .08, .14, 21), f0, 60)
    # one red double seam along each crest
    for s in (-1, 1):
        for S_, L in ((P[1:-2], 6), (C_[1:-2], 5)): a, b, p = S_[:, L-1], S_[:, L+1], S_[:, L]; t = np.gradient(p, axis=0); n = unit(np.cross(b-a, t)); n = n*np.sign((n*(A(0, .3, -1) if L == 6 else A(0, 1, 0))).sum(1, keepdims=True)); ribbon(c, 'Detail', f0(p*[s, 1, 1]), n*[s, 1, 1], .0068, lift=.0016)
        h_ = np.linspace(.318, .400, 4); hx = s*(np.interp(h_, head[4:9, 1], head[4:9, 0])-.0200); ribbon(c, 'Detail', f0(np.stack([hx, h_, FS(hx, h_)-.0090], 1)), np.stack([hx*2.2, 0*h_+.2, 0*h_-1], 1), .0066, lift=.0014)
    rails(c, A(xc, -.300, .10), (-.17, .17), 4, .030, (24, 24, 26)); add('Hard', bar(.38, .40, .030, .008), (22, 22, 24), Fr.look((xc, -.4350, -.150), (0, 1, .06), (0, 0, -1))); add('Hard', plate(rect(.050, .30, .012, 2), .022, .005), (28, 28, 30), Fr.look((xc+.2530, -.395, -.07), (1, 0, 0), (0, 0, -1)))        # frame, side cover with its lever
    q = A(xc-.2560, -.3080, .020); g = Fr(q, (0, .25, -1), (0, 1, 0)); add('Hard', rbox(.030, .085, .018, .005), (17, 17, 19), g); add('Detail', key(.020, .024, .004, .001), fr=Fr(q+A(0, .0450, 0), (1, 0, 0), (0, 0, -1)), sw='red')
class _Turned:
    """Adds pieces drawn in the plane of a frame that looks forward."""
    def __init__(s, c, fr): s.c, s.fr, s.sheet = c, fr, c.sheet
    def add(s, part, g, col=(255, 255, 255), fr=None, crease=42, **k): return s.c.add(part, g, col, s.fr, crease, **k)
def outline_(T, ax, tidy=.0025):
    """The outline of a loose piece seen along an axis."""
    from shapely.ops import unary_union
    a, b, _ = AXES[ax]; g = unary_union([Polygon(t[:, [a, b]]).buffer(6e-4) for t in T if Polygon(t[:, [a, b]]).area > 1e-7]); g = max(getattr(g, 'geoms', [g]), key=lambda v: v.area).buffer(.004).buffer(-.004).simplify(tidy); return np.array(g.exterior.coords)[:-1]
def near_(a, b):
    from scipy.spatial import cKDTree
    return cKDTree(b).query(a)[0]
def bench_(c, O, car):
    """The rear bench: its leather keeps the old, measured shape (the doors' backing and the belts, which stay, fit it); new ribbed cloth with a real swell, arm-rest lid and head rests on it."""
    add = c.add; k = 'Body_Cabin_p2'; l = islands(car.P[k], car.UV[k]); lea = np.isin(l, (4, 8, 130, 71)); p = np.array(car.P[k][lea], float); w = p.reshape(-1, 3); _, i = np.unique((w*2000).round().astype(int), axis=0, return_inverse=True); i = i.ravel(); v = np.zeros((i.max()+1, 3)); np.add.at(v, i, np.repeat(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]), 3, 0)); vn = unit(v[i]); far = .0200*(1-smooth(-.05, .45, vn[:, 0]*np.sign(w[:, 0])))*smooth(.445, .505, np.abs(w[:, 0]))*smooth(-.32, -.23, w[:, 1])*smooth(.60, .70, w[:, 2])*smooth(.004, .040, near_(w, np.array(car.P[k][np.isin(l, (5, 148, 7, 135, 6, 113, 0, 149, 1, 141))], float).reshape(-1, 3))); p0 = p; p = (w+vn*far[:, None]).reshape(-1, 3, 3); q = (far.reshape(-1, 3).min(1) > .003) & (np.abs(p0[..., 0]).mean(1) < .60); c.raw('Leather', p0[q], (20, 20, 22), 55, 'old'); c.raw('Leather', p, SEAT, 55, 'old'); c.L[-1]['c'] = tone(p.reshape(-1, 3), SEAT, .07, .15, 23).reshape(-1, 3, 3); c.bench = lea; fu = up_fr(); ccw = lambda q: q if Polygon(q).exterior.is_ccw else q[::-1]
    for up, back in (((7008, 7010, 7012), 7011), ((7001, 7003, 7005), 7006)):
        T = O.pick(*up); o = outline_(T, 'y'); f = field(T, 'y', (o[:, 0].min(), o[:, 0].max()), (o[:, 1].min(), o[:, 1].max()), .05, -1, .8, .01); q = ccw(np.array(Polygon(o*[1, -1]).segmentize(.09).exterior.coords)[:-1]); pad_(c, 'Detail', f, q, lift=.0008, puff=.0080, nx=4, ny=5, fr=fu, pic='cloth')
        T = O.pick(back); q = np.asarray(T, float).reshape(-1, 3, 3); q = q[np.abs(q[..., 0]).max(1) > .47]; c.raw('Leather', q*A(1.035, 1.02, 1)+A(0, 0, .0045), (20, 20, 22), 55, 'old'); o = outline_(T, 'z'); f = field(T, 'z', (o[:, 0].min(), o[:, 0].max()), (o[:, 1].min(), o[:, 1].max()), .45, 1, .8, .01); q = ccw(np.array(Polygon(o*[-1, 1]).segmentize(.09).exterior.coords)[:-1]); pad_(_Turned(c, Fr((0, 0, 0), (-1, 0, 0), (0, 1, 0))), 'Detail', (lambda f: lambda x, y: -f(-np.asarray(x), y))(f), q, lift=.0008, puff=.0080, nx=4, ny=5, pic='cloth')
    T = O.pick(2075, 2077); f = field(T, 'z', (-.10, .10), (-.18, .21), .45, 1, 1.2, .01); lid = rect(.1880, .3860, .018, 3, 0, .0150); pad_(_Turned(c, Fr((0, 0, 0), (-1, 0, 0), (0, 1, 0))), 'Leather', lambda x, y: -f(0*x, y)-.0040, lid, puff=.0110, nx=3, ny=5, depth=.030); add('Hard', plate(rect(.060, .014, .005, 2), .004, .0014), (20, 20, 22), Fr.look((0, .1840, float(f(0, .1840))-.0090), (0, .45, -1)))
    for x, w, h, y0, z0, tp in ((-.336, .2120, .1560, .3430, 1.2950, .72), (.336, .2120, .1560, .3430, 1.2950, .72), (0, .1800, .1120, .3480, 1.3000, .94)):      # head rests
        f = Fr.look((x, y0, z0), (0, .30, -1)); R_ = []
        for v, kw, kd in ((-.50, .90, .50), (-.45, .98, .86), (-.20, 1., 1.), (.18, .955, .98), (.38, .87, .84), (.47, .76, .58), (.50, .60, .30)): t = 1+(tp-1)*max(0, v)*2; o = rect(w*kw*t, .118*kd*(1 if x else .85), .036*kd, 2); R_.append(np.c_[o[:, 0], np.full(len(o), v*h), -o[:, 1]+.010*np.cos(o[:, 0]/w*2.2)])
        g = to_(loft(np.array(R_), True, True), -1); add('Leather', g, tone(g[0], SEAT, .07, .15, 29), f, 60); [add('Detail', tube([(x+s*.055, y0-h*.42, z0+.012), (x+s*.055, .27, z0+.040)], .0052, 6, caps=False), sw='satin') for s in (-1, 1)]
        for s in (-1, 1): yy = np.linspace(-.40, .40, 6)*h; xx = s*(w/2*np.interp(yy/h, [-.4, 0, .25, .40], [.99, .985, .94*(1+(tp-1)*.5), .87*(1+(tp-1)*.8)])-.022); ribbon(c, 'Detail', f(np.stack([xx, yy, 0*yy+.0595*(1 if x else .86)+.0030], 1)), f.z*.95+f.x*s*.25, .0066)
# ---------------------------------------------------------------- what stays from the old shell, roof
def shell(c, car, O):
    """Roof lining, pillars, floor, sills and rear shelf stay the old ones, in the Japanese car's black; everything else of the old inside goes."""
    c.taken = {}; KEEP = dict(Body_Cabin_p1=((12, 'Suede', ROOF), (63, 'Suede', (32, 32, 34)), (0, 'Suede', (32, 32, 34)), (3, 'Hard', (18, 18, 20)), (10, 'Suede', CARPET), (1, 'Hard', (30, 30, 33)), (67, 'Hard', (30, 30, 33)), (30, 'Suede', CARPET), (28, 'Suede', CARPET), (55, 'Suede', CARPET), (56, 'Suede', CARPET), (68, 'Hard', (24, 24, 26))),
        Body_Cabin_p2=((18, 'Suede', ROOF), (22, 'Hard', (20, 20, 22)), (11, 'Suede', CARPET), (3, 'Hard', (31, 31, 34)), (150, 'Hard', (31, 31, 34)), (2, 'Suede', (33, 33, 35)), (136, 'Suede', (33, 33, 35)), (9, 'Suede', (32, 32, 34)), (128, 'Suede', (32, 32, 34)), (108, 'Suede', (35, 35, 37)), (13, 'Hard', (24, 24, 26)), (144, 'Hard', (24, 24, 26)),
            *[(i, 'Hard', (27, 27, 29)) for i in (1, 141)], *[(i, 'Leather', SEAT) for i in (5, 148, 7, 135, 6, 113)], *[(i, 'Hard', (22, 22, 24)) for i in (15, 147, 20, 143)]), Body_Cabin_p3=((9, 'Hard', (22, 22, 24)),), Body_Cabin_p4=((37, 'Suede', (35, 35, 37)), (176, 'Hard', (22, 22, 24))))      # (15 147 20 143 9 176: the belts' guides on the pillars)
    for k, rows in KEEP.items():
        l = islands(car.P[k], car.UV[k]); t = c.bench.copy() if k == 'Body_Cabin_p2' else np.zeros(len(l), bool)
        for i, part, col in rows: q = l == i; c.raw(part, car.P[k][q], col, 45, 'old'); t |= q
        c.taken[k] = t
    x = np.linspace(-.610, .610, 7); y = curve([1.395, 1.43, 1.52, 1.56, 1.68, 1.78], [.2790, .2960, .3130, .3120, .3310, .3370]); g = to_(grid(np.array([np.stack([x, y(0*x+z)-.0040*(x/.6)**2, 0*x+z], 1) for z in (1.395, 1.43, 1.52, 1.60, 1.70, 1.785)])), (0, 1, 0)); c.add('Suede', g, tone(g[0], (31, 31, 33), .10, .25, 41))      # a plain new rear shelf with two speaker lids and the high brake lamp's housing
    for s in (-1, 1): q = Fr.look((s*.390, float(y(1.60))+.0050, 1.600), (0, 1, -.13), (0, 0, -1)); c.add('Hard', plate(rect(.200, .130, .040, 3), .008, .003), (24, 24, 26), q); c.add('Detail', disc(rect(.180, .110, .032, 3), .0040), fr=q, sw='dark')
    c.add('Hard', rbox(.200, .030, .060, .006), (22, 22, 24), Fr((0, .3440, 1.6900)))
    for sx in (-1, 1):
        for z0, z1, ya_, yb_ in ((-.0050, .1950, .5820, .5880), (.7350, .9250, .5930, .5780)): P = np.array([[sx*.5230, ya_, z0], [sx*.5120, ya_-.0360, z0+.018], [sx*.5060, ya_-.0560, z0+.045], [sx*.5060, yb_-.0560, z1-.045], [sx*.5120, yb_-.0360, z1-.018], [sx*.5230, yb_, z1]]); c.add('Hard', tube(P, np.array([[.0110, .0070]]*6), 6, (sx, .5, 0)), (30, 30, 33), None, 60)
    f = Fr.look((0, .5130, -.2200), (0, -1, -.16), (0, 0, -1)); add = c.add                    # lamp console with two warm map lights, mirror
    add('Hard', plate(rect(.2100, .0860, .018, 4), .014, .0045, seg=2), (33, 33, 36), f); [add('Detail', plate(rect(.0560, .0470, .010, 3), .004, .0014), fr=f.at(s*.0660, .0020, .0030), sw='lamp') for s in (-1, 1)]; [add('Hard', plate(rect(.0200, .0150, .003, 2), .004, .0014), (46, 47, 50), f.at(x, .004, .0034)) for x in (-.0140, .0140)]; add('Hard', plate(rect(.050, .012, .004, 2), .002, .0006), (14, 14, 15), f.at(0, -.0240, .0020))
    mirror_in(c, Fr.look((.0040, .4818, -.3542), (.2087, -.0774, .9749)), w=.2460, h=.0700, stem=(0, .5230, -.4350), part='Detail')      # round the old glass, which is part of the body's trim and stays

# ---------------------------------------------------------------- doors
def table(rows, z0, z1, nz=70, ny=150, y0=-.42, y1=.26):
    """x of a door card at any (z, y), from its rows."""
    Z, Y = np.linspace(z0, z1, nz), np.linspace(y0, y1, ny); t = np.array([(lambda q: np.interp(Y, q[::-1, 1], q[::-1, 0]))(np.array(rows(z))) for z in Z]); I = RegularGridInterpolator((Z, Y), t, bounds_error=False, fill_value=None); return at_(I)
WING = {}
def backing(car, D, s):
    """The door's black backs stay in the game and keep the old card's shape (the dash's end piece too, it hangs on the front door): how far in they stand at any (z, y). The new card lies 5 mm in front of them."""
    from scipy.ndimage import minimum_filter; from scipy.spatial import cKDTree as KD
    p = np.asarray(car.P[D+'__Body_JambCover'], float)
    if '2' not in D:                                                                         # without the end piece: that one keeps its old skin
        q = car.P[D+'__Body_Cabin_p1']; l = islands(q, car.UV[D+'__Body_Cabin_p1']); k = np.isin(l, [i for i in np.unique(l) if q[l == i][..., 2].max() < -.565 and q[l == i][..., 1].max() < .167 and q[l == i][..., 1].min() < .08 and np.abs(q[l == i][..., 0]).min() < .672]); WING[D] = k; d = KD(q[k].reshape(-1, 3)).query(p.reshape(-1, 3))[0].reshape(-1, 3).max(1); e = KD(q[~k].reshape(-1, 3)).query(p.reshape(-1, 3))[0].reshape(-1, 3).max(1); p = p[~((d < .008) & (d < e))]
    zz, yy = np.arange(-.80, 1.27, .010), np.arange(-.45, .30, .008); g, h = np.meshgrid(zz, yy, indexing='ij'); t, _ = Tree(p).hit(np.stack([0*g+s*.45, h, g], -1).reshape(-1, 3), np.tile([float(s), 0, 0], (g.size, 1)), 1.); t = np.where(np.isfinite(t) & (t < 1), t+.45, .90).reshape(g.shape); t = minimum_filter(t, (3, 1)); return at_(RegularGridInterpolator((zz, yy), t, bounds_error=False, fill_value=.90))
def held(rows, J, gap=.0050):
    """The card's rows, never deeper than the backing allows."""
    def f(z): v = np.array(rows(z)); v[:, 0] = np.minimum(v[:, 0], J(np.full(len(v), float(z)), v[:, 1])-gap); return [tuple(q) for q in v]
    return f
def sheet_(rows, za, zb, T, x_edge, J, more=(.030, .036)):
    """The card's skin between a front edge za(y) and a rear edge zb(y); at both it turns back into the door and runs on as a flat rim."""
    n = len(rows(0)); T = np.r_[-1, T, 2]; G = np.zeros((len(T), n, 3))
    for i in range(n):
        y = rows((float(za(0))+float(zb(0)))/2)[i][1]; a, b = float(za(y)), float(zb(y))
        for j, t in enumerate(T):
            z = a-more[0] if t < 0 else b+more[1] if t > 1 else a+(b-a)*t; x, y_ = rows(min(max(z, a), b))[i]; e = 1. if t < 0 or t > 1 else min(1., max(0, 1-t/.030, (t-.970)/.030)); x = x+(x_edge-x)*e**2*(x < x_edge); G[j, i] = [min(x, float(J(z, y_))-.0050), y_, z]
    G[:3, 1:, 1] = np.minimum.accumulate(G[:3, 1:, 1], 1)                                     # rows never cross at the front edge
    return to_(grid(G), (-1, 0, 0))
def old_door(c, car, D, part, sw=None):
    """The window frame and the door's outer edge stay the old ones, in black."""
    for k in [k for k in car.P if k.startswith(D+'__Body_Cabin')]:
        p = car.P[k]; ax = np.abs(p[..., 0]); q = (ax.min(1) > .7600) & (p[..., 1].min(1) > .15) | (p[..., 1].min(1) > .205) & (ax.min(1) > .60) & ((p[..., 1].max(1) > .262) | (p[..., 2].max(1) < -.55)); c.taken[k] = q
        l = islands(p, car.UV[k])
        if '2' in D: [q.__setitem__(l == i, True) for i in np.unique(l) if p[l == i][..., 1].min() < -.40 and p[l == i][..., 1].max() > .55]
        if '2' not in D:
            [q.__setitem__(l == i, True) for i in np.unique(l) if p[l == i][..., 1].min() > .157 and p[l == i][..., 2].max() < -.605 and p[l == i][..., 2].min() < -.70]
            if k in (D+'__Body_Cabin_p1',): c.raw(part, p[WING[D]], TOP, 45, 'old')
        if q.any():
            c.raw(part, p[q], (255, 255, 255) if sw else (25, 25, 27), 40, 'old')
            if sw: c.L[-1]['uv'][:] = c.sheet.sw(sw)
def pull_(c, D, h, part='Hard', k=1.):
    """The bowl with the bright lever and the lock knob beside it; h.x points to the front of the car."""
    o = rect(.1120*k, .0600, .012, 2); add = c.add; P = dict(part=D+'.'+part); hard = (lambda g, col, sw, fr: add(D+'.Hard', g, col, fr, 50)) if part == 'Hard' else (lambda g, col, sw, fr: add(D+'.Detail', g, fr=fr, sw=sw, crease=50))
    hard(loft([ring3(inset(o, -.0085), -.0030), ring3(inset(o, -.0065), .0042), ring3(o, .0032), ring3(o, -.0030)]), (36, 36, 39), 'key', h); hard(recess(o, .020, .005), (15, 15, 17), 'black', h); f = h.at(0, -.0060, -.0030); x = np.linspace(-.046, .030, 5)*k
    add(D+'.Detail', sweep(f(np.stack([x, .0065*np.sin((x/k+.046)/.076*1.5)-.004, .0040-.0055*((x/k+.008)/.038)**2], 1)), rect(.0060, .0190, .0026, 1), f.y, scale=np.linspace(.72, 1.06, 5)), sw='satin'); hard(plate(rect(.0230, .0240, .004, 2), .010, .0024), (44, 45, 48), 'key', h.at(.0420*k, .0100, -.0020)); add(D+'.Detail', bar(.0120, .0044, .0004, faces='F'), fr=h.at(.0420*k, .0040, -.0008), sw='red')
def key_on(c, D, f, n, x, y, w, h, z, tilt=0, d=.007):
    """One raised key that shows its own piece of the drawing n; x, y = its middle in the drawing, mm from the upper left."""
    u = c.sheet.uv[n]; W, H = np.array(c.sheet.size_m[n])*1000; q = (u[0]+(x-w/2)/W*(u[2]-u[0]), u[3]-(y+h/2)/H*(u[3]-u[1]), u[0]+(x+w/2)/W*(u[2]-u[0]), u[3]-(y-h/2)/H*(u[3]-u[1])); g = key(w/1000, h/1000, d, .0016, q); V = g[0].copy(); V[:, 2] += np.where(V[:, 2] > -.004, np.clip(-V[:, 1]/h*2000, -1, 1)*tilt, 0); c.add(D+'.Detail', shift((V, g[1], g[2]), (x-W/2)/1000, (H/2-y)/1000, z), fr=f, keep=True)
def crisp(c, deg=28):
    """The last piece again without rounding its edges in the shading: on polished black a soft edge smears over the whole face."""
    l = c.L[-1]; V = l['p'].reshape(-1, 3); l['n'] = normals(V, np.arange(len(V)).reshape(-1, 3), deg)
def door(c, car, s):
    add = c.add; c.m = s; D = 'Door_R' if s*c.side > 0 else 'Door_L'; O2 = 'DR' if s*c.side > 0 else 'DL'; Zk = [-.62, -.45, -.30, -.10, .05, .18]; ip = lambda *v: (lambda z: float(np.interp(z, Zk, v)))
    yl = ip(.1680, .1800, .1895, .2035, .2137, .2215); yb = lambda z: .0280+.1130*(z+.55); yt = lambda z: float(np.interp(z, [-.66, -.58, -.40, -.20, 0, .08, .12, .145], [.0720, .0790, .0945, .1165, .1370, .1430, .1420, .1340])); ya = curve([-.60, -.55, -.52, -.49, -.46, -.40, -.30, -.10, .12], [-.0320, -.0420, -.0560, -.0680, -.0740, -.0785, -.0850, -.0960, -.1040])
    u, xs, xr, xa, xl, xb = ip(.6860, .6850, .6860, .6930, .7000, .7040), ip(.6690, .6660, .6810, .6900, .6980, .7010), ip(.7010, .7110, .7200, .7130, .7130, .7160), ip(.6800, .6525, .6540, .6540, .6720, .6900), ip(.6800, .6680, .6690, .6690, .6810, .6900), ip(.6680, .6680, .6690, .6680, .6850, .7000)
    def rows(z):
        a, h, t, b = float(ya(z)), yl(z), yt(z), yb(z); k = float(smooth(-.600, -.500, z)*smooth(.135, .080, z)); r, p = xr(z), (xa(z) if k > .999 else xr(z)+(xa(z)-xr(z))*k); L = xl(z); v = [(.7700, h-.0060), (.7560, h), (.7220, h-.0015), (u(z)+.0140, h-.0090), (u(z)+.0030, h-.0260), (u(z), max(t+.012, h-.055)), (xs(z)+.0040, t+.0030), (xs(z)+.0060, b), (xs(z)+.0130, b-.0110), (r-.0060, min(b-.030, .030)), (r, a+.045), (r, a+.0050), (p+.0090, a-.0005), (p+.0010, a-.0060), (p+.0005, a-.0220), (p+(L-p)*.5, a-.0480), (L, -.1700)]
        return v+[(xb(z), -.2150), (xb(z)-.0010, -.3000), (xb(z)+.0020, -.3800), (xb(z)+.0080, -.3950), (.7300, -.4080), (.7520, -.4180), (.7560, -.4400)]
    za = curve([-.42, -.38, -.32, -.24, -.10, 0, .06, .12, .17, .22], [-.660, -.705, -.728, -.735, -.700, -.690, -.700, -.730, -.765, -.775]); zb = curve([-.42, -.38, -.34, -.30, -.20, -.10, 0, .10, .16, .22], [-.170, -.120, -.045, .020, .092, .132, .155, .176, .190, .200])
    T = np.r_[0, .02, .05, .13, .195, .235, .28, .33, .43, .56, .69, .81, .90, .96, 1.]; J = backing(car, O2, s*c.side); rows = held(rows, J); g = sheet_(rows, za, zb, T, .7520, J); hi = np.array([v[1] > yt(v[2])-.004 for v in g[0]]); add(D+'.Hard', g, np.where(hi[:, None], tone(g[0], (59, 60, 63), .09, .15, 31), tone(g[0], (37, 37, 40), .09, .15, 32)), None, 52); X = table(rows, -.76, .19); c.X = X
    # the gloss sweep over the whole door, ending in a point behind
    t = np.linspace(-.690, .030, 9); up_ = [(z, yt(z)) for z in t]; o = np.r_[[(z, yb(z)+.0035) for z in np.linspace(-.690, .148, 10)], [(.1400, .1220), (.1220, .1350), (.0850, .1420)], up_[::-1]]; zz = np.linspace(-.70, .16, 14); SX = curve(zz, gaussian_filter([min(float(X(z, yb(z)+k*(yt(z)-yb(z)))) for k in (.05, .5, .95)) for z in zz], .8, mode='nearest')); on_card(c, D, lambda z, y: SX(np.asarray(z)), o, .0060, .016, .0030, nx=9, ny=1); crisp(c); c.L[-1]['uv'][:] = c.sheet.sw('gloss')
    # leather panel under it with three slanting pairs of seams
    q = A((-.5150, .0210), (-.4700, -.0630), (-.4000, -.0710), (-.3000, -.0775), (-.1000, -.0890), (.1050, -.0960), (.1240, -.0500), (.1380, .0300), (.1450, .0880)); o = np.r_[q, [(z, yb(z)-.0160) for z in np.linspace(.135, -.500, 9)]]; o = np.array(Polygon(o).buffer(0).exterior.coords)[:-1]; o = o if Polygon(o).exterior.is_ccw else o[::-1]; on_card(c, D, X, o, .0045, .008, .0026, None, 'Hard', (30, 30, 33), nx=8, ny=3)
    for (z0, y0), (z1, y1) in (((-.352, .036), (-.268, -.066)), ((-.222, .050), (-.128, -.073)), ((-.084, .063), (.017, -.079))): e = np.linspace(0, 1, 7); z, y = z0+(z1-z0)*e, y0+(y1-y0)*e; ribbon(c, D+'.Detail', np.stack([X(z, y)-.0045, y, z], 1), np.stack([0*z-1, 0*z, 0*z], 1), .0110)
    pull_(c, D, Fr.look((float(X(-.490, .1290))-.0045, .1290, -.490), (-1, .12, 0), (0, 1, 0)))
    # dark console on the arm rest: mirror control up in front, four window keys, a bowl to pull, padded elbow part
    N, S_ = ('win4', .040) if s > 0 else ('win1', .024), lambda x, y: ya(-.40-y)-ya(-.40); f = Fr.look((.6790, float(ya(-.40))+.0062, -.40), (-.10, 1, 0), (0, 0, -1)); o = poly([(-.0190, -.1900), (.0230, -.1900), (.0230, .0900), (.0140, .1400), (-.0130, .1400), (-.0190, .0800)], [.006, .006, .02, .012, .012, .02], 3); cup = rect(.0270, .0900, .009, 3, .0010, -.1250); add(D+'.Hard', plate(o, .010, .0024, [(cup, .006, .0014)], ys=np.linspace(-.17, .13, 7), bend=S_), (34, 34, 37), f); a3 = np.c_[cup, S_(0, cup[:, 1])]; add(D+'.Hard', recess(cup, .022, .003), (13, 13, 14), Fr(f([0, 0, float(S_(0, -.125))-.001]), f.x, f.y))
    n, w = N; hh = c.sheet.size_m[n][1]; yk = .0060 if s > 0 else .0150; r = np.degrees(np.arctan2(float(S_(0, yk+.03)-S_(0, yk-.03)), .06)); b = Fr(f([.0010, yk, float(S_(0, yk))+.0010]), f.x, f.y).turn('x', r); add(D+'.Detail', plate(rect(w*.96, hh*.97, .003, 2), .003, .0006, uvbox=(-w/2, -hh/2, w/2, hh/2, *c.sheet.uv[n])), fr=b.at(0, 0, .0010), keep=True)
    for x, y, wk, hk in ([(x, y, 15.2, 23) for x in (11, 29) for y in (38, 66)]+[(x, 14, 14, 12) for x in (11, 29)] if s > 0 else [(12, 26, 15.2, 23)]): key_on(c, D, b, n, x, y, wk, hk, .0058, .0016 if hk > 20 else 0)
    if s > 0: y = .1050; r = np.degrees(np.arctan2(float(S_(0, y+.02)-S_(0, y-.02)), .04)); m = Fr(f([0, y, float(S_(0, y))+.0010]), f.x, f.y).turn('x', r); u_ = c.sheet.uv['mirror']; g = plate(rect(.0290, .0330, .003, 2), .003, .0006, uvbox=(-.020, -.021, .020, .021, *u_)); add(D+'.Detail', g, fr=m.at(0, -.003, .0010), keep=True); add(D+'.Detail', lathe([(0, .0052), (.0050, .0050), (.0074, .0034), (.0080, 0)], 18), fr=m.at(0, -.0045, .0012), sw='key')
    Q = []
    for z, k in ((-.206, .30), (-.200, .80), (-.186, 1.), (-.10, 1.), (0, 1.), (.080, 1.), (.103, .86), (.112, .40)):
        y = float(ya(z)); v = [(.0420, .002), (.0400, .0090), (.0300, .0150), (.0100, .0175), (-.0100, .0165), (-.0205, .0100), (-.0235, -.0020), (-.0225, -.0150), (-.0110, -.0300), (.0080, -.0360)]; xm = float(np.interp(z, [-.2, -.1, .05, .11], [.6720, .6720, .6860, .6930])); Q.append([[xm+a_*(.55+.45*k), y+b_*k-.002*(1-k), z] for a_, b_ in v])
    g = grid(np.array(Q)); fz = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]])[:, 1].sum(); g = g if fz > 0 else flip(g); add(D+'.Hard', g, tone(g[0], SEAT, .08, .12, 33), None, 60); P = np.array(Q)[2:-2, 4]; ribbon(c, D+'.Detail', P+[-.0040, .0002, 0], np.array([[-.25, 1, 0]]*len(P)), .0066)
    # pocket with its sprung lid, speaker, small speaker in the corner of the window
    o = poly([(-.5080, -.2000), (-.1750, -.1850), (-.1950, -.2600), (-.2500, -.3020), (-.5080, -.3260)][::1], [.006, .012, .05, .05, .006], 4); o = o if Polygon(o).exterior.is_ccw else o[::-1]; zc = float(X(-.35, -.25)); f = Fr((0, 0, 0), (0, 0, 1), (0, 1, 0)); add(D+'.Detail', plate(o, .001, 0, xs=(-.42, -.33, -.25), bend=lambda z, y: -X(z, y)+.0040), fr=f, sw='black')
    lip = poly([(-.5100, -.3860), (-.5100, -.3240), (-.2480, -.3000), (-.1930, -.2580), (-.1650, -.1820), (.0420, -.1800), (.0560, -.1960), (.0300, -.2600), (-.0300, -.3200), (-.1000, -.3580), (-.1800, -.3780)][::-1], [.05, .05, .05, .04, .012, .012, .05, .05, .02, .006, .006][::-1], 3); on_card(c, D, lambda z, y: X(z, y)-.004-.013*smooth(-.36, -.29, y)*smooth(-.12, -.22, z), lip, .0040, .014, .0040, None, 'Hard', (37, 37, 40), nx=8, ny=4)
    o = poly([(-.6860, -.2260), (-.6860, -.3520), (-.6440, -.3920), (-.5140, -.3930), (-.5140, -.1960), (-.6340, -.2000)], [.05, .05, .03, .008, .008, .04], 3); p = np.stack([X(o[:, 0], o[:, 1])-.0030, o[:, 1], o[:, 0]], 1); add(D+'.Hard', tube(p, .0042, 4, (1, 0, 0), closed=True), (30, 30, 33))
    old_door(c, car, O2, D+'.Hard'); c.m = 1
def xs_(z, f): return np.vectorize(f)(np.asarray(z, float))+.0035
def reardoor(c, car, s):
    """The back doors, all of one part: gloss line, leather field, arm rest with one window key, speaker, pocket."""
    add = c.add; c.m = s; D = 'Door_R2' if s*c.side > 0 else 'Door_L2'; O2 = 'DR2' if s*c.side > 0 else 'DL2'; Zk = [.36, .50, .65, .80, .95, 1.10]; ip = lambda *v: (lambda z: float(np.interp(z, Zk, v)))
    yl = ip(.2322, .2396, .2478, .2550, .2602, .2555); ys_ = lambda z: .1245+.0750*(z-.33); u, xr, xa, xl = ip(.6960, .6890, .6790, .6800, .6890, .6960), ip(.7120, .7170, .7190, .7170, .7060, .7200), ip(.7000, .6620, .6610, .6510, .6700, .7200), ip(.7000, .6750, .6790, .6790, .7000, .7300); ya = curve([.33, .40, .47, .55, .65, .80, .95, 1.0], [.0060, -.0060, -.0170, -.0225, -.0290, -.0340, -.0420, -.0440])
    def rows(z):
        a, h, t = float(ya(z)), yl(z), ys_(z); k = float(smooth(.360, .450, z)*smooth(.960, .900, z)); r = xr(z); p = r+(xa(z)-r)*k; L = xl(z); return [(.7700, h-.0060), (.7560, h), (.7250, h-.0015), (u(z)+.0140, h-.0090), (u(z)+.0030, h-.0260), (u(z), h-.0500), (u(z)+.0020, t+.0080), (u(z)+.0040, t), (r-.0090, t-.0200), (r, t-.0550), (r, a+.0050), (p+.0090, a-.0005), (p+.0010, a-.0060), (p+.0005, a-.0250), (p+(L-p)*.6, a-.0750), (L, a-.1100), (L+.0050, -.2800), (L+.0090, -.3400), (L+.0140, -.3850), (L+.0220, -.4000), (.7300, -.4120), (.7520, -.4220), (.7560, -.4400)]
    za = curve([-.43, -.38, -.30, -.10, 0, .10, .24], [.420, .372, .338, .330, .334, .345, .352]); zb = curve([-.43, -.38, -.30, -.20, -.10, 0, .10, .17, .24, .27], [.700, .742, .800, .855, .905, .955, 1.010, 1.060, 1.150, 1.180]); T = np.r_[0, .02, .06, .13, .20, .28, .40, .54, .68, .79, .87, .94, 1.]
    q = car.P['Body_Cabin_p2']; c.raw(D+'.Detail', q[islands(q, car.UV['Body_Cabin_p2']) == (149 if s*c.side > 0 else 0)], (255, 255, 255), 40, 'old'); c.L[-1]['uv'][:] = c.sheet.sw('rubber')      # the window divider's inner cover: it stood on the body and stayed in the air when the door opened
    J = backing(car, O2, s*c.side); rows = held(rows, J); g = sheet_(rows, za, zb, T, .7520, J, (.020, .030)); add(D+'.Detail', g, sw='vinyl', crease=52); X = table(rows, .33, 1.18, y1=.28); G = lambda o, l, d, b, sw, **k: (on_card(c, D, X, o, l, d, b, **k), c.L[-1]['uv'].__setitem__(slice(None), c.sheet.sw(sw)))
    o = np.r_[[(z, ys_(z)-.0025) for z in np.linspace(.352, 1.0050, 9)], [(z, ys_(z)+.0095) for z in np.linspace(1.0150, .352, 9)]]; zz = np.linspace(.34, 1.02, 10); SX = curve(zz, gaussian_filter([min(float(X(z, ys_(z)+k)) for k in (0, .008)) for z in zz], .8, mode='nearest')); on_card(c, D, lambda z, y: SX(np.asarray(z)), o, .0060, .012, .0022, nx=8, ny=1); crisp(c); c.L[-1]['uv'][:] = c.sheet.sw('gloss')
    q = np.r_[[(z, float(ya(z))+.0130) for z in np.linspace(.460, .895, 7)], [(.930, .0200), (.985, .0900), (1.000, .1300)], [(z, ys_(z)-.0190) for z in np.linspace(.980, .420, 8)], [(.405, .0900), (.412, .0350)]]; q = q if Polygon(q).exterior.is_ccw else q[::-1]; on_card(c, D, X, q, .0068, .010, .0030, 'hide', nx=6, ny=3)
    pull_(c, D, Fr.look((float(X(.525, .1930))-.0040, .1930, .525), (-1, .10, 0), (0, 1, 0)), 'Detail', .95)
    f = Fr.look((.6900, float(ya(.56))+.0040, .56), (-.10, 1, 0), (0, 0, -1)); S_ = lambda x, y: ya(.56-y)-ya(.56); add(D+'.Detail', plate(poly([(-.0200, -.1150), (.0200, -.1150), (.0200, .0700), (.0060, .1100), (-.0140, .1000), (-.0200, .0600)], .010, 3), .010, .0024, ys=np.linspace(-.10, .09, 8), bend=S_), fr=f, sw='key'); b = Fr(f([0, .010, float(S_(0, .010))+.0010]), f.x, f.y).turn('x', 4); add(D+'.Detail', plate(rect(.0230, .0465, .003, 2), .003, .0006, uvbox=(-.012, -.024, .012, .024, *c.sheet.uv['win1'])), fr=b.at(0, 0, .0010), keep=True); key_on(c, D, b, 'win1', 12, 26, 15.2, 23, .0058, .0016)
    Q = []
    for z, k in ((.682, .30), (.688, .80), (.702, 1.), (.78, 1.), (.850, 1.), (.884, .90), (.896, .42)): y = float(ya(z)); xm = float(np.interp(z, [.68, .80, .90], [.6810, .6720, .6860])); Q.append([[xm+a_*(.55+.45*k), y+b_*k, z] for a_, b_ in ((.0420, .002), (.0400, .0090), (.0300, .0140), (.0100, .0165), (-.0100, .0155), (-.0200, .0090), (-.0225, -.0030), (-.0205, -.0180), (-.0100, -.0280))])
    g = grid(np.array(Q)); fz = np.cross(g[0][g[1][:, 1]]-g[0][g[1][:, 0]], g[0][g[1][:, 2]]-g[0][g[1][:, 0]])[:, 1].sum(); add(D+'.Detail', g if fz > 0 else flip(g), sw='vinyl', crease=60)
    o = poly([(.362, -.1880), (.362, -.3320), (.394, -.3680), (.530, -.3700), (.530, -.1480), (.394, -.1520)], [.04, .04, .02, .008, .008, .03], 3); add(D+'.Detail', tube(np.stack([X(o[:, 0], o[:, 1])-.0030, o[:, 1], o[:, 0]], 1), .0042, 4, (1, 0, 0), closed=True), sw='key')
    o = poly([(.534, -.1460), (.700, -.1360), (.690, -.2000), (.640, -.2600), (.534, -.2800)], [.006, .012, .04, .04, .006], 3); G(o if Polygon(o).exterior.is_ccw else o[::-1], .0040, .004, 0, 'black', nx=4, ny=2); o = poly([(.534, -.3560), (.534, -.2760), (.640, -.2560), (.700, -.1960), (.712, -.1340), (.826, -.1300), (.838, -.1480), (.810, -.2200), (.740, -.3000), (.660, -.3440)], [.006, .006, .04, .04, .012, .012, .03, .05, .05, .04], 3); o = o if Polygon(o).exterior.is_ccw else o[::-1]
    on_card(c, D, lambda z, y: X(z, y)-.004-.009*smooth(-.34, -.27, y)*smooth(.74, .66, z), o, .0040, .014, .0040, 'vinyl2', nx=5, ny=4); old_door(c, car, O2, D+'.Detail', 'dark'); c.m = 1
# ---------------------------------------------------------------- all together
def thin(p, col, e=.0004, turn=.80):
    """Fewer triangles, same shape: edges are folded away as long as no point moves further than e from the faces it stood on. Open edges only lose points that lie on a straight line; faces may not turn much."""
    import heapq
    w = p.reshape(-1, 3); _, first, i = np.unique((w*20000).round().astype(np.int64), axis=0, return_index=True, return_inverse=True); V = [tuple(v) for v in w[first]]; K = col.reshape(-1, 3)[first]; F = i.reshape(-1, 3); F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
    T = [list(map(int, f)) for f in F]; of = [set() for _ in V]; ed = {}
    for t, f in enumerate(T):
        for k in range(3): of[f[k]].add(t); a, b = f[k], f[k-1]; ed[min(a, b), max(a, b)] = ed.get((min(a, b), max(a, b)), 0)+1
    P = np.array(V); n = unit(np.cross(P[F[:, 1]]-P[F[:, 0]], P[F[:, 2]]-P[F[:, 0]])); d = -(n*P[F[:, 0]]).sum(1); pl = np.c_[n, d]; Q = np.zeros((len(V), 4, 4)); q = pl[:, :, None]*pl[:, None, :]; [np.add.at(Q, F[:, k], q) for k in range(3)]
    rim = np.zeros(len(V), bool); lock = np.zeros(len(V), bool)
    for (a, b), m in ed.items():
        if m == 1:                                                                           # an open edge holds itself with two planes along it
            rim[[a, b]] = True; u = unit(P[b]-P[a]); x = unit(np.cross(u, A(.31, .87, .38))); y = np.cross(u, x); o = np.zeros((4, 4))
            for z in (x, y): h = np.r_[z, -z@P[a]]; o += np.outer(h, h)*16
            Q[a] += o; Q[b] += o
        elif m > 2: lock[[a, b]] = True
    def cost(a, b): v = np.r_[P[b], 1.]; return float(v@(Q[a]+Q[b])@v)
    def nr(f): a, b, c_ = P[f[0]], P[f[1]], P[f[2]]; return np.array([(b[1]-a[1])*(c_[2]-a[2])-(b[2]-a[2])*(c_[1]-a[1]), (b[2]-a[2])*(c_[0]-a[0])-(b[0]-a[0])*(c_[2]-a[2]), (b[0]-a[0])*(c_[1]-a[1])-(b[1]-a[1])*(c_[0]-a[0])])
    H = []; push = lambda a, b: [heapq.heappush(H, (cost(x, y), x, y)) for x, y in ((a, b), (b, a)) if not lock[x] and not (rim[x] and not rim[y])]
    [push(a, b) for a, b in ed]; lim = e*e; gone = set()
    while H and H[0][0] <= lim:                                                               # a moves onto b
        c0, a, b = heapq.heappop(H)
        if a in gone or b in gone or not of[a] & of[b] or cost(a, b) > c0+1e-12: continue
        na, nb = {v for t in of[a] for v in T[t]}-{a}, {v for t in of[b] for v in T[t]}-{b}; sh = of[a] & of[b]
        if len(na & nb) != len(sh) or rim[a] and rim[b] and len(sh) != 1: continue
        ok = True
        for t in of[a]-sh:
            f = T[t]; n0 = nr(f); n1 = nr([b if v == a else v for v in f]); l0, l1 = np.linalg.norm(n0), np.linalg.norm(n1); g = [b if v == a else v for v in f]; L = max(np.linalg.norm(P[g[k]]-P[g[k-1]]) for k in range(3))
            if l1 < 1e-9 or n0@n1 < turn*l0*l1 or l1/L < min(.0006, .5*l0/L): ok = False; break
        if not ok: continue
        for t in sh: [of[v].discard(t) for v in T[t]]; T[t] = None
        for t in list(of[a]): T[t] = [b if v == a else v for v in T[t]]; of[b].add(t)
        of[a].clear(); gone.add(a); Q[b] += Q[a]; [push(b, v) for v in {v for t in of[b] for v in T[t]}-{b}]
    F = np.array([f for f in T if f]); return P[F], K[F]
LEAN = dict(Suede=.0025, Hard=.0011, Leather=.0015, Wheel=.0007, GearLever=.0007, Handbrake=.0007, Pedal_Clutch=.0007, Pedal_Brake=.0007, Pedal_Gas=.0007)
def lean(c, seen=False):
    """thin() for every plain piece (pieces with a drawing on them keep their points)."""
    tot = [0, 0]
    for l in c.L:
        u = l['uv'].reshape(-1, 2); k = l['part'].split('.')[-1]
        if len(l['p']) < 40 or l['tag'] == 'rim' or np.ptp(u, axis=0).max() > 1e-6 or k in ('Dials',) or k.startswith('Needle'): continue
        old = l['tag'] == 'old'; e = LEAN.get(k, .0008)*(3. if old else 1.); p, k_ = thin(np.asarray(l['p'], float), np.asarray(l['c'], float), e); tot[0] += len(l['p']); tot[1] += len(p)
        if len(p) < len(l['p'])*.97: V = p.reshape(-1, 3); _, i = np.unique((V*20000).round().astype(np.int64), axis=0, return_inverse=True); l.update(p=p, c=k_, uv=np.broadcast_to(u[0], (len(p), 3, 2)).copy(), n=normals(V, np.arange(len(V)).reshape(-1, 3), 28 if (l['c'] == 255).all() and '.' in l['part'] else 50))
    print('  fewer triangles: plain pieces %d -> %d' % tuple(tot))
def belts(c, car):
    """The front belt's strap and the seat's rail hung on the doors: they come over to the body (the door parts lose them and their black backs, see round2_hooks.md)."""
    from car import comps
    for D in ('DR', 'DL'):
        for k in [k for k in car.P if k.startswith(D+'__') and ('Body_Trim' in k or 'JambCover' in k)]:
            p = np.asarray(car.P[k], float); l = comps(p); drop = np.zeros(len(p), bool)
            for i in range(l.max()+1):
                m = l == i; v = p[m].reshape(-1, 3); x = np.abs(v[:, 0]); strap = x.min() > .600 and x.max() < .650 and v[:, 2].min() > .18 and v[:, 2].max() < .37 and v[:, 1].max() > .34; rail = x.min() > .515 and x.max() < .585 and v[:, 1].max() < -.41
                if not (strap or rail): continue
                drop |= m
                if 'Trim' in k: c.raw('Hard', p[m], (33, 33, 36) if strap else (24, 24, 26), 40, 'old'); print('  to the body: %s %s, %d faces' % (k, 'strap' if strap else 'rail', m.sum()))
            car.P[k] = car.P[k][~drop]
            if k in getattr(car, 'UV', {}) and car.UV[k] is not None and len(car.UV[k]) == len(drop): car.UV[k] = car.UV[k][~drop]
def cowl(c):
    """Seen from outside through the windscreen's foot: the slot between the dash's front edge and the wiper trim was open (street and red paint below). One dark apron, 12 mm under both sides."""
    r = A((0, -1.205, .118, -1.085, .147), (.2, -1.200, .118, -1.078, .147), (.3, -1.180, .118, -1.066, .147), (.4, -1.175, .116, -1.042, .149), (.5, -1.145, .118, -1.012, .153), (.55, -1.120, .122, -.996, .153), (.6, -1.095, .127, -.972, .155),
          (.64, -1.070, .131, -.945, .152), (.67, -1.050, .136, -.925, .148), (.69, -1.035, .141, -.908, .142), (.712, -1.005, .150, -.845, .156), (.736, -.985, .152, -.800, .160))
    x = np.r_[-r[:0:-1, 0], r[:, 0]]; q = np.r_[r[:0:-1, 1:], r[:, 1:]]; f, b = np.stack([x, q[:, 1], q[:, 0]], 1), np.stack([x, q[:, 3], q[:, 2]], 1)
    t = np.concatenate([np.stack([f[:-1], b[:-1], b[1:]], 1), np.stack([f[:-1], b[1:], f[1:]], 1)]); n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0])[:, 1] < 0; t[n] = t[n][:, ::-1]; c.raw('Hard', t, (17, 17, 19), 40, 'cowl')
def flange(c, car):
    """The painted edges of the door openings: whole black rubber strips, as wide as the strip itself. Left to the kit's seal they get teeth (black and paint in turn). Whatever anybody sees from outside with the doors shut keeps its paint."""
    from peek import _cast
    G = np.concatenate([np.asarray(car.P[k], float) for k in car.P if not k.startswith('src/') and 'Cabin' not in k]); t = Tree(G); two = np.zeros(len(G), bool); W = A([.34, .33, .33], [.7, .15, .15], [.15, .7, .15], [.15, .15, .7])
    ring = [A(np.sin(a)*np.cos(h), np.sin(h), np.cos(a)*np.cos(h))*5+A(0, 0, .1) for h in np.radians((4, 22, 50, 78)) for a in np.radians(np.arange(0, 360, 20))]
    for k in ('Body_Paint_p1',):
        p = np.asarray(car.P[k], float); m = p.mean(1); f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); a = np.linalg.norm(f, axis=1); f = f/np.maximum(a, 1e-12)[:, None]; x, y, z = np.abs(m[:, 0]), m[:, 1], m[:, 2]; o = f[:, 0]*np.sign(m[:, 0])
        j = np.where((a > 1e-7) & (x > .55) & (z > -.95) & (z < 1.32) & (y < .64) & ((y > .05) & (o > .35) | (y > -.16) & (z > .93) & ((o > .3) | (f[:, 2] < -.4))))[0]
        if not len(j): continue
        q = np.einsum('kj,njc->nkc', W, p[j]).reshape(-1, 3); n = np.repeat(f[j], len(W), 0); see = np.zeros(len(j), int)
        for e in ring:
            d = q-e; L = np.linalg.norm(d, axis=1); d = d/L[:, None]; i = np.where(-(d*n).sum(1) > 1e-3)[0]; h = np.zeros(len(q), bool)
            if len(i): h[i] = _cast(np.repeat(e[None], len(i), 0), d[i], 9., t.B, t.K, t.S, two, True)[0] > L[i]-.0015
            see += h.reshape(-1, len(W)).any(1)
        j = j[see < 12]; q = p[j]; _, i = np.unique((q.reshape(-1, 3)*5000).round().astype(int), axis=0, return_inverse=True); i = i.ravel(); v = np.zeros((i.max()+1, 3)); np.add.at(v, i, np.repeat(f[j], 3, 0)); v = unit(v)
        # every corner picks its own height: at least 2.9 mm from whatever lies in front of the paint there (a shut door's trim, the black backs)
        W2 = np.array([[a_, b_, 1-a_-b_] for a_ in (.02, .2, .4, .6, .8, .96) for b_ in (.02, .2, .4, .6, .8, .96) if a_+b_ < .99]); n2 = np.repeat(f[j], len(W2), 0); o2 = np.einsum('kj,njc->nkc', W2, q).reshape(-1, 3)+n2*.0004; base = np.full(len(o2), .0004); H_ = []
        for _ in range(4): h = _cast(o2, n2, .0200, t.B, t.K, t.S, two, True)[0]; ok = h < .0190; base = base+np.where(ok, h, 9.); H_.append(base.copy()); o2 = o2+n2*(np.where(ok, h, 0)+.0002)[:, None]; base = base+.0002
        H_ = np.stack(H_, 1).reshape(len(j), len(W2), 4); up = np.arange(.0032, .0125, .0003); bad = np.stack([(np.abs(H_-u) < .0029).any(2) for u in up], 2).astype(float); cost = np.zeros((len(v), len(up)))
        for k_ in range(3): np.add.at(cost, i.reshape(-1, 3)[:, k_], np.einsum('k,nku->nu', W2[:, k_], bad))
        off = up[(cost/np.maximum(np.bincount(i, minlength=len(v)), 1)[:, None]+np.abs(up-.0044)*12).argmin(1)]
        zone = np.where((z[j] > .20) & (z[j] < .40), 0., np.where(z[j] < .93, .0046, np.where(y[j] > .15, .0064, .0070))); own = np.bincount(i, np.repeat(zone, 3), len(v))/np.maximum(np.bincount(i, np.repeat(zone > 0, 3), len(v)), 1)      # the pillar chooses; roof rail, rear top and rear arch have one even height each (measured)
        off = np.where(own > 0, own, off)
        for _ in range(2): nb = np.zeros(len(v)); m_ = np.zeros(len(v)); [(np.add.at(nb, i.reshape(-1, 3)[:, x_], off[i.reshape(-1, 3)[:, y_]]), np.add.at(m_, i.reshape(-1, 3)[:, x_], 1)) for x_ in range(3) for y_ in range(3) if x_ != y_]; off = np.where((own == 0) & (np.abs(off-nb/m_) > .0035), nb/m_, off)
        g = np.repeat(f[j], 3, 0); w = (q.reshape(-1, 3)+v[i]*(off[i]/np.clip((v[i]*g).sum(1), .7, 1))[:, None]).reshape(-1, 3, 3); hh = np.einsum('kj,nj->nk', W2, off[i].reshape(-1, 3)); left = (np.abs(H_-hh[:, :, None]) < .0027).any(2).mean(1); ar = a[j]/2*1e4; left = np.where(zone > 0, 0, left)
        c.raw('Hard', w[left < .35], (17, 17, 19), 40, 'flange'); print('  door openings: %d faces, %.0f cm2, still close to something %.0f cm2, left as paint %.0f cm2' % (len(w), ar.sum(), (ar*left)[left < .35].sum(), ar[left >= .35].sum()))
def build(car, side=1):
    car.P.pop('SeeThrough_Window3', None)                                                    # the mesh glass in the bonnet's scoop is no window of the cabin: the paint under it stays paint, no rubber skin
    c = Cabin(ID, side, pictures(Sheet())); O = Old(car); belts(c, car); dash(c, O); low(c, O); pod(c, O); cluster(c, O); wheel(c); tunnel(c); feet(c); seat_(c, O); n = len(c.L); c.m = -1; seat_(c, O); c.m = 1; bench_(c, O, car); shell(c, car, O); [door(c, car, s) for s in (1, -1)]; [reardoor(c, car, s) for s in (1, -1)]; cowl(c); flange(c, car); lean(c)
    eye = [.3500, .3550, .0450]; hide = ['Paint', 'Trim', 'old', 'Cover', 'Window']
    c.info.update(cover=['Body_JambCover', 'Body_JambCover2'], room=((-.80, -.41, -1.02), (.80, .62, 1.45), .70), merge=dict(Carpet='Suede'), tilt=20, eye=eye, wheel=c.wh.o.round(5).tolist(), needles=c.needles, dial=c.D, scales=dict(speed=('kmh', '0:-180,300:90'), rpm=('redline', '0:-180,9000:90'), fuel=('share', '0:75.1,1:104.9')),
        ref=['Body_Base', 'Body_Engine_p1', 'Body_Grille', 'Body_Lamp', 'Body_Plate', 'SeeThrough_Lens_Clear', 'SeeThrough_Lens_Red', 'Body_Chrome'], old=['Body_Cabin_p1', 'Body_Cabin_p2', 'Body_Cabin_p3', 'Body_Cabin_p4', 'Body_CabinTile', 'Body_CabinCarbonTrim', 'Body_Screen', 'SteeringWheel_t20'],
        views=dict(eye=dict(eye=eye, down=12, fov=62), k1=dict(eye=[1.4, .5, -.55], at=[.55, 0, .2], fov=60, hide=['DR__', 'Door_R.']), k3=dict(eye=[-.2, .2, -.2], at=[.75, -.1, -.1], fov=70, only=['DR__', 'Door_R.']), dials=dict(eye=[.35, .235, -.16], at=[.3515, .115, -.69], fov=34), console=dict(eye=[.22, .33, .16], at=[-.01, -.12, -.44], fov=52), dash=dict(eye=[0, .36, .34], at=[0, .03, -.60], fov=72), wheel=dict(eye=[.35, .24, .02], at=[.35, .10, -.40], fov=52), doorR=dict(eye=[-.10, .24, -.14], at=[.70, -.05, -.22], fov=62), doorL=dict(eye=[.10, .24, -.14], at=[-.70, -.05, -.22], fov=62), reardoor=dict(eye=[-.10, .30, .55], at=[.70, -.03, .66], fov=66), seats=dict(eye=[0, .34, -.62], at=[0, .0, .5], fov=74), rear=dict(eye=[0, .42, .20], at=[0, .0, 1.1], fov=72), feet=dict(eye=[.34, .00, -.18], at=[.36, -.36, -.86], fov=62), roof=dict(eye=[0, .02, .20], at=[0, .60, -.12], fov=95), top=dict(eye=[0, 2.4, .1], at=[0, 0, .1], fov=52, hide=hide),
            back=dict(eye=[.05, .40, 1.0], at=[.36, .05, .25], fov=56), p_press=dict(eye=[.03, .37, .24], at=[.05, -.075, -.60], fov=58), p_through=dict(eye=[1.10, .56, .42], at=[.12, -.03, -.36], fov=48, hide=['Door_R.', 'DR__']), p_seat=dict(eye=[.98, .50, -.52], at=[.34, .07, .17], fov=46, hide=['Door_R.', 'DR__']), p_rear=dict(eye=[1.02, .44, 1.12], at=[-.42, .0, .66], fov=58, hide=['Door_R2.', 'DR2__']), p_dials=dict(eye=[.35, .20, -.22], at=[.3515, .118, -.69], fov=34, hide=['Wheel']),
            p_door=dict(eye=[-.02, .30, .30], at=[.72, -.075, -.26], fov=52, only=['Door_R.', 'DR__']), p_wide=dict(eye=[.02, .50, .36], at=[.02, .02, -.36], fov=84),
            outR=dict(eye=[2.6, .75, -.5], at=[0, .15, 0], fov=40), outF=dict(eye=[1.1, 1.1, -2.7], at=[0, .2, -.2], fov=40), outB=dict(eye=[1.3, 1.1, 3.0], at=[0, .2, .5], fov=40))); return c
